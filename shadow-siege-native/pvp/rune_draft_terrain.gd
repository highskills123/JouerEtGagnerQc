class_name SiegeRuneDraftTerrain
extends SiegeSharedTerrain
const DRAFT_ART="res://assets/runeforge-draft-painted.webp"
const FUSION_ART="res://assets/runeforge-fusion-painted.webp"
const SPIRE_ART="res://assets/astral-spire-painted.webp"
func setup_draft(b:SiegeRuneDraftBattle)->void:
	art=load((SPIRE_ART if b.astral_spire else FUSION_ART) if b is SiegeRuneFusionBattle else DRAFT_ART)
	setup_route(b.board_extent(),PackedVector2Array(b.path))
func setup_route(board:Vector2i,route:PackedVector2Array)->void:
	extent=board;shrine=route[-1];routes=[route]
	if art==null:art=load(DRAFT_ART)
	if portal==null:portal=load(PORTAL)
	if shrine_art==null:shrine_art=load(SHRINE)
	queue_redraw()
func draw_sector_lines()->void:pass
