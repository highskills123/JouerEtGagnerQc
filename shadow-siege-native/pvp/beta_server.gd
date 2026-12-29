extends SceneTree
## Invite-only private beta backend, still loopback-only. A separately
## authorized TLS reverse proxy must terminate WSS; never expose this port.
var service:SiegeRankedServer
var last_ms:int=0
var accumulator:float=0.0
var next_metrics_ms:int=0
func _initialize()->void:call_deferred("start")
func start()->void:
	Engine.max_fps=60
	var invite:=OS.get_environment("SHADOW_SIEGE_PVP_INVITE")
	var args:=OS.get_cmdline_user_args()
	var port:=9080
	if args.size()==1 and args[0].is_valid_int():port=int(args[0])
	if port<1024 or port>65535 or invite.length()<32 or invite.length()>128:
		push_error("Private beta requires a 32–128 character invite and valid loopback port");quit(1);return
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	service=SiegeRankedServer.new(data,SiegeRankedLadder.new("user://pvp-private-beta-ladder-v2.json"))
	if not service.require_beta_invite(invite) or service.start(port)!=OK:
		push_error("Private beta startup failed");quit(1);return
	print("SHADOW_SIEGE_PRIVATE_BETA_READY loopback only ",service.port())
	last_ms=Time.get_ticks_msec();next_metrics_ms=last_ms+60000
func _process(_delta:float)->bool:
	if service==null:return false
	service.poll_network()
	var now:=Time.get_ticks_msec()
	accumulator+=minf(float(now-last_ms)/1000.0,.25);last_ms=now
	while accumulator>=1.0/SiegeRankedDuel.TICK_RATE:
		service.advance_tick();accumulator-=1.0/SiegeRankedDuel.TICK_RATE
	if now>=next_metrics_ms:
		next_metrics_ms=now+60000
		print("SHADOW_SIEGE_BETA_METRICS ",JSON.stringify(service.private_metrics()))
	return false
func _finalize()->void:
	if service:service.stop()
