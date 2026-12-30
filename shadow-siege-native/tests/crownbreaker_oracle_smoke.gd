extends SceneTree
func _initialize()->void:call_deferred("run")
func pose(b:SiegeCrownbreakerBattle,a:SiegeCrownbreakerActors,expected:int)->void:
	var row:Dictionary=SiegeLocalCombatProjection.snapshot(b).enemies[0]
	assert(row.action_pose==expected and a.enemy_texture(row).resource_path.ends_with("crown-prism-oracle-hd-%d.webp"%expected))
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var before:=JSON.stringify(data);var b:=SiegeCrownbreakerBattle.new(data,"akira")
	b.begin_wave();b.queue.clear();b.spawn("prismoracle");var e:Dictionary=b.enemies[0]
	var actors:=SiegeCrownbreakerActors.new();root.add_child(actors);actors.prewarm_boss("prismoracle");pose(b,actors,0)
	var hashes:Dictionary={}
	for i in range(4):
		var tex:=actors.texture("crown-prism-oracle-hd-%d"%i);assert(tex.get_width()==896 and tex.get_height()==896)
		hashes[tex.get_image().get_data().hex_encode().sha256_text()]=true
	assert(hashes.size()==4)
	b.hit(e,e.max_hp*.26,1.0,true);b.update_boss(e,.01);pose(b,actors,1);assert(e.oracle_charge>0)
	b.update_boss(e,2.9);pose(b,actors,2);assert(e.shield>0 and b.oracle_seals_released==1 and b.enemies.size()==1)
	b.resolve_oracle_seal(e);assert(b.oracle_seals_released==1)
	b.update_boss(e,.5);pose(b,actors,3)
	b.hit(e,e.max_hp*.36,1.0,true);b.update_boss(e,.8);pose(b,actors,1)
	assert(b.cast(Vector2i(b.point(e).round())) and e.oracle_charge==0 and b.oracle_seals_broken==1);pose(b,actors,3)
	assert(b.oracle_seals_released==1 and JSON.stringify(data)==before)
	actors.queue_free();await process_frame
	print("NATIVE_CROWN_ORACLE PASS four distinct original poses, real successful seal, duplicate prevented, actual hero interrupt skips release; catalogue untouched")
	quit()
