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

func sides(bottom,top,material):
	for i in 4:
		var j=(i+1)%4
		var a=bottom[i]
		var b=bottom[j]
		if a.x-b.x<0.1:continue
		var c=top[j]
		var d=top[i]
		var shade=0.28 if a.y>b.y else 0.0
		var base=Color(["81756a","873e25","3d415b","583028","50493f"][material]).darkened(shade)
		strip(a,b,c,d,base)
		if material in [0,4]:
			for row in 3:
				var l=a.lerp(d,row/3.0)
				var r=b.lerp(c,row/3.0)
				var u=a.lerp(d,(row+1)/3.0)
				var v=b.lerp(c,(row+1)/3.0)
				canvas.draw_line(l,r,Color("302531"),1.6)
				for k in 5:
					var f=(k+0.5*(row%2))/5.0
					canvas.draw_line(l.lerp(r,f),u.lerp(v,f),Color("392e36"),1.6)
		elif material==1:
			for k in 5:
				var f=(k+0.1)/5.0
				var g=(k+0.9)/5.0
				var l=a.lerp(b,f)
				var r=a.lerp(b,g)
				var u=d.lerp(c,f)
				var v=d.lerp(c,g)
				canvas.draw_line(l,u,Color("311d22"),5)
				if i==2 and k==2:
					strip(l,r,r.lerp(v,0.78),l.lerp(u,0.78),Color("271c21"))
					continue
				var start=l.lerp(u,0.29)
				var end=r.lerp(v,0.29)
				strip(start,end,r.lerp(v,0.8),l.lerp(u,0.8),Color("ffc474").darkened(shade))
				canvas.draw_line(l.lerp(u,0.56),r.lerp(v,0.56),Color("673728"),2)
				canvas.draw_line(start.lerp(end,0.5),u.lerp(v,0.5),Color("693e2b"),2)
		elif material==2:
			for row in range(1,6):
				var f=row/6.0
				canvas.draw_line(a.lerp(d,f),b.lerp(c,f),Color("15162a"),2,true)
				canvas.draw_line(a.lerp(d,f)+Vector2.DOWN,b.lerp(c,f)+Vector2.DOWN,Color("656477"),1,true)
			for k in 21:
				var f=k/20.0
				canvas.draw_line(a.lerp(b,f),d.lerp(c,f),Color("1c1d30"),2,true)
				canvas.draw_line(a.lerp(b,f)+Vector2(1,0),d.lerp(c,f)+Vector2(1,0),Color("888795"),1,true)
			canvas.draw_line(a,b,Color("181324"),8,true)
			canvas.draw_line(a,b,Color("ac875f"),2,true)
		canvas.draw_line(a,d,Color("281f29"),2,true)
		if material==1:
			canvas.draw_line(d.lerp(a,0.15),c.lerp(b,0.15),Color("421c1ae0"),7,true)
			canvas.draw_line(a.lerp(d,0.16),b.lerp(c,0.16),Color("4c2521"),4,true)
			var lantern=d.lerp(c,0.14).lerp(a.lerp(b,0.14),0.44)
			canvas.draw_circle(lantern,10,Color("7c2416"))
			canvas.draw_circle(lantern,8,Color("f7521e"))
			canvas.glow(lantern,4,Color("ffb338"))
			for dy in [-8,8]:
				canvas.draw_line(lantern+Vector2(-5,dy),lantern+Vector2(5,dy),Color("381723"),3)


func roof(p,z,r):
	var rim=ring(p,r,z)
	var peak=ring(p,r*0.18,z+45)
	face(rim,Color("242339"))
	sides(rim,peak,2)
	for i in 4:
		var j=(i+1)%4
		if rim[i].x<=rim[j].x:continue
		for k in 2:
			var end=rim[i] if k==0 else rim[j]
			var inner=end.lerp(rim[j] if k==0 else rim[i],0.24)
			var tip=end+Vector2(7 if k==0 else -7,-10)
			face([end,inner,tip],Color("25203a"))
			canvas.draw_line(inner,tip,Color("281b2c"),5,true)
			canvas.draw_line(inner,tip,Color("e4aa5e"),1.5,true)
			canvas.draw_circle(tip,3,Color("e7b05b"))
	face(peak,Color("595d77"))
	for i in 4:
		canvas.draw_line(peak[i],peak[(i+1)%4],Color("201829"),4,true)

func shadow(anchor):
	var p=Vector2(anchor)+Vector2.ONE*0.5
	for i in 3:
		var points=ring(p,1.04+i*0.04,0)
		for k in 4:points[k]+=Vector2(12+i*5,6+i*2)
		face(points,Color("22142737"))

func house(anchor,tower):
	var p=Vector2(anchor)+Vector2.ONE*0.5
	var h=53 if tower else 20
	sides(ring(p,0.99,0),ring(p,0.81,h),0)
	sides(ring(p,0.81,h),ring(p,0.81,h+72),1)
	roof(p,h+72,1.04)
	if tower:
		sides(ring(p,0.46,h+100),ring(p,0.46,h+141),1)
		roof(p,h+141,0.67)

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
			var color=Color("524237") if top[i].y>top[j].y else Color("362d31")
			strip(bottom[i],bottom[j],top[j],top[i],color)
			for k in 4:
				var f=k/4.0
				canvas.draw_line(bottom[i].lerp(bottom[j],f),top[i].lerp(top[j],f),color.lightened(0.11),2)
			canvas.draw_line(top[i],top[j],Color("ceab74"),3,true)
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
		# One gate provides a fixed landmark when orbiting the field.
		var gate=side==[3,2,0,1,2][m]
		if gate:outskirts.append([origin+normal*6.65,9,side])
		for i in range(-8,8):
			if gate and abs(i)<=1:continue
			var n=posmod(i*13+side*7+m*5,19)
			var at=origin+normal*(8.8+0.19*(n%5))+tangent*i
			var kind=5 if m==1 or n%3==0 else 7
			if m in [2,3,4]:
				var center=[-4,3,5,-2][side]
				if i==center:
					kind=0 if m==3 else 1
				elif abs(i-center)<2:continue
				elif m==4:
					if i%3!=0:continue
					kind=4
				elif m==2:kind=2 if n%3 else 5
			outskirts.append([at,kind,1.0 if kind==4 else 1.22+n*0.023])
		for i in range(-5,6):
			var n=posmod(i*17+side*5+m,13)
			var at=origin+normal*6.35+tangent*i
			if m>=2:
				if abs(i)>1:outskirts.append([at,8,side])
				if abs(i)==2:outskirts.append([at+normal*0.65,4 if m==4 else 6,1.0])
				elif abs(i)==5 and m!=4:outskirts.append([at+normal*0.85,7 if m==3 else 2,1.25])
			elif n%3 and (not gate or abs(i)>1):
				var kind=2
				if n%4==1:kind=5 if m==1 else 7
				outskirts.append([at+normal*n*0.065,kind,0.85+n*0.025])

func gateway(q,side):
	var d=Vector2.UP.rotated(side*PI/2)
	for signum in [-1,1]:
		var post=q+d*signum*1.32
		sides(ring(post,0.18,0),ring(post,0.16,24),0)
		sides(ring(post,0.115,24),ring(post,0.105,148),3)
		canvas.draw_line(project(post,25),project(post,144),Color("ce4828"),9*zoom(),true)
		canvas.draw_line(project(post,118),project(post,124),Color("ffc668"),14*zoom(),true)
	for h in [105,145]:
		var r=1.62 if h==105 else 1.93
		var a=project(q-d*r,h)
		var b=project(q+d*r,h)
		canvas.draw_line(a,b,Color("3e1c25"),17*zoom(),true)
		canvas.draw_line(a,b,Color("b93820"),10*zoom(),true)
	var line=PackedVector2Array()
	for i in range(-8,9):line.append(project(q+d*i*0.27,157+12*pow(i/8.0,4)))
	canvas.draw_polyline(line,Color("221e2c"),16*zoom(),true)
	canvas.draw_polyline(line,Color("dc9548"),2*zoom(),true)
	canvas.draw_line(project(q,108),project(q,144),Color("df9a4d"),24*zoom(),true)
	canvas.draw_line(project(q,111),project(q,141),Color("292030"),19*zoom(),true)
	canvas.draw_circle(project(q,126),6*zoom(),Color("ffcf64"))

func scenery(item):
	var q=item[0]
	var id=item[1]
	var p=project(q)
	if p.x < -225 or p.x>1585 or p.y < -90 or p.y>1000:return
	if id<2:
		shadow(q-Vector2.ONE*0.5)
		house(q-Vector2.ONE*0.5,id==1)
		return
	if id==9:
		gateway(q,item[2])
		return
	if id==8:
		var d=Vector2.UP.rotated(item[2]*PI/2)*0.5
		for h in [16,35]:
			var a=project(q-d,h)
			var b=project(q+d,h)
			canvas.draw_line(a,b,Color("391d23"),8,true)
			canvas.draw_line(a,b,Color("ab5430"),4,true)
		for end in [q-d,q+d]:
			canvas.draw_line(project(end),project(end,48),Color("46232a"),10*zoom(),true)
			canvas.draw_circle(project(end,48),5*zoom(),Color("d9a448"))
		return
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
