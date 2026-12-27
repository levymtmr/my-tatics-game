extends SceneTree
func _initialize():run.call_deferred()

func press(b,key):
	var e=InputEventJoypadButton.new()
	e.pressed=true
	e.button_index=key
	b._input(e)

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	var k=b.career
	k.activate_elemental()
	k.path="user://test-inventory.cfg"
	k.profession=1
	b.open("studio")
	b.set_process(false)
	b.choice=3
	press(b,JOY_BUTTON_A)
	var t=b.expedition.town
	assert(t.page=="bag")
	var p=t.pack
	var base=k.traveler()
	press(b,JOY_BUTTON_A)
	assert(k.traveler().power==base.power+1)
	press(b,JOY_BUTTON_X)
	assert(p.items(k).is_empty())
	press(b,JOY_BUTTON_X)
	press(b,JOY_BUTTON_DPAD_DOWN)
	press(b,JOY_BUTTON_DPAD_RIGHT)
	assert(p.index==6)
	press(b,JOY_BUTTON_A)
	assert(k.equipped[0]==0)
	k.vanquished[Vector2i.ONE]=true
	b.tap(p.ACTION.get_center())
	assert(k.traveler().power==base.power+2)
	var copy=b.Career.new()
	copy.path=k.path
	copy.load_data()
	assert(copy.equipped==k.equipped and copy.trail==k.trail)
	b.tap(p.slot(0).get_center())
	b.tap(p.ACTION.get_center())
	assert(k.traveler().power==base.power)
	b.tap(p.cell(3).get_center())
	b.tap(p.ACTION.get_center())
	k.wounds=base.max
	b.tap(p.ACTION.get_center())
	assert(k.equipped[3]==3)
	k.bag[0]=1
	b.tap(p.filter_rect(1).get_center())
	b.tap(p.ACTION.get_center())
	assert(k.bag[0]==0 and k.wounds==base.max-12)
	press(b,JOY_BUTTON_B)
	assert(t.page=="" and b.mode=="studio")
	print("Inventário, controle, toque, persistência e bônus OK")
	quit()
