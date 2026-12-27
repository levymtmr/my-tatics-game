extends RefCounted

# The same atlas and wind phase are used on both sides of an encounter.
const SHEETS=[preload("res://field.png"),preload("res://ruins.png")]
const RECTS=preload("res://frames.gd").RECTS
const BEATS=[1.15,0.62,2.6,3.4,0.74,0.82,0.93,0.62]
const GRASS=0
const RIPPLE=1
const FLAME=2
const FIREFLY=3
const LANTERN=4
const STONE=5
const MUSHROOMS=6
const BRANCH=7

static func source(id,frame):
	return RECTS[12+int(id/4)][id%4*4+frame]

static func sprite(c,id,p,width,seed_time=0.0,opacity=1.0,angle=0.0,mirror=false):
	var t=fposmod(c.clock*BEATS[id]+seed_time,4.0)
	var phase=t if id in [RIPPLE,FLAME,FIREFLY] else 1.5-1.5*cos(t*PI*0.5)
	var pivot=Vector2(0.5,0.94)
	if id in [RIPPLE,FIREFLY]:pivot=Vector2(0.5,0.5)
	if id==LANTERN:pivot=Vector2(0.5,0.02)
	if id==BRANCH:pivot=Vector2(0.04,0.05)
	var first=floori(phase)
	var blend=smoothstep(0.2,0.8,phase-first)
	c.draw_set_transform(p,angle,Vector2(-1 if mirror else 1,1))
	for j in 2:
		var alpha=opacity*(1.0-blend if j==0 else blend)
		if alpha<0.01:continue
		var rect=source(id,(first+j)%4)
		var size=rect.size*(width/maxf(rect.size.x,rect.size.y))
		if id==RIPPLE:
			size.y=minf(size.y,width*0.35)
			size*=0.55+0.13*phase
			alpha*=sin(t*PI*0.25)
		c.draw_texture_rect_region(SHEETS[int(id/4)],Rect2(-size*pivot,size),rect,Color(Color.WHITE,alpha))
	c.draw_set_transform(Vector2.ZERO)

static func halo(c,p,r,color):
	for j in range(5,0,-1):
		c.draw_circle(p,j*r/5,Color(color,0.047+0.014*(5-j)))

static func motes(c,region):
	if region==2:return
	for i in 10:
		var t=c.clock*(0.62+0.03*i)+i*2.8
		var center=Vector2(87+i*129,142+posmod(i*139,402))
		var p=center+Vector2(41*sin(t*0.64),23*cos(t)+7*sin(2*t))
		var strength=0.54+0.43*sin(t*1.34)
		if strength>0.6:halo(c,p,12,Color("fbe566"))
		sprite(c,FIREFLY,p,13+i%4,t,strength)

static func lantern(c,p,side):
	var angle=sin(c.clock*1.43+side)*0.072
	c.draw_line(p-Vector2(0,43),p,Color("3a291e"),2.2,true)
	halo(c,p+Vector2(0,24).rotated(angle),36+3*sin(c.clock*3+side),Color("ffbd43"))
	sprite(c,LANTERN,p,48,side,1,angle)
