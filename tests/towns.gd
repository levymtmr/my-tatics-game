extends SceneTree
func _initialize():run.call_deferred()

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	var k=b.career
	k.activate_elemental()
	k.path="user://test-towns.cfg"
	k.profession=0
	b.open("home")
	b.choose()
	b.set_process(false)
	var e=b.expedition
	var t=e.town
	for i in 5:
		e.pos=e.CAMPS[i]
		b.tap(t.HOME.get_center())
		assert(t.page=="city" and t.region==i)
		e.command(b,4)
		assert(t.page=="shop")
		k.coins=12
		e.command(b,3)
		e.command(b,3)
		e.command(b,4)
		e.command(b,4)
		assert(k.bag[i+2]==1 and k.coins==0)
		e.command(b,5)
		k.inventory.fill(0)
		k.inventory[i]=1
		e.command(b,3)
		e.command(b,4)
		e.command(b,4)
		assert(k.inventory[i]==0 and k.coins==t.price(i))
		e.command(b,5)
		e.command(b,5)
		e.engage(b,Vector2i(i*16+6,14))
		assert(b.army[1].skin==6+i)
		b.deploy_option(8)
		b.army[0].hp-=3
		b.army[0].mp-=2
		for v in b.army:
			if v.red:v.hp=0
		assert(b.check_result())
		b.choose()
		var saved=b.Career.new()
		saved.path=k.path
		saved.load_data()
		assert(saved.wounds==3 and saved.drain==2 and saved.bag==k.bag and saved.coins==k.coins)
		e.pos=e.CAMPS[i]
		b.tap(t.BAG.get_center())
		assert(t.page=="bag")
		e.command(b,4)
		assert(k.wounds==0 and k.drain==0 and k.bag[i+2]==0)
		e.command(b,5)
		k.wounds=4
		k.drain=4
		e.command(b,3)
		e.command(b,3)
		e.command(b,4)
		assert(t.page=="rest")
		e.command(b,4)
		assert(k.wounds==0 and k.drain==0)
		e.command(b,5)
		e.command(b,5)
	print("Cidades, lojas, vendas, repouso, mochila e desgaste OK")
	quit()
