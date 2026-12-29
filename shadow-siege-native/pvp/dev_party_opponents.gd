extends "res://pvp/dev_team_opponents.gd"
## Isolated CI fixture. Independent WebSocket accounts create two private
## equal-size squads; device joins the first using the presented test code.
var supported:Dictionary={}
var create_sent:bool=false
var join_sent:Dictionary={}
var invite_sent:bool=false
var queue_after:int=0
var squad_queued:bool=false
func receive(e:Dictionary,c:SiegeRankedClient,i:int)->void:
	match str(e.get("event")):
		"connected":
			if not c.register_player("CI Squad %d-%d"%[team_size,i]):fail("Squad fixture registration failed")
		"registered":
			if not c.enable_teams():fail("Squad capability unavailable")
		"team_support":
			if not c.team_party_available:fail("Private squad capability unavailable");return
			supported[i]=true
		"team_match_start":
			if not e.get("party",false):fail("Fixture received a non-squad match");return
			started[i]=true;play_board.call_deferred(c)
		"team_match_end":
			if c.team_result_party_code.is_empty():fail("Missing true squad result");return
			ended[i]=true
			print("PARTY_CI_REAL_RESULT ",team_size," ",int(e.seat)," ",int(e.result.winner)," ",int(e.delta))
			if ended.size()==clients.size():quit()
		"error":fail("Squad fixture server error "+str(e.get("reason","unknown")))
func _process(delta:float)->bool:
	super._process(delta)
	if failed or supported.size()!=clients.size() or clients.is_empty():return false
	var rival_index:=team_size-1
	var ally:=clients[0];var rival:=clients[rival_index]
	if not create_sent:
		create_sent=true
		if not ally.create_team_party(team_size) or not rival.create_team_party(team_size):fail("Fixture create failed")
		return false
	if ally.team_party.is_empty() or rival.team_party.is_empty():return false
	for i in range(1,clients.size()):
		if i==rival_index or join_sent.has(i):continue
		join_sent[i]=true
		if not clients[i].join_team_party(str(ally.team_party.code) if i<rival_index else str(rival.team_party.code)):fail("Fixture join failed");return false
	if not invite_sent and ally.team_party.members.size()==team_size-1 and rival.team_party.members.size()==team_size:
		invite_sent=true;print("PARTY_CI_INVITE ",team_size," ",ally.team_party.code)
	if not squad_queued and ally.team_party.members.size()==team_size and rival.team_party.members.size()==team_size:
		if not ally.team_party.members.any(func(row):return row.name=="Android Team"):fail("Android fixture member missing");return false
		if queue_after==0:
			queue_after=Time.get_ticks_msec()+3500;print("PARTY_CI_FULL ",team_size)
		elif Time.get_ticks_msec()>=queue_after:
			squad_queued=true
			if not ally.queue_team_party() or not rival.queue_team_party():fail("Fixture queue failed")
	return false
