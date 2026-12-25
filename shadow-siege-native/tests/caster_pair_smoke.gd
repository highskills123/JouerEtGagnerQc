extends SceneTree
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var data:=FileAccess.get_file_as_string("res://tests/fixtures/v640-casters-prep.json")
	var cp=CP.new("user://caster-pair.json")
	assert(cp.import_checkpoint(data,scene.catalog,1).is_empty())
	var b=cp.restore_checkpoint(scene.catalog,1)
	assert(b.gold==5 and b.towers.size()==2 and b.hero_cell==Vector2(9,1))
	assert(b.begin_wave())
	var frames:Dictionary={"frost":{},"flame":{}}
	var launched:Dictionary={"frost":false,"flame":false}
	var impacted:Dictionary={"frost":false,"flame":false}
	for i in range(250):
		b.step(0.05)
		for t in b.towers:
			var frame:int=b.archer_frame(t.id)
			if frame>=0:frames[t.type][frame]=true
		for a in b.arrows:launched[a.source.type]=true
		for f in b.attack_fx:
			if f.kind=="frost_impact":impacted.frost=true
			if f.kind=="ember_impact":impacted.flame=true
		if b.phase!="wave":break
	assert(frames.frost.size()==4 and frames.flame.size()==4)
	assert(launched.frost and launched.flame and impacted.frost and impacted.flame)
	var art:Texture2D=preload("res://scripts/field.gd").FLAME_BOLT_ART
	var pixels:=art.get_image()
	if pixels.is_compressed():pixels.decompress()
	assert(art.get_width()==768 and art.get_height()==256 and pixels.detect_alpha()!=Image.ALPHA_NONE)
	assert(cp.discard())
	print("NATIVE_CASTER_PAIR PASS exact prior preparation, four actual frames per guardian, both genuine projectile impacts")
	quit()
