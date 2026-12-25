extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	# This source-only check compares Godot's actual imported image to
	# the original decoded WebP at the full native dimensions.
	var baseline={"dawnwatch-keep":3610668,"spirit-forest":3512338,"threefold-citadel":3412756,"sakura-gate":3373924,"emberglass-palace":3332828}
	var before:=0;var after:=0
	for name in baseline:
		var path:="res://assets/%s-painted.webp" % name
		var cfg:=ConfigFile.new()
		assert(cfg.load(path+".import")==OK and cfg.get_value("params","compress/mode")==1)
		assert(float(cfg.get_value("params","compress/lossy_quality"))>=0.99)
		var source:=Image.new()
		assert(source.load_webp_from_buffer(FileAccess.get_file_as_bytes(path))==OK)
		var texture:Texture2D=load(path)
		var img:Image=texture.get_image()
		if img.is_compressed():img.decompress()
		source.convert(Image.FORMAT_RGB8);img.convert(Image.FORMAT_RGB8)
		assert(source.get_size()==Vector2i(1920,1536) and img.get_size()==source.get_size())
		var a:PackedByteArray=source.get_data();var b:PackedByteArray=img.get_data()
		var sum:=0.0;var count:=0;var high:=0
		for i in range(0,a.size(),31):
			var d:=absi(int(a[i])-int(b[i]))
			sum+=d*d;count+=1
			if d>10:high+=1
		var psnr:=99.0 if sum==0 else 10.0*log(65025.0/(sum/count))/log(10.0)
		assert(psnr>=44.0 and float(high)/count<.005)
		var bytes:=FileAccess.get_file_as_bytes(str(cfg.get_value("remap","path"))).size()
		assert(bytes>0 and bytes<int(baseline[name])*0.60)
		before+=int(baseline[name]);after+=bytes
		print("NATIVE_MAP_COMPRESSION ",name," psnr=",psnr," bytes=",bytes)
	print("NATIVE_PAINTED_MAP_COMPRESSION PASS five unchanged dimensions, original masters retained, imported bytes ",before," -> ",after)
	quit()
