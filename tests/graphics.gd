# Run with a graphics driver at the project's 1360x720 reference resolution.
extends SceneTree
var b
func _initialize():run.call_deferred()
func render():
	b.queue_redraw()
	for frame in 4:await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func run():
	b=load("res://main.tscn").instantiate()
	b.settings_path="user://graphics-test.cfg"
	root.add_child(b)
	b.career=b.Career.new()
	b.career.activate_elemental()
	b.career.profession=1
	b.reset_battle()
	b.open("select")
	b.set_process(false)
	b.clock=8.0
	var fx=b.atmosphere
	var moves=b.moves()
	fx.quality=0
	var original=await render()
	var hud=Rect2i(60,36,232,35)
	for mode in [1,2]:
		fx.quality=mode
		var shot=await render()
		assert(fx.active and fx.composite.visible)
		assert(fx.volume.size==[Vector2i.ZERO,Vector2i(340,180),Vector2i(510,270)][mode])
		# Compare with the same terrain beneath the translucent interface.
		fx.composite.visible=false
		await RenderingServer.frame_post_draw
		var no_grade=root.get_texture().get_image()
		assert(no_grade.get_region(hud).get_data()==shot.get_region(hud).get_data())
		fx.composite.visible=true
		var land=Rect2i(290,120,230,120)
		assert(original.get_region(land).get_data()!=shot.get_region(land).get_data())
		assert(b.moves()==moves)
	var before=b.world.pass_view.get_texture().get_image()
	b.world.impact=Vector2i(3,3)
	b.world.impact_time=b.clock-0.35
	await render()
	assert(b.world.pulse and b.moves()==moves)
	assert(before.get_data()!=b.world.pass_view.get_texture().get_image().get_data())
	b.clock+=1.0
	await render()
	assert(not b.world.pulse)
	var restored=b.world.pass_view.get_texture().get_image()
	if before.get_data()!=restored.get_data():
		var count=0
		for y in before.get_height():
			for x in before.get_width():
				if before.get_pixel(x,y)!=restored.get_pixel(x,y):count+=1
		print("Pixels distintos após impacto ",count)
		assert(count==0)
	b.open("home")
	await render()
	assert(not fx.composite.visible)
	print("Gráficos, HUD, deformação reversível e movimento OK")
	b.queue_free()
	await process_frame
	quit()
