extends SceneTree
func _initialize():run.call_deferred()

func arrive(b):
	var e=b.expedition
	for j in 60:
		if not e.district.route:break
		e.tick(b,0.41)
	assert(not e.district.route)

func visit(b,id):
	var e=b.expedition
	var d=e.district
	e.command(b,6)
	for j in id:e.command(b,3)
	e.command(b,4)
	arrive(b)
	assert(d.active and d.room==id and d.pos==d.THRESHOLD)
	e.command(b,6)
	e.command(b,4)
	arrive(b)
	assert(d.pos==d.COUNTER and e.town.page==d.PAGES[id])

func leave(b):
	var e=b.expedition
	var d=e.district
	var id=d.room
	e.command(b,5)
	assert(e.town.page=="" and d.room==id)
	e.command(b,5)
	arrive(b)
	assert(d.room==d.STREET and d.context()==id)

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	var k=b.career
	k.activate_elemental()
	k.path="user://test-towns.cfg"
	k.profession=0
	b.open("home")
	b.choose()
	b.set_process(false)
	var e=b.expedition
	var t=e.town
	var d=e.district
	for i in 5:
		e.pos=e.CAMPS[i]
		b.tap(t.HOME.get_center())
		assert(d.active and d.region==i and d.room==-1)
		for q in d.targets.values():assert(d.nav.get_id_path(d.pos,q).size()>0)
		var before=d.pos
		b.tap(d.offset(b)+e.project(before+Vector2i.RIGHT))
		arrive(b)
		assert(d.pos==before+Vector2i.RIGHT)
		for person in [d.GUIDE,d.LOCAL]:
			d.go(b,d.targets[person],person)
			arrive(b)
			assert(not d.message.is_empty())
		d.go(b,d.targets[d.GIFT],d.GIFT)
		arrive(b)
		assert(k.gifts[i]==0 and k.bag[i+2]==1 and not d.targets.has(d.GIFT))
		visit(b,0)
		k.coins=12
		e.command(b,3)
		e.command(b,3)
		e.command(b,4)
		e.command(b,4)
		assert(k.bag[i+2]==2 and k.coins==0)
		leave(b)
		k.inventory.fill(0)
		k.inventory[i]=1
		visit(b,1)
		e.command(b,4)
		assert(k.inventory[i]==0 and k.coins==t.price(i))
		leave(b)
		e.command(b,5)
		arrive(b)
		assert(not d.active and e.pos==e.CAMPS[i] and k.address.is_empty())
		e.engage(b,Vector2i(i*16+6,14))
		assert(b.army[1].skin==6+i)
		b.deploy_option(8)
		b.army[0].hp-=3
		b.army[0].mp-=2
		for v in b.army:
			if v.red:v.hp=0
		assert(b.check_result())
		b.choose()
		var saved=b.Career.new()
		saved.path=k.path
		saved.load_data()
		assert(saved.wounds==3 and saved.drain==2 and saved.bag==k.bag and saved.coins==k.coins)
		e.pos=e.CAMPS[i]
		b.tap(t.BAG.get_center())
		assert(t.page=="bag")
		e.command(b,4)
		assert(k.wounds==0 and k.drain==0 and k.bag[i+2]==1)
		e.command(b,5)
		k.bag.fill(0)
		k.wounds=4
		k.drain=4
		e.command(b,4)
		assert(not d.targets.has(d.GIFT))
		visit(b,2)
		e.command(b,4)
		assert(k.wounds==0 and k.drain==0)
		saved.load_data()
		assert(saved.address==[e.pos,2,d.COUNTER])
		e.enter(b)
		assert(d.active and d.room==2 and d.pos==d.COUNTER)
		e.command(b,5)
		arrive(b)
		e.command(b,5)
		arrive(b)
		assert(not d.active)
	print("Cinco cidades, 15 interiores, portas, cestas, lojas, vendas, repouso, mochila e persistência OK")
	quit()
