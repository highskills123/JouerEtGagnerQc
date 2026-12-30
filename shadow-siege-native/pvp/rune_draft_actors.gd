class_name SiegeRuneDraftActors
extends SiegeSharedActors
## Original newly painted guardians use true static idle illustrations
## and model-driven attack effects. Existing animated families retain
## their actual battle pose; never make up an attack frame.
const DRAFT_IDLE:Dictionary={"nova":"draft-nova-painted","gale":"draft-gale-painted","bell":"draft-bell-painted","sun":"draft-sun-painted","moon":"draft-moon-painted","warder":"draft-warder-painted","weaver":"draft-weaver-painted","dial":"draft-dial-painted"}
const ADDITIONAL_POSES:Dictionary={"etcher":"etcher-hd","quill":"runic-quill-hd","exorcist":"seal-monk-hd"}
func guardian_texture(t:Dictionary)->Texture2D:
	var kind:=str(t.kind)
	if DRAFT_IDLE.has(kind):return texture(DRAFT_IDLE[kind])
	if ADDITIONAL_POSES.has(kind):return texture("%s-%d"%[ADDITIONAL_POSES[kind],clampi(int(t.pose),0,3)])
	return super(t)
func enemy_texture(e:Dictionary)->Texture2D:
	var kind:=str(e.kind)
	if kind=="archivist":return texture("archivist-hd-%d"%clampi(int(e.get("action_pose",0)),0,3))
	if kind=="tempest":
		var pose:=int(e.get("action_pose",-1))
		return texture("tempest-king-action-%d"%pose) if pose>=0 else texture("tempest-king-painted")
	return super(e)

func draw_tower(t:Dictionary)->void:
	super(t)
	if OS.is_debug_build() and OS.has_feature("android") and not reported.has("draft-tower:"+str(t.kind)):
		reported["draft-tower:"+str(t.kind)]=true
		print("SS_NATIVE_DRAFT_TOWER_DRAW ",t.kind)
func draw_enemy(e:Dictionary)->void:
	super(e)
	if OS.is_debug_build() and OS.has_feature("android") and e.kind in ["tempest","archivist","sovereign"] and not reported.has("draft-boss:"+str(e.kind)):
		reported["draft-boss:"+str(e.kind)]=true
		print("SS_NATIVE_DRAFT_BOSS_DRAW ",e.kind," ",int(e.id))
