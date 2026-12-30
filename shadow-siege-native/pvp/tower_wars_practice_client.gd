class_name SiegeTowerWarsPracticeClient
extends SiegeSharedPracticeClient
## Offline Tower Wars with genuinely budgeted AI attackers. Identical
## send rules for the player and AI seats; all activity stays local.
func make_game(size:int)->SiegeSharedMatch:return SiegeTowerWarsMatch.new(practice_catalog,size)
func allowed_action(op:String)->bool:return op=="send" or super(op)
func practice_frame()->Dictionary:
	var snap:=super();var wars:SiegeTowerWarsMatch=game
	var number:=int(wars.boards[0].wave)+1;var used:=wars.sends_for(0,number)
	var available:=wars.phase=="build" and number in [2,3] and used<SiegeTowerWarsMatch.MAX_SENDS_PER_SEAT
	var last:Dictionary={};var totals:=[0,0]
	for receipt in wars.send_receipts:
		totals[wars.team_of(int(receipt.seat))]+=1
		if int(receipt.seat)==0:last={"wave":receipt.wave,"kind":receipt.kind,"gate":receipt.gate,"cost":receipt.cost}
	snap["tower_wars"]={"ruleset":SiegeTowerWarsMatch.RULESET,"available":available,"next_wave":number,"used":used,"prices":SiegeTowerWarsMatch.PRICES.duplicate(),"team_sent":totals,"last":last}
	return snap
func ai_act(seat:int)->void:
	var wars:SiegeTowerWarsMatch=game;var b:=wars.boards[wars.team_of(seat)]
	var next:=b.wave+1;var local:=seat%wars.team_size
	var kind:="armor" if local%2==0 else "scout"
	if next in [2,3] and wars.sends_for(seat,next)==0 and int(ai_actions.get(seat,0))<5 and b.seat_gold[local]>=int(SiegeTowerWarsMatch.PRICES[kind])+45:
		if ai_command(seat,"send",{"kind":kind,"gate":(local+next)%wars.team_size}):
			ai_actions[seat]=int(ai_actions.get(seat,0))+1;return
	super(seat)
