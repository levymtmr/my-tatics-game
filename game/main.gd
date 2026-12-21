extends Node2D

const GOLD=Color("ffcf79")
const BLUE=Color("65ebde")
const RED=Color("ff806d")
const DIR=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
var ROCK=[]
var army=[]
var turn=0
var round_no=1
var cursor=Vector2i.ZERO
var start
var result=""
var logline="Derrote a guarda rubra"
var update="Atualizações"

const Career=preload("res://career.gd")
const CLANS=preload("res://clans.png")
const PAGES=["missions","dojo","train"]
var career=Career.new()
var saved=true

func _ready():
	environment_setup()
	career.load_data()
	reset_battle()

func reset_battle():
	army.clear()
	turn=0
	round_no=1
	result=""
	spent.clear()
	configure_field()
	for k in career.party:
		var ally=career.fighter(k)
		var saved_team=career.formations.get(stage,{})
		ally.p=saved_team[k] if saved_team.keys()==career.party else zones[army.size()]
		army.append(ally)
	var slots=[Vector2i(5,3),Vector2i(5,5),Vector2i(5,1),Vector2i(6,2),Vector2i(6,4)]
	if career.mission>0:
		slots=[Vector2i(5,3),Vector2i(5,6),Vector2i(5,0),Vector2i(7,2),Vector2i(7,4)]
	for k in Career.WAVES[career.mission]:
		var enemy=career.fighter(k,true)
		enemy.p=slots[army.size()-3]
		army.append(enemy)
	begin()

func page_options():
	match mode:
		"missions":return Career.MAPS+["Voltar"]
		"dojo":return Career.NAMES+["Voltar"]
		"train":return [ARTS[Career.BASIC[career.student]],ARTS[Career.SPECIAL[career.student]],"Arte compartilhada","Voltar"]
	return []

func page_rect(i):
	if mode=="missions":
		if i==5:return Rect2(72,599,245,72)
		return Rect2(72,129+89*i,555,79)
	if mode=="train":return Rect2(625,162+i*110,629,97)
	if i<6:return Rect2(71+(i%3)*411,116+int(i/3)*209,397,196)
	return Rect2(71,578,204,84)

func page_choose():
	match mode:
		"missions":
			if choice==5:open("home")
			elif choice<=career.clears:
				career.mission=choice
				prepare()
			else:hint="Vença a missão anterior"
		"dojo":
			if choice==6:open("home")
			else:
				career.student=choice
				open("train")
		"train":
			if choice==3:open("dojo")
			elif career.training[career.student]&(1<<choice):hint="Técnica já dominada"
			elif career.points(career.student)<=0:hint="Vença uma missão com este ninja"
			else:
				saved=career.learn(choice)
				hint="Domínio adquirido" if saved else "Falha ao salvar"

func page_draw():
	box(39,25,1282,671,Color("111829ed"))
	box(39,25,1282,4,GOLD)
	var titles=["Missões   /   %d de 5 concluídas"%career.clears,"Dojo   /   Escolha um ninja","Carreira   /   "+Career.NAMES[career.student]]
	label(72,84,titles[PAGES.find(mode)],35,GOLD)
	for i in options().size():
		var r=page_rect(i)
		var p=r.position
		var active=choice==i
		draw_rect(r,Color("773426") if active else Color("222d42"))
		draw_rect(r,GOLD if active else Color("746153"),false,2)
		if mode=="dojo" and i<6:
			var w=career.fighter(i)
			ninja(w,Rect2(p+Vector2(8,18),Vector2(154,154)))
			label(p.x+170,p.y+44,w.title,27,GOLD)
			label(p.x+170,p.y+78,"%s  ·  Nv. %d"%[Career.ROLES[i],career.level(i)],19)
			label(p.x+170,p.y+112,"%d PV   %d MP"%[w.hp,w.mp],19)
			var tagline="%s  ·  %d pt"%[career.rank(i),career.points(i)]
			label(p.x+170,p.y+164,tagline,18,BLUE)
		elif mode=="missions" and i<5:
			label(p.x+20,p.y+48,"%02d    %s"%[i+1,Career.MAPS[i]],24)
			label(p.x+391,p.y+47,"Concluída" if i<career.clears else ("Disponível" if i==career.clears else "Bloqueada"),18,BLUE if i<=career.clears else GOLD)
		elif mode=="train" and i<3:
			var k=career.student
			var shared=ARTS[shared_id(k)]
			var lesson=shared if i==2 else options()[i]
			label(p.x+19,p.y+37,lesson,25,GOLD)
			label(p.x+19,p.y+72,["+2 de dano no jutsu base","+2 de dano no jutsu avançado","Aprender técnica extra  ·  7 MP"][i],19)
			label(p.x+473,p.y+39,"Dominado" if career.training[k]&(1<<i) else "1 ponto",18,BLUE)
		else:label(p.x+23,p.y+r.size.y/2+9,options()[i],24)
	if mode=="missions":
		var m=mini(choice,4)
		label(696,171,"CLÃ RUBRO   /   %d inimigos"%Career.WAVES[m].size(),23,GOLD)
		for j in Career.WAVES[m].size():
			ninja(career.fighter(Career.WAVES[m][j],true),Rect2(666+j%3*191,196+int(j/3)*170,169,169))
		label(682,585,"Mirante   +1 de dano à distância contra alvos abaixo",19,GOLD)
		label(682,624,"Abrigo   −1 dano à distância    ·    Lanterna   +3 MP",19,BLUE)
		label(341,646,hint,19,RED)
	elif mode=="train":
		var k=career.student
		ninja(career.fighter(k),Rect2(132,127,345,345))
		label(100,520,"%s   ·   Nível %d   ·   %d vitórias"%[career.rank(k),career.level(k),career.wins[k]],22)
		label(100,563,"Pontos de domínio   %d"%career.points(k),24,BLUE)
		label(100,614,hint if hint!="" else "Um ponto por vitória, até três.",21,GOLD)
	else:
		label(311,616,"Vença missões para dominar jutsus.",22,GOLD)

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
				if q in diamonds and q not in ROCK and not unit(q) and q not in cells:cells.append(q)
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
			if q in diamonds and q not in ROCK and q not in costs and (q==start or not unit(q)):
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
	normal=mode=="basic" or (u.red and u.mp<4)
	if u.red:skill=ENEMY_SKILLS[u.kind]
	if v and not normal and u.mp<cost(skill):return
	hits.clear()
	var gain=6 if not v else (3 if normal else -cost(skill))
	if near_object(u.p,false):gain+=3
	u.mp=clampi(u.mp+gain,0,u.maxmp)
	logline=u.title+" aguardou"
	if v:
		locked=true
		foe=v
		art=0 if normal else skill
		logline="Ataque normal" if normal else ARTS[art]
		sound.play("corte" if normal else sound.CAST[art])
		hits=calculate(v)
		delta_hp=hits[army.find(v)]
		await animate(0.0,0.6,0.37 if normal else 0.68)
		sound.play("cura" if art==3 else "impacto",1.22 if art==3 else (0.84 if mode=="ultimate" else 1.0))
		var amount=delta_hp
		for id in hits:army[id].hp+=hits[id]
		await animate(0.6,1.0,0.46)
		locked=false
		foe=null
		logline="%s  →  %s  %+d" % [u.title,v.title,amount]
	for side in [true,false]:
		if not army.any(func(a):return a.hp>0 and a.red==side):
			result="Vitória" if side else "Derrota"
			sound.play("vitoria" if side else "derrota")
			if side:saved=career.award()
			open("end")
			return
	spent.append(turn)
	var next=-1
	for i in army.size():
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
	if OS.get_name()!="Android":
		update="Disponível no Android"
	elif Engine.has_singleton("AndroidRuntime") and Engine.has_singleton("JavaClassWrapper"):
		var runtime=Engine.get_singleton("AndroidRuntime")
		var bridge=Engine.get_singleton("JavaClassWrapper").wrap("com.levymtmr.brasas.Updater")
		if bridge:
			bridge.launch(runtime.getActivity())
		else:update="Atualizador indisponível"
	else:update="Android indisponível"
	queue_redraw()

var mode="home"
var choice=0
var spent=[]
var hint=""
var clock=0.0
const MENUS=["settings","missions","dojo","train","home","help","actions","skills","pause","end"]
const AIM=["basic","spell","heal","ultimate"]
const INK=Color("141824f5")
const BACK=Rect2(1110,628,194,71)

func _process(dt):
	clock+=dt
	if not locked and mode not in ["help","home","pause","end"]:queue_redraw()

func open(page):
	var resize=(mode=="deploy")!=(page=="deploy")
	armed=false
	mode=page
	threat.clear()
	if resize:configure_field()
	choice=0
	hint=""
	queue_redraw()

func options():
	if mode in PAGES:return page_options()
	var u=army[turn]
	match mode:
		"home":return ["Campanha","Dojo de jutsus","Como jogar","Opções",update]
		"settings":return ["Grade   ·   "+("Visível" if grid else "Oculta"),"Música   ·   "+("Ligada" if sound.music else "Desligada"),"Efeitos   ·   "+("Ligados" if sound.effects else "Desligados"),"Voltar"]
		"help":return ["Voltar"]
		"pause":return ["Continuar","Opções","Menu inicial"]
		"end":return ["Missões" if result=="Vitória" else "Tentar novamente","Menu inicial"]
		"actions":return ["Mover" if u.p==start else "Desfazer movimento","Ataque normal","Jutsus  ·  %d MP"%u.mp,"Aguardar","Voltar"]
		"skills":
			var names=[]
			for id in skills(u):names.append(ARTS[id])
			return names+["Voltar"]
	return []

func menu_rect(i):
	if mode in PAGES:return page_rect(i)
	if mode=="home":return Rect2(108,302+i*73,370,65)
	if mode=="help":return Rect2(165,545,300,72)
	if mode in ["pause","settings"]:return Rect2(480,225+i*92,400,78)
	if mode=="end":return Rect2(500,327+i*88,360,74)
	return Rect2(58 if screen(army[turn].p).x>=680 else 982,211+i*79,320,73)

func allowed(v):
	if not v or v.hp<=0:return false
	var u=army[turn]
	if distance(u.p,v.p)>reach():return false
	if mode=="heal":return not v.red and v.hp<v.max
	return v.red

func back():
	if mode=="deploy":
		deploy_command(5)
		return
	sound.play("voltar")
	if mode=="settings":
		open(previous)
		return
	match mode:
		"missions","dojo":open("home")
		"train":open("dojo")
		"help":open("home")
		"select":open("pause")
		"pause":open("select")
		"actions":
			await jump(start)
			cursor=start
			open("select")
		"skills","move","basic":open("actions")
		"spell","heal","ultimate":open("skills")
		"end":get_tree().reload_current_scene()

func choose():
	sound.play("ok")
	if mode=="settings":
		settings_action()
		return
	if (mode=="home" and choice==3) or (mode=="pause" and choice==1):
		previous=mode
		open("settings")
		return
	if mode in PAGES:
		page_choose()
		return
	var u=army[turn]
	match mode:
		"home":
			if choice==0:
				open("missions")
				choice=mini(4,career.clears)
			elif choice==1:open("dojo")
			elif choice==2:open("help")
			else:check_update()
		"help":back()
		"pause","end":
			if choice==options().size()-1:get_tree().reload_current_scene()
			elif mode=="pause":open("select")
			elif result=="Vitória":
				open("missions")
				choice=mini(4,career.clears)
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
					open("skills")
				3:finish()
				4:back()
		"skills":
			if choice==options().size()-1:back()
			else:
				var id=skills(u)[choice]
				if u.mp<cost(id):hint="MP insuficiente · Ataque ou aguarde"
				else:
					skill=id
					aim("heal" if id==3 else ("spell" if choice==0 else "ultimate"))

const ENEMY_SKILLS=[0,1,2,13,14,15]
var skill=0

func shared_id(k):
	return 6 if k in [0,1,3] else 4

func skills(u):
	var k=u.kind
	var ids=[Career.BASIC[k]]
	if k==2:ids.append(3)
	ids.append(Career.SPECIAL[k])
	if career.training[k]&4:ids.append(shared_id(k))
	return ids

func cost(id):
	return [4,4,4,5,7,7,7,4,5,4,8,7,7,4,4,4][id]

func near_object(p,tree):
	for stone in ROCK:
		if (props[stone] not in [4,6])==tree and distance(stone,p)==1:return true
	return false

func aim(page):
	if page=="heal":skill=3
	open(page)
	for v in army:
		if allowed(v):
			cursor=v.p
			return
	hint="Sem alvo ao alcance · Volte para escolher outra ação"

func confirm():
	sound.play("ok",1.12)
	var v=unit(cursor)
	if mode=="select":
		threat.clear()
		if cursor in ROCK:
			hint=prop_hint(cursor)
		elif v and not v.red and army.find(v) not in spent:
			turn=army.find(v)
			begin()
			open("actions")
		elif v:
			if v.red:show_threat(v.p,v)
			var detail=ARTS[ENEMY_SKILLS[v.kind]] if v.red else "Já agiu"
			hint="%s   %d PV   %d MP   ·   %s"%[v.title,v.hp,v.mp,detail]
		elif cursor in high:hint="Mirante · +1 dano à distância contra alvos abaixo"
		else:hint=""
	elif mode=="move":
		if cursor in moves():
			await jump(cursor)
			open("actions")
	elif mode in AIM and allowed(v):
		if armed and marked==cursor:finish(v)
		else:
			armed=true
			marked=cursor

func tap(p):
	if mode in MENUS:
		for i in options().size():
			if menu_rect(i).has_point(p):
				choice=i
				choose()
				return
		if mode in ["actions","skills"]:back()
		return
	if mode in AIM and armed and CONFIRM.has_point(p):
		confirm()
		return
	if BACK.has_point(p):
		back()
		return
	var q=cell_at(p)
	if mode!="move":
		var nearest=50.0
		for v in army:
			if v.hp<1 or (mode in AIM and not allowed(v)):continue
			var gap=p.distance_to(screen(v.p)-Vector2(0,32))
			if gap<nearest:
				nearest=gap
				q=v.p
	if q in diamonds:
		if cursor!=q:armed=false
		cursor=q
		confirm()

func _input(e):
	if mode=="deploy" and (e is InputEventScreenTouch or e is InputEventScreenDrag or e is InputEventMouseButton or e is InputEventMouseMotion):
		deploy_pointer(e)
		return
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
	if cmd<4:sound.play("cursor")
	if mode=="deploy":
		deploy_command(cmd)
		return
	if cmd==5 or (cmd==7 and mode=="select"):back()
	elif cmd==6 and mode=="actions":finish()
	elif mode in MENUS:
		if cmd<4:
			var step=3 if mode=="dojo" and cmd>=2 and choice<6 else 1
			choice=posmod(choice+(-step if cmd in [0,2] else step),options().size())
		elif cmd==4:choose()
	elif cmd<4:
		hint=""
		armed=false
		move_cursor(cmd)
	elif cmd==4:confirm()

func button(rect,title,focus):
	var p=rect.position
	draw_rect(rect,Color("963c2c") if focus else INK)
	draw_rect(rect,GOLD if focus else Color("82715d"),false,2)
	label(p.x+21,p.y+rect.size.y/2+8,title,23,GOLD if focus else Color.WHITE)

func panel():
	if mode in ["pause","settings"]:
		box(0,0,1360,720,Color("10152399"))
		box(440,102,480,516,INK)
		box(440,102,480,4,GOLD)
		label(482,182,"Pausa" if mode=="pause" else "Opções",38,GOLD)
		if hint!="":label(482,604,hint,18)
	elif mode=="home":
		box(66,80,454,599,INK)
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
		var lines=["Elimine o Clã Rubro. Cada aliado age uma vez por rodada.","Toque em um ninja ou use o direcional e A para selecionar.","Mova até duas casas. Você pode desfazer antes de agir.","Ataque normal recupera 3 MP. Aguardar recupera 6 MP.","O Oráculo também cura aliados. Use B ou Voltar para cancelar.","Veja a previsão e confirme com A ou toque no alvo novamente."]
		for i in lines.size():label(165,218+i*53,lines[i],25)
	elif mode=="end":
		box(0,0,1360,720,Color("101523b0"))
		box(455,197,450,343,INK)
		if mode=="end" and result=="Vitória":
			label(488,309,"Equipe evoluiu · Confira o dojo" if saved else "Falha ao salvar progresso",20,BLUE)
		label(510,278,result if mode=="end" else "Pausa",43,GOLD)
	elif mode in ["actions","skills"]:
		var p=menu_rect(0).position
		var u=army[turn]
		card_header(p,u)
		for i in options().size():action_card(i,u)
		return
	for i in options().size():button(menu_rect(i),options()[i],choice==i)

func hud():
	if mode in ["end","pause","settings"]:
		panel()
		return
	box(46,25,270,58,INK)
	label(67,63,"RODADA  %02d   ·   %s"%[round_no,"Rubro" if army[turn].red else "Jade"],21,GOLD)
	if locked or mode=="enemy":
		if foe:
			box(910,25,405,62,INK)
			label(943,65,logline,24,GOLD)
		return
	if mode in AIM:
		forecast()
		return
	if mode in MENUS:panel()
	else:button(BACK,"Pausa" if mode=="select" else "Voltar",false)
	if not saved:label(955,65,"Falha ao salvar",22,RED)
	var msg=hint
	if msg=="":
		match mode:
			"select":msg="Selecione um aliado"
			"move":msg="Lanterna +3 MP   ·   Árvore −1 dano à distância"
			"basic":msg="Ataque normal  ·  %d dano"%(army[turn].power-2)
			"spell":msg="%s  ·  %d dano"%[ARTS[army[turn].kind],army[turn].power]
			"heal":msg="Selo da Primavera  ·  +4 PV"
	if msg!="":
		box(46,644,ThemeDB.fallback_font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+40,56,INK)
		label(66,679,msg,19)

func label(x,y,s,size=22,c=Color.WHITE):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

const NINJAS=preload("res://ninjas.png")
const VALLEY=preload("res://vale.png")

func ninja(v,rect):
	if v.kind>=3:
		var frame_id=0
		if locked and v==army[turn]:
			if not foe:frame_id=1 if int(phase*4)%2==0 else 0
			elif phase<0.31:frame_id=2
			elif phase<0.85:frame_id=3
		var src=Vector2((v.kind-3)*512+frame_id%2*256,(512 if v.red else 0)+int(frame_id/2)*256)
		draw_texture_rect_region(CLANS,rect,Rect2(src,Vector2(256,256)))
		return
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
	var menu=mode in PAGES or mode in ["home","help"] or (mode=="settings" and previous=="home")
	if menu:draw_texture_rect(VALLEY,Rect2(0,0,1360,720),false)
	else:Fields.background(self,stage,Rect2(0,0,1360,720))
	if mode in PAGES:
		page_draw()
		return
	if mode in ["home","help"] or (mode=="settings" and previous=="home"):
		panel()
		return
	var u=army[turn]
	var cells=moves() if mode=="move" else []
	weather()
	for code in Fields.TERRACES[stage]:
		var center=screen(Vector2(Fields.coords(code))+Vector2.ONE*0.5)
		if stage in [2,4]:
			stone_terrace(Fields.coords(code))
			continue
		Fields.prop(self,3,center+Vector2(0,32),Vector2(344,172 if mode=="deploy" else 209))
	for q in depth_order:terrain(q,screen(q),unit(q),cells)
	for q in depth_order:
		if q in foundations:
			if foundations[q]==q:building(q)
		elif q in ROCK:obstacle(q,screen(q))
	for q in depth_order:
		var p=screen(q)
		var v=unit(q)
		if v and not (locked and v==u):
			var tint=RED if v.red else (Color.GRAY if army.find(v) in spent else BLUE)
			var a=p.x
			var b=p.y
			draw_set_transform(p,0,Vector2(1,0.38))
			draw_circle(Vector2.ZERO,36,Color("16131acc"))
			draw_arc(Vector2.ZERO,35,0,TAU,48,tint,4)
			draw_set_transform(Vector2.ZERO)
			var kick=0.0
			if foe and army.find(v) in hits and art!=3 and phase>=0.6:
				kick=sin((phase-0.6)*TAU*6)*12*(1-phase)/0.4
			var breath=sin(clock*3+army.find(v))*1.6
			ninja(v,Rect2(a-49+kick,b-88-breath,98,98+breath))
			if mode=="select" and not v.red and army.find(v) not in spent:
				var tip=p+Vector2(0,-91+breath)
				draw_colored_polygon([tip,tip+Vector2(-8,-10),tip+Vector2(8,-10)],BLUE)
	# Render meters last so foreground foliage cannot hide a unit's state.
	for v in army:
		if v.hp<=0 or (locked and v==u):continue
		var p=screen(v.p)
		var tint=RED if v.red else (Color.GRAY if army.find(v) in spent else BLUE)
		box(p.x-30,p.y+11,60,14,Color("100e16"))
		box(p.x-28,p.y+13,56.0*v.hp/v.max,5,tint)
		box(p.x-28,p.y+20,56.0*v.mp/v.maxmp,3,Color("70adff"))
	if mode in AIM and not locked:trajectory()
	if locked:
		draw_action(u)
		if foe and phase>=0.6:
			for id in hits:
				if army[id]==foe:continue
				var blast=screen(army[id].p)-Vector2(0,38)
				var f=(phase-0.6)/0.4
				draw_arc(blast,12+f*53,0,TAU,40,Color(COLORS[art],1-f),6,true)
				label(blast.x-15,blast.y-32-f*25,str(hits[id]),32,Color.WHITE)
	leaves()
	if mode=="deploy":deploy_hud()
	else:hud()

const STRIKE=preload("res://ataques.png")
const ARTS=["Corte da Fornalha","Flecha da Tempestade","Vórtice de Jade","Selo da Primavera","Ecos da Brasa","Tempestade Celeste","Esfera do Vendaval","Punho de Bronze","Laço das Dunas","Agulhas de Gelo","Rajada dos Oito Sóis","Mar de Areia","Lótus Glacial","Abalo de Bronze","Plumas da Noite","Lua Escarlate"]
const COLORS=[Color("ff7024"),Color("64bdff"),Color("48ffdf"),Color("98ff78"),Color("ffc064"),Color("a4baff"),Color("57eeff"),GOLD,Color("ffac43"),BLUE,GOLD,Color("ffc76c"),Color("adfaff"),Color("ff9328"),Color("ac7dff"),RED]
var locked=false
var phase=0.0
var foe
var art=0
var delta_hp=0
var landing

const FIELD=Rect2i(-1,-1,9,9)
const CLEARING=preload("res://clearing.png")
var settings_path="user://options.cfg"
var sound=preload("res://soundscape.gd").new()
var grid=false
var previous="home"
var diamonds={}
var depth_order=[]

func environment_setup():
	var cfg=ConfigFile.new()
	cfg.load(settings_path)
	grid=cfg.get_value("game","grid",false)
	sound.music=cfg.get_value("game","music",true)
	sound.effects=cfg.get_value("game","effects",true)
	add_child(sound)

func settings_action():
	match choice:
		0:grid=not grid
		1:sound.music=not sound.music
		2:sound.effects=not sound.effects
		3:
			open(previous)
			return
	sound.sync()
	var cfg=ConfigFile.new()
	cfg.set_value("game","grid",grid)
	cfg.set_value("game","effects",sound.effects)
	cfg.set_value("game","music",sound.music)
	if cfg.save(settings_path)!=OK:hint="Falha ao salvar"
	queue_redraw()

func screen(p):
	var x=680.0+(p.x-p.y)*76
	var y=184.0+(p.x+p.y)*33
	# Follow the high ridge and the terrace on the western bank.
	var ridge=(1.0-smoothstep(160,248,y))*(18+9*sin(x/120))
	var bank=16*(1.0-smoothstep(220,510,x))*smoothstep(350,430,y)
	if stage!=0:
		ridge=0
		bank=0
		if stage==1:ridge=22*smoothstep(810,1130,x)
		if stage==2:ridge=23*(1-smoothstep(244,357,y))
		if stage==3:bank=18*(1-smoothstep(300,495,x))
		if stage==4:ridge=24*(1-smoothstep(272,382,y))
	var z=0
	if p is Vector2i and p in high:z=16
	if mode=="deploy":y=115+(y-118)*0.74
	return Vector2(x,y-ridge-bank-z)

func cell_at(p):
	for q in high:
		if screen(q).distance_to(p)<20:return q
	for q in depth_order:
		if Geometry2D.is_point_in_polygon(p,diamonds[q]):return q
	return Vector2i(-5,-5)

func weather():
	# Mist rises from the waterfall, with short ribbons of reflected light.
	for i in (23 if stage==0 else 0):
		var t=fmod(clock*(0.55+i%4*0.06)+i*0.381,1.0)
		var p=Vector2(1323-i%5*5-30*t,25+117*t)
		draw_line(p,p+Vector2(-2,4+i%9),Color(0.86,0.97,1,0.28*sin(t*PI)),1.4,true)
		draw_circle(Vector2(1285+sin(i*37)*28+t*20,162-t*25),7+t*15,Color(0.84,0.93,1,0.04*sin(t*PI)))
	for i in 34:
		var p=Vector2(80+(i*271)%1190,98+(i*73)%520)
		p+=Vector2(sin(clock+i)*16,cos(clock*0.7+i)*12)
		draw_circle(p,1.8,Color(1,0.93,0.56,0.35+0.35*sin(clock*1.7+i)))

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
			if mid in diamonds and distance(mid,dest)==1 and mid not in ROCK and not unit(mid):
				path.push_front(mid)
				break
	for cell in path:
		landing=cell
		sound.play("passo",1.0 if cell.x%2==0 else 0.91)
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
	if art>=4 and not normal and t>=0.32:ultimate_fx(u,a,b,head,travel,hit,c)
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

const TEMPLE=preload("res://temple.png")
const CONFIRM=Rect2(1108,544,196,72)
var armed=false
var marked=Vector2i.ZERO
var hits={}

func reach():
	if mode=="ultimate":return {4:2,5:4,6:3,10:2,11:3,12:4}.get(skill,2)
	return army[turn].reach

func radius():
	return 1 if (mode=="ultimate" and skill in [5,6,11,12]) or (mode=="enemy" and not normal and skill in [13,15]) else 0

func power(u,id):
	var base=[5,3,4,4,8,5,6,6,5,4,10,6,5,5,4,6][id]
	if u.red:return base
	var mastery=career.training[u.kind]
	if (id==Career.BASIC[u.kind] and mastery&1) or (id==Career.SPECIAL[u.kind] and mastery&2):base+=2
	return base

func calculate(v):
	var u=army[turn]
	var amount=u.power-2 if mode=="basic" or (mode=="enemy" and normal) else power(u,skill)
	var values={}
	for id in army.size():
		var w=army[id]
		if w.hp<=0 or w.red!=v.red or distance(w.p,v.p)>radius():continue
		var change=amount if w==v else 3
		if mode!="heal":
			if u.p in high and w.p not in high and distance(u.p,w.p)>1:change+=1
			if distance(u.p,w.p)>1 and near_object(w.p,true):change=maxi(1,change-1)
			change=-change
		values[id]=clampi(w.hp+change,0,w.max)-w.hp
	return values

func terrain(q,p,v,cells):
	var poly=diamonds[q]
	var tint=Color.TRANSPARENT
	var pulse=sin(clock*5)
	if not locked:
		if q in cells:
			tint=Color("087fad98")
			if near_object(q,false):tint=Color("2653c8cf")
			elif near_object(q,true):tint=Color("138671d9")
		if mode in AIM and q not in ROCK:
			var ally=mode=="heal"
			if distance(army[turn].p,q)<=reach() and (ally or q!=army[turn].p):
				tint=Color("177d698a") if ally else Color("be371775")
			if allowed(v):tint=Color("15ae86c8") if ally else Color("d62025cb")
			if allowed(unit(cursor)) and distance(q,cursor)<=radius():
				tint=BLUE if ally else Color("ff6527")
				tint.a=0.61+pulse*0.14
	if mode=="select" and q in threat:tint=Color("e831437a")
	if mode=="deploy":
		if q in threat:tint=Color("e8314395")
		if q in zones:tint=Color("ee8052be") if q in threat else Color(0.04,0.68,0.92,0.54+0.1*pulse)
		if q==cursor and (focus_map or dragging):tint=Color("ffb23cbb")
	if tint.a>0:draw_colored_polygon(poly,tint)
	if grid or tint.a>0:
		for i in 4:
			draw_line(poly[i],poly[(i+1)%4],Color("442d2650") if not tint.a else Color("ffe6a4ce"),1.6,true)
	if not locked and ((q==cursor and (mode!="deploy" or focus_map)) or (q==army[turn].p and mode not in ["select","deploy"])):
		draw_set_transform(p,0,Vector2(1,0.46))
		draw_arc(Vector2.ZERO,46,0,TAU,44,Color("39221dc0"),8,true)
		draw_arc(Vector2.ZERO,46,0,TAU,44,GOLD if q==cursor else Color.WHITE,5+pulse,true)
		draw_set_transform(Vector2.ZERO)
	if mode=="move" and not locked and q in cells and not v:
		if q in high:label(p.x-28,p.y+7,"ATQ +1",17,GOLD)
		elif near_object(q,false):label(p.x-24,p.y+7,"+3 MP",17,Color.WHITE)
		elif near_object(q,true):label(p.x-23,p.y+7,"Def +1",17,Color.WHITE)

func perimeter(anchor):
	var points=PackedVector2Array()
	for i in 4:
		points.append(diamonds[anchor+Fields.BASE[[2,0,1,3][i]]][i])
	return points

func stone_terrace(anchor):
	var points=perimeter(anchor)
	var drop=Vector2(0,17)
	var edge=Color("e6af60") if stage==4 else Color("cec0a0")
	for i in [2,3]:
		var a=points[i]
		var b=points[(i+1)%4]
		draw_colored_polygon([a,b,b+drop,a+drop],Color("342433") if i==2 else Color("57414a"))
		draw_line(a+drop,b+drop,Color("241a26"),3,true)
		for j in 6:
			var joint=a.lerp(b,j/6.0)
			draw_line(joint,joint+drop,Color("221a23"),2,true)
	draw_colored_polygon(points,Color("764451") if stage==4 else Color("817573"))
	var center=(points[0]+points[2])*0.5
	points.append(points[0])
	draw_polyline(points,edge,3,true)
	for i in points.size():points[i]=points[i].lerp(center,0.14)
	draw_polyline(points,edge,1.5,true)

func building(anchor):
	var center=screen(Vector2(anchor)+Vector2.ONE*0.5)
	var tower=props[anchor]==1
	var h=278 if tower else 248
	if mode=="deploy":h*=0.79
	var outline=perimeter(anchor)
	draw_colored_polygon(outline,Color("30171377"))
	var selected=foundations.get(cursor)==anchor
	var pointer=screen(cursor)-center
	var obscured=abs(pointer.x)<136 and pointer.y<0 and pointer.y>-h*0.72
	var alpha=0.32 if selected or obscured or mode in ["move","deploy"] else 1.0
	for v in army:
		var delta=screen(v.p)-center
		if v.hp>0 and abs(delta.x)<128 and delta.y<0 and delta.y>-h*0.68:
			alpha=min(alpha,0.44)
	Fields.prop(self,props[anchor],center+Vector2(0,10),Vector2(340,h),alpha)
	if grid or selected:
		outline.append(outline[0])
		draw_polyline(outline,GOLD if selected else Color("fbd79ca6"),3,true)

func obstacle(q,p):
	var id=props[q]
	var tree=id in [7,5]
	var sway=sin(clock*1.8+q.y)*0.03
	draw_set_transform(p,0,Vector2(1,0.35))
	draw_circle(Vector2.ZERO,47,Color("32172166"))
	var behind=unit(q-Vector2i.ONE)
	var scale_factor=0.86 if mode=="deploy" else 1.0
	draw_set_transform(p,sway if tree else 0,Vector2.ONE*scale_factor)
	if id<6:
		var size=[151,160,105,122,120,134][id]
		var alpha=0.48 if behind or (mode=="deploy" and q-Vector2i.ONE in zones) else 1.0
		Fields.prop(self,id,Vector2.ZERO,Vector2(size,size),alpha)
		if id==4:glow(Vector2(0,-48),4+sin(clock*4),GOLD)
	elif tree:draw_texture_rect_region(TEMPLE,Rect2(-55,-92,120,114),Rect2(626,625,625,610))
	else:
		draw_texture_rect_region(TEMPLE,Rect2(-32,-82,64,102),Rect2(116,630,388,600))
		glow(Vector2(0,-39),5+sin(clock*6+q.x)*1.5,GOLD)
	draw_set_transform(Vector2.ZERO)

func leaves():
	if stage in [1,2,4]:
		for i in 24:
			var pos=Vector2(53+i*227%1250+sin(clock+i)*22,640-fmod(i*53+clock*16,550))
			draw_circle(pos,2.0,Color(BLUE if stage==1 else GOLD,0.44+0.4*sin(i+clock*2)))
		return
	for i in 15:
		var p=Vector2(fmod(i*317+clock*34,1410)-25,fmod(i*109+clock*26,750)-15)
		p.x+=sin(i+clock*2)*15
		draw_set_transform(p,i+clock*2)
		draw_colored_polygon([Vector2(-7,0),Vector2(1,-3),Vector2(6,0),Vector2(-1,3)],Color("d85222aa"))
	draw_set_transform(Vector2.ZERO)

func trajectory():
	var v=unit(cursor)
	if not allowed(v):return
	var a=screen(army[turn].p)-Vector2(0,36)
	var b=screen(cursor)-Vector2(0,36)
	var c=BLUE if mode=="heal" else GOLD
	if a!=b:
		draw_line(a,b,Color("35232baa"),5,true)
		for i in 12:
			var f=fmod(clock*0.85+i/12.0,1.0)
			draw_circle(a.lerp(b,f),3,c)
	var theta=clock*2
	for i in 4:
		var angle=theta+i*PI/2
		draw_arc(b,48,angle,angle+0.81,14,Color("421e26"),7,true)
		draw_arc(b,48,angle,angle+0.81,14,c,4,true)
	for id in calculate(v):
		var w=army[id]
		var p=screen(w.p)
		var after=w.hp+calculate(v)[id]
		box(p.x-28,p.y+13,56.0*maxi(w.hp,after)/w.max,6,Color.WHITE)
		box(p.x-28,p.y+13,56.0*mini(w.hp,after)/w.max,6,RED if w.red else BLUE)

func forecast():
	var u=army[turn]
	var v=unit(cursor)
	var title="Ataque normal" if mode=="basic" else ARTS[skill]
	var x=47 if cursor.x>=cursor.y else 991
	var values=calculate(v) if allowed(v) else {}
	var h=123+maxi(values.size(),1)*37
	box(x,99,321,h,INK)
	box(x,99,321,4,GOLD)
	label(x+15,136,title,23,GOLD)
	label(x+15,166,"Alcance %d   ·   %s"%[reach(),"Cruz de 5 casas" if radius() else "Alvo único"],18)
	var y=201
	if values.is_empty():label(x+15,y,"Nenhum alvo selecionado",20,RED)
	for id in values:
		var w=army[id]
		label(x+15,y,w.title,19)
		label(x+148,y,"%d → %d PV  (%+d)"%[w.hp,w.hp+values[id],values[id]],18,BLUE if mode=="heal" else RED)
		y+=37
	label(x+15,y,"Confirmar com A ou toque" if armed else "Selecione um alvo",17,GOLD)
	button(BACK,"Voltar",false)
	if armed:button(CONFIRM,"Confirmar",true)

func card_header(p,u):
	box(p.x-7,p.y-117,334,122+options().size()*79,Color("22161bda"))
	box(p.x,p.y-110,320,105,INK)
	box(p.x,p.y-110,320,4,GOLD)
	draw_circle(p+Vector2(52,-54),42,Color("963c2c"))
	ninja(u,Rect2(p+Vector2(4,-101),Vector2(94,94)))
	label(p.x+108,p.y-70,u.title,25,GOLD)
	label(p.x+108,p.y-42,"%d/%d PV   %d/%d MP"%[u.hp,u.max,u.mp,u.maxmp],17)
	box(p.x+108,p.y-28,192,5,Color("45465b"))
	box(p.x+108,p.y-28,192.0*u.hp/u.max,5,BLUE)

func action_card(i,u):
	var rect=menu_rect(i)
	var p=rect.position
	var selected=i==choice
	var accent=GOLD if selected else Color("b3ac99")
	var desc=["Até 2 casas" if start==u.p else "Retornar à origem","%d dano   ·   +3 MP"%(u.power-2),"Técnicas elementais","Encerrar turno   ·   +6 MP","Cancelar seleção"][i]
	if mode=="skills":
		if i==options().size()-1:desc="Ações do ninja"
		else:
			var id=skills(u)[i]
			desc="%d %s  ·  %d MP  ·  %s"%[power(u,id),"cura" if id==3 else "dano",cost(id),"área" if id in [5,6,11,12] else "único"]
	draw_rect(rect,Color("892f22") if selected else Color("1d2331"))
	draw_rect(rect,accent,false,2 if selected else 1)
	box(p.x,p.y,4,73,accent)
	draw_set_transform(p+Vector2(35,36),PI/4)
	draw_rect(Rect2(-14,-14,28,28),accent,false,2)
	draw_set_transform(Vector2.ZERO)
	label(p.x+29,p.y+43,str(i+1),18,accent)
	label(p.x+65,p.y+31,options()[i],21,Color.WHITE)
	label(p.x+65,p.y+57,desc,17,accent)

func ultimate_fx(u,a,b,head,travel,hit,c):
	var ink=Color(c,1-hit)
	match art:
		4:
			for side in [-1,1]:
				var p=a.lerp(b,travel*0.78)+Vector2(side*58,-30)*sin(travel*PI*0.75)
				if hit<0.35:
					ninja(u,Rect2(p-Vector2(47,47),Vector2(94,94)))
				draw_line(p,b.lerp(p,1-travel),ink,5,true)
		5:
			for i in 3:
				var points=PackedVector2Array()
				for j in 11:
					var q=b+Vector2(sin(j*23+i*9+phase*90)*(10-j)*3,(j-10)*33)
					points.append(q)
				draw_polyline(points,ink,9,true)
				draw_polyline(points,Color(Color.WHITE,1-hit),3,true)
		6:
			for i in 8:
				var angle=i*TAU/8+phase*26
				draw_arc(head,15+i*3+hit*46,angle,angle+PI,25,ink,4,true)
			glow(head,19*(1-hit),c)
		7,10,13:
			for i in 8:
				var theta=i*TAU/8+phase*5
				var ray=Vector2.from_angle(theta)
				var length=18+32*fmod(travel*2+i*0.32,1.0)+hit*45
				draw_line(head+ray*length,head+ray*12,ink,6,true)
				draw_arc(head,length,theta,theta+0.5,8,ink,3,true)
			glow(head,11*(1-hit),c)
		8,11:
			for i in 45:
				var angle=i*2.4+phase*19
				var grain=head+Vector2(cos(angle)*(21+i%27),sin(angle)*13+27-i*1.3)
				draw_circle(grain,2+i%5,ink)
		9,12,14:
			for i in 9:
				var dir=Vector2.from_angle(i*TAU/9+phase*3)
				var tip=head+dir*(58-32*travel+hit*38)
				draw_colored_polygon([tip-dir*21,tip+dir.orthogonal()*6,tip+dir*19,tip-dir.orthogonal()*5],ink)
				draw_line(tip-dir*14,tip+dir*15,Color(Color.WHITE,1-hit),2,true)
		15:
			for i in 4:
				var angle=phase*12+i*PI/2
				draw_arc(head,45+hit*40,angle,angle+1.3,24,ink,9,true)
			glow(head,20*(1-hit),c)

const Fields=preload("res://fields.gd")
var stage=0
var props={}
var foundations={}
var high=[]
var zones=[]
var lineup={}
var selected=-1
var focus_map=false
var scout=null
var threat=[]
var down=Vector2.ZERO
var dragging=false
var drag_pos=Vector2.ZERO
var held=-1
const DEPLOY_BAR=572
const DEPLOY_BUTTONS=["Auto","Retirar","Iniciar","Voltar"]

func configure_field():
	stage=career.mission
	zones=Fields.ZONES[stage].map(Fields.coords)
	props.clear()
	for code in Fields.PROPS[stage]:props[Fields.coords(code)]=Fields.PROPS[stage][code]
	foundations.clear()
	for code in Fields.BUILDINGS[stage]:
		var anchor=Fields.coords(code)
		for offset in Fields.BASE:
			foundations[anchor+offset]=anchor
			props[anchor+offset]=Fields.BUILDINGS[stage][code]
	ROCK=props.keys()
	high.clear()
	for code in Fields.TERRACES[stage]:
		for offset in Fields.BASE:high.append(Fields.coords(code)+offset)
	depth_order.clear()
	diamonds.clear()
	for y in range(-1,8):
		for x in range(-1,8):
			var q=Vector2i(x,y)
			if not Fields.shape(stage,q):continue
			depth_order.append(q)
			var poly=PackedVector2Array()
			for d in [Vector2(-0.5,0.5),Vector2(-0.5,-0.5),Vector2(0.5,-0.5),Vector2(0.5,0.5)]:
				poly.append(screen(Vector2(q)+d)-Vector2(0,16 if q in high else 0))
			diamonds[q]=poly
	depth_order.sort_custom(func(a,b):return screen(a).y<screen(b).y)

func prepare():
	reset_battle()
	lineup.clear()
	for k in career.formations.get(stage,{}):
		var q=career.formations[stage][k]
		if q in zones and q not in lineup.values() and k in range(6) and lineup.size()<3:lineup[k]=q
	if lineup.is_empty():auto_team()
	refresh_preview()
	open("deploy")
	focus_map=false
	selected=-1
	scout=null
	threat.clear()
	cursor=zones[0]
	held=-1
	dragging=false

func auto_team():
	lineup.clear()
	for k in career.party:lineup[k]=zones[lineup.size()]

func refresh_preview():
	var enemies=army.filter(func(a):return a.red)
	army.clear()
	for k in lineup:
		var ally=career.fighter(k)
		ally.p=lineup[k]
		army.append(ally)
	army.append_array(enemies)
	turn=0

func place(k,q):
	if q not in zones:
		hint="Escolha uma posição azul"
		return
	var other=lineup.find_key(q)
	if other!=null and other!=k:
		if lineup.has(k):lineup[other]=lineup[k]
		else:lineup.erase(other)
	if not lineup.has(k) and lineup.size()==3:
		hint="Escolha um aliado para substituir"
		return
	lineup[k]=q
	refresh_preview()
	selected=-1
	focus_map=false
	choice=k
	scout=null
	threat.clear()
	hint=""
	sound.play("ok")

func deploy_option(i):
	choice=i
	scout=null
	threat.clear()
	hint=""
	if i<6:
		selected=i
		cursor=lineup.get(i,zones[0])
		if i not in lineup:
			for free_cell in zones:
				if free_cell not in lineup.values():
					cursor=free_cell
					break
		focus_map=true
	elif i==6:
		auto_team()
		refresh_preview()
		selected=-1
		focus_map=false
	elif i==7:
		if selected in lineup:
			lineup.erase(selected)
			refresh_preview()
		else:hint="Selecione um aliado em campo"
		selected=-1
		focus_map=false
	elif i==8:
		if lineup.size()!=3:
			hint="Posicione três ninjas"
			return
		career.party=lineup.keys()
		career.formations[stage]=lineup.duplicate()
		saved=career.save()
		open("select")
		begin()
	elif i==9:leave_setup()

func leave_setup():
	reset_battle()
	open("missions")
	choice=stage

func inspect_at(q):
	cursor=q
	scout=unit(q)
	threat.clear()
	hint=""
	if scout and scout.red:
		selected=-1
		show_threat(q,scout)
	elif selected>=0:place(selected,q)
	elif scout:deploy_option(scout.kind)
	elif q in ROCK:hint=prop_hint(q)
	elif q in high:hint="Mirante · +1 dano à distância contra alvos abaixo"
	elif q in zones:
		for k in 6:
			if not lineup.has(k):
				choice=k
				break
		focus_map=false
		hint="Escolha o retrato e depois a posição"

func deploy_rect(i):
	if i<6:return Rect2(30+146*i,585,137,122)
	return Rect2(921+201*((i-6)%2),586+63*int((i-6)/2),192,57)

func deploy_pick(p):
	var q=cell_at(p)
	if q in zones and p.distance_to(screen(q))<22:return q
	var nearest=44.0
	for v in army:
		var gap=p.distance_to(screen(v.p)-Vector2(0,32))
		if gap<nearest:
			nearest=gap
			q=v.p
	return q

func deploy_pointer(e):
	if e is InputEventScreenTouch and e.index!=0:return
	if e is InputEventMouseButton and e.button_index!=1:return
	var p=e.position
	if e is InputEventMouseMotion or e is InputEventScreenDrag:
		if held>=0 and down.distance_to(p)>15:
			dragging=true
			drag_pos=p
			cursor=cell_at(p)
		return
	if e.pressed:
		down=p
		held=-1
		dragging=false
		for i in 10:
			if deploy_rect(i).has_point(p):
				held=i
				return
		var v=unit(deploy_pick(p))
		if v and not v.red:held=v.kind
		return
	var id=held
	held=-1
	if dragging:
		dragging=false
		if id in range(6):
			if p.y>=DEPLOY_BAR and id in lineup:
				selected=id
				deploy_option(7)
			else:place(id,cell_at(p))
		return
	if down.distance_to(p)>24:return
	for i in 10:
		if deploy_rect(i).has_point(p):
			if i==id:deploy_option(i)
			sound.play("ok")
			return
	if p.y<DEPLOY_BAR:inspect_at(deploy_pick(p))

func deploy_command(cmd):
	if cmd==5:
		if focus_map or scout or selected>=0:
			selected=-1
			focus_map=false
			scout=null
			threat.clear()
			hint=""
		else:leave_setup()
	elif cmd==7:deploy_option(8)
	elif cmd==6:
		if selected in lineup:deploy_option(7)
		else:
			focus_map=true
			selected=-1
			inspect_at(army[lineup.size()].p)
	elif cmd==4:
		if focus_map:inspect_at(cursor)
		else:deploy_option(choice)
	elif cmd<4:
		if focus_map:move_cursor(cmd)
		else:choice=posmod(choice+(-1 if cmd in [0,2] else 1),10)

func deploy_hud():
	box(27,17,409,75,INK)
	label(47,48,"FORMAÇÃO    /    %d DE 3"%lineup.size(),19,GOLD)
	label(47,79,Career.MAPS[stage],24)
	if scout and scout.red:
		box(940,17,393,125,INK)
		label(959,48,"%s   ·   %d PV   %d MP"%[scout.title,scout.hp,scout.mp],21,RED)
		label(959,82,ARTS[ENEMY_SKILLS[scout.kind]],21)
		label(959,117,"Movimento 2   ·   Alcance %d"%scout.reach,19,GOLD)
	elif selected>=0:
		var a=career.fighter(selected)
		box(940,17,393,125,INK)
		label(959,47,"%s   ·   %d PV   %d MP"%[a.title,a.hp,a.mp],21,BLUE)
		label(959,81,"%s   ·   Alcance %d"%[Career.ROLES[selected],a.reach],19)
		label(959,115,ARTS[Career.SPECIAL[selected]],20,GOLD)
	var text=hint
	if text=="":
		text="Arraste ou toque no ninja e na posição   ·   X inspeciona   ·   Start inicia"
		if selected>=0:text="Escolha uma casa azul ou troque com um aliado   ·   X retira   ·   B cancela"
		if scout and scout.red:text="Vermelho indica ameaça   ·   Laranja indica posição inicial ameaçada   ·   B cancela"
	box(0,529,1360,191,INK)
	label(38,559,text,20,GOLD)
	for i in 10:
		var r=deploy_rect(i)
		var p=r.position
		var active=(choice==i and not focus_map) or selected==i
		if i<6:
			draw_rect(r,Color("593429") if active else Color("213043"))
			draw_rect(r,GOLD if active else (BLUE if i in lineup else Color("536375")),false,3)
			ninja(career.fighter(i),Rect2(p+Vector2(22,1),Vector2(92,92)))
			if i in lineup:draw_circle(p+Vector2(14,15),6,BLUE)
			draw_string(ThemeDB.fallback_font,p+Vector2(0,112),Career.NAMES[i],HORIZONTAL_ALIGNMENT_CENTER,137,18)
		else:button(r,DEPLOY_BUTTONS[i-6],active or i==8 and not focus_map and choice<6)
	if dragging and held in range(6):
		ninja(career.fighter(held),Rect2(drag_pos-Vector2(52,89),Vector2(104,104)))

func prop_hint(q):
	if q in foundations:return Fields.NAMES[props[q]]+" · 2 × 2 · Cobertura nas laterais"
	return Fields.NAMES[props[q]]+(" · +3 MP ao agir ao lado" if props[q] in [4,6] else " · Proteção contra ataques à distância")

func move_cursor(cmd):
	if mode=="select":threat.clear()
	var dest=cursor+DIR[cmd]
	if dest in diamonds:cursor=dest

func show_threat(q,enemy):
	threat.clear()
	var reachable=[q]
	for step in 2:
		for origin in reachable.duplicate():
			for d in DIR:
				var next=origin+d
				if next in diamonds and next not in ROCK and not unit(next) and next not in reachable:reachable.append(next)
	for cell in depth_order:
		if cell in ROCK:continue
		for origin in reachable:
			if distance(cell,origin)<=enemy.reach:
				threat.append(cell)
				break
