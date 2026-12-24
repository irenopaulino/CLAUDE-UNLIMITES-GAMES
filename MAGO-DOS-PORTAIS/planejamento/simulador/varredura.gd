extends SceneTree
## Varredura de bugs: regras que nenhum teste antigo olhava e jogo aleatorio com mais vigias.
## PARTE=regras | PARTE=jogo VEZ=0 VEZES=4 RODADAS=3   godot --headless --path . -s planejamento/simulador/varredura.gd
const DT := 1.0 / 60.0
var g: Node2D
var n := 0
var bugs := {}

func _initialize() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)

func _process(_d: float) -> bool:
	n += 1
	if n < 4:
		return false
	g.set_physics_process(false)
	var part := OS.get_environment("PARTE")
	if part != "jogo":
		_placement()
		_levers()
		_ride()
		_glance()
		_through()
	else:
		var turns := maxi(1, int(OS.get_environment("VEZES")))
		for r in maxi(1, int(OS.get_environment("RODADAS"))):
			for i in g.blocks.Data.ROOMS.size():
				if i % turns == int(OS.get_environment("VEZ")):
					_play(i, r)
	for k in bugs:
		print("BUG %s (%dx): %s" % [k, bugs[k][0], bugs[k][1]])
	print("FIM ", part, " bugs: ", bugs.size())
	quit(bugs.size())
	return true

func _bug(what: String, detail: String) -> void:
	if not bugs.has(what):
		bugs[what] = [0, detail]
	bugs[what][0] += 1

func _room(i: int) -> void:
	g.blocks.start(i)
	g.input_lock = 0.0
	g.joy_x = 0.0
	g.cast_cd = 0.0

func _find(cod: String) -> int:
	for i in g.blocks.Data.ROOMS.size():
		if g.blocks.Data.ROOMS[i].cod == cod:
			return i
	return -1

func _frame(count: int = 1) -> void:
	for i in count:
		g.input_lock = 0.0
		g._physics_process(DT)

func _buried(pos: Vector2, size: Vector2) -> bool:
	return not g.portal._fits(pos, size)

## Nada nasce dentro da pedra nem longe do chao.
func _placement() -> void:
	for i in g.blocks.Data.ROOMS.size():
		_room(i)
		var r: Dictionary = g.blocks.room
		if _buried(g.player.pos, g.player.size):
			_bug("mago nasce na pedra", r.cod)
		for e in g.enemies:
			if _buried(e.pos, e.size):
				_bug("inimigo nasce na pedra", "%s %s" % [r.cod, e.kind])
		for b in g.block_objects.boxes:
			if _buried(b.pos, b.size):
				_bug("caixa nasce na pedra", r.cod)
		for key in ["bau", "segredo"]:
			for b in r[key]:
				if g.physics._point_in_solid(Vector2(b[0], b[1] - 8)):
					_bug("bau na pedra", r.cod)
		for a in r.alavanca:
			if g.physics._point_in_solid(Vector2(a[0], a[1])):
				_bug("alavanca na pedra", r.cod)

## Tiro sem portal nunca aciona alavanca que esta atras de parede.
func _levers() -> void:
	for i in g.blocks.Data.ROOMS.size():
		for k in g.blocks.Data.ROOMS[i].alavanca.size():
			var a: Array = g.blocks.Data.ROOMS[i].alavanca[k]
			var at := Vector2(a[0], a[1])
			for step in 48:
				for near in [40.0, 90.0]:
					var from: Vector2 = at + Vector2.from_angle(step * TAU / 48.0) * near
					_room(i)
					if from.y < 30.0 or from.y > 230.0 or g.physics._point_in_solid(from) or not g.blocks.sight_blocked(from, at):
						continue
					g.enemies.clear()
					g.projectiles.append({"pos": from, "vel": (at - from).normalized() * 360.0, "friendly": a[4] != "lacre", "damage": 1.0, "life": 0.5,
						"kind": "", "portal_cd": 0.0, "portal_inside": false, "redirected": false, "through_portal": false, "color": Color.WHITE})
					for f in 25:
						g.combat._update_projectiles(DT)
					if g.block_objects.levers[k] > 0.0:
						_bug("tiro atravessa a parede e puxa a alavanca %s" % g.blocks.room.cod, "de %s para %s" % [from.round(), at])

## Em cima da caixa, portal em si mesmo: viaja o mago; a caixa fica.
func _ride() -> void:
	for off in [Vector2(0, -14), Vector2(6, -20), Vector2(-8, -8)]:
		_room(_find("5.4"))
		var b: Dictionary = g.block_objects.boxes[0]
		b.pos = Vector2(600, 246)
		b.floating = true
		g.player.pos = Vector2(600, 226)
		g.player.grounded = true
		_frame(3)
		if not g.portal._place_pair(g.player.pos + off, Vector2(500, 150)):
			_bug("na caixa, portal em si recusado", str(off))
			continue
		_frame(10)
		if absf(b.pos.x - 600.0) > 1.0:
			_bug("a caixa foge junto com o mago", "%s caixa %s mago %s" % [off, b.pos, g.player.pos])

## Clique enquanto a camera mostra a ponte: nao abre portal em lugar estranho.
func _glance() -> void:
	_room(_find("5.4B"))
	g.player.pos = Vector2(300, 232)
	_frame(30)
	g.block_objects.pull(0)
	_frame(90)
	var seen: float = g.cam_x
	var fall: Array = g.blocks.room.alavanca[0][3]
	if absf(seen - (fall[0] + fall[2] * 0.5)) > 120.0:
		_bug("a camera nao mostrou a ponte", str(seen))
	g.input._pointer_down(5, Vector2(240, 150))
	if not g.drag.is_empty() and absf(g.drag.start.x - g.player.pos.x) > 330.0:
		_bug("arrasto comeca longe do mago durante a vista da camera", str(g.drag.start))
	g.drag = {}
	_frame(120)
	if absf(g.cam_x - g.block_camera.target()) > 3.0:
		_bug("a camera nao voltou", str(g.cam_x))

## Sair da sala no meio de tudo: nada da sala velha aparece na nova.
func _through() -> void:
	_room(_find("5.4B"))
	g.block_objects.pull(0)
	g.jump_queued = true
	g.player.pos.x = g.room_width - 20.0
	g.input._pointer_down(5, Vector2(240, 150))
	_frame(1)
	if not g.drag.is_empty() or not g.projectiles.is_empty() or g.block_camera.looking() or g.portals.blue.active:
		_bug("sobra da sala anterior", "")

func _play(i: int, turn: int) -> void:
	_room(i)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5000 + turn * 1000 + i
	var cod: String = g.blocks.room.cod
	var o = g.block_objects
	var stuck := {}
	var drag := -1
	var to := Vector2.ZERO
	for f in 1500:
		if f % 40 == 0:
			g.joy_x = [-1.0, 0.0, 1.0, 1.0][rng.randi() % 4]
		if rng.randf() < 0.04:
			g.jump_queued = true
		g.cast_held_touch = rng.randf() < 0.05
		if rng.randf() < 0.01: # em qualquer canto da sala, para ver tudo
			var spot := Vector2(rng.randf_range(20, g.room_width - 60), rng.randf_range(60, 232))
			if not _buried(spot, g.player.size) and not g.mage_death.active():
				g.player.pos = spot
				g.camera_sys._snap_camera()
		if rng.randf() < 0.004 and not o.levers.is_empty():
			var k: int = rng.randi() % o.levers.size()
			if o.levers[k] <= 0.0:
				o.pull(k)
		var things: Array = o.boxes.map(func(b: Dictionary) -> Vector2: return b.pos + Vector2(0, -10))
		for e in g.enemies:
			things.append(e.pos + Vector2(0, -e.size.y * 0.5))
		var me: Vector2 = g.player.pos + Vector2(0, -14)
		if drag < 0 and rng.randf() < 0.07:
			var from: Vector2 = me if things.is_empty() or rng.randf() < 0.4 else things[rng.randi() % things.size()]
			to = me + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(20, 262)
			if not things.is_empty() and rng.randf() < 0.5:
				to = things[rng.randi() % things.size()] + Vector2(rng.randf_range(-15, 15), rng.randf_range(-40, 10))
			g.input._pointer_down(3, g.get_canvas_transform() * from)
			drag = rng.randi_range(0, 12)
		elif drag > 0:
			drag -= 1
			g.input._pointer_move(3, g.get_canvas_transform() * to)
		elif drag == 0:
			drag = -1
			g.input._pointer_up(3, g.get_canvas_transform() * to)
		_frame()
		if g.state != "playing" or g.blocks.index != i:
			_room(i)
			stuck.clear()
			continue
		var bodies := {"mago": g.player}
		for k in g.enemies.size():
			if not g.enemies[k].dead and g.enemies[k].kind in ["goblin", "skeleton", "cultist", "hound", "guardian"]:
				bodies["%s %d" % [g.enemies[k].kind, k]] = g.enemies[k]
		for k in o.boxes.size():
			bodies["caixa %d" % k] = o.boxes[k]
		for name in bodies:
			var b: Dictionary = bodies[name]
			if not b.pos.is_finite() or b.pos.x < 0.0 or b.pos.x > g.room_width or b.pos.y < 20.0 or b.pos.y > 360.0:
				_bug("%s: %s fora do mundo" % [cod, name], "rodada %d quadro %d %s" % [turn, f, b.pos])
			stuck[name] = stuck.get(name, 0) + 1 if _buried(b.pos, b.size) and not g.mage_death.active() else 0
			if stuck[name] == 30:
				_bug("%s: %s enterrado" % [cod, name], "rodada %d quadro %d %s" % [turn, f, b.pos])
		if g.player.hp > 4.0 or (g.player.hp <= 0.0 and not g.mage_death.active()):
			_bug("%s: coracoes errados" % cod, "%s quadro %d" % [g.player.hp, f])
		if g.projectiles.size() > 60 or g.particles.size() > 400:
			_bug("%s: tiros ou particulas demais" % cod, "%d %d" % [g.projectiles.size(), g.particles.size()])
		if g.blocks.charges > g.blocks.max_charges or g.blocks.charges < 0:
			_bug("%s: cargas erradas" % cod, str(g.blocks.charges))
		if not is_finite(g.cam_x) or absf(g.cam_x - g.player.pos.x) > g.view_w and not g.block_camera.looking() and stuck.get("longe", 0) > 60:
			_bug("%s: camera perdida" % cod, "%s mago %s" % [g.cam_x, g.player.pos])
		stuck["longe"] = stuck.get("longe", 0) + 1 if absf(g.cam_x - g.player.pos.x) > g.view_w * 0.5 and not g.block_camera.looking() else 0
