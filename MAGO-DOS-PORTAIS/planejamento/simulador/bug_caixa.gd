extends SceneTree
## O mago nao pode vazar pela caixa: saida de portal, queda e pulo em volta dela, boiando na lava e no chao.
## godot --headless --path . -s planejamento/simulador/bug_caixa.gd
const DT := 1.0 / 60.0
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
	for i in g.blocks.Data.ROOMS.size():
		if g.blocks.Data.ROOMS[i].cod == "5.4B":
			g.blocks.start(i)
	var bad := 0
	var total := 0
	for floating in [true, false]:
		for way in ["portal parado", "portal caindo", "queda"]:
			var lost := []
			for dx in range(-14, 15, 2):
				for dy in range(-60, 13, 4):
					total += 1
					if not _stays(floating, way, dx, dy):
						lost.append("%d,%d" % [dx, dy])
			bad += lost.size()
			print("%s, %s: vazou %d de 285  %s" % ["lava" if floating else "chao", way, lost.size(), " ".join(lost.slice(0, 40))])
	print("OK" if bad == 0 else "%d de %d vazaram" % [bad, total])
	quit(0 if bad == 0 else 1)
	return true

## dx, dy: onde o laranja (ou os pes, na queda) nasce em relacao ao topo da caixa.
func _stays(floating: bool, way: String, dx: float, dy: float) -> bool:
	var b: Dictionary = g.block_objects.boxes[0]
	var p: Dictionary = g.player
	b.pos = Vector2(600, 246) if floating else Vector2(300, 232)
	b.vel = Vector2.ZERO
	b.floating = floating
	b.portal_inside = false
	var hits: int = g.blocks.hits
	p.hp = 4.0
	p.invuln = 0.0
	g.input_lock = 0.0
	g.joy_x = 0.0
	g.portals.blue.active = false
	g.portals.orange.active = false
	var top := Vector2(b.pos.x + dx, b.pos.y - 20.0 + dy)
	p.vel = Vector2.ZERO
	p.portal_inside = false
	p.portal_cd = 0.0
	if way == "queda":
		if dy > 0:
			return true
		p.pos = top
	else:
		p.pos = Vector2(b.pos.x - 220.0, 180 if way == "portal caindo" else 232)
		if way == "portal caindo":
			p.vel.y = 400.0
		p.grounded = way != "portal caindo"
		g.blocks.charges = 2
		if not g.portal._place_pair(p.pos + Vector2(0, -13.5), top):
			return false
	for f in 45:
		g._update_playing(DT)
	return g.blocks.hits == hits and g.block_objects.player_on_box()
