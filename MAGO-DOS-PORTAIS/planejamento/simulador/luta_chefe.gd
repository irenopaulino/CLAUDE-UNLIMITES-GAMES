extends SceneTree
## O Olho-Polvo da para vencer com mao de gente? Joga a luta com os toques de verdade
## (dedo na tela), reacao de REACAO segundos, dedo que leva ARRASTO e erra ERRO pixels.
## godot --headless --path . -s planejamento/simulador/luta_chefe.gd      (VEZES=6 por mao)
const DT := 1.0 / 60.0
const HANDS := {"treinada": [0.24, 0.24, 7.0], "comum": [0.30, 0.32, 12.0], "lenta": [0.36, 0.42, 16.0]}
var g: Node2D
var n := 0
var dice := RandomNumberGenerator.new()
var bad: Array[String] = []

func _initialize() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)

func _check(ok: bool, what: String) -> void:
	if not ok:
		bad.append(what)

func _open() -> void:
	for i in range(g.blocks.Data.ROOMS.size()):
		if g.blocks.Data.ROOMS[i].cod == "O":
			g.blocks.start(i)
	g.input_lock = 0.0
	g.joy_x = 0.0

func _frame() -> void:
	g._update_playing(DT)
	g.camera_sys._update_camera(DT)
	g.camera.force_update_scroll()

func _finger(kind: String, world: Vector2) -> void:
	var at: Vector2 = g.get_canvas_transform() * world
	if kind == "down":
		g.input._pointer_down(5, at)
	elif kind == "move":
		g.input._pointer_move(5, at)
	else:
		g.input._pointer_up(5, at)

func _process(_d: float) -> bool:
	n += 1
	if n < 4:
		return false
	g.set_physics_process(false)
	_scene()
	_rules()
	var hands: Array = HANDS.keys() if OS.get_environment("MAO") == "" else [OS.get_environment("MAO")]
	var times := int(OS.get_environment("VEZES")) if OS.get_environment("VEZES") != "" else 6
	for hand in hands:
		var won := 0
		var line: Array[String] = []
		for k in range(times):
			dice.seed = 100 + k
			var r := _fight(HANDS[hand])
			won += 1 if r[0] else 0
			line.append("%s %.0fs devolveu %d/%d golpes %d mortes %d" % ["venceu" if r[0] else "PERDEU", r[1], r[2], r[3], r[4], r[5]])
		print("mao %s: %d de %d" % [hand, won, times])
		for l in line:
			print("   ", l)
		if hand != "lenta":
			_check(won == times, "mao %s venceu so %d de %d" % [hand, won, times])
	for b in bad:
		print("FALHOU: ", b)
	print("OK" if bad.is_empty() else "%d falhas" % bad.size())
	quit(bad.size())
	return true

## A entrada toca inteira, da para pular, e o golpe final abre a saida.
func _scene() -> void:
	var b: RefCounted = g.block_boss
	_open()
	var t := 0.0
	while b.phase == "entrada" and t < 9.0:
		_frame()
		t += DT
	_check(b.phase == "luta" and t < 6.0, "a entrada levou %.1f s" % t)
	_check(g.player.hp == 4.0 and absf(g.player.pos.x - 128.0) < 8.0, "mago fora do lugar depois da entrada: %s" % g.player.pos)
	_open()
	for k in range(40):
		_frame()
	g.jump_queued = true
	_frame()
	_check(b.phase == "luta", "o pulo nao adianta a entrada")
	for e in g.enemies:
		if e.kind == "eyelet":
			g.block_enemies.kill(e)
	for k in range(6):
		b._wound(b.boss(), b.HEART)
	_check(b.phase == "morte" and g.blocks.exit_locked(), "seis golpes deviam derrubar, com a saida ainda fechada")
	for k in range(300):
		_frame()
	_check(b.phase == "fim" and not g.blocks.exit_locked(), "a saida nao abriu depois da queda")
	g.player.pos.x = g.room_width - 24.0
	for k in range(60):
		if g.state == "playing":
			_frame()
	_check(g.state == "blockend", "nao mostrou o fim da fase")

func _shoot_at(x: float, until: String = "raio") -> RefCounted:
	_open()
	var b: RefCounted = g.block_boss
	b.skip()
	for e in g.enemies:
		if e.kind == "eyelet":
			g.block_enemies.kill(e)
	g.player.pos = Vector2(x, 232)
	g.player.hp = 4.0
	for k in range(400):
		g.player.pos.x = x
		_frame()
		if b.step == until:
			break
	return b

func _rules() -> void:
	var b := _shoot_at(600.0)
	for k in range(10):
		_frame()
	_check(g.player.hp == 3.0, "parado na mira devia perder 1 coracao, ficou com %s" % g.player.hp)
	b = _shoot_at(600.0, "trava") # travou: quem corre na hora escapa do raio parado
	for k in range(80):
		g.joy_x = 0.0 if k < 14 else 1.0
		_frame()
	g.joy_x = 0.0
	_check(g.player.hp == 4.0, "correr depois da trava devia escapar do raio parado")
	b = _shoot_at(600.0) # portal entre os dois: escudo, mesmo sem voltar nele
	g.player.hp = 4.0
	g.player.invuln = 0.0
	_check(b.trace(b.aim_dir).size() == 1, "sem portal o raio tem um pedaco so")
	g.portals.blue = {"active": true, "pos": b.pupil() + b.aim_dir * 80.0, "dir": Vector2.RIGHT, "pulse": 0.0}
	g.portals.orange = {"active": true, "pos": Vector2(800, 60), "dir": Vector2.RIGHT, "pulse": 0.0}
	g.portals.life = 9.0
	var hp: float = b.boss().hp
	for k in range(30):
		_frame()
	_check(g.player.hp == 4.0, "o portal nao serviu de escudo")
	_check(b.boss().hp == hp, "raio que sai de costas para ele nao fere")
	b = _shoot_at(600.0)
	g.player.invuln = 5.0
	g.portals.blue = {"active": true, "pos": b.pupil() + b.aim_dir * 80.0, "dir": Vector2.RIGHT, "pulse": 0.0}
	g.portals.orange = {"active": true, "pos": Vector2(420, 40), "dir": Vector2.RIGHT, "pulse": 0.0}
	g.portals.life = 9.0
	hp = b.boss().hp
	for k in range(30):
		_frame()
	_check(b.boss().hp == hp - 3.0 and b.step != "raio", "raio devolvido devia tirar 3 e calar o laser")

## Uma pessoa: limpa os olhinhos com magia, fica perto, espera a mira travar e arrasta
## o portal do caminho do raio ate o outro lado da cabeca dele.
func _fight(hand: Array) -> Array:
	var b: RefCounted = g.block_boss
	_open()
	b.skip()
	var t := 0.0
	var plan := {}
	var seen := ""
	var tried := 0
	var back := 0
	var hits := 0
	var deaths := 0
	var stand := 600.0
	while t < 240.0:
		t += DT
		var hp: float = g.player.hp
		var eye_hp: float = b.boss().hp
		var foes: Array = g.enemies.filter(func(e: Dictionary) -> bool: return e.kind == "eyelet" and not e.dead)
		if b.phase == "fim":
			return [true, t, back, tried, hits, deaths]
		stand = foes[0].home.x + (60.0 if foes[0].home.x < 480.0 else -60.0) if not foes.is_empty() else (590.0 if g.player.pos.x > 480.0 else 370.0)
		var off: float = stand - g.player.pos.x
		g.joy_x = 0.0
		if plan.is_empty() and absf(off) > 6.0:
			g.joy_x = signf(off)
		if not foes.is_empty() and absf(off) < 40.0 and fposmod(t, 0.4) < DT:
			g.combat._cast_magic()
		if b.step == "trava" and seen != "trava" and foes.is_empty():
			var wait: float = hand[0] + dice.randf_range(-0.04, 0.05)
			var miss := func() -> Vector2: return Vector2(dice.randfn(0.0, hand[2] * 0.5), dice.randfn(0.0, hand[2] * 0.5))
			var p: Vector2 = b.pupil()
			var goes: Vector2 = b.aim_dir
			var exit := Vector2(b.HEART.x - signf(goes.x) * clampf(absf(goes.x) * 110.0, 0.0, 80.0), 40.0)
			plan = {"t": 0.0, "wait": wait, "from": p + goes * 82.0 + miss.call(), "to": exit + miss.call(), "down": false}
			tried += 1
		seen = b.step
		if not plan.is_empty():
			plan.t += DT
			var part: float = (plan.t - plan.wait) / hand[1]
			if part >= 0.0 and not plan.down:
				plan.down = true
				_finger("down", plan.from)
			elif part >= 1.0:
				_finger("move", plan.to)
				_finger("up", plan.to)
				plan = {}
			elif part > 0.0:
				_finger("move", plan.from.lerp(plan.to, part))
		_frame()
		if b.boss().hp < eye_hp:
			back += 1
		if g.player.hp < hp:
			hits += 1
			if g.player.hp <= 0.0:
				deaths += 1
	return [false, t, back, tried, hits, deaths]
