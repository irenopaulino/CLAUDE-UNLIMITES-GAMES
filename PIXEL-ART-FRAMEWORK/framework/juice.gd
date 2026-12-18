extends RefCounted
## Isolated screen shake, hit-stop and native-pixel particles.
var freeze_left := 0.0
var shake_left := 0.0
var shake_strength := 0.0
var particles: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()

func impact(seconds := .075, shake := 3.0, duration := .18):
	freeze_left = maxf(freeze_left, seconds)
	shake_left = maxf(shake_left, duration)
	shake_strength = shake

func burst(at: Vector2, count: int, color: Color, speed := 80.0):
	for i in range(count):
		particles.append({"pos":at,"v":Vector2.from_angle(rng.randf_range(-PI,0))*rng.randf_range(speed*.3,speed),"t":rng.randf_range(.18,.56),"col":color})
	while particles.size() > 350:
		particles.pop_front()

func tick(delta: float) -> float:
	var frozen := freeze_left > 0.0
	freeze_left = maxf(0,freeze_left-delta)
	shake_left = maxf(0,shake_left-delta)
	for i in range(particles.size()-1,-1,-1):
		var p := particles[i]
		p.t -= delta
		p.v.y += 170 * delta
		p.pos += p.v * delta
		if p.t <= 0:
			particles.remove_at(i)
	return 0.0 if frozen else delta

func shake_offset() -> Vector2:
	if shake_left <= 0:
		return Vector2.ZERO
	return Vector2(rng.randf_range(-shake_strength,shake_strength),rng.randf_range(-shake_strength,shake_strength)).round()
