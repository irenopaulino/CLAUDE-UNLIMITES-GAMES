extends Node2D
## Fundo da sala e a luz do jogo, em duas camadas:
## - este no desenha a sala chapada ja iluminada (room_light.gdshader), atras de tudo;
## - `bloom` soma o clarao macio em volta de cada fogo, na frente de tudo.
## So le o estado do jogo: nada daqui muda a jogada.

const MAX := 8
const FIRE := Vector3(3.0, 1.75, 0.45)
const LAVA := Vector3(2.8, 1.10, 0.30)
const BLUE := Vector3(0.35, 1.25, 2.3)
const ORANGE := Vector3(2.4, 1.10, 0.30)
const GOLD := Color(1.0, 0.72, 0.20)
const FIRES := "res://arte/cenario/fase-1/salas/fogos.gd"
# alcance da luz que treme; raio do clarao forte e do clarao largo; altura do meio da chama
const KINDS := {"tocha": [80.0, 17.0, 62.0, 7.0], "vela": [34.0, 6.0, 18.0, 3.0],
	"lampiao": [50.0, 9.0, 30.0, 0.0], "fornalha": [120.0, 26.0, 80.0, 8.0]}

var g: Node2D
var art: RefCounted
var bloom := Node2D.new()
var halo: GradientTexture2D
var fires: Dictionary = {}
var spots: Array = []     # [posicao, alcance, forca, cor, altura] do que aparece na tela
var glows: Array = []     # [posicao, raio, forca, cor, altura]

func setup(game: Node2D, block_art: RefCounted) -> void:
	g = game
	art = block_art
	show_behind_parent = true
	material = ShaderMaterial.new()
	material.shader = load("res://scripts/blocks/room_light.gdshader")
	halo = GradientTexture2D.new()
	halo.width = 128
	halo.height = 128
	halo.fill = GradientTexture2D.FILL_RADIAL
	halo.fill_from = Vector2(0.5, 0.5)
	halo.fill_to = Vector2(1.0, 0.5)
	halo.gradient = Gradient.new()
	halo.gradient.offsets = PackedFloat32Array([0.0, 0.22, 0.45, 0.70, 1.0])
	halo.gradient.colors = PackedColorArray([Color(1, 1, 1), Color(0.62, 0.62, 0.62), Color(0.27, 0.27, 0.27), Color(0.07, 0.07, 0.07), Color(0, 0, 0)])
	bloom.material = CanvasItemMaterial.new()
	bloom.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	bloom.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bloom.draw.connect(_draw_bloom)
	g.add_child(bloom)
	if ResourceLoader.exists(FIRES):
		fires = load(FIRES).FOGOS

## Tremor macio; cada fogo no seu tempo.
static func flicker(time: float, seed_x: float) -> float:
	var t := time * 6.0 + seed_x * 7.3
	return sin(t * 1.7) * 0.5 + sin(t * 0.63 + 2.0) * 0.5

func refresh(room: Dictionary) -> void:
	spots.clear()
	glows.clear()
	var now: float = g.elapsed
	var o: RefCounted = g.block_objects
	for f in room.fogo:
		var shake := flicker(now, f[0])
		if o.fire_on(f):
			_add(Vector2(f[0], 176), 150.0, 0.75 + 0.06 * shake, FIRE, 1.2)
			_glow(Vector2(f[0], 184), 24.0, 0.75, GOLD, 2.5)
			_glow(Vector2(f[0], 180), 95.0, 0.42 + 0.03 * shake, Color(1.0, 0.55, 0.12), 1.4)
		elif o.fire_on(f, 0.4):
			_add(Vector2(f[0], 228), 60.0, 0.6, FIRE)
			_glow(Vector2(f[0], 228), 20.0, 0.6, GOLD)
	if room.persegue > 0.0:
		_add(Vector2(o.lava_x, 150), 190.0, 1.0 + 0.08 * flicker(now, 3.0), LAVA)
		_glow(Vector2(o.lava_x, 140), 60.0, 0.5, Color(1.0, 0.45, 0.10), 2.2)
	for h in room.buracos: # a lava clareia a parede, a borda e quem passa por cima; o calor anda em ondas
		if h[2] != "lava":
			continue
		var x: float = h[0] + 24.0
		while x < h[1] - 8.0:
			var wave := flicker(now * 0.35, x * 0.11)
			_glow(Vector2(x, 252), 104.0, 0.42 + 0.05 * wave, Color(1.0, 0.36, 0.06), 1.0)
			_glow(Vector2(x, 249), 38.0, 0.40 + 0.08 * wave, Color(1.0, 0.58, 0.14), 0.7)
			x += 32.0
	for p in g.projectiles:
		if p.friendly:
			_add(p.pos, 56.0, 0.7, BLUE)
			_glow(p.pos, 20.0, 0.5, Color(0.25, 0.65, 0.9))
		elif p.get("kind", "") in ["fire", "ray"]:
			_add(p.pos, 56.0, 0.7, FIRE)
			_glow(p.pos, 18.0, 0.55, GOLD)
	for key in ["blue", "orange"]:
		if g.portals[key].active:
			_add(g.portals[key].pos, 64.0, 0.5, BLUE if key == "blue" else ORANGE, 1.2)
			_glow(g.portals[key].pos, 34.0, 0.22, Color(0.22, 0.6, 1.0) if key == "blue" else Color(1.0, 0.5, 0.15), 1.5)
	g.block_boss.light(self)
	if not g.blocks.exit_locked(): # a saida aberta chama: respira devagar
		_glow(Vector2(g.room_width - 34.0, 200.0), 58.0, 0.34 + 0.05 * sin(now * 2.2), GOLD, 1.2)
	for f in g.juice.flashes: # clarao curto de impacto
		_glow(f.pos, f.r, f.power * (1.0 - f.t / f.time), f.color)
	for i in range(room.alavanca.size()):
		var a: Array = room.alavanca[i]
		if a[4] == "corrente" and o.levers[i] <= 0.0:
			_add(Vector2(a[3][0] + a[3][2] * 0.5, 40), 105.0, 0.75 + 0.06 * flicker(now, a[0]), FIRE)
	for f in fires.get(room.cod, []): # por ultimo: se faltar vaga, quem perde e o tremor
		var lit: float = g.block_boss.candle(f)
		if lit <= 0.0:
			continue
		var kind: Array = KINDS[f[0]]
		var shake := flicker(now, f[1])
		var at := Vector2(f[1], f[2] - kind[3])
		_add(at, kind[0], 0.13 * shake * lit, FIRE)
		_glow(at, kind[1], (0.78 + 0.06 * shake) * lit, GOLD)
		_glow(at, kind[2], (0.36 + 0.03 * shake) * lit, Color(1.0, 0.56, 0.14))
	var where := PackedVector4Array()
	var tints := PackedVector3Array()
	var tall := PackedFloat32Array()
	for s in spots:
		where.append(Vector4(s[0].x, s[0].y, s[1], s[2]))
		tints.append(s[3])
		tall.append(s[4])
	where.resize(MAX)
	tints.resize(MAX)
	tall.resize(MAX)
	material.set_shader_parameter("spots", where)
	material.set_shader_parameter("tints", tints)
	material.set_shader_parameter("tall", tall)
	material.set_shader_parameter("count", spots.size())
	material.set_shader_parameter("light_map", art.light_tex)
	queue_redraw()
	bloom.queue_redraw()

func _seen(x: float, reach: float) -> bool:
	return absf(x - g.cam_x) < g.view_w * 0.5 + reach

func _add(at: Vector2, reach: float, power: float, tint: Vector3, tall: float = 1.0) -> void:
	if spots.size() < MAX and _seen(at.x, reach):
		spots.append([at, reach, power, tint, tall])

func _glow(at: Vector2, radius: float, power: float, color: Color, tall: float = 1.0) -> void:
	if _seen(at.x, radius):
		glows.append([at, radius, power, color, tall])

## O que as luzes vivas somam em quem esta em `at`.
func glow(at: Vector2) -> Color:
	var sum := Color(0, 0, 0, 0)
	for s in spots:
		var k: float = clampf(1.0 - at.distance_to(s[0]) / s[1], 0.0, 1.0)
		k *= k * s[2] * 0.30
		sum += Color(s[3].x * k, s[3].y * k, s[3].z * k, 0)
	return sum

func _draw() -> void:
	if g.blocks.on() and art.room_tex != null:
		draw_texture(art.room_tex, Vector2.ZERO)

func _draw_bloom() -> void:
	if not g.blocks.on():
		return
	for s in glows:
		var size := Vector2(s[1], s[1] * s[4])
		bloom.draw_texture_rect(halo, Rect2(s[0] - size, size * 2.0), false, s[3] * s[2])
