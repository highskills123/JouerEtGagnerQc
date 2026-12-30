class_name SiegeGuardianTierFX
extends RefCounted
## One original scalable atlas draw per true guardian tier, in both native
## campaign and ranked arenas. Cosmetic-only: does not mutate the battle.
const ART:Texture2D=preload("res://assets/guardian-tier-seals.svg")
const ICON_SIZE:=Vector2(128,64)
static var icons:Dictionary={}
static func valid_level(value:Variant)->bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floorf(float(value)) and float(value)>=1.0 and float(value)<=5.0
static func atlas_region(value:Variant)->Rect2:
	return Rect2(Vector2(float(int(value)-1)*ICON_SIZE.x,0),ICON_SIZE) if valid_level(value) else Rect2()
static func seal_rect(center:Vector2,unit:float,value:Variant)->Rect2:
	if not valid_level(value) or not is_finite(unit) or unit<=0:return Rect2()
	# The same screen-cell anchor for every pose and every skin; level V
	# is readable but never takes the next build cell's touch area.
	var width:=clampf(unit*(.42 if int(value)==1 else .52),20.0,56.0)
	var extent:=Vector2(width,width*.5)
	return Rect2(center+Vector2(-extent.x*.5,unit*.33),extent)
static func draw_seal(canvas:CanvasItem,center:Vector2,unit:float,value:Variant)->void:
	var rect:=seal_rect(center,unit,value)
	if rect.size.x<=0:return
	canvas.draw_texture_rect_region(ART,rect,atlas_region(value))

static func badge_icon(level:Variant)->AtlasTexture:
	if not valid_level(level):return null
	var index:=int(level)
	if not icons.has(index):
		var icon:=AtlasTexture.new();icon.atlas=ART;icon.region=atlas_region(index);icon.filter_clip=true
		icons[index]=icon
	return icons[index]
static func upgrade_icon(current:Variant,cost:int)->AtlasTexture:
	if not valid_level(current):return null
	if cost>=0 and int(current)<5:return badge_icon(int(current)+1)
	if cost<0 and int(current)==5:return badge_icon(current)
	return null
static func configure_upgrade_button(button:Button)->void:
	button.expand_icon=true
	button.icon_alignment=HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_constant_override("icon_max_width",30)
static func update_upgrade_icon(button:Button,current:Variant,cost:int,active:bool)->void:
	var next:=upgrade_icon(current,cost) if active else null
	if button.icon!=next:
		button.icon=next
		if next is AtlasTexture and OS.is_debug_build() and OS.has_feature("android") and button.is_visible_in_tree():
			print("SS_NATIVE_GUARDIAN_UPGRADE_SEAL ",int(next.region.position.x/ICON_SIZE.x)+1," ",cost)
