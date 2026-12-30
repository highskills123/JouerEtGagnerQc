extends RefCounted
# Independent offline records. Never includes campaign, battle preparation,
# preferences, shop state, real-money rewards or identity information.
const SCHEMA:int=1
const MAX_BYTES:int=65536
const MAX_DAYS:int=370
const MAX_CLEARS:int=1000000
static func whole(value:Variant,minimum:int,maximum:int)->bool:
	return (value is int or value is float) and value>=minimum and value<=maximum and value==int(value)
static func decode(text:String,trial_ids:Array,daily_ids:Array)->Dictionary:
	if text.is_empty() or text.to_utf8_buffer().size()>MAX_BYTES:return {}
	var raw=JSON.parse_string(text)
	if not raw is Dictionary or not whole(raw.get("schema"),SCHEMA,SCHEMA) or raw.size()!=4:return {}
	if not raw.get("trials") is Dictionary or not raw.get("days") is Dictionary or not whole(raw.get("survival"),0,200):return {}
	if raw.trials.size()>trial_ids.size() or raw.days.size()>MAX_DAYS:return {}
	var trials:Dictionary={}
	var days:Dictionary={}
	for key in raw.trials:
		if not key is String or not key.is_valid_int() or str(int(key))!=key or int(key) not in trial_ids:return {}
		var row=raw.trials[key]
		if not row is Dictionary or row.size()!=2 or not whole(row.get("clears"),0,MAX_CLEARS) or not whole(row.get("perfect"),0,MAX_CLEARS):return {}
		if row.perfect>row.clears:return {}
		trials[key]={"clears":int(row.clears),"perfect":int(row.perfect)}
	for key in raw.days:
		if not key is String or not key.is_valid_int() or str(int(key))!=key or int(key)<0 or int(key)>100000:return {}
		var row=raw.days[key]
		if not row is Dictionary or row.size()!=2 or not whole(row.get("trial"),0,100) or int(row.trial) not in daily_ids or not row.get("perfect") is bool:return {}
		days[key]={"trial":int(row.trial),"perfect":bool(row.perfect)}
	return {"schema":SCHEMA,"trials":trials,"days":days,"survival":int(raw.survival)}
static func has_progress(pack:Dictionary)->bool:
	if pack.is_empty():return false
	if int(pack.survival)>0 or not pack.days.is_empty():return true
	for row in pack.trials.values():
		if int(row.clears)>0:return true
	return false
static func snapshot(trials:Array,daily:RefCounted,survival:RefCounted)->Dictionary:
	var records:Dictionary={}
	if not daily.warning.is_empty() or not survival.warning.is_empty():return {}
	for row in trials:
		var journal:RefCounted=row[3]
		if not journal.warning.is_empty():return {}
		# A newly added optional trial with no earned record need not
		# manufacture a new zero entry in an older exact backup. As soon
		# as it earns a clear its full independent record is exported.
		if row.size()>4 and row[4]==true and journal.clears==0 and journal.perfect==0:continue
		records[str(int(row[0]))]={"clears":journal.clears,"perfect":journal.perfect}
	return {"schema":SCHEMA,"trials":records,"days":daily.days.duplicate(true),"survival":survival.best}
