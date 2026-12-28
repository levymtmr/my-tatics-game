extends RefCounted
const G=preload("res://equipment.gd")
const SMITH=preload("res://smith36.png")
const ACTION=Rect2(841,542,421,68)
const BACK=Rect2(1095,32,195,62)
var tab=0
var index=0
var pending=false
var note=""

func reset():
	tab=0
	index=0
	pending=false
	note=""

func entries(k):
	var result=[]
	for id in G.NAME.size():
		if G.slot(id)!=tab*2:continue
		var levels=k.tempered.get(id,[])
		for lv in [3,2,1,0]:
			var qty=levels.count(lv) if lv else G.count(k,id)-levels.size()
			if qty>0:result.append([id,lv,qty])
	return result

func improve(c,item):
	var k=c.career
	var id=item[0]
	var lv=item[1]
	if lv>=3:return
	var fee=G.fee(id,lv)
	var recipe=G.RECIPES[lv]
	if k.coins<fee:
		note="Moedas insuficientes."
		return
	for m in recipe:
		if k.inventory[m]<recipe[m]:
			note="Falta "+c.expedition.LOOT[m]+"."
			return
	if not pending:
		pending=true
		note="Confirme para reforçar uma unidade."
		return
	pending=false
	var old=k.tempered.duplicate(true)
	if not k.tempered.has(id):k.tempered[id]=[]
	if lv:k.tempered[id].erase(lv)
	k.tempered[id].append(lv+1)
	k.coins-=fee
	for m in recipe:k.inventory[m]-=recipe[m]
	c.saved=k.save()
	if not c.saved:
		k.tempered=old
		k.coins+=fee
		for m in recipe:k.inventory[m]+=recipe[m]
		note="Falha ao salvar. Materiais devolvidos."
		return
	note=G.NAME[id]+G.suffix(lv+1)+" forjado!"
	c.sound.play("ok")
	var list=entries(k)
	for j in list.size():
		if list[j][0]==id and list[j][1]==lv+1:index=j

func command(c,t,cmd):
	var list=entries(c.career)
	note=""
	if cmd in [5,7,8]:
		if not pending:return t.back(c)
		pending=false
	elif cmd==4:
		if list:improve(c,list[index])
	else:
		pending=false
		if cmd==6:
			tab=1-tab
			index=0
		elif cmd in range(4) and list:
			if cmd<2:index=posmod(index+[-1,1][cmd],list.size())
			else:index=clampi(index+(-6 if cmd==2 else 6),0,list.size()-1)
			c.sound.play("cursor")
	c.queue_redraw()

func cell(j):return Rect2(298+j%6*80,213+int(j/6)*86,73,77)
func category(j):return Rect2(297+j*240,123,230,66)

func tap(c,t,p):
	if BACK.has_point(p):return command(c,t,5)
	if ACTION.has_point(p):return command(c,t,4)
	note=""
	pending=false
	for j in 2:
		if category(j).has_point(p):
			tab=j
			index=0
	for j in entries(c.career).size():
		if cell(j).has_point(p):index=j
	c.queue_redraw()

func draw(c,t):
	var k=c.career
	var pack=t.pack
	var list=entries(k)
	c.draw_rect(Rect2(0,0,1360,720),Color("110f11"))
	c.label(65,75,"Ferreiro   ·   "+t.NAMES[t.region],32,c.GOLD)
	c.label(853,73,"%d moedas"%k.coins,23,c.GOLD)
	c.button(BACK,"B   Cancelar" if pending else "B   Voltar",false)
	c.box(48,108,742,528,c.INK)
	c.draw_texture_rect(SMITH,Rect2(54,164,231,231),false)
	c.Hero.sprite(c,Vector2(163,591),0,195,false,k.outfit==1,-1,1.0,c.clock)
	for j in 2:c.button(category(j),["Armas","Armaduras"][j],tab==j)
	for j in list.size():
		var item=list[j]
		var r=cell(j)
		var worn=item[0] in k.equipped and item[1]==G.level(k,item[0])
		pack.tile(c,r,item[0]+12,j==index,worn,false,item[2] if item[2]>1 else 0)
		pack.badge(c,r,item[1])
	c.box(809,108,498,528,c.INK)
	c.label(65,678,"X   Armas / Armaduras",19,c.PAPER)
	c.label(430,678,note if note else "O herói usa a melhor cópia da peça equipada.",19,c.GOLD)
	if not list:
		pack.center(c,1053,349,"Nenhuma peça nesta categoria.",21)
		return
	var id=list[index][0]
	var lv=list[index][1]
	pack.icon(c,id+12,Vector2(1054,197),126)
	pack.center(c,1054,298,G.NAME[id]+G.suffix(lv),25,G.FINISH[lv])
	if lv==3:
		pack.center(c,1054,410,"Reforço máximo",24,c.GOLD)
		return
	var before=G.stats(k,id,lv)
	var after=G.stats(k,id,lv+1)
	for j in 5:
		if before[j]!=after[j]:
			pack.center(c,1054,344,"%s    +%d   →   +%d"%[G.STAT[j],before[j],after[j]],22,pack.GREEN)
	var fee=G.fee(id,lv)
	c.label(858,391,"Custo do reforço +%d"%(lv+1),19,c.PAPER)
	c.label(1108,391,"%d moedas"%fee,19,c.GOLD if k.coins>=fee else c.RED)
	var y=435
	for m in G.RECIPES[lv]:
		var need=G.RECIPES[lv][m]
		pack.icon(c,m+7,Vector2(882,y),46)
		c.label(924,y+7,c.expedition.LOOT[m],20,c.PAPER)
		c.label(1120,y+7,"%d / %d"%[k.inventory[m],need],20,pack.GREEN if k.inventory[m]>=need else c.RED)
		y+=56
	c.button(ACTION,"A   Confirmar reforço" if pending else "A   Reforçar uma peça",true)
