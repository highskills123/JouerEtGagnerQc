extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var normal:=SiegeSharedMatch.new(data,4);var wars:=SiegeTowerWarsMatch.new(data,4)
	var a:=SiegeSharedArena.new();root.add_child(a);a.size=Vector2(690,660);await process_frame
	var plain:=SiegeSharedProjection.geometry(normal.boards[0]);var ember:=SiegeSharedProjection.geometry(wars.boards[0])
	assert(plain.routes==ember.routes and plain.extent==ember.extent and plain.shrine==ember.shrine)
	assert(a.setup(plain) and a.terrain.art.resource_path==SiegeSharedTerrain.ART)
	assert(a.setup(ember) and a.terrain.art.resource_path==SiegeSharedTerrain.WARS_ART and a.terrain.art.get_size()==Vector2(1536,1536))
	for i in range(a.terrain.routes.size()):assert(a.terrain.routes[i].size()==ember.routes[i].size())
	var src:=Image.load_from_file("res://art_masters/ember-warforge-source.png")
	var master:=Image.load_from_file("res://art_masters/ember-warforge-master-4k.webp")
	var info:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art_masters/ember-warforge-source.json"))
	assert(src.get_size()==Vector2i(1254,1254) and master.get_size()==Vector2i(4096,4096) and info.master_is_upscaled)
	assert(FileAccess.get_sha256("res://art_masters/ember-warforge-source.png")==info.source_sha256)
	assert(a.setup(plain) and a.terrain.art.resource_path==SiegeSharedTerrain.ART)
	a.queue_free();await process_frame
	print("NATIVE_TOWER_WARS_ART PASS distinct original Ember Warforge runtime and enlarged 4K master; exact original route topology, shrine and normal shared arena unchanged")
	quit()
