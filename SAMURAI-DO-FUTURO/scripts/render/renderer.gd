extends RefCounted
## Fundo aprovado pelo Ireno (2026-12-19): procedural Blade Runner v2,
## desenhado direto na grade nativa (tools/build_background_v2.py), em
## 4 camadas 960x270 de parallax: ceu 0.05x, distante 0.25x, media
## 0.55x, frente/chao 1.0x. Paleta dos sprites dele (20 cores) + 5
## azuis. Neon/detalhe acima da faixa dos lutadores e nevoa escura na
## base dos predios para preservar o contraste dos personagens.
## GRADE UNICA: 1px de arte = 1px no viewport 480x270, 1:1 nearest,
## sem mixels. Personagens/props ainda usam o atlas anterior ate as
## poses novas no estilo dos sprites aprovados ficarem prontas.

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
const INK := Color("#181a1f")
const CREAM := Color("#ece5e1")
const ORANGE := Color("#f97606")
const RED := Color("#d77622")
const GROUND := Color("#3b3c3f")
const GROUND_DARK := Color("#181a1f")

var g: Node2D
var atlas_tex: Texture2D
var atlas: Dictionary = {}
var font: Font
var sky_tex: Texture2D
var far_tex: Texture2D
var mid_tex: Texture2D
var fg_tex: Texture2D
var props_tex: Texture2D
var props: Dictionary = {}

func _init(game: Node2D) -> void:
	g = game
	atlas_tex = load("res://assets/samurai_atlas.png")
	atlas = JSON.parse_string(FileAccess.get_file_as_string(
		"res://assets/samurai_atlas.json"))
	font = ThemeDB.fallback_font
	sky_tex = load("res://assets/background_v2/bg_sky.png")
	far_tex = load("res://assets/background_v2/bg_far.png")
	mid_tex = load("res://assets/background_v2/bg_mid.png")
	fg_tex = load("res://assets/background_v2/bg_foreground.png")
	props_tex = load("res://assets/props.png")
	props = JSON.parse_string(FileAccess.get_file_as_string(
		"res://assets/props.json"))

func draw_all() -> void:
	# Parallax aprovado: ceu quase fixo, cidade distante lenta, predios
	# medios com letreiros/carros, frente/chao colado no mundo (1.0x).
	_layer(sky_tex, 0.05)
	_layer(far_tex, 0.25)
	_layer(mid_tex, 0.55)
	for i in range(18): # poeira atmosferica discreta, sem roubar contraste
		var x := fposmod(i * 137.0 - g.visual_clock * 10.0 - g.cam * 0.04, 480.0)
		var y := fposmod(i * 69.0 + sin(g.visual_clock * 0.9 + i) * 7.0, 190.0)
		g.draw_rect(Rect2(roundf(x), roundf(y), 2, 2),
			Color("#5d82ad", 0.35) if i % 3 else Color(ORANGE, 0.35))
	_draw_ground()
	_draw_props(ORANGE)
	# Frente/chao deslocado +13px: a borda do telhado (y=222 na arte)
	# casa com o topo do chao jogavel (470/2 = 235 na tela).
	_layer(fg_tex, 1.0, 13.0)
	_draw_entities()
	_draw_hud()
	if g.state == "intro":
		_overlay("SAMURAI DO FUTURO", [
			"Um samurai jogado no futuro. Colete 5 gemas",
			"magicas e 3 pecas de tecnologia, abra o",
			"portal e volte para o seu tempo.",
			"A/D mover - ESPACO pular x2 - J katana x3",
			"F chute quebra blindagem - K shuriken - L dash",
		] + (["Voltou para casa %d vez(es)" % g.save.wins] if g.save.wins > 0 else []),
			"TOQUE OU ENTER PARA COMECAR")
	elif g.state == "win":
		_overlay("DE VOLTA AO SEU TEMPO", [
			"O portal se fecha atras de voce.", "O futuro vira lenda."],
			"TOQUE OU ENTER PARA JOGAR DE NOVO")
	elif g.state == "paused":
		_overlay("PAUSADO", ["P/Esc ou botao II para continuar",
			"M som ligado/desligado"], "")

func _sx(wx: float) -> float:
	return roundf((wx - g.cam + g.shake_x) / 2.0)

func _sy(wy: float) -> float:
	return roundf((wy + g.shake_y) / 2.0)

func _layer(tex: Texture2D, factor: float, y_offset: float = 0.0) -> void:
	var off := fposmod(roundf(g.cam / 2.0 * factor), 960.0)
	g.draw_texture(tex, Vector2(-off, y_offset))
	g.draw_texture(tex, Vector2(960.0 - off, y_offset))

func _draw_ground() -> void:
	# Solidos na paleta do fundo aprovado. O chao principal recebe a
	# camada frente/chao por cima; aqui ficam plataformas e bordas.
	for s in g.solids:
		var r := Rect2(_sx(s.position.x), _sy(s.position.y),
			s.size.x / 2.0, s.size.y / 2.0)
		if r.position.x + r.size.x < 0.0 or r.position.x > 480.0:
			continue
		g.draw_rect(r, GROUND)
		g.draw_rect(Rect2(r.position.x, r.position.y + r.size.y - 3,
			r.size.x, 3), GROUND_DARK)
		# costuras de painel alinhadas ao mundo
		var seam := r.position.x - fposmod(r.position.x + g.cam / 2.0, 32.0)
		while seam < r.position.x + r.size.x:
			if seam > r.position.x:
				g.draw_rect(Rect2(seam, r.position.y + 5, 1,
					maxf(0.0, r.size.y - 8.0)), GROUND_DARK)
			seam += 32.0
		g.draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 3), CREAM)
		g.draw_rect(Rect2(r.position.x, r.position.y + 3, r.size.x, 2), ORANGE)
		if s.size.y <= 20.0:
			for px in [r.position.x + 8.0, r.position.x + r.size.x - 12.0]:
				g.draw_line(Vector2(px, r.position.y + r.size.y),
					Vector2(px + 10.0, r.position.y + r.size.y + 16.0), GROUND, 4.0)

func _panel(r: Rect2, alpha: float = 0.82) -> void:
	g.draw_rect(r, Color(INK, alpha))
	g.draw_rect(r, ORANGE, false, 1.5)
	g.draw_rect(Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 4)),
		Color(CREAM, 0.35), false, 1.0)

func _text(txt: String, pos: Vector2, size: int, col: Color = CREAM,
		align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
		width: float = -1.0) -> void:
	g.draw_string(font, pos + Vector2(1, 1), txt, align, width, size,
		Color(INK, 0.9))
	g.draw_string(font, pos, txt, align, width, size, col)

func _draw_props(accent: Color) -> void:
	for sign_data in g.LevelData.SIGNS:
		var sx := _sx(sign_data[0])
		if sx < -280.0 or sx > 480.0:
			continue
		var sy := _sy(sign_data[1]) - 26.0
		var tw := font.get_string_size(sign_data[2],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		g.draw_rect(Rect2(sx + 6, sy + 15, 4, 26), INK)
		_panel(Rect2(sx, sy, tw + 14, 16))
		_text(sign_data[2], Vector2(sx + 7, sy + 12), 9)
	for gate in g.gates:
		if gate.open:
			continue
		var x := _sx(gate.rect.position.x)
		if x < -40.0 or x > 520.0:
			continue
		g.draw_rect(Rect2(x - 10, 36, 33, 7), INK)
		g.draw_rect(Rect2(x - 10, 36, 33, 2), ORANGE)
		var gy := 60.0
		while gy < 240.0:
			_prop("gate", Vector2(x + 6, gy),
				0.75 + 0.25 * sin(g.t * 0.3 + gy))
			gy += 32.0
	var swp: Vector2 = g.LevelData.SWITCH_POS
	var sx := _sx(swp.x)
	var sy := _sy(swp.y)
	_prop("switch", Vector2(sx, sy + 8))
	var sc := Color(0.4314, 0.9059, 1.0000) if g.sw.on else Color(1.0000, 0.8196, 0.4000)
	g.draw_circle(Vector2(sx, sy), 8, Color(sc, 0.25))
	if not g.sw.on and sin(g.t * 0.12) > 0.0:
		g.draw_arc(Vector2(sx, sy), 11.0 + sin(g.t * 0.12) * 1.5, 0, TAU, 24,
			Color(1.0000, 0.8196, 0.4000), 1.5)
	if not g.gen.dead:
		var gen: Dictionary = g.gen
		var x := _sx(gen.x)
		var y := _sy(gen.y)
		_prop("generator", Vector2(x + 13, y + 18))
		g.draw_rect(Rect2(x, y - 7, 26, 4), INK)
		g.draw_rect(Rect2(x + 1, y - 6, 24.0 * float(gen.hp) / 12.0, 2), RED)
	for gem in g.gems:
		if gem.got:
			continue
		var c := Vector2(_sx(gem.x), _sy(gem.y) + sin(g.t * 0.09 + gem.x) * 2.5)
		g.draw_circle(c, 11, Color(Color(0.8196, 0.5490, 1.0000), 0.18))
		_prop("gem", c)
	for tech in g.techs:
		if tech.got:
			continue
		var c := Vector2(_sx(tech.x), _sy(tech.y) + sin(g.t * 0.11 + tech.x) * 2.0)
		g.draw_circle(c, 11, Color(Color(0.4314, 0.9059, 1.0000), 0.16))
		_prop("tech", c)
	var px := _sx(g.LevelData.PORTAL_X)
	if px > -80.0 and px < 560.0:
		_prop("portal", Vector2(px, 200),
			1.0 if g.portal_ready() else 0.55)
		if g.portal_ready():
			var swirl: float = g.t * 0.09
			for i in range(3):
				g.draw_arc(Vector2(px, 200), 17.0 - i * 4.5, swirl + i * 2.1,
					swirl + i * 2.1 + 4.2, 24,
					Color(0.8196, 0.5490, 1.0000) if i % 2 == 0 else accent, 2.5)
			g.draw_circle(Vector2(px, 200), 5, Color(CREAM, 0.92))
			if g.t % 5 == 0:
				g.parts.append({"x": g.LevelData.PORTAL_X + randf_range(-36.0, 36.0),
					"y": 452.0, "vx": 0.0, "vy": -randf_range(1.0, 2.4),
					"life": 26.0, "c": Color(0.8196, 0.5490, 1.0000), "w": 4.0,
					"h": 4.0, "grav": 0.0})

func _shadow(cx: float, feet_y: float) -> void:
	var best := -1.0
	for s in g.solids:
		if cx > s.position.x and cx < s.position.x + s.size.x \
				and s.position.y >= feet_y - 4.0 and s.position.y < feet_y + 230.0:
			if best < 0.0 or s.position.y < best:
				best = s.position.y
	if best < 0.0:
		return
	var sc := maxf(0.35, 1.0 - maxf(0.0, best - feet_y) / 260.0)
	g.draw_set_transform(Vector2(_sx(cx), _sy(best) + 2.0), 0.0, Vector2(1.0, 0.26))
	g.draw_circle(Vector2.ZERO, 17.0 * sc, Color(0.03, 0.02, 0.07, 0.45 * sc))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _sprite(name: String, cx: float, bottom: float, face: int,
		flash: bool, alpha: float = 1.0) -> void:
	if not atlas.has(name):
		return
	var r: Array = atlas[name]
	var region := Rect2(r[0], r[1], r[2], r[3])
	var tint := Color(2.6, 2.6, 2.6, alpha) if flash else Color(1, 1, 1, alpha)
	var at := Vector2(_sx(cx) - 56.0, _sy(bottom) - 86.0)
	if face < 0:
		g.draw_set_transform(at + Vector2(112, 0), 0.0, Vector2(-1, 1))
		g.draw_texture_rect_region(atlas_tex,
			Rect2(Vector2.ZERO, Vector2(112, 88)), region, tint)
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		g.draw_texture_rect_region(atlas_tex, Rect2(at, Vector2(112, 88)),
			region, tint)

func _prop(name: String, center: Vector2, alpha: float = 1.0) -> void:
	if not props.has(name):
		return
	var r: Array = props[name]
	g.draw_texture_rect_region(props_tex,
		Rect2(center - Vector2(r[2], r[3]) / 2.0, Vector2(r[2], r[3])),
		Rect2(r[0], r[1], r[2], r[3]), Color(1, 1, 1, alpha))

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
		g.draw_circle(c, 8, Color(Color(0.4314, 0.9059, 1.0000), 0.25))
		_prop("orb", c)
	for gh in g.ghosts:
		_sprite(gh.pose, gh.x, gh.y, gh.face, false, 0.30 * float(gh.life) / 13.0)
	for e in g.enemies:
		if e.dead:
			continue
		_shadow(e.x + e.w / 2.0, e.y + e.h)
		if e.type == "robot" and e.mode == "windup":
			g.draw_rect(Rect2(_sx(e.x + e.w / 2.0 + e.face * 30.0) - 18, 232, 36, 3),
				Color(RED, 0.4 + 0.3 * sin(g.t * 0.6)))
		if e.type == "mercenary" and e.mode == "aim":
			var from := Vector2(_sx(e.x + e.w / 2.0 + e.face * 26.0), _sy(e.y + 16.0))
			var to := Vector2(_sx(g.p.x + 14.0), _sy(g.p.y + 24.0))
			g.draw_line(from, to, Color(RED, 0.45 + 0.3 * sin(g.t * 0.7)), 1.0)
			g.draw_circle(to, 3, Color(RED, 0.8))
		_sprite(_enemy_pose(e), e.x + e.w / 2.0, e.y + e.h, e.face, e.hurt > 6)
		if e.type == "robot" and e.vuln > 0 and e.mode != "down":
			var core := Vector2(_sx(e.x + e.w / 2.0), _sy(e.y + 24.0))
			g.draw_circle(core, 7, Color(ORANGE, 0.35 + 0.25 * sin(g.t * 0.5)))
			g.draw_circle(core, 3.5, Color(1.0000, 0.8196, 0.4000))
		if e.hp < e.maxhp:
			var bx := _sx(e.x)
			var by := _sy(e.y) - 14.0
			g.draw_rect(Rect2(bx, by, e.w / 2.0, 3), Color(INK, 0.85))
			g.draw_rect(Rect2(bx, by, e.w / 2.0 * float(e.hp) / float(e.maxhp), 3), RED)
	var p: Dictionary = g.p
	_shadow(p.x + 14.0, p.y + 50.0)
	if not (p.inv > 0 and p.hurt_t <= 0 and p.dash <= 0 and int(g.t / 3) % 2 == 0):
		_sprite(_player_pose(), p.x + 14.0, p.y + 50.0, p.face, p.hurt_t > 9)
	for a in g.arcs:
		var k := float(a.t) / float(a.life)
		var ang := lerpf(a.a0, a.a1, k)
		var center := Vector2(_sx(a.x), _sy(a.y))
		var r: Array = props["arc_orange"]
		g.draw_set_transform(center, ang * a.face,
			Vector2(a.face, 1.0))
		g.draw_texture_rect_region(props_tex,
			Rect2(Vector2(6, -r[3] / 2.0), Vector2(r[2], r[3])),
			Rect2(r[0], r[1], r[2], r[3]),
			Color(1, 1, 1, 1.0 - k * 0.7))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for s in g.shots:
		var c := Vector2(_sx(s.x), _sy(s.y))
		var r: Array = props["shuriken"]
		g.draw_set_transform(c, s.rot, Vector2.ONE)
		g.draw_texture_rect_region(props_tex,
			Rect2(-Vector2(r[2], r[3]) / 2.0, Vector2(r[2], r[3])),
			Rect2(r[0], r[1], r[2], r[3]))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for s in g.eshots:
		var c := Vector2(_sx(s.x), _sy(s.y))
		g.draw_circle(c, 4, Color(RED, 0.3))
		g.draw_circle(c, 2, RED)
		g.draw_line(c - Vector2(s.vx, s.vy) * 0.9, c, Color(RED, 0.6), 1.5)
	for s in g.shockwaves:
		var c := Vector2(_sx(s.x), 232.0)
		g.draw_arc(c, 14, PI, TAU, 16, ORANGE, 3.0)
		g.draw_arc(c, 8, PI, TAU, 16, Color(1.0000, 0.8196, 0.4000), 2.0)
	for q in g.parts:
		var c: Color = q.c
		c.a = clampf(q.life / 22.0, 0.0, 1.0)
		g.draw_rect(Rect2(_sx(q.x), _sy(q.y),
			maxf(1.0, q.w / 2.0), maxf(1.0, q.h / 2.0)), c)
	for q in g.juice.particles:
		g.draw_rect(Rect2(q.pos - Vector2(g.cam / 2.0, 0), Vector2(2, 2)), q.col)

func _draw_hud() -> void:
	if g.state == "intro":
		return
	var p: Dictionary = g.p
	_panel(Rect2(8, 7, 170, 32))
	g.draw_rect(Rect2(14, 13, 118, 8), INK)
	var hpw := 118.0 * clampf(float(p.hp) / 100.0, 0.0, 1.0)
	g.draw_rect(Rect2(14, 13, hpw, 8), RED if p.hp > 30 else Color(0.8902, 0.2471, 0.1804))
	g.draw_rect(Rect2(14, 13, hpw, 2), CREAM)
	var gems_got := 0
	for gem in g.gems:
		if gem.got:
			gems_got += 1
	var techs_got := 0
	for tech in g.techs:
		if tech.got:
			techs_got += 1
	_text("VIDA %d" % maxi(0, p.hp), Vector2(138, 21), 10)
	_prop("gem", Vector2(22, 30))
	_text("%d/5" % gems_got, Vector2(36, 35), 10, Color(1.0000, 0.8196, 0.4000))
	_prop("tech", Vector2(82, 30))
	_text("%d/3" % techs_got, Vector2(96, 35), 10, Color(1.0000, 0.8196, 0.4000))
	if g.combo >= 2:
		_text("%d HITS" % g.combo, Vector2(372, 52), 16, ORANGE)
	if g.msg_t > 0:
		_panel(Rect2(55, 238, 370, 18))
		_text(g.msg, Vector2(55, 251), 10, CREAM,
			HORIZONTAL_ALIGNMENT_CENTER, 370)
	for name in BUTTONS:
		var rect: Rect2 = BUTTONS[name][0]
		var label: String = BUTTONS[name][1]
		if name == "mute" and not g.audio.enabled:
			label = "MUDO"
		var held: bool = g.touch_held.get(name, false)
		g.draw_rect(rect, Color(ORANGE, 0.55) if held else Color(INK, 0.5))
		g.draw_rect(rect, Color(CREAM, 0.75), false, 1.5)
		_text(label, Vector2(rect.position.x,
			rect.position.y + rect.size.y / 2.0 + 4), 9, CREAM,
			HORIZONTAL_ALIGNMENT_CENTER, rect.size.x)

func _overlay(title: String, lines: Array, prompt: String) -> void:
	g.draw_rect(Rect2(0, 0, 480, 270), Color(INK, 0.55))
	_panel(Rect2(65, 40, 350, 190), 0.92)
	_text(title, Vector2(65, 78), 24, CREAM, HORIZONTAL_ALIGNMENT_CENTER, 350)
	g.draw_rect(Rect2(190, 88, 100, 3), ORANGE)
	var y := 112.0
	for line in lines:
		_text(line, Vector2(65, y), 11, CREAM, HORIZONTAL_ALIGNMENT_CENTER, 350)
		y += 16.0
	if prompt != "" and int(g.t / 30) % 2 == 0:
		_text(prompt, Vector2(65, 212), 11, Color(1.0000, 0.8196, 0.4000),
			HORIZONTAL_ALIGNMENT_CENTER, 350)
