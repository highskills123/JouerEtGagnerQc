class_name SiegeRuneDraftTerrain
extends SiegeSharedTerrain
const DRAFT_ART="res://assets/runeforge-draft-painted.webp"
const FUSION_ART="res://assets/runeforge-fusion-painted.webp"
const SPIRE_ART="res://assets/astral-spire-painted.webp"
var rune_pads:Dictionary={}
func setup_draft(b:SiegeRuneDraftBattle)->void:
	art=load((SPIRE_ART if b.astral_spire else FUSION_ART) if b is SiegeRuneFusionBattle else DRAFT_ART)
	rune_pads.clear()
	if b is SiegeRuneFusionBattle and b.astral_spire:
		for cell in SiegeRuneFusionBattle.SPIRE_RANGE_PADS:rune_pads[cell]=b.spire_pad_kind(cell)
		for cell in SiegeRuneFusionBattle.SPIRE_SWIFT_PADS:rune_pads[cell]=b.spire_pad_kind(cell)
	setup_route(b.board_extent(),PackedVector2Array(b.path))
func setup_route(board:Vector2i,route:PackedVector2Array)->void:
	extent=board;shrine=route[-1];routes=[route]
	if art==null:art=load(DRAFT_ART)
	if portal==null:portal=load(PORTAL)
	if shrine_art==null:shrine_art=load(SHRINE)
	queue_redraw()
func draw_sector_lines()->void:pass

func _draw()->void:
	super()
	if tile<=0:return
	for cell in rune_pads:
		var p:=point(Vector2(cell));var reach:bool=rune_pads[cell]=="range"
		var tint:=Color("#74f1e5") if reach else Color("#e2b6ff")
		var radius:=tile*.32
		draw_circle(p,radius,Color(tint,.12))
		draw_arc(p,radius,0,TAU,28,Color(tint,.76),maxf(1.4,tile*.035),true)
		if reach:
			for i in range(4):
				var dir:=Vector2.from_angle(float(i)*TAU/4.0)
				draw_line(p+dir*radius*.46,p+dir*radius*.98,Color(tint,.9),maxf(1.3,tile*.04),true)
			draw_circle(p,radius*.18,tint)
		else:
			# Original stylized hourglass mark, not letters or fake props.
			var h:=radius*.60;var w:=radius*.38
			draw_polyline(PackedVector2Array([p+Vector2(-w,-h),p+Vector2(w,-h),p+Vector2(-w,h),p+Vector2(w,h),p+Vector2(-w,-h)]),tint,maxf(1.3,tile*.04),true)
