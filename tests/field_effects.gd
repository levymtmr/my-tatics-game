extends SceneTree
func _initialize():run.call_deferred()
func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.activate_elemental()
	b.career.path="user://test-effects.cfg"
	b.reset_battle()
	var u=b.army[0]
	var v=b.army[1]
	var q=Vector2i(4,3)
	u.p=q
	b.begin()
	b.open("basic")
	var hp=v.hp
	await b.finish(v)
	assert(b.after_action and b.mode=="move" and v.hp<hp)
	var mp=u.mp
	hp=v.hp
	await b.finish(v)
	assert(u.mp==mp and v.hp==hp)
	b.cursor=q+Vector2i.DOWN
	await b.confirm()
	assert(b.mode=="orient")
	b.tap(b.ORIENT.get_center())
	assert(u.p==q+Vector2i.DOWN and not b.after_action and b.turn==1)
	while b.mode=="enemy":await process_frame
	b.reset_battle()
	u=b.army[0]
	v=b.army[1]
	u.p=q
	b.begin()
	b.skill=11
	b.open("ultimate")
	hp=v.hp
	await b.finish(v)
	assert(v.hp<hp and b.walls.size()==5 and b.after_action)
	assert(b.elevation(q)==22 and b.range_at(q,3)==4)
	assert(b.cell_at(b.screen(q))==q)
	assert(b.step_cost(q+Vector2i.DOWN,q)==2)
	assert(b.step_cost(q,q+Vector2i.DOWN)==1)
	v.root=0
	b.reset_battle()
	u=b.army[0]
	v=b.army[1]
	u.p=Vector2i(0,0)
	v.p=q
	b.affect_ground(11,q,0,false)
	for w in [u,v]:
		var origin=q+Vector2i.DOWN*2
		v.p=Vector2i(5,3)
		assert(q not in b.reachable_from(origin,w))
		assert(q in b.reachable_from(origin+Vector2i.UP,w))
	b.affect_ground(25,v.p,1,false)
	assert(b.submerged(v.p) and b.range_at(v.p,3)==2)
	b.open("ultimate")
	for id in [5,12]:
		b.skill=id
		var damage=b.calculate(v)[1]
		b.pools.erase(v.p)
		assert(b.calculate(v)[1]==damage+2)
		b.pools[v.p]=2
	b.affect_ground(5,v.p,1,false)
	assert(v.mark==2 and v.tired==2 and v.p in b.sparks)
	b.affect_ground(12,v.p,1,false)
	assert(v.p in b.ice and v.p not in b.sparks and b.reachable_from(v.p,v)==[v.p])
	b.affect_ground(18,v.p,0,false)
	assert(v.p not in b.ice and v.p in b.mist)
	b.affect_ground(22,v.p,0,false)
	assert(v.p not in b.mist)
	b.health(v,-v.hp)
	assert(b.fallen.size()==1)
	await create_timer(0.9).timeout
	assert(b.fallen.is_empty())
	print("Movimento pós-ação, altura, água, choque, gelo e queda OK")
	quit()
