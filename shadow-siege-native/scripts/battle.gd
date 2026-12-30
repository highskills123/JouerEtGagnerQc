class_name SiegeBattle
extends RefCounted
signal changed
signal combat_sound(kind:String)
signal hero_spell_cast(hero_id:String)
signal wave_started(number: int)
signal wave_complete(number: int)
signal battle_finished(won: bool)

const SKILL_RADIUS:float=2.1
const PRIORITIES=["first","strong","near","weak","shielded","boss","support","etched"]
const SUPPORT_TYPES=["healer","warden","binder","courier","leech","glassmender","nullscribe","purifier","briar","undertow","siren","devourer"]
const SILENCE_SUPPORT_TYPES=["binder","glassmender","leech","nullscribe"]
const BOSS_TYPES=["boss","empress","tempest","sovereign","regent","matriarch","chronarch","archivist","monarch","rimedragon","glassharbinger","solar","lunar","briarqueen","leviathan","reefking","sphinx","prismoracle"]
var data: Dictionary
var map: Dictionary
var campaign_realm:int=0
var path: Array[Vector2] = []
var path_cells: Dictionary = {}
var alternate_path:Array[Vector2]=[]
var siege_realm_scale:float=1.0
var checkpoint_layout_marker:String=""
var alternating_pressure:bool=false
var wave_spawn_index:int=0
var blocked_cells:Dictionary={}
var terrain_ranges:Dictionary={}
var terrain_intervals:Dictionary={}
var terrain_shield:Dictionary={}
var path_speed_cells:Dictionary={}
var guardian_capacity:int=80
var road_speed_reported:Dictionary={}
var towers: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var attack_fx:Array[Dictionary]=[]
var damage_popups:Array[Dictionary]=[]
var defeat_fx:Array[Dictionary]=[]
# Visual-only, at most one current pulse per real wave entrance.
var gate_spawn_pulses:Dictionary={}
const BOSS_ARRIVAL_TIME:float=.78
# Presentation only: linked guards and damage reduction still activate immediately.
const MIRROR_MANIFEST_TIME:float=1.60
var boss_arrivals:Array[Dictionary]=[]
const GATE_SPAWN_PULSE_TIME:float=0.46
var hero_relocation_fx:Dictionary={}
const HERO_RELOCATION_FX_TIME:float=0.42
var skill_ready_pulse:float=0.0
const SKILL_READY_PULSE_TIME:float=0.65
var guardian_cues:Dictionary={}
const GUARDIAN_CUE_TIME:float=0.50
const GUARDIAN_CUE_CAP:int=8
func record_guardian_cue(id:int,kind:String)->void:
	if not guardian_cues.has(id) and guardian_cues.size()>=GUARDIAN_CUE_CAP:
		guardian_cues.erase(guardian_cues.keys()[0])
	guardian_cues[id]={"kind":kind,"time":GUARDIAN_CUE_TIME}
const DEFEAT_FX_CAP:int=40
const DEFEAT_FX_TIME:float=0.52
const BOSS_DEFEAT_FX_TIME:float=0.96
const DAMAGE_POPUP_TIME:float=0.64
const DAMAGE_POPUP_CAP:int=48
var arrows:Array[Dictionary]=[]
var archer_draws:Dictionary={}
const ARCHER_DRAW_TIME:float=0.48
const ARCHER_RELEASE_TIME:float=0.24
var hero_swing:Dictionary={}
var blade_strikes:Dictionary={}
var ice_shards:Array[Dictionary]=[]
const HERO_SWING_TIME:float=0.48
const HERO_IMPACT_TIME:float=0.14
var bell_echoes:Array[Dictionary]=[]
var queue: Array = []
var wave: int = 0
var gold: int = 0
var lives: int = 15
var max_lives: int = 15
var kills: int = 0
# Read-only per-battle coaching telemetry. Count only shrine HP actually
# removed by an escape, never predicted damage or damage beyond zero HP.
var shrine_loss_by_enemy:Dictionary={}
var shrine_loss_by_gate:Array[int]=[0,0]
func record_shrine_escape(kind:String,lane:int,actual_loss:int)->void:
	if actual_loss<=0:return
	shrine_loss_by_enemy[kind]=int(shrine_loss_by_enemy.get(kind,0))+actual_loss
	shrine_loss_by_gate[clampi(lane,0,1)]+=actual_loss
func shrine_escape_summary()->Dictionary:
	return {"enemy_loss":shrine_loss_by_enemy.duplicate(),"gate_loss":shrine_loss_by_gate.duplicate()}
var next_enemy_id:int=1
var next_tower_id:int=1
var survival:bool=false
var phase: String = "build"
var spawn_timer: float = 0.0
var elapsed: float = 0.0
var selected_type: String = "blade"
var guardian_access:Dictionary={}
var difficulty: Dictionary
var hero: Dictionary
var hero_cell: Vector2
var hero_cd: float = 0.0
var hero_attack_cd: float = 0.0
var skill_cd: float = 0.0
var hero_seal_time:float=0.0
var archive_seals_broken:int=0
var hero_id: String = "akira"
var boss_notice:String=""
var wards_interrupted:int=0
var sphinx_rituals_broken:int=0
var sphinx_wards_raised:int=0
var oracle_seals_broken:int=0
var oracle_seals_released:int=0
var tempest_grounded:int=0
var rift_exposed_ids:Dictionary={}
var mirror_defeated:int=0
var reflections_defeated:int=0
var reflections_escaped:int=0
var husk_splits_prevented:int=0
var mist_veils_broken:int=0
var stalkers_revealed:int=0
var constellations_broken:int=0
var chronolocks_broken:int=0
var opal_marked_hits:int=0
var opal_wards_removed:int=0
var leeches_defeated:int=0
var ink_veils_broken:int=0
var hourglass_stopped:int=0
var crystal_wards_broken:int=0
var monarchs_defeated:int=0
var rime_breaths_broken:int=0
var rime_dragons_defeated:int=0
var weaver_recovery_time:float=0.0
var jade_rituals_broken:int=0
var hero_skin_id:String="default"
var guardian_skin_id:String="default"
var hero_tint:Color=Color.WHITE
var guardian_tint:Color=Color.WHITE

func _init(catalog: Dictionary, realm: int = 0, diff: String = "normal", chosen: String = "akira", legacy_siege:bool=false) -> void:
	data = catalog
	campaign_realm=realm
	map = data.maps[realm]
	difficulty = data.difficulties[diff]
	gold = roundi(float(map.gold) * float(difficulty.gold))
	lives = int(difficulty.lives)
	max_lives = lives
	hero_id = chosen
	hero = data.heroes[chosen]
	for p in map.path:
		var coord := Vector2(float(p[0]), float(p[1]))
		path.append(coord)
		path_cells[Vector2i(coord)] = true
	hero_cell = path[mini(2, path.size()-1)]
	if diff=="siege":
		if not legacy_siege:configure_siege_layout(realm)
		checkpoint_layout_marker="single" if alternate_path.is_empty() else "dual"

func configure_siege_layout(realm:int)->void:
	# A new difficulty ID deliberately leaves old Story/Elite/Nightmare
	# preparation geometry immutable. These hand-designed branches are
	# deterministic and share the campaign shrine.
	if realm==0:
		for x in range(6):alternate_path.append(Vector2(x,0))
		for p in [Vector2(5,1),Vector2(6,1),Vector2(7,1),Vector2(8,1),Vector2(9,1)]:alternate_path.append(p)
		for x in range(5):blocked_cells[Vector2i(x,1)]=true
	elif realm==1:
		for p in [Vector2(9,7),Vector2(8,7),Vector2(8,6),Vector2(8,5),Vector2(8,4),Vector2(8,3),Vector2(9,3)]:alternate_path.append(p)
		for p in [Vector2i(8,2),Vector2i(9,4),Vector2i(9,5),Vector2i(9,6)]:blocked_cells[p]=true
	elif realm==2:
		for x in range(7):alternate_path.append(Vector2(x,0))
		for p in [Vector2(6,1),Vector2(6,2),Vector2(7,2),Vector2(8,2),Vector2(9,2)]:alternate_path.append(p)
		for p in [Vector2i(0,1),Vector2i(1,1),Vector2i(3,2),Vector2i(4,2)]:blocked_cells[p]=true
	elif realm==3:
		for p in [Vector2(9,0),Vector2(8,0),Vector2(7,0),Vector2(6,0),Vector2(6,1),Vector2(6,2),Vector2(7,2),Vector2(7,3),Vector2(7,4),Vector2(7,5),Vector2(8,5),Vector2(9,5)]:alternate_path.append(p)
		for p in [Vector2i(7,1),Vector2i(8,1),Vector2i(9,1),Vector2i(6,3)]:blocked_cells[p]=true
	elif realm==4:
		for x in range(8):alternate_path.append(Vector2(x,0))
		for p in [Vector2(7,1),Vector2(8,1),Vector2(9,1)]:alternate_path.append(p)
		for p in [Vector2i(1,1),Vector2i(2,1),Vector2i(3,1),Vector2i(4,1)]:blocked_cells[p]=true
	elif realm==5:
		for x in range(4,10):alternate_path.append(Vector2(x,0))
		for p in [Vector2(9,1),Vector2(9,2),Vector2(9,3),Vector2(9,4),Vector2(8,4),Vector2(8,5),Vector2(9,5)]:alternate_path.append(p)
		for p in [Vector2i(4,1),Vector2i(5,1),Vector2i(7,2),Vector2i(9,6)]:blocked_cells[p]=true
	elif realm==6:
		for x in range(7):alternate_path.append(Vector2(x,7))
		for p in [Vector2(6,6),Vector2(6,5),Vector2(7,5),Vector2(8,5),Vector2(8,4),Vector2(8,3),Vector2(8,2),Vector2(9,2)]:alternate_path.append(p)
		for x in range(1,5):blocked_cells[Vector2i(x,6)]=true
	elif realm==7:
		siege_realm_scale=1.05
		for x in range(6):alternate_path.append(Vector2(x,0))
		for p in [Vector2(5,1),Vector2(5,2),Vector2(5,3),Vector2(6,3),Vector2(7,3),Vector2(8,3),Vector2(8,2),Vector2(8,1),Vector2(9,1)]:alternate_path.append(p)
		for p in [Vector2i(0,1),Vector2i(1,1),Vector2i(2,1),Vector2i(6,2)]:blocked_cells[p]=true
	elif realm==8:
		for x in range(6):alternate_path.append(Vector2(x,7))
		for p in [Vector2(5,6),Vector2(5,5),Vector2(5,4),Vector2(6,4),Vector2(7,4),Vector2(8,4),Vector2(9,4),Vector2(9,5)]:alternate_path.append(p)
		for p in [Vector2i(2,5),Vector2i(3,5),Vector2i(6,7),Vector2i(8,6),Vector2i(6,3)]:blocked_cells[p]=true
	elif realm==9:
		for x in range(6):alternate_path.append(Vector2(x,7))
		for p in [Vector2(5,6),Vector2(5,5),Vector2(5,4),Vector2(6,4),Vector2(7,4),Vector2(7,3),Vector2(7,2),Vector2(8,2),Vector2(9,2),Vector2(9,3)]:alternate_path.append(p)
		for p in [Vector2i(1,6),Vector2i(2,6),Vector2i(3,6),Vector2i(4,6),Vector2i(7,7)]:blocked_cells[p]=true
		terrain_ranges={Vector2i(4,3):1.15,Vector2i(7,1):1.15,Vector2i(7,5):0.8,Vector2i(9,4):0.8}
	elif realm==10:
		for x in range(5):alternate_path.append(Vector2(x,7))
		for p in [Vector2(4,6),Vector2(4,5),Vector2(4,4),Vector2(5,4),Vector2(6,4),Vector2(7,4),Vector2(7,3),Vector2(8,3),Vector2(9,3),Vector2(9,4)]:alternate_path.append(p)
		for p in [Vector2i(0,6),Vector2i(1,6),Vector2i(3,5),Vector2i(6,7),Vector2i(9,5)]:blocked_cells[p]=true
	elif realm==11:
		siege_realm_scale=1.05
		alternating_pressure=true
		for x in range(5):alternate_path.append(Vector2(x,7))
		for p in [Vector2(4,6),Vector2(4,5),Vector2(5,5),Vector2(6,5),Vector2(6,4),Vector2(6,3),Vector2(7,3),Vector2(8,3),Vector2(8,2),Vector2(9,2)]:alternate_path.append(p)
		for p in [Vector2i(0,6),Vector2i(2,6),Vector2i(3,5),Vector2i(5,7),Vector2i(9,4)]:blocked_cells[p]=true
	elif realm==12:
		siege_realm_scale=1.40
		for x in range(6):alternate_path.append(Vector2(x,7))
		for p in [Vector2(5,6),Vector2(5,5),Vector2(6,5),Vector2(7,5),Vector2(7,4),Vector2(7,3),Vector2(8,3),Vector2(9,3),Vector2(9,4),Vector2(9,5)]:alternate_path.append(p)
		for p in [Vector2i(0,6),Vector2i(1,6),Vector2i(3,5),Vector2i(4,5),Vector2i(6,7)]:blocked_cells[p]=true
	elif realm==13:
		siege_realm_scale=1.2
		for x in range(8):alternate_path.append(Vector2(x,0))
		for p in [Vector2(7,1),Vector2(7,2),Vector2(7,3),Vector2(8,3),Vector2(9,3),Vector2(9,2)]:alternate_path.append(p)
		for p in [Vector2i(0,1),Vector2i(1,1),Vector2i(6,1),Vector2i(8,0),Vector2i(9,4)]:blocked_cells[p]=true
	elif realm==14:
		siege_realm_scale=1.05
		alternating_pressure=true
		for x in range(6):alternate_path.append(Vector2(x,7))
		for p in [Vector2(5,6),Vector2(5,5),Vector2(5,4),Vector2(6,4),Vector2(7,4),Vector2(7,3),Vector2(8,3),Vector2(9,3)]:alternate_path.append(p)
		for p in [Vector2i(0,6),Vector2i(1,6),Vector2i(3,6),Vector2i(4,6),Vector2i(9,5)]:blocked_cells[p]=true
	elif realm==15:
		siege_realm_scale=1.15
		for x in range(6):alternate_path.append(Vector2(x,0))
		for p in [Vector2(5,1),Vector2(5,2),Vector2(5,3),Vector2(6,3),Vector2(7,3),Vector2(7,4),Vector2(8,4),Vector2(9,4)]:alternate_path.append(p)
		for p in [Vector2i(0,1),Vector2i(1,1),Vector2i(3,1),Vector2i(4,1),Vector2i(9,2)]:blocked_cells[p]=true
		terrain_intervals={Vector2i(7,2):0.90,Vector2i(5,4):0.90,Vector2i(7,5):1.25,Vector2i(9,3):1.25}
	elif realm==16:
		siege_realm_scale=1.0
		for x in range(7):alternate_path.append(Vector2(x,0))
		for p in [Vector2(6,1),Vector2(6,2),Vector2(6,3),Vector2(7,3),Vector2(8,3),Vector2(9,3),Vector2(9,2)]:alternate_path.append(p)
		for p in [Vector2i(0,1),Vector2i(1,1),Vector2i(2,1),Vector2i(3,1),Vector2i(8,0),Vector2i(9,5)]:blocked_cells[p]=true
		path_speed_cells={Vector2i(2,0):1.25,Vector2i(3,0):1.25,Vector2i(6,3):0.85,Vector2i(7,3):0.85}
	elif realm==17:
		siege_realm_scale=1.10
		alternating_pressure=true
		for x in range(5):alternate_path.append(Vector2(x,7))
		for p in [Vector2(4,6),Vector2(4,5),Vector2(5,5),Vector2(6,5),Vector2(6,4),Vector2(7,4),Vector2(8,4),Vector2(9,4),Vector2(9,5)]:alternate_path.append(p)
		for p in [Vector2i(0,6),Vector2i(1,6),Vector2i(3,5),Vector2i(5,7),Vector2i(8,6),Vector2i(9,3)]:blocked_cells[p]=true
		terrain_shield={Vector2i(6,3):1.20,Vector2i(9,6):1.20,Vector2i(3,4):0.80,Vector2i(7,6):0.80}
	elif realm==18:
		siege_realm_scale=1.18
		for x in range(7):alternate_path.append(Vector2(x,0))
		for p in [Vector2(6,1),Vector2(6,2),Vector2(7,2),Vector2(8,2),Vector2(8,3),Vector2(9,3)]:alternate_path.append(p)
		for p in [Vector2i(0,1),Vector2i(1,1),Vector2i(3,2),Vector2i(4,2),Vector2i(8,0),Vector2i(9,5)]:blocked_cells[p]=true
	elif realm==19:
		alternating_pressure=true
		for x in range(9,4,-1):alternate_path.append(Vector2(x,0))
		for p in [Vector2(5,1),Vector2(5,2),Vector2(5,3),Vector2(6,3),Vector2(7,3),Vector2(7,4),Vector2(8,4),Vector2(9,4),Vector2(9,3)]:alternate_path.append(p)
		for p in [Vector2i(9,1),Vector2i(8,1),Vector2i(7,1),Vector2i(4,0),Vector2i(3,1),Vector2i(9,5)]:blocked_cells[p]=true
	elif realm==20:
		siege_realm_scale=1.20
		for x in range(6):alternate_path.append(Vector2(x,7))
		for p in [Vector2(5,6),Vector2(5,5),Vector2(6,5),Vector2(6,4),Vector2(6,3),Vector2(7,3),Vector2(8,3),Vector2(9,3),Vector2(9,2)]:alternate_path.append(p)
		for p in [Vector2i(0,6),Vector2i(1,6),Vector2i(2,6),Vector2i(4,5),Vector2i(8,6),Vector2i(9,4)]:blocked_cells[p]=true
	elif realm==21:
		siege_realm_scale=1.15
		guardian_capacity=18
		alternating_pressure=true
		for x in range(9,4,-1):alternate_path.append(Vector2(x,0))
		for p in [Vector2(5,1),Vector2(5,2),Vector2(5,3),Vector2(6,3),Vector2(7,3),Vector2(7,4),Vector2(7,5),Vector2(8,5),Vector2(9,5)]:alternate_path.append(p)
		for p in [Vector2i(9,1),Vector2i(8,1),Vector2i(7,1),Vector2i(4,0),Vector2i(3,0),Vector2i(9,4)]:blocked_cells[p]=true
	elif realm==22:
		siege_realm_scale=1.18
		alternating_pressure=true
		for x in range(6):alternate_path.append(Vector2(x,7))
		for p in [Vector2(5,6),Vector2(5,5),Vector2(5,4),Vector2(5,3),Vector2(6,3),Vector2(7,3),Vector2(7,4),Vector2(7,5),Vector2(8,5),Vector2(9,5)]:alternate_path.append(p)
		for p in [Vector2i(0,6),Vector2i(1,6),Vector2i(2,6),Vector2i(4,5),Vector2i(8,6),Vector2i(9,6)]:blocked_cells[p]=true
		path_speed_cells={Vector2i(2,7):1.20,Vector2i(3,7):1.20,Vector2i(7,4):0.90,Vector2i(7,5):0.90}
	elif realm==23:
		# The Opal Siege second entrance bypasses the first hairpins, making
		# the entrance focus pads and shared cathedral approach valuable.
		siege_realm_scale=1.05
		guardian_capacity=22
		alternating_pressure=true
		for x in range(7):alternate_path.append(Vector2(x,0))
		for p in [Vector2(6,1),Vector2(6,2),Vector2(6,3),Vector2(7,3),Vector2(8,3),Vector2(8,4),Vector2(9,4)]:alternate_path.append(p)
		for p in [Vector2i(0,1),Vector2i(2,1),Vector2i(9,3),Vector2i(9,5),Vector2i(0,5),Vector2i(4,7)]:blocked_cells[p]=true
		terrain_ranges={Vector2i(4,2):1.15,Vector2i(6,4):1.15,Vector2i(2,3):0.85,Vector2i(6,6):0.85}
	elif realm==24:
		# Final citadel: the north gate uses a shorter winding approach.
		# Three kinds of distinct tactical pads support the final gauntlet.
		siege_realm_scale=1.10
		guardian_capacity=24
		alternating_pressure=true
		for x in range(9,5,-1):alternate_path.append(Vector2(x,0))
		for p in [Vector2(6,1),Vector2(6,2),Vector2(6,3),Vector2(6,4),Vector2(6,5),Vector2(7,5),Vector2(8,5),Vector2(8,4),Vector2(9,4),Vector2(9,3)]:alternate_path.append(p)
		for p in [Vector2i(9,1),Vector2i(5,0),Vector2i(0,5),Vector2i(2,7),Vector2i(8,7),Vector2i(4,4)]:blocked_cells[p]=true
		terrain_ranges={Vector2i(4,2):1.15,Vector2i(8,1):1.12,Vector2i(2,4):0.85,Vector2i(6,7):0.85}
		terrain_intervals={Vector2i(8,3):0.90,Vector2i(4,3):0.90,Vector2i(2,5):1.20,Vector2i(6,6):1.20}
		terrain_shield={Vector2i(8,2):1.20,Vector2i(4,5):1.20,Vector2i(0,4):0.80,Vector2i(4,7):0.80}
		path_speed_cells={Vector2i(8,0):1.15,Vector2i(7,0):1.15,Vector2i(6,4):0.85,Vector2i(6,5):0.85}
	for p in alternate_path:path_cells[Vector2i(p)]=true
func configure_crossroads_trial()->void:
	map=map.duplicate(true)
	map.name="Sakura Crossroads"
	map.waves=3
	map.scale=1.60
	map.waveQueues=[
		["scout","swift","armor","shield","swift","scout","armor","healer"],
		["armor","hound","scout","shield","healer","swift","warden","armor","scout","hound"],
		["warden","armor","healer","swift","shield","hound","armor","scarab","titan","swift","warden","titan"]
	]
	gold=720
	max_lives=10;lives=max_lives
	for x in range(6):alternate_path.append(Vector2(x,0))
	for p in [Vector2(5,1),Vector2(6,1),Vector2(7,1),Vector2(8,1),Vector2(9,1)]:alternate_path.append(p)
	for p in alternate_path:path_cells[Vector2i(p)]=true
	for x in range(5):blocked_cells[Vector2i(x,1)]=true
func configure_moonbridge_trial()->void:
	# The Moon District bridge is an independent competitive ruleset, never a
	# mutation of a campaign layout, save, or the established Crossroads.
	map=map.duplicate(true)
	map.name="Moonbridge"
	map.waves=3
	map.scale=1.60
	map.waveQueues=[
		["scout","swift","armor","shield","swift","scout","armor","healer"],
		["armor","hound","scout","shield","healer","swift","warden","armor","scout","hound"],
		["warden","armor","healer","swift","shield","hound","armor","scarab","titan","swift","warden","titan"]
	]
	gold=720
	max_lives=10;lives=max_lives
	# The long market route uses the original Moon District road. The north
	# bridge has a quicker approach and merges at the final bend.
	for p in [Vector2(9,0),Vector2(8,0),Vector2(7,0),Vector2(6,0),Vector2(6,1),Vector2(6,2),Vector2(5,2),Vector2(5,3),Vector2(5,4),Vector2(5,5),Vector2(6,5),Vector2(7,5),Vector2(7,4),Vector2(7,3),Vector2(8,3),Vector2(9,3)]:
		alternate_path.append(p);path_cells[Vector2i(p)]=true
	for p in [Vector2i(0,0),Vector2i(8,1),Vector2i(9,2),Vector2i(0,5),Vector2i(8,6)]:
		blocked_cells[p]=true
func configure_thunderforge_trial()->void:
	# Independent experimental competitive arena. Neither legacy map,
	# campaign data nor any previously distributed network ruleset changes.
	map=map.duplicate(true)
	map.name="Thunderforge"
	map.waves=3
	map.scale=1.50
	map.waveQueues=[
		["scout","swift","armor","shield","swift","scout","armor","healer"],
		["armor","hound","scout","shield","healer","swift","warden","armor","scout","hound"],
		["warden","armor","healer","swift","shield","hound","armor","scarab","titan","swift","warden","tempest"]
	]
	gold=820
	max_lives=10;lives=max_lives
	for x in range(7):alternate_path.append(Vector2(x,0))
	for p in [Vector2(6,1),Vector2(6,2),Vector2(6,3),Vector2(6,4),Vector2(7,4),Vector2(7,5),Vector2(8,5),Vector2(8,4),Vector2(8,3),Vector2(8,2),Vector2(9,2)]:alternate_path.append(p)
	for p in alternate_path:path_cells[Vector2i(p)]=true
	for p in [Vector2i(1,2),Vector2i(3,3),Vector2i(4,3),Vector2i(7,1),Vector2i(9,4)]:blocked_cells[p]=true
func configure_clockwork_competitive()->void:
	# Isolated fourth competitive rules experiment; old maps and campaign
	# checkpoints remain untouched until an explicit new capability exists.
	map=map.duplicate(true)
	map.name="Clockwork Gauntlet"
	map.waves=3
	map.scale=1.45
	map.waveQueues=[
		["scout","swift","armor","shield","swift","scout","armor","healer"],
		["armor","hourglass","scout","shield","healer","swift","warden","armor","scout","cog"],
		["warden","armor","healer","hourglass","shield","cog","armor","scarab","titan","swift","warden","chronarch"]
	]
	gold=900
	max_lives=10;lives=max_lives
	for p in [Vector2(0,0),Vector2(1,0),Vector2(2,0),Vector2(3,0),Vector2(4,0),Vector2(5,0),Vector2(6,0),Vector2(6,1),Vector2(6,2),Vector2(6,3),Vector2(7,3),Vector2(7,4),Vector2(7,5),Vector2(7,6),Vector2(8,6),Vector2(9,6),Vector2(9,5),Vector2(9,4),Vector2(9,3),Vector2(9,2)]:alternate_path.append(p)
	for p in alternate_path:path_cells[Vector2i(p)]=true
	for p in [Vector2i(7,0),Vector2i(7,1),Vector2i(4,3),Vector2i(6,5),Vector2i(1,7)]:blocked_cells[p]=true
func enemy_route(e:Dictionary)->Array[Vector2]:
	return alternate_path if not alternate_path.is_empty() and int(e.get("lane",0))==1 else path
func active_lane_counts()->Array[int]:
	var counts:Array[int]=[0,0]
	for e in enemies:
		if e.hp>0:counts[int(e.get("lane",0))]+=1
	return counts
func threat_progress(e:Dictionary)->float:
	return float(e.progress)+float(path.size()-enemy_route(e).size())
func configure_eclipse_trial()->void:
	map=map.duplicate(true)
	map.name="Eclipse Trial"
	map.waves=1
	map.scale=1.4
	map.waveQueues=[["scout","scout","armor","boss","scout","shield"]]
	gold=1400
	place(Vector2i(2,2),"spirit")
	place(Vector2i(4,3),"frost")
func configure_tempest_trial()->void:
	map=map.duplicate(true)
	map.name="Storm Trial"
	map.waves=1
	map.scale=1.5
	map.waveQueues=[["scout","hound","armor","tempest","swift","shield"]]
	gold=1650
	place(Vector2i(1,3),"frost")
	place(Vector2i(3,4),"tide")
func configure_jade_trial()->void:
	map=map.duplicate(true)
	map.name="Jade Trial"
	map.waves=1
	map.scale=1.6
	map.waveQueues=[["scarab","armor","shield","sovereign","scarab","scout"]]
	gold=1900
	place(Vector2i(2,2),"prism")
	place(Vector2i(2,3),"sun")
func configure_mirror_trial()->void:
	map=map.duplicate(true)
	map.name="Mirror Trial"
	map.waves=1
	map.scale=1.7
	map.waveQueues=[["warden","husk","armor","empress","swift","shield"]]
	gold=1800
	place(Vector2i(2,3),"prism")
	place(Vector2i(4,3),"frost")
func configure_mist_trial()->void:
	map=map.duplicate(true)
	map.name="Mist Trial"
	map.waves=1
	map.scale=1.75
	map.waveQueues=[["courier","armor","shield","regent","courier","swift"]]
	gold=2100
	place(Vector2i(2,3),"frost")
	place(Vector2i(3,3),"tide")
func configure_moonwatch_trial()->void:
	map=map.duplicate(true)
	map.name="Moonwatch"
	map.waves=1
	map.scale=1.6
	map.waveQueues=[["stalker","shield","stalker","stalker","armor","stalker","swift"]]
	gold=1650
	place(Vector2i(2,2),"beacon")
	place(Vector2i(2,3),"spirit")
func configure_astral_trial()->void:
	map=map.duplicate(true)
	map.name="Astral Trial"
	map.waves=1
	map.scale=1.8
	map.waveQueues=[["moth","armor","shield","matriarch","moth","swift"]]
	gold=2100
	place(Vector2i(3,2),"tide")
	place(Vector2i(0,2),"spirit")
func configure_clockwork_trial()->void:
	map=map.duplicate(true)
	map.name="Clockwork Trial"
	map.waves=1
	map.scale=1.9
	map.waveQueues=[["armor","shield","chronarch","scout","titan","swift"]]
	gold=2300
	place(Vector2i(1,4),"harp")
	place(Vector2i(1,6),"frost")
	place(Vector2i(3,3),"rift")
func configure_oracle_trial()->void:
	map=map.duplicate(true)
	map.name="Threefold Seals"
	map.waves=1
	map.scale=1.70
	map.waveQueues=[["prismoracle","armor","shield","swift","wraith"]]
	gold=2450
	place(Vector2i(2,5),"spirit")
	place(Vector2i(0,5),"frost")
	place(Vector2i(2,6),"blade")
	place(Vector2i(2,4),"prism")
func configure_sphinx_trial()->void:
	map=map.duplicate(true)
	map.name="Opal Riddle"
	map.waves=1
	map.scale=1.65
	map.waveQueues=[["sphinx","armor","opal","shield","swift"]]
	gold=2200
	place(Vector2i(2,2),"etcher")
	place(Vector2i(2,3),"opalspear")
	place(Vector2i(4,2),"prism")
func configure_opal_trial()->void:
	map=map.duplicate(true)
	map.name="Opal Vanguard"
	map.waves=1
	map.scale=1.9
	map.waveQueues=[["opal","opal","shield","opal","opal","armor","opal","opal","swift"]]
	gold=2200
	place(Vector2i(1,1),"etcher")
	place(Vector2i(2,2),"opalspear")
func configure_rune_trial()->void:
	map=map.duplicate(true)
	map.name="Rune Watch"
	map.waves=1
	map.scale=1.8
	map.waveQueues=[["leech","scout","leech","armor","leech","swift","leech","shield","leech","titan","leech"]]
	gold=2000
	place(Vector2i(2,0),"weaver")
	place(Vector2i(1,2),"spirit")
func configure_archive_trial()->void:
	map=map.duplicate(true)
	map.name="Archive Trial"
	map.waves=1
	map.scale=1.9
	map.waveQueues=[["ink","armor","archivist","nullscribe","shield","ink","swift"]]
	gold=2300
	place(Vector2i(2,0),"quill")
	place(Vector2i(1,2),"spirit")
func configure_forbidden_archive_trial()->void:
	# Independent late-game trial, not a mutation to the campaign or Archive Trial.
	map=map.duplicate(true)
	map.name="Forbidden Archive"
	map.waves=2
	map.scale=1.9
	map.waveQueues=[["ink","shield","archivist","nullscribe","swift","armor"],["cog","chronarch","hourglass","anchor","swift","healer"]]
	configure_siege_layout(14)
	gold=1900
	max_lives=12;lives=max_lives
	place(Vector2i(2,0),"quill")
	place(Vector2i(1,2),"spirit")
func configure_emberglass_trial()->void:
	map=map.duplicate(true)
	map.name="Emberglass Court"
	map.waves=1
	map.scale=1.8
	map.waveQueues=[["rime","shield","rimedragon","rime","armor","rime"]]
	gold=2650
	place(Vector2i(2,4),"flame")
	place(Vector2i(2,5),"cinderblade")
	place(Vector2i(3,5),"frost")
func configure_frostspire_trial()->void:
	map=map.duplicate(true)
	map.name="Frostspire Court"
	map.waves=1
	map.scale=1.8
	map.waveQueues=[["lattice","shield","monarch","lattice","armor"]]
	gold=2350
	place(Vector2i(1,5),"prism")
	place(Vector2i(3,5),"rift")
	place(Vector2i(1,4),"glacier")
func configure_hourglass_trial()->void:
	map=map.duplicate(true)
	map.name="Hourglass Run"
	map.waves=1
	map.scale=2.8
	map.waveQueues=[["hourglass","hourglass","shield","hourglass","hourglass","armor","hourglass","hourglass"]]
	gold=1700
	place(Vector2i(1,4),"frost")
	place(Vector2i(1,6),"netter")
func configure_rift_trial()->void:
	map=map.duplicate(true)
	map.name="Rift Watch"
	map.waves=2
	map.scale=1.8
	map.waveQueues=[["riftduelist","scout","riftduelist","swift"],["riftduelist","shield","riftduelist","armor","riftduelist"]]
	gold=1500
	place(Vector2i(0,3),"frost")
	place(Vector2i(2,3),"spirit")
func configure_ink_trial()->void:
	map=map.duplicate(true)
	map.name="Inkbreaker"
	map.waves=1
	map.scale=2.0
	map.waveQueues=[["ink","armor","ink","ink","shield","ink"]]
	gold=1450
	place(Vector2i(3,1),"frost")
	place(Vector2i(3,4),"quill")
func configure_solar_preview()->void:
	map=map.duplicate(true)
	map.name="Solar Costume Preview"
	map.waves=1
	map.scale=1.0
	map.waveQueues=[["scout","swift","armor","scout","scout"]]
	gold=300
	place(Vector2i(1,1),"blade")
func tower_at(cell: Vector2i) -> Dictionary:
	for tower in towers:
		if tower.cell == cell:
			return tower
	return {}

func guardian_available(kind:String)->bool:
	return data.towers.has(kind) and (guardian_access.is_empty() or guardian_access.has(kind))
# An optional opening suggestion uses real range and route geometry.
# It never places a unit, changes gold, or prevents alternate placements.
func opening_recommended_pad()->Vector2i:
	if phase!="build" or wave!=0 or not towers.is_empty() or not guardian_available(selected_type):return Vector2i(-1,-1)
	var spec:Dictionary=data.towers[selected_type]
	if gold<int(spec.cost):return Vector2i(-1,-1)
	var best:=Vector2i(-1,-1)
	var best_score:float=-INF
	for x in range(10):
		for y in range(8):
			var cell:=Vector2i(x,y)
			if path_cells.has(cell) or blocked_cells.has(cell):continue
			var reach:=float(spec.range)*terrain_range_multiplier(cell)
			var score:float=0
			# Maximize total covered route cells; favor contact before the shrine.
			for i in range(path.size()):
				if Vector2(cell).distance_to(path[i])<=reach:
					score+=1.0+float(path.size()-i)*0.001
			for i in range(alternate_path.size()):
				if Vector2(cell).distance_to(alternate_path[i])<=reach:
					score+=1.0+float(alternate_path.size()-i)*0.001
			if score>best_score:
				best_score=score;best=cell
	return best if best_score>0.0 else Vector2i(-1,-1)
func board_extent()->Vector2i:return Vector2i(10,8)
func place(cell: Vector2i, kind: String) -> bool:
	if towers.size()>=guardian_capacity or phase not in ["build", "wave"] or not guardian_available(kind) or not Rect2i(Vector2i.ZERO,board_extent()).has_point(cell) or path_cells.has(cell) or blocked_cells.has(cell) or not tower_at(cell).is_empty():
		return false
	var item: Dictionary = data.towers[kind]
	if gold < int(item.cost):
		return false
	gold -= int(item.cost)
	towers.append({"id":next_tower_id,"type":kind,"cell":cell,"level":1,"cooldown":0.0,"time_lock":0.0,"spent":int(item.cost),"weave":0.0,"moon_target":-1,"moon_hits":0,"priority":"boss" if kind=="oath" else ("support" if kind=="hunter" else ("etched" if kind=="opalspear" else "first"))})
	record_guardian_cue(next_tower_id,"deploy")
	combat_sound.emit("guardian_place")
	next_tower_id+=1
	changed.emit()
	return true

func sun_source(t:Dictionary)->Dictionary:
	if t.type=="sun":return {}
	for other in towers:
		if other.type=="sun" and other.time_lock<=0 and Vector2(t.cell).distance_to(Vector2(other.cell))<=1.6:return other
	return {}
func warder_source(t:Dictionary)->Dictionary:
	for other in towers:
		if not is_same(other,t) and other.type=="warder" and other.time_lock<=0 and Vector2(t.cell).distance_to(Vector2(other.cell))<=1.8:return other
	return {}
func binder_source(t:Dictionary)->Dictionary:
	if not warder_source(t).is_empty():return {}
	for e in enemies:
		if e.type=="binder" and e.hp>0 and e.freeze<=0 and e.burn<=0 and e.silence<=0 and Vector2(t.cell).distance_to(point(e))<=1.45:return e
	return {}
func hero_weaver_source()->Dictionary:
	for t in towers:
		if t.type=="weaver" and t.time_lock<=0 and Vector2(t.cell).distance_to(hero_cell)<=float(data.towers.weaver.heroAuraRadius):return t
	return {}
func hero_leech_source()->Dictionary:
	for e in enemies:
		if e.type=="leech" and e.hp>0 and e.freeze<=0 and e.silence<=0 and point(e).distance_to(hero_cell)<=1.6:return e
	return {}
func hero_skill_recovery()->float:
	if hero_seal_time>0:return 0.0
	var boost:=1.0 if hero_weaver_source().is_empty() else float(data.towers.weaver.heroAuraRecovery)
	return boost*(1.0 if hero_leech_source().is_empty() else 0.60)
func guardian_interval(t:Dictionary)->float:
	var base:=float(data.towers[t.type].interval)*pow(0.90,float(t.level-1))
	if not sun_source(t).is_empty():base*=0.85
	if not binder_source(t).is_empty():base*=1.25
	return base*terrain_interval_multiplier(Vector2i(t.cell))
func terrain_interval_multiplier(cell:Vector2i)->float:
	return float(terrain_intervals.get(cell,1.0))
func terrain_range_multiplier(cell:Vector2i)->float:
	return float(terrain_ranges.get(cell,1.0))
func guardian_range(t:Dictionary)->float:
	return (float(data.towers[t.type].range)+0.2*float(t.level-1))*(1.2 if t.weave>0 else 1.0)*terrain_range_multiplier(Vector2i(t.cell))
func upgrade_price_for_tower(t:Dictionary)->int:
	if t.is_empty() or int(t.level)>=5:return -1
	return roundi(float(data.towers[t.type].cost)*(0.8+0.35*float(t.level)))
func upgrade_price(cell:Vector2i)->int:
	return upgrade_price_for_tower(tower_at(cell))
func upgrade(cell: Vector2i) -> bool:
	var t := tower_at(cell)
	if t.is_empty() or int(t.level) >= 5 or phase not in ["build","wave"]:
		return false
	var cost:=upgrade_price_for_tower(t)
	if gold < cost:
		return false
	gold -= cost
	t.level += 1
	t.spent += cost
	record_guardian_cue(int(t.id),"upgrade")
	combat_sound.emit("guardian_upgrade")
	changed.emit()
	return true

func sell_value_for_tower(t:Dictionary)->int:
	return 0 if t.is_empty() else floori(float(t.spent)*0.6)
func sell_value(cell:Vector2i)->int:
	return sell_value_for_tower(tower_at(cell))
func sell(cell:Vector2i)->bool:
	var t:=tower_at(cell)
	if t.is_empty() or phase not in ["build","wave"]:return false
	gold+=sell_value_for_tower(t)
	guardian_cues.erase(t.id)
	towers.erase(t)
	changed.emit()
	return true
func configure_survival()->void:
	survival=true
	map=map.duplicate(true)
	map.name="Sakura Survival"
	map.waves=200
	map.scale=1.0
	gold=420
func wave_queue(number:int)->Array:
	if not survival:
		var campaign_queue:Array=map.waveQueues[number-1].duplicate()
		# The final Nightmare realms receive optional late Rift pressure.
		# Replace at most two existing shield escorts, never a boss, never
		# add extra spawn count, and leave Story/Elite/Siege queues intact.
		if difficulty.name=="Nightmare" and campaign_realm>=20 and number>=int(map.waves)-1:
			var replaced:=0
			for i in range(campaign_queue.size()):
				if campaign_queue[i]!="shield":continue
				campaign_queue[i]="riftduelist";replaced+=1
				if replaced>=2:break
		# The final Crystal Abyss Nightmare waves now use the actual
		# mirror faction and its queen; preserve all old earlier waves,
		# the count, route geometry, difficulty IDs, and standalone Trial.
		if difficulty.name=="Nightmare" and campaign_realm==9 and map.name=="Crystal Abyss" and number>=int(map.waves)-2:
			var husks:=0
			var wardens:=0
			for i in range(campaign_queue.size()):
				if campaign_queue[i]=="scout" and husks<2:
					campaign_queue[i]="husk";husks+=1
				elif campaign_queue[i]=="healer" and wardens<1:
					campaign_queue[i]="warden";wardens+=1
				elif number==int(map.waves) and campaign_queue[i]=="boss":campaign_queue[i]="empress"
		# Optional late Jade Nightmare becomes a genuine faction finale.
		# Retain the wave count, existing early waves, paths and all other
		# difficulties and training. Scarabs replace existing shield
		# escorts rather than adding new planned spawns.
		if difficulty.name=="Nightmare" and campaign_realm==8 and map.name=="Jade Labyrinth" and number>=int(map.waves)-2:
			var scarabs:=0
			for i in range(campaign_queue.size()):
				if campaign_queue[i]=="shield" and scarabs<2:
					campaign_queue[i]="scarab";scarabs+=1
				elif number==int(map.waves) and campaign_queue[i]=="boss":campaign_queue[i]="sovereign"
		return campaign_queue
	var result:Array=[]
	for i in range(mini(70,8+number*2)):
		var kind:="scout"
		if number>=12 and i%9==0:kind="titan"
		elif number>=8 and i%7==0:kind="phantom"
		elif number>=5 and i%6==0:kind="healer"
		elif number>=4 and i%5==0:kind="armor"
		elif i%3==0:kind="swift"
		result.append(kind)
	if number>=9 and number%3==0:result[4]="warden"
	if number>=13 and number%3==1:result[7]="hound"
	if number>=15 and number%4==3:result[11]="scarab"
	if number>=19 and number%4==1:result[12]="binder"
	if number>=58 and number%4==2:result[28]="glassmender"
	if number>=50 and number%5==0:result[30]="rime"
	if number>=22 and number%4==2:result[16]="courier"
	if number>=31 and number%5==1:result[18]="moth"
	if number>=35 and number%5==2:result[21]="stalker"
	if number>=32 and number%4==0:result[22]="cog"
	if number>=34 and number%4==2:result[24]="hourglass"
	if number>=36 and number%4==0:result[23]="ink"
	if number>=41 and number%5==1:result[25]="leech"
	if number>=45 and number%4==1:result[27]="lattice"
	if number>=47 and number%5==2:result[29]="nullscribe"
	if number>=53 and number%5==3:result[33]="opal"
	if number>=62 and number%4==2:result[35]="riftduelist"
	if number%5==0:
		# Only bosses with implemented native tactics enter this rotation.
		var rotation:=["empress","sovereign","regent","boss","tempest","matriarch","chronarch","archivist"]
		result.append(rotation[int((number-20)/5)%rotation.size()] if number>=20 else "boss")
	elif number>=59 and number%10==9:result.append("monarch")
	elif number>=64 and number%10==4:result.append("rimedragon")
	elif number>=18 and number%10==8:result.append("tempest")
	return result
static func enemy_tip(id:String,spec:Dictionary)->String:
	var tip:="Focus fire"
	if id=="riftduelist":tip="Overlap two damaging guardians to remove 35% resistance; hero damage bypasses"
	elif id=="tempest":tip="Boss • slow or freeze his dash"
	elif id=="regent":tip="Boss • slow or freeze to stop escort shields"
	elif id=="matriarch":tip="Boss • move hero within 2.4 tiles to stop moth summons"
	elif id=="chronarch":tip="Boss • hit with three distinct guardians during countdown"
	elif id=="monarch":tip="Boss • break crystal shield before two Lattice Sentinels spawn"
	elif id=="rimedragon":tip="Boss • ignite during Rime Breath to prevent escort frost armor"
	elif id=="archivist":tip="Boss • land two normal hero attacks to break seal"
	elif id=="empress":tip="Boss • defeat both reflections to break ward"
	elif id=="sovereign":tip="Boss • deal 8% max HP during ritual"
	elif id=="sphinx":tip="Boss • interrupt Opal Riddle with Moon Etcher or hero skill"
	elif id=="prismoracle":tip="Final boss • break three seals with different guardians or hero skill"
	elif id in BOSS_TYPES:tip="Boss • reserve your hero skill"
	elif id=="healer":tip="Heals nearby foes • target Support"
	elif id=="scarab":tip="Recharges shields • burn or Obsidian"
	elif id=="binder":tip="Slows guardians • burn, freeze, Seal Monk or Warder"
	elif id=="warden":tip="Protects nearby allies • Prism or freeze"
	elif id=="rime":tip="Rime shell • 35% resistance while chilled; burn to melt"
	elif id=="lattice":tip="Formation guard • 25% resistance near other foes; freeze or isolate"
	elif id=="hourglass":tip="Warned 65% dash • slow, freeze or Netter to stop it"
	elif id=="cog":tip="Adaptive armor • alternate guardians to avoid 35% repeat resistance"
	elif id=="ink":tip="Ink veil • 40% guardian resistance until two normal hero hits"
	elif id=="leech":tip="Drains hero skill recovery • move hero, freeze or Seal Monk"
	elif id=="nullscribe":tip="Cleanses allied marks • freeze or silence with Seal Monk"
	elif id=="stalker":tip="Brief veil • Moon Beacon, hero or area attacks"
	elif id=="moth":tip="Astral veil • move hero within 2.4 tiles or burn"
	elif id=="opal":tip="Opal Ward • Moon Etcher removes hero-skill resistance"
	elif id=="husk":tip="Splits into two fast foes • burn before defeat"
	elif id=="hound":tip="Sprints under half HP • Frost, Tide or Netter"
	elif id=="glassmender":tip="Repairs shields • Seal Monk, freeze or Obsidian"
	elif id=="courier":tip="Death haste pulse • slow or freeze before defeat"
	elif id in SUPPORT_TYPES:tip="Support classification • use Support targeting"
	elif spec.get("shield",0)>0:tip="Shield • Prism or Rift"
	elif float(spec.speed)>1.4:tip="Fast • Frost or Tide"
	elif float(spec.get("armor",0))>0:tip="Armor • Spirit Archer"
	return tip
# New Eclipse Siege waves 4+ rotate the main assault between gates.
# Use exactly the same route planner for scouting and actual spawn.
func planned_lane(index:int,number:int)->int:
	if alternate_path.is_empty():return 0
	if alternating_pressure and number>=4:
		var main_gate:=number%2
		return main_gate if index%3<2 else 1-main_gate
	return index%2
# Lane pressure is periodic. Count complete cycles algebraically, then
# examine only the trailing one or two real queue indices. Both the map
# gate lights and the live HUD ask for these counts on every refresh.
func lane_counts_for_span(first:int,count:int,number:int)->Array[int]:
	var counts:Array[int]=[0,0]
	if count<=0:return counts
	if alternate_path.is_empty():return [count,0]
	var period:int=3 if alternating_pressure and number>=4 else 2
	@warning_ignore("integer_division")
	var cycles:int=count/period
	if period==3:
		var main_gate:=number%2
		counts[main_gate]=cycles*2
		counts[1-main_gate]=cycles
	else:
		counts[0]=cycles;counts[1]=cycles
	for i in range(count%period):counts[planned_lane(first+i,number)]+=1
	return counts
func upcoming_lane_counts()->Array[int]:
	if phase=="build" and wave<int(map.waves):
		var count:int=wave_queue(wave+1).size() if survival else map.waveQueues[wave].size()
		return lane_counts_for_span(0,count,wave+1)
	if phase=="wave":return lane_counts_for_span(wave_spawn_index,queue.size(),wave)
	return [0,0]
func next_wave_intel()->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if phase!="build" or wave>=int(map.waves):return result
	var counts:Dictionary={}
	var lane_counts:Dictionary={}
	var next_index:=0
	for id in wave_queue(wave+1):
		counts[id]=int(counts.get(id,0))+1
		if not alternate_path.is_empty():
			if not lane_counts.has(id):lane_counts[id]=[0,0]
			lane_counts[id][planned_lane(next_index,wave+1)]+=1
		next_index+=1
	var scale_value:=float(map.scale)*float(difficulty.hp)*siege_realm_scale*(1.0+0.05*float(wave))
	for id in counts:
		var spec:Dictionary=data.enemies[id]
		var tip:=enemy_tip(id,spec)
		result.append({"type":id,"name":spec.name,"count":counts[id],"hp":roundi(float(spec.hp)*scale_value),"shield":roundi(float(spec.get("shield",0))*scale_value),"tip":tip,"lanes":lane_counts.get(id,[])})
	return result
# Only evaluated when the player opens Scout. Summarize real queued
# unit HP and shields by planned entrance, not total damage required
# after armor, summons, healing or status effects.
func next_wave_lane_pressure(intel:Array[Dictionary])->Array[Dictionary]:
	var lanes:Array[Dictionary]=[]
	if phase!="build" or alternate_path.is_empty() or wave>=int(map.waves):return lanes
	lanes=[{"count":0,"hp":0.0,"shield":0.0,"bosses":0},{"count":0,"hp":0.0,"shield":0.0,"bosses":0}]
	var factor:=float(map.scale)*float(difficulty.hp)*siege_realm_scale*(1.0+0.05*float(wave))
	for row in intel:
		var spec:Dictionary=data.enemies[row.type]
		for lane in range(2):
			var n:int=row.lanes[lane]
			lanes[lane].count+=n
			lanes[lane].hp+=float(n)*maxf(1.0,float(spec.hp)*factor)
			lanes[lane].shield+=float(n)*float(spec.get("shield",0))*factor
			if row.type in BOSS_TYPES:lanes[lane].bosses+=n
	return lanes
# Existing nonmonetary in-battle wave bonus; shared with the actual
# UI toast so it never advertises a reward the model did not grant.
func wave_clear_reward(number:int)->int:return 25+number*4
func begin_wave() -> bool:
	if phase != "build" or wave >= int(map.waves):
		return false
	wave += 1
	wave_spawn_index=0
	hero_seal_time=0.0
	bell_echoes.clear()
	for t in towers:
		t.moon_target=-1;t.moon_hits=0;t.time_lock=0.0
	queue = wave_queue(wave)
	spawn_timer = 0.1
	phase = "wave"
	wave_started.emit(wave)
	changed.emit()
	return true

func path_speed_multiplier(e:Dictionary)->float:
	var factor:=float(path_speed_cells.get(Vector2i(point(e).round()),1.0))
	if OS.is_debug_build() and OS.has_feature("android") and not is_equal_approx(factor,1.0) and not road_speed_reported.has(factor):
		road_speed_reported[factor]=true
		print("SS_NATIVE_ROAD_SPEED ",roundi(factor*100.0))
	return factor
func point(e: Dictionary) -> Vector2:
	var p := float(e.progress)
	var route:=enemy_route(e)
	var i := clampi(floori(p),0,route.size()-2)
	return route[i].lerp(route[i+1],clampf(p-float(i),0.0,1.0))

func spawn(kind: String,lane:int=-1) -> void:
	if lane<0:
		lane=planned_lane(wave_spawn_index,wave)
		wave_spawn_index+=1
	var spec: Dictionary = data.enemies[kind]
	var scale_factor := float(map.scale) * float(difficulty.hp) * siege_realm_scale * (1.0 + 0.05*float(wave-1))
	var health := maxf(1.0,float(spec.hp)*scale_factor)
	enemies.append({"id":next_enemy_id,"type":kind,"lane":lane,"progress":0.0,"hp":health,"max_hp":health,"shield":float(spec.get("shield",0))*scale_factor,"slow":0.0,"burn":0.0,"burn_dps":0.0,"flash":0.0,"freeze":0.0,"frost_sigil":false,"storm_mark":0.0,"ember":0.0,"push_guard":0.0,"boss_phase":0,"eclipse_charge":0.0,"heal_cd":0.0,"max_shield":float(spec.get("shield",0))*scale_factor,"shell_delay":0.0,"repair_block":0.0,"tempest_charge":0.0,"tempest_dash":0.0,"tempest_recovery":0.0,"tempest_ground_fx":0.0,"silence":0.0,"ward_muted":0.0,"glass_cd":2.4,"jade_charge":0.0,"jade_damage":0.0,"jade_recover":0.0,"courier_haste":0.0,"harp_time":0.0,"harp_source":-1,"quill_time":0.0,"mirror_owner":-1,"mirror_manifest_time":0.0,"mist_charge":0.0,"mist_recover":0.0,"charred":false,"phase_veil":0.0,"phase_used":false,"astral_charge":0.0,"astral_recover":0.0,"chrono_charge":0.0,"chrono_recover":0.0,"chrono_sources":[],"etcher_time":0.0,"opal_mark_hit":false,"opal_ward_spent":false,"null_cd":2.2,"null_pulse":0.0,"null_visual":0.0,"null_cleanse_count":0,"study_charge":0.0,"study_recover":0.0,"study_hits":0,"ink_hits":0,"ink_break_visual":0.0,"cog_source":-1,"cog_guarded":false,"hour_cycle":0.0,"hour_dash":0.0,"hour_counted":false,"crystal_charge":0.0,"crystal_recover":0.0,"dragon_charge":0.0,"dragon_recover":0.0,"dragon_frost":0.0,"sphinx_charge":0.0,"sphinx_recover":0.0,"oracle_charge":0.0,"oracle_recover":0.0,"oracle_surge":0.0,"oracle_sources":[]})
	if phase=="wave" and kind in BOSS_TYPES:
		if boss_arrivals.size()>=3:boss_arrivals.pop_front()
		boss_arrivals.append({"id":next_enemy_id,"type":kind,"lane":lane,"position":point(enemies[-1]),"time":BOSS_ARRIVAL_TIME})
		combat_sound.emit("boss_arrival")
	if not alternate_path.is_empty() and OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_LANE_SPAWN ",lane," ",kind)
	next_enemy_id+=1

func lantern_source(e:Dictionary)->Dictionary:
	if e.hp<=0 or e.type=="warden" or e.type in BOSS_TYPES:return {}
	for other in enemies:
		if other.type=="warden" and other.hp>0 and other.freeze<=0 and other.ward_muted<=0 and point(e).distance_to(point(other))<=1.6:return other
	return {}
func mirror_guards(e:Dictionary)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if e.type!="empress" or e.hp<=0 or e.boss_phase==0:return result
	for other in enemies:
		if other.type=="reflection" and other.hp>0 and other.mirror_owner==e.id:result.append(other)
	return result
func opal_warded(e:Dictionary)->bool:
	return e.type=="opal" and e.hp>0 and not e.opal_ward_spent
func moth_veiled(e:Dictionary)->bool:
	return e.type=="moth" and e.hp>0 and point(e).distance_to(hero_cell)>2.4
func lattice_source(e:Dictionary)->Dictionary:
	if e.type!="lattice" or e.hp<=0 or e.freeze>0:return {}
	for ally in enemies:
		if not is_same(ally,e) and ally.hp>0 and ally.type!="lattice" and ally.type not in BOSS_TYPES and point(e).distance_to(point(ally))<=1.05:return ally
	return {}
func dragon_frosted(e:Dictionary)->bool:
	return e.hp>0 and e.type not in BOSS_TYPES and e.dragon_frost>0 and e.burn<=0
func rime_guarded(e:Dictionary)->bool:
	return e.type=="rime" and e.hp>0 and (e.slow>0 or e.freeze>0) and e.burn<=0
func add_damage_popup(e:Dictionary,hp_loss:float,shield_loss:float)->void:
	if hp_loss+shield_loss<0.5:return
	# Coalesce closely spaced hits on one foe, but do not restart the
	# rise animation on every strike. This caps busy-wave visual noise.
	for popup in damage_popups:
		if popup.id==e.id and popup.time>DAMAGE_POPUP_TIME-0.16:
			popup.hp+=hp_loss;popup.shield+=shield_loss
			return
	if damage_popups.size()>=DAMAGE_POPUP_CAP:damage_popups.pop_front()
	damage_popups.append({"id":e.id,"position":point(e),"hp":hp_loss,"shield":shield_loss,"time":DAMAGE_POPUP_TIME})
func hit(e: Dictionary, amount: float, pierce: float = 0.0, bypass_shield:bool=false,shield_multiplier:float=1.0,periodic_burn:bool=false) -> void:
	var spec: Dictionary = data.enemies[e.type]
	var dealt := amount * (1.0-float(spec.get("armor",0))*(1.0-pierce))
	if not bypass_shield and not lantern_source(e).is_empty():dealt*=0.70
	if not bypass_shield and not mirror_guards(e).is_empty():dealt*=0.55
	if not bypass_shield and not lattice_source(e).is_empty():dealt*=0.75
	if not bypass_shield and rime_guarded(e):dealt*=0.65
	if not bypass_shield and dragon_frosted(e):dealt*=0.75
	if not bypass_shield and not periodic_burn and moth_veiled(e):dealt*=0.70
	var shield_before:float=float(e.shield)
	var absorbed := 0.0 if bypass_shield else minf(shield_before,dealt*shield_multiplier)
	e.shield -= absorbed
	if shield_before>0.000001 and absorbed>0.0 and e.shield<=0.000001:
		add_fx(point(e),point(e),Color("#a5ffe7"),"shield_break",0.38,0.7)
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SHIELD_SHATTER ",e.id)
	var health_damage:=maxf(0.0,dealt-absorbed/shield_multiplier)
	var actual_hp:=minf(maxf(0.0,float(e.hp)),health_damage)
	if not periodic_burn:add_damage_popup(e,actual_hp,absorbed)
	if e.type=="sovereign" and e.jade_charge>0:e.jade_damage+=minf(maxf(0.0,e.hp),health_damage)
	e.hp -= health_damage
	if e.type=="husk" and e.hp<=0 and e.burn>0:e.charred=true
	e.flash=0.13
	if e.type=="scarab" and dealt>0:e.shell_delay=2.5

func ink_veiled(e:Dictionary)->bool:
	return e.type=="ink" and e.hp>0 and int(e.get("ink_hits",0))<2
func cog_guarded(e:Dictionary)->bool:
	return e.type=="cog" and e.hp>0 and bool(e.get("cog_guarded",false))
# A Rift Duelist is guarded against a lone tower, not against
# overlapping damaging guardians or the hero's genuine attacks.
func rift_coverage(e:Dictionary)->int:
	if e.type!="riftduelist" or e.hp<=0:return 0
	var at:=point(e)
	var count:=0
	for t in towers:
		if float(t.get("time_lock",0.0))>0.0 or float(data.towers[t.type].get("damage",0.0))<=0.0:continue
		if Vector2(t.cell).distance_to(at)<=guardian_range(t):
			count+=1
			if count>=2:return 2
	return count
func rift_veiled(e:Dictionary)->bool:
	return e.type=="riftduelist" and e.hp>0 and rift_coverage(e)<2
func guardian_hit(e:Dictionary,damage:float,pierce:float=0.0,shield_multiplier:float=1.0,source:int=-1)->void:
	var multiplier:=1.15 if e.storm_mark>0.0 else 1.0
	if ink_veiled(e):multiplier*=0.60
	if rift_veiled(e):multiplier*=0.65
	elif e.type=="riftduelist" and e.hp>0 and damage>0.0:
		if not rift_exposed_ids.has(e.id) and OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_RIFT_EXPOSED ",e.id)
		rift_exposed_ids[e.id]=true
	if e.type=="cog" and source>=0:
		e.cog_guarded=source==e.cog_source
		e.cog_source=source
		if e.cog_guarded:multiplier*=0.65
	if e.frost_sigil and e.freeze>0.0:
		multiplier*=1.25
		e.frost_sigil=false
	hit(e,damage*multiplier,pierce,false,shield_multiplier)
	if e.ember>0:
		var nearby:Array[Dictionary]=[]
		var origin:=point(e)
		for other in enemies:
			if not is_same(other,e) and other.hp>0 and point(other).distance_to(origin)<=1.1:nearby.append(other)
		nearby.sort_custom(func(a:Dictionary,b:Dictionary):return point(a).distance_to(origin)<point(b).distance_to(origin))
		if not nearby.is_empty():
			e.ember=0.0
			for i in range(mini(3,nearby.size())):hit(nearby[i],24.0)
func can_push(e:Dictionary)->bool:
	return e.hp>0 and e.type not in BOSS_TYPES and e.type!="titan" and not (e.type=="anchor" and e.shield>0) and e.push_guard<=0 and e.progress>0
func set_priority(cell:Vector2i,priority:String)->bool:
	var t:=tower_at(cell)
	if t.is_empty() or priority not in PRIORITIES or phase not in ["build","wave"]:return false
	t.priority=priority
	changed.emit()
	return true
func phase_veiled(e:Dictionary)->bool:
	return e.type=="stalker" and e.hp>0 and e.phase_veil>0
func update_phase_stalker(e:Dictionary,dt:float)->void:
	if e.type!="stalker" or e.hp<=0:return
	if e.phase_veil>0:
		e.phase_veil=maxf(0.0,e.phase_veil-dt)
	elif not e.phase_used and e.hp<=e.max_hp*0.55:
		e.phase_used=true
		e.phase_veil=1.4
		add_fx(point(e),point(e),Color("#c6adff"),"skill",0.45,1.2)
func beacon_source(e:Dictionary)->Dictionary:
	if not phase_veiled(e):return {}
	for t in towers:
		if t.type=="beacon" and t.time_lock<=0 and Vector2(t.cell).distance_to(point(e))<=float(data.towers.beacon.revealRadius):return t
	return {}
func reveal_phase_stalkers()->void:
	for e in enemies:
		var source:=beacon_source(e)
		if source.is_empty():continue
		e.phase_veil=0.0
		stalkers_revealed+=1
		add_fx(Vector2(source.cell),point(e),Color("#cbd7ff"),"shot",0.45)
func target_for(t:Dictionary)->Dictionary:
	var origin:=Vector2(t.cell)
	var target:Dictionary={}
	var best:= -INF
	for e in enemies:
		if e.hp<=0 or phase_veiled(e) or point(e).distance_to(origin)>guardian_range(t):continue
		var score:float=threat_progress(e)
		match t.get("priority","first"):
			"strong":score=e.hp+e.shield
			"weak":score=-(e.hp+e.shield)
			"near":score=-point(e).distance_to(origin)
			"shielded":score=threat_progress(e)+(10000.0 if e.shield>0 else 0.0)
			"boss":score=threat_progress(e)+(10000.0 if e.type in BOSS_TYPES else 0.0)
			"support":score=threat_progress(e)+(10000.0 if e.type in SUPPORT_TYPES and e.type not in BOSS_TYPES else 0.0)
			"etched":score=threat_progress(e)+(10000.0 if e.etcher_time>0 else 0.0)
		if target.is_empty() or score>best or (is_equal_approx(score,best) and threat_progress(e)>threat_progress(target)):
			target=e
			best=score
	return target
func terrain_shield_multiplier(cell:Vector2i)->float:
	return float(terrain_shield.get(cell,1.0))
func guardian_shield_multiplier(t:Dictionary)->float:
	return float(data.towers[t.type].get("shieldMultiplier",1))*terrain_shield_multiplier(Vector2i(t.get("cell",Vector2i(-1,-1))))
func tower_hit(t:Dictionary,e:Dictionary,damage:float)->void:
	var spec:Dictionary=data.towers[t.type]
	var source:int=t.get("id",-1)
	if source>=0 and e.harp_time>0 and source!=e.harp_source:
		damage*=float(data.towers.harp.harmonicBonus);e.harp_time=0.0
	var sprinting:=hound_surging(e) or hourglass_surging(e)
	if t.type=="netter" and sprinting:damage*=1.5
	if t.type=="moon":
		if t.get("moon_target",-1)!=e.id:
			t.moon_target=e.id;t.moon_hits=0
		t.moon_hits=int(t.get("moon_hits",0))+1
		if t.moon_hits>=3:
			t.moon_hits=0
			damage*=2.0
			add_fx(Vector2(t.cell),point(e),Color("#d5c4ff"),"moon",0.4,0.7)
	if e.slow>0 or e.freeze>0:damage*=float(spec.get("chilledBonus",1))
	if e.burn>0:damage*=float(spec.get("burnBonus",1))
	if e.burn>0 and (e.slow>0 or e.freeze>0):damage*=float(spec.get("twilightBonus",1))
	if e.progress>=enemy_route(e).size()-4:damage*=float(spec.get("gateBonus",1))
	if e.eclipse_charge>0 or e.tempest_charge>0 or e.jade_charge>0 or e.chrono_charge>0 or e.crystal_charge>0 or e.dragon_charge>0 or e.sphinx_charge>0 or e.oracle_charge>0:damage*=float(spec.get("bossChargeBonus",1))
	if e.type in SUPPORT_TYPES and e.type not in BOSS_TYPES:damage*=float(spec.get("supportBonus",1))
	var opal_bonus:bool=t.type=="opalspear" and e.etcher_time>0
	if opal_bonus:damage*=float(spec.etcherBonus)
	var shield_before:float=e.shield
	var hp_before:float=e.hp
	if e.type=="courier" and t.type in ["frost","tide"]:e.slow=maxf(e.slow,2.0 if t.type=="frost" else float(spec.tideSlow))
	guardian_hit(e,damage,0.65 if t.type=="spirit" else 0.0,guardian_shield_multiplier(t),source)
	if opal_bonus and (e.hp<hp_before or e.shield<shield_before):
		if not e.opal_mark_hit:opal_marked_hits+=1;e.opal_mark_hit=true
		add_fx(point(e),point(e),Color("#dccbff"),"skill",0.35,0.45)
	if e.type=="chronarch" and e.chrono_charge>0 and source>=0 and (e.hp<hp_before or e.shield<shield_before) and source not in e.chrono_sources:e.chrono_sources.append(source)
	if e.type=="prismoracle" and e.oracle_charge>0 and source>=0 and (e.hp<hp_before or e.shield<shield_before) and source not in e.oracle_sources:e.oracle_sources.append(source)
	if e.hp<=0:
		if e.type=="husk" and t.type in ["flame","phoenix"]:e.charred=true
		return
	if t.type=="harp" and source>=0:e.harp_time=float(spec.harmonicTime);e.harp_source=source
	if t.type=="quill":e.quill_time=2.8
	if t.type=="etcher":
		e.etcher_time=maxf(e.etcher_time,float(spec.skillMarkTime))
		if opal_warded(e):
			e.opal_ward_spent=true;opal_wards_removed+=1
			add_fx(point(e),point(e),Color("#b7d7f7"),"skill",0.45,0.7)
	if t.type=="netter" and sprinting:e.slow=maxf(e.slow,2.0)
	if t.type=="prism" and e.type=="warden":e.ward_muted=maxf(e.ward_muted,2.4)
	if t.type=="exorcist" and e.type in SILENCE_SUPPORT_TYPES:e.silence=maxf(e.silence,2.5)
	if spec.has("repairBlockTime") and e.type not in BOSS_TYPES and e.max_shield>0:e.repair_block=maxf(e.repair_block,float(spec.repairBlockTime))
	if t.type=="frost":e.slow=maxf(e.slow,2.0)
	if t.type=="tide":
		e.slow=maxf(e.slow,float(spec.tideSlow));e.courier_haste=0.0
	if t.type in ["flame","phoenix"]:
		e.burn=maxf(e.burn,3.2 if t.type=="flame" else float(spec.fireDuration))
		e.burn_dps=maxf(e.burn_dps,damage*(0.37 if t.type=="flame" else 0.4))
	if spec.has("pushRecovery"):e.push_guard=maxf(0.0,e.push_guard-float(spec.pushRecovery))
	var push:=float(spec.get("push",0))
	if shield_before>0 and e.shield<=0:push=maxf(push,float(spec.get("breakPush",0)))
	if push>0 and can_push(e):
		e.progress=maxf(0.0,e.progress-push)
		e.push_guard=float(spec.get("pushGuard",3))
func chain_lightning(t:Dictionary,first:Dictionary,damage:float)->void:
	var hit_ids:Array[int]=[int(first.id)]
	var origin:=point(first)
	for jump in range(1,3):
		var nearest:Dictionary={}
		var dist:=1.70001
		for e in enemies:
			if e.hp<=0 or int(e.id) in hit_ids:continue
			var gap:=origin.distance_to(point(e))
			if gap<dist:
				dist=gap;nearest=e
		if nearest.is_empty():break
		var target_pos:=point(nearest)
		add_fx(origin,target_pos,Color(str(data.towers.thunder.color)),"thunder_jump",0.28)
		tower_hit(t,nearest,damage*pow(0.76,float(jump)))
		hit_ids.append(int(nearest.id))
		origin=target_pos
# A visual echo follows actual route edges, including the junction of
# dual-lane maps. It is not pathfinding for simulation: the real hero
# still occupies the commanded legal destination immediately.
func hero_relocation_route(origin:Vector2i,target:Vector2i)->Array[Vector2i]:
	var graph:Dictionary={}
	for lane in [path,alternate_path]:
		for i in range(1,lane.size()):
			var a:=Vector2i(lane[i-1]);var b:=Vector2i(lane[i])
			if not graph.has(a):graph[a]=[]
			if not graph.has(b):graph[b]=[]
			if not graph[a].has(b):graph[a].append(b)
			if not graph[b].has(a):graph[b].append(a)
	if not graph.has(origin) or not graph.has(target):return []
	var queue:Array[Vector2i]=[origin]
	var parents:Dictionary={origin:origin}
	var cursor:=0
	while cursor<queue.size():
		var cell:=queue[cursor];cursor+=1
		if cell==target:break
		for next:Vector2i in graph[cell]:
			if parents.has(next):continue
			parents[next]=cell;queue.append(next)
	if not parents.has(target):return []
	var result:Array[Vector2i]=[target]
	while result[-1]!=origin:result.append(parents[result[-1]])
	result.reverse()
	return result
func move_hero(cell: Vector2i) -> bool:
	if not path_cells.has(cell) or hero_cd > 0.0:
		return false
	var origin:=hero_cell
	hero_cell=Vector2(cell)
	hero_cd=1.0
	if not origin.is_equal_approx(hero_cell):
		# The actual destination is active immediately. The visual cue
		# is an endpoint/afterimage, never a delayed gameplay position.
		hero_relocation_fx={"origin":origin,"target":hero_cell,"time":HERO_RELOCATION_FX_TIME,"route":hero_relocation_route(Vector2i(origin),cell)}
	return true

func glacier_pulse(t:Dictionary)->Dictionary:
	for i in range(attack_fx.size()-1,-1,-1):
		var fx:Dictionary=attack_fx[i]
		if fx.kind=="glacier_strike" and fx.origin==Vector2(t.cell):return fx
	return {}
func glacier_pose(t:Dictionary)->int:
	var pulse:=glacier_pulse(t)
	if not pulse.is_empty():return 2 if pulse.time>0.18 else 3
	if phase=="wave" and t.cooldown>0.0 and t.cooldown<=0.22 and t.time_lock<=0 and not target_for(t).is_empty():return 1
	return 0
func glacier_direction(t:Dictionary)->float:
	var pulse:=glacier_pulse(t)
	if not pulse.is_empty():return -1.0 if pulse.target.x<float(t.cell.x) else 1.0
	var target:=target_for(t)
	return -1.0 if not target.is_empty() and point(target).x<float(t.cell.x) else 1.0
func prism_pulse(t:Dictionary)->Dictionary:
	for i in range(attack_fx.size()-1,-1,-1):
		var fx:Dictionary=attack_fx[i]
		if fx.kind=="prism_beam" and fx.origin==Vector2(t.cell):return fx
	return {}
func prism_pose(t:Dictionary)->int:
	var pulse:=prism_pulse(t)
	if not pulse.is_empty():return 2 if pulse.time>0.17 else 3
	if phase=="wave" and t.cooldown>0.0 and t.cooldown<=0.22 and t.time_lock<=0 and not target_for(t).is_empty():return 1
	return 0
func prism_direction(t:Dictionary)->float:
	var pulse:=prism_pulse(t)
	if not pulse.is_empty():return -1.0 if pulse.target.x<float(t.cell.x) else 1.0
	var target:=target_for(t)
	return -1.0 if not target.is_empty() and point(target).x<float(t.cell.x) else 1.0
func etcher_pulse(t:Dictionary)->Dictionary:
	for i in range(attack_fx.size()-1,-1,-1):
		var fx:Dictionary=attack_fx[i]
		if fx.kind=="etcher_mark" and fx.origin==Vector2(t.cell):return fx
	return {}
func etcher_pose(t:Dictionary)->int:
	var pulse:=etcher_pulse(t)
	if not pulse.is_empty():return 2 if pulse.time>0.17 else 3
	if phase=="wave" and t.cooldown>0.0 and t.cooldown<=0.22 and t.time_lock<=0 and not target_for(t).is_empty():return 1
	return 0
func etcher_direction(t:Dictionary)->float:
	var pulse:=etcher_pulse(t)
	if not pulse.is_empty():return -1.0 if pulse.target.x<float(t.cell.x) else 1.0
	var target:=target_for(t)
	return -1.0 if not target.is_empty() and point(target).x<float(t.cell.x) else 1.0
func quill_pulse(t:Dictionary)->Dictionary:
	for i in range(attack_fx.size()-1,-1,-1):
		var fx:Dictionary=attack_fx[i]
		if fx.kind=="quill_cast" and int(fx.get("guardian_id",-1))==int(t.id):return fx
	return {}
func quill_pose(t:Dictionary)->int:
	var pulse:=quill_pulse(t)
	if not pulse.is_empty():return 2 if pulse.time>.36 else 3
	if phase=="wave" and t.cooldown>0.0 and t.cooldown<=.24 and t.time_lock<=0 and not target_for(t).is_empty():return 1
	return 0
func quill_direction(t:Dictionary)->float:
	var pulse:=quill_pulse(t)
	if not pulse.is_empty():return -1.0 if pulse.target.x<float(t.cell.x) else 1.0
	var target:=target_for(t)
	return -1.0 if not target.is_empty() and point(target).x<float(t.cell.x) else 1.0
func seal_pulse(t:Dictionary)->Dictionary:
	for i in range(attack_fx.size()-1,-1,-1):
		var fx:Dictionary=attack_fx[i]
		if fx.kind=="seal_cast" and int(fx.get("guardian_id",-1))==int(t.id):return fx
	return {}
func seal_pose(t:Dictionary)->int:
	var pulse:=seal_pulse(t)
	if not pulse.is_empty():return 2 if pulse.time>.36 else 3
	if phase=="wave" and t.cooldown>0.0 and t.cooldown<=.24 and t.time_lock<=0 and not target_for(t).is_empty():return 1
	return 0
func seal_direction(t:Dictionary)->float:
	var pulse:=seal_pulse(t)
	if not pulse.is_empty():return -1.0 if pulse.target.x<float(t.cell.x) else 1.0
	var target:=target_for(t)
	return -1.0 if not target.is_empty() and point(target).x<float(t.cell.x) else 1.0
func tide_pulse(t:Dictionary)->Dictionary:
	for i in range(attack_fx.size()-1,-1,-1):
		var fx:Dictionary=attack_fx[i]
		if fx.kind=="tide_pulse" and fx.origin==Vector2(t.cell):return fx
	return {}
func tide_pose(t:Dictionary)->int:
	var pulse:=tide_pulse(t)
	if not pulse.is_empty():return 2 if pulse.time>0.24 else 3
	if phase=="wave" and t.cooldown>0.0 and t.cooldown<=0.22 and t.time_lock<=0 and not target_for(t).is_empty():return 1
	return 0
func tide_direction(t:Dictionary)->float:
	var pulse:=tide_pulse(t)
	if not pulse.is_empty():return -1.0 if pulse.target.x<float(t.cell.x) else 1.0
	var target:=target_for(t)
	return -1.0 if not target.is_empty() and point(target).x<float(t.cell.x) else 1.0
func thunder_pulse(t:Dictionary)->Dictionary:
	for i in range(attack_fx.size()-1,-1,-1):
		var fx:Dictionary=attack_fx[i]
		if fx.kind=="thunder_cast" and fx.origin==Vector2(t.cell):return fx
	return {}
func thunder_pose(t:Dictionary)->int:
	var pulse:=thunder_pulse(t)
	if not pulse.is_empty():return 2 if pulse.time>0.17 else 3
	if phase=="wave" and t.cooldown>0.0 and t.cooldown<=0.22 and t.time_lock<=0 and not target_for(t).is_empty():return 1
	return 0
func thunder_direction(t:Dictionary)->float:
	var pulse:=thunder_pulse(t)
	if not pulse.is_empty():return -1.0 if pulse.target.x<float(t.cell.x) else 1.0
	var target:=target_for(t)
	return -1.0 if not target.is_empty() and point(target).x<float(t.cell.x) else 1.0
func add_fx(origin:Vector2,target:Vector2,color:Color,kind:String,duration:float,radius:float=0.0)->void:
	if attack_fx.size()>=96:attack_fx.pop_front()
	attack_fx.append({"origin":origin,"target":target,"color":color,"kind":kind,"time":duration,"duration":duration,"radius":radius})
	if phase=="wave":combat_sound.emit(kind)
# Only actual shrine lives lost create this bounded visual event.
# Coalesce near-simultaneous leaks without extending the animation.
const SHRINE_IMPACT_TIME:float=0.64
func add_shrine_impact(loss:int)->void:
	if loss<=0:return
	for fx in attack_fx:
		if fx.kind=="shrine_hit" and float(fx.time)>SHRINE_IMPACT_TIME-0.12:
			fx.loss=int(fx.loss)+loss
			return
	var at:=path[-1]
	add_fx(at,at,Color("#ff846e"),"shrine_hit",SHRINE_IMPACT_TIME)
	attack_fx[-1]["loss"]=loss
func add_defeat_fx(e:Dictionary)->void:
	if defeat_fx.size()>=DEFEAT_FX_CAP:defeat_fx.pop_front()
	var big:bool=e.type in BOSS_TYPES
	var duration:=BOSS_DEFEAT_FX_TIME if big else DEFEAT_FX_TIME
	defeat_fx.append({"type":e.type,"id":e.id,"position":point(e),"progress":e.progress,"lane":e.get("lane",0),"time":duration,"duration":duration,"boss":big,"shield":float(e.get("shield",0.0))})
	# Ghost uses the actual final veil state; no fabricated rupture on death.
	if e.type=="ink":defeat_fx[-1]["ink_hits"]=int(e.get("ink_hits",0))
	if big and phase=="wave":combat_sound.emit("boss_defeat")
	if OS.is_debug_build() and OS.has_feature("android") and e.type=="scout":print("SS_NATIVE_SCOUT_DEFEAT ",e.id)
func tick_fx(dt:float)->void:
	for i in range(boss_arrivals.size()-1,-1,-1):
		boss_arrivals[i].time-=dt
		if boss_arrivals[i].time<=0.0:boss_arrivals.remove_at(i)
	skill_ready_pulse=maxf(0.0,skill_ready_pulse-dt)
	for id in guardian_cues.keys():
		guardian_cues[id].time=maxf(0.0,float(guardian_cues[id].time)-dt)
		if guardian_cues[id].time<=0.0:guardian_cues.erase(id)
	if not hero_relocation_fx.is_empty():
		hero_relocation_fx.time=maxf(0.0,float(hero_relocation_fx.time)-dt)
		if hero_relocation_fx.time<=0.0:hero_relocation_fx.clear()
	for lane in gate_spawn_pulses.keys():
		gate_spawn_pulses[lane]=maxf(0.0,float(gate_spawn_pulses[lane])-dt)
		if gate_spawn_pulses[lane]<=0.0:gate_spawn_pulses.erase(lane)
	for i in range(defeat_fx.size()-1,-1,-1):
		defeat_fx[i].time-=dt
		if defeat_fx[i].time<=0: defeat_fx.remove_at(i)
	for i in range(damage_popups.size()-1,-1,-1):
		damage_popups[i].time-=dt
		if damage_popups[i].time<=0.0:damage_popups.remove_at(i)
	for i in range(attack_fx.size()-1,-1,-1):
		attack_fx[i].time-=dt
		if attack_fx[i].time<=0:attack_fx.remove_at(i)
func skill_targets(cell:Vector2i)->Array[Dictionary]:
	var targets:Array[Dictionary]=[]
	if phase!="wave" or skill_cd>0:return targets
	for e in enemies:
		if float(e.hp)>0.0 and point(e).distance_to(Vector2(cell))<=SKILL_RADIUS:targets.append(e)
	return targets

# Count valid targets for each tile from the same live positions and radius.
# Each enemy contributes only to nearby tiles, rather than scanning the whole board.
func skill_target_counts()->Dictionary:
	var counts:Dictionary={}
	if phase!="wave" or skill_cd>0:return counts
	for e in enemies:
		if float(e.hp)<=0:continue
		var pos:=point(e)
		for y in range(maxi(0,ceili(pos.y-SKILL_RADIUS)),mini(7,floori(pos.y+SKILL_RADIUS))+1):
			for x in range(maxi(0,ceili(pos.x-SKILL_RADIUS)),mini(9,floori(pos.x+SKILL_RADIUS))+1):
				var tile:=Vector2i(x,y)
				if pos.distance_to(Vector2(tile))<=SKILL_RADIUS:
					counts[tile]=int(counts.get(tile,0))+1
	return counts

func cast(cell: Vector2i) -> bool:
	if phase!="wave" or skill_cd>0.0:
		return false
	var affected := 0
	# Snapshot real target positions before status/push mutations. This
	# small bounded visual payload has no influence on target resolution.
	var impact_points:=PackedVector2Array()
	for e in enemies:
		if float(e.hp)>0.0 and point(e).distance_to(Vector2(cell))<=SKILL_RADIUS:
			if impact_points.size()<8:impact_points.append(point(e))
			var marked:bool=e.etcher_time>0
			hit(e,float(hero.skillDamage)*(float(data.towers.etcher.skillBonus) if marked else 1.0)*(0.4 if opal_warded(e) else 1.0),1.0,hero_id=="ren")
			if marked:
				e.etcher_time=0.0
				add_fx(point(e),point(e),Color("#e6c3ff"),"skill",0.35,0.6)
			if e.type=="husk" and e.hp<=0 and hero_id=="akira":e.charred=true
			affected += 1
			if e.sphinx_charge>0:break_sphinx_riddle(e)
			if e.oracle_charge>0:break_oracle_seal(e)
			if e.eclipse_charge>0:
				e.eclipse_charge=0.0
				wards_interrupted+=1
				boss_notice="Eclipse Ward interrupted!"
			if e.hp>0.0:
				match hero_id:
					"yuki":
						e.freeze=2.8
						e.slow=maxf(e.slow,4.0)
						e.frost_sigil=true
					"akira":
						e.burn=maxf(e.burn,4.0)
						e.burn_dps=maxf(e.burn_dps,22.0)
						e.ember=4.0
					"ren":
						e.storm_mark=4.0
					"sora":
						e.slow=maxf(e.slow,1.4)
						if can_push(e):
							e.progress=maxf(0.0,e.progress-0.85)
							e.push_guard=3.0
	if affected==0:
		return false
	if hero_id=="mira":hero_cd=0.0
	if hero_id in ["hana","aiko"]:
		for t in towers:
			if Vector2(t.cell).distance_to(Vector2(cell))<=SKILL_RADIUS:
				if hero_id=="hana":t.cooldown*=0.5
				else:t.weave=4.0
	add_fx(Vector2(cell),Vector2(cell),Color(str(hero.color)),"skill",0.65,SKILL_RADIUS)
	attack_fx[-1]["hero_spell"]=hero_id
	attack_fx[-1]["hit_points"]=impact_points
	attack_fx[-1]["hit_total"]=affected
	skill_cd=float(hero.cooldown)
	skill_ready_pulse=0.0
	hero_spell_cast.emit(hero_id)
	return true

# Match boss_status()'s first living boss so the text and graphical
# meter always refer to the same actual enemy.
func boss_meter_data()->Dictionary:
	for e in enemies:
		if e.type not in BOSS_TYPES or e.hp<=0:continue
		var left:=0.0
		var duration:=1.0
		for timing in [["oracle_charge",2.8],["sphinx_charge",2.6],["dragon_charge",3.0],["crystal_charge",3.4],["study_charge",3.2],["chrono_charge",2.8],["astral_charge",2.6],["mist_charge",2.0],["jade_charge",2.6],["tempest_charge",1.2],["eclipse_charge",3.0]]:
			var value:float=float(e.get(timing[0],0.0))
			if value>0.0:
				left=value;duration=float(timing[1]);break
		return {"id":e.id,"type":e.type,"hp":clampf(float(e.hp)/float(e.max_hp),0.0,1.0),"shield":e.shield,"charge":clampf(left/duration,0.0,1.0),"charging":left>0.0,"mirror_guards":mirror_guards(e).size() if e.type=="empress" else 0,"jade_ritual":e.type=="sovereign" and e.jade_charge>0,"jade_interrupt_ratio":clampf(float(e.jade_damage)/maxf(.001,e.max_hp*.08),0.0,1.0) if e.type=="sovereign" and e.jade_charge>0 else 0.0}
	return {}
func boss_status()->String:
	for e in enemies:
		if e.type in BOSS_TYPES and e.hp>0:
			var info:="%s • HP %d%% • Shield %d" % [data.enemies[e.type].name,ceili(100.0*e.hp/e.max_hp),ceili(e.shield)]
			if not mirror_guards(e).is_empty():info+=" • REFLECTION WARD • %d remaining" % mirror_guards(e).size()
			elif e.oracle_charge>0:info+=" • %s %.1fs • %d/%d guardians or skill" % [oracle_seal_name(e),e.oracle_charge,e.oracle_sources.size(),int(e.boss_phase)+1]
			elif e.oracle_surge>0:info+=" • PRISM SURGE %.1fs" % e.oracle_surge
			elif e.sphinx_charge>0:info+=" • OPAL RIDDLE %.1fs — MARK OR SKILL!" % e.sphinx_charge
			elif e.dragon_charge>0:info+=" • RIME BREATH %.1fs — IGNITE!" % e.dragon_charge
			elif e.crystal_charge>0:info+=" • CRYSTAL WARD %.1fs — BREAK SHIELD!" % e.crystal_charge
			elif e.study_charge>0:info+=" • ARCHIVE SEAL %.1fs • %d/2 hero hits" % [e.study_charge,e.study_hits]
			elif e.chrono_charge>0:info+=" • TIME LOCK %.1fs • %d/3 guardians" % [e.chrono_charge,e.chrono_sources.size()]
			elif e.astral_charge>0:info+=" • CONSTELLATION %.1fs — MOVE HERO!" % e.astral_charge
			elif e.mist_charge>0:info+=" • VEIL %.1fs — SLOW!" % e.mist_charge
			elif e.jade_charge>0:info+=" • RITUAL %.1fs — %d%% / 8%%" % [e.jade_charge,floori(100.0*e.jade_damage/e.max_hp)]
			elif e.tempest_charge>0:info+=" • CHARGE %.1fs — SLOW!" % e.tempest_charge
			elif e.tempest_dash>0:info+=" • DASH — SLOW!"
			elif e.eclipse_charge>0:info+=" • WARD %.1fs — SKILL!" % e.eclipse_charge
			elif not boss_notice.is_empty():info+=" • "+boss_notice
			return info
	return ""
static func tempest_action_pose(e:Dictionary)->int:
	if e.get("type")!="tempest":return -1
	var charge:=float(e.get("tempest_charge",0.0))
	if charge>0.0:return 0 if charge>.60 else 1
	if float(e.get("tempest_dash",0.0))>0.0:return 2
	if float(e.get("tempest_recovery",0.0))>0.0:return 3
	return -1
func update_tempest(e:Dictionary,dt:float)->void:
	e["tempest_ground_fx"]=maxf(0.0,float(e.get("tempest_ground_fx",0.0))-dt)
	e.tempest_recovery=maxf(0.0,e.tempest_recovery-dt)
	if (e.tempest_charge>0 or e.tempest_dash>0) and (e.slow>0 or e.freeze>0):
		e.tempest_charge=0.0;e.tempest_dash=0.0;e.tempest_recovery=1.1
		tempest_grounded+=1
		e["tempest_ground_fx"]=.55
		combat_sound.emit("shield_break")
		boss_notice="Tempest grounded!"
	elif e.tempest_charge>0:
		e.tempest_charge=maxf(0.0,e.tempest_charge-dt)
		if e.tempest_charge<=0:
			e.tempest_dash=1.8
			boss_notice="Tempest dashing!"
	elif e.tempest_dash>0:
		e.tempest_dash=maxf(0.0,e.tempest_dash-dt)
		if e.tempest_dash<=0:e.tempest_recovery=0.8
	elif e.tempest_recovery<=0 and e.boss_phase<2 and e.hp<=e.max_hp*(0.65 if e.boss_phase==0 else 0.30):
		e.boss_phase+=1;e.tempest_charge=1.2
		combat_sound.emit("boss_charge")
		boss_notice="Slow or freeze Tempest"
func update_jade(e:Dictionary,dt:float)->void:
	e.jade_recover=maxf(0.0,e.jade_recover-dt)
	if e.jade_charge>0:
		if e.jade_damage>=e.max_hp*0.08:
			e.jade_charge=0.0;e.jade_recover=1.2
			jade_rituals_broken+=1
			boss_notice="Jade ritual broken!"
			add_fx(point(e),point(e),Color("#fff1bc"),"jade_ritual_break",0.5,1.4)
		else:
			e.jade_charge=maxf(0.0,e.jade_charge-dt)
			if e.jade_charge<=0:
				e.hp=minf(e.max_hp,e.hp+e.max_hp*0.12);e.jade_recover=1.2
				boss_notice="Jade ritual restored health"
				add_fx(point(e),point(e),Color("#d7ed9d"),"jade_ritual_heal",0.5,1.5)
	elif e.jade_recover<=0 and e.boss_phase<2 and e.hp<=e.max_hp*(0.68 if e.boss_phase==0 else 0.32):
		e.boss_phase+=1;e.jade_charge=2.6;e.jade_damage=0.0
		boss_notice="Deal 8% max HP to interrupt"
func update_mist(e:Dictionary,dt:float)->void:
	if e.hp<=0:return
	e.mist_recover=maxf(0.0,e.mist_recover-dt)
	if e.mist_charge>0:
		if e.slow>0 or e.freeze>0:
			e.mist_charge=0.0;e.mist_recover=1.2
			mist_veils_broken+=1
			boss_notice="Mist veil dispersed!"
			add_fx(point(e),point(e),Color("#b9e1ed"),"skill",0.5,2.25)
		else:
			e.mist_charge=maxf(0.0,e.mist_charge-dt)
			if e.mist_charge<=0:
				for ally in enemies:
					if ally.hp<=0 or ally.type in BOSS_TYPES or point(ally).distance_to(point(e))>2.25:continue
					ally.shield=maxf(ally.shield,roundf(ally.max_hp*0.20))
					ally.max_shield=maxf(ally.max_shield,ally.shield)
				e.mist_recover=1.2
				boss_notice="Mist veil released! Escorts shielded"
				add_fx(point(e),point(e),Color("#b9e1ed"),"heal",0.65,2.25)
	elif e.mist_recover<=0 and e.boss_phase<2 and e.hp<=e.max_hp*(0.65 if e.boss_phase==0 else 0.30):
		e.boss_phase+=1;e.mist_charge=2.0
		boss_notice="Slow or freeze the Regent"
		add_fx(point(e),point(e),Color("#b9e1ed"),"skill",0.65,2.25)
func update_astral(e:Dictionary,dt:float)->void:
	if e.hp<=0:return
	e.astral_recover=maxf(0.0,e.astral_recover-dt)
	if e.astral_charge>0:
		if point(e).distance_to(hero_cell)<=2.4:
			e.astral_charge=0.0;e.astral_recover=1.2
			constellations_broken+=1
			boss_notice="Constellation broken!"
			add_fx(point(e),point(e),Color("#f5e2ff"),"skill",0.5,2.4)
		else:
			e.astral_charge=maxf(0.0,e.astral_charge-dt)
			if e.astral_charge<=0:
				for offset in [0.28,0.65]:
					spawn("moth",e.lane)
					enemies.back().progress=maxf(0.0,e.progress-offset)
				e.astral_recover=1.2
				boss_notice="Two Astral Moths summoned!"
				add_fx(point(e),point(e),Color("#d9b7ff"),"skill",0.65,2.4)
	elif e.astral_recover<=0 and e.boss_phase<2 and e.hp<=e.max_hp*(0.65 if e.boss_phase==0 else 0.30):
		e.boss_phase+=1;e.astral_charge=2.6
		boss_notice="Move hero within 2.4 tiles!"
		add_fx(point(e),point(e),Color("#d9b7ff"),"skill",0.65,2.4)
static func chronarch_action_pose(e:Dictionary)->int:
	if e.get("type")!="chronarch":return -1
	var charge:=float(e.get("chrono_charge",0.0))
	if charge>0.0:return 0 if charge>1.9 else (1 if charge>.9 else 2)
	if float(e.get("chrono_recover",0.0))>0.0:return 3
	return -1
func update_chronarch(e:Dictionary,dt:float)->void:
	if e.hp<=0:return
	e.chrono_break_fx=maxf(0.0,float(e.get("chrono_break_fx",0.0))-dt)
	e.chrono_lock_fx=maxf(0.0,float(e.get("chrono_lock_fx",0.0))-dt)
	e.chrono_recover=maxf(0.0,e.chrono_recover-dt)
	if e.chrono_charge>0:
		if e.chrono_sources.size()>=3:
			e.chrono_charge=0.0;e.chrono_recover=1.2
			chronolocks_broken+=1
			e.chrono_break_fx=.65
			boss_notice="Time lock interrupted!"
			add_fx(point(e),point(e),Color("#fff5cd"),"skill",0.5,2.4)
		else:
			e.chrono_charge=maxf(0.0,e.chrono_charge-dt)
			if e.chrono_charge<=0:
				for t in towers:
					if Vector2(t.cell).distance_to(point(e))<=2.4:t.time_lock=maxf(t.time_lock,2.2)
				e.chrono_recover=1.2
				e.chrono_lock_fx=.75
				boss_notice="Nearby guardians locked for 2.2s!"
				add_fx(point(e),point(e),Color("#ffd191"),"skill",0.7,2.4)
	elif e.chrono_recover<=0 and e.boss_phase<2 and e.hp<=e.max_hp*(0.65 if e.boss_phase==0 else 0.30):
		e.boss_phase+=1;e.chrono_charge=2.8;e.chrono_sources=[]
		boss_notice="Hit with three different guardians!"
		add_fx(point(e),point(e),Color("#ffd191"),"skill",0.7,2.4)
func update_archivist(e:Dictionary,dt:float)->void:
	if e.hp<=0:return
	e.study_recover=maxf(0.0,e.study_recover-dt)
	if e.study_charge>0:
		if e.study_hits>=2:
			e.study_charge=0.0;e.study_recover=1.2
			archive_seals_broken+=1
			boss_notice="Archive seal broken!"
			add_fx(point(e),point(e),Color("#f3edff"),"skill",0.5,1.7)
		else:
			e.study_charge=maxf(0.0,e.study_charge-dt)
			if e.study_charge<=0:
				hero_seal_time=maxf(hero_seal_time,4.0)
				e.study_recover=1.2
				boss_notice="Hero skill recovery sealed for 4s!"
				add_fx(point(e),point(e),Color("#cfd4ff"),"skill",0.65,1.7)
	elif e.study_recover<=0 and e.boss_phase<2 and e.hp<=e.max_hp*(0.65 if e.boss_phase==0 else 0.30):
		e.boss_phase+=1;e.study_charge=3.2;e.study_hits=0
		boss_notice="Move hero close for two normal hits!"
		add_fx(point(e),point(e),Color("#cfd4ff"),"skill",0.65,1.7)
func update_monarch(e:Dictionary,dt:float)->void:
	if e.hp<=0:return
	e.crystal_recover=maxf(0.0,e.crystal_recover-dt)
	if e.crystal_charge>0:
		if e.shield<=0:
			e.crystal_charge=0.0;e.crystal_recover=1.2
			crystal_wards_broken+=1
			boss_notice="Crystal ward shattered!"
			add_fx(point(e),point(e),Color("#ddfff4"),"skill",0.5,1.6)
		else:
			e.crystal_charge=maxf(0.0,e.crystal_charge-dt)
			if e.crystal_charge<=0:
				e.shield=0.0;e.crystal_recover=1.2
				for offset in [0.30,0.70]:
					spawn("lattice",e.lane)
					enemies.back().progress=maxf(0.0,e.progress-offset)
				boss_notice="Crystal ward released! Two Lattice Sentinels"
				add_fx(point(e),point(e),Color("#a9fff1"),"skill",0.65,1.6)
	elif e.crystal_recover<=0 and e.boss_phase<2 and e.hp<=e.max_hp*(0.65 if e.boss_phase==0 else 0.30):
		e.boss_phase+=1;e.crystal_charge=3.4
		e.shield=roundf(e.max_hp*0.12);e.max_shield=e.shield
		boss_notice="Break the crystal shield!"
		add_fx(point(e),point(e),Color("#a9fff1"),"skill",0.65,1.6)
func update_rime_dragon(e:Dictionary,dt:float)->void:
	if e.hp<=0:return
	e.dragon_recover=maxf(0.0,e.dragon_recover-dt)
	if e.dragon_charge>0:
		if e.burn>0:
			e.dragon_charge=0.0;e.dragon_recover=1.2
			rime_breaths_broken+=1
			boss_notice="Rime breath interrupted by fire!"
			add_fx(point(e),point(e),Color("#ffbd8c"),"skill",0.5,1.8)
		else:
			e.dragon_charge=maxf(0.0,e.dragon_charge-dt)
			if e.dragon_charge<=0:
				var affected_points:=PackedVector2Array()
				var affected_total:=0
				for ally in enemies:
					if ally.hp<=0 or ally.type in BOSS_TYPES or ally.burn>0 or point(ally).distance_to(point(e))>2.2:continue
					ally.dragon_frost=maxf(ally.dragon_frost,4.0)
					affected_total+=1
					if affected_points.size()<8:affected_points.append(point(ally))
				e.dragon_recover=1.2
				boss_notice="Rime breath released! Burn escorts to expose them."
				add_fx(point(e),point(e),Color("#b9deff"),"dragon_breath",0.65,2.2)
				attack_fx[-1]["affected_total"]=affected_total
				attack_fx[-1]["affected_points"]=affected_points
	elif e.dragon_recover<=0 and e.boss_phase<2 and e.hp<=e.max_hp*(0.65 if e.boss_phase==0 else 0.30):
		e.boss_phase+=1;e.dragon_charge=3.0
		boss_notice="Ignite the Dragon!"
		add_fx(point(e),point(e),Color("#b9deff"),"skill",0.65,2.2)
# The Opal Sphinx reads a riddle twice. A real Moon Etcher mark or
# targeted hero skill breaks the ritual; otherwise it raises a ward.
func break_sphinx_riddle(e:Dictionary)->void:
	if e.type!="sphinx" or e.sphinx_charge<=0:return
	e.sphinx_charge=0.0;e.sphinx_recover=1.2
	sphinx_rituals_broken+=1
	boss_notice="Opal Riddle broken!"
	add_fx(point(e),point(e),Color("#ead7ff"),"sphinx_riddle_break",0.45,1.5)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SPHINX_RIDDLE_BROKEN ",e.id)
func update_sphinx(e:Dictionary,dt:float)->void:
	if e.hp<=0:return
	e.sphinx_recover=maxf(0.0,e.sphinx_recover-dt)
	if e.sphinx_charge>0:
		if e.etcher_time>0:
			break_sphinx_riddle(e)
			return
		e.sphinx_charge=maxf(0.0,e.sphinx_charge-dt)
		if e.sphinx_charge<=0:
			var ward:=maxf(1.0,roundf(e.max_hp*0.12))
			var shield_before:float=float(e.shield)
			e.shield=maxf(e.shield,ward)
			e.max_shield=maxf(e.max_shield,e.shield)
			e.sphinx_recover=1.2
			sphinx_wards_raised+=1
			boss_notice="Opal Riddle completed • ward raised"
			add_fx(point(e),point(e),Color("#d3c0ff"),"sphinx_ward_raise",0.50,1.5)
			attack_fx[-1]["shield_gain"]=maxf(0.0,float(e.shield)-shield_before)
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SPHINX_WARD ",e.id," ",roundi(e.shield))
	elif e.sphinx_recover<=0 and e.boss_phase<2 and e.hp<=e.max_hp*(0.68 if e.boss_phase==0 else 0.32):
		e.boss_phase+=1;e.sphinx_charge=2.6
		boss_notice="Interrupt Opal Riddle • Moon Etcher or hero skill"
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SPHINX_RIDDLE ",e.id," ",e.boss_phase)
func oracle_seal_name(e:Dictionary)->String:
	return ["PRISM WARD","TIME REFRACTION","PRISM SURGE"][clampi(int(e.boss_phase)-1,0,2)]
func break_oracle_seal(e:Dictionary)->void:
	if e.type!="prismoracle" or e.oracle_charge<=0:return
	e.oracle_charge=0.0;e.oracle_recover=1.2
	oracle_seals_broken+=1
	boss_notice="Oracle seal interrupted!"
	add_fx(point(e),point(e),Color("#ebd6ff"),"skill",0.55,1.6)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ORACLE_SEAL_BROKEN ",e.id," ",e.boss_phase)
func resolve_oracle_seal(e:Dictionary)->void:
	oracle_seals_released+=1
	e.oracle_recover=1.2
	match int(e.boss_phase):
		1:
			var ward:=maxf(1.0,roundf(e.max_hp*0.10))
			e.shield=maxf(e.shield,ward);e.max_shield=maxf(e.max_shield,e.shield)
			boss_notice="Prism Ward raised"
		2:
			var nearby:Array[Dictionary]=[]
			for t in towers:
				var distance:=Vector2(t.cell).distance_to(point(e))
				if distance<=2.6:nearby.append({"tower":t,"distance":distance,"id":int(t.id)})
			nearby.sort_custom(func(a,b):return a.id<b.id if is_equal_approx(a.distance,b.distance) else a.distance<b.distance)
			for i in range(mini(2,nearby.size())):
				var t:Dictionary=nearby[i].tower
				t.time_lock=maxf(t.time_lock,2.8)
			boss_notice="Time Refraction • nearby guardians locked"
		3:
			e.oracle_surge=2.7
			for ally in enemies:
				if ally.hp>0 and ally.type not in BOSS_TYPES and point(ally).distance_to(point(e))<=2.4:
					ally.courier_haste=maxf(ally.courier_haste,3.0)
			boss_notice="Prism Surge • stop the final assault"
	add_fx(point(e),point(e),Color("#e5bbfa"),"skill",0.60,2.4)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ORACLE_SEAL_RELEASED ",e.id," ",e.boss_phase)
func update_oracle(e:Dictionary,dt:float)->void:
	if e.hp<=0:return
	e.oracle_surge=maxf(0.0,e.oracle_surge-dt)
	e.oracle_recover=maxf(0.0,e.oracle_recover-dt)
	if e.oracle_charge>0:
		if e.oracle_sources.size()>=int(e.boss_phase)+1:
			break_oracle_seal(e)
			return
		e.oracle_charge=maxf(0.0,e.oracle_charge-dt)
		if e.oracle_charge<=0:resolve_oracle_seal(e)
	elif e.oracle_recover<=0 and e.boss_phase<3 and e.hp<=e.max_hp*[0.75,0.50,0.25][e.boss_phase]:
		e.boss_phase+=1;e.oracle_charge=2.8;e.oracle_sources.clear()
		boss_notice="%s • %d guardians or hero skill" % [oracle_seal_name(e),int(e.boss_phase)+1]
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ORACLE_SEAL ",e.id," ",e.boss_phase)
func update_boss(e:Dictionary,dt:float)->void:
	if e.hp<=0:return
	if e.type=="sphinx":
		update_sphinx(e,dt)
		return
	if e.type=="prismoracle":
		update_oracle(e,dt)
		return
	if e.type=="rimedragon":
		update_rime_dragon(e,dt)
		return
	if e.type=="monarch":
		update_monarch(e,dt)
		return
	if e.type=="archivist":
		update_archivist(e,dt)
		return
	if e.type=="chronarch":
		update_chronarch(e,dt)
		return
	if e.type=="matriarch":
		update_astral(e,dt)
		return
	if e.type=="regent":
		update_mist(e,dt)
		return
	if e.type=="empress":
		e.mirror_manifest_time=maxf(0.0,float(e.get("mirror_manifest_time",0.0))-dt)
		if e.boss_phase==0 and e.hp<=e.max_hp*0.60:
			e.boss_phase=1
			e.mirror_manifest_time=MIRROR_MANIFEST_TIME
			for offset in [0.18,0.43]:
				spawn("reflection",e.lane)
				var reflection:Dictionary=enemies.back()
				reflection.progress=minf(float(enemy_route(e).size()-1)-0.01,e.progress+offset)
				reflection.mirror_owner=e.id
			boss_notice="Defeat the Crown Reflections!"
			add_fx(point(e),point(e),Color("#aaf5ff"),"skill",0.65,1.5)
		elif e.boss_phase==1 and mirror_guards(e).is_empty():
			e.boss_phase=2
			e.mirror_manifest_time=0.0
			boss_notice="Reflection ward broken!"
			add_fx(point(e),point(e),Color("#b8f9ff"),"mirror_ward_break",.56,1.5)
		return
	if e.type=="sovereign":
		update_jade(e,dt)
		return
	if e.type=="tempest":
		update_tempest(e,dt)
		return
	if e.type!="boss":return
	if e.boss_phase==0 and e.hp<e.max_hp*0.5:
		e.boss_phase=1
		e.shield+=roundf(e.max_hp*0.12)
		boss_notice="Enraged"
	if e.eclipse_charge>0:
		e.eclipse_charge=maxf(0.0,e.eclipse_charge-dt)
		if e.eclipse_charge<=0:
			e.shield+=roundf(e.max_hp*0.10)
			boss_notice="Ward restored"
	if e.boss_phase==1 and e.hp<e.max_hp*0.22:
		e.boss_phase=2
		e.eclipse_charge=3.0
		e.shield+=roundf(e.max_hp*0.08)
		boss_notice="Interrupt with hero skill"
func update_shell(e:Dictionary,dt:float)->void:
	e.repair_block=maxf(0.0,e.repair_block-dt)
	if e.type!="scarab" or e.hp<=0:return
	e.shell_delay=maxf(0.0,e.shell_delay-dt)
	if e.shell_delay<=0 and e.burn<=0 and e.repair_block<=0:
		e.shield=minf(e.max_shield,e.shield+e.max_shield*0.25*dt)
func hound_surging(e:Dictionary)->bool:
	return e.type=="hound" and e.hp>0 and e.hp<=e.max_hp*0.5 and e.slow<=0 and e.freeze<=0
func hourglass_charging(e:Dictionary)->bool:
	return e.type=="hourglass" and e.hp>0 and e.hour_dash<=0 and e.hour_cycle>=3.2 and e.slow<=0 and e.freeze<=0
func hourglass_surging(e:Dictionary)->bool:
	return e.type=="hourglass" and e.hp>0 and e.hour_dash>0 and e.slow<=0 and e.freeze<=0
# Shared visual state derived solely from the actual dash and slow/freeze.
func hourglass_visual_state(e:Dictionary)->Dictionary:
	if e.type!="hourglass" or e.hp<=0.0:return {}
	if hourglass_surging(e):return {"phase":"surge","remaining":float(e.hour_dash)}
	if hourglass_charging(e):return {"phase":"charge","remaining":maxf(0.0,4.0-float(e.hour_cycle))}
	if e.slow>0.0 or e.freeze>0.0:return {"phase":"slowed","remaining":maxf(float(e.slow),float(e.freeze))}
	return {"phase":"idle","remaining":0.0}
func stop_hourglass(e:Dictionary)->void:
	e.hour_dash=0.0
	if not e.hour_counted:
		e.hour_counted=true
		hourglass_stopped+=1
	add_fx(point(e),point(e),Color("#9bd7ef"),"skill",0.35,0.55)
func update_hourglass(e:Dictionary,dt:float)->void:
	if e.type!="hourglass" or e.hp<=0:return
	if e.hour_dash>0:
		if e.slow>0 or e.freeze>0:stop_hourglass(e)
		else:e.hour_dash=maxf(0.0,e.hour_dash-dt)
	else:
		e.hour_cycle+=dt
		if e.hour_cycle>=4.0-0.000001:
			e.hour_cycle=0.0
			if e.slow>0 or e.freeze>0:stop_hourglass(e)
			else:e.hour_dash=1.1
func courier_defeat_pulse(e:Dictionary)->void:
	if e.type!="courier" or e.hp>0 or e.slow>0 or e.freeze>0:return
	var origin:=point(e)
	var affected:=false
	for ally in enemies:
		if ally.hp<=0 or ally.type=="courier" or ally.type in BOSS_TYPES or point(ally).distance_to(origin)>1.5:continue
		ally.courier_haste=maxf(ally.courier_haste,2.4)
		affected=true
	if affected:add_fx(origin,origin,Color("#8cf1e7"),"heal",0.5,1.5)
func update_glass_mender(e:Dictionary,dt:float)->void:
	if e.type!="glassmender" or e.hp<=0 or e.freeze>0 or e.silence>0:return
	e.glass_cd-=dt
	if e.glass_cd>0:return
	e.glass_cd=2.4
	var origin:=point(e)
	var repaired:=false
	for ally in enemies:
		if is_same(ally,e) or ally.hp<=0 or ally.type in BOSS_TYPES or ally.max_shield<=0 or ally.shield>=ally.max_shield or ally.repair_block>0 or point(ally).distance_to(origin)>1.6:continue
		ally.shield=minf(ally.max_shield,ally.shield+maxf(1.0,roundf(ally.max_shield*0.2)))
		repaired=true
	if repaired:add_fx(origin,origin,Color("#a9e4bc"),"heal",0.45,1.6)
func update_shaman(e:Dictionary,dt:float)->void:
	if e.type!="healer" or e.hp<=0:return
	e.heal_cd-=dt
	if e.heal_cd>0:return
	e.heal_cd=2.3
	var origin:=point(e)
	var restored:=false
	for other in enemies:
		if is_same(other,e) or other.hp<=0 or point(other).distance_to(origin)>=1.45:continue
		var before:float=other.hp
		other.hp=minf(other.max_hp,other.hp+roundf(other.max_hp*0.08))
		restored=restored or other.hp>before
	if restored:add_fx(origin,origin,Color("#abf4a4"),"heal",0.4,1.45)
func update_null_scribe(e:Dictionary,dt:float)->void:
	if e.type!="nullscribe" or e.hp<=0:return
	e.null_pulse=maxf(0.0,e.null_pulse-dt)
	# Presentation only, started exclusively by a genuine successful cleanse.
	e.null_visual=maxf(0.0,float(e.get("null_visual",0.0))-dt)
	if e.null_visual<=0:e.null_cleanse_count=0
	if e.freeze>0 or e.silence>0:return
	e.null_cd-=dt
	if e.null_cd>0:return
	e.null_cd=2.2
	var origin:=point(e)
	var removed:=0
	for ally in enemies:
		if is_same(ally,e) or ally.hp<=0 or ally.type in BOSS_TYPES or point(ally).distance_to(origin)>1.6:continue
		if ally.storm_mark>0 or ally.harp_time>0 or ally.quill_time>0 or ally.etcher_time>0:
			ally.storm_mark=0.0;ally.harp_time=0.0;ally.quill_time=0.0;ally.etcher_time=0.0
			removed+=1
	if removed>0:
		e.null_pulse=0.5
		e.null_visual=1.2;e.null_cleanse_count=removed
		add_fx(origin,origin,Color("#b7c7f7"),"skill",0.45,1.6)
func start_blade_strike(t:Dictionary,e:Dictionary,damage:float)->void:
	var duration:=minf(0.38,guardian_interval(t))
	blade_strikes[t.id]={"source":t.duplicate(true),"enemy_id":e.id,"target":point(e),"elapsed":0.0,"duration":duration,"damage":damage,"hit":false}
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_BLADE_WINDUP ",t.id)
func blade_frame(id:int)->int:
	if not blade_strikes.has(id):return -1
	var strike:Dictionary=blade_strikes[id]
	return mini(3,floori(4.0*float(strike.elapsed)/float(strike.duration)))
func update_blade_strikes(dt:float)->void:
	for id in blade_strikes.keys():
		var strike:Dictionary=blade_strikes[id]
		var live_tower:=tower_at(Vector2i(strike.source.cell))
		if live_tower.is_empty() or live_tower.id!=id or live_tower.time_lock>0:
			blade_strikes.erase(id);continue
		strike.elapsed+=dt
		if not strike.hit and strike.elapsed>=float(strike.duration)*0.35:
			strike.hit=true
			for e in enemies:
				if e.id!=strike.enemy_id or e.hp<=0:continue
				strike.target=point(e)
				if point(e).distance_to(Vector2(live_tower.cell))<=guardian_range(live_tower)+0.20:
					tower_hit(strike.source,e,strike.damage)
					add_fx(Vector2(live_tower.cell),point(e),Color("#ffbd72"),"sword_impact",0.20,0.45)
					if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_BLADE_IMPACT ",id," ",e.id)
				break
		if strike.elapsed>=strike.duration:blade_strikes.erase(id)
func start_archer_draw(t:Dictionary,e:Dictionary,damage:float)->void:
	archer_draws[t.id]={"source":t.duplicate(true),"enemy_id":e.id,"target":point(e),"elapsed":0.0,"damage":damage,"released":false,"duration":0.36 if t.type in ["frost","flame"] else ARCHER_DRAW_TIME,"release":0.18 if t.type in ["frost","flame"] else ARCHER_RELEASE_TIME}
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_EMBER_CAST " if t.type=="flame" else ("SS_NATIVE_FROST_CAST " if t.type=="frost" else "SS_NATIVE_ARCHER_DRAW "),t.id)
func archer_frame(id:int)->int:
	if not archer_draws.has(id):return -1
	return mini(3,floori(float(archer_draws[id].elapsed)/(float(archer_draws[id].duration)/4.0)))
func update_archer_draws(dt:float)->void:
	for id in archer_draws.keys():
		var draw:Dictionary=archer_draws[id]
		var live_tower:=tower_at(Vector2i(draw.source.cell))
		if live_tower.is_empty() or live_tower.id!=id:
			archer_draws.erase(id);continue
		draw.elapsed+=dt
		if not draw.released and draw.elapsed>=draw.release:
			draw.released=true
			for e in enemies:
				if e.id==draw.enemy_id and e.hp>0:
					draw.target=point(e)
					launch_arrow(draw.source,e,draw.damage)
					break
		if draw.elapsed>=draw.duration:archer_draws.erase(id)
func launch_arrow(t:Dictionary,e:Dictionary,damage:float)->void:
	var origin:=Vector2(t.cell)
	var target:=point(e)
	var duration:=clampf(origin.distance_to(target)/10.0,0.10,0.22) if t.type in ["frost","flame"] else clampf(origin.distance_to(target)/7.0,0.18,0.42)
	arrows.append({"origin":origin,"target":target,"position":origin,"previous":origin,"trace":PackedVector2Array([origin]),"enemy_id":e.id,"source":t.duplicate(true),"damage":damage,"duration":duration,"time":duration})
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_EMBER_BOLT_LAUNCHED " if t.type=="flame" else ("SS_NATIVE_FROST_BOLT_LAUNCHED " if t.type=="frost" else "SS_NATIVE_ARROW_LAUNCHED "),t.id," ",e.id)
func record_projectile_trace(projectile:Dictionary)->void:
	var trace:PackedVector2Array=projectile.get("trace",PackedVector2Array([projectile.previous]))
	if trace.is_empty() or not trace[-1].is_equal_approx(projectile.position):trace.append(projectile.position)
	if trace.size()>4:trace=trace.slice(trace.size()-4)
	projectile.trace=trace
func update_arrows(dt:float)->void:
	for i in range(arrows.size()-1,-1,-1):
		var arrow:=arrows[i]
		var target:Dictionary={}
		for e in enemies:
			if e.id==arrow.enemy_id and e.hp>0:
				target=e;break
		if not target.is_empty():arrow.target=point(target)
		arrow.time=maxf(0.0,arrow.time-dt)
		arrow.previous=arrow.position
		arrow.position=Vector2(arrow.origin).lerp(Vector2(arrow.target),1.0-float(arrow.time)/float(arrow.duration))
		record_projectile_trace(arrow)
		if arrow.time<=0.000001:
			if not target.is_empty():tower_hit(arrow.source,target,arrow.damage)
			var frost:bool=arrow.source.type=="frost"
			var flame:bool=arrow.source.type=="flame"
			var moon:bool=arrow.source.type=="spirit" and guardian_skin_id=="moon"
			add_fx(arrow.target,arrow.target,Color("#ffaf59") if flame else (Color("#9de9ff") if frost else (Color("#b6dfff") if moon else Color("#ffc6e1"))),"ember_impact" if flame else ("frost_impact" if frost else "arrow_impact"),0.24,0.28)
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_EMBER_BOLT_IMPACT " if flame else ("SS_NATIVE_FROST_BOLT_IMPACT " if frost else "SS_NATIVE_ARROW_IMPACT "),arrow.enemy_id," ",not target.is_empty())
			arrows.remove_at(i)
func normal_hero_target()->Dictionary:
	var target:Dictionary={}
	for e in enemies:
		if float(e.hp)>0.0 and point(e).distance_to(hero_cell)<=float(hero.range) and (target.is_empty() or threat_progress(e)>threat_progress(target)):
			target=e
	return target
func ren_strike_fx()->Dictionary:
	for i in range(attack_fx.size()-1,-1,-1):
		var fx:Dictionary=attack_fx[i]
		if fx.kind=="ren_impact" and fx.origin==hero_cell:return fx
	return {}
func ren_pose()->int:
	if hero_id!="ren":return 0
	var fx:=ren_strike_fx()
	if not fx.is_empty():return 2 if fx.time>0.15 else 3
	if phase=="wave" and hero_attack_cd>0.0 and hero_attack_cd<=0.22 and not normal_hero_target().is_empty():return 1
	return 0
func ren_facing()->float:
	var fx:=ren_strike_fx()
	if not fx.is_empty():return -1.0 if fx.target.x<hero_cell.x else 1.0
	var target:=normal_hero_target()
	return -1.0 if not target.is_empty() and point(target).x<hero_cell.x else 1.0
func sora_strike_fx()->Dictionary:
	for i in range(attack_fx.size()-1,-1,-1):
		var fx:Dictionary=attack_fx[i]
		if fx.kind=="sora_impact" and fx.origin==hero_cell:return fx
	return {}
func sora_pose()->int:
	if hero_id!="sora":return 0
	var fx:=sora_strike_fx()
	if not fx.is_empty():return 2 if fx.time>0.15 else 3
	if phase=="wave" and hero_attack_cd>0.0 and hero_attack_cd<=0.22 and not normal_hero_target().is_empty():return 1
	return 0
func sora_facing()->float:
	var fx:=sora_strike_fx()
	if not fx.is_empty():return -1.0 if fx.target.x<hero_cell.x else 1.0
	var target:=normal_hero_target()
	return -1.0 if not target.is_empty() and point(target).x<hero_cell.x else 1.0
func aiko_strike_fx()->Dictionary:
	for i in range(attack_fx.size()-1,-1,-1):
		var fx:Dictionary=attack_fx[i]
		if fx.kind=="aiko_impact" and fx.origin==hero_cell:return fx
	return {}
func aiko_pose()->int:
	if hero_id!="aiko":return 0
	var fx:=aiko_strike_fx()
	if not fx.is_empty():return 2 if fx.time>0.15 else 3
	if phase=="wave" and hero_attack_cd>0.0 and hero_attack_cd<=0.22 and not normal_hero_target().is_empty():return 1
	return 0
func aiko_facing()->float:
	var fx:=aiko_strike_fx()
	if not fx.is_empty():return -1.0 if fx.target.x<hero_cell.x else 1.0
	var target:=normal_hero_target()
	return -1.0 if not target.is_empty() and point(target).x<hero_cell.x else 1.0
func mira_strike_fx()->Dictionary:
	for i in range(attack_fx.size()-1,-1,-1):
		var fx:Dictionary=attack_fx[i]
		if fx.kind=="mira_impact" and fx.origin==hero_cell:return fx
	return {}
func mira_pose()->int:
	if hero_id!="mira":return 0
	var fx:=mira_strike_fx()
	if not fx.is_empty():return 2 if fx.time>0.15 else 3
	if phase=="wave" and hero_attack_cd>0.0 and hero_attack_cd<=0.22 and not normal_hero_target().is_empty():return 1
	return 0
func mira_facing()->float:
	var fx:=mira_strike_fx()
	if not fx.is_empty():return -1.0 if fx.target.x<hero_cell.x else 1.0
	var target:=normal_hero_target()
	return -1.0 if not target.is_empty() and point(target).x<hero_cell.x else 1.0
func hana_strike_fx()->Dictionary:
	for i in range(attack_fx.size()-1,-1,-1):
		var fx:Dictionary=attack_fx[i]
		if fx.kind=="hana_impact" and fx.origin==hero_cell:return fx
	return {}
func hana_pose()->int:
	if hero_id!="hana":return 0
	var fx:=hana_strike_fx()
	if not fx.is_empty():return 2 if fx.time>0.15 else 3
	if phase=="wave" and hero_attack_cd>0.0 and hero_attack_cd<=0.22 and not normal_hero_target().is_empty():return 1
	return 0
func hana_facing()->float:
	var fx:=hana_strike_fx()
	if not fx.is_empty():return -1.0 if fx.target.x<hero_cell.x else 1.0
	var target:=normal_hero_target()
	return -1.0 if not target.is_empty() and point(target).x<hero_cell.x else 1.0
func hero_normal_hit(target:Dictionary,kind:String="hero")->void:
	var normal_damage:=float(hero.damage)
	if target.quill_time>0:
		normal_damage*=1.4;target.quill_time=0.0
	var before:float=target.hp+target.shield
	hit(target,normal_damage)
	if target.type=="archivist" and target.study_charge>0 and target.hp+target.shield<before:target.study_hits+=1
	if ink_veiled(target) and target.hp+target.shield<before:
		target.ink_hits+=1
		if target.ink_hits==2:
			ink_veils_broken+=1
			target.ink_break_visual=0.9
			add_fx(point(target),point(target),Color("#e5d8ff"),"skill",0.45,0.7)
	if hero_id=="ren" and kind=="hero":
		add_fx(hero_cell,point(target),Color("#c29aff"),"ren_impact",0.28,0.55)
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_REN_IMPACT ",target.id)
	elif hero_id=="sora" and kind=="hero":
		add_fx(hero_cell,point(target),Color("#a7e8cb"),"sora_impact",0.28,0.55)
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SORA_IMPACT ",target.id)
	elif hero_id=="aiko" and kind=="hero":
		add_fx(hero_cell,point(target),Color("#ffdda1"),"aiko_impact",0.28,0.55)
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_AIKO_IMPACT ",target.id)
	elif hero_id=="mira" and kind=="hero":
		add_fx(hero_cell,point(target),Color("#a5eaff"),"mira_impact",0.28,0.55)
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_MIRA_IMPACT ",target.id)
	elif hero_id=="hana" and kind=="hero":
		add_fx(hero_cell,point(target),Color("#cafaac"),"hana_impact",0.28,0.55)
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_HANA_IMPACT ",target.id)
	else:add_fx(hero_cell,point(target),Color(str(hero.color)),kind,0.22,0.55)
func start_hero_swing(target:Dictionary)->void:
	hero_swing={"enemy_id":target.id,"origin":hero_cell,"target":point(target),"elapsed":0.0,"hit":false}
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_ICE_WINDUP " if hero_id=="yuki" else "SS_NATIVE_SWORD_WINDUP ",target.id)
func swing_frame()->int:
	if hero_swing.is_empty():return -1
	return mini(3,floori(float(hero_swing.elapsed)/(HERO_SWING_TIME/4.0)))
func launch_ice_shard(target:Dictionary)->void:
	var origin:=hero_cell
	var destination:=point(target)
	var duration:=clampf(origin.distance_to(destination)/8.0,0.16,0.34)
	ice_shards.append({"origin":origin,"target":destination,"position":origin,"previous":origin,"trace":PackedVector2Array([origin]),"enemy_id":target.id,"duration":duration,"time":duration})
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ICE_LAUNCHED ",target.id)
func update_ice_shards(dt:float)->void:
	for i in range(ice_shards.size()-1,-1,-1):
		var shard:=ice_shards[i]
		var target:Dictionary={}
		for e in enemies:
			if e.id==shard.enemy_id and e.hp>0:
				target=e;break
		if not target.is_empty():shard.target=point(target)
		shard.time=maxf(0.0,shard.time-dt)
		shard.previous=shard.position
		shard.position=Vector2(shard.origin).lerp(Vector2(shard.target),1.0-float(shard.time)/float(shard.duration))
		record_projectile_trace(shard)
		if shard.time<=0.000001:
			if not target.is_empty():hero_normal_hit(target,"ice_impact")
			else:add_fx(shard.target,shard.target,Color("#9de9ff"),"ice_impact",0.22,0.55)
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ICE_IMPACT ",shard.enemy_id," ",not target.is_empty())
			ice_shards.remove_at(i)
func update_hero_swing(dt:float)->void:
	if hero_swing.is_empty():return
	if hero_cell!=hero_swing.origin:
		hero_swing.clear()
		return
	hero_swing.elapsed+=dt
	if not hero_swing.hit and hero_swing.elapsed>=(0.24 if hero_id=="yuki" else HERO_IMPACT_TIME):
		hero_swing.hit=true
		for e in enemies:
			if e.id!=hero_swing.enemy_id or e.hp<=0:continue
			hero_swing.target=point(e)
			if point(e).distance_to(hero_cell)<=float(hero.range)+0.35:
				if hero_id=="yuki":launch_ice_shard(e)
				else:
					hero_normal_hit(e,"sword_impact")
					if OS.is_debug_build() and OS.has_feature("android"):
						print("SS_NATIVE_SWORD_IMPACT ",e.id)
						print("SS_NATIVE_SWORD_SIM_TIME ",e.id," ",elapsed)
			break
	if hero_swing.elapsed>=HERO_SWING_TIME:hero_swing.clear()
func update_bell_echoes(dt:float)->void:
	for i in range(bell_echoes.size()-1,-1,-1):
		var echo:=bell_echoes[i]
		echo.time-=dt
		if echo.time>0.000001:continue
		for enemy in enemies:
			if enemy.hp<=0 or point(enemy).distance_to(echo.target)>echo.radius:continue
			tower_hit({"type":"bell","id":echo.source,"cell":echo.get("source_cell",Vector2i(-1,-1))},enemy,echo.damage)
			if enemy.hp>0:enemy.slow=maxf(enemy.slow,echo.slow)
		add_fx(echo.target,echo.target,Color(str(data.towers.bell.color)),"bell_echo",0.44,echo.radius)
		bell_echoes.remove_at(i)
# The hero pass is a single distinct phase; cooperative custom modes
# can apply that same pass to independent hero contexts before enemy movement.
func advance_hero_cooldowns(dt:float)->void:
	hero_cd=maxf(0.0,hero_cd-dt)
	var sealed:=minf(dt,hero_seal_time)
	hero_seal_time=maxf(0.0,hero_seal_time-dt)
	var free_time:=dt-sealed
	var recovery:=hero_skill_recovery()
	if skill_cd>0 and recovery>0 and not hero_weaver_source().is_empty() and hero_leech_source().is_empty():weaver_recovery_time+=minf(free_time,skill_cd/recovery)
	var skill_before:=skill_cd
	skill_cd=maxf(0.0,skill_cd-free_time*recovery)
	if skill_before>0.0 and skill_cd<=0.0:
		skill_ready_pulse=SKILL_READY_PULSE_TIME
func advance_hero_combat(dt:float)->void:
	update_ice_shards(dt)
	update_hero_swing(dt)
	hero_attack_cd=maxf(0.0,hero_attack_cd-dt)
	if hero_attack_cd<=0.0 and hero_swing.is_empty():
		var target:=normal_hero_target()
		if not target.is_empty():
			if hero_id in ["akira","yuki"]:start_hero_swing(target)
			else:hero_normal_hit(target)
			hero_attack_cd=float(hero.interval)
# Custom battles may schedule a genuine extra guardian action. The
# ordinary campaign/ranked/survival implementation is unchanged.
func advance_custom_guardian_casts(_dt:float)->void:pass
func start_custom_guardian_cast(_tower:Dictionary,_target:Dictionary,_damage:float)->bool:return false
func step(dt: float) -> void:
	tick_fx(dt)
	if phase != "wave":
		return
	elapsed += dt
	var shrine_before:int=lives
	advance_hero_cooldowns(dt)
	spawn_timer -= dt
	while not queue.is_empty() and spawn_timer <= 0.0:
		spawn(str(queue.pop_front()))
		# Only queued wave spawns activate a gate. Boss summons may use
		# spawn() and immediately appear elsewhere; they never pulse it.
		gate_spawn_pulses[int(enemies[-1].lane)]=GATE_SPAWN_PULSE_TIME
		spawn_timer += maxf(0.30,0.84-float(wave)*0.038)
	update_bell_echoes(dt)
	update_arrows(dt)
	update_archer_draws(dt)
	update_blade_strikes(dt)
	advance_custom_guardian_casts(dt)
	reveal_phase_stalkers()
	for t in towers:
		t.weave=maxf(0.0,float(t.weave)-dt)
		if t.time_lock>0:
			t.time_lock=maxf(0.0,t.time_lock-dt)
			continue
		t.cooldown = maxf(0.0,float(t.cooldown)-dt)
		if t.cooldown>0.0:
			continue
		var spec: Dictionary = data.towers[t.type]
		var target:=target_for(t)
		if target.is_empty():
			continue
		var damage := float(spec.damage)*(1.0+0.63*float(t.level-1))
		var impact:=point(target)
		if t.type=="blade":
			start_blade_strike(t,target,damage)
			t.cooldown=guardian_interval(t)
			continue
		if t.type in ["spirit","frost","flame"]:
			start_archer_draw(t,target,damage)
			t.cooldown=guardian_interval(t)
			continue
		if start_custom_guardian_cast(t,target,damage):
			t.cooldown=guardian_interval(t)
			continue
		if t.type=="bell":
			bell_echoes.append({"target":impact,"time":float(spec.echoDelay),"duration":float(spec.echoDelay),"radius":float(spec.echoRadius),"slow":float(spec.echoSlow),"damage":damage,"source":t.id,"source_cell":t.cell})
			add_fx(Vector2(t.cell),impact,Color(str(spec.color)),"shot",0.25)
			t.cooldown=guardian_interval(t)
			continue
		tower_hit(t,target,damage)
		if t.type=="glacier":
			add_fx(Vector2(t.cell),impact,Color(str(spec.color)),"glacier_strike",0.36)
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_GLACIER_STRIKE ",t.id," ",target.id)
		elif t.type=="prism":
			add_fx(Vector2(t.cell),impact,Color(str(spec.color)),"prism_beam",0.30,0.35)
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_PRISM_BEAM ",t.id," ",target.id)
		elif t.type=="exorcist":
			var silenced:bool=target.hp>0 and target.type in SILENCE_SUPPORT_TYPES and target.silence>0
			add_fx(Vector2(t.cell),impact,Color(str(spec.color)),"seal_cast",0.72,0.35 if silenced else 0.0)
			attack_fx[-1]["guardian_id"]=int(t.id)
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SEAL_CAST ",t.id," ",target.id," ",silenced)
		elif t.type=="quill":
			# Damage and mark were already resolved by the actual tower hit.
			# Hold impact/recovery art only; no fake travelling mark on a dead foe.
			var marked:bool=target.hp>0 and target.quill_time>0
			add_fx(Vector2(t.cell),impact,Color(str(spec.color)),"quill_cast",0.72,0.35 if marked else 0.0)
			attack_fx[-1]["guardian_id"]=int(t.id)
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_QUILL_CAST ",t.id," ",target.id," ",marked)
		elif t.type=="etcher":
			add_fx(Vector2(t.cell),impact,Color(str(spec.color)),"etcher_mark",0.30,0.35)
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ETCHER_MARK ",t.id," ",target.id)
		elif t.type=="tide":
			add_fx(Vector2(t.cell),impact,Color(str(spec.color)),"tide_pulse",0.42,float(spec.tideRadius))
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_TIDE_PULSE ",t.id," ",target.id)
		elif t.type=="thunder":
			add_fx(Vector2(t.cell),impact,Color(str(spec.color)),"thunder_cast",0.30,0.0)
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_THUNDER_CAST ",t.id," ",target.id)
		else:add_fx(Vector2(t.cell),impact,Color(str(spec.color)),"area" if t.type in ["nova","tide","phoenix"] else "shot",0.24,1.0 if t.type in ["nova","tide","phoenix"] else 0.0)
		if t.type=="thunder":chain_lightning(t,target,damage)
		if t.type in ["nova","tide","phoenix"]:
			var radius:float=float(spec.get("tideRadius",spec.get("fireRadius",1.05)))
			for e in enemies:
				if not is_same(e,target) and float(e.hp)>0.0 and point(e).distance_to(point(target))<=radius:
					tower_hit(t,e,damage)
		t.cooldown=guardian_interval(t)
	advance_hero_combat(dt)
	# Resolve all periodic damage and death pulses before any movement.
	for e in enemies:
		if e.hp>0 and e.burn>0.0:
			hit(e,float(e.burn_dps)*dt,0.0,false,1.0,true)
			e.burn=maxf(0.0,float(e.burn)-dt)
	for e in enemies:courier_defeat_pulse(e)
	# Resolve the Regent shield pulse before any escort moves.
	for e in enemies:
		e.dragon_frost=maxf(0.0,e.dragon_frost-dt)
	for e in enemies:
		if e.type=="rimedragon":update_rime_dragon(e,dt)
		if e.type=="regent":update_mist(e,dt)
		update_phase_stalker(e,dt)
		update_null_scribe(e,dt)
	reveal_phase_stalkers()
	for i in range(enemies.size()-1,-1,-1):
		var e:=enemies[i]
		var spec: Dictionary = data.enemies[e.type]
		e.flash=maxf(0.0,float(e.flash)-dt)
		if e.type=="ink":e.ink_break_visual=maxf(0.0,float(e.get("ink_break_visual",0.0))-dt)
		e.silence=maxf(0.0,e.silence-dt)
		e.ward_muted=maxf(0.0,e.ward_muted-dt)
		e.harp_time=maxf(0.0,e.harp_time-dt)
		e.quill_time=maxf(0.0,e.quill_time-dt)
		e.etcher_time=maxf(0.0,e.etcher_time-dt)
		if e.type not in ["regent","rimedragon"]:update_boss(e,dt)
		update_shaman(e,dt)
		update_glass_mender(e,dt)
		update_shell(e,dt)
		if e.hp<=0.0:
			if e.type=="husk":
				if not e.charred and e.burn<=0:
					for offset in [0.0,0.32]:
						spawn("splinter",e.lane)
						enemies.back().progress=maxf(0.0,e.progress-offset)
					add_fx(point(e),point(e),Color("#ffc7f0"),"mirror_split",0.45,0.75)
				else:
					husk_splits_prevented+=1
					add_fx(point(e),point(e),Color("#ff9e69"),"mirror_split_prevented",0.45,0.65)
			if e.type=="empress":mirror_defeated+=1
			if e.type=="monarch":monarchs_defeated+=1
			if e.type=="rimedragon":rime_dragons_defeated+=1
			if e.type=="leech":leeches_defeated+=1
			if e.type=="reflection" and e.mirror_owner>=0:reflections_defeated+=1
			add_defeat_fx(e)
			gold+=int(spec.bounty)
			kills+=1
			enemies.remove_at(i)
			continue
		update_hourglass(e,dt)
		var speed := 0.0 if e.freeze>0 else float(spec.speed)*float(difficulty.speed)*(0.6 if e.slow>0 else 1.0)*(1.5 if hound_surging(e) else 1.0)*(1.65 if hourglass_surging(e) else 1.0)*path_speed_multiplier(e)
		e.freeze=maxf(0.0,float(e.freeze)-dt)
		if e.freeze<=0:e.frost_sigil=false
		e.storm_mark=maxf(0.0,float(e.storm_mark)-dt)
		e.ember=maxf(0.0,float(e.ember)-dt)
		e.push_guard=maxf(0.0,float(e.push_guard)-dt)
		e.slow=maxf(0.0,float(e.slow)-dt)
		e.progress+=speed*dt*(3.0 if e.tempest_dash>0 else 1.0)*(0.55 if e.jade_charge>0 or e.sphinx_charge>0 or e.oracle_charge>0 else 1.0)*(1.25 if e.courier_haste>0 else 1.0)*(1.40 if e.oracle_surge>0 else 1.0)
		e.courier_haste=maxf(0.0,e.courier_haste-dt)
		if e.progress>=enemy_route(e).size()-1:
			if e.type=="reflection" and e.mirror_owner>=0:reflections_escaped+=1
			var loss_before:=lives
			lives=maxi(0,lives-int(spec.leak))
			record_shrine_escape(str(e.type),int(e.lane),loss_before-lives)
			enemies.remove_at(i)
	if shrine_before>lives:add_shrine_impact(shrine_before-lives)
	if lives<=0:
		bell_echoes.clear();arrows.clear();hero_swing.clear();archer_draws.clear();ice_shards.clear();blade_strikes.clear()
		phase="lost"
		battle_finished.emit(false)
	elif queue.is_empty() and enemies.is_empty():
		bell_echoes.clear();arrows.clear();hero_swing.clear();archer_draws.clear();ice_shards.clear();blade_strikes.clear()
		if wave>=int(map.waves):
			phase="won"
			battle_finished.emit(true)
		else:
			gold+=wave_clear_reward(wave)
			phase="build"
			wave_complete.emit(wave)
	changed.emit()
