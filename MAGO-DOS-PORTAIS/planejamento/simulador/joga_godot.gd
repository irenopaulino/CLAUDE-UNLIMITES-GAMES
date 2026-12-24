extends SceneTree
## Repete no jogo de verdade as partidas gravadas por grava.js: caixas, botoes,
## alavancas, dardos, inimigos e chefes tem de resolver a sala do mesmo jeito.
## PARTIDAS=arquivo.json godot --headless --path . -s planejamento/simulador/joga_godot.gd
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
	var bad := 0
	for s in JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("PARTIDAS"))):
		var r := _play(s)
		if r != "ok":
			bad += 1
		print(s.cod, "  ", r)
	print("OK" if bad == 0 else "%d salas falharam" % bad)
	quit(bad)
	return true

func _play(s: Dictionary) -> String:
	for i in range(g.blocks.Data.ROOMS.size()):
		if g.blocks.Data.ROOMS[i].cod == s.cod:
			g.blocks.start(i)
	var index: int = g.blocks.index
	var p: Dictionary = g.player
	for f in s.q:
		g.input_lock = 0.0
		p.hp = 4.0
		p.invuln = 9.0 # aqui so a logica interessa
		if f.has("forca"):
			continue # travessia do verificador: a posicao abaixo ja a inclui
		if f.has("par"):
			g.portal._place_pair(Vector2(f.par[0], f.par[1]), Vector2(f.par[2], f.par[3]))
		if f.has("g"):
			g.combat._cast_magic()
		g.joy_x = f.e
		g.jump_queued = f.has("p")
		g._update_playing(DT)
		if g.blocks.index != index or g.state != "playing":
			return "ok"
		p.pos = Vector2(f.m[0], f.m[1]) # o mago segue a gravacao; o resto e o jogo
		p.grounded = f.c == 1.0
		for i in range(g.block_objects.gates.size()):
			if not g.block_objects.gates[i] and absf(p.pos.x - g.blocks.room.grade[i] - 6.0) < 10.0:
				return "passou por grade fechada: %d, mago %s" % [i, p.pos]
		if p.grounded:
			p.vel.y = 0.0
	# a gravacao acabou na saida: mais um instante parado ali
	p.pos.x = g.room_width - 21.0
	for k in range(30):
		p.invuln = 9.0
		g._update_playing(DT)
		if g.blocks.index != index or g.state != "playing":
			return "ok"
	return "nao saiu: grades %s alavancas %s vivos %s caixas %s mago %s" % [g.block_objects.gates, g.block_objects.levers,
		g.enemies.filter(func(e: Dictionary) -> bool: return not e.dead).map(func(e: Dictionary) -> String: return "%s %.0f hp%.0f" % [e.kind, e.pos.x, e.hp]),
		g.block_objects.boxes.map(func(b: Dictionary) -> Vector2: return b.pos), p.pos]

