extends RefCounted
## Desenho provisorio da fase em blocos: cor chapada, sem arte.
## Mesmas cores do teste em HTML. A arte so entra depois das salas testadas.

const STONE := Color("#3b3150")
const EDGE := Color("#6a5a8c")
const RUNE := Color("#c56bff")
const RUNE_OFF := Color("#7d68a6")
const FRAME := Color("#241a36")
const DANGER := Color("#ff3b4e")
const BONE := Color("#efe6d2")
const GOLD := Color("#d9a53a")
const ENEMY := {"goblin": Color("#6db04a"), "skeleton": Color("#d8cfb8"),
	"spider": Color("#b06a6a"), "bat": Color("#8a7ac8"),
	"cultist": Color("#9a4a6a"), "hound": Color("#c8552a"), "eyelet": Color("#b98ad8"),
	"guardian": Color("#8f86a8"), "eye": Color("#9b5fc0")}
const BRASS := Color("#d9c24a")
const MAGIC := Color("#8ce6ff")
const LAVA := Color("#ff5a2a")
const WOOD := Color("#a8743c")

var g: Node2D
var spike: Texture2D

func _init(game: Node2D) -> void:
	g = game


func _box(c: Color, x: float, y: float, w: float, h: float) -> void:
	g.draw_rect(Rect2(x, y, w, h), c)

## Um espinho em textura, repetido num desenho so (eram mais de cem por quadro).
func _spike() -> Texture2D:
	if spike == null:
		var img := Image.create(10, 18, false, Image.FORMAT_RGBA8)
		for y in range(18):
			var reach := (y + 1) * 5.0 / 18.0
			for x in range(10):
				if absf(x - 4.5) < reach:
					img.set_pixel(x, y, DANGER)
		spike = ImageTexture.create_from_image(img)
	return spike

func draw_room() -> void:
	var room: Dictionary = g.blocks.room
	var w: float = g.room_width
	var bottom: float = 135.0 + g.cam_y + g.view_h * 0.5 + 20.0
	var top: float = bottom - g.view_h - 40.0
	var west: float = g.cam_x - g.view_w * 0.5 - 20.0
	var east: float = west + g.view_w + 40.0
	# fora da sala e pedra, em faixas: pintar por baixo do que ja cobre pesa em PC fraco
	_box(STONE, west, top, east - west, 24.0 - top)
	_box(STONE, west, 232, east - west, bottom - 232.0)
	if west < 0.0:
		_box(STONE, west, 24, -west, 208)
	if east > w:
		_box(STONE, w, 24, east - w, 208)
	for i in range(maxi(0, int(west / 60.0)), mini(int(w / 60.0), int(east / 60.0)) + 1):
		_box(Color("#1c1529") if i % 2 else Color("#1a1326"), i * 60.0, 24, minf(60.0, w - i * 60.0), 208)
	for h in room.buracos:
		_box(Color("#171122"), h[0], 232, h[1] - h[0], 40)
		if h[2] == "espinho":
			g.draw_texture_rect(_spike(), Rect2(h[0], 244, h[1] - h[0], 18), true)
			_box(DANGER, h[0], 262, h[1] - h[0], bottom - 262)
		elif h[2] == "lava":
			var y: float = 246.0 + sin(g.elapsed * 3.0)
			_box(LAVA, h[0], y, h[1] - h[0], bottom - y)
			_box(Color("#ffb347"), h[0], y, h[1] - h[0], 2)
		else:
			_box(Color("#05030a"), h[0], 232, h[1] - h[0], bottom - 232)
	for s in g.solids:
		g.draw_rect(s, STONE)
		_box(EDGE, s.position.x, s.position.y, s.size.x, 2)
	_box(EDGE, 0, 22, w, 2)
	for r in room.runa:
		_rune(r, true)
	for r in room.apagada:
		_rune(r, false)
	for r in room.pisca:
		var left := fposmod(-g.room_time, g.blocks.BLINK)
		var flick: bool = left < 0.3 and int(g.elapsed * 20.0) % 2 == 0 # vai trocar
		_rune(r, g.blocks.blink_on() != flick)
	_objects(room)
	for key in ["bau", "segredo"]:
		for b in room[key]:
			if not g.blocks.found.has("%s%d" % [key, b[0]]):
				_box(GOLD, b[0] - 9, b[1] - 13, 18, 13)
				_box(Color("#5a3a18"), b[0] - 9, b[1] - 8, 18, 2)
	var locked: bool = g.blocks.exit_locked()
	_box(DANGER if locked else Color("#6fd08c"), w - 14, 150, 14, 82)
	if locked:
		_box(Color("#171122"), w - 10, 186, 6, 10)

## Acesa: cheia e brilhante, com riscos. Apagada: so o contorno.
func _rune(r: Array, lit: bool) -> void:
	_box(FRAME, r[0], r[1], r[2], r[3])
	if not lit:
		g.draw_rect(Rect2(r[0] + 3, r[1] + 3, r[2] - 6, r[3] - 6), RUNE_OFF, false, 2.0)
		return
	_box(Color(RUNE, 0.16), r[0] - 4, r[1], r[2] + 8, r[3])
	_box(RUNE, r[0] + 3, r[1] + 2, r[2] - 6, r[3] - 4)
	var y: float = r[1] + 10
	while y < r[1] + r[3] - 10:
		_box(FRAME, r[0] + 6, y, r[2] - 12, 3)
		_box(FRAME, r[0] + r[2] * 0.5 - 1, y, 3, 9)
		y += 18.0

func _chandelier(c: Array, down: bool) -> void:
	var fall: Array = c[3]
	var y: float = fall[1] if down else 44.0
	var mid: float = fall[0] + fall[2] * 0.5
	if not down:
		g.draw_line(Vector2(mid, 24), Vector2(mid, y), EDGE, 2.0)
		g.draw_line(Vector2(c[0], c[1]), Vector2(mid, 26), Color("#b7a6d8"), 2.0)
		g.draw_circle(Vector2(c[0], c[1]), 6.0, Color("#d9c24a"))
	_box(BRASS, fall[0], y, fall[2], 6 if not down else 10)

func _objects(room: Dictionary) -> void:
	var o: RefCounted = g.block_objects
	for i in range(room.grade.size()):
		var x: float = room.grade[i]
		_box(Color("#171122"), x, 24, 12, 208)
		for k in range(3): # aberta: so a ponta das barras, no teto
			_box(RUNE, x + k * 5, 24, 2, 12 if o.gates[i] else 208)
	for b in room.botao:
		var reach: float = b[3] if b.size() > 3 else 20.0
		var down: bool = o.button_down(b)
		_box(MAGIC if down else BRASS, b[0] - reach, b[1] - (2 if down else 5), reach * 2.0, 2 if down else 5)
	for i in range(room.alavanca.size()):
		_lever(room.alavanca[i], o.levers[i], room.tempo)
	if room.grade.size() > 1: # mais de uma grade: bolinhas iguais ligam botao, alavanca e grade
		_pairs(room, o)
	for f in room.fogo:
		_box(FRAME, f[0] - 12, 228, 24, 4)
		if o.fire_on(f):
			_box(DANGER, f[0] - 11, 132, 22, 98)
			_box(Color("#ffb347"), f[0] - 6, 150, 12, 80)
		elif o.fire_on(f, 0.4): # aviso: vai acender
			_box(DANGER, f[0] - 9, 218, 18, 12)
	for d in room.dardo:
		_box(FRAME, d[0] - (0 if d[2] > 0 else 10), d[1] - 9, 10, 18)
		_box(DANGER, d[0] - (0 if d[2] > 0 else 10) + 3, d[1] - 3, 5, 6)
	for b in o.boxes:
		var at: Vector2 = b.pos + Vector2(-10, -20)
		_box(WOOD, at.x, at.y, 20, 20)
		g.draw_rect(Rect2(at + Vector2(1, 1), Vector2(18, 18)), Color("#5a3a18"), false, 2.0)
		g.draw_line(at + Vector2(1, 1), at + Vector2(19, 19), Color("#5a3a18"), 2.0)
	if room.persegue > 0.0:
		_box(LAVA, o.lava_x - 900, 24, 900, 246)
		_box(Color("#ffb347"), o.lava_x - 3, 24, 3, 246)

## Quem abre o que: a grade 1 tem uma bolinha, a 2 tem duas... e o botao dela tambem.
func _pairs(room: Dictionary, o: RefCounted) -> void:
	for i in range(room.grade.size()):
		_pips(room.grade[i] + 6.0, 52.0, i + 1, o.gates[i])
	var used := {}
	for b in room.botao: # um botao de duas grades mostra as duas marcas, lado a lado
		var spot := Vector2(b[0], b[1] + (16.0 if b[1] < 230 else 9.0))
		var twins: Array = room.botao.filter(func(k: Array) -> bool: return k[0] == b[0] and k[1] == b[1])
		var place: int = used.get(spot, 0)
		used[spot] = place + 1
		_pips(spot.x + (place - (twins.size() - 1) * 0.5) * 34.0, spot.y, int(b[2]) + 1, o.gates[int(b[2])])
	for a in room.alavanca:
		if a[2] >= 0:
			_pips(a[0], a[1] + 28.0, int(a[2]) + 1, o.gates[int(a[2])])

func _pips(x: float, y: float, count: int, open: bool) -> void:
	var w := count * 6.0 + 2.0
	_box(FRAME, x - w * 0.5 - 1.0, y - 5.0, w + 2.0, 10)
	for k in range(count):
		_box(MAGIC if open else BONE, x - w * 0.5 + 2.0 + k * 6.0, y - 2.0, 4, 4)

func _lever(a: Array, left: float, time: float) -> void:
	if a[4] == "corrente":
		_chandelier(a, left > 0.0)
		return
	var c := MAGIC if left > 0.0 else Color("#ff8a29") if a[4] == "lacre" else BRASS
	g.draw_circle(Vector2(a[0], a[1]), 9.0, FRAME)
	g.draw_circle(Vector2(a[0], a[1]), 6.0, c)
	if left > 0.0 and time > 0.0: # relogio: quanto falta para a grade fechar
		g.draw_arc(Vector2(a[0], a[1]), 13.0, -PI / 2, -PI / 2 + TAU * left / time, 32, MAGIC, 3.0)

## Devolvido fica laranja: agora fere quem atirou.
func draw_shot(p: Dictionary) -> void:
	var c: Color = Color("#ff8a29") if p.redirected else DANGER
	if p.kind == "dart":
		_box(c, p.pos.x - 7, p.pos.y - 2, 14, 4)
	else:
		var d: Vector2 = p.vel.normalized() * 12.0
		g.draw_line(p.pos - d, p.pos + d, c, 6.0)
		g.draw_line(p.pos - d, p.pos + d, Color.WHITE, 2.0)

## Protegido depois do golpe: um contorno que se apaga, sem piscar o mago.
func draw_shield() -> void:
	if g.player.invuln > 0.0:
		var a := clampf(g.player.invuln / g.blocks.INVULN, 0.0, 1.0)
		g.draw_arc(g.player.pos + Vector2(0, -17), 22.0, 0, TAU, 32, Color(MAGIC, 0.55 * a), 1.5)

func draw_enemy(e: Dictionary) -> void:
	if e.hidden > 0.0:
		return
	var top: float = e.pos.y - e.size.y
	var x: float = e.pos.x
	if e.kind == "spider":
		g.draw_line(Vector2(x, 24), Vector2(x, top), Color("#b7a6d8"), 1.0)
	_box(Color.WHITE if e.flash > 0.0 else ENEMY[e.kind], x - e.size.x * 0.5, top, e.size.x, e.size.y)
	_box(DANGER if e.aim > 0.0 else Color("#120c1e"), x + (1 if e.face > 0 else -5), top + 4, 4, 4)
	if e.aim > 0.0:
		_box(DANGER, x - 1, top - 14, 3, 7)
		_box(DANGER, x - 1, top - 5, 3, 3)
	elif g.block_enemies.is_boss(e):
		_box(FRAME, x - 26, top - 9, 52, 5)
		_box(DANGER, x - 25, top - 8, 50.0 * e.hp / e.max_hp, 3)
	elif e.shield != "":
		_shield_icon(e.shield, x, top)
	elif e.hp < e.max_hp:
		_box(FRAME, x - 10, top - 7, 20, 3)
		_box(DANGER, x - 10, top - 7, 20.0 * e.hp / e.max_hp, 3)

## O que fere cada um: seta = queda, volta = tiro devolvido, caixa = caixa.
func _shield_icon(shield: String, x: float, top: float) -> void:
	var c := Color("#ffe27a")
	match shield:
		"fall":
			_box(c, x - 1, top - 16, 2, 8)
			g.draw_colored_polygon(PackedVector2Array([Vector2(x - 5, top - 9), Vector2(x + 5, top - 9), Vector2(x, top - 3)]), c)
		"redirected":
			g.draw_arc(Vector2(x, top - 10), 5.0, -PI * 0.5, PI, 16, c, 2.0)
			g.draw_colored_polygon(PackedVector2Array([Vector2(x - 6, top - 15), Vector2(x + 1, top - 19), Vector2(x + 1, top - 11)]), c)
		"heavy":
			g.draw_rect(Rect2(x - 5, top - 15, 10, 10), c, false, 2.0)
		"weight":
			_box(c, x - 6, top - 6, 12, 2)
			_box(c, x - 3, top - 12, 6, 6)

## No ar: ponto cheio = ainda tem um par de portais neste pulo.
func draw_charge() -> void:
	if g.player.grounded or g.mage_death.active():
		return
	var at: Vector2 = g.player.pos + Vector2(0, -44)
	g.draw_circle(at, 3.5, FRAME)
	g.draw_circle(at, 2.5, Color("#ff8a29") if g.blocks.charges > 0 else RUNE_OFF)

func draw_hearts() -> void:
	var tex: Texture2D = g.sprites.heart
	for i in range(int(g.blocks.HEARTS)):
		g.hearts_ui.draw_texture(tex, Vector2(i * 17, 0), Color.WHITE if i < g.player.hp else Color(0.25, 0.2, 0.35))
