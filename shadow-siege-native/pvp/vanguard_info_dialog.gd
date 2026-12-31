class_name SiegeVanguardInfoDialog
extends Control
## Full-screen native overlay for accepted information. No platform window,
## no cropped horizontal text, and always-visible touch actions.
signal custom_action(action_name:String)
signal closed
var title:String=""
var ok_button_text:String="CLOSE"
var dialog_text:String="":
	set(value):
		if dialog_text==value:return
		dialog_text=value
		if is_instance_valid(body):body.text=value
var card:PanelContainer
var heading:Label
var scroll:ScrollContainer
var body:Label
var actions:HBoxContainer
var okay:Button
var extra_buttons:Array[Button]=[]
var preferred:=Vector2(650,780)
var evidence_tag:String=""
var evidence_enabled:bool=false
func get_ok_button()->Button:return okay
func button_skin(primary:bool)->Button:
	var b:=Button.new()
	b.custom_minimum_size=Vector2(0,64)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size",21)
	b.add_theme_color_override("font_color",Color("#fff0d5"))
	for mode in ["normal","hover","pressed","focus"]:
		var style:=StyleBoxFlat.new()
		style.bg_color=Color("#50382a" if primary else "#292538")
		if mode=="hover":style.bg_color=style.bg_color.lightened(.11)
		if mode=="pressed":style.bg_color=style.bg_color.lightened(.22)
		style.border_color=Color("#e4bd81" if primary else "#967c9b")
		style.set_border_width_all(2);style.set_corner_radius_all(9)
		b.add_theme_stylebox_override(mode,style)
	return b
func add_button(caption:String,_right:bool,action_name:String)->Button:
	var b:=button_skin(false);b.text=caption
	b.pressed.connect(func():custom_action.emit(action_name))
	extra_buttons.append(b)
	if is_instance_valid(actions):actions.add_child(b)
	return b
func close()->void:
	hide();closed.emit()
func fit()->void:
	if not is_instance_valid(card):return
	var available:=size
	if available.x<32 or available.y<32:available=get_viewport_rect().size
	var width:=maxf(240.0,minf(preferred.x,available.x-32.0))
	var height:=maxf(220.0,minf(preferred.y,available.y-52.0))
	card.custom_minimum_size=Vector2(width,height)
	# Width/height are constrained by the viewport, not by the body string.
	scroll.custom_minimum_size=Vector2(0,maxf(100.0,height-192.0))
func popup_centered(requested:Vector2i=Vector2i(650,780))->void:
	preferred=Vector2(requested)
	if not is_instance_valid(card):build()
	heading.text=title;body.text=dialog_text;okay.text=ok_button_text
	show();fit();scroll.set_deferred("scroll_vertical",0)
	if evidence_enabled:report_scroll.call_deferred()
func report_scroll()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not visible or not evidence_enabled:return
	var bar:=scroll.get_v_scroll_bar()
	var from:=scroll.get_screen_transform()*(scroll.size*Vector2(.5,.80))
	var to:=scroll.get_screen_transform()*(scroll.size*Vector2(.5,.20))
	print("SS_NATIVE_VANGUARD_MODAL_SCROLL_WINDOW ",evidence_tag," ",roundi(from.x)," ",roundi(from.y)," ",roundi(to.x)," ",roundi(to.y)," ",maxi(0,roundi(bar.max_value-bar.page))," ",roundi(body.size.x)," ",roundi(scroll.size.x))
func build()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP;z_index=100
	var shade:=ColorRect.new();shade.color=Color(.025,.02,.055,.85);shade.mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(shade);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center:=CenterContainer.new();center.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(center);center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card=PanelContainer.new();card.mouse_filter=Control.MOUSE_FILTER_STOP;center.add_child(card)
	var frame:=StyleBoxFlat.new();frame.bg_color=Color("#181522");frame.border_color=Color("#cba979")
	frame.set_border_width_all(2);frame.set_corner_radius_all(16)
	frame.content_margin_left=20;frame.content_margin_right=20;frame.content_margin_top=18;frame.content_margin_bottom=18
	frame.shadow_color=Color(0,0,0,.65);frame.shadow_size=12
	card.add_theme_stylebox_override("panel",frame)
	var box:=VBoxContainer.new();box.add_theme_constant_override("separation",12);card.add_child(box)
	heading=Label.new();heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	heading.add_theme_font_size_override("font_size",27);heading.add_theme_color_override("font_color",Color("#f8dfaa"));box.add_child(heading)
	var line:=ColorRect.new();line.color=Color("#8d704a");line.custom_minimum_size.y=2;box.add_child(line)
	scroll=ScrollContainer.new();scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO;scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;scroll.follow_focus=false;box.add_child(scroll)
	body=Label.new();body.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT;body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.add_theme_font_size_override("font_size",20)
	body.add_theme_color_override("font_color",Color("#e8e0d7"));body.add_theme_constant_override("line_spacing",5)
	body.mouse_filter=Control.MOUSE_FILTER_IGNORE;scroll.add_child(body)
	scroll.get_v_scroll_bar().value_changed.connect(func(value):
		if visible and evidence_enabled:print("SS_NATIVE_VANGUARD_MODAL_SCROLL_VALUE ",evidence_tag," ",roundi(value)))
	var footer:=Label.new();footer.text="SWIPE TO READ  •  CLOSE TO RETURN";footer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size",14);footer.add_theme_color_override("font_color",Color("#b7a5c3"));box.add_child(footer)
	actions=HBoxContainer.new();actions.add_theme_constant_override("separation",12);box.add_child(actions)
	okay=button_skin(true);okay.pressed.connect(close);actions.add_child(okay)
	for b in extra_buttons:actions.add_child(b)
	resized.connect(fit)
func _unhandled_key_input(event:InputEvent)->void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled();close()
