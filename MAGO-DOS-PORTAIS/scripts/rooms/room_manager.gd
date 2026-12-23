extends RefCounted
## Salas: carregar layout, portao, fim de sala, rank, pular sala.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Balance = preload("res://scripts/core/balance.gd")
const RoomData = preload("res://scripts/rooms/room_data.gd")
const MageAnim = preload("res://scripts/player/mage_anim.gd")

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


func _rects(data: Array) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for a in data:
		out.append(Rect2(a[0], a[1], a[2], a[3]))
	return out

func _sign_list(data: Array) -> Array:
	var out: Array = []
	for a in data:
		out.append([Vector2(a[0], a[1]), String(a[2])])
	return out

func _best_rank(i: int) -> String:
	return String(g.save.get_value("ranks", "rank_%d" % i, ""))

func _load_room(i: int) -> void:
	g.blocks.leave()
	g.room_index = i
	var hearts: Array = []
	var room_objects: Array = []
	if i == 0:
		g.room_name = "Tutorial"
		g.room_guard = ""
		g.room_width = 2060.0
		g.gate_pos = Vector2(1975, 232)
		g.solids = _rects(RoomData.TUTORIAL_SOLIDS)
		g.signs = _sign_list(RoomData.TUTORIAL_SIGNS)
		g.warns = RoomData.TUTORIAL_WARNS.duplicate()
		hearts = RoomData.TUTORIAL_HEARTS
		g.room_checkpoint = null
		g.gems.clear()
		for gem_pos in RoomData.TUTORIAL_GEMS:
			g.gems.append({"pos": Vector2(gem_pos[0], gem_pos[1]), "taken": false, "phase": randf() * TAU})
		g.enemies = [
			g.enemies_sys._enemy("goblin", Vector2(475, 232)), g.enemies_sys._enemy("goblin", Vector2(690, 232)),
			g.enemies_sys._enemy("bat", Vector2(815, 120)), g.enemies_sys._enemy("cultist", Vector2(914, 190)),
			g.enemies_sys._enemy("goblin", Vector2(1120, 232)), g.enemies_sys._enemy("bat", Vector2(1260, 105)),
			g.enemies_sys._enemy("cultist", Vector2(1370, 182)), g.enemies_sys._enemy("goblin", Vector2(1445, 232)),
		]
		g.player.pos = Vector2(150, 232)
		g.checkpoint = Vector2(150, 232)
		g.boss_started = false
		g.boss_defeated = false
	else:
		var r: Dictionary = RoomData.ROOMS[i - 1]
		g.room_name = String(r.name)
		g.room_guard = String(r.get("guard", ""))
		g.room_width = float(r.width)
		g.gate_pos = Vector2(r.gate[0], r.gate[1])
		g.solids = _rects(r.solids)
		g.signs = _sign_list(r.signs)
		g.warns = (r.warns as Array).duplicate()
		hearts = r.hearts
		room_objects = r.get("objects", [])
		var cp: Array = r.get("checkpoint", [])
		g.room_checkpoint = Vector2(cp[0], cp[1]) if cp.size() == 2 else null
		g.gems.clear()
		for gem in r.gems:
			g.gems.append({"pos": Vector2(gem[0], gem[1]), "taken": false, "phase": randf() * TAU})
		g.enemies.clear()
		for e in r.enemies:
			g.enemies.append(g.enemies_sys._enemy(String(e[0]), Vector2(e[1], e[2]), String(e[3])))
		g.player.pos = Vector2(r.spawn[0], r.spawn[1])
		g.checkpoint = g.player.pos
		g.boss_started = bool(r.get("boss", false))
		g.boss_defeated = false
		g.tutorial_step = 3
	_start_room_state(room_objects, hearts)
	var br = _best_rank(i)
	g.ui._show_message(g.room_name + ("  ·  melhor rank: " + br if br != "" else ""), 2.6)

## Zera o que nao depende da sala: tempo, vida, portais, tiros, efeitos.
func _start_room_state(room_objects: Array, hearts: Array) -> void:
	g.room_time = 0.0
	g.room_deaths = 0
	g.room_gems_start = g.gems_collected
	g.objects_sys.load_room_objects(room_objects)
	g.room_gems_total = g.gems.size()
	g.room_max_combo = 0
	g.combo = 0
	g.combo_t = 0.0
	g.combo_verbs.clear()
	g.player.vel = Vector2.ZERO
	g.player.hp = g.player.max_hp
	g.player.invuln = 0.0
	g.player.death = {}
	g.player.pose = MageAnim.new_state()
	g.mage_effects.clear()
	g.portal_closing.clear()
	g.portals.blue.active = false
	g.portals.orange.active = false
	g.projectiles.clear()
	g.drag = {}
	g.pickups.clear()
	for h in hearts:
		g.pickups.append({"pos": Vector2(h[0], h[1]), "vel": Vector2.ZERO, "kind": "heart",
			"life": 9999.0, "still": true, "portal_cd": 0.0, "portal_inside": false})
	g.camera_sys._snap_camera()

func _gate_unlocked() -> bool:
	if g.room_guard == "":
		return true
	for e in g.enemies:
		if e.kind == g.room_guard and not e.dead:
			return false
	return true

func _reset_run() -> void:
	g.player = {
		"pos": Vector2(150, 232), "vel": Vector2.ZERO, "hp": 100.0, "max_hp": 100.0,
		"face": 1, "grounded": false, "coyote": 0.0, "jump_buffer": 0.0,
		"invuln": 0.0, "portal_cd": 0.0, "portal_inside": false,
		"knock_t": 0.0, "pose": MageAnim.new_state(),
		"air_jump": false, "death": {},
		"size": Vector2(15, 27),
	}
	g.portal_closing.clear()
	g.portals.blue.active = false
	g.portals.orange.active = false
	g.portals.life = 0.0
	g.portals.verb_flags = {}
	g.projectiles.clear()
	g.particles.clear()
	g.pickups.clear()
	g.floaters.clear()
	g.rings.clear()
	g.gems_collected = 0
	g.score = 0
	g.combo = 0
	g.combo_t = 0.0
	g.combo_verbs.clear()
	g.time_played = 0.0
	g.cam_look = 40.0
	g.aim_point = Vector2(230, 170)
	g.trick_flags.clear()
	g.drag = {}
	g.tutorial_step = 0
	g.cast_cd = 0.0
	g.message = ""
	g.message_time = 0.0
	g.flash_a = 0.0
	Engine.time_scale = 1.0
	_load_room(0)

func _check_gems_and_gate(delta: float) -> void:
	var pc: Vector2 = g.player.pos + Vector2(0, -15)
	for gem in g.gems:
		if gem.taken:
			continue
		var d: float = pc.distance_to(gem.pos)
		if d < 78.0 and d > 1.0: # ima de gemas
			gem.pos += (pc - gem.pos) / d * 210.0 * delta
		if pc.distance_to(gem.pos) < 26.0:
			gem.taken = true
			g.gems_collected += 1
			g.fx._add_score(50, gem.pos)
			g.fx._ring(gem.pos, Color.html("#73ffe0"))
			g.audio.sfx("gem")
			g.fx._burst(gem.pos, 20, Color.html("#73ffe0"), 110.0)
			g.ui._show_message("Gema bônus! Total: %d" % g.gems_collected, 1.6)
	if pc.distance_to(g.gate_pos + Vector2(0, -34)) < 34.0:
		if _gate_unlocked():
			_finish_room()
		elif g.message_time <= 0.0:
			g.ui._show_message("Derrote o Guardião para abrir!" if g.room_guard == "boss"
				else "O guardião da sala protege a saída!", 1.8)

func _finish_room() -> void:
	var par: float = RoomData.ROOM_PAR[g.room_index]
	var room_gems = g.gems_collected - g.room_gems_start
	var gem_ratio = float(room_gems) / float(g.room_gems_total) if g.room_gems_total > 0 else 1.0
	var time_pts = 40 if g.room_time <= par else 30 if g.room_time <= par * 1.5 \
		else 20 if g.room_time <= par * 2.25 else 10
	var gem_pts = int(roundf(gem_ratio * 30.0))
	var death_pts = 20 if g.room_deaths == 0 else 14 if g.room_deaths == 1 \
		else 8 if g.room_deaths == 2 else 3
	var combo_pts = 10 if g.room_max_combo >= 8 else 7 if g.room_max_combo >= 5 \
		else 4 if g.room_max_combo >= 3 else 2 if g.room_max_combo >= 2 else 0
	var total = time_pts + gem_pts + death_pts + combo_pts
	var rank = "S" if total >= 90 else "A" if total >= 75 else "B" if total >= 60 else "C"
	var missing: Array = []
	if time_pts < 40:
		missing.append("tempo ≤%s (+%d)" % [g.ui._format_time(par), 40 - time_pts])
	if gem_pts < 30:
		missing.append("gemas %d/%d (+%d)" % [room_gems, g.room_gems_total, 30 - gem_pts])
	if death_pts < 20:
		missing.append("sem morrer (+%d)" % (20 - death_pts))
	if combo_pts < 10:
		missing.append("g.combo x8 (+%d)" % (10 - combo_pts))
	g.last_rank = {"rank": rank, "total": total, "time": g.room_time, "par": par,
		"deaths": g.room_deaths, "gems": room_gems, "gems_total": g.room_gems_total,
		"max_combo": g.room_max_combo, "missing": missing.slice(0, 3)}
	if total > int(g.save.get_value("ranks", "score_%d" % g.room_index, 0)):
		g.save.set_value("ranks", "rank_%d" % g.room_index, rank)
		g.save.set_value("ranks", "score_%d" % g.room_index, total)
	g.pending_next_room = g.room_index + 1
	g.audio.sfx("gate")
	g.ui._show_room_clear()

func _continue_room_clear() -> void:
	if g.pending_next_room > RoomData.ROOMS.size():
		g.ui._show_end(true)
	else:
		_load_room(g.pending_next_room)
		g.ui._resume_game()

func _skip_room() -> void:
	if _best_rank(g.room_index) == "":
		g.save.set_value("ranks", "rank_%d" % g.room_index, "")
		g.save.set_value("ranks", "skipped_%d" % g.room_index, true)
	if g.room_index >= RoomData.ROOMS.size():
		g.ui._show_end(true)
	else:
		_load_room(g.room_index + 1)
		g.ui._resume_game()
		g.ui._show_message("Sala pulada — volte pela pausa quando quiser.", 2.6)
