extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var before:String=scene.campaign.export_backup()
	scene.show_realms();await process_frame
	assert(scene.realm_buttons.size()==25)
	for i in range(25):
		var card:Button=scene.realm_buttons[i]
		assert(card.icon!=null and card.custom_minimum_size.y>=100)
		assert(card.disabled==(i>=scene.campaign.unlocked))
		assert(str(int(scene.catalog.maps[i].waves))+" waves" in card.text)
	assert(scene.realm_buttons[0].icon.resource_path.ends_with("sakura-gate-painted.webp"))
	assert(scene.realm_buttons[9].icon.resource_path.ends_with("crystal-abyss-painted.webp"))
	scene.realm_buttons[0].pressed.emit();await process_frame
	assert(scene.realm_index==0 and scene.battle.map.name=="Sakura Gate")
	assert(scene.campaign.export_backup()==before)
	print("NATIVE_REALM_GALLERY PASS 25 map cards, real terrain previews, lock states and actual campaign entry")
	quit()
