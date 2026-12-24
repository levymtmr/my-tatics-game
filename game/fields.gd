extends RefCounted

# xy coordinate codes for the inner eight rows. Large structures use the rear corner of a 2 × 2 footprint.
const ZONES=[
	[13,15,11,2,4,12,14,3],
	[13,15,11,1,3,5,12,14],
	[13,15,11,12,14,2,4,23],
	[13,15,11,10,16,12,14,3],
	[13,15,11,2,4,3,12,14,23]]
const PROPS=[{},{},{},{},{}]
const BUILDINGS=[{},{},{},{},{}]
const GRASS=[[31,46],[21,24,34,45],[24,35,41],[15,26,41,56],[21,25,46]]
const SPRINGS=[[22,44],[26,40],[33],[46],[34,42]]
const RIVERS=[
	[50,51,41,42,32,33,23,24,25,26,27],
	[3,13,23,33,43,44,54,64,74],
	[20,21,22,32,42,43,44,45,46,47],
	[4,14,24,34,35,45,55,54,64,74],
	[30,31,32,33,43,44,45,46,47]]
const TERRACES=[[20,55],[10,51],[40,25],[20,51],[11,52]]
const BASE=[Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]
const NAMES=["Casa","Torre","Rochedo","Mirante","Pilar","Pinheiro","Lanterna","Bordo"]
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

static func prop(canvas,id,p,size,alpha=1.0):
	var region=Rect2((id%3)*512,int(id/3)*512,512,512)
	canvas.draw_texture_rect_region(OBJECTS,Rect2(p-Vector2(size.x/2,size.y*0.78),size),region,Color(1,1,1,alpha))

static func river_axis(m):
	return Vector2i.RIGHT if m in [1,3] else Vector2i.DOWN

static func stream(m):
	var cells=RIVERS[m].map(coords)
	var inlet=cells.front()-river_axis(m)
	if shape(m,inlet):cells.push_front(inlet)
	return cells
