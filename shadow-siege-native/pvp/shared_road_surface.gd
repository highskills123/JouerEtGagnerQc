class_name SiegeSharedRoadSurface
extends RefCounted
## Unique connected road segments and joints from the actual accepted
## routes. No pathfinding, new cells, shortcuts or collision changes.
static func edge_key(a:Vector2,b:Vector2)->Vector4:
	if a.x<b.x or (a.x==b.x and a.y<=b.y):return Vector4(a.x,a.y,b.x,b.y)
	return Vector4(b.x,b.y,a.x,a.y)
static func mesh(routes:Array[PackedVector2Array])->Dictionary:
	var segments:Array[Vector4]=[]
	var joints:=PackedVector2Array()
	var seen_edges:Dictionary={};var seen_points:Dictionary={}
	for route in routes:
		for p in route:
			if not seen_points.has(p):seen_points[p]=true;joints.append(p)
		for i in range(route.size()-1):
			var a:=route[i];var b:=route[i+1]
			if a==b:continue
			var key:=edge_key(a,b)
			if not seen_edges.has(key):seen_edges[key]=true;segments.append(key)
	return {"segments":segments,"joints":joints}
