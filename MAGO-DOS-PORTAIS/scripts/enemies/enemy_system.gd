extends RefCounted
## Inimigos: fabrica por tipo, IA simples, escudo arcano, dano e queda.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Balance = preload("res://scripts/core/balance.gd")
const RoomData = preload("res://scripts/rooms/room_data.gd")

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


func _enemy(kind: String, pos: Vector2, shield: String = "") -> Dictionary:
	# Stats vem de core/balance.gd (ENEMY_STATS): novo inimigo entra la.
	var stats: Dictionary = Balance.ENEMY_STATS.get(kind, Balance.ENEMY_STATS["goblin"])
	return {
		"kind": kind, "pos": pos, "home": pos, "vel": Vector2.ZERO,
		"hp": stats.hp, "max_hp": stats.hp, "speed": stats.speed,
		"size": stats.size, "face": -1,
		"grounded": true, "attack_cd": randf_range(0.4, 1.2), "flash": 0.0,
		"stun": 0.0, "portal_cd": 0.0, "portal_inside": false,
		"active": false, "dead": false, "shield": shield, "verb_fall": false,
		"phase": randf() * TAU,
	}

func _damage_enemy(enemy: Dictionary, amount: float, knockback: Vector2) -> void:
	if enemy.dead:
		return
	enemy.hp -= amount
	enemy.flash = 0.14
	enemy.active = true
	enemy.vel += knockback * (0.25 if enemy.kind == "boss" else 1.0)
	g.audio.sfx("hit")
	if enemy.hp > 0.0:
		g.audio.sfx(enemy.kind + "_dor")
	g.freeze = maxf(g.freeze, 0.035)
	g.fx._burst(enemy.pos + Vector2(0, -enemy.size.y * 0.5), 9, Color.html("#ffbf66"), 95.0)
	if enemy.hp <= 0.0:
		enemy.dead = true
		g.fx._add_score(300 if enemy.kind == "boss" else 100, enemy.pos)
		g.fx._ring(enemy.pos + Vector2(0, -enemy.size.y * 0.5), Color.html("#d98cff"))
		g.freeze = maxf(g.freeze, 0.07)
		g.shake = maxf(g.shake, 2.6)
		g.audio.sfx("die")
		g.audio.sfx(enemy.kind + "_morre")
		g.fx._burst(enemy.pos + Vector2(0, -14), 30, Color.html("#d98cff"), 140.0)
		if enemy.kind == "boss":
			g.boss_defeated = true
			g.ui._show_message("Guardião derrotado! O portão pode abrir.", 3.4)
			g.audio.sfx("gate")
		elif not g.blocks.on() and randf() < 0.7:
			g.pickups.append({"pos": enemy.pos + Vector2(0, -18),
				"vel": Vector2(randf_range(-35, 35), -130),
				"kind": "heart", "life": 9.0, "portal_cd": 0.0, "portal_inside": false})

func _apply_fall_damage(enemy: Dictionary, impact_speed: float) -> void:
	if impact_speed > 335.0 and not enemy.dead:
		enemy.stun = 1.15
		g.fx._trick("queda", "Queda pelo portal! Dano e atordoamento!")
		if not enemy.verb_fall:
			enemy.verb_fall = true
			g.fx._verb_action("derrubar", "DERRUBOU", enemy.pos, 40)
		_damage_enemy(enemy, (impact_speed - 280.0) * 0.22, Vector2(0, -40))
		g.fx._burst(enemy.pos, 14, Color.html("#ffd973"), 90.0)
		g.shake = maxf(g.shake, 2.2)

func _enemy_shoot(enemy: Dictionary, target: Vector2) -> void:
	var from: Vector2 = enemy.pos + Vector2(enemy.face * 12.0, -enemy.size.y * 0.65)
	var base_dir = (target - from).normalized()
	var angles = [0.0]
	if enemy.kind == "boss":
		angles = [-0.22, 0.0, 0.22] if enemy.hp >= enemy.max_hp * 0.45 else [-0.42, -0.21, 0.0, 0.21, 0.42]
	for a in angles:
		g.projectiles.append({
			"pos": from, "vel": base_dir.rotated(a) * 165.0, "friendly": false,
			"damage": 10.0 if enemy.kind == "boss" else 8.0, "life": 3.2,
			"portal_cd": 0.0, "portal_inside": false,
			"redirected": false, "through_portal": false, "color": Color.html("#ff738c"),
		})
	g.audio.sfx("cast")

func _stop_at_edge(enemy: Dictionary) -> void:
	# Inimigo de chao nao anda para fora da plataforma nem cai no buraco.
	if not enemy.grounded or enemy.vel.x == 0.0:
		return
	var ahead = Vector2(enemy.pos.x + signf(enemy.vel.x) * (enemy.size.x * 0.5 + 7.0),
		enemy.pos.y + 7.0)
	for solid in g.solids:
		if solid.has_point(ahead):
			return
	enemy.vel.x = 0.0

func _update_enemies(delta: float) -> void:
	var pc: Vector2 = g.player.pos + Vector2(0, -15)
	for enemy in g.enemies:
		if enemy.dead:
			continue
		enemy.flash = maxf(0.0, enemy.flash - delta)
		enemy.portal_cd = maxf(0.0, enemy.portal_cd - delta)
		enemy.attack_cd = maxf(0.0, enemy.attack_cd - delta)
		enemy.stun = maxf(0.0, enemy.stun - delta)
		var ec: Vector2 = enemy.pos + Vector2(0, -enemy.size.y * 0.5)
		if not enemy.active and pc.distance_to(ec) < 300.0:
			enemy.active = true
		if not enemy.active:
			continue
		if enemy.kind == "boss" and not g.boss_started:
			continue
		var to_player = pc - ec
		enemy.face = 1 if to_player.x >= 0.0 else -1
		if enemy.stun > 0.0:
			if enemy.kind != "bat":
				_apply_fall_damage(enemy, g.physics._move_entity(enemy, delta, true))
			g.portal._check_portal_for(enemy, "enemy")
			continue
		if enemy.kind == "bat":
			enemy.phase += delta * 6.0
			var target = pc + Vector2(0, -34.0 + sin(enemy.phase) * 10.0)
			var desired: Vector2 = (target - ec).normalized() * enemy.speed
			enemy.vel = enemy.vel.lerp(desired, clampf(delta * 3.0, 0.0, 1.0))
			enemy.pos += enemy.vel * delta
			if ec.distance_to(pc) < 24.0 and enemy.attack_cd <= 0.0:
				enemy.attack_cd = 1.4
				g.player_ctl._damage_player(7.0, Vector2(enemy.face * 150.0, -60.0))
		elif enemy.kind in ["cultist", "boss"]:
			var keep = 150.0 if enemy.kind == "cultist" else 190.0
			if absf(to_player.x) > keep + 26.0:
				enemy.vel.x = signf(to_player.x) * enemy.speed
			elif absf(to_player.x) < keep - 34.0:
				enemy.vel.x = -signf(to_player.x) * enemy.speed * 0.7
			else:
				enemy.vel.x = move_toward(enemy.vel.x, 0.0, 500.0 * delta)
			_stop_at_edge(enemy)
			_apply_fall_damage(enemy, g.physics._move_entity(enemy, delta, true))
			if enemy.attack_cd <= 0.0 and absf(to_player.x) < 340.0:
				enemy.attack_cd = 2.7 if enemy.kind == "cultist" else (2.0 if enemy.hp < enemy.max_hp * 0.45 else 2.6)
				_enemy_shoot(enemy, pc)
		else: # goblin
			if absf(to_player.x) > 24.0:
				enemy.vel.x = signf(to_player.x) * enemy.speed
			else:
				enemy.vel.x = 0.0
				if enemy.attack_cd <= 0.0 and absf(to_player.y) < 30.0:
					enemy.attack_cd = 1.3
					g.player_ctl._damage_player(8.0, Vector2(enemy.face * 180.0, -70.0))
			_stop_at_edge(enemy)
			_apply_fall_damage(enemy, g.physics._move_entity(enemy, delta, true))
		g.portal._check_portal_for(enemy, "enemy")
		if enemy.pos.y > 360.0 and not enemy.dead:
			# Caiu no fosso (portal/empurrao): morre na queda.
			g.fx._trick("queda", "Caiu no fosso!")
			if not enemy.verb_fall:
				enemy.verb_fall = true
				g.fx._verb_action("derrubar", "DERRUBOU NO FOSSO", g.player.pos, 40)
			_damage_enemy(enemy, 9999.0, Vector2.ZERO)
