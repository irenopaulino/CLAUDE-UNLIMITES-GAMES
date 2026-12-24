extends RefCounted
## O Olho-Polvo: fim da Fase 1 (sala "O"). Entrada, luta de laser e queda.
## Ele e fixo no meio da sala. O laser mira, TRAVA e so entao dispara, sempre no
## mesmo tempo: quem aprende o ritmo poe um portal no caminho e o raio volta.
##   entrada -> luta -> morte -> fim (saida aberta, noite no buraco)
## Tambem cuida do que anuncia o chefe nas outras salas: o olho que espia pelas
## janelas, a faixa com nome e a tela que apaga antes e depois dele.

const Cuts = preload("res://arte/inimigos/chefe/corte.gd")
const DIR := "res://arte/inimigos/chefe/"
const AT := Vector2(330, 18)          # canto da tela de 300x215 em que ele foi desenhado
const IRIS := Vector2(471, 117)       # meio da pupila olhando para a frente
const HEART := Vector2(479, 112)
const FLOOR := 232.0
const NIGHT := Color("#141830")
const RED := [Color("#8b1c2d"), Color("#ff2a44"), Color("#fff2c4")]
const GOLD := [Color("#c8701f"), Color("#ffcf4a"), Color("#fff2c4")]
const MOON := Color("#8696c0")
const PORTAL_REACH := 25.0            # o mesmo circulo que vale para o mago e para os tiros
const CONE := 0.7                     # e o mesmo cone da magia que sai do portal
const BEAM_HALF := 4.0
const DAMAGE := 3.0

# tempos da luta: fixos, para dar para decorar
const AIM := 0.55                     # a mira segue o mago
const LOCK := 0.55                    # travou: nao segue mais
const BEAM := 0.80
const SWEEP := 1.10
const SWEEP_ARC := 0.45               # para cada lado
const REST := 1.35
const REST_TWIN := 0.35               # entre os dois da ultima fase
const HURT := 0.9                     # fecha o olho depois do golpe

const SHUT := 0
const HALF := 1
const OPEN := 2
const WIDE := 3

const WINDOWS := {"1.3": 161, "2.3": 862, "2.7": 922, "3.4": 938, "3.7": 711, "4.3": 892, "4.6": 1340, "5.3": 938, "5.6": 1656}
const WALK_TO := 128.0
const INTRO := {"door": 0.75, "dark": 1.0, "beat1": 1.35, "beat2": 1.95, "beat3": 2.4, "burst": 2.85, "eye": 3.65, "roar": 3.95, "go": 5.3}
const DEATH := {"close": 1.5, "fall": 2.0, "wall": 2.75, "exit": 3.7}

var g: Node2D
var tex: Dictionary = {}
var dice := RandomNumberGenerator.new() # so visual
var phase := ""             # "" (outra sala) | entrada | luta | morte | fim
var t := 0.0                # relogio da fase atual
var step := ""              # luta: descanso | mira | trava | raio | dor
var step_t := 0.0
var aim_dir := Vector2.DOWN
var aim_spot := Vector2.ZERO
var from_a := 0.0           # raio que varre: comeca e termina
var to_a := 0.0
var twin := false           # falta o segundo raio
var side := 1.0
var hit_done := false       # um raio devolvido vale um golpe
var look := Vector2.ZERO    # quanto a pupila saiu do meio
var lid := SHUT
var grow: Array = []        # quanto cada tentaculo ja saiu da toca
var tense: Array = []       # e quanto esta contraido
var broken := false
var night := false
var cracks := 0
var dark := 0.0             # as velas apagam
var fallen := 0.0
var fall_v := 0.0
var bar := 0.0              # a barra de vida enche na entrada
var chunks: Array = []
var cinema := 0.0           # tarjas de cinema
var title := ["", ""]
var title_t := 0.0
var veil := 0.0             # tela apagada
var veil_node: Control
var leaving := -1.0
var peek := 0.0
var peek_look := 0
var done: Dictionary = {}   # marcos da entrada e da queda que ja tocaram
var kick := Vector2.ZERO    # tranco do corpo
var beam: Array = []        # pedacos do raio neste quadro: [de, ate, devolvido]
var next_boom := 0.0

func _init(game: Node2D) -> void:
	g = game
	for name in Cuts.CORTE:
		tex[name] = load(DIR + name + ".png")
	for name in ["espia", "lasca"]:
		tex[name] = load(DIR + name + ".png")

# ------------------------------------------------------------ entrar e sair de sala

func enter() -> void:
	phase = ""
	t = 0.0
	leaving = -1.0
	beam = []
	chunks = []
	cinema = 0.0
	title_t = 0.0
	dark = 0.0
	peek = 0.0
	done = {}
	if g.blocks.room.cod == "G":
		g.message_time = 0.0
		_title("O GUARDIÃO", "")
	if g.blocks.room.cod != g.blocks.LAST:
		return
	g.message_time = 0.0 # o recado da sala anterior nao entra aqui
	phase = "entrada"
	step = "descanso"
	step_t = 0.0
	broken = false
	night = false
	cracks = 0
	bar = 0.0
	fallen = 0.0
	fall_v = 0.0
	look = Vector2.ZERO
	kick = Vector2.ZERO
	lid = SHUT
	grow = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	tense = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	veil = 1.0
	g.player.pos.x = 14.0
	g.audio.place("silêncio")

## O mago caiu e voltou: sem repetir a cena, ele so abre o olho de novo.
func again() -> void:
	if phase != "luta":
		return
	beam = []
	twin = false
	lid = SHUT
	_rest(1.6)

## Direto para a luta: pulo ou toque na entrada, e os testes.
func skip() -> void:
	if phase != "entrada":
		return
	g.player.pos.x = maxf(g.player.pos.x, g.blocks.room.spawn[0])
	_break_wall(false)
	for i in range(6):
		grow[i] = 1.0
	dark = 0.0
	veil = 0.0
	bar = 1.0
	cinema = 0.0
	title_t = 0.0
	_start_fight()

func boss() -> Dictionary:
	for e in g.enemies:
		if e.kind == "eye":
			return e
	return {}

## O jogador nao manda no mago agora?
func holds() -> bool:
	return phase == "entrada" or leaving >= 0.0

func locks_exit() -> bool:
	return phase == "entrada" or (phase == "morte" and t < DEATH.exit)

## Antes do mago andar: a cena guia os passos dele.
func before(delta: float) -> void:
	if leaving > 0.0:
		leaving = maxf(0.0, leaving - delta)
	if not holds():
		return
	var press: bool = g.jump_queued or Input.is_action_just_pressed("jump") or not g.drag.is_empty()
	g.jump_queued = false
	g.drag = {}
	g.input_lock = maxf(g.input_lock, 0.05) # portal, magia e pausa esperam
	if press and phase == "entrada" and t > 0.4:
		skip()

func axis() -> float:
	if leaving >= 0.0:
		return 0.6 if g.player.pos.x < g.room_width - 12.0 else 0.0
	return 0.55 if g.player.pos.x < WALK_TO else 0.0

## A tela apaga antes do chefe e depois dele. Verdadeiro enquanto ainda apaga.
func fade_out() -> bool:
	if leaving < 0.0:
		var last: bool = g.blocks.room.cod == g.blocks.LAST
		var next: int = g.blocks.index + 1
		if not last and (next >= g.blocks.Data.ROOMS.size() or g.blocks.Data.ROOMS[next].cod != g.blocks.LAST):
			return false
		leaving = 0.45
	return leaving > 0.0

# ------------------------------------------------------------ quadro

func update(delta: float) -> void:
	t += delta
	title_t = maxf(0.0, title_t - delta)
	_peek(delta)
	_chunks(delta)
	if phase == "":
		return
	if phase != "luta" and not boss().is_empty(): # morto, ninguem mais apaga o clarao do golpe
		boss().flash = maxf(0.0, boss().flash - delta)
	kick = kick.move_toward(Vector2.ZERO, delta * 40.0)
	match phase:
		"entrada": _intro(delta)
		"luta": _fight(delta)
		"morte": _death(delta)
	var strain: bool = phase == "luta" and step in ["mira", "trava", "raio", "dor"]
	for i in range(6):
		tense[i] = move_toward(tense[i], 1.0 if strain and i < 4 else 0.0, delta * (4.0 + i * 0.7))
	if phase in ["luta", "fim"]:
		cinema = move_toward(cinema, 0.0, delta * 4.0)
		dark = move_toward(dark, 0.0, delta * 1.5)
	veil = move_toward(veil, 0.0, delta * 2.2)

## Verdadeiro uma vez so, quando o relogio passa de `when`.
func _now(mark: String, when: float) -> bool:
	if t < when or done.has(mark):
		return false
	done[mark] = true
	return true

func _title(big: String, small: String, time: float = 2.2) -> void:
	title = [big, small]
	title_t = time

func _shake(power: float) -> void:
	g.shake = maxf(g.shake, power)

func _hide_all() -> void:
	for e in g.enemies:
		e.hidden = 0.2

func _intro(delta: float) -> void:
	_hide_all()
	cinema = move_toward(cinema, 1.0, delta * 3.0)
	if _now("door", INTRO.door):
		g.audio.sfx("porta_bate")
		_shake(3.5)
		for k in range(12):
			g.fx._bit(Vector2(8.0 + dice.randf() * 14.0, 160.0 + dice.randf() * 70.0), Vector2(dice.randf_range(10, 60), dice.randf_range(-20, 10)), "dust", 0.5, 2, 60.0)
	if t > INTRO.dark and t < INTRO.roar:
		dark = move_toward(dark, 1.0, delta * 2.6)
	for i in range(3):
		if _now("beat%d" % i, INTRO["beat%d" % (i + 1)]):
			g.audio.sfx("coracao")
			cracks = i + 1
			_shake(2.4 + i)
			g.juice.flash(Vector2(475, 70), 60.0 + i * 25.0, 0.5, RED[1], 0.35)
			for k in range(8 + i * 5):
				g.fx._bit(Vector2(475.0 + dice.randf_range(-1, 1) * (30.0 + i * 22.0), 40.0 + dice.randf() * 70.0), Vector2(dice.randf_range(-20, 20), 0), "dust", 0.7, dice.randi_range(1, 3), 300.0)
	peek_look = 0 if t < INTRO.beat1 + 0.1 else (1 if fposmod(t, 0.6) < 0.08 else 2)
	if _now("burst", INTRO.burst):
		_break_wall(true)
	for i in range(6):
		var born: float = INTRO.burst + 0.12 + [0.0, 0.24, 0.10, 0.34, 0.18, 0.42][i]
		if t > born and grow[i] < 1.0:
			if grow[i] == 0.0:
				g.audio.sfx("land", Vector2.INF, 2.0)
				_shake(2.6)
			grow[i] = minf(1.0, grow[i] + delta * 4.2)
	if t > INTRO.eye:
		lid = HALF if t < INTRO.eye + 0.16 else OPEN
		_look_at_mage(delta, 9.0)
	if _now("roar", INTRO.roar):
		roar(1.0)
		g.audio.place("Olho-Polvo")
		_title("OLHO-POLVO", "O CARCEREIRO DO CALABOUÇO", INTRO.go - INTRO.roar)
	if t > INTRO.roar:
		lid = WIDE
		dark = move_toward(dark, 0.0, delta * 1.4)
		bar = minf(1.0, (t - INTRO.roar) / 0.9)
		if t < INTRO.roar + 0.7:
			_shake(2.6)
	if t > INTRO.go:
		_start_fight()

func roar(power: float) -> void:
	g.audio.sfx("rugido", Vector2.INF, -4.0 * (1.0 - power))
	_shake(5.0 * power)
	g.juice.flash(HEART, 150.0, 0.7 * power, RED[1], 0.5)
	for k in range(3):
		g.rings.append({"pos": pupil(), "r": 10.0 + k * 22.0, "life": 0.42, "color": RED[1]})
	for k in range(int(26 * power)): # po que cai do teto
		g.fx._bit(Vector2(480.0 + dice.randf_range(-300, 300), 26.0), Vector2(dice.randf_range(-8, 8), dice.randf_range(0, 50)), "dust", dice.randf_range(0.5, 0.9), dice.randi_range(1, 3), 260.0)

func _break_wall(show: bool) -> void:
	broken = true
	cracks = 0
	if not show:
		return
	g.audio.sfx("parede")
	_shake(8.0)
	g.juice.flash(Vector2(475, 90), 170.0, 1.0, GOLD[2], 0.3)
	for k in range(30):
		var way := Vector2.from_angle(dice.randf() * TAU)
		chunks.append({"pos": Vector2(475, 95) + way * Vector2(60, 50) * dice.randf(), "vel": way * dice.randf_range(60, 250) + Vector2(0, -90),
			"kind": dice.randi_range(0, 3), "t": 0.0, "down": false})
	for k in range(44):
		g.fx._bit(Vector2(475.0 + dice.randf_range(-70, 70), 95.0 + dice.randf_range(-55, 55)), Vector2(dice.randf_range(-130, 130), dice.randf_range(-110, 40)), "dust", dice.randf_range(0.5, 1.0), 3, 90.0)

func _chunks(delta: float) -> void:
	for i in range(chunks.size() - 1, -1, -1):
		var c: Dictionary = chunks[i]
		c.t += delta
		if not c.down:
			c.vel.y += 620.0 * delta
			c.pos += c.vel * delta
			if c.pos.y > FLOOR - 5.0:
				c.pos.y = FLOOR - 5.0
				if c.vel.y > 130.0:
					c.vel = Vector2(c.vel.x * 0.5, -c.vel.y * 0.32)
				else:
					c.down = true
		if c.t > 1.7:
			chunks.remove_at(i)

# ------------------------------------------------------------ luta

func _start_fight() -> void:
	phase = "luta"
	t = 0.0
	lid = OPEN
	g.audio.place("Olho-Polvo")
	for e in g.enemies:
		e.hidden = 0.0
	_rest(1.2)

func _rest(time: float) -> void:
	_step("descanso", time)

func _step(name: String, time: float) -> void:
	step = name
	step_t = time

func pupil() -> Vector2:
	return IRIS + look + kick

func _chest() -> Vector2:
	return g.player.pos + Vector2(0, -15)

func _look_at_mage(delta: float, speed: float) -> void:
	var to: Vector2 = _chest() - HEART
	var far := clampf(to.x / 260.0, -1.0, 1.0)
	look = look.lerp(Vector2(6.0 + far * 21.0, clampf(to.y / 60.0, -2.0, 4.0)), 1.0 - exp(-delta * speed))

## 1 = um raio parado; 2 = varre; 3 = dois seguidos.
func rage(e: Dictionary) -> int:
	return 1 if e.hp > 12.0 else (2 if e.hp > 6.0 else 3)

func _fight(delta: float) -> void:
	var e := boss()
	if e.is_empty() or e.dead:
		return
	step_t -= delta
	beam = []
	match step:
		"descanso":
			lid = SHUT if step_t > 1.4 else (HALF if step_t > 1.25 else OPEN)
			_look_at_mage(delta, 5.0)
			if step_t <= 0.0:
				_step("mira", AIM if not twin or rage(e) < 3 else AIM * 0.7)
				hit_done = false
				g.audio.sfx("eye_mira")
		"mira":
			lid = WIDE
			_look_at_mage(delta, 12.0)
			aim_spot = _chest()
			aim_dir = (aim_spot - pupil()).normalized()
			beam = trace(aim_dir)
			if step_t <= 0.0:
				_lock(e)
		"trava":
			beam = trace(aim_dir)
			g.juice.gather(pupil(), 1, "danger", 26.0, 0.2)
			if step_t <= 0.0:
				_step("raio", SWEEP if rage(e) == 2 else BEAM)
				if rage(e) == 2:
					aim_dir = Vector2.from_angle(from_a)
				g.audio.sfx("laser")
				_shake(4.0)
				g.juice.flash(pupil(), 90.0, 0.9, RED[1], 0.25)
		"raio":
			if rage(e) == 2:
				aim_dir = Vector2.from_angle(lerpf(from_a, to_a, 1.0 - clampf(step_t / SWEEP, 0.0, 1.0)))
			beam = trace(aim_dir)
			kick = -aim_dir * 3.0
			_shake(2.2)
			_burn(e)
			if step == "raio" and step_t <= 0.0:
				if rage(e) == 3 and not twin:
					twin = true
					_rest(REST_TWIN)
				else:
					twin = false
					_rest(REST)
		"dor":
			lid = SHUT if step_t > 0.3 else HALF
			if step_t <= 0.0:
				_rest(REST * 0.7)

func _lock(e: Dictionary) -> void:
	_step("trava", LOCK)
	g.audio.sfx("runa_liga", Vector2.INF, 3.0)
	if rage(e) == 2:
		side = -side
		var a := aim_dir.angle()
		from_a = a - SWEEP_ARC * side
		to_a = a + SWEEP_ARC * side

## Por onde o raio passa: da pupila ate a pedra; se achar um portal antes, sai do outro.
func trace(dir: Vector2) -> Array:
	var from := pupil()
	var reach := _wall(from, dir)
	var gate := ""
	if g.portals.blue.active and g.portals.orange.active:
		for key in ["blue", "orange"]:
			var at := _circle(from, dir, g.portals[key].pos, PORTAL_REACH)
			if at < reach:
				reach = at
				gate = key
	if gate == "":
		return [[from, from + dir * reach, false]]
	var mouth: Vector2 = g.portals[gate].pos
	var out: Vector2 = g.portals["orange" if gate == "blue" else "blue"].pos
	var back := (HEART - out).normalized()
	if back.dot(dir) <= CONE: # nao saiu virado para ele: segue reto
		back = dir
	var far := _wall(out, back)
	var e := boss()
	if not e.is_empty() and not e.dead:
		far = minf(far, _box(out, back, Rect2(e.pos.x - e.size.x * 0.5, e.pos.y - e.size.y, e.size.x, e.size.y)))
	return [[from, mouth, false], [out, out + back * far, true]]

func _wall(from: Vector2, dir: Vector2) -> float:
	var best := 1400.0
	for s in g.solids:
		best = minf(best, _box(from, dir, s))
	return best

static func _box(from: Vector2, dir: Vector2, r: Rect2) -> float:
	var near := 0.0
	var far := 9999.0
	for k in range(2):
		if absf(dir[k]) < 0.0001:
			if from[k] < r.position[k] or from[k] > r.end[k]:
				return 9999.0
			continue
		var a: float = (r.position[k] - from[k]) / dir[k]
		var b: float = (r.end[k] - from[k]) / dir[k]
		near = maxf(near, minf(a, b))
		far = minf(far, maxf(a, b))
	return near if near <= far else 9999.0

static func _circle(from: Vector2, dir: Vector2, center: Vector2, radius: float) -> float:
	var along := (center - from).dot(dir)
	var off := (center - from - dir * along).length()
	if along <= 0.0 or off > radius:
		return 9999.0
	return maxf(0.0, along - sqrt(radius * radius - off * off))

func _burn(e: Dictionary) -> void:
	var chest := _chest()
	var near := Geometry2D.get_closest_point_to_segment(chest, beam[0][0], beam[0][1])
	if near.distance_to(chest) < BEAM_HALF + 7.0:
		g.blocks.cause = "raio"
		g.player_ctl._damage_player(1.0, Vector2(signf(chest.x - HEART.x) * 160.0, -120.0))
		if g.mage_death.active():
			beam = []
			_rest(REST)
			return
	var tip: Vector2 = beam[-1][1]
	g.juice.spray(tip, -(beam[-1][1] - beam[-1][0]).normalized(), 2, "gold" if beam[-1][2] else "fire", 170.0, 1.1, 300.0)
	if beam.size() < 2:
		return
	if not done.has("volta"):
		done.volta = true
		g.audio.sfx("devolve")
	for o in g.enemies: # o raio devolvido queima os olhinhos no caminho
		if o.kind == "eyelet" and not o.dead:
			var mid: Vector2 = o.pos + Vector2(0, -6)
			if Geometry2D.get_closest_point_to_segment(mid, beam[1][0], beam[1][1]).distance_to(mid) < 13.0:
				g.block_enemies.kill(o)
	if hit_done or not Rect2(e.pos.x - e.size.x * 0.5, e.pos.y - e.size.y, e.size.x, e.size.y).grow(3.0).has_point(tip):
		return
	hit_done = true
	if g.block_enemies._eyelets_alive():
		g.audio.sfx("escudo")
		g.juice.ripple(HEART, Color("#56d4f0"), 0.3)
		g.ui._show_message("Os olhinhos protegem o Olho!", 1.8)
		return
	_wound(e, tip)

func _wound(e: Dictionary, at: Vector2) -> void:
	var before := rage(e)
	done.erase("volta")
	beam = []
	twin = false
	e.hp -= DAMAGE
	e.flash = 0.16
	kick = (HEART - at).normalized() * 7.0
	g.audio.sfx("hit")
	g.audio.sfx("eye_dor")
	_shake(6.0)
	g.juice.flash(at, 120.0, 1.0, GOLD[1], 0.3)
	g.rings.append({"pos": at, "r": 8.0, "life": 0.4, "color": GOLD[1]})
	g.juice.spray(at, (at - HEART).normalized(), 26, "wax", 210.0, 1.2, 420.0) # escamas
	if e.hp <= 0.0:
		_start_death(e)
		return
	_step("dor", HURT)
	if rage(e) != before: # ficou com raiva: a luta mudou
		roar(0.7)

# ------------------------------------------------------------ queda

func _start_death(e: Dictionary) -> void:
	e.hp = 0.0
	e.dead = true
	phase = "morte"
	t = 0.0
	done = {}
	next_boom = 0.0
	g.projectiles.clear()
	for o in g.enemies:
		if not o.dead:
			g.block_enemies.kill(o)
	g.audio.place("silêncio")
	g.audio.sfx("eye_morre")
	g.audio.sfx("rugido")

func _death(delta: float) -> void:
	beam = []
	cinema = move_toward(cinema, 1.0 if t < DEATH.exit - 0.4 else 0.0, delta * 3.0)
	if t < DEATH.close: # raios sem dono, estouros pelo corpo
		lid = WIDE if fposmod(t, 0.26) < 0.17 else HALF
		look = Vector2(6.0 + sin(t * 17.0) * 22.0, cos(t * 23.0) * 4.0)
		kick = Vector2(sin(t * 61.0) * 2.0, cos(t * 47.0) * 2.0)
		_shake(3.4)
		for k in range(2):
			var way := Vector2.from_angle(t * (2.3 if k == 0 else -3.1) + k * 2.2 + sin(t * 4.0))
			beam.append([pupil(), pupil() + way * _wall(pupil(), way), k == 1])
		if t > next_boom:
			next_boom = t + 0.15
			var at := HEART + Vector2(dice.randf_range(-60, 60), dice.randf_range(-42, 42))
			g.audio.sfx("magia_bate")
			g.juice.flash(at, 70.0, 0.8, GOLD[1], 0.2)
			g.rings.append({"pos": at, "r": 6.0, "life": 0.3, "color": GOLD[1]})
			g.juice.spray(at, Vector2.UP, 9, "wax", 170.0, 1.6, 380.0)
			g.juice.spray(at, Vector2.UP, 5, "fire", 120.0, 1.6, 120.0)
	else:
		lid = HALF if t < DEATH.close + 0.18 else SHUT
		look = look.lerp(Vector2(6, 4), delta * 6.0)
	for i in range(6): # solta a parede, um braco de cada vez
		var lets_go: float = DEATH.close + [0.30, 0.0, 0.42, 0.12, 0.52, 0.22][i]
		if t > lets_go and grow[i] > 0.0:
			if grow[i] == 1.0:
				g.audio.sfx("land", Vector2.INF, 1.0)
				_shake(2.4)
			grow[i] = maxf(0.0, grow[i] - delta * 5.0)
	if _now("fall", DEATH.fall):
		g.audio.sfx("chefe_cai")
		night = true
		_shake(5.0)
	if t > DEATH.fall:
		fall_v += 520.0 * delta
		fallen += fall_v * delta
	if _now("wall", DEATH.wall): # bateu la embaixo
		_shake(9.0)
		g.juice.flash(Vector2(480, 150), 190.0, 0.9, MOON, 0.6)
		for k in range(40):
			g.fx._bit(Vector2(480.0 + dice.randf_range(-75, 75), 172.0), Vector2(dice.randf_range(-50, 50), -dice.randf_range(30, 150)), "dust", dice.randf_range(0.6, 1.1), 3, 60.0)
	if _now("exit", DEATH.exit):
		phase = "fim"

# ------------------------------------------------------------ ele espia pelas janelas

func _peek(delta: float) -> void:
	var cod: String = g.blocks.room.cod
	if not WINDOWS.has(cod):
		return
	var far: float = g.player.pos.x - WINDOWS[cod]
	peek = move_toward(peek, 1.0 if absf(far) < 170.0 else 0.0, delta * 3.0)
	peek_look = 0 if peek < 0.2 or fposmod(g.elapsed, 3.1) < 0.12 else (1 if peek < 0.6 else (2 if absf(far) < 45.0 else (3 if far < 0.0 else 4)))

# ------------------------------------------------------------ desenho

func _tent_frame(i: int) -> int:
	if grow[i] < 1.0:
		return 8 + mini(int(grow[i] * 5.0), 4)
	if tense[i] < 0.25:
		return int(g.elapsed * 6.0 + i * 1.3) % 8
	if tense[i] < 0.55:
		return 17
	return 18 if tense[i] < 0.85 else 13 + int(g.elapsed * 14.0 + i) % 4

func _piece(name: String, off: Vector2, frame: int, tint: Color, bottom: float = 999.0) -> void:
	var cut: Array = Cuts.CORTE[name]
	var s := Vector2(tex[name].get_width() / float(cut[2]), tex[name].get_height())
	var at := (AT + Vector2(cut[0], cut[1]) + off).round()
	var tall := minf(s.y, bottom - at.y)
	if tall > 0.0:
		g.draw_texture_rect_region(tex[name], Rect2(at, Vector2(s.x, tall)), Rect2(s.x * frame, 0, s.x, tall), tint)

func _peep(center: float, at_y: float) -> void:
	if peek_look == 0:
		return
	var from := peek_look * 29.0
	for bar_ in [[0, 4], [7, 7], [17, 6], [26, 3]]: # so entre as barras da janela
		g.draw_texture_rect_region(tex.espia, Rect2(center - 14.0 + bar_[0], at_y, bar_[1], 13), Rect2(from + bar_[0], 0, bar_[1], 13))

## Atras do mago e dos portais, na frente da parede.
func draw() -> void:
	if WINDOWS.has(g.blocks.room.cod):
		_peep(WINDOWS[g.blocks.room.cod], 53.0)
	if phase == "":
		return
	if dark > 0.0:
		g.draw_rect(Rect2(-40, 0, g.room_width + 80, 290), Color(NIGHT, dark * 0.62))
	if not broken:
		if cracks > 0:
			_piece("racha", Vector2.ZERO, cracks - 1, Color.WHITE)
			_peep(475.0, 54.0)
		return
	var e := boss()
	var tint := Color.WHITE.lerp(Color(0.42, 0.42, 0.62), dark)
	var skin := Color(2.3, 1.9, 1.6) if not e.is_empty() and e.flash > 0.0 else tint
	_piece("noite" if night else "vao", Vector2.ZERO, 0, tint)
	var breath := Vector2(0, roundf(sin(g.elapsed * 2.1)))
	var body: Vector2 = kick + breath + Vector2(0, fallen)
	var there: bool = grow.max() > 0.0 or phase != "entrada"
	if there and fallen < 170.0:
		var floor_y := AT.y + 160.0
		_piece("globo", body, 0, skin, floor_y)
		_piece("iris", body + look, 0, skin, floor_y)
		_piece("corpo", body, lid, skin, floor_y)
	_piece("frente", Vector2.ZERO, 0, tint)
	if there:
		for i in range(6):
			if grow[i] > 0.0:
				_piece("tentaculo-%d" % i, Vector2(4, 5) + breath, _tent_frame(i), Color(0, 0, 0, 0.30))
		for i in range(6):
			if grow[i] > 0.0:
				_piece("tentaculo-%d" % i, body if fallen == 0.0 else kick + breath, _tent_frame(i), skin)
		if grow.max() >= 1.0 and fallen == 0.0:
			_piece("raiz", body, 0, skin)

func draw_chunks() -> void:
	for c in chunks:
		if c.t > 1.4 and int(c.t * 30.0) % 2 == 0:
			continue
		g.draw_texture_rect_region(tex.lasca, Rect2((c.pos - Vector2(12, 14)).round(), Vector2(24, 22)), Rect2(c.kind * 24, 0, 24, 22))

## Por cima de todos: a mira pontilhada e o raio em quadradinhos inteiros.
func draw_beam() -> void:
	draw_chunks()
	if beam.is_empty():
		return
	if phase == "luta" and step in ["mira", "trava"]:
		var locked: bool = step == "trava"
		var gap := 5.0 if locked else 9.0
		for b in beam:
			_dots(b[0], b[1], gap, 2.0 if not locked or int(g.elapsed * 24.0) % 2 else 3.0, (GOLD if b[2] else RED)[1])
		if locked and rage(boss()) == 2: # mostra de onde ate onde ele vai varrer
			var part := fposmod((LOCK - step_t) * 3.2, 1.0)
			for a in [from_a, to_a, lerpf(from_a, to_a, part)]:
				var dir := Vector2.from_angle(a)
				_dots(pupil(), pupil() + dir * _wall(pupil(), dir), 12.0, 2.0, RED[0] if a != from_a else RED[1])
		return
	for b in beam:
		_ray(b[0], b[1], GOLD if b[2] else RED)

func _dots(a: Vector2, b: Vector2, gap: float, size: float, color: Color) -> void:
	var far := a.distance_to(b)
	var dir := (b - a) / maxf(far, 0.01)
	var d := fposmod(g.elapsed * 60.0, gap) + 16.0
	while d < far:
		g.draw_rect(Rect2((a + dir * d).round() - Vector2.ONE, Vector2(size, size)), color)
		d += gap

func _ray(a: Vector2, b: Vector2, tones: Array) -> void:
	var far := a.distance_to(b)
	var dir := (b - a) / maxf(far, 0.01)
	var beat := int(g.elapsed * 30.0)
	for layer in range(3):
		var size: float = [11.0, 7.0, 3.0][layer]
		var d := 0.0
		while d < far:
			var wide: float = size + (2.0 if (int(d / 3.0) * 7 + beat * 5) % 11 < 3 and layer < 2 else 0.0)
			g.draw_rect(Rect2((a + dir * d).round() - Vector2.ONE * floorf(wide * 0.5), Vector2(wide, wide)), tones[layer])
			d += 3.0
	for at in [a, b]: # boca e ponta: cruz de luz
		var arm := 9.0 + float(beat % 2) * 4.0
		g.draw_rect(Rect2(at.round() - Vector2(arm, 1), Vector2(arm * 2.0, 3)), tones[1])
		g.draw_rect(Rect2(at.round() - Vector2(1, arm), Vector2(3, arm * 2.0)), tones[1])
		g.draw_rect(Rect2(at.round() - Vector2(3, 3), Vector2(7, 7)), tones[2])

## Luz viva: o raio, a brasa do olho e, no fim, a lua entrando pelo buraco.
func light(l: Node2D) -> void:
	if phase == "":
		return
	if broken and fallen == 0.0 and lid > SHUT:
		l._glow(pupil(), 46.0, 0.30, Color(1.0, 0.45, 0.10))
	if night:
		var up := clampf((t - DEATH.fall) * 1.2, 0.0, 1.0) if phase == "morte" else 1.0
		l._glow(Vector2(507, 81), 60.0, 0.34 * up, Color(0.55, 0.66, 0.95))
		l._glow(Vector2(480, 190), 120.0, 0.22 * up, Color(0.40, 0.52, 0.90), 0.7)
	if phase == "luta" and step in ["mira", "trava"]:
		return
	for b in beam:
		var color := Color(1.0, 0.72, 0.20) if b[2] else Color(1.0, 0.16, 0.22)
		for k in range(4):
			l._glow(b[0].lerp(b[1], k / 3.0), 54.0, 0.38, color)
		l._add(b[1], 90.0, 0.7, Vector3(2.8, 1.0, 0.4))

## Quanto da chama existe: apagam na entrada; as que o buraco comeu nao voltam.
func candle(f: Array) -> float:
	if phase == "":
		return 1.0
	if broken and f[1] > 385.0 and f[1] < 572.0:
		return 0.0
	return 1.0 - dark

# ------------------------------------------------------------ por cima da tela

func draw_hud(hud: Control) -> void:
	if veil_node == null:
		veil_node = Control.new()
		veil_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		veil_node.draw.connect(func() -> void: veil_node.draw_rect(Rect2(-20, -20, 4000, 4000), Color(NIGHT, veil_now())))
		g.hud_layer.add_child(veil_node)
	veil_node.queue_redraw()
	if cinema > 0.0:
		var tall := roundf(26.0 * cinema)
		hud.draw_rect(Rect2(-20, -20, hud.size.x + 40.0, tall + 20.0), NIGHT)
		hud.draw_rect(Rect2(-20, hud.size.y - tall, hud.size.x + 40.0, tall + 40.0), NIGHT)
	if title_t <= 0.0:
		return
	var total := 1.35 if phase == "entrada" else 2.2
	var come := clampf((total - title_t) / 0.14, 0.0, 1.0)
	var go := clampf(title_t / 0.2, 0.0, 1.0)
	var font: Font = hud.skin.TITLE
	var big := 24.0
	var w := font.get_string_size(title[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var y := hud.size.y - 50.0
	var slide := roundf((1.0 - come) * -60.0)
	hud.draw_rect(Rect2(-20, y - 7.0, hud.size.x + 40.0, big + 24.0), Color(NIGHT, 0.72 * go))
	hud.draw_string(font, Vector2(roundf((hud.size.x - w) * 0.5) + slide, y + font.get_ascent()), title[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1, 1, 1, go))
	hud._write(title[1], (hud.size.x - hud._width(title[1])) * 0.5 - slide, y + big + 3.0, Color(hud.skin.CREAM, go), Color(NIGHT, go))

func veil_now() -> float:
	return maxf(veil, 1.0 - leaving / 0.45 if leaving >= 0.0 else 0.0)
