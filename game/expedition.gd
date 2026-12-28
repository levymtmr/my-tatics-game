extends RefCounted

const SIZE=Vector2i(80,64)
const AREA=Rect2i(Vector2i.ZERO,SIZE)
const CAMPS=[Vector2i(8,32),Vector2i(24,32),Vector2i(40,32),Vector2i(56,32),Vector2i(72,32)]
const NAMES=["Vale do Sol","Bosque da Névoa","Passo de Pedra","Mata Rubra","Serra do Trono"]
const LOOT=["Âmbar","Jade","Obsidiana","Bordo","Cristal"]
const LEVEL=[1,3,5,7,9]
const COLOR=[Color("b69748"),Color("598471"),Color("957d6c"),Color("ae5d3c"),Color("675475")]
const MENU=Rect2(1145,24,173,61)
const MAP=Rect2(941,24,185,61)
const CHART=Rect2(76,105,640,512)
const Room=preload("res://room.gd")
const TEMPLATE=preload("res://room.tscn")
var current
var transition=0.0
var hover=null
var built=false

func load_room(c):
	var id=Room.index(pos)
	if is_instance_valid(current) and current.address==id:return
	if is_instance_valid(current):current.queue_free()
	current=TEMPLATE.instantiate()
	current.prepare(self,id)
	c.add_child(current)
	transition=0.24
	hover=null

var district=preload("res://district.gd").new()
var town=preload("res://town.gd").new()
const GROUND=preload("res://glades.png")
const ROAD=preload("res://trail.png")
const FLORA=preload("res://canopy.png")
const LEAVES=preload("res://canopy_frames.gd").RECTS[0]
const WAVES=[[0,1],[1,2,0],[3,2,1],[4,3,0],[5,4,3]]
var nav=AStarGrid2D.new()
var forest={}
var waters={}
var roads={}
var groups={}
var pos=CAMPS[0]
var route=[]
var phase=0.0
var facing=Vector2i.RIGHT
var alert=null
var timer=0.0
var encounter=null
var chart=false
var selected=0
const G=preload("res://equipment.gd")
var drops=[]
var reward=""
func grade(q):
	var best=0
	for skin in groups[q]:best=maxi(best,G.rarity(skin))
	return best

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
	if built:return
	built=true
	nav.region=AREA
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	nav.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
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
	for y in SIZE.y:
		for x in SIZE.x:
			var q=Vector2i(x,y)
			var i=zone(q)
			var n=posmod(hash(q),101)
			var bend=roundi(1.8*sin(y*0.25+i)*minf(1,absf(y-32)/7.0))
			var lane=roundi(1.6*sin(x*0.36)*clampf((absf(x%16-8)-3)/-3.0,0,1))
			var road=(y==32 or y+lane in [8,20,44,56] or x%16==8+bend)
			if road and not q in waters:roads[q]=true
			elif q not in waters and q not in groups and x%16 in [1,2,3,12,13,14] and n<40:
				forest[q]=int(n<[17,5,9,36,20][i])
			if q in waters or q in forest:nav.set_point_solid(q)
	for q in groups:build_border(q)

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
	load_room(c)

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
	drops.clear()
	if won:
		var k=zone(encounter)
		var count=groups[encounter].size()
		c.career.inventory[k]+=count
		c.career.vanquished[encounter]=true
		for foe in c.army:
			if not foe.red or foe.hp>0 or foe.get("clone",false):continue
			var id=G.drop(foe.skin,foe.lv,randi_range(0,99),randi_range(0,99),randi_range(0,1)==1)
			if id>=0:
				c.career.stock[id]+=1
				drops.append(id)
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
	transition=maxf(0,transition-dt)
	load_room(c)
	if held>=0 and route.is_empty():go(c,pos+c.DIR[held])
	if route:
		hover=null
		var duration=0.28 if c.fast else 0.39
		if (route[0]-pos).length_squared()==2:duration*=1.25
		var before=phase
		phase+=dt/duration
		facing=route[0]-pos
		if before<0.25 and phase>=0.25:c.sound.play("passo",0.98)
		if before<0.75 and phase>=0.75:c.sound.play("passo",0.90)
		if phase>=1:
			pos=route.pop_front()
			load_room(c)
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
	return Vector2(q.x-q.y,q.x+q.y)*Room.STEP

func camera():
	return Room.origin(Room.index(pos))

func feet():
	var at=Vector2(pos)
	if route:at=at.lerp(Vector2(route[0]),phase)
	return camera()+project(at)

func point(p):
	var d=(p-camera())/Room.STEP
	return Vector2i((Vector2(d.x+d.y,d.y-d.x)*0.5).round())

func pointer(p):
	hover=null
	if district.active or chart or town.page!="" or route:return
	var q=point(p)
	if AREA.has_point(q) and not nav.is_point_solid(q) and Room.index(q)==Room.index(pos):hover=q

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
	if current.address==Room.index(pos):
		for dir in current.exits:
			if p.distance_to(current.arrow(dir))<=31:
				var gate=current.exits[dir]
				go(c,gate[0])
				if not chart and (pos==gate[0] or (route and route.back()==gate[0])):route.append(gate[1])
				return
	for q in groups:
		if Room.index(q)==Room.index(pos) and active(c,q) and Rect2(offset+project(q)-Vector2(32,90),Vector2(64,99)).has_point(p):
			go(c,q)
			return
	for city in CAMPS:
		if Room.index(city)==Room.index(pos) and Rect2(offset+project(city)-Vector2(90,160),Vector2(180,153)).has_point(p):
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
	load_room(c)
	var offset=camera()
	var player=feet()
	c.draw_mesh(current.floor_mesh,GROUND,Transform2D(0,offset))
	if current.trails:c.draw_mesh(current.trails,ROAD,Transform2D(0,offset))
	var visible=[]
	var tags=[]
	for q in current.tiles:
		var p=offset+project(q)
		if not Rect2(-120,-90,1600,1070).has_point(p):continue
		if q in waters:
			stream(c,q,p)
		elif q not in roads and q not in forest and posmod(hash(q),7)==0:
			if zone(q) in [0,1,3] and posmod(hash(q),3)==0:
				c.Wood.sprite(c,c.Wood.GRASS,p,56,q.x*0.34+q.y*0.24)
			else:plant(c,q,p,1+posmod(hash(q+Vector2i.ONE),2),41,1.0)
		var local=Room.index(q)==current.address
		if q in forest or (local and (active(c,q) or q in CAMPS)) or (not AREA.has_point(q) and posmod(hash(q),5)==0):
			visible.append([p.y,q,p])
		if local and active(c,q) and (c.distance(pos,q)<=radius(q)+2 or hover==q or (route and route.back()==q)):
			c.draw_set_transform(p)
			c.draw_multiline(borders[q],Color("63232475"),3.0,true)
			c.draw_multiline(borders[q],c.RED if alert==q else Color("f59870ac"),1.5,true)
			c.draw_set_transform(Vector2.ZERO)
	if route:
		var path=PackedVector2Array([player])
		for q in route.slice(0,16):
			var next=offset+project(q)
			if next.distance_to(path[-1])>1:path.append(next)
			if Room.index(q)!=current.address:break
		if path.size()>1:c.inlay(path)
		c.lozenge(path[-1],7,c.GOLD)
	elif hover!=null:
		c.draw_arc(offset+project(hover),13,0,TAU,24,Color("fff4c795"),2,true)
	# All actors and props share one ordering, including fractional walk frames.
	visible.append([player.y+0.01,null,player])
	visible.sort_custom(func(a,b):return a[0]<b[0])
	for item in visible:
		var q=item[1]
		var p=item[2]
		c.draw_set_transform(p,0,Vector2(1,0.38))
		c.draw_circle(Vector2.ZERO,31 if q==null or q in groups else 48,Color("1723394d"))
		c.draw_set_transform(Vector2.ZERO)
		if q==null:
			var flip=facing.x-facing.y<0
			if route:c.Hero.walk_sprite(c,p,phase,flip,c.career.outfit==1,-1,0.83)
			else:c.Hero.sprite(c,p,12 if facing.x+facing.y<0 else 0,96,flip,c.career.outfit==1,-1,1.0,c.clock)
		elif q in CAMPS:
			var fade=0.36 if absf(p.x-player.x)<133 and p.y>player.y+10 and p.y<player.y+215 else 1.0
			town.building(c,zone(q),p-Vector2(0,13),Vector2(259,168),fade)
			if q!=pos and p.y>283:
				c.box(p.x-85,p.y-188,170,26,c.INK)
				c.label(p.x-77,p.y-169,town.NAMES[zone(q)],16,c.GOLD)
		elif active(c,q):
			c.seal(p,30,c.CINNABAR)
			c.Hero.sprite(c,p,0,90,p.x>player.x,false,groups[q][0],1.0,c.clock+q.x*0.41)
			var y=p.y-114 if p.y>205 else p.y+8
			if absf(p.x-787)<76 and y<150:y=p.y+8
			tags.append([p.x,y,q])
		else:
			var fade=0.32 if absf(p.x-player.x)<90 and p.y>=player.y and p.y-player.y<191 else 1.0
			for tag in tags:
				var rival=offset+project(tag[2])
				if absf(rival.x-p.x)<86 and p.y-rival.y<173:fade=minf(fade,0.22)
			var n=posmod(hash(q+Vector2i(17,2)),11)
			var height=134+n*7 if n>2 else 80+n*9
			if n==0:c.Wood.sprite(c,c.Wood.STONE,p,103,q.x*0.7,fade)
			elif n==1 and zone(q) in [0,1,3]:c.Wood.sprite(c,c.Wood.MUSHROOMS,p,74,q.y*0.7,fade)
			else:plant(c,q,p,0 if n>2 else 1,height,fade)
	foreground(c,zone(pos))
	for tag in tags:
		var q=tag[2]
		var rarity=grade(q)
		var w=146 if rarity else 94
		c.box(tag[0]-w/2,tag[1],w,24,c.INK)
		c.label(tag[0]-w/2+7,tag[1]+18,"Nv. %d  × %d"%[rank(c,q),groups[q].size()]+("   "+G.FOE[rarity] if rarity else ""),16,[c.RED,G.COLORS[2],c.GOLD][rarity])
	current.signs(c)
	if transition>0:c.draw_rect(Rect2(0,0,1360,720),Color(0.08,0.08,0.11,transition*2.8))
	var hero=c.career.traveler()
	c.box(547,24,375,65,c.INK)
	c.label(565,51,"%s   ·   %d moedas"%[town.BIOMES[zone(pos)],c.career.coins],18,c.GOLD)
	c.label(565,77,"PV   %d / %d       MP   %d / %d"%[hero.hp,hero.max,hero.mp,hero.maxmp],18,c.PAPER)
	c.box(40,24,490,65,c.INK)
	c.label(58,51,NAMES[zone(pos)]+"   ·   Nv. %d+    [%d, %d]"%[LEVEL[zone(pos)],current.address.x,current.address.y],21,c.GOLD)
	c.label(58,77,"%s  Nv. %d    ·    %d, %d    ·    %d/65 grupos"%[c.career.title(6),c.career.level(6),pos.x,pos.y,c.career.vanquished.size()],16,c.PAPER)
	c.button(MAP,"X   Mapa",false)
	c.button(MENU,"Menu",false)
	var msg="Setas nas bordas mudam de tela   ·   A busca um rival"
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
	var rect=LEAVES[zone(q)*3+column]
	var size=rect.size*minf(height/rect.size.y,height*1.4/rect.size.x)
	var sway=0.0 if column==2 else sin(c.clock*1.8+q.x*0.6+q.y)*0.023
	c.draw_set_transform(p,sway,Vector2(-1 if posmod(hash(q),3)==0 else 1,1))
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

func foreground(c,i):
	c.Wood.motes(c,i)
	for j in 3:
		var x=282+j*64+sin(c.clock*0.26+j)*21
		var shaft=[Vector2(x,0),Vector2(x+41,0),Vector2(x+353,540),Vector2(x+264,540)]
		c.draw_polygon(shaft,[Color("fff5b820"),Color("fff5b81a"),Color.TRANSPARENT,Color.TRANSPARENT])
	weather(c,i)
	for j in 7:
		var shade=Color(0.06,0.08,0.15,0.035)
		c.draw_rect(Rect2(0,0,1360,720).grow(-j*12),shade,false,13)
	if i in [0,1,3]:
		for side in [0,1]:
			var at=Vector2(1360*side,15)
			c.Wood.sprite(c,c.Wood.BRANCH,at,251,side,1.0,0,side==1)
			c.Wood.lantern(c,Vector2(89+side*1182,116),side)
	for edge in [0,1360]:
		plant(c,CAMPS[i],Vector2(edge,824),0,303,0.93)

func stream(c,q,p):
	var points=PackedVector2Array()
	var sides=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
	for d in sides:points.append(p+Vector2(d)*Room.STEP)
	var colors=PackedColorArray()
	for point in points:
		var t=0.5+0.27*sin(point.x*0.041+point.y*0.03)+0.2*sin(point.y*0.07+c.clock)
		colors.append(Color("226777").lerp(Color("52b6ae"),t))
	c.draw_polygon(points,colors)
	for i in 4:
		if q+sides[i] in waters:continue
		var a=points[i]
		var b=points[(i+1)%4]
		var mid=a.lerp(b,0.5).lerp(p,0.14)
		c.draw_polyline([a,mid,b],Color("715735"),7,true)
		c.draw_polyline([a.lerp(p,0.1),mid.lerp(p,0.12),b.lerp(p,0.1)],Color("c9f0bd"),2.4,true)
		if posmod(hash(q)+i,4)==0:plant(c,q,mid,2,28,1)
	if posmod(hash(q),3)==0:c.Wood.sprite(c,c.Wood.RIPPLE,p,59,q.y*0.4,0.86)
	for i in 3:
		var at=p+Vector2(12*sin(c.clock+q.y+i*11),i*9-9)
		c.draw_line(at-Vector2(6,0),at+Vector2(6+sin(c.clock*2+i)*4,0),Color("bde5e381"),1.6,true)
