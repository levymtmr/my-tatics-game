extends RefCounted
const G=preload("res://equipment.gd")
const ART=[preload("res://goods33.png"),preload("res://gear33.png")]
const FRAMES=preload("res://item_frames.gd").RECTS
const TABS=["Tudo","Usáveis","Peças","Materiais"]
const CLOSE=Rect2(1110,24,202,62)
const ACTION=Rect2(963,531,323,68)
const GOLD=Color("f2ce87")
const IVORY=Color("f5ecd7")
const MUTED=Color("bdbaa9")
const GREEN=Color("86deae")
const LINE=Color("77634a")
const RARE=Color("cca5ff")
const BASIC=Color("88c9d8")
var tab=0
var index=0

func reset():
	tab=0
	index=0

# First sheet holds consumables and loot, second sheet holds gear.
func items(k):
	var ids=[]
	if tab in [0,1]:
		for i in 7:
			if k.bag[i]>0:ids.append(i)
	if tab in [0,2]:
		for i in 12:ids.append(12+i)
	if tab in [0,3]:
		for i in 5:
			if k.inventory[i]>0:ids.append(7+i)
	return ids

func cell(i):return Rect2(480+i%5*84,180+int(i/5)*86,78,78)
func slot(i):return Rect2(69+int(i/3)*270,174+i%3*99,76,76)
func filter_rect(i):return Rect2(472+i*107,111,104,54)

func activate(c,t,id):
	var k=c.career
	if id<7:
		t.choice=t.ids(k).find(id)
		t.act(c)
		index=clampi(index,0,maxi(0,items(k).size()-1))
		return
	var piece=id-12
	if piece<0 or not G.unlocked(k,piece):return
	var s=piece%6
	var old=k.equipped[s]
	k.equipped[s]=-1 if old==piece else piece
	var u=k.traveler()
	if k.wounds>=u.max or k.drain>u.maxmp:
		k.equipped[s]=old
		t.note="Descanse antes de retirar essa peça."
		return
	c.saved=k.save()
	if not c.saved:
		k.equipped[s]=old
		t.note="Falha ao salvar. Troca cancelada."
		return
	c.sound.play("ok")
	t.note=("Você retirou " if old==piece else "Você equipou ")+G.NAME[piece]

func command(c,t,cmd):
	if cmd in [5,7,8]:return t.back(c)
	var ids=items(c.career)
	t.note=""
	if cmd==6:
		tab=(tab+1)%4
		index=0
	elif ids and cmd==4:activate(c,t,ids[index])
	elif ids and cmd in range(4):
		if cmd<2:index=posmod(index+[-1,1][cmd],ids.size())
		elif cmd==2:index=maxi(0,index-5)
		elif index+5<ids.size():index+=5
		elif int(index/5)<int((ids.size()-1)/5):index=ids.size()-1
		c.sound.play("cursor")
	c.queue_redraw()

func tap(c,t,p):
	if CLOSE.has_point(p):return t.back(c)
	if ACTION.has_point(p):return command(c,t,4)
	t.note=""
	for i in 4:
		if filter_rect(i).has_point(p):
			tab=i
			index=0
	for i in 6:
		if slot(i).has_point(p):
			tab=2
			index=maxi(i,c.career.equipped[i])
	for i in items(c.career).size():
		if cell(i).has_point(p):index=i
	c.queue_redraw()

func center(c,x,y,text,size,color=IVORY):
	var font=ThemeDB.fallback_font
	var w=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	c.draw_string(font,Vector2(x-w/2,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func frame(c,r,bg,edge):
	c.draw_rect(r,bg)
	c.draw_rect(r,edge,false,1.5)
	c.draw_rect(r.grow(-4),Color(edge,0.24),false,1)

func icon(c,id,p,size,alpha=1.0):
	var sheet=int(id/12)
	var src=FRAMES[sheet][id%12]
	var extent=src.size*size/maxf(src.size.x,src.size.y)
	c.draw_texture_rect_region(ART[sheet],Rect2(p-extent/2,extent),src,Color(Color.WHITE,alpha))

func tile(c,r,id,selected,worn=false,locked=false,qty=0):
	var color=RARE if id>=18 else BASIC if id>=12 else GREEN if id<7 else GOLD
	var edge=GOLD if selected else color if worn else Color(color,0.44)
	frame(c,r,Color("493421") if selected else Color("111518").lerp(color,0.12 if not locked else 0.035),edge)
	icon(c,id,r.get_center(),r.size.x-15,0.37 if locked else 1.0)
	if selected:
		c.draw_rect(r.grow(2),GOLD,false,3)
		for d in [Vector2.ZERO,Vector2.ONE,Vector2.RIGHT,Vector2.DOWN]:c.lozenge(r.position+d*r.size,5,GOLD)
	if qty or worn or locked:
		var p=r.end-Vector2(16,13)
		var text=str(qty) if qty else "E" if worn else "•"
		var w=maxi(28,text.length()*12+8)
		frame(c,Rect2(r.end.x-w,r.end.y-24,w,24),Color("101314"),GREEN if worn else LINE)
		center(c,r.end.x-w/2.0,p.y+7,text,17,GREEN if worn else IVORY)
		if locked:c.draw_arc(p+Vector2(2,-10),6,PI,TAU,12,GOLD,2,true)

func hero(c,k):
	var u=k.traveler()
	center(c,242,133,"%s   ·   Nv. %d"%[k.title(6),k.level(6)],25,GOLD)
	center(c,242,158,k.CLASSES[k.profession] if k.profession>=0 else "Guerreiro elemental",17,MUTED)
	var p=Vector2(242,315)
	for j in 16:c.draw_circle(p,134-j*7,Color("dba45407"))
	for radius in [106,113]:c.draw_arc(p,radius,0,TAU,100,Color("ae925766"),1,true)
	for j in 12:c.lozenge(p+Vector2.RIGHT.rotated(j*PI/6)*110,3,GOLD)
	c.Hero.sprite(c,Vector2(242,438),0,249,false,k.outfit==1,-1,1.0,c.clock)
	for i in 6:
		var r=slot(i)
		var id=k.equipped[i]
		if id<0:
			frame(c,r,Color("111516"),LINE)
			icon(c,i+12,r.get_center(),56,0.23)
		else:tile(c,r,id+12,false)
		center(c,r.get_center().x,r.end.y+17,G.SLOT[i],15,MUTED)
	for j in 2:
		var v=[u.hp,u.mp][j]
		var m=[u.max,u.maxmp][j]
		var y=481+j*36
		var color=[Color("b84941"),Color("367ca1")][j]
		frame(c,Rect2(72,y,340,29),Color("0e1112"),LINE)
		c.draw_rect(Rect2(75,y+3,334.0*v/m,23),color)
		center(c,242,y+21,["PV","MP"][j]+"    %d / %d"%[v,m],17)
	for i in 3:
		center(c,130+112*i,575,G.STAT[i],17,MUTED)
		center(c,130+112*i,606,str([u.power-2,u.defense,u.magic][i]),25,GOLD)

func detail(c,t,k,id):
	var x=1125
	var piece=id-12
	var name=t.item(id) if id<7 else c.expedition.LOOT[id-7] if id<12 else G.NAME[piece]
	var color=RARE if id>=18 else BASIC if id>=12 else GOLD
	center(c,x,145,("Raro" if id>=18 else "Básico")+"   /   "+G.SLOT[piece%6] if id>=12 else "Consumível" if id<7 else "Material",20,color)
	for j in 12:c.draw_circle(Vector2(x,235),80-6*j,Color(color,0.024))
	icon(c,id,Vector2(x,235),139)
	center(c,x,342,name,26,IVORY)
	c.draw_line(Vector2(970,362),Vector2(1280,362),LINE,1)
	c.lozenge(Vector2(x,362),6,GOLD)
	if id<7:
		center(c,x,411,["Restaura 12 PV","Restaura 10 MP","Restaura 16 PV e 12 MP"][mini(id,2)],21,GREEN)
		center(c,x,453,"Na mochila   × %d"%k.bag[id],18,MUTED)
		c.button(ACTION,"A   Usar",true)
	elif id<12:
		center(c,x,415,"Na mochila   × %d"%k.inventory[id-7],20)
		center(c,x,460,"Venda no mercado da cidade",19,MUTED)
		center(c,x,497,"%d a %d moedas por unidade"%[4+2*(id-7),7+2*(id-7)],18,GOLD)
	else:
		var old=k.equipped[piece%6]
		var worn=old==piece
		center(c,x,398,"Em uso" if worn else "Atual   ·   "+G.NAME[old] if old>=0 else "Espaço livre",18,MUTED)
		center(c,1153,427,"Peça",15,MUTED)
		center(c,1240,427,"Variação",15,MUTED)
		var y=452
		for j in 5:
			var value=G.BONUS[piece][j]
			var diff=value-(G.BONUS[old][j] if old>=0 else 0)
			if not value and not diff:continue
			c.label(970,y,G.STAT[j],18,IVORY)
			center(c,1153,y,"+%d"%value,18,color)
			if diff:center(c,1240,y,"%+d"%diff,19,GREEN if diff>0 else Color("ff8874"))
			y+=27
		if G.unlocked(k,piece):c.button(ACTION,"A   Retirar" if worn else "A   Equipar",true)
		else:
			center(c,x,555,"Vença grupos na campanha",19,MUTED)
			center(c,x,586,"%d / %d grupos"%[k.vanquished.size(),G.NEED[piece-6]],20,GOLD)

func draw(c,t):
	var k=c.career
	var ids=items(k)
	c.draw_rect(Rect2(0,0,1360,720),Color("090d10"))
	c.label(52,69,"Inventário",36,GOLD)
	c.label(910,64,"%d moedas"%k.coins,22,GOLD)
	c.button(CLOSE,"B   Voltar",false)
	for r in [Rect2(46,98,392,533),Rect2(456,98,462,533),Rect2(936,98,378,533)]:
		frame(c,r,Color("192022"),LINE)
		for p in [r.position,r.end,r.position+Vector2(r.size.x,0),r.position+Vector2(0,r.size.y)]:c.lozenge(p,5,GOLD)
	hero(c,k)
	for i in 4:
		var r=filter_rect(i)
		if tab==i:frame(c,r,Color("503227"),GOLD)
		center(c,r.get_center().x,145,TABS[i],17,GOLD if tab==i else MUTED)
	for i in 25:
		var r=cell(i)
		if i>=ids.size():
			frame(c,r,Color("101618"),Color("393b34"))
			c.lozenge(r.get_center(),3,Color("414339"))
			continue
		var id=ids[i]
		var qty=k.bag[id] if id<7 else k.inventory[id-7] if id<12 else 0
		tile(c,r,id,index==i,id>=12 and id-12 in k.equipped,id>=12 and not G.unlocked(k,id-12),qty)
	if ids:detail(c,t,k,ids[index])
	else:
		center(c,1125,313,"Categoria vazia",23,GOLD)
		center(c,1125,359,"Visite uma loja da cidade." if tab==1 else "Vença grupos na campanha.",18,MUTED)
	c.label(52,679,"X   Filtrar      ·      E   Equipado",19,MUTED)
	c.label(465,679,t.note if t.note else "Selecione um item para ver os detalhes.",19,GOLD if t.note else MUTED)
