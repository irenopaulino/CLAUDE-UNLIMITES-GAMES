extends RefCounted
## Desenho do mundo: fundo da torre, solidos, entidades, portais e previa.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Balance = preload("res://scripts/core/balance.gd")
const RoomData = preload("res://scripts/rooms/room_data.gd")
const MageAnim = preload("res://scripts/player/mage_anim.gd")
const MageClips = preload("res://scripts/art/mage_clips.gd")

const HAND := preload("res://arte/objetos/mao.png")
const FONT := preload("res://arte/ui/letra.fnt")
const BONE := Color("#fff8e6")
const MAGIC := Color("#56d4f0")

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


func draw_world() -> void:
	var cam_left = g.cam_x - Balance.VIEW.x * 0.5
	if g.blocks.on():
		g.block_render.draw_room()
		g.juice.draw_air()
	else:
		_draw_background(cam_left)
		_draw_signs()
		_draw_warns()
		_draw_gate()
		for solid in g.solids:
			_draw_solid(solid)
	for gem in g.gems:
		if not gem.taken:
			var bob = sin(g.elapsed * 4.0 + gem.phase) * 3.0
			g.draw_circle(gem.pos + Vector2(0, bob), 13.0, Color(0.4, 1.0, 0.85, 0.13))
			_draw_sprite("gem", gem.pos + Vector2(0, bob), 1, 1.0)
	for p in g.pickups:
		_draw_sprite("heart", p.pos, 1, 1.0)
	if g.portals.blue.active:
		_draw_portal("blue")
	if g.portals.orange.active:
		_draw_portal("orange")
	for c in g.portal_closing:
		var closing: Array = g.portal_sprites[c.key].fecha
		_draw_portal_frame(closing[mini(int(c.t / Balance.PORTAL_FRAME), closing.size() - 1)], c.pos, 1.0)
	for enemy in g.enemies:
		if not enemy.dead:
			if g.blocks.on():
				g.block_render.draw_enemy(enemy)
			else:
				_draw_enemy(enemy)
	if g.blocks.on():
		g.juice.draw_pops()
		g.juice.draw_ghosts()
	_draw_player()
	if g.blocks.on():
		g.block_render.draw_charge()
	for p in g.projectiles:
		if p.friendly:
			_draw_spell(p)
			continue
		if p.get("kind", "") != "":
			g.block_render.draw_shot(p)
			continue
		g.draw_circle(p.pos, 7.0, Color(p.color, 0.28))
		g.draw_circle(p.pos, 4.0, p.color)
		g.draw_circle(p.pos, 2.0, Color.WHITE)
	if g.blocks.on():
		g.block_boss.draw_beam()
	for p in g.particles:
		g.draw_rect(Rect2(p.pos, Vector2(p.size, p.size * p.tall)),
			Color(p.color, clampf(p.life * 2.2, 0.0, 1.0)))
	for r in g.rings:
		if g.blocks.on():
			_draw_pixel_ring(r)
		else:
			g.draw_arc(r.pos, r.r, 0, TAU, 36, Color(r.color, clampf(r.life * 2.2, 0.0, 1.0)), 3.0)
	var font = FONT
	for f in g.floaters:
		var w = font.get_string_size(f.text, HORIZONTAL_ALIGNMENT_LEFT, -1, f.size).x
		g.draw_string(font, f.pos + Vector2(-w * 0.5 + 1, 1), f.text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, f.size, Color(0, 0, 0, 0.65))
		g.draw_string(font, f.pos + Vector2(-w * 0.5, 0), f.text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, f.size, f.color)
	if g.state == "playing":
		_draw_drag_preview()

## Circulo de pixel inteiro, sem borda lisa. `part` desenha so um pedaco (relogio).
func pixel_circle(center: Vector2, radius: float, color: Color, size: float = 1.0, part: float = 1.0) -> void:
	var count := int(TAU * radius / size)
	var before := Vector2.INF
	for i in range(int(count * part)):
		var at := ((center + Vector2.from_angle(TAU * i / count - PI / 2) * radius) / size).round() * size
		if at != before:
			g.draw_rect(Rect2(at, Vector2(size, size)), color)
		before = at

## Anel em quadradinhos inteiros: abre e vai rareando, sem arco liso.
func _draw_pixel_ring(r: Dictionary) -> void:
	var size := 3.0 if r.life > 0.2 else 2.0
	var count := clampi(int(r.r * 0.8), 8, 36)
	for i in range(count):
		if r.life < 0.2 and i % 2 == 1:
			continue
		var at: Vector2 = r.pos + Vector2.from_angle(TAU * i / count) * r.r
		g.draw_rect(Rect2(at.round() - Vector2.ONE, Vector2(size, size)), r.color)

func _draw_background(cam_left: float) -> void:
	# Torre de castelo: arcada ritmada de arcos grandes, pilares com
	# tocha entre eles, estandartes pendurados no topo (parallax 0,62).
	var f = 0.62
	var wall_tex: Texture2D = g.scene_sprites.wall
	var start_x = floorf((cam_left * f) / 96.0) * 96.0
	var wx = start_x
	while wx < cam_left * f + Balance.VIEW.x + 192.0:
		var x = roundf(cam_left + (wx - cam_left * f))
		var y = -96.0 + g.cam_y
		while y < Balance.VIEW.y + g.cam_y:
			g.draw_texture(wall_tex, Vector2(x, y))
			y += 96.0
		wx += 96.0
	g.draw_rect(Rect2(cam_left - 12, g.cam_y - 40, Balance.VIEW.x + 24, Balance.VIEW.y + 90),
		Color(8.0 / 255.0, 12.0 / 255.0, 28.0 / 255.0, 0.66))
	# Faixa escura do teto.
	g.draw_rect(Rect2(cam_left - 12, g.cam_y - 40, Balance.VIEW.x + 24, 52), Color.html("#141830"))
	g.draw_rect(Rect2(cam_left - 12, g.cam_y + 10, Balance.VIEW.x + 24, 4), Color.html("#262a42"))
	var seg = 176.0
	for i in range(5):
		var seg_wx = floorf((cam_left * f) / seg) * seg + float(i) * seg
		var x = roundf(cam_left + (seg_wx - cam_left * f))
		var seg_idx = int(roundf(seg_wx / seg))
		var is_gate = ((seg_idx % 2) + 2) % 2 == 1
		var arch_tex: Texture2D = g.scene_sprites.arch_gate if is_gate else g.scene_sprites.arch_window
		g.draw_texture_rect(arch_tex, Rect2(x + 22, g.cam_y + 22, 132, 195), false)
		if not is_gate and ((seg_idx % 4) + 4) % 4 == 0:
			# Lua minguante numa janela so.
			g.draw_circle(Vector2(x + 118, g.cam_y + 58), 10.0, Color.html("#f5edd0"))
			g.draw_circle(Vector2(x + 124, g.cam_y + 54), 9.0, Color.html("#1d2a5e"))
		# Pilar entre arcos, com capitel, base, estandarte e tocha.
		g.draw_rect(Rect2(x - 4, g.cam_y + 14, 30, 222), Color.html("#3e4262"))
		g.draw_rect(Rect2(x - 4, g.cam_y + 14, 8, 222), Color.html("#565b7e"))
		g.draw_rect(Rect2(x + 18, g.cam_y + 14, 8, 222), Color.html("#262a42"))
		g.draw_rect(Rect2(x - 9, g.cam_y + 14, 40, 13), Color.html("#565b7e"))
		g.draw_rect(Rect2(x - 9, g.cam_y + 204, 40, 13), Color.html("#565b7e"))
		g.draw_rect(Rect2(x - 9, g.cam_y + 25, 40, 3), Color.html("#262a42"))
		g.draw_rect(Rect2(x - 9, g.cam_y + 215, 40, 3), Color.html("#262a42"))
		g.draw_texture_rect(g.scene_sprites.banner, Rect2(x + 2, g.cam_y + 12, 27, 66), false)
		var tx = x + 11.0
		var ty = g.cam_y + 108.0
		var flick = sin(g.elapsed * 11.0 + seg_wx) * 1.6
		for glow_r in [48.0, 32.0, 18.0]:
			g.draw_circle(Vector2(tx, ty), glow_r, Color(1.0, 0.67, 0.24, 0.10))
		g.draw_rect(Rect2(tx - 3, ty + 5, 6, 17), Color.html("#2a2e3e"))
		g.draw_set_transform(Vector2(tx + flick * 0.4, ty - 4), 0.0, Vector2(0.55, 1.0 + flick * 0.1))
		g.draw_circle(Vector2.ZERO, 10.0, Color.html("#ff8a29"))
		g.draw_set_transform(Vector2(tx + flick * 0.4, ty - 1), 0.0, Vector2(0.5, 1.0))
		g.draw_circle(Vector2.ZERO, 5.5, Color.html("#ffe98a"))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_signs() -> void:
	var font = ThemeDB.fallback_font
	for sign in g.signs:
		var pos: Vector2 = sign[0]
		if absf(pos.x - g.cam_x) > 330.0:
			continue
		g.draw_rect(Rect2(pos.x - 3, pos.y, 6, 34), Color.html("#5c381f"))
		var text = String(sign[1])
		var w = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 12.0
		var board = Rect2(pos.x - w * 0.5, pos.y - 17, w, 17)
		g.draw_rect(board, Color.html("#333856"))
		g.draw_rect(board, Color.html("#8a8fb0"), false, 1.5)
		g.draw_string(font, Vector2(board.position.x + 6, pos.y - 5), text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.html("#fff0c7"))

func _draw_warns() -> void:
	# Seta ambar na borda de todo fosso: aviso antes de cair.
	for w in g.warns:
		var x = float(w[0])
		var y = float(w[1])
		if absf(x - g.cam_x) > 300.0:
			continue
		for i in range(3):
			var xx = x - 26.0 + float(i) * 14.0
			g.draw_colored_polygon(PackedVector2Array([
				Vector2(xx, y - 16), Vector2(xx + 9, y - 8),
				Vector2(xx, y), Vector2(xx + 4, y - 8)]), Color.html("#e8a558"))

func _draw_solid(solid: Rect2) -> void:
	if solid.end.x < g.cam_x - 270.0 or solid.position.x > g.cam_x + 270.0:
		return
	var floor_tex: Texture2D = g.scene_sprites.floor
	if solid.size.y > 30.0:
		# Lajes claras recortadas exatas na borda (buraco e buraco).
		var x = floorf(solid.position.x / 72.0) * 72.0
		while x < solid.end.x:
			var y = solid.position.y
			while y < solid.end.y:
				var dest = Rect2(Vector2(x, y), Vector2(72, 24)).intersection(solid)
				if dest.size.x > 0.0 and dest.size.y > 0.0:
					var src = Rect2(dest.position - Vector2(x, y), dest.size)
					g.draw_texture_rect_region(floor_tex, dest, src)
				y += 24.0
			x += 72.0
		g.draw_rect(Rect2(solid.position, Vector2(solid.size.x, 2)), Color.html("#c8cde4"))
		g.draw_rect(Rect2(solid.position, Vector2(2, solid.size.y)), Color.html("#262a42"))
		g.draw_rect(Rect2(solid.end.x - 2, solid.position.y, 2, solid.size.y), Color.html("#262a42"))
	else:
		var x = solid.position.x
		while x < solid.end.x:
			var wdt = minf(72.0, solid.end.x - x)
			g.draw_texture_rect_region(floor_tex,
				Rect2(x, solid.position.y - 4, wdt, 24), Rect2(0, 0, wdt, 24))
			x += 72.0
		g.draw_rect(Rect2(solid.position.x + 6, solid.position.y + 14, 6, 10), Color.html("#333856"))
		g.draw_rect(Rect2(solid.end.x - 12, solid.position.y + 14, 6, 10), Color.html("#333856"))

func _draw_gate() -> void:
	var base = g.gate_pos
	var unlocked = g.rooms._gate_unlocked()
	var color = Color.html("#73ffe0") if unlocked else Color.html("#737a9e")
	g.draw_rect(Rect2(base.x - 30, base.y - 78, 10, 78), Color.html("#3e4262"))
	g.draw_rect(Rect2(base.x + 20, base.y - 78, 10, 78), Color.html("#3e4262"))
	g.draw_rect(Rect2(base.x - 34, base.y - 88, 68, 12), Color.html("#565b7e"))
	g.draw_rect(Rect2(base.x - 34, base.y - 78, 18, 8), Color.html("#565b7e"))
	g.draw_rect(Rect2(base.x + 16, base.y - 78, 18, 8), Color.html("#565b7e"))
	for i in range(3):
		var r = 17.0 + float(i) * 6.0 + sin(g.elapsed * 4.0 + float(i)) * 1.6
		g.draw_arc(base + Vector2(0, -38), r, 0, TAU, 36, Color(color, 0.85 - float(i) * 0.2), 3.0)
	_draw_sprite("gem", base + Vector2(0, -96), 1, 1.1)

## Luz do lugar: a mesma que cai na parede tinge quem passa por ela.
func light_at(pos: Vector2) -> Color:
	return g.block_render.light_at(pos) if g.blocks.on() else Color.WHITE

func _draw_portal_at(pos: Vector2, color: Color, pulse_t: float, alpha: float) -> void:
	# Portal ja aberto (tambem usado nas previas do arrasto).
	var key := "orange" if color == Balance.ORANGE else "blue"
	var frames: Array = g.portal_sprites[key].idle
	_draw_portal_frame(frames[int(pulse_t / 0.09) % frames.size()], pos, alpha)

func _draw_portal(key: String) -> void:
	# Nasce de um ponto de luz, estica e assenta; atravessa desde o 1o quadro.
	var p: Dictionary = g.portals[key]
	var opening: Array = g.portal_sprites[key].abre
	var i := int(p.pulse / Balance.PORTAL_FRAME)
	if i < opening.size():
		_draw_portal_frame(opening[i], p.pos, 1.0)
	else:
		_draw_portal_at(p.pos, Balance.ORANGE if key == "orange" else Balance.BLUE, p.pulse, 1.0)

func _draw_portal_frame(frame: Dictionary, pos: Vector2, alpha: float) -> void:
	g.draw_texture(frame.tex, pos.round() + frame.offset, Color(1, 1, 1, alpha))

func _draw_sprite(sprite_name: String, center: Vector2, face: int,
		scale_factor: float, modulate: Color = Color.WHITE, scale_y: float = 1.0) -> void:
	var tex: Texture2D = g.sprites[sprite_name]
	g.draw_set_transform(center.round(), 0.0,
		Vector2(float(face) * scale_factor, scale_factor * scale_y))
	g.draw_texture(tex, -tex.get_size() * 0.5, modulate)
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_player() -> void:
	if g.state == "gameover":
		return
	var flip: bool = g.player.face < 0
	_draw_mage_effects(true)
	if g.mage_death.active():
		_draw_death(flip)
		_draw_mage_effects(false)
		return
	# Pisca enquanto invulneravel, mas so depois da pose de dano.
	var t: Dictionary = g.player.pose
	var hidden: bool = g.player.invuln > 0.0 and t.hurt > MageAnim.HURT_TIME \
			and int(g.elapsed * 14.0) % 2 == 0 and g.state == "playing" and not g.blocks.on()
	if g.blocks.on():
		g.block_render.draw_shield()
	if not hidden:
		var pose: Dictionary = g.mage_anim.pose()
		if pose.feet != "":
			_draw_mage(pose.feet, g.player.pos, flip, light_at(g.player.pos - Vector2(0, 20)))
		_draw_mage(pose.name, g.player.pos + Vector2(0, pose.dy), flip, light_at(g.player.pos - Vector2(0, 20)))
		if t.cast < 0.12:
			_draw_mage("clarao_0" if t.cast < 0.06 else "clarao_1",
				g.player.pos + Vector2(g.player.face * 26.0, -16), flip)
	_draw_mage_effects(false)

func _draw_death(flip: bool) -> void:
	var d: Dictionary = g.player.death
	if d.falling:
		_draw_mage("dano_1", g.player.pos, flip)
		return
	var frame: Array = MageClips.DEATH[d.frame]
	_draw_mage_pieces(frame[4], g.player.pos, flip)
	_draw_mage_pieces([[frame[1], frame[2], frame[3]]], g.player.pos, flip)
	_draw_mage_pieces(frame[5], g.player.pos, flip)

func _draw_mage_effects(back: bool) -> void:
	for f in g.mage_effects:
		if f.back == back:
			_draw_mage_pieces(g.mage_fx.pieces(f), f.pos, f.get("flip", false))

func _draw_mage_pieces(pieces: Array, at: Vector2, flip: bool) -> void:
	for piece in pieces:
		_draw_mage(piece[0], at + Vector2(-piece[1] if flip else piece[1], piece[2]), flip)

## Quadro do mago em escala nativa; `at` e o chao entre os pes.
func _draw_mage(frame_name: String, at: Vector2, flip: bool, tint: Color = Color.WHITE) -> void:
	var frame: Dictionary = g.mage_sprites[frame_name]
	var origin := at if g.blocks.on() else at.round() # em blocos a camera e fina: arredondar treme
	if flip:
		origin.x += 1.0
	g.draw_set_transform(origin, 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
	g.draw_texture(frame.tex, frame.offset, tint)
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_spell(p: Dictionary) -> void:
	if float(p.get("flown", 0.0)) < 14.0: # ainda dentro do clarao da joia
		return
	var dir: Vector2 = p.vel.normalized()
	if absf(dir.y) < 0.35:
		var flip: bool = dir.x < 0.0
		_draw_mage_pieces(MageClips.CLIPS.bola[int(g.elapsed * 18.0) % 2][1],
			p.pos + Vector2(5.0 if flip else -5.0, 0), flip)
		return
	for i in range(4, 0, -1):
		var near := i < 3
		var size := 3.0 if near else 2.0
		var at: Vector2 = p.pos - dir * i * 4.0 - (Vector2.ONE if near else Vector2.ZERO)
		g.draw_rect(Rect2(at.round(), Vector2(size, size)), Color.html("#56d4f0" if near else "#1d74a4"))
	_draw_mage("orbe_%d" % (int(g.elapsed * 12.0) % 4), p.pos, false)

func _draw_enemy(enemy: Dictionary) -> void:
	var center: Vector2 = enemy.pos + Vector2(0, -enemy.size.y * 0.5)
	var sprite_name = "goblin"
	var scale_factor = 1.45
	if enemy.kind == "bat":
		sprite_name = "bat"
		scale_factor = 1.25
		center.y += sin(enemy.phase * 1.7) * 2.0
	elif enemy.kind == "cultist":
		sprite_name = "cultist"
	elif enemy.kind == "boss":
		sprite_name = "cultist"
		scale_factor = 2.5
	var modulate = Color(2.2, 2.2, 2.2) if enemy.flash > 0.0 else Color.WHITE
	_draw_sprite(sprite_name, center, enemy.face, scale_factor, modulate)
	if enemy.kind == "boss": # coroa de gemas do Guardiao
		var cy = center.y - 34.0
		g.draw_rect(Rect2(center.x - 13, cy, 26, 5), Color.html("#fac740"))
		for i in range(-1, 2):
			g.draw_colored_polygon(PackedVector2Array([
				Vector2(center.x + i * 10 - 4, cy), Vector2(center.x + i * 10, cy - 9),
				Vector2(center.x + i * 10 + 4, cy)]), Color.html("#fac740"))
		_draw_sprite("gem", Vector2(center.x, cy - 13), 1, 0.8)
	if enemy.active and enemy.hp < enemy.max_hp:
		var w = 64.0 if enemy.kind == "boss" else 34.0
		var bar_pos = Vector2(center.x - w * 0.5, enemy.pos.y - enemy.size.y - 12.0)
		g.draw_rect(Rect2(bar_pos, Vector2(w, 5)), Color(0, 0, 0, 0.65))
		g.draw_rect(Rect2(bar_pos + Vector2(1, 1),
			Vector2((w - 2) * clampf(enemy.hp / enemy.max_hp, 0.0, 1.0), 3)),
			Color.html("#f25973"))
	if String(enemy.get("shield", "")) != "":
		g.draw_arc(center, enemy.size.y * 0.85 + sin(g.elapsed * 5.0) * 2.0, 0, TAU, 36,
			Color(0.45, 1.0, 0.88, 0.8), 2.0)
	if enemy.stun > 0.0:
		var font = ThemeDB.fallback_font
		g.draw_string(font, center + Vector2(-8, -enemy.size.y * 0.5 - 8), "* *",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.html("#ffe666"))

func _draw_dashed_circle(center: Vector2, radius: float, color: Color) -> void:
	for i in range(48):
		if i % 2 == 0:
			var at := center + Vector2.from_angle(float(i) * TAU / 48.0) * radius
			g.draw_rect(Rect2(at.round(), Vector2(2, 2)), color)

func _draw_dashed_line(a: Vector2, b: Vector2, color: Color) -> void:
	# Faisca de magia de 8 em 8 pixels, sempre no pixel inteiro.
	var steps := maxi(int(a.distance_to(b) / 8.0), 1)
	for i in range(steps + 1):
		g.draw_rect(Rect2(a.lerp(b, float(i) / steps).round() - Vector2.ONE, Vector2(2, 2)), color)

func _draw_drag_preview() -> void:
	if not g.drag.is_empty() and (g.drag.moved or not g.blocks.on()):
		var blue_pos: Vector2
		var orange_pos: Vector2
		if g.drag.mode != "pair":
			var other: Vector2 = g.portals.orange.pos if g.drag.mode == "blue" else g.portals.blue.pos
			var moved = g.portal._assist_point(g.portal._snap_target(g.drag.current), other)
			blue_pos = moved if g.drag.mode == "blue" else g.portals.blue.pos
			orange_pos = moved if g.drag.mode == "orange" else g.portals.orange.pos
		else:
			var pts = g.portal._portal_pair_points(g.drag.start, g.drag.current)
			blue_pos = pts.blue
			orange_pos = pts.orange
		var refused: bool = g.blocks.on() and g.blocks.refusal(blue_pos, orange_pos) != ""
		# Anel ao redor do dedo: destino visivel mesmo com o dedo em cima.
		pixel_circle(g.drag.current, 30.0, Color(BONE, 0.85), 2.0)
		# Anel de alcance ao redor do mago.
		_draw_dashed_circle(g.player.pos + Vector2(0, -16), Balance.PORTAL_RANGE,
			Color(MAGIC, 0.35))
		_draw_dashed_line(blue_pos, orange_pos, Color("#ff2a44") if refused else Color(BONE, 0.8))
		_draw_portal_at(blue_pos, Balance.BLUE, g.elapsed, 0.3 if refused else 0.75)
		_draw_portal_at(orange_pos, Balance.ORANGE, g.elapsed, 0.3 if refused else 0.9)
		return
	if g.tutorial_step == 0:
		# Dedo animado ensinando o arrasto, perto do mago.
		var t = fposmod(g.elapsed, 1.6) / 1.6
		var p0: Vector2 = g.player.pos + Vector2(34, -62)
		var p1 = p0 + Vector2(92, -44)
		if g.blocks.on(): # so o gesto, dentro da cela: a saida o jogador descobre
			p0 = g.player.pos + Vector2(0, -14)
			p1 = p0 + Vector2(62, -78)
		_draw_dashed_line(p0, p1, Color(BONE, 0.8))
		_draw_portal_at(p0, Balance.BLUE, g.elapsed, 0.55)
		_draw_portal_at(p1, Balance.ORANGE, g.elapsed, 0.55)
		var hand = p0.lerp(p1, t)
		g.draw_texture(HAND, hand.round() - Vector2(4, 1))
	if g.tutorial_step == 1 and g.portals.blue.active:
		var r = 30.0 + sin(g.elapsed * 6.0) * 5.0
		pixel_circle(g.portals.blue.pos, r, BONE, 2.0)
