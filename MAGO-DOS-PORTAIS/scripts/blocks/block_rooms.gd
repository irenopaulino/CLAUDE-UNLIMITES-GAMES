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
const CHARGES := 1
const BLINK := 1.2          # segundos acesa e segundos apagada
const EDGE_GAP := 40.0      # a volta da queda fica longe da beira
const HOLD_TIME := 0.6      # e ignora por um instante o dedo que ja estava apertando
const EDGE_SIGHT := 150.0   # distancia da beira em que a camera adianta
const LANDING_SIGHT := 50.0 # quanto do outro lado aparece
const MAGE_SIDE := 190.0    # mago a no minimo 50 px da borda da tela
const CHAIN_RADIUS := 15.0
const MAGIC_SPEED := 360.0

var g: Node2D
var index := -1             # -1 = fora da fase em blocos
var room: Dictionary = {}
var charges := CHARGES
var hits := 0
var clock := 0.0            # tempo real na sala, contando mira lenta e mortes
var chain_down := false
var found: Dictionary = {}  # baus e segredos ja pegos na sala
var locked_msg := 0.0
var held_dir := 0.0
var held_t := 0.0
var where: Dictionary = {}  # golpes por lugar: "vao 1", "inimigo"

func _init(game: Node2D) -> void:
	g = game


func on() -> bool:
	return index >= 0

func leave() -> void:
	index = -1
	g.player.max_hp = 100.0

func start(i: int) -> void:
	g.rooms._reset_run()
	load_room(i)
	g.ui._resume_game()
	g.audio.start_music()

func load_room(i: int) -> void:
	index = i
	room = Data.ROOMS[i]
	g.room_name = "%s %s" % [room.cod, room.name]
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
	g.checkpoint = g.player.pos
	charges = CHARGES
	hits = 0
	clock = 0.0
	chain_down = false
	held_t = 0.0
	where = {}
	found = {}
	g.solids = _solids()
	g.enemies.clear()
	for e in room.enemies:
		g.enemies.append(g.block_enemies.make(e))
	g.rooms._start_room_state([], [])
	g.tutorial_step = 0 if i == 0 else 3
	g.ui._show_message("%s · %s" % [room.cod, room.name], 2.4)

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

func try_open(blue: Vector2, orange: Vector2) -> bool:
	var why := refusal(blue, orange)
	if why != "":
		g.audio.sfx("portal_close")
		g.ui._show_message("Um par por pulo: pise no chão." if why == "carga"
			else "A runa acesa corta os portais.", 1.4)
		return false
	charges = (CHARGES if g.player.grounded else charges) - 1
	return true

# ------------------------------------------------------------ quadro

## Logo depois de o mago andar e atravessar.
func after_player() -> void:
	var p: Dictionary = g.player
	if p.grounded and not g.portals.blue.active:
		charges = CHARGES
	if p.pos.y > FLOOR + 14.0 and (p.pos.y > 340.0 or over_hole(p.pos.x, 8.0, "espinho")):
		_trap()
		return
	if p.grounded and p.invuln < 1.0 and not g.portals.blue.active and p.pos.y <= FLOOR \
			and not (p.pos.y > FLOOR - 2.0 and over_hole(p.pos.x, 16.0)):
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
	if held_t <= 0.0:
		return axis
	held_t = held_t - delta if signf(axis) == held_dir else 0.0
	return 0.0 if held_t > 0.0 else axis

## Na beira ou no ar, a camera adianta ate o outro lado do buraco aparecer:
## o jogador precisa ver onde pisar antes de decidir. O mago nunca sai da tela.
func show_landing(cam: float) -> float:
	var x: float = g.player.pos.x
	for h in room.buracos:
		if g.player.face > 0 and x > h[0] - EDGE_SIGHT and x < h[1]:
			return maxf(cam, minf(h[1] + LANDING_SIGHT - 240.0, x + MAGE_SIDE))
		if g.player.face < 0 and x < h[1] + EDGE_SIGHT and x > h[0]:
			return minf(cam, maxf(h[0] - LANDING_SIGHT + 240.0, x - MAGE_SIDE))
	return cam

func count_hit(place: String) -> void:
	hits += 1
	where[place] = where.get(place, 0) + 1

func over_hole(x: float, slack: float, kind: String = "") -> bool:
	for h in room.buracos:
		if (kind == "" or h[2] == kind) and x > h[0] - slack and x < h[1] + slack:
			return true
	return false

func update(delta: float) -> void:
	g.block_enemies.update(delta)
	if g.mage_death.active():
		return
	var pos: Vector2 = g.player.pos
	for key in ["bau", "segredo"]:
		for b in room[key]:
			var id := "%s%d" % [key, b[0]]
			if not found.has(id) and pos.distance_to(Vector2(b[0], b[1])) < 24.0:
				found[id] = true
				g.audio.sfx("gem")
				g.fx._burst(Vector2(b[0], b[1] - 8), 16, Color.html("#d9a53a"), 90.0)
				g.ui._show_message("Baú!" if key == "bau" else "Segredo!", 1.4)
	locked_msg = maxf(0.0, locked_msg - delta)
	if pos.x > g.room_width - 28.0:
		if not exit_locked():
			_finish()
		elif locked_msg <= 0.0:
			locked_msg = 2.0
			g.ui._show_message("Trancada: ainda há inimigo de escudo.", 1.6)

func exit_locked() -> bool:
	for e in g.enemies:
		if not e.dead and e.shield != "":
			return true
	return false

# ------------------------------------------------------------ dano

## Espinho ou fosso: custa 1 coracao, mesmo piscando, e volta ao chao firme.
func _trap() -> void:
	for i in range(room.buracos.size()):
		if g.player.pos.x < room.buracos[i][1] + 8.0:
			count_hit("vão %d" % (i + 1))
			break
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
	g.player.invuln = 1.6
	_stand_still()

func _stand_still() -> void:
	g.player.vel = Vector2.ZERO
	g.player.knock_t = 0.0
	g.player.grounded = true
	g.portals.blue.active = false
	g.portals.orange.active = false
	charges = CHARGES
	g.camera_sys._snap_camera()

## Acabaram os coracoes: comeco da sala; quem ja morreu continua morto.
func after_death() -> void:
	g.player.pos = Vector2(room.spawn[0], room.spawn[1])
	g.checkpoint = g.player.pos
	_stand_still()
	for i in range(g.enemies.size()):
		if not g.enemies[i].dead:
			g.enemies[i] = g.block_enemies.make(room.enemies[i])
	g.ui._show_message(room.hint if g.room_deaths >= 3 else "De volta!", 2.0)

# ------------------------------------------------------------ magia

## Alvo da mira: inimigo sem escudo, corrente, portal azul, inimigo de escudo.
func magic_target(from: Vector2) -> Vector2:
	var best := _nearest(from, 340.0, false)
	if best == Vector2.INF and g.portals.blue.active:
		best = g.portals.blue.pos
	if best == Vector2.INF:
		best = _nearest(from, 340.0, true)
	return best

func _nearest(from: Vector2, reach: float, shielded: bool, dir: Vector2 = Vector2.ZERO) -> Vector2:
	var points: Array[Vector2] = []
	for e in g.enemies:
		if not e.dead and (e.shield != "") == shielded:
			points.append(e.pos + Vector2(0, -e.size.y * 0.5))
	var best := _pick(from, reach, dir, points)
	if best == Vector2.INF and not shielded and not chain_down:
		points.clear()
		for c in room.corrente:
			points.append(Vector2(c[0], c[1]))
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

func hit_chain(at: Vector2) -> bool:
	if chain_down:
		return false
	for c in room.corrente:
		if at.distance_to(Vector2(c[0], c[1])) < CHAIN_RADIUS:
			drop_chain()
			return true
	return false

func drop_chain() -> void:
	chain_down = true
	for c in room.corrente:
		g.solids.append(Rect2(c[2], c[3], c[4], 10))
		g.fx._burst(Vector2(c[2] + c[4] * 0.5, c[3]), 24, Color.html("#d9c24a"), 110.0)
	g.shake = maxf(g.shake, 3.0)
	g.audio.sfx("land")

# ------------------------------------------------------------ registro

func tick_clock(delta: float) -> void:
	if on() and g.state == "playing":
		clock += delta / Engine.time_scale

func _finish() -> void:
	g.save.set_value("blocos", room.cod, {"tempo": clock, "golpes": hits, "onde": where,
		"mortes": g.room_deaths, "achados": found.size(),
		"total": room.bau.size() + room.segredo.size()})
	g.audio.sfx("gate")
	if index + 1 < Data.ROOMS.size():
		load_room(index + 1)
	else:
		g.ui._show_block_end()

func record(i: int) -> Dictionary:
	return g.save.get_value("blocos", Data.ROOMS[i].cod, {})

## Resumo curto da tela final: duas salas por linha.
func summary() -> String:
	var text := ""
	var total := 0.0
	for i in range(Data.ROOMS.size()):
		var r := record(i)
		total += r.get("tempo", 0.0)
		text += "%s: %s" % [Data.ROOMS[i].cod, "não jogada" if r.is_empty() else
			"%s, %d golpes, %d mortes" % [g.ui._format_time(r.tempo), r.golpes, r.mortes]]
		text += "\n" if i % 2 else "     "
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
