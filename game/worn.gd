extends RefCounted

# Atlas coordinates measured on each pose. Forehead, shoulder, clasp,
# waist, near hand, left and right shins. Angles in degrees.
const POSES=[
 [180,42,0,142,108,12,181,96,175,144,141,180,140,241,16,186,241,0],
 [492,47,3,455,112,24,490,100,485,145,435,179,442,238,20,501,238,-5],
 [803,79,7,759,128,26,798,124,780,168,782,144,722,244,32,836,241,5],
 [1119,80,0,1087,124,10,1110,116,1107,166,1146,103,1051,244,28,1162,241,-3],
 [192,362,6,158,424,24,195,410,177,458,132,491,132,541,35,212,546,-30],
 [503,357,3,483,421,-7,510,404,493,453,511,484,475,547,3,498,536,33],
 [820,362,5,804,425,-13,827,411,797,457,845,483,758,540,44,838,548,-30],
 [1136,358,3,1111,421,-9,1140,406,1121,454,1134,492,1091,539,30,1110,549,10],
 [176,683,7,135,739,21,171,735,160,783,168,759,101,860,30,221,860,-17],
 [486,680,1,456,739,14,488,730,479,773,492,739,447,859,15,499,857,-4],
 [806,689,6,749,742,22,793,738,780,780,747,765,715,854,34,847,854,-13],
 [1116,677,4,1074,730,21,1114,724,1095,772,1091,758,1037,856,31,1134,848,19],
 [171,990,0,190,1050,-17,158,1030,168,1079,209,1118,135,1177,8,185,1178,-6],
 [504,957,-14,466,1023,29,508,1011,495,1057,433,1082,454,1140,32,532,1104,53],
 [730,992,-32,748,1053,-5,775,1028,802,1071,789,1071,771,1160,28,848,1150,10],
 [1004,1067,-57,1053,1107,-64,1049,1078,1088,1090,1102,1141,1178,1120,-81,1191,1090,-70]
]
# Copper cloak offsets for the same joints.
const SHIFT=[
 [-8,1,-8,1,-6,-6,-8,0,-8,0,-9,0,-8,0],
 [-6,1,-9,0,-6,-6,-6,1,-9,1,-8,0,-6,0],
 [-3,0,-4,0,-2,-1,-3,0,-4,0,-3,0,-2,0],
 [-2,0,-3,0,0,0,-3,0,0,0,-3,0,-2,0],
 [-7,0,-7,0,-10,-2,-6,0,-9,0,-8,0,-6,0],
 [-6,0,-6,0,-6,0,-6,0,-6,0,-6,0,-6,0],
 [-5,0,-5,0,-5,0,-5,0,-5,0,-5,0,-5,0],
 [-5,0,-5,0,-5,0,-5,0,-5,0,-5,0,-5,0],
 [-4,0,-4,0,-5,-7,-4,0,-4,0,-4,0,-4,0],
 [-5,0,-5,0,-5,-6,-5,0,-5,0,-5,0,-5,0],
 [-4,0,-4,0,-2,-4,-4,0,-4,0,-4,0,-4,0],
 [-3,0,-3,0,-2,0,-3,0,-3,0,-3,0,-3,0],
 [-7,0,-7,0,-6,0,-7,0,-7,0,-7,0,-7,0],
 [-4,0,-5,0,-5,2,-5,0,-5,0,-5,0,-5,0],
 [-3,0,-3,0,-9,-4,-3,0,-3,0,-3,0,-3,0],
 [-2,0,-2,0,-4,-4,-2,0,-2,0,-2,0,-2,0]
]
const INK=Color("372129")
const GOLD=Color("e0ab58")
const SILVER=Color("c3d1da")
const BRONZE=Color("bb7743")
const LEATHER=Color("59342c")
const RUBY=Color("a32c24")
const JOINT=[0,3,6,8,10,12,15]

var canvas
var alpha
var origin
var zoom
var facing

func place(point,angle=0):
	canvas.draw_set_transform(origin+point*zoom*Vector2(facing,1),deg_to_rad(angle*facing),Vector2(facing,1)*zoom)

func poly(coords,col,stroke=1.4):
	var points=PackedVector2Array()
	for j in range(0,coords.size(),2):points.append(Vector2(coords[j],coords[j+1]))
	var colors=PackedColorArray()
	for v in points:
		var shade=clampf(0.13-v.x*0.012,-0.22,0.32)
		colors.append(Color(col.lightened(shade*0.65) if shade>0 else col.darkened(-shade),alpha))
	canvas.draw_polygon(points,colors)
	if stroke>0:
		points.append(points[0])
		canvas.draw_polyline(points,Color(INK,alpha),stroke,true)

func stud(x,y,r,col):
	canvas.draw_circle(Vector2(x,y),r+0.75,Color(INK,alpha),true,-1,true)
	canvas.draw_circle(Vector2(x,y),r,Color(col,alpha),true,-1,true)
	canvas.draw_circle(Vector2(x-r*0.28,y-r*0.35),r*0.32,Color(Color.WHITE,alpha*0.8))

const HIDE=[Color("34583f"),Color("2d507d"),Color("98211f"),Color("452958")]
const TRIM=[BRONZE,SILVER,GOLD,Color("ce96f8")]
const G=preload("res://equipment.gd")
var finish=0
var style=-1

func plates(width,rows,rare,boots=false):
	var edge=GOLD if rare else BRONZE
	var base=(RUBY if boots else Color("9a5a27")) if rare else LEATHER
	if style>=0:
		base=HIDE[style]
		edge=TRIM[style]
	if finish:
		edge=G.FINISH[finish]
		base=base.lerp(edge,0.16)
	for j in rows:
		var w=width-j*0.8
		var y=j*9
		poly([-w,y-7,0,y-4,w,y-8,w-1,y+4,0,y+9,-w+1,y+5],base)
		poly([-w+1,y-5,0,y-2,0,y+6,-w+2,y+3],base.darkened(0.37),0)
		poly([-w+1,y+1,0,y+5,w-1,y,w-1,y+3,0,y+8,-w+1,y+4],edge,0)
		if zoom>0.48:
			for s in [-1,1]:stud(s*(w-4),y-2,1.35,edge)

func special(id,sheathed):
	var tone=HIDE[id-12]
	var edge=TRIM[id-12]
	var start=-16 if sheathed else 5
	poly([-4,start,4,start,4,20,-4,20],tone)
	stud(0,-14,4,edge)
	if id==13:
		poly([-4,18,4,18,4,64,-4,64],tone)
		poly([-4,54,10,49,28,49,43,56,51,68,32,61,12,61,-4,66],SILVER)
		poly([4,55,28,50,43,57,29,54],Color("548bb0"),0)
		stud(0,59,5,GOLD)
	elif id==14:
		poly([-5,17,5,17,13,70,10,78,-10,78,-13,70],Color("382330"))
		poly([-4,22,0,21,0,75,-6,75],RUBY,0)
		for j in 3:
			var y=34+j*16
			var w=8+j*2
			poly([-w-5,y,0,y-5,w+5,y,0,y+4],RUBY)
			stud(0,y,3,GOLD)
	else:
		var length=95 if id==15 else 77
		poly([-5,18,5,18,6,54,12,length,2,length-9,-5,55],tone)
		poly([2,19,5,19,5,54,11,length-2,1,55],SILVER if id==12 else edge,0)
		poly([-12,15,12,15,14,20,-14,20],GOLD)
		stud(0,18,4,edge)

func blade(rare,sheathed):
	var metal=GOLD if rare else SILVER
	poly([-3,-12,3,-12,3,-6,-3,-6],LEATHER)
	var grip=-6 if sheathed else 5
	poly([-3,grip,3,grip,4,17,-4,17],LEATHER)
	stud(0,-15,5,metal)
	stud(0,-15,2,INK)
	poly([-10,21,-5,14,5,14,10,21,0,19],metal)
	poly([-3,19,-10,34,0,78,10,34,3,19],RUBY if rare else Color("536177"),2.5)
	poly([0,21,7,34,0,74],metal,0)
	poly([-8,34,-5,33,0,73],metal,0)
	if rare:
		poly([-6,27,-16,16,-12,34,-6,39,0,30,7,38,15,29,16,17,6,28,0,19],GOLD)
		stud(0,27,4,Color("ff5421"))

func draw(c,feet,rect,size,anchor,flip,suit,i,opacity,breath=0.0,strike=false):
	var gear=c.career.equipped
	if gear.count(-1)==6:return
	canvas=c
	alpha=opacity
	facing=-1 if flip else 1
	zoom=size.y/rect.size.y
	origin=feet.round()-(size*anchor+rect.position*zoom)*Vector2(facing,1)
	var row=POSES[i]
	var p=[]
	for j in 7:
		var n=JOINT[j]
		var point=Vector2(row[n],row[n+1])
		if suit==1:point+=Vector2(SHIFT[i][j*2],SHIFT[i][j*2+1])
		point.y+=breath*rect.size.y*(1.0-smoothstep(0.24,0.66,(point.y-rect.position.y)/rect.size.y))
		p.append(point)
	if gear[3]>=0:
		for j in [6,5]:
			place(p[j]+Vector2(0,-8).rotated(deg_to_rad(row[JOINT[j]+2])),row[JOINT[j]+2])
			plates(12,3,gear[3]==9,true)
	if gear[2]>=0:
		finish=G.level(c.career,gear[2])
		style=gear[2]-16
		var rare=gear[2]==8
		var angle=rad_to_deg((p[3]-p[2]).angle())-90
		var rows=[4,4,2,2,4,3,2,3,1,1,4,1,4,4,3,3][i]
		var width=[21,20,19,19,16,10,9,9,17,16,19,15,22,17,16,17][i]
		place(p[3]+Vector2(0,-10-(rows-1)*9).rotated(deg_to_rad(angle)),angle)
		plates(width,rows,rare)
		if finish:
			for n in finish:stud(0,-1+n*7,3,G.FINISH[finish])
		place(p[1],row[5])
		plates(16,2,rare)
		poly([-19,1,-15,-12,-5,-19,7,-18,15,-12,18,0,1,5],HIDE[style] if style>=0 else Color("b47534") if rare else LEATHER)
		poly([-18,0,-14,-11,-4,-17,7,-16,-2,-13,-9,-7,-11,1],TRIM[style] if style>=0 else GOLD if rare else BRONZE,0)
		stud(2,-6,4,TRIM[style] if style>=0 else GOLD if rare else BRONZE)
		if finish:
			var gem=G.FINISH[finish]
			poly([-10,-6,1,-18,12,-6,1,2],gem)
			stud(1,-7,5,gem.darkened(0.33))
	if gear[4]>=0 and i!=12:
		place(p[2],row[2])
		stud(0,1,9,GOLD if gear[4]==10 else BRONZE)
		stud(0,1,6,Color("ff9e1e") if gear[4]==10 else Color("24be91"))
	if gear[1]>=0:
		place(p[0],row[2])
		poly([-22,-5,7,-7,12,-5,13,4,-20,7],Color("36235e") if gear[1]==7 else Color("34323b"))
		var trim=GOLD if gear[1]==7 else SILVER
		poly([-12,-5,8,-6,11,-3,11,3,-12,5],trim)
		poly([-6,0,0,-4,6,0,0,4],Color("643591") if gear[1]==7 else INK,0)
	if gear[0]>=0:
		var angle=[25,29,-75,47,24,-34,-50,-20,46,48,40,41,18,25,44,-63][i]
		var sheathed=i in [3,8,9,10,11,14,15]
		var hand=p[4]
		if strike and i==10:
			hand=Vector2(881,710) if suit==0 else Vector2(877,710)
			angle=-106
			sheathed=false
		if sheathed:hand=p[3]+(Vector2(1,14) if i==15 else Vector2(-24,1))
		place(hand,angle)
		if gear[0]>=12:special(gear[0],sheathed)
		else:blade(gear[0]==6,sheathed)
		var lv=G.level(c.career,gear[0])
		if lv:
			var gem=G.FINISH[lv]
			var tip=[69,77,57,75,71,87][[0,6,12,13,14,15].find(gear[0])]
			var bend=6 if gear[0] in [12,15] else 0
			poly([-2,19,2,19,bend,tip],gem,0)
			poly([-15,12,0,17,15,12,9,22,0,26,-9,22],gem)
			stud(0,19,5,gem.darkened(0.35))
			for n in lv:stud(0,30+n*8,2.6,gem)
	if gear[5]>=0:
		place(p[4])
		stud(0,0,3.6,GOLD if gear[5]==11 else SILVER)
		stud(0,0,2.1,Color("da66fc") if gear[5]==11 else Color("3487fe"))
	canvas=null
