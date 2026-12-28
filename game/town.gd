extends RefCounted

const NAMES=["Vila do Trigo","Porto da Bruma","Forte do Cobre","Vila das Lanternas","Refúgio da Neve"]
const BIOMES=["Pradaria","Bambuzal","Deserto","Floresta de bordos","Tundra"]
const FOOD=["Bolinho de arroz","Sopa de brotos","Pão de tâmaras","Doce de bordo","Caldo da serra"]
const CITY=preload("res://cities.png")
const RECTS=preload("res://regional_frames.gd").RECTS
const BUY=[6,5,12]
const SELL=[3,2,6]
const HOME=Rect2(1080,624,238,66)
const BAG=Rect2(865,624,198,66)
const TRADE=Rect2(954,58,309,65)
var forge=preload("res://forge.gd").new()
var pack=preload("res://inventory.gd").new()
var page=""
var choice=0
var region=0
var note=""

func building(c,i,p,limit,opacity=1.0):
	var source=RECTS[0][i]
	var size=source.size*minf(limit.x/source.size.x,limit.y/source.size.y)
	c.draw_texture_rect_region(CITY,Rect2(p-size*Vector2(0.5,1),size),source,Color(Color.WHITE,opacity))

func open(c,name):
	page=name
	choice=0
	note=""
	region=c.expedition.zone(c.expedition.pos)
	c.expedition.held=-1
	pack.reset()
	if page=="forge":forge.reset()
	if page in ["bag","shop","sell","forge"]:
		c.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	if c.mode=="explore":c.expedition.flush(c)
	c.queue_redraw()

func item(i):
	return ["Bálsamo","Chá de lótus"][i] if i<2 else FOOD[i-2]

func price(i):
	return 4+2*i+(3 if i==region else 0)

func rows(c):
	var k=c.career
	var list=[]
	match page:
		"rest":list=["Descansar até amanhecer   ·   Grátis"]
		"shop":
			for j in 3:
				var id=j if j<2 else region+2
				list.append("%s     ·     %d moedas     × %d"%[item(id),BUY[j],k.bag[id]])
		"bag","sell":
			if page=="sell":
				for i in 5:
					if k.inventory[i]>0:list.append("%s  × %d    ·    +%d moedas"%[c.expedition.LOOT[i],k.inventory[i],price(i)])
			for i in k.bag.size():
				if k.bag[i]==0:continue
				var suffix=["+12 PV","+10 MP","+16 PV e +12 MP"][mini(i,2)] if page=="bag" else "+%d moedas"%SELL[mini(i,2)]
				list.append("%s  × %d    ·    %s"%[item(i),k.bag[i],suffix])
	list.append("Voltar")
	return list

func ids(k):
	var values=[]
	if page=="sell":
		for j in 5:
			if k.inventory[j]>0:values.append(-j-1)
	for i in k.bag.size():
		if k.bag[i]>0:values.append(i)
	return values

func back(c):
	if page in ["bag","shop","sell","forge"]:c.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	page=""
	c.queue_redraw()

func act(c):
	var k=c.career
	var options=rows(c)
	if choice>=options.size()-1:
		back(c)
		return
	var old=[k.coins,k.bag.duplicate(),k.inventory.duplicate(),k.wounds,k.drain]
	match page:
		"shop":
			var id=choice if choice<2 else region+2
			if k.coins<BUY[choice]:
				note="Moedas insuficientes"
				return
			k.coins-=BUY[choice]
			k.bag[id]+=1
			note="Comprou "+item(id)
		"sell":
			var id=ids(k)[choice]
			var gain=0
			if id<0:
				k.inventory[-id-1]-=1
				gain=price(-id-1)
			else:
				k.bag[id]-=1
				gain=SELL[mini(id,2)]
			k.coins+=gain
			note="Venda concluída   ·   +%d moedas"%gain
		"rest":
			k.wounds=0
			k.drain=0
			note="Descanso completo   ·   PV e MP restaurados"
		"bag":
			var id=ids(k)[choice]
			var hp=[12,0,16][mini(id,2)]
			var mp=[0,10,12][mini(id,2)]
			if mini(hp,k.wounds)+mini(mp,k.drain)==0:
				note="Sem efeito agora. Item preservado."
				return
			note="Recuperou %d PV e %d MP"%[mini(hp,k.wounds),mini(mp,k.drain)]
			k.wounds=maxi(0,k.wounds-hp)
			k.drain=maxi(0,k.drain-mp)
			k.bag[id]-=1
	c.saved=k.save()
	if not c.saved:
		k.coins=old[0]
		k.bag=old[1]
		k.inventory=old[2]
		k.wounds=old[3]
		k.drain=old[4]
		note="Falha ao salvar. Ação cancelada."
	else:c.sound.play("ok")
	choice=mini(choice,rows(c).size()-1)

func command(c,cmd):
	if page=="forge":return forge.command(c,self,cmd)
	if page=="bag" or pack.market:return pack.command(c,self,cmd)
	if cmd==6 and page in ["shop","sell"]:
		pack.reset()
		pack.market=true
		pack.tab=int(page=="sell")
		note=""
	elif cmd in [5,7]:back(c)
	elif cmd==4:act(c)
	elif cmd<4:
		choice=posmod(choice+(-1 if cmd in [0,2] else 1),rows(c).size())
		c.sound.play("cursor")
	c.queue_redraw()

func rect(index,total):
	if index==total-1:return Rect2(1030,595,230,64)
	if total>7:return Rect2(552+361*int(index/6),145+index%6*72,348,62)
	return Rect2(557,145+index*72,701,62)

func tap(c,p):
	if page=="forge":return forge.tap(c,self,p)
	if page=="bag" or pack.market:return pack.tap(c,self,p)
	if page in ["shop","sell"] and TRADE.has_point(p):return command(c,6)
	var total=rows(c).size()
	for i in total:
		if rect(i,total).has_point(p):
			choice=i
			act(c)
			break
	c.queue_redraw()

func draw(c):
	if page=="forge":return forge.draw(c,self)
	if page=="bag" or pack.market:return pack.draw(c,self)
	var k=c.career
	var hero=k.traveler()
	c.draw_rect(Rect2(0,0,1360,720),Color("140e11bf"))
	c.box(54,42,1252,636,c.INK)
	c.label(90,107,NAMES[region] if page!="bag" else k.title(6),31,c.GOLD)
	c.label(90,146,BIOMES[region]+"   ·   "+c.expedition.NAMES[region],19,c.PAPER)
	building(c,region,Vector2(290,425),Vector2(398,250))
	c.label(100,483,"%s    ·    Nível %d"%[k.title(6),k.level(6)],22,c.PAPER)
	for j in 2:
		var current=hero.hp if j==0 else hero.mp
		var maximum=hero.max if j==0 else hero.maxmp
		var y=520+j*43
		c.label(100,y,("PV" if j==0 else "MP")+"    %d / %d"%[current,maximum],18,c.PAPER)
		c.box(236,y-14,241,12,c.LACQUER)
		c.box(236,y-14,241.0*current/maximum,12,c.JADE if j==0 else Color("79aeca"))
	c.label(100,632,"%d moedas"%k.coins,25,c.GOLD)
	c.label(557,105,{"shop":"Loja","sell":"Vender uma unidade","rest":"Dormitório","bag":"Mochila"}[page],30,c.GOLD)
	if page in ["shop","sell"]:c.button(TRADE,"X   Equipamentos",false)
	var list=rows(c)
	for i in list.size():
		var r=rect(i,list.size())
		c.plate(r,i==choice)
		c.label(r.position.x+16,r.position.y+39,list[i],17 if list.size()>7 else 21,c.PAPER)
	if list.size()==1:c.label(558,195,"Nenhum item disponível.",22,c.PAPER)
	if page=="shop":
		c.label(565,407,"Bálsamo  +12 PV     ·     Chá  +10 MP",19,c.JADE)
		c.label(565,444,"Especialidade local  +16 PV e +12 MP",19,c.JADE)
	if page=="rest":c.label(564,277,"Recupere todos os PV e MP antes da próxima viagem.",20,c.JADE)
	c.label(555,632,note if note!="" else "A   Confirmar      B   Voltar",18,c.GOLD)
