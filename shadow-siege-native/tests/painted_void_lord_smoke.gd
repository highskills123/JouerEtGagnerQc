extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(5,true);await process_frame
	var b=scene.battle
	var f=scene.field
	var art:Texture2D=f.PAINTED_VOID_LORD
	assert(art==scene.enemy_portrait("boss") and art==f.enemy_texture("boss") and art.get_width()==896)
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(img.detect_alpha()!=Image.ALPHA_NONE)
	assert(b.begin_wave())
	assert("boss" in b.queue)
	b.queue.clear();b.hero_attack_cd=100
	b.spawn("boss")
	var e:Dictionary=b.enemies[0]
	assert(e.type=="boss" and f.enemy_walk_texture(e)==art)
	var before:float=e.progress;b.step(0.1);assert(e.progress>before)
	e.freeze=1.0;var pos:Vector2=b.point(e);b.step(0.2);assert(b.point(e)==pos)
	print("NATIVE_PAINTED_VOID_LORD PASS actual Eclipse boss portrait art and authentic route movement")
	quit()
