extends RefCounted
## Roupa da interface: fonte e pecas de arte/ui (pedra, madeira, ferro e
## pergaminho). As imagens saem de arte/ui/fonte/*.py: mude la, nao aqui.

const FONT: FontFile = preload("res://arte/ui/letra.fnt")
const TITLE: FontFile = preload("res://arte/ui/titulo.fnt") # ja vem pintada: usar com branco
const ART := {
	"painel": preload("res://arte/ui/painel.png"), "tabua": preload("res://arte/ui/tabua.png"),
	"tabua-escolhida": preload("res://arte/ui/tabua-escolhida.png"), "tabua-apertada": preload("res://arte/ui/tabua-apertada.png"),
	"pedrinha": preload("res://arte/ui/pedrinha.png"), "pedrinha-escolhida": preload("res://arte/ui/pedrinha-escolhida.png"),
	"pedrinha-apertada": preload("res://arte/ui/pedrinha-apertada.png"), "placa": preload("res://arte/ui/placa.png"),
	"fita": preload("res://arte/ui/fita.png"), "barra": preload("res://arte/ui/barra.png"),
	"coracao": preload("res://arte/ui/coracao.png"), "coracao-vazio": preload("res://arte/ui/coracao-vazio.png"),
	"ampulheta": preload("res://arte/ui/ampulheta.png"), "golpe": preload("res://arte/ui/golpe.png"),
	"bau": preload("res://arte/ui/bau.png"), "bau-vazio": preload("res://arte/ui/bau-vazio.png"),
	"pular-apertado": preload("res://arte/ui/pular-apertado.png"), "magia-apertado": preload("res://arte/ui/magia-apertado.png"),
	"pausa-apertado": preload("res://arte/ui/pausa-apertado.png"), "portal-azul": preload("res://arte/ui/portal-azul.png"),
	"portal-laranja": preload("res://arte/ui/portal-laranja.png"), "portal-gasto": preload("res://arte/ui/portal-gasto.png"),
	"caveirinha": preload("res://arte/ui/caveirinha.png"), "pular": preload("res://arte/ui/pular.png"),
	"magia": preload("res://arte/ui/magia.png"), "pausa": preload("res://arte/ui/pausa.png"),
	"manche-base": preload("res://arte/ui/manche-base.png"), "manche": preload("res://arte/ui/manche.png"),
}
const CREAM := Color("#fff8e6")
const INK := Color("#251736")

func _init() -> void:
	var font: FontFile = FONT
	font.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_INTEGER_ONLY # pixel nunca quebrado
	var title: FontFile = TITLE
	title.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_INTEGER_ONLY
	ThemeDB.fallback_font = font # numeros e avisos desenhados no mundo tambem
	ThemeDB.fallback_font_size = 12

func tex(art: String) -> Texture2D:
	return ART[art]

## Peca que estica pelo meio: `edge` = borda que nao estica, `pad` = folga do texto.
func box(art: String, edge: int, pad: int) -> StyleBoxTexture:
	var b := StyleBoxTexture.new()
	b.texture = ART[art]
	b.set_texture_margin_all(edge)
	b.set_content_margin_all(pad)
	return b

func wood(b: Button) -> void:
	_dress(b, "tabua", 9, CREAM)
	b.add_theme_stylebox_override("focus", _frame())

## Dedo nao passa pelo Button do Godot: veste a peca apertada enquanto ele segura.
func hold(b: Button, down: bool) -> void:
	if down and not b.has_meta("solta"):
		b.set_meta("solta", [b.get_theme_stylebox("normal"), b.get_theme_color("font_color")])
		b.add_theme_stylebox_override("normal", b.get_theme_stylebox("pressed"))
		b.add_theme_color_override("font_color", b.get_theme_color("font_pressed_color"))
	elif not down and b.has_meta("solta"):
		b.add_theme_stylebox_override("normal", b.get_meta("solta")[0])
		b.add_theme_color_override("font_color", b.get_meta("solta")[1])
		b.remove_meta("solta")

func stone(b: Button, chosen: bool, done: bool) -> void:
	_dress(b, "pedrinha", 4, CREAM if done or chosen else Color("#b8aed2"))
	if chosen:
		b.add_theme_stylebox_override("normal", box("pedrinha-escolhida", 4, 3))
	b.custom_minimum_size.y = 23

func _dress(b: Button, art: String, edge: int, color: Color) -> void:
	b.add_theme_font_override("font", FONT)
	b.add_theme_font_size_override("font_size", 12)
	for state in ["font_color", "font_focus_color", "font_hover_color"]:
		b.add_theme_color_override(state, color)
	for state in ["font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, Color("#ffcf4a"))
	b.add_theme_constant_override("outline_size", 0)
	b.add_theme_stylebox_override("normal", box(art, edge, 3))
	b.add_theme_stylebox_override("hover", box(art + "-escolhida", edge, 3))
	b.add_theme_stylebox_override("pressed", box(art + "-apertada", edge, 3))
	b.add_theme_stylebox_override("focus", box(art + "-escolhida", edge, 3) if art == "pedrinha" else StyleBoxEmpty.new())

## Contorno de ouro da tabua escolhida pelo teclado: so a beirada, sem tapar o texto.
func _frame() -> StyleBoxFlat:
	var f := StyleBoxFlat.new()
	f.draw_center = false
	f.border_color = Color("#ffcf4a")
	f.set_border_width_all(1)
	f.anti_aliasing = false
	return f
