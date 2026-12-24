extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var before:String=scene.campaign.export_backup()
	var hero:String=scene.chosen_hero
	scene.show_collection();await process_frame
	assert(scene.collection_preview_label.text==scene.catalog.heroes[hero].name)
	scene.collection_preview_next.pressed.emit();await process_frame
	assert(scene.preview_hero!=hero and scene.chosen_hero==hero)
	assert(scene.collection_previews.ember.texture==scene.hero_portrait(scene.preview_hero,"ember"))
	scene.collection_preview_next.pressed.emit();await process_frame
	assert(scene.collection_previews.ember.texture==scene.hero_portrait(scene.preview_hero,"ember"))
	scene.collection_preview_next.pressed.emit();await process_frame
	assert(scene.preview_hero=="sora" and scene.collection_previews.ember.texture==scene.hero_portrait("sora","ember"))
	scene.collection_preview_next.pressed.emit();await process_frame
	assert(scene.collection_previews.ember.texture is AtlasTexture and scene.collection_previews.ember.texture.region.position.y==scene.catalog.heroRows.find(scene.preview_hero)*64)
	scene.skin_slot="guardian";scene.show_collection();await process_frame
	assert(scene.collection_preview_label.text=="Blade Guardian")
	scene.collection_preview_prev.pressed.emit();await process_frame
	assert(scene.preview_guardian==scene.catalog.guardianRows[-1])
	var index:int=scene.catalog.guardianRows.find(scene.preview_guardian)
	for id in scene.collection_previews:
		assert(scene.collection_previews[id].texture.region.position.y==index*64)
	assert(scene.collection_ornaments.size()==6 and scene.campaign.export_backup()==before)
	scene.collection_preview_next.pressed.emit()
	assert(scene.preview_guardian=="blade")
	print("NATIVE_SKIN_PREVIEW PASS all hero and guardian rows, wrap navigation, real skin layers, no equipment/save mutation")
	quit()
