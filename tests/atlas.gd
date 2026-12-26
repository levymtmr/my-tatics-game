extends SceneTree

func _initialize():
	var atlas=preload("res://elemental.gd")
	var sheets=atlas.SUITS+atlas.FOES+[preload("res://arcane.png"),preload("res://nature.png"),preload("res://essence.png"),preload("res://meadow.png"),preload("res://grove.png")]
	for id in sheets.size():
		var sheet=sheets[id]
		var pixels=sheet.get_image()
		var frames=atlas.RECTS[id]
		assert(frames.size()==[16,16,16,16,16,16,16,16,24,24,16,12,2][id])
		for i in frames.size():
			var r=frames[i]
			assert(Rect2(Vector2.ZERO,sheet.get_size()).encloses(r))
			for j in i:assert(not r.intersects(frames[j]))
			var bounds=pixels.get_region(r).get_used_rect()
			assert(bounds.get_area()>4000)
			if id<8:assert(bounds.size.x>100 and bounds.size.y>70)
	for row in 16:
		for i in 4:assert(atlas.effect_region(row,i)==atlas.RECTS[8+int(row/6)][row%6*4+i])
	print("128 poses, 64 efeitos e 14 recortes de cenário OK")
	quit()
