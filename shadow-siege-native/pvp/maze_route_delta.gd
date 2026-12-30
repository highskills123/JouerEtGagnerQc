class_name SiegeMazeRouteDelta
extends RefCounted
## Pure geometric comparison of a real current maze route and a legal
## prospective route. No simulation mutation, gold spend or path search.
static func edge(a:Vector2,b:Vector2)->Vector4i:
	return Vector4i(int(a.x),int(a.y),int(b.x),int(b.y))
static func key(e:Vector4i)->Vector4i:
	if e.x<e.z or (e.x==e.z and e.y<=e.w):return e
	return Vector4i(e.z,e.w,e.x,e.y)
static func compare(prior:Array[Vector2],candidate:Array[Vector2])->Dictionary:
	if prior.size()<2 or candidate.size()<2:return {}
	var old:Dictionary={};var next:Dictionary={}
	for i in range(prior.size()-1):
		var e:=edge(prior[i],prior[i+1]);old[key(e)]=e
	for i in range(candidate.size()-1):
		var e:=edge(candidate[i],candidate[i+1]);next[key(e)]=e
	var added:Array[Vector4i]=[];var removed:Array[Vector4i]=[];var retained:Array[Vector4i]=[]
	# The stored edge retains its traversal direction for actual arrows,
	# while the comparison key ignores a reversal of the same geometry.
	for k in next:
		if old.has(k):retained.append(next[k])
		else:added.append(next[k])
	for k in old:
		if not next.has(k):removed.append(old[k])
	return {"added":added,"removed":removed,"retained":retained,"old_cells":prior.size(),"new_cells":candidate.size(),"delta":candidate.size()-prior.size()}
