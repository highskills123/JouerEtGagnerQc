extends SceneTree
## CI-only independent local client. No placement or rating fabrication.
var client:SiegeRankedClient
var deadline:int
var queued:bool=false
var ready_sent:bool=false
var friend_mode:bool=false
var moonbridge_mode:bool=false
var mixed_ranked_mode:bool=false
var forge_ranked_mode:bool=false
var clockwork_ranked_mode:bool=false
func _initialize()->void:call_deferred("start")
func start()->void:
	Engine.max_fps=60
	moonbridge_mode="--moonbridge" in OS.get_cmdline_user_args()
	mixed_ranked_mode="--mixed-ranked" in OS.get_cmdline_user_args()
	forge_ranked_mode="--forge-ranked" in OS.get_cmdline_user_args()
	clockwork_ranked_mode="--clockwork-ranked" in OS.get_cmdline_user_args()
	friend_mode=moonbridge_mode or "--friend" in OS.get_cmdline_user_args()
	client=SiegeRankedClient.new("user://pvp-ci-opponent.json")
	client.event_received.connect(received)
	deadline=Time.get_ticks_msec()+300000
	if client.connect_local(9080)!=OK:quit(1)
func received(e:Dictionary)->void:
	match str(e.get("event")):
		"connected":client.register_player("CI Friend" if friend_mode else "CI Opponent")
		"registered":
			if moonbridge_mode or mixed_ranked_mode or forge_ranked_mode or clockwork_ranked_mode:return # wait for the authenticated arena acknowledgement
			if friend_mode:client.create_room()
			else:client.request_queue();print("PVP_CI_OPPONENT_QUEUED")
		"arena_support":
			if moonbridge_mode and client.moonbridge_acknowledged and not queued:
				queued=true
				if not client.create_room(SiegeRankedDuel.MOONBRIDGE_RULESET):quit(1)
			elif clockwork_ranked_mode and client.ranked_clockwork_available and not queued:
				queued=true
				if not client.request_queue_mixed(true,true):quit(1)
				else:print("PVP_CI_OPPONENT_QUEUED")
			elif forge_ranked_mode and client.ranked_forge_available and not queued:
				queued=true
				if not client.request_queue_mixed(true):quit(1)
				else:print("PVP_CI_OPPONENT_QUEUED")
			elif mixed_ranked_mode and client.ranked_mixed_available and not queued:
				queued=true
				if not client.request_queue_mixed():quit(1)
				else:print("PVP_CI_OPPONENT_QUEUED")
		"room_created":print("PVP_CI_FRIEND_ROOM ",e.code)
		"match_start":
			if moonbridge_mode and (e.state.ruleset!=SiegeRankedDuel.MOONBRIDGE_RULESET or bool(e.get("ranked",true))):quit(1);return
			if mixed_ranked_mode and (e.state.ruleset!=SiegeRankedDuel.MOONBRIDGE_RULESET or not bool(e.get("ranked",true))):quit(1);return
			if forge_ranked_mode and (e.state.ruleset!=SiegeRankedDuel.THUNDERFORGE_RULESET or not bool(e.get("ranked",true))):quit(1);return
			if clockwork_ranked_mode and (e.state.ruleset!=SiegeRankedDuel.CLOCKWORK_RULESET or not bool(e.get("ranked",true))):quit(1);return
			client.action("ready");ready_sent=true
			print("PVP_CI_OPPONENT_REAL_MATCH ",int(e.state.seat))
		"match_end":
			print("PVP_CI_OPPONENT_REAL_RESULT ",e.result.winner," ",e.result.delta_a," ",e.result.delta_b)
			if friend_mode and (bool(e.get("ranked",true)) or e.result.delta_a!=0 or e.result.delta_b!=0 or client.profile.rating!=1000):quit(1);return
			quit(0)
		"error":
			push_error("CI opponent: "+str(e.reason));quit(1)
func _process(_delta:float)->bool:
	if client:client.poll()
	if deadline>0 and Time.get_ticks_msec()>deadline:push_error("CI opponent timeout");quit(1)
	return false
func _finalize()->void:
	if client:client.close()
