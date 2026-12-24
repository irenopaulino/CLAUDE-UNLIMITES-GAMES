extends Node2D
## Mago dos Portais — coordenador (dono do estado, sem logica de sistema).
##
## Arquitetura: este arquivo guarda o ESTADO do jogo e o loop principal.
## Cada sistema vive no seu modulo e recebe `g` (este no) no construtor:
##   blocks/   Fase 1 em blocos: regras novas, fase inteira, sem arte
##   rooms/    dados das salas + carregador/rank/portao
##   portal/   par de portais e regras de travessia
##   player/   mago (mira, movimento, dano, respawn)
##   enemies/  fabrica + IA + escudo arcano
##   combat/   magia, projeteis, pickups
##   ui/       HUD, overlays, pausa/Assist, controles touch
##   input/    mouse/toque (arrasto do portal, analogico)
##   fx/       juice, combo por verbos, particulas
##   render/   desenho do mundo (torre de castelo)
##   core/     balanceamento, fisica AABB, camera
##   art/ audio/ save/ qa/   pixel art, som synth, save, QA embutido
## Comunicacao: sistemas chamam g.<sistema>.<funcao> e leem/escrevem o
## estado aqui. Nada de referencia cruzada direta entre sistemas.
## Como adicionar sala/inimigo/objeto: ver README.md.

const Balance := preload("res://scripts/core/balance.gd")
const InputSetup := preload("res://scripts/input/input_setup.gd")
const PixelArt := preload("res://scripts/art/pixel_art.gd")
const MageArt := preload("res://scripts/art/mage_art.gd")
const PortalArt := preload("res://scripts/art/portal_art.gd")
const MageAnim := preload("res://scripts/player/mage_anim.gd")
const MageDeath := preload("res://scripts/player/mage_death.gd")
const MageFx := preload("res://scripts/fx/mage_fx.gd")
const SaveGame := preload("res://scripts/save/save_game.gd")
const SynthAudio := preload("res://scripts/audio/synth_audio.gd")
const RoomManager := preload("res://scripts/rooms/room_manager.gd")
const UiSystem := preload("res://scripts/ui/ui_system.gd")
const PointerInput := preload("res://scripts/input/pointer_input.gd")
const PlayerController := preload("res://scripts/player/player_controller.gd")
const Physics := preload("res://scripts/core/physics.gd")
const PortalSystem := preload("res://scripts/portal/portal_system.gd")
const Effects := preload("res://scripts/fx/effects.gd")
const Juice := preload("res://scripts/fx/juice.gd")
const CombatSystem := preload("res://scripts/combat/combat_system.gd")
const EnemySystem := preload("res://scripts/enemies/enemy_system.gd")
const CameraSystem := preload("res://scripts/core/camera_system.gd")
const Renderer := preload("res://scripts/render/renderer.gd")
const QaTests := preload("res://scripts/qa/qa_tests.gd")
const ObjectSystem := preload("res://scripts/objects/object_system.gd")
const BlockRooms := preload("res://scripts/blocks/block_rooms.gd")
const BlockEnemies := preload("res://scripts/blocks/block_enemies.gd")
const BlockCamera := preload("res://scripts/blocks/block_camera.gd")
const BlockObjects := preload("res://scripts/blocks/block_objects.gd")
const BlockBoss := preload("res://scripts/blocks/block_boss.gd")
const BlockRender := preload("res://scripts/blocks/block_render.gd")

# Sistemas (instanciados no _ready)
var rooms: RefCounted
var ui: RefCounted
var input: RefCounted
var player_ctl: RefCounted
var mage_anim: RefCounted
var mage_death: RefCounted
var mage_fx: RefCounted
var physics: RefCounted
var portal: RefCounted
var fx: RefCounted
var juice: RefCounted
var combat: RefCounted
var enemies_sys: RefCounted
var camera_sys: RefCounted
var renderer: RefCounted
var qa: RefCounted
var objects_sys: RefCounted
var blocks: RefCounted
var block_enemies: RefCounted
var block_camera: RefCounted
var block_objects: RefCounted
var block_render: RefCounted
var block_boss: RefCounted

# Estado do jogo (unica fonte; sistemas leem/escrevem aqui)
var state := "title" # title | help | playing | paused | hint | roomclear | gameover | win | blockend
var sprites: Dictionary = {}
var scene_sprites: Dictionary = {}
var mage_sprites: Dictionary = {}
var portal_sprites: Dictionary = {}
var portal_closing: Array = [] # so visual: portais que ja fecharam e ainda somem
var audio: Node
var save: RefCounted
var camera: Camera2D
var view_w := 480.0 # quanto do mundo aparece; na fase em blocos, mais (camera afastada)
var view_h := 270.0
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
var mage_effects: Array = []  # clipes e estrelas do mago (fx/mage_fx.gd)
var pickups: Array = []
var objects: Array = []  # objetos interativos da sala (objects/object_system.gd)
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
var assist_portal_life := Balance.PORTAL_LIFE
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
var hp_box: Array = []
var hearts_ui: Control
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
	rooms = RoomManager.new(self)
	ui = UiSystem.new(self)
	input = PointerInput.new(self)
	player_ctl = PlayerController.new(self)
	mage_anim = MageAnim.new(self)
	mage_death = MageDeath.new(self)
	mage_fx = MageFx.new(self)
	physics = Physics.new(self)
	portal = PortalSystem.new(self)
	fx = Effects.new(self)
	juice = Juice.new(self)
	combat = CombatSystem.new(self)
	enemies_sys = EnemySystem.new(self)
	camera_sys = CameraSystem.new(self)
	renderer = Renderer.new(self)
	qa = QaTests.new(self)
	objects_sys = ObjectSystem.new(self)
	blocks = BlockRooms.new(self)
	block_enemies = BlockEnemies.new(self)
	block_camera = BlockCamera.new(self)
	block_objects = BlockObjects.new(self)
	block_boss = BlockBoss.new(self)
	block_render = BlockRender.new(self)
	InputSetup.setup()
	sprites = PixelArt.sprites()
	mage_sprites = MageArt.sprites()
	portal_sprites = PortalArt.sprites()
	scene_sprites = PixelArt.scene_sprites()
	save = SaveGame.new()
	var saved_assist := float(save.get_value("assist", "portal_life", Balance.PORTAL_LIFE))
	if saved_assist in [0.8, 1.2, 1.6]:
		assist_portal_life = saved_assist
	audio = SynthAudio.new()
	add_child(audio)
	camera = Camera2D.new()
	camera.position = Vector2(cam_x, 135)
	add_child(camera)
	camera.make_current()
	ui._build_ui()
	get_window().size_changed.connect(ui.fit_screen)
	rooms._reset_run()
	ui._show_title()
	if "--blocos" in OS.get_cmdline_user_args(): # versao de celular: direto na fase, onde parou
		blocks.start(blocks.saved_room())
	qa_mode = "--qa-test" in OS.get_cmdline_user_args()
	if qa_mode:
		call_deferred("_run_qa_deferred")


func _process(delta: float) -> void:
	elapsed += delta
	blocks.tick_clock(delta)
	if message_time > 0.0:
		message_time -= delta
	queue_redraw()

func _physics_process(delta: float) -> void:
	input_lock = maxf(0.0, input_lock - delta)
	if blocks.on():
		freeze = 0.0 # em blocos nada para o jogo, nem o golpe
	if freeze > 0.0:
		freeze -= delta
		return
	if state == "playing":
		_update_playing(delta)
	elif state in ["title", "help", "win", "gameover"]:
		fx._update_particles(delta)
		if input_lock <= 0.0:
			if Input.is_action_just_pressed("help") and state == "title":
				ui._show_help()
			elif Input.is_action_just_pressed("confirm"):
				if not get_viewport().gui_get_focus_owner() is Button:
					ui._start_game()
	elif state == "paused":
		if Input.is_action_just_pressed("pause"):
			ui._resume_game()
	elif state in ["hint", "roomclear"]:
		fx._update_particles(delta)
	if state in ["playing", "paused"]:
		camera_sys._update_camera(delta)
	ui._update_hud()

func _update_playing(delta: float) -> void:
	if mage_death.active():
		mage_death.update(delta)
		return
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
	mage_anim.tick(delta)
	portals.blue.pulse += delta
	portals.orange.pulse += delta
	portal._update_closing(delta)
	if portals.blue.active:
		portals.life -= delta
		if portals.life <= 0.0:
			portal._leave_closing()
			portals.blue.active = false
			portals.orange.active = false
			audio.sfx("portal_close")
	if blocks.on():
		block_boss.before(delta)
	if input_lock <= 0.0:
		if Input.is_action_just_pressed("pause"):
			ui._show_pause()
			return
		player_ctl._update_aim()
		if Input.is_action_just_pressed("portal_pair"):
			portal._place_pair(player.pos + Vector2(0, -16), aim_point)
		if Input.is_action_just_pressed("close_portals"):
			portal._close_portals()
		if Input.is_action_pressed("cast") or cast_held_mouse or cast_held_touch:
			combat._cast_magic()
	player_ctl._update_player(delta)
	mage_anim.update(delta)
	if state != "playing":
		return
	if blocks.on():
		var index: int = blocks.index
		blocks.update(delta)
		if blocks.index != index or state != "playing": # passou de sala
			return
	else:
		enemies_sys._update_enemies(delta)
	if mage_death.active():
		return
	combat._update_projectiles(delta)
	if mage_death.active():
		return
	mage_fx.update(delta)
	combat._update_pickups(delta)
	objects_sys.update(delta)
	audio.watch()
	fx._update_particles(delta)
	if not blocks.on():
		rooms._check_gems_and_gate(delta)

func _draw() -> void:
	if renderer != null:
		renderer.draw_world()

func _input(event: InputEvent) -> void:
	if input != null:
		input._input(event)

func _run_qa_deferred() -> void:
	qa._run_qa()
