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
	key(b,JOY_BUTTON_DPAD_UP)
	key(b,JOY_BUTTON_DPAD_UP)
	key(b,JOY_BUTTON_A)
	assert(b.mode=="book" and b.options().size()==31)
	key(b,JOY_BUTTON_B)
	b.tap(b.menu_rect(5).get_center())
	assert(b.mode=="studio")
	key(b,JOY_BUTTON_DPAD_RIGHT)
	key(b,JOY_BUTTON_DPAD_DOWN)
	key(b,JOY_BUTTON_DPAD_RIGHT)
	b.tap(b.menu_rect(12).get_center())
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
	if b.after_action:b.back()
	if b.mode=="orient":b.advance_turn()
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
	# Migrate a pre-0.13 appearance, then verify each control in isolation.
	c.style=[1,3,1,2,0,17,16]
	c.wins[6]=4
	assert(c.save())
	b.career=b.Career.new()
	b.career.path=c.path
	b.career.load_data()
	assert(b.career.style[7]==3 and b.career.style[8]==2)
	b.open("studio")
	b.tap(b.menu_rect(0).get_center())
	assert(b.entry!=null)
	b.entry.text="Lótus Azul"
	b.entry.text_submitted.emit(b.entry.text)
	for row in range(1,12):
		var prior=b.draft.duplicate()
		b.tap(b.menu_rect(row).get_center())
		for i in prior.size():
			assert((prior[i]!=b.draft[i])==(i==b.Book.SLOTS[row]))
	b.tap(b.menu_rect(13).get_center())
	assert(b.mode=="select" and b.solo==6 and b.army[0].title=="Lótus Azul")
	assert(b.skills(b.army[0])==[18,24])
	c.load_data()
	assert(c.style==b.draft and c.title(6)=="Lótus Azul" and c.level(6)==5)
	b.career=c
	c.party=[0,1,2]
	c.formations={}
	b.open("studio")
	b.tap(b.menu_rect(14).get_center())
	assert(b.mode=="deploy" and 6 in b.lineup and b.selected==6)
	b.deploy_option(8)
	assert(b.skills(b.army[c.party.find(6)])==[18,24])
	print("Menu, criador, selo, presas e clones OK")
	quit()
