# Bake original illustrative terrain swatches for both the 2D and spatial passes.
# godot --headless --path game --script ../tools/paint_ground.gd
extends SceneTree
const W=1920
const H=384
const INKS=[
	["386858","679846","a6bf51","d7da75","ffeda4"],
	["163d47","266157","428762","85b866","c4dc84"],
	["ae694c","d59152","ecb86e","fbd687","fff0b5"],
	["663f46","a34c37","d47537","eb9d42","ffce64"],
	["476794","7ca6c6","b2d4df","dcedea","fffbef"],
	["78463c","af7148","d49a61","e4b874","ffe6a4"]]
var img=Image.create(W,H*6,false,Image.FORMAT_RGB8)
var rng=RandomNumberGenerator.new()
var band=0

func stroke(x,y,rx,ry,col,slant=0.0):
	for j in range(-ry,ry+1):
		var half=roundi(rx*sqrt(maxf(0,1.0-float(j*j)/(ry*ry+0.01))))
		var mid=x+roundi(slant*j)
		for i in range(mid-half,mid+half+1):
			var at=Vector2i(posmod(i,W),band*H+posmod(y+j,H))
			img.set_pixelv(at,img.get_pixelv(at).lerp(col,col.a))

func _initialize():
	rng.seed=9644
	var noise=FastNoiseLite.new()
	noise.seed=4621
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency=0.0032
	noise.fractal_octaves=4
	for k in 6:
		band=k
		var pal=INKS[k].map(func(v):return Color(v))
		for y in H:
			for x in W:
				var f=noise.get_noise_2d(x,(y+k*H)*1.7)
				var f2=noise.get_noise_2d(x*4.7,y*8.6)
				var n=clampf(1.85+f*1.48+f2*0.36,0,3.9)
				n=lerpf(n,roundf(n*5)/5,0.74)
				var c=pal[int(n)].lerp(pal[int(n)+1],fmod(n,1.0))
				img.set_pixel(x,y+k*H,c*rng.randf_range(0.982,1.018))
		for j in 3100:
			var x=rng.randi_range(0,W-1)
			var y=rng.randi_range(0,H-1)
			stroke(x,y,rng.randi_range(3,26),rng.randi_range(1,6),Color(pal[rng.randi_range(0,4)],0.065),rng.randf_range(-2,2))
		for j in 74:
			var x=rng.randi_range(0,W-1)
			var y=rng.randi_range(0,H-1)
			for l in rng.randi_range(2,6):
				var a=x+rng.randi_range(-27,27)
				var b=y+rng.randi_range(-12,12)
				var r=rng.randi_range(2,7)
				if k in [0,1,3]:
					stroke(a,b,r*2,2,Color(pal[0],0.26))
					var angle=rng.randf_range(-1.4,1.4)
					stroke(a,b-r,2,r,Color(pal[0],0.53),angle)
					stroke(a-1,b-r-2,1,r,Color(pal[3],0.9),angle)
					if j%6==0:stroke(a,b-r*2,3,2,Color(pal[4],0.93))
				else:
					stroke(a,b,r+3,3,Color(pal[0],0.3))
					stroke(a-2,b-1,r,3,Color(pal[1],0.78))
					stroke(a-3,b-3,r-1,1,Color(pal[4],0.8))
	assert(img.get_region(Rect2i(0,0,W,H*5)).save_png("res://glades.png")==OK)
	assert(img.get_region(Rect2i(0,H*5,W,H)).save_png("res://trail.png")==OK)
	quit()
