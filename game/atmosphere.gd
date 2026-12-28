extends RefCounted
const MODES=["Original","Equilibrado","Alto"]
const WARMTH=[Vector3(1.12,1.02,0.86),Vector3(0.92,1.04,1.05),Vector3(1.15,1.0,0.81),Vector3(1.14,0.98,0.87),Vector3(0.95,1.02,1.14)]
const HUMIDITY=[0.73,1.4,0.50,0.85,1.15]
const POWER=[1.15,0.86,1.29,1.08,0.89]
var quality=1
var active=false
var depth:SubViewport
var volume:SubViewport
var mask:Node2D
var paint:RID
var composite:ColorRect
var air:ShaderMaterial
var grade:ShaderMaterial
var last=-1

func buffer(c):
	var v=SubViewport.new()
	v.disable_3d=true
	v.render_target_update_mode=SubViewport.UPDATE_DISABLED
	c.add_child(v)
	return v

func layer(parent,shader):
	var quad=ColorRect.new()
	quad.mouse_filter=Control.MOUSE_FILTER_IGNORE
	quad.material=ShaderMaterial.new()
	quad.material.shader=shader
	parent.add_child(quad)
	return quad

func setup(c):
	depth=buffer(c)
	mask=Node2D.new()
	depth.add_child(mask)
	paint=RenderingServer.canvas_item_create()
	RenderingServer.canvas_item_set_parent(paint,mask.get_canvas_item())
	volume=buffer(c)
	var medium=layer(volume,preload("res://air.gdshader"))
	medium.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	air=medium.material
	var noise=FastNoiseLite.new()
	noise.frequency=0.036
	noise.fractal_octaves=3
	noise.seed=731
	var clouds=NoiseTexture2D.new()
	clouds.width=256
	clouds.height=256
	clouds.seamless=true
	clouds.noise=noise
	air.set_shader_parameter("clouds",clouds)
	air.set_shader_parameter("relief",depth.get_texture())
	composite=layer(c,preload("res://grade.gdshader"))
	composite.size=Vector2(1360,720)
	composite.z_index=20
	grade=composite.material
	grade.set_shader_parameter("air",volume.get_texture())
	grade.set_shader_parameter("relief",depth.get_texture())

func begin(c):
	var e=c.expedition
	var exploring=c.mode=="explore"
	active=quality>0 and (c.mode in ["select","move","enemy","orient","actions","deploy"] or c.mode in c.AIM)
	if exploring:active=quality>0 and not e.chart and e.town.page=="" and not e.district.menu and (not e.district.active or e.district.room==-1)
	if not active:
		if composite:composite.visible=false
		return
	if not composite:setup(c)
	composite.visible=true
	if quality!=last:
		last=quality
		var resolution=Vector2i(340,180) if quality==1 else Vector2i(510,270)
		depth.size=resolution
		volume.size=resolution
		mask.scale=Vector2(resolution)/composite.size
		air.set_shader_parameter("steps",6 if quality==1 else 12)
		grade.set_shader_parameter("intensity",0.83 if quality==1 else 1.0)
	var region=e.zone(e.pos) if exploring else c.stage
	var yaw=0.0 if exploring else c.world.yaw
	var sun=Vector2(0.50-0.33*cos(yaw+0.42),-0.083+0.038*sin(yaw+0.42))
	air.set_shader_parameter("source",sun)
	air.set_shader_parameter("seconds",c.clock)
	air.set_shader_parameter("humidity",HUMIDITY[region])
	grade.set_shader_parameter("source",sun)
	grade.set_shader_parameter("warmth",WARMTH[region])
	grade.set_shader_parameter("sun_strength",POWER[region])
	var rid=paint
	RenderingServer.canvas_item_clear(rid)
	RenderingServer.canvas_item_add_rect(rid,Rect2(0,0,1360,720),Color.BLACK)
	depth.render_target_update_mode=SubViewport.UPDATE_ONCE
	volume.render_target_update_mode=SubViewport.UPDATE_ONCE
	var burst=0.0
	if not exploring:
		for q in c.depth_order:
			var h=c.visual_height(q)
			var wet=q in c.mist or q in c.fire or c.submerged(q)
			if h>0.0 or wet:
				var col=Color(minf(0.7,h/150.0),0,0.88 if wet else 0.0)
				RenderingServer.canvas_item_add_polygon(rid,c.world.ring(Vector2(q),0.5,h),PackedColorArray([col]))
		if c.locked and c.foe and c.phase>=0.6:
			burst=sin((c.phase-0.6)*PI/0.4)
			air.set_shader_parameter("impact",c.screen(c.hit_origin)/composite.size)
	air.set_shader_parameter("burst",burst)

func shield(r):
	if active:RenderingServer.canvas_item_add_rect(paint,r.grow(3),Color.GREEN)

func body(feet,height):
	if not active:return
	var rid=paint
	var r=height*0.16
	for j in 4:
		RenderingServer.canvas_item_add_circle(rid,feet-Vector2(0,height*(0.15+j*0.225)),r,Color(0.75,0,0))

func canopy(p,height):
	if active and height>75:
		RenderingServer.canvas_item_add_circle(paint,p-Vector2(0,height*0.65),height*0.34,Color(0.88,0,0))

func _notification(what):
	if what==NOTIFICATION_PREDELETE and paint.is_valid():RenderingServer.free_rid(paint)
