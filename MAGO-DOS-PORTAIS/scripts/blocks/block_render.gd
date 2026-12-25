extends RefCounted
## Desenho da Fase 1. O fundo de cada sala e uma imagem com a luz pronta;
## por cima vem o que se mexe. Tudo aqui so le o estado: nada muda a jogada.

const EXIT_HIGH := 82.0      # altura do vao da saida
const BlockArt = preload("res://scripts/blocks/block_art.gd")
const NIGHT := Color("#141830") * Color(0.6, 0.62, 0.82)      # fora da sala
const DUSK := Color(0.81, 0.82, 0.91)
const FRAME := Color("#251736")
const DANGER := Color("#ff2a44")
const BONE := Color("#ebdccf")
const MAGIC := Color("#56d4f0")
const PURPLE := Color("#52349a")
const DEEP := Color("#251736")       # fundo da lava
const USE := Color("#ffcf4a")         # contorno dourado = da para usar
const HOT := [Color("#fff2c4"), Color("#ffcf4a"), Color("#e0502f"), Color("#8b1c2d")]
const SLIDE := 1500.0                # px por segundo: a grade ja abriu, isto e so o desenho
const FALL := 1300.0
const FAR := 320.0                   # peca fora da tela de quem abre: mostra a marca
const ICONS := {"fall": 0, "redirected": 1, "heavy": 2, "weight": 3}

var g: Node2D
const BlockLight = preload("res://scripts/blocks/block_light.gd")
# velas em cima do lustre: x e altura do pavio sobre o tampo
const CANDLES := {90: [[16, 6], [24, 8], [32, 5], [56, 7], [67, 6]],
	160: [[17, 6], [28, 8], [39, 5], [57, 7], [91, 6], [103, 9], [109, 5], [125, 7], [137, 6]]}

var light: Node2D
var exit_up := 0.0          # quanto a grade da saida ja subiu
var exit_shut := false
var room_t := 0.0
var art := BlockArt.new()
var gate_up: Array = []              # quanto cada grade ja subiu no desenho
var drop: Array = []                 # altura desenhada de cada lustre
var last := 0.0

func _init(game: Node2D) -> void:
	g = game
	light = BlockLight.new()
	light.setup(g, art)
	g.add_child(light)


func _box(c: Color, x: float, y: float, w: float, h: float) -> void:
	g.draw_rect(Rect2(x, y, w, h), c)

func _tick(fps: float, count: int) -> int:
	return int(g.elapsed * fps) % count

func draw_room() -> void:
	var room: Dictionary = g.blocks.room
	var again: bool = g.room_time < room_t # refez a mesma sala: grade, ponte e saida ja nascem no lugar
	room_t = g.room_time
	if art.room_code != room.cod or again:
		art.enter(room.cod, room.pisca.size())
		gate_up = g.block_objects.gates.map(func(o: bool) -> float: return 200.0 if o else 0.0)
		drop = room.alavanca.map(func(_a: Array) -> float: return 44.0)
		exit_up = 0.0 if g.blocks.exit_locked() else EXIT_HIGH
		exit_shut = g.blocks.exit_locked()
	var dt := clampf(g.elapsed - last, 0.0, 0.1)
	last = g.elapsed
	var w: float = g.room_width
	var bottom: float = 135.0 + g.cam_y + g.view_h * 0.5 + 20.0
	var top: float = bottom - g.view_h - 40.0
	var west: float = g.cam_x - g.view_w * 0.5 - 20.0
	var east: float = west + g.view_w + 40.0
	if top < 0.0:
		_box(NIGHT, west, top, east - west, -top)
	if bottom > 290.0:
		_box(NIGHT, west, 290, east - west, bottom - 290.0)
	if west < 0.0:
		_box(NIGHT, west, 0, -west, 290)
		g.draw_texture(art.margin, Vector2(-48, 0), DUSK)
	if east > w:
		_box(NIGHT, w, 0, east - w, 290)
		g.draw_texture(art.margin, Vector2(w, 0), DUSK)
	for h in room.buracos: # o fosso continua preto abaixo do desenho
		if h[2] == "fosso" and bottom > 290.0:
			_box(Color(0, 0, 0), h[0], 290, h[1] - h[0], bottom - 290.0)
	light.refresh(room) # o fundo e desenhado la, com a luz do fogo
	for h in room.buracos:
		if h[2] == "lava":
			_lava(h[0], h[1], maxf(bottom, 292.0))
			_embers(h[0], h[1])
	for i in range(room.pisca.size()):
		var left := fposmod(-g.room_time, g.blocks.BLINK)
		var flick: bool = left < 0.3 and int(g.elapsed * 20.0) % 2 == 0 # vai trocar
		g.draw_texture(art.blinks[i][1 if g.blocks.blink_on() != flick else 0], Vector2(room.pisca[i][0], 24))
	for f in light.fires.get(room.cod, []):
		if g.block_boss.candle(f) > 0.35:
			_flame(f)
	g.block_boss.draw()
	_objects(room, dt)
	for key in ["bau", "segredo"]:
		for b in room[key]:
			_usable("bau", Vector2(b[0] - 13, b[1] - 18), g.blocks.found.has("%s%d" % [key, b[0]]), Vector2(b[0], b[1] - 9))
	_exit(w, dt)
	if room.persegue > 0.0:
		_chase(g.block_objects.lava_x)

## So os azulejos que aparecem na tela, na mesma grade de 128 px.
func _lava(from: float, to: float, bottom: float) -> void:
	var tex: Texture2D = art.things["lava"]
	var frame := _tick(5.0, 4) * 128.0
	var west: float = maxf(from, g.cam_x - g.view_w * 0.5 - 20.0)
	var east: float = minf(to, g.cam_x + g.view_w * 0.5 + 20.0)
	var x := west
	while x < east:
		var inside := fposmod(x, 128.0)
		var wide := minf(128.0 - inside, east - x)
		g.draw_texture_rect_region(tex, Rect2(x, 244, wide, 48), Rect2(frame + inside, 0, wide, 48))
		x += wide
	if bottom > 292.0:
		_box(DEEP, from, 292, to - from, bottom - 292.0)

## Fagulhas que sobem da lava, balancam e esfriam. So conta do relogio: nada para guardar.
func _embers(from: float, to: float) -> void:
	var first := int(maxf(from + 4.0, g.cam_x - g.view_w * 0.5) / 13.0)
	var last_one := int(minf(to - 4.0, g.cam_x + g.view_w * 0.5) / 13.0)
	for i in range(first + 1, last_one):
		var luck := fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
		var age := fposmod(g.elapsed * (0.28 + luck * 0.30) + luck * 7.0, 1.0)
		if age > 0.92:
			continue
		var x := i * 13.0 + luck * 9.0 + sin(age * 9.0 + i) * (2.0 + age * 5.0)
		var y := 246.0 - age * (38.0 + luck * 70.0)
		var size := 2.0 if luck > 0.6 and age < 0.4 else 1.0
		_box(HOT[mini(int(age * 4.0), 3)], roundf(x), roundf(y), size, size)

func _chase(front: float) -> void:
	var west: float = g.cam_x - g.view_w * 0.5 - 20.0
	if front < west:
		return
	var frame := _tick(6.0, 4)
	var x := front - 121.0
	var file := "lava-frente"
	while x > west - 128.0:
		for y in [24.0, 120.0, 216.0]:
			var tall := minf(96.0, 292.0 - y)
			g.draw_texture_rect_region(art.things[file], Rect2(x, y, 128, tall), Rect2(frame * 128.0, 0, 128, tall))
		x -= 128.0
		file = "lava-corpo"

# ------------------------------------------------------------ mecanismos

func _objects(room: Dictionary, dt: float) -> void:
	var o: RefCounted = g.block_objects
	for i in range(room.alavanca.size()):
		if room.alavanca[i][4] == "corrente":
			_chandelier(i, room.alavanca[i], o.levers[i] > 0.0, dt)
	for i in range(room.grade.size()):
		_gate(i, room.grade[i], o.gates[i], dt)
	for d in room.dardo:
		_arrow_slit(d)
	for b in room.botao:
		_plate(room, b)
	for i in range(room.alavanca.size()):
		_lever(room.alavanca[i], o.levers[i], room.tempo)
	_pairs(room, o)
	for f in room.fogo:
		g.draw_texture(art.rims["grelha"], Vector2(f[0] - 15, 228), DANGER)
		art.thing(g, "grelha", Vector2(f[0] - 14, 229))
		if o.fire_on(f):
			art.thing(g, "fogo-jato", Vector2(f[0] - 20, 126), _tick(14.0, 8))
		elif o.fire_on(f, 0.4): # aviso: vai acender
			art.thing(g, "fogo-brasa", Vector2(f[0] - 20, 218), _tick(14.0, 8))
	for b in o.boxes:
		_usable("caixa", (b.pos + Vector2(-10, -20)).round(), false, b.pos - Vector2(0, 10))

## Coisa que da para usar: contorno dourado que respira devagar, e nunca some no escuro. Usada, volta a ser cenario.
func _usable(file: String, at: Vector2, used: bool, middle: Vector2) -> void:
	var tint := light_at(middle)
	if not used:
		tint = Color(maxf(tint.r, 1.0), maxf(tint.g, 1.0), maxf(tint.b, 1.0))
		g.draw_texture(art.rims[file], at - Vector2.ONE, Color(USE, 0.8 + 0.2 * sin(g.elapsed * 3.0)))
	art.thing(g, file, at, 1 if used else 0, tint)
	if not used:
		g.juice.draw_glint(at + art.size_of(file) * Vector2(0.8, 0.2))

## Fogo do cenario: cada um comeca num quadro diferente.
func _flame(f: Array) -> void:
	var step := int(g.elapsed * 10.0 + f[1] * 0.37)
	match f[0]:
		"tocha": art.thing(g, "fogo-tocha", Vector2(f[1] - 7, f[2] - 18), step % 6)
		"vela": art.thing(g, "fogo-vela", Vector2(f[1] - 2, f[2] - 8), step % 6)
		"fornalha":
			if f[3] > 30: # fornalha grande: um fogo largo so
				art.thing(g, "fogo-fornalha", Vector2(f[1] - 26, f[2] - 30), step % 8)
			else:
				art.thing(g, "fogo-lareira", Vector2(f[1] - 17, f[2] - 24), step % 8)

## Grade da saida: fechada enquanto houver guarda de escudo; sobe quando o ultimo cai.
func _exit(w: float, dt: float) -> void:
	var shut: bool = g.blocks.exit_locked()
	var middle := Vector2(w - 34.0, 200.0)
	if exit_shut and not shut:
		g.audio.sfx("grade_abre", middle)
		g.juice.ripple(middle, USE, 0.34)
		g.juice.flash(middle, 90.0, 0.6, USE, 0.5)
	exit_shut = shut
	exit_up = move_toward(exit_up, 0.0 if shut else EXIT_HIGH, SLIDE * dt)
	if exit_up < EXIT_HIGH:
		g.draw_texture_rect_region(art.things["passagem-grade"], Rect2(w - 52.0, 156, 36, EXIT_HIGH - exit_up),
			Rect2(0, exit_up, 36, EXIT_HIGH - exit_up))

## Sobe para dentro do teto, puxada por corrente. A colisao ja mudou antes do desenho.
func _gate(i: int, x: float, open: bool, dt: float) -> void:
	gate_up[i] = move_toward(gate_up[i], 200.0 if open else 0.0, SLIDE * dt)
	var up: float = gate_up[i]
	_box(FRAME, x - 4, 20, 20, 5)
	g.draw_texture_rect_region(art.things["grade"], Rect2(x - 2, 24, 16, 214.0 - up), Rect2(0, up, 16, 214.0 - up),
		light_at(Vector2(x + 6, 130)))

func _plate(room: Dictionary, b: Array) -> void:
	var reach: float = b[3] if b.size() > 3 else 20.0
	var file := "placa-%d" % int(reach * 2.0)
	if _hanging(room, b):
		for side in [-1.0, 1.0]:
			_chain(b[0] + side * (reach - 4.0), 24.0, b[1] - 4.0)
	_usable(file, Vector2(b[0] - reach, b[1] - 6), g.block_objects.button_down(b), Vector2(b[0], b[1] - 4))

## Placa sem chao nem prateleira embaixo: pende do teto.
func _hanging(room: Dictionary, b: Array) -> bool:
	if b[1] > 230:
		return false
	for s in room.plat + room.parede:
		if s[0] <= b[0] and b[0] <= s[0] + s[2] and s[1] == b[1]:
			return false
	return true

func _chain(x: float, from: float, to: float) -> void:
	var y := from
	while y < to:
		var tall := minf(9.0, to - y)
		g.draw_texture_rect_region(art.things["elo"], Rect2(x - 2.5, y, 5, tall), Rect2(0, 0, 5, tall))
		y += 9.0

## Lustre preso por corrente: o gancho segura; solto, ele desce e para na altura da corrente.
func _chandelier(i: int, a: Array, down: bool, dt: float) -> void:
	var fall: Array = a[3]
	var seen: bool = absf(fall[0] + fall[2] * 0.5 - g.cam_x) < g.view_w * 0.5 - 60.0
	if seen or not g.block_camera.looking(): # so cai quando a camera chegou para mostrar
		drop[i] = move_toward(drop[i], fall[1] if down else 44.0, FALL * dt)
	var y: float = drop[i]
	for x in [fall[0] + 6.0, fall[0] + fall[2] - 6.0]:
		_chain(x, 24.0, y)
	if not down:
		_chain(a[0], 24.0, a[1] - 8.0)
		var west: float = minf(a[0], fall[0] + 6.0)
		var east: float = maxf(a[0], fall[0] + 6.0)
		var x := west
		while x < east:
			var wide := minf(9.0, east - x)
			g.draw_texture_rect_region(art.things["elo-deitado"], Rect2(x, 24, wide, 5), Rect2(0, 0, wide, 5))
			x += 9.0
	art.thing(g, "lustre-%d" % int(fall[2]), Vector2(fall[0], y - 18), 0, light_at(Vector2(fall[0] + fall[2] * 0.5, y)))
	if not down: # na queda as velas apagam
		for c in CANDLES[int(fall[2])]:
			art.thing(g, "fogo-vela", Vector2(fall[0] + c[0] - 2, y - c[1] - 8), int(g.elapsed * 10.0 + c[0]) % 6)

func _arrow_slit(d: Array) -> void:
	var x: float = d[0] - 12.0 if d[2] > 0 else minf(d[0] - 2.0, g.room_width - 14.0)
	g.draw_set_transform(Vector2(x + (0.0 if d[2] > 0 else 14.0), d[1] - 10), 0.0, Vector2(d[2], 1))
	g.draw_texture(art.rims["seteira"], -Vector2.ONE, DANGER)
	art.thing(g, "seteira", Vector2.ZERO, 0, light_at(Vector2(x + 7, d[1])))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _lever(a: Array, left: float, time: float) -> void:
	var at := Vector2(a[0], a[1])
	var on := left > 0.0
	match a[4]:
		"lacre": _usable("lacre", at - Vector2(11, 10), on, at)
		"corrente": _usable("gancho", at - Vector2(7, 10), on, at)
		_: _usable("alavanca", at - Vector2(10, 12), on, at)
	if on and time > 0.0: # relogio de magia: quanto falta para a grade cair
		for k in range(3):
			g.renderer.pixel_circle(at, 15.0 + k * 2.0, FRAME, 2.0)
		g.renderer.pixel_circle(at, 17.0, MAGIC, 2.0, left / time)

## Quem abre o que: a grade 1 tem uma marca, a 2 tem duas... e a placa dela tambem.
func _pairs(room: Dictionary, o: RefCounted) -> void:
	var many: bool = room.grade.size() > 1
	var shown := {}
	var used := {}
	for b in room.botao:
		var gate := int(b[2])
		if not many and absf(room.grade[gate] - b[0]) < FAR:
			continue
		var spot := Vector2(b[0], b[1] + (17.0 if b[1] < 230 else 14.0))
		var twins: Array = room.botao.filter(func(k: Array) -> bool: return k[0] == b[0] and k[1] == b[1])
		var place: int = used.get(spot, 0)
		used[spot] = place + 1
		_pips(spot.x + (place - (twins.size() - 1) * 0.5) * 34.0, spot.y, gate + 1, o.gates[gate])
		shown[gate] = true
	for a in room.alavanca:
		if a[2] >= 0 and (many or absf(room.grade[int(a[2])] - a[0]) >= FAR):
			_pips(a[0], a[1] + 28.0, int(a[2]) + 1, o.gates[int(a[2])])
			shown[int(a[2])] = true
	for i in range(room.grade.size()):
		if many or shown.has(i):
			_pips(room.grade[i] + 6.0, 54.0, i + 1, o.gates[i])

func _pips(x: float, y: float, count: int, open: bool) -> void:
	art.thing(g, "marca-%d" % count, Vector2(roundf(x - count * 2.5 - 3.5), y - 6), 1 if open else 0)

# ------------------------------------------------------------ tiros e inimigos

## Devolvido fica dourado: agora fere quem atirou.
func draw_shot(p: Dictionary) -> void:
	var file := "flecha"
	if p.kind != "dart":
		file = ("raio" if p.kind == "ray" else "tiro") + ("-devolvido" if p.redirected else "")
	var s := art.size_of(file)
	var left: bool = p.vel.x < 0.0
	var angle: float = p.vel.angle()
	g.draw_set_transform(p.pos, angle + (PI if left else 0.0), Vector2(-1.0 if left else 1.0, 1.0))
	var frame := _tick(12.0, 2) if BlockArt.FRAMES.has(file) else 0
	art.thing(g, file, Vector2(-s.x + 6.0, -s.y * 0.5) if p.kind != "dart" else -s * 0.5, frame,
		Color(1.5, 1.3, 0.8) if p.kind == "dart" and p.redirected else Color.WHITE)
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## Protegido depois do golpe: um contorno que se apaga, sem piscar o mago.
func draw_shield() -> void:
	if g.player.invuln > 0.0:
		var a := clampf(g.player.invuln / g.blocks.INVULN, 0.0, 1.0)
		g.renderer.pixel_circle(g.player.pos + Vector2(0, -20), 28.0, Color(MAGIC, 0.7 * a))

func draw_enemy(e: Dictionary) -> void:
	if e.hidden > 0.0 or e.kind == "eye": # o Olho e parte da parede: block_boss.gd
		return
	var at: Vector2 = e.pos + Vector2(g.juice.pushed(e), 0)
	var frame := 0
	match e.kind:
		"spider":
			g.draw_rect(Rect2(roundf(at.x), 24, 1, at.y - 40.0), Color("#b8aed2") * light_at(at))
			at.y += 8.0
		"bat":
			frame = [0, 1, 2, 3][int((g.elapsed + e.home.x) * 10.0) % 4]
			at.y += 9.0
		"eyelet": at.y += 3.0
		"cultist": pass
		_:
			if e.grounded and absf(e.vel.x) > 1.0:
				frame = 1 + int((g.elapsed + e.home.x) * (12.0 if e.kind == "hound" else 7.0)) % 4
	art.foe(g, e.kind, at, frame, e.face < 0, Color(3.0, 3.0, 3.0) if e.flash > 0.0 else Color.WHITE)
	var high: float = art.foes[e.kind].get_height()
	var over := Vector2(e.pos.x, at.y - high - 8.0)
	if e.aim > 0.0:
		art.thing(g, "icones", over - Vector2(5, 7), 4)
	elif ICONS.has(e.shield) and not g.block_enemies.is_boss(e):
		art.thing(g, "icones", over - Vector2(5, 7), ICONS[e.shield])
	elif e.hp < e.max_hp and not g.block_enemies.is_boss(e):
		_box(FRAME, over.x - 11, over.y - 1, 22, 5)
		_box(DANGER, over.x - 10, over.y, 20.0 * e.hp / e.max_hp, 3)
	if g.block_enemies.is_boss(e):
		_box(FRAME, over.x - 26, over.y - 1, 52, 6)
		_box(DANGER, over.x - 25, over.y, 50.0 * e.hp / e.max_hp, 4)

## No ar: ponto cheio = ainda tem um par de portais neste pulo.
func draw_charge() -> void:
	if g.player.grounded or g.mage_death.active():
		return
	var at: Vector2 = g.player.pos + Vector2(0, -56)
	var full: bool = g.blocks.charges > 0
	_box(FRAME, at.x - 4, at.y - 3, 8, 6)
	_box(FRAME, at.x - 3, at.y - 4, 6, 8)
	_box(Color("#ff8a29") if full else PURPLE, at.x - 3, at.y - 2, 6, 4)
	_box(Color("#ff8a29") if full else PURPLE, at.x - 2, at.y - 3, 4, 6)
	if full:
		_box(Color("#ffd9a0"), at.x - 1, at.y - 2, 2, 2)

## Quem tem o mapa de luz da sala e o block_art; a cor clareia um pouco para ninguem sumir no escuro.
func light_at(pos: Vector2) -> Color:
	return art.light_at(pos) + light.glow(pos)
