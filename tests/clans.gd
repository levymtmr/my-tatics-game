extends SceneTree
func _initialize():run.call_deferred()

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	var c=b.Career.new()
	b.career=c
	c.activate_elemental()
	c.path="user://clans-test.cfg"
	var old=ConfigFile.new()
	old.set_value("jade","profession",2)
	old.set_value("jade","wins",[0,0,0,0,0,0,5])
	old.save(c.path)
	c.load_data()
	assert(c.profession==-1 and c.level(6)==6)
	c.wins[6]=0
	var group=[]
	for clan in 4:
		for first in c.SHARED:
			c.profession=clan
			c.starter=first
			assert(c.unlocked().size()==3 and first in c.unlocked())
			for id in b.Hero.IDS:assert(id in c.path_ids())
		group.append(c.fighter(6))
	assert(group[0].max<group[1].max and group[0].defense<group[1].defense)
	assert(b.power(group[0],20)>b.power(group[1],20))
	assert(group[1].maxmp>group[0].maxmp and b.power(group[1],3)==6)
	assert(group[2].power>group[0].power and group[2].magic<group[3].magic)
	assert(b.defended(group[2],4,-1)<b.defended(group[0],4,-1))
	assert(b.defended(group[2],4,1)==b.defended(group[0],4,1))
	b.reset_battle()
	b.open("select")
	b.round_no=2
	assert(b.move_budget(b.army[0])==1)
	assert(b.turn_order(6)==[0,0,1,2,0,1])
	b.advance_turn()
	assert(b.wind_extra and b.turn==0 and b.move_budget(b.army[0])==2)
	assert(b.turn_order(5)==[0,1,2,0,1])
	b.open("history")
	assert(b.history.size()>20 and b.history[0][0]==ProjectSettings.get_setting("application/config/version"))
	b.tap(b.page_rect(1).get_center())
	assert(b.history_pos==1)
	print("Quatro clãs, doze combinações, turno extra, migração e histórico OK")
	quit()
