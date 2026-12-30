class_name SiegeSharedEventFX
extends RefCounted
## Pure presentation of actual bounded server/model lifetimes.
## Never creates an event, changes time, damages a target or spends gold.
static func phase(left:float,duration:float)->Dictionary:
	if not is_finite(left) or not is_finite(duration) or left<=0.0 or duration<=0.0:return {}
	var alpha:=clampf(left/duration,0.0,1.0)
	var progress:=1.0-alpha
	return {"alpha":alpha,"progress":progress,"phase":clampi(floori(progress*3.0),0,2)}
