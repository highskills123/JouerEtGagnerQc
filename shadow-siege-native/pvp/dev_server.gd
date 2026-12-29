extends SceneTree
## Run with Godot --headless --path shadow-siege-native --script res://pvp/dev_server.gd -- 9080
var server:SiegeRankedServer
var last_ms:int=0
var accumulator:float=0.0
func _initialize()->void:
	call_deferred("start")
func start()->void:
	Engine.max_fps=60
	var args:=OS.get_cmdline_user_args()
	var chosen:=9080
	if args.size()==1 and args[0].is_valid_int():chosen=int(args[0])
	if chosen<1024 or chosen>65535:push_error("Invalid local PvP port");quit(1);return
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeRankedServer.new(catalog,SiegeRankedLadder.new())
	var err:=server.start(chosen)
	if err!=OK:push_error("Cannot start local PvP test server: "+str(err));quit(1);return
	print("SHADOW_SIEGE_PVP_DEV_READY ws://127.0.0.1:",server.port())
	last_ms=Time.get_ticks_msec()
func _process(_delta:float)->bool:
	if server==null:return false
	server.poll_network()
	var now:=Time.get_ticks_msec()
	accumulator+=minf(float(now-last_ms)/1000.0,.25);last_ms=now
	while accumulator>=1.0/SiegeRankedDuel.TICK_RATE:
		server.advance_tick()
		accumulator-=1.0/SiegeRankedDuel.TICK_RATE
	return false
func _finalize()->void:
	if server:server.stop()
