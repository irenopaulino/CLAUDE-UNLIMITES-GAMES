extends RefCounted
## Imagens da Fase 1: fundo de cada sala, objetos e inimigos.
## Fontes: arte/cenario/fase-1/salas/fonte, arte/objetos/fonte e arte/inimigos/folhas.py.
## Quadros lado a lado no mesmo PNG; aqui fica so quantos sao.

const ROOMS := "res://arte/cenario/fase-1/salas/"
const THINGS := "res://arte/objetos/"
const FOES := "res://arte/inimigos/folhas/"
const LIGHT := 0.55      # quanto da luz do lugar cai em quem se mexe
const FRAMES := {"bau": 2, "alavanca": 2, "lacre": 2, "gancho": 2, "tiro": 2, "tiro-devolvido": 2,
	"placa-40": 2, "placa-72": 2, "placa-84": 2, "placa-88": 2, "placa-112": 2, "lustre-90": 3, "lustre-160": 3,
	"chama": 4, "chama-aviso": 4, "lava": 4, "lava-frente": 4, "icones": 5}
const FOE_FRAMES := {"goblin": 5, "skeleton": 5, "hound": 5, "guardian": 5, "bat": 4}

var things: Dictionary = {}
var foes: Dictionary = {}
var room_code := ""
var room_tex: Texture2D
var margin: Texture2D
var light: Image         # 1 pixel para cada 8x8 da sala; branco = cor original
var blinks: Array = []   # [apagada, acesa] de cada runa que pisca

func _init() -> void:
	for file in ["caixa", "bau", "alavanca", "lacre", "gancho", "flecha", "seteira", "grelha", "elo", "elo-deitado",
			"tiro", "tiro-devolvido", "raio", "raio-devolvido", "placa-40", "placa-72", "placa-84", "placa-88",
			"placa-112", "grade", "lustre-90", "lustre-160", "porta", "chama", "chama-aviso", "lava",
			"lava-frente", "icones"]:
		things[file] = load(THINGS + file + ".png")
	for kind in ["goblin", "skeleton", "spider", "bat", "cultist", "hound", "eyelet", "guardian", "eye"]:
		foes[kind] = load(FOES + kind + ".png")
	margin = load(ROOMS + "margem.png")

## O fundo entra na memoria ao entrar na sala; o da anterior sai.
func enter(code: String, blink_count: int) -> void:
	if code == room_code:
		return
	room_code = code
	room_tex = load(ROOMS + code + ".png")
	light = null
	if ResourceLoader.exists(ROOMS + code + "-luz.png"):
		light = (load(ROOMS + code + "-luz.png") as Texture2D).get_image()
	blinks = []
	for i in range(blink_count):
		blinks.append([load(ROOMS + "%s-pisca-%d-apagada.png" % [code, i]), load(ROOMS + "%s-pisca-%d-acesa.png" % [code, i])])

## Mistura os quatro pontos vizinhos: a luz muda macia enquanto o boneco anda.
func light_at(pos: Vector2) -> Color:
	if light == null:
		return Color.WHITE
	var p := (pos / 8.0 - Vector2(0.5, 0.5)).clamp(Vector2.ZERO, Vector2(light.get_width() - 1.01, light.get_height() - 1.01))
	var x := int(p.x)
	var y := int(p.y)
	var up := light.get_pixel(x, y).lerp(light.get_pixel(x + 1, y), p.x - x)
	var down := light.get_pixel(x, y + 1).lerp(light.get_pixel(x + 1, y + 1), p.x - x)
	return Color.WHITE.lerp(up.lerp(down, p.y - y), LIGHT)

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
	g.draw_texture_rect_region(tex, Rect2(Vector2(-s.x * 0.5, -s.y), s), Rect2(Vector2(s.x * frame, 0), s), tint)
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
