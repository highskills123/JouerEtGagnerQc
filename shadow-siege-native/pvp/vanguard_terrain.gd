class_name SiegeVanguardTerrain
extends SiegeSharedTerrain
## Distinct original emerald/bronze Vanguard fortress paintings.
const VANGUARD_GRAND_ART="res://assets/vanguard-grand-painted.webp"
const VANGUARD_DUEL_ART="res://assets/vanguard-duel-painted.webp"
const PORTRAIT_DUEL_ART="res://assets/vanguard-emerald-stair-painted.webp"
const FOUNDRY_DUEL_ART="res://assets/vanguard-obsidian-foundry-painted.webp"
static func art_for(n:int,variant:String="classic")->String:
	if n>1:return VANGUARD_GRAND_ART
	match variant:
		SiegeVanguardBoard.PORTRAIT_DUEL:return PORTRAIT_DUEL_ART
		SiegeVanguardBoard.FOUNDRY_DUEL:return FOUNDRY_DUEL_ART
	return VANGUARD_DUEL_ART
var foundry_vent_reported:bool=false
func setup_vanguard(g:Dictionary)->void:
	foundry_vent_reported=false
	super.setup(g)
	var path:=art_for(int(g.team_size),str(g.get("arena_variant","classic")))
	if art==null or art.resource_path!=path:art=load(path)
	road_style_key="";landmark_style_key="";ensure_landmarks();queue_redraw()
func road_style_for(art_path:String)->Dictionary:
	if art_path==FOUNDRY_DUEL_ART:return {"material":ROAD_EMBER,"tint":Color(1.30,1.18,1.03),"rim":Color("#efb26f")}
	if art_path in [VANGUARD_GRAND_ART,VANGUARD_DUEL_ART,PORTRAIT_DUEL_ART]:return {"material":ROAD_JADE,"tint":Color(1.33,1.28,1.04),"rim":Color("#d9ba83")}
	return super(art_path)
func landmark_theme_for(art_path:String)->String:
	return "ember" if art_path==FOUNDRY_DUEL_ART else super(art_path)
func draw_sector_lines()->void:
	for x in range(1,extent.x):
		var at:=board_rect.position.x+x*tile
		draw_line(Vector2(at,board_rect.position.y),Vector2(at,board_rect.end.y),Color(.86,.73,.57,.10),1.0)
	for y in range(1,extent.y):
		var at:=board_rect.position.y+y*tile
		draw_line(Vector2(board_rect.position.x,at),Vector2(board_rect.end.x,at),Color(.86,.73,.57,.10),1.0)

## Static gold-orange heat chevrons come from the same exact authoritative
## map cell list, never a painted approximation of the hazard.
func _draw()->void:
	super()
	if tile<=0 or art==null or art.resource_path!=FOUNDRY_DUEL_ART:return
	for cell in SiegeVanguardBoard.FOUNDRY_RUSH_CELLS:
		var center:=point(Vector2(cell));var size:=Vector2.ONE*tile*.69
		var box:=Rect2(center-size*.5,size)
		draw_rect(box,Color(.43,.14,.025,.56));draw_rect(box,Color("#ffbe67"),false,maxf(1.3,tile*.037))
		var direction:=Vector2.LEFT if cell.y==7 else Vector2.RIGHT
		var normal:=direction.orthogonal()
		for offset in [-.15,.13]:
			var tip:=center+direction*tile*float(offset)
			draw_polyline(PackedVector2Array([tip-direction*tile*.16+normal*tile*.16,tip,tip-direction*tile*.16-normal*tile*.16]),Color("#ffe0a0"),maxf(1.8,tile*.052),true)
	if OS.is_debug_build() and OS.has_feature("android") and is_visible_in_tree() and not foundry_vent_reported:
		foundry_vent_reported=true;print("SS_NATIVE_VANGUARD_FOUNDRY_VENTS ",SiegeVanguardBoard.FOUNDRY_RUSH_CELLS.size()," ",roundi(SiegeVanguardBoard.FOUNDRY_RUSH_FACTOR*100.0))
