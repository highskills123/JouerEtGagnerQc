class_name SiegeMazePath
extends RefCounted
## Deterministic, bounded orthogonal shortest path for player-built mazes.
## Never mutates the actual obstacle set or trusts client-reported paths.
const DIRECTIONS:Array[Vector2i]=[Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP,Vector2i.LEFT]
static func shortest(extent:Vector2i,gate:Vector2i,shrine:Vector2i,occupied:Dictionary)->Array[Vector2]:
	var result:Array[Vector2]=[]
	if extent.x<2 or extent.y<2 or extent.x>32 or extent.y>32:return result
	var bounds:=Rect2i(Vector2i.ZERO,extent)
	if not bounds.has_point(gate) or not bounds.has_point(shrine) or occupied.has(gate) or occupied.has(shrine):return result
	var queue:Array[Vector2i]=[gate];var parent:Dictionary={gate:gate};var head:=0
	while head<queue.size():
		var cell:=queue[head];head+=1
		if cell==shrine:
			var at:=shrine
			while at!=gate:
				result.append(Vector2(at));at=parent[at]
			result.append(Vector2(gate));result.reverse();return result
		for direction in DIRECTIONS:
			var next:=cell+direction
			if not bounds.has_point(next) or occupied.has(next) or parent.has(next):continue
			parent[next]=cell;queue.append(next)
	return result
