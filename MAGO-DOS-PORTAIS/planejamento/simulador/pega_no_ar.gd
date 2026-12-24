extends SceneTree
## Pega o mago no ar varias vezes seguidas com dedo de gente: toca onde ele ESTAVA na
## tela ha ATRASO s, erra alguns px e arrasta. A jogada: joga ele para o alto, espera
## cair, pega embaixo e joga para o alto de novo. Conta quantas vezes o portal levou ele.
const DT := 1.0 / 60.0
var g: Node2D
var n := 0
var rng := RandomNumberGenerator.new()
var seen: Array = []
var room_left := [[], [], []] # quanto mundo sobra na frente dele, na tela, ao soltar cada arrasto

func _initialize() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)

func _process(_d: float) -> bool:
	n += 1
	if n < 4:
		return false
	g.set_physics_process(false)
	for i in g.blocks.Data.ROOMS.size():
		if g.blocks.Data.ROOMS[i].cod == "5.4":
			g.blocks.start(i)
	for who in [["treinado", 0.12, 7.0, 10, 0.14], ["medio", 0.18, 11.0, 14, 0.22], ["iniciante", 0.24, 15.0, 18, 0.30]]:
		rng.seed = 5
		var got := [0, 0, 0]
		room_left = [[], [], []]
		for t in 150:
			var k := _chain(who[1], who[2], who[3], who[4])
			for j in k:
				got[j] += 1
		for k in 3:
			room_left[k].sort()
		print("   espaco para arrastar (px, pior caso / meio): ", room_left.map(func(a): return "-" if a.is_empty() else "%d/%d" % [a[a.size() / 10], a[a.size() / 2]]))
		print("%s: pegou 1x %d%%, 2x seguidas %d%%, 3x %d%%" % [who[0], got[0] / 1.5, got[1] / 1.5, got[2] / 1.5])
	quit()
	return true

func _frame(count: int = 1) -> void:
	for i in count:
		g.input_lock = 0.0
		g.player.hp = 4.0
		g._physics_process(DT)
		g.camera.force_update_scroll()
		seen.append(g.get_canvas_transform() * (g.player.pos + Vector2(0, -13.5)))

func _chain(late: float, miss: float, drag: int, react: float) -> int:
	g.drag = {}
	g.joy_x = 0.0
	g.player.pos = Vector2(330, 232)
	g.player.vel = Vector2.ZERO
	g.player.invuln = 0.0
	g.portals.blue.active = false
	g.portals.orange.active = false
	g.block_camera.snap()
	_frame(12)
	g.joy_x = 1.0
	g.jump_queued = true
	_frame(rng.randi_range(12, 20))
	var many := 0
	for k in int(g.blocks.max_charges):
		var hits: int = g.blocks.hits
		var scale: float = g.get_canvas_transform().get_scale().x
		var at: Vector2 = seen[seen.size() - 1 - int(late * 60.0)] + Vector2(rng.randfn(0, miss), rng.randfn(0, miss)) * scale
		g.input._pointer_down(3, at)
		var up: float = (g.get_canvas_transform() * Vector2(0, 40)).y - at.y # ate perto do teto
		var way := Vector2(130 * scale, up)
		for i in drag:
			g.input._pointer_move(3, at + way * (i + 1) / float(drag))
			_frame()
		var before: Vector2 = g.player.pos
		room_left[k].append(g.cam_x + g.view_w * 0.5 - g.drag.start.x if not g.drag.is_empty() else 0.0)
		g.input._pointer_up(3, at + way)
		var took := false
		for i in 3: # encostou agora, nao depois de cair sozinho
			took = took or g.player.pos.distance_to(before) > 60.0
			_frame()
		if not took or g.blocks.hits != hits:
			break
		many += 1
		_frame(int((react + rng.randf_range(0.0, 0.08)) * 60.0)) # ve onde saiu e volta o dedo
	return many
