extends Node2D

const GOLD=Color("ffcf79")
const BLUE=Color("65ebde")
const RED=Color("ff806d")
const DIR=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
const ROCK=[Vector2i(2,2),Vector2i(4,4),Vector2i(3,1),Vector2i(3,5)]
var army=[]
var turn=0
var round_no=1
var cursor=Vector2i.ZERO
var start
var result=""
var logline="Derrote a guarda rubra"
var update="Y   Atualizações"
var url=""
var busy=false

func _ready():
	for i in 6:
		var k=i%3
		var hp=[14,9,10][k]
		army.append({"p":Vector2i(1 if i<3 else 5,[3,5,1][k]),"hp":hp,"max":hp,"kind":k,"title":["Guardião","Arqueira","Oráculo"][k],"reach":[1,3,2][k],"power":[5,3,4][k],"red":i>=3})
	begin()

func unit(p):
	for u in army:
		if u.hp>0 and u.p==p:return u
	return null

func distance(a,b):
	var d=(a-b).abs()
	return d.x+d.y

func moves():
	var cells=[start]
	for step in 2:
		for p in cells.duplicate():
			for d in DIR:
				var q=p+d
				if Rect2i(0,0,7,7).has_point(q) and q not in ROCK and not unit(q) and q not in cells:cells.append(q)
	return cells

func target(v):
	var u=army[turn]
	return v!=null and distance(u.p,v.p)<=u.reach and (v.red!=u.red or (u.kind==2 and v.hp<v.max))

func pursuit(origin,enemy,reach):
	var queue=[origin]
	var costs={origin:0}
	while not queue.is_empty():
		var p=queue.pop_front()
		if distance(p,enemy)<=reach:return costs[p]
		for d in DIR:
			var q=p+d
			if Rect2i(0,0,7,7).has_point(q) and q not in ROCK and q not in costs and (q==start or not unit(q)):
				queue.append(q)
				costs[q]=costs[p]+1
	return 100

func begin():
	var u=army[turn]
	start=u.p
	cursor=start
	queue_redraw()
	if u.red:
		await get_tree().create_timer(0.55).timeout
		var best=99999
		var victim
		var dest=start
		for p in moves():
			for v in army:
				if v.red or v.hp<=0:continue
				var score=pursuit(p,v.p,u.reach)*100+v.hp+distance(p,start)
				if score<best:
					best=score
					dest=p
					victim=v
		u.p=dest
		cursor=dest
		queue_redraw()
		await get_tree().create_timer(0.5).timeout
		finish(victim if target(victim) else null)

func finish(v=null):
	var u=army[turn]
	logline=u.title+" aguardou"
	if v:
		var amount=u.power if v.red==u.red else -u.power
		v.hp=clampi(v.hp+amount,0,v.max)
		logline="%s  →  %s  %+d" % [u.title,v.title,amount]
	for side in [true,false]:
		if not army.any(func(a):return a.hp>0 and a.red==side):
			result="Vitória" if side else "Derrota"
			queue_redraw()
			return
	while true:
		turn=(turn+1)%6
		if turn==0:round_no+=1
		if army[turn].hp>0:break
	begin()

func check_update():
	if url!="":
		OS.shell_open(url)
		return
	if busy:return
	busy=true
	update="Consultando..."
	queue_redraw()
	var req=HTTPRequest.new()
	add_child(req)
	req.timeout=12
	update="Consulta indisponível"
	if req.request("https://github.com/levymtmr/my-tatics-game/releases/latest/download/update.json")==OK:
		var r=await req.request_completed
		if r[1]==200:
			var data=JSON.parse_string(r[3].get_string_from_utf8())
			if data is Dictionary and data.has("code"):
				update="Versão atual"
				if int(data.code)>1:
					url="https://github.com/levymtmr/my-tatics-game/releases/latest/download/brasas.apk"
					update="Y   Baixar atualização"
	req.queue_free()
	busy=false
	queue_redraw()

func _input(e):
	var cmd=-1
	if e is InputEventMouseButton and e.pressed and e.button_index==1:
		var p=e.position
		if p.x>980:
			if p.y>575:cmd=7
			elif p.y>480:cmd=6
			elif p.y>390:cmd=5
			else:return
		else:
			var a=(p.x-500)/66.0
			var b=(p.y-136)/39.0
			var q=Vector2i(roundi((b+a)/2),roundi((b-a)/2))
			if not Rect2i(0,0,7,7).has_point(q):return
			cursor=q
			cmd=4
	elif e is InputEventJoypadButton and e.pressed:
		cmd=[JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_X,JOY_BUTTON_Y].find(e.button_index)
	elif e is InputEventKey and e.pressed:
		cmd=[KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_ENTER,KEY_ESCAPE,KEY_SPACE,KEY_Y].find(e.keycode)
	if cmd==7:
		check_update()
		return
	if result!="":
		if cmd in [4,6]:get_tree().reload_current_scene()
		return
	var u=army[turn]
	if u.red or cmd<0:return
	if cmd<4:cursor=(cursor+DIR[cmd]).clamp(Vector2i.ZERO,Vector2i(6,6))
	if cmd==5:
		u.p=start
		cursor=start
	if cmd==6:finish()
	if cmd==4:
		var v=unit(cursor)
		if target(v):finish(v)
		elif cursor in moves():u.p=cursor
		else:logline="Escolha uma casa iluminada"
	queue_redraw()

func label(x,y,s,size=22,c=Color.WHITE):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func _draw():
	box(0,0,1360,720,Color("101928"))
	for i in 120:
		draw_circle(Vector2(i*173%960,i*i*13%720),1.4,Color("526073"))
	var u=army[turn]
	var cells=moves()
	label(55,56,"BRASAS   /   TÁTICAS",29,GOLD)
	label(55,91,"Passo do Eclipse",21)
	label(700,55,"RODADA   %02d"%round_no,22,GOLD)
	for y in 7:
		for x in 7:
			var q=Vector2i(x,y)
			var p=Vector2(500+(x-y)*66,136+(x+y)*39)
			var v=unit(q)
			var c=Color("365461") if (x+y)%2 else Color("426572")
			if not u.red and result=="":
				if q in cells:c=Color("287f83")
				if target(v):c=Color("357c47") if not v.red else Color("ad4944")
			var poly=PackedVector2Array([p+Vector2(-65,0),p+Vector2(0,-38),p+Vector2(65,0),p+Vector2(0,38)])
			for h in [22,12,0]:
				draw_set_transform(Vector2(0,h))
				draw_colored_polygon(poly,c.darkened(h*0.022))
			if q==cursor or q==u.p:
				poly.append(poly[0])
				draw_polyline(poly,GOLD if q==cursor else Color.WHITE,4)
			if q in ROCK:
				for j in 3:
					draw_colored_polygon([p+Vector2(-30+j*6,12-j*13),p+Vector2(0,-34-j*14),p+Vector2(30-j*6,12-j*13)],Color("122f39").lightened(j*0.08))
			if v:
				var tint=RED if v.red else BLUE
				var a=p.x
				var b=p.y
				draw_circle(p,22,Color("162437"))
				box(a-17,b-29,34,34,tint.darkened(0.3))
				box(a-14,b-44,28,26,tint)
				box(a-10,b-34,20,8,Color("142033"))
				box(a-5,b-33,4,4,GOLD)
				if v.kind==0:
					box(a-23,b-19,22,20,GOLD)
					box(a+19,b-36,5,38,Color.WHITE)
				elif v.kind==1:draw_arc(p+Vector2(12,-15),19,-1.4,1.4,18,GOLD,4)
				else:
					box(a+21,b-34,4,36,GOLD)
					draw_circle(p+Vector2(23,-36),8,Color.WHITE)
				box(a-28,b+10,56,8,Color.BLACK)
				box(a-27,b+11,54.0*v.hp/v.max,6,tint)
	box(974,28,346,664,Color("1e2d42"))
	var accent=RED if u.red else BLUE
	label(1000,78,"GUARDA RUBRA" if u.red else "SUA VEZ",21,accent)
	label(1000,135,u.title,38)
	label(1000,180,"Vida   %d / %d"%[u.hp,u.max],25,accent)
	label(1000,224,"Dano  %d     Alcance  %d"%[u.power,u.reach])
	label(1000,270,"Cura aliados em verde" if u.kind==2 else "Ataque alvos em vermelho",20,GOLD)
	var focus=unit(cursor)
	label(1000,322,("%s   %d PV"%[focus.title,focus.hp]) if focus else "Mover até 2 casas",21)
	label(1000,370,"A    Mover / agir",24,BLUE)
	for i in 3:
		box(994,400+i*90,306,74,Color("334760"))
		label(1012,445+i*90,["B   Desfazer movimento","X   Aguardar" if result=="" else "X   Jogar de novo",update][i],21)
	label(60,696,logline,22,GOLD)
	if result!="":
		box(210,284,580,138,Color("101928"))
		label(415,347,result,42,GOLD)
		label(357,390,"Toque para jogar de novo")
