extends SceneTree
func _initialize():run.call_deferred()
func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	var k=b.career
	k.activate_elemental()
	k.profession=1
	k.path="user://test36.cfg"
	b.open("home")
	b.choose()
	b.set_process(false)
	var e=b.expedition
	var d=e.district
	var t=e.town
	var f=t.forge
	for x in 80:
		for y in 64:
			var q=Vector2i(x,y)
			assert(e.atlas.cell(e,e.atlas.point(e,q))==q)
	for i in 5:
		e.pos=e.CAMPS[i]
		d.enter(b)
		e.command(b,6)
		for j in 3:e.command(b,3)
		e.command(b,4)
		for j in 16:e.tick(b,0.45)
		assert(t.page=="forge" and d.pos==d.targets[d.SMITH])
		e.command(b,5)
		d.active=false
	t.open(b,"forge")
	k.equipped[0]=0
	k.equipped[2]=2
	k.stock[0]=1
	k.coins=400
	var base=k.traveler()
	e.command(b,4)
	assert(not f.pending and k.coins==400)
	k.inventory.fill(10)
	for j in 2:
		for lv in 3:
			e.command(b,4)
			assert(f.pending)
			b.tap(f.ACTION.get_center())
			assert(k.Gear.level(k,j*2)==lv+1)
		e.command(b,6)
	assert(k.inventory==[6,6,8,6,6] and k.coins==232)
	var loaded=b.Career.new()
	loaded.activate_elemental()
	loaded.path=k.path
	loaded.load_data()
	assert(loaded.tempered==k.tempered and loaded.traveler().power==base.power+2 and loaded.traveler().max==base.max+8)
	t.open(b,"sell")
	e.command(b,6)
	for j in 2:e.command(b,4)
	assert(k.stock[0]==0 and k.Gear.level(k,0)==3)
	t.back(b)
	for i in 5:
		var boss=Vector2i(8+16*i,1)
		e.pos=e.CAMPS[i]
		e.command(b,6)
		e.command(b,8)
		assert(e.atlas.target(e)==boss)
		e.command(b,5)
		assert(e.is_boss(boss) and e.rank(b,boss)>e.rank(b,e.CAMPS[i]))
		e.engage(b,boss)
		b.deploy_option(8)
		var u=b.army[1]
		assert(u.skin==14+i)
		b.turn=1
		b.mode="enemy"
		b.start=u.p
		var before=b.enemy_art(u)
		b.health(u,-ceili(u.hp/2.0))
		assert(before!=b.enemy_art(u) and u.movement==3)
		var plan=b.enemy_plan(u)
		assert(plan.dest in b.moves() and plan.victim==b.army[0] and u.p==b.start)
		for v in b.army:
			if v.red:v.hp=0
		e.finish(b,true)
		assert(e.drops.size()>=1)
	b.army=[k.fighter(6),k.fighter(11,true)]
	b.army[0].p=Vector2i(3,3)
	b.army[0].look=Vector2i.LEFT
	b.army[1].p=Vector2i(3,2)
	b.start=b.army[1].p
	b.wet.clear()
	b.base_levels.clear()
	b.ROCK.clear()
	for x in 7:
		for y in 7:b.diamonds[Vector2i(x,y)]=[]
	assert(b.enemy_plan(b.army[1]).dest==Vector2i(4,3))
	b.fire[Vector2i(4,3)]=3
	assert(b.enemy_plan(b.army[1]).dest!=Vector2i(4,3))
	print("Ferreiros, reforços, cópias, 5120 coordenadas, chefes, fases e IA OK")
	quit()
