extends Node2D
## Mago dos Portais — acao plataforma pixel art (PC + Mobile, gamepad-ready).
##
## Port fiel do refinamento validado no HTML (mago-dos-portais.html):
## - Um arrasto (mouse/toque) cria o par de portais: inicio = azul,
##   soltar = laranja, nascendo onde o dedo toca, com previa fantasma.
##   Pegar um portal existente e arrastar move so ele; voltar ao ponto de
##   partida cancela; toque duplo fecha. Arrastar desacelera o jogo.
## - Portal temporario rapido (0,8s; Assist 0,8/1,2/1,6s na pausa), sem
##   contador, sem setas e sem direcao propria: encostou, atravessou,
##   saindo com o movimento que entrou (parado sai parado, sem pulinho).
##   Guardiao e pesado demais para atravessar; projeteis dos dois lados
##   atravessam e tiro inimigo devolvido acerta inimigos.
## - Campanha: tutorial + 8 salas de desafio (um verbo por sala, 2 tempos:
##   uso seguro, respiro/checkpoint, teste), escudo arcano nos guardioes,
##   magia so com linha de visao, rank S/A/B/C por sala, combo por verbos
##   diferentes, dica na 3a morte, pular sala na 5a, respawn instantaneo.
## - Magia com mira automatica, sem mana. Mobile: analogico so para
##   andar (sem inercia), PULAR grande no canto inferior direito, MAGIA
##   em diagonal, pausa pequena no canto superior esquerdo.
## - Arena: torre de castelo em pixel art nativa (arcada de arcos com
##   janela/portao, pilares com tocha e estandarte, piso claro).
##
## Reaproveitado do PIXEL-ART-FRAMEWORK (ideias/sistemas, reimplementados):
## viewport 480x270 nearest, acoes nomeadas de input, save isolado,
## juice (particulas/shake/hit-stop) e audio sintetizado. Arte 100% nova.

const InputSetup := preload("res://scripts/input_setup.gd")
const PixelArt := preload("res://scripts/pixel_art.gd")
const SaveGame := preload("res://scripts/save_game.gd")
const SynthAudio := preload("res://scripts/synth_audio.gd")

const VIEW := Vector2(480, 270)
const GRAVITY := 820.0
const PORTAL_RANGE := 265.0
const PORTAL_LIFE := 0.8
const GEMS_REQUIRED := 5
const BLUE := Color(0.22, 0.714, 1.0)
const ORANGE := Color(1.0, 0.541, 0.161)

var state := "title" # title | help | playing | paused | hint | roomclear | gameover | win
var sprites: Dictionary = {}
var scene_sprites: Dictionary = {}
var audio: Node
var save: RefCounted
var camera: Camera2D
var cam_x := 190.0
var cam_y := 0.0
var cam_look := 40.0
var shake := 0.0
var freeze := 0.0
var elapsed := 0.0
var time_played := 0.0
var input_lock := 0.0
var message := ""
var message_time := 0.0
var qa_mode := false

var solids: Array[Rect2] = []
var signs: Array = []
var warns: Array = []
var gems: Array = []
var enemies: Array = []
var projectiles: Array = []
var particles: Array = []
var pickups: Array = []
var floaters: Array = []
var rings: Array = []
var gate_pos := Vector2(1975, 232)
var boss_defeated := false
var boss_started := false

var player: Dictionary = {}
var portals := {
	"blue": {"active": false, "pos": Vector2.ZERO, "dir": Vector2.RIGHT, "pulse": 0.0},
	"orange": {"active": false, "pos": Vector2.ZERO, "dir": Vector2.LEFT, "pulse": 0.0},
	"life": 0.0,
	"verb_flags": {},
}
var aim_point := Vector2(230, 170)
var aim_dir := Vector2.RIGHT
var aim_mode := "keyboard" # keyboard | mouse | pad | touch
var checkpoint := Vector2(150, 232)
var gems_collected := 0
var score := 0
var combo := 0
var combo_t := 0.0
var combo_verbs: Array = []
var assist_portal_life := PORTAL_LIFE
var room_index := 0
var room_name := "Tutorial"
var room_guard := ""
var room_width := 2060.0
var room_checkpoint: Variant = null
var room_time := 0.0
var room_deaths := 0
var room_gems_start := 0
var room_gems_total := 0
var room_max_combo := 0
var last_rank: Dictionary = {}
var pending_next_room := 1
var hint_can_skip := false
var flash_a := 0.0
var flash_color := Color.WHITE
var cast_cd := 0.0
var trick_flags := {}
var tutorial_step := 0

# Arrasto de portal (mouse/toque) e analogico virtual.
var drag: Dictionary = {}
var last_tap_msec := 0
var joy_x := 0.0
var joy_touch_id := -99
var cast_held_mouse := false
var cast_held_touch := false
var jump_queued := false

# UI
var hud_layer: CanvasLayer
var hp_bar: ColorRect
var hud_label: Label
var message_label: Label
var tutorial_label: Label
var tutorial_panel: ColorRect
var combo_label: Label
var combo_bar: ColorRect
var flash_rect: ColorRect
var overlay: PanelContainer
var overlay_title: Label
var overlay_body: Label
var overlay_buttons: VBoxContainer
var touch_layer: CanvasLayer
var stick: Control
var btn_jump: Button
var btn_cast: Button
var btn_pause: Button
var touch_ui_wanted := false

func _ready() -> void:
	InputSetup.setup()
	sprites = PixelArt.sprites()
	scene_sprites = PixelArt.scene_sprites()
	save = SaveGame.new()
	var saved_assist := float(save.get_value("assist", "portal_life", PORTAL_LIFE))
	if saved_assist in [0.8, 1.2, 1.6]:
		assist_portal_life = saved_assist
	audio = SynthAudio.new()
	add_child(audio)
	camera = Camera2D.new()
	camera.position = Vector2(cam_x, 135)
	add_child(camera)
	camera.make_current()
	_build_level()
	_build_ui()
	_reset_run()
	_show_title()
	qa_mode = "--qa-test" in OS.get_cmdline_user_args()
	if qa_mode:
		call_deferred("_run_qa")


# Layouts copiados do HTML: tutorial + 8 salas, 2 tempos por sala
# (uso seguro, respiro/checkpoint, teste), gemas guiando o caminho.
const TUTORIAL_SOLIDS := [
	[-90, 232, 570, 90], [540, 232, 420, 90], [960, 232, 520, 90], [1480, 232, 580, 90],
	[150, 192, 92, 10], [285, 152, 84, 10], [425, 112, 78, 10], [610, 190, 92, 10],
	[745, 150, 92, 10], [878, 190, 72, 10], [980, 132, 18, 100], [1045, 182, 92, 10],
	[1185, 142, 92, 10], [1325, 182, 92, 10], [1560, 186, 104, 10],
	[1748, 150, 112, 10], [1898, 192, 92, 10],
]
const TUTORIAL_SIGNS := [
	[90, 196, "Arraste = portais"], [285, 120, "Azul → Laranja: entre!"],
	[1010, 196, "Devolva o tiro pelo portal"], [1500, 196, "Portão = salas de desafio!"],
]
const TUTORIAL_GEMS := [[170,168],[230,140],[326,128],[400,104],[464,92],[520,150],
	[655,166],[791,126],[914,166],[1090,158],[1230,118],[1370,158],[1610,162],[1804,126]]
const TUTORIAL_WARNS := [[492,232],[922,232],[1442,232]]
const TUTORIAL_HEARTS := [[660,202],[1520,202]]
const ROOM_PAR := [120.0, 35.0, 30.0, 40.0, 45.0, 40.0, 45.0, 60.0, 75.0]
const ROOM_HINTS := [
	"Arraste: azul onde comeca, laranja onde solta.",
	"Abra o azul em voce e o laranja do outro lado.",
	"Caia no azul e ponha o laranja no alto, mirando a plataforma.",
	"Ponha o laranja na frente do cultista e atire no azul.",
	"Abra os portais na linha do tiro dele: devolva pra ele.",
	"Azul embaixo do goblin, laranja bem alto: ele cai.",
	"Atire pelo portal no morcego e traga as gemas altas.",
	"Um verbo de cada vez: parede, fosso, cultista.",
	"Devolva os tiros do Guardiao e use as plataformas.",
]
const ROOMS := [
	{"name": "Sala 1 · Atravessar", "width": 820, "spawn": [70,232], "gate": [760,232],
	 "checkpoint": [440,232], "guard": "",
	 "solids": [[-40,232,900,90],[300,150,22,82],[600,20,26,212],[140,182,80,10]],
	 "signs": [[90,196,"Parede sem porta? Portal!"]],
	 "gems": [[255,150],[311,118],[368,150],[470,200],[545,160],[613,90],[690,170]],
	 "warns": [], "hearts": [[455,202]], "enemies": []},
	{"name": "Sala 2 · Embalo", "width": 940, "spawn": [70,232], "gate": [880,232],
	 "checkpoint": [455,232], "guard": "",
	 "solids": [[-40,232,300,90],[410,232,190,90],[810,232,170,90],
		[60,186,80,10],[130,140,90,10],[480,186,80,10],[540,140,90,10]],
	 "signs": [[90,196,"Caia no portal, saia no alto!"]],
	 "gems": [[175,112],[280,84],[350,110],[405,160],[585,112],[680,80],[745,110],[800,165]],
	 "warns": [[260,232],[600,232]], "hearts": [[470,202]], "enemies": []},
	{"name": "Sala 3 · Atirar através", "width": 900, "spawn": [70,232], "gate": [835,232],
	 "checkpoint": [470,232], "guard": "cultist",
	 "solids": [[-40,232,980,90],[560,60,22,172],[640,170,110,10],[150,182,80,10]],
	 "signs": [[90,196,"Escudo arcano: só magia pelo portal!"]],
	 "gems": [[190,158],[330,200],[505,150],[571,38],[650,110],[695,140]],
	 "warns": [], "hearts": [[475,202]],
	 "enemies": [["goblin",340,232,""],["cultist",695,170,"portal"]]},
	{"name": "Sala 4 · Devolver o tiro", "width": 920, "spawn": [70,232], "gate": [855,232],
	 "checkpoint": [470,232], "guard": "cultist",
	 "solids": [[-40,232,1000,90],[280,182,100,10],[530,190,90,10],[500,196,16,36],
		[680,150,130,12],[660,70,18,44],[660,58,150,14],[792,72,18,78]],
	 "signs": [[90,196,"Escudo dele só cai com o tiro dele!"]],
	 "gems": [[330,152],[470,200],[575,158],[640,120],[745,118]],
	 "warns": [], "hearts": [[470,202]],
	 "enemies": [["cultist",330,182,""],["cultist",745,150,"redirected"]]},
	{"name": "Sala 5 · Derrubar", "width": 920, "spawn": [70,232], "gate": [855,232],
	 "checkpoint": [475,232], "guard": "goblin",
	 "solids": [[-40,232,280,90],[430,232,170,90],[810,232,170,90],
		[285,150,95,10],[645,110,95,10]],
	 "signs": [[80,196,"Magia não fere. Derrube pelo portal!"]],
	 "gems": [[332,118],[475,200],[692,78],[770,160]],
	 "warns": [[240,232],[600,232]], "hearts": [[475,202]],
	 "enemies": [["goblin",332,150,"fall"],["goblin",692,110,"fall"]]},
	{"name": "Sala 6 · Virar e resgatar", "width": 920, "spawn": [70,232], "gate": [855,232],
	 "checkpoint": [480,232], "guard": "bat",
	 "solids": [[-40,232,1000,90],[150,182,80,10],[740,150,100,10],[790,96,90,10]],
	 "signs": [[80,196,"Morcego com escudo: atire pelo portal!"]],
	 "gems": [[190,158],[300,200],[480,200],[650,150],[790,120],[835,66]],
	 "warns": [], "hearts": [[480,202]],
	 "enemies": [["bat",390,105,""],["bat",690,90,"portal"]]},
	{"name": "Sala 7 · Tudo junto", "width": 980, "spawn": [70,232], "gate": [920,232],
	 "checkpoint": [455,232], "guard": "cultist",
	 "solids": [[-40,232,560,90],[690,232,330,90],[300,120,22,112],[740,80,20,152],[800,160,105,10]],
	 "signs": [[80,196,"Parede, fosso e cultista. Você sabe tudo."]],
	 "gems": [[255,140],[311,92],[380,160],[455,200],[565,150],[630,180],[750,52],[852,128]],
	 "warns": [[520,232]], "hearts": [[455,202]],
	 "enemies": [["goblin",420,232,""],["bat",610,95,""],["cultist",852,160,"portal"]]},
	{"name": "Sala 8 · O Guardião", "width": 860, "spawn": [80,232], "gate": [790,232],
	 "checkpoint": [], "guard": "boss", "boss": true,
	 "solids": [[-40,232,940,90],[170,184,92,10],[365,140,92,10],[560,184,92,10]],
	 "signs": [[100,196,"Devolva os tiros dele!"]],
	 "gems": [[216,154],[411,110],[606,154]],
	 "warns": [], "hearts": [[411,112]], "enemies": [["boss",640,232,""]]},
]

func _build_level() -> void:
	pass # Layouts vivem em TUTORIAL_*/ROOMS; _load_room monta a sala.

func _rects(data: Array) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for a in data:
		out.append(Rect2(a[0], a[1], a[2], a[3]))
	return out

func _sign_list(data: Array) -> Array:
	var out: Array = []
	for a in data:
		out.append([Vector2(a[0], a[1]), String(a[2])])
	return out

func _best_rank(i: int) -> String:
	return String(save.get_value("ranks", "rank_%d" % i, ""))

func _set_assist(v: float) -> void:
	assist_portal_life = v
	save.set_value("assist", "portal_life", v)

func _load_room(i: int) -> void:
	room_index = i
	var hearts: Array = []
	if i == 0:
		room_name = "Tutorial"
		room_guard = ""
		room_width = 2060.0
		gate_pos = Vector2(1975, 232)
		solids = _rects(TUTORIAL_SOLIDS)
		signs = _sign_list(TUTORIAL_SIGNS)
		warns = TUTORIAL_WARNS.duplicate()
		hearts = TUTORIAL_HEARTS
		room_checkpoint = null
		gems.clear()
		for g in TUTORIAL_GEMS:
			gems.append({"pos": Vector2(g[0], g[1]), "taken": false, "phase": randf() * TAU})
		enemies = [
			_enemy("goblin", Vector2(475, 232)), _enemy("goblin", Vector2(690, 232)),
			_enemy("bat", Vector2(815, 120)), _enemy("cultist", Vector2(914, 190)),
			_enemy("goblin", Vector2(1120, 232)), _enemy("bat", Vector2(1260, 105)),
			_enemy("cultist", Vector2(1370, 182)), _enemy("goblin", Vector2(1445, 232)),
		]
		player.pos = Vector2(150, 232)
		checkpoint = Vector2(150, 232)
		boss_started = false
		boss_defeated = false
	else:
		var r: Dictionary = ROOMS[i - 1]
		room_name = String(r.name)
		room_guard = String(r.get("guard", ""))
		room_width = float(r.width)
		gate_pos = Vector2(r.gate[0], r.gate[1])
		solids = _rects(r.solids)
		signs = _sign_list(r.signs)
		warns = (r.warns as Array).duplicate()
		hearts = r.hearts
		var cp: Array = r.get("checkpoint", [])
		room_checkpoint = Vector2(cp[0], cp[1]) if cp.size() == 2 else null
		gems.clear()
		for g in r.gems:
			gems.append({"pos": Vector2(g[0], g[1]), "taken": false, "phase": randf() * TAU})
		enemies.clear()
		for e in r.enemies:
			enemies.append(_enemy(String(e[0]), Vector2(e[1], e[2]), String(e[3])))
		player.pos = Vector2(r.spawn[0], r.spawn[1])
		checkpoint = player.pos
		boss_started = bool(r.get("boss", false))
		boss_defeated = false
		tutorial_step = 3
	room_time = 0.0
	room_deaths = 0
	room_gems_start = gems_collected
	room_gems_total = gems.size()
	room_max_combo = 0
	combo = 0
	combo_t = 0.0
	combo_verbs.clear()
	player.vel = Vector2.ZERO
	player.hp = player.max_hp
	player.invuln = 0.0
	portals.blue.active = false
	portals.orange.active = false
	projectiles.clear()
	drag = {}
	pickups.clear()
	for h in hearts:
		pickups.append({"pos": Vector2(h[0], h[1]), "vel": Vector2.ZERO, "kind": "heart",
			"life": 9999.0, "still": true, "portal_cd": 0.0, "portal_inside": false})
	_snap_camera()
	var br := _best_rank(i)
	_show_message(room_name + ("  ·  melhor rank: " + br if br != "" else ""), 2.6)

func _gate_unlocked() -> bool:
	if room_guard == "":
		return true
	for e in enemies:
		if e.kind == room_guard and not e.dead:
			return false
	return true

func _enemy(kind: String, pos: Vector2, shield: String = "") -> Dictionary:
	var hp := 45.0
	var speed := 33.0
	var size := Vector2(16, 24)
	if kind == "bat":
		hp = 30.0
		speed = 46.0
		size = Vector2(20, 14)
	elif kind == "cultist":
		hp = 55.0
		speed = 24.0
	elif kind == "boss":
		hp = 180.0
		speed = 30.0
		size = Vector2(30, 46)
	return {
		"kind": kind, "pos": pos, "home": pos, "vel": Vector2.ZERO,
		"hp": hp, "max_hp": hp, "speed": speed, "size": size, "face": -1,
		"grounded": true, "attack_cd": randf_range(0.4, 1.2), "flash": 0.0,
		"stun": 0.0, "portal_cd": 0.0, "portal_inside": false,
		"active": false, "dead": false, "shield": shield, "verb_fall": false,
		"phase": randf() * TAU,
	}

func _reset_run() -> void:
	player = {
		"pos": Vector2(150, 232), "vel": Vector2.ZERO, "hp": 100.0, "max_hp": 100.0,
		"face": 1, "grounded": false, "coyote": 0.0, "jump_buffer": 0.0,
		"invuln": 0.0, "portal_cd": 0.0, "portal_inside": false,
		"cast_anim": 0.0, "anim": 0.0, "knock_t": 0.0, "squash": 0.0,
		"size": Vector2(15, 27),
	}
	portals.blue.active = false
	portals.orange.active = false
	portals.life = 0.0
	portals.verb_flags = {}
	projectiles.clear()
	particles.clear()
	pickups.clear()
	floaters.clear()
	rings.clear()
	gems_collected = 0
	score = 0
	combo = 0
	combo_t = 0.0
	combo_verbs.clear()
	time_played = 0.0
	cam_look = 40.0
	aim_point = Vector2(230, 170)
	trick_flags.clear()
	drag = {}
	tutorial_step = 0
	cast_cd = 0.0
	message = ""
	message_time = 0.0
	flash_a = 0.0
	Engine.time_scale = 1.0
	_load_room(0)

# ---------------------------------------------------------------- UI
func _label(text: String, size: int, color: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	return l

func _build_ui() -> void:
	hud_layer = CanvasLayer.new()
	add_child(hud_layer)
	var hp_bg := ColorRect.new()
	hp_bg.position = Vector2(8, 6)
	hp_bg.size = Vector2(124, 12)
	hp_bg.color = Color(0.08, 0.08, 0.14, 0.85)
	hud_layer.add_child(hp_bg)
	hp_bar = ColorRect.new()
	hp_bar.position = Vector2(10, 8)
	hp_bar.size = Vector2(120, 8)
	hp_bar.color = Color.html("#f25973")
	hud_layer.add_child(hp_bar)
	var hp_text := _label("Vida", 9)
	hp_text.position = Vector2(14, 5)
	hud_layer.add_child(hp_text)
	hud_label = _label("", 12)
	hud_label.position = Vector2(142, 5)
	hud_layer.add_child(hud_label)
	message_label = _label("", 13, Color.html("#ffe659"))
	message_label.position = Vector2(40, 40)
	message_label.size = Vector2(400, 20)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_layer.add_child(message_label)
	tutorial_panel = ColorRect.new()
	tutorial_panel.color = Color(0.04, 0.04, 0.12, 0.82)
	tutorial_panel.position = Vector2(105, 34)
	tutorial_panel.size = Vector2(270, 26)
	hud_layer.add_child(tutorial_panel)
	tutorial_label = _label("", 14, Color.html("#ffe659"))
	tutorial_label.position = Vector2(105, 38)
	tutorial_label.size = Vector2(270, 20)
	tutorial_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_layer.add_child(tutorial_label)
	combo_label = _label("", 16, Color.html("#ffe659"))
	combo_label.position = Vector2(348, 12)
	combo_label.size = Vector2(120, 20)
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hud_layer.add_child(combo_label)
	combo_bar = ColorRect.new()
	combo_bar.color = Color(1.0, 0.9, 0.35, 0.85)
	combo_bar.position = Vector2(398, 36)
	combo_bar.size = Vector2(70, 4)
	hud_layer.add_child(combo_bar)
	flash_rect = ColorRect.new()
	flash_rect.size = VIEW
	flash_rect.color = Color(1, 1, 1, 0)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(flash_rect)
	overlay = PanelContainer.new()
	overlay.position = Vector2(44, 37)
	overlay.size = Vector2(392, 196)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.10, 0.25, 0.95)
	style.border_color = Color.html("#59c7ff")
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(14)
	overlay.add_theme_stylebox_override("panel", style)
	hud_layer.add_child(overlay)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	overlay.add_child(vbox)
	overlay_title = _label("", 24, Color.html("#ffe659"))
	overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(overlay_title)
	overlay_body = _label("", 12, Color.html("#eef2ff"))
	overlay_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(overlay_body)
	overlay_buttons = VBoxContainer.new()
	overlay_buttons.add_theme_constant_override("separation", 6)
	vbox.add_child(overlay_buttons)
	_build_touch_ui()

func _overlay_button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(220, 30)
	b.add_theme_font_size_override("font_size", 14)
	b.pressed.connect(action)
	overlay_buttons.add_child(b)
	return b

func _clear_overlay_buttons() -> void:
	for child in overlay_buttons.get_children():
		child.queue_free()

func _set_state(s: String) -> void:
	state = s
	_update_touch_visibility()

func _show_title() -> void:
	_set_state("title")
	overlay.visible = true
	overlay_title.text = "MAGO DOS PORTAIS"
	var best: int = int(save.get_value("recordes", "melhor_gemas", 0))
	var wins: int = int(save.get_value("recordes", "vitorias", 0))
	overlay_body.text = "Analógico anda · botão PULAR pula\nARRASTE = abre os dois portais\nMAGIA ataca sozinha no inimigo\nTutorial + 8 salas de desafio\nAssist portal: %ss (mude na pausa)\nRecorde: %d gemas · Vitórias: %d" % [("%.1f" % assist_portal_life).replace(".", ","), best, wins]
	_clear_overlay_buttons()
	var play := _overlay_button("▶ JOGAR", _start_game)
	_overlay_button("Como jogar", _show_help)
	play.grab_focus()

func _show_help() -> void:
	_set_state("help")
	overlay.visible = true
	overlay_title.text = "COMO JOGAR"
	overlay_body.text = "ARRASTE: começa o AZUL, solta o LARANJA.\nEntre no azul, saia no laranja — parado sai parado.\nEscudo arcano: só magia pelo portal, tiro\ndevolvido ou queda, conforme a sala.\nMAGIA mira sozinha, só com linha de visão."
	_clear_overlay_buttons()
	var play := _overlay_button("▶ JOGAR", _start_game)
	_overlay_button("Voltar", _show_title)
	play.grab_focus()

func _start_game() -> void:
	_reset_run()
	_set_state("playing")
	overlay.visible = false
	input_lock = 0.25
	audio.start_music()

func _row_button(parent: Container, text: String, action: Callable, min_w: float = 64.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_w, 26)
	b.add_theme_font_size_override("font_size", 12)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func _show_pause() -> void:
	_set_state("paused")
	overlay.visible = true
	overlay_title.text = "PAUSA"
	overlay_body.text = "%s · Pontos: %d · Tempo: %s\nAssist: duração do portal (sem punir rank)" % [room_name, score, _format_time(time_played)]
	_clear_overlay_buttons()
	var assist_row := HBoxContainer.new()
	assist_row.alignment = BoxContainer.ALIGNMENT_CENTER
	assist_row.add_theme_constant_override("separation", 6)
	overlay_buttons.add_child(assist_row)
	for v in [0.8, 1.2, 1.6]:
		var label := "%s %ss" % ["●" if assist_portal_life == v else "○", ("%.1f" % v).replace(".", ",")]
		_row_button(assist_row, label, func() -> void:
			_set_assist(v)
			_show_pause())
	var rooms_row := HBoxContainer.new()
	rooms_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rooms_row.add_theme_constant_override("separation", 4)
	overlay_buttons.add_child(rooms_row)
	for i in range(9):
		var br := _best_rank(i)
		var label := ("T" if i == 0 else str(i)) + (br if br != "" else "")
		_row_button(rooms_row, label, func() -> void:
			_load_room(i)
			_resume_game(), 34.0)
	var resume := _overlay_button("Continuar", _resume_game)
	_overlay_button("Menu", _show_title)
	resume.grab_focus()

func _resume_game() -> void:
	_set_state("playing")
	overlay.visible = false
	input_lock = 0.2

func _show_end(won: bool) -> void:
	_set_state("win" if won else "gameover")
	drag = {}
	Engine.time_scale = 1.0
	if won:
		audio.sfx("gate")
		save.set_value("recordes", "vitorias", int(save.get_value("recordes", "vitorias", 0)) + 1)
	else:
		audio.sfx("die")
	if gems_collected > int(save.get_value("recordes", "melhor_gemas", 0)):
		save.set_value("recordes", "melhor_gemas", gems_collected)
	overlay.visible = true
	overlay_title.text = "🏆 VOCÊ VENCEU!" if won else "💀 FIM DE JOGO"
	overlay_body.text = "%s\n\nGemas bônus: %d\nPontos: %d\nTempo: %s" % [
		"O mago venceu as 8 salas da torre!" if won else "O mago caiu... os portais se fecharam.",
		gems_collected, score, _format_time(time_played)]
	_clear_overlay_buttons()
	var again := _overlay_button("▶ Jogar de novo", _start_game)
	_overlay_button("Menu", _show_title)
	again.grab_focus()

func _show_hint() -> void:
	_set_state("hint")
	drag = {}
	Engine.time_scale = 1.0
	overlay.visible = true
	overlay_title.text = "DICA · " + room_name
	overlay_body.text = ROOM_HINTS[room_index] + ("\n\nTravou de verdade? Pode pular sem rank\ne voltar depois pela pausa." if hint_can_skip else "")
	_clear_overlay_buttons()
	var retry := _overlay_button("▶ Tentar de novo", _resume_game)
	if hint_can_skip:
		_overlay_button("Pular sala (sem rank)", _skip_room)
	retry.grab_focus()

func _show_room_clear() -> void:
	_set_state("roomclear")
	drag = {}
	Engine.time_scale = 1.0
	overlay.visible = true
	overlay_title.text = "SALA COMPLETA! RANK %s" % String(last_rank.get("rank", "C"))
	var missing: Array = last_rank.get("missing", [])
	overlay_body.text = "%s · Nota %d/100\nTempo %s (meta %s) · Mortes %d\nGemas %d/%d · Combo máximo x%d%s" % [
		room_name, int(last_rank.get("total", 0)),
		_format_time(float(last_rank.get("time", 0.0))), _format_time(float(last_rank.get("par", 0.0))),
		int(last_rank.get("deaths", 0)), int(last_rank.get("gems", 0)),
		int(last_rank.get("gems_total", 0)), int(last_rank.get("max_combo", 0)),
		"\nFaltou pro rank acima: " + " · ".join(missing) if not missing.is_empty() else ""]
	_clear_overlay_buttons()
	var next_btn := _overlay_button("▶ Próxima sala", _continue_room_clear)
	next_btn.grab_focus()

func _format_time(seconds: float) -> String:
	var s := int(seconds)
	return "%d:%02d" % [s / 60, s % 60]

func _show_message(text: String, duration: float = 2.6) -> void:
	message = text
	message_time = duration

# ------------------------------------------------------------ Touch UI
# Mesmas posicoes do HTML: analogico embaixo a esquerda (so andar),
# PULAR maior no canto inferior direito, MAGIA acima/a esquerda em
# diagonal, pausa pequena no canto superior esquerdo. Sem tela cheia.
func _round_button(text: String, pos: Vector2, size: Vector2, font_size: int) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	b.add_theme_constant_override("shadow_offset_x", 1)
	b.add_theme_constant_override("shadow_offset_y", 1)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.20, 0.42)
	style.border_color = Color(1, 1, 1, 0.45)
	style.set_border_width_all(1)
	style.set_corner_radius_all(int(size.x * 0.5))
	b.add_theme_stylebox_override("normal", style)
	var pressed_style := style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(0.35, 0.78, 1.0, 0.5)
	b.add_theme_stylebox_override("pressed", pressed_style)
	b.add_theme_stylebox_override("hover", style)
	touch_layer.add_child(b)
	return b

func _build_touch_ui() -> void:
	touch_layer = CanvasLayer.new()
	touch_layer.layer = 2
	add_child(touch_layer)
	stick = Control.new()
	stick.position = Vector2(14, 194)
	stick.size = Vector2(65, 65)
	stick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stick.draw.connect(_draw_stick)
	touch_layer.add_child(stick)
	btn_jump = _round_button("↑\nPULAR", Vector2(423, 216), Vector2(43, 43), 9)
	btn_jump.button_down.connect(func() -> void: jump_queued = true)
	btn_cast = _round_button("✦\nMAGIA", Vector2(382, 202), Vector2(36, 36), 8)
	btn_cast.button_down.connect(func() -> void: cast_held_touch = true)
	btn_cast.button_up.connect(func() -> void: cast_held_touch = false)
	btn_pause = _round_button("II", Vector2(10, 7), Vector2(23, 23), 9)
	btn_pause.modulate.a = 0.7
	btn_pause.pressed.connect(_toggle_pause)
	touch_ui_wanted = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	_update_touch_visibility()

func _update_touch_visibility() -> void:
	if touch_layer:
		touch_layer.visible = touch_ui_wanted and state == "playing"

func _draw_stick() -> void:
	var center := stick.size * 0.5
	stick.draw_circle(center, 32.0, Color(0.07, 0.08, 0.20, 0.22))
	stick.draw_arc(center, 32.0, 0, TAU, 40, Color(1, 1, 1, 0.35), 1.5)
	var font := ThemeDB.fallback_font
	stick.draw_string(font, center + Vector2(-24, 4), "◀", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 1, 1, 0.55))
	stick.draw_string(font, center + Vector2(15, 4), "▶", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 1, 1, 0.55))
	var knob := center + Vector2(joy_x * 17.5, 0)
	stick.draw_circle(knob, 14.0, Color(0.35, 0.78, 1.0, 0.5))
	stick.draw_arc(knob, 14.0, 0, TAU, 32, Color(1, 1, 1, 0.65), 1.5)

func _toggle_pause() -> void:
	if state == "playing":
		_show_pause()
	elif state == "paused":
		_resume_game()

# --------------------------------------------------------------- Entrada
func _screen_to_world(screen_pos: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * screen_pos

func _touch_ui_hit(screen_pos: Vector2) -> bool:
	# Toques nos botoes/analogico nao viram arrasto de portal.
	if not touch_layer.visible:
		return false
	for c in [stick, btn_jump, btn_cast, btn_pause]:
		if Rect2(c.position, c.size).has_point(screen_pos):
			return true
	return false

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var code := (event as InputEventKey).physical_keycode
		if state == "paused":
			if code == KEY_A:
				var opts := [0.8, 1.2, 1.6]
				_set_assist(opts[(opts.find(assist_portal_life) + 1) % 3])
				audio.sfx("gem")
				_show_pause()
				return
			if code >= KEY_0 and code <= KEY_8:
				_load_room(code - KEY_0)
				_resume_game()
				return
		elif state == "hint":
			if code == KEY_S and hint_can_skip:
				_skip_room()
				return
			if code in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				_resume_game()
				return
		elif state == "roomclear":
			if code in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				_continue_room_clear()
				return
	if event is InputEventScreenTouch:
		touch_ui_wanted = true
		_update_touch_visibility()
		aim_mode = "touch"
		if event.pressed:
			_pointer_down(event.index, event.position)
		else:
			_pointer_up(event.index, event.position)
	elif event is InputEventScreenDrag:
		_pointer_move(event.index, event.position)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_pointer_down(-1, event.position)
			else:
				_pointer_up(-1, event.position)
		elif event.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
			cast_held_mouse = event.pressed # PC: clique direito = magia
	elif event is InputEventMouseMotion:
		if not drag.is_empty() and int(drag.id) == -1:
			_pointer_move(-1, event.position)
		else:
			aim_mode = "mouse"
			aim_point = _screen_to_world(event.position)

func _pointer_down(id: int, screen_pos: Vector2) -> void:
	if state in ["title", "help", "gameover", "win"]:
		# Toque/clique fora dos botoes do painel tambem comeca (como no HTML).
		if not Rect2(overlay.position, overlay.size).has_point(screen_pos):
			_start_game()
		return
	if state == "roomclear":
		if not Rect2(overlay.position, overlay.size).has_point(screen_pos):
			_continue_room_clear()
		return
	if state == "hint":
		if not Rect2(overlay.position, overlay.size).has_point(screen_pos):
			_resume_game()
		return
	if state != "playing" or input_lock > 0.0:
		return
	if _touch_ui_hit(screen_pos):
		# Analogico: comeca a andar; botoes cuidam de si via sinais.
		if Rect2(stick.position, stick.size).has_point(screen_pos) and joy_touch_id == -99:
			joy_touch_id = id
			_update_joy(screen_pos)
		return
	if not drag.is_empty():
		return
	var world := _screen_to_world(screen_pos)
	# Comecou o arrasto em cima de um portal existente? Move so ele.
	var mode := "pair"
	if portals.blue.active and world.distance_to(portals.blue.pos) <= 38.0:
		mode = "blue"
	elif portals.orange.active and world.distance_to(portals.orange.pos) <= 38.0:
		mode = "orange"
	drag = {"id": id, "start": world, "current": world, "moved": false, "mode": mode}
	Engine.time_scale = 0.18 # arrastando portal: camera lenta p/ mirar com calma

func _pointer_move(id: int, screen_pos: Vector2) -> void:
	if id == joy_touch_id:
		_update_joy(screen_pos)
	if not drag.is_empty() and int(drag.id) == id:
		drag.current = _screen_to_world(screen_pos)
		if drag.start.distance_to(drag.current) > 9.0:
			drag.moved = true

func _pointer_up(id: int, screen_pos: Vector2) -> void:
	if id == joy_touch_id:
		joy_touch_id = -99
		joy_x = 0.0
		stick.queue_redraw()
	if drag.is_empty() or int(drag.id) != id:
		return
	var d := drag
	drag = {}
	Engine.time_scale = 1.0
	if state != "playing":
		return
	d.current = _screen_to_world(screen_pos)
	if d.mode != "pair":
		if d.moved:
			var other: Vector2 = portals.orange.pos if d.mode == "blue" else portals.blue.pos
			portals[d.mode].pos = _assist_point(_snap_target(d.current), other)
			portals.life = assist_portal_life
			player.portal_inside = false
			for e in enemies:
				e.portal_inside = false
			audio.sfx("portal")
	elif d.moved and d.start.distance_to(d.current) < 20.0:
		_show_message("Arrasto cancelado — portais mantidos", 1.4)
	elif d.moved or d.start.distance_to(d.current) >= 14.0:
		_place_pair(d.start, d.current)
	else:
		var now := Time.get_ticks_msec()
		if now - last_tap_msec < 380:
			_close_portals()
			last_tap_msec = 0
		else:
			last_tap_msec = now
			_show_message("Arraste para criar os portais", 1.6)

func _update_joy(screen_pos: Vector2) -> void:
	var center := stick.position + stick.size * 0.5
	var v := (screen_pos - center) / (stick.size.x * 0.5)
	if v.length() > 1.0:
		v = v.normalized()
	# So horizontal: pular e no botao PULAR, sem acidente na diagonal.
	joy_x = 0.0 if absf(v.x) < 0.15 else v.x
	stick.queue_redraw()

# ------------------------------------------------------------------ Loop
func _process(delta: float) -> void:
	elapsed += delta
	if message_time > 0.0:
		message_time -= delta
	queue_redraw()

func _physics_process(delta: float) -> void:
	input_lock = maxf(0.0, input_lock - delta)
	if freeze > 0.0:
		freeze -= delta
		return
	if state == "playing":
		_update_playing(delta)
	elif state in ["title", "help", "win", "gameover"]:
		_update_particles(delta)
		if input_lock <= 0.0:
			if Input.is_action_just_pressed("help") and state == "title":
				_show_help()
			elif Input.is_action_just_pressed("confirm"):
				if not get_viewport().gui_get_focus_owner() is Button:
					_start_game()
	elif state == "paused":
		if Input.is_action_just_pressed("pause"):
			_resume_game()
	elif state in ["hint", "roomclear"]:
		_update_particles(delta)
	if state in ["playing", "paused"]:
		_update_camera(delta)
	_update_hud()

func _update_playing(delta: float) -> void:
	time_played += delta
	room_time += delta
	cast_cd = maxf(0.0, cast_cd - delta)
	combo_t = maxf(0.0, combo_t - delta)
	if combo_t <= 0.0:
		combo = 0
		combo_verbs.clear()
	flash_a = maxf(0.0, flash_a - delta * 1.8)
	for i in range(floaters.size() - 1, -1, -1):
		var f: Dictionary = floaters[i]
		f.life -= delta
		f.pos.y -= 42.0 * delta
		if f.life <= 0.0:
			floaters.remove_at(i)
	for i in range(rings.size() - 1, -1, -1):
		var r: Dictionary = rings[i]
		r.life -= delta
		r.r += 150.0 * delta
		if r.life <= 0.0:
			rings.remove_at(i)
	player.invuln = maxf(0.0, player.invuln - delta)
	player.portal_cd = maxf(0.0, player.portal_cd - delta)
	player.cast_anim = maxf(0.0, player.cast_anim - delta)
	portals.blue.pulse += delta
	portals.orange.pulse += delta
	if portals.blue.active:
		portals.life -= delta
		if portals.life <= 0.0:
			_burst(portals.blue.pos, 14, BLUE, 70.0)
			_burst(portals.orange.pos, 14, ORANGE, 70.0)
			portals.blue.active = false
			portals.orange.active = false
			audio.sfx("portal_close")
	if input_lock <= 0.0:
		if Input.is_action_just_pressed("pause"):
			_show_pause()
			return
		_update_aim()
		if Input.is_action_just_pressed("portal_pair"):
			_place_pair(player.pos + Vector2(0, -16), aim_point)
		if Input.is_action_just_pressed("close_portals"):
			_close_portals()
		if Input.is_action_pressed("cast") or cast_held_mouse or cast_held_touch:
			_cast_magic()
	_update_player(delta)
	if state != "playing":
		return
	_update_enemies(delta)
	_update_projectiles(delta)
	_update_pickups(delta)
	_update_particles(delta)
	_check_gems_and_gate(delta)

func _update_aim() -> void:
	var center: Vector2 = player.pos + Vector2(0, -16)
	var pad := Vector2(
		Input.get_action_strength("aim_right") - Input.get_action_strength("aim_left"),
		Input.get_action_strength("aim_down") - Input.get_action_strength("aim_up"))
	if pad.length() > 0.35:
		aim_mode = "pad"
		aim_dir = pad.normalized()
		aim_point = center + aim_dir * 150.0
	elif aim_mode == "mouse":
		aim_point = get_global_mouse_position()
		if center.distance_to(aim_point) > 6.0:
			aim_dir = (aim_point - center).normalized()
	elif aim_mode == "keyboard":
		aim_dir = Vector2(player.face, -0.25).normalized()
		aim_point = center + aim_dir * 140.0
	if center.distance_to(aim_point) > PORTAL_RANGE:
		aim_point = center + (aim_point - center).normalized() * PORTAL_RANGE

func _update_player(delta: float) -> void:
	var axis := Input.get_axis("move_left", "move_right") + joy_x
	axis = clampf(axis, -1.0, 1.0)
	if absf(axis) < 0.12:
		axis = 0.0
	if axis != 0.0:
		player.face = 1 if axis > 0.0 else -1
		player.anim += delta * 9.0 * absf(axis)
	# Sem inercia: apertou, anda na hora; soltou, para na hora.
	# Excecoes: empurrao de dano e embalo de portal no ar.
	player.knock_t = maxf(0.0, player.knock_t - delta)
	if player.knock_t > 0.0:
		player.vel.x = move_toward(player.vel.x, 0.0, 900.0 * delta)
	elif player.grounded:
		player.vel.x = axis * 150.0
	elif axis != 0.0 and absf(player.vel.x) <= 155.0:
		player.vel.x = axis * 150.0
	elif axis != 0.0:
		var against := signf(player.vel.x) != signf(axis)
		player.vel.x = move_toward(player.vel.x, axis * 150.0, (1600.0 if against else 700.0) * delta)
	if player.grounded:
		player.coyote = 0.17
	else:
		player.coyote = maxf(0.0, player.coyote - delta)
	if jump_queued or Input.is_action_just_pressed("jump"):
		player.jump_buffer = 0.14
		jump_queued = false
	else:
		player.jump_buffer = maxf(0.0, player.jump_buffer - delta)
	if player.jump_buffer > 0.0 and player.coyote > 0.0:
		player.vel.y = -338.0
		player.grounded = false
		player.coyote = 0.0
		player.jump_buffer = 0.0
		audio.sfx("jump")
		player.squash = -0.22
		_burst(player.pos, 7, Color.html("#ccd9ff"), 55.0)
	var was_grounded: bool = player.grounded
	var fall_speed: float = player.vel.y
	_move_entity(player, delta, true)
	if not was_grounded and player.grounded and fall_speed > 190.0:
		player.squash = 0.26
		audio.sfx("land")
		_burst(player.pos, 10, Color.html("#aab4e8"), 70.0)
		shake = maxf(shake, 1.4)
	player.squash = move_toward(player.squash, 0.0, delta * 1.6)
	_check_portal_for(player, "player")
	if player.pos.y > 340.0:
		_damage_player(6.0, Vector2.ZERO)
		if state == "playing":
			player.pos = checkpoint
			player.vel = Vector2.ZERO
			_snap_camera()
			_show_message("A magia te trouxe de volta!")
	if room_index == 0:
		for cx in [360.0, 650.0, 900.0, 1100.0, 1360.0, 1510.0]:
			if player.pos.x > cx and checkpoint.x < cx:
				checkpoint = Vector2(cx + 10.0, 232)
	elif room_checkpoint != null and player.pos.x > room_checkpoint.x \
			and checkpoint.x < room_checkpoint.x:
		checkpoint = room_checkpoint

# ------------------------------------------------------- Fisica / colisao
func _entity_rect(e: Dictionary) -> Rect2:
	return Rect2(e.pos.x - e.size.x * 0.5, e.pos.y - e.size.y, e.size.x, e.size.y)

func _move_entity(e: Dictionary, delta: float, gravity: bool) -> float:
	# Retorna a velocidade vertical do impacto ao pousar (dano de queda).
	if gravity:
		e.vel.y = minf(e.vel.y + GRAVITY * delta, 540.0)
	var was_grounded: bool = e.grounded
	var fall_speed: float = e.vel.y
	e.pos.x += e.vel.x * delta
	for solid in solids:
		if _entity_rect(e).intersects(solid):
			if e.vel.x > 0.0:
				e.pos.x = solid.position.x - e.size.x * 0.5 - 0.1
			elif e.vel.x < 0.0:
				e.pos.x = solid.end.x + e.size.x * 0.5 + 0.1
			e.vel.x = 0.0
	e.pos.x = clampf(e.pos.x, 12.0, room_width - 20.0)
	e.pos.y += e.vel.y * delta
	e.grounded = false
	for solid in solids:
		if _entity_rect(e).intersects(solid):
			if e.vel.y >= 0.0 and e.pos.y - solid.position.y < 22.0:
				e.pos.y = solid.position.y
				e.vel.y = 0.0
				e.grounded = true
			elif e.vel.y < 0.0:
				e.pos.y = solid.end.y + e.size.y + 0.1
				e.vel.y = 0.0
	if e.grounded and not was_grounded:
		return fall_speed
	return 0.0

func _point_in_solid(p: Vector2, grow: float = 0.0) -> bool:
	for solid in solids:
		if solid.grow(grow).has_point(p):
			return true
	return false

# -------------------------------------------------------------- Portais
func _snap8(dir: Vector2) -> Vector2:
	if dir.length() < 0.01:
		return Vector2.RIGHT
	var step := PI / 4.0
	return Vector2.from_angle(roundf(dir.angle() / step) * step)

func _assist_point(p: Vector2, other: Variant) -> Vector2:
	# Portal fora de alcance e limitado; dentro de parede e empurrado
	# para o lugar valido mais proximo (nunca recusado).
	var center: Vector2 = player.pos + Vector2(0, -16)
	var target := Vector2(clampf(p.x, 16.0, room_width - 16.0), clampf(p.y, 24.0, 244.0))
	if center.distance_to(target) > PORTAL_RANGE:
		target = center + (target - center).normalized() * PORTAL_RANGE
	var ok := func(q: Vector2) -> bool:
		return not _point_in_solid(q, 7.0) and (other == null or q.distance_to(other) >= 34.0)
	if ok.call(target):
		return target
	for r in range(8, 89, 8):
		for i in range(16):
			var a := float(i) * PI / 8.0
			var q := Vector2(
				clampf(target.x + cos(a) * float(r), 16.0, room_width - 16.0),
				clampf(target.y + sin(a) * float(r), 24.0, 244.0))
			if ok.call(q):
				return q
	return Vector2(target.x, 24.0)

func _snap_target(p: Vector2) -> Vector2:
	# Ima leve (raio curto): ajuda a acertar o ponto util sem tirar
	# o portal de onde o dedo esta.
	var best := p
	var best_d := 30.0
	for g in gems:
		if not g.taken and p.distance_to(g.pos) < best_d:
			best_d = p.distance_to(g.pos)
			best = g.pos
	for e in enemies:
		if not e.dead:
			var c: Vector2 = e.pos + Vector2(0, -e.size.y * 0.5)
			if p.distance_to(c) < best_d:
				best_d = p.distance_to(c)
				best = c
	for solid in solids:
		if p.x > solid.position.x - 10.0 and p.x < solid.end.x + 10.0:
			var c := Vector2(p.x, solid.position.y - 20.0)
			if p.distance_to(c) < best_d:
				best_d = p.distance_to(c)
				best = c
	return best

func _portal_pair_points(start: Vector2, end: Vector2) -> Dictionary:
	var dir := _snap8(end - start)
	var blue := _assist_point(_snap_target(start), null)
	var orange_raw := _snap_target(end)
	if blue.distance_to(orange_raw) < 46.0:
		orange_raw = blue + dir * 46.0
	var orange := _assist_point(orange_raw, blue)
	return {"blue": blue, "orange": orange, "dir": dir}

func _place_pair(start: Vector2, end: Vector2) -> bool:
	var pts := _portal_pair_points(start, end)
	portals.blue.active = true
	portals.orange.active = true
	portals.life = assist_portal_life
	portals.verb_flags = {}
	portals.blue.pos = pts.blue
	portals.blue.dir = -pts.dir
	portals.orange.pos = pts.orange
	portals.orange.dir = pts.dir
	player.portal_inside = false
	for e in enemies:
		e.portal_inside = false
	audio.sfx("portal")
	_burst(pts.blue, 20, BLUE, 105.0)
	_burst(pts.orange, 20, ORANGE, 105.0)
	_ring(pts.blue, BLUE)
	_ring(pts.orange, ORANGE)
	shake = maxf(shake, 1.2)
	if tutorial_step == 0:
		tutorial_step = 1
	return true

func _close_portals() -> void:
	if portals.blue.active or portals.orange.active:
		portals.blue.active = false
		portals.orange.active = false
		audio.sfx("portal_close")
		_show_message("Portais fechados.", 1.2)

func _check_portal_for(e: Dictionary, who: String) -> bool:
	# Encostou, atravessou — andando, parado, caindo ou abrindo embaixo
	# de si. Protecao so contra pingue-pongue: depois de sair, so reentra
	# apos se afastar. Sem direcao de saida: sai continuando o movimento.
	if not (portals.blue.active and portals.orange.active):
		return false
	if who == "enemy" and e.kind == "boss":
		# O Guardiao e pesado demais: portal nao move ele (so os tiros dele).
		var c: Vector2 = e.pos + Vector2(0, -e.size.y * 0.5)
		if c.distance_to(portals.blue.pos) <= 30.0 or c.distance_to(portals.orange.pos) <= 30.0:
			_trick("boss_portal", "O Guardião é pesado demais para o portal!")
		return false
	var center: Vector2 = e.pos + Vector2(0, -e.size.y * 0.5) if e.has("size") else e.pos
	if bool(e.get("portal_inside", false)):
		if center.distance_to(portals.blue.pos) > 38.0 and center.distance_to(portals.orange.pos) > 38.0:
			e.portal_inside = false
		else:
			return false
	if float(e.get("portal_cd", 0.0)) > 0.0:
		return false
	for key in ["blue", "orange"]:
		var entry: Dictionary = portals[key]
		if center.distance_to(entry.pos) <= 25.0:
			var exit_portal: Dictionary = portals["orange" if key == "blue" else "blue"]
			var in_speed: float = e.vel.length()
			var move_dir: Vector2 = e.vel / in_speed if in_speed > 20.0 else Vector2(float(e.get("face", 1)), 0)
			# Sem empurrao inventado: sai com a velocidade que entrou
			# (parado sai parado). So projetil mantem minimo.
			var is_entity: bool = e.has("size")
			var speed := minf(in_speed, 420.0) if is_entity else clampf(in_speed, 150.0, 420.0)
			exit_portal.dir = move_dir
			var placed := Vector2.INF
			for d in ([0.0, 10.0, 20.0, 34.0] if is_entity else [30.0, 42.0, 56.0]):
				for side in [0.0, -1.0, 1.0]:
					var cand: Vector2 = exit_portal.pos + move_dir * d \
						+ Vector2(-move_dir.y, move_dir.x) * side * 18.0 \
						+ Vector2(0, e.size.y * 0.5 if e.has("size") else 0.0)
					if not e.has("size") or not _point_in_solid(cand + Vector2(0, -e.size.y * 0.5), 4.0):
						placed = cand
						break
				if placed != Vector2.INF:
					break
			e.pos = placed if placed != Vector2.INF else \
				exit_portal.pos + Vector2(0, e.size.y * 0.5 if e.has("size") else 0.0)
			e.portal_inside = true
			e.vel = Vector2.ZERO if is_entity and in_speed <= 20.0 else move_dir * speed
			e.portal_cd = 0.45
			if e.has("grounded"):
				e.grounded = false
			audio.sfx("portal")
			_burst(entry.pos, 10, BLUE if key == "blue" else ORANGE, 70.0)
			_burst(exit_portal.pos, 14, ORANGE if key == "blue" else BLUE, 90.0)
			if who == "player":
				_snap_camera()
				if tutorial_step == 1:
					tutorial_step = 2
				_trick("atravessar", "Você atravessou o portal!")
				if not portals.verb_flags.has("atravessar"):
					portals.verb_flags["atravessar"] = true
					_verb_action("atravessar", "ATRAVESSOU", player.pos, 20)
			elif who == "enemy":
				_trick("inimigo_portal", "O inimigo mudou de lugar/direção!")
				if not portals.verb_flags.has("virar"):
					portals.verb_flags["virar"] = true
					_verb_action("virar", "VIROU O INIMIGO", e.pos, 30)
			return true
	return false

func _add_score(n: int, pos: Variant, label: String = "+", verb: String = "") -> int:
	if combo_t <= 0.0:
		combo = 0
		combo_verbs.clear()
	combo += 1
	combo_t = 3.0
	room_max_combo = maxi(room_max_combo, combo)
	# Encadear verbos DIFERENTES multiplica mais que repetir o mesmo.
	if verb != "" and verb not in combo_verbs:
		combo_verbs.append(verb)
	var mult := 1.0 + minf(float(combo - 1), 10.0) * 0.15 \
		+ maxf(0.0, float(combo_verbs.size() - 1)) * 0.35
	var pts := int(roundf(float(n) * mult))
	score += pts
	if pos != null:
		floaters.append({
			"pos": pos, "text": label + str(pts), "life": 1.0,
			"color": Color.html("#ffe659") if combo >= 5 else Color.WHITE,
			"size": 17 if combo >= 5 else 13,
		})
	return pts

func _verb_action(id: String, label: String, pos: Variant, points: int = 25) -> void:
	_add_score(points, pos, label + " +", id)

func _ring(pos: Vector2, color: Color) -> void:
	rings.append({"pos": pos, "r": 8.0, "life": 0.4, "color": color})

func _trick(id: String, text: String) -> void:
	if not trick_flags.has(id):
		trick_flags[id] = true
		_show_message(text, 2.2)
		_add_score(25, player.pos, "TRUQUE +")
		_ring(player.pos, Color.html("#ffe659"))

# --------------------------------------------------------------- Magia
func _segment_blocked(a: Vector2, b: Vector2) -> bool:
	var steps := maxi(2, int(a.distance_to(b) / 10.0))
	for i in range(1, steps):
		if _point_in_solid(a.lerp(b, float(i) / float(steps)), 0.0):
			return true
	return false

func _cast_magic() -> void:
	# Mira automatica so com linha de visao e alcance limitado; alvo
	# escondido ou com escudo de portal: atira no azul, sai no laranja.
	if cast_cd > 0.0:
		return
	cast_cd = 0.27
	player.cast_anim = 0.22
	if tutorial_step == 2:
		tutorial_step = 3
	var center: Vector2 = player.pos + Vector2(0, -17)
	var target := Vector2.INF
	var target_shield := ""
	var best := 1e9
	for enemy in enemies:
		if enemy.dead or (enemy.kind == "boss" and not boss_started):
			continue
		var ec: Vector2 = enemy.pos + Vector2(0, -enemy.size.y * 0.5)
		if absf(ec.x - cam_x) > 270.0 or center.distance_to(ec) > 340.0:
			continue
		if _segment_blocked(center, ec) \
				and not (portals.blue.active and portals.orange.active):
			continue
		var score := center.distance_to(ec) - (70.0 if signf(ec.x - center.x) == float(player.face) else 0.0)
		if score < best:
			best = score
			target = ec
			target_shield = String(enemy.get("shield", ""))
	var dir := Vector2(float(player.face), -0.12)
	if target != Vector2.INF:
		dir = (target - center).normalized()
		if portals.blue.active and portals.orange.active \
				and (_segment_blocked(center, target) or target_shield == "portal") \
				and not _segment_blocked(center, portals.blue.pos):
			dir = (portals.blue.pos - center).normalized()
		player.face = 1 if target.x >= center.x else -1
	dir = dir.normalized()
	projectiles.append({
		"pos": center + dir * 14.0, "vel": dir * 360.0, "friendly": true,
		"damage": 30.0, "life": 0.95, "portal_cd": 0.0, "portal_inside": false,
		"redirected": false, "through_portal": false, "color": Color.html("#8ce6ff"),
	})
	audio.sfx("cast")
	_burst(center + dir * 16.0, 4, Color.html("#8ce6ff"), 45.0)

func _damage_enemy(enemy: Dictionary, amount: float, knockback: Vector2) -> void:
	if enemy.dead:
		return
	enemy.hp -= amount
	enemy.flash = 0.14
	enemy.active = true
	enemy.vel += knockback * (0.25 if enemy.kind == "boss" else 1.0)
	audio.sfx("hit")
	freeze = maxf(freeze, 0.035)
	_burst(enemy.pos + Vector2(0, -enemy.size.y * 0.5), 9, Color.html("#ffbf66"), 95.0)
	if enemy.hp <= 0.0:
		enemy.dead = true
		_add_score(300 if enemy.kind == "boss" else 100, enemy.pos)
		_ring(enemy.pos, Color.html("#d98cff"))
		freeze = maxf(freeze, 0.07)
		shake = maxf(shake, 2.6)
		audio.sfx("die")
		_burst(enemy.pos + Vector2(0, -14), 30, Color.html("#d98cff"), 140.0)
		if enemy.kind == "boss":
			boss_defeated = true
			_show_message("Guardião derrotado! O portão pode abrir.", 3.4)
			audio.sfx("gate")
		elif randf() < 0.7:
			pickups.append({"pos": enemy.pos + Vector2(0, -18),
				"vel": Vector2(randf_range(-35, 35), -130),
				"kind": "heart", "life": 9.0, "portal_cd": 0.0, "portal_inside": false})

func _damage_player(amount: float, knockback: Vector2) -> void:
	if state != "playing" or player.invuln > 0.0:
		return
	player.hp -= amount
	player.invuln = 1.6
	player.knock_t = 0.18
	player.vel += knockback
	audio.sfx("hurt")
	flash_a = 0.34
	flash_color = Color.html("#ff2a44")
	combo = 0
	combo_verbs.clear()
	shake = maxf(shake, 3.6)
	freeze = maxf(freeze, 0.045)
	_burst(player.pos + Vector2(0, -15), 12, Color.html("#ff7380"), 100.0)
	if player.hp <= 0.0:
		_die_and_respawn()

func _die_and_respawn() -> void:
	# Respawn instantaneo no checkpoint da sala, mundo continua.
	room_deaths += 1
	freeze = 0.0
	flash_a = 0.18
	player.hp = player.max_hp
	player.pos = checkpoint
	player.vel = Vector2.ZERO
	player.invuln = 1.6
	player.knock_t = 0.0
	portals.blue.active = false
	portals.orange.active = false
	projectiles.clear()
	drag = {}
	Engine.time_scale = 1.0
	combo = 0
	combo_t = 0.0
	combo_verbs.clear()
	_snap_camera()
	audio.sfx("die")
	if room_deaths == 3 or room_deaths >= 5:
		hint_can_skip = room_deaths >= 5
		_show_hint()
	else:
		_show_message("De volta! Mortes na sala: %d" % room_deaths, 1.4)

func _skip_room() -> void:
	if _best_rank(room_index) == "":
		save.set_value("ranks", "rank_%d" % room_index, "")
		save.set_value("ranks", "skipped_%d" % room_index, true)
	if room_index >= ROOMS.size():
		_show_end(true)
	else:
		_load_room(room_index + 1)
		_resume_game()
		_show_message("Sala pulada — volte pela pausa quando quiser.", 2.6)

func _apply_fall_damage(enemy: Dictionary, impact_speed: float) -> void:
	if impact_speed > 335.0 and not enemy.dead:
		enemy.stun = 1.15
		_trick("queda", "Queda pelo portal! Dano e atordoamento!")
		if not enemy.verb_fall:
			enemy.verb_fall = true
			_verb_action("derrubar", "DERRUBOU", enemy.pos, 40)
		_damage_enemy(enemy, (impact_speed - 280.0) * 0.22, Vector2(0, -40))
		_burst(enemy.pos, 14, Color.html("#ffd973"), 90.0)
		shake = maxf(shake, 2.2)

func _enemy_shoot(enemy: Dictionary, target: Vector2) -> void:
	var from: Vector2 = enemy.pos + Vector2(enemy.face * 12.0, -enemy.size.y * 0.65)
	var base_dir := (target - from).normalized()
	var angles := [0.0]
	if enemy.kind == "boss":
		angles = [-0.22, 0.0, 0.22] if enemy.hp >= enemy.max_hp * 0.45 else [-0.42, -0.21, 0.0, 0.21, 0.42]
	for a in angles:
		projectiles.append({
			"pos": from, "vel": base_dir.rotated(a) * 165.0, "friendly": false,
			"damage": 10.0 if enemy.kind == "boss" else 8.0, "life": 3.2,
			"portal_cd": 0.0, "portal_inside": false,
			"redirected": false, "through_portal": false, "color": Color.html("#ff738c"),
		})
	audio.sfx("cast")

# ------------------------------------------------------------- Inimigos
func _stop_at_edge(enemy: Dictionary) -> void:
	# Inimigo de chao nao anda para fora da plataforma nem cai no buraco.
	if not enemy.grounded or enemy.vel.x == 0.0:
		return
	var ahead := Vector2(enemy.pos.x + signf(enemy.vel.x) * (enemy.size.x * 0.5 + 7.0),
		enemy.pos.y + 7.0)
	for solid in solids:
		if solid.has_point(ahead):
			return
	enemy.vel.x = 0.0

func _update_enemies(delta: float) -> void:
	var pc: Vector2 = player.pos + Vector2(0, -15)
	for enemy in enemies:
		if enemy.dead:
			continue
		enemy.flash = maxf(0.0, enemy.flash - delta)
		enemy.portal_cd = maxf(0.0, enemy.portal_cd - delta)
		enemy.attack_cd = maxf(0.0, enemy.attack_cd - delta)
		enemy.stun = maxf(0.0, enemy.stun - delta)
		var ec: Vector2 = enemy.pos + Vector2(0, -enemy.size.y * 0.5)
		if not enemy.active and pc.distance_to(ec) < 300.0:
			enemy.active = true
		if not enemy.active:
			continue
		if enemy.kind == "boss" and not boss_started:
			continue
		var to_player := pc - ec
		enemy.face = 1 if to_player.x >= 0.0 else -1
		if enemy.stun > 0.0:
			if enemy.kind != "bat":
				_apply_fall_damage(enemy, _move_entity(enemy, delta, true))
			_check_portal_for(enemy, "enemy")
			continue
		if enemy.kind == "bat":
			enemy.phase += delta * 6.0
			var target := pc + Vector2(0, -34.0 + sin(enemy.phase) * 10.0)
			var desired: Vector2 = (target - ec).normalized() * enemy.speed
			enemy.vel = enemy.vel.lerp(desired, clampf(delta * 3.0, 0.0, 1.0))
			enemy.pos += enemy.vel * delta
			if ec.distance_to(pc) < 24.0 and enemy.attack_cd <= 0.0:
				enemy.attack_cd = 1.4
				_damage_player(7.0, Vector2(enemy.face * 150.0, -60.0))
		elif enemy.kind in ["cultist", "boss"]:
			var keep := 150.0 if enemy.kind == "cultist" else 190.0
			if absf(to_player.x) > keep + 26.0:
				enemy.vel.x = signf(to_player.x) * enemy.speed
			elif absf(to_player.x) < keep - 34.0:
				enemy.vel.x = -signf(to_player.x) * enemy.speed * 0.7
			else:
				enemy.vel.x = move_toward(enemy.vel.x, 0.0, 500.0 * delta)
			_stop_at_edge(enemy)
			_apply_fall_damage(enemy, _move_entity(enemy, delta, true))
			if enemy.attack_cd <= 0.0 and absf(to_player.x) < 340.0:
				enemy.attack_cd = 2.7 if enemy.kind == "cultist" else (2.0 if enemy.hp < enemy.max_hp * 0.45 else 2.6)
				_enemy_shoot(enemy, pc)
		else: # goblin
			if absf(to_player.x) > 24.0:
				enemy.vel.x = signf(to_player.x) * enemy.speed
			else:
				enemy.vel.x = 0.0
				if enemy.attack_cd <= 0.0 and absf(to_player.y) < 30.0:
					enemy.attack_cd = 1.3
					_damage_player(8.0, Vector2(enemy.face * 180.0, -70.0))
			_stop_at_edge(enemy)
			_apply_fall_damage(enemy, _move_entity(enemy, delta, true))
		_check_portal_for(enemy, "enemy")
		if enemy.pos.y > 360.0 and not enemy.dead:
			# Caiu no fosso (portal/empurrao): morre na queda.
			_trick("queda", "Caiu no fosso!")
			if not enemy.verb_fall:
				enemy.verb_fall = true
				_verb_action("derrubar", "DERRUBOU NO FOSSO", player.pos, 40)
			_damage_enemy(enemy, 9999.0, Vector2.ZERO)

func _update_projectiles(delta: float) -> void:
	for i in range(projectiles.size() - 1, -1, -1):
		var p: Dictionary = projectiles[i]
		p.life -= delta
		p.portal_cd = maxf(0.0, p.portal_cd - delta)
		p.pos += p.vel * delta
		var was_friendly: bool = p.friendly
		if _check_portal_for(p, "projectile"):
			p.through_portal = true
			if not was_friendly and not p.redirected:
				p.redirected = true
				_trick("devolver", "Você devolveu o tiro pelo portal!")
				if not portals.verb_flags.has("devolver"):
					portals.verb_flags["devolver"] = true
					_verb_action("devolver", "DEVOLVEU O TIRO", player.pos, 40)
			elif was_friendly:
				_trick("atirar_portal", "Magia através do portal!")
				if not portals.verb_flags.has("atirar"):
					portals.verb_flags["atirar"] = true
					_verb_action("atirar", "ATIROU ATRAVÉS", player.pos, 30)
		var remove: bool = p.life <= 0.0
		if not remove and _point_in_solid(p.pos, -1.0):
			_burst(p.pos, 7, p.color, 60.0)
			remove = true
		if not remove and (p.friendly or p.redirected):
			for enemy in enemies:
				if enemy.dead:
					continue
				var ec: Vector2 = enemy.pos + Vector2(0, -enemy.size.y * 0.5)
				if p.pos.distance_to(ec) < 17.0 + enemy.size.x * 0.3 \
						and not _segment_blocked(p.pos, ec):
					var shield := String(enemy.get("shield", ""))
					var shield_ok: bool = shield == "" \
						or (shield == "portal" and (p.through_portal or p.redirected)) \
						or (shield == "redirected" and p.redirected)
					if shield_ok:
						_damage_enemy(enemy, p.damage, p.vel.normalized() * 150.0)
					else:
						_burst(p.pos, 10, Color.html("#73ffe0"), 80.0)
						audio.sfx("hit")
						_show_message("Escudo arcano! Derrube ele pelo portal!" if shield == "fall"
							else "Escudo arcano! Só o tiro dele fere ele!" if shield == "redirected"
							else "Escudo arcano! Atire através do portal!", 1.8)
					remove = true
					break
		if not remove and not p.friendly and not p.redirected:
			var pc: Vector2 = player.pos + Vector2(0, -15)
			if p.pos.distance_to(pc) < 15.0:
				_damage_player(p.damage, p.vel.normalized() * 170.0)
				remove = true
		if remove:
			projectiles.remove_at(i)

func _update_pickups(delta: float) -> void:
	var pc: Vector2 = player.pos + Vector2(0, -15)
	for i in range(pickups.size() - 1, -1, -1):
		var p: Dictionary = pickups[i]
		p.life -= delta
		if not p.get("still", false):
			p.vel.y += 420.0 * delta
		p.pos += p.vel * delta
		if _check_portal_for(p, "pickup"):
			p.rescued = true
		if p.pos.distance_to(pc) < 22.0:
			player.hp = minf(player.max_hp, player.hp + 35.0)
			_show_message("+35 de vida", 1.2)
			if p.get("rescued", false):
				_verb_action("resgatar", "RESGATOU", player.pos, 30)
			audio.sfx("gem")
			pickups.remove_at(i)
		elif p.life <= 0.0:
			pickups.remove_at(i)

func _check_gems_and_gate(delta: float) -> void:
	var pc: Vector2 = player.pos + Vector2(0, -15)
	for g in gems:
		if g.taken:
			continue
		var d: float = pc.distance_to(g.pos)
		if d < 78.0 and d > 1.0: # ima de gemas
			g.pos += (pc - g.pos) / d * 210.0 * delta
		if pc.distance_to(g.pos) < 26.0:
			g.taken = true
			gems_collected += 1
			_add_score(50, g.pos)
			_ring(g.pos, Color.html("#73ffe0"))
			audio.sfx("gem")
			_burst(g.pos, 20, Color.html("#73ffe0"), 110.0)
			_show_message("Gema bônus! Total: %d" % gems_collected, 1.6)
	if pc.distance_to(gate_pos + Vector2(0, -34)) < 34.0:
		if _gate_unlocked():
			_finish_room()
		elif message_time <= 0.0:
			_show_message("Derrote o Guardião para abrir!" if room_guard == "boss"
				else "O guardião da sala protege a saída!", 1.8)

func _finish_room() -> void:
	var par: float = ROOM_PAR[room_index]
	var room_gems := gems_collected - room_gems_start
	var gem_ratio := float(room_gems) / float(room_gems_total) if room_gems_total > 0 else 1.0
	var time_pts := 40 if room_time <= par else 30 if room_time <= par * 1.5 \
		else 20 if room_time <= par * 2.25 else 10
	var gem_pts := int(roundf(gem_ratio * 30.0))
	var death_pts := 20 if room_deaths == 0 else 14 if room_deaths == 1 \
		else 8 if room_deaths == 2 else 3
	var combo_pts := 10 if room_max_combo >= 8 else 7 if room_max_combo >= 5 \
		else 4 if room_max_combo >= 3 else 2 if room_max_combo >= 2 else 0
	var total := time_pts + gem_pts + death_pts + combo_pts
	var rank := "S" if total >= 90 else "A" if total >= 75 else "B" if total >= 60 else "C"
	var missing: Array = []
	if time_pts < 40:
		missing.append("tempo ≤%s (+%d)" % [_format_time(par), 40 - time_pts])
	if gem_pts < 30:
		missing.append("gemas %d/%d (+%d)" % [room_gems, room_gems_total, 30 - gem_pts])
	if death_pts < 20:
		missing.append("sem morrer (+%d)" % (20 - death_pts))
	if combo_pts < 10:
		missing.append("combo x8 (+%d)" % (10 - combo_pts))
	last_rank = {"rank": rank, "total": total, "time": room_time, "par": par,
		"deaths": room_deaths, "gems": room_gems, "gems_total": room_gems_total,
		"max_combo": room_max_combo, "missing": missing.slice(0, 3)}
	if total > int(save.get_value("ranks", "score_%d" % room_index, 0)):
		save.set_value("ranks", "rank_%d" % room_index, rank)
		save.set_value("ranks", "score_%d" % room_index, total)
	pending_next_room = room_index + 1
	audio.sfx("gate")
	_show_room_clear()

func _continue_room_clear() -> void:
	if pending_next_room > ROOMS.size():
		_show_end(true)
	else:
		_load_room(pending_next_room)
		_resume_game()

func _burst(at: Vector2, count: int, color: Color, speed: float) -> void:
	for i in range(count):
		var angle := randf() * TAU
		particles.append({"pos": at,
			"vel": Vector2.from_angle(angle) * randf_range(speed * 0.25, speed),
			"life": randf_range(0.22, 0.62), "color": color,
			"size": randf_range(1.5, 3.2)})
	while particles.size() > 140:
		particles.pop_front()

func _update_particles(delta: float) -> void:
	for i in range(particles.size() - 1, -1, -1):
		var p: Dictionary = particles[i]
		p.life -= delta
		p.vel.y += 190.0 * delta
		p.pos += p.vel * delta
		if p.life <= 0.0:
			particles.remove_at(i)

# ---------------------------------------------------------------- Camera
# Sidescroller classico: zona morta central de 72px, lookahead suave pela
# velocidade + lado que encara, vertical calma, corte seco ao atravessar
# portal/renascer, enquadra mago + Guardiao no chefao.
func _snap_camera() -> void:
	cam_look = float(player.face) * 40.0
	cam_x = clampf(player.pos.x + cam_look, minf(240.0, room_width * 0.5), maxf(room_width - 240.0, room_width * 0.5))
	cam_y = clampf((player.pos.y - 232.0) * 0.35, -20.0, 8.0)

func _update_camera(delta: float) -> void:
	var look_target := clampf(player.vel.x * 0.42, -72.0, 72.0) + float(player.face) * 22.0
	cam_look = lerpf(cam_look, look_target, 1.0 - exp(-delta * 2.6))
	var focus: float = player.pos.x + cam_look
	if room_guard == "boss" and boss_started and not boss_defeated:
		for e in enemies:
			if e.kind == "boss" and not e.dead:
				focus = lerpf(player.pos.x, e.pos.x, 0.32)
	var target := cam_x
	if focus > cam_x + 36.0:
		target = focus - 36.0
	elif focus < cam_x - 36.0:
		target = focus + 36.0
	target = clampf(target, minf(240.0, room_width * 0.5), maxf(room_width - 240.0, room_width * 0.5))
	if absf(target - cam_x) > 230.0:
		cam_x = target # teleporte: corte seco
	else:
		cam_x = lerpf(cam_x, target, 1.0 - exp(-delta * 4.2))
	var y_target := clampf((player.pos.y - 232.0) * 0.35, -20.0, 8.0)
	if not player.grounded and player.vel.y > 260.0:
		y_target = 14.0
	cam_y = lerpf(cam_y, y_target, 1.0 - exp(-delta * 2.2))
	shake = maxf(0.0, shake - delta * 9.0)
	var offset := Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0.05 else Vector2.ZERO
	camera.position = Vector2(cam_x, 135.0 + cam_y) + offset

func _update_hud() -> void:
	hp_bar.size.x = 120.0 * clampf(player.hp / player.max_hp, 0.0, 1.0)
	var br := _best_rank(room_index)
	hud_label.text = "%s%s  💎 %d  Pontos %d" % [room_name,
		" ★" + br if br != "" else "", gems_collected, score]
	hud_label.visible = state not in ["title", "help"]
	hp_bar.visible = hud_label.visible
	message_label.text = message if message_time > 0.0 and tutorial_step >= 3 else ""
	var show_tutorial := state == "playing" and tutorial_step < 3
	tutorial_panel.visible = show_tutorial
	tutorial_label.visible = show_tutorial
	if show_tutorial:
		var msgs := ["ARRASTE para criar os portais", "Entre no portal AZUL",
			"Toque MAGIA para atacar" if touch_ui_wanted else "Aperte F para atacar"]
		tutorial_label.text = msgs[tutorial_step]
	var show_combo := combo >= 2 and state == "playing"
	combo_label.visible = show_combo
	combo_bar.visible = show_combo
	if show_combo:
		combo_label.text = "COMBO x%d · %d verbos" % [combo, combo_verbs.size()]
		combo_bar.size.x = 70.0 * (combo_t / 3.0)
		combo_bar.position.x = 468.0 - combo_bar.size.x
	flash_rect.color = Color(flash_color, flash_a)

# -------------------------------------------------------------- Desenho
func _draw() -> void:
	var cam_left := cam_x - VIEW.x * 0.5
	_draw_background(cam_left)
	_draw_signs()
	_draw_warns()
	_draw_gate()
	for solid in solids:
		_draw_solid(solid)
	for g in gems:
		if not g.taken:
			var bob := sin(elapsed * 4.0 + g.phase) * 3.0
			draw_circle(g.pos + Vector2(0, bob), 13.0, Color(0.4, 1.0, 0.85, 0.13))
			_draw_sprite("gem", g.pos + Vector2(0, bob), 1, 1.0)
	for p in pickups:
		_draw_sprite("heart", p.pos, 1, 1.0)
	if portals.blue.active:
		_draw_portal_at(portals.blue.pos, BLUE, portals.blue.pulse, 1.0)
	if portals.orange.active:
		_draw_portal_at(portals.orange.pos, ORANGE, portals.orange.pulse, 1.0)
	for enemy in enemies:
		if not enemy.dead:
			_draw_enemy(enemy)
	_draw_player()
	for p in projectiles:
		draw_circle(p.pos, 7.0, Color(p.color, 0.28))
		draw_circle(p.pos, 4.0, p.color)
		draw_circle(p.pos, 2.0, Color.WHITE)
	for p in particles:
		draw_rect(Rect2(p.pos, Vector2(p.size, p.size)),
			Color(p.color, clampf(p.life * 2.2, 0.0, 1.0)))
	for r in rings:
		draw_arc(r.pos, r.r, 0, TAU, 36, Color(r.color, clampf(r.life * 2.2, 0.0, 1.0)), 3.0)
	var font := ThemeDB.fallback_font
	for f in floaters:
		var w := font.get_string_size(f.text, HORIZONTAL_ALIGNMENT_LEFT, -1, f.size).x
		draw_string(font, f.pos + Vector2(-w * 0.5 + 1, 1), f.text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, f.size, Color(0, 0, 0, 0.65))
		draw_string(font, f.pos + Vector2(-w * 0.5, 0), f.text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, f.size, f.color)
	if state == "playing":
		_draw_drag_preview()

func _draw_background(cam_left: float) -> void:
	# Torre de castelo: arcada ritmada de arcos grandes, pilares com
	# tocha entre eles, estandartes pendurados no topo (parallax 0,62).
	var f := 0.62
	var wall_tex: Texture2D = scene_sprites.wall
	var start_x := floorf((cam_left * f) / 96.0) * 96.0
	var wx := start_x
	while wx < cam_left * f + VIEW.x + 192.0:
		var x := roundf(cam_left + (wx - cam_left * f))
		var y := -96.0 + cam_y
		while y < VIEW.y + cam_y:
			draw_texture(wall_tex, Vector2(x, y))
			y += 96.0
		wx += 96.0
	draw_rect(Rect2(cam_left - 12, cam_y - 40, VIEW.x + 24, VIEW.y + 90),
		Color(8.0 / 255.0, 12.0 / 255.0, 28.0 / 255.0, 0.66))
	# Faixa escura do teto.
	draw_rect(Rect2(cam_left - 12, cam_y - 40, VIEW.x + 24, 52), Color.html("#141830"))
	draw_rect(Rect2(cam_left - 12, cam_y + 10, VIEW.x + 24, 4), Color.html("#262a42"))
	var seg := 176.0
	for i in range(5):
		var seg_wx := floorf((cam_left * f) / seg) * seg + float(i) * seg
		var x := roundf(cam_left + (seg_wx - cam_left * f))
		var seg_idx := int(roundf(seg_wx / seg))
		var is_gate := ((seg_idx % 2) + 2) % 2 == 1
		var arch_tex: Texture2D = scene_sprites.arch_gate if is_gate else scene_sprites.arch_window
		draw_texture_rect(arch_tex, Rect2(x + 22, cam_y + 22, 132, 195), false)
		if not is_gate and ((seg_idx % 4) + 4) % 4 == 0:
			# Lua minguante numa janela so.
			draw_circle(Vector2(x + 118, cam_y + 58), 10.0, Color.html("#f5edd0"))
			draw_circle(Vector2(x + 124, cam_y + 54), 9.0, Color.html("#1d2a5e"))
		# Pilar entre arcos, com capitel, base, estandarte e tocha.
		draw_rect(Rect2(x - 4, cam_y + 14, 30, 222), Color.html("#3e4262"))
		draw_rect(Rect2(x - 4, cam_y + 14, 8, 222), Color.html("#565b7e"))
		draw_rect(Rect2(x + 18, cam_y + 14, 8, 222), Color.html("#262a42"))
		draw_rect(Rect2(x - 9, cam_y + 14, 40, 13), Color.html("#565b7e"))
		draw_rect(Rect2(x - 9, cam_y + 204, 40, 13), Color.html("#565b7e"))
		draw_rect(Rect2(x - 9, cam_y + 25, 40, 3), Color.html("#262a42"))
		draw_rect(Rect2(x - 9, cam_y + 215, 40, 3), Color.html("#262a42"))
		draw_texture_rect(scene_sprites.banner, Rect2(x + 2, cam_y + 12, 27, 66), false)
		var tx := x + 11.0
		var ty := cam_y + 108.0
		var flick := sin(elapsed * 11.0 + seg_wx) * 1.6
		for glow_r in [48.0, 32.0, 18.0]:
			draw_circle(Vector2(tx, ty), glow_r, Color(1.0, 0.67, 0.24, 0.10))
		draw_rect(Rect2(tx - 3, ty + 5, 6, 17), Color.html("#2a2e3e"))
		draw_set_transform(Vector2(tx + flick * 0.4, ty - 4), 0.0, Vector2(0.55, 1.0 + flick * 0.1))
		draw_circle(Vector2.ZERO, 10.0, Color.html("#ff8a29"))
		draw_set_transform(Vector2(tx + flick * 0.4, ty - 1), 0.0, Vector2(0.5, 1.0))
		draw_circle(Vector2.ZERO, 5.5, Color.html("#ffe98a"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_signs() -> void:
	var font := ThemeDB.fallback_font
	for sign in signs:
		var pos: Vector2 = sign[0]
		if absf(pos.x - cam_x) > 330.0:
			continue
		draw_rect(Rect2(pos.x - 3, pos.y, 6, 34), Color.html("#5c381f"))
		var text := String(sign[1])
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 12.0
		var board := Rect2(pos.x - w * 0.5, pos.y - 17, w, 17)
		draw_rect(board, Color.html("#333856"))
		draw_rect(board, Color.html("#8a8fb0"), false, 1.5)
		draw_string(font, Vector2(board.position.x + 6, pos.y - 5), text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.html("#fff0c7"))

func _draw_warns() -> void:
	# Seta ambar na borda de todo fosso: aviso antes de cair.
	for w in warns:
		var x := float(w[0])
		var y := float(w[1])
		if absf(x - cam_x) > 300.0:
			continue
		for i in range(3):
			var xx := x - 26.0 + float(i) * 14.0
			draw_colored_polygon(PackedVector2Array([
				Vector2(xx, y - 16), Vector2(xx + 9, y - 8),
				Vector2(xx, y), Vector2(xx + 4, y - 8)]), Color.html("#e8a558"))

func _draw_solid(solid: Rect2) -> void:
	if solid.end.x < cam_x - 270.0 or solid.position.x > cam_x + 270.0:
		return
	var floor_tex: Texture2D = scene_sprites.floor
	if solid.size.y > 30.0:
		# Lajes claras recortadas exatas na borda (buraco e buraco).
		var x := floorf(solid.position.x / 72.0) * 72.0
		while x < solid.end.x:
			var y := solid.position.y
			while y < solid.end.y:
				var dest := Rect2(Vector2(x, y), Vector2(72, 24)).intersection(solid)
				if dest.size.x > 0.0 and dest.size.y > 0.0:
					var src := Rect2(dest.position - Vector2(x, y), dest.size)
					draw_texture_rect_region(floor_tex, dest, src)
				y += 24.0
			x += 72.0
		draw_rect(Rect2(solid.position, Vector2(solid.size.x, 2)), Color.html("#c8cde4"))
		draw_rect(Rect2(solid.position, Vector2(2, solid.size.y)), Color.html("#262a42"))
		draw_rect(Rect2(solid.end.x - 2, solid.position.y, 2, solid.size.y), Color.html("#262a42"))
	else:
		var x := solid.position.x
		while x < solid.end.x:
			var wdt := minf(72.0, solid.end.x - x)
			draw_texture_rect_region(floor_tex,
				Rect2(x, solid.position.y - 4, wdt, 24), Rect2(0, 0, wdt, 24))
			x += 72.0
		draw_rect(Rect2(solid.position.x + 6, solid.position.y + 14, 6, 10), Color.html("#333856"))
		draw_rect(Rect2(solid.end.x - 12, solid.position.y + 14, 6, 10), Color.html("#333856"))

func _draw_gate() -> void:
	var base := gate_pos
	var unlocked := _gate_unlocked()
	var color := Color.html("#73ffe0") if unlocked else Color.html("#737a9e")
	draw_rect(Rect2(base.x - 30, base.y - 78, 10, 78), Color.html("#3e4262"))
	draw_rect(Rect2(base.x + 20, base.y - 78, 10, 78), Color.html("#3e4262"))
	draw_rect(Rect2(base.x - 34, base.y - 88, 68, 12), Color.html("#565b7e"))
	draw_rect(Rect2(base.x - 34, base.y - 78, 18, 8), Color.html("#565b7e"))
	draw_rect(Rect2(base.x + 16, base.y - 78, 18, 8), Color.html("#565b7e"))
	for i in range(3):
		var r := 17.0 + float(i) * 6.0 + sin(elapsed * 4.0 + float(i)) * 1.6
		draw_arc(base + Vector2(0, -38), r, 0, TAU, 36, Color(color, 0.85 - float(i) * 0.2), 3.0)
	_draw_sprite("gem", base + Vector2(0, -96), 1, 1.1)

func _draw_portal_at(pos: Vector2, color: Color, pulse_t: float, alpha: float) -> void:
	# Portal limpo oval concentrico 26x52, sem espiral, respirando.
	var tex: Texture2D = scene_sprites.portal_orange if color == ORANGE else scene_sprites.portal_blue
	var breathe := roundf(sin(pulse_t * 6.0) * 1.5)
	draw_texture_rect(tex,
		Rect2(roundf(pos.x) - 13, roundf(pos.y) - 26 - breathe, 26, 52 + breathe * 2),
		false, Color(1, 1, 1, alpha))
	for i in range(6):
		var a := pulse_t * 5.0 + float(i) * TAU / 6.0
		var rr := 14.0 + sin(pulse_t * 7.0 + float(i) * 2.4) * 3.0
		var spark := Color.WHITE if i % 3 == 0 else color
		spark.a = alpha * (0.4 + 0.6 * absf(sin(pulse_t * 8.0 + float(i))))
		draw_rect(Rect2(pos + Vector2(cos(a) * rr * 0.6 - 1.5, sin(a) * rr * 1.5 - 1.5),
			Vector2(3, 3)), spark)

func _draw_sprite(sprite_name: String, center: Vector2, face: int,
		scale_factor: float, modulate: Color = Color.WHITE, scale_y: float = 1.0) -> void:
	var tex: Texture2D = sprites[sprite_name]
	draw_set_transform(center.round(), 0.0,
		Vector2(float(face) * scale_factor, scale_factor * scale_y))
	draw_texture(tex, -tex.get_size() * 0.5, modulate)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_player() -> void:
	if state == "gameover":
		return
	if player.invuln > 0.0 and int(elapsed * 14.0) % 2 == 0 and state == "playing":
		return
	var sprite_name := "mage_idle"
	if player.cast_anim > 0.0:
		sprite_name = "mage_cast"
	elif not player.grounded or absf(player.vel.x) > 24.0:
		sprite_name = "mage_run" if int(player.anim) % 2 == 0 else "mage_idle"
	var sq: float = player.squash
	var center: Vector2 = player.pos + Vector2(0, -14 + sq * 16.0)
	_draw_sprite(sprite_name, center, player.face, 1.5 * (1.0 + sq * 0.7),
		Color.WHITE, 1.0 - sq)
	draw_circle(center + Vector2(player.face * 15.0, -13), 5.0,
		Color(0.45, 0.95, 1.0, 0.35))

func _draw_enemy(enemy: Dictionary) -> void:
	var center: Vector2 = enemy.pos + Vector2(0, -enemy.size.y * 0.5)
	var sprite_name := "goblin"
	var scale_factor := 1.45
	if enemy.kind == "bat":
		sprite_name = "bat"
		scale_factor = 1.25
		center.y += sin(enemy.phase * 1.7) * 2.0
	elif enemy.kind == "cultist":
		sprite_name = "cultist"
	elif enemy.kind == "boss":
		sprite_name = "cultist"
		scale_factor = 2.5
	var modulate := Color(2.2, 2.2, 2.2) if enemy.flash > 0.0 else Color.WHITE
	_draw_sprite(sprite_name, center, enemy.face, scale_factor, modulate)
	if enemy.kind == "boss": # coroa de gemas do Guardiao
		var cy := center.y - 34.0
		draw_rect(Rect2(center.x - 13, cy, 26, 5), Color.html("#fac740"))
		for i in range(-1, 2):
			draw_colored_polygon(PackedVector2Array([
				Vector2(center.x + i * 10 - 4, cy), Vector2(center.x + i * 10, cy - 9),
				Vector2(center.x + i * 10 + 4, cy)]), Color.html("#fac740"))
		_draw_sprite("gem", Vector2(center.x, cy - 13), 1, 0.8)
	if enemy.active and enemy.hp < enemy.max_hp:
		var w := 64.0 if enemy.kind == "boss" else 34.0
		var bar_pos := Vector2(center.x - w * 0.5, enemy.pos.y - enemy.size.y - 12.0)
		draw_rect(Rect2(bar_pos, Vector2(w, 5)), Color(0, 0, 0, 0.65))
		draw_rect(Rect2(bar_pos + Vector2(1, 1),
			Vector2((w - 2) * clampf(enemy.hp / enemy.max_hp, 0.0, 1.0), 3)),
			Color.html("#f25973"))
	if String(enemy.get("shield", "")) != "":
		draw_arc(center, enemy.size.y * 0.85 + sin(elapsed * 5.0) * 2.0, 0, TAU, 36,
			Color(0.45, 1.0, 0.88, 0.8), 2.0)
	if enemy.stun > 0.0:
		var font := ThemeDB.fallback_font
		draw_string(font, center + Vector2(-8, -enemy.size.y * 0.5 - 8), "* *",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.html("#ffe666"))

func _draw_dashed_circle(center: Vector2, radius: float, color: Color) -> void:
	for i in range(48):
		if i % 2 == 0:
			draw_arc(center, radius, float(i) * TAU / 48.0,
				float(i + 1) * TAU / 48.0, 4, color, 1.5)

func _draw_dashed_line(a: Vector2, b: Vector2, color: Color) -> void:
	var steps := int(a.distance_to(b) / 12.0)
	for i in range(steps + 1):
		if i % 2 == 0:
			var p0 := a.lerp(b, float(i) / float(maxi(steps, 1)))
			var p1 := a.lerp(b, float(i + 1) / float(maxi(steps, 1)))
			draw_line(p0, p1, color, 2.0)

func _draw_drag_preview() -> void:
	if not drag.is_empty():
		var blue_pos: Vector2
		var orange_pos: Vector2
		if drag.mode != "pair":
			var other: Vector2 = portals.orange.pos if drag.mode == "blue" else portals.blue.pos
			var moved := _assist_point(_snap_target(drag.current), other)
			blue_pos = moved if drag.mode == "blue" else portals.blue.pos
			orange_pos = moved if drag.mode == "orange" else portals.orange.pos
		else:
			var pts := _portal_pair_points(drag.start, drag.current)
			blue_pos = pts.blue
			orange_pos = pts.orange
		# Anel ao redor do dedo: destino visivel mesmo com o dedo em cima.
		draw_arc(drag.current, 30.0, 0, TAU, 40, Color(1, 1, 1, 0.85), 2.5)
		# Anel de alcance ao redor do mago.
		_draw_dashed_circle(player.pos + Vector2(0, -16), PORTAL_RANGE,
			Color(0.35, 0.78, 1.0, 0.28))
		_draw_dashed_line(blue_pos, orange_pos, Color(1, 1, 1, 0.75))
		_draw_portal_at(blue_pos, BLUE, elapsed, 0.75)
		_draw_portal_at(orange_pos, ORANGE, elapsed, 0.9)
		return
	if tutorial_step == 0:
		# Dedo animado ensinando o arrasto, perto do mago.
		var t := fposmod(elapsed, 1.6) / 1.6
		var p0: Vector2 = player.pos + Vector2(34, -62)
		var p1 := p0 + Vector2(92, -44)
		_draw_dashed_line(p0, p1, Color(1, 1, 1, 0.8))
		_draw_portal_at(p0, BLUE, elapsed, 0.55)
		_draw_portal_at(p1, ORANGE, elapsed, 0.55)
		var hand := p0.lerp(p1, t)
		draw_circle(hand, 9.0, Color.WHITE)
		draw_circle(hand, 5.0, Color.html("#59c7ff"))
	if tutorial_step == 1 and portals.blue.active:
		var r := 30.0 + sin(elapsed * 6.0) * 5.0
		draw_arc(portals.blue.pos, r, 0, TAU, 40, Color.WHITE, 3.0)

# ------------------------------------------------------------------ QA
func _run_qa() -> void:
	# Verificacao automatica da mecanica refinada (godot --headless -- --qa-test).
	var failures: Array[String] = []
	_start_game()
	# 1) Encostou, atravessou: sai continuando o movimento que entrou.
	portals.blue = {"active": true, "pos": Vector2(120, 205), "dir": Vector2.RIGHT, "pulse": 0.0}
	portals.orange = {"active": true, "pos": Vector2(320, 90), "dir": Vector2.UP, "pulse": 0.0}
	portals.life = PORTAL_LIFE
	player.pos = Vector2(120, 218)
	player.vel = Vector2(0, -200)
	player.portal_cd = 0.0
	player.portal_inside = false
	if not _check_portal_for(player, "player") or player.vel.y >= 0.0:
		failures.append("jogador nao atravessou continuando o movimento")
	# 1b) Parado sai parado, sem pulinho para fora da plataforma.
	player.pos = Vector2(120, 218)
	player.vel = Vector2.ZERO
	player.portal_cd = 0.0
	player.portal_inside = false
	if not _check_portal_for(player, "player") or player.vel != Vector2.ZERO:
		failures.append("saida de portal inventou velocidade (pulinho)")
	# 2) Projetil atravessa; tiro inimigo devolvido acerta inimigo.
	var shot := {"pos": Vector2(120, 205), "vel": Vector2(330, 0), "friendly": true,
		"damage": 30.0, "life": 2.0, "portal_cd": 0.0, "portal_inside": false,
		"redirected": false, "color": Color.CYAN}
	if not _check_portal_for(shot, "projectile"):
		failures.append("projetil nao atravessou o portal")
	projectiles.clear()
	var goblin: Dictionary = enemies[0]
	goblin.pos = Vector2(320, 110)
	goblin.hp = 45.0
	goblin.dead = false
	var enemy_shot := {"pos": Vector2(120, 205), "vel": Vector2(165, 0), "friendly": false,
		"damage": 8.0, "life": 2.0, "portal_cd": 0.0, "portal_inside": false,
		"redirected": false, "color": Color.RED}
	projectiles.append(enemy_shot)
	_update_projectiles(1.0 / 60.0)
	if not enemy_shot.redirected:
		failures.append("tiro inimigo nao foi redirecionado")
	# 3) Guardiao pesado demais nao atravessa (sala 8).
	_load_room(8)
	var boss: Dictionary = enemies[0]
	boss.pos = Vector2(320, 113)
	boss.portal_cd = 0.0
	boss.portal_inside = false
	if _check_portal_for(boss, "enemy"):
		failures.append("guardiao atravessou o portal (devia ser pesado demais)")
	# 4) Portal dentro de parede e ajustado para fora; gema coleta.
	_load_room(0)
	player.pos = Vector2(920, 232)
	if _point_in_solid(_assist_point(Vector2(989, 180), null), 7.0):
		failures.append("portal nao foi ajustado para fora da parede")
	player.pos = gems[0].pos + Vector2(0, 15)
	_check_gems_and_gate(0.016)
	if gems_collected < 1:
		failures.append("gema nao foi coletada")
	if failures.is_empty():
		print("QA PASS: salas/portais (encostou-atravessou sem pulinho/projetil/devolucao/guardiao), parede e gema OK")
		get_tree().quit(0)
	else:
		for f in failures:
			push_error("QA FAIL: " + f)
		get_tree().quit(1)
