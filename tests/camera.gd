extends SceneTree
func _initialize():run.call_deferred()

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	for m in 5:
		b.career.mission=m
		b.prepare()
		for page in ["deploy","select"]:
			b.open(page)
			var gate=b.world.outskirts.filter(func(item):return item[1]==9)[0][0]
			var initial=b.world.project(gate)
			var origin=b.world.project(Vector2(3,3))
			var before=b.army.map(func(v):return v.p)
			var start=b.cursor
			for side in 4:
				var event
				if side%2==0:
					event=InputEventScreenTouch.new()
					event.position=b.CAM[1].get_center()
				else:
					event=InputEventJoypadButton.new()
					event.button_index=JOY_BUTTON_RIGHT_SHOULDER
				event.pressed=true
				b._input(event)
				assert(b.rotating)
				while b.rotating:await process_frame
				assert(b.facing==(side+1)%4 and b.cursor==start)
				var offset=b.world.project(gate)-origin
				var expected=(initial-origin)*Vector2(1,72.0/31)
				expected=expected.rotated((side+1)*PI/2)
				assert((offset*Vector2(1,72.0/31)).distance_to(expected)<0.01)
				assert(b.army.map(func(v):return v.p)==before)
				for q in b.diamonds:
					assert(b.cell_at(b.screen(q))==q)
				b.cursor=Vector2i(3,3)
				b.move_cursor(1)
				assert(b.screen(b.cursor).x>680)
				b.cursor=start
				for q in b.moves():assert(q not in b.ROCK)
	print("Câmera, direção, toque e colisões OK")
	quit()
