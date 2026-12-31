extends SceneTree
## Explicit isolated loopback test server. No public deployment or RP.
var server:SiegeVanguardLabServer
var last_ms:int=0
var accumulator:float=0
func _initialize()->void:call_deferred("start")
func start()->void:
	Engine.max_fps=60;var args:=OS.get_cmdline_user_args();var port:=9084;var ranked:=false
	if args.has("--ranked-lab"):ranked=true;args.remove_at(args.find("--ranked-lab"))
	if args.size()>1 or (args.size()==1 and not args[0].is_valid_int()):quit(1);return
	if args.size()==1:port=int(args[0])
	if port<1024 or port>65535:quit(1);return
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeVanguardLabServer.new(data,SiegeRankedLadder.new("user://vanguard-lab-accounts-v1.json"))
	if ranked and not server.enable_competitive_lab():push_error("Cannot load Vanguard competitive ledger");quit(1);return
	if server.start(port)!=OK:push_error("Cannot start Vanguard loopback host");quit(1);return
	print("SHADOW_SIEGE_VANGUARD_LAB_READY ws://127.0.0.1:",server.port()," ranked-capable local lab" if ranked else " unranked")
	last_ms=Time.get_ticks_msec()
func _process(_delta:float)->bool:
	if server==null:return false
	server.poll_network();var now:=Time.get_ticks_msec();accumulator+=minf(float(now-last_ms)/1000.0,.25);last_ms=now
	while accumulator>=1.0/SiegeSharedMatch.TICK_RATE:
		server.advance_tick();accumulator-=1.0/SiegeSharedMatch.TICK_RATE
	return false
func _finalize()->void:
	if server:server.stop()
