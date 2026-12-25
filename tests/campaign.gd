extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var b=load("res://main.tscn").instantiate()
	root.add_child(b)
	b.career=b.Career.new()
	b.career.path="user://test-campaign.cfg"
	b.career.activate_elemental()
	for m in 5:
		b.career.mission=m
		b.reset_battle()
		b.open("select")
		for cycle in 400:
			if b.after_action and not b.locked:b.back()
			if b.mode=="orient":b.advance_turn()
			if b.result!="":break
			if b.locked or b.mode=="enemy":
				await create_timer(0.23).timeout
				continue
			var u=b.army[b.turn]
			var best=-99999
			var dest=u.p
			var victim
			var page="basic"
			var chosen=0
			for pos in b.moves():
				var old=u.p
				u.p=pos
				for id in [-1]+b.skills(u):
					if id==3 or (id>=0 and b.cost(id)>u.mp):continue
					b.skill=maxi(0,id)
					b.open("basic" if id<0 else ("spell" if id==b.career.basic(u.kind) else "ultimate"))
					for v in b.army:
						if not v.red or v.hp<=0:continue
						var gap=b.distance(pos,v.p)
						var score=-gap*10
						if b.allowed(v):
							score=gap
							var changes=b.calculate(v)
							for idx in changes:
								score-=changes[idx]*10
								if b.army[idx].hp+changes[idx]==0:score+=200
						if score>best:
							best=score
							dest=pos
							victim=v
							chosen=b.skill
							page=b.mode
				u.p=old
			b.skill=chosen
			b.open(page)
			await b.jump(dest)
			b.finish(victim if b.allowed(victim) else null)
		print(m+1," ",b.result," rodada ",b.round_no)
		assert(b.result=="Vitória")
		if b.result=="Vitória" and m<3:
			for k in b.career.party:
				b.career.student=k
				b.career.learn([1,0,2][m])
	quit()
