class_name SiegeSoloHud
extends RefCounted
## Compact native solo mode resource card. Original shared campaign art,
## accessible numeric labels, and presentation of actual model values only.
const FRAME=preload("res://assets/battle-frame-ornate.webp")
const ICONS={"gold":preload("res://assets/hud-gold.svg"),"shrine":preload("res://assets/hud-shrine.svg"),"wave":preload("res://assets/hud-wave.svg")}
const COLORS={"gold":Color("#ffda88"),"shrine":Color("#8ee5c4"),"wave":Color("#c8b5ff")}
const ACTIONS={"build":preload("res://assets/actions/build-guardian.svg"),"spell":preload("res://assets/actions/spell-rune.svg"),"sell":preload("res://assets/actions/sell.svg"),"wave":preload("res://assets/actions/march.svg"),"pause":preload("res://assets/actions/pause.svg"),"speed":preload("res://assets/actions/speed.svg")}
static func action(control:Button,key:String,width:int=22,primary:bool=false)->void:
	control.icon=ACTIONS[key];control.expand_icon=true;control.icon_alignment=HORIZONTAL_ALIGNMENT_LEFT
	control.add_theme_constant_override("icon_max_width",width);control.add_theme_constant_override("h_separation",4)
	if primary:
		for mode in ["normal","hover","pressed"]:
			control.add_theme_stylebox_override(mode,ornate(Color("#fff1ce") if mode=="normal" else (Color.WHITE if mode=="hover" else Color("#ffda9f"))))
static func ornate(tint:Color=Color.WHITE)->StyleBoxTexture:
	var art:=StyleBoxTexture.new();art.texture=FRAME
	art.texture_margin_left=28;art.texture_margin_right=28;art.texture_margin_top=18;art.texture_margin_bottom=18
	art.content_margin_left=9;art.content_margin_right=9;art.content_margin_top=3;art.content_margin_bottom=3
	art.modulate_color=tint
	return art
static func card(parent:Control,key:String,title:String,compact:bool=false)->Dictionary:
	var panel:=PanelContainer.new();panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL;panel.custom_minimum_size.y=46 if compact else 68
	panel.add_theme_stylebox_override("panel",ornate(Color.WHITE.lerp(COLORS[key],.17)));parent.add_child(panel)
	var box:=VBoxContainer.new();box.add_theme_constant_override("separation",1);panel.add_child(box)
	var row:=HBoxContainer.new();row.size_flags_vertical=Control.SIZE_EXPAND_FILL;row.add_theme_constant_override("separation",4);box.add_child(row)
	var icon:=TextureRect.new();icon.texture=ICONS[key];icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size=Vector2(24,24) if compact else Vector2(28,28);icon.size_flags_vertical=Control.SIZE_SHRINK_CENTER;row.add_child(icon)
	var label:=Label.new();label.text=title;label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size",18 if compact else 19);label.add_theme_color_override("font_color",COLORS[key]);row.add_child(label)
	var result:Dictionary={"panel":panel,"icon":icon,"label":label}
	if key!="gold":
		var meter:=ProgressBar.new();meter.show_percentage=false;meter.custom_minimum_size.y=5;meter.max_value=1.0;meter.step=.001
		meter.mouse_filter=Control.MOUSE_FILTER_IGNORE
		for part in ["background","fill"]:
			var style:=StyleBoxFlat.new();style.bg_color=Color("#11101d") if part=="background" else COLORS[key];style.set_corner_radius_all(2);meter.add_theme_stylebox_override(part,style)
		box.add_child(meter);result.meter=meter
	else:
		var spacer:=Control.new();spacer.custom_minimum_size.y=5;spacer.mouse_filter=Control.MOUSE_FILTER_IGNORE;box.add_child(spacer)
	return result
static func meters(cards:Dictionary,battle:SiegeBattle)->void:
	if not cards.has_all(["shrine","wave"]) or battle==null:return
	var maximum:=maxi(1,battle.max_lives);var waves:=maxi(1,int(battle.map.waves))
	var cleared:=clampi(battle.wave-(1 if battle.phase in ["wave","lost"] else 0),0,waves)
	cards.shrine.meter.value=clampf(float(battle.lives)/maximum,0,1)
	cards.wave.meter.value=float(cleared)/waves
	var tint:=Color("#ff777f") if battle.lives*4<=maximum else COLORS.shrine
	var fill:StyleBoxFlat=cards.shrine.meter.get_theme_stylebox("fill");fill.bg_color=tint
	cards.shrine.label.add_theme_color_override("font_color",tint)
	cards.shrine.label.tooltip_text="%d/%d actual sanctuary life"%[battle.lives,maximum]
	cards.wave.label.tooltip_text="%d/%d waves cleared"%[cleared,waves]
