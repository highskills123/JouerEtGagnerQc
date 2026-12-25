extends SceneTree
func _initialize()->void:call_deferred("run")
func check(f,b)->void:
	var links:Dictionary=f.visual_support_links()
	for e in b.enemies:
		assert(links.lantern.get(e.id,{})==b.lantern_source(e))
		assert(links.mirror.get(e.id,[])==b.mirror_guards(e))
		assert(links.lattice.get(e.id,{})==b.lattice_source(e))
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var f=scene.field
	var b=scene.battle
	assert(b.begin_wave())
	for i in range(18):b.spawn("scout")
	check(f,b)
	var ordinary:Dictionary=f.visual_support_links()
	assert(ordinary.lantern.is_empty() and ordinary.mirror.is_empty() and ordinary.lattice.is_empty())
	b.spawn("warden");var warden:Dictionary=b.enemies[-1]
	b.spawn("lattice");var lattice:Dictionary=b.enemies[-1]
	b.spawn("empress");var empress:Dictionary=b.enemies[-1]
	empress.boss_phase=1
	b.spawn("reflection");var reflection:Dictionary=b.enemies[-1];reflection.mirror_owner=empress.id
	var linked:Dictionary=f.visual_support_links()
	assert(linked.lantern.size()>0 and linked.lattice.has(lattice.id) and linked.mirror.has(empress.id))
	check(f,b)
	warden.freeze=1.0;lattice.freeze=1.0;reflection.hp=0
	check(f,b)
	var lost:Dictionary=f.visual_support_links()
	assert(lost.lantern.is_empty() and lost.lattice.is_empty() and lost.mirror.is_empty())
	warden.freeze=0.0;lattice.freeze=0.0;reflection.hp=10
	for e in b.enemies:
		if e.type!="warden":e.progress=4.0
	check(f,b)
	print("NATIVE_VISUAL_SUPPORT_SNAPSHOT PASS all live support relationships, status, position and normal-wave fast path")
	quit()
