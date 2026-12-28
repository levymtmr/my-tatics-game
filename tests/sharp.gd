extends SceneTree

class Sample extends Node2D:
	const H=preload("res://elemental.gd")
	var career=preload("res://career.gd").new()
	func _draw():
		for i in 8:
			var feet=Vector2(100+335*(i%4),330+350*(i/4))
			H.sprite(self,feet,0,310,false,i==1,maxi(-1,i-2),1.0,1.25)
			H.walk_sprite(self,feet+Vector2(150,0),0.32,true,i==1,maxi(-1,i-2),1.15)
			H.sprite(self,feet+Vector2(150,-150),8,130,false,i==1,maxi(-1,i-2))

func _initialize():
	run.call_deferred()

func run():
	var sample=Sample.new()
	root.transparent_bg=true
	root.add_child(sample)
	var reference:Image
	for mode in [CanvasItem.TEXTURE_FILTER_NEAREST,CanvasItem.TEXTURE_FILTER_LINEAR]:
		sample.texture_filter=mode
		sample.queue_redraw()
		await RenderingServer.frame_post_draw
		var capture=root.get_texture().get_image()
		if capture.get_used_rect().size.x<1200 or (reference and reference.get_data()!=capture.get_data()):
			push_error("O filtro do menu alterou a renderização dos personagens")
			quit(1)
			return
		reference=capture
	print("Repouso, caminhada e ataque com os dois filtros de interface OK")
	quit()
