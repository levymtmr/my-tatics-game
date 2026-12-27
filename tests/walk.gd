extends SceneTree
func _initialize():run.call_deferred()

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.activate_elemental()
	b.career.profession=0
	b.reset_battle()
	b.open("move")
	var hero=b.Hero
	for i in 8:
		var sheet=hero.WALK[i]
		var pixels=sheet.get_image()
		assert(hero.RECTS[i].size()==16)
		for rect in hero.RECTS[i].slice(4,8):
			assert(Rect2(Vector2.ZERO,sheet.get_size()).encloses(rect))
			assert(pixels.get_region(rect).get_used_rect().size.y>135)
	for i in 5:assert(hero.walk_frame(i*0.25)==[1,2,3,0,1][i])
	var origin=Vector2i(1,3)
	var dest=Vector2i(3,3)
	b.army[0].p=origin
	b.start=origin
	b.fast=false
	assert(is_equal_approx(b.walk_seconds(origin,dest),0.70))
	b.walls[dest]=1
	assert(b.walk_seconds(origin,dest)>0.70)
	b.walls.clear()
	# Let the scene finish loading before measuring the two-tile trip.
	await create_timer(0.70).timeout
	assert(dest in b.moves())
	var now=Time.get_ticks_msec()
	await b.jump(dest)
	print("2 casas em ",Time.get_ticks_msec()-now," ms")
	assert(Time.get_ticks_msec()-now>=1300)
	assert(b.army[0].p==dest and not b.locked)
	b.fast=true
	assert(is_equal_approx(b.walk_seconds(origin,dest),0.52))
	await b.jump(origin)
	assert(b.army[0].p==origin and not b.locked)
	b.turn=1
	await b.jump(Vector2i(4,3))
	assert(b.army[1].p==Vector2i(4,3) and not b.locked)
	print("32 poses, passos por casa, desnível, retorno e adversário OK")
	quit()
