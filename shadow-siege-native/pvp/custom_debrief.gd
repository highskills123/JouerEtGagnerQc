class_name SiegeCustomDebrief
extends CenterContainer
## Native presentation of an already resolved real local custom-game result.
## No score calculations, rewards, persistence or simulation here.
var headline:Label
var summary:Label
var detail:Label
var copy_button:Button
var copy_challenge_button:Button
var challenge_code:String=""
var result_text:String=""
func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);mouse_filter=Control.MOUSE_FILTER_IGNORE
func text(caption:String,points:int,ink:Color)->Label:
	var l:=Label.new();l.text=caption;l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;l.add_theme_font_size_override("font_size",points);l.add_theme_color_override("font_color",ink);l.mouse_filter=Control.MOUSE_FILTER_IGNORE;return l
func present(title:String,stats:String,extra:String,won:bool,art:Texture2D,challenge:String="")->void:
	for child in get_children():remove_child(child);child.queue_free()
	copy_challenge_button=null;challenge_code=challenge if not SiegeRuneChallengeCode.decode(challenge).is_empty() else ""
	var panel:=PanelContainer.new();panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.custom_minimum_size.x=clampf(size.x-34,280,560)
	var frame:=StyleBoxFlat.new();frame.bg_color=Color("#171125");frame.border_color=Color("#e2bd7a") if won else Color("#c37e91");frame.set_border_width_all(2);frame.set_corner_radius_all(15)
	frame.content_margin_left=12;frame.content_margin_right=12;frame.content_margin_top=10;frame.content_margin_bottom=14;panel.add_theme_stylebox_override("panel",frame);add_child(panel)
	var flow:=VBoxContainer.new();flow.add_theme_constant_override("separation",8);flow.mouse_filter=Control.MOUSE_FILTER_IGNORE;panel.add_child(flow)
	var banner:=TextureRect.new();banner.texture=art;banner.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;banner.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;banner.custom_minimum_size.y=98;banner.mouse_filter=Control.MOUSE_FILTER_IGNORE;banner.modulate=Color.WHITE if won else Color(.76,.65,.67);flow.add_child(banner)
	headline=text("VICTORY" if won else "DEFEAT",34,Color("#ffdda1") if won else Color("#ffb0ac"));flow.add_child(headline)
	flow.add_child(text(title,23,Color("#e9d9f0")))
	summary=text(stats,22,Color("#f5edd8"));flow.add_child(summary)
	detail=text(extra,18,Color("#b9d9e3"));flow.add_child(detail)
	result_text="SHADOW SIEGE • "+("VICTORY" if won else "DEFEAT")+"\n"+title+"\n"+stats+"\n"+extra
	var actions:Control=flow
	if not challenge_code.is_empty():
		flow.add_child(text("CHALLENGE • "+challenge_code,18,Color("#d1c6ff")))
		result_text+="\nChallenge "+challenge_code
		var row:=HBoxContainer.new();row.add_theme_constant_override("separation",8);flow.add_child(row);actions=row
	copy_button=Button.new();copy_button.text="COPY RESULT";copy_button.custom_minimum_size.y=38;copy_button.add_theme_font_size_override("font_size",17);copy_button.add_theme_color_override("font_color",Color("#ffdda1"))
	var box:=StyleBoxFlat.new();box.bg_color=Color("#382842");box.border_color=Color("#c8a878");box.set_border_width_all(1);box.set_corner_radius_all(8);copy_button.add_theme_stylebox_override("normal",box)
	copy_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	copy_button.pressed.connect(func():DisplayServer.clipboard_set(result_text);copy_button.text="COPIED");actions.add_child(copy_button)
	if not challenge_code.is_empty():
		copy_challenge_button=Button.new();copy_challenge_button.text="COPY CODE";copy_challenge_button.custom_minimum_size.y=38;copy_challenge_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		copy_challenge_button.add_theme_font_size_override("font_size",17);copy_challenge_button.add_theme_color_override("font_color",Color("#d1c6ff"));copy_challenge_button.add_theme_stylebox_override("normal",box)
		copy_challenge_button.pressed.connect(func():
			DisplayServer.clipboard_set(challenge_code);copy_challenge_button.text="CODE COPIED"
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_RUNE_CHALLENGE_COPIED ",challenge_code))
		actions.add_child(copy_challenge_button)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_CUSTOM_DEBRIEF ",title," ",won)
