class_name SiegePreviewDialog
extends Control
# Portrait inspection uses the game's own logical viewport and palette,
# not a platform window with default gray chrome or an unconstrained height.
signal confirmed
signal canceled
var title:String=""
var ok_button_text:String="BACK"
var content:Control
var card:PanelContainer
var close_button:Button
var okay:Button
func set_content(value:Control)->void:
	content=value
func get_ok_button()->Button:return okay
func popup_centered()->void:
	if is_instance_valid(card):show();return
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	var shade:=ColorRect.new()
	shade.color=Color(.035,.024,.07,.86);shade.mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(shade);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var middle:=CenterContainer.new()
	middle.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(middle);middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card=PanelContainer.new()
	var frame:=StyleBoxFlat.new()
	frame.bg_color=Color("#171321");frame.border_color=Color("#cba979");frame.set_border_width_all(2)
	frame.set_corner_radius_all(17);frame.shadow_color=Color(0,0,0,.6);frame.shadow_size=12
	frame.content_margin_left=16;frame.content_margin_right=16;frame.content_margin_top=12;frame.content_margin_bottom=12
	card.add_theme_stylebox_override("panel",frame);card.mouse_filter=Control.MOUSE_FILTER_STOP
	middle.add_child(card)
	var box:=VBoxContainer.new();box.add_theme_constant_override("separation",12);card.add_child(box)
	var heading:=HBoxContainer.new();box.add_child(heading)
	var name_label:=Label.new()
	name_label.text=title;name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	name_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;name_label.add_theme_font_size_override("font_size",27)
	name_label.add_theme_color_override("font_color",Color("#f9e5ca"));heading.add_child(name_label)
	close_button=Button.new();close_button.text="×";close_button.custom_minimum_size=Vector2(50,50)
	close_button.add_theme_font_size_override("font_size",26);close_button.pressed.connect(func():canceled.emit());heading.add_child(close_button)
	if is_instance_valid(content):box.add_child(content)
	okay=Button.new();okay.text=ok_button_text;okay.custom_minimum_size=Vector2(0,64)
	okay.add_theme_font_size_override("font_size",22);okay.pressed.connect(func():confirmed.emit());box.add_child(okay)
	show()
