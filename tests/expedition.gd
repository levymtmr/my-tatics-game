extends SceneTree
func _initialize():run.call_deferred()

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.activate_elemental()
	b.career.path="user://test-expedition.cfg"
	b.career.profession=1
	b.open("home")
	b.choose()
	b.set_process(false)
	var e=b.expedition
	assert(b.mode=="explore" and e.pos==e.CAMPS[0] and e.groups.size()==50)
	for q in e.groups:
		assert(e.nav.get_id_path(e.pos,q).size()>1)
		assert(e.point(e.camera()+e.project(q))==q)
		assert(e.groups[q].size() in [1,2,3])
	for camp in e.CAMPS:
		for q in e.nav.get_id_path(e.pos,camp):
			assert(q in e.roads)
			for enemy in e.groups:assert(b.distance(q,enemy)>e.radius(enemy))
	b.tap(e.MAP.get_center())
	assert(e.chart)
	e.command(b,1)
	e.command(b,4)
	assert(not e.chart and e.route.back()==e.CAMPS[1])
	for i in 16:e.tick(b,0.41)
	assert(e.pos==e.CAMPS[1] and e.route.is_empty())
	var pad=InputEventJoypadButton.new()
	pad.button_index=JOY_BUTTON_DPAD_LEFT
	pad.pressed=true
	b._input(pad)
	e.tick(b,0.41)
	e.tick(b,0.41)
	pad.pressed=false
	b._input(pad)
	e.tick(b,0.41)
	assert(e.pos==Vector2i(22,32) and not e.route)
	b.tap(e.MENU.get_center())
	assert(b.mode=="home")
	var loadback=b.Career.new()
	loadback.path=b.career.path
	loadback.load_data()
	assert(loadback.trail==e.pos)
	b.choose()
	var enemy=Vector2i(21,29)
	b.tap(e.camera()+e.project(enemy)-Vector2(0,45))
	assert(e.route.back()==enemy)
	for i in 4:e.tick(b,0.41)
	assert(b.mode=="deploy" and e.encounter==enemy and b.stage==1 and b.enemy_level==3)
	b.deploy_option(8)
	for v in b.army:
		if v.red:v.hp=0
	assert(b.check_result())
	assert(b.career.wins[6]==1 and b.career.inventory[1]==1)
	b.choose()
	assert(b.mode=="explore" and not e.active(b,enemy) and e.pos==enemy)
	loadback.load_data()
	assert(loadback.inventory[1]==1 and enemy in loadback.vanquished)
	e.pos=Vector2i(38,29)
	e.tick(b,0.2)
	assert(e.alert!=null)
	e.go(b,Vector2i(40,29))
	e.tick(b,0.41)
	e.tick(b,0.41)
	assert(e.alert==null)
	e.go(b,Vector2i(38,29))
	for i in 6:e.tick(b,0.41)
	assert(b.mode=="deploy" and b.stage==2 and b.army.size()==3)
	b.deploy_option(8)
	b.army[0].hp=0
	assert(b.check_result())
	b.choose()
	assert(e.pos==e.CAMPS[2] and b.career.wins[6]==1)
	for q in e.groups:
		if not e.active(b,q):continue
		e.engage(b,q)
		assert(b.mode=="deploy" and b.army.size()==e.groups[q].size()+1)
		for v in b.army:assert(v.p in b.diamonds)
		b.deploy_option(9)
		assert(b.mode=="explore" and e.pos==e.CAMPS[e.zone(q)])
	e.command(b,5)
	b.choice=3
	b.choose()
	assert(b.mode=="arenas")
	b.choose()
	assert(b.mode=="select" and b.solo==6 and b.army.size()==2 and e.encounter==null)
	print("Campanha, 50 encontros, cinco acampamentos, emboscada, recuo, saque, persistência e duelo OK")
	quit()
