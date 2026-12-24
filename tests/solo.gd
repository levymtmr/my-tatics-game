extends SceneTree

func _initialize():run.call_deferred()

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	var c=b.career
	c.path="user://solo-test.cfg"
	c.party=[4,0,3]
	c.formations[0]={4:Vector2i(1,3),0:Vector2i(1,5),3:Vector2i(1,1)}
	b.open("home")
	b.tap(b.menu_rect(4).get_center())
	assert(b.mode=="duels")
	b.tap(b.menu_rect(4).get_center())
	assert(b.army.size()==2 and b.solo==4 and b.army[0].kind==4)
	b.army[1].hp=1
	b.army[0].p=Vector2i(4,3)
	b.open("basic")
	await b.finish(b.army[1])
	assert(b.result=="Vitória")
	var saved=b.Career.new()
	saved.path=c.path
	saved.load_data()
	assert(saved.level(4)==2 and saved.duels[4]==1 and saved.level(0)==1)
	assert(saved.clears==0 and saved.party==[4,0,3] and saved.formations==c.formations)
	b.choose()
	assert(b.mode=="duels")
	b.back()
	await process_frame
	c.wins[4]=9
	b.prepare()
	assert(b.solo==-1 and b.army[0].lv==10 and b.enemy_level==7)
	assert(b.army[3].lv==7 and b.army[3].max==17)
	b.deploy_option(4)
	b.deploy_option(7)
	assert(b.enemy_level==1)
	b.open("duels")
	for k in 6:
		b.open("duels")
		b.choice=k
		b.choose()
		assert(b.army.size()==2 and b.army[1].lv==c.level(k))
	b.army[0].hp=0
	b.check_result()
	assert(b.result=="Derrota" and c.duels[5]==0)
	print("Duelos, progresso individual, campanha e escala OK")
	quit()
