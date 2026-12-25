extends SceneTree
func _initialize():
	run.call_deferred()
func touch(b,p):
	var event=InputEventScreenTouch.new()
	event.pressed=true
	event.position=p
	b._input(event)
func button(b,key=JOY_BUTTON_A):
	var event=InputEventJoypadButton.new()
	event.pressed=true
	event.button_index=key
	b._input(event)
func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.path="user://test-battle.cfg"
	b.reset_battle()
	touch(b,b.menu_rect(0).get_center())
	touch(b,b.menu_rect(0).get_center())
	b.deploy_option(8)
	assert(b.mode=="select")
	touch(b,b.screen(b.army[2].p))
	assert(b.turn==2 and b.mode=="actions")
	touch(b,b.menu_rect(0).get_center())
	touch(b,b.screen(Vector2i(2,1)))
	while b.locked:await process_frame
	assert(b.army[2].p==Vector2i(2,1))
	button(b,JOY_BUTTON_B)
	while b.locked:await process_frame
	assert(b.army[2].p==Vector2i(1,1))
	b.army[0].hp=9
	touch(b,b.screen(b.army[2].p))
	touch(b,b.menu_rect(2).get_center())
	touch(b,b.menu_rect(1).get_center())
	touch(b,b.screen(b.army[0].p))
	touch(b,b.CONFIRM.get_center())
	while b.locked:await process_frame
	assert(b.army[0].hp==13 and b.army[2].mp==7)
	for i in 300:
		if b.after_action:button(b,JOY_BUTTON_B)
		if b.mode=="orient":button(b)
		if b.result!="":break
		if b.turn<3:
			var u=b.army[b.turn]
			var best=999
			var victim
			var dest
			for p in b.moves():
				for v in b.army:
					if v.red and v.hp>0:
						var score=b.distance(p,v.p)*20+v.hp
						if score<best:
							best=score
							dest=p
							victim=v
			button(b)
			if dest!=u.p:
				button(b)
				b.cursor=dest
				button(b)
				while b.locked:await process_frame
			if b.target(victim):
				button(b,JOY_BUTTON_DPAD_DOWN)
				if u.mp>=4:
					button(b,JOY_BUTTON_DPAD_DOWN)
					button(b)
				button(b)
				b.cursor=victim.p
				button(b)
				button(b)
			else:button(b,JOY_BUTTON_X)
			while b.locked:await process_frame
		else:await create_timer(0.4).timeout
	print(b.army)
	print(b.result,b.round_no)
	quit(int(b.result==""))
