extends Node
## Maps keyboard and multitouch into game-defined names; no genre-specific logic.
var touch_regions: Dictionary = {}
var touches: Dictionary = {}
var bindings: Dictionary = {}
var previous: Dictionary = {}

func bind(name: String, keys: Array, rect := Rect2()):
	bindings[name] = keys
	if rect.has_area():
		touch_regions[name] = rect

func _input(event):
	if event is InputEventScreenTouch:
		if event.pressed:
			touches[event.index] = event.position
		else:
			touches.erase(event.index)
	elif event is InputEventScreenDrag:
		touches[event.index] = event.position

func held(name: String) -> bool:
	for key in bindings.get(name, []):
		if Input.is_physical_key_pressed(key):
			return true
	if touch_regions.has(name):
		for p in touches.values():
			if touch_regions[name].has_point(p):
				return true
	return false

func pressed(name: String) -> bool:
	return held(name) and not previous.get(name, false)

func commit_frame():
	for key in bindings:
		previous[key] = held(key)
