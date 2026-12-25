extends RefCounted

const HEIGHT=108.0
const ENEMY_ROWS={0:5,1:1,2:9,13:6,14:12,15:14}
const AREA_ROWS={5:8,6:0,11:6,12:13,13:6,15:14,25:7,26:14,28:15}
const SUITS=[preload("res://scarlet.png"),preload("res://copper.png")]
const MAGIC=[preload("res://arcane.png"),preload("res://nature.png"),preload("res://essence.png")]
# Atlas coordinates are anchored at the support foot or midpoint of the stance.
const X=[0,315,625,932,1254]
const Y=[0,321,623,934,1254]
const PIVOT=[
	Vector2(165,304),Vector2(478,304),Vector2(782,304),Vector2(1102,304),
	Vector2(174,600),Vector2(469,608),Vector2(802,595),Vector2(1092,608),
	Vector2(158,922),Vector2(475,922),Vector2(780,922),Vector2(1092,922),
	Vector2(163,1240),Vector2(471,1228),Vector2(784,1236),Vector2(1092,1220)]
const BANDS=[[0,278,540,790,1046,1292,1536],[0,252,503,766,1014,1260,1536],[0,282,559,865,1261]]
const CENTERS=[147,415,668,972,1170,1410,211,390,723,963,1204,1452,157,525,824,1044]
const HORIZONTAL=[121,369,636,899]
const IDS=[6,20,4,16,22,18,11,25,5,8,27,9,12,26,28,3]
const NAMES=["Rasengan","Chidori","Kage Bunshin","Hiraishin","Corte de Vento","Bola de Fogo","Muralha de Terra","Onda de Água","Descarga","Redemoinho","Selo de Invocação","Lâminas de Metal","Gelo Ascendente","Erupção de Lava","Aura Elemental","Cura Elemental"]
const WIDTH=[65,86,112,108,99,106,133,135,124,115,128]
const INFO=[
	"Avance com a esfera de chakra na palma. O impacto atinge o centro e as quatro casas vizinhas.",
	"Ignora cobertura. Na água, +2 de dano e choque (movimento 1, dano recebido +1).",
	"Duas cópias atacam pelos lados. Uma protege contra até 3 de dano direto nesta rodada.",
	"Teleporte para uma casa livre ao lado do alvo. Confira o destino na projeção antes de atacar.",
	"A lâmina atravessa o capim, apaga chamas e dissipa névoa.",
	"Incendeia a casa seca por duas rodadas. As chamas tiram 2 PV ao fim da rodada.",
	"Fere e prende. Eleva a cruz até 3 vezes. Cada nível custa +1 ao subir e dá +1 de alcance a lançamentos.",
	"Apaga fogo e alaga a cruz por duas rodadas. Na água, alcance −1 e vulnerabilidade a raio e gelo.",
	"Eletrifica a água na cruz. +2 de dano e choque (movimento 1, dano recebido +1).",
	"Puxa o rival uma casa em sua direção quando há espaço e prende seus pés.",
	"Invoca um duplo elemental que golpeia, atordoa e interrompe selos sem proteção.",
	"Lâminas cortam um alvo e deixam névoa que dificulta disparos.",
	"Deixa névoa em cruz. Congela água por duas rodadas, imobiliza e causa +2 em submersos.",
	"Abre fissuras em cruz. Terreno seco queima por duas rodadas.",
	"Uma explosão em cruz deixa o guerreiro em guarda.",
	"Recupere 4 PV. Selecione sua própria casa quando estiver ferido."
]
const STEPS=["Comprima o chakra|Avance com a esfera|Libere a rotação","Carregue a palma|Invista|Descarregue o raio","Faça o selo|Cerque o rival|Retorne à guarda","Marque o destino|Atravesse o selo|Ataque de perto","Gire os braços|Solte o corte|Atravesse a defesa","Reúna calor|Lance a chama|Queime o solo","Firme a base|Levante a muralha|Prenda o rival","Erga a água|Conduza a onda|Apague as chamas","Concentre a carga|Mire o centro|Eletrifique a cruz","Reúna o vento|Crie o vórtice|Puxe e imobilize","Abra o selo|Invoque o duplo|Atordoe o rival","Reúna fragmentos|Varra o alvo|Espalhe névoa","Congele a água|Erga o gelo|Cubra a cruz","Toque o solo|Abra a fissura|Queime a área","Concentre os elementos|Expanda a aura|Assuma a guarda","Reúna energia|Envolva o corpo|Restaure os PV"]


static func region(i):
	var col=i%4
	var row=int(i/4)
	return Rect2(X[col],Y[row],X[col+1]-X[col],Y[row+1]-Y[row])

static func sprite(c,feet,i,height,flip=false,second=false):
	var rect=region(i)
	var scale=height/296.0
	c.draw_set_transform(feet,0,Vector2(-1 if flip else 1,1))
	c.draw_texture_rect_region(SUITS[int(second)],Rect2((rect.position-PIVOT[i])*scale,rect.size*scale),rect)
	c.draw_set_transform(Vector2.ZERO)

static func effect_region(row,i):
	var band=BANDS[int(row/6)]
	var top=band[row%6]
	var cuts=[0,254,552,922,1247] if row>=12 else [0,242,492,775,1024]
	return Rect2(cuts[i],top,cuts[i+1]-cuts[i],band[row%6+1]-top)

static func fx(c,row,p,f,width,angle=0.0,mirror=false):
	if f<0 or f>=1:return
	if c.collect_fx:
		c.front_fx.append([row,p,f,width,angle,mirror])
		return
	var stage=clampf((f-0.08)*3.65,0,3)
	var fade=smoothstep(0,0.08,f)*(1-smoothstep(0.78,1,f))
	var ground=row in [3,6,8,9,10,11,13,14]
	var origin=p+Vector2(0,37) if ground else p
	var size=width*1.13*(0.87+0.15*sin(PI*f))/250.0
	if row>=12:size*=0.70
	if row==12:angle-=f*TAU*1.2
	if row==0:angle+=f*TAU*1.6
	if row==1:angle+=floor(f*19)*0.53
	if row==2:origin.y-=f*21
	if row==9:origin.x+=sin(f*TAU*3)*4

	for i in range(int(stage),mini(int(stage)+2,4)):
		var alpha=(1-smoothstep(0.25,0.75,absf(stage-i)))*fade
		if alpha<=0:continue
		var reverse=not mirror if row==7 and i==3 else mirror
		c.draw_set_transform(origin,angle,Vector2(-1 if reverse else 1,1))
		var rect=effect_region(row,i)
		var center=Vector2([136,409,735,1075][i] if row>=12 else HORIZONTAL[i],CENTERS[row])
		var offset=(rect.position-center)*size
		c.draw_texture_rect_region(MAGIC[int(row/6)],Rect2(offset,rect.size*size),rect,Color(Color.WHITE,alpha))
	c.draw_set_transform(Vector2.ZERO)

static func idle(c,v,r):
	var p=r.position+r.size*Vector2(0.5,0.91)
	var h=r.size.y*0.83
	var alt=c.career.outfit==1
	var dir=Vector2(v.look).rotated(c.world.yaw)
	var flip=dir.x-dir.y<0
	var pose=0 if fmod(c.clock,2.4)<1.65 else 1
	if dir.x+dir.y<0 and c.mode not in ["home","studio","train"]:pose=12
	if v.guard:pose=3
	elif c.foe==v and c.phase>=0.6 and c.art!=3:pose=14
	sprite(c,p,pose,h,flip,alt)

static func enemy(c,id,a,b,t,change):
	var row=ENEMY_ROWS[id]
	var d=a.direction_to(b)
	var target=b-Vector2(0,52)
	var start=a-Vector2(0,45)+d*25
	var f=smoothstep(0.28,0.60,t)
	if id==2:
		fx(c,9,b-Vector2(0,37),(t-0.18)/0.82,133)
	else:
		fx(c,row,start.lerp(target,f),(t-0.12)/0.84,116,d.angle())
	if t>=0.6:
		c.front_text.append([b.x-16,maxf(110,b.y-122-60*(t-0.6)),"%+d"%change,c.RED])

static func action(c,u,a,b,t,id,basic,change,moving,preview):
	var alt=c.career.outfit==1
	var d=a.direction_to(b)
	var flip=b.x<a.x
	var f=smoothstep(0.28,0.60,t)
	var hit=clampf((t-0.60)/0.4,0,1)
	var p=a
	var h=HEIGHT
	if moving:
		var jump=c.elevation(u.p)!=c.elevation(c.landing)
		p=a.lerp(b,t)-Vector2(0,sin(t*PI)*(37 if jump else 5))
		var stride=4+int(t*4)%4
		if jump:stride=13 if t<0.84 else 2
		elif t>0.93:stride=2
		sprite(c,p,stride,h,flip,alt)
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
	var pose=8 if t<0.14 else (9 if t<0.32 else 11)
	if basic:pose=2 if t<0.48 else 10
	if close and t>0.29 and t<0.52:pose=4+int(t*22)%4
	elif close and t>=0.52 and t<0.76:pose=10
	if id==4:pose=9
	if id==16:pose=9 if t<0.47 else 10
	if id==28 and t>0.55:pose=3
	if close and t>=0.79 and t<0.94:pose=13
	elif t>=0.79:pose=2
	if t>=0.94:pose=0
	sprite(c,p,pose,h,flip,alt)
	var target=b-Vector2(0,38)
	var hand=p+(Vector2(49,-71) if pose in [10,11] else Vector2(20,-60))*Vector2(-1 if flip else 1,1)
	if not basic and idx>=0:
		match id:
			4:
				for j in 2:
					var start=a+Vector2(80 if j==0 else -80,-5)
					var end=b+Vector2(-62 if j==0 else 62,0)
					var run=smoothstep(0.31+j*0.04,0.6,t)
					var q=start.lerp(end,run)-Vector2(0,sin(run*PI)*(20+j*57))
					if t>0.17 and t<0.69:sprite(c,q,4+int(t*24)%4 if run<0.82 else 10,h,j==1 if run>0.75 else flip,alt)
					fx(c,2,start-Vector2(0,37),(t-0.09)/0.25,112)
					fx(c,2,end-Vector2(0,37),(t-0.62)/0.28,112)
				if t>0.82:sprite(c,a+Vector2(58,-7),3,h,false,alt)
			6,20:fx(c,idx,hand.lerp(target,smoothstep(0.53,0.60,t)),t/0.91,WIDTH[idx],d.angle())
			16:pass
			27:
				var spot=b-d*68
				if t>0.35 and t<0.79:sprite(c,spot,10 if t>0.49 else 9,h,flip,not alt)
				fx(c,10,spot-Vector2(0,39),(t-0.10)/0.81,128)
			11,5,8:fx(c,idx,target,(t-0.23)/0.77,WIDTH[idx])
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
