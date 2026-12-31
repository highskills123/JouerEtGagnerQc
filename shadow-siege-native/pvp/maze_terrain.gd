class_name SiegeMazeTerrain
extends SiegeSharedTerrain
## Original autumnal maze floor. Actual stone pillars and all roads are
## drawn at simulation coordinates rather than painted into the art.
const MAZE_ART="res://assets/labyrinth-bastion-painted.webp"
const HEROIC_ART="res://assets/heroic-labyrinth-painted.webp"
const CATACOMBS_ART="res://assets/verdant-catacombs-painted.webp"
const CATACOMBS_PILLAR_ART="res://assets/catacombs-barricade-painted.webp"
const PILLAR="res://assets/obstacle-rock.webp"
var pillars:Array[Vector2i]=[]
var pillar_art:Texture2D
var catacombs:bool=false
var reported_catacombs_pillars:String=""
func setup_maze(b:SiegeMazeBattle)->void:
	extent=b.board_extent();shrine=Vector2(b.maze_shrine);catacombs=b.maze_catacombs
	routes=[PackedVector2Array(b.path)]
	pillars.clear()
	for cell in b.maze_blocks:pillars.append(cell)
	var art_path:=CATACOMBS_ART if catacombs else (HEROIC_ART if b.maze_heroic else MAZE_ART)
	if art==null or art.resource_path!=art_path:art=load(art_path)
	if portal==null:portal=load(PORTAL)
	if shrine_art==null:shrine_art=load(SHRINE)
	var pillar_path:=CATACOMBS_PILLAR_ART if catacombs else PILLAR
	if pillar_art==null or pillar_art.resource_path!=pillar_path:pillar_art=load(pillar_path)
	queue_redraw()
func draw_sector_lines()->void:
	# No team territories in Maze TD; a faint real tile grid lets players
	# understand exactly where their construction can redirect the path.
	for x in range(1,extent.x):
		var at:=board_rect.position.x+x*tile
		draw_line(Vector2(at,board_rect.position.y),Vector2(at,board_rect.end.y),Color(.76,.81,.68,.10),1.0)
	for y in range(1,extent.y):
		var at:=board_rect.position.y+y*tile
		draw_line(Vector2(board_rect.position.x,at),Vector2(board_rect.end.x,at),Color(.76,.81,.68,.10),1.0)
func _draw()->void:
	super()
	if tile<=0:return
	for cell in pillars:
		var at:=point(Vector2(cell));draw_centered(pillar_art,at,tile*(1.20 if catacombs else 1.08))
		draw_rect(Rect2(at-Vector2.ONE*tile*.44,Vector2.ONE*tile*.88),Color(.85,.68,.43,.55),false,maxf(1.0,tile*.025))
	if catacombs and pillar_art!=null and OS.is_debug_build() and OS.has_feature("android") and is_visible_in_tree():
		var key:="%s %d %d %d"%[pillar_art.resource_path,pillar_art.get_width(),pillar_art.get_height(),pillars.size()]
		if key!=reported_catacombs_pillars:reported_catacombs_pillars=key;print("SS_NATIVE_MAZE_CATACOMBS_PILLARS_DRAW ",key)
