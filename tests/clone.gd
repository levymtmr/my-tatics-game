extends SceneTree

func _initialize():run.call_deferred()

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.path="user://clone-test.cfg"
	b.career.party=[6,1,2]
	b.career.style[6]=4
	b.reset_battle()
	b.army[0].p=Vector2i(3,3)
	b.begin()
	b.skill=4
	b.aim("ultimate")
	var ninja=b.army[0]
	var enemy=b.army[3]
	await b.finish(enemy)
	assert(ninja.decoy==b.round_no and ninja.mp==ninja.maxmp-7)
	b.turn=3
	b.open("enemy")
	b.normal=true
	b.art=0
	enemy.power=8
	var protected=b.calculate(ninja)[0]
	ninja.decoy=0
	assert(b.calculate(ninja)[0]==protected-3)
	ninja.decoy=b.round_no
	var hp=ninja.hp
	b.hits=b.calculate(ninja)
	b.impact(enemy,ninja)
	assert(ninja.hp==hp+protected and ninja.decoy==0)
	print("Clone personalizado, custo e proteção de uso único OK")
	quit()
