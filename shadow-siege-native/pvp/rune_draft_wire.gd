class_name SiegeRuneDraftWire
extends RefCounted
## Narrow client-side validation for the private draft renderer. Rival
## data is only a score/ready/offline status, never foreign combat commands.
const EXTENT:Array=[16,10]
const TOWERS:Array[String]=["blade","spirit","frost","flame","thunder","nova","bell","prism","glacier","tide","quill","exorcist","etcher","gale","sun","moon","warder","weaver","dial"]
const ENEMIES:Array[String]=["scout","swift","armor","healer","hound","shield","warden","scarab","hourglass","tempest","leech","riftduelist","archivist","sovereign"]
static func score(v:Variant,max_lives:int,tick:int)->bool:
	return v is Array and v.size()==4 and SiegeSharedWire.integer(v[0],0,8) and SiegeSharedWire.integer(v[1],0,max_lives) and SiegeSharedWire.integer(v[2],0,100000) and SiegeSharedWire.integer(v[3],0,tick)
static func ids(v:Variant,max_size:int)->bool:
	if not v is Array or v.size()>max_size:return false
	var seen:Dictionary={}
	for x in v:
		if x not in SiegeRuneDraftBattle.POOL or seen.has(x):return false
		seen[x]=true
	return true
static func frame(f:Variant)->bool:
	if not f is Dictionary or not f.get("heroic") is bool or not f.get("ready") is bool or not f.get("rival_ready") is bool:return false
	if not SiegeSharedWire.integer(f.get("player_seat"),0,1) or not SiegeSharedWire.integer(f.get("seat"),0,0) or not SiegeSharedWire.integer(f.get("seed"),1,2147483646):return false
	if not SiegeSharedWire.integer(f.get("tick"),0,SiegeRuneDraftMatch.MAX_TICKS) or not SiegeSharedWire.integer(f.get("seq"),0,SiegeRuneDraftMatch.MAX_TICKS*SiegeRuneDraftMatch.ACTIONS_PER_TICK):return false
	if f.get("phase") not in ["build","wave","finished"] or f.get("board_phase") not in ["build","wave","won","lost"] or not SiegeSharedWire.integer(f.get("round"),0,8) or not SiegeSharedWire.integer(f.get("wave"),0,8):return false
	var lives:=10 if f.heroic else 15
	if not SiegeSharedWire.integer(f.get("max_lives"),lives,lives) or not SiegeSharedWire.integer(f.get("lives"),0,lives) or not SiegeSharedWire.integer(f.get("gold"),0,1000000) or not SiegeSharedWire.integer(f.get("build_left"),0,SiegeRuneDraftMatch.BUILD_TICKS):return false
	if not SiegeSharedWire.integer(f.get("rival_offline_ticks"),0,SiegeRankedServer.RECONNECT_TICKS) or not score(f.get("score"),lives,int(f.tick)) or not score(f.get("rival_score"),lives,int(f.tick)):return false
	var cleared:=int(f.wave) if f.board_phase in ["build","won"] else maxi(0,int(f.wave)-1)
	if int(f.score[0])!=cleared or int(f.score[1])!=int(f.lives):return false
	if not SiegeSharedWire.number(f.get("skill_cd"),0,120) or not SiegeSharedWire.integer(f.get("capacity"),20 if f.heroic else 28,20 if f.heroic else 28):return false
	if not ids(f.get("offers"),3) or not ids(f.get("drafted"),8) or not f.get("chosen") is String or (f.chosen!="" and f.chosen not in f.drafted):return false
	for k in ["rival_gold","rival_towers","rival_drafted","rival_enemies"]:
		if f.has(k):return false
	if not f.get("towers") is Array or f.towers.size()>(20 if f.heroic else 28):return false
	var cells:Dictionary={};var seen:Dictionary={};var road:=SiegeRuneDraftBattle.draft_route()
	for t in f.towers:
		if not t is Dictionary or not SiegeSharedWire.id(t.get("id")) or seen.has(int(t.id)) or not SiegeSharedWire.point(t.get("cell"),EXTENT,true) or not SiegeSharedWire.integer(t.get("owner"),0,0) or t.get("kind") not in TOWERS or not SiegeSharedWire.integer(t.get("level"),1,5) or not SiegeSharedWire.integer(t.get("pose"),-1,3) or not SiegeSharedWire.integer(t.get("face"),-1,1) or t.face==0:return false
		var p:=Vector2i(int(t.cell[0]),int(t.cell[1]))
		if cells.has(p) or p in road or (t.kind not in ["blade","spirit"] and t.kind not in f.drafted):return false
		if not SiegeSharedWire.number(t.get("range"),0,12) or not SiegeSharedWire.integer(t.get("upgrade_cost"),-1,100000) or not SiegeSharedWire.integer(t.get("sell_value"),0,100000):return false
		cells[p]=true;seen[int(t.id)]=true
		if t.has("cue") and (not t.cue is Array or t.cue.size()!=2 or t.cue[0] not in SiegeSharedWire.CUES or not SiegeSharedWire.number(t.cue[1],0,SiegeBattle.GUARDIAN_CUE_TIME)):return false
	if not f.get("enemies") is Array or f.enemies.size()>160:return false
	seen.clear()
	for e in f.enemies:
		if not e is Dictionary or not SiegeSharedWire.id(e.get("id")) or seen.has(int(e.id)) or e.get("kind") not in ENEMIES or not SiegeSharedWire.integer(e.get("lane"),0,0) or not SiegeSharedWire.point(e.get("at"),EXTENT) or not SiegeSharedWire.number(e.get("max_hp"),1,1000000) or not SiegeSharedWire.number(e.get("hp"),0,e.max_hp+.02) or not SiegeSharedWire.number(e.get("shield"),0,1000000) or not SiegeSharedWire.number(e.get("progress"),0,60) or not e.get("frozen") is bool:return false
		seen[int(e.id)]=true
		if e.has("action_pose") and not SiegeSharedWire.integer(e.action_pose,-1,3):return false
		if e.has("ritual_pose") and (not SiegeSharedWire.integer(e.ritual_pose,-1,3) or not SiegeSharedWire.number(e.get("ritual_left"),0,3)):return false
	for key in ["projectiles","effects","defeats","arrivals","gate_pulses"]:
		if not f.get(key) is Array or f[key].size()>200:return false
	for p in f.projectiles:
		if not p is Dictionary or p.get("kind") not in ["spirit","frost","flame"] or not SiegeSharedWire.point(p.get("at"),EXTENT,false,2) or not SiegeSharedWire.point(p.get("previous"),EXTENT,false,2) or not SiegeSharedWire.point(p.get("target"),EXTENT,false,2) or not SiegeSharedWire.point(p.get("origin"),EXTENT,false,2):return false
	for fx in f.effects:
		if not fx is Dictionary or not SiegeSharedWire.short_string(fx.get("kind"),48) or not SiegeSharedWire.point(fx.get("origin"),EXTENT,false,2) or not SiegeSharedWire.point(fx.get("target"),EXTENT,false,2) or not SiegeSharedWire.short_string(fx.get("color"),8) or not SiegeSharedWire.number(fx.get("time"),0,10) or not SiegeSharedWire.number(fx.get("duration"),.001,10) or not SiegeSharedWire.number(fx.get("radius"),0,12):return false
		if fx.has("contacts"):
			if not fx.contacts is Array or fx.contacts.size()>160:return false
			for p in fx.contacts:
				if not SiegeSharedWire.point(p,EXTENT,false,2):return false
		if fx.has("hero_spell") and fx.hero_spell!="akira":return false
		if fx.has("loss") and not SiegeSharedWire.integer(fx.loss,0,100):return false
	for key in ["defeats","arrivals"]:
		for fx in f[key]:
			if not fx is Dictionary or not SiegeSharedWire.id(fx.get("id")) or fx.get("kind") not in ENEMIES or not SiegeSharedWire.point(fx.get("at"),EXTENT,false,2) or not SiegeSharedWire.integer(fx.get("lane"),0,0) or not SiegeSharedWire.number(fx.get("time"),0,10) or not SiegeSharedWire.number(fx.get("duration"),.001,10):return false
	for g in f.gate_pulses:
		if not g is Array or g.size()!=2 or not SiegeSharedWire.integer(g[0],0,0) or not SiegeSharedWire.number(g[1],0,10):return false
	var h=f.get("shrine_guardian")
	if not h is Dictionary or h.get("hero_id")!="akira" or h.get("mode") not in ["idle","attack"] or not SiegeSharedWire.point(h.get("at"),EXTENT) or not SiegeSharedWire.integer(h.get("pose"),-1,3) or not SiegeSharedWire.integer(h.get("face"),-1,1) or h.face==0:return false
	return true
static func result(r:Variant,f:Dictionary)->bool:
	if not r is Dictionary or r.size()!=6 or not SiegeSharedWire.integer(r.get("winner"),-1,1) or r.get("reason") not in ["battle_complete","timeout","forfeit","opponent_disconnected","abandoned","invalid_draft","invalid_state"] or r.get("seed")!=f.seed or r.get("heroic")!=f.heroic:return false
	if f.phase!="finished" or not r.get("score") is Array or r.score.size()!=2 or not r.get("drafted") is Array or r.drafted.size()!=2:return false
	for i in range(2):
		if not score(r.score[i],int(f.max_lives),int(f.tick)) or not ids(r.drafted[i],8):return false
	if r.reason in ["battle_complete","timeout"]:
		var a:Array=r.score[0];var b:Array=r.score[1];var expected:=-1
		for i in range(2):
			if a[i]!=b[i]:expected=0 if a[i]>b[i] else 1;break
		if expected==-1 and a[3]!=b[3]:expected=0 if a[3]<b[3] else 1
		if int(r.winner)!=expected:return false
	elif r.reason in ["forfeit","opponent_disconnected"]:
		if int(r.winner) not in [0,1]:return false
	elif int(r.winner)!=-1:return false
	return r.score[int(f.player_seat)]==f.score and r.score[1-int(f.player_seat)]==f.rival_score and r.drafted[int(f.player_seat)]==f.drafted
