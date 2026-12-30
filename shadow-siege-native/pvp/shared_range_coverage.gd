class_name SiegeSharedRangeCoverage
extends RefCounted
## A read-only projection of lane cells from the accepted actual geometry
## and authoritative selected tower range. Cell centers are an estimate
## of coverage, not predicted attacks or damage.
static func project(routes:Array,cell:Vector2i,reach:float)->Dictionary:
	var by_lane:Array=[]
	var counts:Array[int]=[]
	var unique:Dictionary={}
	for route in routes:
		var covered:Array[Vector2i]=[]
		for raw in route:
			var p:=Vector2i(int(raw[0]),int(raw[1]))
			if Vector2(p).distance_to(Vector2(cell))<=reach:
				covered.append(p);unique[p]=true
		by_lane.append(covered);counts.append(covered.size())
	return {"by_lane":by_lane,"lane_counts":counts,"unique_cells":unique.size()}
