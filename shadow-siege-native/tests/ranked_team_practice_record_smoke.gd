extends SceneTree
const Practice=preload("res://pvp/ranked_team_practice.gd")
const Record=preload("res://pvp/team_practice_record.gd")
func _initialize()->void:call_deferred("run")
func complete(data:Dictionary,size:int,level:String,ruleset:String,record:RefCounted,strong:bool)->RefCounted:
	var p=Practice.new(data,size,0,ruleset,level)
	assert(not record.record_completed(p) and not p.recorded)
	for row in p.formation_for(0):
		assert(p.human_action("place",{"x":row[0],"y":row[1],"kind":row[2]}).ok)
		p.advance_tick()
	assert(p.human_action("ready").ok)
	var g:RefCounted=p.game
	for i in range(SiegeRankedDuel.MAX_TICKS+1):
		p.advance_tick()
		var b:SiegeBattle=g.board_for(0)
		if b.phase=="build":
			if strong:
				for t in b.towers:
					var c:=Vector2i(t.cell);var cost:=b.upgrade_price(c)
					if cost>0 and cost<=b.gold:p.human_action("upgrade",{"x":c.x,"y":c.y})
			p.human_action("ready")
		elif strong and b.phase=="wave" and b.skill_cd<=0 and not b.enemies.is_empty():
			var c:=Vector2i(b.point(b.enemies[0]).round());p.human_action("cast",{"x":c.x,"y":c.y})
		if g.finished:break
	assert(g.finished and not p.result().ranked)
	return p
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var path:="user://practice-record-test.json"
	var rec=Record.new(path)
	assert(rec.records.is_empty() and rec.warning.is_empty())
	var p=complete(data,2,"standard",SiegeRankedDuel.RULESET,rec,false)
	assert(rec.record_completed(p) and p.recorded and not rec.record_completed(p))
	var row:Dictionary=rec.get_record(2,SiegeRankedDuel.RULESET,"standard")
	assert(row.plays==1 and row.best==p.game.team_score(0))
	assert(row.wins==int(p.game.winner==0) and row.draws==int(p.game.winner== -1))
	var best:Array=row.best.duplicate()
	var early:String=rec.export_backup()
	assert(not early.is_empty())
	var moved=Record.new("user://practice-record-transfer.json")
	assert(moved.export_backup().is_empty())
	assert(moved.import_backup(early).ok and moved.records==rec.records)
	assert(moved.import_backup(early).reason=="unchanged")
	var p2=complete(data,2,"standard",SiegeRankedDuel.RULESET,rec,true)
	assert(rec.record_completed(p2))
	row=rec.get_record(2,SiegeRankedDuel.RULESET,"standard")
	assert(row.plays==2 and row.best==(p2.game.team_score(0) if Record.better_score(p2.game.team_score(0),best) else best))
	var p3=complete(data,4,"veteran",SiegeRankedDuel.CLOCKWORK_RULESET,rec,true)
	assert(rec.record_completed(p3) and rec.get_record(4,SiegeRankedDuel.CLOCKWORK_RULESET,"veteran").plays==1)
	assert(rec.get_record(4,SiegeRankedDuel.CLOCKWORK_RULESET,"standard").plays==0 and rec.get_record(2,SiegeRankedDuel.RULESET,"veteran").plays==0)
	var later:String=rec.export_backup()
	var original:=FileAccess.get_file_as_bytes(moved.file_path)
	assert(moved.import_backup(later).reason=="replace_confirmation" and FileAccess.get_file_as_bytes(moved.file_path)==original)
	var damaged:Dictionary=JSON.parse_string(later);damaged.payload+=" "
	assert(not moved.import_backup(JSON.stringify(damaged),true).ok and FileAccess.get_file_as_bytes(moved.file_path)==original)
	assert(not moved.import_backup('{"schema":1,"records":{}}',true).ok)
	var blank:=JSON.stringify({"schema":1,"records":{}})
	assert(not moved.import_backup(JSON.stringify({"kind":Record.BACKUP_KIND,"payload":blank,"sha256":blank.sha256_text()}),true).ok)
	assert(moved.import_backup(later,true).ok and moved.records==rec.records)
	assert(Record.new(moved.file_path).records==rec.records)
	var reloaded=Record.new(path)
	assert(reloaded.warning.is_empty() and reloaded.records==rec.records)
	var copy:Dictionary=reloaded.get_record(2,SiegeRankedDuel.RULESET,"standard");copy.best[0]=999
	assert(reloaded.get_record(2,SiegeRankedDuel.RULESET,"standard").best[0]!=999)
	var bad:="user://practice-record-bad.json";var f:=FileAccess.open(bad,FileAccess.WRITE)
	f.store_string('{"schema":1,"records":{"2:crossroads-ranked-v2:standard":{"plays":2,"wins":3,"draws":0,"best":[6,20,60]}}}');f.close()
	var bytes:=FileAccess.get_file_as_bytes(bad)
	var corrupt=Record.new(bad);assert(not corrupt.warning.is_empty() and corrupt.records.is_empty())
	var failed=Record.new("user://nonexistent-directory/record.json")
	var p4=complete(data,2,"veteran",SiegeRankedDuel.RULESET,failed,false)
	assert(not failed.record_completed(p4) and not p4.recorded and failed.records.is_empty())
	assert(not corrupt.record_completed(p4) and FileAccess.get_file_as_bytes(bad)==bytes)
	assert(corrupt.import_backup(later,true).reason=="local_preserved" and FileAccess.get_file_as_bytes(bad)==bytes)
	assert(failed.import_backup(later,true).reason=="write_failed" and failed.records.is_empty())
	print("NATIVE_TEAM_PRACTICE_RECORD PASS actual finished offline matches, separate dimensions, best score, duplicate prevention, exact checked transfer, replace confirmation, corrupt preservation and failed write")
	quit()
