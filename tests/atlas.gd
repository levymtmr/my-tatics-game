extends SceneTree

func _initialize():
	var atlas=preload("res://elemental.gd")
	for sheet in atlas.SUITS:
		var pixels=sheet.get_image()
		for i in 16:
			var r=atlas.region(i)
			assert(Rect2(Vector2.ZERO,sheet.get_size()).encloses(r))
			assert(r.has_point(atlas.PIVOT[i]))
			var bounds=pixels.get_region(r).get_used_rect()
			assert(bounds.size.x>100 and bounds.size.y>80)
	for row in 16:
		var sheet=atlas.MAGIC[int(row/6)]
		var pixels=sheet.get_image()
		for i in 4:
			var r=atlas.effect_region(row,i)
			assert(Rect2(Vector2.ZERO,sheet.get_size()).encloses(r))
			assert(pixels.get_region(r).get_used_rect().get_area()>4000)
	print("32 poses e 64 quadros de efeitos dentro das folhas OK")
	quit()
