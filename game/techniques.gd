extends RefCounted

const BASIC=[0,1,2,3,7,8,9,17]
const ADVANCED=[4,5,6,10,11,12,16]
const DETAILS=[
	"Golpe de fogo. Em terra seca, deixa chamas que tiram 2 PV no fim de duas rodadas.",
	"Disparo elétrico. Água concede +2 de dano. A marca aumenta em 1 o dano recebido.",
	"Possui um rival na próxima ação. Ele ataca outro rubro ao alcance ou perde a ação. Seu corpo sofre +2 de dano.",
	"Recupera PV de um aliado ferido, inclusive do próprio conjurador.",
	"Dois clones atacam pelos lados. Um deles permanece até o próximo turno para absorver até 3 de dano de um golpe.",
	"Raios atingem o alvo e as quatro casas vizinhas. Em água, o dano elétrico aumenta em 2.",
	"Uma esfera de vento comprimido explode em cruz e atinge adversários próximos.",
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
	"Serpentes prendem o alvo e drenam até 2 MP. O usuário recupera os MP drenados."
]
const SOURCE=["Guardião","Arqueira ou cópia","Oráculo ou cópia","Oráculo","Guardião ou dojo","Arqueira ou pergaminho","Oráculo ou dojo","Naraí","Zahir","Yuna","Naraí","Zahir","Yuna ou pergaminho","Exclusivo do Touro","Guardião por cópia","Exclusivo da Imperatriz","Ninja autoral","Ninja autoral"]
const FIELDS=["Nome","Modelo e penteado","Cabelo ou capuz","Cor do traje","Pele","Técnica base","Avançada"]
const OPTIONS=[["Ren","Sora","Kaori","Riku","Aki","Rei","Kira","Haru","Akane","Kai"],["Coque alto · espada","Presa alta · arco","Curto · pergaminho","Cachos · punhos","Turbante · areia","Longo · leque"],["Ônix","Mogno","Neve","Índigo","Cobre","Petróleo"],["Oceano","Carmim","Ametista","Musgo","Carvão","Âmbar"],["Dourada","Bronze","Ébano","Marfim"],BASIC,ADVANCED]

static func turn_slot(draft,index,step):
	var values=OPTIONS[index]
	if index<5:draft[index]=posmod(draft[index]+step,values.size())
	else:draft[index]=values[posmod(values.find(draft[index])+step,values.size())]

static func rect(page,i):
	if page=="studio":
		if i<7:return Rect2(569,111+i*66,699,60)
		return Rect2(570+(i-7)*354,590,343,71)
	if i==18:return Rect2(79,594,260,67)
	return Rect2(70+int(i/9)*318,119+i%9*51,310,46)

static func draw(c):
	c.box(39,25,1282,671,Color("111829f5"))
	c.box(39,25,1282,4,c.GOLD)
	var studio=c.mode=="studio"
	c.label(71,82,"Criar ninja   /   "+OPTIONS[0][c.draft[0]] if studio else "Compêndio de jutsus",34,c.GOLD)
	for i in c.options().size():
		var r=rect(c.mode,i)
		var active=c.choice==i
		if (studio and i>=7) or i==18:
			c.button(r,c.options()[i],active)
			continue
		c.draw_rect(r,Color("873c30") if active else Color("253148"))
		c.draw_rect(r,c.GOLD if active else Color("635655"),false,2)
		var p=r.position
		if studio:
			var text=OPTIONS[i][c.draft[i]] if i<5 else c.ARTS[c.draft[i]]
			c.label(p.x+19,p.y+38,FIELDS[i],21,c.BLUE)
			c.label(p.x+252,p.y+38,"‹    "+text,22)
			c.label(p.x+650,p.y+38,"›",26,c.GOLD)
		else:c.label(p.x+13,p.y+30,"%02d   %s"%[i+1,c.ARTS[i]],18,c.GOLD if active else Color.WHITE)
	if studio:
		c.ninja(c.career.fighter(6),Rect2(117,127,340,340))
		c.label(87,500,"Nível %d   ·   Progresso individual"%c.career.level(6),21,c.GOLD)
		c.label(87,543,"Toque nas opções ou use ← e →.",19)
		c.label(87,577,"Salve para jogar em Duelo ou Campanha.",19)
		c.label(87,627,c.hint,19,c.BLUE)
	else:
		var i=mini(c.choice,17)
		c.box(736,119,537,455,Color("171e30"))
		c.box(736,119,537,5,c.COLORS[i])
		c.label(764,178,c.ARTS[i],30,c.COLORS[i])
		c.label(764,225,"%d MP   ·   %d %s de base"%[c.PRICE[i],c.STRENGTH[i],"cura" if i==3 else "dano"],21,c.GOLD)
		c.draw_multiline_string(ThemeDB.fallback_font,Vector2(764,277),DETAILS[i],HORIZONTAL_ALIGNMENT_LEFT,475,21,6,Color.WHITE)
		var owners=[]
		for k in 7:
			if i in c.skills(c.career.fighter(k)):owners.append(c.career.title(k))
		c.label(764,436,"Com "+", ".join(owners) if owners else "Sem portador aliado",17,Color.WHITE)
		c.label(764,478,SOURCE[i],19,c.BLUE)
		if i in BASIC or i in ADVANCED:c.label(764,519,"Equipável em Criar ninja",18,c.GOLD)
		c.label(377,632,"No dojo, o estilo Selos troca o efeito avançado por dano em cruz.",18)
