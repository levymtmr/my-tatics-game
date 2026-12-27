extends RefCounted

const SIZE=Vector2i(80,64)
const AREA=Rect2i(Vector2i.ZERO,SIZE)
const CAMPS=[Vector2i(8,32),Vector2i(24,32),Vector2i(40,32),Vector2i(56,32),Vector2i(72,32)]
const NAMES=["Vale do Sol","Bosque da Névoa","Passo de Pedra","Mata Rubra","Serra do Trono"]
const LOOT=["Âmbar","Jade","Obsidiana","Bordo","Cristal"]
const LEVEL=[1,3,5,7,9]
const COLOR=[Color("b69748"),Color("598471"),Color("957d6c"),Color("ae5d3c"),Color("675475")]
const TINT=[Color("fff1cb"),Color("b2d4cd"),Color("d9c6af"),Color("ffb180"),Color("c3bbdd")]
const MENU=Rect2(1145,24,173,61)
const MAP=Rect2(941,24,185,61)
const CHART=Rect2(76,105,640,512)
const CENTER=Vector2(680,391)
var district=preload("res://district.gd").new()
var town=preload("res://town.gd").new()
const GROUND=preload("res://biomes.png")
const ROAD=preload("res://tiles.png")
const FLORA=preload("res://flora.png")
var paths
const TREES=preload("res://grove.png")
const WAVES=[[0,1],[1,2,0],[3,2,1],[4,3,0],[5,4,3]]
var nav=AStarGrid2D.new()
var forest={}
var waters={}
var roads={}
var groups={}
var mesh
var pos=CAMPS[0]
var route=[]
var phase=0.0
var facing=Vector2i.RIGHT
var alert=null
var timer=0.0
var encounter=null
var chart=false
var selected=0
var reward=""
var dirty=false
var delay=0.0
var held=-1
var borders={}

# Each edge is drawn only if the adjoining cell lies outside the trigger.
func build_border(center):
	var reach=radius(center)
	var edges=PackedVector2Array()
	for x in range(-reach,reach+1):
		for y in range(-reach,reach+1):
			var q=center+Vector2i(x,y)
			if not AREA.has_point(q) or absi(x)+absi(y)>reach or nav.is_point_solid(q):continue
			for d in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
				var n=q+d
				if AREA.has_point(n) and absi(n.x-center.x)+absi(n.y-center.y)<=reach and not nav.is_point_solid(n):continue
				var a=project(Vector2(q-center)+Vector2(d)*0.5)
				var side=project(Vector2(d).orthogonal()*0.5)
				edges.append(a+side)
				edges.append(a-side)
	borders[center]=edges

func zone(q):
	return clampi(floori(q.x/16.0),0,4)

func river_x(i,y):
	return 15+16*i+roundi(2.5*sin(y*0.23+i*1.5))

func build():
	if mesh:return
	nav.region=AREA
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	nav.default_compute_heuristic=AStarGrid2D.HEURISTIC_MANHATTAN
	nav.default_estimate_heuristic=AStarGrid2D.HEURISTIC_MANHATTAN
	nav.update()
	for i in 4:
		for y in SIZE.y:
			if y in [8,20,32,44,56]:continue
			for x in 2:waters[Vector2i(river_x(i,y)+x,y)]=true
	for i in 5:
		for j in 10:
			var local_x=5 if j%2==0 else 11
			var north=[5,11,17,23,29,36,41,47,53,60][j]
			if j not in [3,4,5]:
				local_x+=posmod(j*7+i*5,3)-1
				north+=posmod(j*5+i,5)-2
			var q=Vector2i(16*i+local_x,north)
			var wave=WAVES[i]
			var foes=[wave[j%wave.size()]]
			if i>=2 or j in [3,7]:foes.append(wave[(j+1)%wave.size()])
			if i==4 and j%2==1:foes.append(wave[(j+2)%wave.size()])
			if j%3==1:foes[0]=6+i
			groups[q]=foes
			waters.erase(q)
		for spot in [Vector2i(6,14),Vector2i(9,26),Vector2i(6,50)]:
			var q=spot+Vector2i(16*i,0)
			groups[q]=[6+i,WAVES[i][0]] if i>0 else [6]
	# Shared arterial roads and five river crossings keep every camp accessible.
	var vertices=PackedVector2Array()
	var uv=PackedVector2Array()
	var road_uv=PackedVector2Array()
	var road_indices=PackedInt32Array()
	var colors=PackedColorArray()
	var indices=PackedInt32Array()
	for y in range(-16,SIZE.y+16):
		for x in range(-16,SIZE.x+16):
			var q=Vector2i(x,y)
			var i=zone(q)
			var n=posmod(hash(q),101)
			var inside=AREA.has_point(q)
			var bend=roundi(1.8*sin(y*0.25+i)*minf(1,absf(y-32)/7.0))
			var lane=roundi(1.6*sin(x*0.36)*clampf((absf(x%16-8)-3)/-3.0,0,1))
			var road=inside and (y==32 or y+lane in [8,20,44,56] or x%16==8+bend)
			if road and not q in waters:roads[q]=true
			elif inside and q not in waters and q not in groups and x%16 in [1,2,3,12,13,14] and n<40:
				forest[q]=int(n<[17,5,9,36,20][i])
			if q in waters or q in forest:nav.set_point_solid(q)
			var row=2 if i==2 else 3
			var start=vertices.size()
			# Split on both mirror axes so UVs never collapse at strip boundaries.
			for d in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1),Vector2.ZERO]:
				var corner=Vector2(q)+d*0.5
				vertices.append(project(corner))
				var u=absf(fposmod(corner.x-corner.y,10)-5)/5
				var v=absf(fposmod(corner.x+corner.y,6)-3)/3
				uv.append(Vector2(0.02+0.96*u,(i+0.06+v*0.88)*0.2))
				road_uv.append(Vector2(0.02+0.96*u,(row+0.05+v*0.9)*0.25))
				var light=0.95+0.06*sin(corner.x+corner.y*0.4)
				colors.append(TINT[i]*light if inside else Color("556373")*light)
			for j in 4:
				var tri=[start+j,start+(j+1)%4,start+4]
				if road and q not in waters:road_indices.append_array(tri)
				else:indices.append_array(tri)
	for q in groups:build_border(q)
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_INDEX]=indices
	mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)

	arrays[Mesh.ARRAY_TEX_UV]=road_uv
	arrays[Mesh.ARRAY_INDEX]=road_indices
	paths=ArrayMesh.new()
	paths.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)

func enter(c):
	town.page=""
	build()
	c.custom=false
	c.solo=-1
	encounter=null
	held=-1
	alert=null
	route.clear()
	phase=0
	chart=false
	pos=c.career.trail
	if not AREA.has_point(pos) or nav.is_point_solid(pos):pos=CAMPS[0]
	for q in groups:nav.set_point_weight_scale(q,12.0 if active(c,q) else 1.0)
	c.open("explore")
	district.restore(c)

func flush(c):
	district.store_position(c)
	c.career.trail=pos
	c.saved=c.career.save()
	dirty=not c.saved
	delay=2.0

func active(c,q):
	return q in groups and not c.career.vanquished.has(q)

func rank(c,q):
	return maxi(c.career.level(6)+int(zone(q)>=3),LEVEL[zone(q)])

func radius(q):
	return 2 if zone(q)>=2 else 1

func near(c):
	for q in groups:
		if active(c,q) and c.distance(pos,q)<=radius(q):return q
	return null

func engage(c,q):
	if not active(c,q):return
	encounter=q
	held=-1
	alert=null
	route.clear()
	phase=0
	reward=""
	c.career.mission=zone(q)
	flush(c)
	c.prepare()

func finish(c,won):
	if won:
		var k=zone(encounter)
		var count=groups[encounter].size()
		c.career.inventory[k]+=count
		c.career.vanquished[encounter]=true
		var hero=c.army[0]
		c.career.wounds=maxi(0,hero.max-hero.hp)
		c.career.drain=maxi(0,hero.maxmp-hero.mp)
		var pay=5+2*k+2*count
		c.career.coins+=pay
		reward="+%d %s   ·   +%d moedas"%[count,LOOT[k],pay]
		if c.career.vanquished.size()==groups.size():
			c.career.vanquished.clear()
			c.career.expeditions+=1
			c.career.trail=CAMPS[zone(encounter)]
			reward="Mapa concluído!   ·   Nova expedição"
	else:
		c.career.trail=CAMPS[zone(encounter)]
		c.career.wounds=ceili(c.army[0].max*0.5)
		c.career.drain=ceili(c.army[0].maxmp*0.5)
		reward="Retorno à cidade · Descanse grátis"

func leave_battle(c):
	if encounter!=null and not c.career.vanquished.has(encounter):
		c.career.trail=CAMPS[zone(encounter)]
	enter(c)
	flush(c)

func go(c,q):
	if not AREA.has_point(q) or nav.is_point_solid(q):
		held=-1
		c.hint="Caminho bloqueado · use uma ponte ou uma trilha"
		return
	var origin=route[0] if route else pos
	var path=nav.get_id_path(origin,q)
	if path.is_empty():
		c.hint="Sem caminho até essa casa"
		return
	if route.is_empty():path.pop_front()
	route=Array(path)
	c.hint=""
	chart=false
	if not route and active(c,pos):engage(c,pos)

func tick(c,dt):
	delay-=dt
	if dirty and delay<=0:flush(c)
	if chart or town.page!="":return
	if district.active:return district.tick(c,dt)
	if held>=0 and route.is_empty():go(c,pos+c.DIR[held])
	if route:
		var duration=0.28 if c.fast else 0.39
		var before=phase
		phase+=dt/duration
		facing=route[0]-pos
		if before<0.25 and phase>=0.25:c.sound.play("passo",0.98)
		if before<0.75 and phase>=0.75:c.sound.play("passo",0.90)
		if phase>=1:
			pos=route.pop_front()
			phase=0
			dirty=true
			if active(c,pos):
				engage(c,pos)
				return
			if route.is_empty() and held<0:flush(c)
	var danger=near(c)
	if danger!=alert:
		alert=danger
		timer=1.25
		if alert!=null:c.sound.play("cursor")
	if alert!=null:
		timer-=dt
		if timer<=0:engage(c,alert)

func project(q):
	return Vector2((q.x-q.y)*54,(q.x+q.y)*25)

func camera():
	var center=Vector2(pos)
	if route:center=center.lerp(Vector2(route[0]),phase)
	return (CENTER-project(center)).round()

func point(p):
	var d=p-camera()
	return Vector2i(Vector2(d.x/108+d.y/50,d.y/50-d.x/108).round())

func toggle():
	held=-1
	chart=not chart
	selected=zone(pos)

func release(e):
	if e is InputEventJoypadMotion and e.axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:
		if absf(e.axis_value)<0.35 and held>=0 and int(held/2)==e.axis:held=-1
	elif e is InputEventJoypadButton and not e.pressed:
		if [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN].find(e.button_index)==held:held=-1
	elif e is InputEventKey and not e.pressed:
		if [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN].find(e.keycode)==held:held=-1

func command(c,cmd):
	c.queue_redraw()
	held=-1
	if town.page!="":return town.command(c,cmd)
	if district.active:return district.command(c,cmd)
	if cmd==8:
		if not chart and not route and alert==null:town.open(c,"bag")
		return
	if cmd==5 or cmd==7:
		if chart:chart=false
		elif route:route.resize(1)
		else:
			flush(c)
			c.open("home")
		return
	if cmd==6:
		toggle()
		return
	if chart:
		if cmd<4:selected=posmod(selected+(-1 if cmd in [0,2] else 1),5)
		elif cmd==4:go(c,CAMPS[selected])
	elif cmd==4:
		if not route and pos in CAMPS:return district.enter(c)
		var target=null
		for q in groups:
			if active(c,q) and c.distance(q,pos)<=9 and (target==null or c.distance(q,pos)<c.distance(target,pos)):target=q
		if target!=null:go(c,target)
		else:c.hint="Nenhum rival próximo · X abre o mapa"
	elif cmd<4:
		held=cmd
		var from=route[0] if route else pos
		go(c,from+c.DIR[cmd])

func tap(c,p):
	c.queue_redraw()
	held=-1
	if chart:
		if CHART.has_point(p):go(c,Vector2i((p-CHART.position)/8))
		elif Rect2(758,523,500,66).has_point(p):go(c,CAMPS[selected])
		elif Rect2(758,604,500,62).has_point(p):chart=false
		else:
			for i in 5:
				if Rect2(758,137+i*68,500,61).has_point(p):selected=i
		return
	if town.page!="":return town.tap(c,p)
	if district.active:return district.tap(c,p)
	if not route and alert==null:
		if town.BAG.has_point(p):return town.open(c,"bag")
		if pos in CAMPS and town.HOME.has_point(p):return district.enter(c)
	if MENU.has_point(p):
		flush(c)
		c.open("home")
		return
	if MAP.has_point(p):
		toggle()
		return
	if route and Rect2(1108,623,210,70).has_point(p):
		route.resize(1)
		return
	var offset=camera()
	for q in groups:
		if active(c,q) and Rect2(offset+project(q)-Vector2(32,90),Vector2(64,99)).has_point(p):
			go(c,q)
			return
	for city in CAMPS:
		if Rect2(offset+project(city)-Vector2(90,160),Vector2(180,153)).has_point(p):
			if city==pos and not route:return district.enter(c)
			return go(c,city)
	go(c,point(p))

func draw_chart(c):
	c.box(36,24,1288,671,c.INK)
	c.label(76,79,"Mapa da campanha",32,c.GOLD)
	c.label(758,76,"Cidades   ·   Materiais",25,c.GOLD)
	for i in 5:
		c.draw_rect(Rect2(CHART.position+Vector2(i*128,0),Vector2(128,512)),COLOR[i].darkened(0.38))
		var r=Rect2(758,137+i*68,500,61)
		c.plate(r,i==selected)
		c.label(774,r.position.y+37,town.NAMES[i],20,c.PAPER)
		c.label(979,r.position.y+37,"Nv. %d+"%LEVEL[i],17,c.GOLD)
		c.label(1071,r.position.y+37,"%s × %d"%[LOOT[i],c.career.inventory[i]],17,c.PAPER)
	for q in roads:c.draw_rect(Rect2(CHART.position+Vector2(q)*8,Vector2(8,8)),Color("ccab76"))
	for q in waters:c.draw_rect(Rect2(CHART.position+Vector2(q)*8,Vector2(8,8)),Color("387487"))
	for q in forest:c.draw_rect(Rect2(CHART.position+Vector2(q)*8,Vector2(8,8)),Color("16191350"))
	for q in groups:
		if active(c,q):
			c.lozenge(chart_point(q),6,c.LACQUER)
			c.lozenge(chart_point(q),4.5,c.RED)
	if route:
		var path=PackedVector2Array([chart_point(pos)])
		for q in route:path.append(chart_point(q))
		c.draw_polyline(path,c.PAPER,2,true)
	for i in 5:c.lozenge(chart_point(CAMPS[i]),9,c.GOLD if selected==i else c.PAPER)
	c.draw_arc(chart_point(pos),10,0,TAU,24,Color.WHITE,3,true)
	c.label(76,656,"○ Você      ◆ Rivais em vermelho      ◆ Cidades na estrada central",16,c.PAPER)
	c.label(758,115,"Grupos vencidos  %d/65    ·    Expedição %d"%[c.career.vanquished.size(),c.career.expeditions+1],18,c.PAPER)
	c.label(758,503,c.hint if c.hint!="" else "Toque no mapa para traçar uma rota.",17,c.GOLD)
	c.button(Rect2(758,523,500,66),"A   Caminhar até "+town.NAMES[selected],true)
	c.button(Rect2(758,604,500,62),"B   Voltar",false)

func chart_point(q):
	return CHART.position+Vector2(q)*8+Vector2(4,4)

func draw(c):
	if district.active:
		district.draw(c)
		if town.page!="":town.draw(c)
		return
	if chart:
		c.draw_rect(Rect2(0,0,1360,720),Color("130d0d"))
		draw_chart(c)
		return
	c.draw_rect(Rect2(0,0,1360,720),Color("18242a"))
	var offset=camera()
	c.draw_mesh(mesh,GROUND,Transform2D(0,offset))
	c.draw_mesh(paths,ROAD,Transform2D(0,offset))
	var visible=[]
	for depth in range(pos.x+pos.y-19,pos.x+pos.y+20):
		for x in range(pos.x-18,pos.x+19):
			var q=Vector2i(x,depth-x)
			var p=offset+project(q)
			if not Rect2(-100,-80,1560,965).has_point(p):continue
			if not AREA.has_point(q):
				if posmod(hash(q),4)==0:
					var edge=c.Hero.RECTS[12][0]
					c.draw_texture_rect_region(TREES,Rect2(p-Vector2(51,90),Vector2(102,100)),edge,Color("8293a6"))
				continue
			if q in waters:
				var poly=PackedVector2Array([p+Vector2.UP*25,p+Vector2.RIGHT*54,p+Vector2.DOWN*25,p+Vector2.LEFT*54])
				var uv=PackedVector2Array()
				for d in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
					uv.append(Vector2(0.25+sin(c.clock*0.7)*0.012,0.25)+d*0.13)
				c.draw_polygon(poly,[Color.WHITE],uv,c.BANKS)
			elif q not in roads and q not in forest and posmod(hash(q),8)==0:
				plant(c,q,p,1+posmod(hash(q+Vector2i.ONE),2),38,1.0)
			if q in forest or q==pos or active(c,q) or q in CAMPS:visible.append(q)
	if route:
		var path=PackedVector2Array([CENTER])
		for q in route.slice(0,12):
			var next=offset+project(q)
			if next.distance_to(path[-1])>1:path.append(next)
		if path.size()>1:c.inlay(path)
		c.lozenge(offset+project(route.back()),7,c.GOLD)
	for q in visible:
		var p=offset+project(q)
		if q in forest:
			var fade=0.32 if absf(p.x-CENTER.x)<65 and absf(p.y-CENTER.y)<120 else 1.0
			if active(c,q-Vector2i.ONE) or active(c,q-Vector2i.RIGHT) or active(c,q-Vector2i.DOWN):fade=0.38
			if (p-CENTER).length()<175:fade=minf(0.57,fade)
			plant(c,q,p,0,108+forest[q]*24,fade)
		if q in CAMPS:
			var fade=0.36 if absf(p.x-CENTER.x)<110 and p.y>CENTER.y+10 and p.y<CENTER.y+215 else 1.0
			town.building(c,zone(q),p-Vector2(0,18),Vector2(230,150),fade)
			if q!=pos:
				c.box(p.x-85,p.y-188,170,26,c.INK)
				c.label(p.x-77,p.y-169,town.NAMES[zone(q)],16,c.GOLD)
		if active(c,q):
			c.draw_set_transform(p)
			c.draw_multiline(borders[q],Color("57271dc0"),3.0,true)
			c.draw_multiline(borders[q],c.RED if alert==q else Color("f59870be"),1.5,true)
			c.draw_set_transform(Vector2.ZERO)
			c.seal(p,30,c.CINNABAR)
			c.Hero.sprite(c,p,0,90,p.x>CENTER.x,false,groups[q][0])
			c.box(p.x-49,p.y-114,98,24,c.INK)
			c.label(p.x-42,p.y-96,"Nv. %d  × %d"%[rank(c,q),groups[q].size()],16,c.RED)
		if q==pos:
			c.seal(CENTER,31,c.GOLD,true)
			var flip=facing.x-facing.y<0
			if route:
				c.Hero.walk_sprite(c,CENTER,phase,flip,c.career.outfit==1,-1,0.83)
			else:c.Hero.sprite(c,CENTER,12 if facing.x+facing.y<0 else 0,96,flip,c.career.outfit==1,-1,1.0,c.clock)
	weather(c,zone(pos))
	var hero=c.career.traveler()
	c.box(547,24,375,65,c.INK)
	c.label(565,51,"%s   ·   %d moedas"%[town.BIOMES[zone(pos)],c.career.coins],18,c.GOLD)
	c.label(565,77,"PV   %d / %d       MP   %d / %d"%[hero.hp,hero.max,hero.mp,hero.maxmp],18,c.PAPER)
	c.box(40,24,490,65,c.INK)
	c.label(58,51,NAMES[zone(pos)]+"   ·   Nv. %d+"%LEVEL[zone(pos)],21,c.GOLD)
	c.label(58,77,"%s  Nv. %d    ·    %d, %d    ·    %d/65 grupos"%[c.career.title(6),c.career.level(6),pos.x,pos.y,c.career.vanquished.size()],16,c.PAPER)
	c.button(MAP,"X   Mapa",false)
	c.button(MENU,"Menu",false)
	var msg="Toque para andar   ·   A busca um rival   ·   X abre o mapa"
	if pos in CAMPS:msg=town.NAMES[zone(pos)]+"   ·   Loja, mercado e dormitório"
	if route:msg="Destino  %d, %d   ·   %d casas   ·   B para parar"%[route.back().x,route.back().y,route.size()]
	if c.hint!="":msg=c.hint
	if not c.saved:msg="Falha ao salvar a campanha"
	if alert!=null:msg="Emboscada em %.1f s   ·   Saia da área vermelha"%timer
	c.box(40,633,675,57,c.INK)
	c.label(58,669,msg,19,c.RED if alert!=null else c.PAPER)
	if route:c.button(Rect2(1108,623,210,70),"Parar",false)

	elif alert==null:
		c.button(town.BAG,"Y   Mochila",false)
		if pos in CAMPS:c.button(town.HOME,"A   Cidade",true)
	if town.page!="":town.draw(c)

func plant(c,q,p,column,height,fade):
	var rect=town.RECTS[1][zone(q)*3+column]
	var size=rect.size*minf(height/rect.size.y,height*1.4/rect.size.x)
	var sway=0.0 if column==2 else sin(c.clock*1.8+q.x*0.6+q.y)*0.023
	c.draw_set_transform(p,sway)
	c.draw_texture_rect_region(FLORA,Rect2(-size*Vector2(0.5,0.93),size),rect,Color(Color.WHITE,fade))
	c.draw_set_transform(Vector2.ZERO)

func weather(c,i):
	for j in 60:
		var t=c.clock+j*7.31
		var x=fposmod(j*373+t*[14,8,98,21,13][i],1500)-70
		var y=fposmod(j*153+t*[-7,0,1,34,47][i],760)-20
		var p=Vector2(x+sin(t)*14,y+cos(t)*7)
		match i:
			0:c.draw_circle(p,1.7,Color("ffe897a0"))
			1:
				c.draw_set_transform(p,0,Vector2(1,0.12))
				c.draw_circle(Vector2.ZERO,92,Color("d9ffff0d"))
				c.draw_set_transform(Vector2.ZERO)
			2:c.draw_line(p,p+Vector2(19,0),Color("ffdf9175"),1.4)
			3:c.draw_line(p,p+Vector2(cos(t*2),sin(t))*6,Color("ff692aca"),3)
			4:c.draw_circle(p,1+j%3*0.5,Color("ffffffcc"))
