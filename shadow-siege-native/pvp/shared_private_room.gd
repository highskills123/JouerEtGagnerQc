class_name SiegeSharedPrivateRoom
extends RefCounted
## Invite-only waiting room for an actual shared local match. Accounts are
## server-private; views expose only validated public display names and slots.
const CODE_LENGTH:int=8
var code:String
var team_size:int
var grand:bool
var marathon:bool=false
var economy:bool=false
var grand_economy:bool=false
var host:String
var slots:Array[String]=[]
var started:bool=false
func _init(invite:String,size:int,large:bool,owner:String,long_run:bool=false,exchange:bool=false,grand_exchange:bool=false)->void:
	assert(valid_code(invite) and size in [2,4] and (not large or size==4) and not owner.is_empty() and (not long_run or large) and (not exchange or (not large and not long_run)) and (not grand_exchange or (large and size==4 and not long_run and not exchange)))
	code=invite;team_size=size;grand=large;marathon=long_run;economy=exchange;grand_economy=grand_exchange;host=owner
	slots.resize(size*2);slots.fill("");slots[0]=owner
static func valid_code(value:Variant)->bool:
	if not value is String or value.length()!=CODE_LENGTH:return false
	for i in range(value.length()):
		var c:int=value.unicode_at(i)
		if not (c>=48 and c<=57 or c>=65 and c<=70):return false
	return true
func slot_for(account:String)->int:return -1 if account.is_empty() else slots.find(account)
func count_team(side:int)->int:
	if side not in [0,1]:return 0
	var count:=0
	for i in range(side*team_size,(side+1)*team_size):
		if not slots[i].is_empty():count+=1
	return count
func free_slot(side:int)->int:
	if side not in [0,1]:return -1
	for i in range(side*team_size,(side+1)*team_size):
		if slots[i].is_empty():return i
	return -1
func join(account:String,side:int=-1)->bool:
	if started or account.is_empty() or slot_for(account)>=0 or side not in [-1,0,1]:return false
	var target:=side if side>=0 else (0 if count_team(0)<=count_team(1) else 1)
	var at:=free_slot(target)
	if at<0 and side==-1:at=free_slot(1-target)
	if at<0:return false
	slots[at]=account;return true
func move(account:String,side:int)->bool:
	var current:=slot_for(account)
	if started or current<0 or side not in [0,1]:return false
	if current/team_size==side:return true
	var at:=free_slot(side)
	if at<0:return false
	slots[current]="";slots[at]=account;return true
func leave(account:String)->bool:
	var i:=slot_for(account)
	if started or i<0:return false
	slots[i]=""
	if account==host:
		host=""
		for candidate in slots:
			if not candidate.is_empty():host=candidate;break
	return true
func full()->bool:return not slots.has("")
func can_start(account:String)->bool:return not started and account==host and not account.is_empty() and full()
func start(account:String)->Array[String]:
	if not can_start(account):return []
	started=true;return slots.duplicate()
func view(viewer:String,name_for:Callable)->Dictionary:
	if started or slot_for(viewer)<0:return {}
	var members:Array[Dictionary]=[]
	for i in range(slots.size()):
		var account:=slots[i]
		members.append({"team":i/team_size,"seat":i%team_size,"name":str(name_for.call(account)) if not account.is_empty() else "","host":not account.is_empty() and account==host,"you":not account.is_empty() and account==viewer})
	var frame:Dictionary={"code":code,"team_size":team_size,"grand":grand,"full":full(),"can_start":can_start(viewer),"members":members}
	if marathon:frame["marathon"]=true
	if economy:frame["economy"]=true
	if grand_economy:frame["grand_economy"]=true
	return frame
