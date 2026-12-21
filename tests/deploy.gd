extends SceneTree
func _initialize():run.call_deferred()
func touch(b,p,pressed):
	var e=InputEventScreenTouch.new()
	e.position=p
	e.pressed=pressed
	b._input(e)
func click(b,p):
	touch(b,p,true)
	touch(b,p,false)
func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.path="user://formation-test.cfg"
	for m in 5:
		b.career.mission=m
		b.prepare()
		for q in b.zones+b.ROCK+b.high:
			assert(q in b.diamonds and b.cell_at(b.screen(q))==q)
		for q in b.zones:assert(q not in b.ROCK)
		for v in b.army:assert(v.p in b.diamonds and v.p not in b.ROCK)
		click(b,b.screen(b.army[3].p))
		assert(not b.threat.is_empty())
		click(b,b.deploy_rect(0).get_center())
		click(b,b.screen(b.zones[1]))
		assert(b.lineup[0]==b.zones[1] and b.lineup[1]==b.zones[0])
		touch(b,b.deploy_rect(5).get_center(),true)
		var drag=InputEventScreenDrag.new()
		drag.position=b.screen(b.zones[2])
		b._input(drag)
		touch(b,drag.position,false)
		assert(5 in b.lineup)
		b.deploy_option(5)
		b.deploy_command(6)
		b.deploy_option(8)
		assert(b.mode=="deploy" and b.lineup.size()==2)
		b.deploy_option(2)
		b.deploy_command(4)
		b.deploy_command(7)
		assert(b.mode=="select")
		var c=b.Career.new()
		c.path=b.career.path
		c.load_data()
		assert(c.formations[m]==b.lineup)
		b.career.party=[0,1,2]
	var legacy=ConfigFile.new()
	legacy.set_value("jade","party",[3,4,5])
	legacy.set_value("jade","wins",[0,0,0,1,2,3])
	legacy.set_value("jade","clears",3)
	legacy.save(b.career.path)
	b.career.load_data()
	assert(b.career.level(5)==4 and b.career.clears==3 and b.career.formations.is_empty())
	b.career.mission=0
	b.reset_battle()
	b.open("basic")
	b.army[0].p=b.high[0]
	b.army[3].p=Vector2i(4,0)
	assert(b.calculate(b.army[3])[3]==-4)
	b.army[0].p=Vector2i(1,0)
	assert(b.calculate(b.army[3])[3]==-3)
	print("5 mapas OK")
	quit()
