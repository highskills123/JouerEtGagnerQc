class_name SiegeTowerWarsLabClient
extends SiegeSharedLabClient
## Never accepts a plain shared match or lets the player send from a
## mismatched mode; private local test only.
var wars_advertised:bool=false
func connect_endpoint(url:String,secure:bool)->Error:
	wars_advertised=false;return super(url,secure)
func allowed_shared_action(op:String)->bool:
	return super(op) or (op=="send" and shared_state.has("tower_wars"))
func enable_shared()->bool:
	if not authenticated or not shared_advertised or not wars_advertised:return false
	shared_opt_in=true
	var request:Dictionary={"op":"shared_support","protocol":SiegeSharedProjection.PROTOCOL,"tower_wars_protocol":SiegeTowerWarsLabServer.WARS_PROTOCOL}
	if economy_advertised:request["economy"]=true
	if economy_advertised and grand_economy_advertised:request["grand_economy"]=true
	return send(request)
func receive(value:Dictionary)->void:
	var event:String=str(value.get("event",""))
	if event in ["registered","authenticated"]:
		wars_advertised=value.get("tower_wars_protocol")==SiegeTowerWarsLabServer.WARS_PROTOCOL
	elif event=="shared_support":
		if value.get("tower_wars_protocol")!=SiegeTowerWarsLabServer.WARS_PROTOCOL:return
	elif event in ["shared_start","shared_state","shared_end"]:
		if not value.get("state") is Dictionary or not value.state.has("tower_wars"):return
	super(value)
