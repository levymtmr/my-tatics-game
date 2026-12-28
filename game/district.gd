extends RefCounted

# World coordinates remain at the gate. The local grid belongs to this visit.
const EXIT=3
const SERVICE=4
const GIFT=5
const GUIDE=6
const LOCAL=7
const SMITH=8
const FRONTS=[Vector2i(5,10),Vector2i(7,7),Vector2i(10,5)]
const CLUES=["Procure a cesta no jardim à direita, perto da árvore.","A cesta está junto ao bambuzal, no lado esquerdo da praça.","O mercador deixou uma cesta na ponta leste da rua clara.","Siga para a esquerda e procure a cesta sob os bordos.","Procure a cesta na neve, à direita do portão."]
const STREET=-1
const PLACES=["Loja","Mercado","Dormitório","Portão","Balcão","Cesta"]
const PAGES=["shop","sell","rest"]
const ACTIONS=["Comprar","Vender","Descansar"]
const GATE=Vector2i(12,12)
const THRESHOLD=Vector2i(8,5)
const COUNTER=Vector2i(4,3)
const MAP=Rect2(869,24,214,62)
const BAG=Rect2(1097,24,221,62)
const BACK=Rect2(802,625,219,65)
const USE=Rect2(1035,625,283,65)
const ORDER=[[0,1,2],[1,2,0],[2,0,1],[0,2,1],[1,0,2]]
const GARDENS=[Vector2i(14,6),Vector2i(5,14),Vector2i(14,8),Vector2i(7,14),Vector2i(13,5)]
var active=false
var region=0
var room=STREET
var pos=GATE
var face=Vector2i.UP
var route=[]
var phase=0.0
var pending=-1
var targets={}
var props={}
var nav=AStarGrid2D.new()
var menu=false
var choice=0
var message=""
var hit={}
var fade=0.0

func enter(c):
	region=c.expedition.zone(c.expedition.pos)
	active=true
	open(c,STREET,Vector2i(11,11))

func restore(c):
	active=false
	var data=c.career.address
	if data.size()!=3 or data[0]!=c.expedition.pos or data[0] not in c.expedition.CAMPS:return
	if data[1] not in [-1,0,1,2] or not data[2] is Vector2i:return
	region=c.expedition.zone(data[0])
	active=true
	open(c,data[1],data[2])

func store_position(c):
	c.career.address=[c.expedition.pos,room,pos] if active else []

func prop(at,kind,index,width,radius=0):
	props[at]=[kind,index,width]
	for x in range(-radius,radius+1):
		for y in range(-radius,radius+1):
			var q=at+Vector2i(x,y)
			if nav.region.has_point(q):nav.set_point_solid(q)

func open(c,id,spawn):
	room=id
	phase=0
	menu=false
	message=""
	pending=-1
	route.clear()
	hit.clear()
	props.clear()
	targets.clear()
	c.expedition.held=-1
	nav.region=Rect2i(0,0,17,17) if room==STREET else Rect2i(0,0,9,9)
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	nav.update()
	# Clear obstacles even if the next interior uses the same grid size.
	nav.fill_solid_region(nav.region,false)
	if room==STREET:
		targets[EXIT]=GATE
		targets[SMITH]=Vector2i(12,9)
		prop(Vector2i(11,8),"smith",0,155)
		for i in 3:
			var place=ORDER[region][i]
			var door=FRONTS[i]
			targets[place]=door
			prop(door-Vector2i.ONE*2,"house",place,288,1)
		if c.career.gifts[region]!=c.career.expeditions:
			targets[GIFT]=GARDENS[region]
			prop(targets[GIFT]-Vector2i.ONE,"item",5,92)
		for q in [Vector2i(3,3),Vector2i(12,2),Vector2i(2,12),Vector2i(15,4),Vector2i(4,15),Vector2i(15,15),Vector2i(9,15),Vector2i(15,10)]:
			prop(q,"tree",0,158)
		for q in [Vector2i(6,12),Vector2i(12,6),Vector2i(11,13),Vector2i(13,11)]:
			prop(q,"city",7,65)
		prop(Vector2i(3,11),"city",11,119)
		prop(Vector2i(10,3),"city",15,143)
		prop(Vector2i(14,14),"city",3,107)
		prop(Vector2i(9,11),"person",3,93)
		targets[GUIDE]=Vector2i(9,12)
		var villager=Vector2i(4,13) if region in [0,2,4] else Vector2i(13,4)
		prop(villager,"person",[4,5,6,4,7][region],94)
		targets[LOCAL]=villager+Vector2i.DOWN
		for q in [Vector2i(0,9),Vector2i(9,0),Vector2i(16,12),Vector2i(12,16),Vector2i(5,1),Vector2i(1,5)]:
			prop(q,"tree",0,144)
		for q in [Vector2i(6,2),Vector2i(2,6),Vector2i(2,14),Vector2i(14,2)]:
			prop(q,"item",8,76)
		for q in [Vector2i(1,1),Vector2i(11,1),Vector2i(1,11)]:
			prop(q,"city",[15,7,11,7,15][region],125)
	else:
		targets[EXIT]=THRESHOLD
		targets[SERVICE]=COUNTER
		prop(COUNTER-Vector2i.ONE,"item",4+room,143,1)
		nav.set_point_solid(COUNTER,false)
		prop(Vector2i(2,2),"person",room,96)
		for j in 3:
			prop(Vector2i(1+3*j,0),"item",[[0,2,0],[1,2,1],[3,2,3]][room][j],117)
		prop(Vector2i(0,3),"item",8,93)
		prop(Vector2i(0,6),"item",[0,1,3][room],118)
		prop(Vector2i(2,7),"item",[11,9,6][room],[63,92,125][room])
		prop(Vector2i(6,7),"item",7,128)
		prop(Vector2i(7,2),"item",10,63)
		prop(Vector2i(8,7),"item",8,84)
	pos=spawn if walkable(spawn) else (GATE if room==STREET else THRESHOLD)
	face=Vector2i.UP
	fade=0.28
	c.expedition.flush(c)
	c.queue_redraw()

func walkable(q):
	return nav.region.has_point(q) and not nav.is_point_solid(q)

func interact(c,id):
	if not targets.has(id) or targets[id]!=pos:return
	var e=c.expedition
	e.held=-1
	c.sound.play("ok")
	if id==EXIT:
		if room==STREET:
			active=false
			e.flush(c)
			c.hint=""
		else:
			var door=FRONTS[ORDER[region].find(room)]
			open(c,STREET,door)
	elif id==SMITH:e.town.open(c,"forge")
	elif id==SERVICE:e.town.open(c,PAGES[room])
	elif id==GUIDE:
		message=CLUES[region] if targets.has(GIFT) else "Você já recolheu a cesta. Haverá outra na próxima expedição."
	elif id==LOCAL:
		message="O mercado paga %d moedas por %s daqui."%[7+region*2,e.LOOT[region]]
	elif id==GIFT:
		var k=c.career
		var old=k.gifts[region]
		k.gifts[region]=k.expeditions
		k.bag[region+2]+=1
		e.flush(c)
		if c.saved:
			message="Na cesta você encontrou "+e.town.FOOD[region]+"!"
			targets.erase(GIFT)
			props.erase(pos-Vector2i.ONE)
			nav.set_point_solid(pos-Vector2i.ONE,false)
		else:
			k.gifts[region]=old
			k.bag[region+2]-=1
			message="Falha ao salvar. Tente novamente."
	else:open(c,id,THRESHOLD)

func go(c,q,id=-1):
	message=""
	if not walkable(q):
		c.expedition.held=-1
		message="Passagem bloqueada"
		return
	var start=route[0] if route else pos
	var path=Array(nav.get_id_path(start,q))
	if not path:return
	if not route:path.pop_front()
	route=path
	pending=id
	if not route and id>=0:
		pending=-1
		interact(c,id)

func tick(c,dt):
	fade=maxf(0,fade-dt)
	if menu:return
	var e=c.expedition
	if not route and e.held>=0:go(c,pos+c.DIR[e.held])
	if not route:return
	face=route[0]-pos
	var before=phase
	phase+=dt/(0.28 if c.fast else 0.39)
	for beat in [0.25,0.75]:
		if before<beat and phase>=beat:c.sound.play("passo")
	if phase>=1:
		pos=route.pop_front()
		phase=0
		if route.is_empty():
			var id=pending
			pending=-1
			if id>=0:interact(c,id)
			elif e.held<0:e.flush(c)
			else:e.dirty=true

func options():
	return [0,1,2,SMITH,EXIT] if room==STREET else [SERVICE,EXIT]

func caption(id):
	if id==SMITH:return "Ferreiro"
	if id in [GUIDE,LOCAL]:return "Conversar"
	if id==SERVICE:return ACTIONS[room]
	if id==EXIT:return "Sair da cidade" if room==STREET else "Voltar à rua"
	return PLACES[id]

func context():
	for id in targets:
		if targets[id]==pos:return id
	return -1

func command(c,cmd):
	var e=c.expedition
	if menu:
		var items=options()
		if cmd<4:choice=posmod(choice+(-1 if cmd in [0,2] else 1),items.size())
		else:
			menu=false
			if cmd==4:go(c,targets[items[choice]],items[choice])
		return
	if cmd<4:
		e.held=cmd
		go(c,(route[0] if route else pos)+c.DIR[cmd])
	elif cmd==5:
		if route:
			route.resize(1)
			pending=-1
		else:go(c,targets[EXIT],EXIT)
	elif cmd==7:
		e.flush(c)
		c.open("home")
	elif cmd==8:e.town.open(c,"bag")
	elif cmd==4 and not route and context()>=0:interact(c,context())
	elif cmd in [4,6]:
		menu=true
		choice=0

func row(i):
	return Rect2(431,177+69*i,498,61)

func tap(c,p):
	if menu:
		for i in options().size():
			if row(i).has_point(p):
				choice=i
				return command(c,4)
		menu=false
		return
	if HOME_MENU.has_point(p):return command(c,7)
	if BACK.has_point(p):return command(c,5)
	if MAP.has_point(p):return command(c,6)
	if BAG.has_point(p):return command(c,8)
	if USE.has_point(p):return command(c,4)
	for id in hit:
		if hit[id].has_point(p):return go(c,targets[id],id)
	var d=p-offset(c)
	var q=Vector2i(Vector2(d.x/108+d.y/54,d.y/54-d.x/108).round())
	for id in targets:
		if q==targets[id]:return go(c,q,id)
	go(c,q)

func here():
	return Vector2(pos).lerp(Vector2(route[0]),phase) if route else Vector2(pos)

func offset(c):
	if room!=STREET:return Vector2(680,385)-c.expedition.project(Vector2(4,4))
	# Fixed plaza with adjoining garden screens. Keep every entrance on the plaza.
	var u=pos.x-pos.y
	var v=pos.x+pos.y
	var center_x=0 if absi(u)<=10 else signi(u)*12
	var center_y=20 if v>=13 and v<=26 else (7 if v<13 else 29)
	return Vector2(680,443)-Vector2(center_x,center_y)*c.expedition.Room.STEP

const PAVING=preload("res://paving.png")
const CITY=preload("res://district.png")
const FURNITURE=preload("res://furniture.png")
const RECTS=preload("res://district_frames.gd").RECTS
const TINT=[Color("fff1da"),Color("bcd8cd"),Color("ffdfad"),Color("ffc7a0"),Color("d7e6ff")]
const CORNERS=[Vector2(0,-27),Vector2(54,0),Vector2(0,27),Vector2(-54,0)]
const UV=[Vector2(0.5,0),Vector2(1,0.5),Vector2(0.5,1),Vector2(0,0.5)]
const HOME_MENU=Rect2(738,24,117,62)

func floor_tile(c,q,p):
	var street=room==STREET
	var row=int(region==2) if street else 2
	var texture=PAVING
	var count=4.0
	var tint=TINT[region] if street else Color("ffebcc")
	if street:
		var garden=(q.x<4 or q.y<4 or q.x>13 or q.y>13) and q.x!=8 and q.y!=8
		if garden or not nav.region.has_point(q):
			texture=c.expedition.GROUND
			row=region
			count=5.0
			if not nav.region.has_point(q):tint*=Color("b2bec6")
		elif q.x in [8,9] or q.y in [8,9]:row=1-row
	elif q.x in range(2,7) and q.y in range(2,7):row=3
	var poly=PackedVector2Array()
	var uv=PackedVector2Array()
	var col=posmod(q.x*3+q.y,5)
	for i in 4:
		poly.append(p+CORNERS[i])
		var t=UV[i]
		if not street:
			var corner=[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN][i]
			t=Vector2(absf(fposmod(q.x+corner.x,6)-3)/3,absf(fposmod(q.y+corner.y,6)-3)/3)
			uv.append(Vector2(0.01+t.x*0.98,(row+0.04+t.y*0.92)/count))
		else:uv.append(Vector2((col+t.x)*0.198,(row+0.04+t.y*0.92)/count))
	c.draw_polygon(poly,[tint],uv,texture)
	if street:return
	for i in 2:
		var axis=q.x if i==0 else q.y
		if axis==0:
			var a=p+CORNERS[0]
			var b=p+CORNERS[3 if i==0 else 1]
			var up=Vector2(0,-106)
			c.draw_colored_polygon([a,b,b+up,a+up],Color("7a4931") if i==0 else Color("583021"))
			for j in 3:
				var h=up*(0.19+j*0.25)
				c.draw_colored_polygon([a+h,b+h,b+h+up*0.21,a+h+up*0.21],Color("d6ac72") if i==0 else Color("ac8255"))
			for j in 4:
				var at=a.lerp(b,j*0.25)
				c.draw_line(at,at+up,Color("432218"),5 if j==0 else 2)
			c.draw_line(a+up,b+up,Color("9f5932"),8)
		elif axis==8:
			var a=p+CORNERS[2]
			var b=p+CORNERS[1 if i==0 else 3]
			c.draw_colored_polygon([a,b,b+Vector2(0,16),a+Vector2(0,16)],Color("5d321d"))
			c.draw_line(a,b,Color("ac7241"),4)

func draw_prop(c,q,p,hero):
	var info=props[q]
	var kind=info[0]
	var index=info[1]
	var width=info[2]
	if kind=="smith":
		var area=Rect2(p-Vector2(78,114),Vector2(156,156))
		c.draw_texture_rect(c.expedition.town.forge.SMITH,area,false)
		hit[SMITH]=area
		return
	if kind=="tree":
		c.expedition.plant(c,c.expedition.CAMPS[region],p,0,width,0.34 if p.distance_to(hero)<141 else 1.0)
		return
	if kind=="person":
		var bounds=RECTS[2][index]
		var dims=bounds.size*(width/bounds.size.y)
		var area=Rect2(p-dims*Vector2(0.5,0.95),dims)
		c.draw_set_transform(p,0,Vector2(1,0.31))
		c.draw_circle(Vector2.ZERO,24,Color("210f1055"))
		c.draw_set_transform(Vector2.ZERO)
		c.draw_texture_rect_region(preload("res://locals.png"),area,bounds)
		hit[(GUIDE if index==3 else LOCAL) if room==STREET else SERVICE]=area
		return
	var indoor=kind=="item"
	if kind=="house":
		index+=[0,4,8,0,12][region]
		p.y+=64
	var src=RECTS[int(indoor)][index]
	var size=src.size*(float(width)/src.size.x)
	var area=Rect2(p-size*Vector2(0.5,0.94),size)
	var tint=Color("ffc3ac") if region==3 and kind=="house" else Color.WHITE
	if kind=="city" and index==3:tint.a=0.94
	if area.has_point(hero-Vector2(0,45)) and p.y>hero.y:tint.a=0.42
	c.draw_set_transform(p,0,Vector2(1,0.25))
	c.draw_circle(Vector2.ZERO,width*0.41,Color("21121859"))
	c.draw_set_transform(Vector2.ZERO)
	c.draw_texture_rect_region(FURNITURE if indoor else CITY,area,src,tint)
	if kind=="house":hit[info[1]]=area.grow(-9)
	if kind=="city" and index==7 or indoor and index==10:
		c.draw_circle(p-Vector2(0,size.y*0.66),5+sin(c.clock*4+q.x),Color("ffc65ea0"))

func draw(c):
	var e=c.expedition
	var base=offset(c)
	var hero=base+e.project(here())
	var street=room==STREET
	c.draw_rect(Rect2(0,0,1360,720),Color("1d1414"))
	hit.clear()
	var objects=[]
	var origin=pos-Vector2i(24,24) if street else Vector2i.ZERO
	var span=49 if street else 9
	for depth in range(2*span-1):
		for x in range(maxi(0,depth-span+1),mini(span,depth+1)):
			var q=origin+Vector2i(x,depth-x)
			var p=base+e.project(q)
			if not Rect2(-165,-60,1690,1050).has_point(p):continue
			floor_tile(c,q,p)
			if street and nav.region.has_point(q) and q not in props and q not in targets.values() and (q.x<3 or q.y<3 or q.x>13 or q.y>13) and posmod(hash(q),4)==0:
				e.plant(c,e.CAMPS[region],p,2,38,0.92)
			if q in props or q==pos:objects.append(q)
			if street and not nav.region.has_point(q) and posmod(hash(q),6)==0:
				e.plant(c,e.CAMPS[region],p,0,117,0.82)
	if route:
		var path=PackedVector2Array([hero])
		for q in route:
			var point=base+e.project(q)
			if point.distance_to(path[-1])>1:path.append(point)
		if path.size()>1:c.inlay(path)
	for id in targets:
		var p=base+e.project(targets[id])
		if id not in [GUIDE,LOCAL]:c.seal(p,27,c.GOLD,true)
	objects.sort_custom(func(a,b):return (hero.y if a==pos else base.y+e.project(a).y)<(hero.y if b==pos else base.y+e.project(b).y))
	for q in objects:
		var p=base+e.project(q)
		if q in props:draw_prop(c,q,p,hero)
		if q==pos:
			c.seal(hero,28,c.JADE)
			var flip=face.x-face.y<0
			if route:c.Hero.walk_sprite(c,hero,phase,flip,c.career.outfit==1,-1,0.83)
			else:c.Hero.sprite(c,hero,12 if face.x+face.y<0 else 0,96,flip,c.career.outfit==1,-1,1.0,c.clock)
	if street:e.foreground(c,region)
	for id in targets:
		var p=base+e.project(targets[id])
		if id in [GUIDE,LOCAL] and context()!=id:
			var at=p+Vector2(54,-131)
			c.box(at.x-17,at.y-16,34,23,c.INK)
			c.label(at.x-11,at.y,"•••",14,c.GOLD)
			hit[id]=hit.get(id,Rect2(at,Vector2.ZERO)).merge(Rect2(at-Vector2(19,19),Vector2(38,28)))
			continue
		var title=caption(id)
		var w=title.length()*10+40
		var sign=Rect2(p.x-w/2.0,p.y+17,w,34)
		c.plate(sign,context()==id)
		c.label(sign.position.x+16,sign.position.y+23,title,17,c.GOLD)
		hit[id]=sign.merge(hit.get(id,sign))
		if id in [GIFT,SERVICE]:hit[id]=hit[id].merge(Rect2(p-Vector2(65,125),Vector2(130,142)))
	if fade>0:c.draw_rect(Rect2(0,0,1360,720),Color(0.08,0.04,0.03,fade*3))
	c.box(40,24,685,62,c.INK)
	c.label(59,63,e.town.NAMES[region]+"   ·   "+("Praça" if street else PLACES[room]),22,c.GOLD)
	c.label(532,63,"%d moedas"%c.career.coins,19,c.PAPER)
	c.button(HOME_MENU,"Menu",false)
	c.button(MAP,"X   Destinos",menu)
	c.button(BAG,"Y   Mochila",false)
	var hint="Toque no piso para andar ou em uma placa para entrar."
	if not street:hint="Toque na placa para "+ACTIONS[room].to_lower()+" ou explore o interior."
	if route:hint="Caminhando   ·   %d casas"%route.size()
	if message!="":hint=message
	if not c.saved:hint="Falha ao salvar o progresso"
	c.box(40,625,746,65,c.INK)
	c.label(59,666,hint,19,c.PAPER)
	c.button(BACK,"B   Parar" if route else "B   Sair",false)
	var id=context() if not route else -1
	c.button(USE,"A   "+(caption(id) if id>=0 else "Destinos"),id>=0)
	if menu:
		c.draw_rect(Rect2(0,0,1360,720),Color("150b0dd0"))
		c.box(394,106,572,474,c.INK)
		c.label(433,161,"Caminhar até",28,c.GOLD)
		var items=options()
		for j in items.size():c.button(row(j),caption(items[j]),choice==j)
		c.label(433,549,"A   Confirmar       B   Fechar",18,c.PAPER)
