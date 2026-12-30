class_name SiegeHeroDefenseTerrain
extends SiegeSharedTerrain
const ECHO_ART="res://assets/echo-gate-painted.webp"
func setup_echo(b:SiegeHeroDefenseBattle)->void:
	setup_echo_route(b.board_extent(),PackedVector2Array(b.path))
func setup_echo_route(board_extent:Vector2i,route:PackedVector2Array)->void:
	extent=board_extent;shrine=route[-1];routes=[route]
	if art==null:art=load(ECHO_ART)
	if portal==null:portal=load(PORTAL)
	if shrine_art==null:shrine_art=load(SHRINE)
	queue_redraw()
func draw_sector_lines()->void:pass
