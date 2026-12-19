extends RefCounted
## Fisica AABB identica a do HTML (solidos + grades fechadas).

var g: Node2D

func _init(game: Node2D) -> void:
	g = game

static func overlap(ax: float, ay: float, aw: float, ah: float, bx: float, by: float, bw: float, bh: float) -> bool:
	return ax < bx + bw and ax + aw > bx and ay < by + bh and ay + ah > by

func collide(o: Dictionary) -> void:
	o.ground = false
	var all: Array = g.solids.duplicate()
	for gate in g.gates:
		if not gate.open:
			all.append(gate.rect)
	for s in all:
		if overlap(o.x, o.y, o.w, o.h, s.position.x, s.position.y, s.size.x, s.size.y):
			var prev_bottom: float = o.y + o.h - o.vy
			if o.vy >= 0.0 and prev_bottom <= s.position.y + 14.0:
				o.y = s.position.y - o.h
				o.vy = 0.0
				o.ground = true
			elif o.vy < 0.0 and o.y - o.vy >= s.position.y + s.size.y - 14.0:
				o.y = s.position.y + s.size.y
				o.vy = 0.0
			elif o.vx > 0.0 and o.x + o.w - o.vx <= s.position.x + 14.0:
				o.x = s.position.x - o.w
			elif o.vx < 0.0 and o.x - o.vx >= s.position.x + s.size.x - 14.0:
				o.x = s.position.x + s.size.x
			else:
				o.y = s.position.y - o.h
				o.vy = 0.0
				o.ground = true

static func approach(v: float, target: float, step: float) -> float:
	if v < target:
		return minf(target, v + step)
	return maxf(target, v - step)
