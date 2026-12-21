extends RefCounted

# Orthographic world. Horizontal coordinates are tiles, Z is vertical pixels.
var canvas
var yaw=0.0
var compact=false
const CORNERS=[Vector2(-1,1),Vector2(-1,-1),Vector2(1,-1),Vector2(1,1)]

func project(q,z=0.0):
	var d=(Vector2(q)-Vector2(3,3)).rotated(yaw)
	return Vector2(680+(d.x-d.y)*72,(302 if compact else 382)+(d.x+d.y)*(23 if compact else 31)-z*(0.8 if compact else 1.0))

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
		var sample=Vector2(0.5+(t.x-t.y)*0.038,0.54+(t.x+t.y)*0.032)
		if m>0:sample=(sample+Vector2((m-1)%2,int((m-1)/2)))*0.5
		uv.append(sample)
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
