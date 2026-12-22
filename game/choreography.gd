extends RefCounted

# Draw tapered ink strokes with variable line weight. Each stroke has its
# own timing and a fine lit edge, even on the mobile compatibility renderer.
static func brush(c,points,width,color):
	for i in range(1,points.size()):
		var a=points[i-1]
		var b=points[i]
		if a.is_equal_approx(b):continue
		var weight=sin(PI*(i-0.5)/points.size())
		c.draw_line(a,b,color,maxf(0.6,width*weight),true)

static func puff(c,p,f,scale=1.0):
	if f<=0 or f>=1:return
	var fade=1-smoothstep(0.38,1.0,f)
	for i in 11:
		var n=Vector2.from_angle(i*2.4)
		var q=p+(n*(11+sqrt(f)*(23+i%4*7))-Vector2(0,f*28))*scale
		var r=(13+i%5*3)*scale*sqrt(fade)
		c.draw_circle(q,r+1,Color("45394a",fade))
		c.draw_circle(q,r,Color("b6abac",fade))
		c.draw_circle(q-Vector2(0.13,0.24)*r,r*0.79,Color("fff2d8",fade))
		c.draw_circle(q+n*r*1.6,r*0.2,Color("fae9cb",fade))

static func twin(c,u,p,face,pose,scale=1.0):
	c.draw_set_transform(p+Vector2(0,37*scale),0,Vector2(scale,scale*0.28))
	c.draw_circle(Vector2.ZERO,31,Color("1413218c"))
	c.draw_set_transform(p,0,Vector2(face,1)*scale)
	c.ninja(u,Rect2(-49,-51,98,98),pose)
	c.draw_set_transform(Vector2.ZERO)

static func clones(c,u,a,b,t):
	var side=1 if b.x>=a.x else -1
	for j in 2:
		var sign_x=side*(1 if j==0 else -1)
		var start=a+Vector2(sign_x*77,-9 if j==0 else 1)
		var end=b+Vector2(-sign_x*51,0)
		var born=0.11+j*0.064
		var run=smoothstep(0.33+j*0.036,0.60,t)
		var p=start.lerp(end,run)
		p.y-=sin(run*PI)*(18 if j==0 else 88)
		var face=side if run<0.78 else sign_x
		if t>born+0.035 and t<0.69:
			var pose=1.0 if run==0 else (2.0+int(t*22)%2 if run<0.83 else 4.0)
			twin(c,u,p,face,pose)
		puff(c,start,(t-born)/0.23)
		puff(c,end,(t-0.65)/0.22)
		if j==1:
			var guard=a+Vector2(47,-7)
			if t>=0.875:twin(c,u,guard,1,1.0)
			puff(c,guard,(t-0.82)/0.18,0.74)

static func sphere(c,p,t,size,fade):
	if size<0.5 or fade<=0:return
	for layer in 5:
		c.draw_circle(p,size*(1.35-layer*0.22),Color(["58cfff","114688","268ee1","51dfff","ebffff"][layer],fade*(0.23 if layer==0 else 0.95)))
	for i in 10:
		var path=PackedVector2Array()
		for j in 16:
			var theta=t*26+i*2.4+j*0.25
			var v=Vector2(cos(theta),sin(theta)*0.52).rotated(i*2.1+t*7)
			path.append(p+v*size*(0.45+i%4*0.21))
		brush(c,path,2.1,Color("edffff" if i%2 else "89fbff",fade))

static func lightning(c,p,t,r,fade):
	for i in 7:
		var ray=Vector2.from_angle(i*TAU/7+floor(t*21)*0.61)
		var path=PackedVector2Array([p])
		for j in range(1,6):
			var offset=sin(i*17+floor(t*38)+j*43)*0.22
			path.append(p+(ray*(j*0.19)+ray.orthogonal()*offset)*r)
		c.draw_polyline(path,Color("386dda",fade),5,true)
		c.draw_polyline(path,Color("dcffff",fade),1.6,true)
	c.draw_circle(p,r*0.21,Color("e9ffff",fade))

static func contact(c,id,pos,b,t):
	var hit=clampf((t-0.6)/0.4,0,1)
	var p=pos.move_toward(b,32).lerp(b,smoothstep(0.53,0.6,t))
	var f=smoothstep(0.02,0.32,t)*(1-hit)
	if id==6:sphere(c,p,t,(21+hit*65)*f,1-hit)
	elif id==20:lightning(c,p,t,(44+hit*90)*f,1-hit)
	else:
		var count=6 if id==10 else 1
		for i in count:
			var swing=(t-0.42-i*0.035)/0.21
			if swing<0 or swing>1:continue
			var arc=PackedVector2Array()
			for j in 15:
				var angle=(swing-j*0.03)*3-1.5+i*PI
				arc.append(b+Vector2(cos(angle)*48,sin(angle)*30).rotated(i*0.79))
			brush(c,arc,9,Color("a54825"))
			brush(c,arc,5,Color("ffe594"))

static func mark(c,a,dest,t):
	var q=a.lerp(dest,smoothstep(0.18,0.42,t))
	var d=a.direction_to(dest)
	if t<0.18:return
	if t<0.55:
		var side=d.orthogonal()
		c.draw_line(q-d*24,q,Color("422336"),7,true)
		c.draw_line(q-d*19,q,Color("ffcd5e"),3,true)
		for k in [-1,0,1]:
			var tip=q+d*(19-abs(k)*10)+side*k*13
			c.draw_colored_polygon([q-side*5,tip,q+side*5],Color("fff4c5"))
		c.draw_arc(q-d*26,5,0,TAU,14,c.GOLD,2,true)
	if t>0.41 and t<0.74:
		for p in [a,dest]:
			var strength=sin((t-0.41)/0.33*PI)
			for i in 7:
				var v=Vector2.from_angle(i*2.4)
				var s=p+v*9
				var end=p+v*Vector2(76,43)*strength
				c.draw_colored_polygon([s-v.orthogonal()*3,end,s+v.orthogonal()*3],Color("ffe598",strength))

static func prepare(c,id,a,d,t,color):
	var f=t/0.32
	var palm=a+d*24
	for i in 9:
		var path=PackedVector2Array()
		for j in 7:
			var h=fmod(f+i*0.13,1.0)+j*0.035
			var v=Vector2.from_angle(i*2.4+h*1.8)
			var p=palm+v*(1-h)*43
			if id in [8,11,13,21,24]:p=palm+Vector2(v.x*41,36-h*33)
			if id in [0,18,26]:p=palm+Vector2(v.x*18,-h*34)
			path.append(p)
		brush(c,path,3,Color(color,sin(f*PI)))
	if id in [1,5,29]:lightning(c,palm,t,19*f,f)
	elif id in [2,3,19,25,28]:sphere(c,palm,t,10*f,f)

static func impact(c,id,b,h,color):
	if h>=1:return
	for i in 14:
		var v=Vector2.from_angle(i*2.4)
		var path=PackedVector2Array()
		for j in 7:
			var f=sqrt(h)+j*0.055
			var ray=v.rotated(f*1.9) if id in [6,22,28] else v
			var p=b+ray*(12+f*(29+i%5*10))
			if id in [3,19,25]:p.y-=f*f*38
			if id in [8,11,13,24]:p.y+=f*f*46
			path.append(p)
		brush(c,path,5,Color(color,1-h))
		brush(c,path,1.6,Color("fff4d1",1-h))

static func sand(c,id,a,b,t,travel,hit):
	var fade=1-hit
	for band in 4:
		var path=PackedVector2Array()
		for j in 35:
			var f=j/34.0
			var progress=travel*f
			var theta=t*9+band*1.57+f*6.1
			var r=(26 if id==8 else 62)*progress
			var p=a.lerp(b,smoothstep(0.0,0.76,progress))+Vector2(0,33)
			p+=Vector2(cos(theta)*r,(sin(theta)*12-f*75)*progress)
			path.append(p)
			if j%2==0:c.draw_circle(p+Vector2(sin(j*23)*15,cos(j)*16+hit*31),2+j%3,Color("dda354",fade))
		brush(c,path,18,Color("613325",fade))
		brush(c,path,14,Color("c2813f",fade))
		brush(c,path,5,Color("ffdf88",fade))

static func crystal(c,id,a,b,t,travel,hit):
	for i in 10:
		var v=Vector2.from_angle(i*TAU/10)
		var p=a.lerp(b,travel)+v*(1-travel)*53
		var d=a.direction_to(b)
		if id==12:
			p=b+v*(travel*38+hit*25)
			d=v.rotated(t*3)
		elif id==14:
			p+=v*24
			d=d.rotated(0.55*sin(i+t*21))
		else:p+=v*hit*53
		var tip=p+d*(26 if id==12 else 19)
		var base=p-d*16
		for side in [-1,1]:
			var mid=p+d.orthogonal()*side*(10 if id==12 else 5)
			var hue=("4f276f" if side<0 else "be86ed") if id==14 else ("3164ad" if side<0 else "96e8fc")
			c.draw_colored_polygon([tip,mid,base],Color(hue,1-hit))
			c.draw_line(mid,tip,Color("ddfaff",1-hit),1.5,true)
		c.draw_line(base,tip,Color("ffffff",1-hit),1.4,true)
		if hit>0 and id!=14:
			c.draw_circle(b+v*(21+hit*48)+Vector2(0,19),17,Color("bbebff",0.24*sin(hit*PI)))
