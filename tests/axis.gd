extends SceneTree
func _initialize():run.call_deferred()
func press(b,key):
	var e=InputEventJoypadButton.new()
	e.button_index=key
	e.pressed=true
	b._input(e)

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.activate_elemental()
	b.career.profession=1
	b.career.path="user://axis-test.cfg"
	b.reset_battle()
	b.open("home")
	assert("Atualizações" not in b.options() and "Histórico de versões" not in b.options())
	for origin in ["home","pause"]:
		b.open(origin)
		b.tap(b.menu_rect(2 if origin=="home" else 1).get_center())
		assert(b.mode=="settings" and b.options()[4]=="Atualizações")
		b.tap(b.menu_rect(5).get_center())
		assert(b.mode=="history")
		b.tap(b.menu_rect(2).get_center())
		assert(b.mode=="settings" and b.choice==5)
		b.back()
		assert(b.mode==origin)
	b.open("classes")
	press(b,JOY_BUTTON_DPAD_DOWN)
	press(b,JOY_BUTTON_A)
	assert(b.clan_pick==1)
	press(b,JOY_BUTTON_DPAD_RIGHT)
	press(b,JOY_BUTTON_DPAD_RIGHT)
	press(b,JOY_BUTTON_A)
	assert(b.art_pick==6)
	press(b,JOY_BUTTON_DPAD_DOWN)
	assert(b.choice==10)
	press(b,JOY_BUTTON_DPAD_DOWN)
	assert(b.choice==13)
	press(b,JOY_BUTTON_DPAD_DOWN)
	assert(b.choice==7)
	for i in 6:
		b.tap(b.menu_rect(9+i).get_center())
		assert(b.choice==9+i and b.mode=="classes")
	var u=b.army[0]
	u.p=Vector2i(3,3)
	b.army[1].p=Vector2i(-1,-1)
	b.army[2].p=Vector2i(7,7)
	for id in [6,20]:
		b.skill=id
		b.open("ultimate" if id==6 else "spell")
		assert(b.submerged(u.p) and b.reach()==4)
		for d in b.DIR:
			u.look=d
			for k in 4:
				b.camera_step(k*PI/2)
				for q in b.diamonds:
					var delta=q-u.p
					var valid=delta!=Vector2i.ZERO and delta.x*d.y==delta.y*d.x
					assert(b.in_reach(q)==valid)
		u.look=Vector2i.RIGHT
		b.army[1].p=u.p+Vector2i.RIGHT*2
		assert(b.allowed(b.army[1]) and not b.in_reach(u.p+Vector2i.RIGHT*3))
		b.army[1].p=Vector2i(-1,-1)
		u.p=Vector2i(2,0)
		assert(b.reach()==4 and not b.in_reach(Vector2i(7,0)))
		u.p=Vector2i(3,3)
	print("Mira frontal e traseira, árvore e opções OK")
	quit()
