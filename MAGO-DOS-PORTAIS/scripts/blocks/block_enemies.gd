extends RefCounted
## Inimigos da fase em blocos: goblin, caveira, aranha e morcego.
## Comportamento igual ao de planejamento/simulador/jogo.js (pensa).
## Escudo "fall": magia nao fere; so queda alta ou buraco mata.

const STATS := {
	"goblin": {"size": Vector2(16, 24), "hp": 45.0, "speed": 52.0},
	"skeleton": {"size": Vector2(14, 26), "hp": 55.0, "speed": 34.0},
	"spider": {"size": Vector2(18, 14), "hp": 45.0, "speed": 0.0},
	"bat": {"size": Vector2(14, 12), "hp": 30.0, "speed": 58.0},
}
const DEADLY_FALL := 484.0   # velocidade depois de cair 143 px
const WAKE := 240.0          # distancia em que o do chao comeca a andar
const BAT_WAKE := 230.0
const SHOT_RANGE := 340.0
const SHOT_SPEED := 165.0
const SHOT_WARN := 0.4       # aviso antes de atirar
const SHOT_WAIT := 1.9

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
	return e

func update(delta: float) -> void:
	for e in g.enemies:
		if e.dead:
			continue
		e.flash = maxf(0.0, e.flash - delta)
		e.portal_cd = maxf(0.0, e.portal_cd - delta)
		var player: Vector2 = g.player.pos
		e.face = 1 if player.x > e.pos.x else -1
		if e.kind == "spider":
			e.pos.y = e.home.y + sin(g.room_time * 1.3 + e.home.x) * 38.0
		elif e.kind == "bat":
			_fly(e, player, delta)
		elif not _walk(e, player, delta):
			continue
		if e.kind == "skeleton":
			_shoot(e, player, delta)
		if absf(player.x - e.pos.x) < e.size.x * 0.5 + 6.0 \
				and player.y > e.pos.y - e.size.y and player.y - g.player.size.y < e.pos.y:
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
		if absf(dx) < WAKE and absf(dx) > 6.0 and absf(player.y - e.pos.y) < 90.0 \
				and _has_floor(e.pos + Vector2(signf(dx) * (e.size.x * 0.5 + 8.0), 0)):
			e.vel.x = signf(dx) * e.speed
	elif e.portal_cd <= 0.0 and absf(e.vel.x) < 100.0:
		e.vel.x = 0.0
	if g.physics._move_entity(e, delta, true) > DEADLY_FALL:
		_kill(e)
	elif e.pos.y > 335.0 or (e.pos.y > 252.0 and g.blocks.over_hole(e.pos.x, 0.0, "espinho")):
		_kill(e)
	if e.dead:
		return false
	g.portal._check_portal_for(e, "enemy")
	return true

func _has_floor(at: Vector2) -> bool:
	for s in g.solids:
		if at.x > s.position.x and at.x < s.end.x and absf(s.position.y - at.y) < 6.0:
			return true
	return false

func _kill(e: Dictionary) -> void:
	g.enemies_sys._damage_enemy(e, 9999.0, Vector2.ZERO)

func _shoot(e: Dictionary, player: Vector2, delta: float) -> void:
	var from: Vector2 = e.pos + Vector2(0, -e.size.y * 0.5 - 1.0)
	var chest := player + Vector2(0, -15)
	if e.aim > 0.0:
		e.aim -= delta
		if e.aim <= 0.0:
			g.projectiles.append({"pos": from, "vel": (chest - from).normalized() * SHOT_SPEED,
				"friendly": false, "damage": 99.0, "life": 4.0, "portal_cd": 0.0, "portal_inside": false,
				"redirected": false, "through_portal": false, "color": Color.html("#ff3b4e")})
			g.audio.sfx("cast")
		return
	e.attack_cd -= delta
	if e.attack_cd <= 0.0 and from.distance_to(chest) < SHOT_RANGE and not g.combat._segment_blocked(from, chest):
		e.aim = SHOT_WARN
		e.attack_cd = SHOT_WAIT
