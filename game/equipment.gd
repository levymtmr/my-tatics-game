extends RefCounted
const SLOT=["Arma","Cabeça","Peito","Pés","Amuleto","Anel"]
const NAME=["Kunai de aço","Faixa do vigia","Colete de couro","Botas do viajante","Pingente de jade","Anel de safira","Presa de brasa","Faixa imperial","Armadura do sol","Passos de fogo","Sol do amanhecer","Anel do eclipse",
 "Lâmina do bosque","Foice da maré","Clava rubra","Katana do vazio",
 "Couro da mata","Escamas da maré","Couraça rubra","Manto de obsidiana"]
const NEED=[1,3,6,10,15,20]
const STAT=["Ataque","Defesa","Magia","PV máximos","MP máximos"]
const BONUS=[
 [1,0,0,0,0],[0,0,0,0,2],[0,1,0,0,0],[0,0,0,3,0],[0,0,0,0,3],[0,0,1,0,0],
 [2,0,0,0,0],[0,0,1,0,1],[0,2,0,0,0],[1,0,0,2,0],[0,0,0,5,1],[0,0,2,0,0],
 [1,0,0,2,0],[1,0,1,0,2],[3,0,0,0,0],[3,0,1,0,2],
 [0,1,0,2,0],[0,1,0,3,3],[0,2,0,4,0],[0,2,1,5,0]]
const QUALITY=["Básico","Incomum","Raro","Épico","Lendário"]
const COLORS=[Color("88c9d8"),Color("86deae"),Color("cca5ff"),Color("ff9861"),Color("ffdb74")]
const COST=[24,42,78,130,210]
const FOE=["Comum","Raro","Elite"]

static func slot(i):
	return i%6 if i<12 else (0 if i<16 else 2)

static func tier(i):
	return int(i>=6)*2 if i<12 else i%4+1

static func price(i,sell=false):
	var cost=COST[tier(i)]
	return int(cost*0.5) if sell else cost

# Signed trades and drops are separate from the original progression grants.
static func count(k,i):
	var grant=i<6 or (i<12 and k.expeditions*70+k.vanquished.size()>=NEED[i-6])
	return maxi(0,int(grant)+k.stock[i])

static func unlocked(k,i):
	return count(k,i)>0

static func rarity(skin):
	return 2 if skin==5 or skin==10 or skin>=14 else int(skin>=6)

# A roll per defeated enemy. Higher quality requires both level and a good roll.
static func drop(skin,level,roll,quality,armor):
	var grade=rarity(skin)
	if roll>=mini(95,[16,42,72][grade]+2*level):return -1
	var ceiling=clampi(int((level+grade)/3),0,3)
	var rank=0
	for n in range(1,ceiling+1):
		if quality<[0,48,21,6][n]+grade*10+level:rank=n
	return (16 if armor else 12)+rank

# Only improved copies need storage. Always wield the best, sell the weakest.
const FINISH=[Color("fff6de"),Color("ffad58"),Color("59edd8"),Color("dfb0ff")]
const RECIPES=[{0:2},{1:2,2:1},{3:2,4:2}]
const EXTRA=[[0,0,0,0,0],[1,0,0,0,0],[1,0,1,0,0],[2,0,1,0,0]]
const ARMOR=[[0,0,0,0,0],[0,0,0,4,0],[0,1,0,4,0],[0,1,0,8,0]]

static func level(k,i,selling=false):
	var copies=k.tempered.get(i,[])
	if copies.is_empty() or (selling and copies.size()<count(k,i)):return 0
	return copies.min() if selling else copies.max()

static func stats(k,i,lv=-1):
	if lv<0:lv=level(k,i)
	var result=BONUS[i].duplicate()
	var extra=EXTRA if slot(i)==0 else ARMOR
	for j in 5:result[j]+=extra[lv][j]
	return result

static func suffix(lv):
	return " +%d"%lv if lv else ""

static func fee(i,lv):
	return [12,26,46][lv]+tier(i)*4
