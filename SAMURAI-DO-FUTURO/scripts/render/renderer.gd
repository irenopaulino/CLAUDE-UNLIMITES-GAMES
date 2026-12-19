extends RefCounted
## Renderizacao pixel-perfect em 480x270 (mundo logico 960x540 / 2).
## Cenario em camadas: ceu/lua -> skyline distante (pagode/torii) ->
## predios com neon -> arquitetura proxima -> camada jogavel -> foreground
## (postes/cabos) + chuva/neblina. Paleta unica, neon contido, contraste
## para ler o combate. Tudo retangulo de pixel, sem AA, sem mixels.

const Art := preload("res://scripts/art/pixel_art.gd")

# Botoes touch (coords do viewport 480x270): nome -> [rect, rotulo]
const BUTTONS := {
	"left": [Rect2(6, 232, 34, 32), "<"],
	"right": [Rect2(44, 232, 34, 32), ">"],
	"kick": [Rect2(24, 204, 40, 24), "CHUTE"],
	"jump": [Rect2(440, 232, 36, 32), "PULAR"],
	"katana": [Rect2(400, 232, 36, 32), "KATANA"],
	"shuriken": [Rect2(424, 204, 44, 24), "SHURIKEN"],
	"dash": [Rect2(382, 204, 38, 24), "DASH"],
	"pause": [Rect2(452, 6, 22, 18), "II"],
	"mute": [Rect2(426, 6, 22, 18), "SOM"],
}

var g: Node2D
var font: Font

func _init(game: Node2D) -> void:
	g = game
	font = ThemeDB.fallback_font

# retangulo em coords de mundo (divide por 2, arredonda pro pixel)
func R(x: float, y: float, w: float, h: float, c: Color) -> void:
	g.draw_rect(Rect2(roundf(x / 2.0), roundf(y / 2.0), maxf(1.0, roundf(w / 2.0)), maxf(1.0, roundf(h / 2.0))), c)

func seeded(i: float) -> float:
	var n := sin(i * 127.1) * 43758.5453
	return n - floorf(n)

func draw_all() -> void:
	var sh := Vector2(roundf(g.shake_x / 2.0), roundf(g.shake_y / 2.0))
	g.draw_set_transform(sh, 0.0, Vector2.ONE)
	_draw_bg()
	_draw_world()
	_draw_entities()
	_draw_fg()
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_hud()
	if g.state == "intro":
		_draw_intro()
	elif g.state == "win":
		_draw_win()
	elif g.state == "paused":
		_draw_pause()

func _draw_bg() -> void:
	var cam: float = g.cam
	# ceu em faixas (sem gradiente suave: bandas de pixel)
	var bands := ["#070a24", "#0a0e2e", "#101238", "#181243", "#22154e", "#2c1854"]
	for i in range(bands.size()):
		g.draw_rect(Rect2(0, i * 45, 480, 46), Color.html(bands[i]))
	# lua cheia com halo em degraus
	var mx: float = 396.0 - fmod(cam * 0.03, 60.0)
	g.draw_circle(Vector2(mx, 42), 26, Color(0.85, 0.88, 1.0, 0.10))
	g.draw_circle(Vector2(mx, 42), 19, Color.html("#e8e4cf"))
	g.draw_circle(Vector2(mx - 7, 36), 4, Color.html("#cfc9ae"))
	g.draw_circle(Vector2(mx + 6, 48), 3, Color.html("#cfc9ae"))
	g.draw_circle(Vector2(mx + 11, 34), 2, Color.html("#d8d2ba"))
	# estrelas
	for i in range(70):
		var sx := fmod(seeded(i) * 700.0 - cam * 0.05, 480.0)
		if sx < 0.0:
			sx += 480.0
		var tw := 0.4 + 0.6 * absf(sin(g.t * 0.05 + i))
		g.draw_rect(Rect2(sx, seeded(i + 99) * 110.0, 1, 1), Color(0.8, 0.85, 1.0, tw))
	_skyline(0.12, 235.0, Color.html("#0d1130"), Color.html("#1a2160"), 1)
	_pagoda(120.0 - fmod(cam * 0.12, 560.0))
	_skyline(0.30, 240.0, Color.html("#12173c"), Color.html("#27336e"), 2)
	_vehicles()
	_buildings()

func _skyline(par: float, base: float, body: Color, top: Color, layer: int) -> void:
	var cam: float = g.cam
	var off := fmod(cam * par, 96.0)
	for i in range(-1, 7):
		var idx := i + int(cam * par / 96.0)
		var bw := 52.0 + seeded(idx * 3.1 + layer) * 44.0
		var bh := (70.0 if layer == 1 else 52.0) + seeded(idx * 7.3 + layer) * (95.0 if layer == 1 else 70.0)
		var bx := i * 96.0 - off
		g.draw_rect(Rect2(bx, base - bh, bw, bh), body)
		g.draw_rect(Rect2(bx, base - bh, bw, 2), top)
		if seeded(idx * 5.7) > 0.55: # antena com luz
			var ax := bx + bw * 0.5
			g.draw_rect(Rect2(ax, base - bh - 14, 1, 14), body)
			if sin(g.t * 0.08 + idx) > 0.2:
				g.draw_rect(Rect2(ax - 1, base - bh - 16, 3, 3), Color.html("#ff3b3b"))
		for wy in range(int(bh) - 16, 8, -11):
			for wx in range(6, int(bw) - 8, 10):
				if seeded(idx * 31.0 + wx * 3.0 + wy + layer * 7.0) > 0.58:
					var wc := Color.html("#6ee7ff") if seeded(wx + wy + idx) > 0.82 else Color.html("#ffd98a")
					g.draw_rect(Rect2(bx + wx, base - bh + wy, 4, 6), Color(wc, 0.5))

func _pagoda(x: float) -> void:
	# pagode silhueta: o passado dentro da cidade do futuro
	var c := Color.html("#0a0e2a")
	var edge := Color.html("#232c66")
	var base := 235.0
	for i in range(5):
		var w := 64.0 - i * 10.0
		var y := base - 18.0 - i * 20.0
		g.draw_rect(Rect2(x - w / 2.0 + 8, y, w - 16, 18), c)
		g.draw_rect(Rect2(x - w / 2.0, y - 4, w, 5), c)
		g.draw_rect(Rect2(x - w / 2.0, y - 4, w, 1), edge)
		g.draw_rect(Rect2(x - 3, y + 6, 6, 8), Color.html("#ffb347"))
	g.draw_rect(Rect2(x - 1, base - 132, 2, 14), c)
	g.draw_rect(Rect2(x - 2, base - 136, 4, 4), Color.html("#ffcf4d"))

func _vehicles() -> void:
	for i in range(5):
		var sp := 1.1 + i * 0.45
		var x := fmod(g.t * sp + i * 215.0, 640.0) - 80.0
		var y := 26.0 + i * 20.0 + sin(g.t * 0.03 + i) * 2.5
		g.draw_rect(Rect2(x, y, 22, 4), Color.html("#1c2450"))
		g.draw_rect(Rect2(x + 4, y - 3, 12, 3), Color.html("#2b3a7a"))
		g.draw_rect(Rect2(x + 6, y - 2, 3, 2), Color.html("#6ee7ff"))
		g.draw_rect(Rect2(x + 11, y - 2, 3, 2), Color.html("#6ee7ff"))
		var trail := Color.html("#ff4d8d") if i % 2 == 0 else Color.html("#31e6ff")
		g.draw_rect(Rect2(x - 14, y + 1, 14, 1), Color(trail, 0.5))
		if sin(g.t * 0.25 + i * 2.0) > 0.0:
			g.draw_rect(Rect2(x + 21, y + 1, 2, 2), Color.html("#ff3b3b"))

func _buildings() -> void:
	# arquitetura proxima: fachadas com letreiros neon verticais
	var cam: float = g.cam
	var par := 0.55
	var off := fmod(cam * par, 150.0)
	for i in range(-1, 5):
		var idx := i + int(cam * par / 150.0)
		var bw := 96.0 + seeded(idx * 3.7) * 40.0
		var bh := 120.0 + seeded(idx * 7.9) * 80.0
		var bx := i * 150.0 - off
		var base := 242.0
		g.draw_rect(Rect2(bx, base - bh, bw, bh), Color.html("#161c42"))
		g.draw_rect(Rect2(bx, base - bh, bw, 3), Color.html("#2e3a7d"))
		g.draw_rect(Rect2(bx + bw - 3, base - bh, 3, bh), Color.html("#101536"))
		for wy in range(14, int(bh) - 12, 16):
			for wx in range(8, int(bw) - 12, 15):
				if seeded(idx * 41.0 + wx + wy * 3.0) > 0.5:
					var wc := Color.html("#9fe9ff") if seeded(wx * wy + idx) > 0.75 else Color.html("#ffca7a")
					g.draw_rect(Rect2(bx + wx, base - bh + wy, 7, 9), Color(wc, 0.55))
					g.draw_rect(Rect2(bx + wx, base - bh + wy + 4, 7, 1), Color.html("#161c42"))
		if seeded(idx * 13.3) > 0.35:
			var neon: Color = [Color.html("#ff4d8d"), Color.html("#31e6ff"), Color.html("#ffcf4d"), Color.html("#b45cff")][idx % 4]
			var sx := bx + 6.0 + seeded(idx * 9.1) * (bw - 24.0)
			var sy := base - bh + 16.0
			g.draw_rect(Rect2(sx - 2, sy - 2, 13, 58), Color(neon, 0.16))
			g.draw_rect(Rect2(sx, sy, 9, 54), Color.html("#0c102c"))
			g.draw_rect(Rect2(sx, sy, 9, 1), neon)
			g.draw_rect(Rect2(sx, sy + 53, 9, 1), neon)
			for k in range(4): # glifos tipo kanji em pixels
				var gy := sy + 5.0 + k * 13.0
				g.draw_rect(Rect2(sx + 2, gy, 5, 1), neon)
				g.draw_rect(Rect2(sx + 4, gy, 1, 8), neon)
				if seeded(idx * 3.0 + k) > 0.4:
					g.draw_rect(Rect2(sx + 2, gy + 4, 5, 1), neon)
				if seeded(idx * 5.0 + k) > 0.5:
					g.draw_rect(Rect2(sx + 2, gy + 7, 2, 1), neon)
					g.draw_rect(Rect2(sx + 5, gy + 7, 2, 1), neon)

func _draw_world() -> void:
	var cam: float = g.cam
	# neblina baixa
	for i in range(3):
		var fy := 196.0 + i * 16.0
		var fx := fmod(g.t * (0.25 + i * 0.14) + i * 190.0, 620.0) - 140.0
		g.draw_rect(Rect2(fx, fy, 180, 7), Color(0.55, 0.65, 0.95, 0.06))
		g.draw_rect(Rect2(fx + 30, fy - 3, 120, 5), Color(0.55, 0.65, 0.95, 0.05))
	for s in g.solids:
		var x: float = s.position.x - cam
		if x + s.size.x < 0.0 or x > g.Balance.W:
			continue
		if s.size.y > 20.0:
			R(x, s.position.y, s.size.x, s.size.y, Color.html("#1d2450"))
			R(x, s.position.y, s.size.x, 8, Color.html("#3d4a86"))
			R(x, s.position.y + 8, s.size.x, 3, Color.html("#31e6ff"))
			R(x, s.position.y + 11, s.size.x, 2, Color(0.19, 0.9, 1.0, 0.25))
			var i := 0.0
			while i < s.size.x:
				R(x + i, s.position.y + 26, 3, s.size.y - 26, Color.html("#141b3d"))
				# reflexo molhado de neon no asfalto
				if seeded((s.position.x + i) * 0.13) > 0.55:
					var rc := Color.html("#ff4d8d") if seeded(i) > 0.5 else Color.html("#31e6ff")
					R(x + i + 10, s.position.y + 16 + seeded(i * 3.0) * 30.0, 22, 3, Color(rc, 0.20))
				i += 64.0
		else:
			R(x, s.position.y, s.size.x, s.size.y, Color.html("#2c3560"))
			R(x, s.position.y, s.size.x, 5, Color.html("#5a6cb8"))
			R(x, s.position.y + 5, s.size.x, 2, Color.html("#31e6ff"))
			R(x + 6, s.position.y + s.size.y, 6, 18, Color.html("#1a2148"))
			R(x + s.size.x - 12, s.position.y + s.size.y, 6, 18, Color.html("#1a2148"))
			var i := 12.0
			while i < s.size.x - 8.0:
				R(x + i, s.position.y + 9, 3, 3, Color.html("#454f85"))
				i += 28.0
	# placas
	for sign_data in g.LevelData.SIGNS:
		var sx: float = sign_data[0] - cam
		if sx < -260.0 or sx > g.Balance.W:
			continue
		R(sx - 4, sign_data[1] - 4, 210, 30, Color(0.04, 0.05, 0.14, 0.72))
		R(sx - 4, sign_data[1] - 4, 210, 3, Color.html("#31e6ff"))
		g.draw_string(font, Vector2(sx / 2.0, sign_data[1] / 2.0 + 8.0), sign_data[2],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.html("#dff6ff"))
	_draw_gates_and_puzzles()
	_draw_pickups()
	_draw_portal()

func _draw_gates_and_puzzles() -> void:
	var cam: float = g.cam
	for gate in g.gates:
		if gate.open:
			continue
		var r: Rect2 = gate.rect
		var x: float = r.position.x - cam
		R(x - 4, r.position.y - 16, r.size.x + 8, 18, Color.html("#39437a"))
		R(x - 4, 452, r.size.x + 8, 18, Color.html("#39437a"))
		R(x - 8, r.position.y, r.size.x + 16, r.size.y, Color(0.19, 0.9, 1.0, 0.16))
		var y := r.position.y
		while y < r.position.y + r.size.y:
			var c := Color.html("#31e6ff") if int(y / 16.0 + g.t / 6.0) % 2 == 0 else Color.html("#ff4d8d")
			R(x, y, r.size.x, 9, c)
			y += 16.0
	# interruptor
	var swp: Vector2 = g.LevelData.SWITCH_POS
	var sx := swp.x - cam
	R(sx - 4, swp.y + 16, 8, 26, Color.html("#39437a"))
	var sc := Color.html("#59ffa0") if g.sw.on else Color.html("#ffcf4d")
	g.draw_circle(Vector2(sx / 2.0, swp.y / 2.0), 8, sc)
	g.draw_circle(Vector2(sx / 2.0, swp.y / 2.0), 4, Color.html("#141a3d"))
	if not g.sw.on and sin(g.t * 0.12) > 0.0:
		g.draw_arc(Vector2(sx / 2.0, swp.y / 2.0), 11.0 + sin(g.t * 0.12) * 1.5, 0, TAU, 24, Color.html("#ffcf4d"), 1.5)
	# gerador
	if not g.gen.dead:
		var gen: Dictionary = g.gen
		var x: float = gen.x - cam
		R(x, gen.y, gen.w, gen.h, Color.html("#39437a"))
		R(x, gen.y, gen.w, 5, Color.html("#5a6cb8"))
		R(x + 6, gen.y + 8, gen.w - 12, 30, Color.html("#141a3d"))
		var pulse := 0.6 + 0.4 * sin(g.t * 0.18)
		R(x + 14, gen.y + 14, gen.w - 28, 18, Color(Color.html("#ff8a3c"), pulse))
		R(x + 20, gen.y + 18, gen.w - 40, 10, Color.html("#ffcf4d"))
		for i in range(4):
			R(x + 6 + i * 12, gen.y + 46, 7, 18, Color.html("#232a4d"))
		R(x, gen.y - 12, gen.w, 6, Color.html("#141a3d"))
		R(x + 1, gen.y - 11, (gen.w - 2) * float(gen.hp) / 12.0, 4, Color.html("#ff8a3c"))

func _draw_pickups() -> void:
	var cam: float = g.cam
	for gem in g.gems:
		if gem.got:
			continue
		var bob := sin(g.t * 0.09 + gem.x) * 5.0
		var cx: float = (gem.x - cam) / 2.0
		var cy: float = (gem.y + bob) / 2.0
		g.draw_circle(Vector2(cx, cy), 10, Color(0.82, 0.36, 1.0, 0.16))
		g.draw_colored_polygon(PackedVector2Array([
			Vector2(cx, cy - 8), Vector2(cx + 6, cy), Vector2(cx, cy + 9), Vector2(cx - 6, cy)]),
			Color.html("#b45cff"))
		g.draw_colored_polygon(PackedVector2Array([
			Vector2(cx, cy - 8), Vector2(cx + 6, cy), Vector2(cx, cy)]), Color.html("#e3b8ff"))
		g.draw_rect(Rect2(cx - 1, cy - 5, 2, 3), Color.WHITE)
	for tech in g.techs:
		if tech.got:
			continue
		var bob := sin(g.t * 0.11 + tech.x) * 4.0
		var cx: float = (tech.x - cam) / 2.0
		var cy: float = (tech.y + bob) / 2.0
		g.draw_circle(Vector2(cx, cy), 10, Color(0.19, 0.9, 1.0, 0.15))
		g.draw_rect(Rect2(cx - 6, cy - 6, 12, 12), Color.html("#1b9fc4"))
		g.draw_rect(Rect2(cx - 4, cy - 4, 8, 8), Color.html("#31e6ff"))
		g.draw_rect(Rect2(cx - 2, cy - 2, 4, 4), Color.html("#eaffff"))
		for d in [Vector2(-8, 0), Vector2(7, 0), Vector2(0, -8), Vector2(0, 7)]:
			g.draw_rect(Rect2(cx + d.x, cy + d.y, 2, 2), Color.html("#9fe9ff"))

func _draw_portal() -> void:
	var cam: float = g.cam
	var px: float = (g.LevelData.PORTAL_X - cam) / 2.0
	if px < -60.0 or px > 540.0:
		return
	var ready: bool = g.portal_ready()
	# torii de neon
	var tc := Color.html("#c62f3b") if ready else Color.html("#4a2438")
	g.draw_rect(Rect2(px - 26, 168, 52, 5), tc)
	g.draw_rect(Rect2(px - 21, 178, 42, 4), tc)
	g.draw_rect(Rect2(px - 20, 173, 5, 62), tc)
	g.draw_rect(Rect2(px + 15, 173, 5, 62), tc)
	g.draw_rect(Rect2(px - 26, 168, 52, 1), Color.html("#ff8a94") if ready else Color.html("#6e3448"))
	if ready:
		var swirl: float = g.t * 0.09
		for i in range(3):
			var rr := 17.0 - i * 4.5
			g.draw_arc(Vector2(px, 204), rr, swirl + i * 2.1, swirl + i * 2.1 + 4.2, 24,
				Color.html("#b45cff") if i % 2 == 0 else Color.html("#31e6ff"), 2.0)
		g.draw_circle(Vector2(px, 204), 5, Color(0.9, 0.95, 1.0, 0.85))
		if g.t % 5 == 0:
			g.parts.append({"x": g.LevelData.PORTAL_X + randf_range(-36.0, 36.0), "y": 452.0,
				"vx": 0.0, "vy": -randf_range(1.0, 2.4), "life": 26.0,
				"c": Color.html("#b45cff"), "w": 4.0, "h": 4.0, "grav": 0.0})

func _shadow(cx: float, feet_y: float) -> void:
	var best := -1.0
	for s in g.solids:
		if cx > s.position.x and cx < s.position.x + s.size.x and s.position.y >= feet_y - 4.0 and s.position.y < feet_y + 230.0:
			if best < 0.0 or s.position.y < best:
				best = s.position.y
	if best < 0.0:
		return
	var hgt := maxf(0.0, best - feet_y)
	var sc := maxf(0.35, 1.0 - hgt / 260.0)
	g.draw_set_transform(Vector2((cx - g.cam) / 2.0, best / 2.0 + 1.0), 0.0, Vector2(1.0, 0.28))
	g.draw_circle(Vector2.ZERO, 15.0 * sc, Color(0.02, 0.02, 0.06, 0.4 * sc))
	g.draw_set_transform(Vector2(roundf(g.shake_x / 2.0), roundf(g.shake_y / 2.0)), 0.0, Vector2.ONE)

func _draw_map(map: Array, cx: float, bottom: float, face: int, flash: bool, alpha: float = 1.0) -> void:
	# 1 char = 1 px nativo; largura da pose 38, altura 38, ancorada nos pes
	var x0 := roundf((cx - g.cam) / 2.0) - 19.0
	var y0 := roundf(bottom / 2.0) - 38.0
	for y in range(map.size()):
		var row: String = map[y]
		var x := 0
		while x < row.length():
			var ch := row[x]
			if ch == ".":
				x += 1
				continue
			var length := 1
			while x + length < row.length() and row[x + length] == ch:
				length += 1
			var c: Color = Color.WHITE if flash else Art.PAL.get(ch, Color.MAGENTA)
			c.a = alpha
			var dx := x0 + x if face > 0 else x0 + (38 - x - length)
			g.draw_rect(Rect2(dx, y0 + y, length, 1), c)
			x += length

func _player_pose() -> String:
	var p: Dictionary = g.p
	if p.hurt_t > 4:
		return "hurt"
	if p.kick_t > 0:
		if p.kick_air:
			return "airKick"
		return "kickA" if p.kick_t < g.Balance.KICK.active else ("kickB" if p.kick_t <= g.Balance.KICK.active_end else "kickC")
	if p.atk_stage != "":
		var a: Dictionary = g.Balance.ATK[p.atk_stage]
		return a.poses[0] if p.atk_t < a.active else (a.poses[1] if p.atk_t <= a.active_end else a.poses[2])
	if p.throw_t > 0:
		return "throwA" if p.throw_t > 9 else "throwB"
	if p.dash > 0:
		return "dash"
	if not p.ground:
		if p.flip_t > 0:
			return "flip"
		if p.vy < -4.0:
			return "jump"
		if p.vy < 3.5:
			return "apex"
		return "fall"
	if p.land_t > 3:
		return "land"
	if p.skid_t > 0:
		return "turn"
	if absf(p.vx) > 0.6:
		return "run" + str(int(p.run_anim) % 8)
	return "idle1" if int(p.idle_t / 26) % 2 == 1 else "idle0"

func _enemy_pose(e: Dictionary) -> String:
	var pre: String = e.type + "_"
	if e.mode == "down":
		return pre + "down"
	if e.mode == "getup":
		return pre + "getup"
	if e.hurt > 4 or e.mode == "hurt":
		return pre + "hurt"
	if e.type == "robot":
		if e.mode == "windup":
			return "robot_windup"
		if e.mode == "slam":
			return "robot_slam"
		return "robot_walk" + str(int(e.anim) % 2) if absf(e.move_vx) > 0.3 else "robot_idle"
	if e.type == "android":
		if e.mode == "windup":
			return "android_windup"
		if e.mode == "lunge":
			return "android_lunge"
		if not e.ground:
			return "android_jump"
		return "android_run" + str(int(e.anim) % 2) if absf(e.move_vx) > 0.3 else "android_idle"
	if e.shoot_t > 0:
		return "mercenary_shoot"
	if e.mode == "aim" or e.mode == "burst" or not e.ground:
		return "mercenary_aim"
	return "mercenary_walk" + str(int(e.anim) % 2) if absf(e.move_vx) > 0.3 else "mercenary_idle"

func _draw_entities() -> void:
	var cam: float = g.cam
	# orbes de vida
	for o in g.orbs:
		var c := Vector2((o.x - cam) / 2.0, o.y / 2.0)
		g.draw_circle(c, 6, Color(0.35, 1.0, 0.63, 0.2))
		g.draw_circle(c, 3.5, Color.html("#59ffa0"))
		g.draw_rect(Rect2(c.x - 1, c.y - 2, 2, 2), Color.WHITE)
	# fantasmas do dash
	for gh in g.ghosts:
		_draw_map(Art.POSES[gh.pose], gh.x, gh.y, gh.face, false, 0.30 * float(gh.life) / 13.0)
	# inimigos
	for e in g.enemies:
		if e.dead:
			continue
		_shadow(e.x + e.w / 2.0, e.y + e.h)
		# telegrafos
		if e.type == "robot" and e.mode == "windup":
			var mx: float = (e.x + e.w / 2.0 + e.face * 30.0 - cam) / 2.0
			g.draw_rect(Rect2(mx - 16, 232, 32, 3), Color(1.0, 0.25, 0.25, 0.35 + 0.3 * sin(g.t * 0.6)))
		if e.type == "mercenary" and e.mode == "aim":
			var from := Vector2((e.x + e.w / 2.0 + e.face * 26.0 - cam) / 2.0, (e.y + 16.0) / 2.0)
			var to := Vector2((g.p.x + 14.0 - cam) / 2.0, (g.p.y + 24.0) / 2.0)
			g.draw_line(from, to, Color(1.0, 0.2, 0.3, 0.45 + 0.3 * sin(g.t * 0.7)), 1.0)
			g.draw_circle(to, 3, Color(1.0, 0.2, 0.3, 0.7))
		_draw_map(Art.EPOSES[_enemy_pose(e)], e.x + e.w / 2.0, e.y + e.h, e.face, e.hurt > 6)
		if e.type == "robot" and e.vuln > 0 and e.mode != "down":
			var core := Vector2((e.x + e.w / 2.0 - cam) / 2.0, (e.y + 24.0) / 2.0)
			g.draw_circle(core, 6, Color(1.0, 0.6, 0.2, 0.35 + 0.25 * sin(g.t * 0.5)))
			g.draw_circle(core, 3, Color.html("#ffcf4d"))
		if e.hp < e.maxhp:
			var bx: float = (e.x - cam) / 2.0
			var by: float = e.y / 2.0 - 8.0
			g.draw_rect(Rect2(bx, by, e.w / 2.0, 3), Color(0.05, 0.05, 0.12, 0.8))
			g.draw_rect(Rect2(bx, by, e.w / 2.0 * float(e.hp) / float(e.maxhp), 3), Color.html("#ff4d5e"))
	# samurai
	var p: Dictionary = g.p
	_shadow(p.x + 14.0, p.y + 50.0)
	if not (p.inv > 0 and p.hurt_t <= 0 and p.dash <= 0 and int(g.t / 3) % 2 == 0):
		_draw_map(Art.POSES[_player_pose()], p.x + 14.0, p.y + 50.0, p.face, p.hurt_t > 9)
	# arcos de corte
	for a in g.arcs:
		var k := float(a.t) / float(a.life)
		var ang := lerpf(a.a0, a.a1, k)
		var center := Vector2((a.x - cam) / 2.0, a.y / 2.0)
		var rr: float = a.r / 2.0
		for i in range(7):
			var aa: float = ang - a.face * i * 0.16
			var pt := center + Vector2(cos(aa) * a.face, sin(aa)) * rr
			var alpha := (1.0 - k) * (1.0 - i / 8.0)
			g.draw_circle(pt, 3.5 - i * 0.35, Color(0.75, 0.95, 1.0, alpha))
	# shurikens
	for s in g.shots:
		var c := Vector2((s.x - cam) / 2.0, s.y / 2.0)
		for i in range(4):
			var aa: float = s.rot + i * PI / 2.0
			g.draw_line(c, c + Vector2(cos(aa), sin(aa)) * 6.0, Color.html("#dfe9ff"), 2.0)
		g.draw_circle(c, 2, Color.html("#8fa3c8"))
	# tiros inimigos
	for s in g.eshots:
		var c := Vector2((s.x - cam) / 2.0, s.y / 2.0)
		g.draw_circle(c, 4, Color(1.0, 0.3, 0.4, 0.3))
		g.draw_circle(c, 2, Color.html("#ff5e6e"))
		g.draw_line(c - Vector2(s.vx, s.vy) * 0.9, c, Color(1.0, 0.4, 0.5, 0.6), 1.5)
	# ondas de choque
	for s in g.shockwaves:
		var c := Vector2((s.x - cam) / 2.0, 228.0)
		g.draw_arc(c, 13, PI, TAU, 16, Color.html("#ffb347"), 3.0)
		g.draw_arc(c, 8, PI, TAU, 16, Color.html("#ffe2a8"), 2.0)
	# particulas
	for q in g.parts:
		var c: Color = q.c
		c.a = clampf(q.life / 22.0, 0.0, 1.0)
		R(q.x - cam, q.y, q.w, q.h, c)

func _draw_fg() -> void:
	# chuva
	var rain_c := Color(0.62, 0.78, 1.0, 0.34)
	for i in range(90):
		var rx := fmod(seeded(i * 3.0) * 480.0 + g.t * 3.5, 480.0)
		var ry := fmod(seeded(i * 7.0) * 270.0 + g.t * 8.5, 270.0)
		g.draw_line(Vector2(rx, ry), Vector2(rx - 2, ry + 7), rain_c, 1.0)
	# foreground: postes e cabos passando perto da camera
	var cam: float = g.cam
	var off := fmod(cam * 1.35, 340.0)
	for i in range(-1, 3):
		var px: float = i * 340.0 - off + 60.0
		g.draw_rect(Rect2(px, 60, 3, 210), Color(0.03, 0.04, 0.10, 0.78))
		g.draw_rect(Rect2(px - 14, 66, 34, 4), Color(0.03, 0.04, 0.10, 0.92))
		g.draw_rect(Rect2(px + 16, 70, 3, 8), Color(0.03, 0.04, 0.10, 0.92))
		g.draw_circle(Vector2(px + 17, 82), 7, Color(0.4, 0.9, 1.0, 0.13))
		g.draw_rect(Rect2(px + 15, 79, 5, 3), Color.html("#9fe9ff"))
		for k in range(24):
			var cx := px + 20.0 + k * 13.0
			var cy := 68.0 + sin(k / 23.0 * PI) * 16.0
			g.draw_rect(Rect2(cx, cy, 13, 1), Color(0.03, 0.04, 0.10, 0.8))

func _text(txt: String, pos: Vector2, size: int, color: Color, align := HORIZONTAL_ALIGNMENT_LEFT, width := 480.0) -> void:
	g.draw_string(font, pos + Vector2(1, 1), txt, align, width if align == HORIZONTAL_ALIGNMENT_CENTER else -1, size, Color(0, 0, 0, 0.75))
	g.draw_string(font, pos, txt, align, width if align == HORIZONTAL_ALIGNMENT_CENTER else -1, size, color)

func _draw_hud() -> void:
	if g.state == "intro":
		return
	var p: Dictionary = g.p
	g.draw_rect(Rect2(8, 8, 122, 12), Color(0.03, 0.04, 0.12, 0.78))
	g.draw_rect(Rect2(9, 9, 120, 10), Color.html("#2a1430"))
	var hpw := 120.0 * clampf(float(p.hp) / 100.0, 0.0, 1.0)
	g.draw_rect(Rect2(9, 9, hpw, 10), Color.html("#e63a4a") if p.hp > 30 else Color.html("#ff2222"))
	g.draw_rect(Rect2(9, 9, hpw, 3), Color.html("#ff8a94"))
	_text("VIDA %d" % maxi(0, p.hp), Vector2(12, 17), 8, Color.WHITE)
	var gems_got := 0
	for gem in g.gems:
		if gem.got:
			gems_got += 1
	var techs_got := 0
	for tech in g.techs:
		if tech.got:
			techs_got += 1
	_text("GEMAS %d/5   TECNOLOGIA %d/3" % [gems_got, techs_got], Vector2(8, 34), 9, Color.html("#e3b8ff"))
	if g.combo >= 2:
		_text("%d HITS" % g.combo, Vector2(420, 44), 14, Color.html("#ffcf4d"))
	if g.msg_t > 0:
		g.draw_rect(Rect2(70, 240, 340, 16), Color(0.03, 0.04, 0.12, 0.72))
		_text(g.msg, Vector2(0, 252), 9, Color.html("#dff6ff"), HORIZONTAL_ALIGNMENT_CENTER)
	# botoes touch
	for name in BUTTONS:
		var rect: Rect2 = BUTTONS[name][0]
		var held: bool = g.touch_held.get(name, false)
		g.draw_rect(rect, Color(0.25, 0.55, 0.9, 0.55) if held else Color(0.08, 0.11, 0.24, 0.42))
		g.draw_rect(rect, Color(0.47, 0.86, 1.0, 0.55), false, 1.0)
		var label: String = BUTTONS[name][1]
		if name == "mute" and not g.audio.enabled:
			label = "MUDO"
		_text(label, rect.position + Vector2(0, rect.size.y / 2.0 + 3.0), 7, Color.html("#dff6ff"), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x)

func _draw_intro() -> void:
	g.draw_rect(Rect2(0, 0, 480, 270), Color(0.02, 0.02, 0.08, 0.55))
	_text("SAMURAI DO FUTURO", Vector2(0, 74), 30, Color.html("#eef1fa"), HORIZONTAL_ALIGNMENT_CENTER)
	_text("Um samurai jogado no futuro. Colete 5 gemas magicas e 3 pecas", Vector2(0, 102), 10, Color.html("#bcd2ff"), HORIZONTAL_ALIGNMENT_CENTER)
	_text("de tecnologia, abra o portal e volte para o seu tempo.", Vector2(0, 116), 10, Color.html("#bcd2ff"), HORIZONTAL_ALIGNMENT_CENTER)
	_text("A/D mover - ESPACO pular x2 - J katana x3 - F chute - K shuriken - L dash", Vector2(0, 146), 9, Color.html("#8fa3c8"), HORIZONTAL_ALIGNMENT_CENTER)
	_text("Chute quebra a blindagem do robo. Shuriken no interruptor, katana no gerador.", Vector2(0, 160), 9, Color.html("#8fa3c8"), HORIZONTAL_ALIGNMENT_CENTER)
	if int(g.t / 30) % 2 == 0:
		_text("TOQUE OU ENTER PARA COMECAR", Vector2(0, 198), 13, Color.html("#ffcf4d"), HORIZONTAL_ALIGNMENT_CENTER)
	if g.save.wins > 0:
		_text("Voltou para casa %d vez(es)" % g.save.wins, Vector2(0, 224), 9, Color.html("#59ffa0"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_win() -> void:
	g.draw_rect(Rect2(0, 0, 480, 270), Color(0.02, 0.02, 0.08, 0.6))
	_text("DE VOLTA AO SEU TEMPO", Vector2(0, 96), 26, Color.html("#eef1fa"), HORIZONTAL_ALIGNMENT_CENTER)
	_text("O portal se fecha atras de voce. O futuro vira lenda.", Vector2(0, 124), 11, Color.html("#bcd2ff"), HORIZONTAL_ALIGNMENT_CENTER)
	if int(g.t / 30) % 2 == 0:
		_text("TOQUE OU ENTER PARA JOGAR DE NOVO", Vector2(0, 176), 12, Color.html("#ffcf4d"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_pause() -> void:
	g.draw_rect(Rect2(0, 0, 480, 270), Color(0.02, 0.02, 0.08, 0.62))
	_text("PAUSADO", Vector2(0, 112), 26, Color.html("#eef1fa"), HORIZONTAL_ALIGNMENT_CENTER)
	_text("P/Esc ou botao II para continuar - M som ligado/desligado", Vector2(0, 140), 10, Color.html("#bcd2ff"), HORIZONTAL_ALIGNMENT_CENTER)
