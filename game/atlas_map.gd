extends RefCounted
const BASE=Vector2(449,102)
const SCALE=0.121
const WALK=Rect2(996,514,317,65)
const CLOSE=Rect2(996,595,317,64)
const INK=Color("16151a")
const MARK=[Color("fc694d"),Color("cf89ff"),Color("ffc751")]
var ground
var roads
var trees=[]
var pin=null

func point(e,q):
	return BASE+e.project(q)*SCALE

func cell(e,p):
	var d=(p-BASE)/(e.Room.STEP*SCALE)
	return Vector2i((Vector2(d.x+d.y,d.y-d.x)*0.5).round())

func city(i):return Rect2(996,113+i*77,317,71)

func prepare(e):
	if ground:return
	var room=e.Room.new()
	var land=[PackedVector2Array(),PackedVector2Array(),PackedColorArray(),PackedInt32Array()]
	var tracks=[PackedVector2Array(),PackedVector2Array(),PackedColorArray(),PackedInt32Array()]
	for y in e.SIZE.y:
		for x in e.SIZE.x:
			var q=Vector2i(x,y)
			var tint=e.Room.LIGHT[e.zone(q)]
			room.add_cell(land,e,q,tint,false,true)
			room.add_cell(tracks,e,q,Color.WHITE,true,true)
			if q in e.forest:trees.append(q)
	trees.sort_custom(func(a,b):return a.x+a.y<b.x+b.y)
	ground=room.assemble(land)
	roads=room.assemble(tracks)
	room.free()

func target(e):
	return e.CAMPS[e.selected] if pin==null else pin

func tap(c,e,p):
	if CLOSE.has_point(p):
		e.chart=false
		return
	if WALK.has_point(p):return e.go(c,target(e))
	for i in 5:
		if city(i).has_point(p) or p.distance_to(point(e,e.CAMPS[i])-Vector2(0,9))<20:
			e.selected=i
			pin=null
			c.hint=""
			return
	for boss in e.groups:
		if e.is_boss(boss) and e.active(c,boss) and point(e,boss).distance_to(p)<16:
			pin=boss
			e.selected=e.zone(pin)
			c.hint=""
			return
	var q=cell(e,p)
	if not e.AREA.has_point(q):return
	if e.nav.is_point_solid(q):
		c.hint="Terreno bloqueado. Escolha uma trilha."
		return
	pin=q
	e.selected=e.zone(q)
	c.hint=""

func draw(c,e):
	prepare(e)
	var pack=e.town.pack
	c.draw_rect(Rect2(0,0,1360,720),Color("10191c"))
	c.label(51,67,"Mapa da campanha",31,c.GOLD)
	c.label(51,100,"%d / 70 grupos vencidos"%c.career.vanquished.size(),18,c.PAPER)
	c.label(1000,72,"Cidades e materiais",24,c.GOLD)
	var rim=PackedVector2Array()
	for corner in [Vector2(0,0),Vector2(80,0),Vector2(80,64),Vector2(0,64),Vector2(0,0)]:
		rim.append(point(e,corner-Vector2.ONE*0.5))
	c.draw_polyline(rim,Color("513e2d"),12,true)
	c.draw_polyline(rim,Color("cbad77"),5,true)
	var transform=Transform2D(0,Vector2.ONE*SCALE,0,BASE)
	c.draw_mesh(ground,e.GROUND,transform)
	c.draw_mesh(roads,e.ROAD,transform)
	var tile=PackedVector2Array([Vector2(0,-3.6),Vector2(7,0),Vector2(0,3.6),Vector2(-7,0)])
	for q in e.waters:
		var p=point(e,q)
		c.draw_set_transform(p)
		c.draw_colored_polygon(tile,Color("21647c") if (q.x+q.y)%3 else Color("29748b"))
	c.draw_set_transform(Vector2.ZERO)
	for i in 4:
		for y in [8,20,32,44,56]:
			var p=point(e,Vector2(e.river_x(i,y)+0.5,y))
			var d=Vector2(10,5)
			c.draw_line(p-d,p+d,INK,6,true)
			c.draw_line(p-d,p+d,Color("edbb78"),4,true)
	for q in trees:
		var rock=posmod(hash(q+Vector2i(17,2)),11)<=2
		e.plant(c,q,point(e,q),2 if rock else 0,10 if rock else 17,1)
	var destination=target(e)
	var path=PackedVector2Array([point(e,e.pos)])
	var start=e.route[0] if e.route else e.pos
	for q in e.nav.get_id_path(start,destination):
		var p=point(e,q)
		if p!=path[-1]:path.append(p)
	if path.size()>1:
		c.draw_polyline(path,INK,5,true)
		c.draw_polyline(path,Color("fff3aa"),2.6,true)
	for q in e.groups:
		if not e.active(c,q):continue
		var p=point(e,q)
		if e.is_boss(q):
			c.draw_circle(p,12,INK)
			pack.center(c,p.x,p.y+6,"♛",19,c.GOLD)
			continue
		if e.risk(q)==2:c.draw_arc(p,7,0,TAU,16,Color("752727"),2,true)
		c.lozenge(p,6,INK)
		c.lozenge(p,4,MARK[e.grade(q)])
	for i in 5:
		var at=point(e,e.CAMPS[i])
		e.town.building(c,i,at,Vector2(48,32))
		c.draw_circle(at,11,INK)
		pack.center(c,at.x,at.y+6,str(i+1),16,c.GOLD)
		var r=city(i)
		c.plate(r,pin==null and i==e.selected)
		c.label(1012,r.position.y+28,"%d   %s"%[i+1,e.town.NAMES[i]],19,c.PAPER)
		c.label(1012,r.position.y+55,"Nv. %d+   ·   %s × %d"%[e.LEVEL[i],e.LOOT[i],c.career.inventory[i]],16,c.GOLD)
	if destination!=e.pos:c.draw_arc(point(e,destination),14,0,TAU,32,c.GOLD,3,true)
	var here=point(e,e.pos)
	c.draw_circle(here,13,INK)
	c.draw_arc(here,12,0,TAU,32,Color("77ffe7"),3,true)
	if e.pos in e.CAMPS:pack.center(c,here.x,here.y+6,str(e.CAMPS.find(e.pos)+1),16,Color("77ffe7"))
	else:c.draw_circle(here,5,Color("77ffe7"))
	c.label(51,489,"♛   Y   Chefe de zona",18,c.GOLD)
	c.label(702,105,"Perto das cidades   ·   Fácil",17,c.PAPER)
	c.label(702,132,"Extremos   ·   Difícil",17,c.RED)
	c.label(53,535,"●   Você",18,Color("77ffe7"))
	for j in 3:
		c.lozenge(Vector2(59,565+28*j),6,MARK[j])
		c.label(77,571+28*j,e.G.FOE[j],17,c.PAPER)
	c.label(51,673,c.hint if c.hint else "Toque no terreno ou selecione uma cidade para ver o caminho.",18,c.PAPER)
	var name=e.NAMES[e.selected]
	if e.active(c,destination):
		var skin=e.groups[destination][0]
		name=(c.Career.REGIONAL[skin-6] if skin>=6 else c.Career.FOES[skin])+"   ·   Nv. %d"%e.rank(c,destination)
	c.label(685,635,name,18,c.GOLD)
	c.label(685,670,"%d passos   ·   [%d, %d]"%[path.size()-1,destination.x,destination.y],18,c.PAPER)
	c.button(WALK,"A   Caminhar",true)
	c.button(CLOSE,"B   Voltar",false)
