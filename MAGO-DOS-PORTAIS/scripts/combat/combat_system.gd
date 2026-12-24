extends RefCounted
## Magia com mira automatica, projeteis, linha de visao e pickups.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Balance = preload("res://scripts/core/balance.gd")
const RoomData = preload("res://scripts/rooms/room_data.gd")

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


func _segment_blocked(a: Vector2, b: Vector2) -> bool:
	if g.blocks.on():
		return g.blocks.sight_blocked(a, b)
	var steps = maxi(2, int(a.distance_to(b) / 10.0))
	for i in range(1, steps):
		if g.physics._point_in_solid(a.lerp(b, float(i) / float(steps)), 0.0):
			return true
	return false

func _cast_magic() -> void:
	# Mira automatica so com linha de visao e alcance limitado; alvo
	# escondido ou com escudo de portal: atira no azul, sai no laranja.
	if g.cast_cd > 0.0:
		return
	g.cast_cd = Balance.MAGIC_COOLDOWN
	g.player.pose.cast = 0.0
	if g.tutorial_step == 2:
		g.tutorial_step = 3
	var center: Vector2 = g.player.pos + Vector2(0, -17)
	var target = Vector2.INF
	var target_shield = ""
	var best = 1e9
	if g.blocks.on():
		target = g.blocks.magic_target(center)
	for enemy in ([] if g.blocks.on() else g.enemies):
		if enemy.dead or (enemy.kind == "boss" and not g.boss_started):
			continue
		var ec: Vector2 = enemy.pos + Vector2(0, -enemy.size.y * 0.5)
		if absf(ec.x - g.cam_x) > g.view_w * 0.5 + 30.0 or center.distance_to(ec) > Balance.MAGIC_RANGE:
			continue
		if _segment_blocked(center, ec) \
				and not (g.portals.blue.active and g.portals.orange.active):
			continue
		var score = center.distance_to(ec) - (70.0 if signf(ec.x - center.x) == float(g.player.face) else 0.0)
		if score < best:
			best = score
			target = ec
			target_shield = String(enemy.get("shield", ""))
	var dir = Vector2(float(g.player.face), -0.12)
	if target != Vector2.INF:
		dir = (target - center).normalized()
		if g.portals.blue.active and g.portals.orange.active \
				and (_segment_blocked(center, target) or target_shield == "portal") \
				and not _segment_blocked(center, g.portals.blue.pos):
			dir = (g.portals.blue.pos - center).normalized()
		g.player.face = 1 if target.x >= center.x else -1
	dir = dir.normalized()
	g.projectiles.append({
		"pos": center + dir * 14.0, "vel": dir * 360.0, "friendly": true,
		"damage": Balance.MAGIC_DAMAGE, "life": 0.95, "portal_cd": 0.0, "portal_inside": false,
		"redirected": false, "through_portal": false, "color": Color.html("#8ce6ff"),
	})
	g.audio.sfx("cast")

func _update_projectiles(delta: float) -> void:
	for i in range(g.projectiles.size() - 1, -1, -1):
		var p: Dictionary = g.projectiles[i]
		p.life -= delta
		p.portal_cd = maxf(0.0, p.portal_cd - delta)
		if g.blocks.on() and p.friendly and p.through_portal:
			g.blocks.steer(p)
		var last: Vector2 = p.pos
		p.pos += p.vel * delta
		var hit_wall: bool = g.blocks.on() and g.blocks.wall_between(last, p.pos)
		var was_friendly: bool = p.friendly
		if g.portal._check_portal_for(p, "projectile"):
			hit_wall = false
			p.through_portal = true
			if not was_friendly and not p.redirected:
				p.redirected = true
				g.audio.sfx("devolve")
				g.fx._trick("devolver", "Você devolveu o tiro pelo portal!")
				if not g.portals.verb_flags.has("devolver"):
					g.portals.verb_flags["devolver"] = true
					g.fx._verb_action("devolver", "DEVOLVEU O TIRO", g.player.pos, 40)
			elif was_friendly:
				g.fx._trick("atirar_portal", "Magia através do portal!")
				if not g.portals.verb_flags.has("atirar"):
					g.portals.verb_flags["atirar"] = true
					g.fx._verb_action("atirar", "ATIROU ATRAVÉS", g.player.pos, 30)
		var remove: bool = p.life <= 0.0 or (g.blocks.on() and not hit_wall and g.block_objects.hit_lever(p))
		if not remove and (hit_wall or g.physics._point_in_solid(p.pos, -1.0)):
			if not p.friendly:
				g.fx._burst(p.pos, 7, p.color, 60.0)
			remove = true
		if not remove and (p.friendly or p.redirected):
			if g.blocks.on():
				remove = g.block_enemies.take_shot(p)
			for enemy in ([] if g.blocks.on() else g.enemies):
				if enemy.dead:
					continue
				var ec: Vector2 = enemy.pos + Vector2(0, -enemy.size.y * 0.5)
				if p.pos.distance_to(ec) < 17.0 + enemy.size.x * 0.3 \
						and not _segment_blocked(p.pos, ec):
					var shield = String(enemy.get("shield", ""))
					var shield_ok: bool = shield == "" \
						or (shield == "portal" and (p.through_portal or p.redirected)) \
						or (shield == "redirected" and p.redirected)
					if shield_ok:
						g.enemies_sys._damage_enemy(enemy, p.damage, p.vel.normalized() * 150.0)
					else:
						g.fx._burst(p.pos, 10, Color.html("#73ffe0"), 80.0)
						g.audio.sfx("hit")
						g.ui._show_message("Escudo arcano! Só o tiro dele fere ele!" if shield == "redirected"
							else "Escudo arcano! Atire através do portal!", 1.8)
					remove = true
					break
		if not remove and not p.friendly and not p.redirected:
			var pc: Vector2 = g.player.pos + Vector2(0, -15)
			if p.pos.distance_to(pc) < 15.0:
				g.blocks.cause = p.kind if p.get("kind", "") != "" else "inimigo"
				g.player_ctl._damage_player(p.damage, p.vel.normalized() * 170.0)
				if g.projectiles.is_empty(): # morreu: os tiros ja sumiram
					return
				remove = true
		if remove:
			if p.friendly:
				if p.life > 0.0:
					g.audio.sfx("magia_bate", p.pos)
				g.mage_fx.spell_end(p)
			g.projectiles.remove_at(i)
		elif p.friendly:
			g.mage_fx.trail(p, delta)

func _update_pickups(delta: float) -> void:
	var pc: Vector2 = g.player.pos + Vector2(0, -15)
	for i in range(g.pickups.size() - 1, -1, -1):
		var p: Dictionary = g.pickups[i]
		p.life -= delta
		if not p.get("still", false):
			p.vel.y += 420.0 * delta
		p.pos += p.vel * delta
		if g.portal._check_portal_for(p, "pickup"):
			p.rescued = true
		if p.pos.distance_to(pc) < 22.0:
			g.player.hp = minf(g.player.max_hp, g.player.hp + 35.0)
			g.ui._show_message("+35 de vida", 1.2)
			if p.get("rescued", false):
				g.fx._verb_action("resgatar", "RESGATOU", g.player.pos, 30)
			g.audio.sfx("gem")
			g.pickups.remove_at(i)
		elif p.life <= 0.0:
			g.pickups.remove_at(i)
