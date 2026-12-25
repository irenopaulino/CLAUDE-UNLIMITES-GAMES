extends RefCounted
## Mouse/toque: arrasto do par de portais, analogico virtual, botoes touch.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Balance = preload("res://scripts/core/balance.gd")
const RoomData = preload("res://scripts/rooms/room_data.gd")

var g: Node2D
const SEEN := 10            # quadros (0,17 s) em que ainda vale onde o mago apareceu
const CATCH := 18.0         # no ar, folga do dedo em volta dele
const TAP_SLOP := 14.0      # px de jogo que o dedo pode escorregar num toque

var trail: Array = []         # onde o mago apareceu na tela, do mais velho ao mais novo
var touched: Dictionary = {}  # dedo -> botao que ele segura

func _init(game: Node2D) -> void:
	g = game


func _screen_to_world(screen_pos: Vector2) -> Vector2:
	return g.get_canvas_transform().affine_inverse() * screen_pos

## Guarda onde ele esta sendo visto: e para la que o dedo vai.
func remember_mage() -> void:
	trail.append(g.get_canvas_transform() * (g.player.pos + Vector2(0, -13.5)))
	if trail.size() > SEEN:
		trail.pop_front()

## No ar ele cai e a tela desliza: quando o dedo chega, ele ja saiu dali. Vale ter
## tocado onde ele apareceu ha pouco. Caixa, inimigo e tiro debaixo do dedo vem antes.
func _caught_in_air(screen_pos: Vector2) -> bool:
	if not g.blocks.on() or g.player.grounded or _on_thing(_screen_to_world(screen_pos)):
		return false
	var reach: float = CATCH * g.get_canvas_transform().get_scale().x
	for at in trail:
		if at.distance_to(screen_pos) <= reach:
			return true
	return false

func _on_thing(at: Vector2) -> bool:
	for b in g.block_objects.boxes:
		if at.distance_to(b.pos + Vector2(0, -10)) < 20.0:
			return true
	for e in g.enemies:
		if not e.dead and at.distance_to(e.pos + Vector2(0, -e.size.y * 0.5)) < maxf(20.0, e.size.y * 0.6):
			return true
	for s in g.projectiles:
		if at.distance_to(s.pos) < 20.0:
			return true
	return false

func _touch_ui_hit(screen_pos: Vector2) -> bool:
	# Toques nos botoes/analogico nao viram arrasto de portal.
	if not g.touch_layer.visible:
		return false
	for c in [g.stick, g.btn_jump, g.btn_cast, g.btn_pause]:
		if Rect2(c.position, c.size).has_point(screen_pos):
			return true
	return false

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var code = (event as InputEventKey).physical_keycode
		if g.state == "paused":
			if code == KEY_A:
				var opts = [0.8, 1.2, 1.6]
				g.ui._set_assist(opts[(opts.find(g.assist_portal_life) + 1) % 3])
				g.audio.sfx("gem")
				g.ui._show_pause()
				return
			if g.blocks.on():
				if code == KEY_R:
					g.blocks.load_room(g.blocks.index)
					g.ui._resume_game()
				return
			if code >= KEY_0 and code <= KEY_8:
				g.rooms._load_room(code - KEY_0)
				g.ui._resume_game()
				return
		elif g.state == "hint":
			if code == KEY_S and g.hint_can_skip:
				g.rooms._skip_room()
				return
			if code in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				g.ui._resume_game()
				return
		elif g.state == "roomclear":
			if code in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				g.rooms._continue_room_clear()
				return
	if event is InputEventScreenTouch:
		g.touch_ui_wanted = true
		g.ui._update_touch_visibility()
		g.aim_mode = "touch"
		if _touch_button(event.index, event.position, event.pressed):
			return
		if event.canceled and not g.drag.is_empty() and int(g.drag.id) == event.index:
			g.drag = {} # ligacao ou gesto do aparelho nao e soltar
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
			g.cast_held_mouse = event.pressed # PC: clique direito = magia
	elif event is InputEventMouseMotion:
		if not g.drag.is_empty() and int(g.drag.id) == -1:
			_pointer_move(-1, event.position)
		else:
			g.aim_mode = "mouse"
			g.aim_point = _screen_to_world(event.position)

## Botao do Godot so escuta mouse, e a emulacao fica desligada para o dedo nao
## contar duas vezes. Aqui cada dedo aperta o seu botao: anda e pula junto.
func _touch_button(id: int, at: Vector2, down: bool) -> bool:
	if down:
		var buttons: Array = [g.btn_jump, g.btn_cast, g.btn_pause] if g.touch_layer.visible else []
		if g.overlay.visible:
			buttons = g.overlay_buttons.find_children("*", "Button", true, false)
		for b in buttons:
			if not b.is_queued_for_deletion() and b.get_global_rect().has_point(at):
				touched[id] = b
				g.ui.skin.hold(b, true)
				b.button_down.emit()
				return true
		return false
	if not touched.has(id):
		return false
	var held: Variant = touched[id]
	touched.erase(id)
	if is_instance_valid(held) and not held.is_queued_for_deletion():
		g.ui.skin.hold(held, false)
		held.button_up.emit()
		if held.is_visible_in_tree() and held.get_global_rect().has_point(at):
			held.pressed.emit()
	return true

func _pointer_down(id: int, screen_pos: Vector2) -> void:
	if g.state in ["title", "help", "gameover", "win"]:
		# Toque/clique fora dos botoes do painel tambem comeca (como no HTML).
		if not Rect2(g.overlay.position, g.overlay.size).has_point(screen_pos):
			g.blocks.start(g.blocks.saved_room())
		return
	if g.state == "roomclear":
		if not Rect2(g.overlay.position, g.overlay.size).has_point(screen_pos):
			g.rooms._continue_room_clear()
		return
	if g.state == "hint":
		if not Rect2(g.overlay.position, g.overlay.size).has_point(screen_pos):
			g.ui._resume_game()
		return
	if g.state != "playing" or g.input_lock > 0.0:
		return
	if g.mage_death.active():
		g.player.death.skip = true
	if _touch_ui_hit(screen_pos):
		# Analogico: comeca a andar; botoes cuidam de si via sinais.
		if Rect2(g.stick.position, g.stick.size).has_point(screen_pos) and g.joy_touch_id == -99:
			g.joy_touch_id = id
			_update_joy(screen_pos)
		return
	if not g.drag.is_empty() or g.mage_death.active():
		return
	if g.blocks.on() and g.block_camera.looking(): # o dedo caiu na vista da ponte, longe do mago: so traz a camera
		g.block_camera.stop_looking()
		return
	var world = _screen_to_world(screen_pos)
	# Comecou o arrasto em cima de um portal existente? Move so ele.
	var mode = "pair"
	# (na fase em blocos nao: seria um segundo portal no mesmo pulo)
	if g.blocks.on():
		pass
	elif g.portals.blue.active and world.distance_to(g.portals.blue.pos) <= 38.0:
		mode = "blue"
	elif g.portals.orange.active and world.distance_to(g.portals.orange.pos) <= 38.0:
		mode = "orange"
	var on_top: bool = g.blocks.on() and world.distance_to(g.player.pos + Vector2(0, -13.5)) <= 25.0
	if not on_top and _caught_in_air(screen_pos):
		on_top = true
		world = g.player.pos + Vector2(0, -13.5) # como se o dedo tivesse chegado a tempo
	g.drag = {"id": id, "start": world, "current": world, "screen": screen_pos, "pressed_at": screen_pos, "moved": false, "mode": mode,
		"on_top": on_top}

func _pointer_move(id: int, screen_pos: Vector2) -> void:
	if id == g.joy_touch_id:
		_update_joy(screen_pos)
	if not g.drag.is_empty() and int(g.drag.id) == id:
		g.drag.screen = screen_pos
		g.drag.current = _screen_to_world(screen_pos)
		var walked: float = g.drag.start.distance_to(g.drag.current)
		if g.blocks.on():
			walked = 0.0 if _is_tap(g.drag, screen_pos) else TAP_SLOP
		if walked > 9.0:
			g.drag.moved = true

## Toque ou clique sem arrastar. Medido na tela: a camera andando nao conta.
func _is_tap(d: Dictionary, screen_pos: Vector2) -> bool:
	return not d.moved and d.pressed_at.distance_to(screen_pos) / g.get_canvas_transform().get_scale().x < TAP_SLOP

func _pointer_up(id: int, screen_pos: Vector2) -> void:
	if id == g.joy_touch_id:
		g.joy_touch_id = -99
		g.joy_x = 0.0
		g.stick.queue_redraw()
	if g.drag.is_empty() or int(g.drag.id) != id:
		return
	var d = g.drag
	g.drag = {}
	Engine.time_scale = 1.0
	if g.state != "playing":
		return
	d.current = _screen_to_world(screen_pos)
	var tapped: bool = g.blocks.on() and _is_tap(d, screen_pos) # clique solto nao abre portal
	if d.mode != "pair":
		if d.moved:
			var other: Vector2 = g.portals.orange.pos if d.mode == "blue" else g.portals.blue.pos
			g.portals[d.mode].pos = g.portal._assist_point(g.portal._snap_target(d.current), other)
			g.portals.life = g.assist_portal_life
			g.player.portal_inside = false
			for e in g.enemies:
				e.portal_inside = false
			g.audio.sfx("portal")
	elif d.moved and d.start.distance_to(d.current) < 20.0:
		g.ui._show_message("Arrasto cancelado — portais mantidos", 1.4)
	elif not tapped and (d.moved or d.start.distance_to(d.current) >= 14.0):
		if g.portal._place_pair(d.start, d.current) and d.get("on_top", false):
			g.portal.enter_clicked()
	else:
		var now = Time.get_ticks_msec()
		if now - g.last_tap_msec < 380:
			g.portal._close_portals()
			g.last_tap_msec = 0
		else:
			g.last_tap_msec = now
			g.ui._show_message("Arraste para criar os portais", 1.6)

func _update_joy(screen_pos: Vector2) -> void:
	var center = g.stick.position + g.stick.size * 0.5
	var v = (screen_pos - center) / (g.stick.size.x * 0.5)
	if v.length() > 1.0:
		v = v.normalized()
	# So horizontal: pular e no botao PULAR, sem acidente na diagonal.
	g.joy_x = 0.0 if absf(v.x) < 0.15 else v.x
	g.stick.queue_redraw()
