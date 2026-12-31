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
var warrior_portrait:Texture2D
var warrior_portrait_view:TextureRect
var warrior_portrait_border:PanelContainer
var scroll:ScrollContainer
var body:Label
var actions:HBoxContainer
var okay:Button
var extra_buttons:Array[Button]=[]
var squad_body:VBoxContainer
var squad_cards:Array[PanelContainer]=[]
var squad_summary:Label
var squad_card_texts:Array[Label]=[]
var squad_state_texts:Array[Label]=[]
var squad_key:String=""
var preferred:=Vector2(650,780)
var evidence_tag:String=""
var evidence_enabled:bool=false
# In Legion, Android delivers a system Back notification to the root as
# well as a ui_cancel key. Only the owner should close the modal there.
var owner_handles_android_back:bool=false
func squad_label(value:String,font_size:int,color:Color)->Label:
	var node:=Label.new();node.text=value;node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	node.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	node.add_theme_font_size_override("font_size",font_size);node.add_theme_color_override("font_color",color)
	node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return node
## Render all allied gates in compact native game cards rather than a long
## text list. The accepted textual summary is retained for exact verification.
func set_squad_view(frame:Dictionary,offline:bool)->void:
	var rows:=SiegeVanguardSquadGuide.rows(frame)
	if rows.is_empty():return
	if not is_instance_valid(card):build()
	var key:=SiegeVanguardSquadGuide.text(frame,offline)
	if key==squad_key:return
	squad_key=key;dialog_text=key;body.hide()
	if not is_instance_valid(squad_body):
		squad_body=VBoxContainer.new();squad_body.add_theme_constant_override("separation",10)
		squad_body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroll.add_child(squad_body)
		squad_summary=squad_label("",20,Color("#e9d9b8"));squad_body.add_child(squad_summary)
	squad_summary.text="SHARED SHRINE  %d/%d   •   WAVE %d/6   •   %s"%[int(frame.lives),int(frame.max_lives),int(frame.wave),str(frame.phase).to_upper()]
	for node in squad_cards:squad_body.remove_child(node);node.queue_free()
	squad_cards.clear();squad_card_texts.clear();squad_state_texts.clear()
	for row in rows:
		var gate:=int(row.seat)+1
		var identity:="YOU" if row.own else (("AI %d" if offline else "PLAYER %d")%gate)
		var state:="FORFEITED" if row.forfeited else ("FINISHED" if frame.finished else ("FIGHTING" if frame.phase=="wave" else ("READY" if row.ready else "PREPARING")))
		var accent:=Color("#d8b878") if row.own else Color("#75c7bf")
		if row.forfeited:accent=Color("#d98888")
		var panel:=PanelContainer.new();panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var style:=StyleBoxFlat.new();style.bg_color=Color("#231e2d");style.border_color=accent.darkened(.12)
		style.set_corner_radius_all(10);style.set_border_width_all(1);style.border_width_left=5
		style.content_margin_left=12;style.content_margin_right=12;style.content_margin_top=8;style.content_margin_bottom=8
		panel.add_theme_stylebox_override("panel",style);squad_body.add_child(panel);squad_cards.append(panel)
		var card_rows:=VBoxContainer.new();card_rows.add_theme_constant_override("separation",3);panel.add_child(card_rows)
		var top:=HBoxContainer.new();card_rows.add_child(top)
		var gate_label:=squad_label("GATE %d  •  %s"%[gate,identity],19,accent);top.add_child(gate_label)
		var status_color:=Color("#e9c780") if state=="PREPARING" else (Color("#f0a4a4") if state=="FORFEITED" else Color("#9be0cc"))
		var state_label:=squad_label(state,17,status_color);state_label.custom_minimum_size.x=112;state_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT;state_label.size_flags_horizontal=Control.SIZE_SHRINK_END;top.add_child(state_label);squad_state_texts.append(state_label)
		var stats_label:=squad_label("WARRIORS %d/%d   •   FOES %d   •   RAIDS %d"%[int(row.alive),int(row.total),int(row.active),int(row.raiders)],18,Color("#e4e0e9"));card_rows.add_child(stats_label);squad_card_texts.append(stats_label)
		var queued:=squad_label("BASE QUEUED %d"%int(row.queued),16,Color("#ae9dbf"));card_rows.add_child(queued)
	var footer:=squad_label("Base queued excludes hidden rival purchases. Focus a gate below.",15,Color("#b9a9bf"))
	# Reuse a single explanatory footer across updates.
	for node in squad_body.get_children():
		if node.name=="SquadExplanation":squad_body.remove_child(node);node.queue_free()
	footer.name="SquadExplanation";squad_body.add_child(footer)
## Optional portrait header for the dedicated warrior inspector. Other
## dialogs retain their existing exact layout.
func set_warrior_portrait(texture:Texture2D)->void:
	warrior_portrait=texture
	if is_instance_valid(warrior_portrait_view):warrior_portrait_view.texture=texture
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
	scroll.custom_minimum_size=Vector2(0,maxf(100.0,height-192.0-(54.0 if is_instance_valid(warrior_portrait_view) else 0.0)))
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
	print("SS_NATIVE_VANGUARD_MODAL_SCROLL_WINDOW ",evidence_tag," ",roundi(from.x)," ",roundi(from.y)," ",roundi(to.x)," ",roundi(to.y)," ",maxi(0,roundi(bar.max_value-bar.page))," ",roundi(squad_body.size.x if is_instance_valid(squad_body) else body.size.x)," ",roundi(scroll.size.x))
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
	var heading_parent:Control=box
	if warrior_portrait!=null:
		var heading_row:=HBoxContainer.new();heading_row.add_theme_constant_override("separation",14);box.add_child(heading_row);heading_parent=heading_row
		warrior_portrait_border=PanelContainer.new();warrior_portrait_border.custom_minimum_size=Vector2(84,84);heading_row.add_child(warrior_portrait_border)
		var portrait_style:=StyleBoxFlat.new();portrait_style.bg_color=Color("#342b40");portrait_style.border_color=Color("#e4bd81");portrait_style.set_border_width_all(2);portrait_style.set_corner_radius_all(10)
		portrait_style.content_margin_left=3;portrait_style.content_margin_right=3;portrait_style.content_margin_top=3;portrait_style.content_margin_bottom=3
		warrior_portrait_border.add_theme_stylebox_override("panel",portrait_style)
		warrior_portrait_view=TextureRect.new();warrior_portrait_view.custom_minimum_size=Vector2(76,76);warrior_portrait_view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;warrior_portrait_view.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;warrior_portrait_view.texture=warrior_portrait;warrior_portrait_view.mouse_filter=Control.MOUSE_FILTER_IGNORE;warrior_portrait_border.add_child(warrior_portrait_view)
	heading=Label.new();heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;heading.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading.add_theme_font_size_override("font_size",27);heading.add_theme_color_override("font_color",Color("#f8dfaa"));heading_parent.add_child(heading)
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
func cancel_key(android:bool)->bool:
	if not visible:return false
	if not (android and owner_handles_android_back):close()
	return true
func _unhandled_key_input(event:InputEvent)->void:
	if event.is_action_pressed("ui_cancel") and cancel_key(OS.has_feature("android")):
		get_viewport().set_input_as_handled()
