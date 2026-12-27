extends SceneTree

func _initialize():
	var atlas=preload("res://elemental.gd")
	var wood=preload("res://woodland.gd")
	var sheets=atlas.SUITS+atlas.FOES+atlas.MAGIC+wood.SHEETS+[preload("res://meadow.png"),preload("res://grove.png")]
	for id in sheets.size():
		var sheet=sheets[id]
		var pixels=sheet.get_image()
		var frames=atlas.RECTS[id]
		assert(frames.size()==(16 if id<14 else (12 if id==14 else 2)))
		for i in frames.size():
			var r=frames[i]
			assert(Rect2(Vector2.ZERO,sheet.get_size()).encloses(r))
			for j in i:assert(not r.intersects(frames[j]))
			var bounds=pixels.get_region(r).get_used_rect()
			assert(bounds.get_area()>800)
			if id<8:assert(bounds.size.x>59 and bounds.size.y>38)
	var used=[]
	for row in 16:
		var strip=atlas.STRIPS[row]
		assert(strip not in used)
		used.append(strip)
		for i in 4:assert(atlas.effect_region(row,i)==atlas.RECTS[8+int(strip/4)][strip%4*4+i])
	for row in 8:
		for i in 4:assert(wood.source(row,i)==atlas.RECTS[12+int(row/4)][row%4*4+i])
	print("128 poses, 64 efeitos, 32 quadros ambientais e 14 recortes de cenário OK")
	quit()
