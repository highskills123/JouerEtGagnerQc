extends RefCounted
# Isolated test adapter. No network, actual ads, payment, campaign or save changes.
const REWARD:int=20
const COST:int=40
var token_balance:int=0
var pending:int=0
var serial:int=0
var owned:bool=false
func begin_demo_ad()->int:
	if pending!=0:return 0
	serial+=1
	pending=serial
	return pending
func finish_demo_ad(ticket:int,completed:bool)->bool:
	if ticket<=0 or ticket!=pending:return false
	pending=0
	if not completed:return false
	token_balance+=REWARD
	return true
func purchase_preview()->bool:
	if owned or token_balance<COST:return false
	token_balance-=COST
	owned=true
	return true
