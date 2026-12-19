extends RefCounted
## Mago: mira, movimento sem inercia, pulo, dano e respawn.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Balance = preload("res://scripts/core/balance.gd")
const RoomData = preload("res://scripts/rooms/room_data.gd")

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


func _update_aim() -> void:
	var center: Vector2 = g.player.pos + Vector2(0, -16)
	var pad = Vector2(
		Input.get_action_strength("aim_right") - Input.get_action_strength("aim_left"),
		Input.get_action_strength("aim_down") - Input.get_action_strength("aim_up"))
	if pad.length() > 0.35:
		g.aim_mode = "pad"
		g.aim_dir = pad.normalized()
		g.aim_point = center + g.aim_dir * 150.0
	elif g.aim_mode == "mouse":
		g.aim_point = g.get_global_mouse_position()
		if center.distance_to(g.aim_point) > 6.0:
			g.aim_dir = (g.aim_point - center).normalized()
	elif g.aim_mode == "keyboard":
		g.aim_dir = Vector2(g.player.face, -0.25).normalized()
		g.aim_point = center + g.aim_dir * 140.0
	if center.distance_to(g.aim_point) > Balance.PORTAL_RANGE:
		g.aim_point = center + (g.aim_point - center).normalized() * Balance.PORTAL_RANGE

func _update_player(delta: float) -> void:
	var axis = Input.get_axis("move_left", "move_right") + g.joy_x
	axis = clampf(axis, -1.0, 1.0)
	if absf(axis) < 0.12:
		axis = 0.0
	if axis != 0.0:
		g.player.face = 1 if axis > 0.0 else -1
		g.player.anim += delta * 9.0 * absf(axis)
	# Sem inercia: apertou, anda na hora; soltou, para na hora.
	# Excecoes: empurrao de dano e embalo de portal no ar.
	g.player.knock_t = maxf(0.0, g.player.knock_t - delta)
	if g.player.knock_t > 0.0:
		g.player.vel.x = move_toward(g.player.vel.x, 0.0, 900.0 * delta)
	elif g.player.grounded:
		g.player.vel.x = axis * 150.0
	elif axis != 0.0 and absf(g.player.vel.x) <= 155.0:
		g.player.vel.x = axis * 150.0
	elif axis != 0.0:
		var against = signf(g.player.vel.x) != signf(axis)
		g.player.vel.x = move_toward(g.player.vel.x, axis * 150.0, (1600.0 if against else 700.0) * delta)
	if g.player.grounded:
		g.player.coyote = 0.17
	else:
		g.player.coyote = maxf(0.0, g.player.coyote - delta)
	if g.jump_queued or Input.is_action_just_pressed("jump"):
		g.player.jump_buffer = 0.14
		g.jump_queued = false
	else:
		g.player.jump_buffer = maxf(0.0, g.player.jump_buffer - delta)
	if g.player.jump_buffer > 0.0 and g.player.coyote > 0.0:
		g.player.vel.y = -338.0
		g.player.grounded = false
		g.player.coyote = 0.0
		g.player.jump_buffer = 0.0
		g.audio.sfx("jump")
		g.player.squash = -0.22
		g.fx._burst(g.player.pos, 7, Color.html("#ccd9ff"), 55.0)
	var was_grounded: bool = g.player.grounded
	var fall_speed: float = g.player.vel.y
	g.physics._move_entity(g.player, delta, true)
	if not was_grounded and g.player.grounded and fall_speed > 190.0:
		g.player.squash = 0.26
		g.audio.sfx("land")
		g.fx._burst(g.player.pos, 10, Color.html("#aab4e8"), 70.0)
		g.shake = maxf(g.shake, 1.4)
	g.player.squash = move_toward(g.player.squash, 0.0, delta * 1.6)
	g.portal._check_portal_for(g.player, "player")
	if g.player.pos.y > 340.0:
		_damage_player(6.0, Vector2.ZERO)
		if g.state == "playing":
			g.player.pos = g.checkpoint
			g.player.vel = Vector2.ZERO
			g.camera_sys._snap_camera()
			g.ui._show_message("A magia te trouxe de volta!")
	if g.room_index == 0:
		for cx in [360.0, 650.0, 900.0, 1100.0, 1360.0, 1510.0]:
			if g.player.pos.x > cx and g.checkpoint.x < cx:
				g.checkpoint = Vector2(cx + 10.0, 232)
	elif g.room_checkpoint != null and g.player.pos.x > g.room_checkpoint.x \
			and g.checkpoint.x < g.room_checkpoint.x:
		g.checkpoint = g.room_checkpoint

func _damage_player(amount: float, knockback: Vector2) -> void:
	if g.state != "playing" or g.player.invuln > 0.0:
		return
	g.player.hp -= amount
	g.player.invuln = 1.6
	g.player.knock_t = 0.18
	g.player.vel += knockback
	g.audio.sfx("hurt")
	g.flash_a = 0.34
	g.flash_color = Color.html("#ff2a44")
	g.combo = 0
	g.combo_verbs.clear()
	g.shake = maxf(g.shake, 3.6)
	g.freeze = maxf(g.freeze, 0.045)
	g.fx._burst(g.player.pos + Vector2(0, -15), 12, Color.html("#ff7380"), 100.0)
	if g.player.hp <= 0.0:
		_die_and_respawn()

func _die_and_respawn() -> void:
	# Respawn instantaneo no checkpoint da sala, mundo continua.
	g.room_deaths += 1
	g.freeze = 0.0
	g.flash_a = 0.18
	g.player.hp = g.player.max_hp
	g.player.pos = g.checkpoint
	g.player.vel = Vector2.ZERO
	g.player.invuln = 1.6
	g.player.knock_t = 0.0
	g.portals.blue.active = false
	g.portals.orange.active = false
	g.projectiles.clear()
	g.drag = {}
	Engine.time_scale = 1.0
	g.combo = 0
	g.combo_t = 0.0
	g.combo_verbs.clear()
	g.camera_sys._snap_camera()
	g.audio.sfx("die")
	if g.room_deaths == 3 or g.room_deaths >= 5:
		g.hint_can_skip = g.room_deaths >= 5
		g.ui._show_hint()
	else:
		g.ui._show_message("De volta! Mortes na sala: %d" % g.room_deaths, 1.4)
