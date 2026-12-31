class_name SiegeVanguardDebrief
extends RefCounted
## Share text is a read-only rendering of the accepted terminal simulation
## and optional recorded ranked receipt. No account IDs, tokens, wallets,
## unrecorded RP or external posting.
static func text(result:Dictionary,frame:Dictionary,mode:String,receipt:Dictionary={},difficulty:String="standard") -> String:
	if mode not in ["offline","private","ranked"] or not SiegeVanguardWire.result(result,frame):return ""
	var side:=int(frame.team);var other:=1-side;var size:=int(result.team_size)
	var outcome:="DRAW" if int(result.winner)==-1 else ("VICTORY" if int(result.winner)==side else "DEFEAT")
	if result.reason=="invalid_state":outcome="INTERRUPTED"
	var variant:=str(result.get("arena_variant","classic"))
	var arena:=SiegeVanguardBoard.map_name(1,variant) if SiegeVanguardBoard.portrait_variant(variant) else ("GRAND VANGUARD" if size==4 else "VANGUARD CLASH")
	var scope:=("OFFLINE VETERAN" if difficulty=="veteran" else "OFFLINE AI") if mode=="offline" else ("RANKED LOCAL" if mode=="ranked" else "PRIVATE LOCAL")
	var own:Array=result.team_scores[side];var rival:Array=result.team_scores[other]
	var reason:="FINAL OBJECTIVES"
	match str(result.reason):
		"combat_time":reason="CLEAR TIME DECIDED"
		"team_forfeit":reason="TEAM FORFEIT"
		"timeout":reason="TIME LIMIT"
		"invalid_state":reason="MATCH STOPPED"
		_:
			if int(own[0])!=int(rival[0]):reason="CLEARED WAVES DECIDED"
			elif int(own[1])!=int(rival[1]):reason="SHRINE LIFE DECIDED"
	var lines:Array[String]=["SHADOW SIEGE • "+outcome,"%s • %dv%d • %s"%[arena,size,size,scope],reason,"","YOUR TEAM  |  RIVAL TEAM","Waves %d / %d   •   Shrine %d / %d"%[int(own[0]),int(rival[0]),int(own[1]),int(rival[1])],"KOs %d / %d   •   Raids %d / %d"%[int(own[2]),int(rival[2]),int(result.team_sent[side]),int(result.team_sent[other])],"Active battle %.1fs / %.1fs"%[float(result.team_combat_ticks[side])/30.0,float(result.team_combat_ticks[other])/30.0],"Fighter hits %d / %d"%[int(result.fighter_hits[side]),int(result.fighter_hits[other])]]
	if result.get("support_roster",false):lines.append("Ally heals %d / %d"%[int(result.healing_casts[side]),int(result.healing_casts[other])])
	if mode=="ranked":
		var p=receipt.get("profile")
		if receipt.get("recorded",false)==true and p is Dictionary and SiegeVanguardWire.integer(receipt.get("delta"),-32,32) and SiegeVanguardWire.integer(p.get("rating"),0,1000000):
			lines.append("%+d RP → %d RP"%[int(receipt.delta),int(p.rating)])
		else:lines.append("RANKING NOT RECORDED")
	else:lines.append("UNRANKED • NO RP")
	return "\n".join(lines)
