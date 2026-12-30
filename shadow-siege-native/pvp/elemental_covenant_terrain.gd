class_name SiegeElementalCovenantTerrain
extends SiegeSharedTerrain
const COVENANT_ART="res://assets/elemental-covenant-painted.webp"
var pillars:Array[Vector2i]=[]
func setup_covenant(b:SiegeElementalCovenantBattle)->void:
	extent=b.board_extent();shrine=b.path[-1];routes=[PackedVector2Array(b.path),PackedVector2Array(b.alternate_path)]
	pillars.clear()
	for p in b.blocked_cells:pillars.append(p)
	if art==null:art=load(COVENANT_ART)
	if portal==null:portal=load(PORTAL)
	if shrine_art==null:shrine_art=load(SHRINE)
	queue_redraw()
func draw_sector_lines()->void:
	var inks:Array[Color]=[Color("#ffad75"),Color("#8feaff"),Color("#d6b3ff"),Color("#9cf1bc")]
	for cell in pillars:
		var p:=point(Vector2(cell));var index:=int(cell.x>extent.x/2.0)+2*int(cell.y>extent.y/2.0)
		var ink:=inks[clampi(index,0,3)];var r:=tile*.33
		draw_circle(p,r,Color("#253248"));draw_arc(p,r,0,TAU,24,Color(ink,.65),maxf(1.2,tile*.035),true)
		draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r*.7),p+Vector2(r*.45,0),p+Vector2(0,r*.55),p+Vector2(-r*.45,0)]),Color(ink,.76))
