class_name SiegeCustomJournal
extends Control
## Personal custom-game journal and separate checksummed backup UI.
## No global ladder or campaign/online identity fields.
signal back_requested
var store:SiegeCustomRecords
var catalog:Dictionary={}
var layout:VBoxContainer
var backup_open:bool=false
var backup_text:TextEdit
var status_label:Label
var confirm:ConfirmationDialog
var pending_backup:String=""
var row_labels:Array[Label]=[]
var backup_button:Button
var restore_button:Button
var copy_button:Button
var paste_button:Button
func setup(data:Dictionary,path:String="user://custom-games-records-v1.json")->void:
	catalog=data;store=SiegeCustomRecords.new(path)
func _ready()->void:
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	if store==null:store=SiegeCustomRecords.new()
	show_records()
func label(caption:String,size_px:int=22)->Label:
	var l:=Label.new();l.text=caption;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.add_theme_font_size_override("font_size",size_px);l.add_theme_color_override("font_color",Color("#f1e2c9"));return l
func frame(bg:Color,border:Color)->StyleBoxFlat:
	var s:=StyleBoxFlat.new();s.bg_color=bg;s.border_color=border;s.set_border_width_all(1);s.set_corner_radius_all(9);s.content_margin_left=10;s.content_margin_right=10;s.content_margin_top=8;s.content_margin_bottom=8;return s
func button(parent:Control,caption:String,action:Callable)->Button:
	var b:=Button.new();b.text=caption;b.custom_minimum_size.y=56;b.size_flags_horizontal=Control.SIZE_EXPAND_FILL;b.add_theme_font_size_override("font_size",20)
	b.add_theme_stylebox_override("normal",frame(Color("#2b263c"),Color("#b6a078")))
	b.add_theme_stylebox_override("pressed",frame(Color("#493a45"),Color("#f4d497")))
	b.pressed.connect(action);parent.add_child(b);return b
func clear()->void:
	if is_instance_valid(layout):remove_child(layout);layout.queue_free()
	layout=VBoxContainer.new();layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);layout.add_theme_constant_override("separation",9);add_child(layout)
func header(title:String)->void:
	var row:=HBoxContainer.new();layout.add_child(row);button(row,"‹ BACK",request_back).size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var text:=label(title,28);text.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(text)
func caption(id:String)->String:
	match id:
		"shared:2":return "SHARED SIEGE • 2v2"
		"shared:4":return "SHARED SIEGE • 4v4"
		"shared:grand:4":return "GRAND CONVERGENCE • 4v4"
		"shared:marathon:4":return "GRAND MARATHON • 4v4"
		"wars:2":return "TOWER WARS • 2v2"
		"wars:4":return "TOWER WARS • 4v4"
		"wars:economy:2":return "EMBER EXCHANGE • 2v2"
		"wars:economy:4":return "EMBER EXCHANGE • 4v4"
		"wars:economy:grand:4":return "GRAND EMBER EXCHANGE • 4v4"
		"maze":return "MAZE TD • LABYRINTH BASTION"
		"maze:heroic":return "MAZE TD • HEROIC LABYRINTH"
		"maze:catacombs:story":return "VERDANT CATACOMBS • STORY"
		"maze:catacombs:heroic":return "VERDANT CATACOMBS • HEROIC"
	var parts:=id.split(":")
	if parts.size()==4 and parts[0]=="legion" and parts[1]=="duel":return "LEGION DUEL • %s • %s WAVES"%[str(parts[2]).to_upper(),parts[3]]
	if parts.size()==3 and parts[0]=="legion":return "LEGION CAMPS • %s • %s WAVES"%[str(parts[1]).to_upper(),parts[2]]
	if parts.size()==3 and parts[0]=="draft" and parts[1]=="daily":return "RUNE DRAFT DAILY • "+str(parts[2]).to_upper()
	if parts.size()==2 and parts[0]=="draft":return "RUNE DRAFT • "+str(parts[1]).to_upper()
	if parts.size()==2 and parts[0]=="fusion":return "RUNE FUSION • "+str(parts[1]).to_upper()
	if parts.size()==3 and parts[0]=="fusion" and parts[1]=="spire":return "ASTRAL SPIRE • "+str(parts[2]).to_upper()
	if id=="vanguard:1:obsidian-foundry:veteran":return "VANGUARD • OBSIDIAN FOUNDRY 1v1 • VETERAN"
	if id=="vanguard:1:obsidian-foundry":return "VANGUARD • OBSIDIAN FOUNDRY 1v1"
	if id=="vanguard:1:emerald-stair:veteran":return "VANGUARD • EMERALD STAIR 1v1 • VETERAN"
	if parts.size()==3 and parts[0]=="vanguard" and parts[2]=="veteran":return "VANGUARD • %dv%d • VETERAN"%[int(parts[1]),int(parts[1])]
	if id=="vanguard:1:emerald-stair":return "VANGUARD • EMERALD STAIR 1v1"
	if parts.size()==2 and parts[0]=="vanguard":return "VANGUARD CLASH • %dv%d"%[int(parts[1]),int(parts[1])]
	if parts.size()==2 and parts[0]=="crossroads":return "SWITCHBACK SIEGE • "+str(parts[1]).to_upper()
	if parts.size()==2 and parts[0]=="covenant":return "ELEMENTAL COVENANT • "+str(parts[1]).to_upper()
	if parts.size()==2 and parts[0]=="crown":return "CROWNBREAKER • "+str(parts[1]).to_upper()
	if parts.size()==2 and parts[0]=="abyss":return "ABYSSAL ENDLESS • "+str(parts[1]).to_upper()
	if parts.size()==3 and parts[0]=="coop":return "CO-OP HERO DEFENSE • "+str(parts[1])+" HEROES • "+str(parts[2]).to_upper()
	if parts.size()==3 and catalog.get("heroes",{}).has(parts[2]):return "HERO DEFENSE • "+str(catalog.heroes[parts[2]].name).to_upper()+" • "+str(parts[1]).to_upper()
	return id
func show_records()->void:
	backup_open=false;clear();header("PERSONAL BESTS")
	layout.add_child(label("Custom Games • Offline achievements only",19))
	status_label=label(store.warning,18);if_warning()
	var scroll:=ScrollContainer.new();scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layout.add_child(scroll)
	var rows:=VBoxContainer.new();rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL;rows.add_theme_constant_override("separation",8);scroll.add_child(rows)
	row_labels.clear()
	for id in SiegeCustomRecords.KEYS:
		var record:=store.get_record(id)
		if int(record.plays)<=0:continue
		var panel:=PanelContainer.new();panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL;panel.add_theme_stylebox_override("panel",frame(Color("#282239"),Color("#766990")));rows.add_child(panel)
		var content:=VBoxContainer.new();panel.add_child(content)
		var title:=label(caption(id),21);title.add_theme_color_override("font_color",Color("#f3cc92"));content.add_child(title)
		var desc:="%d played • %d wins • %d draws\nBest: %d/%d waves • %d shrine • %d KOs"%[int(record.plays),int(record.wins),int(record.draws),int(record.best_waves),SiegeCustomRecords.max_waves(id),int(record.best_lives),int(record.best_kills)]
		if id.begins_with("covenant:"):desc+="\nMost links: %d"%int(record.best_links)
		if id.begins_with("fusion:"):desc+="\nMost fusions: %d"%int(record.best_fusions)
		if id.begins_with("crossroads:"):desc+="\nMost route switches: %d"%int(record.best_switches)
		if id.begins_with("draft:daily:"):desc+="\nUTC seed %d"%int(record.daily_seed)
		if id.begins_with("abyss:"):
			desc="%d runs • Endless personal best\n%d cleared waves • %d shrine • %d KOs"%[int(record.plays),int(record.best_waves),int(record.best_lives),int(record.best_kills)]
		if int(record.best_route)>0:desc+=" • Maze %d cells"%int(record.best_route)
		if int(record.best_level)>0:desc+=" • Level %d"%int(record.best_level)
		if int(record.fastest_full_win_ticks)>0:desc+="\nFastest full win %.1fs"%(float(record.fastest_full_win_ticks)/30.0)
		var stats:=label(desc,18);rows.add_theme_constant_override("separation",7);content.add_child(stats);row_labels.append(stats)
		if OS.is_debug_build() and OS.has_feature("android") and str(id).begins_with("fusion:"):
			report_visible_fusion_record.call_deferred(id,stats)
		if OS.is_debug_build() and OS.has_feature("android") and str(id).begins_with("crossroads:"):report_visible_crossroads_record.call_deferred(id,stats)
	if row_labels.is_empty():rows.add_child(label("Complete a real custom game to earn your first personal result.",22))
	backup_button=button(layout,"CUSTOM RECORD BACKUP / RESTORE",show_backup)
func report_visible_fusion_record(id:String,stats:Label)->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not is_instance_valid(stats) or not stats.is_visible_in_tree() or not get_viewport_rect().encloses(stats.get_global_rect()):return
	var record:=store.get_record(id)
	if stats.text.contains("Best: %d/8 waves"%int(record.best_waves)) and stats.text.contains("Most fusions: %d"%int(record.best_fusions)):
		print("SS_NATIVE_FUSION_JOURNAL_VISIBLE ",id," ",int(record.best_waves)," ",int(record.best_fusions)," ",int(record.wins))
func report_visible_crossroads_record(id:String,stats:Label)->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not is_instance_valid(stats) or not stats.is_visible_in_tree() or not get_viewport_rect().encloses(stats.get_global_rect()):return
	var record:=store.get_record(id)
	if stats.text.contains("Best: %d/8 waves"%int(record.best_waves)) and stats.text.contains("Most route switches: %d"%int(record.best_switches)):
		print("SS_NATIVE_CROSSROADS_JOURNAL_VISIBLE ",id," ",int(record.best_waves)," ",int(record.best_switches)," ",int(record.wins))
func if_warning()->void:
	if not status_label.text.is_empty():status_label.add_theme_color_override("font_color",Color("#f0bc9c"))
	layout.add_child(status_label);status_label.visible=not status_label.text.is_empty()
func show_backup()->void:
	backup_open=true;clear();header("CUSTOM RECORD BACKUP")
	layout.add_child(label("Separate offline records only. The campaign, ranked accounts and previous training records are not included.",20))
	backup_text=TextEdit.new();backup_text.size_flags_vertical=Control.SIZE_EXPAND_FILL;backup_text.custom_minimum_size.y=220;backup_text.add_theme_font_size_override("font_size",17);backup_text.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	backup_text.text=store.export_backup();layout.add_child(backup_text)
	var row:=HBoxContainer.new();layout.add_child(row)
	copy_button=button(row,"COPY EXPORT",func():
		var text:=store.export_backup()
		if not text.is_empty():DisplayServer.clipboard_set(text);status_label.text="Custom record export copied.";status_label.show())
	copy_button.disabled=store.export_backup().is_empty()
	paste_button=button(row,"PASTE",func():backup_text.text=DisplayServer.clipboard_get())
	restore_button=button(layout,"VALIDATE AND RESTORE",restore)
	status_label=label(store.warning,18);layout.add_child(status_label)
func restore()->void:
	backup_text.release_focus();DisplayServer.virtual_keyboard_hide()
	var result:=store.import_backup(backup_text.text,false)
	if result.get("ok",false):
		status_label.text="Custom records already match." if result.reason=="unchanged" else "Custom records restored.";return
	if result.reason=="replace_confirmation":
		if is_instance_valid(confirm):return
		pending_backup=backup_text.text
		confirm=ConfirmationDialog.new();confirm.title="Replace personal custom records?"
		confirm.dialog_text="This replaces existing offline custom-game records only. Your campaign and online rankings stay intact."
		add_child(confirm)
		confirm.confirmed.connect(func():
			var r:=store.import_backup(pending_backup,true)
			status_label.text="Custom records restored." if r.get("ok",false) else "Restore refused; local records preserved."
			pending_backup="";confirm.queue_free();confirm=null)
		confirm.canceled.connect(func():pending_backup="";confirm.queue_free();confirm=null;status_label.text="Restore cancelled; local records preserved.")
		confirm.popup_centered()
	else:status_label.text="Invalid backup or unreadable local record. Nothing changed."
func request_back()->void:
	if is_instance_valid(confirm):confirm.hide();confirm.canceled.emit();return
	if backup_open:show_records()
	else:back_requested.emit()
