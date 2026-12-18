extends RefCounted
## Example mechanic A: walking / jumping. All coordinates in native visual pixels.
var pos := Vector2(56, 196)
var velocity := Vector2.ZERO
var grounded := false
var face := 1
var floor_rects: Array[Rect2] = []

func reset(terrain: Array):
	pos = Vector2(56,190)
	velocity = Vector2.ZERO
	grounded = false
	floor_rects.clear()
	for r in terrain:
		floor_rects.append(Rect2(r[0]*.5,r[1]*.5,r[2]*.5,r[3]*.5))

func update(dt: float, controls: Node):
	var axis := float(controls.held("right"))-float(controls.held("left"))
	if axis != 0:
		face = int(axis)
	velocity.x = axis * 115
	if grounded and controls.pressed("action"):
		velocity.y = -245
		grounded = false
	velocity.y += 690*dt
	var past := pos + Vector2(0,8)
	pos += velocity * dt
	pos.x = clampf(pos.x, 13, 1980)
	var foot := pos + Vector2(0,8)
	grounded = false
	for r in floor_rects:
		if velocity.y >= 0 and past.y <= r.position.y+.5 and foot.y >= r.position.y and pos.x+9 > r.position.x and pos.x-9 < r.end.x:
			pos.y = r.position.y-8
			velocity.y = 0
			grounded = true
			break
	if pos.y > 350:
		pos = Vector2(56,190)
		velocity = Vector2.ZERO
