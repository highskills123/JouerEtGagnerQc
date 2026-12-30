extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b:=SiegeRuneDraftBattle.new(data,738);var a:=SiegeRuneDraftArena.new();root.add_child(a);a.size=Vector2(690,600);await process_frame
	a.setup_battle(b);await process_frame
	assert(a.terrain.art.get_size()==Vector2(1536,961) and a.terrain.routes[0]==PackedVector2Array(b.path))
	var distinct:Dictionary={}
	for id in SiegeRuneDraftBattle.POOL+["blade","spirit"]:
		var t:=a.actors.guardian_texture({"kind":id,"pose":0})
		assert(t!=null,id);distinct[t.resource_path]=true
	assert(distinct.size()==SiegeRuneDraftBattle.POOL.size()+2)
	for id in SiegeRuneDraftActors.DRAFT_IDLE:
		var img:=Image.load_from_file("res://assets/"+str(SiegeRuneDraftActors.DRAFT_IDLE[id])+".webp")
		assert(img.get_size()==Vector2i(768,768) and img.get_pixel(0,0).a<.01 and img.get_used_rect().size.y>500)
	var art:=Image.load_from_file("res://art_masters/runeforge-draft-source.png");var master:=Image.load_from_file("res://art_masters/runeforge-draft-master-4k.webp")
	assert(art.get_size()==Vector2i(1586,992) and master.get_size()==Vector2i(4096,2562))
	var boss_ids:Array[String]=["archivist","tempest"]
	for id in boss_ids:
		b.spawn(id);a.refresh_battle()
		var found:Dictionary={}
		for e in a.state.enemies:
			if e.kind==id:found=e;break
		assert(not found.is_empty() and a.actors.enemy_texture(found)!=null)
	# Existing animated guardians use actual pose methods, not new fake
	# movements for the eight static original portraits.
	assert(a.actors.guardian_texture({"kind":"quill","pose":2}).resource_path.ends_with("runic-quill-hd-2.webp"))
	assert(a.actors.guardian_texture({"kind":"etcher","pose":2}).resource_path.ends_with("etcher-hd-2.webp"))
	a.queue_free();await process_frame
	print("NATIVE_RUNE_DRAFT_ART PASS original distinct arena and 8 original guardian idle artworks with full alpha, all selectable towers and real boss art")
	quit()
