extends RefCounted

const NAMES=["Guardião","Arqueira","Oráculo","Naraí","Zahir","Yuna"]
const FOES=["Oni","Atiradora","Raposa","Touro","Corvo","Imperatriz"]
const ROLES=["Espada","Arco","Cura","Punhos","Areia","Gelo"]
const MAPS=["Passo do Eclipse","Trilha do Corvo","Portão de Bronze","Cerco dos Bordos","Trono Carmesim"]
const WAVES=[[0,1,2],[4,1,0],[3,2,4,1],[3,4,0,2,1],[5,3,4,1,2]]
const OBSTACLES=[[22,44,31,35],[21,24,32,34,45],[20,26,33,42,44],[22,24,30,36,43],[21,25,32,34,41,45]]
const BASIC=[0,1,2,7,8,9]
const SPECIAL=[4,5,6,10,11,12]
const SAVE="user://career.cfg"
var party=[0,1,2]
var wins=[0,0,0,0,0,0]
var training=[0,0,0,0,0,0]
var clears=0
var mission=0
var student=0
var path=SAVE

func load_data():
	var cfg=ConfigFile.new()
	if cfg.load(path)!=OK:return
	party=cfg.get_value("jade","party",party)
	wins=cfg.get_value("jade","wins",wins)
	training=cfg.get_value("jade","training",training)
	clears=cfg.get_value("jade","clears",0)
	mission=mini(4,clears)

func save():
	var cfg=ConfigFile.new()
	for key in ["party","wins","training","clears"]:
		if key!="party" or party.size()==3:cfg.set_value("jade",key,get(key))
	return cfg.save(path)==OK

func level(k):
	return 1+mini(wins[k],9)

func rank(k):
	return ["Aprendiz","Batedor","Veterano","Mestre"][mini(3,int(level(k)/2))]

func points(k):
	return mini(3,wins[k])-int(training[k]&1)-int((training[k]>>1)&1)-int((training[k]>>2)&1)

func award():
	for k in party:wins[k]+=1
	clears=maxi(clears,mission+1)
	return save()

func learn(index):
	if points(student)<1 or training[student]&(1<<index):return false
	training[student]|=1<<index
	return save()

func fighter(k,red=false):
	var bonus=0 if red else level(k)-1
	var hp=([14,9,10,13,12,10][k]+bonus)
	if red:hp=[11,8,9,15,8,19][k]
	var mp=12+bonus*2
	return {"mp":mp,"maxmp":mp,"hp":hp,"max":hp,"kind":k,"title":FOES[k] if red else NAMES[k],"reach":[1,3,2,1,3,3][k],"power":[5,3,4,5,4,4][k],"red":red,"p":Vector2i.ZERO}

func stones():
	var cells=[]
	for n in OBSTACLES[mission]:cells.append(Vector2i(int(n/10),n%10))
	return cells
