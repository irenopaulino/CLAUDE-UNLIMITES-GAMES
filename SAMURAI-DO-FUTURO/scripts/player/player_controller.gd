extends RefCounted
## Samurai: movimentacao responsiva, dash com i-frames, pulo/pulo duplo
## com coyote e altura variavel, buffer e cancelamentos. Timings do HTML.

var g: Node2D

func _init(game: Node2D) -> void:
	g = game

func input_dir() -> int:
	var l: bool = Input.is_action_pressed("move_left") or g.touch_held.get("left", false)
	var r: bool = Input.is_action_pressed("move_right") or g.touch_held.get("right", false)
	# analogico de gamepad
	var axis := Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	if axis < -0.35:
		l = true
	elif axis > 0.35:
		r = true
	return -1 if l else (1 if r else 0)

func do_dash() -> void:
	var p: Dictionary = g.p
	if g.state != "play":
		return
	if p.dash_cd > 0 or (not p.ground and not p.air_dash):
		p.buf_dash = 11
		return
	if p.atk_stage != "" and p.atk_t < g.Balance.ATK[p.atk_stage].active:
		p.buf_dash = 11
		return
	if p.kick_t > 0 and p.kick_t < (g.Balance.AIRKICK if p.kick_air else g.Balance.KICK).active:
		p.buf_dash = 11
		return
	var d := input_dir()
	if d == 0:
		d = p.face
	p.face = d
	p.dash_dir = d
	p.dash = g.Balance.DASH_FRAMES
	p.dash_cd = g.Balance.DASH_CD
	p.inv = maxi(p.inv, 13)
	p.atk_stage = ""
	p.kick_t = 0
	p.throw_t = 0
	p.land_t = 0
	if not p.ground:
		p.air_dash = false
		p.vy = 0.0
	p.vx = d * g.Balance.DASH_SPEED
	g.audio.sfx("dash")
	for i in range(7):
		g.parts.append({"x": p.x + 14.0 - d * (10 + i * 9), "y": p.y + 16.0 + randf() * 26.0,
			"vx": -d * 3.0, "vy": 0.0, "life": 12.0, "c": Color(0.4314, 0.9059, 1.0000),
			"w": 16.0, "h": 3.0, "grav": 0.0})

func do_jump() -> void:
	var p: Dictionary = g.p
	if g.state != "play":
		return
	if p.atk_stage != "" and p.atk_t < g.Balance.ATK[p.atk_stage].cancel and not p.ground:
		p.buf_jump = 11
		return
	if p.ground or p.coyote > 0:
		p.vy = g.Balance.JUMP_VY
		p.jumps_left = 1
		p.ground = false
		p.coyote = 0
		p.land_t = 0
		if p.atk_stage != "" and p.atk_t >= g.Balance.ATK[p.atk_stage].cancel:
			p.atk_stage = ""
		if p.kick_t >= g.Balance.KICK.cancel:
			p.kick_t = 0
		g.audio.sfx("jump")
		g.fx.dust(p.x + 14.0, p.y + 50.0, 6)
	elif p.jumps_left > 0:
		p.vy = g.Balance.DJUMP_VY
		p.jumps_left = 0
		p.flip_t = 17
		g.audio.sfx("djump")
		g.fx.burst(p.x + 14.0, p.y + 46.0, 9, Color(0.4314, 0.9059, 1.0000))
	else:
		p.buf_jump = 11

func jump_release() -> void:
	if g.state == "play" and g.p.vy < g.Balance.JUMP_CUT:
		g.p.vy = g.Balance.JUMP_CUT

func hurt_player(dmg: int, dir: float) -> void:
	var p: Dictionary = g.p
	if p.hurt_t > 0 or p.inv > 0 or g.state != "play":
		return
	g.combo = 0
	g.combo_t = 0
	p.hp -= dmg
	p.hurt_t = 15
	p.inv = 55
	p.atk_stage = ""
	p.kick_t = 0
	p.throw_t = 0
	p.dash = 0
	p.vx = dir * 6.0
	p.vy = -5.5
	g.fx.add_shake(dir * 5.0, 2.0)
	g.hitstop = maxi(g.hitstop, 3)
	g.audio.sfx("hurt")
	g.fx.burst(p.x + 14.0, p.y + 24.0, 11, Color(1.0000, 0.7020, 0.2784), dir)
	if p.hp <= 0:
		g.say("Voce caiu... mas o futuro nao te venceu. De volta ao checkpoint.")
		p.hp = g.Balance.PLAYER_HP
		p.x = g.checkpoint
		p.y = 400.0
		p.vx = 0.0
		p.vy = 0.0
		p.inv = 90

func update() -> void:
	var p: Dictionary = g.p
	var B = g.Balance
	var dir := input_dir()
	if p.dash_cd > 0: p.dash_cd -= 1
	if p.inv > 0: p.inv -= 1
	if p.shu_cd > 0: p.shu_cd -= 1
	if p.hurt_t > 0: p.hurt_t -= 1
	if p.land_t > 0: p.land_t -= 1
	if p.skid_t > 0: p.skid_t -= 1
	if p.flip_t > 0: p.flip_t -= 1
	if dir != 0 and dir != p.face and p.ground and absf(p.vx) > 4.5 and p.atk_stage == "" and p.dash <= 0:
		p.skid_t = 8
		g.audio.sfx("skid")
		g.fx.dust(p.x + 14.0 + p.face * 14.0, p.y + 50.0, 7)
	if dir != 0 and p.dash <= 0 and p.hurt_t <= 0:
		p.face = dir
	if p.dash > 0:
		p.dash -= 1
		p.vx = p.dash_dir * B.DASH_SPEED
		if not p.ground:
			p.vy = 0.0
		if p.dash % 2 == 0:
			g.ghosts.append({"x": p.x + 14.0, "y": p.y + 50.0, "face": p.face, "pose": "dash", "life": 13})
	elif p.atk_stage != "" and p.ground:
		var a: Dictionary = B.ATK[p.atk_stage]
		if p.atk_t < a.active:
			p.vx *= 0.72
		elif p.atk_t <= a.active_end:
			p.vx = p.face * a.lunge
		else:
			p.vx *= 0.8
	elif p.kick_t > 0 and p.ground:
		p.vx *= 0.8 if p.kick_t < B.KICK.active else 0.86
	elif p.hurt_t > 0:
		p.vx *= 0.82 if p.ground else 0.96
	elif dir != 0:
		var maxv: float = B.RUN_MAX_GROUND if p.ground else B.RUN_MAX_AIR
		var acc: float = (2.7 if signf(p.vx) != dir and absf(p.vx) > 1.0 else 1.7) if p.ground else 0.95
		p.vx = g.physics.approach(p.vx, dir * maxv, acc)
	else:
		p.vx = g.physics.approach(p.vx, 0.0, 2.0) if p.ground else p.vx * 0.94
	if p.ground and absf(p.vx) > 6.4 and g.t % 6 == 0:
		g.parts.append({"x": p.x + 14.0 - p.face * 14.0, "y": p.y + 48.0,
			"vx": -p.face * 1.6, "vy": -0.7, "life": 15.0,
			"c": Color(0.4314, 0.9059, 1.0000), "w": 6.0, "h": 4.0, "grav": -0.02})
	if p.ground and absf(p.vx) > 0.5:
		p.run_anim += absf(p.vx) * 0.052
	if p.ground and absf(p.vx) <= 0.5:
		p.idle_t += 1
	else:
		p.idle_t = 0
	var was_ground: bool = p.ground
	var fall_before: float = p.vy
	if not (p.dash > 0 and not p.ground):
		p.vy = minf(B.MAX_FALL, p.vy + (B.GRAV_RISE if p.vy < 0.0 else B.GRAV_FALL))
		if p.atk_stage == "air" and p.atk_t < B.ATK["air"].active_end:
			p.vy = minf(p.vy, 1.2)
	p.x += p.vx
	p.y += p.vy
	p.x = clampf(p.x, 0.0, B.WORLD - p.w)
	g.physics.collide(p)
	if p.ground:
		p.coyote = 7
		p.jumps_left = 2
		p.air_dash = true
		p.air_atk = true
		if not was_ground:
			p.land_t = 12 if fall_before > 11.0 else 7
			g.fx.dust(p.x + 14.0, p.y + 50.0, 13 if fall_before > 11.0 else 7)
			if fall_before > 8.0:
				g.audio.sfx("land")
			if p.buf_jump > 0:
				p.buf_jump = 0
				do_jump()
	elif p.coyote > 0:
		p.coyote -= 1
	g.combat.update_attacks()
	if p.buf_dash > 0 and p.dash_cd <= 0 and (p.ground or p.air_dash) and p.atk_stage == "" and p.kick_t <= 0:
		p.buf_dash = 0
		do_dash()
	if p.buf_shu > 0 and p.shu_cd <= 0 and p.atk_stage == "":
		p.buf_shu = 0
		g.combat.do_shuriken()
	if p.buf_atk > 0: p.buf_atk -= 1
	if p.buf_kick > 0: p.buf_kick -= 1
	if p.buf_jump > 0: p.buf_jump -= 1
	if p.buf_dash > 0: p.buf_dash -= 1
	if p.buf_shu > 0: p.buf_shu -= 1
	if p.y > B.H + 120.0:
		p.hp -= 25
		if p.hp <= 0:
			p.hp = B.PLAYER_HP
		p.x = g.checkpoint
		p.y = 380.0
		p.vx = 0.0
		p.vy = 0.0
		p.atk_stage = ""
		p.kick_t = 0
		g.say("O fosso te cuspiu de volta. -25 de vida.")
	for cp in g.LevelData.CHECKPOINTS:
		if p.x > cp and g.checkpoint < cp:
			g.checkpoint = cp
			g.say("Checkpoint!")
