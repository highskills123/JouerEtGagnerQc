class_name SiegeLegionMatchmaker
extends RefCounted
## Local server matchmaking, consuming authenticated accounts and the
## selected independent Legion ladder only. No client-supplied ratings.
const BASE_TOLERANCE:int=125
const TOLERANCE_STEP:int=75
const MAX_TOLERANCE:int=500
const WAIT_STEP:int=20*SiegeSharedMatch.TICK_RATE
const MAX_POOL:int=128
static func tolerance(joined:int,now:int)->int:
	return mini(MAX_TOLERANCE,BASE_TOLERANCE+TOLERANCE_STEP*floori(float(maxi(0,now-joined))/WAIT_STEP))
static func valid_entry(e:Variant,now:int)->bool:
	if not SiegeLegionWire.fields(e,["account","size","policy","rating","joined"]):return false
	return e.account is String and e.account.length()>0 and e.account.length()<=64 and SiegeLegionWire.integer(e.size,1,4) and int(e.size) in [1,4] and e.policy is String and SiegeLegionDraft.valid_policy(e.policy) and SiegeLegionWire.integer(e.rating,0,1000000) and SiegeLegionWire.integer(e.joined,0,now)
static func older(a:Dictionary,b:Dictionary)->bool:
	return int(a.joined)<int(b.joined) if int(a.joined)!=int(b.joined) else str(a.account)<str(b.account)
static func by_rating(a:Dictionary,b:Dictionary)->bool:
	return int(a.rating)>int(b.rating) if int(a.rating)!=int(b.rating) else str(a.account)<str(b.account)
static func compatible(a:Dictionary,b:Dictionary,now:int)->bool:
	return int(a.size)==int(b.size) and a.policy==b.policy and absi(int(a.rating)-int(b.rating))<=mini(tolerance(int(a.joined),now),tolerance(int(b.joined),now))
static func balance(group:Array,n:int)->Dictionary:
	if group.size()!=n*2 or n not in [1,4]:return {}
	var sorted:=group.duplicate();sorted.sort_custom(by_rating)
	var best:Dictionary={};var best_score:Vector3=Vector3(INF,INF,INF)
	# Require the top sorted player to be on side zero, removing mirror
	# duplicates. Enumerate every equal-size partition (35 for eight seats).
	for mask in range(1,1<<(n*2),2):
		var sides:Array=[[],[]];var totals:=[0,0]
		for i in range(n*2):
			var side:=0 if (mask&(1<<i))!=0 else 1
			sides[side].append(sorted[i]);totals[side]+=int(sorted[i].rating)
		if sides[0].size()!=n or sides[1].size()!=n:continue
		var gap:=absi(totals[0]-totals[1]);var max_pair:=0;var sum_pairs:=0
		for i in range(n):
			var pair:=absi(int(sides[0][i].rating)-int(sides[1][i].rating));max_pair=maxi(max_pair,pair);sum_pairs+=pair
		var score:=Vector3(gap,max_pair,sum_pairs)
		if score.x<best_score.x or (score.x==best_score.x and (score.y<best_score.y or (score.y==best_score.y and score.z<best_score.z))):
			best_score=score
			best={"size":n,"policy":str(sorted[0].policy),"accounts":sides[0].map(func(e):return e.account)+sides[1].map(func(e):return e.account),"ratings":totals,"gap":gap,"max_lane_gap":max_pair}
	return best
static func select_groups(pool:Array,now:int)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if now<0 or pool.size()>MAX_POOL:return result
	var pending:Array=[];var seen:Dictionary={}
	# Reject inconsistent queue snapshots, including the same authenticated
	# account appearing twice. No partial rank queue is constructed.
	for row in pool:
		if not valid_entry(row,now) or seen.has(row.account):return []
		seen[row.account]=true;pending.append(row.duplicate())
	pending.sort_custom(older)
	while not pending.is_empty():
		var selected:Array=[]
		for anchor in pending:
			var group:Array=[anchor];var candidates:Array=[]
			for peer in pending:
				if peer.account==anchor.account or not compatible(anchor,peer,now):continue
				candidates.append(peer)
			candidates.sort_custom(func(a,b):
				var da:=absi(int(a.rating)-int(anchor.rating));var db:=absi(int(b.rating)-int(anchor.rating))
				return da<db if da!=db else older(a,b))
			for peer in candidates:
				if group.all(func(e):return compatible(e,peer,now)):group.append(peer)
				if group.size()==int(anchor.size)*2:break
			if group.size()==int(anchor.size)*2:selected=group;break
		if selected.is_empty():break
		var match_value:=balance(selected,int(selected[0].size))
		if match_value.is_empty():break
		result.append(match_value)
		var used:Array=match_value.accounts
		pending=pending.filter(func(e):return e.account not in used)
	return result
