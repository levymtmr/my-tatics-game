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
	b.choose()
	b.choose()
	assert(b.mode=="deploy" and b.lineup.keys()==[6])
	b.inspect_at(b.zones[1])
	b.deploy_option(8)
	assert(b.mode=="select" and b.army.size()==3 and b.army[0].kind==6)
	b.open("home")
	b.choice=4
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
	assert(b.choice==8)
	b.Book.input_command(b,1)
	assert(b.choice==0)
	for i in 16:
		b.reset_battle()
		var hero=b.army[0]
		hero.p=Vector2i(3,4)
		b.springs.clear()
		b.army[1].p=Vector2i(5,4)
		hero.hp-=5
		b.begin()
		b.open("skills")
		b.tap(b.menu_rect(i).get_center())
		var id=b.Hero.IDS[i]
		assert(b.skill==id)
		var target=hero if id==3 else b.army[1]
		assert(b.allowed(target))
		var after=target.hp+b.calculate(target)[b.army.find(target)]
		b.army[1].stun=true
		await b.finish(target)
		assert(target.hp==after and hero.mp==hero.maxmp-b.PRICE[id])
		if id==8:assert(target.p==Vector2i(4,4))
		if id==16:assert(b.distance(hero.p,target.p)==1)
		if id==4:assert(hero.decoy==1)
		while b.mode=="enemy":await process_frame
	print("Herói único, formação, traje, duelo e 16 técnicas OK")
	quit()
