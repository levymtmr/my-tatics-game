extends SceneTree
func _initialize():run.call_deferred()
func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.activate_elemental()
	b.career.path="user://test-rooms.cfg"
	b.career.profession=0
	b.open("home")
	b.choose()
	b.set_process(false)
	var e=b.expedition
	var areas={}
	var gates=0
	var cells=0
	for x in e.SIZE.x:
		for y in e.SIZE.y:
			var q=Vector2i(x,y)
			var key=e.Room.index(q)
			areas[key]=q
			var p=e.Room.origin(key)+e.project(q)
			assert(Rect2(100,156,1160,458).has_point(p))
	for id in areas:
		e.pos=areas[id]
		e.load_room(b)
		var room=e.current
		for q in room.flags:
			cells+=1
			assert(e.point(e.camera()+e.project(q))==q)
			var f=room.flags[q]
			assert(f.walkable==not e.nav.is_point_solid(q))
			if f.is_water:assert(not f.walkable and not f.blocks_los)
		for d in room.exits:
			var pair=room.exits[d]
			assert(e.Room.index(pair[1])==id+d)
			assert(room.flags[pair[0]].is_trigger)
			gates+=1
	assert(cells==5120 and gates>0)
	e.pos=e.CAMPS[0]
	e.load_room(b)
	var origin=e.camera()
	e.go(b,e.pos+Vector2i.ONE)
	assert(e.route.size()==1)
	e.tick(b,0.1)
	assert(e.camera()==origin and e.feet()!=origin+e.project(e.pos))
	e.tick(b,0.5)
	assert(e.pos==e.CAMPS[0]+Vector2i.ONE)
	var pair=e.current.exits[Vector2i.RIGHT]
	e.pos=pair[0]
	b.tap(e.current.arrow(Vector2i.RIGHT))
	assert(e.route.back()==pair[1])
	e.tick(b,0.52)
	assert(e.camera()!=origin and e.pos==pair[1])
	b.open("home")
	b.reset_battle()
	b.open("move")
	b.start=b.army[0].p
	for q in b.moves():
		var last=b.start
		var price=0
		for step in b.move_path(b.start,q,b.army[0]):
			assert(b.distance(last,step)==1)
			price+=b.step_cost(last,step)
			last=step
		assert(last==q and price<=b.move_budget(b.army[0]))
	b.fast=true
	var destination=b.moves().back()
	assert(destination!=b.start)
	b.tap(b.screen(destination))
	assert(b.mode=="move" and b.armed and not b.locked and b.army[0].p==b.start)
	b.tap(b.screen(destination))
	assert(b.locked)
	await create_timer(1.7).timeout
	assert(b.army[0].p==destination)
	print(areas.size()," salas, ",gates," saídas, 5120 células, câmera fixa, diagonal e PM OK")
	quit()
