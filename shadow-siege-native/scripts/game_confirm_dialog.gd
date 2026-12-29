class_name SiegeConfirmDialog
extends Control
## Game-native confirmation: one bounded surface, no platform window chrome.
signal confirmed
signal canceled
var title:String=""
var dialog_text:String=""
var ok_button_text:String="CONFIRM"
var cancel_button_text:String="CANCEL"
var card:PanelContainer
var okay:Button
var cancel:Button
var resolved:bool=false
func get_ok_button()->Button:return okay
func get_cancel_button()->Button:return cancel

func resolve(accept:bool)->void:
	if resolved:return
	resolved=true
	if accept:confirmed.emit()
	else:canceled.emit()

func choice(label:String,primary:bool)->Button:
	var button:=Button.new()
	button.text=label
	button.custom_minimum_size=Vector2(0,72)
	button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size",22)
	button.add_theme_color_override("font_color",Color("#ffe7bc" if primary else "#e5d9f1"))
	for state in ["normal","hover","pressed"]:
		var style:=StyleBoxFlat.new()
		style.bg_color=Color("#452c30" if primary else "#272038")
		if state=="hover":style.bg_color=style.bg_color.lightened(.13)
		if state=="pressed":style.bg_color=style.bg_color.lightened(.25)
		style.border_color=Color("#d6a96f" if primary else "#927aaf")
		style.set_border_width_all(2)
		style.set_corner_radius_all(12)
		button.add_theme_stylebox_override(state,style)
	return button

func popup_centered()->void:
	if is_instance_valid(card):show();return
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	var shade:=ColorRect.new()
	shade.color=Color(.035,.024,.07,.77)
	shade.mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(shade);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var middle:=CenterContainer.new()
	middle.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(middle);middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card=PanelContainer.new()
	card.custom_minimum_size.x=minf(592.0,maxf(280.0,get_viewport_rect().size.x-48.0))
	card.mouse_filter=Control.MOUSE_FILTER_STOP
	var frame:=StyleBoxFlat.new()
	frame.bg_color=Color("#191323");frame.border_color=Color("#cba979")
	frame.set_border_width_all(2);frame.set_corner_radius_all(18)
	frame.shadow_color=Color(0,0,0,.7);frame.shadow_size=14
	frame.content_margin_left=24;frame.content_margin_right=24
	frame.content_margin_top=22;frame.content_margin_bottom=22
	card.add_theme_stylebox_override("panel",frame);middle.add_child(card)
	var box:=VBoxContainer.new();box.add_theme_constant_override("separation",18);card.add_child(box)
	var heading:=Label.new();heading.text=title
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	heading.add_theme_font_size_override("font_size",28)
	heading.add_theme_color_override("font_color",Color("#f9e5ca"));box.add_child(heading)
	var line:=ColorRect.new();line.color=Color("#96764d");line.custom_minimum_size.y=2;box.add_child(line)
	var message:=Label.new();message.text=dialog_text
	message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	message.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	message.add_theme_font_size_override("font_size",22)
	message.add_theme_color_override("font_color",Color("#dcd1e7"));box.add_child(message)
	var actions:=HBoxContainer.new();actions.add_theme_constant_override("separation",12);box.add_child(actions)
	cancel=choice(cancel_button_text,false);okay=choice(ok_button_text,true)
	actions.add_child(cancel);actions.add_child(okay)
	cancel.pressed.connect(func():resolve(false));okay.pressed.connect(func():resolve(true))
	cancel.focus_neighbor_right=cancel.get_path_to(okay);okay.focus_neighbor_left=okay.get_path_to(cancel)
	cancel.focus_next=cancel.get_path_to(okay);cancel.focus_previous=cancel.get_path_to(okay)
	okay.focus_next=okay.get_path_to(cancel);okay.focus_previous=okay.get_path_to(cancel)
	show();cancel.grab_focus()
func _unhandled_key_input(event:InputEvent)->void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		resolve(false)
