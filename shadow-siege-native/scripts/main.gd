extends Control
const DATA = preload("res://scripts/battle.gd")
const COMBAT_AUDIO=preload("res://scripts/combat_audio.gd")
const FIELD = preload("res://scripts/field.gd")
const BATTLE_OVERVIEW = preload("res://scripts/battle_overview.gd")
const MASTERY_BACKUP=preload("res://scripts/mastery_backup.gd")
const MASTERY_BASELINE_PATH:="user://mastery-import-v1.json"
const CAMPAIGN = preload("res://scripts/campaign.gd")
const CHECKPOINT=preload("res://scripts/battle_checkpoint.gd")
const TEST_STORE = preload("res://scripts/test_store.gd")
const SURVIVAL_RECORD = preload("res://scripts/survival_record.gd")
const TRAINING = preload("res://scripts/training.gd")
const DAILY_RECORD=preload("res://scripts/daily_record.gd")
const HERO_ART = preload("res://assets/ss-dawnwatch-keyart.webp")
const GUARDIAN_ART = preload("res://assets/td-guardian-atlas.svg")
const PAINTED_BLADE=preload("res://assets/blade-guardian-painted.webp")
const PAINTED_BLADE_EMBER=preload("res://assets/blade-guardian-ember.webp")
const PAINTED_FROST=preload("res://assets/frost-mage-painted.webp")
const PAINTED_SPIRIT=preload("res://assets/spirit-archer-painted.webp")
const PAINTED_SPIRIT_MOON=preload("res://assets/spirit-moon-draw-0.webp")
const PAINTED_EMBER_WITCH=preload("res://assets/ember-witch-painted.webp")
const PAINTED_PRISM=preload("res://assets/prism-scribe-hd.webp")
const PAINTED_ETCHER=preload("res://assets/etcher-hd-0.webp")
const PAINTED_QUILL=preload("res://assets/runic-quill-hd-0.webp")
const PAINTED_SEAL_MONK=preload("res://assets/seal-monk-hd-0.webp")
const PAINTED_TIDE=preload("res://assets/tide-hd-0.webp")
const PAINTED_THUNDER=preload("res://assets/thunder-hd-0.webp")
const PAINTED_GLACIER=preload("res://assets/glacier-swing-0.webp")
const SKIN_ORNAMENT = preload("res://assets/skin-ornaments.svg")
const ORNAMENT_TILE:int=256
const ORNAMENT_IDS=["ember","moon","lotus","royal","frostspire","solar"]
const HERO_ATLAS = preload("res://assets/td-hero-atlas.svg")
const PAINTED_AKIRA=preload("res://assets/akira-painted.webp")
const PAINTED_AKIRA_EMBER=preload("res://assets/akira-ember.webp")
const PAINTED_AKIRA_MOON=preload("res://assets/akira-moonlight.webp")
const PAINTED_AKIRA_SOLAR=preload("res://assets/akira-solar.webp")
const PAINTED_YUKI=preload("res://assets/yuki-painted.webp")
const PAINTED_REN=preload("res://assets/ren-hd-0.webp")
const PAINTED_SORA=preload("res://assets/sora-hd-0.webp")
const PAINTED_AIKO=preload("res://assets/aiko-hd-0.webp")
const PAINTED_MIRA=preload("res://assets/mira-hd-0.webp")
const PAINTED_HANA=preload("res://assets/hana-hd-0.webp")
var ranked_lobby:SiegeRankedLobby
var shared_lobby:SiegeSharedLobby
var maze_lobby:SiegeMazeLobby
var crossroads_lobby:SiegeCrossroadsLobby
var vanguard_lobby:SiegeVanguardLobby
var legion_lobby:SiegeLegionLobby
var hero_defense_lobby:SiegeHeroDefenseLobby
var coop_hero_lobby:SiegeCoopHeroLobby
var rune_draft_lobby:SiegeRuneDraftLobby
var abyssal_lobby:SiegeAbyssalLobby
var crownbreaker_lobby:SiegeCrownbreakerLobby
var elemental_lobby:SiegeElementalCovenantLobby
var custom_journal:SiegeCustomJournal
var custom_games_open:bool=false
var custom_mode_cards:Array[Button]=[]
var custom_filter_buttons:Dictionary={}
var custom_filter:String="ALL"
var custom_feature:PanelContainer
var custom_feature_art:TextureRect
var custom_feature_title:Label
var custom_feature_detail:Label
var catalog:Dictionary
var chosen_hero:String="akira"
var chosen_difficulty:String="normal"
var visual_quality:String="cinematic"
var sound_enabled:bool=true
var sound_volume:float=0.65
var sound_slider:HSlider
var sound_option:Button
var combat_audio:Node
var effects_option:Button
const ADVENTURE_PREFS="user://adventure-preferences-v1.json"
var difficulty_button:Button
var adventure_difficulty_buttons:Dictionary={}
var adventure_difficulty_detail:Label
var hero_buttons:Dictionary={}
var hero_spotlight:TextureRect
var hero_spotlight_name:Label
var hero_spotlight_stats:Label
var hero_spotlight_skill:Label
var hero_spotlight_panel:PanelContainer
var hero_spotlight_button:Button
var hero_art_dialog:SiegePreviewDialog
var hero_art_image:TextureRect
var hero_art_attack:Button
var hero_art_move:Button
var hero_art_timer:Timer
var hero_art_frames:Array[Texture2D]=[]
var hero_art_index:int=0
var hero_art_kind:String=""
var hero_art_skin:String=""
var hero_art_mode:String=""

var collection_buttons:Dictionary={}
var collection_ornaments:Dictionary={}
var skin_slot:String="hero"
var preview_guardian:String="blade"
var preview_hero:String=""
var collection_preview_next:Button
var collection_preview_prev:Button
var collection_preview_label:Label
var collection_previews:Dictionary={}
var skin_detail_art:TextureRect
var skin_detail_status:Label
var skin_detail_equip:Button
var skin_detail_back:Button
var test_store:RefCounted
var test_store_button:Button
var demo_start:Button
var demo_complete:Button
var demo_cancel:Button
var demo_buy:Button
var demo_try:Button
var sandbox_preview:bool=false
var demo_status:Label
var demo_ticket:int=0
var campaign:SiegeCampaign
var checkpoint:SiegeBattleCheckpoint
var replace_dialog:SiegeConfirmDialog
var battle_checkpoint_saved:bool=false
var realm_index:int=0
var training:bool=false
var training_journal:SiegeTraining
var storm_journal:SiegeTraining
var oracle_journal:SiegeTraining
var oracle_trial:bool=false
var sphinx_journal:SiegeTraining
var sphinx_trial:bool=false
var crossroads_journal:SiegeTraining
var rift_journal:SiegeTraining
var rift_trial:bool=false
var forbidden_archive_trial:bool=false
var forbidden_archive_journal:SiegeTraining
var crossroads_trial:bool=false
var ranked_practice:bool=false
var moonbridge_practice:bool=false
var thunderforge_practice:bool=false
var clockwork_practice:bool=false
var emberglass_journal:SiegeTraining
var emberglass_trial:bool=false
var frostspire_journal:SiegeTraining
var frostspire_trial:bool=false
var hourglass_journal:SiegeTraining
var hourglass_trial:bool=false
var ink_journal:SiegeTraining
var ink_trial:bool=false
var archive_journal:SiegeTraining
var archive_trial:bool=false
var rune_journal:SiegeTraining
var rune_trial:bool=false
var opal_journal:SiegeTraining
var opal_trial:bool=false
var clockwork_journal:SiegeTraining
var clockwork_trial:bool=false
var astral_journal:SiegeTraining
var astral_trial:bool=false
var moonwatch_journal:SiegeTraining
var moonwatch_trial:bool=false
var mist_journal:SiegeTraining
var mist_trial:bool=false
var mirror_journal:SiegeTraining
var mirror_trial:bool=false
var jade_journal:SiegeTraining
var jade_trial:bool=false
var storm_trial:bool=false
var training_saved:bool=false
var battle:SiegeBattle
var field:Control
var field_view:Control
var wave_reward_toast:PanelContainer
var wave_reward_label:Label
var wave_reward_tween:Tween
var boss_danger_edge:TextureRect
var spell_edge:TextureRect
var spell_edge_tween:Tween
var battle_overview:Control
var zoom_button:Button
var hud:HBoxContainer
var hud_values:Dictionary={}
var hud_meters:Dictionary={}
var hud_icons:Dictionary={}
const HUD_ART={"WAVE":preload("res://assets/hud-wave.svg"),"GOLD":preload("res://assets/hud-gold.svg"),"SHRINE":preload("res://assets/hud-shrine.svg"),"KO":preload("res://assets/hud-ko.svg")}
var battle_menu_button:Button
var launch:Button
var scout_button:Button
var scout_dialog:SiegePreviewDialog
var scout_cards:Dictionary={}
var scout_lane_cards:Array[Dictionary]=[]
const ENEMY_ART=preload("res://assets/td-enemy-atlas.svg")
const PAINTED_SHADOW=preload("res://assets/shadow-painted.webp")
const PAINTED_ONI=preload("res://assets/oni-walk-0.webp")
const PAINTED_SENTINEL=preload("res://assets/sentinel-walk-0.webp")
const PAINTED_MATRIARCH=preload("res://assets/astral-matriarch-painted.webp")
const PAINTED_VOID_LORD=preload("res://assets/void-lord-painted.webp")
const PAINTED_ARCHIVIST=preload("res://assets/archivist-hd-0.webp")
const PAINTED_RIME_DRAGON=preload("res://assets/rime-dragon-painted.webp")
const PAINTED_MONARCH=preload("res://assets/monarch-painted.webp")
var mode:String="build"
var selected:Vector2i=Vector2i(-1,-1)
var terrain_hud_marker:String=""
var interval_hud_marker:String=""
var shield_hud_marker:String=""
# Combat advances at a bounded 30 Hz, independently of rendering.
# At 4 FPS a normal frame can still repay its 250 ms of simulation.
const COMBAT_TICK:=1.0/30.0
const COMBAT_MAX_FRAME:=0.25
const COMBAT_MAX_STEPS:=24
var combat_clock_remainder:float=0.0
var combat_last_tick_usec:int=0
var combat_frame_advancing:bool=false
var combat_hud_pending:bool=false
var paused:bool=false
var speed:float=1.0
var root_box:VBoxContainer
var roster_scroll:ScrollContainer
var roster_previous:Button
var roster_next:Button
var roster_touch_index:int=-1
var roster_touch_start:Vector2
var roster_scroll_start:int=0
var roster_dragged:bool=false
var roster_touch_candidate:Button
var roster:HBoxContainer
var roster_buttons:Dictionary={}
var roster_filter:String="all"
var roster_filter_key:String=""
var active_roster_kind:String=""
var speed_button:Button
var roster_filter_button:Button
var roster_toggle_button:Button
var roster_collapsed:bool=false
var roster_saved_scroll:int=0
const CONTROL_GUARDIANS=["frost","gale","tide","rift","dial","obsidian","flame","phoenix"]
var title_label:Label
var result_overlay:ColorRect
var result_next:Button
var result_retry:Button
var result_home:Button
var result_stars:Label
var result_summary:Label
var result_realm_art:TextureRect
var result_hero_art:TextureRect
var result_copy:Button
var result_share_text:String=""
var result_unlocks:Label
var frame_margin:=14.0
var home_logo:TextureRect
var portrait_art:TextureRect
var home_play:Button
var home_modes:Button
var home_armory:Button
var home_options:Button
var home_backup:Button
var home_browse:Button
var home_guardians:Button
var realm_buttons:Dictionary={}
var enemy_guide_button:Button
var enemy_search:LineEdit
var enemy_count:Label
var enemy_guide_cards:Dictionary={}
var enemy_preview_dialog:SiegePreviewDialog
var enemy_preview_art:TextureRect
var enemy_preview_stats:Label
var enemy_preview_tip:Label
var enemy_preview_motion:Button
var enemy_preview_timer:Timer
var enemy_preview_frames:Array[Texture2D]=[]
var enemy_preview_frame:int=0
var enemy_preview_kind:String=""
var enemy_filter_buttons:Dictionary={}
var enemy_filter:String="all"
var guardian_search:LineEdit
var guardian_count:Label
var guardian_guide_cards:Dictionary={}
var guardian_inspect_buttons:Dictionary={}
var guardian_preview_dialog:SiegePreviewDialog
var guardian_preview_art:TextureRect
var guardian_preview_unlock:Label
var guardian_preview_stats:Label
var guardian_preview_tip:Label
var guardian_preview_kind:String=""
var guardian_preview_skin:String=""
var guardian_preview_motion:Button
var guardian_preview_timer:Timer
var guardian_preview_frames:Array[Texture2D]=[]
var guardian_preview_frame:int=0
var home_collection:Button
var home_training:Array[Button]=[]
var home_training_hall:Button
var home_goal:Label
var home_guardian_goal:Label
var training_hall_buttons:Dictionary={}
var daily_trial_button:Button
var daily_trial_id:int=-1
var daily_record:RefCounted
var daily_run_day:int=-1
var daily_run_trial:int=-1
var daily_status:Label
var daily_result_copy:Button
var daily_share_text:String=""
var training_filter_buttons:Dictionary={}
var training_filter:String="all"
var training_find_button:Button
var training_search:LineEdit
var training_scroll:ScrollContainer
var training_touch_index:int=-1
var training_touch_start:Vector2
var training_scroll_start:int
var training_dragged:bool=false
var training_touch_candidate:Button
var training_empty:Label
var home_survival:Button
var home_crossroads:Button
var mode_extras_button:Button
var mode_extras_open:bool=false
var mode_extra_nodes:Array[Control]=[]
var mode_primary_cards:Array[Button]=[]
var survival_mode:bool=false
var guided_opening:bool=false
var opening_coach_report:String=""
var move_button:Button
var survival_record:RefCounted
var pause_button:Button
var upgrade_button:Button
var build_action_hint:Label
var priority_button:Button
var sell_button:Button
var sell_dialog:SiegeConfirmDialog
var skill_button:Button
var skill_meter:ProgressBar
var tower_info:Label
var boss_label:Label
var boss_portrait:TextureRect
var introduced_boss_id:int=-1
var charge_cue_boss_id:int=-1
var charge_cue_active:bool=false
var boss_intro_until:float=0.0
var boss_meter_row:HBoxContainer
var boss_mirror_ward:HBoxContainer
var boss_mirror_segments:Array[ProgressBar]=[]
var boss_mirror_reported:int=-1
var boss_special_meter_mode:String=""
var boss_jade_meter_reported:bool=false
var boss_health_meter:ProgressBar
var boss_charge_meter:ProgressBar
var boss_meter_drawn:=false
var backup_text:TextEdit
var backup_notice:Label
var battle_backup_text:TextEdit
var battle_backup_notice:Label
var battle_backup_button:Button
var mastery_baseline_warning:String=""
var mastery_backup_button:Button
var mastery_backup_text:TextEdit
var mastery_backup_notice:Label
var mastery_copy_button:Button
var mastery_restore_button:Button

func _ready()->void:
	catalog=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	load_adventure_preferences()
	combat_audio=COMBAT_AUDIO.new();add_child(combat_audio);combat_audio.set_enabled(sound_enabled);combat_audio.set_volume(sound_volume)
	campaign=CAMPAIGN.new(catalog.maps.size())
	checkpoint=CHECKPOINT.new()
	training_journal=TRAINING.new()
	daily_record=DAILY_RECORD.new()
	survival_record=SURVIVAL_RECORD.new()
	test_store=TEST_STORE.new()
	storm_journal=TRAINING.new("user://storm-training-v1.json")
	jade_journal=TRAINING.new("user://jade-training-v1.json")
	mirror_journal=TRAINING.new("user://mirror-training-v1.json")
	mist_journal=TRAINING.new("user://mist-training-v1.json")
	moonwatch_journal=TRAINING.new("user://moonwatch-training-v1.json")
	astral_journal=TRAINING.new("user://astral-training-v1.json")
	clockwork_journal=TRAINING.new("user://clockwork-training-v1.json")
	opal_journal=TRAINING.new("user://opal-training-v1.json")
	rune_journal=TRAINING.new("user://rune-training-v1.json")
	archive_journal=TRAINING.new("user://archive-training-v1.json")
	ink_journal=TRAINING.new("user://ink-training-v1.json")
	hourglass_journal=TRAINING.new("user://hourglass-training-v1.json")
	oracle_journal=TRAINING.new("user://oracle-training-v1.json")
	sphinx_journal=TRAINING.new("user://sphinx-training-v1.json")
	crossroads_journal=TRAINING.new("user://crossroads-training-v1.json")
	rift_journal=TRAINING.new("user://rift-training-v1.json")
	forbidden_archive_journal=TRAINING.new("user://forbidden-archive-training-v1.json")
	emberglass_journal=TRAINING.new("user://emberglass-training-v1.json")
	frostspire_journal=TRAINING.new("user://frostspire-training-v1.json")
	load_mastery_baseline()
	theme=make_game_theme()
	show_menu()
	if OS.is_debug_build() and OS.has_feature("android"):report_atlas_pixels.call_deferred()

func decode_mastery(text:String)->Dictionary:
	return MASTERY_BACKUP.decode(text,training_catalog().map(func(row):return int(row[0])),daily_rotation_catalog().map(func(row):return int(row[0])))
func export_mastery()->String:
	if not mastery_baseline_warning.is_empty():return ""
	var record:=MASTERY_BACKUP.snapshot(training_catalog(),daily_record,survival_record)
	if record.is_empty():return ""
	var text:=JSON.stringify(record)
	return text if not decode_mastery(text).is_empty() else ""
# One atomic imported baseline, never nineteen independent writes.
# Existing actual journal files always take precedence on later starts,
# so every new win durably advances from the transferred baseline.
func apply_mastery_baseline(pack:Dictionary)->void:
	for row in training_catalog():
		var key:=str(int(row[0]))
		var journal:RefCounted=row[3]
		if not FileAccess.file_exists(journal.file_path) and journal.warning.is_empty() and pack.trials.has(key):
			journal.clears=int(pack.trials[key].clears);journal.perfect=int(pack.trials[key].perfect)
	if not FileAccess.file_exists(daily_record.file_path) and daily_record.warning.is_empty():
		daily_record.days=pack.days.duplicate(true)
	if not FileAccess.file_exists(survival_record.file_path) and survival_record.warning.is_empty():
		survival_record.best=int(pack.survival)
func load_mastery_baseline()->void:
	if not FileAccess.file_exists(MASTERY_BASELINE_PATH):return
	var f:=FileAccess.open(MASTERY_BASELINE_PATH,FileAccess.READ)
	if not f or f.get_length()>MASTERY_BACKUP.MAX_BYTES:
		mastery_baseline_warning="Imported mastery unreadable; preserved.";return
	var pack:=decode_mastery(f.get_as_text());f.close()
	if pack.is_empty() or not MASTERY_BACKUP.has_progress(pack):
		mastery_baseline_warning="Imported mastery unreadable; preserved.";return
	apply_mastery_baseline(pack)
func import_mastery(text:String)->String:
	if FileAccess.file_exists(MASTERY_BASELINE_PATH) or FileAccess.file_exists(MASTERY_BASELINE_PATH+".tmp"):
		return "Existing mastery preserved. Restore only into a fresh installation."
	var snapshot:=MASTERY_BACKUP.snapshot(training_catalog(),daily_record,survival_record)
	if snapshot.is_empty() or MASTERY_BACKUP.has_progress(snapshot):
		return "Existing mastery preserved. Restore only into a fresh installation."
	for row in training_catalog():
		if FileAccess.file_exists(row[3].file_path):return "Existing mastery preserved. Restore only into a fresh installation."
	if FileAccess.file_exists(daily_record.file_path) or FileAccess.file_exists(survival_record.file_path):
		return "Existing mastery preserved. Restore only into a fresh installation."
	var pack:=decode_mastery(text)
	if pack.is_empty() or not MASTERY_BACKUP.has_progress(pack):return "Invalid or empty mastery backup; existing data preserved."
	var tmp:=MASTERY_BASELINE_PATH+".tmp"
	var f:=FileAccess.open(tmp,FileAccess.WRITE)
	if not f:return "Mastery save unavailable; existing data preserved."
	f.store_string(JSON.stringify(pack));f.flush()
	var err:=f.get_error();f.close()
	if (err!=OK or FileAccess.file_exists(MASTERY_BASELINE_PATH) or DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(MASTERY_BASELINE_PATH))!=OK):
		if FileAccess.file_exists(tmp):DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
		return "Mastery save unavailable; existing data preserved."
	apply_mastery_baseline(pack)
	return ""
func load_adventure_preferences()->void:
	if not FileAccess.file_exists(ADVENTURE_PREFS):return
	var f:=FileAccess.open(ADVENTURE_PREFS,FileAccess.READ)
	if not f or f.get_length()>4096:return
	var raw=JSON.parse_string(f.get_as_text())
	if not raw is Dictionary or raw.get("schema",0)!=1:return
	var hero=raw.get("hero","")
	var mode_id=raw.get("difficulty","")
	var fx_mode=raw.get("visual_quality","cinematic")
	var saved_sound=raw.get("sound_enabled",true)
	if saved_sound is bool:sound_enabled=saved_sound
	var saved_volume=raw.get("sound_volume",0.65)
	if saved_volume is float or saved_volume is int:sound_volume=clampf(float(saved_volume),0.0,1.0)
	if fx_mode is String and fx_mode in ["cinematic","balanced"]:visual_quality=fx_mode
	if hero is String and catalog.heroes.has(hero):chosen_hero=hero
	if mode_id is String and catalog.difficulties.has(mode_id):chosen_difficulty=mode_id
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ADVENTURE_PREFS ",chosen_hero," ",chosen_difficulty)
func save_adventure_preferences()->void:
	var f:=FileAccess.open(ADVENTURE_PREFS+".tmp",FileAccess.WRITE)
	if not f:return
	f.store_string(JSON.stringify({"schema":1,"hero":chosen_hero,"difficulty":chosen_difficulty,"visual_quality":visual_quality,"sound_enabled":sound_enabled,"sound_volume":sound_volume}))
	f.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(ADVENTURE_PREFS+".tmp"),ProjectSettings.globalize_path(ADVENTURE_PREFS))

func report_atlas_pixels()->void:
	var count:=0
	var row_count:=0
	for name in ["hero","guardian","enemy"]:
		var atlas:Texture2D=load("res://assets/td-"+name+"-atlas.svg")
		var img:=atlas.get_image()
		if img.is_compressed():img.decompress()
		for y in range(img.get_height()/64):
			for x in range(img.get_width()/64):
				var cell:=img.get_region(Rect2i(x*64,y*64,64,64))
				if cell.get_used_rect().has_area():
					count+=1
					if x==0:row_count+=1
	print("SS_NATIVE_ATLAS_PIXELS ",count," ",row_count)
	var ornaments:=SKIN_ORNAMENT.get_image()
	if ornaments.is_compressed():ornaments.decompress()
	var hashes:Dictionary={}
	for i in range(ORNAMENT_IDS.size()):
		var layer:=ornaments.get_region(Rect2i(0,i*ORNAMENT_TILE,ORNAMENT_TILE,ORNAMENT_TILE))
		if layer.get_used_rect().has_area():hashes[hash(layer.get_data())]=true
	print("SS_NATIVE_ORNAMENT_PIXELS ",hashes.size())
func make_style(fill:Color,border:Color,radius:int=14)->StyleBoxFlat:
	var style:=StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=border
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.content_margin_left=12
	style.content_margin_right=12
	return style
func guardian_role_color(kind:String)->Color:
	match str(catalog.roles.get(kind,"damage")):
		"control":return Color("#80d9ef")
		"support":return Color("#9de9b5")
		_:return Color("#f0a466")
func guardian_card_frame(kind:String,state:String)->StyleBoxFlat:
	var accent:=guardian_role_color(kind)
	var fill:=Color("#181b29").lerp(accent,0.10)
	var border:=accent.darkened(0.48)
	if state=="pressed":
		fill=Color("#342b25").lerp(accent,0.15)
		border=Color("#ffe09a")
	elif state=="hover":border=accent.lightened(0.18)
	elif state=="disabled":
		fill=Color("#12141e");border=Color("#414450")
	var frame:=make_style(fill,border,9)
	frame.border_width_top=4
	frame.border_width_bottom=2
	frame.content_margin_left=8
	frame.content_margin_right=8
	frame.content_margin_top=6
	frame.content_margin_bottom=6
	frame.shadow_color=Color(0,0,0,0.42)
	frame.shadow_size=5
	frame.shadow_offset=Vector2(0,3)
	return frame
const BATTLE_FRAME_ORNATE=preload("res://assets/battle-frame-ornate.webp")
func ornate_battle_frame(tint:Color=Color.WHITE)->StyleBoxTexture:
	var style:=StyleBoxTexture.new()
	style.texture=BATTLE_FRAME_ORNATE
	style.texture_margin_left=28
	style.texture_margin_right=28
	style.texture_margin_top=18
	style.texture_margin_bottom=18
	style.content_margin_left=9
	style.content_margin_right=9
	style.content_margin_top=3
	style.content_margin_bottom=3
	style.modulate_color=tint
	return style
const ACTION_ART={
	"march":preload("res://assets/actions/march.svg"),"pause":preload("res://assets/actions/pause.svg"),
	"speed":preload("res://assets/actions/speed.svg"),"scout":preload("res://assets/actions/scout.svg"),
	"move":preload("res://assets/actions/move.svg"),"upgrade":preload("res://assets/actions/upgrade.svg"),
	"target":preload("res://assets/actions/target.svg"),"sell":preload("res://assets/actions/sell.svg")
}
func battle_action_icon(button:Button,kind:String,font_size:int=18)->void:
	button.icon=ACTION_ART[kind]
	button.expand_icon=false
	button.icon_alignment=HORIZONTAL_ALIGNMENT_LEFT
	button.vertical_icon_alignment=VERTICAL_ALIGNMENT_CENTER
	button.add_theme_constant_override("icon_max_width",22)
	button.add_theme_constant_override("h_separation",5)
	button.add_theme_font_size_override("font_size",font_size)
func style_battle_control(button:Button)->void:
	button.add_theme_stylebox_override("normal",ornate_battle_frame())
	button.add_theme_stylebox_override("hover",ornate_battle_frame(Color(1.13,1.08,1.0)))
	button.add_theme_stylebox_override("pressed",ornate_battle_frame(Color(1.28,1.16,0.87)))
	button.add_theme_stylebox_override("disabled",ornate_battle_frame(Color(0.56,0.58,0.65)))
func make_game_theme()->Theme:
	var t:=Theme.new()
	t.set_color("font_color","Button",Color("#fff0d2"))
	t.set_color("font_pressed_color","Button",Color("#ffffff"))
	t.set_color("font_disabled_color","Button",Color("#9d91aa"))
	t.set_stylebox("normal","Button",make_style(Color("#29223e"),Color("#816ca0")))
	t.set_stylebox("hover","Button",make_style(Color("#473453"),Color("#e6ba7b")))
	t.set_stylebox("pressed","Button",make_style(Color("#6b3c63"),Color("#f7d59e")))
	t.set_stylebox("disabled","Button",make_style(Color("#1a1728"),Color("#37314d")))
	t.set_stylebox("focus","Button",make_style(Color(0,0,0,0),Color("#eccc94")))
	return t

func clear_ui()->void:
	ranked_lobby=null;shared_lobby=null;maze_lobby=null;crossroads_lobby=null;vanguard_lobby=null;legion_lobby=null;hero_defense_lobby=null;coop_hero_lobby=null;rune_draft_lobby=null;abyssal_lobby=null;crownbreaker_lobby=null;elemental_lobby=null;custom_journal=null;custom_games_open=false
	custom_mode_cards.clear();custom_filter_buttons.clear();custom_filter="ALL";custom_feature=null;custom_feature_art=null;custom_feature_title=null;custom_feature_detail=null
	training_touch_index=-1;training_touch_candidate=null
	result_overlay=null
	result_next=null
	result_copy=null
	result_share_text=""
	daily_share_text="";daily_result_copy=null
	for child in get_children():
		if child==combat_audio:continue
		remove_child(child)
		child.queue_free()
	root_box=VBoxContainer.new()
	root_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_box.offset_left=frame_margin
	root_box.offset_right=-frame_margin
	root_box.offset_top=frame_margin
	root_box.offset_bottom=-frame_margin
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
func guardian_portrait(id:String,skin:String="default")->Texture2D:
	if id=="blade":return PAINTED_BLADE_EMBER if skin=="ember" else PAINTED_BLADE
	if id=="frost":return PAINTED_FROST
	if id=="spirit":return PAINTED_SPIRIT_MOON if skin=="moon" else PAINTED_SPIRIT
	if id=="glacier":return PAINTED_GLACIER
	if id=="flame":return PAINTED_EMBER_WITCH
	if id=="prism":return PAINTED_PRISM
	if id=="etcher":return PAINTED_ETCHER
	if id=="quill":return PAINTED_QUILL
	if id=="exorcist":return PAINTED_SEAL_MONK
	if id=="tide":return PAINTED_TIDE
	if id=="thunder":return PAINTED_THUNDER
	var a:=AtlasTexture.new()
	a.atlas=GUARDIAN_ART
	a.region=Rect2(0,catalog.guardianRows.find(id)*64,64,64)
	return a
func hero_portrait(id:String,skin:String="default")->Texture2D:
	if id=="akira":
		if skin=="solar":return PAINTED_AKIRA_SOLAR
		if skin=="ember":return PAINTED_AKIRA_EMBER
		return PAINTED_AKIRA_MOON if skin=="moon" else PAINTED_AKIRA
	if id=="yuki":return PAINTED_YUKI
	if id=="ren":return PAINTED_REN
	if id=="sora":return PAINTED_SORA
	if id=="aiko":return PAINTED_AIKO
	if id=="mira":return PAINTED_MIRA
	if id=="hana":return PAINTED_HANA
	var a:=AtlasTexture.new()
	a.atlas=HERO_ATLAS
	a.region=Rect2(0,catalog.heroRows.find(id)*64,64,64)
	return a
func show_menu()->void:
	daily_run_day=-1;daily_run_trial=-1
	if is_instance_valid(combat_audio):combat_audio.stop_all()
	reset_combat_clock()
	battle=null
	clear_ui()
	home_training.clear()
	home_browse=null;home_guardians=null;home_collection=null;home_survival=null;home_training_hall=null;home_backup=null;home_crossroads=null
	# Original game identity, not a plain application heading.
	home_logo=TextureRect.new()
	home_logo.name="ShadowSiegeLogo"
	home_logo.texture=load("res://assets/shadow-siege-wordmark.webp")
	home_logo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	home_logo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	home_logo.custom_minimum_size=Vector2(0,100)
	home_logo.mouse_filter=Control.MOUSE_FILTER_IGNORE
	home_logo.tooltip_text="Shadow Siege"
	root_box.add_child(home_logo)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_HOME_WORDMARK ",home_logo.texture.get_width()," ",home_logo.texture.get_height())
	var edition:=text_label("✦   A S C E N S I O N   ✦",23)
	edition.add_theme_color_override("font_color",Color("#e9c78d"))
	root_box.add_child(edition)
	portrait_art=TextureRect.new()
	var portrait_crop:=AtlasTexture.new()
	portrait_crop.atlas=HERO_ART
	portrait_crop.region=Rect2(580,0,860,960)
	portrait_art.texture=portrait_crop
	portrait_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	portrait_art.size_flags_vertical=Control.SIZE_EXPAND_FILL
	portrait_art.custom_minimum_size=Vector2(0,480)
	root_box.add_child(portrait_art)
	var progress:=text_label("✦  %d / %d realms     •     %d ★" % [campaign.unlocked,catalog.maps.size(),campaign.total_stars()],24)
	progress.add_theme_color_override("font_color",Color("#e9c78d"))
	root_box.add_child(progress)
	var next_realm:=campaign.unlocked-1
	var saved_battle:=checkpoint.restore_checkpoint(catalog,campaign.unlocked)
	var resume_available:=saved_battle!=null
	var play_text:="RESUME • %s • W%d\nShrine %d/%d • %d %s • %d G" % [saved_battle.map.name,saved_battle.wave+1,saved_battle.lives,saved_battle.max_lives,saved_battle.towers.size(),"guardian" if saved_battle.towers.size()==1 else "guardians",saved_battle.gold] if resume_available else "PLAY • "+str(catalog.maps[next_realm].name)+(" · "+str(catalog.difficulties[chosen_difficulty].name) if chosen_difficulty!="normal" else "")
	var play_button:=btn(root_box,play_text,func():
		if resume_available:resume_checkpoint()
		else:request_campaign_start(next_realm))
	home_play=play_button
	play_button.custom_minimum_size=Vector2(0,110)
	play_button.add_theme_font_size_override("font_size",26 if resume_available else 36)
	play_button.icon=load("res://assets/actions/march.svg")
	play_button.expand_icon=true
	play_button.add_theme_constant_override("icon_max_width",44)
	play_button.add_theme_constant_override("h_separation",12)
	play_button.icon_alignment=HORIZONTAL_ALIGNMENT_LEFT
	play_button.add_theme_stylebox_override("normal",make_style(Color("#67432d"),Color("#f4c780"),18))
	play_button.add_theme_stylebox_override("pressed",make_style(Color("#9a6638"),Color("#ffdfaa"),18))
	report_touch_target.call_deferred("PLAY",play_button)
	if resume_available:report_touch_target.call_deferred("RESUME_SAVED",play_button)
	if not campaign.warning.is_empty():root_box.add_child(text_label(campaign.warning,20))
	if not checkpoint.warning.is_empty():root_box.add_child(text_label(checkpoint.warning,18))
	var secondary:=HBoxContainer.new()
	secondary.add_theme_constant_override("separation",12)
	root_box.add_child(secondary)
	home_modes=btn(secondary,"LEGION & MODES",show_mode_menu)
	home_armory=btn(secondary,"ARMORY",show_armory_menu)
	home_options=btn(secondary,"",show_options_menu)
	home_options.tooltip_text="Options"
	# A coherent set of original game emblems replaces plain menu glyphs.
	for pair in [[home_modes,"adventure-emblem"],[home_armory,"armory-emblem"],[home_options,"options-emblem"]]:
		var button:Button=pair[0]
		button.icon=load("res://assets/actions/%s.svg" % pair[1])
		button.expand_icon=true
		button.add_theme_constant_override("icon_max_width",52)
		button.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER if button==home_options else HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_constant_override("h_separation",10)

	home_options.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	home_options.custom_minimum_size=Vector2(90,88)
	for button in [home_modes,home_armory]:button.custom_minimum_size=Vector2(0,88)
	report_touch_target.call_deferred("MODES",home_modes)
	report_touch_target.call_deferred("ARMORY",home_armory)
	report_touch_target.call_deferred("OPTIONS",home_options)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_GUARDIAN_ACCESS ",campaign.available_guardians(catalog).size()," ",catalog.towers.size())
func illustrate_mode_card(card:Button,art_path:String,caption:String)->void:
	card.clip_contents=true
	var art:=TextureRect.new();art.name="ModeCardArt";art.texture=load(art_path);art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	card.add_child(art);art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);art.offset_left=3;art.offset_top=3;art.offset_right=-3;art.offset_bottom=-3
	var shade:=ColorRect.new();shade.color=Color(.025,.025,.055,.82);shade.mouse_filter=Control.MOUSE_FILTER_IGNORE;art.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE);shade.offset_top=-62
	var title:=text_label(caption,20);title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;title.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;title.mouse_filter=Control.MOUSE_FILTER_IGNORE;shade.add_child(title);title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func toggle_mode_extras()->void:
	mode_extras_open=not mode_extras_open
	for node in mode_extra_nodes:node.visible=mode_extras_open
	for i in range(mode_primary_cards.size()):
		var card:=mode_primary_cards[i]
		card.custom_minimum_size.y=(92.0 if i==0 else 106.0) if mode_extras_open else (180.0 if i==0 else 200.0)
	mode_extras_button.text="−  CLOSE EXTRA CHALLENGES" if mode_extras_open else "+  CHALLENGES & DIFFICULTY"
	if mode_extras_open:
		for key in adventure_difficulty_buttons:report_touch_target.call_deferred("ADVENTURE_DIFFICULTY_"+str(key).to_upper(),adventure_difficulty_buttons[key])
		report_touch_target.call_deferred("MIRROR_TRIAL",home_training[1]);report_touch_target.call_deferred("FEATURED_TRIAL",home_training[0]);report_touch_target.call_deferred("CROSSROADS_DIRECT",home_crossroads)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_MODE_EXTRAS ",str(mode_extras_open))
func show_mode_menu()->void:
	clear_ui();mode_extras_open=false;mode_extra_nodes.clear();mode_primary_cards.clear()
	root_box.add_child(text_label("GAME MODES",46))
	var mode_home:=btn(root_box,"← Home",show_menu)
	report_touch_target.call_deferred("MODES_HOME",mode_home)
	home_browse=btn(root_box,"CAMPAIGN • %d/%d realms" % [campaign.unlocked,catalog.maps.size()],show_realms)
	home_browse.custom_minimum_size=Vector2(0,92)
	home_browse.icon=load(realm_preview_path(campaign.unlocked-1))
	home_browse.expand_icon=true
	home_browse.add_theme_constant_override("icon_max_width",130)
	report_touch_target.call_deferred("BROWSE",home_browse)
	var difficulty_row:=HBoxContainer.new()
	root_box.add_child(difficulty_row)
	adventure_difficulty_buttons.clear()
	for key in ["normal","hard","nightmare","siege"]:
		var difficulty_card:=btn(difficulty_row,str(catalog.difficulties[key].name).to_upper(),func():select_adventure_difficulty(key))
		difficulty_card.toggle_mode=true
		difficulty_card.custom_minimum_size=Vector2(0,58)
		adventure_difficulty_buttons[key]=difficulty_card
		report_touch_target.call_deferred("ADVENTURE_DIFFICULTY_"+str(key).to_upper(),difficulty_card)
	adventure_difficulty_detail=text_label("",20)
	root_box.add_child(adventure_difficulty_detail)
	select_adventure_difficulty(chosen_difficulty)
	mode_extra_nodes.append(difficulty_row);mode_extra_nodes.append(adventure_difficulty_detail)
	home_survival=btn(root_box,"SURVIVAL • BEST %d/200" % survival_record.best,func():start(0,false,true))
	home_survival.custom_minimum_size=Vector2(0,68)
	home_survival.icon=load(realm_preview_path(0))
	home_survival.expand_icon=true
	home_survival.add_theme_constant_override("icon_max_width",104)
	report_touch_target.call_deferred("SURVIVAL",home_survival)
	var trials_data:=training_catalog()
	var cleared:=0
	for trial in trials_data:
		if trial[3].clears>0:cleared+=1
	home_training_hall=btn(root_box,"TRAINING HALL • %d TRIALS • %d CLEARED" % [trials_data.size(),cleared],show_training_hall)
	home_training_hall.custom_minimum_size=Vector2(0,72)
	home_training_hall.add_theme_font_size_override("font_size",20)
	report_touch_target.call_deferred("TRAINING_HALL",home_training_hall)
	var trials:=HBoxContainer.new()
	trials.add_theme_constant_override("separation",10)
	root_box.add_child(trials)
	home_training.clear()
	var featured:Array=daily_rotation_catalog()[-1]
	var latest_journal:SiegeTraining=featured[3]
	home_training_hall.icon=load(realm_preview_path(int(featured[0])))
	home_training_hall.expand_icon=true
	home_training_hall.add_theme_constant_override("icon_max_width",100)
	home_training.append(btn(trials,"FEATURED • %s\n%d clears / %d perfect" % [featured[1],latest_journal.clears,latest_journal.perfect],func():start(int(featured[0]),true)))
	home_training.append(btn(trials,"MIRROR TRIAL\n%d clears / %d perfect" % [mirror_journal.clears,mirror_journal.perfect],func():start(9,true)))
	home_training[0].icon=load(realm_preview_path(int(featured[0])))
	home_training[1].icon=load(trial_preview_path(9,9))
	for button in home_training:
		button.expand_icon=true
		button.add_theme_constant_override("icon_max_width",62)
	report_touch_target.call_deferred("MIRROR_TRIAL",home_training[1])
	report_touch_target.call_deferred("FEATURED_TRIAL",home_training[0])
	for b in home_training:
		b.custom_minimum_size=Vector2(0,76)
		b.add_theme_font_size_override("font_size",20)
	home_crossroads=btn(root_box,"CROSSROADS • TWO ENTRANCES\n3 waves · 10 shrine · %d perfect" % crossroads_journal.perfect,func():start(28,true))
	home_crossroads.custom_minimum_size=Vector2(0,92)
	home_crossroads.add_theme_font_size_override("font_size",22)
	home_crossroads.add_theme_stylebox_override("normal",make_style(Color("#382e55"),Color("#a5b6ed"),14))
	home_crossroads.icon=load(realm_preview_path(0))
	home_crossroads.expand_icon=true
	home_crossroads.add_theme_constant_override("icon_max_width",112)
	report_touch_target.call_deferred("CROSSROADS_DIRECT",home_crossroads)
	mode_extra_nodes.append(trials);mode_extra_nodes.append(home_crossroads)
	var ranked_button:=btn(root_box,"RANKED PVP • 1v1 / 2v2 / 4v4\nCLASSIC TD • OFFLINE PRACTICE",show_ranked_lobby)
	ranked_button.custom_minimum_size=Vector2(0,86)
	ranked_button.add_theme_font_size_override("font_size",22)
	ranked_button.icon=load("res://assets/pvp-team-banner.webp");ranked_button.expand_icon=true
	ranked_button.add_theme_constant_override("icon_max_width",132)
	# Feature the complete arena alongside the campaign rather than
	# hiding current team modes beneath the lower training cards.
	root_box.move_child(ranked_button,adventure_difficulty_detail.get_index()+1)
	ranked_button.add_theme_stylebox_override("normal",make_style(Color("#392b42"),Color("#d8b584"),14))
	report_touch_target.call_deferred("RANKED_PVP",ranked_button)
	# The former decorative preview becomes a real game-mode entry,
	# without adding anything to the intentionally uncluttered home.
	var mode_choices:=HBoxContainer.new();mode_choices.add_theme_constant_override("separation",7);root_box.add_child(mode_choices)
	root_box.move_child(mode_choices,ranked_button.get_index())
	var legion:=btn(mode_choices,"LEGION CAMPS\n1v1 / 4v4 • RANDOM 5 / FREE PICK\nBUILD & SEND",show_legion)
	legion.custom_minimum_size=Vector2(0,106);legion.add_theme_font_size_override("font_size",17)
	legion.icon=load(SiegeLegionTerrain.CAMP_ART);legion.expand_icon=true;legion.add_theme_constant_override("icon_max_width",62)
	legion.add_theme_stylebox_override("normal",make_style(Color("#50382c"),Color("#ecc27d"),14))
	legion.tooltip_text="Two opposing camps, eight private construction squares, Random 5 or Free Pick, workers, summons and King."
	report_touch_target.call_deferred("LEGION_DIRECT",legion)
	var custom:=btn(mode_choices,"CUSTOM GAMES\n11 MODES + VARIANTS\nSOLO • TEAM • PRIVATE",show_custom_games)
	custom.custom_minimum_size=Vector2(0,106)
	custom.add_theme_font_size_override("font_size",17)
	custom.icon=load(SiegeSharedTerrain.ART);custom.expand_icon=true;custom.add_theme_constant_override("icon_max_width",62)
	custom.add_theme_stylebox_override("normal",make_style(Color("#283a48"),Color("#8bc4cf"),14))
	report_touch_target.call_deferred("CUSTOM_GAMES",custom)
	# Three big illustrated choices, with duplicate shortcuts and campaign
	# difficulty folded away until needed; no gameplay or save removed.
	illustrate_mode_card(home_browse,"res://assets/ss-dawnwatch-keyart.webp","CAMPAIGN  •  %d/%d REALMS"%[campaign.unlocked,catalog.maps.size()])
	illustrate_mode_card(legion,"res://assets/ember-exchange-keyart.webp","LEGION CAMPS\n1v1 / 4v4 • RANDOM / FREE PICK")
	illustrate_mode_card(custom,"res://assets/grand-marathon-keyart.webp","CUSTOM GAMES\n11 MODES + VARIANTS")
	mode_primary_cards.assign([home_browse,legion,custom])
	mode_extras_button=btn(root_box,"+  CHALLENGES & DIFFICULTY",toggle_mode_extras);mode_extras_button.custom_minimum_size.y=58;mode_extras_button.add_theme_font_size_override("font_size",19)
	report_touch_target.call_deferred("MODE_EXTRAS",mode_extras_button)
	mode_extras_open=true;toggle_mode_extras()
func custom_card(caption:String,art_path:String,tint:Color,edge:Color,action:Callable,target:String,groups:Array[String])->Button:
	var card:=btn(root_box,caption,action)
	card.custom_minimum_size=Vector2(0,73);card.add_theme_font_size_override("font_size",19)
	card.icon=load(art_path);card.expand_icon=true;card.add_theme_constant_override("icon_max_width",100)
	card.add_theme_stylebox_override("normal",make_style(tint,edge,14))
	card.add_theme_stylebox_override("hover",make_style(tint.lightened(.10),edge.lightened(.15),14))
	card.add_theme_stylebox_override("pressed",make_style(tint.lightened(.20),edge.lightened(.25),14))
	card.alignment=HORIZONTAL_ALIGNMENT_LEFT
	card.add_theme_constant_override("h_separation",14)
	card.set_meta("custom_groups",groups);card.set_meta("custom_target",target);custom_mode_cards.append(card)
	report_touch_target.call_deferred(target,card);return card
func filter_custom_games(group:String)->void:
	if not custom_games_open or not custom_filter_buttons.has(group):return
	custom_filter=group
	for key in custom_filter_buttons:custom_filter_buttons[key].set_pressed_no_signal(key==group)
	for card in custom_mode_cards:
		card.visible=group=="ALL" or group in card.get_meta("custom_groups",[])
		if card.visible:report_touch_target.call_deferred(card.get_meta("custom_target"),card)
	if is_instance_valid(custom_feature):
		custom_feature.visible=group!="ALL"
		var feature:Dictionary={
			"SOLO":["MASTER YOUR DEFENSE","Build a maze, switch incoming roads, draft guardians or face a boss gauntlet. Your personal bests are saved offline.",SiegeCrownbreakerTerrain.CROWN_ART],
			"TEAM":["DEFEND TOGETHER","Choose 2v2 or 4v4. Try Grand Marathon or send rival waves in Ember Exchange. Coordinate with AI allies.",SiegeSharedLobby.MARATHON_KEYART],
			"PRIVATE":["PLAY WITH FRIENDS","Create an invite-only room with a local test host, pick your teams and play without ranked points.",SiegeSharedLobby.MARATHON_KEYART]}
		if feature.has(group):
			custom_feature_title.text=feature[group][0];custom_feature_detail.text=feature[group][1];custom_feature_art.texture=load(feature[group][2])
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_CUSTOM_FILTER ",group," ",custom_mode_cards.filter(func(c):return c.visible).size())

func show_custom_games()->void:
	battle=null;clear_ui();custom_games_open=true
	root_box.add_theme_constant_override("separation",8)
	root_box.add_child(text_label("CUSTOM GAMES",42))
	var top:=HBoxContainer.new();root_box.add_child(top)
	var back:=btn(top,"← ADVENTURE",show_mode_menu);back.custom_minimum_size.y=60
	report_touch_target.call_deferred("CUSTOM_BACK",back)
	var records_button:=btn(top,"PERSONAL BESTS",show_custom_journal);records_button.custom_minimum_size.y=60
	report_touch_target.call_deferred("CUSTOM_RECORDS",records_button)
	var journal:=SiegeCustomRecords.new()
	var shared_count:=int(journal.get_record("shared:2").plays)+int(journal.get_record("shared:4").plays)+int(journal.get_record("shared:grand:4").plays)+int(journal.get_record("shared:marathon:4").plays)
	var wars_count:=int(journal.get_record("wars:2").plays)+int(journal.get_record("wars:4").plays)+int(journal.get_record("wars:economy:2").plays)+int(journal.get_record("wars:economy:4").plays)+int(journal.get_record("wars:economy:grand:4").plays)
	var maze_best:=int(journal.get_record("maze").best_waves);var maze_heroic_best:=int(journal.get_record("maze:heroic").best_waves)
	var catacombs_best:=maxi(int(journal.get_record("maze:catacombs:story").best_waves),int(journal.get_record("maze:catacombs:heroic").best_waves))
	var hero_count:=0
	for key in journal.records:
		if str(key).begins_with("hero:") or str(key).begins_with("coop:"):hero_count+=int(journal.records[key].plays)
	var filters:=HBoxContainer.new();root_box.add_child(filters)
	filters.add_theme_constant_override("separation",6)
	for group in ["ALL","SOLO","TEAM","PRIVATE"]:
		var choice:=btn(filters,group,func():filter_custom_games(group))
		choice.custom_minimum_size.y=43;choice.toggle_mode=true
		choice.add_theme_font_size_override("font_size",17)
		choice.add_theme_stylebox_override("normal",make_style(Color("#24263b"),Color("#665779"),9))
		choice.add_theme_stylebox_override("pressed",make_style(Color("#60462e"),Color("#f4d49a"),9))
		custom_filter_buttons[group]=choice
		report_touch_target.call_deferred("CUSTOM_FILTER_"+group,choice)
	custom_card("SHARED SIEGE • OFFLINE REHEARSAL\n2v2 / 4v4 • Grand/Marathon • AI%s"%(" • %d played"%shared_count if shared_count>0 else ""),SiegeSharedTerrain.ART,Color("#304352"),Color("#9dd7cc"),func():show_shared_lobby(true),"CUSTOM_SHARED_PRACTICE",["TEAM"])
	custom_card("TOWER WARS • CLASSIC / EMBER EXCHANGE\n2v2 / 4v4 / Grand • Earned gold sends%s"%(" • %d played"%wars_count if wars_count>0 else ""),SiegeSharedTerrain.WARS_ART,Color("#493040"),Color("#e0a36c"),func():show_shared_lobby(true,true),"CUSTOM_TOWER_WARS",["TEAM","PRIVATE"])
	var vanguard_best:=maxi(int(journal.get_record("vanguard:1:emerald-stair").best_waves),maxi(int(journal.get_record("vanguard:1").best_waves),maxi(int(journal.get_record("vanguard:2").best_waves),int(journal.get_record("vanguard:4").best_waves))))
	for veteran_id in ["vanguard:1:veteran","vanguard:1:emerald-stair:veteran","vanguard:2:veteran","vanguard:4:veteran","vanguard:1:obsidian-foundry","vanguard:1:obsidian-foundry:veteran"]:vanguard_best=maxi(vanguard_best,int(journal.get_record(veteran_id).best_waves))
	var legion_card:=custom_card("VANGUARD CLASH • LEGION STYLE\n1v1 / 2v2 / 4v4 • Recruit, workers, send • Best %d/6"%vanguard_best,SiegeVanguardTerrain.VANGUARD_GRAND_ART,Color("#50382c"),Color("#ecc27d"),show_vanguard,"CUSTOM_VANGUARD",["SOLO","TEAM","PRIVATE"])
	root_box.move_child(legion_card,filters.get_index()+1)
	var camps_card:=custom_card("LEGION CAMPS • 1v1 / 4v4\nRANDOM 5 / FREE PICK • TWO KINGDOMS",SiegeLegionTerrain.CAMP_ART,Color("#35415b"),Color("#e6c17d"),func():show_legion(true),"CUSTOM_LEGION",["TEAM"])
	root_box.move_child(camps_card,filters.get_index()+1)
	custom_card("MAZE TD • BASTION / CATACOMBS\nSTORY %d/5 • HEROIC %d/8 • CATACOMBS %d/8"%[maze_best,maze_heroic_best,catacombs_best],SiegeMazeTerrain.CATACOMBS_ART,Color("#35453b"),Color("#b6a777"),show_maze_lobby,"CUSTOM_MAZE",["SOLO"])
	var switchback_best:=maxi(int(journal.get_record("crossroads:story").best_waves),int(journal.get_record("crossroads:heroic").best_waves))
	custom_card("SWITCHBACK SIEGE • TWO ROADS\nSTORY / HEROIC • Best %d/8 • Route switches"%switchback_best,SiegeCrossroadsTerrain.CROSSROADS_ART,Color("#46352d"),Color("#e0ae81"),show_crossroads,"CUSTOM_CROSSROADS",["SOLO"])
	custom_card("HERO DEFENSE • 7 HEROES\nSOLO / CO-OP • Gear and spells%s"%(" • %d played"%hero_count if hero_count>0 else ""),SiegeHeroDefenseTerrain.ECHO_ART,Color("#2f3e55"),Color("#a1c1d4"),show_hero_defense,"CUSTOM_HERO_DEFENSE",["SOLO","TEAM","PRIVATE"])
	var draft_best:=maxi(int(journal.get_record("draft:story").best_waves),int(journal.get_record("draft:heroic").best_waves))
	var fusion_best:=maxi(int(journal.get_record("fusion:story").best_waves),int(journal.get_record("fusion:heroic").best_waves))
	fusion_best=maxi(fusion_best,maxi(int(journal.get_record("fusion:spire:story").best_waves),int(journal.get_record("fusion:spire:heroic").best_waves)))
	custom_card("RUNE DRAFT / FUSION • CHOOSE & MERGE\nPRIVATE DUEL • Draft %d/8 • Fusion %d/8"%[draft_best,fusion_best],SiegeRuneDraftTerrain.DRAFT_ART,Color("#3f345b"),Color("#d0a9ed"),show_rune_draft,"CUSTOM_RUNE_DRAFT",["SOLO","PRIVATE"])
	var abyss_best:=maxi(int(journal.get_record("abyss:story").best_waves),int(journal.get_record("abyss:heroic").best_waves))
	custom_card("ABYSSAL CONVERGENCE • ENDLESS\nTWO GATES • Best %d waves"%abyss_best,SiegeAbyssalTerrain.ABYSSAL_ART,Color("#263d55"),Color("#b6b6e7"),show_abyssal,"CUSTOM_ABYSSAL",["SOLO"])
	var crown_best:=maxi(int(journal.get_record("crown:story").best_waves),int(journal.get_record("crown:heroic").best_waves))
	custom_card("CROWNBREAKER SANCTUM • BOSS GAUNTLET\nSTORY / HEROIC • Best %d/6"%crown_best,SiegeCrownbreakerTerrain.CROWN_ART,Color("#49364f"),Color("#e5bd7c"),show_crownbreaker,"CUSTOM_CROWN",["SOLO"])
	var covenant_best:=maxi(int(journal.get_record("covenant:story").best_waves),int(journal.get_record("covenant:heroic").best_waves))
	custom_card("ELEMENTAL COVENANT • TWO SCHOOLS\nSIX HYBRIDS • Best %d/10"%covenant_best,SiegeElementalCovenantTerrain.COVENANT_ART,Color("#304740"),Color("#b8dfba"),show_elemental_covenant,"CUSTOM_COVENANT",["SOLO"])
	var lab:=btn(root_box,"SHARED SIEGE • PRIVATE LOCAL TEST\n2v2 / 4v4 • Grand/Marathon • UNRANKED",show_shared_lobby)
	lab.custom_minimum_size=Vector2(0,82);lab.add_theme_font_size_override("font_size",21)
	lab.icon=load("res://assets/pvp-team-banner.webp");lab.expand_icon=true;lab.add_theme_constant_override("icon_max_width",102)
	lab.set_meta("custom_groups",["PRIVATE"]);lab.set_meta("custom_target","CUSTOM_SHARED_LAB");custom_mode_cards.append(lab)
	# Use filtered spare space for genuine original mode art and guidance,
	# not more navigation, monetization or empty filler. All view remains compact.
	custom_feature=PanelContainer.new();custom_feature.size_flags_vertical=Control.SIZE_EXPAND_FILL;custom_feature.mouse_filter=Control.MOUSE_FILTER_IGNORE
	custom_feature.add_theme_stylebox_override("panel",make_style(Color("#171d2a"),Color("#766b85"),13));root_box.add_child(custom_feature)
	var feature_box:=VBoxContainer.new();feature_box.mouse_filter=Control.MOUSE_FILTER_IGNORE;custom_feature.add_child(feature_box)
	custom_feature_title=text_label("",25);feature_box.add_child(custom_feature_title)
	custom_feature_art=TextureRect.new();custom_feature_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;custom_feature_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;custom_feature_art.size_flags_vertical=Control.SIZE_EXPAND_FILL;custom_feature_art.mouse_filter=Control.MOUSE_FILTER_IGNORE;feature_box.add_child(custom_feature_art)
	custom_feature_detail=text_label("",18);custom_feature_detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;feature_box.add_child(custom_feature_detail)
	filter_custom_games("ALL")
	var notice_label:=text_label("Offline modes need no connection. Private games require a local test host; public service is not deployed. Personal bests are separate from ranked play.",18)
	notice_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;root_box.add_child(notice_label)
func show_custom_journal()->void:
	battle=null;clear_ui()
	custom_journal=SiegeCustomJournal.new();custom_journal.setup(catalog)
	custom_journal.back_requested.connect(show_custom_games)
	root_box.add_child(custom_journal)
func show_hero_defense()->void:
	battle=null;clear_ui()
	hero_defense_lobby=SiegeHeroDefenseLobby.new();hero_defense_lobby.setup(catalog);hero_defense_lobby.audio_bus=combat_audio
	hero_defense_lobby.back_requested.connect(show_custom_games)
	hero_defense_lobby.coop_requested.connect(show_hero_coop)
	root_box.add_child(hero_defense_lobby)
func show_hero_coop(hero:String)->void:
	battle=null;clear_ui()
	coop_hero_lobby=SiegeCoopHeroLobby.new();coop_hero_lobby.setup(catalog,hero)
	coop_hero_lobby.back_requested.connect(show_hero_defense)
	coop_hero_lobby.private_requested.connect(show_hero_coop_network)
	root_box.add_child(coop_hero_lobby)
func show_hero_coop_network(hero:String)->void:
	battle=null;clear_ui()
	var local:=SiegeCoopHeroNetworkLobby.new();local.setup_network(catalog,hero)
	coop_hero_lobby=local;local.back_requested.connect(func():show_hero_coop(hero))
	root_box.add_child(local)
func show_rune_draft()->void:
	battle=null;clear_ui()
	rune_draft_lobby=SiegeRuneDraftLobby.new();rune_draft_lobby.setup(catalog);rune_draft_lobby.audio_bus=combat_audio
	rune_draft_lobby.back_requested.connect(show_custom_games);rune_draft_lobby.private_requested.connect(show_rune_draft_network);root_box.add_child(rune_draft_lobby)
func show_rune_draft_network(seed_id:int,hard:bool)->void:
	battle=null;clear_ui()
	var local:=SiegeRuneDraftNetworkLobby.new();local.setup_network(catalog,seed_id,hard)
	rune_draft_lobby=local;local.back_requested.connect(show_rune_draft);root_box.add_child(local)
func show_abyssal()->void:
	battle=null;clear_ui()
	abyssal_lobby=SiegeAbyssalLobby.new();abyssal_lobby.setup(catalog);abyssal_lobby.audio_bus=combat_audio
	abyssal_lobby.back_requested.connect(show_custom_games);root_box.add_child(abyssal_lobby)
func show_crownbreaker()->void:
	battle=null;clear_ui()
	crownbreaker_lobby=SiegeCrownbreakerLobby.new();crownbreaker_lobby.setup(catalog);crownbreaker_lobby.audio_bus=combat_audio
	crownbreaker_lobby.back_requested.connect(show_custom_games);root_box.add_child(crownbreaker_lobby)
func show_elemental_covenant()->void:
	battle=null;clear_ui()
	elemental_lobby=SiegeElementalCovenantLobby.new();elemental_lobby.setup(catalog);elemental_lobby.audio_bus=combat_audio
	elemental_lobby.back_requested.connect(show_custom_games);root_box.add_child(elemental_lobby)
func show_legion(from_custom:bool=false)->void:
	battle=null;clear_ui()
	legion_lobby=SiegeLegionLobby.new();legion_lobby.setup(catalog);legion_lobby.back_requested.connect(show_custom_games if from_custom else show_mode_menu);legion_lobby.private_requested.connect(func(policy:String,rounds:int,players:int):show_legion_private(policy,rounds,from_custom,players));root_box.add_child(legion_lobby)
func show_legion_private(policy:String,rounds:int,from_custom:bool=false,players:int=4)->void:
	battle=null;clear_ui()
	var local:=SiegeLegionNetworkLobby.new();local.setup_network(catalog,policy,rounds,9085,"user://legion-local-identity-v1.json",players);legion_lobby=local
	local.back_requested.connect(func():show_legion(from_custom));root_box.add_child(local)
func show_vanguard()->void:
	battle=null;clear_ui()
	vanguard_lobby=SiegeVanguardLobby.new();vanguard_lobby.setup(catalog);vanguard_lobby.audio_bus=combat_audio
	vanguard_lobby.back_requested.connect(show_custom_games);vanguard_lobby.private_requested.connect(show_vanguard_private);root_box.add_child(vanguard_lobby)
func show_vanguard_private(size:int,variant:String="classic")->void:
	battle=null;clear_ui()
	var local:=SiegeVanguardNetworkLobby.new();local.setup_network(catalog,size);local.arena_variant=variant;local.audio_bus=combat_audio
	vanguard_lobby=local;local.back_requested.connect(show_vanguard);root_box.add_child(local)
func show_crossroads()->void:
	battle=null;clear_ui()
	crossroads_lobby=SiegeCrossroadsLobby.new();crossroads_lobby.setup(catalog);crossroads_lobby.audio_bus=combat_audio
	crossroads_lobby.back_requested.connect(show_custom_games);root_box.add_child(crossroads_lobby)
func show_maze_lobby()->void:
	battle=null;clear_ui()
	maze_lobby=SiegeMazeLobby.new();maze_lobby.setup(catalog);maze_lobby.audio_bus=combat_audio
	maze_lobby.back_requested.connect(show_custom_games)
	root_box.add_child(maze_lobby)
func show_shared_lobby(offline:bool=false,wars:bool=false)->void:
	battle=null;clear_ui()
	shared_lobby=SiegeSharedLobby.new();shared_lobby.audio_bus=combat_audio
	shared_lobby.setup(catalog,9081,"user://shared-lab-identity-v1.json",offline,wars)
	shared_lobby.back_requested.connect(show_custom_games)
	shared_lobby.private_wars_requested.connect(show_tower_wars_lab)
	root_box.add_child(shared_lobby)
func show_tower_wars_lab()->void:
	battle=null;clear_ui()
	shared_lobby=SiegeSharedLobby.new();shared_lobby.audio_bus=combat_audio;shared_lobby.setup(catalog,9083,"user://tower-wars-lab-identity-v1.json",false,false,true)
	shared_lobby.back_requested.connect(func():show_shared_lobby(true,true))
	root_box.add_child(shared_lobby)
func show_ranked_lobby()->void:
	battle=null
	clear_ui()
	ranked_lobby=SiegeRankedLobby.new()
	ranked_lobby.setup(catalog)
	ranked_lobby.visual_quality=visual_quality
	ranked_lobby.audio_bus=combat_audio
	ranked_lobby.exit_requested.connect(show_mode_menu)
	ranked_lobby.practice_requested.connect(func():start(28,true,false,null,false,true))
	ranked_lobby.moonbridge_practice_requested.connect(func():start(32,true,false,null,false,true))
	ranked_lobby.thunderforge_practice_requested.connect(func():start(33,true,false,null,false,true))
	ranked_lobby.clockwork_practice_requested.connect(func():start(34,true,false,null,false,true))
	root_box.add_child(ranked_lobby)
func select_adventure_difficulty(key:String)->void:
	if not catalog.difficulties.has(key):return
	if chosen_difficulty!=key:
		chosen_difficulty=key
		save_adventure_preferences()
	for id in adventure_difficulty_buttons:
		adventure_difficulty_buttons[id].set_pressed_no_signal(id==key)
	var spec:Dictionary=catalog.difficulties[key]
	adventure_difficulty_detail.text="%s • %d%% enemy HP • %d%% speed • %d shrine" % [spec.name,roundi(float(spec.hp)*100),roundi(float(spec.speed)*100),spec.lives]
	if key=="siege":adventure_difficulty_detail.text+="\nDual routes: all 25 realms"
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ADVENTURE_DIFFICULTY ",key)
func show_armory_menu()->void:
	clear_ui()
	root_box.add_child(text_label("ARMORY",46))
	btn(root_box,"← Home",show_menu)
	var hero_card:=btn(root_box,"HERO • "+str(catalog.heroes[chosen_hero].name),show_heroes)
	hero_card.icon=hero_portrait(chosen_hero,campaign.hero_skin)
	hero_card.expand_icon=true
	hero_card.add_theme_constant_override("icon_max_width",86)
	report_touch_target.call_deferred("HERO_SELECT",hero_card)
	hero_card.custom_minimum_size=Vector2(0,112)
	home_collection=btn(root_box,"SKIN COLLECTION",show_collection)
	home_collection.custom_minimum_size=Vector2(0,92)
	report_touch_target.call_deferred("COLLECTION",home_collection)
	home_guardians=btn(root_box,"GUARDIAN CODEX",show_guardian_guide)
	report_touch_target.call_deferred("GUARDIAN_GUIDE",home_guardians)
	btn(root_box,"ENEMY CODEX",show_enemy_guide)
	var goal:=campaign.next_skin_goal()
	home_goal=text_label("ALL CAMPAIGN SKINS UNLOCKED" if goal.is_empty() else "NEXT SKIN • %s • %d %s to go" % [goal.name,goal.remaining,"star" if goal.remaining==1 else "stars"],20)
	home_goal.add_theme_color_override("font_color",Color("#e9c78d"))
	root_box.add_child(home_goal)
	var next_guardian:=campaign.next_guardian_goal(catalog)
	home_guardian_goal=text_label("ALL 33 GUARDIANS UNLOCKED" if next_guardian.is_empty() else "NEXT GUARDIANS • +%d • %d %s to go" % [next_guardian.ids.size(),next_guardian.remaining,"star" if next_guardian.remaining==1 else "stars"],20)
	home_guardian_goal.add_theme_color_override("font_color",Color("#8ee5c4"))
	root_box.add_child(home_guardian_goal)
	var art:=TextureRect.new()
	art.texture=hero_portrait(chosen_hero,campaign.hero_skin)
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root_box.add_child(art)
func show_options_menu()->void:
	clear_ui()
	root_box.add_child(text_label("OPTIONS",46))
	btn(root_box,"← Home",show_menu)
	home_backup=btn(root_box,"CAMPAIGN & PREPARATION BACKUP",show_backup)
	report_touch_target.call_deferred("BACKUP",home_backup)
	var backup_hint:=text_label("Keep your progress safe between installations.",23)
	backup_hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	backup_hint.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	root_box.add_child(backup_hint)
	effects_option=btn(root_box,"VISUAL EFFECTS • "+visual_quality.to_upper(),func():
		visual_quality="balanced" if visual_quality=="cinematic" else "cinematic"
		save_adventure_preferences()
		show_options_menu())
	effects_option.custom_minimum_size=Vector2(0,82)
	var effect_hint:=text_label("Cinematic: denser terrain and extra effects. Balanced: lighter rendering, same gameplay.",20)
	effect_hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	effect_hint.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	root_box.add_child(effect_hint)
	sound_option=btn(root_box,"SOUND EFFECTS • "+("ON" if sound_enabled else "OFF"),func():
		sound_enabled=not sound_enabled
		combat_audio.set_enabled(sound_enabled)
		save_adventure_preferences()
		show_options_menu())
	sound_option.custom_minimum_size=Vector2(0,72)
	report_touch_target.call_deferred("SOUND_EFFECTS",sound_option)
	var volume_row:=HBoxContainer.new()
	root_box.add_child(volume_row)
	var volume_label:=text_label("VOLUME %d%%" % roundi(sound_volume*100),20)
	volume_label.custom_minimum_size.x=160
	volume_row.add_child(volume_label)
	sound_slider=HSlider.new()
	sound_slider.min_value=0;sound_slider.max_value=100;sound_slider.step=5
	sound_slider.value=roundi(sound_volume*100)
	sound_slider.editable=sound_enabled
	sound_slider.custom_minimum_size=Vector2(0,56)
	sound_slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	volume_row.add_child(sound_slider)
	report_touch_target.call_deferred("SOUND_VOLUME",sound_slider)
	report_options_bounds.call_deferred()
	sound_slider.value_changed.connect(func(value:float):
		sound_volume=value/100.0
		combat_audio.set_volume(sound_volume)
		volume_label.text="VOLUME %d%%" % roundi(value)
		save_adventure_preferences())
	var art:=TextureRect.new()
	art.texture=HERO_ART
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root_box.add_child(art)

func report_options_bounds()->void:
	if not OS.is_debug_build() or not OS.has_feature("android"):return
	await get_tree().process_frame;await get_tree().process_frame
	if not is_instance_valid(sound_slider) or not is_instance_valid(root_box):return
	var edge:float=maxf(root_box.get_global_rect().end.x,sound_slider.get_global_rect().end.x)
	print("SS_NATIVE_OPTIONS_BOUNDS ",roundi(size.x)," ",roundi(edge))
const GUARDIAN_TACTICS={
	"blade":"Fast close-range damage",
	"frost":"Slows enemies for 2s; interrupts Tempest and Mist",
	"spirit":"Pierces 65% of enemy armor",
	"nova":"Area strikes on nearby enemies",
	"thunder":"Chains to two nearby enemies with reduced damage",
	"flame":"Burns foes; prevents Mirror Husk splitting",
	"prism":"Shield damage; silences Lantern Wardens",
	"gale":"Pushes normal foes back; bosses resist",
	"bell":"Rings a fixed area after 0.55s; damages and slows",
	"beacon":"Passively reveals Phase Stalkers within 1.8 tiles",
	"sun":"Nearby guardians attack with 15% shorter intervals",
	"moon":"Every third consecutive hit doubles damage",
	"tide":"Area slow; removes Mist Courier haste",
	"phoenix":"Area burn; counters Mirror Husk",
	"harp":"Mark: next different guardian hit deals +30%",
	"weaver":"Hero skill recovers 20% faster within 2 tiles",
	"quill":"Mark: next normal hero attack deals +40%",
	"exorcist":"Silences Dusk Binder, Rune Leech, Null Scribe and Glass Mender",
	"obsidian":"Temporarily blocks shield recharge",
	"warder":"Protects nearby guardians from Dusk Binder",
	"netter":"Extra damage and slow against sprinting Ash Hounds and Hourglass Sprites",
	"twilight":"Bonus damage when targets are burning and chilled",
	"etcher":"Marks foes for 3.5 seconds; next hero skill +25%, strips Opal Ward",
	"opalspear":"50% extra direct damage against Moon Etcher marks; mark is preserved",
	"rift":"Pushes normal foes and breaks shields"
}
func training_catalog()->Array:
	return [
		[25,"ARCHIVE TRIAL","Ren • Break both seals with normal hero hits",archive_journal],
		[14,"RUNE WATCH","Yuki • Defeat Leeches and recover skill",rune_journal],
		[23,"OPAL VANGUARD","Aiko • Etch wards and land six marked hits",opal_journal],
		[13,"CLOCKWORK TRIAL","Sora • Target BOSS to break both time locks",clockwork_journal],
		[12,"ASTRAL TRIAL","Yuki • Break both constellations",astral_journal],
		[19,"MOONWATCH","Ren • Reveal three Phase Stalkers",moonwatch_journal],
		[11,"MIST TRIAL","Yuki • Disperse both veils",mist_journal],
		[9,"MIRROR TRIAL","Akira • Defeat both Reflections",mirror_journal],
		[8,"JADE TRIAL","Ren • Interrupt both rituals",jade_journal],
		[10,"STORM TRIAL","Yuki • Stop both charges",storm_journal],
		[5,"ECLIPSE TRIAL","Yuki • Interrupt the Eclipse Ward",training_journal],
		[27,"HOURGLASS RUN","Yuki • Stop four distinct Sprite dashes",hourglass_journal],
		[26,"INKBREAKER","Ren • Break three Ink Veils with normal hero hits",ink_journal],
		[15,"FROSTSPIRE COURT","Yuki • Defeat Monarch and break a crystal ward",frostspire_journal],
		[28,"SAKURA CROSSROADS","Akira • Defend two entrances, blocked pads and 3 waves",crossroads_journal],
		[29,"OPAL RIDDLE","Ren • Break both Sphinx riddles",sphinx_journal],
		[30,"THREEFOLD SEALS","Akira • Interrupt all three Oracle seals",oracle_journal],
		[16,"EMBERGLASS COURT","Akira • Defeat Rime Dragon and ignite both breaths",emberglass_journal],
		[31,"RIFT WATCH","Ren • Expose four Duelists with overlapping guardians",rift_journal],
		[35,"FORBIDDEN ARCHIVE","Ren • Break both seals and both time locks",forbidden_archive_journal,true]
	]
func daily_rotation_catalog()->Array:
	# Preserve the original 18-day cycle and earned dates when a training trial is added.
	return training_catalog().filter(func(row):return int(row[0]) not in [31,35])
func daily_trial_for_day(day:int)->Array:
	var trials:=daily_rotation_catalog()
	return trials[posmod(day,trials.size())]
func current_daily_day()->int:
	var date:=Time.get_date_dict_from_system()
	date["hour"]=0;date["minute"]=0;date["second"]=0
	return floori(float(Time.get_unix_time_from_datetime_dict(date))/86400.0)
func daily_trial_realm(trial:int)->int:
	return {25:14,26:14,27:13,28:0,29:23,30:24,31:0}.get(trial,trial)
func start_daily_trial(day:int)->void:
	var selected_daily:=daily_trial_for_day(day)
	var trial:=int(selected_daily[0])
	start(trial,true)
	if training and battle and realm_index==daily_trial_realm(trial):
		daily_run_day=day;daily_run_trial=trial
func show_training_hall()->void:
	clear_ui()
	training_hall_buttons.clear()
	training_filter_buttons.clear()
	training_filter="all"
	root_box.add_child(text_label("TRAINING HALL",40))
	var daily_row:=HBoxContainer.new()
	root_box.add_child(daily_row)
	var daily_home:=btn(daily_row,"← Home",show_menu)
	daily_home.custom_minimum_size=Vector2(140,72)
	daily_home.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var today:=current_daily_day()
	var daily:=daily_trial_for_day(today)
	daily_trial_id=int(daily[0])
	daily_trial_button=btn(daily_row,("TODAY ✓ • " if daily_record.completed(today) else "TODAY • ")+str(daily[1]),func():start_daily_trial(current_daily_day()))
	daily_trial_button.add_theme_font_size_override("font_size",19)
	daily_trial_button.icon=load(trial_preview_path(daily_trial_id,daily_trial_realm(daily_trial_id)))
	daily_trial_button.expand_icon=true
	daily_trial_button.add_theme_constant_override("icon_max_width",72)
	daily_trial_button.add_theme_stylebox_override("normal",make_style(Color("#4a3528"),Color("#f4c780"),12))
	report_touch_target.call_deferred("DAILY_TRIAL",daily_trial_button)
	daily_status=text_label("LOCAL STREAK • %d day%s" % [daily_record.streak(today),"" if daily_record.streak(today)==1 else "s"],20)
	daily_status.add_theme_color_override("font_color",Color("#f4c780"))
	root_box.add_child(daily_status)
	if not daily_record.warning.is_empty():daily_status.text=daily_record.warning
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_DAILY_STREAK ",daily_record.streak(today)," ",daily_record.completed(today))
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_DAILY_TRIAL ",daily_trial_id)
	var filters:=HBoxContainer.new()
	root_box.add_child(filters)
	for pair in [["all","ALL"],["uncleared","NEW"],["perfect","PERFECT"]]:
		var key:String=pair[0]
		var button:=btn(filters,str(pair[1]),func():apply_training_filter(key))
		button.custom_minimum_size=Vector2(0,54)
		button.add_theme_font_size_override("font_size",20)
		button.toggle_mode=true
		training_filter_buttons[key]=button
		report_touch_target.call_deferred("TRAINING_FILTER_"+key.to_upper(),button)
	training_find_button=btn(filters,"FIND",toggle_training_search)
	training_find_button.custom_minimum_size=Vector2(0,54)
	training_find_button.add_theme_font_size_override("font_size",20)
	report_touch_target.call_deferred("TRAINING_FIND",training_find_button)
	training_search=LineEdit.new()
	training_search.placeholder_text="Find a trial, hero or tactic"
	training_search.custom_minimum_size=Vector2(0,60)
	training_search.add_theme_font_size_override("font_size",22)
	training_search.visible=false
	root_box.add_child(training_search)
	training_search.text_changed.connect(func(_text:String):apply_training_filter(training_filter))
	training_search.text_submitted.connect(func(_text:String):
		training_search.release_focus();DisplayServer.virtual_keyboard_hide();apply_training_filter(training_filter))
	var trial_data:=training_catalog()
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root_box.add_child(scroll)
	training_scroll=scroll
	var trial_cards:=VBoxContainer.new()
	trial_cards.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(trial_cards)
	for trial in trial_data:
		var realm:int=trial[0]
		var journal:SiegeTraining=trial[3]
		var card:=btn(trial_cards,"%s\n%s\n%d clears • %d perfect" % [trial[1],trial[2],journal.clears,journal.perfect],func():start(realm,true))
		card.custom_minimum_size=Vector2(0,132)
		card.alignment=HORIZONTAL_ALIGNMENT_LEFT
		var artwork_realm:=14 if realm in [25,26,35] else (13 if realm==27 else (0 if realm in [28,31] else (23 if realm==29 else (24 if realm==30 else realm))))
		card.icon=load(trial_preview_path(realm,artwork_realm))
		card.expand_icon=true
		card.add_theme_constant_override("icon_max_width",126)
		training_hall_buttons[realm]=card
		if realm==11:report_touch_target.call_deferred("MIST_TRIAL",card)
		if realm==12:report_touch_target.call_deferred("ASTRAL_TRIAL",card)
		if realm==13:report_touch_target.call_deferred("CLOCKWORK_TRIAL",card)
		if realm==23:report_touch_target.call_deferred("OPAL_TRIAL",card)
		if realm==14:report_touch_target.call_deferred("RUNE_TRIAL",card)
		if realm==25:report_touch_target.call_deferred("ARCHIVE_TRIAL",card)
		if realm==26:report_touch_target.call_deferred("INK_TRIAL",card)
	training_empty=text_label("No trials in this category yet.",24)
	trial_cards.add_child(training_empty)
	apply_training_filter("all")
	# On debug Android, expose the actual touch coordinate only after the
	# Eclipse card has been revealed by a real scroll.
	if OS.is_debug_build() and OS.has_feature("android"):
		training_scroll.get_v_scroll_bar().value_changed.connect(func(_value):report_visible_eclipse_trial.call_deferred())
		report_visible_eclipse_trial.call_deferred()
func report_visible_eclipse_trial()->void:
	if not is_instance_valid(training_scroll):return
	var targets:Dictionary={8:"JADE_TRIAL",5:"ECLIPSE_TRIAL",15:"FROSTSPIRE_TRIAL",16:"EMBERGLASS_TRIAL",29:"SPHINX_TRIAL",30:"ORACLE_TRIAL",31:"RIFT_TRIAL",35:"FORBIDDEN_ARCHIVE_TRIAL",11:"MIST_TRIAL",12:"ASTRAL_TRIAL",13:"CLOCKWORK_TRIAL",23:"OPAL_TRIAL",14:"RUNE_TRIAL",25:"ARCHIVE_TRIAL",26:"INK_TRIAL"}
	for key in targets:
		if not training_hall_buttons.has(key):continue
		var card:Button=training_hall_buttons[key]
		if not is_instance_valid(card) or not card.is_visible_in_tree():continue
		if training_scroll.get_global_rect().has_point(card.get_global_rect().get_center()):
			report_touch_target.call_deferred(targets[key],card)
func toggle_training_search()->void:
	if not is_instance_valid(training_search) or not is_instance_valid(training_find_button):return
	if training_search.visible:
		training_search.text="";training_search.release_focus();DisplayServer.virtual_keyboard_hide()
		training_search.visible=false;training_find_button.text="FIND";apply_training_filter(training_filter)
	else:
		training_search.visible=true;training_find_button.text="CLEAR"
		training_search.grab_focus()
		report_touch_target.call_deferred("TRAINING_SEARCH",training_search)
func trial_matches_search(trial:Array,query:String)->bool:
	var aliases:Dictionary={25:"Archivist Null Scribe seal",35:"Archivist Chronarch two boss dual gate",13:"Chronarch",14:"Rune Leech",26:"Ink Shade",12:"Astral Matriarch",8:"Jade Sovereign",9:"Mirror Empress",10:"Tempest King",11:"Mist Regent",15:"Frostspire Monarch",16:"Rime Dragon",19:"Phase Stalker",23:"Opal Manta",27:"Hourglass Sprite",28:"two gates",29:"Opal Sphinx",30:"Prism Oracle",31:"Rift Duelist",5:"Void Lord"}
	var words:=("%s %s %s"%[trial[1],trial[2],aliases.get(int(trial[0]),"")]).to_lower()
	for token in query.to_lower().strip_edges().split(" ",false):
		if token not in words:return false
	return true
func apply_training_filter(key:String)->void:
	if not training_filter_buttons.has(key):return
	training_filter=key
	for filter in training_filter_buttons:training_filter_buttons[filter].set_pressed_no_signal(filter==key)
	var query:=training_search.text.strip_edges() if is_instance_valid(training_search) else ""
	var count:int=0
	for trial in training_catalog():
		var journal:SiegeTraining=trial[3]
		var show:bool=(key=="all" or (key=="uncleared" and journal.clears==0) or (key=="perfect" and journal.perfect>0)) and trial_matches_search(trial,query)
		training_hall_buttons[trial[0]].visible=show
		if show:count+=1
	training_empty.text="No trials match your search." if not query.is_empty() else "No trials in this category yet."
	training_empty.visible=count==0
	training_scroll.scroll_vertical=0
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_TRAINING_FILTER ",key," ",count)
		if not query.is_empty():print("SS_NATIVE_TRAINING_SEARCH ",count)
		report_visible_eclipse_trial.call_deferred()
func show_guardian_guide()->void:
	clear_ui()
	guardian_guide_cards.clear();guardian_inspect_buttons.clear()
	root_box.add_child(text_label("GUARDIAN CODEX",40))
	root_box.add_child(text_label("%d/%d campaign guardians • Tap art to inspect" % [campaign.available_guardians(catalog).size(),catalog.towers.size()],22))
	var guide_nav:=HBoxContainer.new()
	root_box.add_child(guide_nav)
	var guide_home:=btn(guide_nav,"← Home",show_menu)
	enemy_guide_button=btn(guide_nav,"ENEMY CODEX →",show_enemy_guide)
	report_touch_target.call_deferred("ENEMY_GUIDE",enemy_guide_button)
	report_touch_target.call_deferred("GUIDE_HOME",guide_home)
	guardian_search=LineEdit.new()
	guardian_search.placeholder_text="Search guardian or tactic"
	guardian_search.custom_minimum_size=Vector2(0,72)
	guardian_search.add_theme_font_size_override("font_size",24)
	root_box.add_child(guardian_search)
	report_touch_target.call_deferred("GUIDE_SEARCH",guardian_search)
	guardian_count=text_label("",22)
	root_box.add_child(guardian_count)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root_box.add_child(scroll)
	var cards:=VBoxContainer.new()
	cards.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	cards.add_theme_constant_override("separation",10)
	scroll.add_child(cards)
	for key in catalog.guardianRows:
		var id:=str(key)
		var spec:Dictionary=catalog.towers[id]
		var panel:=PanelContainer.new()
		panel.add_theme_stylebox_override("panel",make_style(Color("#211d32"),Color("#635178"),14))
		panel.custom_minimum_size=Vector2(0,118)
		cards.add_child(panel)
		var row:=HBoxContainer.new()
		panel.add_child(row)
		var inspect:=Button.new()
		inspect.flat=true;inspect.custom_minimum_size=Vector2(92,92)
		inspect.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		inspect.tooltip_text="Inspect "+str(spec.name)
		inspect.pressed.connect(func():show_guardian_art_preview(id))
		row.add_child(inspect);guardian_inspect_buttons[id]=inspect
		var picture:=TextureRect.new()
		picture.texture=guardian_portrait(id)
		picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.mouse_filter=Control.MOUSE_FILTER_IGNORE
		inspect.add_child(picture);picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var details:=VBoxContainer.new()
		details.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(details)
		var title:=text_label(str(spec.name)+"  •  "+str(int(spec.cost))+" G",24)
		title.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		details.add_child(title)
		var stats:=text_label("ATK %d   RANGE %.2f   %.2fs interval" % [spec.damage,spec.range,spec.interval],19)
		stats.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		details.add_child(stats)
		var unlock_label:=text_label("CAMPAIGN READY" if campaign.guardian_available(id) else "CAMPAIGN • %d STARS TO UNLOCK" % campaign.guardian_unlock_stars(id),16)
		unlock_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		unlock_label.add_theme_color_override("font_color",Color("#8ee5c4") if campaign.guardian_available(id) else Color("#f9c57d"))
		details.add_child(unlock_label)
		var tip:=text_label(GUARDIAN_TACTICS.get(id,"Base attack stats shown."),19)
		tip.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		tip.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		details.add_child(tip)
		guardian_guide_cards[id]=panel
	guardian_search.text_changed.connect(filter_guardian_guide)
	guardian_search.text_submitted.connect(func(_query:String):
		guardian_search.release_focus()
		DisplayServer.virtual_keyboard_hide()
		filter_guardian_guide(guardian_search.text))
	filter_guardian_guide("")
# Inspect genuine art at a larger scale without changing the current
# loadout or losing the existing search/scroll context behind the dialog.
func show_guardian_art_preview(id:String)->void:
	if not catalog.towers.has(id) or is_instance_valid(guardian_preview_dialog):return
	var spec:Dictionary=catalog.towers[id]
	var skin:String=campaign.guardian_skin
	guardian_preview_kind=id;guardian_preview_skin=skin
	guardian_preview_dialog=SiegePreviewDialog.new();guardian_preview_dialog.title=str(spec.name)
	guardian_preview_dialog.ok_button_text="BACK TO CODEX"
	var box:=VBoxContainer.new();box.custom_minimum_size.x=minf(580.0,get_viewport_rect().size.x-96.0)
	box.add_theme_constant_override("separation",12);guardian_preview_dialog.set_content(box)
	var role:=text_label(str(catalog.roles.get(id,"damage")).to_upper()+" • "+str(CAMPAIGN.SKINS[skin].name),23)
	role.add_theme_color_override("font_color",guardian_role_color(id));box.add_child(role)
	guardian_preview_art=TextureRect.new()
	guardian_preview_art.texture=guardian_portrait(id,skin)
	guardian_preview_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	guardian_preview_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	guardian_preview_art.custom_minimum_size=Vector2(0,minf(390.0,get_viewport_rect().size.y*.34))
	guardian_preview_art.modulate=Color.WHITE if ((id=="blade" and skin=="ember") or (id=="spirit" and skin=="moon")) else campaign.skin_color(skin)
	box.add_child(guardian_preview_art)
	guardian_preview_frames.clear();guardian_preview_frame=0
	var family:=guardian_preview_family(id,skin)
	if not family.is_empty():
		guardian_preview_motion=btn(box,"PLAY ATTACK POSES",toggle_guardian_preview_motion)
		guardian_preview_motion.custom_minimum_size=Vector2(0,58)
		guardian_preview_timer=Timer.new();guardian_preview_timer.wait_time=.19
		guardian_preview_timer.timeout.connect(advance_guardian_preview_frame)
		guardian_preview_dialog.add_child(guardian_preview_timer)
	else:guardian_preview_motion=null;guardian_preview_timer=null
	guardian_preview_dialog.tree_exiting.connect(func():guardian_preview_frames.clear())
	guardian_preview_stats=text_label("COST %d G • ATK %d • RANGE %.2f • %.2fs interval" % [spec.cost,spec.damage,spec.range,spec.interval],22)
	guardian_preview_stats.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;box.add_child(guardian_preview_stats)
	guardian_preview_tip=text_label(GUARDIAN_TACTICS.get(id,"Base attack stats shown."),21)
	guardian_preview_tip.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;box.add_child(guardian_preview_tip)
	guardian_preview_unlock=text_label("CAMPAIGN READY • Also available in training" if campaign.guardian_available(id) else "EARN %d STARS • Free in training" % campaign.guardian_unlock_stars(id),20)
	guardian_preview_unlock.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	guardian_preview_unlock.add_theme_color_override("font_color",Color("#8ee5c4") if campaign.guardian_available(id) else Color("#f9c57d"));box.add_child(guardian_preview_unlock)
	guardian_preview_dialog.confirmed.connect(guardian_preview_dialog.queue_free);guardian_preview_dialog.canceled.connect(guardian_preview_dialog.queue_free)
	add_child(guardian_preview_dialog);guardian_preview_dialog.popup_centered()
	if is_instance_valid(guardian_preview_motion):report_touch_target.call_deferred("GUARDIAN_PREVIEW_MOTION",guardian_preview_motion)
	report_touch_target.call_deferred("GUARDIAN_PREVIEW_CLOSE",guardian_preview_dialog.get_ok_button())
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_GUARDIAN_ART_PREVIEW ",id," ",skin," ",guardian_preview_art.texture.get_size())
func guardian_preview_family(id:String,skin:String)->String:
	if id=="blade" and skin=="ember":return "blade_ember"
	if id=="spirit" and skin=="moon":return "spirit_moon"
	return id if FIELD.GUARDIAN_POSE_PREFIX.has(id) else ""
func toggle_guardian_preview_motion()->void:
	if not is_instance_valid(guardian_preview_timer) or not is_instance_valid(guardian_preview_motion):return
	var family:=guardian_preview_family(guardian_preview_kind,guardian_preview_skin)
	if family.is_empty():return
	if not guardian_preview_timer.is_stopped():
		guardian_preview_timer.stop()
		guardian_preview_art.texture=guardian_portrait(guardian_preview_kind,guardian_preview_skin)
		guardian_preview_motion.text="PLAY ATTACK POSES";guardian_preview_frames.clear()
		return
	# Exactly the runtime combat pose family and equipped visual tint.
	# This is an artwork preview, not a fake live projectile or damage event.
	for pose in range(4):
		var art:Texture2D=FIELD.GUARDIAN_POSE_IDLE[family] if pose==0 and FIELD.GUARDIAN_POSE_IDLE.has(family) else load("res://assets/%s-%d.webp" % [FIELD.GUARDIAN_POSE_PREFIX[family],pose])
		if art:guardian_preview_frames.append(art)
	if guardian_preview_frames.size()!=4:
		guardian_preview_frames.clear();return
	guardian_preview_frame=0;guardian_preview_art.texture=guardian_preview_frames[0]
	guardian_preview_motion.text="STOP PREVIEW";guardian_preview_timer.start()
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_GUARDIAN_PREVIEW_FRAME ",guardian_preview_kind," ",guardian_preview_skin," 0 ",guardian_preview_art.texture.get_width())
func advance_guardian_preview_frame()->void:
	if not is_instance_valid(guardian_preview_art) or guardian_preview_frames.size()!=4:return
	if guardian_preview_frame==3:toggle_guardian_preview_motion();return
	guardian_preview_frame+=1;guardian_preview_art.texture=guardian_preview_frames[guardian_preview_frame]
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_GUARDIAN_PREVIEW_FRAME ",guardian_preview_kind," ",guardian_preview_skin," ",guardian_preview_frame," ",guardian_preview_art.texture.get_width())
func filter_guardian_guide(query:String)->void:
	var term:=query.strip_edges().to_lower()
	var count:=0
	for id in guardian_guide_cards:
		var spec:Dictionary=catalog.towers[id]
		var visible:=term.is_empty() or term in (str(spec.name)+" "+str(GUARDIAN_TACTICS.get(id,""))).to_lower()
		guardian_guide_cards[id].visible=visible
		if visible:
			count+=1
			if not term.is_empty() and id in ["spirit","blade"]:report_touch_target.call_deferred("GUARDIAN_INSPECT_"+str(id).to_upper(),guardian_inspect_buttons[id])
	guardian_count.text="%d / %d guardians" % [count,guardian_guide_cards.size()]
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_GUIDE_COUNT ",count)
func show_enemy_guide()->void:
	clear_ui()
	enemy_guide_cards.clear()
	enemy_filter_buttons.clear()
	root_box.add_child(text_label("ENEMY CODEX",40))
	root_box.add_child(text_label("Base stats • Tap art to inspect",21))
	var nav:=HBoxContainer.new()
	root_box.add_child(nav)
	btn(nav,"← Home",show_menu)
	btn(nav,"← Guardians",show_guardian_guide)
	enemy_search=LineEdit.new()
	enemy_search.placeholder_text="Search enemy or counter"
	enemy_search.custom_minimum_size=Vector2(0,72)
	enemy_search.add_theme_font_size_override("font_size",24)
	root_box.add_child(enemy_search)
	report_touch_target.call_deferred("ENEMY_SEARCH",enemy_search)
	var filters:=HBoxContainer.new()
	root_box.add_child(filters)
	for key in ["all","boss","support"]:
		var button:=btn(filters,key.to_upper(),func():
			enemy_filter=key
			filter_enemy_guide(enemy_search.text))
		button.toggle_mode=true
		button.custom_minimum_size=Vector2(0,52)
		enemy_filter_buttons[key]=button
		report_touch_target.call_deferred("ENEMY_FILTER_"+str(key).to_upper(),button)
	enemy_count=text_label("",22)
	root_box.add_child(enemy_count)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	root_box.add_child(scroll)
	var cards:=VBoxContainer.new()
	cards.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	cards.add_theme_constant_override("separation",10)
	scroll.add_child(cards)
	var enemy_order:Array=catalog.enemyRows.duplicate()
	for key in catalog.enemies:
		if not enemy_order.has(key):enemy_order.append(key)
	for key in enemy_order:
		var id:=str(key)
		if not catalog.enemies.has(id):continue # Animation states are not separate enemies.
		var spec:Dictionary=catalog.enemies[id]
		var boss:bool=id in DATA.BOSS_TYPES
		var panel:=PanelContainer.new()
		panel.custom_minimum_size=Vector2(0,124)
		panel.add_theme_stylebox_override("panel",make_style(Color("#36263b") if boss else Color("#211d32"),Color("#e8c27c") if boss else Color("#635178"),14))
		cards.add_child(panel)
		var row:=HBoxContainer.new()
		panel.add_child(row)
		var inspect:=Button.new()
		inspect.flat=true;inspect.custom_minimum_size=Vector2(92,92)
		inspect.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		inspect.tooltip_text="Inspect "+str(spec.name)
		inspect.pressed.connect(func():show_enemy_preview(id))
		row.add_child(inspect)
		var picture:=TextureRect.new()
		picture.texture=enemy_portrait(id)
		picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.mouse_filter=Control.MOUSE_FILTER_IGNORE
		inspect.add_child(picture)
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var details:=VBoxContainer.new()
		details.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(details)
		var title:=text_label(str(spec.name)+( " • BOSS" if boss else ""),24)
		title.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		details.add_child(title)
		var stats:=text_label("HP %d • Shield %d • Armor %d%%" % [spec.hp,spec.get("shield",0),roundi(float(spec.get("armor",0))*100)],19)
		stats.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		stats.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		details.add_child(stats)
		var tip:=text_label(DATA.enemy_tip(id,spec),19)
		tip.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		tip.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		details.add_child(tip)
		enemy_guide_cards[id]={"panel":panel,"portrait":picture,"tip":tip,"stats":stats,"inspect":inspect}
	enemy_search.text_changed.connect(filter_enemy_guide)
	enemy_search.text_submitted.connect(func(_query:String):
		enemy_search.release_focus()
		DisplayServer.virtual_keyboard_hide()
		filter_enemy_guide(enemy_search.text))
	enemy_filter="all"
	filter_enemy_guide("")
# A modal character inspection reuses the actual combat portrait,
# leaving the filtered Codex and its scroll position intact underneath.
func show_enemy_preview(id:String)->void:
	if not catalog.enemies.has(id) or is_instance_valid(enemy_preview_dialog):return
	var spec:Dictionary=catalog.enemies[id]
	enemy_preview_dialog=SiegePreviewDialog.new()
	enemy_preview_dialog.title=str(spec.name)
	enemy_preview_dialog.ok_button_text="BACK TO CODEX"
	var box:=VBoxContainer.new()
	box.custom_minimum_size.x=minf(580.0,get_viewport_rect().size.x-96.0)
	box.add_theme_constant_override("separation",12)
	enemy_preview_dialog.set_content(box)
	var kind:="BOSS" if id in DATA.BOSS_TYPES else ("SUPPORT" if id in DATA.SUPPORT_TYPES else "ENEMY")
	var category:=text_label(kind,25);category.add_theme_color_override("font_color",Color("#e8c27c") if kind=="BOSS" else Color("#b8c8ff"));box.add_child(category)
	enemy_preview_art=TextureRect.new()
	enemy_preview_art.texture=enemy_portrait(id)
	enemy_preview_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	enemy_preview_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	enemy_preview_art.custom_minimum_size=Vector2(0,minf(390.0,get_viewport_rect().size.y*.34))
	box.add_child(enemy_preview_art)
	enemy_preview_kind=id;enemy_preview_frames.clear();enemy_preview_frame=0
	var family:=enemy_preview_family(id)
	if not family.is_empty():
		enemy_preview_motion=btn(box,"PLAY "+enemy_preview_motion_label(family),toggle_enemy_preview_motion)
		enemy_preview_motion.custom_minimum_size=Vector2(0,58)
		enemy_preview_timer=Timer.new();enemy_preview_timer.wait_time=.18
		enemy_preview_timer.timeout.connect(advance_enemy_preview_frame)
		enemy_preview_dialog.add_child(enemy_preview_timer)
	else:enemy_preview_motion=null;enemy_preview_timer=null
	enemy_preview_dialog.tree_exiting.connect(func():enemy_preview_frames.clear())
	enemy_preview_stats=text_label("HP %d • Shield %d • Armor %d%%" % [spec.hp,spec.get("shield",0),roundi(float(spec.get("armor",0))*100)],23)
	enemy_preview_stats.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;box.add_child(enemy_preview_stats)
	enemy_preview_tip=text_label(DATA.enemy_tip(id,spec),22)
	enemy_preview_tip.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;box.add_child(enemy_preview_tip)
	var note:=text_label("Base attributes • Actual battle stats scale with wave and difficulty",18)
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;box.add_child(note)
	enemy_preview_dialog.confirmed.connect(enemy_preview_dialog.queue_free)
	enemy_preview_dialog.canceled.connect(enemy_preview_dialog.queue_free)
	add_child(enemy_preview_dialog);enemy_preview_dialog.popup_centered()
	if is_instance_valid(enemy_preview_motion):report_touch_target.call_deferred("ENEMY_PREVIEW_MOTION",enemy_preview_motion)
	report_touch_target.call_deferred("ENEMY_PREVIEW_CLOSE",enemy_preview_dialog.get_ok_button())
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ENEMY_ART_PREVIEW ",id," ",enemy_preview_art.texture.get_size())
func enemy_preview_family(id:String)->String:
	if id=="tempest":return "tempest_charge"
	if id=="chronarch":return "chronarch_charge"
	if id=="cog":return "cog"
	if id=="hourglass":return "hourglass_action"
	if id=="archivist":return "archivist_charge"
	if id=="nullscribe":return "nullscribe_action"
	if id=="ink":return "ink_veil"
	if id=="leech":return "leech_action"
	if id=="monarch":return "monarch_charge"
	if id=="rimedragon":return "dragon_charge"
	if id=="sphinx":return "sphinx_charge"
	if id=="empress":return "mirror_charge"
	if id=="sovereign":return "jade_charge"
	return id if FIELD.ENEMY_POSE_PREFIX.has(id) else ""
func enemy_preview_motion_label(family:String)->String:
	match family:
		"ink_veil":return "VEIL BREAK"
		"nullscribe_action":return "CLEANSE"
		"leech_action":return "DRAIN"
	return "CHARGE" if family.ends_with("_charge") else "MOVEMENT"
func toggle_enemy_preview_motion()->void:
	if not is_instance_valid(enemy_preview_timer) or not is_instance_valid(enemy_preview_motion):return
	var family:=enemy_preview_family(enemy_preview_kind)
	if family.is_empty():return
	if not enemy_preview_timer.is_stopped():
		enemy_preview_timer.stop();enemy_preview_art.texture=enemy_portrait(enemy_preview_kind)
		enemy_preview_motion.text="PLAY "+enemy_preview_motion_label(family)
		enemy_preview_frames.clear()
		return
	# Reuse the exact combat asset family; only load its other three
	# poses on explicit preview, never when opening the Codex list.
	for pose in range(4):
		var art:Texture2D=load("res://assets/%s-%d.webp" % [FIELD.ENEMY_POSE_PREFIX[family],pose])
		if art:enemy_preview_frames.append(art)
	if enemy_preview_frames.size()!=4:
		enemy_preview_frames.clear();return
	enemy_preview_frame=0;enemy_preview_art.texture=enemy_preview_frames[0]
	enemy_preview_motion.text="STOP PREVIEW"
	enemy_preview_timer.wait_time=float({"leech_action":.42,"ink_veil":.55,"nullscribe_action":.40,"archivist_charge":.80,"monarch_charge":.85,"dragon_charge":.75,"sphinx_charge":.65,"mirror_charge":SiegeBattle.MIRROR_MANIFEST_TIME/4.0,"jade_charge":.65,"tempest_charge":.60}.get(family,.18))
	enemy_preview_timer.start()
func advance_enemy_preview_frame()->void:
	if not is_instance_valid(enemy_preview_art) or enemy_preview_frames.size()!=4:return
	var family:=enemy_preview_family(enemy_preview_kind)
	if (family.ends_with("_charge") or family in ["nullscribe_action","ink_veil","leech_action"]) and enemy_preview_frame==3:
		toggle_enemy_preview_motion();return
	enemy_preview_frame=(enemy_preview_frame+1)%4
	enemy_preview_art.texture=enemy_preview_frames[enemy_preview_frame]
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ENEMY_PREVIEW_FRAME ",enemy_preview_kind," ",enemy_preview_frame," ",enemy_preview_art.texture.get_width())
func filter_enemy_guide(query:String)->void:
	var term:=query.strip_edges().to_lower()
	var count:=0
	for key in enemy_filter_buttons:enemy_filter_buttons[key].set_pressed_no_signal(key==enemy_filter)
	for id in enemy_guide_cards:
		var card:Dictionary=enemy_guide_cards[id]
		var spec:Dictionary=catalog.enemies[id]
		var matches_kind:bool=enemy_filter=="all" or (enemy_filter=="boss" and id in DATA.BOSS_TYPES) or (enemy_filter=="support" and id in DATA.SUPPORT_TYPES)
		var matches_term:bool=term.is_empty() or term in (str(spec.name)+" "+card.tip.text).to_lower()
		card.panel.visible=matches_kind and matches_term
		if card.panel.visible:
			count+=1
			if not term.is_empty() and id in ["riftduelist","sphinx","empress","reflection","sovereign"]:report_touch_target.call_deferred("ENEMY_INSPECT_"+str(id).to_upper(),card.inspect)
	enemy_count.text="%d / %d enemies" % [count,enemy_guide_cards.size()]
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ENEMY_GUIDE_COUNT ",enemy_filter," ",count)
func update_hero_spotlight()->void:
	if not is_instance_valid(hero_spotlight) or not hero_spotlight.is_inside_tree():return
	var h:Dictionary=catalog.heroes[chosen_hero]
	hero_spotlight.texture=hero_portrait(chosen_hero,campaign.hero_skin)
	hero_spotlight_name.text="%s  •  %s" % [h.name,h.title]
	hero_spotlight_stats.text="ATK %d   RANGE %.2f   SKILL %d" % [h.damage,h.range,h.skillDamage]
	hero_spotlight_skill.text="%s  •  %.0fs cooldown\n%s" % [h.skill,h.cooldown,h.desc]
	hero_spotlight_panel.add_theme_stylebox_override("panel",make_style(Color("#191626"),Color(str(h.color)),16))
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_HERO_SPOTLIGHT ",chosen_hero," ",hero_spotlight.texture.get_width())
func build_hero_spotlight()->void:
	hero_spotlight_panel=PanelContainer.new()
	hero_spotlight_panel.custom_minimum_size=Vector2(0,220)
	root_box.add_child(hero_spotlight_panel)
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",14)
	hero_spotlight_panel.add_child(row)
	hero_spotlight_button=Button.new();hero_spotlight_button.flat=true
	hero_spotlight_button.custom_minimum_size=Vector2(210,210)
	hero_spotlight_button.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	hero_spotlight_button.tooltip_text="Inspect selected hero artwork and real poses"
	hero_spotlight_button.pressed.connect(show_hero_art_preview)
	row.add_child(hero_spotlight_button)
	hero_spotlight=TextureRect.new()
	hero_spotlight.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	hero_spotlight.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero_spotlight.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hero_spotlight_button.add_child(hero_spotlight)
	hero_spotlight.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	report_touch_target.call_deferred("HERO_ART_PREVIEW",hero_spotlight_button)
	var detail:=VBoxContainer.new()
	detail.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	detail.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_child(detail)
	hero_spotlight_name=text_label("",28)
	hero_spotlight_stats=text_label("",19)
	hero_spotlight_skill=text_label("",20)
	for label in [hero_spotlight_name,hero_spotlight_stats,hero_spotlight_skill]:
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		detail.add_child(label)
	update_hero_spotlight()
func hero_art_prefix(id:String,skin:String,preview_mode:String)->String:
	if preview_mode=="move":
		if id!="akira":return id+"-relocate" if id in ["yuki","ren","sora","aiko","mira","hana"] else ""
		if skin=="default":return "akira-relocate"
		return "akira-"+skin+"-relocate" if skin in ["ember","moon","solar"] else ""
	if id=="akira":return "akira-"+skin+"-swing" if skin in ["ember","moon","solar"] else "akira-swing"
	if id=="yuki":return "yuki-cast"
	return id+"-hd" if id in ["ren","sora","aiko","mira","hana"] else ""
func show_hero_art_preview()->void:
	if is_instance_valid(hero_art_dialog) or not catalog.heroes.has(chosen_hero):return
	hero_art_kind=chosen_hero;hero_art_skin=campaign.hero_skin
	hero_art_dialog=SiegePreviewDialog.new();hero_art_dialog.title=str(catalog.heroes[hero_art_kind].name)
	hero_art_dialog.ok_button_text="BACK TO HEROES"
	var box:=VBoxContainer.new();box.custom_minimum_size.x=minf(580.0,get_viewport_rect().size.x-96.0)
	box.add_theme_constant_override("separation",10);hero_art_dialog.set_content(box)
	var h:Dictionary=catalog.heroes[hero_art_kind]
	var subtitle:=text_label("%s • %s" % [h.title,CAMPAIGN.SKINS[hero_art_skin].name],23)
	subtitle.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;subtitle.add_theme_color_override("font_color",Color(str(h.color)));box.add_child(subtitle)
	hero_art_image=TextureRect.new();hero_art_image.texture=hero_portrait(hero_art_kind,hero_art_skin)
	hero_art_image.custom_minimum_size=Vector2(0,minf(390.0,get_viewport_rect().size.y*.34))
	hero_art_image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;hero_art_image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero_art_image.modulate=Color.WHITE if hero_art_kind=="akira" and hero_art_skin in ["ember","moon","solar"] else campaign.skin_color(hero_art_skin)
	box.add_child(hero_art_image)
	var actions:=HBoxContainer.new();box.add_child(actions)
	hero_art_attack=btn(actions,"ATTACK POSES",func():play_hero_art("attack"));hero_art_attack.custom_minimum_size=Vector2(0,58)
	hero_art_move=btn(actions,"MOVE POSES",func():play_hero_art("move"));hero_art_move.custom_minimum_size=Vector2(0,58)
	hero_art_move.visible=not hero_art_prefix(hero_art_kind,hero_art_skin,"move").is_empty()
	hero_art_timer=Timer.new();hero_art_timer.wait_time=.20;hero_art_timer.timeout.connect(advance_hero_art)
	hero_art_dialog.add_child(hero_art_timer);hero_art_frames.clear();hero_art_index=0;hero_art_mode=""
	var stats:=text_label("ATK %d • RANGE %.2f • SKILL %d" % [h.damage,h.range,h.skillDamage],22)
	box.add_child(stats)
	var tip:=text_label("%s • %.0fs cooldown
%s" % [h.skill,h.cooldown,h.desc],20)
	tip.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;box.add_child(tip)
	var note:=text_label("All heroes free • Cosmetic artwork changes no stats",18);note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;box.add_child(note)
	hero_art_dialog.confirmed.connect(hero_art_dialog.queue_free);hero_art_dialog.canceled.connect(hero_art_dialog.queue_free)
	hero_art_dialog.tree_exiting.connect(func():hero_art_frames.clear())
	add_child(hero_art_dialog);hero_art_dialog.popup_centered()
	report_touch_target.call_deferred("HERO_ART_ATTACK",hero_art_attack)
	if hero_art_move.visible:report_touch_target.call_deferred("HERO_ART_MOVE",hero_art_move)
	report_touch_target.call_deferred("HERO_ART_CLOSE",hero_art_dialog.get_ok_button())
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_HERO_ART_PREVIEW ",hero_art_kind," ",hero_art_skin," ",hero_art_image.texture.get_width())
func stop_hero_art()->void:
	if not is_instance_valid(hero_art_timer):return
	hero_art_timer.stop();hero_art_frames.clear();hero_art_mode=""
	hero_art_image.texture=hero_portrait(hero_art_kind,hero_art_skin)
	hero_art_attack.text="ATTACK POSES";hero_art_move.text="MOVE POSES"
func play_hero_art(preview_mode:String)->void:
	if not is_instance_valid(hero_art_timer):return
	if hero_art_mode==preview_mode and not hero_art_timer.is_stopped():stop_hero_art();return
	stop_hero_art()
	var prefix:=hero_art_prefix(hero_art_kind,hero_art_skin,preview_mode)
	if prefix.is_empty():return
	for i in range(4):
		var art:Texture2D=load("res://assets/%s-%d.webp" % [prefix,i])
		if art:hero_art_frames.append(art)
	if hero_art_frames.size()!=4:hero_art_frames.clear();return
	hero_art_mode=preview_mode;hero_art_index=0;hero_art_image.texture=hero_art_frames[0]
	if preview_mode=="attack":hero_art_attack.text="STOP ATTACK"
	else:hero_art_move.text="STOP MOVE"
	hero_art_timer.start()
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_HERO_ART_FRAME ",hero_art_kind," ",hero_art_skin," ",hero_art_mode," 0 ",hero_art_image.texture.get_width())
func advance_hero_art()->void:
	if not is_instance_valid(hero_art_image) or hero_art_frames.size()!=4:return
	if hero_art_index==3:stop_hero_art();return
	hero_art_index+=1;hero_art_image.texture=hero_art_frames[hero_art_index]
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_HERO_ART_FRAME ",hero_art_kind," ",hero_art_skin," ",hero_art_mode," ",hero_art_index," ",hero_art_image.texture.get_width())
func show_heroes()->void:
	clear_ui()
	hero_buttons.clear()
	root_box.add_child(text_label("CHOOSE YOUR HERO",42))
	root_box.add_child(text_label("Every hero is free to play",22))
	var back:=btn(root_box,"← Home",show_menu)
	report_touch_target.call_deferred("HERO_HOME",back)
	build_hero_spotlight()
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root_box.add_child(scroll)
	var cards:=VBoxContainer.new()
	cards.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(cards)
	for id in catalog.heroRows:
		var hero_id:=str(id)
		var h:Dictionary=catalog.heroes[hero_id]
		var card:=btn(cards,"%s • %s\nAttack %d   Range %.2f   Skill %d\n%s • %.0fs cooldown" % [h.name,h.title,h.damage,h.range,h.skillDamage,h.skill,h.cooldown],func():select_hero(hero_id))
		card.custom_minimum_size=Vector2(0,140)
		card.alignment=HORIZONTAL_ALIGNMENT_LEFT
		card.icon=hero_portrait(hero_id,campaign.hero_skin)
		card.expand_icon=true
		card.add_theme_constant_override("icon_max_width",100)
		card.toggle_mode=true
		card.set_pressed_no_signal(hero_id==chosen_hero)
		hero_buttons[hero_id]=card
		if hero_id=="yuki":report_touch_target.call_deferred("HERO_YUKI",card)
func select_hero(hero_id:String)->void:
	if not catalog.heroes.has(hero_id) or battle:return
	if chosen_hero!=hero_id:
		chosen_hero=hero_id
		save_adventure_preferences()
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_HERO_CHOSEN ",hero_id)
	for id in hero_buttons:
		if is_instance_valid(hero_buttons[id]):hero_buttons[id].set_pressed_no_signal(id==chosen_hero)
	update_hero_spotlight()
func show_backup()->void:
	clear_ui()
	root_box.add_child(text_label("CAMPAIGN BACKUP",42))
	btn(root_box,"← Home",show_menu)
	root_box.add_child(text_label("Copy your progress before changing versions.",22))
	backup_text=TextEdit.new()
	backup_text.text=campaign.export_backup()
	backup_text.size_flags_vertical=Control.SIZE_EXPAND_FILL
	backup_text.custom_minimum_size=Vector2(0,220)
	backup_text.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	root_box.add_child(backup_text)
	backup_notice=text_label("Restore only into a fresh installation.",20)
	backup_notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	root_box.add_child(backup_notice)
	btn(root_box,"COPY BACKUP",func():
		DisplayServer.clipboard_set(campaign.export_backup())
		backup_notice.text="Backup copied. Keep it somewhere safe.")
	btn(root_box,"PASTE BACKUP",func():backup_text.text=DisplayServer.clipboard_get())
	btn(root_box,"RESTORE PASTED BACKUP",restore_backup)
	battle_backup_button=btn(root_box,"BATTLE PREPARATION BACKUP",show_battle_backup)
	report_touch_target.call_deferred("BATTLE_BACKUP",battle_backup_button)
	mastery_backup_button=btn(root_box,"TRAINING / DAILY / SURVIVAL BACKUP",show_mastery_backup)
	mastery_backup_button.add_theme_font_size_override("font_size",22)
	report_touch_target.call_deferred("MASTERY_BACKUP",mastery_backup_button)
func restore_backup()->void:
	var message:=campaign.import_backup(backup_text.text)
	backup_notice.text=message if not message.is_empty() else "Campaign restored and saved."
func show_battle_backup()->void:
	clear_ui()
	root_box.add_child(text_label("BATTLE PREPARATION",40))
	btn(root_box,"← Campaign backup",show_backup)
	var explanation:=text_label("Separate from campaign stars. Restarts the saved wave from preparation. Restore campaign first, then this backup.",22)
	explanation.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	root_box.add_child(explanation)
	battle_backup_text=TextEdit.new()
	battle_backup_text.text=checkpoint.export_checkpoint(catalog,campaign.unlocked)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_BATTLE_BACKUP_READY ",battle_backup_text.text.length())
	battle_backup_text.size_flags_vertical=Control.SIZE_EXPAND_FILL
	battle_backup_text.custom_minimum_size=Vector2(0,220)
	battle_backup_text.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	root_box.add_child(battle_backup_text)
	battle_backup_notice=text_label("No saved battle preparation." if battle_backup_text.text.is_empty() else "Saved formation ready to copy.",20)
	battle_backup_notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	root_box.add_child(battle_backup_notice)
	var copy_button:=btn(root_box,"COPY PREPARATION",func():
		var value:=checkpoint.export_checkpoint(catalog,campaign.unlocked)
		if value.is_empty():battle_backup_notice.text="No valid saved preparation."
		else:
			DisplayServer.clipboard_set(value)
			battle_backup_notice.text="Preparation copied. Keep with campaign backup.")
	copy_button.disabled=battle_backup_text.text.is_empty()
	btn(root_box,"PASTE PREPARATION",func():battle_backup_text.text=DisplayServer.clipboard_get())
	btn(root_box,"RESTORE PREPARATION",restore_battle_backup)
func restore_battle_backup()->void:
	var message:=checkpoint.import_checkpoint(battle_backup_text.text,catalog,campaign.unlocked)
	battle_backup_notice.text=message if not message.is_empty() else "Battle preparation restored and saved."
func show_mastery_backup()->void:
	clear_ui()
	root_box.add_child(text_label("LOCAL MASTERY BACKUP",38))
	btn(root_box,"← Campaign backup",show_backup)
	var description:=text_label("Training mastery, daily streak and Survival best only. Keep this separate from campaign stars and battle preparation.",22)
	description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;root_box.add_child(description)
	mastery_backup_text=TextEdit.new()
	var current_backup:=export_mastery()
	var has_data:=MASTERY_BACKUP.has_progress(decode_mastery(current_backup))
	mastery_backup_text.text=current_backup if has_data else ""
	mastery_backup_text.custom_minimum_size=Vector2(0,220)
	mastery_backup_text.size_flags_vertical=Control.SIZE_EXPAND_FILL
	mastery_backup_text.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	root_box.add_child(mastery_backup_text)
	var initial:="Local mastery ready to copy. Restore only into a fresh installation." if has_data else ("Local mastery unreadable; existing data preserved." if current_backup.is_empty() else "No local mastery earned yet. Paste a previous backup to restore.")
	mastery_backup_notice=text_label(initial,20);mastery_backup_notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;root_box.add_child(mastery_backup_notice)
	mastery_copy_button=btn(root_box,"COPY MASTERY",func():
		var text:=export_mastery()
		if MASTERY_BACKUP.has_progress(decode_mastery(text)):
			DisplayServer.clipboard_set(text)
			mastery_backup_notice.text="Mastery copied. Keep it with your other backups."
		else:mastery_backup_notice.text="No valid earned mastery available.")
	mastery_copy_button.disabled=not has_data
	var paste_button:=btn(root_box,"PASTE MASTERY",func():mastery_backup_text.text=DisplayServer.clipboard_get())
	report_touch_target.call_deferred("MASTERY_PASTE",paste_button)
	mastery_restore_button=btn(root_box,"RESTORE MASTERY",restore_mastery_backup)
	report_touch_target.call_deferred("MASTERY_RESTORE",mastery_restore_button)
	report_touch_target.call_deferred("MASTERY_TEXT",mastery_backup_text)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_MASTERY_BACKUP_READY ",has_data)
func restore_mastery_backup()->void:
	var outcome:=import_mastery(mastery_backup_text.text)
	mastery_backup_notice.text=outcome if not outcome.is_empty() else "Local mastery restored and saved."
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_MASTERY_RESTORE ",outcome.is_empty()," ",mastery_backup_text.text.length())
	if outcome.is_empty():
		mastery_backup_text.text=export_mastery();mastery_copy_button.disabled=false
func show_collection()->void:
	clear_ui()
	collection_buttons.clear()
	collection_ornaments.clear()
	collection_previews.clear()
	root_box.add_child(text_label("SKIN COLLECTION",40))
	root_box.add_child(text_label("%d stars • Tap art to preview • No stat changes" % campaign.total_stars(),22))
	var home:=btn(root_box,"← Home",show_menu)
	report_touch_target.call_deferred("COLLECTION_HOME",home)
	if OS.is_debug_build():
		test_store_button=btn(root_box,"COSMETIC SHOP • TEST ONLY",show_test_store)
		test_store_button.custom_minimum_size=Vector2(0,56)
		report_touch_target.call_deferred("TEST_STORE",test_store_button)
	var tabs:=HBoxContainer.new()
	root_box.add_child(tabs)
	btn(tabs,"HERO SKINS",func():skin_slot="hero";show_collection())
	var guard_tab:=btn(tabs,"GUARDIAN SKINS",func():skin_slot="guardian";show_collection())
	report_touch_target.call_deferred("GUARDIAN_TAB",guard_tab)
	if preview_hero.is_empty():preview_hero=chosen_hero
	var selector:=HBoxContainer.new()
	root_box.add_child(selector)
	collection_preview_prev=btn(selector,"‹",func():cycle_skin_preview(-1))
	collection_preview_prev.custom_minimum_size=Vector2(78,60)
	collection_preview_prev.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var name:String=catalog.heroes[preview_hero].name if skin_slot=="hero" else catalog.towers[preview_guardian].name
	collection_preview_label=text_label(name,25)
	collection_preview_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	selector.add_child(collection_preview_label)
	collection_preview_next=btn(selector,"›",func():cycle_skin_preview(1))
	collection_preview_next.custom_minimum_size=Vector2(78,60)
	collection_preview_next.size_flags_horizontal=Control.SIZE_SHRINK_END
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root_box.add_child(scroll)
	var cards:=VBoxContainer.new()
	cards.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(cards)
	for key in CAMPAIGN.SKINS:
		var id:=str(key)
		var spec:Dictionary=CAMPAIGN.SKINS[id]
		var equipped:bool=(campaign.hero_skin if skin_slot=="hero" else campaign.guardian_skin)==id
		var unlocked:bool=campaign.skin_available(id)
		var row:=HBoxContainer.new()
		cards.add_child(row)
		var atlas:=AtlasTexture.new()
		atlas.atlas=HERO_ATLAS if skin_slot=="hero" else GUARDIAN_ART
		var sprite_row:int=catalog.heroRows.find(preview_hero) if skin_slot=="hero" else catalog.guardianRows.find(preview_guardian)
		atlas.region=Rect2(0,sprite_row*64,64,64)
		var preview:=TextureRect.new()
		preview.texture=hero_portrait(preview_hero,id) if skin_slot=="hero" else guardian_portrait(preview_guardian,id)
		preview.custom_minimum_size=Vector2(112,112)
		preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		preview.self_modulate=Color.WHITE if (skin_slot=="hero" and preview_hero=="akira" and id in ["ember","moon","solar"]) or (skin_slot=="guardian" and preview_guardian=="blade" and id=="ember") or (skin_slot=="guardian" and preview_guardian=="spirit" and id=="moon") else campaign.skin_color(id)
		row.add_child(preview)
		collection_previews[id]=preview
		preview.mouse_filter=Control.MOUSE_FILTER_STOP
		preview.gui_input.connect(func(event:InputEvent):
			if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT):
				show_skin_detail(id))
		if id in ORNAMENT_IDS:
			var overlay_atlas:=AtlasTexture.new()
			overlay_atlas.atlas=SKIN_ORNAMENT
			overlay_atlas.region=Rect2(0,ORNAMENT_IDS.find(id)*ORNAMENT_TILE,ORNAMENT_TILE,ORNAMENT_TILE)
			var overlay:=TextureRect.new()
			overlay.texture=overlay_atlas
			overlay.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			overlay.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
			overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			preview.add_child(overlay)
			collection_ornaments[id]=overlay
		var status:="EQUIPPED" if equipped else ("EQUIP" if unlocked else "%d STARS TO UNLOCK" % int(spec.stars))
		var card:=btn(row,"%s\n%s" % [spec.name,status],func():
			if campaign.equip_skin(skin_slot,id):
				if OS.is_debug_build():print("SS_NATIVE_SKIN_EQUIPPED ",skin_slot," ",id)
				show_collection())
		card.custom_minimum_size=Vector2(0,112)
		card.disabled=not unlocked or equipped
		collection_buttons[id]=card
		if id=="ember":
			report_touch_target.call_deferred("EMBER_"+skin_slot.to_upper(),card)
			report_touch_target.call_deferred("EMBER_PREVIEW_"+skin_slot.to_upper(),preview)
		if id=="moon" and skin_slot=="hero":report_touch_target.call_deferred("MOON_HERO",card)
func show_skin_detail(id:String)->void:
	if not CAMPAIGN.SKINS.has(id):return
	var spec:Dictionary=CAMPAIGN.SKINS[id]
	var slot:=skin_slot
	var selected_hero:=preview_hero
	var selected_guardian:=preview_guardian
	var character:String=catalog.heroes[selected_hero].name if slot=="hero" else catalog.towers[selected_guardian].name
	clear_ui()
	root_box.add_child(text_label(str(spec.name).to_upper(),36))
	root_box.add_child(text_label(character+" • Costume preview",24))
	skin_detail_back=btn(root_box,"← Collection",show_collection)
	report_touch_target.call_deferred("SKIN_DETAIL_BACK",skin_detail_back)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SKIN_DETAIL ",slot," ",id)
	skin_detail_art=TextureRect.new()
	skin_detail_art.texture=hero_portrait(selected_hero,id) if slot=="hero" else guardian_portrait(selected_guardian,id)
	skin_detail_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	skin_detail_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	skin_detail_art.size_flags_vertical=Control.SIZE_EXPAND_FILL
	skin_detail_art.custom_minimum_size=Vector2(0,380)
	skin_detail_art.self_modulate=Color.WHITE if (slot=="hero" and selected_hero=="akira" and id in ["ember","moon","solar"]) or (slot=="guardian" and selected_guardian=="blade" and id=="ember") or (slot=="guardian" and selected_guardian=="spirit" and id=="moon") else campaign.skin_color(id)
	root_box.add_child(skin_detail_art)
	if id in ORNAMENT_IDS and not (slot=="hero" and selected_hero=="akira" and id=="ember"):
		var ornament:=TextureRect.new()
		var layer:=AtlasTexture.new()
		layer.atlas=SKIN_ORNAMENT;layer.region=Rect2(0,ORNAMENT_IDS.find(id)*ORNAMENT_TILE,ORNAMENT_TILE,ORNAMENT_TILE)
		ornament.texture=layer
		ornament.self_modulate=Color(1,1,1,0.66)
		ornament.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		ornament.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ornament.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ornament.mouse_filter=Control.MOUSE_FILTER_IGNORE
		skin_detail_art.add_child(ornament)
	var available:=campaign.skin_available(id)
	var equipped:bool=(campaign.hero_skin if slot=="hero" else campaign.guardian_skin)==id
	skin_detail_status=text_label("OWNED • EQUIPPED" if equipped else ("OWNED • READY TO EQUIP" if available else "EARN FREE • %d more %s" % [int(spec.stars)-campaign.total_stars(),"star" if int(spec.stars)-campaign.total_stars()==1 else "stars"]),24)
	skin_detail_status.add_theme_color_override("font_color",Color("#8ee5c4") if available else Color("#f9c57d"))
	root_box.add_child(skin_detail_status)
	root_box.add_child(text_label("Cosmetic only • No damage or range changes",20))
	skin_detail_equip=btn(root_box,"EQUIPPED" if equipped else ("EQUIP COSTUME" if available else "LOCKED • PLAY CAMPAIGN"),func():
		if campaign.equip_skin(slot,id):show_skin_detail(id))
	skin_detail_equip.disabled=equipped or not available
func show_test_store()->void:
	if not OS.is_debug_build():return
	clear_ui()
	root_box.add_child(text_label("COSMETIC SHOP",40))
	root_box.add_child(text_label("SANDBOX • No ads, charges or real purchases",21))
	var demo_back:=btn(root_box,"← Collection",func():
		if demo_ticket>0:test_store.finish_demo_ad(demo_ticket,false)
		demo_ticket=0
		show_collection())
	report_touch_target.call_deferred("DEMO_BACK",demo_back)
	var preview:=TextureRect.new()
	preview.texture=hero_portrait("akira","solar")
	preview.custom_minimum_size=Vector2(0,170)
	preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.self_modulate=Color.WHITE
	root_box.add_child(preview)
	var overlay:=TextureRect.new()
	var layer:=AtlasTexture.new()
	layer.atlas=SKIN_ORNAMENT;layer.region=Rect2(0,ORNAMENT_IDS.find("solar")*ORNAMENT_TILE,ORNAMENT_TILE,ORNAMENT_TILE)
	overlay.texture=layer;overlay.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	overlay.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE;preview.add_child(overlay)
	root_box.add_child(text_label("Solar Ascendant • sandbox preview",24))
	demo_status=text_label("",24)
	root_box.add_child(demo_status)
	demo_start=btn(root_box,"SIMULATE OPTIONAL REWARD",func():demo_ticket=test_store.begin_demo_ad();refresh_demo_shop())
	demo_complete=btn(root_box,"SIMULATE COMPLETION • +20",func():
		test_store.finish_demo_ad(demo_ticket,true);demo_ticket=0;refresh_demo_shop())
	demo_cancel=btn(root_box,"CANCEL / SIMULATE FAILURE",func():
		test_store.finish_demo_ad(demo_ticket,false);demo_ticket=0;refresh_demo_shop())
	demo_buy=btn(root_box,"TEST UNLOCK • 40 TOKENS",func():test_store.purchase_preview();refresh_demo_shop())
	demo_try=btn(root_box,"TRY COSTUME IN SANDBOX",func():start(0,true,false,null,true))
	root_box.add_child(text_label("Test unlock never changes your campaign or real skins.",20))
	refresh_demo_shop()
func refresh_demo_shop()->void:
	demo_status.text="%d TEST TOKENS • %s" % [test_store.token_balance,"PREVIEW OWNED" if test_store.owned else "PREVIEW LOCKED"]
	demo_start.disabled=demo_ticket>0
	demo_complete.disabled=demo_ticket<=0
	demo_cancel.disabled=demo_ticket<=0
	demo_buy.disabled=test_store.owned or test_store.token_balance<40
	demo_try.disabled=not test_store.owned
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_TEST_STORE_STATE ",test_store.token_balance," ",demo_ticket," ",test_store.owned," ",test_store.serial)
		if not demo_start.disabled:report_touch_target.call_deferred("DEMO_START",demo_start)
		if not demo_complete.disabled:report_touch_target.call_deferred("DEMO_COMPLETE",demo_complete)
		if not demo_cancel.disabled:report_touch_target.call_deferred("DEMO_CANCEL",demo_cancel)
		if not demo_buy.disabled:report_touch_target.call_deferred("DEMO_BUY",demo_buy)
		if not demo_try.disabled:report_touch_target.call_deferred("DEMO_TRY",demo_try)
func cycle_skin_preview(direction:int)->void:
	var choices:Array=catalog.heroRows if skin_slot=="hero" else catalog.guardianRows
	var current:String=preview_hero if skin_slot=="hero" else preview_guardian
	var next:String=choices[posmod(choices.find(current)+direction,choices.size())]
	if skin_slot=="hero":preview_hero=next
	else:preview_guardian=next
	show_collection()
# The full HD terrain stays in the battle field; menus use dedicated
# thumbnails so scrolling all 25 realms does not hold 25 full textures.
func realm_preview_path(realm:int)->String:
	var full:String=FIELD.PAINTED_REALMS.get(realm,"res://assets/td-realm-%d.svg" % realm)
	if FIELD.PAINTED_REALMS.has(realm):
		var thumb:="res://assets/realm-thumbnails/"+full.get_file()
		if ResourceLoader.exists(thumb):return thumb
	return full
func trial_preview_path(trial:int,realm:int)->String:
	if trial==35:return "res://assets/realm-thumbnails/forbidden-archive-painted.webp"
	if trial==9:return "res://assets/realm-thumbnails/mirror-court-painted.webp"
	if trial==8:return "res://assets/realm-thumbnails/jade-throne-painted.webp"
	return realm_preview_path(realm)
func show_realms()->void:
	clear_ui()
	realm_buttons.clear()
	root_box.add_child(text_label("CAMPAIGN",40))
	btn(root_box,"← Home",show_menu)
	difficulty_button=btn(root_box,"DIFFICULTY • "+str(catalog.difficulties[chosen_difficulty].name),cycle_difficulty)
	root_box.add_child(text_label("Story • Elite • Nightmare • Siege",20))
	if chosen_difficulty=="siege":root_box.add_child(text_label("Dual routes: all 25 realms",19))
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root_box.add_child(scroll)
	var items:=VBoxContainer.new();items.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroll.add_child(items)
	for i in range(catalog.maps.size()):
		var idx:=i
		var m:Dictionary=catalog.maps[i]
		var available:=i<campaign.unlocked
		var state:="★ "+str(campaign.stars(i))+"/3" if available else "LOCKED"
		var b:=btn(items, "%02d • %s\n%s • %d waves • %s" % [i+1,m.name,m.subtitle,int(m.waves),state],func():request_campaign_start(idx))
		b.custom_minimum_size=Vector2(0,108)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.icon=load(realm_preview_path(i))
		b.expand_icon=true
		b.add_theme_constant_override("icon_max_width",126)
		b.add_theme_font_size_override("font_size",20)
		if available and i==campaign.unlocked-1:
			b.add_theme_stylebox_override("normal",make_style(Color("#67432d"),Color("#f4c780"),14))
		b.disabled=not available
		realm_buttons[i]=b
		if i==0:report_touch_target.call_deferred("REALM_ZERO",b)
		if i==2:report_touch_target.call_deferred("REALM_TWO",b)
	if OS.is_debug_build() and OS.has_feature("android"):
		var small:=0
		for b in realm_buttons.values():
			if b.icon and b.icon.get_width()==480 and b.icon.get_height()==384:small+=1
		print("SS_NATIVE_REALM_GALLERY_TEXTURES ",small," 480 384")
func cycle_difficulty()->void:
	var modes:=["normal","hard","nightmare","siege"]
	chosen_difficulty=modes[(modes.find(chosen_difficulty)+1)%modes.size()]
	save_adventure_preferences()
	if is_instance_valid(difficulty_button):difficulty_button.text="DIFFICULTY • "+str(catalog.difficulties[chosen_difficulty].name)
func resume_checkpoint()->void:
	var restored:=checkpoint.restore_checkpoint(catalog,campaign.unlocked)
	if not restored:
		show_menu()
		return
	chosen_difficulty=checkpoint.last_difficulty;chosen_hero=restored.hero_id
	save_adventure_preferences()
	start(checkpoint.last_realm,false,false,restored)
	if OS.is_debug_build() and restored.checkpoint_layout_marker=="single":print("SS_NATIVE_LEGACY_SIEGE_LAYOUT single")
func request_campaign_start(realm:int)->void:
	if not checkpoint.exists():start(realm);return
	if is_instance_valid(replace_dialog):return
	replace_dialog=SiegeConfirmDialog.new()
	replace_dialog.title="Start a new campaign battle?"
	replace_dialog.ok_button_text="REPLACE"
	replace_dialog.cancel_button_text="KEEP SAVE"
	replace_dialog.dialog_text="This replaces your saved battle formation, not your completed campaign stars. Choose Cancel to keep it."
	replace_dialog.confirmed.connect(func():
		replace_dialog.queue_free();replace_dialog=null
		if checkpoint.discard():start(realm)
		else:show_menu())
	replace_dialog.canceled.connect(func():replace_dialog.queue_free();replace_dialog=null)
	add_child(replace_dialog)
	replace_dialog.popup_centered()
	report_touch_target.call_deferred("REPLACE_CONFIRM",replace_dialog.get_ok_button())
func save_battle_checkpoint()->void:
	if not battle or training or survival_mode or battle.phase!="build":return
	battle_checkpoint_saved=checkpoint.save(battle,realm_index,chosen_difficulty)
func start(realm:int,practice:bool=false,survival:bool=false,restored:SiegeBattle=null,sandbox:bool=false,competitive_practice:bool=false)->void:
	daily_run_day=-1;daily_run_trial=-1
	if sandbox and (not OS.is_debug_build() or not test_store.owned):return
	if practice and not sandbox and realm not in [5,8,9,10,11,12,13,14,15,16,19,23,25,26,27,28,29,30,31,35] and not (realm in [32,33,34] and competitive_practice):return
	if not practice and (realm<0 or realm>=campaign.unlocked):return
	sandbox_preview=sandbox
	archive_trial=practice and realm==25
	forbidden_archive_trial=practice and realm==35
	ink_trial=practice and realm==26
	hourglass_trial=practice and realm==27
	frostspire_trial=practice and realm==15
	emberglass_trial=practice and realm==16
	rift_trial=practice and realm==31
	crossroads_trial=practice and realm==28
	moonbridge_practice=practice and competitive_practice and realm==32
	thunderforge_practice=practice and competitive_practice and realm==33
	clockwork_practice=practice and competitive_practice and realm==34
	ranked_practice=competitive_practice and (crossroads_trial or moonbridge_practice or thunderforge_practice or clockwork_practice)
	sphinx_trial=practice and realm==29
	oracle_trial=practice and realm==30
	if oracle_trial:realm=24
	if sphinx_trial:realm=23
	if crossroads_trial or rift_trial:realm=0
	if moonbridge_practice:realm=1
	if thunderforge_practice:realm=2
	if clockwork_practice:realm=13
	if hourglass_trial:realm=13
	if archive_trial or ink_trial or forbidden_archive_trial:realm=14
	realm_index=realm
	survival_mode=survival and not practice
	guided_opening=realm==0 and not practice and not survival and campaign.stars(0)==0
	opening_coach_report=""
	training=practice
	storm_trial=practice and realm==10
	jade_trial=practice and realm==8
	mirror_trial=practice and realm==9
	mist_trial=practice and realm==11
	moonwatch_trial=practice and realm==19
	astral_trial=practice and realm==12
	clockwork_trial=practice and realm==13 and not hourglass_trial and not clockwork_practice
	opal_trial=practice and realm==23 and not sphinx_trial
	rune_trial=practice and realm==14 and not archive_trial and not ink_trial and not forbidden_archive_trial
	training_saved=false
	battle_checkpoint_saved=false
	battle=restored if restored else DATA.new(catalog,realm,"normal" if training or survival_mode else chosen_difficulty,"akira" if sandbox_preview or emberglass_trial or crossroads_trial or moonbridge_practice or thunderforge_practice or clockwork_practice or oracle_trial else ("ren" if archive_trial or forbidden_archive_trial or ink_trial or sphinx_trial or rift_trial else ("aiko" if opal_trial else ("sora" if clockwork_trial else ("ren" if jade_trial or moonwatch_trial else ("akira" if mirror_trial else ("yuki" if training else chosen_hero)))))))
	if sandbox_preview:
		battle.configure_solar_preview()
		if OS.is_debug_build():print("SS_NATIVE_TEST_PREVIEW_START")
	elif oracle_trial:
		battle.configure_oracle_trial()
		if OS.is_debug_build():print("SS_NATIVE_ORACLE_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif sphinx_trial:
		battle.configure_sphinx_trial()
		if OS.is_debug_build():print("SS_NATIVE_SPHINX_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif crossroads_trial:
		battle.configure_crossroads_trial()
		if OS.is_debug_build():print("SS_NATIVE_CROSSROADS_START ",battle.hero_id," ",battle.alternate_path.size())
	elif clockwork_practice:
		battle.configure_clockwork_competitive()
		if OS.is_debug_build():print("SS_NATIVE_CLOCKWORK_PRACTICE_START ",battle.hero_id," ",battle.alternate_path.size())
	elif thunderforge_practice:
		battle.configure_thunderforge_trial()
		if OS.is_debug_build():print("SS_NATIVE_THUNDERFORGE_START ",battle.hero_id," ",battle.alternate_path.size())
	elif moonbridge_practice:
		battle.configure_moonbridge_trial()
		if OS.is_debug_build():print("SS_NATIVE_MOONBRIDGE_START ",battle.hero_id," ",battle.alternate_path.size())
	elif rift_trial:
		battle.configure_rift_trial()
		if OS.is_debug_build():print("SS_NATIVE_RIFT_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif emberglass_trial:
		battle.configure_emberglass_trial()
		if OS.is_debug_build():print("SS_NATIVE_EMBERGLASS_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif frostspire_trial:
		battle.configure_frostspire_trial()
		if OS.is_debug_build():print("SS_NATIVE_FROSTSPIRE_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif hourglass_trial:
		battle.configure_hourglass_trial()
		if OS.is_debug_build():print("SS_NATIVE_HOURGLASS_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif ink_trial:
		battle.configure_ink_trial()
		if OS.is_debug_build():print("SS_NATIVE_INK_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif forbidden_archive_trial:
		battle.configure_forbidden_archive_trial()
		if OS.is_debug_build():print("SS_NATIVE_FORBIDDEN_ARCHIVE_START ",battle.hero_id," ",battle.alternate_path.size())
	elif archive_trial:
		battle.configure_archive_trial()
		if OS.is_debug_build():print("SS_NATIVE_ARCHIVE_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif rune_trial:
		battle.configure_rune_trial()
		if OS.is_debug_build():print("SS_NATIVE_RUNE_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif opal_trial:
		battle.configure_opal_trial()
		if OS.is_debug_build():print("SS_NATIVE_OPAL_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif clockwork_trial:
		battle.configure_clockwork_trial()
		if OS.is_debug_build():print("SS_NATIVE_CLOCKWORK_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif astral_trial:
		battle.configure_astral_trial()
		if OS.is_debug_build():print("SS_NATIVE_ASTRAL_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif moonwatch_trial:battle.configure_moonwatch_trial()
	elif mist_trial:
		battle.configure_mist_trial()
		if OS.is_debug_build():print("SS_NATIVE_MIST_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif mirror_trial:
		battle.configure_mirror_trial()
		if OS.is_debug_build():print("SS_NATIVE_MIRROR_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif jade_trial:
		battle.configure_jade_trial()
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_JADE_TRIAL_START ",battle.hero_id," ",battle.towers.size())
	elif storm_trial:battle.configure_tempest_trial()
	elif training:battle.configure_eclipse_trial()
	elif survival_mode:
		battle.configure_survival()
		if OS.is_debug_build():print("SS_NATIVE_SURVIVAL_START ",battle.map.waves)
	if ranked_practice:
		battle.guardian_access={}
		for kind in SiegeRankedDuel.KIT:battle.guardian_access[kind]=true
		battle.guardian_capacity=12
		battle.selected_type="spirit"
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_PVP_PRACTICE_START ",battle.gold," ",battle.lives," ",battle.guardian_access.size())
	if not training and not survival_mode:
		battle.guardian_access=campaign.available_guardians(catalog)
		# A formation made in an earlier APK remains playable even if its
		# pre-progression guardians were used before their new star tier.
		if restored:
			for t in restored.towers:battle.guardian_access[t.type]=true
			battle.guardian_access[restored.selected_type]=true
	battle.hero_skin_id="solar" if sandbox_preview else campaign.hero_skin
	battle.guardian_skin_id="default" if sandbox_preview else campaign.guardian_skin
	battle.hero_tint=campaign.skin_color(battle.hero_skin_id)
	battle.guardian_tint=campaign.skin_color(battle.guardian_skin_id)
	if OS.is_debug_build():print("SS_NATIVE_BATTLE_SKINS ",battle.hero_skin_id," ",battle.guardian_skin_id)
	reset_combat_clock()
	last_wave_launch.clear()
	paused=false;speed=1.0;mode="build";selected=Vector2i(-1,-1)
	clear_ui()
	root_box.add_theme_constant_override("separation",7)
	var head:=HBoxContainer.new();root_box.add_child(head)
	battle_menu_button=btn(head,"‹ MENU",confirm_leave)
	style_battle_control(battle_menu_button)
	battle_menu_button.custom_minimum_size=Vector2(115,54)
	battle_menu_button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var battle_title:=text_label(("CLOCKWORK • NO RP" if clockwork_practice else ("THUNDERFORGE • NO RP" if thunderforge_practice else ("MOONBRIDGE • NO RP" if moonbridge_practice else "ARENA PRACTICE • NO RP"))) if ranked_practice else battle.map.name+" • "+str(battle.difficulty.name),24)
	battle_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	battle_title.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	battle_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	head.add_child(battle_title)
	zoom_button=btn(head,"ZOOM +",toggle_battle_zoom)
	style_battle_control(zoom_button)
	zoom_button.custom_minimum_size=Vector2(104,54)
	zoom_button.size_flags_horizontal=Control.SIZE_SHRINK_END
	zoom_button.add_theme_font_size_override("font_size",19)
	zoom_button.tooltip_text="Zoom in on combat. Drag the battlefield to pan; tap to deploy."
	report_touch_target.call_deferred("BATTLE_ZOOM",zoom_button)
	hud=HBoxContainer.new()
	hud.add_theme_constant_override("separation",6)
	root_box.add_child(hud)
	hud_values.clear();hud_meters.clear();hud_icons.clear()
	add_hud_stat("WAVE",Color("#c8b5ff"))
	add_hud_stat("GOLD",Color("#ffda88"))
	add_hud_stat("SHRINE",Color("#8ee5c4"))
	add_hud_stat("KO",Color("#f3a4b8"))
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_HUD_GRAPHICS ",hud_icons.size()," ",hud_meters.size())
	var boss_header:=HBoxContainer.new()
	boss_header.add_theme_constant_override("separation",7)
	root_box.add_child(boss_header)
	boss_portrait=TextureRect.new()
	boss_portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	boss_portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	boss_portrait.custom_minimum_size=Vector2(48,52)
	boss_portrait.mouse_filter=Control.MOUSE_FILTER_STOP
	boss_portrait.tooltip_text="Tap to focus the camera on the living boss"
	boss_portrait.gui_input.connect(boss_portrait_input)
	boss_portrait.hide()
	boss_header.add_child(boss_portrait)
	introduced_boss_id=-1;boss_intro_until=0.0;charge_cue_boss_id=-1;charge_cue_active=false
	boss_label=text_label("",18)
	boss_label.autowrap_mode=TextServer.AUTOWRAP_OFF
	boss_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	boss_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	boss_label.add_theme_constant_override("line_spacing",0)
	boss_label.add_theme_color_override("font_color",Color("#e6baff"))
	boss_label.custom_minimum_size=Vector2(0,52)
	boss_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	boss_header.add_child(boss_label)
	# Fixed-height slot prevents a jump in the touch field when a boss arrives.
	boss_meter_row=HBoxContainer.new()
	boss_meter_row.custom_minimum_size=Vector2(0,9)
	boss_meter_row.add_theme_constant_override("separation",6)
	root_box.add_child(boss_meter_row)
	boss_health_meter=make_boss_meter(Color("#de7d82"))
	boss_health_meter.size_flags_stretch_ratio=2.0
	boss_meter_row.add_child(boss_health_meter)
	boss_charge_meter=make_boss_meter(Color("#e7bcff"))
	boss_meter_row.add_child(boss_charge_meter)
	# Replace (rather than add to) the fixed charge slot while the
	# actual Mirror Empress ward has live linked reflections.
	boss_mirror_ward=HBoxContainer.new()
	boss_mirror_ward.custom_minimum_size=Vector2(0,9)
	boss_mirror_ward.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	boss_mirror_ward.mouse_filter=Control.MOUSE_FILTER_IGNORE
	boss_mirror_ward.add_theme_constant_override("separation",3)
	boss_mirror_segments.clear()
	for i in range(2):
		var segment:=make_boss_meter(Color("#c3f8ff"))
		segment.value=0.0
		boss_mirror_segments.append(segment)
		boss_mirror_ward.add_child(segment)
	boss_meter_row.add_child(boss_mirror_ward)
	boss_mirror_ward.hide();boss_mirror_reported=-1;boss_special_meter_mode="";boss_jade_meter_reported=false
	boss_meter_row.modulate.a=0.0
	boss_meter_drawn=false
	var controls:=HBoxContainer.new();root_box.add_child(controls)
	launch=btn(controls,"START WAVE",launch_battle_wave)
	launch.add_theme_stylebox_override("normal",make_style(Color("#67432d"),Color("#f4c780"),14))
	launch.add_theme_stylebox_override("pressed",make_style(Color("#9a6638"),Color("#ffdfaa"),14))
	pause_button=btn(controls,"PAUSE",toggle_pause)
	speed_button=btn(controls,"1× SPEED",func():speed=1.0 if speed>=3.0 else speed+1.0;update_hud())
	scout_button=btn(controls,"SCOUT",show_wave_intel)
	for control in [pause_button,speed_button,scout_button]:style_battle_control(control)
	battle_action_icon(launch,"march",17)
	battle_action_icon(pause_button,"pause")
	battle_action_icon(speed_button,"speed")
	battle_action_icon(scout_button,"scout")
	field_view=Control.new()
	field_view.custom_minimum_size=Vector2(0,500)
	field_view.size_flags_vertical=Control.SIZE_EXPAND_FILL
	field_view.clip_contents=true
	root_box.add_child(field_view)
	field=FIELD.new();field.battle=battle;field.realm_index=realm;field.mirror_court=mirror_trial;field.jade_throne=jade_trial;field.forbidden_archive=forbidden_archive_trial;field.moonbridge_arena=moonbridge_practice;field.thunderforge_arena=thunderforge_practice;field.clockwork_arena=clockwork_practice;field.visual_quality=visual_quality;field_view.add_child(field)
	field_view.resized.connect(field.resize_camera)
	field.resize_camera()
	boss_danger_edge=TextureRect.new()
	boss_danger_edge.texture=preload("res://assets/spell-edge-vignette.svg")
	boss_danger_edge.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	boss_danger_edge.stretch_mode=TextureRect.STRETCH_SCALE
	boss_danger_edge.mouse_filter=Control.MOUSE_FILTER_IGNORE
	field_view.add_child(boss_danger_edge);boss_danger_edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);boss_danger_edge.hide()
	spell_edge=TextureRect.new()
	spell_edge.texture=preload("res://assets/spell-edge-vignette.svg")
	spell_edge.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	spell_edge.stretch_mode=TextureRect.STRETCH_SCALE
	spell_edge.mouse_filter=Control.MOUSE_FILTER_IGNORE
	field_view.add_child(spell_edge);spell_edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);spell_edge.hide()
	battle.hero_spell_cast.connect(show_spell_edge)
	battle_overview=BATTLE_OVERVIEW.new()
	battle_overview.field=field
	battle_overview.visible=false
	field_view.add_child(battle_overview)
	battle_overview.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	battle_overview.offset_left=-162; battle_overview.offset_right=-8
	battle_overview.offset_top=8; battle_overview.offset_bottom=130
	wave_reward_toast=PanelContainer.new()
	wave_reward_toast.mouse_filter=Control.MOUSE_FILTER_IGNORE
	wave_reward_toast.add_theme_stylebox_override("panel",make_style(Color(0.12,0.075,0.15,.94),Color("#e8c27c"),12))
	field_view.add_child(wave_reward_toast)
	wave_reward_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	wave_reward_toast.offset_left=-182;wave_reward_toast.offset_right=182
	wave_reward_toast.offset_top=12;wave_reward_toast.offset_bottom=66
	wave_reward_label=text_label("",22);wave_reward_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	wave_reward_label.add_theme_color_override("font_color",Color("#ffe4ae"))
	wave_reward_toast.add_child(wave_reward_label);wave_reward_toast.hide()
	var toast_battle:=battle
	battle.wave_complete.connect(func(number:int):
		if battle!=toast_battle:return
		if mode=="skill":
			mode="build"
			field.interaction_mode="build"
			update_hud()
		show_wave_reward(number))
	battle.wave_started.connect(func(_number:int):
		if battle==toast_battle:hide_wave_reward())
	field.tile_chosen.connect(_tile)
	var filter_row:=HBoxContainer.new();root_box.add_child(filter_row)
	roster_filter="all";roster_filter_key="";active_roster_kind="";roster_buttons.clear()
	roster_collapsed=false;roster_saved_scroll=0
	roster_toggle_button=btn(filter_row,"GUARDIANS ▾",toggle_roster_drawer)
	roster_toggle_button.custom_minimum_size=Vector2(0,48)
	roster_toggle_button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	roster_toggle_button.add_theme_font_size_override("font_size",20)
	roster_toggle_button.tooltip_text="Hide guardian cards for a larger battle view, or show them again."
	report_touch_target.call_deferred("ROSTER_TOGGLE",roster_toggle_button)
	roster_filter_button=btn(filter_row,"SHOW: ALL",cycle_roster_filter)
	roster_filter_button.custom_minimum_size=Vector2(0,48)
	roster_previous=btn(filter_row,"‹",func():page_roster(-1))
	roster_next=btn(filter_row,"›",func():page_roster(1))
	for arrow in [roster_previous,roster_next]:
		arrow.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		arrow.custom_minimum_size=Vector2(56,48)
		arrow.add_theme_font_size_override("font_size",32)
	roster_scroll=ScrollContainer.new()
	roster_scroll.custom_minimum_size=Vector2(0,120)
	roster_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO
	roster_scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	roster_scroll.scroll_deadzone=12
	roster_scroll.follow_focus=false
	root_box.add_child(roster_scroll)
	roster=HBoxContainer.new();roster_scroll.add_child(roster)
	roster_touch_index=-1;roster_touch_candidate=null
	report_touch_target.call_deferred("ROSTER_NEXT",roster_next)
	report_touch_target.call_deferred("ROSTER_PREVIOUS",roster_previous)
	report_touch_target.call_deferred("ROSTER_CENTER",roster_scroll)
	for key in catalog.towers.keys():
		var kind:=str(key)
		if ranked_practice and not battle.guardian_available(kind):continue
		var spec:Dictionary=catalog.towers[key]
		var unlocked_card:=battle.guardian_available(kind)
		var card_status:="%d G" % int(spec.cost) if unlocked_card else "%d ★ TO UNLOCK" % campaign.guardian_unlock_stars(kind)
		var role:String=str(catalog.roles.get(kind,"damage")).to_upper()
		var b:=btn(roster,spec.name+"\n"+role+"\n"+card_status,func():
			if not battle.guardian_available(kind):return
			battle.selected_type=kind;mode="build";selected=Vector2i(-1,-1);field.selected_cell=selected;save_battle_checkpoint();update_hud())
		b.disabled=not unlocked_card
		roster_buttons[kind]=b
		b.custom_minimum_size=Vector2(236,106)
		b.toggle_mode=true
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		for state in ["normal","pressed","hover","disabled"]:
			b.add_theme_stylebox_override(state,guardian_card_frame(kind,state))
		var row:int=catalog.guardianRows.find(kind)
		if row>=0:
			b.icon=guardian_portrait(kind,battle.guardian_skin_id)
			b.icon_alignment=HORIZONTAL_ALIGNMENT_LEFT
			b.vertical_icon_alignment=VERTICAL_ALIGNMENT_CENTER
			b.expand_icon=false
			b.add_theme_font_size_override("font_size",18)
			b.add_theme_constant_override("icon_max_width",86)
			b.add_theme_constant_override("h_separation",8)
	var tactical:=HBoxContainer.new();tactical.custom_minimum_size=Vector2(0,62);root_box.add_child(tactical)
	tower_info=text_label("",20);tower_info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	tower_info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	tactical.add_child(tower_info)
	priority_button=btn(tactical,"TARGET",cycle_priority)
	style_battle_control(priority_button)
	priority_button.custom_minimum_size=Vector2(170,62)
	sell_button=btn(tactical,"SELL",confirm_sale)
	style_battle_control(sell_button)
	sell_button.custom_minimum_size=Vector2(120,62)
	battle_action_icon(priority_button,"target",17)
	battle_action_icon(sell_button,"sell",17)
	var tools:=HBoxContainer.new();tools.custom_minimum_size=Vector2(0,72);root_box.add_child(tools)
	upgrade_button=btn(tools,"UPGRADE",func():battle.upgrade(selected);update_hud())
	upgrade_button.custom_minimum_size=Vector2(210,72)
	build_action_hint=text_label("BUILD",20)
	build_action_hint.add_theme_color_override("font_color",Color("#a9b6cd"))
	build_action_hint.custom_minimum_size=Vector2(210,72)
	build_action_hint.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	tools.add_child(build_action_hint)
	move_button=btn(tools,"MOVE HERO",func():
		mode="build" if mode=="move" else "move"
		update_hud()
		if OS.is_debug_build() and mode=="move":print("SS_NATIVE_MOVE_TARGETS ",field.highlighted_cells().size()))
	skill_button=btn(tools, str(battle.hero.skill),func():
		mode="build" if mode=="skill" else "skill"
		update_hud()
		if OS.is_debug_build() and OS.has_feature("android") and mode=="skill":
			var best:int=0
			var best_cell:=Vector2i(-1,-1)
			var nearest:=INF
			var counts:Dictionary=battle.skill_target_counts()
			for c in counts:
				var n:int=int(counts[c])
				var d:float=battle.point(battle.enemies[0]).distance_to(Vector2(c)) if not battle.enemies.is_empty() else INF
				if n>best or (n==best and d<nearest):
					best=n;best_cell=c;nearest=d
			print("SS_NATIVE_SKILL_TARGETS ",best)
			if best>0:report_touch_target.call_deferred("SKILL_BEST",field,best_cell))
	for control in [move_button,skill_button,upgrade_button]:style_battle_control(control)
	battle_action_icon(move_button,"move",19)
	battle_action_icon(upgrade_button,"upgrade",19)
	SiegeGuardianTierFX.configure_upgrade_button(upgrade_button)
	move_button.custom_minimum_size=Vector2(210,72)
	skill_button.custom_minimum_size=Vector2(210,72)
	skill_button.icon=hero_portrait(battle.hero_id,battle.hero_skin_id)
	skill_button.icon_alignment=HORIZONTAL_ALIGNMENT_LEFT
	skill_button.expand_icon=true
	skill_button.add_theme_constant_override("icon_max_width",30)
	skill_button.add_theme_font_size_override("font_size",20)
	skill_meter=ProgressBar.new()
	skill_meter.show_percentage=false;skill_meter.max_value=1.0;skill_meter.step=0.001
	skill_meter.mouse_filter=Control.MOUSE_FILTER_IGNORE
	skill_meter.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	skill_meter.offset_left=10;skill_meter.offset_right=-10;skill_meter.offset_top=-7;skill_meter.offset_bottom=-3
	var meter_bg:=make_style(Color("#100c18"),Color.TRANSPARENT,2);meter_bg.set_border_width_all(0)
	var meter_fill:=make_style(Color(str(battle.hero.color)),Color.TRANSPARENT,2);meter_fill.set_border_width_all(0)
	skill_meter.add_theme_stylebox_override("background",meter_bg)
	skill_meter.add_theme_stylebox_override("fill",meter_fill)
	skill_button.add_child(skill_meter)
	if not training and not survival_mode:battle.changed.connect(save_battle_checkpoint)
	battle.changed.connect(request_hud_update)
	battle.battle_finished.connect(_battle_finished)
	battle.combat_sound.connect(combat_audio.play_event)
	if survival_mode:battle.wave_complete.connect(_survival_completed)
	if OS.is_debug_build() and OS.has_feature("android"):battle.wave_complete.connect(func(number:int):print("SS_NATIVE_WAVE_COMPLETE ",number))
	title_label=text_label("Select a guardian and tap a tile.",20)
	title_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	root_box.add_child(title_label)
	update_hud()
	save_battle_checkpoint()
	if restored and OS.is_debug_build():print("SS_NATIVE_CHECKPOINT_RESUMED ",realm_index," ",battle.wave," ",battle.towers.size()," ",battle.gold)
	report_touch_target.call_deferred("START",launch)
	report_combat_viewport.call_deferred()
	if not battle.alternate_path.is_empty():
		report_touch_target.call_deferred("SIEGE_PLACE",field,Vector2i(4,2))
		report_touch_target.call_deferred("SIEGE_SCOUT",scout_button)
	if rift_trial:
		report_touch_target.call_deferred("RIFT_ROSTER_BLADE",roster_buttons.blade)
		for label in [["RIFT_PAD_A",Vector2i(1,3)],["RIFT_PAD_B",Vector2i(4,3)],["RIFT_PAD_C",Vector2i(5,3)],["RIFT_PAD_D",Vector2i(5,2)],["RIFT_PAD_E",Vector2i(7,2)]]:
			report_touch_target.call_deferred(label[0],field,label[1])
	if rune_trial:
		report_touch_target.call_deferred("RUNE_SEAL_PAD",field,Vector2i(1,0))
		report_rune_seal_target.call_deferred()
	if ink_trial:
		for cell in [Vector2i(1,4),Vector2i(3,6),Vector2i(5,5),Vector2i(7,5),Vector2i(7,4),Vector2i(5,3)]:
			report_touch_target.call_deferred("INK_SUPPORT_PAD_%d_%d" % [cell.x,cell.y],field,cell)
		report_touch_target.call_deferred("INK_SUPPORT_HERO",field,Vector2i(battle.path[5]))
	if forbidden_archive_trial:
		for cell in [Vector2i(5,1),Vector2i(1,3),Vector2i(3,3),Vector2i(3,4),Vector2i(5,3),Vector2i(7,5),Vector2i(7,2),Vector2i(9,4),Vector2i(2,6),Vector2i(9,2),Vector2i(7,7),Vector2i(0,2)]:
			report_touch_target.call_deferred("FORBIDDEN_PAD_%d_%d" % [cell.x,cell.y],field,cell)
		report_touch_target.call_deferred("FORBIDDEN_FAR_GATE",field,Vector2i(0,7))
	if jade_trial:
		for cell in [Vector2i(2,4),Vector2i(2,5),Vector2i(3,5),Vector2i(3,4),Vector2i(3,3),Vector2i(5,3),Vector2i(0,4)]:
			report_touch_target.call_deferred("JADE_PAD_%d_%d" % [cell.x,cell.y],field,cell)
	if mirror_trial:
		for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4),Vector2i(7,3),Vector2i(3,5)]:
			report_touch_target.call_deferred("MIRROR_PAD_%d_%d" % [cell.x,cell.y],field,cell)
		report_mirror_flame_target.call_deferred()
	report_touch_target.call_deferred("ROSTER_SPIRIT",roster_buttons.spirit)
	report_touch_target.call_deferred("ROSTER_FROST",roster_buttons.frost)
	if emberglass_trial:
		report_touch_target.call_deferred("V860_FLAME_PAD",field,Vector2i(2,4))
		report_touch_target.call_deferred("V860_CINDER_PAD",field,Vector2i(2,5))
		report_touch_target.call_deferred("V860_DRAGON_SPIRIT_PAD",field,Vector2i(5,2))
	if sphinx_trial:report_touch_target.call_deferred("V860_SPHINX_EXTRA_PAD",field,Vector2i(4,4))
	if frostspire_trial:
		report_touch_target.call_deferred("V850_PRISM_PAD",field,Vector2i(1,5))
		report_touch_target.call_deferred("V850_SPIRIT_PAD_A",field,Vector2i(3,3))
		report_touch_target.call_deferred("V850_SPIRIT_PAD_B",field,Vector2i(5,4))
	if crossroads_trial:report_touch_target.call_deferred("CROSSROADS_HEAL_PAD",field,Vector2i(6,0))
	if sphinx_trial:
		report_touch_target.call_deferred("SPHINX_ETCHER_PAD",field,Vector2i(2,2))
		report_touch_target.call_deferred("SPHINX_SPIRIT_PAD",field,Vector2i(2,4))
	if oracle_trial:
		report_touch_target.call_deferred("ORACLE_BLADE_PAD",field,Vector2i(2,6))
		report_touch_target.call_deferred("ORACLE_PRISM_PAD",field,Vector2i(2,4))
	report_touch_target.call_deferred("ANIMATION_HERO_DEST",field,Vector2i(battle.path[1]))
	report_touch_target.call_deferred("SPEED",speed_button)
	report_touch_target.call_deferred("PAUSE",pause_button)
	report_touch_target.call_deferred("PLACE",field,Vector2i(1,1))
	if guided_opening:report_touch_target.call_deferred("OPENING_LATE_PAD",field,Vector2i(8,2))
	# Debug-only coordinates for a genuinely legal unoccupied placement.
	# The real touchscreen still has to select and pay for the guardian.
	if OS.is_debug_build() and OS.has_feature("android"):
		var legal:=Vector2i(-1,-1)
		for y in range(8):
			for x in range(10):
				var cell:=Vector2i(x,y)
				if not battle.path_cells.has(cell) and not battle.blocked_cells.has(cell) and battle.tower_at(cell).is_empty():
					legal=cell;break
			if legal.x>=0:break
		if legal.x>=0:report_touch_target.call_deferred("V840_FREE_PAD",field,legal)
	if battle.terrain_ranges.has(Vector2i(4,3)):report_touch_target.call_deferred("CRYSTAL_FOCUS",field,Vector2i(4,3))
	if battle.terrain_intervals.has(Vector2i(7,2)):report_touch_target.call_deferred("FROST_WARM",field,Vector2i(7,2))
	if battle.terrain_shield.has(Vector2i(6,3)):report_touch_target.call_deferred("PRISM_FOCUS",field,Vector2i(6,3))
	report_touch_target.call_deferred("MOVE",move_button)
	report_touch_target.call_deferred("SKILL",skill_button)
	report_touch_target.call_deferred("MOVE_DEST",field,Vector2i(battle.path[3]))
	if battle.path.size()>=8:
		report_touch_target.call_deferred("V900_RELOCATION_PAD",field,Vector2i(battle.path[battle.path.size()-3]))
		report_touch_target.call_deferred("V900_RELOCATION_PAD_ALT",field,Vector2i(battle.path[battle.path.size()-6]))
# Optional battle focus drawer: no new mode and no extra row.
# The current guardian and filter stay selected, and wave/skill/upgrade
# controls remain visible. Never capture finger gestures over hidden cards.
func toggle_roster_drawer()->void:
	if not battle or not is_instance_valid(roster_scroll) or not is_instance_valid(roster_toggle_button):return
	roster_collapsed=not roster_collapsed
	roster_touch_index=-1;roster_touch_candidate=null;roster_dragged=false
	if roster_collapsed:roster_saved_scroll=roster_scroll.scroll_horizontal
	roster_scroll.visible=not roster_collapsed
	roster_filter_button.visible=not roster_collapsed
	roster_previous.visible=not roster_collapsed
	roster_next.visible=not roster_collapsed
	roster_toggle_button.text="SHOW GUARDIANS  ▸" if roster_collapsed else "GUARDIANS ▾"
	roster_toggle_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL if roster_collapsed else Control.SIZE_SHRINK_BEGIN
	if not roster_collapsed:restore_roster_drawer_scroll.call_deferred(roster_scroll,roster_saved_scroll)
	# Container resize reuses the existing camera geometry and terrain cache
	# invalidation; controls are reported after their real layout settles.
	var controls={"ROSTER_TOGGLE":roster_toggle_button,"START":launch,"PAUSE":pause_button,"SPEED":speed_button,"MOVE":move_button,"SKILL":skill_button,"ROSTER_NEXT":roster_next,"ROSTER_PREVIOUS":roster_previous,"ROSTER_CENTER":roster_scroll,"SELL":sell_button,"UPGRADE":upgrade_button}
	for target in controls:report_touch_target.call_deferred(target,controls[target])
	report_combat_viewport.call_deferred()
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ROSTER_DRAWER ","closed" if roster_collapsed else "open")
func restore_roster_drawer_scroll(expected:ScrollContainer,offset:int)->void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not roster_collapsed and is_instance_valid(expected) and expected==roster_scroll and expected.is_visible_in_tree():expected.scroll_horizontal=offset
func page_roster(direction:int)->void:
	if not is_instance_valid(roster_scroll):return
	roster_scroll.scroll_horizontal+=direction*maxi(200,int(roster_scroll.size.x)-80)
	report_roster_position()
func report_roster_position()->void:
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_ROSTER_SCROLL ",roster_scroll.scroll_horizontal," ",battle.selected_type)
		if mirror_trial:report_mirror_flame_target.call_deferred()
		if rune_trial:report_rune_seal_target.call_deferred()
func report_rune_seal_target()->void:
	if not OS.is_debug_build() or not OS.has_feature("android") or not rune_trial or not roster_buttons.has("exorcist"):return
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(.3).timeout
	if not rune_trial or not is_instance_valid(roster_scroll) or not roster_buttons.has("exorcist"):return
	var card:Control=roster_buttons.exorcist
	if not is_instance_valid(card) or not card.is_visible_in_tree() or not roster_scroll.get_global_rect().has_point(card.get_global_rect().get_center()):return
	var screen:=card.get_screen_transform()*(card.size*.5)
	print("SS_NATIVE_TOUCH RUNE_ROSTER_SEAL ",roundi(screen.x)," ",roundi(screen.y))
func report_mirror_flame_target()->void:
	if not OS.is_debug_build() or not OS.has_feature("android") or not mirror_trial or not roster_buttons.has("flame"):return
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(.3).timeout
	if not mirror_trial or not is_instance_valid(roster_scroll) or not roster_buttons.has("flame"):return
	var button:Control=roster_buttons.flame
	if not is_instance_valid(button) or not button.is_visible_in_tree():return
	if not roster_scroll.get_global_rect().has_point(button.get_global_rect().get_center()):return
	var screen:=button.get_screen_transform()*(button.size*.5)
	print("SS_NATIVE_TOUCH MIRROR_ROSTER_FLAME ",roundi(screen.x)," ",roundi(screen.y))
# Own vertical finger gestures over training cards just like the battle roster.
# Child buttons should receive a tap, never an accidental release after dragging.
func handle_training_touch(event:InputEvent)->bool:
	if not is_instance_valid(training_scroll) or not training_scroll.is_inside_tree() or not training_scroll.is_visible_in_tree():return false
	var bounds:=training_scroll.get_global_rect()
	if event is InputEventScreenTouch:
		if event.pressed:
			if training_touch_index!=-1 or not bounds.has_point(event.position):return false
			training_touch_index=event.index
			training_touch_start=event.position
			training_scroll_start=training_scroll.scroll_vertical
			training_dragged=false
			training_touch_candidate=null
			for card in training_hall_buttons.values():
				if card.visible and not card.disabled and card.get_global_rect().has_point(event.position):
					training_touch_candidate=card;break
			return true
		if event.index==training_touch_index:
			var selected:=training_touch_candidate
			var should_open:=not training_dragged and is_instance_valid(selected) and bounds.has_point(event.position) and selected.get_global_rect().has_point(event.position)
			training_touch_index=-1;training_touch_candidate=null
			if should_open:selected.pressed.emit()
			elif OS.is_debug_build() and OS.has_feature("android"):
				print("SS_NATIVE_TRAINING_SCROLL ",training_scroll.scroll_vertical)
				report_visible_eclipse_trial.call_deferred()
			return true
	elif event is InputEventScreenDrag and event.index==training_touch_index:
		var delta:Vector2=event.position-training_touch_start
		if absf(delta.x)>12 or absf(delta.y)>12:training_dragged=true
		if training_dragged:training_scroll.scroll_vertical=training_scroll_start-roundi(delta.y)
		return true
	elif event is InputEventMouse and event.device==InputEvent.DEVICE_ID_EMULATION and (training_touch_index!=-1 or bounds.has_point(event.position)):
		return true
	return false

func _input(event:InputEvent)->void:
	if handle_training_touch(event):
		get_viewport().set_input_as_handled();return
	if not battle or not is_instance_valid(roster_scroll) or not roster_scroll.is_visible_in_tree():return
	# Own finger gestures over the row, so a child Button cannot swallow
	# a horizontal drag or select a tower accidentally on release.
	if event is InputEventScreenTouch:
		if event.pressed:
			if roster_touch_index!=-1 or not roster_scroll.get_global_rect().has_point(event.position):return
			roster_touch_index=event.index
			roster_touch_start=event.position
			roster_scroll_start=roster_scroll.scroll_horizontal
			roster_dragged=false
			roster_touch_candidate=null
			for card in roster_buttons.values():
				if card.visible and not card.disabled and card.get_global_rect().has_point(event.position):
					roster_touch_candidate=card;break
			get_viewport().set_input_as_handled()
		elif event.index==roster_touch_index:
			if not roster_dragged and is_instance_valid(roster_touch_candidate) and roster_touch_candidate.get_global_rect().has_point(event.position):
				roster_touch_candidate.pressed.emit()
			roster_touch_index=-1;roster_touch_candidate=null
			report_roster_position()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index==roster_touch_index:
		var delta:Vector2=event.position-roster_touch_start
		if absf(delta.x)>12 or absf(delta.y)>12:roster_dragged=true
		if roster_dragged:
			roster_scroll.scroll_horizontal=roster_scroll_start-roundi(delta.x)
			report_roster_position()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouse and event.device==InputEvent.DEVICE_ID_EMULATION and (roster_touch_index!=-1 or roster_scroll.get_global_rect().has_point(event.position)):
		get_viewport().set_input_as_handled()
func cycle_roster_filter()->void:
	var modes:=["all","affordable","control"]
	roster_filter=modes[(modes.find(roster_filter)+1)%modes.size()]
	update_roster_filter()
	if is_instance_valid(roster) and roster.get_parent() is ScrollContainer:roster.get_parent().scroll_horizontal=0
func update_roster_filter()->void:
	if not battle or not is_instance_valid(roster_filter_button):return
	var key:="%s:%d" % [roster_filter,battle.gold]
	if key==roster_filter_key:return
	roster_filter_key=key
	roster_filter_button.text="SHOW: "+roster_filter.to_upper()
	var visible_count:=0
	for kind in roster_buttons:
		var b:Button=roster_buttons[kind]
		var affordable:=battle.guardian_available(kind) and battle.gold>=int(catalog.towers[kind].cost)
		b.visible=roster_filter=="all" or (roster_filter=="affordable" and affordable) or (roster_filter=="control" and kind in CONTROL_GUARDIANS)
		b.modulate=Color.WHITE if affordable else Color(0.67,0.67,0.75,1)
		if b.visible:visible_count+=1
	if visible_count==0:roster_filter_button.text+=" • NONE"
# The existing camera toggle also tightens the battle-only layout. Keep
# every actual action, boss/goal message, and affordable/locked roster card.
func set_compact_battle_layout(enabled:bool)->void:
	root_box.add_theme_constant_override("separation",3 if enabled else 7)
	boss_label.custom_minimum_size.y=48 if enabled else 52
	boss_label.add_theme_font_size_override("font_size",16 if enabled else 18)
	if is_instance_valid(boss_portrait):boss_portrait.custom_minimum_size.y=boss_label.custom_minimum_size.y
	roster_scroll.custom_minimum_size.y=104 if enabled else 120
	for kind in roster_buttons:
		var card:Button=roster_buttons[kind]
		var spec:Dictionary=catalog.towers[kind]
		var status:=" %d G" % int(spec.cost) if battle.guardian_available(kind) else "%d ★ TO UNLOCK" % campaign.guardian_unlock_stars(kind)
		var role:=str(catalog.roles.get(kind,"damage")).to_upper()
		card.custom_minimum_size.y=90 if enabled else 106
		card.add_theme_font_size_override("font_size",17 if enabled else 18)
		card.add_theme_constant_override("icon_max_width",62 if enabled else 86)
		card.text=str(spec.name)+"\n"+role+(" • " if enabled else "\n")+status.strip_edges()
		card.tooltip_text=str(spec.name)+" • "+role+" • "+status.strip_edges()
# One original, transparent edge texture accents a genuine skill cast;
# never touches the world coordinates, health or touch hitboxes.
func hide_wave_reward()->void:
	if wave_reward_tween and wave_reward_tween.is_valid():wave_reward_tween.kill()
	if is_instance_valid(wave_reward_toast):wave_reward_toast.hide()
func show_wave_reward(number:int)->void:
	if not battle or battle.phase!="build" or battle.wave!=number or not is_instance_valid(wave_reward_toast):return
	hide_wave_reward()
	wave_reward_label.text="WAVE %d CLEARED  •  +%d G" % [number,battle.wave_clear_reward(number)]
	wave_reward_toast.modulate.a=1.0;wave_reward_toast.show()
	wave_reward_tween=wave_reward_toast.create_tween()
	wave_reward_tween.tween_interval(.8)
	wave_reward_tween.tween_property(wave_reward_toast,"modulate:a",0.0,.55)
	wave_reward_tween.tween_callback(wave_reward_toast.hide)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_WAVE_REWARD_TOAST ",number," ",battle.wave_clear_reward(number))
func show_spell_edge(hero_id:String)->void:
	if visual_quality!="cinematic" or not battle or not is_instance_valid(spell_edge) or not catalog.heroes.has(hero_id):return
	if spell_edge_tween and spell_edge_tween.is_valid():spell_edge_tween.kill()
	var color:=Color(str(catalog.heroes[hero_id].color)).lightened(.3)
	spell_edge.modulate=Color(color,.60);spell_edge.show()
	spell_edge_tween=spell_edge.create_tween()
	spell_edge_tween.tween_property(spell_edge,"modulate:a",0.0,.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	spell_edge_tween.tween_callback(spell_edge.hide)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SPELL_EDGE ",hero_id," ",spell_edge.texture.get_width())
func toggle_battle_zoom()->void:
	if not is_instance_valid(field) or not battle:return
	var enabled:bool=field.camera_zoom==1.0
	var focus:Vector2=Vector2(selected) if selected.x>=0 else battle.hero_cell
	set_battle_zoom(enabled,focus)
func boss_portrait_input(event:InputEvent)->void:
	if (event is InputEventScreenTouch and not event.pressed) or (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed):
		focus_living_boss();boss_portrait.accept_event()
func focus_living_boss()->bool:
	if not battle or not is_instance_valid(field):return false
	var info:=battle.boss_meter_data()
	if info.is_empty():return false
	for e in battle.enemies:
		if e.id==info.id and e.hp>0:
			var point:=battle.point(e)
			set_battle_zoom(true,point)
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_BOSS_CAMERA_FOCUS ",e.type," ",e.id," ",point)
			return true
	return false
func set_battle_zoom(enabled:bool,focus:Vector2)->void:
	# Capture the original normal viewport before the compact layout settles.
	field.set_camera_zoom(enabled,(focus+Vector2(0.5,0.5))/Vector2(10,8))
	set_compact_battle_layout(enabled)
	battle_overview.visible=enabled
	# The device's layout changes after a zoom toggle; debug touch markers
	# must describe the settled controls rather than the preceding layout.
	var controls={"START":launch,"PAUSE":pause_button,"MOVE":move_button,"SKILL":skill_button,"ROSTER_NEXT":roster_next,"ROSTER_PREVIOUS":roster_previous,"ROSTER_CENTER":roster_scroll}
	for target in controls:
		report_touch_target.call_deferred(target,controls[target])
	if enabled:
		battle_overview.queue_redraw()
		report_touch_target.call_deferred("BATTLE_OVERVIEW",battle_overview)
		report_touch_target.call_deferred("BATTLE_AREA",field_view)
	report_combat_viewport.call_deferred()
	zoom_button.text="ZOOM −" if enabled else "ZOOM +"
	zoom_button.tooltip_text="Drag to pan; tap to deploy or command. Zoom out to see the whole map." if enabled else "Zoom in on combat. Drag the battlefield to pan; tap to deploy."
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_BATTLE_ZOOM ",field.camera_zoom," ",field.size," ",field.position)
func report_combat_viewport()->void:
	if not OS.is_debug_build() or not OS.has_feature("android"):return
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	if is_instance_valid(field) and is_instance_valid(field_view) and field.is_inside_tree():
		print("SS_NATIVE_COMBAT_VIEWPORT ",field.camera_zoom," ",roundi(field_view.size.x)," ",roundi(field_view.size.y))
func report_touch_target(target:String,control:Variant,cell:Vector2i=Vector2i(-1,-1))->void:
	if not OS.is_debug_build() or not OS.has_feature("android") or not is_instance_valid(control) or not control is Control:return
	# Container minimum sizes can propagate several frames after replacing the menu.
	# Log the settled screen point, not the obsolete geometry during the transition.
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	if not is_instance_valid(control) or not control.is_inside_tree() or not control.is_visible_in_tree():return
	var local:Vector2=control.size/2.0
	if cell.x>=0:local=field.center(Vector2(cell))
	var screen:Vector2=control.get_screen_transform()*local
	print("SS_NATIVE_TOUCH ",target," ",roundi(screen.x)," ",roundi(screen.y))
func enemy_portrait(id:String)->Texture2D:
	if id=="tempest":return FIELD.tempest_king_portrait()
	if id=="chronarch":return FIELD.chronarch_portrait()
	if id=="cog":return FIELD.cog_portrait()
	if id=="hourglass":return FIELD.hourglass_portrait()
	if id=="titan":return FIELD.TITAN_WALK_IDLE
	if id=="warden":return FIELD.WARDEN_FLOAT_IDLE
	if id=="hound":return FIELD.HOUND_WALK_IDLE
	if id=="sovereign":return FIELD.jade_sovereign_portrait()
	if id in ["empress","reflection","husk","splinter"]:return FIELD.mirror_portrait(id)
	if id=="riftduelist":return FIELD.RIFT_DUELIST_IDLE
	if id=="prismoracle":return FIELD.PAINTED_ORACLE
	if id=="sphinx":return FIELD.PAINTED_SPHINX
	if id=="swift":return FIELD.WISP_FLOAT_IDLE
	if id=="opal":return FIELD.OPAL_FLOAT_IDLE
	if id=="binder":return FIELD.BINDER_FLOAT_IDLE
	if id=="scarab":return FIELD.SCARAB_WALK_IDLE
	if id=="healer":return FIELD.SHAMAN_WALK_IDLE
	if id=="scout":return PAINTED_SHADOW
	if id=="armor":return PAINTED_ONI
	if id=="shield":return PAINTED_SENTINEL
	if id=="matriarch":return PAINTED_MATRIARCH
	if id=="boss":return PAINTED_VOID_LORD
	if id=="archivist":return PAINTED_ARCHIVIST
	if id=="nullscribe":return FIELD.NULL_SCRIBE_IDLE
	if id=="ink":return FIELD.INK_SHADE_IDLE
	if id=="leech":return FIELD.RUNE_LEECH_IDLE
	if id=="monarch":return PAINTED_MONARCH
	if id=="rimedragon":return PAINTED_RIME_DRAGON
	var a:=AtlasTexture.new();a.atlas=ENEMY_ART
	a.region=Rect2(0,catalog.enemyRows.find(id)*64,64,64)
	return a
func show_wave_intel()->void:
	if not battle or battle.phase!="build" or paused or is_instance_valid(scout_dialog):return
	var intel:=battle.next_wave_intel()
	if intel.is_empty():return
	scout_dialog=SiegePreviewDialog.new()
	scout_dialog.title="Scout wave %d" % (battle.wave+1)
	if battle.alternating_pressure and battle.wave+1>=4:scout_dialog.title+=" • Assault Gate "+("B" if (battle.wave+1)%2==1 else "A")
	if battle.siege_realm_scale>1.0:scout_dialog.title+=" • Regional HP +%d%%" % roundi((battle.siege_realm_scale-1.0)*100.0)
	scout_dialog.ok_button_text="READY"
	scout_cards.clear();scout_lane_cards.clear()
	var scroll:=ScrollContainer.new()
	scroll.custom_minimum_size=Vector2(580,460)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	var cards:=VBoxContainer.new()
	cards.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	cards.add_theme_constant_override("separation",10)
	scroll.add_child(cards)
	var lanes:=battle.next_wave_lane_pressure(intel)
	if not lanes.is_empty():
		var caption:=text_label("GATE PRESSURE • HP + SHIELD BEFORE ARMOR",20)
		caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		cards.add_child(caption)
		var lane_row:=HBoxContainer.new();lane_row.add_theme_constant_override("separation",8);cards.add_child(lane_row)
		var maximum:=maxf(1.0,maxf(lanes[0].hp+lanes[0].shield,lanes[1].hp+lanes[1].shield))
		for lane in range(2):
			var info:Dictionary=lanes[lane]
			var hue:=Color("#f5cc8a") if lane==0 else Color("#9fe8f0")
			var lane_panel:=PanelContainer.new();lane_panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			lane_panel.add_theme_stylebox_override("panel",make_style(Color("#211d32"),hue,10));lane_row.add_child(lane_panel)
			var lane_box:=VBoxContainer.new();lane_panel.add_child(lane_box)
			var header:=text_label("GATE "+("A" if lane==0 else "B"),23);header.add_theme_color_override("font_color",hue);lane_box.add_child(header)
			var counts:=text_label("%d foes • %d boss" % [info.count,info.bosses],18);lane_box.add_child(counts)
			var hp:=text_label("%d durability" % roundi(info.hp+info.shield),20);lane_box.add_child(hp)
			var bar:=make_boss_meter(hue);bar.custom_minimum_size=Vector2(0,7);bar.value=(info.hp+info.shield)/maximum;lane_box.add_child(bar)
			scout_lane_cards.append({"panel":lane_panel,"counts":counts,"hp":hp,"bar":bar})
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SCOUT_LANE_PRESSURE ",lanes[0].count," ",roundi(lanes[0].hp+lanes[0].shield)," ",lanes[1].count," ",roundi(lanes[1].hp+lanes[1].shield))
	if not battle.terrain_intervals.is_empty():cards.add_child(text_label("Warm pads: -10% attack interval. Frozen pads: +25% interval.",20))
	if not battle.path_speed_cells.is_empty():
		var road_text:="Coral current: enemies +20% speed. Sheltered reef: enemies -10% speed." if battle.map.name=="Coral Sanctum" else "Lava road: enemies +25% speed. Cooling road: enemies -15% speed."
		cards.add_child(text_label(road_text,20))
	if battle.guardian_capacity<80:cards.add_child(text_label("Harbor formation: maximum %d guardians. Sell to redeploy." % battle.guardian_capacity,20))
	if not battle.terrain_shield.is_empty():cards.add_child(text_label("Prism pads: +20% shield damage. Interference pads: -20% shield damage.",20))
	for row in intel:
		var card:=PanelContainer.new()
		card.custom_minimum_size=Vector2(0,124)
		var boss:bool=row.type in battle.BOSS_TYPES
		card.add_theme_stylebox_override("panel",make_style(Color("#36263b") if boss else Color("#211d32"),Color("#e8c27c") if boss else Color("#635178"),14))
		cards.add_child(card)
		var layout:=HBoxContainer.new();card.add_child(layout)
		var portrait:=TextureRect.new()
		portrait.texture=enemy_portrait(row.type)
		portrait.custom_minimum_size=Vector2(84,84)
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		layout.add_child(portrait)
		var details:=VBoxContainer.new()
		details.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		layout.add_child(details)
		var heading:=text_label("%d × %s" % [row.count,row.name],24)
		heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		details.add_child(heading)
		var stat_text:="HP %d • Shield %d" % [row.hp,row.shield]
		if not row.lanes.is_empty():stat_text+=" • Gate A %d / Gate B %d" % [row.lanes[0],row.lanes[1]]
		var stat:=text_label(stat_text,20)
		stat.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		stat.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		details.add_child(stat)
		var tip:=text_label(row.tip,19)
		tip.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		tip.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		details.add_child(tip)
		scout_cards[row.type]={"panel":card,"portrait":portrait,"heading":heading,"stats":stat,"tip":tip}
	scout_dialog.set_content(scroll)
	scout_dialog.confirmed.connect(scout_dialog.queue_free)
	scout_dialog.canceled.connect(scout_dialog.queue_free)
	add_child(scout_dialog)
	scout_dialog.popup_centered()
	report_touch_target.call_deferred("SCOUT_READY",scout_dialog.get_ok_button())
func confirm_sale()->void:
	if not battle or battle.sell_value(selected)<=0 or battle.phase not in ["build","wave"]:return
	var cell:=selected
	var previous_pause:=paused
	reset_combat_clock()
	paused=true
	update_hud()
	sell_dialog=SiegeConfirmDialog.new()
	sell_dialog.title="Sell guardian?"
	sell_dialog.ok_button_text="SELL"
	sell_dialog.cancel_button_text="KEEP"
	sell_dialog.dialog_text="Refund %d battle gold (60%% of investment)." % battle.sell_value(cell)
	sell_dialog.confirmed.connect(func():
		if battle.sell(cell) and OS.is_debug_build():print("SS_NATIVE_GUARDIAN_SOLD ",cell.x," ",cell.y)
		reset_combat_clock()
		paused=previous_pause
		update_hud()
		sell_dialog.queue_free())
	sell_dialog.canceled.connect(func():
		reset_combat_clock()
		paused=previous_pause
		update_hud()
		sell_dialog.queue_free())
	add_child(sell_dialog)
	sell_dialog.popup_centered()
	report_touch_target.call_deferred("SELL_CONFIRM",sell_dialog.get_ok_button())
func cycle_priority()->void:
	if not battle:return
	var t:=battle.tower_at(selected)
	if t.is_empty():return
	var idx:=DATA.PRIORITIES.find(t.priority)
	battle.set_priority(selected,DATA.PRIORITIES[(idx+1)%DATA.PRIORITIES.size()])
func toggle_pause()->void:
	reset_combat_clock()
	paused=not paused
	if OS.is_debug_build():print("SS_NATIVE_USER_PAUSED" if paused else "SS_NATIVE_RESUMED")
	update_hud()
# Android's hardware/system Back should act on the actual native UI:
# dismiss an open confirmation/inspection, release text focus without
# losing typed backups, or use the existing battle-leave confirmation.
func handle_native_back()->void:
	if not is_node_ready():return
	if is_instance_valid(custom_journal):
		var focused_journal:=get_viewport().gui_get_focus_owner()
		if focused_journal is TextEdit or focused_journal is LineEdit:
			focused_journal.release_focus();DisplayServer.virtual_keyboard_hide();return
		custom_journal.request_back();return
	if is_instance_valid(elemental_lobby):
		if is_instance_valid(elemental_lobby.leave_dialog):
			elemental_lobby.leave_dialog.hide();elemental_lobby.leave_dialog.canceled.emit()
		else:elemental_lobby.request_back()
		return
	if is_instance_valid(crownbreaker_lobby):
		if is_instance_valid(crownbreaker_lobby.leave_dialog):
			crownbreaker_lobby.leave_dialog.hide();crownbreaker_lobby.leave_dialog.canceled.emit()
		else:crownbreaker_lobby.request_back()
		return
	if is_instance_valid(abyssal_lobby):
		if is_instance_valid(abyssal_lobby.leave_dialog):
			abyssal_lobby.leave_dialog.hide();abyssal_lobby.leave_dialog.canceled.emit()
		else:abyssal_lobby.request_back()
		return
	if is_instance_valid(rune_draft_lobby):
		var draft_focus:=get_viewport().gui_get_focus_owner()
		if draft_focus is LineEdit or draft_focus is TextEdit:
			draft_focus.release_focus();DisplayServer.virtual_keyboard_hide();return
		if is_instance_valid(rune_draft_lobby.leave_dialog):
			rune_draft_lobby.leave_dialog.hide();rune_draft_lobby.leave_dialog.canceled.emit()
		else:rune_draft_lobby.request_back()
		return
	if is_instance_valid(coop_hero_lobby):
		var coop_focus:=get_viewport().gui_get_focus_owner()
		if coop_focus is LineEdit or coop_focus is TextEdit:
			coop_focus.release_focus();DisplayServer.virtual_keyboard_hide();return
		if is_instance_valid(coop_hero_lobby.leave_dialog):
			coop_hero_lobby.leave_dialog.hide();coop_hero_lobby.leave_dialog.canceled.emit()
		else:coop_hero_lobby.request_back()
		return
	if is_instance_valid(hero_defense_lobby):
		if is_instance_valid(hero_defense_lobby.leave_dialog):
			hero_defense_lobby.leave_dialog.hide();hero_defense_lobby.leave_dialog.canceled.emit()
		else:hero_defense_lobby.request_back()
		return
	if is_instance_valid(legion_lobby):
		var legion_focus:=get_viewport().gui_get_focus_owner()
		if legion_focus is LineEdit or legion_focus is TextEdit:
			legion_focus.release_focus();DisplayServer.virtual_keyboard_hide();return
		if is_instance_valid(legion_lobby.leave_dialog):
			legion_lobby.leave_dialog.hide();legion_lobby.leave_dialog.canceled.emit()
		else:legion_lobby.request_back()
		return
	if is_instance_valid(vanguard_lobby):
		if is_instance_valid(vanguard_lobby.leave_dialog):
			vanguard_lobby.leave_dialog.hide();vanguard_lobby.leave_dialog.canceled.emit()
		else:vanguard_lobby.request_back()
		return
	if is_instance_valid(crossroads_lobby):
		if is_instance_valid(crossroads_lobby.leave_dialog):
			crossroads_lobby.leave_dialog.hide();crossroads_lobby.leave_dialog.canceled.emit()
		else:crossroads_lobby.request_back()
		return
	if is_instance_valid(maze_lobby):
		if is_instance_valid(maze_lobby.leave_dialog):
			maze_lobby.leave_dialog.hide();maze_lobby.leave_dialog.canceled.emit()
		else:maze_lobby.request_back()
		return
	if is_instance_valid(shared_lobby):
		var shared_focus:=get_viewport().gui_get_focus_owner()
		if shared_focus is LineEdit or shared_focus is TextEdit:
			shared_focus.release_focus();DisplayServer.virtual_keyboard_hide()
			if OS.is_debug_build():print("SS_NATIVE_SHARED_BACK text_preserved")
			return
		if is_instance_valid(shared_lobby.leave_dialog):
			shared_lobby.leave_dialog.hide();shared_lobby.leave_dialog.canceled.emit()
		else:shared_lobby.request_back()
		return
	if custom_games_open:show_mode_menu();return
	if is_instance_valid(ranked_lobby):
		var ranked_focus:=get_viewport().gui_get_focus_owner()
		if ranked_focus is LineEdit or ranked_focus is TextEdit:
			ranked_focus.release_focus();DisplayServer.virtual_keyboard_hide();ranked_lobby.report_lobby_targets()
			if OS.is_debug_build():print("SS_NATIVE_PVP_BACK text_preserved")
			return
		if is_instance_valid(ranked_lobby.leave_dialog):ranked_lobby.leave_dialog.resolve(false)
		else:ranked_lobby.request_leave()
		return
	var children:=get_children()
	children.reverse()
	for child in children:
		if child is SiegeConfirmDialog and child.visible:
			child.resolve(false)
			if OS.is_debug_build():print("SS_NATIVE_SYSTEM_BACK dialog")
			return
		if child is SiegePreviewDialog and child.visible:
			child.canceled.emit()
			if OS.is_debug_build():print("SS_NATIVE_SYSTEM_BACK preview")
			return
		if child is AcceptDialog and child.visible:
			child.canceled.emit()
			if OS.is_debug_build():print("SS_NATIVE_SYSTEM_BACK dialog")
			return
	var focused:=get_viewport().gui_get_focus_owner()
	if is_instance_valid(focused) and (focused is LineEdit or focused is TextEdit):
		focused.release_focus();DisplayServer.virtual_keyboard_hide()
		if OS.is_debug_build():print("SS_NATIVE_SYSTEM_BACK text_preserved")
		return
	if is_instance_valid(mastery_backup_text) and mastery_backup_text.is_inside_tree():
		show_backup();return
	if is_instance_valid(battle_backup_text) and battle_backup_text.is_inside_tree():
		show_backup();return
	if is_instance_valid(backup_text) and backup_text.is_inside_tree():
		show_options_menu();return
	if battle:
		confirm_leave()
		if OS.is_debug_build():print("SS_NATIVE_SYSTEM_BACK battle_confirmation")
		return
	if is_instance_valid(home_play) and home_play.is_inside_tree() and home_play.is_visible_in_tree():
		get_tree().quit();return
	show_menu()
func _notification(what:int)->void:
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		handle_native_back()
		return
	if what==NOTIFICATION_APPLICATION_PAUSED and battle and battle.phase=="wave":
		reset_combat_clock()
		paused=true
		update_hud()
		if OS.is_debug_build():print("SS_NATIVE_BACKGROUND_PAUSED")
	elif what==NOTIFICATION_APPLICATION_RESUMED and battle:
		reset_combat_clock()
		# Foreground is not permission to advance combat. Refresh the existing
		# HUD/field after the Android surface returns, preserving manual pause.
		update_hud()
		if is_instance_valid(field):field.queue_redraw()
		if OS.is_debug_build():print("SS_NATIVE_FOREGROUND ", "paused" if paused else "build")
		if is_instance_valid(pause_button):report_touch_target.call_deferred("PAUSE",pause_button)
func confirm_leave()->void:
	if not battle or battle.phase in ["won","lost"]:
		if ranked_practice:show_ranked_lobby()
		else:show_menu()
		return
	var prior_pause:=paused
	reset_combat_clock()
	paused=true
	var dialog:=SiegeConfirmDialog.new()
	dialog.title="Leave this battle?"
	dialog.ok_button_text="LEAVE"
	dialog.cancel_button_text="STAY"
	dialog.dialog_text="Your last build-phase formation is saved. Any active wave restarts when you resume." if not training and not survival_mode and battle_checkpoint_saved else "Current battle progress may be lost. Completed campaign stars stay saved."
	dialog.confirmed.connect(func():
		dialog.queue_free()
		if ranked_practice:show_ranked_lobby()
		else:show_menu())
	dialog.canceled.connect(func():reset_combat_clock();paused=prior_pause;update_hud();dialog.queue_free())
	add_child(dialog)
	dialog.popup_centered()
func _survival_completed(number:int)->void:
	if survival_mode:survival_record.record_wave(number)
func _battle_finished(won:bool)->void:
	finish_battle_result(won)
	if daily_run_day>=0 and daily_run_trial>=0 and training and training_saved and won and battle.phase=="won":
		var saved:bool=daily_record.record_success(daily_run_day,daily_run_trial,battle.lives,battle.max_lives)
		if saved:
			title_label.text+=" • DAILY ✓"
			show_daily_result_share(daily_run_day,daily_run_trial)
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_DAILY_CLEAR ",daily_run_day," ",daily_run_trial)
		daily_run_day=-1;daily_run_trial=-1
func show_daily_result_share(day:int,trial:int)->void:
	if is_instance_valid(daily_result_copy) or not daily_record.completed(day):return
	var daily:=daily_trial_for_day(day)
	if int(daily[0])!=trial:return
	var date:=Time.get_date_string_from_unix_time(day*86400)
	var mastery:="PERFECT" if battle.lives==battle.max_lives else "CLEARED"
	var streak_count:int=daily_record.streak(day)
	daily_share_text="Shadow Siege • Daily Challenge "+date+"\n"+str(daily[1])+" • "+mastery+"\n"+str(battle.hero.name)+" • Shrine %d/%d • Local streak %d day%s" % [battle.lives,battle.max_lives,streak_count,"" if streak_count==1 else "s"]
	daily_result_copy=btn(root_box,"COPY DAILY RESULT",func():
		DisplayServer.clipboard_set(daily_share_text)
		daily_result_copy.text="COPIED ✓")
	daily_result_copy.custom_minimum_size=Vector2(0,58)
	report_touch_target.call_deferred("COPY_DAILY_RESULT",daily_result_copy)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_DAILY_SHARE_READY ",trial," ",battle.lives," ",streak_count)
func finish_battle_result(won:bool)->void:
	if ranked_practice:
		title_label.text="PRACTICE CLEARED • No ranking points" if won else "PRACTICE LOST • Try another formation"
		return
	if sandbox_preview:
		title_label.text="SANDBOX PREVIEW COMPLETE • No campaign rewards"
		return
	if survival_mode:
		if won:survival_record.record_wave(200)
		title_label.text="SURVIVAL COMPLETE • 200 waves" if won else "SURVIVAL • Reached wave %d • Best clear %d" % [battle.wave,survival_record.best]
		return
	if rift_trial:
		var success:=won and battle.rift_exposed_ids.size()>=4
		if success and not training_saved:training_saved=rift_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Rift Watch mastered" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Expose four Duelists" if won else "TRIAL FAILED • Try again")
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_RIFT_TRIAL_RESULT ",success," ",battle.lives," ",battle.rift_exposed_ids.size())
		return
	if oracle_trial:
		var success:=won and battle.oracle_seals_broken>=3
		if success and not training_saved:training_saved=oracle_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Threefold Seals mastered" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Interrupt all three seals" if won else "TRIAL FAILED • Try again")
		return
	if sphinx_trial:
		var success:=won and battle.sphinx_rituals_broken>=2
		if success and not training_saved:training_saved=sphinx_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Opal Riddle mastered" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Break both riddles" if won else "TRIAL FAILED • Try again")
		return
	if crossroads_trial:
		var success:=won
		if success and not training_saved:training_saved=crossroads_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Crossroads defended" if training_saved else "TRIAL COMPLETE • Record not saved") if success else "TRIAL FAILED • Defend both entrances"
		return
	if emberglass_trial:
		var success:=won and battle.rime_dragons_defeated>=1 and battle.rime_breaths_broken>=2
		if success and not training_saved:training_saved=emberglass_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Emberglass mastered" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Ignite both breaths and defeat the Dragon" if won else "TRIAL FAILED • Try again")
		return
	if frostspire_trial:
		var success:=won and battle.monarchs_defeated>=1 and battle.crystal_wards_broken>=1
		if success and not training_saved:training_saved=frostspire_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Frostspire mastered" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Defeat the Monarch and break a ward" if won else "TRIAL FAILED • Try again")
		return
	if hourglass_trial:
		var success:=won and battle.hourglass_stopped>=4
		if success and not training_saved:training_saved=hourglass_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Hourglass Run mastered" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Stop four distinct dashes" if won else "TRIAL FAILED • Try again")
		return
	if ink_trial:
		var success:=won and battle.ink_veils_broken>=3
		if success and not training_saved:training_saved=ink_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Ink Veils mastered" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Break three Ink Veils with normal hero hits" if won else "TRIAL FAILED • Try again")
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_INK_SUPPORT_RESULT ",won," ",battle.lives," ",battle.ink_veils_broken," ",training_saved)
		return
	if forbidden_archive_trial:
		var success:=won and battle.archive_seals_broken>=2 and battle.chronolocks_broken>=2
		if success and not training_saved:training_saved=forbidden_archive_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Forbidden Archive mastered" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Break both seals and both time locks" if won else "TRIAL FAILED • Try again")
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_FORBIDDEN_ARCHIVE_RESULT ",won," ",battle.lives," ",battle.archive_seals_broken," ",battle.chronolocks_broken," ",training_saved)
		return
	if archive_trial:
		var success:=won and battle.archive_seals_broken>=2
		if success and not training_saved:training_saved=archive_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Both archive seals broken" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Break both seals with normal hero hits" if won else "TRIAL FAILED • Try again")
		return
	if rune_trial:
		var success:=won and battle.leeches_defeated>=6 and battle.weaver_recovery_time>=5.0
		if success and not training_saved:training_saved=rune_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Rune Watch mastered" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Defeat all Leeches and recover 5s" if won else "TRIAL FAILED • Try again")
		return
	if opal_trial:
		var success:=won and battle.opal_wards_removed>=4 and battle.opal_marked_hits>=6
		if success and not training_saved:training_saved=opal_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Opal synergy mastered" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Etch four wards and hit six marked foes" if won else "TRIAL FAILED • Try again")
		return
	if clockwork_trial:
		var success:=won and battle.chronolocks_broken>=2
		if success and not training_saved:training_saved=clockwork_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Both time locks broken" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Interrupt both time locks" if won else "TRIAL FAILED • Try again")
		return
	if astral_trial:
		var success:=won and battle.constellations_broken>=2
		if success and not training_saved:training_saved=astral_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Both constellations broken" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Break both constellations" if won else "TRIAL FAILED • Try again")
		return
	if moonwatch_trial:
		var success:=won and battle.stalkers_revealed>=3
		if success and not training_saved:training_saved=moonwatch_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Stalkers revealed" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Reveal three stalkers" if won else "TRIAL FAILED • Try again")
		return
	if mist_trial:
		var success:=won and battle.mist_veils_broken>=2
		if success and not training_saved:training_saved=mist_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Both veils dispersed" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Disperse both veils" if won else "TRIAL FAILED • Try again")
		return
	if mirror_trial:
		var success:=won and battle.mirror_defeated>=1 and battle.reflections_defeated>=2 and battle.reflections_escaped==0
		if success and not training_saved:training_saved=mirror_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Reflections defeated" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Defeat both reflections" if won else "TRIAL FAILED • Try again")
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_MIRROR_TRIAL_RESULT ",success," ",battle.lives," ",battle.reflections_defeated," ",battle.reflections_escaped," ",battle.mirror_defeated," ",training_saved)
		return
	if jade_trial:
		var success:=won and battle.jade_rituals_broken>=2
		if success and not training_saved:training_saved=jade_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Both rituals broken" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Break both rituals" if won else "TRIAL FAILED • Try again")
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_JADE_TRIAL_RESULT ",success," ",battle.lives," ",battle.jade_rituals_broken," ",training_saved)
		return
	if storm_trial:
		var success:=won and battle.tempest_grounded>=2
		if success and not training_saved:training_saved=storm_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Both charges stopped" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Stop both charges" if won else "TRIAL FAILED • Try again")
		return
	if training:
		var success:=won and battle.wards_interrupted>0
		if success and not training_saved:training_saved=training_journal.record_success(battle.lives,battle.max_lives)
		title_label.text=("TRIAL COMPLETE • Ward interrupted" if training_saved else "TRIAL COMPLETE • Record not saved") if success else ("TRIAL • Ward not interrupted" if won else "TRIAL FAILED • Try again")
		return
	var previous_stars:=campaign.stars(realm_index)
	var previous_total:=campaign.total_stars()
	var saved:=false
	if won:
		saved=campaign.record_win(realm_index,battle.lives,battle.max_lives)
		title_label.text="VICTORY • "+str(campaign.stars(realm_index))+"/3 stars" if saved else "VICTORY • Progress not saved"
	else:
		title_label.text="DEFEAT • Try again"
	if not won or saved:
		if not checkpoint.discard():checkpoint.warning="Unable to remove completed battle checkpoint."
	show_campaign_result(won,saved,previous_stars,previous_total)
func show_campaign_result(won:bool,saved:bool,previous_stars:int,previous_total:int)->void:
	if is_instance_valid(result_overlay):return
	var current_realm:=realm_index
	var earned:=3 if battle.lives==battle.max_lives else (2 if battle.lives*2>=battle.max_lives else 1)
	if not won:earned=0
	result_overlay=ColorRect.new()
	result_overlay.color=Color(0.025,0.02,0.05,0.82)
	result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	result_overlay.mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(result_overlay)
	var center:=CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	result_overlay.add_child(center)
	var panel:=PanelContainer.new()
	panel.custom_minimum_size=Vector2(600,0)
	panel.add_theme_stylebox_override("panel",make_style(Color("#20192f"),Color("#f2c78b") if won else Color("#b66e80"),26))
	center.add_child(panel)
	var content:=VBoxContainer.new()
	content.add_theme_constant_override("separation",12)
	panel.add_child(content)
	var header:=text_label("VICTORY" if won else "SHRINE LOST",48)
	header.add_theme_color_override("font_color",Color("#ffe0a1") if won else Color("#ffa6ab"))
	content.add_child(header)
	var banner:=HBoxContainer.new()
	banner.add_theme_constant_override("separation",10)
	content.add_child(banner)
	result_realm_art=TextureRect.new()
	result_realm_art.texture=load(trial_preview_path(9,current_realm) if mirror_trial else (trial_preview_path(8,current_realm) if jade_trial else realm_preview_path(current_realm)))
	result_realm_art.custom_minimum_size=Vector2(142,108)
	result_realm_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	result_realm_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	banner.add_child(result_realm_art)
	var story:=VBoxContainer.new()
	story.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	story.alignment=BoxContainer.ALIGNMENT_CENTER
	banner.add_child(story)
	var realm_name:=text_label(str(catalog.maps[current_realm].name),26)
	realm_name.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	story.add_child(realm_name)
	story.add_child(text_label(str(battle.difficulty.name)+" • "+str(battle.hero.name),20))
	result_hero_art=TextureRect.new()
	result_hero_art.texture=hero_portrait(battle.hero_id,battle.hero_skin_id)
	result_hero_art.custom_minimum_size=Vector2(98,108)
	result_hero_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	result_hero_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	banner.add_child(result_hero_art)
	result_stars=text_label("★".repeat(earned)+"☆".repeat(3-earned),54)
	result_stars.add_theme_color_override("font_color",Color("#f6ce75"))
	content.add_child(result_stars)
	result_summary=text_label("Waves %d/%d • Shrine %d/%d\nEnemies defeated: %d" % [battle.wave,battle.map.waves,battle.lives,battle.max_lives,battle.kills],23)
	content.add_child(result_summary)
	var record_text:="No progress lost. Try another formation."
	if won:record_text=("+%d campaign stars • Best %d/3" % [campaign.stars(current_realm)-previous_stars,campaign.stars(current_realm)]) if saved else "Progress not saved. Last preparation retained."
	content.add_child(text_label(record_text,22))
	result_unlocks=null
	if won and saved:
		var unlocked:=campaign.unlocks_between(catalog,previous_total,campaign.total_stars())
		var messages:Array[String]=[]
		if unlocked.guardians.size()>0:messages.append("%d NEW GUARDIANS • %s" % [unlocked.guardians.size(),", ".join(unlocked.guardians)])
		if unlocked.skins.size()>0:messages.append("NEW SKIN • "+", ".join(unlocked.skins))
		if not messages.is_empty():
			result_unlocks=text_label("\n".join(messages),20)
			result_unlocks.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			result_unlocks.add_theme_color_override("font_color",Color("#8ee5c4"))
			content.add_child(result_unlocks)
	if won and saved and current_realm+1<campaign.unlocked:
		result_next=btn(content,"NEXT • "+str(catalog.maps[current_realm+1].name),func():start(current_realm+1))
		result_next.add_theme_stylebox_override("normal",make_style(Color("#67432d"),Color("#f4c780"),14))
	else:result_next=null
	result_retry=btn(content,"PLAY AGAIN",func():
		if OS.is_debug_build():print("SS_NATIVE_CAMPAIGN_RETRY ",current_realm)
		start(current_realm))
	if won:
		result_share_text="Shadow Siege • %s (%s) %s\n%s • Waves %d/%d • Shrine %d/%d • %d foes defeated" % [str(battle.map.name),str(battle.difficulty.name),result_stars.text,str(battle.hero.name),battle.wave,battle.map.waves,battle.lives,battle.max_lives,battle.kills]
		if not saved:result_share_text+="\nCampaign record not saved"
		var buttons:=HBoxContainer.new()
		content.add_child(buttons)
		result_home=btn(buttons,"RETURN HOME",show_menu)
		result_copy=btn(buttons,"COPY RESULT",func():
			DisplayServer.clipboard_set(result_share_text)
			result_copy.text="COPIED ✓")
		result_copy.tooltip_text="Copy your actual battle score to share manually."
	else:
		result_copy=null
		result_share_text=""
		result_home=btn(content,"RETURN HOME",show_menu)
	if OS.is_debug_build():print("SS_NATIVE_CAMPAIGN_RESULT ","won" if won else "lost"," ",earned)
	report_touch_target.call_deferred("RESULT_RETRY",result_retry)
func _tile(cell:Vector2i)->void:
	if not battle or paused or battle.phase not in ["build","wave"]:return
	if mode=="move":
		if battle.move_hero(cell):
			mode="build"
			if OS.is_debug_build():print("SS_NATIVE_HERO_MOVED ",cell.x," ",cell.y)
			save_battle_checkpoint()
	elif mode=="skill":
		if battle.cast(cell):mode="build"
	else:
		selected=cell
		field.selected_cell=cell
		var placed:=battle.place(cell,battle.selected_type)
		if placed and OS.is_debug_build():print("SS_NATIVE_PLACED ",cell.x," ",cell.y)
		if placed and mirror_trial and OS.is_debug_build() and OS.has_feature("android"):
			print("SS_NATIVE_MIRROR_GUARDIAN_PLACED ",battle.selected_type," ",cell.x," ",cell.y)
		if placed and ink_trial and OS.is_debug_build() and OS.has_feature("android"):
			print("SS_NATIVE_INK_SUPPORT_PLACED ",battle.selected_type," ",cell.x," ",cell.y)
		if placed and rune_trial and OS.is_debug_build() and OS.has_feature("android"):
			print("SS_NATIVE_RUNE_GUARDIAN_PLACED ",battle.selected_type," ",cell.x," ",cell.y)
		if placed and forbidden_archive_trial and OS.is_debug_build() and OS.has_feature("android"):
			print("SS_NATIVE_FORBIDDEN_GUARDIAN_PLACED ",battle.selected_type," ",cell.x," ",cell.y)
		if placed and jade_trial and OS.is_debug_build() and OS.has_feature("android"):
			print("SS_NATIVE_JADE_GUARDIAN_PLACED ",battle.selected_type," ",cell.x," ",cell.y)
	update_hud()
	if mode=="build" and not battle.tower_at(selected).is_empty():
		report_touch_target.call_deferred("SELL",sell_button)
		report_touch_target.call_deferred("UPGRADE",upgrade_button)
func add_hud_stat(key:String,color:Color)->void:
	var panel:=PanelContainer.new()
	panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size=Vector2(90,60)
	panel.add_theme_stylebox_override("panel",ornate_battle_frame(Color.WHITE.lerp(color,0.17)))
	hud.add_child(panel)
	var box:=VBoxContainer.new()
	box.add_theme_constant_override("separation",0)
	panel.add_child(box)
	var heading:=HBoxContainer.new()
	heading.alignment=BoxContainer.ALIGNMENT_CENTER
	heading.add_theme_constant_override("separation",5)
	box.add_child(heading)
	var icon:=TextureRect.new()
	icon.texture=HUD_ART[key]
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size=Vector2(22,22)
	heading.add_child(icon)
	hud_icons[key]=icon
	var title:=text_label(key,15)
	title.add_theme_color_override("font_color",color)
	heading.add_child(title)
	var number:=text_label("",26)
	box.add_child(number)
	hud_values[key]=number
	if key in ["WAVE","SHRINE"]:
		var meter:=ProgressBar.new()
		meter.show_percentage=false
		meter.custom_minimum_size=Vector2(0,5)
		meter.max_value=1.0;meter.step=0.001
		var empty:=make_style(Color("#11101d"),Color.TRANSPARENT,2);empty.set_border_width_all(0)
		var fill:=make_style(color,Color.TRANSPARENT,2);fill.set_border_width_all(0)
		meter.add_theme_stylebox_override("background",empty)
		meter.add_theme_stylebox_override("fill",fill)
		box.add_child(meter)
		hud_meters[key]=meter
# Simulation still advances on every tick. The visual HUD does not need
# to rebuild every label and role button at that frequency; immediate
# gold, life, selection, phase and readiness transitions remain live.
const HUD_REFRESH_INTERVAL:float=0.12
var hud_snapshot:Array=[]
var hud_last_elapsed:float=-100.0
var hud_update_count:int=0
func hud_state_key()->Array:
	if not battle:return []
	return [battle.phase,battle.wave,battle.gold,battle.lives,battle.kills,battle.skill_cd<=0.0,battle.hero_cd<=0.0,battle.towers.size(),battle.selected_type,battle.boss_notice]
func request_hud_update()->void:
	if combat_frame_advancing:
		combat_hud_pending=true
		return
	if not battle or not is_instance_valid(hud):return
	if hud_state_key()!=hud_snapshot or battle.phase!="wave" or battle.elapsed-hud_last_elapsed>=HUD_REFRESH_INTERVAL:
		update_hud()
func make_boss_meter(ink:Color)->ProgressBar:
	var bar:=ProgressBar.new()
	bar.show_percentage=false;bar.max_value=1.0;bar.step=0.001
	bar.custom_minimum_size=Vector2(0,9)
	bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var bg:=make_style(Color("#191327"),Color.TRANSPARENT,3)
	bg.set_border_width_all(0)
	var fill:=make_style(ink,Color.TRANSPARENT,3)
	fill.set_border_width_all(0)
	bar.add_theme_stylebox_override("background",bg)
	bar.add_theme_stylebox_override("fill",fill)
	return bar
# The actual first living boss drives the portrait and a brief arrival
# badge. The portrait occupies the existing header row; no popup,
# camera interruption, gameplay delay or touch-field height change.
func update_boss_intro(status:String)->String:
	if not is_instance_valid(boss_portrait) or not battle:return status
	var info:=battle.boss_meter_data()
	if info.is_empty():
		boss_portrait.hide()
		boss_label.add_theme_color_override("font_color",Color("#e6baff"))
		return status
	var id:=int(info.id)
	if id!=introduced_boss_id:
		introduced_boss_id=id
		boss_intro_until=battle.elapsed+1.8
		boss_portrait.texture=enemy_portrait(str(info.type))
		report_touch_target.call_deferred("BOSS_FOCUS",boss_portrait)
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_BOSS_ENTRANCE ",info.type," ",id," ",boss_portrait.texture.get_size())
	boss_portrait.show()
	var entering:=battle.elapsed<boss_intro_until
	boss_label.add_theme_color_override("font_color",Color("#ffca8b") if entering else Color("#e6baff"))
	return ("BOSS • "+status) if entering else status
# The exact current living boss's charge transition announces a real
# danger once. Repeated HUD refreshes cannot repeat the cue, and
# interruption/expiration resets it for a later genuine charge.
func compact_boss_status(full:String,live:bool)->String:
	# Keep presentation height stable as the actual phase cue appears.
	# The first line is identity/HP/shield, the second the tactical cue.
	# Retain the exact unabridged description in a tooltip as well.
	boss_label.tooltip_text=full
	if not live:return full
	var parts:=full.split(" • ",false)
	var identity_count:=4 if full.begins_with("BOSS • ") else 3
	if parts.size()<=identity_count:return full
	return " • ".join(parts.slice(0,identity_count))+"\n"+" • ".join(parts.slice(identity_count))
func update_boss_charge_cue(info:Dictionary)->void:
	if is_instance_valid(boss_danger_edge):
		var warning:bool=visual_quality=="cinematic" and not info.is_empty() and info.get("charging",false)
		boss_danger_edge.visible=warning
		if warning:
			# Actual remaining charge controls the warning intensity. Never
			# cover the center of the field or change the simulation clock.
			var urgency:=1.0-clampf(float(info.charge),0.0,1.0)
			boss_danger_edge.modulate=Color(1.0,.46,.22,.16+.26*urgency)
			if not charge_cue_active and OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_BOSS_DANGER_EDGE ",info.type," ",info.id)
	if info.is_empty():
		charge_cue_boss_id=-1;charge_cue_active=false
		if is_instance_valid(boss_portrait):boss_portrait.modulate=Color.WHITE
		return
	var id:=int(info.id)
	if id!=charge_cue_boss_id:charge_cue_boss_id=id;charge_cue_active=false
	var charging:bool=info.charging
	if charging and not charge_cue_active:
		combat_audio.play_event("boss_charge")
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_BOSS_CHARGE_CUE ",info.type," ",id)
	charge_cue_active=charging
	if is_instance_valid(boss_portrait):
		var pulse:=.45+.4*sin(battle.elapsed*8.0)
		boss_portrait.modulate=Color.WHITE.lerp(Color("#ffbc86"),pulse) if charging else Color.WHITE
func update_boss_meters()->void:
	if not battle or not is_instance_valid(boss_meter_row):return
	var info:=battle.boss_meter_data()
	update_boss_charge_cue(info)
	boss_meter_row.modulate.a=0.0 if info.is_empty() else 1.0
	boss_health_meter.value=float(info.get("hp",0.0))
	boss_charge_meter.value=float(info.get("charge",0.0))
	boss_charge_meter.modulate.a=1.0 if info.get("charging",false) else 0.0
	var guards:=clampi(int(info.get("mirror_guards",0)),0,2)
	var jade_ritual:bool=bool(info.get("jade_ritual",false))
	var special_mode:="jade" if jade_ritual else ("mirror" if guards>0 else "")
	boss_charge_meter.visible=special_mode.is_empty()
	boss_mirror_ward.visible=not special_mode.is_empty()
	if special_mode!=boss_special_meter_mode:
		boss_special_meter_mode=special_mode
		for i in range(boss_mirror_segments.size()):
			var fill:=boss_mirror_segments[i].get_theme_stylebox("fill") as StyleBoxFlat
			if fill:fill.bg_color=Color("#b6f4bc") if jade_ritual and i==0 else (Color("#ffc578") if jade_ritual else Color("#c3f8ff"))
		boss_mirror_ward.tooltip_text="Ritual time / damage to interrupt" if jade_ritual else "Owned Crown Reflections"
	if jade_ritual:
		boss_mirror_segments[0].value=float(info.charge)
		boss_mirror_segments[1].value=float(info.jade_interrupt_ratio)
		if OS.is_debug_build() and OS.has_feature("android") and not boss_jade_meter_reported:
			boss_jade_meter_reported=true
			print("SS_NATIVE_JADE_RITUAL_HUD ",roundi(float(info.charge)*100)," ",roundi(float(info.jade_interrupt_ratio)*100))
	else:
		boss_jade_meter_reported=false
		for i in range(boss_mirror_segments.size()):boss_mirror_segments[i].value=1.0 if i<guards else 0.0
	if guards!=boss_mirror_reported:
		if OS.is_debug_build() and OS.has_feature("android") and (guards>0 or boss_mirror_reported>0):
			print("SS_NATIVE_MIRROR_WARD_HUD ",guards)
		boss_mirror_reported=guards
	if OS.is_debug_build() and OS.has_feature("android") and not info.is_empty() and info.charging and not boss_meter_drawn:
		boss_meter_drawn=true
		print("SS_NATIVE_BOSS_CHARGE_METER ",info.type," ",roundi(float(info.hp)*100)," ",roundi(float(info.charge)*100))
func update_hud()->void:
	if not is_instance_valid(hud) or not battle:return
	hud_snapshot=hud_state_key()
	hud_last_elapsed=battle.elapsed
	hud_update_count+=1
	update_roster_filter()
	if active_roster_kind!=battle.selected_type:
		if roster_buttons.has(active_roster_kind):roster_buttons[active_roster_kind].set_pressed_no_signal(false)
		active_roster_kind=battle.selected_type
	if roster_buttons.has(active_roster_kind):roster_buttons[active_roster_kind].set_pressed_no_signal(true)
	speed_button.text="%d× SPEED" % int(speed)
	hud_values.WAVE.text="%d/%d" % [battle.wave,battle.map.waves]
	hud_values.GOLD.text=str(battle.gold)
	hud_values.SHRINE.text="%d/%d" % [battle.lives,battle.max_lives]
	hud_values.SHRINE.add_theme_color_override("font_color",Color("#ff777f") if battle.lives<=3 else Color("#f9e5ca"))
	hud_meters.WAVE.value=clampf(float(battle.wave-(1 if battle.phase in ["wave","lost"] else 0))/float(battle.map.waves),0.0,1.0)
	hud_meters.SHRINE.value=float(battle.lives)/float(battle.max_lives)
	var shrine_fill:StyleBoxFlat=hud_meters.SHRINE.get_theme_stylebox("fill")
	shrine_fill.bg_color=Color("#ff777f") if battle.lives<=3 else Color("#8ee5c4")
	hud_values.KO.text=str(battle.kills)
	var status:=battle.boss_status()
	var visible_status:=update_boss_intro(status) if not status.is_empty() else update_boss_intro(training_hint())
	boss_label.text=compact_boss_status(visible_status,not status.is_empty())
	update_boss_meters()
	var price:=battle.upgrade_price(selected)
	upgrade_button.disabled=price<0 or battle.gold<price or battle.phase not in ["build","wave"]
	upgrade_button.text="UP %d G" % price if price>=0 else "UPGRADE"
	var t:=battle.tower_at(selected)
	if not t.is_empty() and int(t.level)==5:upgrade_button.text="MAX LV"
	SiegeGuardianTierFX.update_upgrade_icon(upgrade_button,t.get("level"),price,battle.phase in ["build","wave"] and not t.is_empty())
	# A clean deployment bar only shows actions that apply to a selected tower.
	priority_button.visible=not t.is_empty()
	sell_button.visible=not t.is_empty()
	upgrade_button.visible=not t.is_empty()
	build_action_hint.visible=t.is_empty()
	priority_button.disabled=t.is_empty() or battle.phase not in ["build","wave"]
	sell_button.disabled=priority_button.disabled or battle.sell_value(selected)<=0
	sell_button.text="SELL" if t.is_empty() else "SELL %d" % battle.sell_value(selected)
	priority_button.text="TARGET" if t.is_empty() else "TARGET: "+str(t.priority).to_upper()
	if t.is_empty():
		var spec:Dictionary=catalog.towers[battle.selected_type]
		tower_info.text="%s  •  %d G  •  %.2f range\nTap a free pad to deploy" % [spec.name,spec.cost,spec.range]
		if battle.guardian_capacity<80:
			var cap_text:="Formation %d/%d" % [battle.towers.size(),battle.guardian_capacity]
			if battle.towers.size()>=battle.guardian_capacity:cap_text+=" • Sell one to deploy"
			tower_info.text="%s  •  %d G  •  %.2f range\n%s" % [spec.name,spec.cost,spec.range,cap_text]
	else:
		tower_info.text="%s   Lv.%d   •   %.2f range" % [catalog.towers[t.type].name,t.level,battle.guardian_range(t)]
		var terrain_factor:=battle.terrain_range_multiplier(t.cell)
		if not is_equal_approx(terrain_factor,1.0):
			tower_info.text+=" • CRYSTAL %+d%%" % roundi((terrain_factor-1.0)*100.0)
			if OS.is_debug_build() and OS.has_feature("android"):
				var signal_key:=str(t.cell)+" "+str(roundi((terrain_factor-1.0)*100.0))
				if terrain_hud_marker!=signal_key:
					terrain_hud_marker=signal_key
					print("SS_NATIVE_TERRAIN_HUD ",signal_key)
		var interval_factor:=battle.terrain_interval_multiplier(t.cell)
		if not is_equal_approx(interval_factor,1.0):
			tower_info.text+=" • %.2fs CD (%+d%%)" % [battle.guardian_interval(t),roundi((interval_factor-1.0)*100)]
			if OS.is_debug_build() and OS.has_feature("android"):
				var marker:=str(t.cell)+" "+str(roundi((interval_factor-1.0)*100))
				if interval_hud_marker!=marker:
					interval_hud_marker=marker
					print("SS_NATIVE_INTERVAL_HUD ",marker)
		var shield_factor:=battle.terrain_shield_multiplier(t.cell)
		if not is_equal_approx(shield_factor,1.0):
			tower_info.text+=" • SHIELD %+d%%" % roundi((shield_factor-1.0)*100)
			if OS.is_debug_build() and OS.has_feature("android"):
				var marker:=str(t.cell)+" "+str(roundi((shield_factor-1.0)*100))
				if shield_hud_marker!=marker:
					shield_hud_marker=marker
					print("SS_NATIVE_SHIELD_TERRAIN_HUD ",marker)
		if t.time_lock>0:tower_info.text+=" • LOCKED %.1fs" % t.time_lock
		if not battle.sun_source(t).is_empty():tower_info.text+=" • SUN"
		if t.type=="moon":tower_info.text+=" • MOON %d/3" % int(t.moon_hits)
		if not battle.binder_source(t).is_empty():tower_info.text+=" • BOUND"
		elif not battle.warder_source(t).is_empty():tower_info.text+=" • WARD"
	skill_button.tooltip_text=("%d%% skill recovery • Rune Leech" % roundi(battle.hero_skill_recovery()*100.0)) if not battle.hero_leech_source().is_empty() else ("Star Weaver • Skill recovery +20%" if not battle.hero_weaver_source().is_empty() else "")
	field.interaction_mode="build" if paused else mode
	field.opening_pad=battle.opening_recommended_pad() if guided_opening and not paused and mode=="build" else Vector2i(-1,-1)
	move_button.disabled=paused or battle.phase not in ["build","wave"] or (battle.hero_cd>0 and mode!="move")
	move_button.text="CANCEL MOVE" if mode=="move" else "MOVE HERO"
	skill_button.disabled=battle.phase!="wave" or (battle.skill_cd>0 and mode!="skill") or paused
	skill_button.self_modulate=Color(1.16,1.09,.77) if opening_skill_ready() else Color.WHITE
	skill_meter.value=clampf(1.0-battle.skill_cd/float(battle.hero.cooldown),0.0,1.0) if battle.phase=="wave" or battle.skill_cd>0 else 0.0
	var skill_fill:StyleBoxFlat=skill_meter.get_theme_stylebox("fill")
	skill_fill.bg_color=Color("#cfd4ff") if battle.hero_seal_time>0 else Color("#cc98ff") if not battle.hero_leech_source().is_empty() else Color(str(battle.hero.color))
	if battle.phase=="wave" and battle.skill_cd<=0 and battle.skill_ready_pulse>0.0:
		skill_fill.bg_color=skill_fill.bg_color.lerp(Color("#ffe5a2"),clampf(battle.skill_ready_pulse/battle.SKILL_READY_PULSE_TIME,0.0,1.0))
	skill_button.text="CANCEL SKILL" if mode=="skill" else ("%s %.0fs" % [battle.hero.skill,ceilf(battle.skill_cd)] if battle.skill_cd>0 else str(battle.hero.skill))
	pause_button.text="RESUME" if paused else "PAUSE"
	pause_button.icon=ACTION_ART["march" if paused else "pause"]
	launch.disabled=battle.phase!="build" or paused
	scout_button.disabled=launch.disabled
	launch.text="START WAVE "+str(battle.wave+1) if battle.phase=="build" else battle.phase.to_upper()
	if is_instance_valid(title_label) and battle.phase in ["build","wave"]:
		title_label.text=battle_hint()
		if OS.is_debug_build() and OS.has_feature("android") and guided_opening and battle.wave==1 and battle.phase=="wave":
			var coach_state:="ready" if title_label.text.begins_with("3 • Skill ready") else ("recharging" if title_label.text.begins_with("3 • Skill recharging") else "")
			if coach_state!=opening_coach_report:
				opening_coach_report=coach_state
				if not coach_state.is_empty():print("SS_NATIVE_OPENING_COACH ",coach_state)
func training_hint()->String:
	if forbidden_archive_trial:
		var gates:Array[int]=battle.upcoming_lane_counts()
		return "Seals %d/2 • Locks %d/2 • A %d / B %d" % [mini(2,battle.archive_seals_broken),mini(2,battle.chronolocks_broken),gates[0],gates[1]]
	if rift_trial:return "Overlap guardians • Exposed %d/4" % mini(4,battle.rift_exposed_ids.size())
	if sandbox_preview:return "SANDBOX • Costume preview only"
	if not battle.alternate_path.is_empty():
		var counts:Array[int]=battle.active_lane_counts()
		var incoming:Array[int]=battle.upcoming_lane_counts()
		if battle.phase=="wave":return "Gate A %d (+%d) • Gate B %d (+%d)" % [counts[0],incoming[0],counts[1],incoming[1]]
		return "Next: Gate A %d • Gate B %d • Scout" % [incoming[0],incoming[1]]
	if oracle_trial:return "Interrupt all three seals (%d/3)" % mini(3,battle.oracle_seals_broken)
	if sphinx_trial:return "Break both Opal Riddles (%d/2)" % mini(2,battle.sphinx_rituals_broken)
	if emberglass_trial:return "Rime Dragon %d/1 • Breaths %d/2" % [mini(1,battle.rime_dragons_defeated),mini(2,battle.rime_breaths_broken)]
	if frostspire_trial:return "Monarch %d/1 • Crystal wards %d/1" % [mini(1,battle.monarchs_defeated),mini(1,battle.crystal_wards_broken)]
	if hourglass_trial:return "Slow or freeze • Dashes %d/4" % mini(4,battle.hourglass_stopped)
	if ink_trial:return "Normal hero hits • Ink Veils %d/3" % mini(3,battle.ink_veils_broken)
	if archive_trial:return "Normal hero hits • Seals %d/2" % battle.archive_seals_broken
	if rune_trial:return "Leeches %d/6 • Supported %.1f/5s" % [mini(6,battle.leeches_defeated),minf(5.0,battle.weaver_recovery_time)]
	if opal_trial:return "Wards %d/4 • Marked foes %d/6" % [mini(4,battle.opal_wards_removed),mini(6,battle.opal_marked_hits)]
	if clockwork_trial:return "Target BOSS • Break locks (%d/2)" % battle.chronolocks_broken
	if astral_trial:return "Break both constellations (%d/2)" % battle.constellations_broken
	if moonwatch_trial:return "Reveal Phase Stalkers (%d/3)" % mini(battle.stalkers_revealed,3)
	if mist_trial:return "Disperse both Mist veils (%d/2)" % battle.mist_veils_broken
	if mirror_trial:
		if battle.phase=="wave":
			for e in battle.enemies:
				if e.type=="husk" and e.hp>0:
					return "Husk burning • Defeat before fire fades" if e.burn>0 else "Burn Mirror Husk to prevent two fragments"
		return "Defeat both Reflections (%d/2)" % battle.reflections_defeated
	if jade_trial:return "Break both Jade rituals (%d/2)" % battle.jade_rituals_broken
	if storm_trial:return "Stop both Tempest charges (%d/2)" % battle.tempest_grounded
	return "Interrupt the Eclipse Ward with Yuki" if training else "DEFEND THE SHRINE"
# First-wave coaching highlights a usable special only when there
# are live targets and the cooldown is actually ready. Never force
# the player into a modal or change combat timing.
func opening_skill_ready()->bool:
	if not guided_opening or not battle or paused or mode!="build" or battle.phase!="wave" or battle.wave!=1 or battle.skill_cd>0.0:return false
	for e in battle.enemies:
		if e.hp>0:return true
	return false
func battle_hint()->String:
	if paused:return "Battle paused • Tap RESUME to continue"
	if not training and not survival_mode and not battle_checkpoint_saved and not checkpoint.warning.is_empty():return checkpoint.warning
	if mode=="move":return "Choose a glowing road tile to move your hero"
	if mode=="skill":
		var best:int=0
		for n in battle.skill_target_counts().values():best=maxi(best,int(n))
		if best>1:return "Gold tiles • Hit up to %d foes" % best
		if best==1:return "Tap a glowing tile • 1 foe"
		return "No foes in range yet • Wait or cancel"
	if battle.hero_seal_time>0:return "Archive seal • Skill recovery halted %.1fs" % battle.hero_seal_time
	if not battle.hero_leech_source().is_empty():return "Rune Leech • Skill recovery %d%% • Move or freeze" % roundi(battle.hero_skill_recovery()*100.0)
	if guided_opening:
		if battle.wave<=1 and battle.towers.is_empty():
			return "1 • Tap the gold pad or deploy anywhere free" if field.opening_pad.x>=0 else "1 • Choose a guardian and tap a free pad"
		if battle.wave==0:return "2 • Build more or tap START WAVE"
		if battle.wave==1 and battle.phase=="wave":
			if battle.skill_cd>0.0:return "3 • Skill recharging • %.0fs" % ceilf(battle.skill_cd)
			if opening_skill_ready():return "3 • Skill ready — tap "+str(battle.hero.skill)
			return "3 • Wait for foes, then tap the hero skill"
		if battle.wave==1 and battle.phase=="build":return "4 • Upgrade a guardian or deploy another"
	return "Selected: "+str(catalog.towers[battle.selected_type].name)+"  •  "+str(speed)+"×"
# Return the number of actual simulation ticks for regression tests.
# A long interruption is deliberately discarded beyond a quarter second;
# a pause, wave end or replacement never advances a different battle.
func advance_battle_clock(dt:float)->int:
	if not battle or paused:
		combat_clock_remainder=0.0
		return 0
	var frame_time:=clampf(dt,0.0,COMBAT_MAX_FRAME)*speed
	if battle.phase!="wave":
		combat_clock_remainder=0.0
		battle.step(frame_time)
		return 0
	var active_battle:=battle
	var work_started:int=Time.get_ticks_usec() if is_instance_valid(field) and field.cpu_profile_enabled else 0
	combat_clock_remainder+=frame_time
	var steps:=0
	combat_frame_advancing=true
	combat_hud_pending=false
	while combat_clock_remainder+0.000001>=COMBAT_TICK and steps<COMBAT_MAX_STEPS:
		combat_clock_remainder=maxf(0.0,combat_clock_remainder-COMBAT_TICK)
		active_battle.step(COMBAT_TICK)
		steps+=1
		if battle!=active_battle or paused or active_battle.phase!="wave":
			combat_clock_remainder=0.0
			break
	combat_frame_advancing=false
	if combat_hud_pending:
		combat_hud_pending=false
		request_hud_update()
	# The bounded interval and supported 3× speed fit in 24 steps.
	# Guard against accumulated debt if future modes change that contract.
	if steps==COMBAT_MAX_STEPS:
		combat_clock_remainder=minf(combat_clock_remainder,COMBAT_TICK)
	if work_started>0 and steps>0 and battle==active_battle and is_instance_valid(field):
		field.record_cpu_sample("simulation",float(Time.get_ticks_usec()-work_started)*0.001)
	return steps
# Separate UI command, residual texture preparation and actual simulation
# start. The real next queue is computed without consuming it.
var last_wave_launch:Dictionary={}
func launch_battle_wave()->void:
	if not battle or paused or battle.phase!="build" or battle.wave>=int(battle.map.waves):return
	var began:=Time.get_ticks_usec()
	var queue:Array=battle.wave_queue(battle.wave+1)
	var remaining:int=field.missing_enemy_frames(queue)
	field.prepare_enemy_wave(queue)
	var prepared:=Time.get_ticks_usec()
	if battle.begin_wave():
		reset_combat_clock()
		last_wave_launch={"wave":battle.wave,"remaining_frames":remaining,"warm_ms":float(prepared-began)*0.001,"command_ms":float(Time.get_ticks_usec()-began)*0.001,"sim_elapsed":battle.elapsed}
		if OS.is_debug_build():
			print("SS_NATIVE_WAVE ",battle.wave)
			if OS.has_feature("android"):print("SS_NATIVE_WAVE_LAUNCH ",battle.wave," ",remaining," ",last_wave_launch.warm_ms," ",last_wave_launch.command_ms," ",battle.elapsed)
	update_hud()
func reset_combat_clock()->void:
	combat_clock_remainder=0.0
	combat_last_tick_usec=Time.get_ticks_usec()

func _process(dt:float)->void:
	# Some engine configurations also clamp the idle delta under a stall.
	# Monotonic elapsed time is independent of render FPS; the bounded
	# simulation clock still drops time beyond 250 ms and all pause debt.
	var now:=Time.get_ticks_usec()
	var real_dt:=dt
	if combat_last_tick_usec>0:
		real_dt=float(now-combat_last_tick_usec)*0.000001
	combat_last_tick_usec=now
	advance_battle_clock(real_dt)
