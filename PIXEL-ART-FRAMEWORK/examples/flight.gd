extends RefCounted
## Example mechanic B: flight / boost, no gravity or platform collision.
var pos := Vector2(56, 100)
var face := 1

func reset(_terrain: Array):
	pos = Vector2(56,100)

func update(dt: float, controls: Node):
	var direction := Vector2(float(controls.held("right"))-float(controls.held("left")), float(controls.held("down"))-float(controls.held("up")))
	if direction.x != 0:
		face = signi(int(direction.x))
	pos += direction.normalized() * (180.0 if controls.held("action") else 95.0) * dt
	pos.x = clampf(pos.x,13,1980)
	pos.y = clampf(pos.y,50,185)
