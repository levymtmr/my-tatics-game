extends SceneTree
func _initialize():run.call_deferred()

func pad(b,key):
	var e=InputEventJoypadButton.new()
	e.button_index=key
	e.pressed=true
	b._input(e)

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career.activate_elemental()
	b.career.path="user://test-turns.cfg"
	b.reset_battle()
	b.open("select")
	assert(b.turn_number==1 and b.announced==1)
	assert(b.turn_order(6)==[0,1,2,0,1,2])
	b.tap(Vector2(1040,45))
	assert(b.cursor==b.army[1].p)
	var u=b.army[0]
	var v=b.army[1]
	var q=Vector2i(4,3)
	b.skill=11
	b.aim("ultimate")
	assert(b.aim_target(Vector2i(7,7))==null)
	b.tap(b.screen(q))
	assert(b.armed and b.marked==q)
	var forecast=b.calculate(b.aim_target(q))
	assert(1 in forecast and forecast[1]<0)
	var hp=v.hp
	var mp=u.mp
	b.tap(b.CONFIRM.get_center())
	while b.locked:await process_frame
	assert(v.hp==hp+forecast[1] and u.mp==mp-b.cost(11))
	assert(q in b.walls and b.after_action)
	b.back()
	assert(b.mode=="orient")
	var front=u.look
	for k in 4:
		pad(b,JOY_BUTTON_DPAD_RIGHT)
		assert(u.look!=Vector2i.ZERO)
		if k<3:assert(u.look!=front)
	assert(u.look==front)
	b.camera_step(PI/2)
	for d in b.DIR:
		b.tap(b.direction_tip(d))
		assert(u.look==d)
	pad(b,JOY_BUTTON_A)
	assert(b.turn_number==2 and b.mode=="enemy")
	while b.mode=="enemy":await process_frame
	assert(b.turn_number==4 and b.announced==4 and b.round_no==2)
	b.reset_battle()
	b.open("basic")
	u=b.army[0]
	v=b.army[1]
	v.p=Vector2i(3,3)
	v.look=Vector2i.LEFT
	var front_hit=b.calculate(v)[1]
	v.look=Vector2i.RIGHT
	assert(b.calculate(v)[1]==front_hit-2)
	assert(not b.aim_target(q))
	b.health(v,-99)
	assert(b.turn_order(4)==[0,2,0,2])
	for id in [18,25,12,5,22,11]:
		b.reset_battle()
		b.skill=id
		b.aim("ultimate")
		var cell=Vector2i(1,2)
		var target=b.aim_target(cell)
		assert(target and target.has("ground") and b.calculate(target).is_empty())
		await b.finish(target)
		match id:
			18:assert(cell in b.fire)
			25:assert(cell in b.pools)
			12:assert(cell in b.mist)
			11:assert(cell in b.walls)
	print("Mira livre, rotação, costas, sequência de turnos e efeitos em área OK")
	quit()
