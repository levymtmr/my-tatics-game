extends SubViewport

# Render the selected original poses once per palette change. Reuse them at
# every display scale, including the party roster, combat and clone effects.
const HAIR=["463040","a0352a","e6d4b5","5362a3","c76d31","15796f"]
const CLOTH=["186298","bb3234","8253b7","387a48","544556","dc7929"]
const SKIN=["ffca91","c88459","884938","f9dbb6"]
const SIDE=256
var palette=ShaderMaterial.new()
var frames=[]
var last=[]

func _init():
	size=Vector2i(SIDE*3,SIDE*2)
	transparent_bg=true
	disable_3d=true
	render_target_update_mode=SubViewport.UPDATE_DISABLED
	palette.shader=preload("res://palette.gdshader")
	for i in 6:
		var sprite=Sprite2D.new()
		sprite.centered=false
		sprite.position=Vector2(i%3,int(i/3))*SIDE
		sprite.region_enabled=true
		sprite.region_filter_clip_enabled=true
		sprite.material=palette
		add_child(sprite)
		frames.append(sprite)

func configure(c,s):
	var key=s.slice(1,5)
	if last==key:return
	last=key
	var model=s[1]
	palette.set_shader_parameter("model",model)
	palette.set_shader_parameter("hair",Color(HAIR[s[2]]))
	palette.set_shader_parameter("suit",Color(CLOTH[s[3]]))
	palette.set_shader_parameter("skin",Color(SKIN[s[4]]))
	for i in frames.size():
		var sprite=frames[i]
		var index=i-1
		var pixels=256
		var origin=Vector2.ZERO
		if model>=3:
			index=[0,0,1,2,3,3][i]
			sprite.texture=c.CLANS
			origin=Vector2((model-3)*512,0)
		elif i==0 or i==5:
			index=0
			sprite.texture=c.NINJAS if i==0 else c.STRIKE
			pixels=512
			origin=Vector2(model*512,0)
		else:
			sprite.texture=c.MOTION
			origin=Vector2(model*512,0)
		sprite.region_rect=Rect2(origin+Vector2(index%2,int(index/2))*pixels,Vector2.ONE*pixels)
		sprite.scale=Vector2.ONE*SIDE/pixels
	render_target_update_mode=SubViewport.UPDATE_ONCE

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
