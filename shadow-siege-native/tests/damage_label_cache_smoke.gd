extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field;var font:Font=f.get_theme_default_font()
	assert(b.begin_wave());b.spawn("scout");var e:Dictionary=b.enemies[-1]
	b.hit(e,5.0,1.0,true)
	assert(b.damage_popups.size()==1)
	var popup:Dictionary=b.damage_popups[0];var first:Dictionary=f.damage_popup_presentation(popup,font)
	assert(first.label=="−5" and first.color==Color("#fbe3af") and first.width==font.get_string_size(first.label,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x)
	var count:int=f.damage_label_builds
	b.tick_fx(.04)
	assert(f.damage_popup_presentation(popup,font)==first and f.damage_label_builds==count)
	b.hit(e,3.0,1.0,true)
	assert(b.damage_popups.size()==1)
	var second:Dictionary=f.damage_popup_presentation(popup,font)
	assert(second.label=="−8" and f.damage_label_builds==count+1)
	var shield:Dictionary=f.damage_popup_presentation({"hp":0.0,"shield":6.0},font)
	assert(shield.label=="◇6" and shield.color==Color("#9ee9ff"))
	var mixed:Dictionary=f.damage_popup_presentation({"hp":7.0,"shield":3.0},font)
	assert(mixed.label=="−7  ◇3")
	for i in range(160):f.damage_popup_presentation({"hp":i+.75,"shield":0.0},font)
	assert(f.damage_label_cache.size()<=f.DAMAGE_LABEL_CACHE_CAP)
	print("NATIVE_DAMAGE_LABEL_CACHE PASS actual coalesced damage, exact labels/colors/width, immutable reuse and bounded cache")
	quit()
