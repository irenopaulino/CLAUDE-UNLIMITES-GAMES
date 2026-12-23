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
	"spider": Color("#b06a6a"), "bat": Color("#8a7ac8")}

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


func _box(c: Color, x: float, y: float, w: float, h: float) -> void:
	g.draw_rect(Rect2(x, y, w, h), c)

func draw_room() -> void:
	var room: Dictionary = g.blocks.room
	var w: float = g.room_width
	_box(Color("#171122"), g.cam_x - 260, -60, 520, 400)
	for i in range(int(w / 60.0) + 1):
		_box(Color("#1c1529") if i % 2 else Color("#1a1326"), i * 60.0, 24, minf(60.0, w - i * 60.0), 208)
	for h in room.buracos:
		if h[2] == "espinho":
			for i in range(int((h[1] - h[0]) / 10.0)):
				var x: float = h[0] + i * 10.0
				g.draw_colored_polygon(PackedVector2Array([Vector2(x, 262), Vector2(x + 5, 244), Vector2(x + 10, 262)]), DANGER)
			_box(DANGER, h[0], 262, h[1] - h[0], 60)
		else:
			_box(Color("#05030a"), h[0], 232, h[1] - h[0], 100)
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
	for c in room.corrente:
		_chandelier(c)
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

func _chandelier(c: Array) -> void:
	var down: bool = g.blocks.chain_down
	var y: float = c[3] if down else 44.0
	var mid: float = c[2] + c[4] * 0.5
	if not down:
		g.draw_line(Vector2(mid, 24), Vector2(mid, y), EDGE, 2.0)
		g.draw_line(Vector2(c[0], c[1]), Vector2(mid, 26), Color("#b7a6d8"), 2.0)
		g.draw_circle(Vector2(c[0], c[1]), 6.0, Color("#d9c24a"))
	_box(Color("#d9c24a"), c[2], y, c[4], 6 if not down else 10)

func draw_enemy(e: Dictionary) -> void:
	var top: float = e.pos.y - e.size.y
	var x: float = e.pos.x
	if e.kind == "spider":
		g.draw_line(Vector2(x, 24), Vector2(x, top), Color("#b7a6d8"), 1.0)
	_box(Color.WHITE if e.flash > 0.0 else ENEMY[e.kind], x - e.size.x * 0.5, top, e.size.x, e.size.y)
	_box(DANGER if e.aim > 0.0 else Color("#120c1e"), x + (1 if e.face > 0 else -5), top + 4, 4, 4)
	if e.aim > 0.0:
		_box(DANGER, x - 1, top - 14, 3, 7)
		_box(DANGER, x - 1, top - 5, 3, 3)
	elif e.shield != "": # seta para baixo: so queda mata
		var c := Color("#ffe27a")
		_box(c, x - 1, top - 16, 2, 8)
		g.draw_colored_polygon(PackedVector2Array([Vector2(x - 5, top - 9), Vector2(x + 5, top - 9), Vector2(x, top - 3)]), c)
	elif e.hp < e.max_hp:
		_box(FRAME, x - 10, top - 7, 20, 3)
		_box(DANGER, x - 10, top - 7, 20.0 * e.hp / e.max_hp, 3)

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
