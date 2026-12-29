class_name SiegeRankedClient
extends RefCounted
## A real network client, no client-side score calculation or simulation.
## Development endpoint is fixed to loopback; public connection disabled.
signal event_received(event:Dictionary)
var ws:WebSocketPeer
var identity:Dictionary={}
var profile:Dictionary={}
var state:Dictionary={}
var match_id:String=""
var connected:bool=false
var authenticated:bool=false
var pending:bool=false
var next_seq:int=0
var status:String="Disconnected"
var last_tick:int=-1
var identity_path:String
func _init(path:String="user://pvp-dev-identity-v1.json")->void:
	identity_path=path
	if FileAccess.file_exists(path):
		var f:=FileAccess.open(path,FileAccess.READ)
		if f and f.get_length()<4096:
			var data=JSON.parse_string(f.get_as_text())
			if data is Dictionary and data.get("id") is String and data.get("token") is String and data.id.length()==32 and data.token.length()==64:identity=data
func connect_local(port:int=9080)->Error:
	if port<1 or port>65535:return ERR_INVALID_PARAMETER
	if ws!=null and ws.get_ready_state()!=WebSocketPeer.STATE_CLOSED:return ERR_BUSY
	ws=WebSocketPeer.new()
	connected=false;authenticated=false;pending=false;status="Connecting to local test server"
	var err:=ws.connect_to_url("ws://127.0.0.1:%d" % port)
	if err!=OK:status="Connection failed"
	return err
func send(payload:Dictionary)->bool:
	return connected and ws.get_ready_state()==WebSocketPeer.STATE_OPEN and ws.send_text(JSON.stringify(payload))==OK
func register_player(name:String)->bool:
	if authenticated:return false
	return send({"op":"register","name":name,"ruleset":SiegeRankedDuel.RULESET})
func authenticate_saved()->bool:
	if identity.is_empty():return false
	return send({"op":"auth","ruleset":SiegeRankedDuel.RULESET,"id":identity.id,"token":identity.token})
func request_queue()->bool:return authenticated and send({"op":"queue"})
func leave_queue()->bool:return authenticated and send({"op":"leave_queue"})
func request_ladder()->bool:return authenticated and send({"op":"ladder"})
func action(op:String,fields:Dictionary={})->bool:
	if not authenticated or match_id.is_empty() or pending or state.get("finished",false):return false
	var command:Dictionary={"op":op,"seq":next_seq}
	for key in fields:
		if key in ["op","seq"]:return false
		command[key]=fields[key]
	if send({"op":"action","command":command}):pending=true;return true
	return false
func save_identity()->void:
	var f:=FileAccess.open(identity_path+".tmp",FileAccess.WRITE)
	if not f:return
	f.store_string(JSON.stringify(identity));f.flush();var err:=f.get_error();f.close()
	if err==OK:DirAccess.rename_absolute(ProjectSettings.globalize_path(identity_path+".tmp"),ProjectSettings.globalize_path(identity_path))
func poll()->void:
	if ws==null:return
	ws.poll()
	if ws.get_ready_state()==WebSocketPeer.STATE_OPEN:
		if not connected:
			connected=true;status="Connected to local test server"
			event_received.emit({"event":"connected"})
			if not identity.is_empty():authenticate_saved()
		while ws.get_available_packet_count()>0:
			var packet:=ws.get_packet()
			if not ws.was_string_packet() or packet.size()>131072:continue
			var value=JSON.parse_string(packet.get_string_from_utf8())
			if value is Dictionary:receive(value)
	elif connected or (ws.get_ready_state()==WebSocketPeer.STATE_CLOSED and status.begins_with("Connecting")):
		connected=false;authenticated=false;pending=false;status="Disconnected — reconnect locally"
		event_received.emit({"event":"disconnected"})
func receive(value:Dictionary)->void:
	var kind= value.get("event")
	match kind:
		"registered":
			identity={"id":value.id,"token":value.token}
			save_identity()
			authenticated=true;profile=value.profile
			status="Local profile ready"
		"authenticated":authenticated=true;profile=value.profile;status="Local profile ready"
		"queued":status="Searching for opponent"
		"queue_left":status="Queue cancelled"
		"match_start":
			match_id=str(value.match_id);last_tick=-1;pending=false
			next_seq=int(value.state.next_seq);state=value.state;last_tick=int(state.tick)
			status="Live ranked test duel"
		"state":
			if value.match_id!=match_id or int(value.state.tick)<last_tick:return
			state=value.state;last_tick=int(state.tick);next_seq=maxi(next_seq,int(state.next_seq))
		"action_ack":
			pending=false
			next_seq=maxi(next_seq,int(value.response.get("seq",next_seq)))
		"match_end":
			if value.match_id!=match_id:return
			var side:="a" if int(value.seat)==0 else "b"
			profile=value.result[side];state["finished"]=true
			pending=false;status="Ranked result saved"
			match_id=""
		"opponent_disconnected":status="Opponent disconnected — reconnect window"
		"error":pending=false;status="Local server: "+str(value.get("reason","error"))
	event_received.emit(value)
func close()->void:
	if ws!=null:ws.close(1000,"left local test")
	connected=false;authenticated=false;pending=false
