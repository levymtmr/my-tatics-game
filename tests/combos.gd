extends SceneTree

func _initialize():run.call_deferred()

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.path="user://combos-test.cfg"
	b.reset_battle()
	var hero=b.army[0]
	var foe=b.army[3]
	hero.p=Vector2i(2,3)
	foe.p=Vector2i(3,3)
	b.open("basic")
	foe.guard=true
	assert(b.counter(hero,foe,b.calculate(foe)[3]))
	foe.look=Vector2i.RIGHT
	assert(b.calculate(foe)[3]==-5 and not b.counter(hero,foe,-5))
	foe.look=Vector2i.UP
	assert(b.calculate(foe)[3]==-4)
	foe.look=Vector2i.LEFT
	foe.guard=false
	b.open("spell")
	b.skill=1
	assert(b.calculate(foe)[3]==-5)
	b.skill=7
	assert(b.push_target(hero,foe)==Vector2i(4,3))
	b.mud.append(Vector2i(4,3))
	assert(b.collision(hero,foe))
	b.career.focus[0]=true
	b.open("ultimate")
	b.skill=4
	b.finish(foe)
	assert(0 in b.seals and b.danger(foe.p) and foe.hp==11)
	var paid=hero.mp
	b.interrupt(0)
	assert(hero.mp==paid+3 and b.seals.is_empty())
	b.turn=0
	hero.mp=12
	b.open("ultimate")
	b.skill=4
	b.finish(foe)
	b.release_seals(false)
	assert(foe.hp==0 and b.seals.is_empty())
	b.reset_battle()
	b.army[0].p=Vector2i(1,4)
	b.finish()
	assert(not b.career.scrolls[0])
	b.check_result(true)
	assert(not b.career.scrolls[0] and 5 not in b.skills(b.army[0]))
	print("Flanco, guarda, água, lama, selos e campo sem pergaminho OK")
	quit()
