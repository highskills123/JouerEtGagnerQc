class_name SiegeVanguardTerrain
extends SiegeSharedTerrain
## Use existing original project fortress art provisionally. Geometry is
## the actual Vanguard map; dedicated artwork can replace it separately.
func setup_vanguard(g:Dictionary)->void:
	super.setup(g)
	var path:=GRAND_ECONOMY_ART if int(g.team_size)>1 else ECONOMY_ART
	if art==null or art.resource_path!=path:art=load(path)
	road_style_key="";landmark_style_key="";ensure_landmarks();queue_redraw()
func draw_sector_lines()->void:
	for x in range(1,extent.x):
		var at:=board_rect.position.x+x*tile
		draw_line(Vector2(at,board_rect.position.y),Vector2(at,board_rect.end.y),Color(.86,.73,.57,.10),1.0)
	for y in range(1,extent.y):
		var at:=board_rect.position.y+y*tile
		draw_line(Vector2(board_rect.position.x,at),Vector2(board_rect.end.x,at),Color(.86,.73,.57,.10),1.0)
