extends Node2D

const GOLD=Color("f5ce88")
const PAPER=Color("ffeed1")
var arenas_data=preload("res://map_arenas_data.gd").new()
var custom=false
var base_levels={}
const BLUE=Color("9fdbb2")
const RED=Color("ff8666")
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

const Hero=preload("res://elemental.gd")
const Career=preload("res://career.gd")
const CLANS=preload("res://clans.png")
const Book=preload("res://techniques.gd")
var front_fx=[]
var front_text=[]
var collect_fx=false
var fell_at=0.0
var draft=[]
var draft_outfit=0
var draft_name=""
var entry:LineEdit
const ACCEPT_NAME=Rect2(895,135,112,73)

func edit_name():
	entry=LineEdit.new()
	entry.position=Vector2(349,135)
	entry.size=Vector2(523,73)
	entry.add_theme_font_size_override("font_size",28)
	entry.max_length=12
	entry.text=draft_name if draft_name!="" else Career.ALIASES[draft[0]]
	entry.text_submitted.connect(func(_text):close_name(true))
	add_child(entry)
	entry.grab_focus()
	entry.edit()
	entry.select_all()

func close_name(accept):
	if accept:
		draft_name=entry.text.strip_edges()
		hint=""
	entry.release_focus()
	entry.queue_free()
	entry=null
	if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):DisplayServer.virtual_keyboard_hide()

func studio_action():
	if choice==0:edit_name()
	elif choice<12:Book.turn_slot(self,choice,1)
	elif choice==15:open("home")
	else:
		var previous=career.style
		var previous_name=career.custom_name
		career.style=draft.duplicate()
		career.custom_name=draft_name
		saved=career.save()
		if not saved:
			career.style=previous
			career.custom_name=previous_name
			hint="Falha ao salvar"
		elif choice==13:
			open("duels")
			choice=6
			choose()
		elif choice==14:
			career.mission=mini(4,career.clears)
			prepare()
			if lineup.size()==3 and not lineup.has(6):place(6,lineup.values().back())
			elif not lineup.has(6):
				for q in zones:
					if q not in lineup.values():
						place(6,q)
						break
			deploy_option(10)
		else:hint="Ninja salvo"


var demo_time=0.0
var demo_pause=false
var demo_slow=false
const PAGES=["studio","book","missions","dojo","train","duels","arenas","classes","history"]
var expedition=preload("res://expedition.gd").new()
var solo=-1
var enemy_level=1
var career=Career.new()
var saved=true

var avatar=preload("res://avatar.gd").new()

func _ready():
	add_child(avatar)
	environment_setup()
	career.load_data()
	career.activate_elemental()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	reset_battle()

func battle_rank(team):
	if expedition.encounter!=null:return expedition.rank(self,expedition.encounter)
	return career.opposition(team)

func mission_wave(m):
	if expedition.encounter!=null:return expedition.groups[expedition.encounter]
	return [[0,1],[4,1,0],[3,2,4],[3,4,0],[5,3,4]][m] if career.elemental else Career.WAVES[m]

func reset_battle():
	world.impact_time=-10.0
	wind_extra=false
	turn_number=1
	announced=0
	banner_start=-10.0
	after_action=false
	for area in [walls,pools,ice,sparks,fallen,rising]:area.clear()
	army.clear()
	turn=0
	round_no=1
	result=""
	spent.clear()
	configure_field()
	setup_rules()
	if custom:arenas_data.terrain(self)
	var team=career.party if solo<0 else [solo]
	enemy_level=battle_rank(team)
	for k in team:
		var ally=career.traveler() if expedition.encounter!=null else career.fighter(k)
		var saved_team=career.formations.get(stage,{})
		ally.p=saved_team[k] if solo<0 and saved_team.keys()==career.party else zones[army.size()]
		if custom:ally.p=arenas_data.data.hero
		army.append(ally)
	var slots=[Vector2i(5,3),Vector2i(5,5),Vector2i(5,1),Vector2i(6,2),Vector2i(6,4)]
	if career.mission>0:
		slots=[Vector2i(5,3),Vector2i(5,6),Vector2i(5,0),Vector2i(7,2),Vector2i(7,4)]
	var wave=mission_wave(stage) if solo<0 else [duel_enemy(solo)]
	if custom:
		slots=arenas_data.data.foes.keys()
		if solo<0:wave=arenas_data.data.foes.values()
	for k in wave:
		var enemy=career.fighter(k,true,enemy_level)
		enemy.p=slots[army.size()-team.size()]
		army.append(enemy)
	begin()

func duel_enemy(k):
	return [0,1,2,4,3,5][career.duels[k]%6]

func duel():
	arenas_data.catalog()
	open("arenas")

func start_duel():
	if choice==8:
		open("home")
		return
	if choice<5 and choice>career.clears:
		hint="Avance na campanha para liberar este campo"
		return
	if choice>=5:
		var selected_map=arenas_data.saved_maps.get(choice-5)
		if not selected_map or selected_map.foes.is_empty():
			hint="Campo antigo indisponível"
			return
		arenas_data.data=selected_map.duplicate(true)
	else:career.mission=choice
	custom=choice>=5
	solo=6
	reset_battle()
	open("select")

func page_options():
	if mode=="history":return ["Mais recentes","Mais antigas","Voltar"]
	if mode=="classes":return Career.CLASSES+["Chidori","Rasengan","Kage Bunshin","Confirmar","Voltar"]+Hero.NAMES
	if mode=="arenas":return Career.MAPS+["Campo 1","Campo 2","Campo 3","Voltar"]
	if career.elemental:
		if mode=="studio":return ["Nome    /    "+(draft_name if draft_name!="" else "Ren"),"Traje    /    "+["Faixa escarlate","Manto de cobre"][draft_outfit],"Salvar","Equipamentos","Voltar"]
		if mode=="book":return Hero.NAMES+["Voltar"]
		if mode=="train":return ["Chidori","Rasengan","Domínio dos elementos","Estilo avançado","Voltar"]
	if mode=="studio":return Book.FIELDS+["Salvar ninja","Duelo","Campanha","Voltar"]
	if mode=="book":return ARTS+["Voltar"]
	match mode:
		"missions":return Career.MAPS+["Voltar"]
		"dojo","duels":return range(7).map(career.title)+["Voltar"]
		"train":return [ARTS[career.basic(career.student)],ARTS[career.special(career.student)],"Arte compartilhada","Estilo avançado","Voltar"]
	return []

func page_rect(i):
	if mode=="history":return Rect2(99+i*404,591,348,65)
	if mode=="classes":return clan_rect(i)
	if mode=="arenas":return arenas_data.arena_rect(i)
	if career.elemental and mode=="studio":return Rect2(630,133+i*96,592,80)
	if mode in ["studio","book"]:return Book.rect(mode,i)
	if mode=="missions":
		if i==5:return Rect2(72,599,245,72)
		return Rect2(72,129+89*i,555,79)
	if mode=="train":return Rect2(625,119+i*108,629,97)
	if i<7:return Rect2(71+(i%3)*411,108+int(i/3)*181,397,172)
	return Rect2(490,555,204,77)

func page_choose():
	if mode=="history":
		if choice==2:back()
		elif history:history_pos=posmod(history_pos+(1 if choice==1 else -1),history.size())
		return
	if mode=="classes":
		if choice>=9:return
		if choice==8:
			open("home")
			return
		if choice<4:
			clan_pick=choice
			return
		if choice<7:
			art_pick=Career.SHARED[choice-4]
			return
		var old=[career.profession,career.starter]
		career.profession=clan_pick
		career.starter=art_pick
		if not career.save():
			career.profession=old[0]
			career.starter=old[1]
			hint="Falha ao salvar clã"
			return
		open("home")
		if class_return>=0:
			choice=class_return
			class_return=-1
			choose()
		return
	if mode=="arenas":
		start_duel()
		return
	if career.elemental and mode=="studio":
		match choice:
			0:edit_name()
			1:draft_outfit=1-draft_outfit
			2:
				career.custom_name=draft_name
				career.outfit=draft_outfit
				saved=career.save()
				hint="Herói salvo" if saved else "Falha ao salvar"
			3:expedition.town.open(self,"bag")
			4:open("home")
		return
	if mode=="book":
		if choice==ARTS.size():open("home")
		else:demo_pause=not demo_pause
		return
	if mode=="studio":
		studio_action()
		return
	match mode:
		"missions":
			if choice==5:open("home")
			elif choice<=career.clears:
				career.mission=choice
				prepare()
			else:hint="Vença a missão anterior"
		"duels":
			if choice==7:open("home")
			else:
				solo=choice
				career.mission=career.duels[solo]%(mini(4,career.clears)+1)
				reset_battle()
				open("select")
		"dojo":
			if choice==7:open("home")
			else:
				career.student=choice
				open("train")
		"train":
			if choice==4:open("home" if career.elemental else "dojo")
			elif choice==3:
				career.focus[career.student]=not career.focus[career.student]
				saved=career.save()
				hint="Estilo alterado" if saved else "Falha ao salvar"
			elif career.training[career.student]&(1<<choice):hint="Técnica já dominada"
			elif career.points(career.student)<=0:hint="Vença uma missão com este ninja"
			else:
				saved=career.learn(choice)
				hint="Domínio adquirido" if saved else "Falha ao salvar"

func page_draw():
	if mode=="history":
		history_panel()
		return
	if mode=="classes":
		classes_panel()
		return
	if mode=="arenas":
		arenas_data.arenas(self)
		return
	if career.elemental and mode=="studio":
		box(58,38,1244,645,INK)
		label(106,111,"Guerreiro elemental",36,GOLD)
		Hero.sprite(self,Vector2(340,530),0,356,false,draft_outfit==1,-1,1.0,clock)
		label(128,604,"Nível %d    ·    %d vitórias"%( [career.level(6),career.wins[6]] ),24,BLUE)
		for i in options().size():button(menu_rect(i),options()[i],choice==i)
		label(633,644,hint if hint!="" else "A para editar   ·   B para sair sem salvar",20,GOLD)
		if entry:
			box(0,0,1360,720,Color("070d1acf"))
			button(ACCEPT_NAME,"OK",true)
		return
	if mode in ["studio","book"]:
		Book.draw(self)
		return
	box(39,25,1282,671,Color("2d1c16ed"))
	box(39,25,1282,4,GOLD)
	var titles=["Missões   /   %d de 5 concluídas"%career.clears,"Dojo   /   Escolha um ninja","Carreira   /   "+career.title(career.student),"Duelo solo   /   Escolha quem treinar"]
	label(72,84,titles[PAGES.find(mode)-2],35,GOLD)
	for i in options().size():
		var r=page_rect(i)
		var p=r.position
		var active=choice==i
		draw_rect(r,Color("773426") if active else Color("222d42"))
		draw_rect(r,GOLD if active else Color("746153"),false,2)
		if mode in ["dojo","duels"] and i<7:
			var w=career.fighter(i)
			ninja(w,Rect2(p+Vector2(8,18),Vector2(154,154)))
			label(p.x+170,p.y+44,w.title,27,GOLD)
			label(p.x+170,p.y+78,"%s  ·  Nv. %d"%[Career.ROLES[i],career.level(i)],19)
			label(p.x+170,p.y+112,"%d PV   %d MP"%[w.hp,w.mp],19)
			var tagline="%s  ·  %d pt"%[career.rank(i),career.points(i)]
			label(p.x+170,p.y+164,tagline,18,BLUE)
			if mode=="duels":
				box(p.x+154,p.y+88,238,81,Color("222d42"))
				label(p.x+164,p.y+118,"vs %s · Nv. %d"%[Career.FOES[duel_enemy(i)],career.level(i)],18,RED)
				label(p.x+164,p.y+153,"%d vitórias solo"%career.duels[i],18,GOLD)
		elif mode=="missions" and i<5:
			label(p.x+20,p.y+48,"%02d    %s"%[i+1,Career.MAPS[i]],24)
			label(p.x+391,p.y+47,"Concluída" if i<career.clears else ("Disponível" if i==career.clears else "Bloqueada"),18,BLUE if i<=career.clears else GOLD)
		elif mode=="train" and i==3:
			var focus=career.focus[career.student]
			label(p.x+19,p.y+37,"Estilo   /   "+("Selos" if focus else "Imediato"),24,GOLD)
			label(p.x+19,p.y+72,"Toque para alternar · Selos dão +3 em área após o turno rival",18)
		elif mode=="train" and i<3:
			var k=career.student
			var shared=ARTS[shared_id(k)]
			var lesson=shared if i==2 and not career.elemental else options()[i]
			label(p.x+19,p.y+37,lesson,25,GOLD)
			label(p.x+19,p.y+72,["+2 de dano no jutsu base","+2 de dano no jutsu avançado","+1 de dano nas outras técnicas" if career.elemental else "Aprender técnica extra  ·  7 MP"][i],19)
			label(p.x+473,p.y+39,"Dominado" if career.training[k]&(1<<i) else "1 ponto",18,BLUE)
		else:label(p.x+23,p.y+r.size.y/2+9,options()[i],24)
	if mode=="missions":
		var m=mini(choice,4)
		label(696,171,"CLÃ RUBRO   /   %d inimigos"%mission_wave(m).size(),23,GOLD)
		for j in mission_wave(m).size():
			ninja(career.fighter(mission_wave(m)[j],true),Rect2(666+j%3*191,196+int(j/3)*170,169,169))
		label(682,585,PURPOSE[m],19,GOLD)
		label(682,624,"Abrigo   −1 dano à distância    ·    Fonte   +3 MP",19,BLUE)
		label(341,646,hint,19,RED)
	elif mode=="train":
		var k=career.student
		ninja(career.fighter(k),Rect2(132,127,345,345))
		label(100,473,["Copia golpes ao sobreviver","Marca e conduz raios na água","Cura e possui · corpo exposto","Drena MP e empurra","Prende por mais tempo junto à cobertura","Cria névoa contra disparos","Guerreiro elemental   ·   6 técnicas"][k],19,BLUE)
		label(100,520,"%s   ·   Nível %d   ·   %d vitórias"%[career.rank(k),career.level(k),career.wins[k]],22)
		label(100,563,"Pontos de domínio   %d"%career.points(k),24,BLUE)
		label(100,614,hint if hint!="" else "Um ponto por vitória, até três.",21,GOLD)
	else:
		label(715,605,"Vitória solo · +1 nível até o nível 10" if mode=="duels" else "Vença missões ou duelos para dominar jutsus.",22,GOLD)

func unit(p):
	for u in army:
		if u.hp>0 and u.p==p:return u
	return null

func distance(a,b):
	var d=(a-b).abs()
	return d.x+d.y

var after_action=false
var rising={}
var walls={}
var pools={}
var ice={}
var sparks={}
var fallen=[]
const LIGHTNING=[1,5,20,29]

func submerged(q):
	return (q in wet or q in pools) and q not in ice

const LAUNCH=[0,1,5,9,14,15,18,22,25,26,29]

func levels(q):
	return base_levels.get(q,0)+walls.get(q,0)

func range_at(q,base,launch=true):
	return maxi(1,base+(levels(q) if launch else 0)-int(submerged(q)))

func throws(u):
	return u.red and u.mp>=4 and enemy_art(u) in LAUNCH

func height_hint(q):
	return "Nível %d · lançamento +%d · subir custa +1 por nível"%[levels(q),levels(q)]

func step_cost(p,q):
	return 1+maxi(0,roundi((elevation(q)-elevation(p))/22.0))

func move_budget(u):
	if u.tired>=round_no:return 1
	if wind_extra and u==army[0]:return 2
	return u.movement

func reachable_from(origin,u,previous_cells={}):
	var costs={origin:0}
	var limit=move_budget(u)
	if u.root>=round_no or origin in ice:return [origin]
	for budget in limit:
		for p in costs.keys():
			if costs[p]!=budget or p in ice or p in sparks and p!=origin:continue
			for d in DIR:
				var q=p+d
				if q not in diamonds or q in ROCK or unit(q):continue
				var price=budget+step_cost(p,q)
				if price<=limit and price<costs.get(q,99):
					costs[q]=price
					previous_cells[q]=p
	return costs.keys()

func move_path(origin,dest,u):
	var parents={}
	reachable_from(origin,u,parents)
	if dest not in parents:return []
	var path=[]
	while dest!=origin:
		path.push_front(dest)
		dest=parents[dest]
	return path

func moves():
	return reachable_from(start,army[turn])

func vulnerable(id,q):
	return submerged(q) and (id in LIGHTNING or id==12)

func affect_ground(id,center,r,red,steps=[]):
	if id in [0,6,11,13,15,18,20,26]:
		world.impact=center
		world.impact_time=clock
	for q in depth_order:
		if not steps.is_empty():
			if q not in steps:continue
		elif distance(q,center)>r:continue
		var w=unit(q)
		var duration=round_no+1
		if id==11:
			var walls_before=walls.get(q,0)
			var target=mini(3,walls.get(q,0)+1) if steps.is_empty() else steps.find(q)+1
			if walls.get(q,0)<target:
				walls[q]=target
				if locked and foe:rising[q]=target-walls_before
				if q not in high:high.append(q)
			wet.erase(q)
			pools.erase(q)
			ice.erase(q)
			sparks.erase(q)
			fire.erase(q)
			mud.erase(q)
		elif id in [0,18,26]:
			if q in ice or submerged(q):
				ice.erase(q)
				pools.erase(q)
				sparks.erase(q)
				mist[q]=round_no
			else:fire[q]=duration
		elif id in [19,25]:
			fire.erase(q)
			if q not in wet:pools[q]=duration
		elif id==12:
			fire.erase(q)
			mist[q]=duration
			if submerged(q) or q in ice:
				sparks.erase(q)
				ice[q]=duration
				if w and w.red!=red:w.root=maxi(w.root,round_no+int(red))
		elif id in LIGHTNING and submerged(q):
			sparks[q]=duration
			if w and w.red!=red:shock(w)
		elif id in [8,22]:
			mist.erase(q)
			fire.erase(q)
		elif id==9:mist[q]=duration
	if id==11:camera_step(world.yaw)

func shock(w):
	w.mark=round_no+1
	w.tired=round_no+1

func health(w,delta):
	var before=w.hp
	w.hp=clampi(w.hp+delta,0,w.max)
	if w.red and w.skin>=Career.BOSS and before*2>w.max and w.hp>0 and w.hp*2<=w.max:
		w.mp=w.maxmp
		w.movement+=1
		notify_event(w.title+" · Fase II · "+ARTS[enemy_art(w)])
	if before>0 and w.hp==0:
		seals.erase(army.find(w))
		if w.red or w.get("clone",false):fallen.append([w,clock])

func defeat(item,p):
	var t=clampf((clock-item[1])/0.8,0,1)
	var fall=smoothstep(0.06,0.62,t)
	var fade=1.0-smoothstep(0.48,0.96,t)
	var sign_x=1 if item[0].look.x<=0 else -1
	var pivot=p+Vector2(sign_x*14*fall,-sin(t*PI)*10)
	if fade>0 and not item[0].get("clone",false):
		var unit_data=item[0]
		Hero.sprite(self,pivot,14 if t<0.32 else 15,Hero.HEIGHT*world.zoom(),sign_x>0,career.outfit==1,unit_data.get("skin",unit_data.kind) if unit_data.red else -1,fade)
	if t>0.31:
		var f=(t-0.31)/0.69
		Hero.fx(self,2,p-Vector2(0,19),f,119*world.zoom())
		for i in 10:
			var pos=p+Vector2(cos(i*4)*52*f,-(25+i*6)*f)
			draw_circle(pos,3*(1-f),Color(GOLD,1-f))

func target(v):
	var u=army[turn]
	return v!=null and distance(u.p,v.p)<=range_at(u.p,u.reach,throws(u)) and (v.red!=u.red or (u.kind==2 and v.hp<v.max))

func pursuit(origin,enemy,reach):
	var queue=[origin]
	var costs={origin:0}
	while not queue.is_empty():
		queue.sort_custom(func(a,b):return costs[a]<costs[b])
		var p=queue.pop_front()
		if distance(p,enemy)<=range_at(p,reach,throws(army[turn])):return costs[p]
		for d in DIR:
			var q=p+d
			if q in diamonds and q not in ROCK and step_cost(p,q)<=2 and costs[p]+step_cost(p,q)<costs.get(q,999) and (q==start or not unit(q)):
				queue.append(q)
				costs[q]=costs[p]+step_cost(p,q)
	return 100

var seals={}
var fire={}
var mist={}
var grass=[]
var springs=[]
var wet=[]
var mud=[]
var bursts=[]
var observed=-1
var practiced=false
var control=0
var fast=false
var notice=""
var until=0.0
const ALTAR=Vector2i(4,3)
const PURPOSE=["Elimine os rubros","Resista 4 rodadas ou elimine os rubros","Elimine os rubros","Ocupe o selo por 2 rodadas ou elimine os rubros","Elimine os rubros"]

func setup_rules():
	seals.clear()
	bursts.clear()
	fire.clear()
	mist.clear()
	control=0
	observed=-1
	practiced=false
	notice=""
	grass=Fields.GRASS[stage].map(Fields.coords)
	springs=Fields.SPRINGS[stage].map(Fields.coords)
	wet=Fields.stream(stage)
	mud=[[34,45],[31,35],[23,36],[22,47],[22,24]][stage].map(Fields.coords)

func notify_event(msg):
	notice=msg
	until=clock+2.3
	sound.play("cursor",1.18)

func heading(d):
	return Vector2i(signi(d.x),0) if abs(d.x)>=abs(d.y) else Vector2i(0,signi(d.y))

func aspect(u,v):
	var offset=u.p-v.p
	if distance(u.p,v.p)>1:
		var rear=-(v.look.x*offset.x+v.look.y*offset.y)
		return 2 if rear>absi(v.look.x*offset.y-v.look.y*offset.x) else 0
	var align=Vector2(v.look).dot(Vector2(u.p-v.p))
	return 2 if align<0 else (1 if align==0 else 0)

func attack_id():
	return -1 if mode=="basic" or (mode=="enemy" and normal) else skill

func delayed():
	if attack_id()<0:return false
	var u=army[turn]
	if u.red:return skill in [13,15]
	if career.elemental:return false
	return mode=="ultimate" and career.focus[u.kind] and skill==career.special(u.kind)

func blink_cell(u,v):
	var dest=v.p+heading(v.p-u.p)
	for q in [dest]+DIR.map(func(d):return v.p+d):
		if q in diamonds and q not in ROCK and not unit(q):return q
	return u.p

func stair_cells(q):
	var u=army[turn]
	var axis=heading(q-u.p) if q!=u.p else u.look
	var cells=[]
	for i in 3:
		var tile=q+axis*i
		if tile not in diamonds or tile in ROCK:break
		cells.append(tile)
	return cells

func affected(center,q):
	if career.elemental and attack_id()==11:return q in stair_cells(center)
	return distance(center,q)<=radius()

func clone_ready():
	return not army[turn].get("clone",false) and not army.any(func(a):return a.get("clone",false) and a.hp>0)

func summon(u,q):
	var twin=u.duplicate(true)
	twin.clone=true
	twin.title="Clone"
	twin.p=q
	twin.hp=1
	twin.max=1
	for i in army.size():
		if army[i].get("clone",false):
			army[i]=twin
			spent.erase(i)
			return
	army.append(twin)

func initiative():
	var ids=[]
	for side in [false,true]:
		for i in army.size():
			if army[i].red==side and army[i].hp>0:ids.append(i)
	return ids

func in_reach(q):
	var p=army[turn].p
	if distance(p,q)>reach():return false
	if straight_strike():
		if p==q or q not in diamonds:return false
		var axis=heading(q-p)
		if axis!=army[turn].look and axis!=-army[turn].look:return false
		if p+axis*distance(p,q)!=q:return false
		for i in range(1,distance(p,q)):
			var mid=p+axis*i
			if mid not in diamonds or mid in ROCK or unit(mid):return false
	return true

func push_target(u,v):
	if career.elemental and attack_id()==6:
		var q=v.p
		var d=heading(q-u.p)
		for i in 3:
			if q+d not in diamonds or q+d in ROCK or unit(q+d):break
			q+=d
		return q
	if career.elemental and attack_id()==8 and not delayed():
		var pull=v.p+heading(u.p-v.p)
		return pull if pull in diamonds and pull not in ROCK and not unit(pull) else v.p
	if attack_id() not in [7,10] or delayed():return v.p
	var dest=v.p+heading(v.p-u.p)
	if dest not in diamonds or dest in ROCK or unit(dest):return v.p
	return dest

func collision(u,v):
	return attack_id() in [7,10] and not delayed() and (push_target(u,v)==v.p or push_target(u,v) in mud)

func counter(u,v,change):
	return v.guard and distance(u.p,v.p)==1 and aspect(u,v)==0 and v.hp+change>0 and not delayed() and u.red!=v.red

func danger(p):
	for cast in seals.values():
		if distance(p,cast.at)<=1:return true
	return false

func interrupt(id):
	if id not in seals:return
	var caster=army[id]
	caster.mp=mini(caster.maxmp,caster.mp+int(seals[id].paid/2))
	seals.erase(id)
	notify_event("Selos quebrados · metade do custo devolvida")

func release_seals(red):
	for id in seals.keys():
		var caster=army[id]
		if caster.red!=red:continue
		var cast=seals[id]
		seals.erase(id)
		if caster.hp<=0:continue
		for w in army:
			if w.hp<=0 or w.red==red or distance(w.p,cast.at)>1:continue
			var amount=cast.damage if w.p==cast.at else 4
			if vulnerable(cast.kind,w.p):amount+=2
			health(w,-defended(w,amount,cast.kind))
		affect_ground(cast.kind,cast.at,1,red)
		sound.play("impacto")
		bursts.append([cast.at,clock,cast.kind,caster])
		notify_event("%s · %s atingiu a área"%[caster.title,art_name(cast.kind)])

func describe_hit(u,v,values):
	var notes=[]
	if delayed():return "Após a fase rival · pode ser interrompido. Dano se o alvo ficar."
	if u.red==v.red:return "Cura"
	var id=attack_id()
	if aspect(u,v)>0:notes.append(["","Flanco +1","Costas +2"][aspect(u,v)])
	if v.mark>=round_no:notes.append("Marca +1")
	if v.exposed>=round_no:notes.append("Exposto +2")
	if vulnerable(id,v.p):notes.append("Gelo +2 · imobiliza" if id==12 else "Raio +2 · choque")
	if id==11:notes.append(ground_note(v.p))
	if id==25:notes.append("Alaga a cruz")
	if collision(u,v):notes.append("Impacto +2 · atordoa")
	elif push_target(u,v)!=v.p and v.hp+values[army.find(v)]>0:notes.append("Puxa" if id==8 else "Empurra")
	if counter(u,v,values[army.find(v)]):notes.append("Revide −%d PV"%defended(u,2,-1))
	if army.find(v) in seals and breaks_cast(u,v):
		notes.append("Guarda protege selos" if protector(v) else "Interrompe")
	if id==0 and not submerged(v.p) and v.p not in ice:notes.append("Fogo −2/rodada")
	if id==2 and not u.red and v.hp+values[army.find(v)]>0:notes.append("Posse · corpo exposto")
	if id in [8,11]:notes.append("Prisão")
	if id in [9,12]:notes.append("Névoa")
	if id in [7,10]:notes.append("Drena MP")
	if id==10:notes.append("Exaustão")
	if id==1 and not u.red:notes.append("Marca")
	if id==4:notes.append("Clone · proteção 3")
	if id==16:notes.append("Salto ao selo")
	if id in [18,26] and not submerged(v.p) and v.p not in ice:notes.append("Chamas")
	if id in [19,21,24]:notes.append("Prisão")
	if id==20 and career.elemental:notes.push_front("Paralisia · perde 1 turno")
	elif id in [20,22]:notes.append("Ignora cobertura")
	if id==23:notes.append("Drena até 4 MP")
	if id==25:notes.append("Apaga chamas")
	if id==27:notes.append("Atordoa")
	if id==28:notes.append("Guarda")
	if id==29:notes.append("Marca")
	if id==17:notes.append("Prende · drena 2 MP")
	if v.decoy>=round_no:notes.append("Clone −3")
	return " · ".join(notes)

func protector(v):
	for ally in army:
		if ally.guard and ally.hp>0 and ally.red==v.red and distance(ally.p,v.p)==1:return ally
	return null

func breaks_cast(u,v):
	return distance(u.p,v.p)==1 or attack_id() in [7,8,9,10,11,12,14,21,27]

func impact(u,v):
	var retaliate=not v.has("ground") and counter(u,v,hits[army.find(v)])
	var dest=push_target(u,v)
	var blink=blink_cell(u,v) if art==16 else u.p
	var slam=collision(u,v)
	var msg=ground_note(v.p) if v.has("ground") else describe_hit(u,v,hits)
	if not normal and career.elemental and art==4:
		summon(u,v.p)
		return
	if not normal:affect_ground(art,v.p,radius(),u.red,stair_cells(v.p) if career.elemental and art==11 else [])
	for id in hits:
		var w=army[id]
		health(w,hits[id])
		if w.red==u.red:continue
		w.decoy=0
		if w.hp<=0:
			seals.erase(id)
			continue
		if id in seals and breaks_cast(u,w):
			var guard=protector(w)
			if guard:
				guard.guard=false
				notify_event(guard.title+" protegeu os selos")
			else:interrupt(id)
		if not w.red and w.kind==0 and not normal and art in [1,2,14]:
			observed=art
			notify_event("Guardião observou "+ARTS[art])
		if normal:continue
		match art:
			20:
				if career.elemental:w.stun=true
			6:
				if career.elemental:w.p=dest
			19,21,24:w.root=round_no
			23:
				var taken=mini(4,w.mp)
				w.mp-=taken
				u.mp=mini(u.maxmp,u.mp+taken)
			27:w.stun=true
			1,29:w.mark=round_no+1
			2:
				if not u.red:
					w.mind=turn
					u.exposed=round_no
			7,10:
				var drain=mini(3,w.mp)
				w.mp-=drain
				u.mp=mini(u.maxmp,u.mp+drain)
				w.p=dest
				w.stun=slam
			17:
				var siphon=mini(2,w.mp)
				w.mp-=siphon
				u.mp=mini(u.maxmp,u.mp+siphon)
				w.root=round_no
			8,11:
				if art==8 and career.elemental:w.p=dest
				w.root=round_no+(1 if near_object(w.p,true) else 0)
	if not normal and art==28:u.guard=true
	if not normal and art==4 and not career.elemental:u.decoy=round_no
	if not normal and art==16:
		u.p=blink
		u.look=heading(v.p-u.p)
	if not normal and art==10:u.tired=round_no+1
	if retaliate:
		health(u,-defended(u,2,-1))
		v.guard=false
	if msg!="" and not (clock<until and ("Selos quebrados" in notice or "protegeu" in notice or "observou" in notice)):notify_event(msg)

func check_result(extra=false):
	var alive=army.any(func(a):return a.hp>0 and not a.red and not a.get("clone",false))
	if alive and not extra and army.any(func(a):return a.hp>0 and a.red):return false
	result="Vitória" if alive else "Derrota"
	if not alive:fell_at=clock-(0.4 if turn>0 else 0.0)
	sound.play("vitoria" if alive else "derrota")
	if expedition.encounter!=null:
		expedition.finish(self,alive)
		if not alive:saved=career.save()
	if alive and not (custom and solo<0):
		if practiced:career.practice=mini(3,career.practice+1)
		if observed>=0 and career.copied!=observed:
			career.copied=observed
			career.practice=0
		saved=career.award(solo)
	open("end")
	return true

var wind_extra=false
var turn_number=1
var announced=0
var banner_start=-10.0
const ROTATE_LEFT=Rect2(48,629,215,68)
const ROTATE_RIGHT=Rect2(277,629,215,68)
const ORIENT=Rect2(1065,629,245,68)

func end_action():
	after_action=false
	var u=army[turn]
	if u.red or u.hp<=0 or not army.any(func(w):return w.red and w.hp>0):
		advance_turn()
		return
	cursor=u.p
	open("orient")

func turn_by(step):
	var u=army[turn]
	u.look=Vector2i(-u.look.y,u.look.x)*step
	sound.play("cursor")
	queue_redraw()

func direction_tip(d):
	var q=army[turn].p
	return screen(q)+(world.project(q+d)-world.project(q))*0.87

func orient_hud():
	var u=army[turn]
	for d in DIR:
		var p=direction_tip(d)
		var axis=(p-screen(u.p)).normalized()
		var side=axis.orthogonal()
		var col=GOLD if d==u.look else Color.WHITE
		draw_circle(p,21,INK)
		draw_arc(p,20,0,TAU,32,col,2,true)
		draw_colored_polygon([p+axis*13,p-axis*8+side*10,p-axis*4,p-axis*8-side*10],col)
	button(ROTATE_LEFT,"↶  90°",false)
	button(ROTATE_RIGHT,"↷  90°",false)
	box(506,629,545,68,INK)
	label(531,670,"Escolha a frente   ·   Direcional para girar",21,GOLD)
	button(ORIENT,"A  ·  Finalizar",true)

func wind_round(number):
	return army[0].clan==3 and number%2==0 and army[0].hp>0

func turn_order(count):
	var order=[turn]
	var alive=initiative()
	if alive.is_empty():return []
	var number=round_no
	while order.size()<count:
		for i in alive:
			if number==round_no and i in spent:continue
			if number!=round_no or i!=turn:order.append(i)
			if i==0 and wind_round(number) and (number!=round_no or not wind_extra):order.append(i)
		number+=1
	return order.slice(0,count)

const BRONZE=Color("b68350")
const CINNABAR=Color("ce5339")
const JADE=Color("80ad8b")
const LACQUER=Color("1d110fee")

func lozenge(p,r,color):
	var dx=Vector2.RIGHT*r
	var dy=Vector2.DOWN*r
	draw_colored_polygon([p-dx,p-dy,p+dx,p+dy],color)

# Broken ink strokes leave the front edge clear for the health gauge.
func seal(p,r,accent,active=false,ratio=0.40):
	var ink=Color("241512dc")
	draw_set_transform(p,0,Vector2(1,ratio))
	draw_circle(Vector2.ZERO,r-1,Color("21130f70"))
	draw_set_transform(Vector2.ZERO)
	for j in 4:
		var arc=PackedVector2Array()
		for k in 13:
			var theta=PI*0.5*(j+0.08+k*0.07)
			arc.append(p+Vector2.from_angle(theta)*Vector2(r,r*ratio))
		draw_polyline(arc,ink,5 if active else 3,true)
		draw_polyline(arc,accent,2.4 if active else 1.35,true)
	if active:
		var shine=Color(GOLD,0.78+0.18*sin(clock*2.5))
		for side in [-1,1]:
			var point=p+Vector2(side*r,0)
			lozenge(point,7,ink)
			lozenge(point,4.5,shine)
			lozenge(point,2,CINNABAR)
			var a=point+Vector2(side*7,0)
			draw_line(a,a+Vector2(side*6,0),shine,1.6,true)

func inlay(path,active=true,accent=GOLD):
	draw_polyline(path,LACQUER,6,true)
	draw_polyline(path,BRONZE if active else Color("6b4934"),3,true)
	if active:draw_polyline(path,accent,1.3,true)

func timeline():
	var order=turn_order(6)
	box(880,25,435,58,INK)
	label(895,49,"Agora",16,GOLD)
	label(895,69,"A seguir",14,PAPER)
	inlay([Vector2(970,54),Vector2(1292,54)])
	for j in order.size():
		var v=army[order[j]]
		var x=984+58*j
		var tint=CINNABAR if v.red else JADE
		var center=Vector2(x,54)
		if j>0:lozenge(center-Vector2(29,0),3,BRONZE)
		var radius=23 if j==0 else 19
		if career.elemental:
			var r=Rect2(center-Vector2.ONE*radius,Vector2.ONE*radius*2)
			draw_rect(r,LACQUER)
			draw_rect(r,Color(tint,0.20))
			Hero.portrait(self,v,center,radius*2-2)
			draw_rect(r,GOLD if j==0 else BRONZE,false,2)
			draw_rect(Rect2(r.position.x+2,r.end.y-6,r.size.x-4,4),LACQUER)
			draw_rect(Rect2(r.position.x+2,r.end.y-6,(r.size.x-4)*v.hp/v.max,4),tint)
			if v.stun:draw_line(r.position,r.end,RED,3)
			continue
		draw_circle(center,radius,LACQUER)
		draw_circle(center,radius-2,Color(tint,0.18))
		draw_arc(center,radius,0,TAU,48,GOLD if j==0 else BRONZE,2 if j==0 else 1,true)
		var side=radius*2
		ninja(v,Rect2(center-Vector2.ONE*radius,Vector2.ONE*side))
		draw_arc(center,radius-2,PI*0.27,PI*0.73,20,tint,3,true)
		if v.stun:draw_line(center-Vector2(11,-11),center+Vector2(11,-11),RED,3)
		if j==0:lozenge(center-Vector2(radius,0),4,GOLD)
	var elapsed=clock-banner_start
	if mode=="select" and elapsed<1.45 and not army[turn].red:
		var fade=1-smoothstep(1.04,1.45,elapsed)
		var y=104-13*(1-smoothstep(0,0.2,elapsed))
		box(470,y,420,57,Color(INK,fade*0.95))
		box(470,y+54,420,3,Color(GOLD,fade))
		draw_string(ThemeDB.fallback_font,Vector2(470,y+38),"TURNO EXTRA · VENTO" if wind_extra else "SEU TURNO",HORIZONTAL_ALIGNMENT_CENTER,420,26,Color(GOLD,fade))

func advance_turn():
	after_action=false
	if check_result():return
	turn_number+=1
	if turn==0 and wind_round(round_no) and not wind_extra:
		wind_extra=true
		open("select")
		begin()
		return
	wind_extra=false
	spent.append(turn)
	var u=army[turn]
	if not u.red and not army.any(func(a):return not a.red and a.hp>0 and army.find(a) not in spent):
		release_seals(true)
		if check_result():return
	for i in initiative():
		if i not in spent:
			turn=i
			open("select")
			begin()
			return
	release_seals(false)
	for w in army:
		if w.hp>0 and w.p in fire:
			health(w,-2)
	if expedition.encounter==null and not custom and solo<0 and stage==3:
		var holder=unit(ALTAR)
		control=control+1 if holder and not holder.red else 0
	if check_result(expedition.encounter==null and not custom and solo<0 and ((stage==1 and round_no>=4) or control>=2)):return
	spent.clear()
	round_no+=1
	if career.elemental:
		for ally in army:
			if not ally.red:ally.mp=mini(ally.maxmp,ally.mp+3)
	for area in [fire,mist,pools,ice,sparks]:
		for q in area.keys():
			if area[q]<round_no:area.erase(q)
	for i in army.size():
		if not army[i].red and army[i].hp>0:
			turn=i
			break
	open("select")
	begin()

# Evaluate the same hit calculation as combat at each legal destination.
func enemy_plan(u):
	var origin=u.p
	var old_skill=skill
	var old_normal=normal
	skill=enemy_art(u)
	normal=u.mp<cost(skill)
	var ranged=u.reach>=3
	var plan={"dest":origin,"victim":null,"score":-INF}
	for p in moves():
		var risk=0
		if p in fire:risk+=150 if u.hp<=2 else 24
		if p in sparks:risk+=32
		if p in ice:risk+=14
		if submerged(p):risk+=9
		for caster in seals:
			if army[caster].red!=u.red and distance(seals[caster].at,p)<=1:risk+=65
		var support=0
		for ally in army:
			if ally!=u and ally.red and ally.hp>0 and distance(p,ally.p)==1:
				if army.find(ally) in seals:support+=18
				elif ranged:support-=4
		for v in army:
			if v.red or v.hp<=0:continue
			var gap=distance(p,v.p)
			var score=support-risk-distance(p,origin)
			var hidden=v.p in mist and gap>1 and u.kind!=4
			if not hidden and gap<=range_at(p,u.reach,throws(u)):
				u.p=p
				var predicted=calculate(v)
				var damage=-predicted.get(army.find(v),0)
				score+=85+damage*5
				if damage>=v.hp and not delayed():score+=35 if v.get("clone",false) else 450
				if counter(u,v,-damage):score-=55 if u.hp<=2 else 23
				if army.find(v) in seals and breaks_cast(u,v):score+=36
				if delayed():
					for idx in predicted:
						if army[idx]!=v:score+=17
					if v.root>=round_no or v.stun:score+=16
				if ranged:score+=mini(gap,4)*5+levels(p)*3
				if v.get("clone",false):score-=12
				u.p=origin
			else:
				var steps=pursuit(p,v.p,1 if hidden else u.reach)
				score-=steps*16+gap*2
				if hidden:score-=gap*4
				if v.get("clone",false):score-=9
			if score>plan.score:plan={"dest":p,"victim":v,"score":score}
	skill=old_skill
	normal=old_normal
	return plan

func begin():
	after_action=false
	var u=army[turn]
	if u.p in sparks:shock(u)
	start=u.p
	cursor=start
	queue_redraw()
	if u.red:
		open("enemy")
		await get_tree().create_timer(0.22 if fast else 0.55).timeout
		if u.stun:
			u.stun=false
			notify_event(u.title+" · Atordoado")
			advance_turn()
			return
		if u.mind>=0:
			var owner=army[u.mind]
			u.mind=-1
			if owner.hp>0:
				for ally in army:
					if ally.red and ally!=u and ally.hp>0 and distance(ally.p,u.p)<=range_at(u.p,u.reach,throws(u)):
						health(ally,-u.power)
						interrupt(army.find(ally))
						notify_event(u.title+" atacou "+ally.title+" sob posse")
						break
				advance_turn()
				return
		var plan=enemy_plan(u)
		var victim=plan.victim
		var dest=plan.dest
		if not victim:
			finish()
			return
		threat=[dest,victim.p]
		queue_redraw()
		await get_tree().create_timer(0.16 if fast else 0.35).timeout
		await jump(dest)
		cursor=dest
		queue_redraw()
		await get_tree().create_timer(0.5).timeout
		finish(victim if target(victim) and (victim.p not in mist or distance(u.p,victim.p)==1 or u.kind==4) else null)

func finish(v=null):
	if mode=="orient":return
	if v and straight_strike() and not in_reach(v.p):return
	var u=army[turn]
	if after_action:
		if not v:end_action()
		return
	if u.p in sparks:shock(u)
	var can_move=v!=null and not u.red and u.p==start
	normal=mode=="basic" or (u.red and u.mp<4)
	if u.red:skill=enemy_art(u)
	if v and not normal and u.mp<cost(skill):return
	if v and career.elemental and not normal and skill==4 and (not clone_ready() or unit(v.p)):return
	u.guard=not v
	if v and u.p!=v.p:u.look=heading(v.p-u.p)
	if not v:
		var closest=999
		for w in army:
			if w.red!=u.red and w.hp>0 and distance(w.p,u.p)<closest:
				closest=distance(w.p,u.p)
				u.look=heading(w.p-u.p)
	hits.clear()
	var gain=6 if not v else (3 if normal else -cost(skill))
	if not v and army.any(func(w):return w.red!=u.red and w.hp>0 and distance(w.p,u.p)==1):gain=3
	if near_object(u.p,false):gain+=3
	u.mp=clampi(u.mp+gain,0,u.maxmp)
	logline=u.title+" aguardou"
	if v and not u.red and u.kind==0 and not normal and skill==career.copied:practiced=true
	if v and delayed():
		seals[turn]={"at":v.p,"kind":skill,"paid":cost(skill),"damage":power(u,skill)+3}
		sound.play(sound.CAST[skill])
		notify_event(u.title+" · Selos · interrompa em corpo a corpo")
	elif v:
		locked=true
		foe=v
		cast_origin=u.p
		hit_origin=v.p
		art=0 if normal else skill
		logline="Ataque normal" if normal else art_name(art)
		sound.play("corte" if normal else sound.CAST[art])
		hits=calculate(v)
		intercepted.clear()
		for idx in hits:
			if army[idx].red!=u.red and army[idx].decoy>=round_no:intercepted.append(idx)
		delta_hp=hits.get(army.find(v),0)
		await animate(0.0,0.6,0.37 if normal else (1.08 if art==4 else 0.83))
		sound.play("cura" if art==3 else "impacto",1.22 if art==3 else (0.84 if mode=="ultimate" else 1.0))
		var amount=delta_hp
		impact(u,v)
		await animate(0.6,1.0,0.68 if art==4 else 0.46)
		intercepted.clear()
		locked=false
		foe=null
		logline="%s  →  %s  %+d" % [u.title,v.title,amount]
	if can_move and u.hp>0 and army.any(func(w):return w.red and w.hp>0):
		start=u.p
		cursor=start
		if moves().size()>1:
			after_action=true
			open("move")
			return
	end_action()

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
var axis_latch=[false,false]
const MENUS=["history","classes","arenas","studio","book","duels","settings","missions","dojo","train","home","actions","skills","pause","end"]
const AIM=["basic","spell","heal","ultimate"]
const INK=Color("271a17f5")
const BACK=Rect2(1110,628,194,71)

func _process(dt):
	clock+=dt
	if mode=="explore":
		expedition.tick(self,dt)
		if not expedition.chart and expedition.town.page=="":queue_redraw()
		return
	while fallen and clock-fallen[0][1]>=0.8:fallen.pop_front()
	if mode=="book" and not demo_pause:
		var before=demo_time
		demo_time=fmod(demo_time+dt*(0.5 if demo_slow else 1.0),Book.LOOP)
		if before<0.32*Book.LENGTH and demo_time>=0.32*Book.LENGTH:sound.play(sound.CAST[Hero.IDS[choice] if career.elemental else choice])
		if before<0.6*Book.LENGTH and demo_time>=0.6*Book.LENGTH:sound.play("cura" if (Hero.IDS[choice] if career.elemental else choice)==3 else "impacto")
	if not career.elemental:avatar.configure(self,draft if mode=="studio" else career.style)
	if mode=="end" or (career.elemental and mode=="home") or (not locked and mode not in ["home","pause","end"]):queue_redraw()

func open(page):
	if page=="history":read_history()
	if page=="classes":
		clan_pick=maxi(0,career.profession)
		art_pick=career.starter
	if page=="home":
		custom=false
		expedition.encounter=null
	if page=="select" and not army[turn].red and announced!=turn_number:
		announced=turn_number
		banner_start=clock
	if page=="book":
		demo_time=0.0
		demo_pause=false
	if page=="studio":
		draft_outfit=career.outfit
		draft=career.style.duplicate()
		draft_name=career.custom_name
	var resize=(mode=="deploy")!=(page=="deploy")
	armed=false
	mode=page
	sound.set_battle(page in AIM or page in ["select","move","actions","skills","enemy","pause","orient"] or (page in ["settings","history"] and previous=="pause"))
	threat.clear()
	if resize:configure_field()
	choice=0
	hint=""
	queue_redraw()

func options():
	if mode in PAGES:return page_options()
	if expedition.encounter!=null:
		if mode=="end":return ["Continuar explorando" if result=="Vitória" else "Voltar à cidade","Menu inicial"]
		if mode=="pause":return ["Continuar","Opções","Recuar à cidade"]
	var u=army[turn]
	match mode:
		"home":return ["Campanha","Clãs e técnicas","Opções","Duelo solo","Meu herói" if career.elemental else "Criar ninja","Compêndio"]
		"settings":return ["Grade   ·   "+("Visível" if grid else "Oculta"),"Música   ·   "+("Ligada" if sound.music else "Desligada"),"Efeitos   ·   "+("Ligados" if sound.effects else "Desligados"),"Ritmo · "+("Rápido" if fast else "Normal"),update,"Histórico de versões","Gráficos   ·   "+atmosphere.MODES[atmosphere.quality],"Voltar"]
		"pause":return ["Continuar","Opções","Menu inicial"]
		"end":return [(("Próximo duelo" if career.elemental else "Escolher ninja") if solo>=0 else "Missões") if result=="Vitória" else "Tentar novamente","Menu inicial"]
		"actions":return ["Mover" if u.p==start else "Desfazer movimento","Ataque normal","Jutsus  ·  %d MP"%u.mp,"Respirar e guardar","Voltar"]
		"skills":
			var names=[]
			for id in skills(u):names.append(art_name(id))
			return names+["Voltar"]
	return []

func art_name(id):
	if career.elemental and id in Hero.IDS:return Hero.NAMES[Hero.IDS.find(id)]
	return ARTS[id]

func menu_rect(i):
	if career.elemental and mode=="skills":
		if i==skills(army[turn]).size():return Rect2(993,539,205,65)
		return skill_rect(i)
	if mode in PAGES:return page_rect(i)
	if mode=="home":return Rect2(66,213+i*68,450,63)
	if mode=="settings":return Rect2(434,121+i*68,492,60)
	if mode in ["pause","settings"]:return Rect2(480,207+i*79,400,70)
	if mode=="end":return Rect2(500,327+i*88,360,74)
	return Rect2(58 if screen(army[turn].p).x>=680 else 982,211+i*79,320,73)

const FIELD_ARTS={
	0:"Incendiar",1:"Eletrificar água",5:"Eletrificar água",8:"Dispersar fogo e névoa",
	9:"Criar névoa",11:"Elevar terreno",12:"Congelar água e criar névoa",
	18:"Incendiar",19:"Alagar",20:"Eletrificar água",22:"Dispersar fogo e névoa",
	25:"Alagar",26:"Incendiar",29:"Eletrificar água"}

func field_cast():
	if career.elemental and mode=="ultimate" and skill==4:return true
	return mode in ["spell","ultimate"] and skill in FIELD_ARTS and not delayed()

func ground_note(q):
	if skill in LIGHTNING:
		for cell in diamonds:
			if distance(q,cell)<=radius() and submerged(cell):return "Eletrificar água"
		return "Área seca · sem eletrificação"
	if skill in [0,18,26] and (submerged(q) or q in ice):return "Criar vapor"
	if skill==4:return "Clone controlável · 1 PV"
	if skill==11:return "Escada · %d degraus"%stair_cells(q).size()
	return FIELD_ARTS[skill]

func aim_target(q):
	var v=unit(q)
	if career.elemental and mode=="ultimate" and skill==4:
		if v or not clone_ready():return null
	if allowed(v):return v
	if career.elemental and attack_id()==20 and not submerged(q):return null
	if field_cast() and q in diamonds and q not in ROCK and in_reach(q):
		if v and v.red:return null
		return {"p":q,"ground":true,"title":"Terreno","red":true}
	return null

func allowed(v):
	if not v or v.hp<=0:return false
	var u=army[turn]
	if career.elemental and mode=="ultimate" and skill==4:return false
	if not in_reach(v.p):return false
	if v.p in mist and distance(u.p,v.p)>1 and u.kind not in [2,3] and v.red:return false
	if mode=="ultimate" and skill==16 and not delayed() and blink_cell(u,v)==u.p:return false
	if mode=="heal":return not v.red and v.hp<v.max
	return v.red

func back():
	if mode=="studio" and expedition.town.page=="bag":return expedition.town.back(self)
	if mode=="explore":
		expedition.command(self,5)
		return
	if mode=="end" and fallen:return
	if after_action and mode=="move":
		end_action()
		return
	if mode=="deploy":
		deploy_command(5)
		return
	sound.play("voltar")
	if mode=="history":
		open("settings")
		choice=5
		return
	if mode=="settings":
		open(previous)
		return
	match mode:
		"studio","book","missions","dojo","duels","arenas","classes":open("home")
		"train":open("home" if career.elemental else "dojo")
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
	if mode=="home" and career.elemental and (choice==1 or (choice in [0,3] and career.profession<0)):
		class_return=-1 if choice==1 else choice
		open("classes")
		choice=maxi(0,career.profession)
		return
	if mode=="settings":
		settings_action()
		return
	if (mode=="home" and choice==2) or (mode=="pause" and choice==1):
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
				expedition.enter(self)
			elif choice==1:open("dojo")
			elif choice==3 and career.elemental:duel()
			elif choice==3:open("duels")
			elif choice==4:open("studio")
			elif choice==5:open("book")
		"pause","end":
			if expedition.encounter!=null and ((mode=="end" and choice==0) or (mode=="pause" and choice==2)):
				expedition.leave_battle(self)
			elif choice==options().size()-1:get_tree().reload_current_scene()
			elif mode=="pause":open("select")
			elif solo>=0 and result=="Vitória" and career.elemental:duel()
			elif solo>=0 and result=="Vitória":
				open("duels")
				choice=solo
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
				if career.elemental and id==4 and not clone_ready():hint="Já existe um clone em campo"
				elif u.mp<cost(id):hint="MP insuficiente · Ataque ou aguarde"
				else:
					skill=id
					aim("heal" if id==3 else ("spell" if (id==20 if career.elemental else choice==0) else "ultimate"))

const ENEMY_SKILLS=[0,1,2,13,14,15]
func enemy_art(u):
	if u.skin>=Career.BOSS:
		var pair=Career.PHASES[u.skin-Career.BOSS]
		return pair[int(u.hp*2<=u.max)]
	return [14,1,13][u.skin-11] if u.skin>=11 else ENEMY_SKILLS[u.kind]
var skill=0

func shared_id(k):
	return 6 if k in [0,1,3] or (k==6 and career.special(k)==4) else 4

func skills(u):
	if career.elemental and not u.red:
		var ids=career.unlocked()
		if u.get("clone",false):ids.erase(4)
		return ids
	var k=u.kind
	var ids=[career.basic(k)]
	if k==2:ids.append(3)
	ids.append(career.special(k))
	if career.training[k]&4 and shared_id(k) not in ids:ids.append(shared_id(k))
	if career.scrolls[k]:
		var extra=12 if 5 in ids else 5
		if extra not in ids:ids.append(extra)
	if k==0 and career.copied>=0 and career.copied not in ids:ids.append(career.copied)
	return ids

const PRICE=[4,4,4,5,7,7,7,4,5,4,8,7,7,4,4,4,6,5,4,5,5,4,4,5,7,7,8,8,6,8]
const STRENGTH=[5,3,4,4,8,5,6,6,5,4,10,6,5,5,4,6,7,4,5,4,6,3,5,3,5,6,5,4,5,7]

func cost(id):
	if career.elemental and id in Hero.IDS:return PRICE[id]
	if career.elemental and not army[turn].red and career.scrolls[6] and id==5:return PRICE[id]-2
	if id>=0 and id==career.copied and not army[turn].red and army[turn].kind==0:return 7-career.practice
	return PRICE[id]

func near_object(p,tree):
	for q in (grass if tree else springs):
		if distance(q,p)<=1:return true
	return false

func aim(page):
	if page=="heal":skill=3
	open(page)
	if career.elemental and page=="ultimate" and skill==4:
		for d in DIR:
			var candidate=army[turn].p+d
			if aim_target(candidate):
				cursor=candidate
				return
	for v in army:
		if allowed(v):
			cursor=v.p
			return
	if field_cast() and aim_target(army[turn].p):cursor=army[turn].p
	else:hint="Sem alvo ao alcance · Volte para escolher outra ação"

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
			var detail=ARTS[enemy_art(v)] if v.red else "Já agiu"
			hint="%s   %d PV   %d MP   ·   %s"%[v.title,v.hp,v.mp,detail]
		elif cursor in fire:hint="Chamas · −2 PV no fim da rodada"
		elif cursor in mist:hint="Névoa · bloqueia disparos sem sensor"
		elif cursor in springs:hint="Fonte · +3 MP ao agir aqui ou ao lado"
		elif cursor in grass:hint="Capim · cobertura aqui ou ao lado"
		elif cursor in ice:hint="Gelo · impede movimento"
		elif submerged(cursor):hint="Água · alcance −1 · gelo e raio +2"
		elif cursor in mud:hint="Lama · empurrão causa impacto e atordoa"
		elif cursor in high:hint=height_hint(cursor)
		else:hint=""
	elif mode=="move":
		if cursor in moves():
			await jump(cursor)
			if after_action:end_action()
			else:open("actions")
	elif mode in AIM and aim_target(cursor):
		v=aim_target(cursor)
		if armed and marked==cursor:finish(v)
		else:
			armed=true
			marked=cursor

func tap(p):
	if mode=="studio" and expedition.town.page=="bag":return expedition.town.tap(self,p)
	if mode=="explore":
		expedition.tap(self,p)
		return
	if mode=="select" and Rect2(956,25,358,58).has_point(p):
		var slot=clampi(int((p.x-955)/58),0,5)
		var v=army[turn_order(6)[slot]]
		cursor=v.p
		threat.clear()
		if v.red:show_threat(cursor,v)
		hint="Turno %02d   ·   %s   ·   %d PV   ·   %d MP"%[turn_number+slot,v.title,v.hp,v.mp]
		return
	if mode=="orient":
		if ORIENT.has_point(p):advance_turn()
		elif ROTATE_LEFT.has_point(p):turn_by(-1)
		elif ROTATE_RIGHT.has_point(p):turn_by(1)
		else:
			for d in DIR:
				if direction_tip(d).distance_to(p)<28:
					army[turn].look=d
					sound.play("cursor")
					break
		return
	if mode=="book":
		Book.tap(self,p)
		return
	if mode in MENUS:
		if mode=="skills" and career.elemental and Rect2(163,180,1056,232).has_point(p):
			for i in range(skills(army[turn]).size(),6):
				if skill_rect(i).has_point(p):return
		for i in options().size():
			if menu_rect(i).has_point(p):
				choice=i
				if mode=="studio" and not career.elemental and i<12:
					var dx=p.x-menu_rect(i).position.x
					if i==0 and dx>43 and dx<357:edit_name()
					else:Book.turn_slot(self,i,-1 if dx<100 else 1)
					return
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
	if mode!="move" and not (field_cast() and q in diamonds):
		var nearest=50.0
		for v in army:
			if v.hp<1 or (mode in AIM and not allowed(v)):continue
			var gap=p.distance_to(screen(v.p)-Vector2(0,32))
			if gap<nearest:
				nearest=gap
				q=v.p
	if q in diamonds:
		if mode=="move" and q in moves() and q!=start and (not armed or marked!=q):
			cursor=q
			marked=q
			armed=true
			queue_redraw()
			return
		if cursor!=q:armed=false
		cursor=q
		confirm()

func _input(e):
	if mode=="explore":
		expedition.release(e)
		if e is InputEventMouseMotion:expedition.pointer(e.position)
		if (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_Y) or (e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_I):
			expedition.command(self,8)
			return
	if mode=="end" and fallen:return
	if entry:
		if (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed:
			if not entry.get_rect().has_point(e.position):close_name(ACCEPT_NAME.has_point(e.position))
		elif e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_A,JOY_BUTTON_B]:close_name(e.button_index==JOY_BUTTON_A)
		elif e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:close_name(false)
		return
	if camera_input(e):return
	if mode=="end" and result=="Derrota" and career.elemental and clock-fell_at<0.8:return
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
	if e is InputEventJoypadMotion and e.axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:
		if abs(e.axis_value)<0.35:axis_latch[e.axis]=false
		elif abs(e.axis_value)>0.65 and not axis_latch[e.axis]:
			axis_latch[e.axis]=true
			cmd=int(e.axis)*2+int(e.axis_value>0)
	elif e is InputEventJoypadButton and e.pressed:
		cmd=[JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_X,JOY_BUTTON_START].find(e.button_index)
	elif e is InputEventKey and e.pressed and not e.echo:
		cmd=[KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_ENTER,KEY_ESCAPE,KEY_SPACE,KEY_P].find(e.keycode)
	if cmd<0:return
	if mode=="studio" and expedition.town.page=="bag":return expedition.town.command(self,cmd)
	if mode=="explore":
		expedition.command(self,cmd)
		return
	if mode=="orient":
		if cmd<4:turn_by(-1 if cmd in [0,2] else 1)
		elif cmd==4:advance_turn()
		return
	if mode=="book":
		Book.input_command(self,cmd)
		return
	if cmd<4:sound.play("cursor")
	if mode=="deploy":
		deploy_command(cmd)
		return
	if cmd==5 or (cmd==7 and mode=="select"):back()
	elif cmd==6 and (mode=="actions" or after_action):finish()
	elif mode in MENUS:
		if mode=="classes" and cmd<4:tree_move(cmd)
		elif career.elemental and mode=="studio" and cmd in [0,1]:
			if choice==1:choose()
		elif career.elemental and mode=="skills" and cmd<4:
			var n=options().size()-1
			if cmd<2:choice=posmod(choice+(-1 if cmd==0 else 1),n+1)
			elif choice==n:choice=0 if cmd==3 else n-1
			else:
				choice+=3 if cmd==3 else -3
				if choice<0 or choice>=n:choice=n
			hint=""
		elif mode=="studio" and not career.elemental and choice<12 and cmd==6:choice=(choice+6)%12
		elif mode=="studio" and not career.elemental and choice<12 and cmd in [0,1]:
			Book.turn_slot(self,choice,cmd*2-1)
		elif cmd<4:
			var step=3 if mode in ["dojo","duels"] and cmd>=2 and choice<7 else 1
			if mode=="arenas" and cmd>=2:step=4
			choice=posmod(choice+(-step if cmd in [0,2] else step),options().size())
			queue_redraw()
		elif cmd==4:choose()
	elif cmd<4:
		hint=""
		armed=false
		move_cursor(cmd)
	elif cmd==4:confirm()

func plate(r,active=false):
	atmosphere.shield(r)
	var p=r.position
	var e=r.end
	var shape=PackedVector2Array([p+Vector2(8,0),Vector2(e.x,p.y),e-Vector2(0,8),e-Vector2(8,0),Vector2(p.x,e.y),p+Vector2(0,8)])
	draw_colored_polygon(shape,Color("883624") if active else INK)
	draw_polyline(shape+PackedVector2Array([shape[0]]),GOLD if active else Color("ad8049"),2,true)
	draw_line(p+Vector2(10,5),Vector2(e.x-7,p.y+5),Color("e4af6455"),1)
	draw_line(Vector2(p.x+7,e.y-5),e-Vector2(10,5),Color("e4af6455"),1)

func button(rect,title,focus):
	var p=rect.position
	plate(rect,focus)
	if focus:box(p.x+4,p.y+5,5,rect.size.y-10,GOLD)
	label(p.x+21,p.y+rect.size.y/2+8,title,23,GOLD if focus else Color.WHITE)

const PORTRAIT=preload("res://portrait.png")
var title_font=FontVariation.new()

func draw_home():
	if not title_font.base_font:
		title_font.base_font=ThemeDB.fallback_font
		title_font.variation_embolden=1.3
		title_font.variation_transform=Transform2D(Vector2(1,0.16),Vector2(0,1),Vector2.ZERO)
	var crimson=Color("ed1937")
	var paper=Color("ffefdc")
	draw_string(title_font,Vector2(102,85),"T A T I C A L",HORIZONTAL_ALIGNMENT_LEFT,-1,42,paper)
	draw_string(title_font,Vector2(89,177),"NINJAS",HORIZONTAL_ALIGNMENT_LEFT,-1,103,crimson)
	draw_colored_polygon([Vector2(73,192),Vector2(464,181),Vector2(397,190)],crimson)
	var items=options()
	for i in items.size():
		var r=menu_rect(i)
		var y=r.get_center().y
		var active=choice==i
		if active:
			var pulse=sin(clock*3.4)
			draw_colored_polygon([Vector2(85,y-21),Vector2(462,y-27),Vector2(422,y-17),Vector2(496,y-19),Vector2(438,y-4),Vector2(474,y+1),Vector2(395,y+18),Vector2(434,y+20),Vector2(70,y+24)],Color("a60924").lightened(0.035+0.034*pulse))
			for j in 19:
				var start=Vector2(68+j%6*4,y-20+j*2.4)
				draw_line(start,start+Vector2(336+sin(j*73)*74,-6),Color("ee153659"),1+j%3,true)
			var tip=Vector2(113+pulse*3,y)
			draw_colored_polygon([tip,tip+Vector2(-23,-8),tip+Vector2(-17,0),tip+Vector2(-23,8)],paper)
		else:
			draw_set_transform(Vector2(99,y),PI/4)
			draw_rect(Rect2(-3,-3,6,6),Color("a3152c"))
			draw_set_transform(Vector2.ZERO)
		draw_string(title_font,Vector2(132 if active else 121,y+9),items[i].to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,26 if active else 24,paper if active else Color("ff4c57"))
	for j in 24:
		var f=fmod(clock*0.085+j*0.317,1.0)
		var p=Vector2(480+fmod(j*137,867)+sin(f*5+j)*27,720-f*720)
		draw_line(p,p+Vector2(2+j%3,-3-j%6),Color(crimson,0.62*sin(f*PI)),1+j%2,true)

var class_return=-1
var clan_pick=0
var art_pick=20
var history=[]
var history_pos=0
const CLAN_COLORS=[Color("ff8354"),Color("87d5f0"),Color("e9b55c"),Color("a6d99c")]

func clan_rect(i):
	if i<4:return Rect2(61,103+i*116,318,105)
	if i<7:return Rect2(430+(i-4)*293,90,280,58)
	if i==7:return Rect2(1000,606,294,64)
	if i==8:return Rect2(61,606,238,64)
	var node=i-9
	return Rect2(430+(node%3)*293,268+int(node/3)*151,280,112)

func tree_move(cmd):
	if choice<4:
		if cmd==1:choice=4+Career.SHARED.find(art_pick)
		elif cmd==2:choice=8 if choice==0 else choice-1
		elif cmd==3:choice=8 if choice==3 else choice+1
		else:choice=7
	elif choice in [7,8]:
		if cmd<2:choice=15-choice
		elif cmd==2:choice=13 if choice==7 else 3
		else:choice=5 if choice==7 else 0
	else:
		var row=4 if choice<7 else (9 if choice<12 else 12)
		var col=choice-row
		if cmd==0:choice=clan_pick if col==0 else choice-1
		elif cmd==1:choice=row if col==2 else choice+1
		elif cmd==2:choice=7 if row==4 else ((4 if row==9 else 9)+col)
		else:choice=7 if row==12 else ((9 if row==4 else 12)+col)
	hint=""

func tree_link(path,active):
	inlay(path,active)
	var midpoint=path[0].lerp(path[1],0.5)
	if path.size()>2:midpoint=path[1].lerp(path[2],0.5)
	lozenge(midpoint,7,LACQUER)
	lozenge(midpoint,5,GOLD if active else BRONZE)
	lozenge(midpoint,3,CINNABAR if active else INK)

func technique_node(i,id):
	var r=clan_rect(9+i)
	var p=r.position
	var learned=career.level(6)>=Career.UNLOCK[i]
	var color=GOLD if learned else Color("a99076")
	var center=p+Vector2(51,55)
	plate(r,choice==9+i)
	seal(center,40,color,choice==9+i,1.0)
	var row={6:0,20:1,4:2,16:3,11:6,3:11}[id]
	var icon=Hero.effect_region(row,2)
	draw_texture_rect_region(Hero.MAGIC[int(row/6)],Rect2(center-Vector2(37,37),Vector2(74,74)),icon,Color.WHITE if learned else Color("998b80"))
	label(p.x+100,p.y+46,art_name(id),19,PAPER if learned else Color("cdbda8"))
	label(p.x+100,p.y+78,("Nv. %d  ·  Ativa" if learned else "Libera no nv. %d")%Career.UNLOCK[i],17,BLUE if learned else color)
	if not learned:
		var lock=center+Vector2(23,24)
		draw_circle(lock,15,Color("241712"))
		draw_arc(lock-Vector2(0,1),6,PI,TAU,16,color,3,true)
		draw_rect(Rect2(lock-Vector2(8,1),Vector2(16,11)),color)
		draw_circle(lock+Vector2(0,3),2,INK)

func classes_panel():
	box(32,24,1296,674,INK)
	label(62,78,"Clãs e técnicas",33,GOLD)
	label(430,67,"TÉCNICA INICIAL",19,GOLD)
	label(1084,67,"Nível %d   ·   %s"%[career.level(6),career.title(6)],18,PAPER)
	for i in 4:
		var r=clan_rect(i)
		var p=r.position
		var stats=career.stats(i)
		plate(r,i==clan_pick)
		box(p.x+6,p.y+12,4,81,CLAN_COLORS[i])
		label(p.x+20,p.y+32,Career.CLASSES[i],23,CLAN_COLORS[i])
		label(p.x+20,p.y+61,"%d PV    %d MP    Mov. %d"%[stats[0],stats[1],stats[5]],17,PAPER)
		label(p.x+20,p.y+87,"Físico %d   Defesa %d   Magia %d"%[stats[2],stats[3],stats[4]],17,PAPER)
	for i in 3:button(clan_rect(i+4),art_name(Career.SHARED[i]),art_pick==Career.SHARED[i])
	var ids=career.progression(clan_pick,art_pick)
	var root_pos=Vector2(863,202)
	for j in 3:
		var x=clan_rect(9+j).get_center().x
		if j!=1:tree_link(PackedVector2Array([root_pos,Vector2(x+signf(863-x)*35,202),Vector2(x,237),Vector2(x,268)]),true)
		else:tree_link(PackedVector2Array([root_pos,Vector2(x,268)]),true)
		tree_link(PackedVector2Array([Vector2(x,380),Vector2(x,419)]),career.level(6)>=Career.UNLOCK[j+3])
	draw_circle(root_pos,45,LACQUER)
	seal(root_pos,44,CLAN_COLORS[clan_pick],true,1.0)
	Hero.sprite(self,root_pos+Vector2(0,36),0,76,false,career.outfit==1)
	for i in 6:technique_node(i,ids[i])
	button(clan_rect(7),"Confirmar clã",choice==7)
	button(clan_rect(8),"Voltar",choice==8)
	draw_rect(clan_rect(choice).grow(2),PAPER,false,2)
	var detail=["Fogo ganha +1 de dano nos jutsus ofensivos.","Água começa com Cura Elemental de 6 PV.","Terra resiste a golpes físicos e começa com Muralha.","Vento tem um turno extra nas rodadas pares, com movimento de 2 casas."][clan_pick]
	if choice>=9:
		var id=ids[choice-9]
		detail=Hero.INFO[Hero.IDS.find(id)]
		if id==3 and clan_pick==1:detail=detail.replace("4 PV","6 PV")
	draw_multiline_string(ThemeDB.fallback_font,Vector2(431,558),detail,HORIZONTAL_ALIGNMENT_LEFT,862,17,2,PAPER)
	label(329,646,hint if hint!="" else "Escolha o clã e a técnica. Selecione um nó para ver seu efeito.",18,GOLD)

func read_history():
	history.clear()
	history_pos=0
	var sections=FileAccess.get_file_as_string("res://CHANGELOG.md").split("\n## ")
	for i in range(1,sections.size()):
		var lines=sections[i].strip_edges().split("\n",false)
		var page=""
		var font=ThemeDB.fallback_font
		for j in range(1,lines.size()):
			var note=lines[j].strip_edges()
			if page!="" and font.get_multiline_string_size(page+note,HORIZONTAL_ALIGNMENT_LEFT,1155,19).y>420:
				history.append([lines[0],page])
				page=""
			page+=note+"\n\n"
		history.append([lines[0],page])

func history_panel():
	box(49,33,1262,653,INK)
	label(95,102,"Histórico de versões",34,GOLD)
	if history:
		var item=history[history_pos]
		label(941,98,"v%s     ·     %d / %d"%[item[0],history_pos+1,history.size()],22,BLUE)
		draw_multiline_string(ThemeDB.fallback_font,Vector2(98,162),item[1],HORIZONTAL_ALIGNMENT_LEFT,1155,19,-1,PAPER)
	for i in 3:button(page_rect(i),page_options()[i],choice==i)

func skill_rect(i):
	return Rect2(163+i%3*352,180+int(i/3)*124,333,108)

func skill_panel():
	var u=army[turn]
	var ids=skills(u)
	box(118,92,1124,533,INK)
	label(162,148,"%s    /    Nível %d"%[Career.CLASSES[maxi(0,career.profession)],u.lv],29,GOLD)
	label(990,147,"%d / %d MP"%[u.mp,u.maxmp],23,BLUE)
	for i in ids.size():
		var id=ids[i]
		var r=menu_rect(i)
		plate(r,i==choice)
		var p=r.position
		label(p.x+18,p.y+39,art_name(id),23,PAPER)
		var desc="Clone · 1 PV" if id==4 else ("%d cura" if id==3 else "%d dano")%power(u,id)
		label(p.x+18,p.y+77,"%d MP    ·    %s"%[cost(id),desc],18,BLUE if u.mp>=cost(id) else RED)
	var next_slot=ids.size()
	for id in career.path_ids():
		if id in ids or (id==4 and u.get("clone",false)):continue
		var rect=skill_rect(next_slot)
		next_slot+=1
		draw_rect(rect,Color("392a24"))
		draw_rect(rect,Color("846344"),false,1)
		label(rect.position.x+18,rect.position.y+39,art_name(id),21,Color("c5ad94"))
		label(rect.position.x+18,rect.position.y+77,"Libera no nível %d"%Career.UNLOCK[career.path_ids().find(id)],18,GOLD)
	if choice<ids.size():
		var text=Hero.INFO[Hero.IDS.find(ids[choice])]
		if ids[choice]==3:text=text.replace("4 PV","%d PV"%power(u,3))
		if hint!="":text=hint
		draw_multiline_string(ThemeDB.fallback_font,Vector2(164,467),text,HORIZONTAL_ALIGNMENT_LEFT,1002,20,3,GOLD)
	label(162,580,"Ataque físico %d     Defesa %d     Ataque mágico %d"%[u.power-2,u.defense,u.magic],19,BLUE)
	button(menu_rect(ids.size()),"Voltar",choice==ids.size())

func panel():
	if career.elemental and mode=="skills":
		skill_panel()
		return
	if mode in ["pause","settings"]:
		box(0,0,1360,720,Color("10152399"))
		if mode=="settings":
			box(399,36,562,646,INK)
			label(435,100,"Opções",37,GOLD)
			label(793,98,"v"+ProjectSettings.get_setting("application/config/version"),21,PAPER)
		else:
			box(440,102,480,412,INK)
			label(482,182,"Pausa",38,GOLD)
		if hint!="":label(482,604,hint,18)
	elif mode=="home":
		draw_home()
		return
	elif mode=="end":
		if fallen:return
		if result=="Derrota" and career.elemental:
			var elapsed=clock-fell_at
			Hero.sprite(self,screen(army[0].p),14 if elapsed<0.42 else 15,Hero.HEIGHT,false,career.outfit==1)
			if elapsed<0.8:return
		box(0,0,1360,720,Color("101523b0"))
		box(455,197,450,343,INK)
		if mode=="end" and result=="Vitória":
			var outcome="Vitória · Confira seu clã" if solo<0 else "%s · Nível %d · %d vitórias solo"%[career.title(solo),career.level(solo),career.duels[solo]]
			if expedition.encounter!=null:
				outcome=expedition.reward
				if saved and expedition.drops:
					var gear=career.Gear
					var top=141-expedition.drops.size()*33
					box(455,top,450,50+expedition.drops.size()*33,INK)
					label(483,top+31,"Equipamentos encontrados",20,GOLD)
					for j in expedition.drops.size():
						var id=expedition.drops[j]
						var y=top+54+j*33
						expedition.town.pack.icon(self,id+12,Vector2(500,y),31)
						label(528,y+7,gear.NAME[id]+"   ·   "+gear.QUALITY[gear.tier(id)],18,gear.COLORS[gear.tier(id)])
			if custom and solo<0:outcome="Teste concluído · sem alterar a carreira"
			label(488,309,outcome if saved else "Falha ao salvar progresso",19,BLUE)
			if observed>=0:label(488,228,"Cópia · "+ARTS[observed],18,GOLD)
		label(510,278,result if mode=="end" else "Pausa",43,GOLD)
	elif mode in ["actions","skills"]:
		var p=menu_rect(0).position
		var u=army[turn]
		card_header(p,u)
		for i in options().size():action_card(i,u)
		return
	for i in options().size():button(menu_rect(i),options()[i],choice==i)

const Wood=preload("res://woodland.gd")
const BANKS=preload("res://banks.png")
const MEADOW=preload("res://meadow.png")

func patch(row,q,p,w,h,offset=0.0):
	var col=posmod(q.x+q.y*2+stage,3)
	var source=Hero.RECTS[14][row*3+col]
	var size=source.size*minf(w/source.size.x,h/source.size.y)*world.zoom()
	if row==0:size.x*=1.0+0.025*sin(clock*2.2+q.y)
	var origin=p+Vector2(0,offset)*world.zoom()
	draw_texture_rect_region(MEADOW,Rect2(origin-size/2,size),source)

func water_tile(q,p,poly):
	# Reflect the river texture across world axes, not individual diamond edges.
	var flow=Vector2(sin(clock*0.63),cos(clock*0.45))*0.017
	var coords=PackedVector2Array()
	for corner in world.CORNERS+[Vector2.ZERO]:
		var point=Vector2(q)+corner*0.5
		var u=absf(fposmod(point.x-point.y,6.0)-3.0)
		var v=absf(fposmod(point.x+point.y,8.0)-4.0)
		coords.append(Vector2(0.055+0.13*u,0.055+0.5*(stage%2)+0.097*v)+flow)
	for i in 4:
		var j=(i+1)%4
		draw_polygon([poly[i],poly[j],p],[Color.WHITE],[coords[i],coords[j],coords[4]],BANKS)
	for i in 4:
		var edge=world.CORNERS[i]+world.CORNERS[(i+1)%4]
		var next=q+Vector2i(edge*0.5)
		if next in pools or next in wet or (next not in diamonds and next in world.river):continue
		var a=poly[i]
		var b=poly[(i+1)%4]
		var shore=PackedVector2Array()
		for n in 13:
			var pos=a.lerp(b,n/12.0)
			var curve=sin(n*PI/12)*(0.075+0.056*cos(n*2+q.x+q.y))
			shore.append(pos.lerp(p,curve))
		draw_polyline(shore,Color("513928"),6*world.zoom(),true)
		for n in shore.size():shore[n]=shore[n].lerp(p,0.074)
		draw_polyline(shore,Color("91d6c68b"),1.1*world.zoom(),true)

	if posmod(hash(q),3)==0:
		Wood.sprite(self,Wood.RIPPLE,p,65*world.zoom(),q.x+q.y*1.3,0.74)

func surface(q,p):
	if q in ROCK:return
	if q in ice:
		water_tile(q,p,diamonds[q])
		var uv=PackedVector2Array()
		for corner in world.CORNERS:
			uv.append(world.tile_uv(q,corner*0.5,2,posmod(hash(q),4)))
		draw_polygon(diamonds[q],[Color(0.52,1.05,1.9,0.76)],uv,world.TILES)
		draw_colored_polygon(diamonds[q],Color("96e4ff55"))
		for i in 4:
			var corner=diamonds[q][i]
			var joint=corner.lerp(p,0.43)+Vector2(sin(i+q.x)*5,cos(i+q.y)*4)
			draw_polyline([corner,joint,corner.lerp(p,0.78)],Color("e0fbff99"),1.3,true)
	elif submerged(q):
		water_tile(q,p,diamonds[q])
		if q in sparks:Hero.fx(self,8,p-Vector2(0,37),0.35+0.22*sin(clock*9),80)
	elif q in mud:
		patch(1,q,p,132,97)
	if q in grass and q not in fire:
		var scale=0.65 if q in wet else 1.0
		Wood.sprite(self,Wood.GRASS,p+Vector2(0,10),87*scale*world.zoom(),q.x*0.4+q.y*0.3)
	if q in springs:
		patch(3,q,p,116,75,-4)
		Wood.sprite(self,Wood.RIPPLE,p,56*world.zoom(),q.x*0.4)
	if q in fire:
		patch(2,q,p,143,96)
		Wood.sprite(self,Wood.FLAME,p,57*world.zoom(),q.y*0.7)
		for i in 6:
			var t=fmod(clock*0.63+i*0.37,1.0)
			var ember=Vector2(sin(i*39+q.y)*35+4*sin(t*6),cos(i*11)*6-t*20)
			draw_circle(p+ember*world.zoom(),(1.9-t)*world.zoom(),Color("ff7827",sin(PI*t)))
	if q in mist and q in ice:
		draw_arc(p,19+sin(clock*3)*3,0,PI,24,Color("e0ffffaa"),2,true)
	elif q in mist and career.elemental:
		Hero.fx(self,2,p,0.68+0.11*sin(clock*3+q.y),72)
	elif q in mist:
		for i in 5:draw_circle(p+Vector2(i*13-26,sin(i+clock)*7),20,Color("cde2f681"))
	if expedition.encounter==null and not custom and solo<0 and stage==3 and q==ALTAR:
		draw_arc(p,27,0,TAU,32,GOLD,4,true)
		label(p.x-17,p.y+6,"%d/2"%control,18,GOLD)
	if danger(q):
		draw_colored_polygon(diamonds[q],Color(1,0.21,0.1,0.43+sin(clock*6)*0.16))
		draw_line(p-Vector2(10,10),p+Vector2(10,10),GOLD,3)
		draw_line(p+Vector2(-10,10),p+Vector2(10,-10),GOLD,3)

func status_icon(v,p):
	var dir=(world.project(v.p+v.look)-world.project(v.p)).normalized()
	var arrow=p+dir*49
	var tint=GOLD if v.guard else (CINNABAR if v.red else JADE)
	draw_colored_polygon([arrow+dir*11,arrow-dir.orthogonal()*8-dir*2,arrow+dir.orthogonal()*8-dir*2],LACQUER)
	draw_colored_polygon([arrow+dir*9,arrow-dir.orthogonal()*6,arrow+dir.orthogonal()*6],tint)
	var state=""
	if v.guard:state="Guarda"
	if v.get("clone",false):state="Clone"
	if v.decoy>=round_no:state="Clone"
	if v.mark>=round_no:state="Marca"
	if v.tired>=round_no:state="Exausto"
	if v.root>=round_no:state="Preso"
	if v.mind>=0:state="Posse"
	if v.exposed>=round_no:state="Exposto"
	if submerged(v.p) and state=="":state="Submerso"
	if v.p in sparks or (v.tired>=round_no and v.mark>=round_no):state="Choque"
	if v.p in ice:state="Congelado"
	if v.stun:state="Paralisia" if career.elemental else "Atordoado"
	if army.find(v) in seals:state="Selos"
	if state!="":
		if career.elemental:p.y-=42
		box(p.x-43,p.y-119,90,24,INK)
		label(p.x-37,p.y-101,state,16,GOLD)

func tactical_hud():
	var goal="Duelo · %s contra %s"%[army[0].title,army[1].title] if solo>=0 else ("Teste · Elimine os rubros" if custom else PURPOSE[stage])
	if expedition.encounter!=null:goal="Elimine o grupo · "+expedition.NAMES[stage]
	if not locked and (mode in AIM or mode in ["actions","skills"]):
		box(327,25,310,58,INK)
		label(340,62,"Mire no terreno ou inimigo" if field_cast() else "Escolha sua ação",18,GOLD)
	else:
		box(327,25,540,58,INK)
		label(342,62,"%s   ·   Nv. %d"%[goal,enemy_level],18,GOLD)
	for id in seals:
		var a=screen(army[id].p)-Vector2(0,50)
		var b=screen(seals[id].at)
		draw_dashed_line(a,b,RED if army[id].red else BLUE,3,9)
		if career.elemental:Hero.fx(self,10,b-Vector2(0,37),0.24+0.06*sin(clock*5),82)
		else:draw_arc(b,34,0,TAU,32,GOLD,3,true)
	for burst in bursts.duplicate():
		var t=(clock-burst[1])/0.7
		if t>=1:
			bursts.erase(burst)
			continue
		var p=screen(burst[0])
		var center=p-Vector2(0,37)
		var source=screen(burst[3].p)-Vector2(0,37)
		var id=burst[2]
		if career.elemental:
			var row=Hero.AREA_ROWS[id]
			Hero.fx(self,row,center,t,150)
			for dir in DIR:
				if burst[0]+dir in diamonds:
					Hero.fx(self,row,screen(burst[0]+dir)-Vector2(0,37),(t-0.17)/0.83,78)
			continue
		elif id==4:Motion.clones(self,burst[3],source,center,0.31+t*0.49)
		elif id==6:Motion.sphere(self,center,t,48*(1-t),1-t)
		elif id==10:Motion.contact(self,id,source,center,0.4+t*0.42)
		elif id==16:Motion.mark(self,source,center,0.2+t*0.6)
		else:ultimate_fx(burst[3],source,center,center,1.0,t,COLORS[id],id,0.6+0.4*t,false)
		Motion.impact(self,id,center,t,COLORS[id])
	if mode=="enemy" and threat.size()==2:
		draw_dashed_line(screen(army[turn].p),screen(threat[0]),GOLD,4,12)
		draw_dashed_line(screen(threat[0]),screen(threat[1]),RED,4,9)
	if clock<until and notice!="":
		box(339,577,682,44,INK)
		label(357,606,notice,18,GOLD)

func hud():
	if mode in ["end","pause","settings"]:
		panel()
		return
	tactical_hud()
	box(46,25,270,58,INK)
	label(60,62,"RODADA %02d  ·  TURNO %02d"%[round_no,turn_number],18,GOLD)
	timeline()
	if mode=="orient":
		orient_hud()
		return
	if locked or mode=="enemy":
		if foe:
			box(910,92,405,50,INK)
			label(930,125,logline,21,GOLD)
		return
	if mode in AIM:
		forecast()
		return
	if mode in MENUS:panel()
	else:button(BACK,"Pausa" if mode=="select" else ("Direção" if after_action else "Voltar"),false)
	if not saved:label(955,65,"Falha ao salvar",22,RED)
	var msg=hint
	if msg=="":
		match mode:
			"select":msg="Selecione o clone" if army[turn].get("clone",false) else "Selecione o herói"
			"move":
				var last=start
				var cost=0
				for cell in move_path(start,cursor,army[turn]):
					cost+=step_cost(last,cell)
					last=cell
				msg="PM %d / %d   ·   "%[cost,move_budget(army[turn])]+("Toque novamente ou confirme com A" if cost else "Subir custa +1 por nível")
			"basic":msg="Ataque normal  ·  %d dano"%(army[turn].power-2)
			"spell":msg="%s  ·  %d dano"%[art_name(skill),power(army[turn],skill)]
			"heal":msg="Cura  ·  +%d PV"%power(army[turn],3)
	if msg!="":
		box(46,644,ThemeDB.fallback_font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+40,56,INK)
		label(66,679,msg,19)

func label(x,y,s,size=22,c=PAPER):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func box(x,y,w,h,c):
	if c==INK and w>80 and h>=40:plate(Rect2(x,y,w,h))
	else:draw_rect(Rect2(x,y,w,h),c)

const NINJAS=preload("res://ninjas.png")
const VALLEY=preload("res://vale.png")

const Motion=preload("res://choreography.gd")

func ninja(v,rect,preview=-1.0):
	if career.elemental:
		Hero.idle(self,v,rect)
		return
	# Explicit run / strike poses also work for independent clone sprites.
	if preview>=2:
		var pose_id=int(preview)
		if v.kind==6:
			var slot=[1,2,5][pose_id-2]
			draw_texture_rect_region(avatar.get_texture(),rect,Rect2(avatar.frames[slot].position,Vector2(256,256)))
		elif v.kind<3:
			if pose_id==4:draw_texture_rect_region(STRIKE,rect,Rect2(v.kind*512,512 if v.red else 0,512,512))
			else:draw_texture_rect_region(MOTION,rect,Rect2(v.kind*512+(pose_id-2)*256,512 if v.red else 0,256,256))
		else:draw_texture_rect_region(CLANS,rect,Rect2((v.kind-3)*512+(0 if pose_id==3 else 256),(512 if v.red else 0)+(256 if pose_id==4 else 0),256,256))
		return
	var pose=phase if preview<0 else preview
	if v.kind==6:
		avatar.paint(self,rect,preview)
		return
	if v.kind>=3:
		var frame_id=0
		if preview>=0 or (locked and v==army[turn]):
			if preview<0 and not foe:frame_id=1 if int(pose*4)%2==0 else 0
			elif pose<0.31:frame_id=2
			elif pose<0.85:frame_id=3
		var src=Vector2((v.kind-3)*512+frame_id%2*256,(512 if v.red else 0)+int(frame_id/2)*256)
		draw_texture_rect_region(CLANS,rect,Rect2(src,Vector2(256,256)))
		return
	var origin=Vector2(v.kind*512,512 if v.red else 0)
	if preview>=0 or (locked and v==army[turn]):
		var index=-1
		if preview<0 and not foe:index=int(pose*4)%2
		elif (preview>=0 or not normal) and pose<0.22:index=2
		elif (preview>=0 or not normal) and pose>=0.34 and pose<0.77 and v.kind==2:index=3
		elif pose<0.86 and (v.kind!=1 or pose<0.36):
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
	atmosphere.begin(self)
	if mode=="studio" and expedition.town.page=="bag":return expedition.town.draw(self)
	if mode=="explore":
		expedition.draw(self)
		return
	var menu=mode in PAGES or mode in ["home"] or (mode=="settings" and previous=="home")
	if mode=="home" or (mode=="settings" and previous=="home"):
		var height=1360.0*PORTRAIT.get_height()/PORTRAIT.get_width()
		draw_texture_rect(PORTRAIT,Rect2(0,(720-height)/2,1360,height),false)
	elif menu:draw_texture_rect(VALLEY,Rect2(0,0,1360,720),false)

	if mode in PAGES:
		page_draw()
		return
	if mode in ["home"] or (mode=="settings" and previous=="home"):
		panel()
		return
	var u=army[turn]
	var cells=moves() if mode=="move" else []
	world.landscape()
	weather()
	for q in depth_order:
		if q in high:world.ground(q,visual_height(q),visual_height(q))
		surface(q,screen(q))
		terrain(q,screen(q),unit(q),cells)
	if mode=="move" and not locked and cursor in cells and cursor!=start:
		var path=PackedVector2Array([screen(start)])
		for cell in move_path(start,cursor,u):path.append(screen(cell))
		if path.size()>1:
			draw_polyline(path,Color("291819dd"),8,true)
			for i in range(1,path.size()):
				draw_dashed_line(path[i-1],path[i],GOLD,4,9)
				lozenge(path[i],7,GOLD)
	var edge=world.outskirts.size()-1
	front_fx.clear()
	front_text.clear()
	var meters=[]
	collect_fx=career.elemental and locked and foe!=null
	var acting=locked
	var actor_depth=world.project(u.p).y
	if locked and not foe and landing!=null:actor_depth=lerpf(actor_depth,world.project(landing).y,phase)
	for q in depth_order:
		var depth=world.project(q).y
		while edge>=0 and world.project(world.outskirts[edge][0]).y<=depth:
			world.scenery(world.outskirts[edge])
			edge-=1
		if acting and actor_depth<=depth:
			draw_action(u)
			acting=false
		var p=screen(q)
		var v=unit(q)
		if v and locked and foe==v and art==6 and career.elemental and phase>=0.6 and hit_origin!=q:
			var travel=smoothstep(0.6,0.95,phase)
			p=screen(hit_origin).lerp(p,travel)-Vector2(0,sin(PI*travel)*30)
		for item in fallen:
			if item[0].p==q:defeat(item,p)
		if v and v.decoy>=round_no and not (locked and v==u):
			var guard=p+Vector2(58,-44)*world.zoom()
			if locked and army.find(v) in intercepted:
				guard=guard.lerp(p.move_toward(screen(cast_origin),39)-Vector2(0,37),smoothstep(0.31,0.58,phase))
			if career.elemental:Hero.sprite(self,guard+Vector2(0,37),3,Hero.HEIGHT*world.zoom(),false,career.outfit==1)
			else:Motion.twin(self,v,guard,1,1.0,world.zoom())
		if v and not (locked and v==u):
			var tint=CINNABAR if v.red else (BRONZE if army.find(v) in spent else JADE)
			var active=not locked and (q==cursor or (v==u and mode not in ["select","deploy"]))
			draw_set_transform(p,0,Vector2(1,0.38)*world.zoom())
			draw_circle(Vector2(18,3),39,Color("19193363"))
			draw_set_transform(Vector2.ZERO)
			seal(p,(43 if active else 34)*world.zoom(),GOLD if active else tint,active)
			var kick=0.0
			if foe and army.find(v) in hits and art!=3 and phase>=0.6:
				kick=sin((phase-0.6)*TAU*6)*12*(1-phase)/0.4
			var arrow_bob=sin(clock*3+army.find(v))*1.6
			var side=Hero.HEIGHT/0.83 if career.elemental else 98.0
			var size=Vector2.ONE*side*world.zoom()
			var sink=18*world.zoom() if submerged(q) else 0.0
			ninja(v,Rect2(p+Vector2(kick,sink)-size*Vector2(0.5,0.91),size))
			if sink:
				draw_set_transform(p,0,Vector2(1,0.38)*world.zoom())
				draw_circle(Vector2(0,19),34,Color("176788dc"))
				draw_arc(Vector2.ZERO,33+2*sin(clock*4),0,PI,32,Color("c2ffff"),3,true)
				draw_set_transform(Vector2.ZERO)
			if mode=="select" and not v.red and army.find(v) not in spent:
				var tip=p+Vector2(0,-side*0.84-10+arrow_bob)*world.zoom()
				lozenge(tip,8,LACQUER)
				lozenge(tip,5,GOLD)
				lozenge(tip,2,CINNABAR)
			if mode!="deploy":status_icon(v,p)
			meters.append([v,p,tint])
	while edge>=0:
		world.scenery(world.outskirts[edge])
		edge-=1
	if stage in [0,1,3] and not world.compact:
		for side in [0,1]:
			Wood.sprite(self,Wood.BRANCH,Vector2(1360*side,32),255,side,1.0,0,side==1)
			Wood.lantern(self,Vector2(146+side*1068,123),side)
	collect_fx=false
	for effect in front_fx:
		Hero.fx(self,effect[0],effect[1],effect[2],effect[3],effect[4],effect[5])
	for meter in meters:
		var v=meter[0]
		var p=meter[1]
		atmosphere.shield(Rect2(p.x-33,p.y+12,66,16))
		box(p.x-31,p.y+13,62,13,LACQUER)
		box(p.x-28,p.y+15,56,4,Color("57352b"))
		box(p.x-28,p.y+15,56.0*v.hp/v.max,4,meter[2])
		box(p.x-28,p.y+21,56.0*v.mp/v.maxmp,2,Color("87b8bf"))
		for edge_x in [-31,31]:lozenge(p+Vector2(edge_x,19),2.5,BRONZE)
	for info in front_text:
		label(info[0]+2,info[1]+2,info[2],30,Color.BLACK)
		label(info[0],info[1],info[2],30,info[3])
	if mode in AIM and not locked:trajectory()
	if locked:
		if foe and phase>=0.6:
			for id in hits:
				if army[id]==foe:continue
				var blast=screen(army[id].p)-Vector2(0,38)
				var f=(phase-0.6)/0.4
				if career.elemental:Hero.fx(self,Hero.AREA_ROWS.get(art,0),blast,f,92)
				else:draw_arc(blast,12+f*53,0,TAU,40,Color(COLORS[art],1-f),6,true)
				label(blast.x-15,blast.y-32-f*25,str(hits[id]),32,Color.WHITE)
	leaves()
	if career.elemental and locked and foe and foe==army[0] and foe.hp<=0:
		Hero.sprite(self,screen(foe.p),14,Hero.HEIGHT,false,career.outfit==1)
	if mode=="deploy":deploy_hud()
	else:hud()
	if camera_enabled() and not locked:camera_hud()

const STRIKE=preload("res://ataques.png")
const ARTS=["Corte da Fornalha","Flecha da Tempestade","Vórtice de Jade","Selo da Primavera","Kage Bunshin","Tempestade Celeste","Rasengan","Punho de Bronze","Laço das Dunas","Agulhas de Gelo","Rajada dos Oito Sóis","Mar de Areia","Lótus Glacial","Abalo de Bronze","Plumas da Noite","Lua Escarlate","Selo do Relâmpago","Presas de Violeta","Sol de Cinzas","Cárcere de Maré","Chidori","Nó do Crepúsculo","Disco de Vento","Enxame de Ônix","Bosque de Espinhos","Dragão da Corrente","Chuva de Brasas","Olhar do Eclipse","Cúpula Giratória","Fera da Trovoada"]
const COLORS=[Color("ff7024"),Color("64bdff"),Color("48ffdf"),Color("98ff78"),Color("ffc064"),Color("a4baff"),Color("57eeff"),GOLD,Color("ffac43"),BLUE,GOLD,Color("ffc76c"),Color("adfaff"),Color("ff9328"),Color("ac7dff"),RED,GOLD,Color("d096ff"),Color("ff703d"),Color("52cfee"),Color("b4deff"),Color("b18cef"),Color("85f5de"),Color("c2adff"),Color("91db75"),Color("42cdea"),Color("ffad39"),Color("e95278"),Color("64cfff"),Color("b7a0ff")]
var locked=false
var phase=0.0
var foe
var art=0
var delta_hp=0
var landing
var intercepted=[]
var cast_origin
var hit_origin

const FIELD=Rect2i(-1,-1,9,9)

var atmosphere=preload("res://atmosphere.gd").new()
var settings_path="user://options.cfg"
var sound=preload("res://soundscape.gd").new()
var grid=false
var previous="home"
var diamonds={}
var depth_order=[]

func environment_setup():
	var cfg=ConfigFile.new()
	cfg.load(settings_path)
	atmosphere.quality=clampi(cfg.get_value("game","graphics",1),0,2)
	fast=cfg.get_value("game","fast",false)
	grid=cfg.get_value("game","grid",false)
	sound.music=cfg.get_value("game","music",true)
	sound.effects=cfg.get_value("game","effects",true)
	add_child(sound)

func settings_action():
	match choice:
		0:grid=not grid
		1:sound.music=not sound.music
		2:sound.effects=not sound.effects
		3:fast=not fast
		4:
			check_update()
			return
		5:
			open("history")
			return
		6:atmosphere.quality=(atmosphere.quality+1)%3
		7:
			open(previous)
			return
	sound.sync()
	var cfg=ConfigFile.new()
	cfg.set_value("game","graphics",atmosphere.quality)
	cfg.set_value("game","grid",grid)
	cfg.set_value("game","fast",fast)
	cfg.set_value("game","effects",sound.effects)
	cfg.set_value("game","music",sound.music)
	if cfg.save(settings_path)!=OK:hint="Falha ao salvar"
	queue_redraw()

var world=preload("res://volume.gd").new()
var facing=0
var rotating=false
const CAM=[Rect2(20,161,94,72),Rect2(1246,161,94,72)]

func elevation(q):
	return levels(q)*22

func visual_height(q):
	if q in rising:return elevation(q)-22*rising[q]*(1-smoothstep(0.6,0.92,phase))
	return elevation(q)

func screen(p):
	return world.project(p,visual_height(p))

func cell_at(p):
	for i in range(depth_order.size()-1,-1,-1):
		var q=depth_order[i]
		if Geometry2D.is_point_in_polygon(p,diamonds[q]):return q
	return Vector2i(-5,-5)

func camera_rect(i):
	var r=CAM[i]
	if mode in AIM or mode in ["actions","skills"]:r.position=Vector2(649+i*116,17)
	return r

func camera_enabled():
	return mode in ["deploy","select","move","actions","skills","orient"] or mode in AIM

func camera_step(angle):
	world.yaw=angle
	world.outskirts.sort_custom(func(a,b):return world.project(a[0]).y>world.project(b[0]).y)
	for q in depth_order:diamonds[q]=world.ring(Vector2(q),0.5,elevation(q))
	depth_order.sort_custom(func(a,b):return world.project(a).y<world.project(b).y)
	queue_redraw()

func rotate_view(step):
	rotating=true
	var target=(facing+step)*PI/2
	var motion=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	motion.tween_method(camera_step,world.yaw,target,0.36)
	await motion.finished
	facing=posmod(facing+step,4)
	camera_step(facing*PI/2)
	rotating=false

func camera_input(e):
	if rotating:return true
	if not camera_enabled() or locked or dragging:return false
	var step=0
	if e is InputEventJoypadButton and e.pressed:
		if e.button_index==JOY_BUTTON_LEFT_SHOULDER:step=-1
		if e.button_index==JOY_BUTTON_RIGHT_SHOULDER:step=1
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_Q:step=-1
		if e.keycode==KEY_E:step=1
	elif (e is InputEventScreenTouch and e.index==0) or (e is InputEventMouseButton and e.button_index==1):
		for i in 2:
			if camera_rect(i).has_point(e.position):
				if not e.pressed:return true
				step=i*2-1
	if step==0:return false
	held=-1
	rotate_view(step)
	return true

func camera_hud():
	for i in 2:
		var r=camera_rect(i)
		var p=r.get_center()
		var side=i*2-1
		box(r.position.x,r.position.y,r.size.x,r.size.y,INK)
		draw_arc(p-Vector2(0,7),21,PI*1.06,PI*1.94,24,GOLD,3,true)
		var end=p+Vector2(21*side,-9)
		draw_colored_polygon([end+Vector2(2*side,5),end+Vector2(-9*side,-4),end+Vector2(5*side,-9)],GOLD)
		label(p.x-13,p.y+25,["L1","R1"][i],19)

func weather():
	Wood.motes(self,stage)
	for i in 34:
		var p=world.project(Vector2((i*7)%13-3,(i*11)%17-5),22)
		p+=Vector2(sin(clock+i)*16,cos(clock*0.7+i)*12)
		if i%3==0:
			p.y+=fposmod(clock*16+i*43,128)-64
			var axis=Vector2.from_angle(clock*1.3+i)*4
			draw_colored_polygon([p-axis,p+axis.orthogonal()*0.44,p+axis,p-axis.orthogonal()*0.44],Color("bc512cc9"))
		else:draw_circle(p,1.8,Color(1,0.93,0.56,0.35+0.35*sin(clock*1.7+i)))

func frame(t):
	phase=t
	for q in rising:diamonds[q]=world.ring(Vector2(q),0.5,visual_height(q))
	if t>=0.92:rising.clear()
	queue_redraw()

func animate(a,b,seconds):
	frame(a)
	if fast and foe and normal and foe.hp+delta_hp>0:seconds*=0.4
	var tween=create_tween()
	tween.tween_method(frame,a,b,seconds)
	await tween.finished

func walk_seconds(origin,dest):
	var height_steps=absf(elevation(origin)-elevation(dest))/22.0
	return (0.52 if fast else 0.70)+0.08*height_steps

func walk_cell(origin,dest):
	var seconds=walk_seconds(origin,dest)
	var tween=create_tween()
	frame(0.0)
	tween.tween_method(frame,0.0,1.0,seconds)
	var climb=elevation(origin)!=elevation(dest)
	if not climb:
		tween.parallel().tween_callback(sound.play.bind("passo",0.97)).set_delay(seconds*0.22)
	tween.parallel().tween_callback(sound.play.bind("passo",0.90)).set_delay(seconds*(0.88 if climb else 0.72))
	await tween.finished

func jump(dest):
	var u=army[turn]
	if u.p==dest:return
	locked=true
	var path=move_path(u.p,dest,u)
	if path.is_empty():path=[dest]
	if path.size()==1 and distance(u.p,dest)==2:
		for d in DIR:
			var mid=u.p+d
			if mid in diamonds and distance(mid,dest)==1 and mid not in ROCK and not unit(mid) and (dest==start or (mid not in ice and mid not in sparks and step_cost(u.p,mid)+step_cost(mid,dest)<=2)):
				path.push_front(mid)
				break
	for cell in path:
		landing=cell
		await walk_cell(u.p,cell)
		if career.elemental and not u.red:u.look=heading(cell-u.p)
		u.p=cell
	locked=false
	queue_redraw()

func glow(p,r,c):
	for i in range(4,0,-1):
		draw_circle(p,r*i,Color(c,0.10))
	draw_circle(p,r,c)
	draw_circle(p,r*0.52,Color.WHITE)

func draw_action(u):
	var a=screen(cast_origin if foe else u.p)
	if submerged(cast_origin if foe else u.p):a.y+=16*world.zoom()
	var end=landing if not foe else (hit_origin if career.elemental and art==6 else foe.p)
	var b=screen(end)
	if submerged(end):b.y+=16*world.zoom()
	render_action(u,a,b,phase,art,normal,delta_hp,not foe,false)
	if phase>=0.6:
		for idx in intercepted:
			var point=screen(army[idx].p).move_toward(a,39)-Vector2(0,37)
			if career.elemental:Hero.fx(self,2,point,(phase-0.6)/0.33,109)
			else:Motion.puff(self,point,(phase-0.6)/0.33)

func render_action(u,a,b,t,technique,basic_attack,change,moving,preview):
	if career.elemental and (moving or not u.red):
		Hero.action(self,u,a,b,t,technique,basic_attack,change,moving,preview)
		return
	var d=a.direction_to(b)
	var pos=a
	if moving:
		pos=a.lerp(b,t)
		draw_set_transform(pos,0,Vector2(1,0.34))
		draw_circle(Vector2.ZERO,28,Color("15152699"))
		draw_set_transform(Vector2.ZERO)
		pos.y-=abs(sin(t*TAU))*7+sin(t*PI)*abs(elevation(u.p)-elevation(landing))*0.75
		for i in 5:
			var dust=fmod(t*2+i*0.2,1.0)
			draw_circle(pos-d*dust*36+Vector2(0,5-dust*9),2+4*dust,Color(GOLD,0.5*(1-dust)))
		for i in 5:
			var trail=pos+Vector2(0,-12-i*10)
			draw_line(trail,trail-d*(20+i*7),Color(Color.WHITE,0.55),2)
	else:
		var lunge=smoothstep(0.31,0.56,t)-smoothstep(0.69,0.98,t)
		pos+=d*(lunge*(36 if technique==0 else 9)-sin(minf(t/0.32,1)*PI)*8)
		if not preview:box(0,0,1360,720,Color(0.04,0.02,0.11,0.27*sin(t*PI)))
	var contact=not moving and not basic_attack and technique in [6,7,10,20]
	var pose=t if preview else -1.0
	if contact:
		var dash=smoothstep(0.33,0.57,t)-smoothstep(0.7,0.98,t)
		pos=a.lerp(b-d*43,dash)
		if t>0.33 and t<0.54:pose=2.0+int(t*20)%2
		elif t>=0.54 and t<0.73:pose=0.48
	if not moving and technique==16:
		var target=b+Vector2(82,0) if preview else screen(blink_cell(u,foe) if t<0.6 else u.p)
		pos=a if t<0.49 else target
		Motion.mark(self,a-Vector2(0,37),target-Vector2(0,37),t)
	var reverse=(b.x<a.x)!=u.red and a!=b
	if not moving and technique==16 and t>=0.49:reverse=(b.x<pos.x)!=u.red
	if career.elemental:
		var frame_id=8 if t<0.17 else (9 if t<0.35 else (10 if t<0.62 else (11 if t<0.81 else 2)))
		if basic_attack:frame_id=2 if t<0.31 or t>0.78 else 10
		var size=Hero.HEIGHT*(1.0 if preview else world.zoom())
		Hero.sprite(self,pos,frame_id,size,b.x<pos.x,false,u.get("skin",u.kind))
	else:
		draw_set_transform(pos,0,Vector2(-1 if reverse else 1,1))
		ninja(u,Rect2(-49,-88,98,98),pose)
		draw_set_transform(Vector2.ZERO)
	if moving:return
	if career.elemental and u.red and not basic_attack:
		Hero.enemy(self,technique,a,b,t,change)
		return
	a.y-=37
	b.y-=37
	var c=COLORS[technique]
	var travel=clampf((t-0.32)/0.28,0,1)
	var hit=clampf((t-0.6)/0.4,0,1)
	var head=a.lerp(b,travel)
	if not basic_attack:
		if technique==4:Motion.clones(self,u,a,b,t)
		elif contact:Motion.contact(self,technique,pos-Vector2(0,37),b,t)
		elif technique==16:
			if t>0.5:Motion.contact(self,7,pos,b,t)
		elif t<0.32:Motion.prepare(self,technique,a,d,t,c)
		elif technique>=4:ultimate_fx(u,a,b,head,travel,hit,c,technique,t,preview)
	if basic_attack:
		if t>=0.32 and t<0.6:
			draw_line(head-d*30,head,Color.WHITE,4,true)
			draw_line(head-d*9+d.orthogonal()*5,head,GOLD,3,true)
		elif t>=0.6:
			draw_line(b+Vector2(-32,27),b+Vector2(32,-27),Color(GOLD,1-hit),6,true)
			label(b.x-18,b.y-37-hit*34,str(change),31)
		return
	if t<0.32:return
	if hit<0.6:
		var fade=1-hit/0.6
		match technique:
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
		Motion.impact(self,technique,b,hit,c)
		var y=maxf(38,b.y-44-hit*30)
		label(b.x-17,y+2,"%+d"%change,32,Color.BLACK)
		label(b.x-19,y,"%+d"%change,32,c)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED and mode=="explore":
		expedition.held=-1
		expedition.flush(self)
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and not locked and mode!="enemy":
		if entry:close_name(false)
		elif mode=="home":get_tree().quit()
		else:back()

const TEMPLE=preload("res://temple.png")
const CONFIRM=Rect2(1108,544,196,72)
var armed=false
var marked=Vector2i.ZERO
var hits={}

func straight_strike():
	return career.elemental and mode in ["spell","ultimate"] and attack_id() in [6,20]

func reach():
	if straight_strike():return 4
	return range_at(army[turn].p,base_reach(),attack_id() in LAUNCH)

func base_reach():
	if career.elemental and attack_id() in [20,6]:return 4
	if career.elemental and mode=="ultimate":return {4:3,6:3,16:4,28:2}.get(skill,4)
	if mode=="ultimate":return {24:3,25:4,26:4,27:3,28:2,29:4,16:4,4:2,5:4,6:3,10:2,11:3,12:4}.get(skill,2)
	return army[turn].reach

func radius():
	if career.elemental and attack_id() in [6,11]:return 0
	if delayed():return 1
	return 1 if (mode=="ultimate" and skill in [5,6,11,12,24,25,26,28]) or (mode=="enemy" and not normal and skill in [13,15]) else 0

func power(u,id):
	var base=STRENGTH[id]
	if career.elemental and not u.red:
		if id==3:return 6 if u.clan==1 else 4
		return maxi(1,base+u.magic-3+int(u.clan==0))
	if u.red:return base+int((u.lv-1)/4)+int(u.skin>=Career.BOSS and u.hp*2<=u.max)
	var mastery=career.training[u.kind]
	if (id==career.basic(u.kind) and mastery&1) or (id==career.special(u.kind) and mastery&2):base+=2
	return base+int((u.lv-1)/4)

func defended(w,amount,id):
	if id not in [-1,7,10,13,14]:return amount
	return maxi(1,amount-w.defense)

func calculate(v):
	var u=army[turn]
	var amount=u.power-2 if mode=="basic" or (mode=="enemy" and normal) else power(u,skill)
	var values={}
	for id in army.size():
		var w=army[id]
		if w.hp<=0 or w.red!=v.red or not affected(v.p,w.p):continue
		var change=amount if w==v else 3
		if mode!="heal":
			if delayed():
				change=amount+3 if w==v else 4
			else:
				change+=aspect(u,w)
				if w.mark>=round_no:change+=1
				if w.exposed>=round_no:change+=2
				if w==v and collision(u,v):change+=2
			change=defended(w,change,attack_id())
			if vulnerable(attack_id(),w.p):change+=2
			if not delayed() and elevation(u.p)>elevation(w.p) and distance(u.p,w.p)>1:change+=1
			if not delayed() and distance(u.p,w.p)>1 and attack_id() not in [20,22] and near_object(w.p,true):change=maxi(1,change-1)
			if not delayed() and w.decoy>=round_no:change=maxi(0,change-3)
			change=-change
		values[id]=clampi(w.hp+change,0,w.max)-w.hp
	return values

func terrain(q,p,v,cells):
	var poly=diamonds[q]
	var tint=Color.TRANSPARENT
	var pulse=sin(clock*5)
	if not locked:
		if q in cells:
			tint=Color("329acd64")
			if near_object(q,false):tint=Color("34c5c78c")
			elif near_object(q,true):tint=Color("5499b77c")
		if mode in AIM and q not in ROCK:
			var ally=mode=="heal"
			if in_reach(q) and (ally or field_cast() or q!=army[turn].p):
				tint=Color("177d698a") if ally else Color("ed492f6e")
			if allowed(v):tint=Color("15ae86c8") if ally else Color("ab321ecc")
			if aim_target(cursor) and affected(cursor,q):
				tint=BLUE if ally else Color("dc772b")
				tint.a=0.61+pulse*0.14
	if mode in ["select","enemy"] and q in threat:tint=Color("e831437a")
	if mode=="deploy":
		if q in threat:tint=Color("e8314395")
		if q in zones:tint=Color("ee8052be") if q in threat else Color(0.04,0.68,0.92,0.54+0.1*pulse)
		if q==cursor and (focus_map or dragging):tint=Color("ffb23cbb")
	if tint.a>0:draw_colored_polygon(poly,tint)
	if career.elemental and not locked and mode=="ultimate" and skill==11 and aim_target(cursor) and affected(cursor,q):
		label(p.x-7,p.y+7,str(stair_cells(cursor).find(q)+1),21,PAPER)
	if grid or tint.a>0:
		for i in 4:
			draw_line(poly[i],poly[(i+1)%4],Color("fff2c151") if not tint.a else (Color("93efffdf") if mode=="move" else Color("ff9274da") if mode in AIM and mode!="heal" else Color("ffe6a4ce")),1.6,true)
	if not locked and not v and q==cursor and (mode!="deploy" or focus_map):
		seal(p,43*world.zoom(),GOLD,true)
	if mode=="move" and not locked and q in cells and not v:
		if q in high:label(p.x-28,p.y+7,"Nv. %d"%levels(q),17,GOLD)
		elif submerged(q):label(p.x-28,p.y+7,"ALC −1",17,BLUE)
		elif near_object(q,false):label(p.x-24,p.y+7,"+3 MP",17,Color.WHITE)
		elif near_object(q,true):label(p.x-23,p.y+7,"Def +1",17,Color.WHITE)

func leaves():
	if stage in [1,2,4]:
		for i in 24:
			var pos=world.project(Vector2(i*7%15-4,i*3%17-5),fmod(i*53+clock*16,180))
			draw_circle(pos,2.0,Color(BLUE if stage==1 else GOLD,0.44+0.4*sin(i+clock*2)))
		return
	for i in 15:
		var p=world.project(Vector2(i*7%13-3,i*11%17-5),180-fmod(i*109+clock*26,180))
		p.x+=sin(i+clock*2)*15
		draw_set_transform(p,i+clock*2)
		draw_colored_polygon([Vector2(-7,0),Vector2(1,-3),Vector2(6,0),Vector2(-1,3)],Color("d85222aa"))
	draw_set_transform(Vector2.ZERO)

func trajectory():
	var v=aim_target(cursor)
	if not v:return
	var a=screen(army[turn].p)-Vector2(0,36)
	var b=screen(cursor)-Vector2(0,0 if v.has("ground") else 36)
	var c=BLUE if mode=="heal" else GOLD
	if a!=b:
		inlay([a,b],true,c)
		lozenge(a.lerp(b,fmod(clock*0.56,1.0)),4.5,PAPER)
	var blink=attack_id()==16 and not delayed()
	var dest=v.p if v.has("ground") else (blink_cell(army[turn],v) if blink else push_target(army[turn],v))
	var projection=calculate(v)
	if dest!=v.p and (blink or v.hp+projection[army.find(v)]>0):
		inlay([screen(v.p),screen(dest)])
		seal(screen(dest),25,GOLD,true)
	if not v.has("ground"):
		for side in [-1,1]:
			var edge=b+Vector2(side*47,0)
			inlay([edge+Vector2(side*6,-8),edge,edge+Vector2(side*6,8)],true,c)
	for id in projection:
		var w=army[id]
		var p=screen(w.p)
		var after=w.hp+projection[id]
		box(p.x-28,p.y+13,56.0*maxi(w.hp,after)/w.max,6,Color.WHITE)
		box(p.x-28,p.y+13,56.0*mini(w.hp,after)/w.max,6,RED if w.red else BLUE)

func forecast():
	var u=army[turn]
	var v=aim_target(cursor)
	var title="Ataque normal" if mode=="basic" else art_name(skill)
	var x=47 if screen(cursor).x>=680 else 991
	var values=calculate(v) if v else {}
	var h=165+maxi(values.size(),1)*37
	box(x,99,321,h,INK)
	box(x,99,321,4,GOLD)
	label(x+15,136,title,23,GOLD)
	label(x+15,166,"Alcance %d   ·   %s"%[reach(),"Escada" if attack_id()==11 and career.elemental else ("Cruz de 5 casas" if radius() else "Alvo único")],18)
	var y=201
	if not v:label(x+15,y,"Mire à frente ou atrás" if straight_strike() else "Fora de alcance",20,RED)
	elif values.is_empty():label(x+15,y,"Terreno   ·   %d MP"%cost(skill),19,BLUE)
	for id in values:
		var w=army[id]
		label(x+15,y,w.title,19)
		label(x+148,y,"%d → %d PV  (%+d)"%[w.hp,w.hp+values[id],values[id]],18,BLUE if mode=="heal" else RED)
		y+=37
	if v:
		if values.is_empty():y+=37
		var info=ground_note(cursor) if v.has("ground") else describe_hit(u,v,values)
		if field_cast() and not values.is_empty():info="%d MP · "%cost(skill)+info
		draw_multiline_string(ThemeDB.fallback_font,Vector2(x+15,y),info,HORIZONTAL_ALIGNMENT_LEFT,290,16,2,GOLD)
		y+=43
	label(x+15,y,"Confirmar com A ou toque" if armed else "Selecione um alvo",17,GOLD)
	button(BACK,"Voltar",false)
	if armed:button(CONFIRM,"Confirmar",true)

func card_header(p,u):
	box(p.x-7,p.y-117,334,122+options().size()*79,Color("22161bda"))
	box(p.x,p.y-110,320,105,INK)
	box(p.x,p.y-110,320,4,GOLD)
	draw_circle(p+Vector2(52,-54),42,Color("963c2c"))
	ninja(u,Rect2(p+Vector2(4,-101),Vector2(94,94)))
	atmosphere.shield(Rect2(p.x-7,p.y-117,334,122+options().size()*79))
	label(p.x+108,p.y-70,"%s · Nv. %d"%[u.title,u.lv],20,GOLD)
	label(p.x+108,p.y-42,"%d/%d PV   %d/%d MP"%[u.hp,u.max,u.mp,u.maxmp],17)
	box(p.x+108,p.y-28,192,5,Color("45465b"))
	box(p.x+108,p.y-28,192.0*u.hp/u.max,5,BLUE)

func action_card(i,u):
	var rect=menu_rect(i)
	var p=rect.position
	var selected=i==choice
	var accent=GOLD if selected else Color("dfc69c")
	var desc=[("Até 1 casa" if move_budget(u)==1 else "Até 2 casas") if start==u.p else "Retornar à origem","%d dano   ·   +3 MP"%(u.power-2),"Técnicas elementais","Revide frontal · +3 a 6 MP","Cancelar seleção"][mini(i,4)]
	if mode=="skills":
		if i==options().size()-1:desc="Ações do ninja"
		else:
			var id=skills(u)[i]
			desc="%d %s  ·  %d MP  ·  %s"%[power(u,id),"cura" if id==3 else "dano",cost(id),"área" if id in [5,6,11,12,24,25,26,28] else "único"]
			if id==career.special(u.kind) and career.focus[u.kind]:desc="Selos · +3 em área · %d MP"%cost(id)
			elif id==career.copied and u.kind==0:desc="Cópia · %d MP · domínio %d/3"%[cost(id),career.practice]
	plate(rect,selected)
	box(p.x,p.y,4,73,accent)
	draw_set_transform(p+Vector2(35,36),PI/4)
	draw_rect(Rect2(-14,-14,28,28),accent,false,2)
	draw_set_transform(Vector2.ZERO)
	label(p.x+29,p.y+43,str(i+1),18,accent)
	label(p.x+65,p.y+31,options()[i],21,Color.WHITE)
	label(p.x+65,p.y+57,desc,17,accent)

func ultimate_fx(u,a,b,head,travel,hit,c,technique,t,preview):
	var ink=Color(c,1-hit)
	if technique>=18:
		preload("res://elements.gd").draw(self,technique,a,b,head,t,travel,hit,c)
		return
	match technique:
		17:
			for side in [-1,1]:
				var spine=PackedVector2Array()
				var axis=a.direction_to(b)
				for i in 27:
					var f=i/26.0
					var p=a.lerp(b,f*travel)+axis.orthogonal()*side*(sin(f*PI)*46+sin(t*18-f*11)*9)*travel
					spine.append(p)
				draw_polyline(spine,Color(INK,1-hit),15,true)
				draw_polyline(spine,ink,10,true)
				for i in range(1,25,3):draw_circle(spine[i],3,Color("71459c",1-hit))
				var p=spine[-1]
				var cross=axis.orthogonal()
				draw_colored_polygon([p+axis*16,p+cross*13,p-axis*14,p-cross*13],Color("32233f",1-hit))
				draw_colored_polygon([p+axis*14,p+cross*11,p-axis*12,p-cross*11],ink)
				draw_line(p-axis*8,p+axis*8,Color("7444a1",1-hit),3,true)
				for signum in [-1,1]:
					draw_circle(p+axis.orthogonal()*signum*6,3,Color(GOLD,1-hit))
					draw_line(p+axis*9,p+axis*23+axis.orthogonal()*signum*4,Color(RED,1-hit),2)
				if hit>0:draw_arc(b,34-hit*16,t*19,t*19+TAU*0.88,32,ink,6,true)
		5:
			for i in 3:
				var points=PackedVector2Array()
				for j in 11:
					var q=b+Vector2(sin(j*23+i*9+t*90)*(10-j)*3,(j-10)*(12 if preview else 33))
					points.append(q)
				draw_polyline(points,ink,9,true)
				draw_polyline(points,Color(Color.WHITE,1-hit),3,true)
		13:
			for i in 8:
				var theta=i*TAU/8+t*5
				var ray=Vector2.from_angle(theta)
				var length=18+32*fmod(travel*2+i*0.32,1.0)+hit*45
				draw_line(head+ray*length,head+ray*12,ink,6,true)
				draw_arc(head,length,theta,theta+0.5,8,ink,3,true)
			glow(head,11*(1-hit),c)
		8,11:Motion.sand(self,technique,a,b,t,travel,hit)
		9,12,14:Motion.crystal(self,technique,a,b,t,travel,hit)
		15:
			for i in 4:
				var angle=t*12+i*PI/2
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
	stage=arenas_data.data.biome if custom else career.mission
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
	base_levels=arenas_data.data.levels.duplicate() if custom else {}
	if not custom:
		for code in Fields.TERRACES[stage]:
			for offset in Fields.BASE:base_levels[Fields.coords(code)+offset]=1
	high=base_levels.keys()
	depth_order.clear()
	diamonds.clear()
	for y in range(-1,8):
		for x in range(-1,8):
			var q=Vector2i(x,y)
			if not custom and not Fields.shape(stage,q):continue
			depth_order.append(q)
	world.canvas=self
	world.populate()
	world.compact=mode=="deploy"
	camera_step(world.yaw)

func prepare():
	custom=false
	solo=-1
	reset_battle()
	lineup.clear()
	for k in career.formations.get(stage,{}):
		var q=career.formations[stage][k]
		if q in zones and q not in lineup.values() and k in range(7) and lineup.size()<3:lineup[k]=q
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
	if career.elemental:deploy_option(10)

func auto_team():
	lineup.clear()
	for k in career.party:lineup[k]=zones[lineup.size()]

func refresh_preview():
	enemy_level=battle_rank(lineup.keys())
	var enemies=[]
	for old in army:
		if old.red:
			var enemy=career.fighter(old.get("skin",old.kind),true,enemy_level)
			enemy.p=old.p
			enemies.append(enemy)
	army.clear()
	for k in lineup:
		var ally=career.traveler() if expedition.encounter!=null else career.fighter(k)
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
	choice=10 if k==6 else k
	scout=null
	threat.clear()
	hint=""
	sound.play("ok")

func deploy_option(i):
	choice=i
	scout=null
	threat.clear()
	hint=""
	if i<6 or i==10:
		if i==10:i=6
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
		else:hint="Selecione o herói em campo"
		selected=-1
		focus_map=false
	elif i==8:
		if lineup.size()!=(1 if career.elemental else 3):
			hint="Posicione o herói" if career.elemental else "Posicione três ninjas"
			return
		career.party=lineup.keys()
		career.formations[stage]=lineup.duplicate()
		saved=career.save()
		open("select")
		begin()
	elif i==9:leave_setup()

func leave_setup():
	if expedition.encounter!=null:
		expedition.leave_battle(self)
		return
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
	elif scout:deploy_option(10 if scout.kind==6 else scout.kind)
	elif q in ROCK:hint=prop_hint(q)
	elif q in high:hint=height_hint(cursor)
	elif q in zones and career.elemental:place(6,q)
	elif q in zones:
		for k in ([6] if career.elemental else range(7)):
			if not lineup.has(k):
				choice=10 if k==6 else k
				break
		focus_map=false
		hint="Escolha o retrato e depois a posição"

func deploy_rect(i):
	if career.elemental:
		if i==10:return Rect2(42,583,120,122)
		if i in [8,9]:return Rect2(889+(i-8)*216,601,201,82)
		return Rect2(-200,-200,0,0)
	if i<6 or i==10:return Rect2(25+126*(6 if i==10 else i),585,120,122)
	return Rect2(921+201*((i-6)%2),586+63*int((i-6)/2),192,57)

func deploy_pick(p):
	var q=cell_at(p)
	if q in zones and p.distance_to(screen(q))<22:return q
	var nearest=44.0*world.zoom()
	for v in army:
		var gap=p.distance_to(screen(v.p)-Vector2(0,32)*world.zoom())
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
		for i in 11:
			if deploy_rect(i).has_point(p):
				held=i
				return
		var v=unit(deploy_pick(p))
		if v and not v.red:held=10 if v.kind==6 else v.kind
		return
	var id=held
	held=-1
	if dragging:
		dragging=false
		if id in range(6) or id==10:
			if id==10:id=6
			if p.y>=DEPLOY_BAR and id in lineup and not career.elemental:
				selected=id
				deploy_option(7)
			else:place(id,cell_at(p))
		return
	if down.distance_to(p)>24:return
	for i in 11:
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
	elif cmd==6 and career.elemental:deploy_option(10)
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
		else:
			var order=[10,8,9] if career.elemental else [0,1,2,3,4,5,10,6,7,8,9]
			choice=order[posmod(order.find(choice)+(-1 if cmd in [0,2] else 1),order.size())]

func deploy_hud():
	if career.elemental:
		box(24,18,538,62,INK)
		label(46,57,(expedition.NAMES[stage] if expedition.encounter!=null else Career.MAPS[stage])+"    ·    Rival Nv. %d"%enemy_level,22,GOLD)
		box(0,559,1360,161,INK)
		var r=deploy_rect(10)
		draw_rect(r,GOLD if choice==10 else BLUE,false,3)
		ninja(career.fighter(6),r)
		label(197,615,"%s    ·    Nível %d"%[career.title(6),career.level(6)],26,GOLD)
		label(197,664,hint if hint!="" else "Escolha uma casa azul. Start inicia a batalha.",20)
		button(deploy_rect(8),"Iniciar",choice==8)
		button(deploy_rect(9),"Voltar",choice==9)
		if dragging:ninja(career.fighter(6),Rect2(drag_pos-Vector2(52,89),Vector2(104,104)))
		return
	box(27,17,409,75,INK)
	label(47,48,"FORMAÇÃO %d/3     ·     Rival Nv. %d"%[lineup.size(),enemy_level],19,GOLD)
	label(47,79,Career.MAPS[stage],24)
	if scout and scout.red:
		box(940,17,393,125,INK)
		label(959,48,"%s   ·   %d PV   %d MP"%[scout.title,scout.hp,scout.mp],21,RED)
		label(959,82,ARTS[enemy_art(scout)],21)
		label(959,117,"Movimento %d   ·   Alcance %d"%[scout.movement,range_at(scout.p,scout.reach,throws(scout))],19,GOLD)
	elif selected>=0:
		var a=career.fighter(selected)
		box(940,17,393,125,INK)
		label(959,47,"%s · Nv. %d · %d PV · %d MP"%[a.title,a.lv,a.hp,a.mp],19,BLUE)
		label(959,81,"%s   ·   Alcance %d"%[Career.ROLES[selected],a.reach],19)
		label(959,115,ARTS[career.special(selected)],20,GOLD)
	var text=hint
	if text=="":
		text="Arraste ou toque no ninja e na posição   ·   X inspeciona   ·   Start inicia"
		if selected>=0:text="Escolha uma casa azul ou troque com um aliado   ·   X retira   ·   B cancela"
		if scout and scout.red:text="Vermelho indica ameaça   ·   Laranja indica posição inicial ameaçada   ·   B cancela"
	box(0,529,1360,191,INK)
	label(38,559,text,20,GOLD)
	for i in 11:
		var r=deploy_rect(i)
		var p=r.position
		var active=(choice==i and not focus_map) or selected==(6 if i==10 else i)
		if i<6 or i==10:
			if i==10:i=6
			draw_rect(r,Color("593429") if active else Color("213043"))
			draw_rect(r,GOLD if active else (BLUE if i in lineup else Color("536375")),false,3)
			ninja(career.fighter(i),Rect2(p+Vector2(14,1),Vector2(92,92)))
			if i in lineup:draw_circle(p+Vector2(14,15),6,BLUE)
			draw_string(ThemeDB.fallback_font,p+Vector2(0,112),career.title(i),HORIZONTAL_ALIGNMENT_CENTER,120,18)
		else:button(r,DEPLOY_BUTTONS[i-6],active or i==8 and not focus_map and choice<6)
	if dragging and (held in range(6) or held==10):
		ninja(career.fighter(6 if held==10 else held),Rect2(drag_pos-Vector2(52,89),Vector2(104,104)))

func prop_hint(q):
	if q in foundations:return Fields.NAMES[props[q]]+" · 2 × 2 · Cobertura nas laterais"
	return Fields.NAMES[props[q]]+(" · +3 MP ao agir ao lado" if props[q] in [4,6] else " · Proteção contra ataques à distância")

func move_cursor(cmd):
	if mode=="select":threat.clear()
	var dest=cursor+Vector2i(Vector2(DIR[cmd]).rotated(-world.yaw).round())
	if dest in diamonds:cursor=dest

func show_threat(q,enemy):
	threat.clear()
	if enemy.stun:return
	var reachable=reachable_from(q,enemy)
	for cell in depth_order:
		if cell in ROCK:continue
		for origin in reachable:
			if cell in mist and enemy.kind!=4 and distance(cell,origin)>1:continue
			if distance(cell,origin)<=range_at(origin,enemy.reach,throws(enemy)):
				threat.append(cell)
				break
