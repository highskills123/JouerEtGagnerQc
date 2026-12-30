class_name SiegeCrownbreakerTerrain
extends SiegeSharedTerrain
const CROWN_ART="res://assets/crownbreaker-sanctum-painted.webp"
var pillars:Array[Vector2i]=[]
func setup_crown(b:SiegeCrownbreakerBattle)->void:
	extent=b.board_extent();shrine=b.path[-1];routes=[PackedVector2Array(b.path)]
	pillars.clear()
	for p in b.blocked_cells:pillars.append(p)
	if art==null:art=load(CROWN_ART)
	if portal==null:portal=load(PORTAL)
	if shrine_art==null:shrine_art=load(SHRINE)
	queue_redraw()
func draw_sector_lines()->void:
	for cell in pillars:
		var p:=point(Vector2(cell));var r:=tile*.37
		draw_circle(p,r,Color("#3f3443"));draw_arc(p,r,0,TAU,24,Color("#c9a76d"),maxf(1.2,tile*.035),true)
		draw_colored_polygon(PackedVector2Array([p+Vector2(-r*.55,-r*.55),p+Vector2(r*.55,-r*.55),p+Vector2(r*.35,r*.55),p+Vector2(-r*.35,r*.55)]),Color("#b3a397"))
