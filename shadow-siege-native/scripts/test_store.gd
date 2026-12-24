extends RefCounted
# Isolated test adapter. No network, actual ads, payment, campaign or save changes.
const REWARD:int=20
const COST:int=40
var token_balance:int=0
var pending:int=0
var serial:int=0
var owned:bool=false
var earned_ticket:int=0

func begin_demo_ad()->int:
	if pending!=0:return 0
	serial+=1
	pending=serial
	earned_ticket=0
	return pending

# Future Android test-SDK wrappers must call the earn event only after
# the verified SDK reward callback. Dismissal alone never earns tokens.
# This entry point currently has only the isolated simulation caller.
func demo_reward_earned(ticket:int)->bool:
	if ticket<=0 or ticket!=pending or earned_ticket==ticket:return false
	earned_ticket=ticket
	token_balance+=REWARD
	return true

func demo_reward_closed(ticket:int)->bool:
	if ticket<=0 or ticket!=pending:return false
	pending=0
	earned_ticket=0
	return true

func finish_demo_ad(ticket:int,completed:bool)->bool:
	if ticket<=0 or ticket!=pending:return false
	var granted:=false
	if completed:granted=demo_reward_earned(ticket)
	demo_reward_closed(ticket)
	return granted

func purchase_preview()->bool:
	if owned or token_balance<COST:return false
	token_balance-=COST
	owned=true
	return true
