extends RefCounted
## Touch multitouch nos botoes da tela (mesmas acoes do teclado/gamepad).

const Renderer := preload("res://scripts/render/renderer.gd")

var g: Node2D
var _touches: Dictionary = {} # index -> nome do botao

func _init(game: Node2D) -> void:
	g = game

func handle(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_press(event.position, event.index)
		else:
			_release(event.index)
	elif event is InputEventScreenDrag:
		var name := _button_at(event.position)
		var old: String = _touches.get(event.index, "")
		if name != old:
			if old != "":
				g.touch_held[old] = false
				if old == "jump":
					g.player_ctl.jump_release()
			_touches[event.index] = name
			if name != "":
				_activate(name)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press(event.position, -1)
		else:
			_release(-1)

func _button_at(pos: Vector2) -> String:
	for name in Renderer.BUTTONS:
		if (Renderer.BUTTONS[name][0] as Rect2).has_point(pos):
			return name
	return ""

func _press(pos: Vector2, index: int) -> void:
	if g.state == "intro" or g.state == "win":
		g.start_game()
		return
	var name := _button_at(pos)
	_touches[index] = name
	if name != "":
		_activate(name)

func _release(index: int) -> void:
	var name: String = _touches.get(index, "")
	_touches.erase(index)
	if name != "":
		g.touch_held[name] = false
		if name == "jump":
			g.player_ctl.jump_release()

func _activate(name: String) -> void:
	g.touch_held[name] = true
	match name:
		"jump": g.player_ctl.do_jump()
		"katana": g.combat.do_katana()
		"kick": g.combat.do_kick()
		"shuriken": g.combat.do_shuriken()
		"dash": g.player_ctl.do_dash()
		"pause": g.toggle_pause()
		"mute": g.toggle_mute()
