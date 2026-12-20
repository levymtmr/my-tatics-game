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
var update="Atualizações"
var url=""
var busy=false

func _ready():
	reset_battle()

func reset_battle():
	for i in 6:
		var k=i%3
		var hp=[14,9,10][k]
		army.append({"energy":2,"p":Vector2i(1 if i<3 else 5,[3,5,1][k]),"hp":hp,"max":hp,"kind":k,"title":["Guardião","Arqueira","Oráculo"][k],"reach":[1,3,2][k],"power":[5,3,4][k],"red":i>=3})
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
		open("enemy")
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
		await jump(dest)
		cursor=dest
		queue_redraw()
		await get_tree().create_timer(0.5).timeout
		finish(victim if target(victim) else null)

func finish(v=null):
	var u=army[turn]
	normal=mode=="basic" or (u.red and u.energy==0)
	u.energy=clampi(u.energy+(1 if normal or not v else -1),0,2)
	logline=u.title+" aguardou"
	if v:
		locked=true
		foe=v
		art=3 if v.red==u.red else u.kind
		logline="Ataque normal" if normal else ARTS[art]
		delta_hp=clampi(v.hp+(u.power if art==3 else -u.power+(2 if normal else 0)),0,v.max)-v.hp
		await animate(0.0,0.6,0.37 if normal else 0.68)
		var amount=delta_hp
		v.hp=clampi(v.hp+amount,0,v.max)
		await animate(0.6,1.0,0.46)
		locked=false
		foe=null
		logline="%s  →  %s  %+d" % [u.title,v.title,amount]
	for side in [true,false]:
		if not army.any(func(a):return a.hp>0 and a.red==side):
			result="Vitória" if side else "Derrota"
			open("end")
			return
	spent.append(turn)
	var next=-1
	for i in 6:
		if army[i].hp>0 and i not in spent:
			next=i
			break
	if next<0:
		spent.clear()
		round_no+=1
		for i in 3:
			if army[i].hp>0:
				next=i
				break
	turn=next
	open("select")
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
				if int(data.code)>4:
					url="https://github.com/levymtmr/my-tatics-game/releases/latest/download/brasas.apk"
					update="Baixar atualização"
	req.queue_free()
	busy=false
	queue_redraw()

var mode="home"
var choice=0
var spent=[]
var hint=""
var clock=0.0
const MENUS=["home","help","actions","skills","pause","end"]
const AIM=["basic","spell","heal"]
const INK=Color("141824f5")
const BACK=Rect2(1110,628,194,71)

func _process(dt):
	clock+=dt
	if not locked and mode not in ["help","home","pause","end"]:queue_redraw()

func open(page):
	mode=page
	choice=0
	hint=""
	queue_redraw()

func options():
	var u=army[turn]
	match mode:
		"home":return ["Iniciar batalha","Como jogar",update]
		"help":return ["Voltar"]
		"pause":return ["Continuar","Menu inicial"]
		"end":return ["Jogar novamente","Menu inicial"]
		"actions":return ["Mover" if u.p==start else "Desfazer movimento","Ataque normal","Jutsus  ·  %d/2"%u.energy,"Aguardar","Voltar"]
		"skills":
			var names=[ARTS[u.kind]]
			if u.kind==2:names.append(ARTS[3])
			return names+["Voltar"]
	return []

func menu_rect(i):
	if mode=="home":return Rect2(108,328+i*89,370,74)
	if mode=="help":return Rect2(165,545,300,72)
	if mode in ["end","pause"]:return Rect2(500,327+i*88,360,74)
	return Rect2(58 if screen(army[turn].p).x>=680 else 995,210+i*75,307,68)

func allowed(v):
	if not v or v.hp<=0:return false
	var u=army[turn]
	if distance(u.p,v.p)>u.reach:return false
	if mode=="heal":return not v.red and v.hp<v.max
	return v.red

func back():
	match mode:
		"help":open("home")
		"select":open("pause")
		"pause":open("select")
		"actions":
			await jump(start)
			cursor=start
			open("select")
		"skills","move","basic":open("actions")
		"spell","heal":open("skills")
		"end":get_tree().reload_current_scene()

func choose():
	var u=army[turn]
	match mode:
		"home":
			if choice==0:open("select")
			elif choice==1:open("help")
			else:check_update()
		"help":back()
		"pause","end":
			if choice==1:get_tree().reload_current_scene()
			elif mode=="pause":open("select")
			else:
				army.clear()
				round_no=1
				turn=0
				spent.clear()
				result=""
				reset_battle()
				open("select")
		"actions":
			match choice:
				0:
					if u.p!=start:
						await jump(start)
						cursor=start
					else:open("move")
				1:aim("basic")
				2:
					if u.energy>0:open("skills")
					else:hint="Ataque ou aguarde para recuperar energia"
				3:finish()
				4:back()
		"skills":
			if choice==options().size()-1:back()
			else:aim("spell" if choice==0 else "heal")

func aim(page):
	open(page)
	for v in army:
		if allowed(v):
			cursor=v.p
			return
	hint="Sem alvo ao alcance · Volte para escolher outra ação"

func confirm():
	var v=unit(cursor)
	if mode=="select":
		if v and not v.red and army.find(v) not in spent:
			turn=army.find(v)
			begin()
			open("actions")
		elif v:hint="%s  ·  %d/%d PV  ·  %s"%[v.title,v.hp,v.max,"Clã Rubro" if v.red else "Já agiu"]
	elif mode=="move":
		if cursor in moves():
			await jump(cursor)
			open("actions")
	elif mode in AIM and allowed(v):finish(v)

func tap(p):
	if mode in MENUS:
		for i in options().size():
			if menu_rect(i).has_point(p):
				choice=i
				choose()
				return
		if mode in ["actions","skills"]:back()
		return
	if BACK.has_point(p):
		back()
		return
	var offset=p-Vector2(680,136)
	var q=Vector2i(roundi(offset.y/78+offset.x/132),roundi(offset.y/78-offset.x/132))
	if mode!="move":
		var nearest=50.0
		for v in army:
			if v.hp<1 or (mode in AIM and not allowed(v)):continue
			var gap=p.distance_to(screen(v.p)-Vector2(0,32))
			if gap<nearest:
				nearest=gap
				q=v.p
	if Rect2i(0,0,7,7).has_point(q):
		cursor=q
		confirm()

func _input(e):
	if locked or mode=="enemy":return
	if e is InputEventScreenTouch:
		if e.pressed and e.index==0:tap(e.position)
		return
	if e is InputEventMouseButton and e.pressed and e.button_index==1:
		tap(e.position)
		return
	var cmd=-1
	if e is InputEventJoypadButton and e.pressed:
		cmd=[JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_X,JOY_BUTTON_START].find(e.button_index)
	elif e is InputEventKey and e.pressed and not e.echo:
		cmd=[KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_ENTER,KEY_ESCAPE,KEY_SPACE,KEY_P].find(e.keycode)
	if cmd<0:return
	if cmd==5 or (cmd==7 and mode=="select"):back()
	elif cmd==6 and mode=="actions":finish()
	elif mode in MENUS:
		if cmd<4:choice=posmod(choice+(-1 if cmd in [0,2] else 1),options().size())
		elif cmd==4:choose()
	elif cmd<4:
		hint=""
		cursor=(cursor+DIR[cmd]).clamp(Vector2i.ZERO,Vector2i(6,6))
	elif cmd==4:confirm()

func button(rect,title,focus):
	var p=rect.position
	draw_rect(rect,Color("963c2c") if focus else INK)
	draw_rect(rect,GOLD if focus else Color("82715d"),false,2)
	label(p.x+21,p.y+rect.size.y/2+8,title,23,GOLD if focus else Color.WHITE)

func panel():
	if mode=="home":
		box(66,80,454,555,INK)
		box(66,80,454,5,GOLD)
		label(108,157,"PASSO  DO  ECLIPSE",21,GOLD)
		label(103,240,"BRASAS",76)
		label(108,285,"T Á T I C A S",32,BLUE)
		ninja(army[1],Rect2(544,315,332,332))
		ninja(army[2],Rect2(975,320,330,330))
		ninja(army[0],Rect2(684,201,480,480))
	elif mode=="help":
		box(100,65,1160,590,INK)
		label(165,150,"Como jogar",44,GOLD)
		var lines=["Elimine o Clã Rubro. Cada aliado age uma vez por rodada.","Toque em um ninja ou use o direcional e A para selecionar.","Mova até duas casas. Você pode desfazer antes de agir.","Ataque normal ou Aguardar recupera 1 de energia. Jutsu custa 1.","O Oráculo também cura aliados. Use B ou Voltar para cancelar.","Na batalha, use Pausa ou Start para sair."]
		for i in lines.size():label(165,218+i*53,lines[i],25)
	elif mode in ["pause","end"]:
		box(0,0,1360,720,Color("101523b0"))
		box(455,197,450,343,INK)
		label(510,278,result if mode=="end" else "Pausa",43,GOLD)
	elif mode in ["actions","skills"]:
		var p=menu_rect(0).position
		var u=army[turn]
		box(p.x,p.y-94,307,91,INK)
		label(p.x+17,p.y-54,u.title,27,BLUE)
		label(p.x+17,p.y-19,"%d/%d PV   ·   Alcance %d"%[u.hp,u.max,u.reach],20)
	for i in options().size():button(menu_rect(i),options()[i],choice==i)

func hud():
	if mode in ["end","pause"]:
		panel()
		return
	box(46,25,270,58,INK)
	label(67,63,"RODADA  %02d   ·   %s"%[round_no,"Rubro" if army[turn].red else "Jade"],21,GOLD)
	if locked or mode=="enemy":
		if foe:
			box(454,640,452,62,INK)
			label(485,680,logline,24,GOLD)
		return
	if mode in MENUS:panel()
	else:button(BACK,"Pausa" if mode=="select" else "Voltar",false)
	var msg=hint
	if msg=="":
		match mode:
			"select":msg="Selecione um aliado"
			"move":msg="Escolha uma casa azul"
			"basic":msg="Ataque normal  ·  %d dano"%(army[turn].power-2)
			"spell":msg="%s  ·  %d dano"%[ARTS[army[turn].kind],army[turn].power]
			"heal":msg="Selo da Primavera  ·  +4 PV"
	if msg!="":
		box(46,644,ThemeDB.fallback_font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+46,56,INK)
		label(69,680,msg,22)

func label(x,y,s,size=22,c=Color.WHITE):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

const NINJAS=preload("res://ninjas.png")
const VALLEY=preload("res://vale.png")

func ninja(v,rect):
	var origin=Vector2(v.kind*512,512 if v.red else 0)
	if locked and v==army[turn]:
		var index=-1
		if not foe:index=int(phase*4)%2
		elif not normal and phase<0.22:index=2
		elif not normal and phase>=0.34 and phase<0.77 and v.kind==2:index=3
		elif phase<0.86 and (v.kind!=1 or phase<0.36):
			draw_texture_rect_region(STRIKE,rect,Rect2(origin,Vector2(512,512)))
			return
		if index>=0:
			var offset=Vector2(index%2,int(index/2))*256
			draw_texture_rect_region(MOTION,rect,Rect2(origin+offset,Vector2(256,256)))
			return
	draw_texture_rect_region(NINJAS,rect,Rect2(origin,Vector2(512,512)))


var normal=false
const MOTION=preload("res://motion.png")

func _draw():
	draw_texture_rect(VALLEY,Rect2(0,0,1360,720),false)
	if mode in ["home","help"]:
		panel()
		return
	var u=army[turn]
	var cells=moves() if mode=="move" else []
	for y in 7:
		for x in 7:
			var q=Vector2i(x,y)
			var p=screen(q)
			var v=unit(q)
			var c=Color("716465") if (x+y)%2 else Color("897976")
			if not locked:
				if q in cells:c=Color("268b89")
				if mode in AIM and allowed(v):c=Color("357c47") if not v.red else Color("ad4944")
			var poly=PackedVector2Array([p+Vector2(-65,0),p+Vector2(0,-38),p+Vector2(65,0),p+Vector2(0,38)])
			for h in [22,12,0]:
				draw_set_transform(Vector2(0,h))
				draw_colored_polygon(poly,c.darkened(h*0.022))
			if not locked and (q==cursor or (q==u.p and mode!="select")):
				poly.append(poly[0])
				draw_polyline(poly,GOLD if q==cursor else Color.WHITE,4)
			if q in ROCK:
				for j in 3:
					draw_colored_polygon([p+Vector2(-30+j*6,12-j*13),p+Vector2(0,-34-j*14),p+Vector2(30-j*6,12-j*13)],Color("122f39").lightened(j*0.08))
			if v and not (locked and v==u):
				var tint=RED if v.red else (Color.GRAY if army.find(v) in spent else BLUE)
				var a=p.x
				var b=p.y
				draw_set_transform(p,0,Vector2(1,0.38))
				draw_circle(Vector2.ZERO,36,Color("16131acc"))
				draw_arc(Vector2.ZERO,35,0,TAU,48,tint,4)
				draw_set_transform(Vector2.ZERO)
				var kick=0.0
				if foe==v and art!=3 and phase>=0.6:
					kick=sin((phase-0.6)*TAU*6)*12*(1-phase)/0.4
				var breath=sin(clock*3+army.find(v))*1.6
				ninja(v,Rect2(a-49+kick,b-88-breath,98,98+breath))
				if mode=="select" and not v.red and army.find(v) not in spent:
					var tip=p+Vector2(0,-91+breath)
					draw_colored_polygon([tip,tip+Vector2(-8,-10),tip+Vector2(8,-10)],BLUE)
				box(a-30,b+13,60,9,Color("100e16"))
				box(a-28,b+15,56.0*v.hp/v.max,5,tint)
	if locked:draw_action(u)
	hud()

const STRIKE=preload("res://ataques.png")
const ARTS=["Corte da Fornalha","Flecha da Tempestade","Vórtice de Jade","Selo da Primavera"]
const COLORS=[Color("ff7024"),Color("64bdff"),Color("48ffdf"),Color("98ff78")]
var locked=false
var phase=0.0
var foe
var art=0
var delta_hp=0
var landing

func screen(p):
	return Vector2(680+(p.x-p.y)*66,136+(p.x+p.y)*39)

func frame(t):
	phase=t
	queue_redraw()

func animate(a,b,seconds):
	frame(a)
	var tween=create_tween()
	tween.tween_method(frame,a,b,seconds)
	await tween.finished

func jump(dest):
	var u=army[turn]
	if u.p==dest:return
	locked=true
	var path=[dest]
	if distance(u.p,dest)==2:
		for d in DIR:
			var mid=u.p+d
			if distance(mid,dest)==1 and mid not in ROCK and not unit(mid):
				path.push_front(mid)
				break
	for cell in path:
		landing=cell
		await animate(0.0,1.0,0.32)
		u.p=cell
	locked=false
	queue_redraw()

func glow(p,r,c):
	for i in range(4,0,-1):
		draw_circle(p,r*i,Color(c,0.10))
	draw_circle(p,r,c)
	draw_circle(p,r*0.52,Color.WHITE)

func draw_action(u):
	var a=screen(u.p)
	var b=screen(foe.p if foe else landing)
	var d=a.direction_to(b)
	var t=phase
	var pos=a
	if not foe:
		pos=a.lerp(b,t)
		draw_set_transform(pos,0,Vector2(1,0.34))
		draw_circle(Vector2.ZERO,28,Color("15152699"))
		draw_set_transform(Vector2.ZERO)
		pos.y-=abs(sin(t*TAU))*7
		for i in 5:
			var dust=fmod(t*2+i*0.2,1.0)
			draw_circle(pos-d*dust*36+Vector2(0,5-dust*9),2+4*dust,Color(GOLD,0.5*(1-dust)))
		for i in 5:
			var trail=pos+Vector2(0,-12-i*10)
			draw_line(trail,trail-d*(20+i*7),Color(Color.WHITE,0.55),2)
	else:
		var lunge=smoothstep(0.31,0.56,t)-smoothstep(0.69,0.98,t)
		pos+=d*(lunge*(36 if art==0 else 9)-sin(minf(t/0.32,1)*PI)*8)
		box(0,0,1360,720,Color(0.04,0.02,0.11,0.27*sin(t*PI)))
	var reverse=(b.x<a.x)!=u.red and a!=b
	draw_set_transform(pos,0,Vector2(-1 if reverse else 1,1))
	ninja(u,Rect2(-49,-88,98,98))
	draw_set_transform(Vector2.ZERO)
	if not foe:return
	a.y-=37
	b.y-=37
	var c=COLORS[art]
	var travel=clampf((t-0.32)/0.28,0,1)
	var hit=clampf((t-0.6)/0.4,0,1)
	var head=a.lerp(b,travel)
	if normal:
		if t>=0.32 and t<0.6:
			draw_line(head-d*30,head,Color.WHITE,4,true)
			draw_line(head-d*9+d.orthogonal()*5,head,GOLD,3,true)
		elif t>=0.6:
			draw_line(b+Vector2(-32,27),b+Vector2(32,-27),Color(GOLD,1-hit),6,true)
			label(b.x-18,b.y-37-hit*34,str(delta_hp),31)
		return
	if t<0.32:
		var center=a+d*24
		for i in 10:
			var angle=i*TAU/10+t*6
			var ray=Vector2.from_angle(angle)
			draw_line(center+ray*(60-150*t),center+ray*(72-150*t),c,3,true)
		glow(center,4+t*26,c)
		return
	if hit<0.6:
		var fade=1-hit/0.6
		match art:
			0:
				var pivot=b-d*44
				var angle=d.angle()-1.3+travel*2.5
				for i in 26:
					var r=Vector2.from_angle(angle-i*0.086)
					var p=pivot+r*49
					var tail=(1-i/26.0)*fade
					draw_circle(p,16*tail,c)
					draw_circle(p-r*4,9*tail,GOLD)
					draw_circle(p-r*6,4*tail,Color.WHITE)
					draw_line(p,p+r*(12+11*sin(i*42+t*62))*tail,c,3,true)
			1:
				for j in [-1,1]:
					var points=PackedVector2Array([a])
					for i in range(1,12):
						points.append(a.lerp(head,i/12.0)+d.orthogonal()*sin(i*17+t*104*j)*13)
					points.append(head)
					draw_polyline(points,Color(c,fade),5,true)
					draw_polyline(points,Color(Color.WHITE,fade),1.6,true)
				draw_line(head-d*36,head,Color.WHITE,4,true)
				glow(head,7*fade,c)
			2,3:
				for i in 5:
					var angle=t*18+i*TAU/5
					var radius=(22+travel*17)*fade
					draw_arc(head,radius,angle,angle+1.1,16,c,6*fade,true)
					draw_arc(head,radius*0.83,angle,angle+0.9,16,Color.WHITE,3*fade,true)
				glow(head,12*fade,c)
	if t>=0.6:
		var ink=Color(c,1-hit)
		draw_arc(b,18+hit*58,0,TAU,48,ink,4*(1-hit)+0.1,true)
		for i in 18:
			var ray=Vector2.from_angle(i*TAU/18)
			var point=b+ray*(14+sqrt(hit)*(30+i%5*10))
			if art==3:
				point.y-=hit*42
				draw_line(point-Vector2(4,0),point+Vector2(4,0),ink,3)
				draw_line(point-Vector2(0,4),point+Vector2(0,4),ink,3)
			else:
				draw_line(point,point-ray*18*(1-hit),ink,4,true)
		glow(b,16*(1-hit),c)
		var y=maxf(38,b.y-44-hit*30)
		label(b.x-17,y+2,"%+d"%delta_hp,32,Color.BLACK)
		label(b.x-19,y,"%+d"%delta_hp,32,c)

func _notification(what):
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and not locked and mode!="enemy":
		if mode=="home":get_tree().quit()
		else:back()
