extends SceneTree
## Explicit isolated lab only, no public listen address or ranked data.
## godot --headless --path shadow-siege-native --script res://pvp/tower_wars_dev_server.gd -- 9083
var server:SiegeTowerWarsLabServer
var last_ms:int=0
var accumulator:float=0.0
func _initialize()->void:call_deferred("start")
func start()->void:
	Engine.max_fps=60
	var args:=OS.get_cmdline_user_args();var chosen:=9083
	if args.size()>1 or (args.size()==1 and not args[0].is_valid_int()):push_error("Invalid Tower Wars lab port");quit(1);return
	if args.size()==1:chosen=int(args[0])
	if chosen<1024 or chosen>65535:push_error("Invalid Tower Wars lab port");quit(1);return
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeTowerWarsLabServer.new(data,SiegeRankedLadder.new("user://tower-wars-lab-accounts-v1.json"))
	var err:=server.start(chosen)
	if err!=OK:push_error("Cannot start loopback Tower Wars lab: "+str(err));quit(1);return
	print("SHADOW_SIEGE_TOWER_WARS_LAB_READY ws://127.0.0.1:",server.port()," unranked")
	last_ms=Time.get_ticks_msec()
func _process(_delta:float)->bool:
	if server==null:return false
	server.poll_network()
	var now:=Time.get_ticks_msec()
	accumulator+=minf(float(now-last_ms)/1000.0,.25);last_ms=now
	while accumulator>=1.0/SiegeSharedMatch.TICK_RATE:
		server.advance_tick();accumulator-=1.0/SiegeSharedMatch.TICK_RATE
	return false
func _finalize()->void:
	if server:server.stop()
