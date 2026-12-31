class_name SiegeLegionActors
extends SiegeVanguardActors
## Existing original warrior art for original roles; original distinct
## campaign guardian illustrations and attack poses for new role bodies.
func fighter_texture(f:Dictionary)->Texture2D:
	var role:=str(f.kind)
	if SiegeVanguardBoard.LEGION_SPECS.has(role):
		var spec:Dictionary=SiegeVanguardBoard.LEGION_SPECS[role]
		var pose:=int(f.pose) if f.mode=="attack" else -1
		return guardian_texture({"kind":str(spec.art),"pose":pose})
	return super(f)
func fighter_metrics(f:Dictionary)->Dictionary:
	var result:=super(f)
	if SiegeVanguardBoard.LEGION_SPECS.has(str(f.kind)) and f.mode=="walk":
		var bob:=sin(float(f.progress)*TAU*1.7)*tile*.045
		result.center+=Vector2(0,bob)
	return result
