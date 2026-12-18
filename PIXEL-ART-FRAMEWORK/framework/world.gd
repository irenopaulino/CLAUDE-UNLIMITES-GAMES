extends "res://framework/ui.gd"
## Generic native-pixel renderer. No player, progression, combat or scoring logic.
const ASSET_ROOT = "res://source_assets/"
const VIEW = Vector2(480, 270)
const PARALLAX_X = [0.10, 0.24, 0.42]
const PARALLAX_Y = [0.055, 0.13, 0.25]
var biomes: Array = []
var biome: Dictionary
var art: Texture2D
var ground: Texture2D
var gate: Texture2D
var view_origin := Vector2.ZERO
var visual_clock := 0.0
var transition := 1.0

func load_biome(index: int):
	if biomes.is_empty():
		biomes = JSON.parse_string(FileAccess.get_file_as_string(ASSET_ROOT + "biomes.json"))
	palette_index = posmod(index, biomes.size())
	biome = biomes[palette_index]
	art = load(ASSET_ROOT + "art%d.png" % palette_index)
	ground = load(ASSET_ROOT + "ground%d.png" % palette_index)
	gate = load(ASSET_ROOT + "gate%d.png" % palette_index)
	view_origin = Vector2.ZERO
	transition = 0.0

func region(raw: Array) -> Rect2:
	return Rect2(raw[0], raw[1], raw[2], raw[3])

func stamp(tex: Texture2D, regions: Dictionary, name: String, at: Vector2, scale := Vector2.ONE, flipped := false, tint := Color.WHITE):
	if tex == null or not regions.has(name):
		return
	var r := region(regions[name])
	if flipped:
		draw_set_transform(at.round() + Vector2(r.size.x * scale.x, 0), 0, Vector2(-scale.x, scale.y))
		draw_texture_rect_region(tex, Rect2(Vector2.ZERO, r.size * scale), r, tint)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect_region(tex, Rect2(at.round(), r.size * scale), r, tint)

func centered_sprite(name: String, at: Vector2, scale := Vector2.ONE, flipped := false):
	if not biome.art.has(name):
		return
	var r := region(biome.art[name])
	stamp(art, biome.art, name, at - r.size * scale / 2.0, scale, flipped)

func world_to_screen(at: Vector2) -> Vector2:
	return (at - view_origin).round()

func draw_environment():
	if biome.is_empty():
		return
	stamp(art, biome.art, "sky", Vector2.ZERO)
	for i in range(3):
		var name := "layer%d" % i
		var r := region(biome.art[name])
		var x := fposmod(roundf(view_origin.x * PARALLAX_X[i]), r.size.x)
		var y := roundf(view_origin.y * PARALLAX_Y[i])
		stamp(art, biome.art, name, Vector2(-x, -y))
		stamp(art, biome.art, name, Vector2(r.size.x - x, -y))
	var first := maxi(0, floori(view_origin.x / VIEW.x))
	var last := mini(biome.ground.size() - 1, first + 2)
	for i in range(first, last + 1):
		stamp(ground, biome.ground, "tile%d" % i, world_to_screen(Vector2(i * VIEW.x, 0)))

func draw_weather():
	if palette_index == 4:
		for n in range(105):
			var x := fposmod(n * 137 - visual_clock * 83 - view_origin.x * .16, 500.0) - 10
			var y := fposmod(n * 73 + visual_clock * (135 + n % 2 * 60), 290.0) - 10
			draw_line(Vector2(x,y).round(), Vector2(x-2,y+6).round(), Color("#a9c6cd"), 1)
	elif palette_index == 2:
		for i in range(15):
			var p := Vector2(fposmod(i*137 + visual_clock*6, 480.0), fposmod(i*69 + sin(visual_clock+i)*6, 190.0))
			pixel(p, Vector2.ONE, Color("#f3e3ad"))
	elif palette_index == 3 or palette_index == 0 or palette_index == 1:
		for i in range(22):
			var p := Vector2(fposmod(i*137 + visual_clock*4 - view_origin.x*.12,500.0), fposmod(i*69 + sin(visual_clock+i)*5,200.0))
			pixel(p, Vector2(2,1) if palette_index == 3 else Vector2.ONE, Color("#e9bfc7") if palette_index == 3 else CREAM)

func draw_transition():
	if transition >= 1 or biome.is_empty():
		return
	# Same four original leaf atlas regions and opening curve as Blue Lake.
	for i in range(4):
		var side := i % 2
		var u := clampf((transition - (.12 if i < 2 else 0.0) - side * .035) / (.84 if i < 2 else .81), 0, 1)
		var shift := roundf(400 * u * u * (3 - 2 * u))
		var name := "gate%d" % i
		var r := region(biome.gate[name])
		stamp(gate, biome.gate, name, Vector2(480-r.size.x+shift if side else -shift, -20+sin(u*PI)*(13 if side else -13)), Vector2.ONE, side==1)

func advance_visuals(delta: float):
	visual_clock += delta
	transition = minf(1.0, transition + delta / 1.25)
