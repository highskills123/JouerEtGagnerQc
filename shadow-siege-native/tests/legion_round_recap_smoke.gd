extends SceneTree
func _initialize()->void:call_deferred("run")
func action(m:SiegeLegionMatch,seat:int,op:String,args:Dictionary={})->bool:
 var c:=args.duplicate();c.op=op;c.seq=m.next_seq[seat];return m.submit(seat,c).ok
func run()->void:
 var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
 var m:=SiegeLegionMatch.new(data,"free",1,6,4)
 var g:=SiegeLegionProjection.geometry(m)
 var own:=m.boards[0] as SiegeLegionBoard
 for seat in range(8):
  if seat!=0:
   for pair in [[10,"bulwark"],[20,"ranger"],[30,"arcanist"],[40,"vanguard"]]:
    assert(action(m,seat,"recruit",{"slot":pair[0],"kind":pair[1]}))
  assert(action(m,seat,"worker"))
  assert(action(m,seat,"ready"))
 m.advance_tick()
 assert(m.phase=="wave" and m.recap(0).is_empty())
 var start_gold:=own.seat_gold[0];var start_lumber:=m.embers[0]
 for i in range(12000):
  m.advance_tick()
  if m.phase!="wave":break
 assert(m.phase=="build" and own.wave==1 and own.lives>0)
 var recap:=m.recap(0);var allied:=m.recap(1)
 assert(int(recap.wave)==1 and recap.gold_earned==own.seat_gold[0]-start_gold and recap.income_earned==0)
 assert(recap.lane_leaks>0 and recap.team_leaks==own.king_attackers.size() and recap.team_leaks>=recap.lane_leaks)
 assert(recap.king_damage==own.king_damage_taken and recap.fighters_total==0 and allied.fighters_total==4)
 assert(recap.team_leaks==allied.team_leaks and recap.king_damage==allied.king_damage and recap.lane_leaks!=allied.lane_leaks)
 assert(recap.lumber_earned<=m.embers[0]-start_lumber and m.embers[0]-start_lumber-recap.lumber_earned<=m.ember_rate(0))
 var legacy:=SiegeLegionProjection.snapshot(m,0)
 var modern:=SiegeLegionProjection.snapshot(m,0,[],true)
 assert(not legacy.has("round_recap") and SiegeLegionWire.frame(legacy,g))
 assert(modern.round_recap==recap and SiegeLegionWire.frame(modern,g))
 assert(SiegeLegionIntel.text(data,modern,"vanguard",1).contains("WAVE 1 CLEARED") and SiegeLegionIntel.recap_text(modern).contains("escaped your lane"))
 assert(not modern.camps[0].has("round_recap") and not modern.camps[1].has("round_recap"))
 modern.round_recap.lane_leaks=9999
 assert(not SiegeLegionWire.frame(modern,g) and m.recap(0)==recap)
 for i in range(40):m.advance_tick()
 assert(m.recap(0)==recap)
 # New round does not carry the old leaked-count state or mutate the receipt.
 for seat in range(8):assert(action(m,seat,"ready"))
 m.advance_tick();assert(m.phase=="wave" and own.round_king_leaks==[0,0,0,0] and m.recap(0)==recap)
 assert(SiegeLegionWire.frame(SiegeLegionProjection.snapshot(m,0,[],true),g))
 var lobby:=SiegeLegionLobby.new();lobby.setup(data);root.add_child(lobby);lobby.size=Vector2(720,1280);await process_frame
 lobby.players=1;lobby.policy="free";lobby.rounds=6;lobby.start(1);lobby.set_process(false);await process_frame
 assert(lobby.send_button.text=="SEND • WAVE 2")
 for pair in [[10,"bulwark"],[20,"ranger"],[30,"arcanist"],[40,"vanguard"]]:lobby.act("recruit",{"slot":pair[0],"kind":pair[1]})
 lobby.act("worker");lobby.act("ready")
 for i in range(10000):
  lobby.practice.advance(1.0/30)
  if lobby.practice.game.phase=="build" and lobby.practice.game.boards[0].wave==1:break
 lobby.refresh();assert(lobby.info.text.contains("WAVE 1 CLEAR") and lobby.last_recap_wave==1)
 assert(lobby.info.get_theme_color("font_color")== (Color("#a4f2cb") if int(lobby.frame.round_recap.lane_leaks)==0 else Color("#ffb083")))
 lobby.intel_button.pressed.emit();await process_frame
 assert(lobby.intel_dialog.dialog_text.begins_with("WAVE 1 CLEARED") and lobby.intel_dialog.dialog_text.contains("income included"))
 lobby.request_back();assert(not lobby.intel_dialog.visible)
 var frozen_tick:=lobby.practice.game.tick
 lobby.pause_button.pressed.emit();assert(lobby.practice.paused)
 lobby.practice.advance(.25);assert(lobby.practice.game.tick==frozen_tick and lobby.frame.round_recap.wave==1)
 lobby.pause_button.pressed.emit();assert(not lobby.practice.paused)
 while lobby.practice.game.embers[0]<65 and lobby.practice.game.phase=="build":lobby.practice.advance(1.0/30)
 assert(lobby.practice.game.phase=="build")
 lobby.refresh()
 assert(lobby.send_button.text=="SEND ENEMIES" and lobby.frame.raid.used==0)
 lobby.send_button.pressed.emit();assert(lobby.send_row.visible)
 lobby.act("send",{"kind":"scout","gate":0})
 assert(lobby.practice.game.income_rates[0]==12 and lobby.send_button.text=="SEND • 1 QUEUED" and lobby.frame.raid.used==1)
 assert(not lobby.minimap.marker_rows().any(func(row):return row.kind=="enemy" and row.sent))
 lobby.send_button.pressed.emit();assert(not lobby.send_row.visible and lobby.send_button.text=="SEND • 1 QUEUED")
 lobby.act("ready")
 var mapped_raid:=false
 for i in range(12000):
  lobby.practice.advance(1.0/30)
  if not mapped_raid and lobby.practice.game.boards[1].enemies.any(func(row):return row.get("tower_wars_sent",false) and float(row.hp)>0):
   lobby.refresh()
   var sent_rows:Array=lobby.frame.camps[1].enemies.filter(func(row):return row.get("sent",false) and float(row.hp)>0)
   var markers:=lobby.minimap.marker_rows().filter(func(row):return row.kind=="enemy" and row.side==1 and row.sent)
   assert(not sent_rows.is_empty() and markers.size()==sent_rows.size())
   for marker in markers:
    var actual:Dictionary=sent_rows.filter(func(row):return int(row.id)==marker.id)[0]
    assert(marker.point.distance_to(lobby.minimap.map_point(lobby.arena.overview_cell(1,Vector2(actual.at[0],actual.at[1]))))<.01)
   mapped_raid=true
  if lobby.practice.game.phase=="build" and lobby.practice.game.boards[0].wave==2:break
 assert(mapped_raid)
 lobby.refresh()
 var second:Dictionary=lobby.frame.round_recap
 assert(lobby.frame.raid.used==0 and not lobby.send_button.text.contains("QUEUED"))
 assert(second.wave==2 and second.income_earned==12 and second.gold_earned>=12 and lobby.info.text.contains("WAVE 2 CLEAR"))
 # A real match forfeit must not invent another completed wave.
 lobby.act("ready")
 for i in range(1000):
  lobby.practice.advance(1.0/30)
  if lobby.practice.game.phase=="wave":break
 assert(lobby.practice.game.phase=="wave")
 lobby.practice.game.forfeit(1);lobby.practice.game.advance_tick()
 assert(lobby.practice.game.finished and lobby.practice.game.recap(0)==second)
 lobby.queue_free();await process_frame
 print("LEGION_ROUND_RECAP PASS genuine 4v4 first wave, distinct lane leaks and actual King damage, own earnings/living roster, bounded opted-in wire, next-round reset, immutable recap, queued raid hidden and actual arrived mirrored minimap marker")
 quit()
