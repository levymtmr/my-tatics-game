extends RefCounted

# Orthographic world. Horizontal coordinates are tiles, Z is vertical pixels.
var canvas
var yaw=0.0
var compact=false
const CORNERS=[Vector2(-1,1),Vector2(-1,-1),Vector2(1,-1),Vector2(1,1)]

func zoom():
	return 0.76 if compact else 1.0

func project(q,z=0.0):
	var d=(Vector2(q)-Vector2(3,3)).rotated(yaw)
	return Vector2(680,302 if compact else 382)+Vector2((d.x-d.y)*72,(d.x+d.y)*31-z)*zoom()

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
		var t=Vector2(q)+corner*0.5-Vector2(3,3)
		uv.append(soil_uv(Vector2(t.x-t.y,t.x+t.y)))
	if drop>0:
		var bottom=ring(Vector2(q),0.5,height-drop)
		for i in 4:
			var j=(i+1)%4
			if top[i].x<=top[j].x:continue
			var neighbor=q+Vector2i((CORNERS[i]+CORNERS[j])*0.5)
			if neighbor in canvas.diamonds and canvas.elevation(neighbor)>=height:continue
			# Sample the rocky half of the sheet. Shared top and bottom
			# vertices keep the grass lip attached as the camera rotates.
			var left=0.505+0.105*posmod(q.x+2*q.y+i,2)
			var right=left+0.37
			var y=0.006+0.5*(m%2)
			var coords=PackedVector2Array([Vector2(right,y+0.21),Vector2(left,y+0.21),Vector2(left,y),Vector2(right,y)])
			var shade=Color.WHITE if top[i].y>top[j].y else Color("dcccb9")
			if m in [1,4]:shade*=Color("bfbde1")
			var shadow=Vector2(0,8*zoom())
			canvas.draw_polygon([bottom[i],bottom[j],bottom[j]+shadow,bottom[i]+shadow],[Color("24150b77"),Color("24150b77"),Color.TRANSPARENT,Color.TRANSPARENT])
			canvas.draw_polygon([bottom[i],bottom[j],top[j],top[i]],[shade],coords,canvas.BANKS)
	var tint=Color.WHITE if height==0 else Color("fff6c3")
	canvas.draw_polygon(top,[tint],uv,canvas.CLEARING if m==0 else canvas.Fields.SKY)

# The dirt, its raised patches and the outskirts share the same world UVs.
func soil_uv(t):
	var sample=Vector2(0.5+t.x*0.038,0.54+t.y*0.032)
	var m=canvas.stage
	if m==2:sample.y=0.59+t.y*0.022
	if m>0:sample=(sample+Vector2((m-1)%2,int((m-1)/2)))*0.5
	return sample

func landscape():
	var tex=canvas.CLEARING if canvas.stage==0 else canvas.Fields.SKY
	for x in range(-1,2):
		for y in range(-1,2):
			var points=PackedVector2Array()
			var uv=PackedVector2Array()
			for d in CORNERS:
				var t=Vector2(x,y)*14+d*7
				points.append(project(Vector2(3,3)+Vector2(t.x+t.y,t.y-t.x)*0.5))
				uv.append(soil_uv(d*Vector2(1 if x==0 else -1,1 if y==0 else -1)*7))
			canvas.draw_polygon(points,[Color.WHITE],uv,tex)

var outskirts=[]
func populate():
	outskirts.clear()
	var m=canvas.stage
	for side in 4:
		var normal=Vector2.RIGHT.rotated(side*PI/2)
		var tangent=normal.orthogonal()
		var origin=Vector2(3,3)
		for i in range(-8,8):
			var n=posmod(i*13+side*7+m*5,19)
			var at=Vector2(3,3)+normal*(8.7+0.16*(n%5))+tangent*i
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
