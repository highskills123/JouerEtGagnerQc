extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var lobby:=SiegeRankedLobby.new()
	assert(lobby.outcome_banner().resource_path.ends_with("ranked-rivals-banner.webp"))
	lobby.last_result={"outcome":"VICTORY"}
	assert(lobby.outcome_banner().resource_path.ends_with("ranked-rivals-banner.webp"))
	lobby.last_result={"outcome":"DEFEAT","scores":{"own":[0,0,2],"rival":[3,10,30]}}
	assert(lobby.outcome_banner().resource_path.ends_with("ranked-rivals-banner.webp"))
	lobby.last_result={"outcome":"DRAW","scores":{"own":[3,10,30],"rival":[3,10,30]}}
	assert(lobby.outcome_banner().resource_path.ends_with("ranked-rivals-banner.webp"))
	lobby.last_result={"outcome":"VICTORY","scores":{"own":[3,10,30],"rival":[0,0,2]}}
	var art:=lobby.outcome_banner()
	assert(art.resource_path.ends_with("pvp-victory-painted.webp") and art.get_size()==Vector2(2172,724))
	lobby.free()
	print("NATIVE_PVP_VICTORY_ART PASS original native-resolution art selected only for recorded victory; empty, legacy, defeat and draw retain standard artwork")
	quit()
