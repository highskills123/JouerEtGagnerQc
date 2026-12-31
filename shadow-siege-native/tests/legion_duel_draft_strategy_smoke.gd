extends SceneTree
const FRONT=["vanguard","spearwarden","bulwark","ironclad","windrunner"]
const RANGED=["ranger","stormshot","arcanist","runelord","frostbow","emberseer"]
const PADS=[10,20,30,40,45,55,60,65]
func _initialize()->void:call_deferred("run")
func pick(choices:Array,budget:int,preferred:Array)->String:
 for kind in preferred:
  if kind in choices and int(SiegeVanguardBoard.role_spec(kind).cost)<=budget:return kind
 return ""
func advance(p:SiegeLegionPractice,ticks:int)->void:
 for i in range(ticks):p.advance(1.0/30)
func choose(p:SiegeLegionPractice,initial:bool)->void:
 var b=p.game.boards[0] as SiegeLegionBoard
 var choices=b.choices_for(0)
 for pad in PADS:
  if b.fighter_count(0)>=8:break
  if not b.fighter_in_slot(0,pad).is_empty():continue
  var front=b.fighters.filter(func(f):return f.kind in FRONT).size()
  var ranged=b.fighters.filter(func(f):return f.kind in RANGED).size()
  var priority: Array=FRONT+RANGED if front<=ranged else RANGED+FRONT
  var k=pick(choices,b.seat_gold[0]-(60 if initial else 0),priority)
  if k.is_empty():break
  assert(p.human("recruit",{"slot":pad,"kind":k}))
  advance(p,75)
 if initial:assert(p.human("worker"));advance(p,75)
 else:
  for f in b.fighters:
   var price=b.upgrade_price_fighter(0,int(f.pad))
   if price>0 and b.seat_gold[0]>=price:
    assert(p.human("forge",{"slot":int(f.pad)}));advance(p,75)
func run()->void:
 var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
 assert(SiegeLegionLobby.parse_ci_duel_seed("1")==1 and SiegeLegionLobby.parse_ci_duel_seed("2147483647")==2147483647)
 for raw in ["-1","2147483648","bad","1.5","01234567890"]:assert(SiegeLegionLobby.parse_ci_duel_seed(raw)==-1)
 var wins=0
 for seed_value in [1,2,3,1751,13,14]:
  var p=SiegeLegionPractice.new(data,"random",6,seed_value,1)
  var m=p.game;var b=m.boards[0] as SiegeLegionBoard
  choose(p,true);assert(p.human("ready"))
  var planned=0
  for tick in range(30000):
   if m.finished:break
   if m.phase=="build" and b.wave>planned:
    planned=b.wave
    if planned==1:
     while m.embers[0]<110 and m.phase=="build" and not m.finished:advance(p,1)
     if m.phase=="build" and m.embers[0]>=110:
      assert(p.human("send",{"kind":"armor","gate":0}));advance(p,75)
    if m.phase=="build":
     choose(p,false);assert(p.human("ready"))
   p.advance(1.0/30.0)
  assert(m.finished and b.lives>0 and p.record_saved)
  if seed_value in [13,14]:
   assert(b.wave==6 or (b.wave>=3 and m.result.winner==0))
  else:
   assert(b.wave==6);wins+=1
  print("SEED ",seed_value," wave ",b.wave," HP ",b.lives," rival ",m.boards[1].wave," choices ",SiegeLegionDraft.choices("random",seed_value,1,0))
 assert(wins==4)
 print("LEGION_DUEL_DRAFT_STRATEGY PASS four exact real six-wave drafts with durable alternating frontline/ranged and prep spending, including previously failing first roster, paid raids and true King survival; two variable drafts may end legitimately when the rival King falls")
 quit()
