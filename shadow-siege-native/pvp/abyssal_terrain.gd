class_name SiegeAbyssalTerrain
extends SiegeSharedTerrain
const ABYSSAL_ART="res://assets/abyssal-convergence-painted.webp"
var pillars:Array[Vector2i]=[]
func setup_abyssal(b:SiegeAbyssalBattle)->void:
	extent=b.board_extent();shrine=Vector2(b.SHRINE)
	routes=[PackedVector2Array(b.path),PackedVector2Array(b.alternate_path)]
	pillars.clear()
	for p in b.blocked_cells:pillars.append(p)
	if art==null:art=load(ABYSSAL_ART)
	if portal==null:portal=load(PORTAL)
	if shrine_art==null:shrine_art=load(SHRINE)
	queue_redraw()
func draw_sector_lines()->void:
	# These markers represent the four real unbuildable cells, not fake roads.
	for cell in pillars:
		var at:=point(Vector2(cell));var w:=tile*.48
		draw_circle(at,w,Color("#15182c"))
		draw_colored_polygon(PackedVector2Array([at+Vector2(0,-w),at+Vector2(w*.65,0),at+Vector2(0,w*.65),at+Vector2(-w*.65,0)]),Color("#5366a3"))
		draw_line(at+Vector2(0,-w),at+Vector2(0,w*.65),Color("#cfb6ff"),maxf(1.2,tile*.04),true)
		draw_arc(at,w,0,TAU,28,Color("#ac96de"),maxf(1.2,tile*.025),true)
