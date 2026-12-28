extends RefCounted

# Read-only compatibility with arenas saved before 0.36.
const THEMES=["Outono","Bosque","Arena","Bordos","Santuário"]
var path="user://campos.cfg"
var data={}

func terrain(b):
	b.wet.clear()
	b.grass.clear()
	b.mud.clear()
	b.springs.clear()
	var layers=[[],b.wet,b.grass,b.mud,b.springs]
	for q in data.tiles:layers[data.tiles[q]].append(q)

var saved_maps={}
func catalog():
	saved_maps.clear()
	var cfg=ConfigFile.new()
	if cfg.load(path)!=OK:return
	for i in 3:
		if cfg.has_section_key("campos",str(i)):
			saved_maps[i]=cfg.get_value("campos",str(i))

func arena_rect(i):
	if i==8:return Rect2(65,590,200,74)
	return Rect2(66+i%4*310,116+int(i/4)*222,298,209)

func arenas(b):
	b.box(39,25,1282,671,b.INK)
	b.label(70,85,"Duelo solo   /   Escolha o campo",34,b.GOLD)
	for i in 8:
		var r=arena_rect(i)
		b.plate(r,b.choice==i)
		var m=saved_maps.get(i-5)
		var title=b.Career.MAPS[i] if i<5 else "Meu campo %d"%(i-4)
		var note=""
		if i<5 and i>b.career.clears:note="Bloqueado"
		elif i>=5 and not m:note="Espaço vazio"
		elif m and m.foes.is_empty():note="Falta um inimigo"
		var mid=r.get_center()
		if note=="":
			var biome=i if not m else m.biome
			var water=b.Fields.stream(biome) if not m else []
			for y in range(-1,8):
				for x in range(-1,8):
					var q=Vector2i(x,y)
					if not m and not b.Fields.shape(biome,q):continue
					var tile=m.tiles.get(q,0) if m else int(q in water)
					var col=[Color("b39951"),Color("438999"),Color("72914b"),Color("875032"),Color("b7eff1")][tile]
					if m and q in m.levels:col=col.lightened(0.13*m.levels[q])
					if m and q==m.hero:col=b.PAPER
					if m and q==m.foes.keys()[0]:col=b.RED
					var p=mid+Vector2((x-y)*12,(x+y-6)*6-4)
					b.draw_colored_polygon([p+Vector2(-12,0),p+Vector2(0,-6),p+Vector2(12,0),p+Vector2(0,6)],col)
			note=THEMES[biome]
		b.draw_string(ThemeDB.fallback_font,Vector2(r.position.x,r.position.y+31),title,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,21,b.PAPER)
		b.draw_string(ThemeDB.fallback_font,Vector2(r.position.x,r.end.y-18),note,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,19,b.GOLD)
	b.button(arena_rect(8),"Voltar",b.choice==8)
	b.label(300,636,b.hint if b.hint!="" else "Duelo 1 × 1   ·   Os campos salvos usam a primeira posição inimiga.",20,b.PAPER)
