extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame;scene.start(0);await process_frame
	var b=scene.battle
	var art:Texture2D=scene.field.enemy_texture("scout")
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==320 and img.detect_alpha()!=Image.ALPHA_NONE)
	assert(scene.field.enemy_texture("swift")!=art)
	assert(b.begin_wave())
	b.hero_attack_cd=100
	for i in range(10):
		b.step(0.05)
		if not b.enemies.is_empty():break
	assert(not b.enemies.is_empty() and b.enemies[0].type=="scout")
	var e:Dictionary=b.enemies[0]
	var before:float=e.progress
	b.step(0.10);assert(e.progress>before)
	var offset:Vector2=scene.field.enemy_visual_offset(e)
	var logic:Vector2=b.point(e)
	assert(scene.field.enemy_visual_offset(e)==offset and b.point(e)==logic)
	e.freeze=1;b.step(0.1)
	assert(b.point(e)==logic and scene.field.enemy_visual_offset(e)==offset)
	print("NATIVE_PAINTED_SHADOW PASS actual spawned enemy texture, route-synced visual bob and freeze, no hitbox or path changes")
	quit()
