extends RefCounted

const HEIGHT=116.0
const ENEMY_ROWS={0:5,1:1,2:9,13:6,14:12,15:14}
const AREA_ROWS={5:8,6:0,11:6,12:13,13:6,15:14,25:7,26:14,28:15}
const SUITS=[preload("res://scarlet.png"),preload("res://copper.png")]
const MAGIC=[preload("res://arcane.png"),preload("res://nature.png"),preload("res://essence.png"),preload("res://veil.png")]
const FOES=[preload("res://enemy.png"),preload("res://foe1.png"),preload("res://foe2.png"),preload("res://foe3.png"),preload("res://foe4.png"),preload("res://foe5.png")]
const PALETTE=[Color(1.45,1.18,0.55),Color(0.52,1.42,1.12),Color(1.4,1.05,0.66),Color(1.65,0.6,0.58),Color(0.79,1.32,1.8),
 Color(0.60,1.14,1.32),Color(1.21,0.95,0.66),Color(0.72,0.82,1.17),
 Color(1.48,1.11,0.45),Color(0.41,1.21,1.15),Color(1.4,1.08,0.72),Color(1.4,0.48,0.55),Color(0.65,0.87,1.19)]
static func tint(enemy):
	return PALETTE[enemy-6] if enemy>=6 else Color.WHITE

const RECTS=preload("res://frames.gd").RECTS
const STANCE=[1.0,0.94,0.92,0.89,0.85,0.81,0.85,0.81,0.91,0.94,0.89,0.93,1.0,0.86,0.89,0.34]
const IDS=[6,20,4,16,11,3]
const NAMES=["Rasengan","Chidori","Kage Bunshin","Hiraishin","Muralha de Terra","Cura Elemental"]
const WIDTH=[65,86,112,108,99,106,133,135,124,115,128]
const INFO=[
	"Até 4 casas à frente ou atrás. Empurra um rival até três casas. Para diante de outro ninja ou na borda.",
	"Até 4 casas à frente ou atrás. Paralisa o inimigo por um turno. Na água, causa +2 de dano e choque.",
	"Escolha uma casa livre. O clone herda seus efeitos e técnicas, age no seu time e desaparece ao sofrer um golpe. Só uma cópia ativa.",
	"Teleporte para uma casa livre ao lado do alvo. Confira o destino na projeção antes de atacar.",
	"Eleva três casas em linha até os níveis 1, 2 e 3. Fere e prende os inimigos nos degraus. Mire na base da escada.",
	"Recupere 4 PV. Selecione sua própria casa quando estiver ferido."
]
const STEPS=["Comprima o chakra|Avance com a esfera|Empurre o alvo","Carregue a palma|Invista em linha reta|Paralise o alvo","Faça o selo|Crie uma cópia|Controle o clone","Marque o destino|Atravesse o selo|Ataque de perto","Firme a base|Erga os degraus|Prenda o rival","Reúna energia|Envolva o corpo|Restaure os PV"]

static func region(i,sheet=0):
	return RECTS[sheet][i]

const Worn=preload("res://worn.gd")
static func sprite(c,feet,i,height,flip=false,second=false,enemy=-1,opacity=1.0,rest_time=null,strike=false):
	if "atmosphere" in c:c.atmosphere.body(feet,height)
	var skin=enemy
	if skin>=14:
		height*=1.18
		if i!=15:
			var top=feet-Vector2(0,height*STANCE[i]+11)
			c.draw_colored_polygon([top+Vector2(-11,-7),top+Vector2(-5,-2),top+Vector2(0,-11),top+Vector2(5,-2),top+Vector2(11,-7),top+Vector2(8,3),top+Vector2(-8,3)],Color(c.GOLD,opacity))
	if enemy>=6:enemy=preload("res://career.gd").REGION_ROLE[enemy-6]
	var sheet=enemy+2 if enemy>=0 else int(second)
	var texture=(FOES[enemy] if enemy>=0 else SUITS[sheet])
	var rect=region(i,sheet)
	var scale=height*STANCE[i]/rect.size.y
	if i==15:scale=height/rect.size.x
	var size=rect.size*scale
	var anchor=Vector2(preload("res://frames.gd").PIVOTS[sheet][i],0.96)
	if i==15:anchor.y=0.69
	c.draw_set_transform(feet.round(),0,Vector2(-1 if flip else 1,1))
	if rest_time!=null and height>=85:
		rest_mesh(c,texture,rect,size,anchor,rest_time,skin)
	else:
		c.draw_texture_rect_region(crisp(texture),Rect2(-size*anchor,size),rect,Color(tint(skin),opacity))
	if skin<0:
		var breath=sin(rest_time*TAU/4.5)*0.005 if rest_time!=null and height>=85 else 0.0
		Worn.new().draw(c,feet,rect,size,anchor,flip,sheet,i,opacity,breath,strike)
	c.draw_set_transform(Vector2.ZERO)

# The bottom two rows remain fixed. Only the outer edge of Ren's scarf
# receives the extra breeze, keeping the head and hands together.
const ROWS=[0.0,0.24,0.42,0.66,1.0]
const COLS=[0.0,0.34,1.0]
# Isolate pixel sprites from the smooth filter used by shop and inventory UI.
static var pixel_textures={}
static func crisp(texture):
	if texture not in pixel_textures:
		var pixel=CanvasTexture.new()
		pixel.diffuse_texture=texture
		pixel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		pixel.texture_repeat=CanvasItem.TEXTURE_REPEAT_DISABLED
		pixel_textures[texture]=pixel
	return pixel_textures[texture]

static var triangles=PackedInt32Array()

static func rest_offset(uv,t,enemy):
	var breath=sin(t*TAU/4.5)*0.005
	var cloth=0.0
	if enemy<0 and uv.x==0.0 and uv.y<0.42:
		cloth=0.012*sin(t*TAU/3.6+uv.y)
	return Vector2(cloth*0.4,cloth+breath*(1.0-smoothstep(0.24,0.66,uv.y)))

static func rest_mesh(c,texture,rect,size,anchor,t,enemy):
	if triangles.is_empty():
		for row in ROWS.size()-1:
			for col in COLS.size()-1:
				var k=row*3+col
				triangles.append_array([k,k+1,k+3,k+1,k+4,k+3])
	var points=PackedVector2Array()
	var coords=PackedVector2Array()
	for y in ROWS:
		for x in COLS:
			var uv=Vector2(x,y)
			points.append((uv-anchor)*size+rest_offset(uv,t,enemy)*size.y)
			coords.append((rect.position+uv*rect.size)/texture.get_size())
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),triangles,points,PackedColorArray([tint(enemy)]),coords,PackedInt32Array(),PackedFloat32Array(),crisp(texture).get_rid())

# Technique IDs are independent from the art order in the four particle atlases.
const STRIPS=[0,1,2,3,8,4,5,9,10,11,12,6,13,14,7,15]

static func portrait(c,v,center,side):
	var skin=v.get("skin",v.kind) if v.red else -1
	var actor=skin if skin<6 else preload("res://career.gd").REGION_ROLE[skin-6]
	var sheet=actor+2 if actor>=0 else c.career.outfit
	var frame=region(0,sheet)
	var width=minf(frame.size.x,frame.size.y*0.4)
	var left=clampf(frame.size.x*0.54-width*0.5,0,frame.size.x-width)
	var source=Rect2(frame.position+Vector2(left,0),Vector2.ONE*width)
	c.draw_texture_rect_region(WALK[sheet],Rect2(center-Vector2.ONE*side/2,Vector2.ONE*side),source,tint(skin))

# Fade the outermost texels of the luminous sprites into the battlefield.
const EDGE=[0.0,0.09,0.91,1.0]
static var fx_indices=PackedInt32Array()
static func particle(c,row,i,size,alpha,ground):
	var rect=effect_region(row,i)
	var texture=MAGIC[int(STRIPS[row]/4)]
	if fx_indices.is_empty():
		for y in 3:
			for x in 3:
				var k=y*4+x
				fx_indices.append_array([k,k+1,k+4,k+1,k+5,k+4])
	var points=PackedVector2Array()
	var colors=PackedColorArray()
	var coords=PackedVector2Array()
	var anchor=Vector2(0.5,0.92 if ground else 0.5)
	for y in 4:
		for x in 4:
			var uv=Vector2(EDGE[x],EDGE[y])
			points.append((uv-anchor)*rect.size*size)
			colors.append(Color(Color.WHITE,alpha if x in [1,2] and y in [1,2] else 0))
			coords.append((rect.position+uv*rect.size)/texture.get_size())
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),fx_indices,points,colors,coords,PackedInt32Array(),PackedFloat32Array(),texture.get_rid())

static func effect_region(row,i):
	var strip=STRIPS[row]
	return RECTS[8+int(strip/4)][strip%4*4+i]

static func fx(c,row,p,f,width,angle=0.0,mirror=false):
	if f<0 or f>=1:return
	if c.collect_fx:
		c.front_fx.append([row,p,f,width,angle,mirror])
		return
	var stage=clampf((f-0.05)*3.44,0,3)
	var fade=smoothstep(0,0.08,f)*(1-smoothstep(0.78,1,f))
	var ground=row in [3,6,8,9,10,11,13,14]
	var origin=p+Vector2(0,37) if ground else p
	var span=1.0
	for frame in 4:
		var bounds=effect_region(row,frame).size
		span=maxf(span,maxf(bounds.x,bounds.y))
	var size=width*(0.87+0.15*sin(PI*f))/span
	if row>=12:size*=0.88
	if row==12:angle-=f*TAU*1.2
	if row==0:angle+=f*TAU*1.6
	if row==1:angle+=floor(f*19)*0.53
	if row==2:origin.y-=f*21
	if row==9:origin.x+=sin(f*TAU*3)*4

	if row in [0,1,3,5,11]:
		var glow={0:"57caff",1:"ac8aff",3:"ffbf59",5:"ff782b",11:"96df79"}[row]
		var point=origin if ground else origin+Vector2(0,49)
		c.draw_set_transform(point,0,Vector2(1,0.39))
		for ring in 6:
			c.draw_circle(Vector2.ZERO,width*(0.24+ring*0.11),Color(glow,0.058*fade))
		c.draw_set_transform(Vector2.ZERO)

	for i in range(int(stage),mini(int(stage)+2,4)):
		var alpha=(1-smoothstep(0.25,0.75,absf(stage-i)))*fade
		if alpha<=0:continue
		c.draw_set_transform(origin,angle,Vector2(-1 if mirror else 1,1))
		particle(c,row,i,size,alpha,ground)
	c.draw_set_transform(Vector2.ZERO)

static func idle(c,v,r):
	var p=r.position+r.size*Vector2(0.5,0.91)
	var h=r.size.y*0.83
	var alt=c.career.outfit==1
	var dir=Vector2(v.look).rotated(0.0 if c.mode in c.PAGES else c.world.yaw)
	var flip=dir.x-dir.y<0
	var pose=0
	if dir.x+dir.y<0 and c.mode not in ["home","studio","train","book","arenas","duel"]:pose=12
	if v.guard:pose=3
	elif c.foe==v and c.phase>=0.6 and c.art!=3:pose=14
	var time=c.clock+v.kind*0.73+(1.4 if v.get("clone",false) else 0.0)
	sprite(c,p,pose,h,flip,alt,v.get("skin",v.kind) if v.red else -1,1.0,time if pose in [0,12] else null)

static func enemy(c,id,a,b,t,change):
	var row=ENEMY_ROWS[id]
	var d=a.direction_to(b)
	var target=b-Vector2(0,52)
	var start=a-Vector2(0,45)+d*25
	var f=smoothstep(0.28,0.60,t)
	if row in [6,9,14]:
		fx(c,row,b-Vector2(0,37),(t-0.18)/0.82,141)
	else:
		fx(c,row,start.lerp(target,f),(t-0.12)/0.84,116,d.angle())
	if t>=0.6:
		c.front_text.append([b.x-16,maxf(110,b.y-122-60*(t-0.6)),"%+d"%change,c.RED])

const WALK=SUITS+FOES

# Start and finish in the passing pose. Each contact lasts a quarter tile.
static func walk_frame(t):
	return (1+floori(t*4.0+0.5))%4

static func walk(c,u,a,b,t):
	var z=c.world.zoom()
	var feet=a.lerp(b,t)
	c.draw_set_transform(feet,0,Vector2(1,0.38)*z)
	c.draw_circle(Vector2.ZERO,30,Color("21161272"))
	c.draw_set_transform(Vector2.ZERO)
	var flip=b.x<a.x
	var alt=c.career.outfit==1
	var enemy=u.get("skin",u.kind) if u.red else -1
	var rise=c.elevation(c.landing)-c.elevation(u.p)
	if rise!=0 and t>0.12 and t<0.88:
		feet.y-=sin((t-0.12)*PI/0.76)*minf(27,12+absf(rise)*0.30)*z
		sprite(c,feet,13,HEIGHT*z,flip,alt,enemy)
		return
	walk_sprite(c,feet,t,flip,alt,enemy,z)

static func walk_sprite(c,feet,t,flip,alt,enemy,z):
	var skin=enemy
	if enemy>=6:enemy=preload("res://career.gd").REGION_ROLE[enemy-6]
	var actor=enemy+2 if enemy>=0 else int(alt)
	var frame=walk_frame(t)
	var texture=WALK[actor]
	var rect=region(4+frame,actor)
	var size=rect.size*(HEIGHT*0.98*z*(1.18 if skin>=14 else 1.0)/rect.size.y)
	var pivot=preload("res://frames.gd").PIVOTS[actor][4+frame]
	if "atmosphere" in c:c.atmosphere.body(feet,HEIGHT*z)
	feet.y-=1.6*z*pow(cos(t*TAU),2)
	c.draw_set_transform(feet.round(),0,Vector2(-1 if flip else 1,1))
	c.draw_texture_rect_region(crisp(texture),Rect2(-size*Vector2(pivot,0.96),size),rect,tint(skin))
	if skin<0:Worn.new().draw(c,feet,rect,size,Vector2(pivot,0.96),flip,actor,4+frame,1.0)
	c.draw_set_transform(Vector2.ZERO)

static func action(c,u,a,b,t,id,basic,change,moving,preview):
	var alt=c.career.outfit==1
	var d=a.direction_to(b)
	var flip=b.x<a.x
	var f=smoothstep(0.28,0.60,t)
	var hit=clampf((t-0.60)/0.4,0,1)
	var p=a
	var h=HEIGHT*(1.0 if preview else c.world.zoom())
	if moving:
		walk(c,u,a,b,t)
		return
	var idx=IDS.find(id)
	var close=basic or id in [6,20]
	if close:p=a.lerp(b-d*61,f-smoothstep(0.69,0.99,t))
	if id==16 and not basic:
		var dest=b+Vector2(80,0) if preview else c.screen(c.blink_cell(u,c.foe) if t<0.6 else u.p)
		fx(c,3,a-Vector2(0,40),(t-0.07)/0.52,106)
		fx(c,3,dest-Vector2(0,40),(t-0.27)/0.62,106)
		if t>=0.47:
			p=dest
			flip=b.x<p.x
	var pose=8 if t<0.16 else (9 if t<0.35 else 11)
	if basic:pose=2 if t<0.48 else 10
	if close and t>0.29 and t<0.52:pose=4+int(t*22)%4
	elif close and t>=0.52 and t<0.76:pose=10
	if id==4:pose=9 if t<0.56 else 11
	if id==16:pose=9 if t<0.47 else 10
	if id==28 and t>0.55:pose=3
	if close and t>=0.79 and t<0.94:pose=13
	elif t>=0.79:pose=2
	if t>=0.94:pose=0
	sprite(c,p,pose,h,flip,alt,-1,1.0,null,basic)
	var target=b-Vector2(0,38)
	var hand=p+(Vector2(45,-77) if pose in [10,11] else Vector2(20,-66))*Vector2(-1 if flip else 1,1)
	if not basic and idx>=0:
		match id:
			4:
				fx(c,2,target,(t-0.17)/0.78,128)
				if preview and t>0.5:sprite(c,b,0,h,flip,alt)
			11:
				var steps=[b,b+Vector2(74,0),b+Vector2(148,0)] if preview else c.stair_cells(c.foe.p).map(c.screen)
				for j in steps.size():
					var pos=steps[j]
					if preview:
						var rise=22*(j+1)*smoothstep(0.24+j*0.08,0.63+j*0.08,t)
						c.box(pos.x-36,pos.y-rise,72,rise,Color("976342"))
						pos.y-=rise
					fx(c,6,pos-Vector2(0,37),(t-0.19-0.08*j)/0.62,96)
			6,20:
				var core=hand.lerp(target,smoothstep(0.53,0.60,t))
				fx(c,idx,core,t/0.94,WIDTH[idx]*(1.0+0.27*hit),d.angle())
				if t>=0.55:fx(c,4,target,(t-0.55)/0.39,101,d.angle(),flip)
			16:pass
			27:
				var spot=b-d*68
				if t>0.35 and t<0.79:sprite(c,spot,10 if t>0.49 else 9,h,flip,not alt)
				fx(c,10,spot-Vector2(0,39),(t-0.10)/0.81,128)
			5,8:fx(c,idx,target,(t-0.23)/0.77,WIDTH[idx])
			22,18,25:fx(c,idx,hand.lerp(target,f),(t-0.21)/0.74,WIDTH[idx],d.angle() if id!=25 else 0.0,flip and id==25)
			9:fx(c,12,hand.lerp(target,f),(t-0.18)/0.74,103,d.angle())
			12:fx(c,13,target,(t-0.23)/0.77,134)
			26:fx(c,14,target,(t-0.21)/0.75,135)
			28:fx(c,15,p-Vector2(0,52),(t-0.20)/0.78,151)
			3:fx(c,11,target,(t-0.20)/0.78,119)
	if t>=0.6 and change!=0:
		var y=maxf(40,target.y-78-hit*29)
		var color=c.BLUE if id==3 else c.GOLD
		if preview:
			c.label(target.x-16,y+2,"%+d"%change,30,Color.BLACK)
			c.label(target.x-18,y,"%+d"%change,30,color)
		else:c.front_text.append([target.x-18,maxf(110,y),"%+d"%change,color])
