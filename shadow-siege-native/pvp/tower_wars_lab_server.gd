class_name SiegeTowerWarsLabServer
extends SiegeSharedLabServer
## Private local Tower Wars pool, separate port and account store; same
## authenticated shared-board transport, distinct paid-send rules.
const WARS_PROTOCOL:String="tower-wars-lab-v3"
func supports_grand()->bool:return false
func supports_economy()->bool:return true
func supports_grand_economy()->bool:return true
func make_shared_match(size:int)->SiegeSharedMatch:return SiegeTowerWarsMatch.new(catalog,size)
func send_to(id:int,payload:Dictionary)->void:
	if payload.get("event") in ["registered","authenticated","shared_support"]:
		payload=payload.duplicate();payload["tower_wars_protocol"]=WARS_PROTOCOL
	super(id,payload)

func handle(id:int,raw:Dictionary)->void:
	if raw.get("op")=="shared_support":
		if raw.size()!=3+int(raw.has("economy"))+int(raw.has("grand_economy")) or raw.get("tower_wars_protocol")!=WARS_PROTOCOL:
			send_error(id,"tower_wars_update_required");return
		var clean:=raw.duplicate();clean.erase("tower_wars_protocol");super(id,clean);return
	super(id,raw)
