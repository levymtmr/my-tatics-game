extends RefCounted
const SLOT=["Arma","Cabeça","Peito","Pés","Amuleto","Anel"]
const NAME=["Kunai de aço","Faixa do vigia","Colete de couro","Botas do viajante","Pingente de jade","Anel de safira","Presa de brasa","Faixa imperial","Armadura do sol","Passos de fogo","Sol do amanhecer","Anel do eclipse"]
const NEED=[1,3,6,10,15,20]
const STAT=["Ataque","Defesa","Magia","PV máximos","MP máximos"]
const BONUS=[
 [1,0,0,0,0],[0,0,0,0,2],[0,1,0,0,0],[0,0,0,3,0],[0,0,0,0,3],[0,0,1,0,0],
 [2,0,0,0,0],[0,0,1,0,1],[0,2,0,0,0],[1,0,0,2,0],[0,0,0,5,1],[0,0,2,0,0]]
static func unlocked(k,i):
	return i<6 or k.expeditions*65+k.vanquished.size()>=NEED[i-6]
