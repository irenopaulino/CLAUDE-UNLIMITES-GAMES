extends SceneTree
## O mago nao pode vazar pela caixa: saida de portal, queda e pulo em volta dela, boiando na lava e no chao.
## godot --headless --path . -s planejamento/simulador/bug_caixa.gd
const DT := 1.0 / 60.0
var g: Node2D
var n := 0
var tried := 0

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
	bad += _jumps()
	print("OK" if bad == 0 else "%d de %d vazaram" % [bad, total + tried])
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

## Como se joga: corre, pula na caixa boiando e segue com o dedo no direcional. Encostou nela, tem de ficar.
func _jumps() -> int:
	var bad := 0
	for how in ["dedo preso", "solta ao pousar", "solta no ar", "pulo duplo", "pula em cima dela", "anda em cima dela", "sai do portal andando"]:
		var lost := []
		var touched := 0
		for gap in range(18, 160, 6):
			for wait in range(0, 40, 3):
				for side in [1.0, -1.0]:
					var r := _jump(how, gap, wait, side)
					touched += 1 if r > 0 else 0
					if r == 2:
						lost.append("%d/%d/%d" % [gap, wait, side])
		tried += touched
		if touched == 0: # nao testou nada: nao pode dizer OK
			bad += 1
		bad += lost.size()
		print("%s: encostou %d, caiu na lava %d   %s" % [how, touched, lost.size(), " ".join(lost.slice(0, 12))])
	return bad

## 0 = nem encostou na caixa, 1 = ficou, 2 = encostou e caiu.
func _jump(how: String, gap: float, wait: int, side: float) -> int:
	var b: Dictionary = g.block_objects.boxes[0]
	var p: Dictionary = g.player
	var lava: Array = g.blocks.room.buracos[0]
	var shore: float = lava[0] if side > 0.0 else lava[1]
	b.pos = Vector2(shore + side * gap, 246)
	b.vel = Vector2.ZERO
	b.floating = true
	b.portal_inside = false
	p.hp = 4.0
	p.invuln = 0.0
	p.vel = Vector2.ZERO
	p.knock_t = 0.0
	p.portal_inside = false
	p.portal_cd = 0.0
	g.blocks.held_t = 0.0
	g.portals.blue.active = false
	g.portals.orange.active = false
	g.mage_death._finish() if g.mage_death.active() else null
	var hits: int = g.blocks.hits
	g.joy_x = side
	p.pos = Vector2(shore - side * (40.0 - wait), 232)
	p.grounded = true
	p.coyote = 0.17
	g.jump_queued = how in ["dedo preso", "solta ao pousar", "solta no ar", "pulo duplo", "pula em cima dela"]
	if how in ["pula em cima dela", "anda em cima dela"]:
		p.pos = b.pos + Vector2(wait * 0.3 - 6.0, -20)
	elif how == "sai do portal andando":
		g.blocks.charges = 2
		if not g.portal._place_pair(p.pos + Vector2(0, -13.5), b.pos + Vector2(wait - 20.0, -60.0 + gap * 0.3)):
			return 0
	var met := false
	for f in 90:
		if how == "solta no ar" and f > 16:
			g.joy_x = 0.0
		if how == "pula em cima dela": # parado, subindo e descendo na propria caixa
			g.joy_x = 0.0
		if how == "pulo duplo" and f == 22:
			g.jump_queued = true
		if how == "solta ao pousar" and p.grounded and f > 5:
			g.joy_x = 0.0
		g.input_lock = 0.0
		g._update_playing(DT)
		if g.blocks.hits != hits:
			g.joy_x = 0.0
			return 2 if met else 0
		met = met or p.vel.y >= 0.0 and Rect2(b.pos.x - 10, b.pos.y - 20.5, 20, 20).intersects(g.physics._entity_rect(p))
	g.joy_x = 0.0
	return 1 if met else 0
