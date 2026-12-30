extends Node
# Original percussive SFX only; no music, external recordings, or network.
const STREAM_PATHS={
	"blade":"res://assets/sfx/blade-impact.wav",
	"arrow":"res://assets/sfx/arrow-contact.wav",
	"spell":"res://assets/sfx/arcane-impact.wav",
	"shield":"res://assets/sfx/shield-shatter.wav",
	"boss":"res://assets/sfx/boss-arrival.wav",
	"boss_charge":"res://assets/sfx/boss-charge.wav",
	"place":"res://assets/sfx/guardian-place.wav",
	"upgrade":"res://assets/sfx/guardian-upgrade.wav",
	"boss_defeat":"res://assets/sfx/boss-defeat.wav"
}
const KINDS={
	"hero":"blade","sword_impact":"blade","ren_impact":"blade","sora_impact":"blade","mira_impact":"blade","glacier_strike":"blade",
	"arrow_impact":"arrow","frost_impact":"arrow","ember_impact":"arrow",
	"ice_impact":"spell","quill_cast":"spell","seal_cast":"spell","aiko_impact":"spell","hana_impact":"spell","hero_skill":"spell","skill":"spell","shield_break":"shield","mirror_split":"shield","mirror_split_prevented":"spell","jade_ritual_heal":"spell","jade_ritual_break":"shield","boss_arrival":"boss","boss_charge":"boss_charge","guardian_place":"place","guardian_upgrade":"upgrade","boss_defeat":"boss_defeat","draft_cinderfrost_impact":"spell","cinderfrost_dual":"shield","concordance_ward_break":"shield","spire_guard_recharge":"spell"
}
var enabled:bool=true
var volume:float=0.65
var players:Dictionary={}
var last_played:Dictionary={}
var played_total:int=0
var reported:Dictionary={}
func _exit_tree()->void:stop_all()
func set_enabled(value:bool)->void:
	enabled=value
	if not enabled:stop_all()
func stop_all()->void:
	for player in players.values():player.stop()
	last_played.clear()
func gain_db(family:String)->float:
	return (-7.25 if family in ["shield","boss","boss_charge","boss_defeat"] else -9.25)+linear_to_db(maxf(.001,volume))
func set_volume(value:float)->void:
	volume=clampf(value,0.0,1.0)
	for family in players:players[family].volume_db=gain_db(family)
	if volume<=0.0:stop_all()
func play_event(kind:String)->void:
	if not enabled or volume<=0.0 or not KINDS.has(kind):return
	var family:String=KINDS[kind]
	var now:=Time.get_ticks_msec()
	if now-int(last_played.get(family,-100000))<(650 if family in ["boss_charge","boss_defeat"] else (400 if family=="boss" else 95)):return
	if not players.has(family):
		var player:=AudioStreamPlayer.new()
		player.stream=load(STREAM_PATHS[family])
		player.volume_db=gain_db(family)
		player.max_polyphony=1 if family in ["boss","boss_charge","boss_defeat","place","upgrade"] else 2
		add_child(player)
		players[family]=player
	last_played[family]=now
	var voice:AudioStreamPlayer=players[family]
	voice.play()
	played_total+=1
	if OS.is_debug_build() and OS.has_feature("android") and not reported.has(family):
		reported[family]=true
		print("SS_NATIVE_SFX_PLAY ",family," ",voice.stream.get_length()," ",voice.playing)
