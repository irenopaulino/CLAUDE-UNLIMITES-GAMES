extends RefCounted
## Camera sidescroller: zona morta, lookahead, vertical calma, corte em portal.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Balance = preload("res://scripts/core/balance.gd")
const RoomData = preload("res://scripts/rooms/room_data.gd")

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


func _snap_camera() -> void:
	if g.blocks.on():
		g.block_camera.jump()
		return
	g.cam_look = float(g.player.face) * 40.0
	var start: float = g.player.pos.x + g.cam_look
	g.cam_x = clampf(start, minf(240.0, g.room_width * 0.5), maxf(g.room_width - 240.0, g.room_width * 0.5))
	g.cam_y = clampf((g.player.pos.y - 232.0) * 0.35, -20.0, 8.0)

func _update_camera(delta: float) -> void:
	if g.blocks.on():
		g.block_camera.update(delta)
		_place(delta)
		return
	var look_target = clampf(g.player.vel.x * 0.42, -72.0, 72.0) + float(g.player.face) * 22.0
	g.cam_look = lerpf(g.cam_look, look_target, 1.0 - exp(-delta * 2.6))
	var focus: float = g.player.pos.x + g.cam_look
	if g.room_guard == "boss" and g.boss_started and not g.boss_defeated:
		for e in g.enemies:
			if e.kind == "boss" and not e.dead:
				focus = lerpf(g.player.pos.x, e.pos.x, 0.32)
	var target = g.cam_x
	if focus > g.cam_x + 36.0:
		target = focus - 36.0
	elif focus < g.cam_x - 36.0:
		target = focus + 36.0
	target = clampf(target, minf(240.0, g.room_width * 0.5), maxf(g.room_width - 240.0, g.room_width * 0.5))
	if absf(target - g.cam_x) > 230.0:
		g.cam_x = target # teleporte: corte seco
	else:
		g.cam_x = lerpf(g.cam_x, target, 1.0 - exp(-delta * 4.2))
	var y_target = clampf((g.player.pos.y - 232.0) * 0.35, -20.0, 8.0)
	if not g.player.grounded and g.player.vel.y > 260.0:
		y_target = 14.0
	g.cam_y = lerpf(g.cam_y, y_target, 1.0 - exp(-delta * 2.2))
	_place(delta)

func _place(delta: float) -> void:
	if g.blocks.on() and g.shake < 2.0: # em blocos so golpe e queda pesada tremem
		g.shake = 0.0
	g.shake = maxf(0.0, g.shake - delta * 9.0)
	var offset = Vector2(randf_range(-g.shake, g.shake), randf_range(-g.shake, g.shake)) if g.shake > 0.05 else Vector2.ZERO
	g.camera.position = Vector2(g.cam_x, 135.0 + g.cam_y) + offset
