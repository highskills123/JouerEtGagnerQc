class_name SiegeLegionTerrain
extends SiegeSharedTerrain
const CAMP_ART:String="res://assets/legion-camps-painted.webp"
func setup(g:Dictionary)->void:
	super(g);art=load(CAMP_ART);road_style_key="";landmark_style_key="";ensure_landmarks();queue_redraw()
func road_style_for(_path:String)->Dictionary:
	return {"material":ROAD_DEFAULT,"tint":Color(1.24,1.18,1.05),"rim":Color("#d8bb7b")}
func draw_sector_lines()->void:
	# Actual rectangles and pads are rendered by SiegeLegionArena.
	pass
