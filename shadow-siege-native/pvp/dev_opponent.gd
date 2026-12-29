extends SceneTree
## CI-only independent local client. No placement or rating fabrication.
var client:SiegeRankedClient
var deadline:int
var queued:bool=false
var ready_sent:bool=false
func _initialize()->void:call_deferred("start")
func start()->void:
	Engine.max_fps=60
	client=SiegeRankedClient.new("user://pvp-ci-opponent.json")
	client.event_received.connect(received)
	deadline=Time.get_ticks_msec()+300000
	if client.connect_local(9080)!=OK:quit(1)
func received(e:Dictionary)->void:
	match str(e.get("event")):
		"connected":client.register_player("CI Opponent")
		"registered":
			client.request_queue();print("PVP_CI_OPPONENT_QUEUED")
		"match_start":
			client.action("ready");ready_sent=true
			print("PVP_CI_OPPONENT_REAL_MATCH ",int(e.state.seat))
		"match_end":
			print("PVP_CI_OPPONENT_REAL_RESULT ",e.result.winner," ",e.result.delta_a," ",e.result.delta_b)
			quit(0)
		"error":
			push_error("CI opponent: "+str(e.reason));quit(1)
func _process(_delta:float)->bool:
	if client:client.poll()
	if deadline>0 and Time.get_ticks_msec()>deadline:push_error("CI opponent timeout");quit(1)
	return false
func _finalize()->void:
	if client:client.close()
