extends RefCounted
## Acoes nomeadas (teclado + gamepad); touch entra pelos botoes na tela
## (pointer_input.gd) chamando as mesmas funcoes. Ideia do controls.gd
## do framework, reimplementada para este jogo.

static func setup() -> void:
	_key("move_left", [KEY_A, KEY_LEFT])
	_key("move_right", [KEY_D, KEY_RIGHT])
	_key("jump", [KEY_SPACE, KEY_W, KEY_UP])
	_key("katana", [KEY_J, KEY_Z])
	_key("kick", [KEY_F, KEY_U, KEY_SHIFT])
	_key("shuriken", [KEY_K, KEY_X])
	_key("dash", [KEY_L, KEY_C])
	_key("pause", [KEY_P, KEY_ESCAPE])
	_key("mute", [KEY_M])
	_key("confirm", [KEY_ENTER, KEY_SPACE])
	_pad("jump", JOY_BUTTON_A)
	_pad("katana", JOY_BUTTON_X)
	_pad("kick", JOY_BUTTON_Y)
	_pad("shuriken", JOY_BUTTON_B)
	_pad("dash", JOY_BUTTON_RIGHT_SHOULDER)
	_pad("pause", JOY_BUTTON_START)
	_pad("move_left", JOY_BUTTON_DPAD_LEFT)
	_pad("move_right", JOY_BUTTON_DPAD_RIGHT)

static func _key(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)

static func _pad(action: String, button: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)
