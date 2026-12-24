extends RefCounted

const BENDER=preload("res://bender.png")
const WARRIOR=preload("res://warrior.png")
const VFX=preload("res://jutsus.png")
# Actual cell boundaries in the three supplied atlases. The art is not a uniform grid.
const BY=[1,75,139,201,267,329,389,447,511,568,624,678,733,784,835,890,945,1016]
const WY=[4,69,133,195,280,334,392,443,495,545,592,640,688,733,778,825,873,952,1010]
const WX=[46,134,220,308,396,483,570,657,740,818,898,976,1060,1140,1226,1314,1400,1486]
const FY=[151,224,303,382,463,534,603,679,756,829,910,1001]
const FX=[235,306,381,459,539,618,698,779,859,939,1019,1098,1176,1254,1333,1412,1489]
const IDS=[6,20,4,16,22,18,11,25,5,8,27,9,12,26,28,3]
const NAMES=["Rasengan","Chidori","Kage Bunshin","Hiraishin","Corte de Vento","Bola de Fogo","Muralha de Terra","Onda de Água","Descarga","Redemoinho","Selo de Invocação","Lâminas de Metal","Gelo Ascendente","Erupção de Lava","Aura Elemental","Cura Elemental"]
const ROWS=[11,14,4,5,11,10,9,8,14,11,16,12,13,15,16,16]
const WIDTH=[65,86,112,108,99,106,133,135,124,115,128]
const INFO=[
	"Avance com a esfera de chakra na palma. O impacto atinge o centro e as quatro casas vizinhas.",
	"Invista com eletricidade na mão. Ignora cobertura e causa +2 de dano na água.",
	"Duas cópias atacam pelos lados. Uma protege contra até 3 de dano direto nesta rodada.",
	"Teleporte para uma casa livre ao lado do alvo. Confira o destino na projeção antes de atacar.",
	"A lâmina de ar atravessa a cobertura do capim.",
	"Incendeia a casa seca por duas rodadas. As chamas tiram 2 PV ao fim da rodada.",
	"Ergue pedras em cruz e prende inimigos. O efeito dura mais perto do capim.",
	"Uma onda atinge a cruz e apaga chamas nas casas dos inimigos atingidos.",
	"Descarga em cruz. Cada alvo na água recebe +2 de dano.",
	"Puxa o rival uma casa em sua direção quando há espaço e prende seus pés.",
	"Invoca um duplo elemental que golpeia, atordoa e interrompe selos sem proteção.",
	"Lâminas cortam um alvo e deixam névoa que dificulta disparos.",
	"Espinhos de gelo atingem em cruz e deixam névoa.",
	"Abre fissuras em cruz. Terreno seco queima por duas rodadas.",
	"Uma explosão em cruz deixa o guerreiro em guarda.",
	"Recupere 4 PV. Selecione sua própria casa quando estiver ferido."
]
const STEPS=["Comprima o chakra|Avance com a esfera|Libere a rotação","Carregue a palma|Invista|Descarregue o raio","Faça o selo|Cerque o rival|Retorne à guarda","Marque o destino|Atravesse o selo|Ataque de perto","Gire os braços|Solte o corte|Atravesse a defesa","Reúna calor|Lance a chama|Queime o solo","Firme a base|Levante a muralha|Prenda o rival","Erga a água|Conduza a onda|Apague as chamas","Concentre a carga|Mire o centro|Eletrifique a cruz","Reúna o vento|Crie o vórtice|Puxe e imobilize","Abra o selo|Invoque o duplo|Atordoe o rival","Reúna fragmentos|Varra o alvo|Espalhe névoa","Congele a água|Erga o gelo|Cubra a cruz","Toque o solo|Abra a fissura|Queime a área","Concentre os elementos|Expanda a aura|Assuma a guarda","Reúna energia|Envolva o corpo|Restaure os PV"]

# Soft coverage at atlas seams removes the neighboring glow without filtering
# the pixel art. Cache by source region, independent of draw scale and camera.
static func frame(c,tex,region):
	var key=Vector3i(region.position.x,region.position.y,0 if tex==BENDER else (1 if tex==WARRIOR else 2))
	if c.cells_cache.has(key):return c.cells_cache[key]
	if not c.source_cache.has(tex):c.source_cache[tex]=tex.get_image()
	var cell=c.source_cache[tex].get_region(region)
	var w=cell.get_width()
	var h=cell.get_height()
	var feather=7.0 if tex==VFX else 3.0
	for y in h:
		for x in w:
			var pixel=cell.get_pixel(x,y)
			var edge=mini(mini(x,w-x-1),mini(y,h-y-1))
			pixel.a*=smoothstep(0.11,0.43,pixel.a) * smoothstep(0.0,feather,float(edge))
			cell.set_pixel(x,y,pixel)
	var result=ImageTexture.create_from_image(cell)
	c.cells_cache[key]=result
	return result

static func sprite(c,feet,row,col,height,flip=false,second=false):
	var alt=second or row==17
	var ys=WY if alt else BY
	var i=clampi(col,0,17 if alt else 15)
	var x=WX[i] if alt else roundi(60+93.25*i)
	var half=38 if alt else 45
	var h=ys[row+1]-ys[row]
	var scale=height/(h-7.0)
	if row==17:scale=height/54.0
	if alt and row==16:scale=height/52.0
	var size=Vector2(half*2,h)*scale
	c.draw_set_transform(feet,0,Vector2(-1 if flip else 1,1))
	c.draw_texture_rect(frame(c,WARRIOR if alt else BENDER,Rect2i(x-half,ys[row],half*2,h)),Rect2(Vector2(-size.x*0.5,-size.y+3*scale),size),false)
	c.draw_set_transform(Vector2.ZERO)

static func fx(c,row,p,f,width,angle=0.0,mirror=false):
	if f<0 or f>=1:return
	var i=mini(16,int(f*17))
	var h=FY[row+1]-FY[row]-3
	var half=33 if i<2 else 38
	var size=Vector2(half*2,h)*width/78.0
	c.draw_set_transform(p,angle,Vector2(-1 if mirror else 1,1))
	c.draw_texture_rect(frame(c,VFX,Rect2i(FX[i]-half,FY[row]+2,half*2,h)),Rect2(-size/2,size),false)
	c.draw_set_transform(Vector2.ZERO)

static func idle(c,v,r):
	var p=r.position+r.size*Vector2(0.5,0.91)
	var h=r.size.y*0.83
	var alt=c.career.outfit==1
	var dir=Vector2(v.look).rotated(c.world.yaw)
	var front=dir.x+dir.y>0
	var flip=dir.x-dir.y<0
	var col=(2 if front else 6) if alt else (4 if front else 12)
	if c.mode in ["home","studio","train"]:col=1 if alt else 6
	if v.guard:sprite(c,p,4,3,h,flip,alt)
	elif c.foe==v and c.phase>=0.6 and c.art!=3:sprite(c,p,6,int((c.phase-0.6)*36),h*0.8,flip,alt)
	else:sprite(c,p,0 if fmod(c.clock,2.4)<1.7 else 1,col,h,flip,alt)

static func action(c,u,a,b,t,id,basic,change,moving,preview):
	var alt=c.career.outfit==1
	var d=a.direction_to(b)
	var flip=b.x<a.x
	var f=smoothstep(0.28,0.60,t)
	var hit=clampf((t-0.60)/0.4,0,1)
	var p=a
	var h=80.0
	if moving:
		var jump=c.elevation(u.p)!=c.elevation(c.landing)
		p=a.lerp(b,t)-Vector2(0,sin(t*PI)*(37 if jump else 5))
		var row=3 if jump else (6 if t>0.83 else (5 if t<0.15 else 2))
		var stride=2+int(t*6)%5
		if d.y<0 and alt:stride=6+int(t*3)
		elif d.y<0 and row==3:stride=1+int(t*3)
		sprite(c,p,row,stride,h if row!=6 else 61,flip,alt)
		return
	var idx=IDS.find(id)
	var close=basic or id in [6,20]
	if close:p=a.lerp(b-d*48,f-smoothstep(0.69,0.99,t))
	if id==16 and not basic:
		var dest=b+Vector2(80,0) if preview else c.screen(c.blink_cell(u,c.foe) if t<0.6 else u.p)
		fx(c,3,a-Vector2(0,40),(t-0.07)/0.52,106)
		fx(c,3,dest-Vector2(0,40),(t-0.27)/0.62,106)
		if t>=0.47:
			p=dest
			flip=b.x<p.x
	var row=7 if basic or idx<0 else ROWS[idx]
	var col=int(t*(18 if alt else 16))
	# Directional poses and effect phases share the horizontal axis.
	if row in [4,5,7]:col=2+int(t*6)%5
	if row==4 and t>0.38:row=5
	if close and t>0.29 and t<0.52:
		row=2
		col=2+int(t*22)%5
	elif close and t>=0.52 and t<0.75:
		row=7
		col=3+int((t-0.52)*20)
	if t>=0.93:
		row=0
		col=2 if alt else 4
	sprite(c,p,row,col,h,flip,alt)
	var target=b-Vector2(0,38)
	var hand=p+Vector2(-29 if flip else 29,-39)
	if not basic and idx>=0:
		match id:
			4:
				for j in 2:
					var start=a+Vector2(70 if j==0 else -70,-5)
					var end=b+Vector2(-51 if j==0 else 51,0)
					var run=smoothstep(0.31+j*0.04,0.6,t)
					var q=start.lerp(end,run)-Vector2(0,sin(run*PI)*(20+j*57))
					if t>0.17 and t<0.69:sprite(c,q,2 if run<0.82 else 7,2+int(t*24)%5,h,j==1 if run>0.75 else flip,alt)
					fx(c,2,start-Vector2(0,37),(t-0.09)/0.25,112)
					fx(c,2,end-Vector2(0,37),(t-0.62)/0.28,112)
				if t>0.82:sprite(c,a+Vector2(47,-7),4,3,h,false,alt)
			6,20:fx(c,idx,hand.lerp(target,smoothstep(0.53,0.60,t)),t/0.91,WIDTH[idx],d.angle())
			16:pass
			27:
				var spot=b-d*59
				if t>0.35 and t<0.79:sprite(c,spot,7,int(t*11),78,flip,not alt)
				fx(c,10,spot-Vector2(0,39),(t-0.10)/0.81,128)
			11,5,8:fx(c,idx,target,(t-0.23)/0.77,WIDTH[idx])
			22,18,25:fx(c,idx,hand.lerp(target,f),(t-0.21)/0.74,WIDTH[idx],d.angle() if id!=25 else 0.0,flip and id==25)
			9:fx(c,4,hand.lerp(target,f),(t-0.18)/0.74,103,d.angle())
			12:fx(c,7,target,(t-0.23)/0.77,134)
			26:fx(c,5,target,(t-0.21)/0.75,135,-PI/2)
			28,3:fx(c,10,hand.lerp(target,f),(t-0.20)/0.78,119)
	if t>=0.6 and change!=0:
		var y=maxf(40,target.y-54-hit*29)
		c.label(target.x-16,y+2,"%+d"%change,30,Color.BLACK)
		c.label(target.x-18,y,"%+d"%change,30,c.BLUE if id==3 else c.GOLD)
