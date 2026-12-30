class_name SiegeSharedEventFX
extends RefCounted
## Pure presentation of actual bounded server/model lifetimes.
## Never creates an event, changes time, damages a target or spends gold.
static func phase(left:float,duration:float)->Dictionary:
	if not is_finite(left) or not is_finite(duration) or left<=0.0 or duration<=0.0:return {}
	var alpha:=clampf(left/duration,0.0,1.0)
	var progress:=1.0-alpha
	return {"alpha":alpha,"progress":progress,"phase":clampi(floori(progress*3.0),0,2)}

## Original stylized real beam endpoints. Prism exits from the guardian's
## center towards the actual target; lightning bends visually between the
## exact accepted origin/contact only, without inventing hit targets.
static func beam_points(kind:String,origin:Vector2,target:Vector2,unit:float,alpha:float)->PackedVector2Array:
	if kind not in ["prism_beam","thunder_cast","thunder_jump"] or unit<=0.0:return PackedVector2Array()
	var v:=target-origin;var length:=v.length()
	if length<=.001:return PackedVector2Array([origin,target])
	var d:=v/length
	if kind=="prism_beam":
		return PackedVector2Array([origin+d*minf(unit*.40,length*.35),target])
	var side:=d.orthogonal()*minf(unit*(.11+.08*clampf(alpha,0,1)),length*.20)
	return PackedVector2Array([origin,origin+v*.23+side,origin+v*.42-side,origin+v*.66+side*.72,origin+v*.82-side*.50,target])
