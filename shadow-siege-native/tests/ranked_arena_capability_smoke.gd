extends SceneTree
class LegacyServer extends SiegeRankedServer:
	func send_to(id:int,payload:Dictionary)->void:
		var compatible:=payload.duplicate()
		compatible.erase("arena_rulesets")
		super.send_to(id,compatible)
var server:SiegeRankedServer
var current:SiegeRankedClient
var legacy:=WebSocketPeer.new()
var events:Array[Dictionary]=[]
func _initialize()->void:call_deferred("run")
func pump()->void:
	server.poll_network()
	if current:current.poll()
	legacy.poll()
	while legacy.get_available_packet_count()>0:
		var value=JSON.parse_string(legacy.get_packet().get_string_from_utf8())
		if value is Dictionary:events.append(value)
	OS.delay_msec(1)
func until(check:Callable)->void:
	for i in range(2000):
		pump()
		if check.call():return
	assert(false,"Missing capability response")
func find_event(kind:String)->Dictionary:
	for i in range(events.size()):
		if events[i].get("event")==kind:return events.pop_at(i)
	return {}
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeRankedServer.new(data,SiegeRankedLadder.new("user://capability-ladder.json"))
	assert(server.start(0)==OK)
	current=SiegeRankedClient.new("user://capability-current.json")
	assert(current.connect_local(server.port())==OK and legacy.connect_to_url("ws://127.0.0.1:%d"%server.port())==OK)
	until(func():return current.connected and legacy.get_ready_state()==WebSocketPeer.STATE_OPEN)
	legacy.send_text(JSON.stringify({"op":"arena_support","ruleset":SiegeRankedDuel.MOONBRIDGE_RULESET}))
	var observed:Dictionary={}
	until(func():var e:=find_event("error");if not e.is_empty():observed.merge(e,true);return not e.is_empty())
	assert(observed.reason=="auth_required")
	legacy.send_text(JSON.stringify({"op":"register","name":"Legacy Client","ruleset":SiegeRankedDuel.RULESET}))
	assert(current.register_player("Current Client"))
	until(func():return current.moonbridge_acknowledged)
	observed.clear()
	until(func():var e:=find_event("registered");if not e.is_empty():observed.merge(e,true);return not e.is_empty())
	var old_id:int=server.peer_for(observed.id);var new_id:int=server.peer_for(current.identity.id)
	assert(old_id>=0 and new_id>=0 and old_id!=new_id)
	assert(server.peer_supports_arena(old_id,SiegeRankedDuel.RULESET) and not server.peer_supports_arena(old_id,SiegeRankedDuel.MOONBRIDGE_RULESET))
	assert(server.peer_supports_arena(new_id,SiegeRankedDuel.MOONBRIDGE_RULESET) and not server.peer_supports_arena(new_id,"invented"))
	legacy.send_text(JSON.stringify({"op":"arena_support","ruleset":"invented"}))
	observed.clear()
	until(func():var e:=find_event("error");if not e.is_empty():observed.merge(e,true);return not e.is_empty())
	assert(observed.reason=="unsupported_arena" and not server.peer_supports_arena(old_id,SiegeRankedDuel.MOONBRIDGE_RULESET))
	# Capability belongs to a connection, not to an account or ladder.
	current.close();assert(not current.moonbridge_supported and not current.moonbridge_acknowledged)
	until(func():return server.peer_for(current.identity.id)<0)
	assert(current.reconnect()==OK)
	until(func():return current.moonbridge_acknowledged)
	assert(server.peer_supports_arena(server.peer_for(current.identity.id),SiegeRankedDuel.MOONBRIDGE_RULESET))
	legacy.close();current.close();server.stop()
	# Real backward-shaped auth responses: a new client must not send an
	# unknown capability command to a server that never advertised it.
	server=LegacyServer.new(data,SiegeRankedLadder.new("user://capability-legacy-server.json"))
	assert(server.start(0)==OK)
	current=SiegeRankedClient.new("user://capability-old-endpoint.json")
	assert(current.connect_local(server.port())==OK)
	until(func():return current.connected)
	assert(current.register_player("Old Server User"));until(func():return current.authenticated)
	for i in range(15):pump()
	assert(not current.moonbridge_supported and not current.moonbridge_acknowledged)
	assert(not server.peer_supports_arena(server.peer_for(current.identity.id),SiegeRankedDuel.MOONBRIDGE_RULESET))
	assert(current.request_ladder());until(func():return not current.standing.is_empty())
	current.close();server.stop()
	print("NATIVE_ARENA_CAPABILITY PASS real opt-in handshake, auth gate, invalid ruleset rejection, per-connection reset/reconnect, compatible legacy client/server wire")
	quit()
