extends Control
const DATA = preload("res://scripts/battle.gd")
const FIELD = preload("res://scripts/field.gd")
const CAMPAIGN = preload("res://scripts/campaign.gd")
var catalog:Dictionary
var campaign:SiegeCampaign
var realm_index:int=0
var battle:SiegeBattle
var field:Control
var hud:Label
var launch:Button
var mode:String="build"
var selected:Vector2i=Vector2i(-1,-1)
var paused:bool=false
var speed:float=1.0
var root_box:VBoxContainer
var roster:HBoxContainer
var title_label:Label

func _ready()->void:
	catalog=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	campaign=CAMPAIGN.new(catalog.maps.size())
	show_menu()

func clear_ui()->void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	root_box=VBoxContainer.new()
	root_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_box.add_theme_constant_override("separation",12)
	add_child(root_box)
func text_label(value:String,pixels:int=28)->Label:
	var l:=Label.new()
	l.text=value
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",pixels)
	l.add_theme_color_override("font_color",Color("#f9e5ca"))
	return l
func btn(parent:Control, label:String, action:Callable)->Button:
	var b:=Button.new()
	b.text=label
	b.custom_minimum_size=Vector2(0,72)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size",22)
	b.pressed.connect(action)
	parent.add_child(b)
	return b
func show_menu()->void:
	battle=null
	clear_ui()
	root_box.add_child(text_label("SHADOW SIEGE",54))
	root_box.add_child(text_label("ASCENSION",24))
	root_box.add_child(text_label("Native Godot vertical slice",22))
	root_box.add_child(text_label("Campaign · %d/%d realms · %d stars" % [campaign.unlocked,catalog.maps.size(),campaign.total_stars()],26))
	var next_realm:=campaign.unlocked-1
	btn(root_box,"PLAY • "+str(catalog.maps[next_realm].name),func(): start(next_realm))
	if not campaign.warning.is_empty():root_box.add_child(text_label(campaign.warning,20))
	btn(root_box,"BROWSE REALMS",show_realms)
	root_box.add_child(text_label("Free to play · cosmetics only",22))
func show_realms()->void:
	clear_ui()
	root_box.add_child(text_label("CAMPAIGN",40))
	btn(root_box,"← Home",show_menu)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root_box.add_child(scroll)
	var items:=VBoxContainer.new();items.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroll.add_child(items)
	for i in range(catalog.maps.size()):
		var idx:=i
		var m:Dictionary=catalog.maps[i]
		var available:=i<campaign.unlocked
		var state:="★ "+str(campaign.stars(i))+"/3" if available else "LOCKED"
		var b:=btn(items, str(i+1)+". "+m.name+" · "+str(m.waves)+" waves · "+state,func():start(idx))
		b.disabled=not available
func start(realm:int)->void:
	if realm<0 or realm>=campaign.unlocked:return
	realm_index=realm
	battle=DATA.new(catalog,realm)
	paused=false;speed=1.0;mode="build";selected=Vector2i(-1,-1)
	clear_ui()
	var head:=HBoxContainer.new();root_box.add_child(head)
	btn(head,"← Menu",confirm_leave)
	head.add_child(text_label(battle.map.name,26))
	hud=text_label("",24);root_box.add_child(hud)
	var controls:=HBoxContainer.new();root_box.add_child(controls)
	launch=btn(controls,"START WAVE",func():battle.begin_wave();update_hud())
	btn(controls,"Ⅱ / ▶",func():paused=not paused)
	btn(controls,"SPEED",func():speed=1.0 if speed>=3.0 else speed+1.0;update_hud())
	field=FIELD.new();field.battle=battle;field.size_flags_vertical=Control.SIZE_EXPAND_FILL;root_box.add_child(field)
	field.tile_chosen.connect(_tile)
	var scroll:=ScrollContainer.new();scroll.custom_minimum_size=Vector2(0,100);scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO;scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;root_box.add_child(scroll)
	roster=HBoxContainer.new();scroll.add_child(roster)
	for key in catalog.towers.keys():
		var kind:=str(key)
		var spec:Dictionary=catalog.towers[key]
		var b:=btn(roster,spec.name+"\n"+str(spec.cost)+" G",func():battle.selected_type=kind;mode="build";update_hud())
		b.custom_minimum_size=Vector2(180,84)
	var tools:=HBoxContainer.new();root_box.add_child(tools)
	btn(tools,"UPGRADE",func():battle.upgrade(selected);update_hud())
	btn(tools,"MOVE HERO",func():mode="move")
	btn(tools,"HERO SKILL",func():mode="skill")
	battle.changed.connect(update_hud)
	battle.battle_finished.connect(_battle_finished)
	title_label=text_label("Select a guardian and tap a tile.",22);root_box.add_child(title_label)
	update_hud()
func confirm_leave()->void:
	if not battle or battle.phase in ["won","lost"]:
		show_menu()
		return
	var prior_pause:=paused
	paused=true
	var dialog:=ConfirmationDialog.new()
	dialog.title="Leave this battle?"
	dialog.dialog_text="Current battle progress will be lost. Completed campaign stars stay saved."
	dialog.confirmed.connect(func():dialog.queue_free();show_menu())
	dialog.canceled.connect(func():paused=prior_pause;dialog.queue_free())
	add_child(dialog)
	dialog.popup_centered()
func _battle_finished(won:bool)->void:
	if won:
		var saved:=campaign.record_win(realm_index,battle.lives,battle.max_lives)
		title_label.text="VICTORY • "+str(campaign.stars(realm_index))+"/3 stars" if saved else "VICTORY • Progress not saved"
	else:
		title_label.text="DEFEAT • Try again"
func _tile(cell:Vector2i)->void:
	if not battle:return
	selected=cell
	field.selected_cell=cell
	if mode=="move":battle.move_hero(cell);mode="build"
	elif mode=="skill":battle.cast(cell);mode="build"
	else:battle.place(cell,battle.selected_type)
	update_hud()
func update_hud()->void:
	if not is_instance_valid(hud) or not battle:return
	hud.text="WAVE %d/%d  •  GOLD %d  •  SHRINE %d/%d  •  KO %d" % [battle.wave,battle.map.waves,battle.gold,battle.lives,battle.max_lives,battle.kills]
	launch.disabled=battle.phase!="build"
	launch.text="START WAVE "+str(battle.wave+1) if battle.phase=="build" else battle.phase.to_upper()
	if is_instance_valid(title_label) and battle.phase in ["build","wave"]:
		title_label.text="Selected: "+str(catalog.towers[battle.selected_type].name)+"  •  "+str(speed)+"×"
func _process(dt:float)->void:
	if battle and not paused:
		battle.step(minf(dt,0.1)*speed)
