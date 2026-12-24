extends RefCounted
## Imagens da Fase 1: fundo de cada sala, objetos e inimigos.
## Fontes: arte/cenario/fase-1/salas/fonte, arte/objetos/fonte e arte/inimigos/folhas.py.
## Quadros lado a lado no mesmo PNG; aqui fica so quantos sao.

const ROOMS := "res://arte/cenario/fase-1/salas/"
const THINGS := "res://arte/objetos/"
const FOES := "res://arte/inimigos/folhas/"
const LIGHT := 0.55      # quanto da luz do lugar cai em quem se mexe
const FRAMES := {"bau": 2, "alavanca": 2, "lacre": 2, "gancho": 2, "tiro": 2, "tiro-devolvido": 2,
	"placa-40": 2, "placa-72": 2, "placa-84": 2, "placa-88": 2, "placa-112": 2, "marca-1": 2, "marca-2": 2, "marca-3": 2, "marca-4": 2,
	"fogo-tocha": 6, "fogo-vela": 6, "fogo-jato": 8, "fogo-brasa": 8, "fogo-lareira": 8, "fogo-fornalha": 8, "lava": 4, "lava-corpo": 4, "lava-frente": 4, "icones": 5}
const FOE_FRAMES := {"goblin": 5, "skeleton": 5, "hound": 5, "guardian": 5, "bat": 4}

const USABLE := ["caixa", "bau", "alavanca", "lacre", "gancho", "placa-40", "placa-72", "placa-84", "placa-88", "placa-112"]

const HARMFUL := ["seteira", "grelha"]
const DANGER := Color("#ff2a44")
const MIST := 8 # ate onde vai a nevoa vermelha do inimigo

var things: Dictionary = {}
var foe_mist: Dictionary = {} # nevoa em volta de cada inimigo, em branco
var rims: Dictionary = {}    # so o contorno, em branco, de cada coisa que da para usar
var foes: Dictionary = {}
var room_code := ""
var room_tex: Texture2D
var margin: Texture2D
var light: Image         # 1 ponto para cada 4x4 da sala; (valor^2)*4 multiplica a cor
var light_tex: Texture2D
var blinks: Array = []   # [apagada, acesa] de cada runa que pisca

func _init() -> void:
	for file in ["caixa", "bau", "alavanca", "lacre", "gancho", "flecha", "seteira", "grelha", "elo", "elo-deitado",
			"tiro", "tiro-devolvido", "raio", "raio-devolvido", "placa-40", "placa-72", "placa-84", "placa-88",
			"placa-112", "grade", "lustre-90", "lustre-160", "passagem-grade", "lava", "lava-corpo",
			"lava-frente", "icones", "marca-1", "marca-2", "marca-3", "marca-4", "fogo-tocha", "fogo-vela", "fogo-jato",
			"fogo-brasa", "fogo-lareira", "fogo-fornalha"]:
		things[file] = load(THINGS + file + ".png")
	for file in USABLE:
		rims[file] = _rim(things[file], FRAMES.get(file, 1), 1)
	for file in HARMFUL:
		rims[file] = _rim(things[file], 1)
	for kind in ["goblin", "skeleton", "spider", "bat", "cultist", "hound", "eyelet", "guardian", "eye"]:
		foes[kind] = load(FOES + kind + ".png")
		foe_mist[kind] = _mist(foes[kind], FOE_FRAMES.get(kind, 1))
	margin = load(ROOMS + "margem.png")

## O fundo entra na memoria ao entrar na sala; o da anterior sai.
func enter(code: String, blink_count: int) -> void:
	if code == room_code:
		return
	room_code = code
	room_tex = load(ROOMS + code + ".png")
	light = null
	if ResourceLoader.exists(ROOMS + code + "-luz.png"):
		light_tex = load(ROOMS + code + "-luz.png")
		light = light_tex.get_image()
	blinks = []
	for i in range(blink_count):
		blinks.append([load(ROOMS + "%s-pisca-%d-apagada.png" % [code, i]), load(ROOMS + "%s-pisca-%d-acesa.png" % [code, i])])

## Mistura os quatro pontos vizinhos: a luz muda macia enquanto o boneco anda.
func light_at(pos: Vector2) -> Color:
	if light == null:
		return Color.WHITE
	var p := (pos / 4.0 - Vector2(0.5, 0.5)).clamp(Vector2.ZERO, Vector2(light.get_width() - 1.01, light.get_height() - 1.01))
	var x := int(p.x)
	var y := int(p.y)
	var up := light.get_pixel(x, y).lerp(light.get_pixel(x + 1, y), p.x - x)
	var down := light.get_pixel(x, y + 1).lerp(light.get_pixel(x + 1, y + 1), p.x - x)
	var c := up.lerp(down, p.y - y)
	var lit := Color(c.r * c.r, c.g * c.g, c.b * c.b) * 4.0
	# quem joga precisa ser visto: a luz tinge, mas nunca apaga
	return Color(clampf(lit.r, 0.0, 1.5), clampf(lit.g, 0.0, 1.5), clampf(lit.b, 0.0, 1.5), 1.0).lerp(Color.WHITE, 1.0 - LIGHT)

## Um pixel em volta de cada quadro, por fora do traco escuro. Cada quadro ganha 1 px de folga em volta.
func _rim(tex: Texture2D, count: int, only: int = 0) -> Texture2D:
	var src: Image = tex.get_image()
	if src.is_compressed():
		src.decompress()
	var s := Vector2i(src.get_width() / count, src.get_height())
	var frames := only if only > 0 else count
	var out := Image.create((s.x + 2) * frames, s.y + 2, false, Image.FORMAT_RGBA8)
	for f in range(frames):
		var full := func(x: int, y: int) -> bool:
			return x >= 0 and y >= 0 and x < s.x and y < s.y and src.get_pixel(f * s.x + x, y).a > 0.5
		for y in range(-1, s.y + 1):
			for x in range(-1, s.x + 1):
				if not full.call(x, y) and (full.call(x - 1, y) or full.call(x + 1, y) or full.call(x, y - 1) or full.call(x, y + 1)):
					out.set_pixel(f * (s.x + 2) + x + 1, y + 1, Color.WHITE)
	return ImageTexture.create_from_image(out)

## Nevoa em volta de cada quadro: forte junto do corpo, some em MIST pixels, com falhas de fumaca.
func _mist(tex: Texture2D, count: int) -> Texture2D:
	var src: Image = tex.get_image()
	if src.is_compressed():
		src.decompress()
	src.convert(Image.FORMAT_RGBA8)
	var s := Vector2i(src.get_width() / count, src.get_height())
	var bw := s.x + MIST * 2
	var bh := s.y + MIST * 2
	var out := Image.create(bw * count, bh, false, Image.FORMAT_RGBA8)
	var smoke := FastNoiseLite.new()
	smoke.frequency = 0.16
	for f in range(count):
		var far := PackedInt32Array() # distancia ate o corpo, em tercos de pixel
		far.resize(bw * bh)
		far.fill(999)
		for y in range(s.y):
			for x in range(s.x):
				if src.get_pixel(f * s.x + x, y).a > 0.5:
					far[(y + MIST) * bw + x + MIST] = 0
		for y in range(1, bh):
			for x in range(1, bw - 1):
				var i := y * bw + x
				far[i] = mini(mini(far[i], far[i - 1] + 3), mini(far[i - bw] + 3, mini(far[i - bw - 1], far[i - bw + 1]) + 4))
		for y in range(bh - 2, -1, -1):
			for x in range(bw - 2, 0, -1):
				var i := y * bw + x
				far[i] = mini(mini(far[i], far[i + 1] + 3), mini(far[i + bw] + 3, mini(far[i + bw - 1], far[i + bw + 1]) + 4))
				var near := 1.0 - far[i] / 3.0 / MIST
				if far[i] > 0 and near > 0.0:
					var puff := clampf(0.75 + smoke.get_noise_2d(x, y) * 0.9, 0.25, 1.0)
					out.set_pixel(f * bw + x, y, Color(1, 1, 1, near * near * puff))
	return ImageTexture.create_from_image(out)

func size_of(file: String) -> Vector2:
	var s: Vector2 = things[file].get_size()
	return Vector2(s.x / FRAMES.get(file, 1), s.y)

func thing(g: Node2D, file: String, at: Vector2, frame: int = 0, tint: Color = Color.WHITE) -> void:
	var s := size_of(file)
	g.draw_texture_rect_region(things[file], Rect2(at, s), Rect2(Vector2(s.x * frame, 0), s), tint)

## `at` e o chao entre os pes; os desenhos olham para a direita.
func foe(g: Node2D, kind: String, at: Vector2, frame: int, flip: bool, tint: Color) -> void:
	var tex: Texture2D = foes[kind]
	var s := Vector2(tex.get_width() / float(FOE_FRAMES.get(kind, 1)), tex.get_height())
	g.draw_set_transform(at, 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
	var big := s + Vector2.ONE * MIST * 2.0
	var cut := Rect2(Vector2(big.x * frame, 0), big)
	var home := Vector2(-s.x * 0.5, -s.y) - Vector2.ONE * MIST
	var beat: float = sin(g.elapsed * 1.7 + at.x * 0.01)
	g.draw_texture_rect_region(foe_mist[kind], Rect2(home, big), cut, Color(DANGER, 0.42 + 0.06 * beat))
	g.draw_texture_rect_region(foe_mist[kind], Rect2(home + Vector2(roundf(beat), -2.0), big), cut, Color(DANGER, 0.2)) # a fumaca sobe
	g.draw_texture_rect_region(tex, Rect2(Vector2(-s.x * 0.5, -s.y), s), Rect2(Vector2(s.x * frame, 0), s), tint)
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
