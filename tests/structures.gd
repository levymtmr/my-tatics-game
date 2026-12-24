extends SceneTree
func _initialize():run.call_deferred()
func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	for m in 5:
		b.career.mission=m
		b.prepare()
		for page in ["deploy","select"]:
			b.open(page)
			assert(b.foundations.is_empty() and b.ROCK.is_empty())
			for q in b.diamonds:
				assert(b.cell_at(b.screen(q))==q)
			for q in b.wet+b.mud+b.springs+b.grass+b.high:
				assert(q in b.diamonds)
			for q in b.world.river:
				assert((q in b.diamonds)==(q in b.wet))
			for q in b.diamonds:
				for step in [Vector2i.RIGHT,Vector2i.DOWN]:
					var d=Vector2(step)*0.5
					assert(b.world.tile_uv(q,d,0,0)==b.world.tile_uv(q+step,-d,0,0))
			for i in b.wet.size():
				assert(b.wet[i] not in b.high)
				if i>0:assert(b.distance(b.wet[i-1],b.wet[i])==1)
	print("Terreno aberto, rios e toque OK")
	quit()
