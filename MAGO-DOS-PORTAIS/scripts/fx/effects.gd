extends RefCounted
## Juice e pontuacao: combo por verbos, textos flutuantes, aneis, particulas.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Balance = preload("res://scripts/core/balance.gd")
const RoomData = preload("res://scripts/rooms/room_data.gd")

## Do claro ao escuro, so cores de arte/paleta/paleta-mestra.json.
const RAMPS := {
	"dust": [Color("#c8cde4"), Color("#8a8fb0"), Color("#565b7e")],
	"spark": [Color("#fff2c4"), Color("#ffcf4a"), Color("#c8701f")],
	"gold": [Color("#fff8e6"), Color("#ffcf4a"), Color("#c8701f")],
	"fire": [Color("#fff2c4"), Color("#ffcf4a"), Color("#c8701f"), Color("#e0502f")],
	"magic": [Color("#eaffff"), Color("#b4e6f2"), Color("#56d4f0"), Color("#1d74a4")],
	"rune": [Color("#c48ae4"), Color("#8250c6"), Color("#52349a")],
	"wax": [Color("#ec847c"), Color("#bd3e3c"), Color("#8b1c2d")],
	"wood": [Color("#dba04e"), Color("#945634"), Color("#502a38")],
	"iron": [Color("#f2faf8"), Color("#8696c0"), Color("#4d5a86")],
	"bone": [Color("#fff8e6"), Color("#ebdccf"), Color("#b8aed2")],
	"green": [Color("#a0bb53"), Color("#6f964d"), Color("#3e723e")],
	"fur": [Color("#b06c52"), Color("#8c5258"), Color("#70435c")],
	"danger": [Color("#fff2c4"), Color("#e0502f"), Color("#bd3e3c")],
	"blue": [Color("#eaffff"), Color("#8ce6ff"), Color("#38b6ff")],
	"orange": [Color("#fff2c4"), Color("#ffd9a0"), Color("#ff8a29")],
}
## Lasca que cada inimigo solta ao levar golpe.
const HIDE := {"goblin": "green", "skeleton": "bone", "cultist": "wax", "bat": "fur", "spider": "fur",
	"hound": "fur", "eyelet": "wax", "eye": "wax", "guardian": "iron"}
const MAX_BITS := 160       # teto para celular e PC fraco
const MAX_AMBIENT := 60     # acima disto as brasas esperam
const EMBER_EVERY := 0.05
const STEP_DUST := 22.0     # pixels corridos entre duas poeiras

var g: Node2D
var dice := RandomNumberGenerator.new() # proprio: efeito nao gasta o sorteio do jogo
var spare: Array = []       # particulas prontas para reaproveitar
var ramp_cache: Dictionary = {}
var turn := 0
var seen: Dictionary = {}   # como a sala estava no quadro passado

func _init(game: Node2D) -> void:
	g = game


func _add_score(n: int, pos: Variant, label: String = "+", verb: String = "") -> int:
	if g.blocks.on(): # em blocos nao ha pontos nem combo
		return 0
	if g.combo_t <= 0.0:
		g.combo = 0
		g.combo_verbs.clear()
	g.combo += 1
	g.combo_t = 3.0
	g.room_max_combo = maxi(g.room_max_combo, g.combo)
	# Encadear verbos DIFERENTES multiplica mais que repetir o mesmo.
	if verb != "" and verb not in g.combo_verbs:
		g.combo_verbs.append(verb)
	var mult = 1.0 + minf(float(g.combo - 1), 10.0) * 0.15 \
		+ maxf(0.0, float(g.combo_verbs.size() - 1)) * 0.35
	var pts = int(roundf(float(n) * mult))
	g.score += pts
	if pos != null:
		g.floaters.append({
			"pos": pos, "text": label + str(pts), "life": 1.0,
			"color": Color.html("#ffe659") if g.combo >= 5 else Color.WHITE,
			"size": 17 if g.combo >= 5 else 13,
		})
	return pts

func _verb_action(id: String, label: String, pos: Variant, points: int = 25) -> void:
	_add_score(points, pos, label + " +", id)

func _ring(pos: Vector2, color: Color) -> void:
	g.rings.append({"pos": pos, "r": 8.0, "life": 0.4, "color": color})

func _trick(id: String, text: String) -> void:
	if not g.blocks.on() and not g.trick_flags.has(id):
		g.trick_flags[id] = true
		g.ui._show_message(text, 2.2)
		_add_score(25, g.player.pos, "TRUQUE +")
		_ring(g.player.pos, Color.html("#ffe659"))

# ---------------------------------------------------------------- Particulas
# Quadradinhos em pixel inteiro, opacos: em vez de sumir aos poucos, trocam de
# cor pela paleta-mestra (arte/paleta), do claro ao escuro. So visual: usam um
# sorteio proprio e nunca escrevem em corpo, velocidade ou relogio do jogo.

## Estouro para todos os lados; a cor pedida cai na rampa mais proxima.
func _burst(at: Vector2, count: int, color: Color, speed: float) -> void:
	var ramp := _ramp_for(color)
	for i in range(count):
		_bit(at, Vector2.from_angle(dice.randf() * TAU) * dice.randf_range(speed * 0.35, speed),
			ramp, dice.randf_range(0.2, 0.5), dice.randi_range(1, 3), 190.0)

func _ramp_for(color: Color) -> String:
	var key := color.to_html(false)
	if not ramp_cache.has(key):
		var best := 9.0
		for r in RAMPS:
			if r == "danger": # so quem machuca pede esta, pelo nome
				continue
			for c in [RAMPS[r][0], RAMPS[r][1]]:
				var d := absf(c.r - color.r) + absf(c.g - color.g) + absf(c.b - color.b)
				if d < best:
					best = d
					ramp_cache[key] = r
	return ramp_cache[key]

## Uma particula. Reaproveita as que ja sumiram para nao alocar por quadro.
func _bit(at: Vector2, vel: Vector2, ramp: String, time: float, size: int, weight: float) -> Dictionary:
	if not _in_view(at.x):
		return {}
	var p: Dictionary
	if g.particles.size() >= MAX_BITS:
		p = g.particles[turn % MAX_BITS]
		turn += 1
	else:
		p = {} if spare.is_empty() else spare.pop_back()
		g.particles.append(p)
	p.at = at
	p.pos = at.round()
	p.vel = vel
	p.ramp = RAMPS[ramp]
	p.color = p.ramp[0]
	p.size = size
	p.big = size
	p.t = 0.0
	p.time = time
	p.life = 1.0 # quem manda e t/time; cheio aqui = desenho opaco
	p.weight = weight
	p.tall = 1.0 # risco em pe: vento da queda
	return p

func _in_view(x: float) -> bool:
	return absf(x - g.cam_x) < g.view_w * 0.5 + 24.0

func _update_particles(delta: float) -> void:
	for i in range(g.particles.size() - 1, -1, -1):
		var p: Dictionary = g.particles[i]
		p.t += delta
		if p.t >= p.time:
			spare.append(p)
			g.particles[i] = g.particles[-1]
			g.particles.pop_back()
			continue
		p.vel.y += p.weight * delta
		p.at += p.vel * delta
		p.pos = p.at.round()
		var age: float = p.t / p.time
		p.color = p.ramp[mini(int(age * p.ramp.size()), p.ramp.size() - 1)]
		p.size = maxi(1, p.big - int(age * 2.0))
	if g.blocks.on() and g.state == "playing" and not g.mage_death.active():
		_watch(delta)

# ---------------------------------------------------------------- Reacoes da fase em blocos
# Olha o que mudou desde o quadro passado e responde com efeito.

func _watch(delta: float) -> void:
	var o: RefCounted = g.block_objects
	var fresh: bool = seen.get("index", -1) != g.blocks.index or g.room_time < float(seen.get("time", 0.0))
	seen.time = g.room_time
	g.juice.watch(delta, fresh)
	if fresh:
		_look_again(o)
		return
	_watch_mage(delta)
	_watch_boxes(o)
	_watch_room(o)
	_watch_enemies()
	_watch_shots()
	_embers(delta, o)

## Sala nova: decora o estado, sem reagir a ele.
func _look_again(o: RefCounted) -> void:
	var p: Dictionary = g.player
	seen = {"index": g.blocks.index, "time": g.room_time, "pos": p.pos, "vy": 0.0, "face": p.face,
		"ground": p.grounded, "cd": p.portal_cd, "run": 0.0, "fly": 0.0, "mark": p.pos, "ember": 0.0,
		"gates": o.gates.duplicate(), "blink": g.blocks.blink_on(), "found": g.blocks.found.size(),
		"levers": o.levers.map(func(v: float) -> bool: return v > 0.0),
		"plates": g.blocks.room.botao.map(func(b: Array) -> bool: return o.button_down(b)),
		"box_vy": o.boxes.map(func(_b: Dictionary) -> float: return 0.0),
		"hp": g.enemies.map(func(e: Dictionary) -> float: return e.hp),
		"dead": g.enemies.map(func(e: Dictionary) -> bool: return e.dead)}

func _watch_mage(delta: float) -> void:
	var p: Dictionary = g.player
	var feet: Vector2 = p.pos
	var crossed: bool = p.portal_cd > seen.cd
	if not crossed and feet.distance_to(seen.pos) > 40.0: # voltou da queda: nao e corrida nem pouso
		seen.fly = 0.0
	elif p.grounded:
		if not seen.ground and seen.vy > 190.0: # pouso: abre para os dois lados
			var strong := 3 if seen.vy < 380.0 else 5
			for i in range(strong):
				for side in [-1.0, 1.0]:
					_dust(feet + Vector2(side * 5.0, -1), Vector2(side * dice.randf_range(35.0, 75.0), -dice.randf_range(8.0, 26.0)))
		elif absf(p.vel.x) > 100.0:
			if p.face != seen.face: # virou correndo
				for i in range(4):
					_dust(feet + Vector2(p.face * -3.0, -1), Vector2(-p.face * dice.randf_range(25.0, 60.0), -dice.randf_range(10.0, 34.0)))
				seen.run = 0.0
			seen.run += absf(p.vel.x) * delta
			if seen.run > STEP_DUST:
				seen.run = 0.0
				for i in range(2):
					_dust(feet + Vector2(-p.face * 5.0, -1), Vector2(-p.face * dice.randf_range(8.0, 28.0), -dice.randf_range(8.0, 20.0)))
	if crossed: # jato no sentido da saida e rastro curto, na cor da porta de onde saiu
		var mid := feet + Vector2(0, -14)
		seen.tone = "orange" if mid.distance_to(g.portals.orange.pos) < mid.distance_to(g.portals.blue.pos) else "blue"
		seen.mark = mid
		var speed: float = p.vel.length()
		seen.fly = 0.28 if speed > 160.0 else 0.0
		if speed > 60.0:
			var dir: Vector2 = p.vel / speed
			for i in range(8):
				var side := dice.randf_range(-1.0, 1.0)
				_bit(mid + dir.orthogonal() * side * 9.0, dir * dice.randf_range(90.0, 210.0) + dir.orthogonal() * side * 40.0,
					seen.tone, dice.randf_range(0.14, 0.28), 2, 0.0)
	elif seen.fly > 0.0:
		seen.fly -= delta
		var mid := feet + Vector2(0, -14)
		if mid.distance_to(seen.mark) > 9.0:
			seen.mark = mid
			for i in range(2):
				_bit(mid + Vector2(dice.randf_range(-6.0, 6.0), dice.randf_range(-11.0, 11.0)), Vector2.ZERO, seen.tone, 0.24, 2, 0.0)
	seen.pos = feet
	seen.vy = p.vel.y
	seen.face = p.face
	seen.ground = p.grounded
	seen.cd = p.portal_cd

func _dust(at: Vector2, vel: Vector2) -> void:
	_bit(at, vel, "dust", dice.randf_range(0.24, 0.42), dice.randi_range(2, 3), -12.0)

## Caixa: vento enquanto cai, poeira e lasca de madeira quando bate.
func _watch_boxes(o: RefCounted) -> void:
	for i in range(o.boxes.size()):
		var b: Dictionary = o.boxes[i]
		var before: float = seen.box_vy[i]
		if b.grounded and before > 120.0:
			var n := 3 if before < 300.0 else 6
			for k in range(n):
				for side in [-1.0, 1.0]:
					_dust(b.pos + Vector2(side * 9.0, -1), Vector2(side * dice.randf_range(30.0, 80.0), -dice.randf_range(6.0, 30.0)))
				if before >= 300.0:
					_bit(b.pos + Vector2(dice.randf_range(-9.0, 9.0), -4), Vector2(dice.randf_range(-70.0, 70.0), -dice.randf_range(50.0, 120.0)), "wood", 0.4, 2, 520.0)
		elif not b.grounded and not b.floating and b.vel.y > 260.0 and int(g.room_time * 60.0) % 3 == 0:
			_bit(b.pos + Vector2(-9.0 if dice.randf() < 0.5 else 9.0, -22), Vector2.ZERO, "dust", 0.2, 2, 0.0)
		seen.box_vy[i] = 0.0 if b.grounded or b.floating else b.vel.y

## Placa, grade, lacre, corrente, runa que pisca e bau.
func _watch_room(o: RefCounted) -> void:
	var room: Dictionary = g.blocks.room
	for i in range(room.botao.size()):
		var b: Array = room.botao[i]
		var down: bool = o.button_down(b)
		if down != seen.plates[i]:
			seen.plates[i] = down
			var reach: float = b[3] if b.size() > 3 else 20.0
			for side in [-1.0, 1.0]:
				for k in range(3):
					_dust(Vector2(b[0] + side * reach, b[1] - 1), Vector2(side * dice.randf_range(12.0, 42.0), -dice.randf_range(6.0, 24.0)))
				if down: # encaixou: a magia acorda nas pontas
					_bit(Vector2(b[0] + side * reach, b[1] - 3), Vector2(side * 14.0, -54.0), "magic", 0.4, 2, 60.0)
	for i in range(o.gates.size()):
		if o.gates[i] != seen.gates[i]:
			seen.gates[i] = o.gates[i]
			var open: bool = o.gates[i]
			var y := 26.0 if open else 231.0
			for k in range(6):
				var side := -1.0 if k % 2 else 1.0
				_bit(Vector2(room.grade[i] + 6.0 + side * 6.0, y), Vector2(side * dice.randf_range(15.0, 60.0),
					dice.randf_range(4.0, 30.0) if open else -dice.randf_range(6.0, 30.0)), "dust", 0.35, 2, 30.0 if open else -10.0)
				if k < 4: # ferro na pedra
					_bit(Vector2(room.grade[i] + 6.0, y), Vector2(side * dice.randf_range(50.0, 110.0),
						dice.randf_range(0.0, 50.0) if open else -dice.randf_range(50.0, 120.0)), "spark", 0.26, 1, 420.0)
	for i in range(o.levers.size()):
		var on: bool = o.levers[i] > 0.0
		if on != seen.levers[i]:
			seen.levers[i] = on
			if on:
				_lever_fx(room.alavanca[i])
	var lit: bool = g.blocks.blink_on()
	if lit != seen.blink:
		seen.blink = lit
		for r in room.pisca:
			for k in range(10 if lit else 5):
				var side := -1.0 if k % 2 else 1.0
				_bit(Vector2(r[0] + r[2] * 0.5 + side * (r[2] * 0.5 + 1.0), r[1] + dice.randf() * r[3]),
					Vector2(side * dice.randf_range(10.0, 34.0) if lit else 0.0, -10.0 if lit else 26.0), "rune", 0.34, 2 if lit else 1, 0.0)
	if g.blocks.found.size() != seen.found:
		seen.found = g.blocks.found.size()
		for key in ["bau", "segredo"]:
			for b in room[key]:
				if g.player.pos.distance_to(Vector2(b[0], b[1])) < 30.0:
					for k in range(14): # gemas e moedas pulam da tampa
						_bit(Vector2(b[0] + dice.randf_range(-6.0, 6.0), b[1] - 12), Vector2(dice.randf_range(-55.0, 55.0), -dice.randf_range(110.0, 210.0)),
							"magic" if k % 2 else "gold", dice.randf_range(0.5, 0.75), 3 if k % 2 else 2, 420.0)

func _lever_fx(a: Array) -> void:
	var at := Vector2(a[0], a[1])
	if a[4] == "lacre": # cera em cacos
		for k in range(14):
			_bit(at + Vector2(dice.randf_range(-5.0, 5.0), dice.randf_range(-5.0, 5.0)), Vector2(dice.randf_range(-95.0, 95.0), -dice.randf_range(20.0, 130.0)),
				"wax", dice.randf_range(0.4, 0.65), dice.randi_range(2, 3), 480.0)
	elif not a[3].is_empty(): # corrente solta: elos caem e o lustre levanta poeira
		for k in range(8):
			_bit(at + Vector2(0, k * 2.0 - 8.0), Vector2(dice.randf_range(-30.0, 30.0), -dice.randf_range(0.0, 60.0)), "iron", 0.55, 2, 480.0)
		for k in range(10):
			var side := -1.0 if k % 2 else 1.0
			_dust(Vector2(a[3][0] + dice.randf() * a[3][2], a[3][1] + 9), Vector2(side * dice.randf_range(20.0, 70.0), dice.randf_range(4.0, 26.0)))
			if k < 6:
				_bit(Vector2(a[3][0] + dice.randf() * a[3][2], a[3][1]), Vector2(side * 40.0, -dice.randf_range(40.0, 100.0)), "fire", 0.4, 1, 300.0)

## Golpe solta lascas da cor do bicho; morte vira fumaca que sobe.
func _watch_enemies() -> void:
	for i in range(mini(g.enemies.size(), seen.hp.size())):
		var e: Dictionary = g.enemies[i]
		if e.hp < seen.hp[i] or (e.dead and not seen.dead[i]):
			var mid: Vector2 = e.pos + Vector2(0, -e.size.y * 0.5)
			for k in range(6):
				_bit(mid, Vector2(dice.randf_range(-90.0, 90.0), -dice.randf_range(20.0, 110.0)), HIDE.get(e.kind, "dust"), 0.38, 2, 380.0)
			if e.dead and e.pos.y < 250.0:
				for k in range(9):
					_bit(e.pos + Vector2(dice.randf_range(-0.5, 0.5) * e.size.x, -dice.randf() * e.size.y),
						Vector2(dice.randf_range(-14.0, 14.0), -dice.randf_range(14.0, 44.0)), "dust", dice.randf_range(0.35, 0.6), 3, -30.0)
		seen.hp[i] = e.hp
		seen.dead[i] = e.dead

## Tiro devolvido: clarao na volta e fagulhas douradas atras.
func _watch_shots() -> void:
	for p in g.projectiles:
		if p.friendly or not p.redirected:
			continue
		if not p.has("shine"):
			p.shine = p.pos
			for k in range(10):
				_bit(p.pos, Vector2.from_angle(k * TAU / 10.0) * 85.0, "gold", 0.22, 2, 0.0)
		elif p.pos.distance_to(p.shine) > 13.0:
			p.shine = p.pos
			_bit(p.pos + Vector2(0, dice.randf_range(-3.0, 3.0)), p.vel * -0.06, "gold", 0.26, 2, 0.0)

## Brasas da lava, da parede de lava e do jato de fogo. Cedem a vez se houver acao.
func _embers(delta: float, o: RefCounted) -> void:
	seen.ember += delta
	if seen.ember < EMBER_EVERY:
		return
	seen.ember = 0.0
	if g.particles.size() > MAX_AMBIENT:
		return
	var left: float = g.cam_x - g.view_w * 0.5
	var x: float = left + dice.randf() * g.view_w
	if g.blocks.over_hole(x, -4.0, "lava"):
		if dice.randf() < 0.35: # bolha que estoura: tres gotas curtas
			for k in range(3):
				_bit(Vector2(x, 245), Vector2((k - 1) * 22.0, -dice.randf_range(40.0, 70.0)), "fire", 0.3, 2, 330.0)
		else:
			_bit(Vector2(x, 244), Vector2(dice.randf_range(-6.0, 6.0), -dice.randf_range(26.0, 52.0)), "fire", dice.randf_range(0.7, 1.2), dice.randi_range(1, 2), -8.0)
	if g.blocks.room.persegue > 0.0 and o.lava_x > left:
		_bit(Vector2(o.lava_x, dice.randf_range(40.0, 230.0)), Vector2(dice.randf_range(20.0, 70.0), -dice.randf_range(10.0, 50.0)), "fire", 0.6, 2, 0.0)
	for f in g.blocks.room.fogo:
		if o.fire_on(f):
			_bit(Vector2(f[0] + dice.randf_range(-9.0, 9.0), dice.randf_range(130.0, 170.0)), Vector2(dice.randf_range(-16.0, 16.0), -dice.randf_range(50.0, 90.0)), "fire", 0.4, 1, 0.0)

# ---------------------------------------------------------------- Camera
# Sidescroller classico: zona morta central de 72px, lookahead suave pela
# velocidade + lado que encara, vertical calma, corte seco ao atravessar
# portal/renascer, enquadra mago + Guardiao no chefao.
