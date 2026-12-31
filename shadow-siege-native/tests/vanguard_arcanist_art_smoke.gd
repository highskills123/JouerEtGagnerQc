extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var a:=SiegeVanguardActors.new();root.add_child(a)
	var atlas:=a.ARCANIST_ATLAS;assert(atlas.get_size()==Vector2(1536,1536))
	var image:=atlas.get_image();assert(image.get_format()==Image.FORMAT_RGBA8 or image.has_mipmaps()==false)
	var unique:Dictionary={};var slots:Dictionary={}
	for i in range(9):
		var mode:="idle" if i==0 else ("walk" if i<5 else "attack")
		var pose:=-1 if i==0 else ((i-1) if i<5 else (i-5))
		var frame:=a.fighter_texture({"kind":"arcanist","mode":mode,"pose":pose}) as AtlasTexture
		assert(frame!=null and frame.atlas==atlas and frame.get_size()==Vector2(512,512) and frame.filter_clip)
		assert(frame.region.position==Vector2(i%3,floori(float(i)/3.0))*512)
		var crop:=image.get_region(Rect2i(frame.region))
		assert(crop.get_pixel(0,0).a<.05 and crop.get_pixel(511,511).a<.05)
		var key:=crop.get_data().hex_encode().sha256_text();assert(not unique.has(key));unique[key]=true
		slots[i]=frame
	assert(a.fighter_texture({"kind":"arcanist","mode":"fallen","pose":-1})==slots[0])
	assert(a.fighter_texture({"kind":"arcanist","mode":"attack","pose":2})==slots[7])
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeVanguardMatch.new(data,1);var b:=m.boards[0] as SiegeVanguardBoard
	assert(b.recruit(0,6,"arcanist") and b.begin_wave());var walk:=false;var attack:=false
	for tick in range(3000):
		b.step(1.0/30.0)
		var frame:Dictionary=SiegeVanguardProjection.snapshot(m,0).fighters[0]
		if frame.mode=="walk":walk=true;assert(a.fighter_texture(frame)==slots[1+int(frame.pose)])
		if frame.mode=="attack":attack=true;assert(a.fighter_texture(frame)==slots[5+int(frame.pose)])
		if walk and attack and b.ranged_impacts>0:break
	assert(walk and attack and b.ranged_impacts>0)
	a.queue_free();await process_frame
	print("NATIVE_VANGUARD_ARCANIST_ART PASS nine original transparent atlas frames, actual walking and channel and staff release poses selected from real fighter state")
	quit()
