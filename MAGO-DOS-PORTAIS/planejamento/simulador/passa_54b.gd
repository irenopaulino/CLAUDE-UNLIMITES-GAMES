extends SceneTree
## Joga a 5.4B inteira pelos controles de toque, com atraso e mira tortos como os de gente.
## ERRO=0 (robo), 1 (treinado), 2 (medio), 3 (novato)   VEZES=40
const DT := 1.0 / 60.0
var g: Node2D
var n := 0
var rng := RandomNumberGenerator.new()
var bad := 1.0

func _initialize() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)

func _process(_d: float) -> bool:
	n += 1
	if n < 4:
		return false
	g.set_physics_process(false)
	bad = float(OS.get_environment("ERRO"))
	rng.seed = 11
	var times := maxi(1, int(OS.get_environment("VEZES")))
	var ends := {}
	var bridge := 0
	var crossing := 0
	for t in times:
		var r := _try()
		ends[r] = ends.get(r, 0) + 1
	print("ERRO %d: %s" % [bad, ends])
	quit()
	return true

func _frame(count: int = 1) -> void:
	for i in count:
		g.input_lock = 0.0
		g._physics_process(DT)
		g.camera.force_update_scroll()

func _late(s: float) -> int: # atraso em quadros
	return maxi(0, int(absf(rng.randfn(0.0, s * bad)) * 60.0))

func _drag(from: Vector2, to: Vector2, frames: int) -> void:
	var miss := Vector2(rng.randfn(0.0, 6.0 * bad), rng.randfn(0.0, 6.0 * bad))
	var t: Transform2D = g.get_canvas_transform()
	g.input._pointer_down(3, t * from)
	for i in frames:
		g.input._pointer_move(3, t * from.lerp(to + miss, (i + 1.0) / frames))
		_frame()
	g.input._pointer_up(3, g.get_canvas_transform() * (to + miss))

func _walk(x: float) -> void:
	for i in 400:
		if absf(g.player.pos.x - x) < 4.0:
			break
		g.joy_x = signf(x - g.player.pos.x)
		_frame()
	g.joy_x = 0.0
	_frame(2)

func _me() -> Vector2:
	return g.player.pos + Vector2(0, -14)

## Corre, pula, abre o portal de si mesmo para `to`; se nao chegar, pula de novo e abre outro.
func _leap(goal: float, land: float, twice: bool, room: int) -> bool:
	var hits: int = g.blocks.hits
	g.joy_x = 1.0
	g.jump_queued = true
	_frame(20 + _late(0.06)) # reacao de gente
	var far: float = minf(goal, minf(g.player.pos.x + 250.0, g.cam_x + g.view_w * 0.5 - 24.0)) # so onde ele enxerga
	_drag(_me(), Vector2(far, 120.0), 10)
	if twice:
		_frame(4 + _late(0.05))
		if goal - g.player.pos.x > 90.0:
			_drag(_me(), Vector2(minf(goal, g.player.pos.x + 250.0), 120.0), 10)
	for i in 240:
		if g.blocks.index != room or g.blocks.hits != hits or g.state != "playing":
			break
		if g.player.grounded and absf(g.player.pos.y - land) < 2.0 and i > 2:
			g.joy_x = 0.0
			break
		if i == 6 + _late(0.05) and not g.player.grounded and g.player.pos.x < goal - 30.0:
			g.jump_queued = true
		g.joy_x = 0.0 if absf(g.player.pos.x - goal) < 6.0 and g.player.pos.x > goal - 6.0 and land > 0.0 else signf(goal - g.player.pos.x)
		_frame()
	g.joy_x = 0.0
	return g.blocks.hits == hits

func _try() -> String:
	for i in g.blocks.Data.ROOMS.size():
		if g.blocks.Data.ROOMS[i].cod == "5.4B":
			g.blocks.start(i)
	var room: int = g.blocks.index
	var o = g.block_objects
	var b: Dictionary = o.boxes[0]
	_frame(20)
	_walk(372.0)
	_drag(b.pos + Vector2(0, -10), Vector2(605, 180), 12) # joga a caixa na lava
	_frame(90)
	if not b.floating:
		return "1 caixa nao foi"
	_walk(385.0)
	if not _leap(b.pos.x, 226.0, false, room) or not o.player_on_box():
		return "2 nao pousou na caixa"
	_frame(20)
	var hook: Array = g.blocks.room.alavanca[0]
	_drag(_me() + Vector2(28, 0), Vector2(730, 91), 12) # portal na fresta
	_frame(2)
	g.cast_held_touch = true
	_frame(30)
	g.cast_held_touch = false
	if o.levers[0] <= 0.0:
		return "3 gancho nao soltou"
	_frame(200) # olha a ponte
	var fall: Array = hook[3]
	if not _leap(fall[0] + fall[2] * 0.5, fall[1], false, room) or absf(g.player.pos.y - fall[1]) > 2.0:
		return "4 da caixa ate a ponte: lava"
	_frame(20)
	_walk(fall[0] + fall[2] - 14.0) # anda ate a beira, como qualquer um faria
	var lava: Array = g.blocks.room.buracos[0]
	if not _leap(lava[1] + 40.0, 232.0, false, room):
		return "5 da ponte ate a margem: lava"
	g.joy_x = 1.0
	_frame(240)
	return "PASSOU" if g.blocks.index != room else "6 parou antes da porta"
