extends SceneTree
func _initialize():run.call_deferred()

func key(b,k):
	var e=InputEventJoypadButton.new()
	e.button_index=k
	e.pressed=true
	b._input(e)

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.path="user://tatical-ninja-test.cfg"
	for page in ["home","pause","end"]:
		b.open(page)
		key(b,JOY_BUTTON_DPAD_DOWN)
		assert(b.choice==1)
		key(b,JOY_BUTTON_DPAD_UP)
		assert(b.choice==0)
	b.open("home")
	key(b,JOY_BUTTON_DPAD_UP)
	key(b,JOY_BUTTON_A)
	assert(b.mode=="book" and b.options().size()==31)
	key(b,JOY_BUTTON_B)
	b.tap(b.menu_rect(6).get_center())
	assert(b.mode=="studio")
	key(b,JOY_BUTTON_DPAD_RIGHT)
	key(b,JOY_BUTTON_DPAD_DOWN)
	key(b,JOY_BUTTON_DPAD_RIGHT)
	b.tap(b.menu_rect(7).get_center())
	var c=b.Career.new()
	c.path=b.career.path
	c.load_data()
	assert(c.style[0]==1 and c.style[1]==1)
	b.career=c
	b.prepare()
	b.deploy_option(10)
	b.inspect_at(b.zones[1])
	b.deploy_option(8)
	assert(6 in c.party)
	b.turn=c.party.find(6)
	var u=b.army[b.turn]
	assert(u.title=="Sora" and b.skills(u)==[17,16])
	u.p=Vector2i(3,3)
	b.begin()
	var victim=b.army[3]
	var dest=b.blink_cell(u,victim)
	b.skill=16
	b.aim("ultimate")
	assert(b.allowed(victim))
	await b.finish(victim)
	assert(u.p==dest and b.unit(dest)==u and b.distance(dest,victim.p)==1)
	b.turn=c.party.find(6)
	b.begin()
	b.skill=17
	b.aim("spell")
	victim.hp=11
	var mp=victim.mp
	await b.finish(victim)
	assert(victim.mp==mp-2 and victim.root==1)
	b.reset_battle()
	b.open("ultimate")
	b.skill=4
	await b.finish(b.army[3])
	assert(b.army[0].decoy==1)
	print("Menu, criador, selo, presas e clones OK")
	quit()
