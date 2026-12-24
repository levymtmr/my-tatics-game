extends Node

const CAST=["fogo","raio","pulso","cura","pulso","raio","pulso","corte","areia","gelo","corte","areia","gelo","impacto","corte","fogo","raio","areia","fogo","pulso","raio","pulso","corte","areia","areia","pulso","fogo","pulso","corte","raio"]
var music=true
var battling=false
var effects=true
var tracks={}
var clips={}
var voices=[]
var index=0

func _ready():
	for key in ["vale","combate","brisa","passo","corte","cura","pulso","impacto","areia","fogo","raio","gelo","ok","voltar","cursor","derrota","vitoria"]:
		clips[key]=load("res://audio/"+key+".wav")
	for key in ["vale","combate","brisa"]:
		var player=AudioStreamPlayer.new()
		add_child(player)
		player.stream=clips[key]
		player.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		player.stream.loop_end=roundi(player.stream.get_length()*player.stream.mix_rate)
		player.volume_db={"vale":-9,"combate":-8,"brisa":-13}[key]
		tracks[key]=player
	for i in 8:
		var voice=AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	sync()

func set_battle(active):
	if active==battling:return
	battling=active
	sync()

func enabled_track(key):
	if key=="brisa":return effects
	return music and key==("combate" if battling else "vale")

func sync():
	if DisplayServer.get_name()=="headless":return
	for key in tracks:
		var enabled=enabled_track(key)
		var player=tracks[key]
		if enabled and not player.playing:player.play()
		if not enabled:player.stop()
	if not effects:
		for voice in voices:voice.stop()

func play(key,pitch=1.0):
	if not effects or DisplayServer.get_name()=="headless":return
	var player=voices[index]
	index=(index+1)%voices.size()
	player.stream=clips[key]
	player.volume_db=-11 if key in ["cursor","ok","voltar"] else -6
	player.pitch_scale=pitch
	player.play()

func _exit_tree():
	for player in tracks.values()+voices:
		player.stop()
		player.stream=null
