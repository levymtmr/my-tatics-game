extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	for i in 300:
		if b.result!="":break
		if b.turn<3:
			var u=b.army[b.turn]
			var best=999
			var victim
			var dest
			for p in b.moves():
				for v in b.army:
					if v.red and v.hp>0:
						var score=b.distance(p,v.p)*20+v.hp
						if score<best:
							best=score
							dest=p
							victim=v
			b.cursor=dest
			var e=InputEventJoypadButton.new()
			e.pressed=true
			e.button_index=JOY_BUTTON_A
			if dest!=u.p:b._input(e)
			b.cursor=victim.p
			if not b.target(victim):e.button_index=JOY_BUTTON_X
			b._input(e)
		else:await create_timer(0.4).timeout
	print(b.army)
	print(b.result,b.round_no)
	quit(int(b.result==""))
