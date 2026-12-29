extends SceneTree
const Practice=preload("res://pvp/ranked_team_practice.gd")
func _initialize()->void:call_deferred("run")
func sum_loss(rows:Array)->int:
	var n:=0
	for v in rows:n+=int(v)
	return n
func verify(b:SiegeBattle)->void:
	var report:=b.shrine_escape_summary()
	assert(sum_loss(report.enemy_loss.values())==b.max_lives-b.lives)
	assert(sum_loss(report.gate_loss)==b.max_lives-b.lives)
	assert(report.gate_loss.size()==2)
	for kind in report.enemy_loss:
		assert(b.data.enemies.has(kind) and int(report.enemy_loss[kind])>0)
	report.enemy_loss["invalid"]=1000;report.gate_loss[0]=999
	assert(not b.shrine_loss_by_enemy.has("invalid") and b.shrine_loss_by_gate[0]!=999)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for scenario in [[2,SiegeRankedDuel.RULESET],[4,SiegeRankedDuel.CLOCKWORK_RULESET]]:
		var p=Practice.new(data,int(scenario[0]),0,str(scenario[1]),"standard")
		var g:RefCounted=p.game;var own:SiegeBattle=g.board_for(0)
		assert(own.shrine_escape_summary().enemy_loss.is_empty() and p.personal_debrief().is_empty())
		# No towers: actual route leaks, potentially simultaneous terminal
		# arrivals; every HP lost is counted once, with no negative health.
		assert(p.human_action("ready").ok)
		for tick in range(SiegeRankedDuel.MAX_TICKS):
			p.advance_tick()
			if own.phase=="build":p.human_action("ready")
			if g.finished:break
		assert(g.finished and own.phase=="lost" and own.lives==0)
		for seat in range(g.team_size*2):verify(g.board_for(seat))
		assert(sum_loss(own.shrine_loss_by_gate)==10)
		var debrief:Dictionary=p.personal_debrief()
		assert(debrief.loss==10 and debrief.gate==1 and debrief.gate_loss==own.shrine_loss_by_gate[1])
		assert(debrief.enemy_loss==own.shrine_loss_by_enemy[debrief.enemy] and debrief.enemy_loss==own.shrine_loss_by_enemy.values().max())
		assert(debrief.enemy_name==data.enemies[debrief.enemy].name and not str(debrief.tip).is_empty())
		print("SHRINE_ESCAPE_ACTUAL ",scenario," human ",own.shrine_escape_summary()," team score ",g.result.team_scores)
	print("NATIVE_SHRINE_ESCAPE_ANALYTICS PASS real route leaks and exact clamped shrine damage for all boards, copied private telemetry, no score or save changes")
	quit()
