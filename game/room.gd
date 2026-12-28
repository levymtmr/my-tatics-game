extends Node2D

# A room is a rectangle in projected space. Only half the lattice points
# correspond to cells, since u and v must have matching parity.
const SPAN=Vector2i(20,16)
const FIRST=Vector2i(-34,0)
const STEP=Vector2(54,27)
const CENTER=Vector2(680,377)
const LIGHT=[Color("fff8e4"),Color("d7f8f5"),Color("fff0d5"),Color("ffe6d6"),Color("e1efff")]
var address
var tiles=[]
var flags={}
var exits={}
var floor_mesh
var trails
var light

static func lattice(q):
	return Vector2i(q.x-q.y,q.x+q.y)

static func index(q):
	return Vector2i((Vector2(lattice(q)-FIRST)/Vector2(SPAN)).floor())

static func origin(id):
	return CENTER-(Vector2(FIRST+id*SPAN)+Vector2(SPAN-Vector2i.ONE)*0.5)*STEP

static func spot(uv):
	return Vector2i((uv.x+uv.y)/2,(uv.y-uv.x)/2)

func prepare(e,id):
	address=id
	name="map_%d_%d"%[id.x,id.y]
	var first=FIRST+id*SPAN
	var region=e.zone(spot(first+SPAN/2))
	light=LIGHT[region].lerp(Color.WHITE,0.12*posmod(id.x+id.y,3))
	var ground=[PackedVector2Array(),PackedVector2Array(),PackedColorArray(),PackedInt32Array()]
	var track=[PackedVector2Array(),PackedVector2Array(),PackedColorArray(),PackedInt32Array()]
	var best={}
	for v in range(-9,SPAN.y+10):
		for u in range(-5,SPAN.x+5):
			var axis=first+Vector2i(u,v)
			if (axis.x+axis.y)%2:continue
			var q=spot(axis)
			var inside=e.AREA.has_point(q)
			var local=index(q)==id
			var color=light
			add_cell(ground,e,q,color,false)
			if inside:add_cell(track,e,q,color,true)
			tiles.append(q)
			if not local or not inside:continue
			var free=not e.nav.is_point_solid(q)
			var cell={"walkable":free,"is_water":q in e.waters,"blocks_los":q in e.forest,"is_trigger":q in e.CAMPS}
			flags[q]=cell
			if not free:continue
			for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				var n=spot(axis+2*dir)
				if index(n)==id or not e.AREA.has_point(n) or e.nav.is_point_solid(n):continue
				if e.nav.is_point_solid(Vector2i(n.x,q.y)) or e.nav.is_point_solid(Vector2i(q.x,n.y)):continue
				cell.is_trigger=true
				var distance=absf(v-7.5) if dir.x else absf(u-9.5)
				var cost=distance+float(n not in e.roads)*3+float(n in e.groups)*8
				if cost<best.get(dir,INF):
					best[dir]=cost
					exits[dir]=[q,n]
	floor_mesh=assemble(ground)
	trails=assemble(track)

func add_cell(data,e,q,color,road,overview=false):
	var start=data[0].size()
	var i=e.zone(q)
	var center=float(q in e.roads)
	var alpha=[]
	for d in [Vector2i(-1,-1),Vector2i(1,-1),Vector2i(1,1),Vector2i(-1,1),Vector2i.ZERO]:
		var corner=Vector2(q)+Vector2(d)*0.5
		var u=absf(fposmod(corner.x-corner.y,14)-7)/7
		var v=absf(fposmod(corner.x+corner.y,8)-4)/4
		var tint=color*(0.95+0.05*sin(corner.x+corner.y*0.4))
		var screen=CENTER if overview else e.project(corner)+origin(address)
		var t=smoothstep(0.78,1.13,maxf(absf(screen.x-680)/598,absf(screen.y-377)/255))
		tint*=Color.WHITE.lerp(Color("8392a1"),t)
		var rim=minf(minf(corner.x,corner.y),minf(e.SIZE.x-1-corner.x,e.SIZE.y-1-corner.y))
		tint*=Color("566976").lerp(Color.WHITE,smoothstep(-1.5,0.2,rim))
		tint.a=1
		if road:
			var amount=center+float(q+d in e.roads)+float(q+Vector2i(d.x,0) in e.roads)+float(q+Vector2i(0,d.y) in e.roads)
			tint.a=clampf((amount-0.5)*0.45,0,0.92)
			tint*=Color("fff2db")
		data[0].append(e.project(corner))
		data[1].append(Vector2(0.02+0.96*u,0.05+v*0.9 if road else (i+0.08+v*0.84)*0.2))
		data[2].append(tint)
		alpha.append(tint.a)
	for j in 4:
		if alpha[j]+alpha[(j+1)%4]+alpha[4]>0:data[3].append_array([start+j,start+(j+1)%4,start+4])

func assemble(data):
	if data[3].is_empty():return null
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=data[0]
	arrays[Mesh.ARRAY_TEX_UV]=data[1]
	arrays[Mesh.ARRAY_COLOR]=data[2]
	arrays[Mesh.ARRAY_INDEX]=data[3]
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

func arrow(dir):
	if dir==Vector2i.DOWN:return Vector2(787,664)
	if dir==Vector2i.UP:return Vector2(787,121)
	return CENTER+Vector2(dir)*Vector2(633,254)

func signs(c):
	for dir in exits:
		var p=arrow(dir)
		var d=Vector2(dir)
		var side=d.orthogonal()
		c.draw_circle(p,24,Color("211911be"))
		c.draw_arc(p,24,0,TAU,32,c.GOLD,1.5,true)
		p+=d*sin(c.clock*3)*2
		c.draw_polyline([p+side*11-d*5,p+d*7,p-side*11-d*5],c.GOLD,4,true)
