extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var scene=load("res://main.tscn")
	var b=scene.instantiate()
	b.settings_path="user://terrain-test.cfg"
	root.add_child(b)
	assert(b.depth_order.size()==81)
	for q in b.depth_order:
		assert(b.cell_at(b.screen(q))==q)
		assert(b.screen(q).y>=90 and b.screen(q).y<690)
	for clip in b.sound.clips.values():assert(clip.get_length()>0.0)
	assert(is_equal_approx(b.sound.clips["combate"].get_length(),60.0))
	assert(not b.sound.battling)
	var initial=[b.grid,b.sound.music,b.sound.effects]
	var graphics=b.atmosphere.quality
	assert(b.options().size()==6 and "Como jogar" not in b.options())
	b.tap(b.menu_rect(2).get_center())
	assert(b.mode=="settings")
	b.tap(b.menu_rect(6).get_center())
	for i in 3:b.tap(b.menu_rect(i).get_center())
	b.back()
	assert(b.mode=="home")
	b.queue_free()
	await process_frame
	b=scene.instantiate()
	b.settings_path="user://terrain-test.cfg"
	root.add_child(b)
	assert(b.atmosphere.quality==(graphics+1)%3)
	assert([b.grid,b.sound.music,b.sound.effects]==[not initial[0],not initial[1],not initial[2]])
	b.open("select")
	assert(b.sound.battling and not b.sound.enabled_track("vale"))
	b.back()
	b.tap(b.menu_rect(1).get_center())
	assert(b.mode=="settings")
	b.tap(b.menu_rect(6).get_center())
	for i in 3:b.tap(b.menu_rect(i).get_center())
	b.back()
	assert(b.mode=="pause" and b.sound.battling)
	b.choose()
	assert(b.mode=="select")
	b.army[0].p=Vector2i(0,0)
	b.begin()
	assert(Vector2i(-1,-1) in b.moves())
	print("OK 81 casas, áudio, opções persistentes e pausa")
	quit()
