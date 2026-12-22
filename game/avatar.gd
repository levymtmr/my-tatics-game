extends SubViewport

const HAIR=["463040","a0352a","e6d4b5","5362a3","c76d31","15796f","dc85a6","ecc046","22212c"]
const CLOTH=["186298","bb3234","8253b7","387a48","544556","dc7929","e0dcca","16a6ac","29253a","e9b440"]
const SKIN=["ffca91","c88459","884938","f9dbb6"]
const SIDE=256
# Neck anchors and cuts in percent of each original frame, left to right.
# Keep trailing hair with the head and scarves with the jacket.
const CUTS=[
[[63,43,0,28,42,32,52,34,60,44,72,47,84,36,100,36],
[76,50,0,20,51,36,63,39,72,51,86,54,100,43],
[76,50,0,22,51,39,63,40,72,51,86,54,100,43],
[65,50,0,27,41,35,52,36,61,51,75,54,100,43],
[65,50,0,27,41,35,52,36,61,51,75,54,100,43],
[60,49,0,23,40,35,50,40,57,50,69,53,81,47,100,45]],
[[57,41,0,47,25,46,37,35,46,34,54,43,65,45,74,35,78,17,100,15],
[74,49,0,39,33,36,51,38,61,40,71,50,84,52,100,38],
[74,49,0,40,36,37,58,41,71,50,84,52,100,38],
[60,49,0,45,29,43,41,39,52,43,59,51,70,52,82,29,100,25],
[64,49,0,49,32,47,46,43,55,44,63,52,73,53,84,26,100,24],
[54,42,0,43,25,40,38,34,46,39,57,44,66,43,75,32,100,28]],
[[56,40,0,41,35,39,49,41,59,44,70,42,100,35],
[66,45,0,34,45,37,57,43,71,49,100,41],
[66,45,0,34,45,37,57,43,71,49,100,41],
[60,46,0,39,46,43,61,49,73,48,100,40],
[60,46,0,39,46,43,61,49,73,48,100,40],
[56,42,0,38,37,39,50,42,62,45,70,42,100,34]],
[[64,46,0,37,38,38,50,33,56,44,71,50,100,42],
[70,46,0,38,48,39,59,38,66,47,78,50,100,43],
[60,49,0,35,38,37,49,39,57,50,69,52,100,44],
[66,49,0,35,41,37,53,40,63,51,74,53,100,36]],
[[63,49,0,23,34,28,48,39,62,51,74,55,100,42],
[70,49,0,13,32,18,54,39,68,51,79,55,100,41],
[61,45,0,31,39,35,52,45,69,50,100,37],
[61,45,0,31,39,35,52,45,69,50,100,37]],
[[65,45,0,62,24,56,44,43,58,40,69,49,100,41],
[74,46,0,55,25,52,51,41,64,42,76,50,100,42],
[64,45,0,68,30,60,47,44,58,42,69,49,100,41],
[64,45,0,68,30,60,47,44,58,42,69,49,100,41]]
]
var frames=[]
var last=[]

func _init():
	size=Vector2i(SIDE*3,SIDE*2)
	transparent_bg=true
	disable_3d=true
	render_target_update_mode=SubViewport.UPDATE_DISABLED
	for i in 6:
		var frame=Node2D.new()
		frame.position=Vector2(i%3,int(i/3))*SIDE
		frames.append(frame)
		add_child(frame)
		for layer in 2:
			var part=Polygon2D.new()
			part.material=ShaderMaterial.new()
			part.material.shader=preload("res://palette.gdshader")
			frame.add_child(part)

func configure(c,s):
	var key=s.slice(1,5)+s.slice(7)
	if last==key:return
	last=key
	for i in 6:
		var neck=piece(c,s,i,false,Vector2.ZERO)
		piece(c,s,i,true,neck)
	render_target_update_mode=SubViewport.UPDATE_ONCE

func piece(c,s,i,head,neck):
	var model=s[1] if head else s[7]
	var part=frames[i].get_child(int(head))
	var pose=[0,0,1,2,3,3][i] if model>=3 else i
	var cut=CUTS[model][pose]
	var anchor=Vector2(cut[0],cut[1])
	var pixels=256
	var index=i-1
	part.texture=c.MOTION
	if model>=3:
		part.texture=c.CLANS
		index=pose
	elif i in [0,5]:
		part.texture=c.NINJAS if i==0 else c.STRIKE
		pixels=512
		index=0
	var origin=Vector2(model%3*512,0)+Vector2(index%2,int(index/2))*pixels
	var points=PackedVector2Array()
	for j in range(2,cut.size(),2):points.append(Vector2(cut[j],cut[j+1]))
	var edge=0 if head else 100
	points.append(Vector2(100,edge))
	points.append(Vector2(0,edge))
	var uv=PackedVector2Array()
	for p in points:uv.append(origin+p*pixels/100.0)
	part.polygon=points
	part.uv=uv
	part.scale=Vector2.ONE*SIDE/100
	if head:
		# Scale around the neck to keep long hair inside this atlas cell.
		var fit=minf(1.0,minf(neck.y/anchor.y,minf(neck.x/anchor.x,(100-neck.x)/(98-anchor.x))))
		part.scale*=fit
		part.position=neck*SIDE/100-anchor*part.scale
	var params={"model":model,"is_head":head,"hair":Color(HAIR[s[2]]),"skin":Color(SKIN[s[4]]),"suit":Color(CLOTH[s[3]]),"wrap":Color(CLOTH[s[8]]),"pants":Color(CLOTH[s[9]]),"trim":Color(CLOTH[s[10]]),"pattern":s[11]}
	for k in params:part.material.set_shader_parameter(k,params[k])
	return anchor

func paint(c,rect,preview=-1.0):
	var index=0
	if preview>=0:index=3 if preview<0.32 else (4 if preview<0.86 else 0)
	elif c.locked and c.army[c.turn].kind==6 and not c.army[c.turn].red:
		if not c.foe:index=1+int(c.phase*4)%2
		elif c.phase<0.32:index=3
		elif c.phase<0.86:index=5 if c.normal else 4
	elif c.mode=="studio":
		index=[0,0,0,1,2,1,2,0,3,4,5,0][int(c.clock*3)%12]
	c.draw_texture_rect_region(get_texture(),rect,Rect2(frames[index].position,Vector2.ONE*SIDE))
