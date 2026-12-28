# Run with a graphics driver. Compare pixels for each equipped slot.
extends SceneTree
class Sample extends Node2D:
	var career=preload("res://career.gd").new()
	const H=preload("res://elemental.gd")
	func _draw():
		for i in 16:
			H.sprite(self,Vector2(110+210*(i%4),150+int(i/4)*165),i,143,career.outfit==1,career.outfit==1)
		H.sprite(self,Vector2(1020,180),0,143,false,false,0)
		H.walk_sprite(self,Vector2(1020,410),0.25,true,career.outfit==1,-1,1.2)

var sample=Sample.new()
func _initialize():run.call_deferred()
func capture():
	sample.queue_redraw()
	await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	var result=[]
	for r in [Rect2i(0,0,210,155),Rect2i(850,0,300,200),Rect2i(850,210,300,230)]:
		result.append(im.get_region(r).get_data())
	return result

func run():
	root.add_child(sample)
	var gear=sample.career.equipped
	for suit in 2:
		sample.career.outfit=suit
		var bare=await capture()
		for slot in 6:
			var last=bare
			for id in range(sample.career.Gear.NAME.size()):
				if sample.career.Gear.slot(id)!=slot:continue
				gear[slot]=id
				var dressed=await capture()
				assert(dressed[0]!=bare[0] and dressed[0]!=last[0])
				assert(dressed[1]==bare[1])
				assert(dressed[2]!=bare[2] and dressed[2]!=last[2])
				last=dressed
			gear[slot]=-1
			assert(await capture()==bare)
	print("20 peças, dois trajes, caminhada, inimigo e remoção OK")
	quit()
