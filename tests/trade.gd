extends SceneTree
const G=preload("res://equipment.gd")
func _initialize():run.call_deferred()

func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	var k=b.career
	k.activate_elemental()
	k.path="user://test-trade.cfg"
	k.profession=1
	b.open("home")
	b.choose()
	b.set_process(false)
	var e=b.expedition
	var t=e.town
	var p=t.pack
	assert(G.drop(0,1,18,0,false)==-1)
	assert(G.drop(0,1,17,0,false)==12)
	assert(G.drop(6,2,40,0,false)==13)
	assert(G.drop(5,4,60,0,true)==18)
	assert(G.drop(10,7,70,0,true)==19)
	for city in 5:
		e.pos=e.CAMPS[city]
		t.open(b,"shop")
		b.tap(t.TRADE.get_center())
		assert(p.market and p.items(k).size()==20)
		var id=12+city%4
		b.tap(p.cell(id).get_center())
		k.coins=0
		e.command(b,4)
		assert(not p.pending and k.stock[id]==0)
		k.coins=2*G.price(id)
		e.command(b,4)
		e.command(b,5)
		assert(not p.pending and k.stock[id]==0)
		for j in 4:b.tap(p.ACTION.get_center())
		assert(k.stock[id]==2 and k.coins==0)
		t.open(b,"bag")
		p.activate(b,t,id+12)
		assert(k.equipped[0]==id)
		t.open(b,"sell")
		e.command(b,6)
		p.index=p.items(k).find(id+12)
		assert(p.tab==1 and p.index>=0)
		for j in 4:e.command(b,4)
		assert(k.stock[id]==1 and k.coins==G.price(id,true) and not p.pending)
		var saved=b.Career.new()
		saved.path=k.path
		saved.load_data()
		assert(saved.equipped==k.equipped and saved.stock==k.stock and saved.coins==k.coins)
		t.open(b,"bag")
		p.activate(b,t,id+12)
		t.open(b,"sell")
		e.command(b,6)
		p.index=p.items(k).find(id+12)
		for j in 2:e.command(b,4)
		assert(k.stock[id]==0 and k.coins==G.price(id))
		t.back(b)
	k.stock.fill(1)
	k.bag.fill(1)
	k.inventory.fill(1)
	t.open(b,"bag")
	assert(p.items(k).size()==32 and p.columns==6)
	b.tap(p.cell(26).get_center())
	b.tap(p.ACTION.get_center())
	assert(k.equipped[2]==19)
	t.back(b)
	e.engage(b,Vector2i(6,14))
	b.deploy_option(8)
	var before=k.stock.duplicate()
	e.finish(b,false)
	assert(k.stock==before and e.drops.is_empty())
	for v in b.army:
		if v.red:v.hp=0
	seed(41)
	for j in 50:
		e.finish(b,true)
		if e.drops:break
	assert(e.drops.size()==1 and k.stock[e.drops[0]]==2)
	print("Saque, níveis, raridades, cinco lojas, confirmação, duplicatas e persistência OK")
	quit()
