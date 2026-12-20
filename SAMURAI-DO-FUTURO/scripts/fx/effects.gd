extends RefCounted
## Game feel: particulas direcionais, poeira, faiscas, arcos de corte,
## fantasmas do dash, shake direcional, hit-stop. (juice.gd do framework
## como ideia; implementacao propria, timings do HTML.)

var g: Node2D

func _init(game: Node2D) -> void:
	g = game

func add_shake(dx: float, dy: float) -> void:
	g.shake_x += dx
	g.shake_y += dy

func burst(x: float, y: float, n: int, color: Color, dir: float = 0.0) -> void:
	for i in range(n):
		g.parts.append({
			"x": x, "y": y,
			"vx": dir * randf_range(1.5, 6.0) if dir != 0.0 else randf_range(-3.0, 3.0),
			"vy": -randf() * 5.0 + (1.5 if dir != 0.0 else 0.0),
			"life": randf_range(22.0, 40.0), "c": color, "w": 4.0, "h": 4.0, "grav": 0.25})

func sparks(x: float, y: float, n: int, color: Color, dir: float) -> void:
	for i in range(n):
		g.parts.append({
			"x": x, "y": y, "vx": dir * randf_range(3.0, 9.0),
			"vy": randf_range(-2.5, 2.5), "life": randf_range(10.0, 19.0),
			"c": color, "w": 9.0, "h": 3.0, "grav": 0.12})

func dust(x: float, y: float, n: int) -> void:
	for i in range(n):
		g.parts.append({
			"x": x + randf_range(-11.0, 11.0), "y": y,
			"vx": randf_range(-1.3, 1.3), "vy": -randf() * 1.4,
			"life": randf_range(16.0, 28.0), "c": Color(0.4314, 0.9059, 1.0000),
			"w": 6.0, "h": 4.0, "grav": -0.02})

func spawn_arc(def: Dictionary) -> void:
	var p: Dictionary = g.p
	g.arcs.append({
		"x": p.x + 14.0 + p.face * 8.0, "y": p.y + 24.0, "face": p.face,
		"t": 0, "life": 11, "a0": def.arc[0], "a1": def.arc[1],
		"r": 66.0 if def == g.Balance.ATK["3"] else 58.0})

func update() -> void:
	g.shake_x *= 0.8
	g.shake_y *= 0.8
	var alive: Array = []
	for q in g.parts:
		q.x += q.vx
		q.y += q.vy
		q.vy += q.grav
		q.life -= 1.0
		if q.life > 0.0:
			alive.append(q)
	g.parts = alive
	var arcs: Array = []
	for a in g.arcs:
		a.t += 1
		if a.t < a.life:
			arcs.append(a)
	g.arcs = arcs
	var ghosts: Array = []
	for gh in g.ghosts:
		gh.life -= 1
		if gh.life > 0:
			ghosts.append(gh)
	g.ghosts = ghosts
