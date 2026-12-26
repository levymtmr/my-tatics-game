extends SceneTree
func _initialize():run.call_deferred()

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.activate_elemental()
	b.career.profession=0
	b.career.path="user://test-maps-career.cfg"
	var m=b.maker
	m.path="user://test-editor.cfg"
	b.choice=6
	b.choose()
	assert(b.mode=="maker" and b.diamonds.size()==81)
	m.act(b,13)
	if m.clear_pending:m.act(b,13)
	m.act(b,11)
	var q=Vector2i(2,3)
	var spawn=Vector2i(1,4)
	m.act(b,7)
	b.tap(b.screen(spawn))
	m.act(b,8)
	b.tap(b.screen(Vector2i(6,2)))
	assert(b.army.size()==3)
	m.act(b,5)
	for i in 3:b.tap(b.screen(q))
	assert(b.levels(q)==3)
	m.act(b,12)
	assert(b.levels(q)==2)
	m.act(b,1)
	b.tap(b.screen(Vector2i(3,4)))
	assert(b.submerged(Vector2i(3,4)))
	m.act(b,14)
	var snapshot=m.data.duplicate(true)
	m.act(b,15)
	assert(b.mode=="select" and b.army.size()==3 and b.army[0].p==spawn)
	for cell in b.diamonds:
		assert(b.diamonds[cell]==b.world.ring(Vector2(cell),0.5,b.elevation(cell)))
	for v in b.army:
		if v.red:b.health(v,-99)
	assert(b.check_result() and b.career.clears==0 and b.career.wins[6]==0)
	b.choose()
	assert(b.mode=="maker" and m.data==snapshot)
	m.act(b,16)
	b.maker=load("res://map_maker.gd").new()
	b.maker.path=m.path
	b.choice=3
	b.choose()
	assert(b.mode=="arenas" and b.maker.saved_maps[0]==snapshot)
	b.choice=5
	b.choose()
	assert(b.solo==6 and b.army.size()==2 and b.army[0].p==spawn and b.army[1].p==Vector2i(5,3))
	assert(b.levels(q)==2 and b.submerged(Vector2i(3,4)))
	var origin=Vector2i(0,3)
	b.army[0].p=origin
	for i in 4:
		b.affect_ground(11,origin,0,false)
		assert(b.elevation(origin)==mini(3,i+1)*22)
		assert(b.step_cost(origin+Vector2i.RIGHT,origin)==1+mini(3,i+1))
	b.open("ultimate")
	for id in [6,20,4,16,28,11,12]:
		b.skill=id
		assert(b.reach()==b.base_reach())
	for id in [18,25,5,22]:
		b.skill=id
		assert(b.reach()==b.base_reach()+3)
	b.open("basic")
	assert(b.reach()==b.army[0].reach)
	b.health(b.army[1],-99)
	assert(b.check_result() and b.career.duels[6]==1 and b.career.clears==0)
	b.prepare()
	assert(not b.custom and b.walls.is_empty())
	print("Editor, arquivo, duelo, XP, altura e alcance OK")
	quit()
