extends RefCounted

const TOOLS=["Solo","Água","Capim","Lama","Fonte","Elevar","Baixar","Herói","Inimigo","Remover"]
const THEMES=["Outono","Bosque","Arena","Bordos","Santuário"]
const LIMIT=5
var path="user://campos.cfg"
var slot=0
var tool=1
var focus=-1
var history=[]
var data={}
var message=""
var dirty=false
var clear_pending=false
var painting=false
var painted=[]

func blank():
	return {"biome":0,"tiles":{},"levels":{},"hero":Vector2i(1,3),"foes":{Vector2i(5,3):0}}

func save_map():
	var cfg=ConfigFile.new()
	if FileAccess.file_exists(path) and cfg.load(path)!=OK:
		message="Falha ao ler os campos salvos"
		return false
	cfg.set_value("campos",str(slot),data)
	if cfg.save(path)!=OK:
		message="Erro ao salvar. Tente novamente."
		return false
	dirty=false
	message="Campo %d salvo no aparelho"%(slot+1)
	return true

func load_slot(b,index):
	if dirty and not save_map():return
	var cfg=ConfigFile.new()
	slot=index
	data=blank()
	if cfg.load(path)==OK:data=cfg.get_value("campos",str(slot),data)
	history.clear()
	message="Toque ou arraste para pintar"
	enter(b)

func enter(b):
	b.custom=true
	b.solo=-1
	painting=false
	focus=-1
	b.reset_battle()
	b.open("maker")
	b.world.compact=true
	b.camera_step(b.world.yaw)

func terrain(b):
	b.wet.clear()
	b.grass.clear()
	b.mud.clear()
	b.springs.clear()
	var layers=[[],b.wet,b.grass,b.mud,b.springs]
	for q in data.tiles:layers[data.tiles[q]].append(q)

func remember():
	history.append(data.duplicate(true))
	if history.size()>60:history.pop_front()
	dirty=true

func refresh(b):
	b.base_levels=data.levels.duplicate()
	b.high=b.base_levels.keys()
	terrain(b)
	b.camera_step(b.world.yaw)

func paint(b,q):
	clear_pending=false
	if q not in b.diamonds or q in painted:return
	if tool<5 and data.tiles.get(q,0)==tool:return
	if tool==5 and data.levels.get(q,0)>=3:return
	if tool==6 and q not in data.levels:return
	if tool==7 and (q in data.foes or q==data.hero):return
	if tool==8 and (q==data.hero or (q not in data.foes and data.foes.size()>=LIMIT)):
		message="Escolha outra casa · máximo de cinco inimigos"
		return
	if tool==9 and q not in data.foes:
		message="Toque em um inimigo para remover"
		return
	if painted.is_empty():remember()
	painted.append(q)
	b.cursor=q
	message=""
	match tool:
		0:data.tiles.erase(q)
		1,2,3,4:data.tiles[q]=tool
		5:data.levels[q]=data.levels.get(q,0)+1
		6:
			data.levels[q]-=1
			if data.levels[q]==0:data.levels.erase(q)
		7:data.hero=q
		8:
			data.foes[q]=(data.foes.get(q,-1)+1)%6
			message=b.Career.FOES[data.foes[q]]+" · toque de novo para trocar"
		9:data.foes.erase(q)
	if tool>=7:
		enter(b)
		b.cursor=q
	else:refresh(b)

func rect(i):
	if i<10:return Rect2(25+131*i,545,122,101)
	return Rect2(25+(i-10)*188,14,179,61)

func titles():
	return TOOLS+["Campo %d / 3"%(slot+1),THEMES[data.biome],"Desfazer","Limpar?" if clear_pending else "Novo","Salvar *" if dirty else "Salvar","Jogar","Sair"]

func act(b,i):
	painting=false
	if i==13 and not clear_pending and data!=blank():
		clear_pending=true
		message="Selecione Novo de novo para limpar este campo"
		return
	clear_pending=false
	focus=-1
	message=""
	if i<10:
		tool=i
		return
	match i:
		10:load_slot(b,(slot+1)%3)
		11:
			remember()
			data.biome=(data.biome+1)%5
			enter(b)
		12:
			if history.is_empty():
				message="Nada para desfazer"
				return
			data=history.pop_back()
			dirty=true
			enter(b)
		13:
			remember()
			data=blank()
			enter(b)
			message="Novo campo · Desfazer recupera o anterior"
		14:save_map()
		15:
			if data.foes.is_empty():
				message="Posicione pelo menos um inimigo"
				return
			if not save_map():return
			b.world.compact=false
			b.reset_battle()
			b.open("select")
			b.camera_step(b.world.yaw)
		16:
			if dirty and not save_map():return
			b.custom=false
			b.world.compact=false
			b.reset_battle()
			b.open("home")
			b.choice=6

func tap(b,p):
	focus=-1
	painting=false
	for i in 17:
		if rect(i).has_point(p):
			act(b,i)
			return
	painted.clear()
	painting=tool<=6
	paint(b,b.cell_at(p))

func command(b,cmd):
	if cmd==6:
		focus=tool if focus<0 else -1
	elif cmd==5:
		if focus>=0:focus=-1
		else:act(b,16)
	elif cmd==7:act(b,15)
	elif cmd==4:
		if focus>=0:act(b,focus)
		else:
			painted.clear()
			paint(b,b.cursor)
	elif cmd in [0,1,2,3]:
		if focus<0:b.move_cursor(cmd)
		elif cmd>=2:focus=10+mini(6,focus) if focus<10 else focus-10
		else:
			var first=0 if focus<10 else 10
			focus=first+posmod(focus-first+(-1 if cmd==0 else 1),10 if first==0 else 7)
	b.queue_redraw()

func draw(b):
	for q in b.depth_order:
		var p=b.screen(q)
		if q in b.high:b.world.ground(q,b.elevation(q),b.elevation(q))
		b.surface(q,p)
		var poly=b.diamonds[q]
		for i in 4:b.draw_line(poly[i],poly[(i+1)%4],Color("ffe3a87c"),1.5,true)
		if q==b.cursor:
			b.draw_colored_polygon(poly,Color("ffdc784c"))
			for i in 4:b.draw_line(poly[i],poly[(i+1)%4],b.GOLD,3,true)
		if q in data.levels:
			b.draw_circle(p,11,b.INK)
			b.label(p.x-5,p.y+6,str(data.levels[q]),16,b.GOLD)
		var v=b.unit(q)
		if v:
			b.draw_arc(p,21,0,TAU,28,b.RED if v.red else b.BLUE,4,true)
			b.ninja(v,Rect2(p.x-33,p.y-57,66,66))
	var names=titles()
	b.box(0,532,1360,188,b.INK)
	for i in 17:
		var r=rect(i)
		var active=i==tool or i==15
		b.plate(r,active)
		if i==focus:b.draw_rect(r.grow(3),Color.WHITE,false,3)
		var c=r.get_center()
		if i<10:
			var t=c-Vector2(0,13)
			if i==0 or i==1:
				var tex=b.BANKS if i==1 else b.world.TILES
				var size=tex.get_width()/4.0
				b.draw_texture_rect_region(tex,Rect2(t-Vector2(38,20),Vector2(76,40)),Rect2(4,4,size-8,size-8))
			elif i<5:b.draw_texture_rect_region(b.MEADOW,Rect2(t-Vector2(42,27),Vector2(84,54)),Rect2(0,[0,0,0,1,3][i]*256,512,256))
			elif i in [7,8]:b.ninja(b.career.fighter(6) if i==7 else b.career.fighter(0,true),Rect2(t.x-30,t.y-30,60,60))
			else:b.label(t.x-13,t.y+12,{5:"▲",6:"▼",9:"×"}[i],32,b.GOLD)
		b.draw_string(ThemeDB.fallback_font,Vector2(r.position.x,c.y+(36 if i<10 else 7)),names[i],HORIZONTAL_ALIGNMENT_CENTER,r.size.x,19,b.PAPER)
	var info=message
	if info=="":info="Nível %d   ·   Inimigos %d / 5   ·   %s"%[data.levels.get(b.cursor,0),data.foes.size(),TOOLS[tool]]
	b.label(31,692,info,19,b.GOLD)
	b.label(655,692,"X  Ferramentas     A  Aplicar     L1 / R1  Girar     Start  Jogar",19,b.PAPER)
	b.camera_hud()

var saved_maps={}
func catalog():
	saved_maps.clear()
	var cfg=ConfigFile.new()
	if cfg.load(path)!=OK:return
	for i in 3:
		if cfg.has_section_key("campos",str(i)):
			saved_maps[i]=cfg.get_value("campos",str(i))

func arena_rect(i):
	if i==8:return Rect2(65,590,200,74)
	return Rect2(66+i%4*310,116+int(i/4)*222,298,209)

func arenas(b):
	b.box(39,25,1282,671,b.INK)
	b.label(70,85,"Duelo solo   /   Escolha o campo",34,b.GOLD)
	for i in 8:
		var r=arena_rect(i)
		b.plate(r,b.choice==i)
		var m=saved_maps.get(i-5)
		var title=b.Career.MAPS[i] if i<5 else "Meu campo %d"%(i-4)
		var note=""
		if i<5 and i>b.career.clears:note="Bloqueado"
		elif i>=5 and not m:note="Espaço vazio"
		elif m and m.foes.is_empty():note="Falta um inimigo"
		var mid=r.get_center()
		if note=="":
			var biome=i if not m else m.biome
			var water=b.Fields.stream(biome) if not m else []
			for y in range(-1,8):
				for x in range(-1,8):
					var q=Vector2i(x,y)
					if not m and not b.Fields.shape(biome,q):continue
					var tile=m.tiles.get(q,0) if m else int(q in water)
					var col=[Color("b39951"),Color("438999"),Color("72914b"),Color("875032"),Color("b7eff1")][tile]
					if m and q in m.levels:col=col.lightened(0.13*m.levels[q])
					if m and q==m.hero:col=b.PAPER
					if m and q==m.foes.keys()[0]:col=b.RED
					var p=mid+Vector2((x-y)*12,(x+y-6)*6-4)
					b.draw_colored_polygon([p+Vector2(-12,0),p+Vector2(0,-6),p+Vector2(12,0),p+Vector2(0,6)],col)
			note=THEMES[biome]
		b.draw_string(ThemeDB.fallback_font,Vector2(r.position.x,r.position.y+31),title,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,21,b.PAPER)
		b.draw_string(ThemeDB.fallback_font,Vector2(r.position.x,r.end.y-18),note,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,19,b.GOLD)
	b.button(arena_rect(8),"Voltar",b.choice==8)
	b.label(300,636,b.hint if b.hint!="" else "Duelo 1 × 1   ·   Os campos salvos usam a primeira posição inimiga.",20,b.PAPER)
