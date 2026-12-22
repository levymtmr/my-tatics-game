extends RefCounted

static func draw(c,id,a,b,p,t,travel,hit,color):
	var ink=Color(color,1-hit)
	var shine=Color(Color.WHITE,1-hit)
	var axis=a.direction_to(b)
	var cross=axis.orthogonal()
	match id:
		18,26:
			var count=1 if id==18 else 7
			for k in count:
				var mouth=a+Vector2(19 if axis.x>=0 else -19,-15)
				var q=mouth.lerp(b,travel) if count==1 else b+Vector2((k-3)*21,-(1-travel)*(96+22*(k%3)))
				var dir=axis if count==1 else Vector2.DOWN
				for w in range(-2,3):
					var flame=PackedVector2Array()
					var size=1.0 if count==1 else 0.43
					for j in 11:
						var offset=w*8+sin(t*35+j*0.75+k+w)*j*0.9
						flame.append(q+(dir.orthogonal()*offset-dir*j*(6+cos(w*9)*2))*size)
					c.Motion.brush(c,flame,16*size,Color("b22d1a",1-hit))
					c.Motion.brush(c,flame,9*size,Color("ffac32",1-hit))
				for i in range(12,-1,-1):
					var tail=q-dir*i*(5 if count==1 else 3)+dir.orthogonal()*sin(t*37+k+i)*i*0.65
					c.draw_circle(tail,maxf(1,13-i)*(1.9 if count==1 else 0.72),ink)
				c.draw_circle(q,16 if count==1 else 6,Color(c.GOLD,1-hit))
				c.draw_circle(q,9 if count==1 else 3,shine)
		19:
			var r=7+travel*44+hit*10
			c.draw_circle(p,r,Color("21649d",0.36*(1-hit)))
			c.draw_arc(p,r,0,TAU,56,Color("132f61",1-hit),4,true)
			c.draw_arc(p,r-2,0,TAU,56,ink,3,true)
			for k in 14:
				var theta=k*2.4+t*4
				var spot=p+Vector2(sin(theta*2)*0.5,cos(theta)*0.7)*r
				c.draw_arc(spot,2+k%4,0,TAU,14,shine,1,true)
				c.draw_arc(p,r*(0.8+k%3*0.05),theta,theta+0.35,10,shine,2,true)
		28:
			var r=16+travel*52
			for k in 7:
				var path=PackedVector2Array()
				var y=(k-3)/3.5
				for j in 30:
					var theta=j*0.17+t*28+k
					path.append(a+Vector2(cos(theta)*sqrt(1-y*y),y+sin(theta)*0.21)*r)
				c.Motion.brush(c,path,9,Color("1e72cc",1-hit))
				c.Motion.brush(c,path,4,shine)
		29:
			for side in [-1,1]:
				var bolt=PackedVector2Array()
				for j in 19:
					var f=j/18.0
					bolt.append(a.lerp(p,f)+cross*sin(f*PI)*sin(j*38+t*145)*30*side)
				c.draw_polyline(bolt,ink,7,true)
				c.draw_polyline(bolt,shine,2,true)
				c.draw_colored_polygon([p+axis*26,p+cross*side*21-axis*27,p+cross*side*6-axis*10],ink)
				c.draw_circle(p+cross*side*6,3,shine)
		21:
			for k in [-1,1]:
				var path=PackedVector2Array()
				for j in 24:
					var f=j/23.0
					path.append(a.lerp(p,f)+Vector2(0,31)+cross*k*sin(f*PI)*sin(t*21+f*7)*22)
				c.draw_polyline(path,Color("170f2a",1-hit),11,true)
				c.draw_polyline(path,ink,2,true)
				c.draw_arc(p+Vector2(0,25),32-hit*18,k*PI+t*6,k*PI+t*6+2.8,25,ink,4,true)
		22:
			for i in 4:
				var spin=t*24+i*PI/2
				var d=Vector2.from_angle(spin)
				c.draw_colored_polygon([p-d*5,p+d*45,p+d.orthogonal()*14],ink)
				c.draw_arc(p,42,spin-1.2,spin,13,shine,2,true)
		23:
			for i in 35:
				var q=a.lerp(b,clampf(travel*1.4-i*0.012,0,1)*(1-hit))
				q+=Vector2(sin(i*17+t*14)*49,cos(i+t*20)*33)
				c.draw_circle(q,4,Color("192132",1-hit))
				c.draw_line(q-Vector2(4,3),q+Vector2(3,1),ink,2)
		24:
			for i in 9:
				var base=b+Vector2((i-4)*21,32+sin(i*12)*16)
				var tip=base+Vector2(sin(i)*23,-(60+i%3*19)*smoothstep(0.05*i,0.72+i*0.03,travel))
				c.draw_colored_polygon([base-Vector2(11,0),tip,base+Vector2(11,0)],Color("694734",1-hit))
				c.draw_line(base,tip,ink,4,true)
				for k in [-1,1]:
					var node=base.lerp(tip,0.62)
					c.draw_colored_polygon([node,node+Vector2(k*22,-15),node+Vector2(k*13,0)],ink)
		25:
			var deep=Color("154e8f",1-hit)
			for i in range(36,-1,-1):
				var f=i/36.0
				var q=a.lerp(p,1-f)+cross*sin(f*8-t*12)*35*sin(f*PI)
				var r=18-f*14
				c.draw_circle(q,r+2,deep)
				c.draw_circle(q,r,ink)
				c.draw_circle(q+cross*r*0.38,r*0.54,Color("227ac3",1-hit))
				c.draw_circle(q-cross*r*0.68,2.3,shine)
				if i%3==0:
					c.draw_arc(q,r*0.85,axis.angle()-1.0,axis.angle()+0.9,9,shine,1.5,true)
					c.draw_colored_polygon([q-cross*r*0.8,q-cross*r*1.65-axis*11,q-cross*r*0.7-axis*12],ink)
			for side in [-1,1]:
				var horn=p+cross*side*15
				c.draw_colored_polygon([p,horn-axis*38+cross*side*21,horn+axis*6],shine)
				c.draw_colored_polygon([p+axis*34,p+axis*7+cross*side*23,p-axis*18+cross*side*12,p-axis*20],deep)
				c.draw_colored_polygon([p+axis*32,p+axis*6+cross*side*19,p-axis*16+cross*side*11,p-axis*18],ink)
				var eye=p+axis*5+cross*side*10
				c.draw_circle(eye,6,deep)
				c.draw_circle(eye,4,Color(c.GOLD,1-hit))
				var whisker=PackedVector2Array()
				for k in 19:
					whisker.append(p+axis*(23-3*k)+cross*side*(5+1.35*k+sin(k*0.4+t*12)*5))
				c.draw_polyline(whisker,shine,2,true)
			c.draw_line(p+axis*24,p+axis*36,deep,8,true)
		27:
			var eye=PackedVector2Array()
			for i in 48:
				var angle=TAU*i/48
				eye.append(p+Vector2(cos(angle)*56,sin(angle)*25*travel))
			if travel>0:
				c.draw_colored_polygon(eye,Color("20132e",1-hit))
				c.draw_arc(p,19,0,TAU,36,ink,5,true)
				for k in 5:
					var ray=Vector2.from_angle(k*TAU/5+t*9)
					c.draw_circle(p+ray*13,4,ink)
				c.draw_circle(p,5,shine)
