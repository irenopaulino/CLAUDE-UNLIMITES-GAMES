extends RefCounted
## Inimigos e chefes da fase em blocos.
## Comportamento igual ao de planejamento/simulador/jogo.js (pensa).
## Escudos (tudo menos "" ignora a magia):
##   fall        so queda alta ou buraco mata
##   redirected  so tiro devolvido pelo portal mata
##   heavy       pesado demais para o portal: so caixa na cabeca
##   weight      nao morre nem tranca a saida; serve de peso no botao

const STATS := {
	"goblin": {"size": Vector2(16, 24), "hp": 45.0, "speed": 52.0},
	"skeleton": {"size": Vector2(14, 26), "hp": 55.0, "speed": 34.0},
	"spider": {"size": Vector2(18, 14), "hp": 45.0, "speed": 0.0},
	"bat": {"size": Vector2(14, 12), "hp": 30.0, "speed": 58.0},
	"cultist": {"size": Vector2(14, 26), "hp": 55.0, "speed": 0.0},
	"hound": {"size": Vector2(26, 20), "hp": 70.0, "speed": 95.0},
	"eyelet": {"size": Vector2(12, 12), "hp": 30.0, "speed": 0.0},
	"guardian": {"size": Vector2(30, 48), "hp": 8.0, "speed": 30.0},
	"eye": {"size": Vector2(44, 44), "hp": 18.0, "speed": 0.0},
}
const BOSSES := ["guardian", "eye"]
const SHOOTERS := ["skeleton", "cultist", "guardian", "eye"]
const FLYERS := ["spider", "bat", "eyelet", "eye"]
const EYE_SPOTS := [Vector2(700, 110), Vector2(260, 100), Vector2(480, 84), Vector2(840, 90), Vector2(140, 110)]
const DEADLY_FALL := 484.0   # velocidade depois de cair 143 px
const WAKE := 240.0          # distancia em que o do chao comeca a andar
const BAT_WAKE := 230.0
const SHOT_RANGE := 340.0
const SHOT_SPEED := 165.0
const SHOT_WARN := 0.4       # aviso antes de atirar
const SHOT_WAIT := 1.9
const RAY_SPEED := 300.0
const BOSS_SAFE := 0.6       # um leque devolvido conta um acerto so

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


func make(data: Array) -> Dictionary:
	var e: Dictionary = g.enemies_sys._enemy(data[0], Vector2(data[1], data[2]), data[3])
	var s: Dictionary = STATS[data[0]]
	e.size = s.size
	e.hp = s.hp
	e.max_hp = s.hp
	e.speed = s.speed
	e.active = true
	e.attack_cd = 1.2
	e.aim = 0.0
	e.face = -1
	e.safe = 0.0
	e.hidden = 0.0
	e.move_t = 5.0
	e.feint = false
	return e

func is_boss(e: Dictionary) -> bool:
	return e.kind in BOSSES

func shot(from: Vector2, vel: Vector2, life: float, kind: String = "") -> Dictionary:
	return {"pos": from, "vel": vel, "friendly": false, "damage": 1.0, "life": life, "kind": kind,
		"portal_cd": 0.0, "portal_inside": false, "redirected": false, "through_portal": false,
		"color": Color.html("#ff3b4e")}

func update(delta: float) -> void:
	for e in g.enemies:
		if e.dead:
			continue
		e.flash = maxf(0.0, e.flash - delta)
		e.portal_cd = maxf(0.0, e.portal_cd - delta)
		e.safe = maxf(0.0, e.safe - delta)
		e.hidden = maxf(0.0, e.hidden - delta)
		var player: Vector2 = g.player.pos
		e.face = 1 if player.x > e.pos.x else -1
		if e.kind == "spider":
			e.pos.y = e.home.y + sin(g.room_time * 1.3 + e.home.x) * 38.0
		elif e.kind == "bat":
			_fly(e, player, delta)
		elif e.kind == "eyelet":
			var turn: float = g.room_time * 1.5 + e.home.y
			e.pos = e.home + Vector2(cos(turn) * 26.0, sin(turn) * 20.0)
		elif e.kind == "eye":
			_blink_away(e, player, delta)
		elif not _walk(e, player, delta):
			continue
		if e.kind in SHOOTERS:
			_shoot(e, player, delta)
		if e.shield == "weight" or e.hidden > 0.0:
			continue
		if absf(player.x - e.pos.x) < e.size.x * 0.5 + 6.0 \
				and player.y > e.pos.y - e.size.y and player.y - g.player.size.y < e.pos.y:
			if g.blocks.safe_t > 0.0 and g.player.invuln > 0.0: # voltou em cima dele: da tempo de sair
				g.player.invuln = maxf(g.player.invuln, 0.2)
				continue
			g.player_ctl._damage_player(1.0, Vector2(-g.player.face * 150.0, -150.0))
			if g.mage_death.active():
				return

func _fly(e: Dictionary, player: Vector2, delta: float) -> void:
	var chest := player + Vector2(0, -14)
	var here: Vector2 = e.pos + Vector2(0, -6)
	var sees: bool = chest.distance_to(here) < BAT_WAKE and not g.combat._segment_blocked(here, chest)
	var target: Vector2 = chest if sees else e.home
	if target.distance_to(e.pos) > 4.0:
		e.pos += (target - e.pos).normalized() * e.speed * delta

## Anda no chao, atravessa portal e morre na queda. Falso se morreu.
func _walk(e: Dictionary, player: Vector2, delta: float) -> bool:
	var dx: float = player.x - e.pos.x
	if e.grounded:
		e.vel.x = 0.0
		if e.speed > 0.0 and absf(dx) < (900.0 if is_boss(e) else WAKE) \
				and absf(dx) > (130.0 if e.shield == "redirected" else 6.0) and absf(player.y - e.pos.y) < 90.0 \
				and _has_floor(e.pos + Vector2(signf(dx) * (e.size.x * 0.5 + 8.0), 0)):
			e.vel.x = signf(dx) * e.speed * (1.6 if is_boss(e) and e.hp <= 2.0 else 1.0)
	elif e.portal_cd <= 0.0 and absf(e.vel.x) < 100.0:
		e.vel.x = 0.0
	if g.physics._move_entity(e, delta, true) > DEADLY_FALL and not e.shield in ["heavy", "weight"] and not is_boss(e):
		kill(e)
	elif e.pos.y > 335.0 or (e.pos.y > 252.0 and g.blocks.over_hole(e.pos.x, 0.0, "espinho")) \
			or (e.pos.y > 252.0 and g.blocks.over_hole(e.pos.x, 0.0, "lava")):
		kill(e)
	if e.dead:
		return false
	if e.kind == "guardian" and e.hp <= 5.0 and e.grounded and fposmod(g.room_time, 3.0) < delta:
		e.vel.y = -330.0
	if e.shield == "heavy" or is_boss(e):
		_too_heavy(e)
	else:
		g.portal._check_portal_for(e, "enemy")
	return true

func _has_floor(at: Vector2) -> bool:
	for s in g.solids:
		if at.x > s.position.x and at.x < s.end.x and absf(s.position.y - at.y) < 6.0:
			return true
	return false

func _too_heavy(e: Dictionary) -> void:
	var c: Vector2 = e.pos + Vector2(0, -e.size.y * 0.5)
	if g.portals.blue.active and minf(c.distance_to(g.portals.blue.pos), c.distance_to(g.portals.orange.pos)) < 25.0:
		g.ui._show_message("Pesado demais para o portal!", 1.4)

## Goblin que serve de peso nao morre: volta ao lugar.
func kill(e: Dictionary) -> void:
	if e.dead:
		return
	if e.shield == "weight":
		e.pos = e.home
		e.vel = Vector2.ZERO
		e.portal_inside = false
		g.ui._show_message("O %s voltou para o lugar dele." % ("cultista" if e.kind == "cultist" else "goblin"), 1.8)
		return
	g.enemies_sys._damage_enemy(e, 9999.0, Vector2.ZERO)

func _eyelets_alive() -> bool:
	return g.enemies.any(func(o: Dictionary) -> bool: return o.kind == "eyelet" and not o.dead)

## O Olho some e aparece em outro ponto. Abaixo da metade da vida, uma vez
## sim, uma nao, ele some e volta no mesmo lugar.
func _blink_away(e: Dictionary, player: Vector2, delta: float) -> void:
	e.move_t -= delta
	if e.move_t > 0.0:
		return
	e.aim = 0.0
	e.hidden = 0.5
	g.audio.sfx("some")
	g.fx._burst(e.pos + Vector2(0, -22), 18, Color.html("#c56bff"), 90.0)
	e.feint = e.hp <= 9.0 and not e.feint
	if e.feint:
		e.move_t = 1.6
		e.attack_cd = 0.7
		return
	var spots: Array = EYE_SPOTS.filter(func(p: Vector2) -> bool:
		return p.distance_to(player) > 150.0 and absf(p.x - e.pos.x) > 30.0)
	e.pos = spots[int(g.room_time * 7.0) % spots.size()] + Vector2(0, 22)
	e.move_t = 5.0
	e.attack_cd = 1.1

func _shoot(e: Dictionary, player: Vector2, delta: float) -> void:
	var ray: bool = e.kind == "eye"
	var from: Vector2 = e.pos + Vector2(0, -e.size.y * 0.5 - (0.0 if ray else 1.0))
	var chest := player + Vector2(0, -15)
	if e.aim > 0.0:
		e.aim -= delta
		if e.aim <= 0.0:
			var angles := [0.0]
			if e.kind == "guardian" and e.hp <= 5.0:
				angles = [-0.22, 0.0, 0.22] if e.hp > 2.0 else [-0.42, -0.21, 0.0, 0.21, 0.42]
			for a in angles:
				g.projectiles.append(shot(from, (chest - from).normalized().rotated(a) * (RAY_SPEED if ray else SHOT_SPEED),
					4.0, "ray" if ray else ""))
			g.audio.sfx("raio" if ray else "tiro", e.pos)
		return
	e.attack_cd -= delta
	if e.attack_cd <= 0.0 and from.distance_to(chest) < (700.0 if is_boss(e) else SHOT_RANGE) \
			and not g.combat._segment_blocked(from, chest):
		e.aim = 0.6 if ray else SHOT_WARN
		e.attack_cd = SHOT_WAIT
		if ray:
			e.attack_cd = 1.2 if e.hp <= 9.0 else 2.2
		elif is_boss(e):
			e.attack_cd = 1.2 if e.hp <= 2.0 else 1.7

# ------------------------------------------------------------ levar tiro

## Magia ou tiro devolvido acertou alguem? Verdadeiro = o tiro acaba aqui.
func take_shot(p: Dictionary) -> bool:
	for e in g.enemies:
		if e.dead or e.hidden > 0.0 or not _touches(p.pos, e):
			continue
		if e.shield == "":
			if p.friendly:
				g.enemies_sys._damage_enemy(e, p.damage, p.vel.normalized() * 150.0)
			else:
				kill(e)
		elif e.shield == "redirected" and p.redirected:
			if not is_boss(e):
				kill(e)
			elif e.kind == "eye" and _eyelets_alive():
				_blocked(p, "Os olhinhos protegem o Olho!")
			elif e.safe <= 0.0:
				e.safe = BOSS_SAFE
				g.enemies_sys._damage_enemy(e, 3.0 if e.kind == "eye" else 1.0, Vector2.ZERO)
				e.flash = 0.3
				e.move_t = 0.4
		else:
			_blocked(p, {"fall": "Escudo arcano! Derrube ele pelo portal!",
				"redirected": "Escudo arcano! Só tiro inimigo fere ele!",
				"heavy": "Escudo arcano! E ele é pesado demais para o portal.",
				"weight": "Escudo arcano! A magia não fere ele."}[e.shield])
			g.juice.blocked(p.pos, e)
		return true
	return false

func _touches(at: Vector2, e: Dictionary) -> bool:
	if absf(at.x - e.pos.x) <= e.size.x * 0.5 + 5.0 and at.y >= e.pos.y - e.size.y - 5.0 and at.y <= e.pos.y + 5.0:
		return true
	var center: Vector2 = e.pos + Vector2(0, -e.size.y * 0.5)
	return at.distance_to(center) < 17.0 + e.size.x * 0.3 and not is_boss(e) \
		and not g.combat._segment_blocked(at, center)

func _blocked(p: Dictionary, text: String) -> void:
	g.fx._burst(p.pos, 10, Color.html("#73ffe0"), 80.0)
	g.audio.sfx("escudo")
	g.ui._show_message(text, 1.8)
