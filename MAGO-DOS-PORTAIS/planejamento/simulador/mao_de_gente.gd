extends SceneTree
## Cada vao do jogo atravessado com mao de gente: um polegar anda, o outro arrasta E pula
## (nunca os dois juntos), so mira no que esta na tela, reage com atraso e erra a mira.
## Procura um plano que um jogador treinado decoraria e diz de quantas em quantas ele da certo.
## VAOS="5.5:1960-2380,2.5:1060-1520" (faixa livre: serve para testar larguras) ou PARTE=0..3
const DT := 1.0 / 60.0
const HANDS := { # reacao, arrasto, atraso do que ve (s), erro da mira (px), erro de tempo (s)
	"treinado": [0.18, 0.18, 0.13, 8.0, 0.025],
	"medio": [0.24, 0.25, 0.18, 11.0, 0.045],
}
var g: Node2D
var n := 0
var rng := RandomNumberGenerator.new()
var seen: Array = []
var hand: Array
var goal := 0.0
var start_hits := 0
var over := 0 # 0 no ar, 1 chegou, 2 caiu

func _initialize() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)

func _process(_d: float) -> bool:
	n += 1
	if n < 4:
		return false
	g.set_physics_process(false)
	var jobs := []
	var asked := OS.get_environment("VAOS")
	if asked != "":
		for a in asked.split(","):
			var ends: PackedStringArray = a.split(":")[1].split("-")
			jobs.append([a.split(":")[0], float(ends[0]), float(ends[1])])
	else:
		for r in g.blocks.Data.ROOMS:
			for h in r.buracos:
				if h[1] - h[0] >= 200.0 and not r.cod in ["2.6", "5.4", "5.4B", "5.4C"]:
					jobs.append([r.cod, h[0], h[1]])
		var part := int(OS.get_environment("PARTE"))
		jobs = range(jobs.size()).filter(func(i): return i % 4 == part).map(func(i): return jobs[i])
	for j in jobs:
		_job(j)
	quit()
	return true

var job: Array
var room_at := 0
var ledge := 0.0 # onde comeca o chao de antes do vao

func _setup(j: Array) -> void:
	for i in g.blocks.Data.ROOMS.size():
		if g.blocks.Data.ROOMS[i].cod == j[0]:
			g.blocks.start(i)
	room_at = g.blocks.index
	g.enemies.clear()
	g.blocks.room = g.blocks.room.duplicate(true)
	g.blocks.room.fogo = []
	g.blocks.room.dardo = []
	for h in g.blocks.room.buracos: # largura pedida no lugar da original
		if absf(h[0] - j[1]) < 80.0 and (h[0] != j[1] or h[1] != j[2]):
			_resize(h, j[1], j[2])
	if OS.get_environment("TETO") != "": # altura da laje de cima, para testar tetos
		g.blocks.room.parede[0][3] = float(OS.get_environment("TETO"))
		g.blocks.rebuild_solids()
	goal = j[2]
	ledge = 0.0
	for h in g.blocks.room.buracos:
		if h[1] < j[1]:
			ledge = maxf(ledge, h[1])
	for wall in g.blocks.room.runa + g.blocks.room.apagada + g.blocks.room.pisca: # a runa fecha a passagem atras dele
		if wall[0] < j[1] and wall[1] + wall[3] > 220.0:
			ledge = maxf(ledge, wall[0] + wall[2])
	for x in g.blocks.room.grade:
		if x < j[1]:
			ledge = maxf(ledge, x + 14.0)

func _job(j: Array) -> void:
	job = j
	_setup(j)
	rng.seed = 7
	var good := []
	for k in 260:
		var plan := _plan()
		if _run(plan, j[1], "treinado"):
			good.append([plan, 1])
		if good.size() >= 14:
			break
	for p in good:
		for k in 8:
			p[1] += 1 if _run(p[0], j[1], "treinado") else 0
	good.sort_custom(func(a, b): return a[1] > b[1])
	if good.is_empty():
		print("%s %d-%d (%d px): NINGUEM PASSA" % [j[0], j[1], j[2], j[2] - j[1]])
		return
	var pct := {}
	for who in HANDS:
		var ok := 0
		for k in 40:
			ok += 1 if _run(good[k % mini(2, good.size())][0], j[1], who) else 0
		pct[who] = ok * 100 / 40
	print("%s %d-%d (%d px): treinado %d%% medio %d%% portais %d%s" % [j[0], j[1], j[2], j[2] - j[1],
		pct.treinado, pct.medio, good[0][0].shots.size(), " + pulo" if good[0][0].jump else ""])

func _resize(h: Array, a: float, b: float) -> void:
	h[0] = a
	h[1] = b
	g.blocks.rebuild_solids()

func _plan() -> Dictionary:
	var shots := []
	for k in rng.randi_range(1, int(g.blocks.max_charges)):
		shots.append({"dx": rng.randf_range(110.0, 255.0), "y": rng.randf_range(34.0, 205.0),
			"wait": rng.randf_range(0.0, 0.35), "hop": rng.randf() < 0.45})
	return {"jump": rng.randf() < 0.6, "from": rng.randf_range(6.0, 60.0), "shots": shots, "first": rng.randf_range(0.0, 0.3)}

func _run(plan: Dictionary, edge: float, who: String) -> bool:
	hand = HANDS[who]
	if g.blocks.index != room_at: # saiu pela porta na tentativa anterior
		_setup(job)
	var p: Dictionary = g.player
	g.drag = {}
	g.portals.blue.active = false
	g.portals.orange.active = false
	g.portal_closing.clear()
	p.pos = Vector2(maxf(ledge + 12.0, edge - plan["from"] - 60.0), 232)
	p.vel = Vector2.ZERO
	p.invuln = 0.0
	p.grounded = true
	p.portal_inside = false
	p.portal_cd = 0.0
	g.state = "playing"
	g.checkpoint = p.pos
	g.block_objects.lava_x = p.pos.x - 200.0
	g.block_camera.snap()
	seen.clear()
	over = 0
	start_hits = g.blocks.hits
	g.joy_x = 0.0
	_frame(12)
	g.joy_x = 1.0
	for i in 90:
		if over != 0 or p.pos.x >= edge - plan["from"] + rng.randfn(0.0, 150.0 * hand[4]) * 0.5:
			break
		_frame()
	if plan.jump:
		g.jump_queued = true
		_frame()
		_wait(hand[0] + plan.first)
	for k in plan.shots.size():
		var s: Dictionary = plan.shots[k]
		if over != 0:
			break
		_shoot(s)
		if s.hop: # o polegar larga o arrasto e vai ate o PULAR
			_wait(hand[0] + s.wait * 0.5)
			g.jump_queued = true
			_frame()
		_wait(hand[0] + s.wait)
	for i in 150:
		if over != 0:
			break
		if p.pos.x > goal + 40.0:
			g.joy_x = 0.0
		_frame()
	g.joy_x = 0.0
	return over == 1

func _wait(t: float) -> void:
	_frame(maxi(1, int((t + rng.randfn(0.0, hand[4])) * 60.0)))

func _shoot(s: Dictionary) -> void:
	var t: Transform2D = g.get_canvas_transform()
	var scale: float = t.get_scale().x
	var slip := Vector2(rng.randfn(0, hand[3]), rng.randfn(0, hand[3])) * 0.6
	var from: Vector2 = seen[maxi(0, seen.size() - 1 - int(hand[2] * 60.0))] + slip * scale
	if g.player.grounded:
		from = t * (g.player.pos + Vector2(0, -13.5)) + slip * scale
	g.input._pointer_down(3, from)
	var frames := maxi(4, int((hand[1] + rng.randfn(0.0, hand[4])) * 60.0))
	var to := Vector2.ZERO
	var miss := Vector2(rng.randfn(0, hand[3]), rng.randfn(0, hand[3]))
	for i in frames:
		var start: Vector2 = g.drag.start if not g.drag.is_empty() else g.player.pos
		var spot := Vector2(minf(start.x + s.dx, g.cam_x + g.view_w * 0.5 - 14.0), s.y) + miss
		to = from.lerp(g.get_canvas_transform() * spot, (i + 1.0) / frames)
		g.input._pointer_move(3, to)
		_frame()
		if over != 0:
			g.drag = {}
			return
	g.input._pointer_up(3, to)
	_frame()

func _frame(count: int = 1) -> void:
	var p: Dictionary = g.player
	for i in count:
		if over != 0:
			return
		g.input_lock = 0.0
		p.hp = 4.0
		g.room_time = 1.3 # runa que pisca: apagada
		g._physics_process(DT)
		g.camera.force_update_scroll()
		seen.append(g.get_canvas_transform() * (p.pos + Vector2(0, -13.5)))
		if g.blocks.index != room_at:
			over = 1 # voou direto ate a porta
		elif g.blocks.hits != start_hits:
			over = 2
		elif p.grounded and p.pos.x > goal + 2.0 and p.pos.y > 228.0:
			over = 1
