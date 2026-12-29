extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var lobby:=SiegeRankedLobby.new()
	var e:Dictionary={"seat":0,"delta":16,"result":{"team_size":2,"ruleset":SiegeRankedDuel.RULESET,"winner":0,"reason":"score","team_scores":[[4,0,48],[2,10,100]],"team_combat_ticks":[600,300],"forfeited_seats":[]}}
	assert(lobby.team_decision_text(e)=="WON ON WAVES CLEARED")
	e.seat=3
	assert(lobby.team_decision_text(e)=="LOST ON WAVES CLEARED")
	e.seat=0;e.result.team_scores=[[6,20,60],[6,19,60]]
	assert(lobby.team_decision_text(e)=="WON ON SHRINE HEALTH")
	e.result.team_scores=[[6,20,60],[6,20,59]]
	assert(lobby.team_decision_text(e)=="WON ON MONSTERS DEFEATED")
	e.result.team_scores=[[6,20,60],[6,20,60]];e.result.reason="combat_time";e.result.team_combat_ticks=[300,600]
	assert(lobby.team_decision_text(e)=="ACTIVE COMBAT TIEBREAK • 10.0s–20.0s" and lobby.team_result_share_text(e).contains("PERFECT TEAM DEFENSE"))
	e.seat=3
	assert(lobby.team_decision_text(e)=="ACTIVE COMBAT TIEBREAK • 20.0s–10.0s")
	e.result.winner=-1;e.result.reason="draw"
	assert(lobby.team_decision_text(e)=="EQUAL TEAM SCORE")
	e.result.team_scores=[[6,20,60],[5,20,60]]
	assert(lobby.team_decision_text(e).is_empty())
	e.result.team_scores=[[6,20,60],[6,20,60]];e.result.reason="combat_time";e.result.winner=1;e.result.team_combat_ticks=[300,600]
	assert(lobby.team_decision_text(e).is_empty())
	e.result.team_combat_ticks=[-1,600]
	assert(lobby.team_decision_text(e).is_empty())
	lobby.free()
	print("NATIVE_TEAM_DECISION PASS authentic score priority, reversed perspective, active-combat tiebreak, draws and invalid decision rejection")
	quit()
