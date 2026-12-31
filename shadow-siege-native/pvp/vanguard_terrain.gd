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
func setup_vanguard(g:Dictionary)->void:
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
