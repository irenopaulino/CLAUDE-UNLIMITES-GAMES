extends RefCounted
## Fase 1 em blocos (cinza, sem arte): carrega as salas de block_data.gd e
## guarda as regras aprovadas em 23/12/2026. Valem so aqui, nao nas salas antigas:
##   - runa acesa corta a linha entre os portais; runa apagada deixa passar
##   - um par de portais por pulo; recarrega no chao
##   - 4 coracoes; todo golpe tira 1; buraco devolve ao ultimo chao firme
##   - inimigo de escudo vivo tranca a saida
## Mesmas contas de planejamento/simulador/jogo.js, onde as salas foram testadas.

const Data = preload("res://scripts/blocks/block_data.gd")
const FLOOR := 232.0
const CEILING := 24.0
const HEARTS := 4.0
const LAST := "O"           # chefe do fim da fase; depois dele so ha desvios
const INVULN := 1.0         # protecao depois do golpe: curta, sem piscar
const SAFE_MAX := 3.0       # voltou em cima de um inimigo: protege ate sair de cima
const BLINK := 1.2          # segundos acesa e segundos apagada
const EDGE_GAP := 40.0      # a volta da queda fica longe da beira
const HOLD_TIME := 0.15     # e ignora por um instante o dedo que ja estava apertando
const MAGIC_SPEED := 360.0
const FALL_COUNTS := true    # cair pelo clique durante o arrasto vale como entrar: dificil por estrategia, nao por erro do jogo (Ireno, 24/12)

var g: Node2D
var index := -1             # -1 = fora da fase em blocos
var room: Dictionary = {}
var charges := 1
var max_charges := 1
var hits := 0
var clock := 0.0            # tempo real na sala, contando mira lenta e mortes
var cause := "inimigo"      # quem deu o golpe, para o resultado
var safe_t := 0.0
var airborne := false
var falls := 0
var unused := 0             # quedas na sala com portal sobrando no ar
var drift := true           # inercia no ar ao soltar o direcional (em teste, troca na pausa)
var found: Dictionary = {}  # baus e segredos ja pegos na sala
var locked_msg := 0.0
var held_dir := 0.0
var held_t := 0.0
var where: Dictionary = {}  # golpes por lugar: "vao 1", "inimigo"

func _init(game: Node2D) -> void:
	g = game


func on() -> bool:
	return index >= 0

## Sala em que o jogador parou da ultima vez.
func saved_room() -> int:
	var cod: String = g.save.get_value("blocos", "ultima", "")
	for i in range(Data.ROOMS.size()):
		if Data.ROOMS[i].cod == cod:
			return i
	return 0

func leave() -> void:
	index = -1
	g.player.max_hp = 100.0
	g.ui.fit_screen()

## A cela por tras do menu de abertura, sem mexer em onde o jogador parou.
func backdrop() -> void:
	var stop: String = g.save.get_value("blocos", "ultima", "")
	load_room(0)
	g.save.set_value("blocos", "ultima", stop)
	g.message_time = 0.0
	g.ui._show_title()

func start(i: int) -> void:
	g.rooms._reset_run()
	load_room(i)
	g.ui._resume_game()
	g.audio.start_music()

func load_room(i: int) -> void:
	index = i
	room = Data.ROOMS[i]
	g.save.set_value("blocos", "ultima", room.cod)
	g.room_name = room.name if room.cod in ["G", "O"] else "%s %s" % [room.cod, room.name]
	g.room_guard = ""
	g.room_width = float(room.width)
	g.room_checkpoint = null
	g.boss_started = false
	g.boss_defeated = false
	g.signs = []
	g.warns = []
	g.gems.clear()
	g.player.max_hp = HEARTS
	g.player.pos = Vector2(room.spawn[0], room.spawn[1])
	g.player.face = 1
	g.player.grounded = true
	g.player.knock_t = 0.0
	g.player.portal_cd = 0.0
	g.player.portal_inside = false
	g.player.jump_buffer = 0.0 # o pulo da sala anterior nao vaza para esta
	g.player.coyote = 0.0
	g.checkpoint = g.player.pos
	max_charges = int(room.cargas)
	charges = max_charges
	hits = 0
	clock = 0.0
	held_t = 0.0
	safe_t = 0.0
	g.block_objects.load_room(room)
	g.audio.place(room.place)
	where = {}
	found = {}
	rebuild_solids()
	g.enemies.clear()
	for e in room.enemies:
		g.enemies.append(g.block_enemies.make(e))
	g.rooms._start_room_state([], [])
	g.block_boss.enter()
	g.ui.fit_screen()
	g.block_camera.snap()
	unused = 0
	falls = 0
	g.tutorial_step = 0 if i == 0 else 3
	if not room.cod in ["G", LAST]: # os chefes tem faixa propria
		g.ui._show_message(g.room_name, 2.4)

func rebuild_solids() -> void:
	g.solids = _solids()
	g.solids.append_array(g.block_objects.moving_solids())

func _solids() -> Array[Rect2]:
	var w: float = g.room_width
	var out: Array[Rect2] = [Rect2(-100, CEILING - 84, w + 200, 84)]
	var x := -100.0
	for h in room.buracos:
		out.append(Rect2(x, FLOOR, h[0] - x, 90))
		x = h[1]
	out.append(Rect2(x, FLOOR, w + 100 - x, 90))
	for p in room.plat:
		out.append(Rect2(p[0], p[1], p[2], 10))
	for key in ["parede", "runa", "apagada", "pisca"]:
		for r in room[key]:
			out.append(rect(r))
	return out

static func rect(r: Array) -> Rect2:
	return Rect2(r[0], r[1], r[2], r[3])

# ------------------------------------------------------------ portais

func blink_on() -> bool:
	return fposmod(g.room_time, BLINK * 2.0) < BLINK

## Runa acesa corta a linha reta entre os dois portais.
func line_cut(a: Vector2, b: Vector2) -> bool:
	for r in room.runa:
		if _crosses(a, b, rect(r)):
			return true
	for i in range(room.grade.size()):
		if not g.block_objects.gates[i] and _crosses(a, b, g.block_objects.gate_rect(room.grade[i])):
			return true
	if blink_on():
		for r in room.pisca:
			if _crosses(a, b, rect(r)):
				return true
	return false

static func _crosses(a: Vector2, b: Vector2, r: Rect2) -> bool:
	var t0 := 0.0
	var t1 := 1.0
	var d := b - a
	for pq in [[-d.x, a.x - r.position.x], [d.x, r.end.x - a.x],
			[-d.y, a.y - r.position.y], [d.y, r.end.y - a.y]]:
		if pq[0] == 0.0:
			if pq[1] < 0.0:
				return false
			continue
		var t: float = pq[1] / pq[0]
		if pq[0] < 0.0:
			t0 = maxf(t0, t)
		else:
			t1 = minf(t1, t)
		if t0 > t1:
			return false
	return true

## Por que o par nao pode abrir: "" (pode), "carga" ou "runa".
func refusal(blue: Vector2, orange: Vector2) -> String:
	if not g.player.grounded and charges <= 0:
		return "carga"
	return "runa" if line_cut(blue, orange) else ""

## A linha de visao, exata: parede fina tambem barra.
func sight_blocked(a: Vector2, b: Vector2) -> bool:
	for s in g.solids:
		if _crosses(a, b, s):
			return true
	return false

## O passo de um tiro: pega ate a emenda entre dois blocos, por onde ele escapava.
func wall_between(a: Vector2, b: Vector2) -> bool:
	for s in g.solids:
		if _crosses(a, b, s.grow(-0.25)):
			return true
	return false

func try_open(blue: Vector2, orange: Vector2) -> bool:
	var why := refusal(blue, orange)
	if why != "":
		g.audio.sfx("portal_nega")
		g.ui._show_message("Sem portal no ar: pise no chão." if why == "carga"
			else "A linha entre os portais está cortada.", 1.4)
		return false
	charges = (max_charges if g.player.grounded else charges) - 1
	return true

# ------------------------------------------------------------ quadro

## Logo depois de o mago andar e atravessar.
func after_player(delta: float) -> void:
	var p: Dictionary = g.player
	g.input.remember_mage()
	if g.drag.has("screen"): # a tela andou: o laranja continua debaixo do dedo
		g.drag.current = g.input._screen_to_world(g.drag.screen)
		# caiu pelo ponto clicado com o dedo ainda arrastando: vale como entrar.
		# Sem isto, 4 px ou 0,05 s decidiam entre atravessar e passar direto.
		if FALL_COUNTS and not p.grounded and g.drag.start.distance_to(p.pos + Vector2(0, -13.5)) <= 25.0:
			g.drag.on_top = true
	if p.grounded and (airborne or not g.portals.blue.active): # pousou, recarregou
		charges = max_charges
	airborne = not p.grounded
	if p.pos.y > FLOOR + 14.0 and (p.pos.y > 340.0 or over_hole(p.pos.x, 8.0, "espinho")
			or over_hole(p.pos.x, 8.0, "lava")):
		_trap()
		return
	if g.block_objects.hazards(delta):
		_trap("lava atrás")
		return
	if g.mage_death.active():
		return
	if p.grounded and p.invuln < 0.5 and not g.portals.blue.active and p.pos.y <= FLOOR \
			and not (p.pos.y > FLOOR - 2.0 and over_hole(p.pos.x, 16.0)) \
			and not g.block_objects.near_fire(p.pos.x) and not g.block_objects.player_on_box():
		g.checkpoint = _away_from_edge(p.pos)

## Voltar colado na beira com o dedo no analogico derrubava de novo na hora:
## um tropeco comia os 4 coracoes em 1 s. Em ilha estreita, volta no meio.
func _away_from_edge(pos: Vector2) -> Vector2:
	if pos.y < FLOOR - 2.0:
		return pos
	var left := -INF
	var right := INF
	for h in room.buracos:
		if h[1] <= pos.x:
			left = maxf(left, h[1])
		elif h[0] >= pos.x:
			right = minf(right, h[0])
	var x: float = (left + right) * 0.5 if right - left < EDGE_GAP * 2.0 \
		else clampf(pos.x, left + EDGE_GAP, right - EDGE_GAP)
	var safe := Vector2(x, pos.y)
	return safe if g.portal._fits(safe, g.player.size) else pos

## Direcao do jogador, sem o dedo que ficou apertado desde antes da queda.
func filter_axis(axis: float, delta: float) -> float:
	if g.block_boss.holds():
		return g.block_boss.axis()
	if held_t <= 0.0:
		return axis
	held_t = held_t - delta if signf(axis) == held_dir else 0.0
	return 0.0 if held_t > 0.0 else axis

func count_hit(place: String) -> void:
	hits += 1
	where[place] = where.get(place, 0) + 1

func over_hole(x: float, slack: float, kind: String = "") -> bool:
	for h in room.buracos:
		if (kind == "" or h[2] == kind) and x > h[0] - slack and x < h[1] + slack:
			return true
	return false

func update(delta: float) -> void:
	safe_t = maxf(0.0, safe_t - delta)
	g.block_objects.update(delta)
	g.block_enemies.update(delta)
	g.block_boss.update(delta)
	if g.mage_death.active():
		return
	var pos: Vector2 = g.player.pos
	for key in ["bau", "segredo"]:
		for b in room[key]:
			var id := "%s%d" % [key, b[0]]
			if not found.has(id) and pos.distance_to(Vector2(b[0], b[1])) < 24.0:
				found[id] = true
				g.audio.sfx("bau" if key == "bau" else "segredo")
				g.fx._burst(Vector2(b[0], b[1] - 8), 16, Color.html("#d9a53a"), 90.0)
				g.ui._show_message("Baú!" if key == "bau" else "Segredo!", 1.4)
	locked_msg = maxf(0.0, locked_msg - delta)
	if pos.x > g.room_width - 28.0:
		if not exit_locked():
			if not g.block_boss.fade_out():
				_finish()
		elif locked_msg <= 0.0:
			locked_msg = 2.0
			if g.block_boss.phase != "morte":
				g.ui._show_message("Trancada: ainda há inimigo de escudo.", 1.6)

func exit_locked() -> bool:
	if g.block_boss.locks_exit():
		return true
	for e in g.enemies:
		if not e.dead and e.shield not in ["", "weight"]:
			return true
	return false

# ------------------------------------------------------------ dano

## Espinho ou fosso: custa 1 coracao, mesmo piscando, e volta ao chao firme.
func _trap(place: String = "") -> void:
	for i in range(room.buracos.size()):
		if place == "" and g.player.pos.x < room.buracos[i][1] + 8.0:
			place = "vão %d" % (i + 1)
	count_hit(place)
	if g.player.pos.y > FLOOR and max_charges > 1 and charges > 0:
		unused += 1
		if unused >= 2: # caiu de novo com portal sobrando: talvez nao saiba que da
			g.ui._show_message("Aqui cabem TRÊS portais no mesmo pulo!", 4.0)
	falls += 1
	if falls >= 2 and room.tip != "": # travou: diz o que a sala nao mostra
		g.ui._show_message(room.tip, 4.0)
	held_dir = signf(Input.get_axis("move_left", "move_right") + g.joy_x)
	held_t = HOLD_TIME if held_dir != 0.0 else 0.0
	g.player.hp -= 1.0
	g.audio.sfx("hurt")
	g.flash_a = 0.34
	g.flash_color = Color.html("#ff2a44")
	g.shake = maxf(g.shake, 3.0)
	if g.player.hp <= 0.0:
		g.mage_death.start()
		return
	g.player.pos = g.checkpoint
	_stand_still()
	g.drag = {} # o arrasto era de antes da queda
	g.input.trail.clear()
	Engine.time_scale = 1.0

func _stand_still() -> void:
	g.player.vel = Vector2.ZERO
	g.player.knock_t = 0.0
	g.player.grounded = true
	g.player.portal_cd = 0.0
	g.player.portal_inside = false
	g.player.invuln = INVULN
	safe_t = SAFE_MAX
	g.block_objects.back_off(g.player.pos.x)
	g.block_objects.recover_boxes(g.player.pos)
	g.portals.blue.active = false
	g.portals.orange.active = false
	charges = max_charges
	g.camera_sys._snap_camera()

## Acabaram os coracoes: comeco da sala; quem ja morreu continua morto.
func after_death() -> void:
	g.player.pos = Vector2(room.spawn[0], room.spawn[1])
	g.checkpoint = g.player.pos
	_stand_still()
	for i in range(g.enemies.size()):
		if not g.enemies[i].dead:
			g.enemies[i] = g.block_enemies.make(room.enemies[i])
	g.block_boss.again()
	g.ui._show_message(room.hint if g.room_deaths >= 3 else "De volta!", 2.0)

# ------------------------------------------------------------ magia

## Alvo da mira: inimigo sem escudo, corrente, portal azul, inimigo de escudo.
func magic_target(from: Vector2) -> Vector2:
	var best := _nearest(from, 340.0, false)
	if best == Vector2.INF and g.portals.blue.active:
		best = g.portals.blue.pos
		if best.distance_to(from) < 20.0: # azul aberto no proprio mago
			best = from + Vector2(g.player.face * 100.0, 0)
	if best == Vector2.INF:
		best = _nearest(from, 340.0, true)
	return best

func _nearest(from: Vector2, reach: float, shielded: bool, dir: Vector2 = Vector2.ZERO) -> Vector2:
	var points: Array[Vector2] = []
	for e in g.enemies:
		if not e.dead and e.get("hidden", 0.0) <= 0.0 and (e.shield != "") == shielded:
			points.append(e.pos + Vector2(0, -e.size.y * 0.5))
	var best := _pick(from, reach, dir, points)
	if best == Vector2.INF and not shielded:
		points.clear()
		for i in range(room.alavanca.size()):
			var a: Array = room.alavanca[i]
			if g.block_objects.levers[i] <= 0.0 and a[4] != "lacre":
				points.append(Vector2(a[0], a[1]))
		best = _pick(from, reach, dir, points)
	return best

func _pick(from: Vector2, reach: float, dir: Vector2, points: Array[Vector2]) -> Vector2:
	var best := Vector2.INF
	for p in points:
		var d := from.distance_to(p)
		if d < reach and not g.combat._segment_blocked(from, p) \
				and (dir == Vector2.ZERO or (p - from).normalized().dot(dir) > 0.7):
			reach = d
			best = p
	return best

## Magia que saiu do portal procura um alvo na frente dela.
func steer(p: Dictionary) -> void:
	var target := _nearest(p.pos, 200.0, false, p.vel.normalized())
	if target != Vector2.INF:
		p.vel = (target - p.pos).normalized() * MAGIC_SPEED

# ------------------------------------------------------------ registro

func tick_clock(delta: float) -> void:
	if on() and g.state == "playing":
		clock += delta / Engine.time_scale

func _finish() -> void:
	g.save.set_value("blocos", room.cod, {"tempo": clock, "golpes": hits, "onde": where,
		"mortes": g.room_deaths, "achados": maxi(found.size(), int(record(index).get("achados", 0))),
		"total": room.bau.size() + room.segredo.size()})
	g.audio.sfx("gate")
	if room.cod != LAST and index + 1 < Data.ROOMS.size():
		load_room(index + 1)
	else:
		g.ui._show_block_end()

func record(i: int) -> Dictionary:
	return g.save.get_value("blocos", Data.ROOMS[i].cod, {})

## Salas de cada lugar: [nome, [indices]].
func places() -> Array:
	var out: Array = []
	for i in range(Data.ROOMS.size()):
		if out.is_empty() or out[-1][0] != Data.ROOMS[i].place:
			out.append([Data.ROOMS[i].place, []])
		out[-1][1].append(i)
	return out

## Resumo curto da tela final: dois lugares por linha.
func summary() -> String:
	var text := ""
	var total := 0.0
	var n := 0
	for place in places():
		var sums := [0, 0.0, 0, 0]
		for i in place[1]:
			var r := record(i)
			if not r.is_empty():
				sums[0] += 1
				sums[1] += r.tempo
				sums[2] += r.golpes
				sums[3] += r.mortes
		total += sums[1]
		n += 1
		text += "%s %d/%d: %s, %d golpes%s" % [place[0], sums[0], place[1].size(),
			g.ui._format_time(sums[1]), sums[2], "\n" if n % 2 == 0 else "     "]
	return text + "Tempo total: %s" % g.ui._format_time(total)

## Uma linha por sala, para copiar e mandar.
func report() -> String:
	var lines: Array[String] = []
	var total := 0.0
	for i in range(Data.ROOMS.size()):
		var r := record(i)
		if r.is_empty():
			lines.append("%s  —" % Data.ROOMS[i].cod)
			continue
		total += r.tempo
		var places := ""
		for k in r.get("onde", {}):
			places += ", %s: %d" % [k, r.onde[k]]
		if places != "":
			places = " (%s)" % places.trim_prefix(", ")
		lines.append("%s  %s  golpes %d%s  mortes %d%s" % [Data.ROOMS[i].cod, g.ui._format_time(r.tempo),
			r.golpes, places, r.mortes, "  baú/segredo %d de %d" % [r.achados, r.total] if r.total > 0 else ""])
	lines.append("Total  %s" % g.ui._format_time(total))
	return "\n".join(lines)
