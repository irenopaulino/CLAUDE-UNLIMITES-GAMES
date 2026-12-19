extends "res://framework/world.gd"
## Samurai do Futuro — coordenador (dono do estado, sem logica de sistema).
## Migracao do prototipo HTML aprovado para Godot 4.4.1 sobre o
## PIXEL-ART-FRAMEWORK: este no estende framework/world.gd (atlas,
## parallax, clima, gate de folhas, UI/paletas Blue Lake, bioma noite),
## com terreno composto das texturas originais do framework casando
## com a colisao (tools/build_framework_art.py).
##   core/     balanceamento, fisica AABB, este coordenador
##   world/    fase como dados
##   player/   movimentacao, dash, dano
##   combat/   combo, chute, shuriken, projeteis
##   enemies/  robo / androide / mercenario
##   fx/       particulas, arcos, shake, hit-stop
##   render/   cenario em camadas + HUD + overlays
##   art/      poses pixel art nativas (mapas de pixels)
##   input/    teclado/gamepad + touch multitouch
##   audio/    synth seco, musica com stop de verdade
##   save/ qa/ save isolado, QA embutido (--qa-test)
## Sistemas recebem `g` (este no) e falam via g.<sistema>.

const Balance := preload("res://scripts/core/balance.gd")
const LevelData := preload("res://scripts/world/level_data.gd")
const InputSetup := preload("res://scripts/input/input_setup.gd")
const SaveGame := preload("res://scripts/save/save_game.gd")
const SynthAudio := preload("res://scripts/audio/synth_audio.gd")
const Physics := preload("res://scripts/core/physics.gd")
const Effects := preload("res://scripts/fx/effects.gd")
const PlayerController := preload("res://scripts/player/player_controller.gd")
const CombatSystem := preload("res://scripts/combat/combat_system.gd")
const EnemySystem := preload("res://scripts/enemies/enemy_system.gd")
const PointerInput := preload("res://scripts/input/pointer_input.gd")
const Renderer := preload("res://scripts/render/renderer.gd")
const QaTests := preload("res://scripts/qa/qa_tests.gd")
const Juice := preload("res://framework/juice.gd")

var physics: RefCounted
var fx: RefCounted
var player_ctl: RefCounted
var combat: RefCounted
var enemies_sys: RefCounted
var pointer: RefCounted
var renderer: RefCounted
var qa: RefCounted
var juice: RefCounted
var audio: Node
var save: RefCounted

var state := "intro" # intro | play | paused | win
var t := 0
var cam := 0.0
var shake_x := 0.0
var shake_y := 0.0
var hitstop := 0
var combo := 0
var combo_t := 0
var msg := ""
var msg_t := 0
var checkpoint := 80.0
var swing_seq := 0
var qa_mode := false
var shot_mode := false

var p: Dictionary = {}
var solids: Array = []
var gates: Array = []
var gems: Array = []
var techs: Array = []
var enemies: Array = []
var shots: Array = []
var eshots: Array = []
var parts: Array = []
var arcs: Array = []
var ghosts: Array = []
var shockwaves: Array = []
var orbs: Array = []
var waves: Array = []
var sw := {"on": false}
var gen: Dictionary = {}
var touch_held: Dictionary = {}

func _ready() -> void:
	load_biome(2) # bioma noite do framework (atlas em source_assets/)
	transition = 1.0
	juice = Juice.new()
	InputSetup.setup()
	save = SaveGame.new()
	save.load_save()
	audio = SynthAudio.new()
	audio.enabled = not save.muted
	add_child(audio)
	physics = Physics.new(self)
	fx = Effects.new(self)
	player_ctl = PlayerController.new(self)
	combat = CombatSystem.new(self)
	enemies_sys = EnemySystem.new(self)
	pointer = PointerInput.new(self)
	renderer = Renderer.new(self)
	qa = QaTests.new(self)
	for s in LevelData.SOLIDS:
		solids.append(Rect2(s[0], s[1], s[2], s[3]))
	reset()
	var args := OS.get_cmdline_user_args()
	qa_mode = "--qa-test" in args
	for arg in args:
		if arg.begins_with("--shot"):
			shot_mode = true
	if qa_mode:
		qa.run()
	elif shot_mode:
		_take_shot.call_deferred()

func reset() -> void:
	p = {"x": 80.0, "y": 420.0, "w": 28.0, "h": 50.0, "vx": 0.0, "vy": 0.0,
		"face": 1, "hp": Balance.PLAYER_HP, "ground": false, "jumps_left": 2,
		"coyote": 0, "flip_t": 0, "land_t": 0, "skid_t": 0, "idle_t": 0,
		"run_anim": 0.0, "atk_stage": "", "atk_t": 0, "swing_id": 0,
		"kick_t": 0, "kick_air": false, "throw_t": 0, "shu_cd": 0,
		"dash": 0, "dash_dir": 1, "dash_cd": 0, "air_dash": true, "air_atk": true,
		"hurt_t": 0, "inv": 0, "buf_atk": 0, "buf_kick": 0, "buf_jump": 0,
		"buf_dash": 0, "buf_shu": 0}
	gems = []
	for gem in LevelData.GEMS:
		gems.append({"x": float(gem[0]), "y": float(gem[1]), "got": false})
	techs = []
	for tech in LevelData.TECHS:
		techs.append({"x": float(tech[0]), "y": float(tech[1]), "got": false})
	enemies = []
	for e in LevelData.ENEMIES:
		enemies.append(enemies_sys.mk(e[0], float(e[1])))
	shots = []
	eshots = []
	parts = []
	orbs = []
	ghosts = []
	arcs = []
	shockwaves = []
	checkpoint = 80.0
	cam = 0.0
	combo = 0
	combo_t = 0
	shake_x = 0.0
	shake_y = 0.0
	waves = []
	for w in LevelData.WAVES:
		waves.append({"x": w.x, "done": false, "list": w.list.duplicate()})
	gates = []
	for gate in LevelData.GATES:
		gates.append({"rect": Rect2(gate[0], gate[1], gate[2], gate[3]), "open": false})
	sw = {"on": false}
	gen = {"x": float(LevelData.GENERATOR[0]), "y": float(LevelData.GENERATOR[1]),
		"w": float(LevelData.GENERATOR[2]), "h": float(LevelData.GENERATOR[3]),
		"hp": Balance.GENERATOR_HP, "dead": false, "last_swing": -1}

func start_game() -> void:
	reset()
	state = "play"
	transition = 0.0 # abertura de folhas do framework (gate2)
	audio.start_music()

func toggle_pause() -> void:
	if state == "play":
		state = "paused"
		audio.stop_music()
	elif state == "paused":
		state = "play"
		audio.start_music()

func toggle_mute() -> void:
	audio.enabled = not audio.enabled
	save.muted = not audio.enabled
	save.store()
	if audio.enabled and state == "play":
		audio.start_music()
	else:
		audio.stop_music()

func say(text: String) -> void:
	msg = text
	msg_t = 210

func portal_ready() -> bool:
	for gem in gems:
		if not gem.got:
			return false
	for tech in techs:
		if not tech.got:
			return false
	return true

func _notification(what: int) -> void:
	# Esconder o app / perder foco: musica para na hora (bug antigo).
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if audio:
			audio.stop_music()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		if audio and state == "play":
			audio.start_music()

func _input(event: InputEvent) -> void:
	pointer.handle(event)
	if event.is_action_pressed("pause"):
		toggle_pause()
	if event.is_action_pressed("mute"):
		toggle_mute()
	if state == "intro" or state == "win":
		if event.is_action_pressed("confirm"):
			start_game()
		return
	if state != "play":
		return
	if event.is_action_pressed("jump"):
		player_ctl.do_jump()
	if event.is_action_released("jump"):
		player_ctl.jump_release()
	if event.is_action_pressed("katana"):
		combat.do_katana()
	if event.is_action_pressed("kick"):
		combat.do_kick()
	if event.is_action_pressed("shuriken"):
		combat.do_shuriken()
	if event.is_action_pressed("dash"):
		player_ctl.do_dash()

func _physics_process(_delta: float) -> void:
	juice.tick(1.0 / 60.0)
	t += 1
	if msg_t > 0:
		msg_t -= 1
	if combo_t > 0:
		combo_t -= 1
		if combo_t == 0:
			combo = 0
	if hitstop > 0:
		hitstop -= 1
		fx.update()
		return
	fx.update()
	if state != "play":
		return
	player_ctl.update()
	# camera com lookahead (HTML)
	var target := clampf(p.x - Balance.W / 2.0 + 40.0 + p.face * 70.0, 0.0, Balance.WORLD - Balance.W)
	cam += (target - cam) * 0.18
	_update_pickups_and_waves()
	combat.update_projectiles()
	enemies_sys.update_all()
	if portal_ready() and absf(p.x + 14.0 - LevelData.PORTAL_X) < 44.0 and p.y > 380.0:
		state = "win"
		audio.stop_music()
		audio.sfx("portal")
		save.wins += 1
		save.store()

func _update_pickups_and_waves() -> void:
	for gem in gems:
		if not gem.got and absf(p.x + 14.0 - gem.x) < 34.0 and absf(p.y + 25.0 - gem.y) < 44.0:
			gem.got = true
			p.hp = mini(Balance.PLAYER_HP, p.hp + 10)
			audio.sfx("gem")
			fx.burst(gem.x, gem.y, 14, Color.html("#d18cff"))
			juice.burst(Vector2(gem.x / 2.0, gem.y / 2.0), 24, ui_color("honey"))
			var got := 0
			for q in gems:
				if q.got:
					got += 1
			say("Gema magica %d/5 - ela vibra com o feitico antigo." % got)
			_check_portal_msg()
	for tech in techs:
		if not tech.got and absf(p.x + 14.0 - tech.x) < 34.0 and absf(p.y + 25.0 - tech.y) < 44.0:
			tech.got = true
			audio.sfx("tech")
			fx.burst(tech.x, tech.y, 14, Color.html("#6ee7ff"))
			juice.burst(Vector2(tech.x / 2.0, tech.y / 2.0), 24, BLUE)
			var got := 0
			for q in techs:
				if q.got:
					got += 1
			say("Item de tecnologia %d/3 - peca do portal do futuro." % got)
			_check_portal_msg()
	for w in waves:
		if not w.done and p.x > w.x:
			w.done = true
			say("Emboscada! Eles vem dos dois lados!")
			for i in range(w.list.size()):
				var e: Dictionary = enemies_sys.mk(w.list[i],
					clampf(p.x + (-430.0 if i % 2 == 1 else 470.0), 40.0, Balance.WORLD - 80.0))
				e.y = 270.0
				e.vy = 0.0
				enemies.append(e)
				fx.burst(e.x + 16.0, e.y + 26.0, 18, Color.html("#31e6ff"))
	var alive_orbs: Array = []
	for o in orbs:
		o.vy += 0.3
		o.x += o.vx
		o.y += o.vy
		if o.y > 452.0:
			o.y = 452.0
			o.vy *= -0.45
			o.vx *= 0.8
		var d := Vector2(p.x + 14.0 - o.x, p.y + 25.0 - o.y)
		var dist := maxf(1.0, d.length())
		if dist < 110.0:
			o.x += d.x / dist * 5.0
			o.y += d.y / dist * 5.0
		if dist < 30.0:
			p.hp = mini(Balance.PLAYER_HP, p.hp + 18)
			audio.sfx("tech")
			fx.burst(o.x, o.y, 12, Color.html("#59ffa0"))
			say("+18 de vida")
		else:
			alive_orbs.append(o)
	orbs = alive_orbs

func _check_portal_msg() -> void:
	if portal_ready():
		say("Gemas + tecnologia = portal aberto no fim da rua! Corra pra casa, samurai.")
		audio.sfx("portal")

func _process(delta: float) -> void:
	advance_visuals(delta)
	queue_redraw()

func _draw() -> void:
	renderer.draw_all()

func _take_shot() -> void:
	print("SHOT: inicio")
	# Cena de acao para screenshot: samurai em combo perto do robo, neon atras.
	start_game()
	transition = 1.0 # screenshot sem a abertura de folhas na frente
	p.x = 620.0
	p.y = 420.0
	cam = 300.0
	combat.start_attack("1")
	p.atk_t = 6
	print("SHOT: simulando")
	for i in range(90):
		_physics_process(1.0 / 60.0)
	# congela numa pose expressiva com arco
	p.atk_stage = "3"
	p.atk_t = 9
	p.x = 640.0
	p.y = 420.0
	p.vx = 0.0
	cam = 300.0
	fx.spawn_arc(Balance.ATK["3"])
	fx.sparks(720.0, 442.0, 16, Color.html("#ffe27a"), 1.0)
	print("SHOT: cena pronta, aguardando frame")
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	print("SHOT: capturando")
	var img := get_viewport().get_texture().get_image()
	var path := "user://samurai-screenshot.png"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			path = arg.trim_prefix("--shot=")
	img.save_png(path)
	print("SHOT SAVED: ", path, " ", img.get_size())
	get_tree().quit(0)
