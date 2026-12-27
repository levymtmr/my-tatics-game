extends RefCounted

const BASIC=[0,1,2,3,7,8,9,17,18,19,20,21,22,23]
const ADVANCED=[4,5,6,10,11,12,16,24,25,26,27,28,29]
const DETAILS=[
	"Golpe de fogo. Em terra seca, deixa chamas que tiram 2 PV no fim de duas rodadas.",
	"Disparo elétrico. Água concede +2 de dano. A marca aumenta em 1 o dano recebido.",
	"Possui um rival na próxima ação. Ele ataca outro rubro ao alcance ou perde a ação. Seu corpo sofre +2 de dano.",
	"Recupera PV de um aliado ferido, inclusive do próprio conjurador.",
	"Duas cópias atacam pelos flancos. Uma volta à guarda e absorve até 3 de dano do próximo golpe direto nesta rodada.",
	"Raios atingem o alvo e as quatro casas vizinhas. Em água, o dano elétrico aumenta em 2.",
	"O ninja comprime chakra em rotação na palma, avança e atinge o alvo e as quatro casas vizinhas. Depois, volta à posição inicial.",
	"Drena até 3 MP e empurra uma casa. Colidir ou cair na lama causa +2 de dano e atordoa.",
	"Imobiliza o alvo sem impedir ataques. Perto do capim, dura uma rodada adicional.",
	"Agulhas formam névoa. A casa bloqueia a mira distante de quem não tem percepção especial.",
	"Drena até 3 MP e empurra. O esforço reduz o deslocamento do usuário na próxima rodada.",
	"Prende inimigos em cruz. Perto do capim, a prisão dura uma rodada adicional.",
	"Névoa de gelo em cruz sobre os adversários atingidos. Dificulta ataques à distância.",
	"O Touro prepara um impacto em cruz. Saia da área ou interrompa os selos.",
	"O Corvo lança lâminas e interrompe selos. O Guardião pode aprender ao sobreviver e vencer.",
	"A Imperatriz prepara uma explosão em cruz. Um aliado em guarda pode proteger a canalização.",
	"Marca o chão com um selo dourado e avança instantaneamente para uma casa livre junto ao alvo. A seta mostra o destino.",
	"Serpentes prendem o alvo e drenam até 2 MP. O usuário recupera os MP drenados.",
	"A esfera de fogo queima o alvo. Chamas em terra seca retiram 2 PV ao fim de duas rodadas.",
	"Uma prisão líquida impede o deslocamento do alvo na próxima fase. Ele ainda pode atacar.",
	"A investida elétrica ignora cobertura e ganha 2 de dano se o alvo estiver no rio.",
	"A sombra impede deslocamento por uma fase e interrompe selos sem proteção.",
	"O disco atravessa a cobertura do capim e não sofre a redução de dano à distância.",
	"O enxame transfere até 4 MP do alvo para o usuário, respeitando o limite de chakra.",
	"Raízes ferem e imobilizam inimigos no centro e nas quatro casas vizinhas.",
	"A onda atinge em cruz e apaga as chamas nas casas dos inimigos atingidos.",
	"Brasas atingem em cruz. Cada adversário atingido em terra seca deixa chamas na casa.",
	"O rival perde a próxima ação. A ilusão também interrompe selos desprotegidos.",
	"O giro atinge uma cruz e prepara um revide frontal. O usuário deve sobreviver ao golpe para revidar.",
	"Marca o alvo para receber +1 de dano até a rodada seguinte. O rio aumenta o golpe elétrico em 2."
]
const SOURCE=["Guardião","Arqueira ou cópia","Oráculo ou cópia","Oráculo","Guardião ou dojo","Arqueira","Oráculo ou dojo","Naraí","Zahir","Yuna","Naraí","Zahir","Yuna","Exclusivo do Touro","Guardião por cópia","Exclusivo da Imperatriz","Ninja autoral","Ninja autoral"]
const FIELDS=["Nome · toque para escrever","Penteado","Cor do cabelo","Pele","Jutsu base","Jutsu avançado","Traje e equipamento","Estilo do traje","Cor do traje","Faixa ou gola","Calça","Acabamentos"]
const SLOTS=[0,1,2,4,5,6,7,11,3,8,9,10]
const DYES=["Oceano","Carmim","Ametista","Musgo","Carvão","Âmbar","Marfim","Turquesa","Noite","Ouro"]
const OPTIONS=[preload("res://career.gd").ALIASES,["Coque alto","Presa alta","Curto","Cachos","Turbante","Longo"],["Ônix","Mogno","Neve","Índigo","Cobre","Petróleo","Rosa","Mel","Preto"],DYES,["Dourada","Bronze","Ébano","Marfim"],BASIC,ADVANCED,["Guarda da lâmina","Batedor do arco","Manto do oráculo","Lutador do sol","Véu do deserto","Quimono de gelo"],DYES,DYES,DYES,["Lisa","Listras","Losangos","Pontos","Mangas de contraste","Faixa diagonal"]]
const Avatar=preload("res://avatar.gd")

static func turn_slot(c,row,step):
	var index=SLOTS[row]
	var values=OPTIONS[index]
	if index==0:c.draft_name=""
	if index in [5,6]:c.draft[index]=values[posmod(values.find(c.draft[index])+step,values.size())]
	else:c.draft[index]=posmod(c.draft[index]+step,values.size())
	c.hint=""

static func rect(page,i):
	if page=="studio":
		if i<12:return Rect2(469+int(i/6)*413,100+i%6*81,400,74)
		return Rect2(469+(i-12)*206,602,194,66)
	return Rect2(65,114+(i%10)*48,352,44)

static func draw(c):
	c.box(39,25,1282,671,c.INK)
	c.box(39,25,1282,4,c.GOLD)
	if c.mode!="studio":
		c.label(71,82,"Compêndio de jutsus",34,c.GOLD)
		exhibition(c)
		return
	var title=c.draft_name if c.draft_name!="" else OPTIONS[0][c.draft[0]]
	c.label(72,79,"Criar ninja",32,c.GOLD)
	c.label(472,74,"01    IDENTIDADE E JUTSUS",19,c.BLUE)
	c.label(884,74,"02    VESTUÁRIO",19,c.BLUE)
	c.box(68,100,372,374,Color("202c41"))
	c.ninja(c.career.fighter(6),Rect2(76,106,356,356))
	c.label(78,511,title,26,c.GOLD)
	c.label(78,545,"Nível %d   ·   %s"%[c.career.level(6),c.career.rank(6)],20,c.BLUE)
	c.label(78,585,"← →   Alterar      X   Trocar coluna",18)
	c.label(78,619,"Duelo e campanha salvam o ninja.",18)
	c.label(78,659,c.hint,18,c.GOLD)
	var labels=c.options()
	for i in labels.size():
		var r=rect(c.mode,i)
		var active=c.choice==i
		if i>=12:
			c.button(r,labels[i],active)
			continue
		c.draw_rect(r,Color("873c30") if active else Color("253148"))
		c.draw_rect(r,c.GOLD if active else Color("535771"),false,2)
		var p=r.position
		var k=SLOTS[i]
		var v=c.draft[k]
		var caption=FIELDS[i]
		var value=title if k==0 else (c.ARTS[v] if k in [5,6] else OPTIONS[k][v])
		if k in [5,6]:caption+="   ·   %d MP"%c.PRICE[v]
		c.label(p.x+44,p.y+26,caption,17,c.GOLD if active else c.BLUE)
		c.label(p.x+44,p.y+57,value,21)
		c.label(p.x+13,p.y+45,"‹",30,c.GOLD)
		c.label(p.x+374,p.y+45,"›",30,c.GOLD)
		if k in [2,3,4,8,9,10]:
			var colors=Avatar.HAIR if k==2 else (Avatar.SKIN if k==4 else Avatar.CLOTH)
			c.draw_circle(p+Vector2(337,37),18,Color.WHITE)
			c.draw_circle(p+Vector2(337,37),16,Color(colors[v]))
	if c.entry:
		c.box(0,0,1360,720,Color("070d1acf"))
		c.box(314,55,732,188,c.INK)
		c.label(348,109,"Nome do ninja   ·   até 12 caracteres",23,c.GOLD)
		c.button(c.ACCEPT_NAME,"OK",true)

const STEPS=[
	"Concentre fogo na lâmina|Corte em arco|Incendeie o chão seco",
	"Carregue a flecha|Solte o raio|Marque o alvo",
	"Una as mãos|Envie o pulso mental|Domine a próxima ação",
	"Reúna chakra nas palmas|Direcione o selo ao aliado|Restaure os PV",
	"Faça o selo e crie duas cópias|Cerque o alvo com dois clones|Mantenha uma cópia de guarda",
	"Marque o centro|Convoque três raios|Eletrifique a cruz",
	"Gire o chakra na palma|Avance com a esfera|Libere o vento em cruz",
	"Firme os pés|Devolva o peso no punho|Empurre e drene MP",
	"Erga os grãos|Envolva os pés do rival|Imobilize o alvo",
	"Resfrie o vapor|Dispare cristais|Espalhe a névoa",
	"Abra a guarda|Encadeie os golpes|Repila o alvo e recupere o fôlego",
	"Levante areia|Expanda a espiral|Prenda os adversários",
	"Condense cristais|Abra as pétalas|Cubra a cruz de névoa",
	"Fixe o selo do Touro|Aguarde a fase rival|Abale o centro e os lados",
	"Prepare as penas|Lance uma salva|Interrompa os selos",
	"Trace o círculo lunar|Aguarde a fase rival|Detone a cruz",
	"Trace o selo|Lance a kunai marcada|Apareça junto ao alvo",
	"Abra as mangas|Libere as duas serpentes|Prenda e drene chakra",
	"Reúna o fogo|Sopre a bola de fogo|Acenda o terreno",
	"Reúna água|Envolva o alvo em água|Imobilize o rival",
	"Carregue a palma|Avance com a mão carregada|Atravesse a cobertura",
	"Junte os dedos|Estique a sombra pelo chão|Ate os pés e corte os selos",
	"Faça o ar girar|Solte quatro lâminas|Corte através da cobertura",
	"Chame o enxame|Cerque o rival|Recolha o chakra roubado",
	"Toque a terra|Erga raízes em cruz|Prenda os adversários",
	"Modele a corrente|Guie o dragão de água|Apague as chamas",
	"Divida a chama|Lance sete brasas|Incendeie a cruz",
	"Fixe o olhar|Feche o anel da ilusão|Atordoe e quebre os selos",
	"Recolha os braços|Gire a barreira|Assuma a guarda",
	"Reúna faíscas|Dê forma à fera|Marque a presa"
]
const LENGTH=2.85
const LOOP=3.4
const PAGE=10
const PREV=Rect2(65,603,81,66)
const NEXT=Rect2(336,603,81,66)
const BACK=Rect2(1102,38,184,60)
const PAUSE=Rect2(462,602,232,66)
const SLOW=Rect2(712,602,264,66)
const REPLAY=Rect2(994,602,286,66)

static func page_size(c):return 6 if c.career.elemental else PAGE

static func select_art(c,index):
	c.choice=posmod(index,c.Hero.IDS.size() if c.career.elemental else c.ARTS.size())
	c.demo_time=0.0
	c.demo_pause=false
	c.sound.play("cursor")

static func input_command(c,cmd):
	match cmd:
		0,1:select_art(c,c.choice+(cmd*2-1)*(1 if c.career.elemental else page_size(c)))
		2,3:select_art(c,c.choice+(-1 if cmd==2 else 1))
		4:c.demo_pause=not c.demo_pause
		5:c.back()
		6:c.demo_slow=not c.demo_slow
		7:select_art(c,c.choice)

static func tap(c,p):
	if Rect2(485,369,768,42).has_point(p):
		c.demo_time=LENGTH*clampf((p.x-485)/768,0.0,1.0)
		c.demo_pause=true
		return
	for pair in [[BACK,5],[PREV,0],[NEXT,1],[PAUSE,4],[SLOW,6],[REPLAY,7]]:
		if pair[0].has_point(p):
			input_command(c,pair[1])
			return
	for i in page_size(c):
		if rect("book",i).has_point(p):select_art(c,int(c.choice/page_size(c))*page_size(c)+i)

static func exhibition(c):
	var id=c.Hero.IDS[c.choice] if c.career.elemental else c.choice
	var color=c.COLORS[id]
	var first=int(c.choice/page_size(c))*page_size(c)
	for i in page_size(c):
		var r=rect("book",i)
		var active=c.choice==first+i
		c.draw_rect(r,Color("813729") if active else Color("372520"))
		c.draw_rect(r,c.GOLD if active else Color("564d4b"),false,2)
		c.label(81,r.position.y+31,"%02d"%[first+i+1],17,c.GOLD)
		c.label(123,r.position.y+31,c.options()[first+i],20,c.GOLD if active else Color.WHITE)
	c.button(PREV," ‹",false)
	c.button(NEXT," ›",false)
	c.label(184,646,"%d  /  %d"%[int(c.choice/page_size(c))+1,int((c.options().size()-1)/page_size(c))],23,c.GOLD)
	c.button(BACK,"B    Voltar",false)
	c.button(PAUSE,"A   Continuar" if c.demo_pause else "A   Pausar",c.demo_pause)
	c.button(SLOW,"X   Ritmo normal" if c.demo_slow else "X   Câmera lenta",c.demo_slow)
	c.button(REPLAY,"Start   Repetir",false)
	c.box(462,114,818,466,Color("301f19"))
	for i in 12:
		var alpha=0.04*(1-i/12.0)
		c.draw_line(Vector2(470,349-i*10),Vector2(1270,349-i*10),Color(color,alpha),8)
	for x in range(500,1260,48):
		c.draw_line(Vector2(x,312),Vector2(x+70,377),Color(color,0.08),1)
		c.draw_line(Vector2(x+70,312),Vector2(x,377),Color(color,0.08),1)
	c.box(462,114,818,4,color)
	c.label(486,157,c.art_name(id),29,color)
	if c.career.elemental and id==4:c.label(963,157,"%d MP   ·   Clone de 1 PV"%c.cost(id),20,c.GOLD)
	else:c.label(963,157,"%d MP   ·   %d de %s base"%[c.cost(id) if c.career.elemental else c.PRICE[id],c.power(c.career.fighter(6),id) if c.career.elemental else c.STRENGTH[id],"cura" if id==3 else "dano"],20,c.GOLD)
	var t=minf(1.0,c.demo_time/LENGTH)
	var stage=0 if t<0.32 else (1 if t<0.6 else 2)
	var red=id in [13,14,15]
	var k=[0,1,2,2,0,1,2,3,4,5,3,4,5,3,4,5][id] if id<16 else 6
	if not red and id in c.skills(c.career.fighter(6)):k=6
	var caster=c.career.fighter(k,red)
	var target=c.career.fighter(0,not red and id!=3)
	var a=Vector2(666,350)
	var b=Vector2(1051,350)
	if id in [0,7,10,13,28]:
		a.x=804
		b.x=960
	if red:
		var swap=a
		a=b
		b=swap
	if c.career.elemental and id==3:a=Vector2(861,350);b=a
	for p in ([a] if a==b else [a,b]):
		c.seal(p,64,c.GOLD if p==a else c.CINNABAR,p==a,0.32)
	var kick=sin((t-0.6)*PI/0.4) if t>0.6 and id!=3 else 0.0
	if a!=b and not (c.career.elemental and id==4):
		var push=139*smoothstep(0.6,0.91,t) if id==6 and c.career.elemental else 0
		var size=c.Hero.HEIGHT/0.83 if c.career.elemental else 98.0
		var feet=b+Vector2(push+kick*(54 if id in [7,10] else 8),0)
		c.ninja(target,Rect2(feet-Vector2(0.5,0.91)*size,Vector2.ONE*size))
	c.render_action(caster,a,b,t,id,false,0 if id==4 and c.career.elemental else (c.power(caster,id) if c.career.elemental else c.STRENGTH[id])*(1 if id==3 else -1),false,true)
	var track=Vector2(485,392)
	c.inlay([track,track+Vector2(768,0)],false)
	if t>0:c.inlay([track,track+Vector2(768*t,0)])
	for cut in [0.0,0.32,0.6,1.0]:
		var knot=track+Vector2(768*cut,0)
		c.lozenge(knot,7,c.LACQUER)
		c.lozenge(knot,4,c.GOLD if t>=cut else c.BRONZE)
	var marker=track+Vector2(768*t,0)
	c.lozenge(marker,8,c.GOLD)
	c.lozenge(marker,5,c.CINNABAR)
	c.label(486,428,["01  PREPARO","02  EXECUÇÃO","03  IMPACTO"][stage],17,c.GOLD)
	if c.career.elemental:
		c.label(667,428,c.Hero.STEPS[c.choice].split("|")[stage],22)
		c.draw_multiline_string(ThemeDB.fallback_font,Vector2(486,468),c.Hero.INFO[c.choice].replace("4 PV","%d PV"%c.power(caster,3)),HORIZONTAL_ALIGNMENT_LEFT,755,19,3,Color.WHITE)
		var rank=c.career.path_ids().find(id)
		var unlock="Escolha seu clã para consultar o nível de acesso"
		if c.career.profession>=0:unlock="%s    ·    Disponível no nível %d"%[c.Career.CLASSES[c.career.profession],c.Career.UNLOCK[rank]]
		c.label(486,555,unlock,18,c.BLUE)
		return
	c.label(667,428,STEPS[id].split("|")[stage],22)
	c.draw_multiline_string(ThemeDB.fallback_font,Vector2(486,468),DETAILS[id],HORIZONTAL_ALIGNMENT_LEFT,755,19,3,Color.WHITE)
	var owners=[]
	for n in 7:
		if id in c.skills(c.career.fighter(n)):owners.append(c.career.title(n))
	var source=SOURCE[id] if id<SOURCE.size() else "Criar ninja"
	var slot="Base" if id in BASIC else "Avançada"
	var equipped=", ".join(owners) if owners else "Sem aliado equipado"
	c.label(486,555,source+"    ·    "+equipped if equipped!=source else source,17,c.BLUE)
	if id in BASIC or id in ADVANCED:c.label(1053,555,"Criador · "+slot,16,c.GOLD)
