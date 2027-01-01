extends SceneTree
## Isolated private local test host; explicit --ranked-lab enables separate Legion ranking. This script
## never binds a public interface or uses the classic ladder database.
var server:SiegeLegionLabServer
var last_ms:int=0
var accumulator:float=0
# Dedicated private Android scenario only; fixed simulation ticks unchanged.
var wall_rate:float=1.0
func _initialize()->void:call_deferred("start")
func start()->void:
	Engine.max_fps=60;var args:=OS.get_cmdline_user_args();var port:=9085;var ranked_lab:=false
	if "--ranked-lab" in args:
		ranked_lab=true;args.remove_at(args.find("--ranked-lab"))
	if "--private-ci-pace" in args:
		if ranked_lab:quit(1);return
		wall_rate=.5;args.remove_at(args.find("--private-ci-pace"))
		print("LEGION_PRIVATE_CI_WALL_RATE ",wall_rate)
	if args.size()>1 or (args.size()==1 and not args[0].is_valid_int()):quit(1);return
	if args.size()==1:port=int(args[0])
	if port<1024 or port>65535:quit(1);return
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeLegionLabServer.new(data,SiegeRankedLadder.new("user://legion-lab-accounts-v1.json"))
	if ranked_lab and not server.enable_local_ranked():push_error("Cannot load Legion rank ledger");quit(1);return
	if server.start(port)!=OK:push_error("Cannot start Legion loopback host");quit(1);return
	print("SHADOW_SIEGE_LEGION_LAB_READY ws://127.0.0.1:",server.port(),(" ranked-capable local lab" if ranked_lab else " private unranked"))
	last_ms=Time.get_ticks_msec()
func _process(_delta:float)->bool:
	if server==null:return false
	server.poll_network();var now:=Time.get_ticks_msec();accumulator+=minf(float(now-last_ms)/1000.0,.25)*wall_rate;last_ms=now
	while accumulator>=1.0/SiegeSharedMatch.TICK_RATE:
		server.advance_tick();accumulator-=1.0/SiegeSharedMatch.TICK_RATE
	return false
func _finalize()->void:
	if server:server.stop()
