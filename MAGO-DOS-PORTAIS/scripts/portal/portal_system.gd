extends RefCounted
## Par de portais: previa, encaixe, travessia, anti-pingue-pongue, saida sem pulinho.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Balance = preload("res://scripts/core/balance.gd")
const RoomData = preload("res://scripts/rooms/room_data.gd")

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


func _snap8(dir: Vector2) -> Vector2:
	if dir.length() < 0.01:
		return Vector2.RIGHT
	var step = PI / 4.0
	return Vector2.from_angle(roundf(dir.angle() / step) * step)

func _assist_point(p: Vector2, other: Variant) -> Vector2:
	# Portal fora de alcance e limitado; dentro de parede e empurrado
	# para o lugar valido mais proximo (nunca recusado).
	var center: Vector2 = g.player.pos + Vector2(0, -16)
	var target = Vector2(clampf(p.x, 16.0, g.room_width - 16.0), clampf(p.y, 24.0, 244.0))
	if center.distance_to(target) > Balance.PORTAL_RANGE:
		target = center + (target - center).normalized() * Balance.PORTAL_RANGE
	var ok = func(q: Vector2) -> bool:
		return not g.physics._point_in_solid(q, 7.0) and (other == null or q.distance_to(other) >= 34.0)
	if ok.call(target):
		return target
	for r in range(8, 89, 8):
		for i in range(16):
			var a = float(i) * PI / 8.0
			var q = Vector2(
				clampf(target.x + cos(a) * float(r), 16.0, g.room_width - 16.0),
				clampf(target.y + sin(a) * float(r), 24.0, 244.0))
			if ok.call(q):
				return q
	return Vector2(target.x, 24.0)

func _snap_target(p: Vector2) -> Vector2:
	# Ima leve (raio curto): ajuda a acertar o ponto util sem tirar
	# o portal de onde o dedo esta.
	if g.blocks.on() and p.distance_to(g.player.pos + Vector2(0, -13.5)) <= 25.0:
		return p # em cima do mago: abre exatamente onde clicou, sem a caixa puxar
	var best = p
	var best_d = 30.0
	for gem in g.gems:
		if not gem.taken and p.distance_to(gem.pos) < best_d:
			best_d = p.distance_to(gem.pos)
			best = gem.pos
	for e in g.enemies:
		if not e.dead and e.kind != "eye":
			var c: Vector2 = e.pos + Vector2(0, -e.size.y * 0.5)
			if p.distance_to(c) < best_d:
				best_d = p.distance_to(c)
				best = c
	if g.blocks.on():
		for b in g.block_objects.boxes:
			var c: Vector2 = b.pos + Vector2(0, -10)
			if p.distance_to(c) < best_d:
				best_d = p.distance_to(c)
				best = c
	if g.blocks.on(): # fresta da alavanca: baixa demais para acertar no dedo, entao ela puxa
		var slit: Vector2 = g.block_objects.slit_near(p)
		if slit != Vector2.INF:
			return slit
	for solid in g.solids:
		if g.blocks.on() and g.physics._point_in_solid(Vector2(p.x, solid.position.y - 20.0), 7.0):
			continue # em blocos o ima nao puxa para dentro da parede
		if p.x > solid.position.x - 10.0 and p.x < solid.end.x + 10.0:
			var c = Vector2(p.x, solid.position.y - 20.0)
			if p.distance_to(c) < best_d:
				best_d = p.distance_to(c)
				best = c
	return best

func _portal_pair_points(start: Vector2, end: Vector2) -> Dictionary:
	var dir = _snap8(end - start)
	var blue = _assist_point(_snap_target(start), null)
	var orange_raw = _snap_target(end)
	if blue.distance_to(orange_raw) < 46.0:
		orange_raw = blue + dir * 46.0
	var orange = _assist_point(orange_raw, blue)
	return {"blue": blue, "orange": orange, "dir": dir}

func _place_pair(start: Vector2, end: Vector2) -> bool:
	var pts = _portal_pair_points(start, end)
	if g.blocks.on() and not g.blocks.try_open(pts.blue, pts.orange):
		return false
	_leave_closing()
	g.portals.blue.pulse = 0.0
	g.portals.orange.pulse = 0.0
	g.portals.blue.active = true
	g.portals.orange.active = true
	g.portals.life = g.assist_portal_life
	g.portals.verb_flags = {}
	g.portals.blue.pos = pts.blue
	g.portals.blue.dir = -pts.dir
	g.portals.orange.pos = pts.orange
	g.portals.orange.dir = pts.dir
	g.player.portal_inside = false
	for e in g.enemies:
		e.portal_inside = false
	if g.blocks.on(): # par novo pega na hora: a espera e so contra o vaivem no mesmo par
		g.player.portal_cd = 0.0
		for e in g.enemies + g.block_objects.boxes:
			e.portal_inside = false
			e.portal_cd = 0.0
	g.audio.sfx("portal")
	g.shake = maxf(g.shake, 1.2)
	if g.tutorial_step == 0:
		g.tutorial_step = 1
	return true

## Clicou exatamente em cima do mago: ele ja estava dentro do portal, entao
## entra, mesmo que tenha andado enquanto o dedo arrastava. O portal nao sai do lugar.
func enter_clicked() -> void:
	var at: Vector2 = g.player.pos
	if g.blocks.line_cut(at + Vector2(0, -13.5), g.portals.blue.pos):
		return # a grade ou a runa empurrou o azul para o lado de la: nao leva o mago
	g.block_objects.leave_box(g.portals.blue.pos)
	var vel: Vector2 = g.player.vel
	g.player.pos = g.portals.blue.pos + Vector2(0, g.player.size.y * 0.5)
	g.player.vel.y = _climb(vel.y, at.y - g.player.pos.y) # caiu durante o arrasto: voltar tambem e subir
	if not _check_portal_for(g.player, "player"):
		g.player.pos = at
		g.player.vel = vel

## Deixa no lugar a animacao de fechar (nao atravessa mais nada).
func _leave_closing() -> void:
	for key in ["blue", "orange"]:
		if g.portals[key].active:
			g.portal_closing.append({"key": key, "pos": g.portals[key].pos, "t": 0.0})

func _update_closing(delta: float) -> void:
	for i in range(g.portal_closing.size() - 1, -1, -1):
		g.portal_closing[i].t += delta
		if g.portal_closing[i].t >= Balance.PORTAL_FRAME * 6.0:
			g.portal_closing.remove_at(i)

func _close_portals() -> void:
	if g.portals.blue.active or g.portals.orange.active:
		_leave_closing()
		g.portals.blue.active = false
		g.portals.orange.active = false
		g.audio.sfx("portal_close")
		g.ui._show_message("Portais fechados.", 1.2)

func _check_portal_for(e: Dictionary, who: String) -> bool:
	# Encostou, atravessou — andando, parado, caindo ou abrindo embaixo
	# de si. Protecao so contra pingue-pongue: depois de sair, so reentra
	# apos se afastar. Sem direcao de saida: sai continuando o movimento.
	if not (g.portals.blue.active and g.portals.orange.active):
		return false
	if who == "enemy" and e.kind == "boss":
		# O Guardiao e pesado demais: portal nao move ele (so os tiros dele).
		var c: Vector2 = e.pos + Vector2(0, -e.size.y * 0.5)
		if c.distance_to(g.portals.blue.pos) <= 30.0 or c.distance_to(g.portals.orange.pos) <= 30.0:
			g.fx._trick("boss_portal", "O Guardião é pesado demais para o portal!")
		return false
	var center: Vector2 = e.pos + Vector2(0, -e.size.y * 0.5) if e.has("size") else e.pos
	if bool(e.get("portal_inside", false)):
		if center.distance_to(g.portals.blue.pos) > 38.0 and center.distance_to(g.portals.orange.pos) > 38.0:
			e.portal_inside = false
		else:
			return false
	if float(e.get("portal_cd", 0.0)) > 0.0:
		return false
	for key in ["blue", "orange"]:
		var entry: Dictionary = g.portals[key]
		if center.distance_to(entry.pos) <= 25.0:
			var exit_portal: Dictionary = g.portals["orange" if key == "blue" else "blue"]
			var vel: Vector2 = e.vel
			if who == "player" and g.blocks.on():
				vel.y = _climb(vel.y, center.y - exit_portal.pos.y)
			var in_speed: float = vel.length()
			var move_dir: Vector2 = vel / in_speed if in_speed > 20.0 else Vector2(float(e.get("face", 1)), 0)
			# Sem empurrao inventado: sai com a velocidade que entrou
			# (parado sai parado). So projetil mantem minimo.
			var is_entity: bool = e.has("size")
			var speed = minf(in_speed, 420.0) if is_entity else clampf(in_speed, 150.0, 420.0)
			exit_portal.dir = move_dir
			var placed = Vector2.INF
			for d in ([0.0, 10.0, 20.0, 34.0] if is_entity else [30.0, 42.0, 56.0]):
				for side in [0.0, -1.0, 1.0]:
					var cand: Vector2 = exit_portal.pos + move_dir * d \
						+ Vector2(-move_dir.y, move_dir.x) * side * 18.0 \
						+ Vector2(0, e.size.y * 0.5 if e.has("size") else 0.0)
					if not e.has("size") or not g.physics._point_in_solid(cand + Vector2(0, -e.size.y * 0.5), 4.0):
						placed = cand
						break
				if placed != Vector2.INF:
					break
			if placed == Vector2.INF:
				placed = exit_portal.pos + Vector2(0, e.size.y * 0.5 if is_entity else 0.0)
			if not is_entity and g.blocks.on() and g.blocks.sight_blocked(exit_portal.pos, placed):
				placed = exit_portal.pos # espaco apertado: a magia nasce no proprio portal
			if is_entity:
				placed = _out_of_solids(placed, e.size)
				if who == "player" and key == "blue" and g.blocks.on():
					placed = g.block_objects.onto_box(placed, exit_portal.pos)
				if not _fits(placed, e.size): # fresta menor que o corpo: so magia passa
					e.portal_cd = 0.3
					return false
			if who == "player" and key == "blue" and g.blocks.on():
				g.block_objects.leave_box(entry.pos)
			e.pos = placed
			e.portal_inside = true
			e.vel = Vector2.ZERO if is_entity and in_speed <= 20.0 else move_dir * speed
			e.portal_cd = 0.45
			if e.has("grounded"):
				e.grounded = false
			g.audio.sfx("passa_azul" if key == "blue" else "passa_laranja")
			g.fx._burst(entry.pos, 10, Balance.BLUE if key == "blue" else Balance.ORANGE, 70.0)
			g.fx._burst(exit_portal.pos, 14, Balance.ORANGE if key == "blue" else Balance.BLUE, 90.0)
			if who == "player":
				g.camera_sys._snap_camera()
				if g.tutorial_step == 1:
					g.tutorial_step = 2
				g.fx._trick("atravessar", "Você atravessou o portal!")
				if not g.portals.verb_flags.has("atravessar"):
					g.portals.verb_flags["atravessar"] = true
					g.fx._verb_action("atravessar", "ATRAVESSOU", g.player.pos, 20)
			elif who == "enemy":
				g.fx._trick("inimigo_portal", "O inimigo mudou de lugar/direção!")
				if not g.portals.verb_flags.has("virar"):
					g.portals.verb_flags["virar"] = true
					g.fx._verb_action("virar", "VIROU O INIMIGO", e.pos, 30)
			return true
	return false

## Subir pelo portal gasta a queda, como bola jogada para cima: ele aparece no alto
## quase parado e cai do zero. Sem isto saia despencando, e ninguem o pegava de novo.
func _climb(fall: float, rise: float) -> float:
	if fall <= 0.0 or rise <= 0.0:
		return fall
	return sqrt(maxf(0.0, fall * fall - 2.0 * Balance.GRAVITY * rise))

## A saida testa so o centro do corpo; aqui pes e cabeca saem do piso e do teto.
## Sem isto o mago nascia enterrado e a colisao o jogava para fora do mundo.
func _out_of_solids(pos: Vector2, size: Vector2) -> Vector2:
	for s in g.solids:
		if not Rect2(pos.x - size.x * 0.5, pos.y - size.y, size.x, size.y).intersects(s):
			continue
		if pos.y - s.position.y < 22.0:
			pos.y = s.position.y
		elif s.end.y - (pos.y - size.y) < 22.0:
			pos.y = s.end.y + size.y + 0.1
		elif pos.x + size.x * 0.5 - s.position.x < 1.0: # raspao na lateral
			pos.x = s.position.x - size.x * 0.5 - 0.1
		elif s.end.x - (pos.x - size.x * 0.5) < 1.0:
			pos.x = s.end.x + size.x * 0.5 + 0.1
	return pos

func _fits(pos: Vector2, size: Vector2) -> bool:
	var body := Rect2(pos.x - size.x * 0.5 + 0.5, pos.y - size.y + 1.0, size.x - 1.0, size.y - 2.0)
	for s in g.solids:
		if body.intersects(s):
			return false
	return true
