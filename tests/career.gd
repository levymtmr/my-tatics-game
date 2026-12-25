extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	var c=b.Career.new()
	c.path="user://test-rpg.cfg"
	b.career=c
	b.open("missions")
	b.choice=4
	b.choose()
	assert(b.mode=="missions")
	b.choice=0
	b.choose()
	for i in 3:
		b.deploy_option(i+3)
		b.inspect_at(b.zones[i])
	b.deploy_option(8)
	assert(c.party==[3,4,5] and b.mode=="select")
	for m in 5:
		c.mission=m
		b.reset_battle()
		for u in b.army:
			assert(u.p not in b.ROCK and b.unit(u.p)==u)
		b.open("select")
		for i in range(4,b.army.size()):b.army[i].hp=0
		b.army[3].hp=1
		b.army[0].p=Vector2i(4,3)
		b.open("skills")
		b.choice=1
		b.choose()
		b.confirm()
		b.confirm()
		while b.locked:await process_frame
		assert(b.result=="Vitória" and c.clears==m+1)
	c.student=3
	assert(c.learn(0) and c.learn(2) and not c.learn(2))
	var other=b.Career.new()
	other.path=c.path
	other.load_data()
	assert(other.party==c.party and other.training[3]==5 and other.clears==5)
	assert(other.level(3)==6 and other.points(3)==1)
	c.mission=0
	b.reset_battle()
	assert(b.skills(b.army[0])==[7,10,6] and b.power(b.army[0],7)==9)
	b.army[0].mp=1
	b.open("skills")
	b.choose()
	assert(b.mode=="skills")
	b.army[0].p=Vector2i(2,3)
	b.finish()
	if b.mode=="orient":b.advance_turn()
	assert(b.army[0].mp==10)
	b.army[3].p=Vector2i(3,2)
	b.open("basic")
	assert(b.calculate(b.army[3])[3]==-2)
	print("OK campanha, MP, cobertura, domínio e gravação")
	quit()
