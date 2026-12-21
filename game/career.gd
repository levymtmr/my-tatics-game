extends RefCounted

const NAMES=["Guardião","Arqueira","Oráculo","Naraí","Zahir","Yuna"]
const FOES=["Oni","Atiradora","Raposa","Touro","Corvo","Imperatriz"]
const ROLES=["Espada","Arco","Cura","Punhos","Areia","Gelo"]
const MAPS=["Passo do Eclipse","Trilha do Corvo","Portão de Bronze","Cerco dos Bordos","Trono Carmesim"]
const WAVES=[[0,1,2],[4,1,0],[3,2,4,1],[3,4,0,2,1],[5,3,4,1,2]]
const BASIC=[0,1,2,7,8,9]
const SPECIAL=[4,5,6,10,11,12]
const SAVE="user://career.cfg"
var focus=[false,false,false,false,false,false]
var scrolls=[false,false,false,false,false,false]
var copied=-1
var practice=0
var duels=[0,0,0,0,0,0]
var party=[0,1,2]
var wins=[0,0,0,0,0,0]
var training=[0,0,0,0,0,0]
var clears=0
var formations={}
var mission=0
var student=0
var path=SAVE

func load_data():
	var cfg=ConfigFile.new()
	if cfg.load(path)!=OK:return
	for key in ["focus","scrolls","copied","practice","duels"]:set(key,cfg.get_value("jade",key,get(key)))
	party=cfg.get_value("jade","party",party)
	formations=cfg.get_value("jade","formations",{})
	wins=cfg.get_value("jade","wins",wins)
	training=cfg.get_value("jade","training",training)
	clears=cfg.get_value("jade","clears",0)
	mission=mini(4,clears)

func save():
	var cfg=ConfigFile.new()
	for key in ["party","wins","training","clears","formations","focus","scrolls","copied","practice","duels"]:
		if key!="party" or party.size()==3:cfg.set_value("jade",key,get(key))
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
	var bonus=rank_enemy-1 if red else level(k)-1
	var hp=([14,9,10,13,12,10][k]+bonus)
	if red:hp=[11,8,9,15,8,19][k]+bonus
	var mp=12+bonus*2
	return {"lv":bonus+1,"look":Vector2i.LEFT if red else Vector2i.RIGHT,"guard":false,"root":0,"mark":0,"tired":0,"exposed":0,"mind":-1,"stun":false,"mp":mp,"maxmp":mp,"hp":hp,"max":hp,"kind":k,"title":FOES[k] if red else NAMES[k],"reach":[1,3,2,1,3,3][k],"power":[5,3,4,5,4,4][k]+int(bonus/4),"red":red,"p":Vector2i.ZERO}
