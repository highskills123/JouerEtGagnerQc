class_name SiegeHeroDefenseTerrain
extends SiegeSharedTerrain
const ECHO_ART="res://assets/echo-gate-painted.webp"
func setup_echo(b:SiegeHeroDefenseBattle)->void:
	extent=b.board_extent();shrine=b.path[-1];routes=[PackedVector2Array(b.path)]
	if art==null:art=load(ECHO_ART)
	if portal==null:portal=load(PORTAL)
	if shrine_art==null:shrine_art=load(SHRINE)
	queue_redraw()
func draw_sector_lines()->void:pass
