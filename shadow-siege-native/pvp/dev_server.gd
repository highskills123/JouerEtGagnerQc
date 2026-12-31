extends SceneTree
## Run with Godot --headless --path shadow-siege-native --script res://pvp/dev_server.gd -- 9080
var server:SiegeRankedServer
var last_ms:int=0
var accumulator:float=0.0
# Dedicated loopback observer CI may pace the fixed ticks more slowly
# in wall clock, so loaded Android rendering cannot miss the live field.
# Ordinary local server/default simulation is unchanged.
var wall_rate:float=1.0
func _initialize()->void:
	call_deferred("start")
func start()->void:
	Engine.max_fps=60
	var args:=OS.get_cmdline_user_args()
	var chosen:=9080
	if args.size()==1 and args[0].is_valid_int():chosen=int(args[0])
	elif args.size()==2 and args[0].is_valid_int() and args[1]=="watch-ci-slow":
		chosen=int(args[0]);wall_rate=.5
		print("WATCH_CI_WALL_RATE ",wall_rate)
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
	accumulator+=minf(float(now-last_ms)/1000.0,.25)*wall_rate;last_ms=now
	while accumulator>=1.0/SiegeRankedDuel.TICK_RATE:
		server.advance_tick()
		accumulator-=1.0/SiegeRankedDuel.TICK_RATE
	return false
func _finalize()->void:
	if server:server.stop()
