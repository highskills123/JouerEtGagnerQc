class_name SiegeRuneDraftTerrain
extends SiegeSharedTerrain
const DRAFT_ART="res://assets/runeforge-draft-painted.webp"
func setup_draft(b:SiegeRuneDraftBattle)->void:
	extent=b.board_extent();shrine=b.path[-1];routes=[PackedVector2Array(b.path)]
	if art==null:art=load(DRAFT_ART)
	if portal==null:portal=load(PORTAL)
	if shrine_art==null:shrine_art=load(SHRINE)
	queue_redraw()
func draw_sector_lines()->void:pass
