class_name SiegeLegionActors
extends SiegeVanguardActors
## Existing original warrior art for original roles; original distinct
## campaign guardian illustrations and attack poses for new role bodies.
const RUNELORD_ATLAS=preload("res://assets/legion-runelord-atlas.webp")
func runelord_frame(mode:String,pose:int)->Texture2D:
	var index:=0
	if pose in range(4):
		if mode=="walk":index=1+pose
		elif mode=="attack":index=5+pose
	var key:="runelord:%d"%index
	if not fighter_frames.has(key):
		var region:=AtlasTexture.new();region.atlas=RUNELORD_ATLAS;region.region=Rect2(Vector2(index%3,floori(float(index)/3.0))*512,Vector2.ONE*512);region.filter_clip=true;fighter_frames[key]=region
	return fighter_frames[key]
func fighter_texture(f:Dictionary)->Texture2D:
	var role:=str(f.kind)
	if role=="runelord":return runelord_frame(str(f.mode),int(f.pose))
	if SiegeVanguardBoard.LEGION_SPECS.has(role):
		var spec:Dictionary=SiegeVanguardBoard.LEGION_SPECS[role]
		var pose:=int(f.pose) if f.mode=="attack" else -1
		return guardian_texture({"kind":str(spec.art),"pose":pose})
	return super(f)
func fighter_metrics(f:Dictionary)->Dictionary:
	var result:=super(f)
	if SiegeVanguardBoard.LEGION_SPECS.has(str(f.kind)) and f.kind!="runelord" and f.mode=="walk":
		var bob:=sin(float(f.progress)*TAU*1.7)*tile*.045
		result.center+=Vector2(0,bob)
	return result
