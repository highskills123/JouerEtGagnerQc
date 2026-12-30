class_name SiegeTowerWarsPracticeClient
extends SiegeSharedPracticeClient
## Offline Tower Wars with genuinely budgeted AI attackers. Identical
## send rules for the player and AI seats; all activity stays local.
func supports_grand_practice()->bool:return false
func make_game(size:int)->SiegeSharedMatch:return SiegeTowerWarsMatch.new(practice_catalog,size)
func allowed_action(op:String)->bool:return op=="send" or super(op)
func ai_act(seat:int)->void:
	var wars:SiegeTowerWarsMatch=game;var b:=wars.boards[wars.team_of(seat)]
	var next:=b.wave+1;var local:=seat%wars.team_size
	var kind:="armor" if local%2==0 else "scout"
	if next==3 and local%2==0 and b.seat_gold[local]>=int(SiegeTowerWarsMatch.PRICES.healer)+45:kind="healer"
	if next in [2,3] and wars.sends_for(seat,next)==0 and int(ai_actions.get(seat,0))<5 and b.seat_gold[local]>=int(SiegeTowerWarsMatch.PRICES[kind])+45:
		if ai_command(seat,"send",{"kind":kind,"gate":(local+next)%wars.team_size}):
			ai_actions[seat]=int(ai_actions.get(seat,0))+1;return
	super(seat)
