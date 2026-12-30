class_name SiegeSharedMatchDebrief
extends PanelContainer
## Only presents a validated, already-resolved team result. No rewards,
## matchmaking, storage, or score computation.
signal replay_requested
var headline:Label
var mode_label:Label
var own_label:Label
var rival_label:Label
var detail_label:Label
var copy_button:Button
var replay_button:Button
var result_text:String=""
var result_mode:String=""
var reason_text:String=""
static func mode_name(r:Dictionary)->String:
	if r.get("ruleset")==SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET:return "GRAND EMBER EXCHANGE"
	if r.get("ruleset")==SiegeWarEconomyMatch.ECONOMY_RULESET:return "EMBER EXCHANGE"
	if r.get("ruleset")==SiegeTowerWarsMatch.RULESET:return "TOWER WARS"
	if r.get("arena")=="grand_marathon":return "GRAND MARATHON"
	if r.get("arena")=="grand":return "GRAND CONVERGENCE"
	return "CONVERGENCE CITADEL"
static func reason_caption(r:Dictionary)->String:
	match str(r.reason):
		"combat_time":return "CLEAR TIME DECIDED"
		"team_forfeit":return "TEAM FORFEIT"
		"timeout":return "TIME LIMIT"
		"invalid_state":return "MATCH STOPPED"
		_:return "FINAL SCORE"
func caption(value:String,points:int,ink:Color)->Label:
	var l:=Label.new();l.text=value;l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;l.add_theme_font_size_override("font_size",points);l.add_theme_color_override("font_color",ink);return l
func box(fill:Color,edge:Color)->StyleBoxFlat:
	var s:=StyleBoxFlat.new();s.bg_color=fill;s.border_color=edge;s.set_border_width_all(1);s.set_corner_radius_all(10);s.content_margin_left=7;s.content_margin_right=7;s.content_margin_top=4;s.content_margin_bottom=4;return s
func result_button(parent:Control,label:String,action:Callable)->Button:
	var b:=Button.new();b.text=label;b.custom_minimum_size.y=44;b.size_flags_horizontal=Control.SIZE_EXPAND_FILL;b.add_theme_font_size_override("font_size",16);b.add_theme_color_override("font_color",Color("#ffdda1"));b.add_theme_stylebox_override("normal",box(Color("#382842"),Color("#c8a878")));b.add_theme_stylebox_override("pressed",box(Color("#59415b"),Color("#ffdda1")));b.pressed.connect(action);parent.add_child(b);return b
func score_panel(parent:Control,title:String,row:Array,seconds:float,accent:Color)->Label:
	var frame:=PanelContainer.new();frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL;frame.add_theme_stylebox_override("panel",box(Color("#211b2d"),accent));parent.add_child(frame)
	var stack:=VBoxContainer.new();stack.add_theme_constant_override("separation",1);frame.add_child(stack)
	stack.add_child(caption(title,16,accent))
	var numbers:=caption("%dW  •  %dHP  •  %dKO"%[int(row[0]),int(row[1]),int(row[2])],23,Color("#fff0d5"));stack.add_child(numbers)
	stack.add_child(caption("%.1fs battle time"%seconds,16,Color("#c2c3d9")))
	return numbers
func present(r:Dictionary,s:Dictionary,offline:bool,record:Dictionary={})->bool:
	if not SiegeSharedWire.result(r,s):return false
	var team:=int(s.team);var other:=1-team;var winner:=int(r.winner);var size:=int(r.team_size)
	if team not in [0,1]:return false
	result_mode=mode_name(r)
	var outcome:="DRAW" if winner<0 else ("VICTORY" if winner==team else "DEFEAT")
	var tint:=Color("#c2d9ed") if winner<0 else (Color("#ffe1a1") if winner==team else Color("#ffb1ac"))
	reason_text=reason_caption(r)
	add_theme_stylebox_override("panel",box(Color("#171126"),tint))
	var flow:=VBoxContainer.new();flow.add_theme_constant_override("separation",4);add_child(flow)
	headline=caption(outcome,31,tint);flow.add_child(headline)
	mode_label=caption("%s • %dv%d • %s"%[result_mode,size,size,"OFFLINE AI" if offline else "PRIVATE TEST"],17,Color("#e6d6ed"));flow.add_child(mode_label)
	var scores:=HBoxContainer.new();scores.add_theme_constant_override("separation",7);flow.add_child(scores)
	own_label=score_panel(scores,"YOUR TEAM",r.team_scores[team],float(r.team_combat_ticks[team])/30.0,Color("#93ebcf"))
	rival_label=score_panel(scores,"RIVAL TEAM",r.team_scores[other],float(r.team_combat_ticks[other])/30.0,Color("#f1abd2"))
	var details:=reason_text+" • NO RANKED POINTS"
	if r.has("team_sent"):details+="\nSends: %d / %d"%[int(r.team_sent[team]),int(r.team_sent[other])]
	if r.get("ruleset") in [SiegeWarEconomyMatch.ECONOMY_RULESET,SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET]:details+=" • Your income earned: %dG"%int(s.tower_wars.income_paid)
	if not record.is_empty():details+="\nPersonal offline: %d played • %d wins • %d draws"%[int(record.plays),int(record.wins),int(record.draws)]
	detail_label=caption(details,16,Color("#d5d9e9"));flow.add_child(detail_label)
	result_text="SHADOW SIEGE • "+outcome+"\n"+mode_label.text+"\nYour team: "+own_label.text+"\nRival team: "+rival_label.text+"\n"+details
	var actions:=HBoxContainer.new();flow.add_child(actions)
	copy_button=result_button(actions,"COPY RESULT",copy_result)
	if offline:replay_button=result_button(actions,"PLAY AGAIN",func():replay_requested.emit())
	return true

func copy_result()->void:
	if result_text.is_empty() or not is_instance_valid(copy_button):return
	DisplayServer.clipboard_set(result_text)
	copy_button.text="COPIED"
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SHARED_RESULT_COPIED ",result_mode)
