extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	for k in 3:
		var b=load("res://main.tscn").instantiate()
		root.add_child(b)
		b.career=b.Career.new()
		b.reset_battle()
		b.turn=k
		b.army[k].p=Vector2i(4,3)
		b.springs.clear()
		b.army[4].p=Vector2i(5,4)
		var ally=b.army[(k+1)%3]
		ally.p=Vector2i(5,2)
		b.begin()
		b.open("skills")
		b.choice=b.options().size()-2
		b.choose()
		assert(b.mode=="ultimate")
		var expected=b.calculate(b.army[3])
		assert(expected[3]==[-8,-5,-6][k])
		assert(expected.size()==(1 if k==0 else 2))
		b.confirm()
		assert(b.armed and not b.locked)
		b.back()
		assert(b.army[k].mp==12 and b.mode=="skills")
		b.aim("ultimate")
		b.confirm()
		b.confirm()
		while b.locked:await process_frame
		assert(ally.hp==ally.max)
		assert(b.army[k].mp==5)
		for id in expected:assert(b.army[id].hp==b.army[id].max+expected[id])
		assert(b.army[4].hp==(8 if k==0 else 5))
		b.queue_free()
	print("Previsões e impactos conferidos")
	quit()
