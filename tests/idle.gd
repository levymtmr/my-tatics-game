extends SceneTree

func _initialize():
	var hero=preload("res://elemental.gd")
	for enemy in [-1,0,1,2,3,4,5]:
		for y in hero.ROWS:
			for x in hero.COLS:
				var previous=Vector2.ZERO
				for frame in 541:
					var offset=hero.rest_offset(Vector2(x,y),frame/60.0,enemy)*hero.HEIGHT
					if y>=0.66:assert(offset==Vector2.ZERO)
					if frame>0:assert(previous.distance_to(offset)<0.07)
					previous=offset
	print("Repouso contínuo e pés fixos OK")
	quit()
