extends SceneTree
var server:SiegeRankedServer
var lobby:SiegeRankedLobby
var rival:SiegeRankedClient
var scene
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();lobby.client.poll();rival.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1800)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"Missing actual promotion event")
func qualify(store:SiegeRankedLadder,data:Dictionary,account:String,prefix:String)->int:
	# Isolated test ladder: authentic completed server duel objects only,
	# not fabricated rating fields. Wins against fresh players bring us
	# within one real match of the real 1150 Silver threshold.
	for n in range(30):
		var rating:=int(store.public_profile(account).rating)
		if rating>=1135:return rating
		var other:=store.register(prefix+" %d"%n)
		var duel:=SiegeRankedDuel.new(data);duel.forfeit(1)
		assert(not store.record_match(store.crypto.generate_random_bytes(16).hex_encode(),account,other.id,duel).is_empty())
	return int(store.public_profile(account).rating)
func run()->void:
	scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var data:Dictionary=scene.catalog
	var store:=SiegeRankedLadder.new("user://rank-promotion-ladder.json")
	var a:=store.register("Promotion Player")
	var b:=store.register("Promotion Rival")
	var starting:=qualify(store,data,a.id,"Seed A")
	var rival_start:=qualify(store,data,b.id,"Seed B")
	assert(starting>=1135 and starting<1150 and rival_start>=1135 and rival_start<1150)
	scene.show_ranked_lobby();await process_frame;await process_frame
	lobby=scene.ranked_lobby;lobby.client.identity=a;lobby.client.save_identity()
	server=SiegeRankedServer.new(data,store);assert(server.start(0)==OK)
	lobby.server_port=server.port()
	rival=SiegeRankedClient.new("user://promotion-rival.json");rival.identity=b;rival.save_identity()
	lobby.connect_button.pressed.emit();assert(rival.connect_local(server.port())==OK)
	await until(func():return lobby.client.authenticated and rival.authenticated and lobby.client.ranked_mixed_available)
	assert(lobby.rank_badge_tier=="BRONZE" and lobby.client.profile.rating==starting)
	lobby.mixed_queue_button.pressed.emit();assert(rival.request_queue_mixed());await until(func():return lobby.in_match and not rival.match_id.is_empty(),true)
	lobby.roster.spirit.pressed.emit()
	for cell in [Vector2i(3,2),Vector2i(4,5),Vector2i(6,3),Vector2i(6,4),Vector2i(7,2)]:
		var before:int=lobby.client.state.towers.size()
		var e:=InputEventScreenTouch.new();e.position=lobby.arena.point(Vector2(cell));e.pressed=true;lobby.arena._gui_input(e)
		await until(func():return not lobby.client.pending and lobby.client.state.towers.size()==before+1,true)
	lobby.ready_button.pressed.emit();assert(rival.action("ready"))
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if not lobby.in_match:break
	assert(not lobby.in_match and lobby.last_result.outcome=="VICTORY")
	assert(lobby.client.profile.rating>=1150 and lobby.client.profile.tier=="SILVER")
	assert(lobby.last_result.rank_change=={"from":"BRONZE","to":"SILVER","promoted":true})
	assert(lobby.result_promotion_label.is_visible_in_tree() and lobby.result_promotion_label.text=="PROMOTION • SILVER")
	await process_frame;await process_frame
	print("PROMOTION BOUNDS ",lobby.rank_badge_tier," ",lobby.result_promotion_label.get_global_rect()," viewport ",scene.get_viewport_rect().size," panel ",lobby.result_panel.get_global_rect())
	assert(lobby.rank_badge_tier=="SILVER" and Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.result_promotion_label.get_global_rect()))
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.result_panel.get_global_rect()) and lobby.result_promotion_label.size.y<64 and lobby.result_score_values.size()==3)
	assert(lobby.authoritative_rank_change({"ranked":false,"seat":0,"result":{"previous_tier_a":"BRONZE"}},16).is_empty())
	assert(lobby.authoritative_rank_change({"ranked":true,"seat":0,"result":{}},16).is_empty())
	rival.close();server.stop();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_RANKED_PROMOTION PASS real isolated rated outcomes, native Moonbridge touch victory crosses actual Silver threshold, real server previous tier, visible new crest, no fake promotion from unranked/legacy event")
	quit()
