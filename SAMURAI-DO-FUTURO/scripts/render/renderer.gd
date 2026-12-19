extends RefCounted
## Apresentacao sobre o PIXEL-ART-FRAMEWORK (direcao Blue Lake, bioma noite):
## cenario/parallax/clima/gate vem de framework/world.gd (draw_environment,
## draw_weather, draw_transition) com os atlas em source_assets/; UI usa
## panel/button/ui_text e as paletas de framework/ui.gd; personagens sao
## sprites do atlas assets/characters.png desenhados com stamp().
## Terreno composto das texturas originais do framework casando com a
## colisao (tools/build_framework_art.py). Sem desenho vetorial de cenario.

const BUTTONS := {
	"left": [Rect2(6, 232, 34, 32), "L"],
	"right": [Rect2(44, 232, 34, 32), "R"],
	"kick": [Rect2(24, 204, 40, 24), "CHUTE"],
	"jump": [Rect2(440, 232, 36, 32), "PULAR"],
	"katana": [Rect2(400, 232, 36, 32), "KATANA"],
	"shuriken": [Rect2(416, 204, 52, 24), "SHURIKEN"],
	"dash": [Rect2(374, 204, 40, 24), "DASH"],
	"pause": [Rect2(452, 6, 22, 18), "II"],
	"mute": [Rect2(426, 6, 22, 18), "SOM"],
}

var g: Node2D
var chars_tex: Texture2D
var chars: Dictionary = {}
var title_font: Font
var text_font: Font
# Variantes chapadas Samurai Jack por area: azul -> magenta -> vermelho
var section_art := {}
var section_ground := {}

func _init(game: Node2D) -> void:
	g = game
	chars_tex = load("res://assets/characters.png")
	chars = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters.json"))
	title_font = load("res://source_assets/title.ttf")
	text_font = load("res://source_assets/text.ttf")
	for section in ["blue", "magenta", "red"]:
		section_art[section] = load("res://assets/art_%s.png" % section)
		section_ground[section] = load("res://assets/ground_%s.png" % section)

func draw_all() -> void:
	var shake := Vector2(roundf(g.shake_x / 2.0), roundf(g.shake_y / 2.0))
	g.view_origin = Vector2(roundf(g.cam / 2.0), 0) + shake
	var section := "blue" if g.p.x < 1300.0 else ("magenta" if g.p.x < 2450.0 else "red")
	g.art = section_art[section]
	g.ground = section_ground[section]
	g.draw_environment()
	_draw_world_props()
	_draw_entities()
	g.draw_weather()
	_draw_hud()
	if g.state == "intro":
		_draw_intro()
	elif g.state == "win":
		_draw_win()
	elif g.state == "paused":
		_draw_pause()
	g.draw_transition()

func _sx(world_x: float) -> float:
	return roundf((world_x - g.cam) / 2.0)

func _sy(world_y: float) -> float:
	return roundf(world_y / 2.0)

func _draw_world_props() -> void:
	# placas de madeira com painel do framework
	for sign_data in g.LevelData.SIGNS:
		var sx := _sx(sign_data[0])
		if sx < -260.0 or sx > 480.0:
			continue
		var sy := _sy(sign_data[1]) - 24.0
		var tw := text_font.get_string_size(sign_data[2],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		g.pixel(Vector2(sx + 4, sy + 14), Vector2(3, 24), g.ui_color("deep"))
		g.panel(Rect2(sx, sy, tw + 12, 16))
		g.draw_string(text_font, Vector2(sx + 6, sy + 11), sign_data[2],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 9, g.ui_color("cream"))
	_draw_gates_and_puzzles()
	_draw_pickups()
	_draw_portal_glow()

func _draw_gates_and_puzzles() -> void:
	for gate in g.gates:
		if gate.open:
			continue
		var r: Rect2 = gate.rect
		var x := _sx(r.position.x)
		if x < -40.0 or x > 520.0:
			continue
		# grade de energia entre postes de pedra (paleta noite)
		g.panel(Rect2(x - 4, 40, 21, 14))
		g.panel(Rect2(x - 4, 222, 21, 14))
		g.draw_rect(Rect2(x, 54, 13, 168), Color(g.BLUE, 0.14))
		var y := 54.0
		while y < 222.0:
			var c: Color = g.BLUE if int(y / 8.0 + g.t / 6.0) % 2 == 0 else g.PINK
			g.pixel(Vector2(x + 1, y), Vector2(11, 4), c)
			y += 8.0
	# interruptor de shuriken: orbe sobre pedestal
	var swp: Vector2 = g.LevelData.SWITCH_POS
	var sx := _sx(swp.x)
	var sy := _sy(swp.y)
	g.panel(Rect2(sx - 5, sy + 8, 11, 16))
	var sc: Color = g.ui_color("leaf") if g.sw.on else g.ui_color("honey")
	g.draw_circle(Vector2(sx, sy), 7, Color(sc, 0.25))
	g.draw_circle(Vector2(sx, sy), 4, sc)
	g.pixel(Vector2(sx - 1, sy - 2), Vector2(2, 2), g.ui_color("cream"))
	if not g.sw.on and sin(g.t * 0.12) > 0.0:
		g.draw_arc(Vector2(sx, sy), 10.0 + sin(g.t * 0.12) * 1.5, 0, TAU, 24,
			g.ui_color("honey"), 1.0)
	# gerador: maquina do futuro em painel do framework
	if not g.gen.dead:
		var gen: Dictionary = g.gen
		var x := _sx(gen.x)
		var y := _sy(gen.y)
		g.panel(Rect2(x, y, 26, 36))
		g.draw_rect(Rect2(x + 4, y + 5, 18, 14), g.ui_color("ink"))
		var pulse := 0.6 + 0.4 * sin(g.t * 0.18)
		g.draw_rect(Rect2(x + 7, y + 8, 12, 8),
			Color(g.ui_color("rusLit"), pulse))
		g.pixel(Vector2(x + 11, y + 10), Vector2(4, 4), g.ui_color("honey"))
		for i in range(4):
			g.pixel(Vector2(x + 4 + i * 6, y + 24), Vector2(3, 8), g.ui_color("shadow"))
		g.draw_rect(Rect2(x, y - 7, 26, 4), g.ui_color("ink"))
		g.draw_rect(Rect2(x + 1, y - 6, 24.0 * float(gen.hp) / 12.0, 2),
			g.ui_color("rusLit"))

func _draw_pickups() -> void:
	for gem in g.gems:
		if gem.got:
			continue
		var bob := sin(g.t * 0.09 + gem.x) * 2.5
		var c := Vector2(_sx(gem.x), _sy(gem.y) + bob)
		# vaga-lume/gema magica: brilho honey + nucleo cream (paleta)
		g.draw_circle(c, 9, Color(g.ui_color("honey"), 0.16))
		g.draw_colored_polygon(PackedVector2Array([
			c + Vector2(0, -7), c + Vector2(5, 0), c + Vector2(0, 8), c + Vector2(-5, 0)]),
			g.PINK)
		g.draw_colored_polygon(PackedVector2Array([
			c + Vector2(0, -7), c + Vector2(5, 0), c]), g.ui_color("cream"))
	for tech in g.techs:
		if tech.got:
			continue
		var bob := sin(g.t * 0.11 + tech.x) * 2.0
		var c := Vector2(_sx(tech.x), _sy(tech.y) + bob)
		g.draw_circle(c, 9, Color(g.BLUE, 0.15))
		g.panel(Rect2(c.x - 6, c.y - 6, 12, 12), g.BLUE)
		g.pixel(c - Vector2(2, 2), Vector2(4, 4), g.BLUE)
		g.pixel(c - Vector2(1, 1), Vector2(2, 2), Color.WHITE)

func _draw_portal_glow() -> void:
	# o torii esta no terreno (atlas); aqui so o vortice quando pronto
	var px := _sx(g.LevelData.PORTAL_X)
	if px < -60.0 or px > 540.0 or not g.portal_ready():
		return
	var swirl: float = g.t * 0.09
	for i in range(3):
		var rr := 16.0 - i * 4.5
		g.draw_arc(Vector2(px, 202), rr, swirl + i * 2.1, swirl + i * 2.1 + 4.2, 24,
			g.PINK if i % 2 == 0 else g.BLUE, 2.0)
	g.draw_circle(Vector2(px, 202), 5, Color(g.ui_color("cream"), 0.9))
	if g.t % 5 == 0:
		g.parts.append({"x": g.LevelData.PORTAL_X + randf_range(-36.0, 36.0), "y": 452.0,
			"vx": 0.0, "vy": -randf_range(1.0, 2.4), "life": 26.0,
			"c": g.PINK, "w": 4.0, "h": 4.0, "grav": 0.0})

func _shadow(cx: float, feet_y: float) -> void:
	var best := -1.0
	for s in g.solids:
		if cx > s.position.x and cx < s.position.x + s.size.x \
				and s.position.y >= feet_y - 4.0 and s.position.y < feet_y + 230.0:
			if best < 0.0 or s.position.y < best:
				best = s.position.y
	if best < 0.0:
		return
	var hgt := maxf(0.0, best - feet_y)
	var sc := maxf(0.35, 1.0 - hgt / 260.0)
	g.draw_set_transform(Vector2(_sx(cx), _sy(best) + 1.0), 0.0, Vector2(1.0, 0.28))
	g.draw_circle(Vector2.ZERO, 14.0 * sc, Color(0.02, 0.03, 0.08, 0.42 * sc))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_sprite(name: String, cx: float, bottom: float, face: int,
		flash: bool, alpha: float = 1.0) -> void:
	if not chars.has(name):
		return
	var tint := Color(2.6, 2.6, 2.6, alpha) if flash else Color(1, 1, 1, alpha)
	g.stamp(chars_tex, chars, name,
		Vector2(_sx(cx) - 19.0, _sy(bottom) - 38.0), Vector2.ONE, face < 0, tint)

func _player_pose() -> String:
	var p: Dictionary = g.p
	if p.hurt_t > 4:
		return "hurt"
	if p.kick_t > 0:
		if p.kick_air:
			return "airKick"
		return "kickA" if p.kick_t < g.Balance.KICK.active else \
			("kickB" if p.kick_t <= g.Balance.KICK.active_end else "kickC")
	if p.atk_stage != "":
		var a: Dictionary = g.Balance.ATK[p.atk_stage]
		return a.poses[0] if p.atk_t < a.active else \
			(a.poses[1] if p.atk_t <= a.active_end else a.poses[2])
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
	for o in g.orbs:
		var c := Vector2(_sx(o.x), _sy(o.y))
		g.draw_circle(c, 6, Color(g.ui_color("leaf"), 0.25))
		g.draw_circle(c, 3.5, g.ui_color("lit"))
		g.pixel(c - Vector2(1, 2), Vector2(2, 2), Color.WHITE)
	for gh in g.ghosts:
		_draw_sprite(gh.pose, gh.x, gh.y, gh.face, false,
			0.30 * float(gh.life) / 13.0)
	for e in g.enemies:
		if e.dead:
			continue
		_shadow(e.x + e.w / 2.0, e.y + e.h)
		if e.type == "robot" and e.mode == "windup":
			var mx := _sx(e.x + e.w / 2.0 + e.face * 30.0)
			g.draw_rect(Rect2(mx - 16, 232, 32, 3),
				Color(g.ui_color("rose"), 0.4 + 0.3 * sin(g.t * 0.6)))
		if e.type == "mercenary" and e.mode == "aim":
			var from := Vector2(_sx(e.x + e.w / 2.0 + e.face * 26.0), _sy(e.y + 16.0))
			var to := Vector2(_sx(g.p.x + 14.0), _sy(g.p.y + 24.0))
			g.draw_line(from, to, Color(g.ui_color("rose"), 0.45 + 0.3 * sin(g.t * 0.7)), 1.0)
			g.draw_circle(to, 3, Color(g.ui_color("rose"), 0.8))
		_draw_sprite(_enemy_pose(e), e.x + e.w / 2.0, e.y + e.h, e.face, e.hurt > 6)
		if e.type == "robot" and e.vuln > 0 and e.mode != "down":
			var core := Vector2(_sx(e.x + e.w / 2.0), _sy(e.y + 24.0))
			g.draw_circle(core, 6, Color(g.ui_color("rusLit"), 0.35 + 0.25 * sin(g.t * 0.5)))
			g.draw_circle(core, 3, g.ui_color("honey"))
		if e.hp < e.maxhp:
			var bx := _sx(e.x)
			var by := _sy(e.y) - 8.0
			g.draw_rect(Rect2(bx, by, e.w / 2.0, 3), Color(g.ui_color("ink"), 0.85))
			g.draw_rect(Rect2(bx, by, e.w / 2.0 * float(e.hp) / float(e.maxhp), 3),
				g.ui_color("rose"))
	var p: Dictionary = g.p
	_shadow(p.x + 14.0, p.y + 50.0)
	if not (p.inv > 0 and p.hurt_t <= 0 and p.dash <= 0 and int(g.t / 3) % 2 == 0):
		_draw_sprite(_player_pose(), p.x + 14.0, p.y + 50.0, p.face, p.hurt_t > 9)
	for a in g.arcs:
		var k := float(a.t) / float(a.life)
		var ang := lerpf(a.a0, a.a1, k)
		var center := Vector2(_sx(a.x), _sy(a.y))
		var rr: float = a.r / 2.0
		for i in range(7):
			var aa: float = ang - a.face * i * 0.16
			var pt := center + Vector2(cos(aa) * a.face, sin(aa)) * rr
			var alpha := (1.0 - k) * (1.0 - i / 8.0)
			g.draw_circle(pt, 3.5 - i * 0.35, Color(g.BLUE, alpha))
	for s in g.shots:
		var c := Vector2(_sx(s.x), _sy(s.y))
		for i in range(4):
			var aa: float = s.rot + i * PI / 2.0
			g.draw_line(c, c + Vector2(cos(aa), sin(aa)) * 6.0,
				g.ui_color("cream"), 2.0)
		g.draw_circle(c, 2, g.ui_color("shadow"))
	for s in g.eshots:
		var c := Vector2(_sx(s.x), _sy(s.y))
		g.draw_circle(c, 4, Color(g.ui_color("rose"), 0.3))
		g.draw_circle(c, 2, g.ui_color("rose"))
		g.draw_line(c - Vector2(s.vx, s.vy) * 0.9, c,
			Color(g.ui_color("rose"), 0.6), 1.5)
	for s in g.shockwaves:
		var c := Vector2(_sx(s.x), 228.0)
		g.draw_arc(c, 13, PI, TAU, 16, g.ui_color("rusLit"), 3.0)
		g.draw_arc(c, 8, PI, TAU, 16, g.ui_color("honey"), 2.0)
	for q in g.parts:
		var c: Color = q.c
		c.a = clampf(q.life / 22.0, 0.0, 1.0)
		g.pixel(Vector2(_sx(q.x), _sy(q.y)),
			Vector2(maxf(1.0, q.w / 2.0), maxf(1.0, q.h / 2.0)), c)
	# particulas do juice do framework (coleta/impacto)
	for q in g.juice.particles:
		g.pixel(g.world_to_screen(q.pos), Vector2(2, 1), q.col)

func _draw_hud() -> void:
	if g.state == "intro":
		return
	var p: Dictionary = g.p
	g.panel(Rect2(8, 7, 158, 30))
	g.draw_rect(Rect2(13, 12, 120, 8), g.ui_color("ink"))
	var hpw := 120.0 * clampf(float(p.hp) / 100.0, 0.0, 1.0)
	g.draw_rect(Rect2(13, 12, hpw, 8),
		g.ui_color("rose") if p.hp > 30 else Color.html("#ff2222"))
	g.draw_rect(Rect2(13, 12, hpw, 2), g.ui_color("cream"))
	var gems_got := 0
	for gem in g.gems:
		if gem.got:
			gems_got += 1
	var techs_got := 0
	for tech in g.techs:
		if tech.got:
			techs_got += 1
	g.ui_text("VIDA %d" % maxi(0, p.hp), Vector2(137, 19))
	g.ui_text("GEMAS %d/5 TEC %d/3" % [gems_got, techs_got], Vector2(13, 33))
	if g.combo >= 2:
		g.ui_text("%d HITS" % g.combo, Vector2(420, 44), 2, g.ui_color("honey"))
	if g.msg_t > 0:
		g.panel(Rect2(60, 238, 360, 18))
		g.draw_string(text_font, Vector2(0, 251), g.msg,
			HORIZONTAL_ALIGNMENT_CENTER, 480, 10, g.ui_color("cream"))
	for name in BUTTONS:
		var rect: Rect2 = BUTTONS[name][0]
		var label: String = BUTTONS[name][1]
		if name == "mute" and not g.audio.enabled:
			label = "MUDO"
		g.button(rect, label, g.touch_held.get(name, false))

func _overlay_title(title: String, lines: Array, prompt: String) -> void:
	g.draw_rect(Rect2(0, 0, 480, 270), Color(g.ui_color("ink"), 0.55))
	g.panel(Rect2(70, 42, 340, 186))
	var width := title_font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	g.draw_string(title_font, Vector2(roundf((480 - width) / 2.0), 82), title,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 24, g.ui_color("cream"))
	var y := 108.0
	for line in lines:
		g.draw_string(text_font, Vector2(0, y), line,
			HORIZONTAL_ALIGNMENT_CENTER, 480, 10, g.ui_color("cream"))
		y += 15.0
	if int(g.t / 30) % 2 == 0:
		g.ui_text(prompt, Vector2(240, 208), 1, g.ui_color("honey"), 1)

func _draw_intro() -> void:
	var lines := [
		"Um samurai jogado no futuro. Colete 5 gemas",
		"magicas e 3 pecas de tecnologia, abra o",
		"portal e volte para o seu tempo.",
		"A/D mover - ESPACO pular x2 - J katana x3",
		"F chute quebra blindagem - K shuriken - L dash",
	]
	if g.save.wins > 0:
		lines.append("Voltou para casa %d vez(es)" % g.save.wins)
	_overlay_title("SAMURAI DO FUTURO", lines, "TOQUE OU ENTER PARA COMECAR")

func _draw_win() -> void:
	_overlay_title("DE VOLTA AO SEU TEMPO", [
		"O portal se fecha atras de voce.",
		"O futuro vira lenda.",
	], "TOQUE OU ENTER PARA JOGAR DE NOVO")

func _draw_pause() -> void:
	_overlay_title("PAUSADO", [
		"P/Esc ou botao II para continuar",
		"M som ligado/desligado",
	], "")
