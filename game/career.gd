extends RefCounted

const NAMES=["Guardião","Arqueira","Oráculo","Naraí","Zahir","Yuna","Autoral"]
const FOES=["Oni","Atiradora","Raposa","Touro","Corvo","Imperatriz"]
const ROLES=["Espada","Arco","Cura","Punhos","Areia","Gelo","Livre"]
const MAPS=["Passo do Eclipse","Trilha do Corvo","Portão de Bronze","Cerco dos Bordos","Trono Carmesim"]
const WAVES=[[0,1,2],[4,1,0],[3,2,4,1],[3,4,0,2,1],[5,3,4,1,2]]
const BASIC=[0,1,2,7,8,9,17]
const SPECIAL=[4,5,6,10,11,12,16]
const SAVE="user://career.cfg"
const ALIASES=["Ren","Sora","Kaori","Riku","Aki","Rei","Kira","Haru","Akane","Kai"]
const CLASSES=["Clã do Fogo","Clã da Água","Clã da Terra","Clã do Vento"]
const SHARED=[20,6,4]
const SPECIALTIES=[[16,3,11],[3,11,16],[11,16,3],[16,11,3]]
const UNLOCK=[1,1,1,2,3,4]
# PV, MP, ataque físico, defesa física, ataque mágico e movimento.
const STATS=[[28,22,4,0,5,2],[32,34,2,1,5,2],[40,22,5,3,1,2],[30,23,3,1,3,1]]
var profession=-1
var starter=20

func stats(clan):
	var row=STATS[clan].duplicate()
	var bonus=level(6)-1
	row[0]+=bonus*4
	row[1]+=bonus*2
	row[2]+=int(bonus/4)
	row[4]+=int(bonus/4)
	return row

func progression(clan,first):
	var other=SHARED.duplicate()
	other.erase(first)
	var branch=SPECIALTIES[clan]
	return [first,branch[0],branch[1],other[0],branch[2],other[1]]

func path_ids():
	return progression(maxi(0,profession),starter)

func unlocked():
	return path_ids().slice(0,mini(6,level(6)+2))

var elemental=false
var outfit=0
func activate_elemental():
	elemental=true
	party=[6]
	student=6
	for stage in formations.keys():
		var old=formations[stage]
		formations[stage]={6:old[6]} if old.has(6) else {}

var custom_name=""
var style=[0,0,2,1,0,17,16,0,7,4,5,0]
func title(k):
	if k==6 and custom_name!="":return custom_name
	if elemental and k==6:return "Ren"
	return ALIASES[style[0]] if k==6 else NAMES[k]
func basic(k):
	if elemental and k==6:return 20
	return style[5] if k==6 else BASIC[k]
func special(k):
	if elemental and k==6:return 6
	return style[6] if k==6 else SPECIAL[k]

var focus=[false,false,false,false,false,false,false]
var scrolls=[false,false,false,false,false,false,false]
var copied=-1
var practice=0
var duels=[0,0,0,0,0,0,0]
var party=[0,1,2]
var wins=[0,0,0,0,0,0,0]
var training=[0,0,0,0,0,0,0]
var clears=0
var formations={}
var mission=0
var student=0
var path=SAVE
var trail=Vector2i(8,32)
var vanquished={}
var inventory=[0,0,0,0,0]
var expeditions=0
var address=[]
var gifts=[-1,-1,-1,-1,-1]
var coins=20
var bag=[0,0,0,0,0,0,0]
var wounds=0
const Gear=preload("res://equipment.gd")
var equipped=[-1,-1,-1,-1,-1,-1]
var tempered={}
var stock=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
var drain=0

func traveler():
	var unit=fighter(6)
	unit.hp=maxi(1,unit.max-wounds)
	unit.mp=maxi(0,unit.maxmp-drain)
	return unit

const BOSS=14
const PHASES=[[0,13],[1,14],[13,0],[14,15],[15,1]]
const REGION_ROLE=[0,1,3,4,5,0,1,3,0,2,3,4,5]
const REGIONAL=["Ronin do Trigo","Vigia do Brejo","Colosso de Arenito","Dançarina Oni","Lobo da Geada",
 "Caçadora da Névoa","Arqueiro do Sal","Sentinela de Ferro",
 "Goro do Vale","Mika das Brumas","Daigo de Pedra","Aya do Bordo","Rainha da Geada"]

func load_data():
	var cfg=ConfigFile.new()
	if cfg.load(path)!=OK:return
	for key in ["focus","scrolls","copied","practice","duels","style","custom_name","outfit","profession","starter","trail","vanquished","inventory","expeditions","coins","bag","wounds","drain","address","gifts","equipped","stock","tempered"]:set(key,cfg.get_value("jade",key,get(key)))
	if stock.size()!=Gear.NAME.size():
		stock.resize(Gear.NAME.size())
		stock.fill(0)
	if equipped.size()!=6:equipped=[-1,-1,-1,-1,-1,-1]
	for slot in 6:
		var id=equipped[slot]
		if id not in range(Gear.NAME.size()) or Gear.slot(id)!=slot or not Gear.unlocked(self,id):equipped[slot]=-1
	# Old profession indices describe a different system. Keep progress and ask for a clan.
	if not cfg.has_section_key("jade","starter") or profession not in range(4):profession=-1
	if starter not in SHARED:starter=20
	if style.size()==7:style.append_array([style[1],style[3],4,5,0])
	party=cfg.get_value("jade","party",party)
	formations=cfg.get_value("jade","formations",{})
	wins=cfg.get_value("jade","wins",wins)
	training=cfg.get_value("jade","training",training)
	clears=cfg.get_value("jade","clears",0)
	for key in ["focus","scrolls","wins","training","duels"]:
		var values=get(key)
		while values.size()<7:values.append(false if key in ["focus","scrolls"] else 0)
	mission=mini(4,clears)

func save():
	var cfg=ConfigFile.new()
	for key in ["party","wins","training","clears","formations","focus","scrolls","copied","practice","duels","style","custom_name","outfit","profession","starter","trail","vanquished","inventory","expeditions","coins","bag","wounds","drain","address","gifts","equipped","stock","tempered"]:
		if key!="party" or party.size()==3 or elemental:cfg.set_value("jade",key,get(key))
	return cfg.save(path)==OK

func level(k):
	return 1+mini(wins[k],9)

func rank(k):
	return ["Aprendiz","Batedor","Veterano","Mestre"][mini(3,int(level(k)/2))]

func points(k):
	return mini(3,wins[k])-int(training[k]&1)-int((training[k]>>1)&1)-int((training[k]>>2)&1)

func opposition(team):
	if team.is_empty():return 1
	var peak=1
	var total=0
	for k in team:
		peak=maxi(peak,level(k))
		total+=level(k)
	return ceili((peak+float(total)/team.size())*0.5)

func award(solo=-1):
	if solo>=0:
		wins[solo]+=1
		duels[solo]+=1
		return save()
	for k in party:wins[k]+=1
	clears=maxi(clears,mission+1)
	return save()

func learn(index):
	if points(student)<1 or training[student]&(1<<index):return false
	training[student]|=1<<index
	return save()

func fighter(k,red=false,rank_enemy=1):
	# Visual identity is independent from the six existing tactical roles.
	var skin=k
	if red and k>=6:k=REGION_ROLE[skin-6]
	var bonus=rank_enemy-1 if red else level(k)-1
	var hp=([14,9,10,13,12,10,12][k]+bonus)
	if red:hp=[11,8,9,15,8,19][k]+bonus
	var mp=12+bonus*2
	var power=[5,3,4,5,4,4,4][k]+int(bonus/4)
	var defense=0
	var magic=3+int(bonus/4)
	var movement=2
	var clan=-1
	if elemental and not red:
		clan=profession
		hp=34+bonus*4
		mp=24+bonus*2
		if clan>=0:
			var row=stats(clan)
			hp=row[0]
			mp=row[1]
			power=row[2]+2
			defense=row[3]
			magic=row[4]
			movement=row[5]
		for id in equipped:
			if id<0:continue
			var bonus_stats=Gear.stats(self,id)
			power+=bonus_stats[0]
			defense+=bonus_stats[1]
			magic+=bonus_stats[2]
			hp+=bonus_stats[3]
			mp+=bonus_stats[4]
	var reach=[1,3,2,1,3,3,2][k]
	var name=FOES[k] if red else title(k)
	if red and skin>=6:
		name=REGIONAL[skin-6]
		match skin:
			6:power+=1
			7:reach=4
			8:
				hp+=4
				defense=1
				movement=1
			9:
				hp+=2
				power+=1
			11:
				movement=3
				hp+=2
			12:
				reach=4
				hp+=1
			13:
				defense=2
				hp+=4
			14,15,16,17,18:
				hp+=10+2*(skin-BOSS)
				reach=[1,3,1,3,3][skin-BOSS]
				power+=2
				mp+=6
				defense=int(skin==16)
			10:
				reach=4
				mp+=4
	return {"skin":skin,"decoy":0,"lv":bonus+1,"look":Vector2i.LEFT if red else Vector2i.RIGHT,"guard":false,"root":0,"mark":0,"tired":0,"exposed":0,"mind":-1,"stun":false,"mp":mp,"maxmp":mp,"hp":hp,"max":hp,"kind":k,"title":name,"reach":reach,"power":power,"defense":defense,"magic":magic,"movement":movement,"clan":clan,"red":red,"p":Vector2i.ZERO}
