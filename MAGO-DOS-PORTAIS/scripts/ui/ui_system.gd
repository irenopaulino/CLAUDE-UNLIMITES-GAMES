extends RefCounted
## HUD, overlays (titulo/ajuda/pausa/dica/rank/fim), Assist e controles touch.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Balance = preload("res://scripts/core/balance.gd")
const RoomData = preload("res://scripts/rooms/room_data.gd")

const UiSkin = preload("res://scripts/ui/ui_skin.gd")
const Hud = preload("res://scripts/ui/hud.gd")

var g: Node2D
var skin: RefCounted
var hud: Control
var page_pause: JavaScriptObject # guardado: solto, a pagina perderia a chamada

func _init(game: Node2D) -> void:
	g = game
	skin = UiSkin.new()


func _set_assist(v: float) -> void:
	g.assist_portal_life = v
	g.save.set_value("assist", "portal_life", v)

func _label(text: String, size: int, color: Color = Color.WHITE) -> Label:
	var l = Label.new()
	l.text = text
	l.add_theme_font_override("font", skin.FONT)
	l.add_theme_constant_override("line_spacing", 0)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color.html("#1c1024"))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	return l

## Tinta no pergaminho: escura, com uma beirada clara no lugar da sombra.
func _ink(text: String, size: int, color: Color) -> Label:
	var l := _label(text, size, color)
	l.add_theme_color_override("font_shadow_color", Color.html("#fff8e6"))
	return l

func _build_ui() -> void:
	g.audio.enabled = bool(g.save.get_value("audio", "som", true))
	g.audio.music_enabled = bool(g.save.get_value("audio", "musica", true))
	g.hud_layer = CanvasLayer.new()
	g.add_child(g.hud_layer)
	hud = Hud.new()
	hud.setup(g, skin)
	g.hud_layer.add_child(hud)
	g.hp_bar = ColorRect.new()
	g.hp_bar.position = Vector2(10, 8)
	g.hp_bar.size = Vector2(120, 8)
	g.hp_bar.color = Color.TRANSPARENT # so guarda o tamanho; hud.gd desenha
	g.hud_layer.add_child(g.hp_bar)
	g.hp_box = [g.hp_bar]
	g.hearts_ui = Control.new()
	g.hearts_ui.position = Vector2(40, 6)
	g.hearts_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.hearts_ui.draw.connect(func() -> void: hud.draw_hearts(g.hearts_ui))
	g.hud_layer.add_child(g.hearts_ui)
	g.hud_label = _label("", 12)
	g.hud_label.position = Vector2(142, 5)
	g.hud_layer.add_child(g.hud_label)
	g.message_label = _label("", 12, Color.html("#ffcf4a"))
	g.message_label.position = Vector2(40, 40)
	g.message_label.size = Vector2(400, 20)
	g.message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.hud_layer.add_child(g.message_label)
	g.tutorial_panel = ColorRect.new()
	g.tutorial_panel.color = Color(0, 0, 0, 0) # quem desenha a fita e o hud.gd
	g.tutorial_panel.position = Vector2(105, 34)
	g.tutorial_panel.size = Vector2(270, 26)
	g.hud_layer.add_child(g.tutorial_panel)
	g.tutorial_label = _label("", 12, Color.html("#ffcf4a"))
	g.tutorial_label.position = Vector2(105, 38)
	g.tutorial_label.size = Vector2(270, 20)
	g.tutorial_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.hud_layer.add_child(g.tutorial_label)
	g.combo_label = _label("", 12, Color.html("#ffcf4a"))
	g.combo_label.position = Vector2(348, 12)
	g.combo_label.size = Vector2(120, 20)
	g.combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	g.hud_layer.add_child(g.combo_label)
	g.combo_bar = ColorRect.new()
	g.combo_bar.color = Color.TRANSPARENT # idem
	g.combo_bar.position = Vector2(398, 36)
	g.combo_bar.size = Vector2(70, 4)
	g.hud_layer.add_child(g.combo_bar)
	g.flash_rect = ColorRect.new()
	g.flash_rect.size = Balance.VIEW
	g.flash_rect.color = Color(1, 1, 1, 0)
	g.flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.hud_layer.add_child(g.flash_rect)
	g.overlay = PanelContainer.new()
	g.overlay.position = Vector2(44, 37)
	g.overlay.size = Vector2(392, 196)
	g.overlay.add_theme_stylebox_override("panel", skin.box("painel", 16, 17))
	g.hud_layer.add_child(g.overlay)
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	g.overlay.add_child(vbox)
	g.overlay_title = _label("", 24)
	g.overlay_title.add_theme_font_override("font", skin.TITLE)
	g.overlay_title.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	g.overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(g.overlay_title)
	g.overlay_body = _ink("", 12, Color.html("#251736"))
	g.overlay_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	g.overlay_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(g.overlay_body)
	g.overlay_buttons = VBoxContainer.new()
	g.overlay_buttons.add_theme_constant_override("separation", 4)
	vbox.add_child(g.overlay_buttons)
	_build_touch_ui()

func _overlay_button(text: String, action: Callable) -> Button:
	var b = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(220, 30)
	skin.wood(b)
	b.pressed.connect(action)
	g.overlay_buttons.add_child(b)
	return b

func _clear_overlay_buttons() -> void:
	for child in g.overlay_buttons.get_children():
		child.visible = false # sai da conta do tamanho ja neste quadro
		child.queue_free()

func _set_state(s: String) -> void:
	g.state = s
	_update_touch_visibility()
	_tell_page(s)

## A pagina do celular tem o botao de tela cheia: ela precisa saber se a jogada
## esta correndo e, se o aparelho negar a tela cheia, poder pausar o jogo.
func _tell_page(s: String) -> void:
	if not OS.has_feature("web"):
		return
	var window: JavaScriptObject = JavaScriptBridge.get_interface("window")
	if window == null or window.mudaEstado == null:
		return
	if page_pause == null:
		page_pause = JavaScriptBridge.create_callback(func(_args: Array) -> void:
			if g.state == "playing":
				_show_pause())
		window.pausaJogo = page_pause
	window.mudaEstado(s)

func _show_title() -> void:
	_set_state("title")
	g.overlay.visible = true
	g.overlay_title.text = "MAGO DOS PORTAIS"
	var stop: int = g.blocks.saved_room()
	g.overlay_body.text = "Analógico anda · PULAR de novo no ar: pulo duplo\nARRASTE: abre os dois portais · MAGIA mira sozinha\nFase 1: O Calabouço%s" % _version()
	_clear_overlay_buttons()
	var first := _overlay_button("JOGAR DO COMEÇO", func() -> void: g.blocks.start(0))
	if stop > 0: # quem ja andou na fase pode voltar para onde parou
		first = _overlay_button("CONTINUAR DA SALA %s" % g.blocks.Data.ROOMS[stop].cod if g.blocks.Data.ROOMS[stop].cod.length() > 1 else "CONTINUAR DO CHEFE",
			func() -> void: g.blocks.start(stop))
	var row := _button_row()
	_row_button(row, "Como jogar", _show_help, 110.0)
	first.grab_focus()

func _show_help() -> void:
	_set_state("help")
	g.overlay.visible = true
	g.overlay_title.text = "COMO JOGAR"
	g.overlay_body.text = "ARRASTE: começa o AZUL, solta o LARANJA.\nEntre no azul, saia no laranja — parado sai parado.\nEscudo arcano: só magia pelo portal, tiro\ndevolvido ou queda, conforme a sala.\nMAGIA mira sozinha, só com linha de visão."
	_clear_overlay_buttons()
	var back = _overlay_button("Voltar", _show_title)
	back.grab_focus()

func _start_game() -> void:
	g.rooms._reset_run()
	_set_state("playing")
	g.overlay.visible = false
	g.input_lock = 0.25
	g.audio.start_music()

func _button_row(gap: int = 6) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", gap)
	g.overlay_buttons.add_child(row)
	return row

func _row_button(parent: Container, text: String, action: Callable, min_w: float = 64.0) -> Button:
	var b = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_w, 26)
	skin.wood(b)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func _show_pause() -> void:
	_set_state("paused")
	if g.blocks.on():
		_show_block_pause()
		return
	g.overlay.visible = true
	g.overlay_title.text = "PAUSA"
	g.overlay_body.text = "%s · Pontos: %d · Tempo: %s\nAssist: duração do portal (sem punir rank)" % [g.room_name, g.score, _format_time(g.time_played)]
	_clear_overlay_buttons()
	var assist_row = HBoxContainer.new()
	assist_row.alignment = BoxContainer.ALIGNMENT_CENTER
	assist_row.add_theme_constant_override("separation", 6)
	g.overlay_buttons.add_child(assist_row)
	for v in [0.8, 1.2, 1.6]:
		var label = ("[ %ss ]" if g.assist_portal_life == v else "%ss") % ("%.1f" % v).replace(".", ",")
		_row_button(assist_row, label, func() -> void:
			_set_assist(v)
			_show_pause())
	var rooms_row = HBoxContainer.new()
	rooms_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rooms_row.add_theme_constant_override("separation", 4)
	g.overlay_buttons.add_child(rooms_row)
	for i in range(9):
		var br = g.rooms._best_rank(i)
		var label = ("T" if i == 0 else str(i)) + (br if br != "" else "")
		_row_button(rooms_row, label, func() -> void:
			g.rooms._load_room(i)
			_resume_game(), 34.0)
	var resume = _overlay_button("Continuar", _resume_game)
	var row := _button_row()
	_sound_buttons(row, _show_pause)
	_row_button(row, "Menu", _show_title, 80.0)
	resume.grab_focus()

## Som e musica, guardados no aparelho. `again` redesenha a pausa.
func _sound_buttons(row: Container, again: Callable) -> void:
	_row_button(row, "Som: %s" % ("sim" if g.audio.enabled else "não"), func() -> void:
		g.audio.enabled = not g.audio.enabled
		g.save.set_value("audio", "som", g.audio.enabled)
		again.call(), 68.0)
	_row_button(row, "Música: %s" % ("sim" if g.audio.music_enabled else "não"), func() -> void:
		g.audio.music_enabled = not g.audio.music_enabled
		g.save.set_value("audio", "musica", g.audio.music_enabled)
		again.call(), 84.0)

## Pausa da fase em blocos: um lugar por vez, com as setas para trocar.
func _show_block_pause(place: int = -1) -> void:
	var places: Array = g.blocks.places()
	if place < 0:
		for i in range(places.size()):
			if g.blocks.index in places[i][1]:
				place = i
	g.overlay.visible = true
	g.overlay_title.text = "PAUSA"
	g.overlay_body.text = "%s\nTempo %s · golpes %d · mortes %d%s\nDica: %s" % [g.room_name,
		_format_time(g.blocks.clock), g.blocks.hits, g.room_deaths, _version(), g.blocks.room.hint]
	_clear_overlay_buttons()
	var place_row := _button_row()
	_row_button(place_row, "<", func() -> void: _show_block_pause(posmod(place - 1, places.size())), 40.0)
	_row_button(place_row, "%d. %s" % [place + 1, places[place][0]], func() -> void:
		g.blocks.load_room(places[place][1][0])
		_resume_game(), 170.0)
	_row_button(place_row, ">", func() -> void: _show_block_pause(posmod(place + 1, places.size())), 40.0)
	var list: Array = places[place][1]
	var per_row: int = list.size() if list.size() <= 7 else ceili(list.size() / 2.0) # lugar grande: duas fileiras
	var rooms_row: HBoxContainer
	for n in range(list.size()):
		var i: int = list[n]
		if n % per_row == 0:
			rooms_row = _button_row(3)
		var label: String = g.blocks.Data.ROOMS[i].cod
		var b := _row_button(rooms_row, label, func() -> void:
			g.blocks.load_room(i)
			_resume_game(), 46.0)
		skin.stone(b, i == g.blocks.index, not g.blocks.record(i).is_empty())
	var row := _button_row()
	var resume := _row_button(row, "Continuar", _resume_game, 130.0)
	_row_button(row, "Refazer a sala", func() -> void:
		g.blocks.load_room(g.blocks.index)
		_resume_game(), 130.0)
	_row_button(row, "Menu", _show_title, 80.0)
	_block_result_row(true, place)
	resume.grab_focus()

## Versao da pagina, para o Ireno dizer qual testou. Fora da web nao aparece.
func _version() -> String:
	if OS.has_feature("web"):
		var v: Variant = JavaScriptBridge.get_interface("window").versao
		if v != null:
			return " · versão %s" % v
	return ""

func _block_result_row(paused: bool = false, place: int = -1) -> void:
	var row := _button_row(5)
	if paused:
		_row_button(row, "Inércia: %s" % ("sim" if g.blocks.drift else "não"), func() -> void:
			g.blocks.drift = not g.blocks.drift
			_show_block_pause(place), 86.0)
		_sound_buttons(row, func() -> void: _show_block_pause(place))
	_row_button(row, "Copiar resultado", func() -> void:
		var text: String = "Mago dos Portais, Fase 1 em blocos\n" + g.blocks.report()
		if OS.has_feature("web") and JavaScriptBridge.get_interface("window").mostraResultado != null:
			JavaScriptBridge.get_interface("window").mostraResultado(text)
		else:
			DisplayServer.clipboard_set(text)
		g.audio.sfx("gem"), 114.0 if paused else 150.0)
	if not paused:
		_row_button(row, "Menu", _show_title, 150.0)

func _show_block_end() -> void:
	g.audio.sfx("win")
	_set_state("blockend")
	g.drag = {}
	Engine.time_scale = 1.0
	g.overlay.visible = true
	var at_boss: bool = g.blocks.room.cod == g.blocks.LAST
	g.overlay_title.text = "FASE 1 COMPLETA" if at_boss else "FASE 1 E DESVIOS COMPLETOS"
	g.overlay_body.text = g.blocks.summary()
	_clear_overlay_buttons()
	if at_boss:
		_row_button(_button_row(), "Jogar os desvios", func() -> void:
			g.blocks.load_room(g.blocks.index + 1)
			_resume_game(), 200.0)
	_block_result_row()

func _resume_game() -> void:
	_set_state("playing")
	g.overlay.visible = false
	g.input_lock = 0.2

func _show_end(won: bool) -> void:
	_set_state("win" if won else "gameover")
	g.drag = {}
	Engine.time_scale = 1.0
	if won:
		g.audio.sfx("gate")
		g.save.set_value("recordes", "vitorias", int(g.save.get_value("recordes", "vitorias", 0)) + 1)
	else:
		g.audio.sfx("die")
	if g.gems_collected > int(g.save.get_value("recordes", "melhor_gemas", 0)):
		g.save.set_value("recordes", "melhor_gemas", g.gems_collected)
	g.overlay.visible = true
	g.overlay_title.text = "VOCÊ VENCEU!" if won else "FIM DE JOGO"
	g.overlay_body.text = "%s\n\nGemas bônus: %d\nPontos: %d\nTempo: %s" % [
		"O mago venceu as 8 salas da torre!" if won else "O mago caiu... os portais se fecharam.",
		g.gems_collected, g.score, _format_time(g.time_played)]
	_clear_overlay_buttons()
	var again = _overlay_button("Jogar de novo", _start_game)
	_overlay_button("Menu", _show_title)
	again.grab_focus()

func _show_hint() -> void:
	_set_state("hint")
	g.drag = {}
	Engine.time_scale = 1.0
	g.overlay.visible = true
	g.overlay_title.text = "DICA · " + g.room_name
	g.overlay_body.text = RoomData.ROOM_HINTS[g.room_index] + ("\n\nTravou de verdade? Pode pular sem rank\ne voltar depois pela pausa." if g.hint_can_skip else "")
	_clear_overlay_buttons()
	var retry = _overlay_button("Tentar de novo", _resume_game)
	if g.hint_can_skip:
		_overlay_button("Pular sala (sem rank)", g.rooms._skip_room)
	retry.grab_focus()

func _show_room_clear() -> void:
	_set_state("roomclear")
	g.drag = {}
	Engine.time_scale = 1.0
	g.overlay.visible = true
	g.overlay_title.text = "SALA COMPLETA! RANK %s" % String(g.last_rank.get("rank", "C"))
	var missing: Array = g.last_rank.get("missing", [])
	g.overlay_body.text = "%s · Nota %d/100\nTempo %s (meta %s) · Mortes %d\nGemas %d/%d · Combo máximo x%d%s" % [
		g.room_name, int(g.last_rank.get("total", 0)),
		_format_time(float(g.last_rank.get("time", 0.0))), _format_time(float(g.last_rank.get("par", 0.0))),
		int(g.last_rank.get("deaths", 0)), int(g.last_rank.get("gems", 0)),
		int(g.last_rank.get("gems_total", 0)), int(g.last_rank.get("max_combo", 0)),
		"\nFaltou pro rank acima: " + " · ".join(missing) if not missing.is_empty() else ""]
	_clear_overlay_buttons()
	var next_btn = _overlay_button("Próxima sala", g.rooms._continue_room_clear)
	next_btn.grab_focus()

func _format_time(seconds: float) -> String:
	var s = int(seconds)
	return "%d:%02d" % [s / 60, s % 60]

func _show_message(text: String, duration: float = 2.6) -> void:
	g.message = text
	g.message_time = duration
	hud.message_total = duration

# ------------------------------------------------------------ Touch UI
# Mesmas posicoes do HTML: analogico embaixo a esquerda (so andar),
# PULAR maior no canto inferior direito, MAGIA acima/a esquerda em
# diagonal, pausa pequena no canto superior esquerdo. O de tela cheia e da pagina
# (planejamento/celular/pagina.html): o navegador so aceita o pedido vindo dela.

## Medalhao de pedra. O tamanho do Control e a area do toque: nao mudar.
func _round_button(art: String, pos: Vector2, size: Vector2) -> Button:
	var b = Button.new()
	b.position = pos
	b.custom_minimum_size = size
	b.size = size
	b.focus_mode = Control.FOCUS_NONE
	var style: StyleBoxTexture = skin.box(art, 0, 0)
	var lit: StyleBoxTexture = skin.box(art + "-apertado", 0, 0)
	for state in ["normal", "hover"]:
		b.add_theme_stylebox_override(state, style)
	for state in ["pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(state, lit)
	g.touch_layer.add_child(b)
	return b

func _draw_stick() -> void:
	g.stick.draw_texture(skin.tex("manche-base"), Vector2.ZERO)
	g.stick.draw_texture(skin.tex("manche"), Vector2(18 + roundf(g.joy_x * 17.5), 18))

func _build_touch_ui() -> void:
	g.touch_layer = CanvasLayer.new()
	g.touch_layer.layer = 2
	g.add_child(g.touch_layer)
	g.stick = Control.new()
	g.stick.position = Vector2(14, 194)
	g.stick.size = Vector2(65, 65)
	g.stick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.stick.draw.connect(_draw_stick)
	g.touch_layer.add_child(g.stick)
	g.btn_jump = _round_button("pular", Vector2(423, 216), Vector2(60, 43))
	g.btn_jump.button_down.connect(func() -> void: g.jump_queued = true)
	g.btn_cast = _round_button("magia", Vector2(382, 202), Vector2(61, 40))
	g.btn_cast.button_down.connect(func() -> void: g.cast_held_touch = true)
	g.btn_cast.button_up.connect(func() -> void: g.cast_held_touch = false)
	g.btn_pause = _round_button("pausa", Vector2(10, 7), Vector2(23, 40))
	g.btn_pause.pressed.connect(_toggle_pause)
	var wide := func(c: Control, how: float) -> void: c.set_meta("wide", [c.position, how])
	for c in [g.hud_label, g.message_label, g.tutorial_panel, g.tutorial_label]:
		wide.call(c, 1.0)
	for c in [g.btn_jump, g.btn_cast]:
		wide.call(c, 2.0)
	g.touch_ui_wanted = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	_update_touch_visibility()

## Na fase em blocos o jogo ocupa a tela toda do celular, sem faixa preta:
## quem tem tela larga ve mais sala. O resto do jogo continua em 480 x 270.
func fit_screen() -> void:
	var window: Window = g.get_window()
	var aspect := Window.CONTENT_SCALE_ASPECT_EXPAND if g.blocks.on() else Window.CONTENT_SCALE_ASPECT_KEEP
	if window.content_scale_aspect != aspect:
		window.content_scale_aspect = aspect
	var screen: Vector2 = g.get_viewport_rect().size if g.blocks.on() else Balance.VIEW
	g.view_w = maxf(screen.x, g.block_camera.VIEW_MIN) if g.blocks.on() else Balance.VIEW.x
	var zoom: float = screen.x / g.view_w # so o mundo afasta; botoes e textos ficam do mesmo tamanho
	g.view_h = screen.y / zoom
	g.camera.zoom = Vector2(zoom, zoom)
	var extra: Vector2 = screen - Balance.VIEW
	var inset := minf(extra.x * 0.5, 12.0) # longe da curva e da camera do aparelho
	for c in [g.hud_label, g.message_label, g.tutorial_panel, g.tutorial_label, g.btn_jump, g.btn_cast]:
		var at: Array = c.get_meta("wide")
		c.position.x = at[0].x + extra.x * 0.5 * at[1] - (inset if at[1] == 2.0 else 0.0)
	g.stick.position = Vector2(14.0 + inset, 194.0 + extra.y)
	for c in [g.btn_jump, g.btn_cast]:
		c.position.y = c.get_meta("wide")[0].y + extra.y
	g.btn_pause.position.x = 10.0 + inset
	g.hearts_ui.position.x = 40.0 + inset
	g.flash_rect.size = screen
	hud.inset = inset
	_fit_hud()
	_fit_overlay()

## No computador a placa usa o mesmo tamanho de pixel do mundo. Na tela de toque
## fica no tamanho cheio, para ler de longe (no S23 a diferenca e de 9%).
func _fit_hud() -> void:
	var k: float = 1.0 if g.touch_ui_wanted or not g.blocks.on() else g.camera.zoom.x
	hud.scale = Vector2(k, k)
	hud.size = g.flash_rect.size / k
	g.hearts_ui.scale = hud.scale
	g.hearts_ui.position.y = 6.0 * k

## O painel cresce com o que tem dentro e fica sempre no meio da tela.
func _fit_overlay() -> void:
	if not g.overlay.visible:
		return
	var screen: Vector2 = g.flash_rect.size
	var want: Vector2 = g.overlay.get_combined_minimum_size().max(Vector2(392, 0))
	g.overlay.size = want
	g.overlay.position = ((screen - want) * 0.5).max(Vector2.ZERO).floor()

func _update_touch_visibility() -> void:
	if g.touch_layer:
		g.touch_layer.visible = g.touch_ui_wanted and g.state == "playing"

func _toggle_pause() -> void:
	if g.state == "playing":
		_show_pause()
	elif g.state == "paused":
		_resume_game()

func _update_hud() -> void:
	g.hp_bar.size.x = 120.0 * clampf(g.player.hp / g.player.max_hp, 0.0, 1.0)
	var br = g.rooms._best_rank(g.room_index)
	g.hud_label.text = "%s%s  Gemas %d  Pontos %d" % [g.room_name,
		" " + br if br != "" else "", g.gems_collected, g.score]
	for c in g.hp_box:
		c.visible = not g.blocks.on()
	g.hearts_ui.visible = g.blocks.on()
	g.hearts_ui.queue_redraw()
	g.hud_label.visible = g.state not in ["title", "help"] and not g.blocks.on()
	g.hp_bar.visible = g.hud_label.visible
	g.message_label.text = g.message if g.message_time > 0.0 and (g.tutorial_step >= 3 or g.blocks.on()) else ""
	var show_tutorial = g.state == "playing" and g.tutorial_step < 3 and g.message_label.text == ""
	g.tutorial_panel.visible = show_tutorial
	g.tutorial_label.visible = false
	g.message_label.visible = false
	if show_tutorial:
		var msgs = ["ARRASTE para criar os portais", "Entre no portal AZUL",
			"Toque MAGIA para atacar" if g.touch_ui_wanted else "Aperte F para atacar"]
		g.tutorial_label.text = msgs[g.tutorial_step]
	hud.note = g.message_label.text if g.message_label.text != "" else g.tutorial_label.text if show_tutorial else ""
	hud.is_tip = g.message_label.text == ""
	hud.queue_redraw()
	_fit_hud()
	_fit_overlay()
	var show_combo = g.combo >= 2 and g.state == "playing"
	g.combo_label.visible = show_combo
	g.combo_bar.visible = show_combo
	if show_combo:
		g.combo_label.text = "COMBO x%d · %d verbos" % [g.combo, g.combo_verbs.size()]
		g.combo_bar.size.x = 70.0 * (g.combo_t / 3.0)
		g.combo_bar.position.x = 468.0 - g.combo_bar.size.x
	g.flash_rect.color = Color(g.flash_color, g.flash_a)
