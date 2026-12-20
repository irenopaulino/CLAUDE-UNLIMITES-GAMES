extends RefCounted
## Combate coreografado: combo de katana 3 tempos, chute que quebra
## blindagem, katana aerea com juggle, investida dash+katana, shuriken
## emendavel, buffer e cancelamentos. Regras/timings do HTML aprovado.

var g: Node2D

func _init(game: Node2D) -> void:
	g = game

func start_attack(stage: String) -> void:
	var p: Dictionary = g.p
	var a: Dictionary = g.Balance.ATK[stage]
	p.atk_stage = stage
	p.atk_t = 0
	g.swing_seq += 1
	p.swing_id = g.swing_seq
	p.kick_t = 0
	p.land_t = 0
	if p.ground:
		p.vx = p.face * maxf(absf(p.vx) * 0.6, a.lunge)
	else:
		p.vx = p.face * maxf(absf(p.vx), a.lunge)
		p.vy = minf(p.vy, -1.0)

func do_katana() -> void:
	var p: Dictionary = g.p
	if g.state != "play":
		return
	if p.dash > 0:
		p.dash = 0
		start_attack("dash")
		return
	if p.kick_t > 0:
		p.buf_atk = 12
		return
	if not p.ground:
		if p.atk_stage != "" or not p.air_atk:
			p.buf_atk = 12
			return
		p.air_atk = false
		start_attack("air")
		return
	if p.atk_stage != "":
		var a: Dictionary = g.Balance.ATK[p.atk_stage]
		if p.atk_t < a.cancel:
			p.buf_atk = 12
			return
		var nxt := "2" if p.atk_stage == "1" else ("3" if p.atk_stage == "2" else "1")
		start_attack(nxt)
		return
	start_attack("1")

func start_kick() -> void:
	var p: Dictionary = g.p
	p.kick_air = not p.ground
	p.kick_t = 1
	g.swing_seq += 1
	p.swing_id = g.swing_seq
	p.atk_stage = ""
	p.land_t = 0
	g.audio.sfx("kick")
	if p.ground:
		p.vx = p.face * maxf(absf(p.vx), 3.2)
	else:
		p.vx = p.face * maxf(absf(p.vx), 4.2)

func do_kick() -> void:
	var p: Dictionary = g.p
	if g.state != "play":
		return
	if p.dash > 0:
		p.dash = 0
	if p.kick_t > 0:
		p.buf_kick = 12
		return
	if p.atk_stage != "" and p.atk_t < g.Balance.ATK[p.atk_stage].cancel:
		p.buf_kick = 12
		return
	start_kick()

func do_shuriken() -> void:
	var p: Dictionary = g.p
	if g.state != "play":
		return
	if p.shu_cd > 0:
		p.buf_shu = 11
		return
	if p.atk_stage != "" and p.atk_t < g.Balance.ATK[p.atk_stage].cancel:
		p.buf_shu = 11
		return
	p.atk_stage = "" # shuriken cancela a recuperacao
	p.throw_t = 13
	p.shu_cd = 17

func swing_box(kind: String) -> Rect2:
	var p: Dictionary = g.p
	var dims: Array = {"1": [58, 46, 2], "2": [54, 66, -16], "3": [64, 62, -8],
		"air": [58, 56, 4], "dash": [72, 46, 2], "kick": [66, 46, 4], "airKick": [58, 58, 8]}[kind]
	var cx: float = p.x + 14.0
	var w: float = dims[0]
	return Rect2(cx + 2.0 if p.face > 0 else cx - 2.0 - w, p.y + dims[2], w, dims[1])

func apply_swing(kind: String, def: Dictionary) -> bool:
	var p: Dictionary = g.p
	var b := swing_box(kind)
	var hit_any := false
	for e in g.enemies:
		if e.dead or e.last_swing == p.swing_id:
			continue
		if not g.physics.overlap(b.position.x, b.position.y, b.size.x, b.size.y, e.x, e.y, e.w, e.h):
			continue
		e.last_swing = p.swing_id
		var ok: bool = g.enemies_sys.hurt_enemy(e, def.dmg, float(p.face), {
			"kb": def.kb, "vy": def.vy, "hs": def.hs, "shk": def.shk,
			"heavy": kind == "3" or kind == "dash",
			"kick": kind == "kick" or kind == "airKick"})
		if ok:
			hit_any = true
			if kind == "air":
				p.vy = minf(p.vy, -6.5)
				p.air_atk = true
			if kind == "airKick":
				p.vy = -9.5
				p.air_atk = true
	var gen: Dictionary = g.gen
	if not gen.dead and gen.last_swing != p.swing_id and g.physics.overlap(
			b.position.x, b.position.y, b.size.x, b.size.y, gen.x, gen.y, gen.w, gen.h):
		gen.last_swing = p.swing_id
		gen.hp -= def.dmg
		hit_any = true
		g.fx.add_shake(p.face * 3.0, 1.0)
		g.hitstop = maxi(g.hitstop, 2)
		g.audio.sfx("hit")
		g.fx.sparks(gen.x + 26.0, gen.y + 30.0, 10, Color(1.0000, 0.7020, 0.2784), float(p.face))
		if gen.hp <= 0:
			gen.dead = true
			g.gates[1].open = true
			g.audio.sfx("die")
			g.audio.sfx("gate")
			g.say("Gerador destruido! A grade caiu.")
			g.fx.burst(gen.x + 26.0, gen.y + 36.0, 36, Color(1.0000, 0.8196, 0.4000))
		else:
			g.say("Gerador danificado: %d/12" % maxi(0, gen.hp))
	return hit_any

func update_attacks() -> void:
	var p: Dictionary = g.p
	if p.atk_stage != "":
		var a: Dictionary = g.Balance.ATK[p.atk_stage]
		p.atk_t += 1
		if p.atk_t == a.active:
			g.audio.sfx(a.sfx)
			g.fx.spawn_arc(a)
		if p.atk_t >= a.active and p.atk_t <= a.active_end:
			apply_swing(p.atk_stage, a)
		if p.atk_stage != "" and p.atk_t >= a.cancel:
			if p.buf_atk > 0:
				p.buf_atk = 0
				do_katana()
			elif p.buf_kick > 0:
				p.buf_kick = 0
				start_kick()
			elif p.buf_dash > 0:
				p.buf_dash = 0
				g.player_ctl.do_dash()
			elif p.buf_shu > 0:
				p.buf_shu = 0
				do_shuriken()
		if p.atk_stage != "" and p.atk_t >= a.dur:
			p.atk_stage = ""
	if p.kick_t > 0:
		var k: Dictionary = g.Balance.AIRKICK if p.kick_air else g.Balance.KICK
		p.kick_t += 1
		if p.kick_t >= k.active and p.kick_t <= k.active_end:
			apply_swing("airKick" if p.kick_air else "kick", k)
		if p.kick_t > 0 and p.kick_t >= k.cancel:
			if p.buf_atk > 0:
				p.buf_atk = 0
				p.kick_t = 0
				do_katana()
			elif p.buf_kick > 0:
				p.buf_kick = 0
				start_kick()
			elif p.buf_dash > 0:
				p.buf_dash = 0
				p.kick_t = 0
				g.player_ctl.do_dash()
			elif p.buf_shu > 0:
				p.buf_shu = 0
				p.kick_t = 0
				do_shuriken()
		if p.kick_t >= k.dur:
			p.kick_t = 0
	if p.throw_t > 0:
		p.throw_t -= 1
		if p.throw_t == 9:
			g.audio.sfx("shu")
			g.shots.append({"x": p.x + 14.0 + p.face * 22.0, "y": p.y + 18.0,
				"vx": p.face * 15.0, "vy": 0.0, "rot": 0.0})

func update_projectiles() -> void:
	var p: Dictionary = g.p
	# shurikens do jogador
	var alive_shots: Array = []
	for s in g.shots:
		s.x += s.vx
		s.rot += 0.55
		var alive := true
		if g.t % 2 == 0:
			g.parts.append({"x": s.x, "y": s.y, "vx": -signf(s.vx) * 1.5, "vy": 0.0,
				"life": 9.0, "c": Color(0.8196, 0.5490, 1.0000), "w": 7.0, "h": 2.0, "grav": 0.0})
		if not g.sw.on and Vector2(s.x, s.y).distance_to(g.LevelData.SWITCH_POS) < 28.0:
			g.sw.on = true
			g.gates[0].open = true
			alive = false
			g.audio.sfx("gate")
			g.fx.burst(g.LevelData.SWITCH_POS.x, g.LevelData.SWITCH_POS.y, 20, Color(0.4314, 0.9059, 1.0000))
			g.say("Interruptor acertado! A grade de energia caiu.")
		for e in g.enemies:
			if not alive or e.dead:
				continue
			if e.type == "android" and e.ground and e.mode == "patrol" and e.dodge_cd <= 0 \
					and absf(s.x - (e.x + 16.0)) < 78.0 and signf(s.vx) == signf(e.x + 16.0 - s.x):
				e.vy = -9.5
				e.vx = -e.face * 4.0
				e.dodge_cd = 130
				e.mode = "jump"
				e.mode_t = 30
			if g.physics.overlap(s.x - 8, s.y - 8, 16, 16, e.x, e.y, e.w, e.h):
				g.enemies_sys.hurt_enemy(e, 1, signf(s.vx),
					{"kb": 3.5, "vy": -1.0, "hs": 1, "shk": 1.0, "src": "shuriken"})
				alive = false
		if alive:
			for so in g.solids:
				if s.x > so.position.x and s.x < so.position.x + so.size.x and s.y > so.position.y and s.y < so.position.y + so.size.y:
					alive = false
		if alive and s.x > g.cam - 60.0 and s.x < g.cam + g.Balance.W + 60.0:
			alive_shots.append(s)
	g.shots = alive_shots
	# tiros inimigos
	var alive_eshots: Array = []
	for s in g.eshots:
		s.x += s.vx
		s.y += s.vy
		var alive := true
		if g.physics.overlap(s.x - 5, s.y - 3, 10, 6, p.x, p.y, p.w, p.h):
			g.player_ctl.hurt_player(10, signf(s.vx))
			alive = false
		if alive:
			for so in g.solids:
				if s.x > so.position.x and s.x < so.position.x + so.size.x and s.y > so.position.y and s.y < so.position.y + so.size.y:
					alive = false
		if alive and s.x > g.cam - 60.0 and s.x < g.cam + g.Balance.W + 60.0 and s.y < g.Balance.H + 40.0:
			alive_eshots.append(s)
	g.eshots = alive_eshots
	# ondas de choque do robo
	var alive_waves: Array = []
	for s in g.shockwaves:
		s.x += s.vx
		s.life -= 1
		if g.t % 3 == 0:
			g.fx.dust(s.x, 468.0, 2)
		var alive := true
		if g.physics.overlap(s.x - 16, 438, 32, 32, p.x, p.y, p.w, p.h) and p.y + p.h > 436.0:
			g.player_ctl.hurt_player(14, signf(s.vx))
			alive = false
		if alive and s.life > 0:
			alive_waves.append(s)
	g.shockwaves = alive_waves
