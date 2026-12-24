extends Control
## O que fica por cima da sala: placa com nome, tempo e golpes, coracoes,
## pares de portal do pulo, vida do chefe e a fita de recados. So desenha.

const LINE := 14.0
const LIFE := [Color("#ec847c"), Color("#bd3e3c"), Color("#8b1c2d")] # luz, meio, sombra
const GOLD := [Color("#fff2c4"), Color("#ffcf4a"), Color("#c8701f")]

var g: Node2D
var skin: RefCounted
var note := ""             # recado na tela; "" = nenhum
var is_tip := false        # recado do tutorial, que fica ate a pessoa fazer
var message_total := 1.0
var inset := 0.0
var plate: StyleBoxTexture
var ribbon: StyleBoxTexture
var iron: StyleBoxTexture

func setup(game: Node2D, ui_skin: RefCounted) -> void:
	g = game
	skin = ui_skin
	size = Vector2(480, 270)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate = skin.box("placa", 4, 0)
	ribbon = skin.box("fita", 8, 0)
	iron = skin.box("barra", 4, 0)

func _width(text: String) -> float:
	return skin.FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x

## `y` e o alto da maiuscula.
func _write(text: String, x: float, y: float, color: Color, shade: Color = Color("#1c1024")) -> void:
	for d in [Vector2(1, 1), Vector2.ZERO]:
		draw_string(skin.FONT, Vector2(roundf(x), y + 8) + d, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, shade if d.x > 0.0 else color)

func _draw() -> void:
	if g == null or g.state in ["title", "help"]:
		return
	if g.blocks.on():
		if g.block_boss.cinema <= 0.0:
			_plate()
		g.block_boss.draw_hud(self)
		_boss()
	else:
		_bar(Rect2(g.hp_bar.position - Vector2(4, 3), Vector2(128, 12)), g.hp_bar.size.x / 120.0, LIFE)
		draw_style_box(plate, Rect2(g.hud_label.position + Vector2(-6, -2), Vector2(_width(g.hud_label.text) + 12.0, 18)))
		if g.combo_bar.visible:
			var w := _width(g.combo_label.text) + 12.0
			draw_style_box(plate, Rect2(474.0 - w, 10, w, 18))
			_bar(Rect2(394, 32, 78, 12), g.combo_bar.size.x / 70.0, GOLD)
	if g.state == "playing":
		_ribbon()

func _plate() -> void:
	var clock: String = g.ui._format_time(g.blocks.clock)
	var hits := str(g.blocks.hits)
	var chest: bool = not g.blocks.room.bau.is_empty()
	var w := 10.0 + _width(g.room_name) + 12.0 + 12.0 + _width(clock) + 10.0 + 14.0 + _width(hits) + (18.0 if chest else 0.0)
	var x := roundf(maxf((size.x - w) * 0.5, (40.0 + inset) / scale.x + 80.0))
	draw_style_box(plate, Rect2(x, 3, w, 18))
	x += 6.0
	_write(g.room_name, x, 8, skin.CREAM)
	x += _width(g.room_name) + 12.0
	draw_texture(skin.tex("ampulheta"), Vector2(x, 6))
	x += 12.0
	_write(clock, x, 8, skin.CREAM)
	x += _width(clock) + 10.0
	draw_texture(skin.tex("golpe"), Vector2(x, 6))
	x += 14.0
	_write(hits, x, 8, skin.CREAM)
	if chest: # apagado ate achar
		var got := false
		for b in g.blocks.room.bau:
			got = got or g.blocks.found.has("bau%d" % b[0])
		draw_texture(skin.tex("bau" if got else "bau-vazio"), Vector2(x + _width(hits) + 6.0, 6))

## Coracoes e, ao lado, um par de portais para cada um que ainda cabe neste pulo.
func draw_hearts(on: Control) -> void:
	var n := int(g.blocks.HEARTS)
	for i in range(n):
		on.draw_texture(skin.tex("coracao" if i < g.player.hp else "coracao-vazio"), Vector2(i * 14, 0))
	var t: float = g.player.pose.hurt
	var lost := int(g.player.hp)
	if t < 0.4 and lost < n: # o que acabou de perder pisca claro e cai
		on.draw_texture(skin.tex("coracao"), Vector2(lost * 14, roundf(-24.0 * t + 130.0 * t * t)),
			Color(3, 3, 3) if t < 0.1 else Color.WHITE)
	for i in range(g.blocks.max_charges):
		var full: bool = i < g.blocks.charges
		var at := Vector2(n * 14 + 3 + i * 9, 1)
		on.draw_texture(skin.tex("portal-azul" if full else "portal-gasto"), at)

## Calha de ferro com pontas de ouro; dentro, tres tons.
func _bar(at: Rect2, part: float, tones: Array) -> void:
	draw_style_box(iron, at)
	var full := roundf((at.size.x - 8.0) * clampf(part, 0.0, 1.0))
	for i in range(3):
		draw_rect(Rect2(at.position + Vector2(4, 3 + i * 2), Vector2(full, 2)), tones[i])

func _has_boss() -> bool:
	return g.blocks.on() and g.enemies.any(func(e: Dictionary) -> bool: return not e.dead and g.block_enemies.is_boss(e))

func _boss() -> void:
	for e in g.enemies:
		if e.dead or not g.block_enemies.is_boss(e):
			continue
		var w := 180.0
		var x := roundf((size.x - w) * 0.5)
		var part: float = e.hp / e.max_hp
		if e.kind == "eye":
			part *= g.block_boss.bar # enche quando ele ruge
			if part <= 0.0:
				return
		_bar(Rect2(x, 23, w, 12), part, LIFE)
		draw_texture(skin.tex("caveirinha"), Vector2(x - 14, 23))
		return

func _ribbon() -> void:
	if note == "":
		return
	var lines := _wrap(note)
	var wide := 0.0
	for l in lines:
		wide = maxf(wide, _width(l))
	var shown := 1.0 if is_tip else clampf((message_total - g.message_time) / 0.1, 0.35, 1.0) # abre num instante
	var w := roundf((wide + 26.0) * shown)
	var h := 10.0 + LINE * lines.size()
	var top := 38.0 if _has_boss() else 24.0
	var area := Rect2(roundf((size.x - w) * 0.5), top, w, h)
	# nunca esconde o mago: se ele passa por tras, a fita fica quase transparente
	var mage: Vector2 = g.get_viewport().get_canvas_transform() * g.player.pos / scale.x - Vector2(0, 12)
	ribbon.modulate_color.a = 0.35 if area.grow(16).has_point(mage) else 1.0
	draw_style_box(ribbon, area)
	if shown < 1.0:
		return
	for i in range(lines.size()):
		_write(lines[i], (size.x - _width(lines[i])) * 0.5, top + 8.0 + LINE * i, skin.INK, Color("#fff8e6"))

## Recado comprido vira duas linhas parecidas, para nao sair da tela.
func _wrap(text: String) -> PackedStringArray:
	if _width(text) <= minf(size.x - 60.0, 400.0):
		return PackedStringArray([text])
	var best := -1
	for i in range(text.length()):
		if text[i] == " " and (best < 0 or absi(i - text.length() / 2) < absi(best - text.length() / 2)):
			best = i
	return PackedStringArray([text.substr(0, best), text.substr(best + 1)]) if best > 0 else PackedStringArray([text])
