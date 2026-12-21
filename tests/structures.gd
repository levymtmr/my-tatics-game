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
			assert(b.foundations.size()==4*b.Fields.BUILDINGS[m].size())
			assert(b.ROCK.size()==b.foundations.size()+b.Fields.PROPS[m].size())
			for q in b.diamonds:
				assert(b.cell_at(b.screen(q))==q)
			for q in b.high:assert(q not in b.ROCK)
			for q in b.foundations:
				assert(q in b.ROCK and q not in b.zones)
				for d in [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]:
					if q+d in b.diamonds and q+d not in b.ROCK:assert(b.near_object(q+d,true))
	print("Construções e toque OK")
	quit()
