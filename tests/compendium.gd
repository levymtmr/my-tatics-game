extends SceneTree
func _initialize():run.call_deferred()

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.path="user://compendium-test.cfg"
	b.career.party=[6,0,1]
	b.reset_battle()
	var before=b.army.duplicate(true)
	b.open("book")
	var count=b.ARTS.size()
	assert(count==30)
	for data in [b.PRICE,b.COLORS,b.STRENGTH,b.sound.CAST,b.Book.DETAILS,b.Book.STEPS]:assert(data.size()==count)
	for i in count:
		var r=b.Book.rect("book",i)
		b.tap(r.get_center())
		assert(b.choice==i and b.Book.STEPS[i].split("|").size()==3)
		b.tap(b.Book.PAUSE.get_center())
		assert(b.demo_pause)
		b.tap(Vector2(869,391))
		assert(is_equal_approx(b.demo_time,b.Book.LENGTH*0.5))
		b.tap(b.Book.REPLAY.get_center())
		assert(not b.demo_pause and b.demo_time==0)
		if i%10==9:b.tap(b.Book.NEXT.get_center())
	assert(b.choice==9 and before==b.army)
	b.tap(b.Book.BACK.get_center())
	assert(b.mode=="home")
	for id in range(18,count):
		var basic=id in b.Book.BASIC
		b.career.style[5 if basic else 6]=id
		b.reset_battle()
		var caster=b.army[0]
		var v=b.army[3]
		caster.p=Vector2i(3,3)
		b.begin()
		b.skill=id
		b.aim("spell" if basic else "ultimate")
		assert(id in b.skills(caster) and b.allowed(v))
		var after=v.hp+b.calculate(v)[3]
		b.fire[v.p]=1
		await b.finish(v)
		assert(v.hp==after)
		match id:
			18,26:assert(b.fire[v.p]==2)
			19,21,24:assert(v.root==1)
			23:assert(v.mp==8)
			25:assert(v.p not in b.fire)
			27:assert(v.stun)
			28:assert(caster.guard)
			29:assert(v.mark==2)
	print("30 demonstrações, controles e 12 golpes em batalha OK")
	quit()
