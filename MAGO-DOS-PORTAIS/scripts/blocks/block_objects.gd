extends RefCounted
## Objetos da fase em blocos: caixa, botao, grade, alavanca, dardo, fogo e
## lava que persegue. Mesmas contas de planejamento/simulador/jogo.js (mundo).

const FLOOR := 232.0
const CEILING := 24.0
const LEVER_RADIUS := 15.0
const RAFT_EDGE := 14.0      # ate onde ele anda para cada lado na caixa boiando
const FETCH := 250.0         # um pouco menos que o alcance do portal
const DART_SPEED := 240.0
const LAVA_START := -60.0

var g: Node2D
var boxes: Array = []
var levers: Array = []      # segundos que faltam; INF = para sempre; 0 = desligada
var gates: Array = []       # aberta?
var lava_x := LAVA_START
var lent := 0               # caixas emprestadas a g.solids so no passo do mago

func _init(game: Node2D) -> void:
	g = game


func load_room(room: Dictionary) -> void:
	boxes = []
	for c in room.caixa:
		boxes.append({"pos": Vector2(c[0], c[1]), "home": Vector2(c[0], c[1]), "vel": Vector2.ZERO,
			"size": Vector2(20, 20), "grounded": true, "portal_cd": 0.0, "portal_inside": false,
			"floating": false, "face": 1})
	levers = room.alavanca.map(func(_a: Array) -> float: return 0.0)
	gates = room.grade.map(func(_x: float) -> bool: return false)
	lava_x = LAVA_START

static func gate_rect(x: float) -> Rect2:
	return Rect2(x, CEILING, 12, FLOOR - CEILING)

## Solidos que mudam: grade fechada e candelabro caido.
func moving_solids() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var room: Dictionary = g.blocks.room
	for i in range(levers.size()):
		var fall: Array = room.alavanca[i][3]
		if levers[i] > 0.0 and not fall.is_empty():
			out.append(Rect2(fall[0], fall[1], fall[2], 10))
	for i in range(gates.size()):
		if not gates[i]:
			out.append(gate_rect(room.grade[i]))
	return out

# ------------------------------------------------------------ mago em cima da caixa

func lend_boxes() -> void:
	lent = 0
	for b in boxes:
		if g.player.pos.y <= b.pos.y - 19.0 and g.player.vel.y >= 0.0:
			g.solids.append(Rect2(b.pos.x - 10, b.pos.y - 20, 20, 20))
			lent += 1

## Caixa boiando e chao firme no meio da lava: encostou caindo, sobe nela; andando, para na
## beira em vez de escorregar para fora. So sai pulando, por portal ou para chao que exista ao lado.
func hold_on_raft(from: Vector2) -> void:
	var p: Dictionary = g.player
	if p.vel.y < 0.0:
		return
	for b in boxes:
		if not b.floating:
			continue
		var top: float = b.pos.y - 20.0
		var stood: bool = absf(from.y - top) < 1.0 and absf(from.x - b.pos.x) < 18.0
		var caught: bool = not p.grounded and p.pos.y > top and p.pos.y < b.pos.y + 10.0 and absf(p.pos.x - b.pos.x) < 21.0
		if not stood and not caught or stood and _step_beside(p.pos.x, b):
			continue
		var at := Vector2(clampf(p.pos.x, b.pos.x - RAFT_EDGE, b.pos.x + RAFT_EDGE), top)
		if p.grounded and p.pos.y <= top and at.x == p.pos.x or not g.portal._fits(at, p.size):
			continue
		p.pos = at
		p.vel.y = 0.0
		p.grounded = true
		return

## Ha outro chao debaixo do pe: margem, ponte ou outra caixa.
func _step_beside(x: float, raft: Dictionary) -> bool:
	var feet := Rect2(x - g.player.size.x * 0.5, raft.pos.y - 24.0, g.player.size.x, 14.0)
	for s in g.solids:
		if feet.intersects(s):
			return true
	return boxes.any(func(o: Dictionary) -> bool: return not is_same(o, raft) and feet.intersects(Rect2(o.pos.x - 10, o.pos.y - 20, 20, 20)))

## Abriu o portal em si mesmo de pe na caixa: vai ele, a caixa espera. So vai junto se mirou nela.
func leave_box(door: Vector2) -> void:
	for b in boxes:
		if absf(g.player.pos.y - b.pos.y + 20.0) < 4.0 and absf(g.player.pos.x - b.pos.x) < 18.0 \
				and door.distance_to(g.player.pos + Vector2(0, -13.5)) < door.distance_to(b.pos + Vector2(0, -10)):
			b.portal_inside = true

## Saiu do portal na caixa: nasce em cima dela, nunca dentro. E a caixa da saida fica
## onde esta: quem viaja e o mago, ela nao troca de lugar com ele.
func onto_box(at: Vector2, door: Vector2) -> Vector2:
	var size: Vector2 = g.player.size
	for b in boxes:
		if door.distance_to(b.pos + Vector2(0, -10)) <= 38.0:
			b.portal_inside = true
		var top: float = b.pos.y - 20.0
		if absf(at.x - b.pos.x) < size.x * 0.5 + 10.0 and at.y > top and at.y - size.y < b.pos.y \
				and g.portal._fits(Vector2(at.x, top), size):
			at.y = top
	return at

func take_boxes() -> void:
	for i in range(lent):
		g.solids.pop_back()
	lent = 0

func player_on_box() -> bool:
	for b in boxes:
		if absf(g.player.pos.y - b.pos.y + 20.0) < 1.0 and absf(g.player.pos.x - b.pos.x) < 18.0:
			return true
	return false

# ------------------------------------------------------------ quadro

func update(delta: float) -> void:
	_boxes(delta)
	_gates(delta)
	_back_to_button()
	_darts(delta)

func _boxes(delta: float) -> void:
	var room: Dictionary = g.blocks.room
	for b in boxes:
		b.portal_cd = maxf(0.0, b.portal_cd - delta)
		if b.floating and not g.portals.blue.active:
			continue
		var fall: float = b.vel.y
		if not b.floating:
			g.physics._move_entity(b, delta, true)
		b.vel.x = 0.0 if b.grounded else b.vel.x * 0.99
		if g.portal._check_portal_for(b, "box"):
			b.floating = false
		if b.pos.y >= FLOOR + 14.0:
			for h in room.buracos:
				if h[2] == "lava" and b.pos.x - 10.0 > h[0] and b.pos.x + 10.0 < h[1]:
					b.pos.y = FLOOR + 14.0
					b.vel = Vector2.ZERO
					b.floating = true
		if b.pos.y > 330.0 or _behind_gate(b, room):
			_send_home(b)
		if fall > 120.0:
			for e in g.enemies:
				if not e.dead and not g.block_enemies.is_boss(e) and absf(e.pos.x - b.pos.x) < e.size.x * 0.5 + 10.0 \
						and b.pos.y > e.pos.y - e.size.y and b.pos.y - 20.0 < e.pos.y:
					g.block_enemies.kill(e)
			if b.grounded:
				g.audio.sfx("caixa", b.pos)
				g.shake = maxf(g.shake, 1.4)

## Presa do outro lado de uma grade que fechou, com o mago do lado de ca.
func _behind_gate(b: Dictionary, room: Dictionary) -> bool:
	for i in range(gates.size()):
		var x: float = room.grade[i]
		if not gates[i] and (b.pos.x - x) * (b.home.x - x) < 0.0 and (g.player.pos.x - x) * (b.home.x - x) > 0.0:
			return true
	return false

func button_down(b: Array) -> bool:
	var reach: float = b[3] if b.size() > 3 else 20.0
	for k in boxes:
		if absf(k.pos.x - b[0]) < reach and absf(k.pos.y - b[1]) < 8.0:
			return true
	reach = b[3] if b.size() > 3 else 24.0
	for e in g.enemies:
		if not e.dead and e.shield == "weight" and absf(e.pos.x - b[0]) < reach and absf(e.pos.y - b[1]) < 8.0:
			return true
	return false

func _gates(delta: float) -> void:
	var room: Dictionary = g.blocks.room
	var open: Array = gates.map(func(_v: bool) -> bool: return false)
	var changed := false
	for i in range(levers.size()):
		if levers[i] > 0.0:
			levers[i] = maxf(0.0, levers[i] - delta)
			if room.alavanca[i][2] >= 0:
				open[room.alavanca[i][2]] = true
	for b in room.botao:
		if button_down(b):
			open[b[2]] = true
	for i in range(gates.size()):
		if open[i] == gates[i]:
			continue
		if not open[i] and absf(g.player.pos.x - room.grade[i] - 6.0) < 22.0:
			continue # nunca fecha em cima do mago
		gates[i] = open[i]
		changed = true
		g.audio.sfx("grade_abre" if open[i] else "grade_fecha", Vector2(room.grade[i], 130))
	if changed:
		g.blocks.rebuild_solids()
		_clear_gates()

## A grade fechou em cima de caixa ou bicho: empurra para o lado do mago, nunca prende no meio.
func _clear_gates() -> void:
	for i in range(gates.size()):
		if gates[i]:
			continue
		var bars := gate_rect(g.blocks.room.grade[i])
		for b in boxes + g.enemies:
			if g.physics._entity_rect(b).intersects(bars):
				var side := 1.0 if g.player.pos.x > bars.get_center().x else -1.0
				b.pos.x = bars.get_center().x + side * (6.1 + b.size.x * 0.5)

## Arremesso curto nao prende o mago: ele passou da grade, puxou o peso do botao
## e o peso caiu do lado de la, com a grade fechada. O peso volta ao botao.
func _back_to_button() -> void:
	var room: Dictionary = g.blocks.room
	var weights: Array = boxes + g.enemies.filter(func(e: Dictionary) -> bool: return not e.dead and e.shield == "weight")
	for w in weights:
		for b in room.botao:
			var reach: float = b[3] if b.size() > 3 else 20.0
			if w.grounded and absf(w.pos.x - b[0]) < reach and absf(w.pos.y - b[1]) < 8.0:
				w.rest = {"pos": w.pos, "gate": int(b[2])}
				break
		if not w.has("rest") or not w.grounded or w.pos.distance_to(w.rest.pos) < 1.0:
			continue
		var x: float = room.grade[w.rest.gate] + 6.0
		var side := signf(w.rest.pos.x - x)
		var locked_in: bool = side > 0.0 and w.pos.x < x and g.player.pos.x > x + 22.0 and not gates[w.rest.gate]
		if not locked_in and ((w.pos.x - x) * side < 0.0 or (g.player.pos.x - x) * side > 22.0):
			w.erase("rest") # passou junto com o mago, ou o mago esta do lado do botao
		elif not gates[w.rest.gate]:
			w.pos = w.rest.pos
			w.vel = Vector2.ZERO
			w.portal_inside = false
			g.ui._show_message("Caiu do lado errado: voltou à placa.", 1.8)
			g.fx._burst(w.pos + Vector2(0, -10), 10, Color.html("#a8743c"), 70.0)

func _darts(delta: float) -> void:
	for d in g.blocks.room.dardo:
		if fposmod(g.room_time, d[3]) < delta:
			g.projectiles.append(g.block_enemies.shot(Vector2(d[0] + d[2] * 10.0, d[1]),
				Vector2(DART_SPEED * d[2], 0), 5.0, "dart"))
			g.audio.sfx("dardo", Vector2(d[0], d[1]))

# ------------------------------------------------------------ alavanca

## A magia aciona a alavanca e a corrente; o lacre so cede a tiro inimigo.
func hit_lever(p: Dictionary) -> bool:
	var room: Dictionary = g.blocks.room
	for i in range(levers.size()):
		var a: Array = room.alavanca[i]
		if levers[i] <= 0.0 and p.pos.distance_to(Vector2(a[0], a[1])) < LEVER_RADIUS \
				and p.friendly != (a[4] == "lacre") \
				and not g.blocks.sight_blocked(p.pos, Vector2(a[0], a[1])): # parede no meio: nao alcanca
			pull(i)
			return true
	return false

## Lugar do portal dentro da caixa de pedra da alavanca, se o dedo parou nela ou bem perto.
func slit_near(p: Vector2) -> Vector2:
	var room: Dictionary = g.blocks.room
	for i in range(levers.size()):
		var a: Array = room.alavanca[i]
		if levers[i] > 0.0 or a[4] == "lacre" or absf(p.y - a[1]) > 34.0 or p.x < a[0] - 100.0 or p.x > a[0] + 24.0:
			continue
		var at := Vector2(clampf(p.x, a[0] - 60.0, a[0] - 26.0), a[1])
		if g.physics._point_in_solid(at + Vector2(0, 16)) and g.physics._point_in_solid(at - Vector2(0, 16)) \
				and not g.physics._point_in_solid(at, 7.0) and not g.blocks.sight_blocked(at, Vector2(a[0], a[1])):
			return at
	return Vector2.INF

func pull(i: int) -> void:
	var room: Dictionary = g.blocks.room
	var a: Array = room.alavanca[i]
	levers[i] = room.tempo if room.tempo > 0.0 else INF
	g.audio.sfx("lacre" if a[4] == "lacre" else "alavanca")
	g.fx._burst(Vector2(a[0], a[1]), 12, Color.html("#d9c24a"), 90.0)
	if not a[3].is_empty():
		g.fx._burst(Vector2(a[3][0] + a[3][2] * 0.5, a[3][1]), 24, Color.html("#d9c24a"), 110.0)
		g.shake = maxf(g.shake, 3.0)
		g.audio.sfx("corrente")
	g.blocks.rebuild_solids()
	if room.tempo <= 0.0 and room.persegue <= 0.0: # com pressa a camera nao sai do mago
		if not a[3].is_empty():
			g.block_camera.look(a[3][0] + a[3][2] * 0.5, a[3][2] * 0.5)
		elif a[2] >= 0:
			g.block_camera.look(room.grade[a[2]] + 6.0, 10.0)

# ------------------------------------------------------------ perigos

func fire_on(f: Array, ahead: float = 0.0) -> bool:
	return fposmod(g.room_time + f[3] + ahead, f[1] + f[2]) > f[1]

func near_fire(x: float) -> bool:
	for f in g.blocks.room.fogo:
		if absf(x - f[0]) < 40.0:
			return true
	return false

## Verdadeiro se a lava alcancou o mago.
func hazards(delta: float) -> bool:
	var pos: Vector2 = g.player.pos
	for f in g.blocks.room.fogo:
		if fire_on(f) and absf(pos.x - f[0]) < 17.0 and pos.y > 132.0:
			g.blocks.cause = "fogo" if g.player.invuln <= 0.0 else g.blocks.cause
			g.player_ctl._damage_player(1.0, Vector2(-g.player.face * 150.0, -150.0))
	var speed: float = g.blocks.room.persegue
	if speed > 0.0:
		if pos.x > 150.0 or lava_x > LAVA_START:
			lava_x += speed * delta
		return lava_x > pos.x - 4.0
	return false

## O mago voltou da queda ou da morte: caixa boiando que ele nao consegue mais
## buscar volta ao lugar. Fica a que esta ao alcance da margem ou de outra que fica.
func recover_boxes(at: Vector2) -> void:
	var spots: Array[float] = [at.x]
	if at.y > FLOOR - 2.0: # em terra firme ele pode andar ate as duas beiras
		var left := 0.0
		var right: float = g.room_width
		for h in g.blocks.room.buracos:
			if h[1] <= at.x:
				left = maxf(left, h[1])
			elif h[0] >= at.x:
				right = minf(right, h[0])
		spots = [left + 20.0, right - 20.0]
	var lost: Array = boxes.filter(func(b: Dictionary) -> bool: return b.floating)
	var grew := true
	while grew:
		grew = false
		for b in lost:
			if spots.any(func(x: float) -> bool: return absf(b.pos.x - x) <= FETCH):
				spots.append(b.pos.x)
				lost.erase(b)
				grew = true
				break
	for b in lost:
		_send_home(b)

func _send_home(b: Dictionary) -> void:
	g.audio.sfx("caixa_volta")
	b.pos = b.home
	b.vel = Vector2.ZERO
	b.floating = false
	b.portal_inside = false
	g.ui._show_message("A caixa voltou ao lugar.", 1.4)
	g.fx._burst(b.home + Vector2(0, -10), 10, Color.html("#a8743c"), 70.0)

func back_off(x: float) -> void:
	lava_x = minf(lava_x, x - 400.0) # quase 4 s para olhar e decidir
