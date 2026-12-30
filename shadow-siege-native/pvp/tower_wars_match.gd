class_name SiegeTowerWarsMatch
extends SiegeSharedMatch
## Distinct server-side custom mode: spend personal earned in-game gold
## to add a known enemy to an opposing team's next wave and chosen gate.
## Never grants player money, real rewards, or ranked points.
const RULESET:String="convergence-tower-wars-v1"
const PRICES:Dictionary={"scout":65,"armor":110,"hound":145,"warden":175,"shield":120,"healer":185,"scarab":240}
const UNLOCK_WAVE:Dictionary={"scout":2,"armor":2,"hound":2,"warden":2,"shield":2,"healer":3,"scarab":3}
const MAX_SENDS_PER_SEAT:int=2
var sent_by_seat:Dictionary={}
var send_receipts:Array[Dictionary]=[]
func _init(catalog:Dictionary,size:int)->void:
	super(catalog,size)
	boards.clear()
	for side in range(2):boards.append(SiegeTowerWarsBoard.new(catalog,size))
func sends_for(seat:int,number:int)->int:
	return int(sent_by_seat.get("%d:%d"%[seat,number],0))
func submit(seat:int,command:Variant)->Dictionary:
	if not command is Dictionary or command.get("op")!="send":return super(seat,command)
	if finished or not valid_seat(seat) or forfeited.has(seat):return reject("closed")
	if command.size()!=4 or not command.has("seq") or not command.has("kind") or not command.has("gate"):return reject("bad_fields")
	if not exact_int(command.seq,0,tick_limit()*ACTIONS_PER_TICK) or int(command.seq)!=next_seq[seat]:return reject("sequence")
	if action_tick[seat]!=tick:action_tick[seat]=tick;action_count[seat]=0
	if action_count[seat]>=ACTIONS_PER_TICK:return reject("rate")
	action_count[seat]+=1;next_seq[seat]+=1
	var response:Dictionary={"ok":false,"seq":next_seq[seat],"reason":"send_unavailable"}
	var side:=team_of(seat);var local:=seat%team_size
	var own:SiegeTowerWarsBoard=boards[side];var rival:SiegeTowerWarsBoard=boards[1-side]
	var number:=own.wave+1
	if phase!="build" or own.phase!="build" or rival.phase!="build" or number<2 or number>int(own.map.waves) or ready.has(seat):return response
	if not command.kind is String or not PRICES.has(command.kind) or number<int(UNLOCK_WAVE.get(command.kind,99)) or not exact_int(command.gate,0,team_size-1) or sends_for(seat,number)>=MAX_SENDS_PER_SEAT:return response
	var cost:=int(PRICES[command.kind])
	if own.seat_gold[local]<cost:return response
	if not rival.schedule_attack(number,command.kind,int(command.gate)):return response
	own.seat_gold[local]-=cost
	var key:="%d:%d"%[seat,number];sent_by_seat[key]=sends_for(seat,number)+1
	var record:Dictionary={"seat":seat,"wave":number,"kind":command.kind,"gate":int(command.gate),"cost":cost}
	send_receipts.append(record)
	return {"ok":true,"seq":next_seq[seat],"reason":"","receipt":record.duplicate()}
# Per-seat view: own receipt only, relative team counts, no opposing
# wallets or pending command contents. Shared by offline and real server.
func wars_view(seat:int)->Dictionary:
	if not valid_seat(seat):return {}
	var side:=team_of(seat);var board:=boards[side];var number:=board.wave+1;var used:=sends_for(seat,number)
	var available:=not finished and phase=="build" and number in [2,3] and used<MAX_SENDS_PER_SEAT and not forfeited.has(seat) and not ready.has(seat)
	var last:Dictionary={};var totals:Array[int]=[0,0]
	var incoming:Array[int]=[];var outgoing:Array[int]=[]
	incoming.resize(team_size);incoming.fill(0);outgoing.resize(team_size);outgoing.fill(0)
	for receipt in send_receipts:
		var own:=team_of(int(receipt.seat))==side
		totals[0 if own else 1]+=1
		if int(receipt.wave)==number:
			if own:outgoing[int(receipt.gate)]+=1
			else:incoming[int(receipt.gate)]+=1
		if int(receipt.seat)==seat:last={"wave":receipt.wave,"kind":receipt.kind,"gate":receipt.gate,"cost":receipt.cost}
	return {"ruleset":RULESET,"available":available,"next_wave":number,"used":used,"prices":PRICES.duplicate(),"unlocks":UNLOCK_WAVE.duplicate(),"team_sent":totals,"incoming":incoming,"outgoing":outgoing,"last":last}
func finish(reason:String,forced:int=-2)->void:
	if finished:return
	var a:=score(boards[0]);var b:=score(boards[1]);winner=forced
	var ending_reason:=reason
	if forced==-2:
		winner=-1
		# Raw KOs are deliberately not a tie-break: a team that is sent
		# extra enemies must not receive an artificial advantage for count.
		for index in [0,1]:
			if a[index]!=b[index]:winner=0 if a[index]>b[index] else 1;break
		if winner==-1 and boards[0].phase=="won" and boards[1].phase=="won" and combat_ticks[0]!=combat_ticks[1]:
			winner=0 if combat_ticks[0]<combat_ticks[1] else 1;ending_reason="combat_time"
	finished=true;phase="finished"
	var totals:=[0,0]
	for receipt in send_receipts:totals[team_of(int(receipt.seat))]+=1
	result={"ruleset":RULESET,"team_size":team_size,"winner":winner,"team_scores":[a,b],"team_combat_ticks":combat_ticks.duplicate(),"team_sent":totals,"reason":ending_reason,"ticks":tick}
