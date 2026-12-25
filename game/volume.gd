extends RefCounted

# Orthographic world. Horizontal coordinates are tiles, Z is vertical pixels.
var canvas
var yaw=0.0
var compact=false
const CORNERS=[Vector2(-1,1),Vector2(-1,-1),Vector2(1,-1),Vector2(1,1)]

func zoom():
	if canvas and canvas.mode=="maker":return 0.68
	return 0.76 if compact else 1.0

func project(q,z=0.0):
	var d=(Vector2(q)-Vector2(3,3)).rotated(yaw)
	return Vector2(680,324 if canvas.mode=="maker" else (302 if compact else 382))+Vector2((d.x-d.y)*72,(d.x+d.y)*31-z)*zoom()

func ring(center,r,z):
	var points=PackedVector2Array()
	for d in CORNERS:points.append(project(center+d*r,z))
	return points

func face(points,color):
	canvas.draw_colored_polygon(points,color)

func strip(a,b,c,d,color):
	face([a,b,c,d],color)

func ground(q,height,drop):
	var top=ring(Vector2(q),0.5,height)
	var m=canvas.stage
	var uv=PackedVector2Array()
	for corner in CORNERS:
		uv.append(tile_uv(q,corner*0.5,FLOOR[m],1+posmod(hash(q),3)))
	if drop>0:
		var bottom=ring(Vector2(q),0.5,height-drop)
		for i in 4:
			var j=(i+1)%4
			if top[i].x<=top[j].x:continue
			var neighbor=q+Vector2i((CORNERS[i]+CORNERS[j])*0.5)
			var base=canvas.visual_height(neighbor) if neighbor in canvas.diamonds else 0
			if base>=height:continue
			bottom[i]=top[i]+Vector2(0,(height-base)*zoom())
			bottom[j]=top[j]+Vector2(0,(height-base)*zoom())
			# Sample the rocky half of the sheet. Shared top and bottom
			# vertices keep the grass lip attached as the camera rotates.
			var left=0.505+0.105*posmod(q.x+2*q.y+i,2)
			var right=left+0.37
			var y=0.006+0.5*(m%2)
			var end_y=y+minf(0.48,0.21+(height-base-22)*0.005)
			var coords=PackedVector2Array([Vector2(right,end_y),Vector2(left,end_y),Vector2(left,y),Vector2(right,y)])
			var shade=Color.WHITE if top[i].y>top[j].y else Color("dcccb9")
			if m in [1,4]:shade*=Color("bfbde1")
			var shadow=Vector2(0,8*zoom())
			canvas.draw_polygon([bottom[i],bottom[j],bottom[j]+shadow,bottom[i]+shadow],[Color("24150b77"),Color("24150b77"),Color.TRANSPARENT,Color.TRANSPARENT])
			canvas.draw_polygon([bottom[i],bottom[j],top[j],top[i]],[shade],coords,canvas.BANKS)
	canvas.draw_polygon(top,[LIGHT[m]],uv,TILES)

const TILES=preload("res://tiles.png")
# Atlas rows, in mission order. Paths use the same lattice as the ground.
const FLOOR=[0,1,3,0,1]
const ROAD=[3,2,0,2,2]
const LIGHT=[Color.WHITE,Color("abd5ed"),Color("ffddbb"),Color("f8bd93"),Color("c5b4f4")]
var floor_mesh
var river={}
var cached_stage=-1

func path_weight(p,m):
	var distance=0.0
	match m:
		0:distance=absf(p.y-3-1.5*sin(p.x*0.66))
		1:distance=absf(p.x-3+sin(p.y*0.85))
		2:distance=minf(absf(p.x+p.y-6),absf(p.x-p.y-2))*0.68
		3:distance=minf(absf(p.x-3),absf(p.y-3))
		4:distance=minf(absf(p.x+p.y-6)*0.71,maxf(absf(p.x-3),absf(p.y-3))-1.6)
	return 1.0-smoothstep(0.37,1.27,distance)

func mirror(q):
	return Vector2(1-2*posmod(q.x,2),1-2*posmod(q.y,2))

func tile_uv(q,d,row,col):
	return (Vector2(col,row)+Vector2.ONE*0.5+d*mirror(q)*0.94)*0.25

# Adjacent edges share UVs and road opacity. Only cell interiors vary.
func bake(m):
	var vertices=PackedVector2Array()
	var coords=PackedVector2Array()
	var colors=PackedColorArray()
	var indices=PackedInt32Array()
	for layer in 3:
		for x in range(-13,20):
			for y in range(-13,20):
				var q=Vector2i(x,y)
				var variant=1+posmod(hash(q),3) if layer==1 else 0
				if layer==2:variant=[0,1,0,2,3][m]
				var row=ROAD[m] if layer==2 else FLOOR[m]
				var start=vertices.size()
				for j in 3:
					for i in 3:
						var d=Vector2(i-1,j-1)*0.5
						var p=Vector2(q)+d
						vertices.append(p)
						coords.append(tile_uv(q,d,row,variant))
						var opacity=1.0
						if layer==1:opacity=0.95 if d==Vector2.ZERO else 0.0
						if layer==2:opacity=path_weight(p,m)
						colors.append(Color(LIGHT[m],opacity))
						if i<2 and j<2:
							var k=start+j*3+i
							indices.append_array([k,k+1,k+3,k+1,k+4,k+3])
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_TEX_UV]=coords
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_INDEX]=indices
	floor_mesh=ArrayMesh.new()
	floor_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	cached_stage=m

func landscape():
	var o=project(Vector2.ZERO)
	canvas.draw_mesh(floor_mesh,TILES,Transform2D(project(Vector2.RIGHT)-o,project(Vector2.DOWN)-o,o),Color.WHITE)
	for q in river:
		if q in canvas.diamonds:continue
		var p=project(q)
		if Rect2(-90,-60,1540,840).has_point(p):
			canvas.water_tile(q,p,ring(Vector2(q),0.5,0))

func extend_river(m):
	river.clear()
	var cells=canvas.Fields.stream(m)
	for q in cells:river[q]=true
	var axis=canvas.Fields.river_axis(m)
	for side in [-1,1]:
		var q=cells.front() if side<0 else cells.back()
		for i in 14:
			q+=axis*side
			if q in canvas.depth_order:break
			river[q]=true
			if i in [2,6,10]:
				q+=Vector2i(axis.y,axis.x)*side*(-1 if i==6 else 1)
				river[q]=true

var outskirts=[]
func populate():
	outskirts.clear()
	var m=canvas.stage
	if cached_stage!=m:bake(m)
	if canvas.custom:river.clear()
	else:extend_river(m)
	for side in 4:
		var normal=Vector2.RIGHT.rotated(side*PI/2)
		var tangent=normal.orthogonal()

		for i in range(-8,8):
			var n=posmod(i*13+side*7+m*5,19)
			var at=(Vector2(3,3)+normal*(9+n%2)+tangent*i).round()
			if Vector2i(at) in river:continue
			outskirts.append([at,5 if m==1 or n%3==0 else 7,1.1+n*0.024])

func scenery(item):
	var q=item[0]
	var id=item[1]
	var p=project(q)
	if p.x < -225 or p.x>1585 or p.y < -90 or p.y>1000:return
	var s=item[2]*zoom()
	canvas.draw_set_transform(p,0,Vector2(s,s*0.32))
	canvas.draw_circle(Vector2.ZERO,51,Color("21142372"))
	canvas.draw_set_transform(p,0,Vector2.ONE*s)
	if id==7:
		canvas.draw_texture_rect_region(canvas.TEMPLE,Rect2(-86,-134,172,164),Rect2(626,625,625,610))
	elif id==6:
		canvas.draw_texture_rect_region(canvas.TEMPLE,Rect2(-32,-82,64,102),Rect2(116,630,388,600))
		canvas.glow(Vector2(0,-39),6,canvas.GOLD)
	else:
		var size=139 if id==2 else 157
		canvas.Fields.prop(canvas,id,Vector2.ZERO,Vector2(size,size))
	canvas.draw_set_transform(Vector2.ZERO)
