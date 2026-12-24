extends RefCounted
## Registra as acoes nomeadas do InputMap (PC, gamepad e base para console).
## A logica do jogo so conhece nomes de acoes, nunca teclas soltas.
##
## Controles refinados (iguais ao HTML): um arrasto de mouse/toque cria o
## par de portais (tratado em main.gd); magia tem mira automatica; no
## gamepad, LB/RB/LT/RT abrem o par na direcao do analogico direito.

static func _key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	return e

static func _mouse(button: MouseButton) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = button
	return e

static func _pad_button(button: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = button
	return e

static func _pad_axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = value
	return e

static func _bind(action: StringName, events: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.18)
	for e in events:
		if not InputMap.action_has_event(action, e):
			InputMap.action_add_event(action, e)

static func setup() -> void:
	_bind(&"move_left", [_key(KEY_A), _key(KEY_LEFT), _pad_axis(JOY_AXIS_LEFT_X, -1.0), _pad_button(JOY_BUTTON_DPAD_LEFT)])
	_bind(&"move_right", [_key(KEY_D), _key(KEY_RIGHT), _pad_axis(JOY_AXIS_LEFT_X, 1.0), _pad_button(JOY_BUTTON_DPAD_RIGHT)])
	_bind(&"jump", [_key(KEY_SPACE), _key(KEY_W), _key(KEY_UP), _pad_button(JOY_BUTTON_A)])
	# Magia com mira automatica: F/J ou clique direito/do meio; X no gamepad.
	_bind(&"cast", [_key(KEY_F), _key(KEY_J), _mouse(MOUSE_BUTTON_RIGHT), _mouse(MOUSE_BUTTON_MIDDLE), _pad_button(JOY_BUTTON_X)])
	# Gamepad: ombros/gatilhos abrem o par de portais (azul no mago,
	# laranja na mira do analogico direito).
	_bind(&"portal_pair", [_pad_button(JOY_BUTTON_LEFT_SHOULDER), _pad_button(JOY_BUTTON_RIGHT_SHOULDER),
		_pad_axis(JOY_AXIS_TRIGGER_LEFT, 1.0), _pad_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)])
	_bind(&"close_portals", [_key(KEY_R), _pad_button(JOY_BUTTON_B), _pad_button(JOY_BUTTON_BACK)])
	_bind(&"pause", [_key(KEY_P), _key(KEY_ESCAPE), _pad_button(JOY_BUTTON_START)])
	_bind(&"confirm", [_key(KEY_ENTER), _key(KEY_KP_ENTER), _key(KEY_SPACE), _pad_button(JOY_BUTTON_A), _pad_button(JOY_BUTTON_START)])
	_bind(&"help", [_key(KEY_H)])
	# Analogico direito: mira (reticulo) no gamepad/console.
	_bind(&"aim_left", [_pad_axis(JOY_AXIS_RIGHT_X, -1.0)])
	_bind(&"aim_right", [_pad_axis(JOY_AXIS_RIGHT_X, 1.0)])
	_bind(&"aim_up", [_pad_axis(JOY_AXIS_RIGHT_Y, -1.0)])
	_bind(&"aim_down", [_pad_axis(JOY_AXIS_RIGHT_Y, 1.0)])
