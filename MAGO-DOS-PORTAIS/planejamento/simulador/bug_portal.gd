extends SceneTree
## Milhares de travessias sorteadas: ninguem pode sair do portal dentro de pedra
## nem ser jogado para longe. godot --headless --path . -s planejamento/simulador/bug_portal.gd
var g: Node2D
var n := 0
func _initialize() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
func _process(_d: float) -> bool:
	n += 1
	if n < 4:
		return false
	g.set_physics_process(false)
	g.ui._start_game()
	var rng := RandomNumberGenerator.new()
	rng.seed = int(OS.get_environment("SEMENTE")) if OS.has_environment("SEMENTE") else 7
	var crossed := 0
	var bad := 0
	for room in range(0, 19):
		if room < 9:
			g.rooms._load_room(room)
		else:
			g.blocks.load_room(room - 9)
		g.enemies.clear()
		for i in range(1200):
			var p: Dictionary = g.player
			p.pos = Vector2(rng.randf_range(30, g.room_width - 30), rng.randf_range(60, 232))
			p.vel = Vector2([-150.0, 0.0, 150.0][rng.randi() % 3], rng.randf_range(-338, 540))
			if not _free(p):
				continue
			p.grounded = true
			g.room_time = 1.3
			var center: Vector2 = p.pos + Vector2(0, -16)
			g.portal._place_pair(center, center + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(60, 265))
			p.portal_cd = 0.0
			p.portal_inside = false
			if not g.portal._check_portal_for(p, "player"):
				continue
			crossed += 1
			var before: Vector2 = p.pos
			var overlap := not _free(p)
			g.physics._move_entity(p, 1.0 / 60.0, true)
			if overlap or before.distance_to(p.pos) > 24.0:
				bad += 1
				print("sala %d: saiu em %s, vel %s, foi para %s, sobreposto %s" % [room, before, p.vel, p.pos, overlap])
	print("travessias %d, presas ou arremessadas %d" % [crossed, bad])
	quit(0 if bad == 0 and crossed > 1000 else 1)
	return true
func _free(p: Dictionary) -> bool:
	var body: Rect2 = g.physics._entity_rect(p).grow(-0.6)
	for s in g.solids:
		if body.intersects(s):
			return false
	return true
