extends RefCounted

# xy coordinate codes for the inner eight rows. Large structures use the rear corner of a 2 × 2 footprint.
const ZONES=[
	[13,15,11,2,4,12,14,3],
	[13,15,11,1,3,5,12,14],
	[13,15,11,12,14,2,4,23],
	[13,15,11,10,16,12,14,3],
	[13,15,11,2,4,3,12,14,23]]
const PROPS=[
	{22:6,44:6,42:7,46:7},
	{21:2,24:5,32:5,34:2,45:6,40:2,26:2},
	{33:4},
	{46:7,41:6,40:7},
	{21:4,25:4,60:4,66:4}]
const BUILDINGS=[{},{},{30:1,35:1},{20:0,26:0,65:0},{31:1,34:1}]
const TERRACES=[[20,25],[12,52],[52],[32],[52]]
const BASE=[Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]
const NAMES=["Casa","Torre","Rochedo","Mirante","Pilar","Pinheiro","Lanterna","Bordo"]
const SKY=preload("res://lands.png")
const OBJECTS=preload("res://props.png")

static func coords(code):
	return Vector2i(int(code/10),code%10)

static func shape(m,p):
	if not Rect2i(-1,-1,9,9).has_point(p):return false
	var d=absi(p.x-p.y)
	match m:
		1:return d<=6 and p.x+p.y>=0 and p.x+p.y<=12 and not (p.x in [2,3,4] and p.y in [-1,7])
		2:return p.x+p.y>=2 and p.x+p.y<=12 and d<=7
		3:return d<=6 and p.x+p.y>=0 and p.x+p.y<=13 and not (p.x in [-1,7] and p.y==3)
		4:return p.x+p.y>=2 and p.x+p.y<=12 and d<=6 and (p.x>=0 and p.y>=0)
	return true

static func background(canvas,m,rect):
	if m==0:canvas.draw_texture_rect(canvas.CLEARING,rect,false)
	else:
		var offset=Vector2((m-1)%2*887,int((m-1)/2)*444)
		canvas.draw_texture_rect_region(SKY,rect,Rect2(offset+Vector2(2,2),Vector2(882,438)))

static func prop(canvas,id,p,size,alpha=1.0):
	var region=Rect2((id%3)*512,int(id/3)*512,512,512)
	canvas.draw_texture_rect_region(OBJECTS,Rect2(p-Vector2(size.x/2,size.y*0.78),size),region,Color(1,1,1,alpha))
