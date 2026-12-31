class_name SiegeLegionTerrain
extends SiegeSharedTerrain
const CAMP_ART:String="res://assets/legion-camps-painted.webp"
const DUEL_ART:String="res://assets/legion-duel-painted.webp"
func setup(g:Dictionary)->void:
	super(g);art=load(DUEL_ART if int(g.get("team_size",4))==1 else CAMP_ART);road_style_key="";landmark_style_key="";ensure_landmarks();queue_redraw()
func road_style_for(_path:String)->Dictionary:
	return {"material":ROAD_DEFAULT,"tint":Color(1.24,1.18,1.05),"rim":Color("#d8bb7b")}
func draw_sector_lines()->void:
	# Actual rectangles and pads are rendered by SiegeLegionArena.
	pass
## This arena has TWO independent ground layers sharing one camera.
## The generic single-board letterbox pass covers the whole parent, so
## the second camp would paint over the first camp AND its fighters.
## Only draw a local border here; the arena owns one background.
func draw_battlefield_surround()->void:
	if board_rect.has_area():draw_rect(board_rect.grow(3.0),Color(.45,.32,.21,.84),false,2.0)
