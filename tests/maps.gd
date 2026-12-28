extends SceneTree
func _initialize():run.call_deferred()

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.activate_elemental()
	b.career.profession=0
	b.career.path="user://test-maps-career.cfg"
	assert(b.options().size()==6)
	var spawn=Vector2i(1,4)
	var q=Vector2i(2,3)
	var snapshot={"biome":0,"tiles":{Vector2i(3,4):1},"levels":{q:2},"hero":spawn,"foes":{Vector2i(5,3):0}}
	var file=ConfigFile.new()
	file.set_value("campos","0",snapshot)
	b.arenas_data.path="user://legacy-map.cfg"
	assert(file.save(b.arenas_data.path)==OK)
	b.choice=3
	b.choose()
	assert(b.mode=="arenas" and b.arenas_data.saved_maps[0]==snapshot)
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
	print("Campo antigo, duelo, XP, altura e alcance OK")
	quit()
