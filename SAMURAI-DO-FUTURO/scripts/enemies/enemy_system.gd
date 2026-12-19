extends RefCounted
## Inimigos com padroes distintos (HTML aprovado):
## robo blindado (slam telegrafado + ondas + nucleo exposto),
## androide (investida, desvia, mergulha), mercenario (laser + rajada).
## Todos: antecipacao, flinch, lancamento, caido, levantar protegido.

var g: Node2D

func _init(game: Node2D) -> void:
	g = game

func mk(type: String, x: float) -> Dictionary:
	var st: Dictionary = g.Balance.ENEMY_STATS[type]
	return {
		"type": type, "x": x, "y": 414.0 if type == "robot" else 420.0,
		"w": st.w, "h": st.h, "vx": 0.0, "vy": 0.0, "move_vx": 0.0, "face": -1,
		"dead": false, "ground": false, "mode": "patrol", "mode_t": 0,
		"anim": randf() * 10.0, "hurt": 0, "down_pending": false, "vuln": 0,
		"last_swing": -1, "home": x, "ph": randf() * 6.0,
		"slam_cd": 120, "lunge_cd": 90, "shoot_cd": 100, "jump_cd": 80,
		"dodge_cd": 0, "contact_cd": 0, "burst_left": 0, "burst_t": 0, "shoot_t": 0,
		"hp": st.hp, "maxhp": st.hp, "spd": st.spd, "dmg": st.dmg}

func hurt_enemy(e: Dictionary, dmg: int, dir: float, o: Dictionary) -> bool:
	if e.dead:
		return false
	if e.mode == "getup" and e.mode_t > 8:
		g.fx.sparks(e.x + e.w / 2.0, e.y + 20.0, 5, Color(0.9804, 0.9490, 0.8549), dir)
		return false
	var p: Dictionary = g.p
	var cx: float = e.x + e.w / 2.0
	var cy: float = e.y + 22.0
	var frontal: bool = signf(p.x + 14.0 - cx) == e.face
	if e.type == "robot" and frontal and not o.get("heavy", false) and not o.get("kick", false) \
			and e.vuln <= 0 and e.mode != "down" and o.get("src", "") != "shuriken":
		g.audio.sfx("clank")
		g.fx.sparks(cx + e.face * 20.0, cy, 9, Color(1.0000, 0.8196, 0.4000), -float(e.face))
		e.hurt = maxi(e.hurt, 3)
		e.vx += dir * 1.2
		g.say("Blindagem! Chute (F), finalizador ou ataque pelas costas.")
		return true
	if e.type == "robot" and e.vuln > 0:
		dmg *= 2
	e.hp -= dmg
	e.hurt = 9
	g.combo += 1
	g.combo_t = 130
	g.hitstop = maxi(g.hitstop, int(o.get("hs", 2)))
	g.fx.add_shake(dir * float(o.get("shk", 2.0)), float(o.get("shk", 2.0)) * 0.35)
	e.vx = dir * float(o.get("kb", 5.0))
	if o.has("vy"):
		e.vy = float(o.vy)
		if o.get("heavy", false) or o.get("kick", false) or float(o.vy) < -6.0:
			e.down_pending = true
	if e.mode != "down":
		e.mode = "hurt"
		e.mode_t = 9
		e.burst_left = 0
	g.audio.sfx("thump" if o.get("heavy", false) or o.get("kick", false) else "hit")
	g.fx.sparks(cx, cy, 18 if o.get("heavy", false) or o.get("kick", false) else 11, Color(1.0000, 0.8196, 0.4000), dir)
	g.fx.burst(cx, cy, 6, Color.WHITE, dir)
	if e.hp <= 0 and not e.dead:
		e.dead = true
		g.hitstop = maxi(g.hitstop, 6)
		g.fx.add_shake(dir * 7.0, 3.0)
		g.audio.sfx("die")
		var c := Color(1.0000, 0.7020, 0.2784) if e.type == "robot" else (Color(0.8196, 0.5490, 1.0000) if e.type == "android" else Color(0.4314, 0.9059, 1.0000))
		g.fx.burst(cx, e.y + 26.0, 44, c, dir)
		if randf() < 0.4:
			g.orbs.append({"x": cx, "y": e.y + 20.0, "vx": randf_range(-1.5, 1.5), "vy": -4.0})
		g.say("Robo destruido!" if e.type == "robot" else ("Androide derrubado!" if e.type == "android" else "Mercenario derrotado!"))
	return true

func update_all() -> void:
	for e in g.enemies:
		_update(e)
	for i in range(g.enemies.size()):
		for j in range(i + 1, g.enemies.size()):
			var a: Dictionary = g.enemies[i]
			var b: Dictionary = g.enemies[j]
			if a.dead or b.dead:
				continue
			if absf(a.x - b.x) < 34.0 and absf(a.y - b.y) < 40.0:
				var push := -0.7 if a.x < b.x else 0.7
				a.x += push
				b.x -= push

func _update(e: Dictionary) -> void:
	if e.dead:
		return
	var p: Dictionary = g.p
	if e.hurt > 0: e.hurt -= 1
	if e.vuln > 0: e.vuln -= 1
	if e.slam_cd > 0: e.slam_cd -= 1
	if e.lunge_cd > 0: e.lunge_cd -= 1
	if e.shoot_cd > 0: e.shoot_cd -= 1
	if e.jump_cd > 0: e.jump_cd -= 1
	if e.dodge_cd > 0: e.dodge_cd -= 1
	if e.contact_cd > 0: e.contact_cd -= 1
	if e.shoot_t > 0: e.shoot_t -= 1
	var dx: float = (p.x + 14.0) - (e.x + e.w / 2.0)
	var dy: float = (p.y + 25.0) - (e.y + e.h / 2.0)
	var dist := absf(dx)
	var aware := dist < 560.0
	if aware and e.mode != "down" and e.mode != "hurt":
		e.face = 1 if dx > 0.0 else -1
	e.move_vx = 0.0
	if e.mode_t > 0:
		e.mode_t -= 1
	if e.mode == "down":
		if e.mode_t <= 0:
			e.mode = "getup"
			e.mode_t = 18
			g.audio.sfx("getup")
	elif e.mode == "getup":
		if e.mode_t <= 0:
			e.mode = "patrol"
	elif e.mode == "hurt":
		if e.mode_t <= 0 and e.ground:
			e.mode = "patrol"
	elif e.type == "robot":
		_robot(e, dist, aware)
	elif e.type == "android":
		_android(e, dist, aware)
	else:
		_mercenary(e, dist, dy, aware)
	if e.ground and absf(e.move_vx + e.vx) > 0.4:
		e.anim += absf(e.move_vx + e.vx) * 0.05
	var was_ground: bool = e.ground
	var fall_before: float = e.vy
	e.x += e.vx + e.move_vx
	e.vx *= 0.78 if e.ground else 0.97
	if absf(e.vx) < 0.06:
		e.vx = 0.0
	e.vy = minf(g.Balance.MAX_FALL, e.vy + g.Balance.GRAV_ENEMY)
	e.y += e.vy
	g.physics.collide(e)
	if not was_ground and e.ground:
		if e.down_pending:
			e.down_pending = false
			e.mode = "down"
			e.mode_t = 50
			e.vx *= 0.4
			g.fx.dust(e.x + e.w / 2.0, e.y + e.h, 13)
			g.fx.add_shake(0.0, 3.0)
			g.audio.sfx("thump")
		elif fall_before > 9.0:
			g.fx.dust(e.x + e.w / 2.0, e.y + e.h, 7)
		if e.mode == "hurt" or e.mode == "jump":
			e.mode = "patrol"
	if e.y > g.Balance.H + 120.0:
		e.y = 380.0
		e.x = e.home
		e.vy = 0.0
		e.mode = "patrol"
		e.down_pending = false
	if e.mode != "down" and e.mode != "getup" and e.mode != "hurt" and e.contact_cd <= 0 \
			and g.physics.overlap(p.x, p.y, p.w, p.h, e.x, e.y, e.w, e.h):
		var lunging: bool = e.mode == "lunge"
		if lunging or absf(e.vx) > 6.0 or e.type != "mercenary":
			e.contact_cd = 46
			g.player_ctl.hurt_player(e.dmg + 5 if lunging else e.dmg, float(e.face))

func _robot(e: Dictionary, dist: float, aware: bool) -> void:
	var p: Dictionary = g.p
	if e.mode == "windup":
		if e.mode_t <= 0:
			e.mode = "slam"
			e.mode_t = 20
			e.slam_cd = 155
			e.vuln = 110
			g.fx.add_shake(0.0, 7.0)
			g.hitstop = maxi(g.hitstop, 2)
			g.audio.sfx("shock")
			var gy: float = e.y + e.h
			g.shockwaves.append({"x": e.x + e.w / 2.0 + e.face * 34.0, "vx": e.face * 4.6, "life": 64})
			g.shockwaves.append({"x": e.x + e.w / 2.0 - e.face * 34.0, "vx": -e.face * 3.4, "life": 44})
			g.fx.burst(e.x + e.w / 2.0 + e.face * 30.0, gy - 4.0, 26, Color(1.0000, 0.7020, 0.2784), float(e.face))
			g.fx.dust(e.x + e.w / 2.0, gy, 14)
			if p.ground and dist < 125.0:
				g.player_ctl.hurt_player(18, float(e.face))
	elif e.mode == "slam":
		if e.mode_t <= 0:
			e.mode = "patrol" # nucleo exposto: janela de punicao
	elif aware:
		if dist < 122.0 and e.slam_cd <= 0 and e.ground:
			e.mode = "windup"
			e.mode_t = 26
			g.audio.sfx("tele")
		elif dist > 88.0:
			e.move_vx = e.face * e.spd
	else:
		var hx: float = e.home + sin(g.t * 0.01 + e.ph) * 44.0
		e.move_vx = signf(hx - e.x) * minf(e.spd * 0.6, absf(hx - e.x))

func _android(e: Dictionary, dist: float, aware: bool) -> void:
	var p: Dictionary = g.p
	if e.mode == "windup":
		if e.mode_t <= 0:
			e.mode = "lunge"
			e.mode_t = 16
			e.vx = e.face * 12.5
			g.audio.sfx("dash")
			for i in range(5):
				g.parts.append({"x": e.x + 16.0 - e.face * (8 + i * 8), "y": e.y + 20.0,
					"vx": -e.face * 2.0, "vy": 0.0, "life": 10.0,
					"c": Color(0.8196, 0.5490, 1.0000), "w": 13.0, "h": 3.0, "grav": 0.0})
	elif e.mode == "lunge":
		if e.mode_t <= 0:
			if e.hp <= 3 and dist > 70.0 and dist < 230.0 and randf() < 0.55:
				e.mode = "windup"
				e.mode_t = 11
			else:
				e.mode = "recover"
				e.mode_t = 13
				e.lunge_cd = 60 if e.hp <= 3 else 98
	elif e.mode == "recover":
		e.move_vx = -e.face * 1.1
		if e.mode_t <= 0:
			e.mode = "patrol"
	elif e.mode == "jump":
		if not e.ground and e.vy > 1.0 and dist < 190.0:
			e.vx = e.face * 6.8 # mergulho
		if e.ground and e.mode_t < 24:
			e.mode = "patrol"
	elif aware:
		if p.atk_stage != "" and dist < 74.0 and e.dodge_cd <= 0 and e.ground:
			e.vy = -8.5
			e.vx = -e.face * 6.5
			e.dodge_cd = 115
			e.mode = "jump"
			e.mode_t = 30
		elif p.y < e.y - 72.0 and dist < 185.0 and e.jump_cd <= 0 and e.ground:
			e.vy = -12.6
			e.vx = e.face * 4.5
			e.jump_cd = 130
			e.mode = "jump"
			e.mode_t = 44
		elif dist > 82.0 and dist < 248.0 and e.lunge_cd <= 0 and e.ground:
			e.mode = "windup"
			e.mode_t = 14
			g.audio.sfx("tele")
		elif dist > 52.0:
			e.move_vx = e.face * e.spd
		else:
			e.move_vx = sin(g.t * 0.09 + e.ph) * 1.4
	else:
		var hx: float = e.home + sin(g.t * 0.014 + e.ph) * 56.0
		e.move_vx = signf(hx - e.x) * minf(e.spd * 0.7, absf(hx - e.x))

func _mercenary(e: Dictionary, dist: float, dy: float, aware: bool) -> void:
	var p: Dictionary = g.p
	if e.mode == "aim":
		if e.mode_t <= 0:
			e.mode = "burst"
			e.burst_left = 3
			e.burst_t = 0
	elif e.mode == "burst":
		e.burst_t -= 1
		if e.burst_t <= 0 and e.burst_left > 0:
			e.burst_left -= 1
			e.burst_t = 10
			e.shoot_t = 7
			g.audio.sfx("shot")
			var sx: float = e.x + e.w / 2.0 + e.face * 26.0
			var sy: float = e.y + 16.0
			var tx: float = p.x + 14.0 + p.vx * 5.0
			var ty: float = p.y + 24.0
			var dd := maxf(1.0, Vector2(tx - sx, ty - sy).length())
			g.eshots.append({"x": sx, "y": sy, "vx": (tx - sx) / dd * 8.6, "vy": (ty - sy) / dd * 8.6})
			if e.burst_left <= 0:
				e.mode = "reload"
				e.mode_t = 42
				e.shoot_cd = 112
	elif e.mode == "reload":
		e.move_vx = (-e.face if dist < 270.0 else e.face) * 1.5
		if e.mode_t <= 0:
			e.mode = "patrol"
	elif e.mode == "jump":
		if e.ground and e.mode_t < 24:
			e.mode = "patrol"
	elif aware:
		if dist < 86.0 and e.jump_cd <= 0 and e.ground:
			e.vy = -11.0
			e.vx = -e.face * 6.2
			e.jump_cd = 120
			e.mode = "jump"
			e.mode_t = 34
		elif dist < 478.0 and e.shoot_cd <= 0 and absf(dy) < 135.0 and e.ground:
			e.mode = "aim"
			e.mode_t = 26
			g.audio.sfx("aim")
		elif dist > 345.0:
			e.move_vx = e.face * e.spd
		elif dist < 215.0:
			e.move_vx = -e.face * e.spd * 0.95
		else:
			e.move_vx = sin(g.t * 0.05 + e.ph) * 0.9
	else:
		var hx: float = e.home + sin(g.t * 0.011 + e.ph) * 48.0
		e.move_vx = signf(hx - e.x) * minf(e.spd * 0.6, absf(hx - e.x))
