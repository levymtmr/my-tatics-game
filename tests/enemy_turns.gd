extends SceneTree
func _initialize():run.call_deferred()
func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	var k=b.Career.new()
	b.career=k
	k.path="user://enemy-turns.cfg"
	k.activate_elemental()
	k.profession=2
	b.fast=true
	Engine.time_scale=12.0
	for skin in range(11,19):
		for second in (2 if skin>=14 else 1):
			b.reset_battle()
			b.army=[k.fighter(6),k.fighter(skin,true,5)]
			var u=b.army[1]
			b.army[0].p=Vector2i(2,3)
			u.p=Vector2i(4,3)
			if second:b.health(u,-ceili(u.max*0.5))
			b.wet.clear()
			b.ROCK.clear()
			b.army[0].hp=b.army[0].max
			b.turn=1
			b.spent=[0]
			b.begin()
			for j in 500:
				await process_frame
				if b.turn==0:break
			assert(b.turn==0 and not b.locked and b.round_no==2)
			assert(u.mp<u.maxmp)
	print("13 turnos completos de inimigos e chefes OK")
	quit()
