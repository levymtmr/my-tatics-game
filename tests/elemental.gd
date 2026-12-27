extends SceneTree
func _initialize():run.call_deferred()
func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.path="user://elemental-regression.cfg"
	b.career.formations={0:{0:Vector2i(1,1),6:Vector2i(1,5),2:Vector2i(1,3)}}
	b.career.activate_elemental()
	b.reset_battle()
	b.open("home")
	assert(b.career.profession==-1)
	b.choose()
	assert(b.mode=="classes")
	b.choice=1
	b.choose()
	b.choice=5
	b.choose()
	b.choice=7
	b.choose()
	assert(b.mode=="explore")
	b.expedition.engage(b,Vector2i(11,23))
	assert(b.mode=="deploy" and b.lineup.keys()==[6])
	b.inspect_at(b.zones[1])
	b.deploy_option(8)
	assert(b.mode=="select" and b.army.size()==3 and b.army[0].kind==6)
	b.open("home")
	b.choice=3
	b.choose()
	assert(b.mode=="arenas")
	b.choose()
	assert(b.solo==6 and b.army.size()==2)
	b.open("studio")
	b.choice=1
	b.choose()
	b.choice=2
	b.choose()
	var c=b.Career.new()
	c.path=b.career.path
	c.load_data()
	assert(c.outfit==1 and c.party==[6])
	b.open("book")
	b.Book.input_command(b,1)
	assert(b.choice==1 and c.profession==1 and c.starter==6)
	b.Book.input_command(b,0)
	assert(b.choice==0 and b.Hero.IDS.size()==6)
	for path in 4:
		b.career.profession=path
		for level in 4:
			b.career.wins[6]=level
			assert(b.career.unlocked().size()==level+3)
	b.career.profession=0
	for i in 6:
		b.reset_battle()
		var hero=b.army[0]
		hero.p=Vector2i(1,4)
		b.springs.clear()
		b.army[1].p=Vector2i(4,4)
		hero.hp-=5
		b.begin()
		b.open("skills")
		var id=b.skills(hero)[i]
		b.tap(b.menu_rect(i).get_center())
		assert(b.skill==id)
		var v=b.army[1]
		var target=hero if id==3 else v
		if id==4:target=b.aim_target(Vector2i(2,4))
		else:assert(b.allowed(target))
		var cost=b.cost(id)
		if id==20:
			v.p=Vector2i(4,5)
			assert(not b.allowed(v))
			v.p=Vector2i(5,4)
			assert(b.allowed(v) and b.reach()==4)
		if id==4:hero.mark=2
		await b.finish(target)
		assert(hero.mp==hero.maxmp-cost)
		match id:
			20:assert(v.stun)
			6:assert(v.p==Vector2i(7,4))
			16:assert(b.distance(hero.p,v.p)==1)
			11:assert(b.walls=={Vector2i(4,4):1,Vector2i(5,4):2,Vector2i(6,4):3})
			3:assert(hero.hp==hero.max-1)
			4:
				var clone=b.army.back()
				assert(clone.hp==1 and clone.mark==2 and clone.mp==hero.mp)
				if b.after_action:b.back()
				b.advance_turn()
				assert(b.army[b.turn]==clone and b.mode=="select")
				b.confirm()
				assert(b.mode=="actions" and 4 not in b.skills(clone))
				b.health(clone,-1)
				assert(b.unit(clone.p)==null)
	print("Classes, progresso, clone jogável e seis jutsus OK")
	quit()
