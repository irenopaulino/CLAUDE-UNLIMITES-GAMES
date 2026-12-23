extends RefCounted
## Juice e pontuacao: combo por verbos, textos flutuantes, aneis, particulas.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Balance = preload("res://scripts/core/balance.gd")
const RoomData = preload("res://scripts/rooms/room_data.gd")

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


func _add_score(n: int, pos: Variant, label: String = "+", verb: String = "") -> int:
	if g.blocks.on(): # em blocos nao ha pontos nem combo
		return 0
	if g.combo_t <= 0.0:
		g.combo = 0
		g.combo_verbs.clear()
	g.combo += 1
	g.combo_t = 3.0
	g.room_max_combo = maxi(g.room_max_combo, g.combo)
	# Encadear verbos DIFERENTES multiplica mais que repetir o mesmo.
	if verb != "" and verb not in g.combo_verbs:
		g.combo_verbs.append(verb)
	var mult = 1.0 + minf(float(g.combo - 1), 10.0) * 0.15 \
		+ maxf(0.0, float(g.combo_verbs.size() - 1)) * 0.35
	var pts = int(roundf(float(n) * mult))
	g.score += pts
	if pos != null:
		g.floaters.append({
			"pos": pos, "text": label + str(pts), "life": 1.0,
			"color": Color.html("#ffe659") if g.combo >= 5 else Color.WHITE,
			"size": 17 if g.combo >= 5 else 13,
		})
	return pts

func _verb_action(id: String, label: String, pos: Variant, points: int = 25) -> void:
	_add_score(points, pos, label + " +", id)

func _ring(pos: Vector2, color: Color) -> void:
	g.rings.append({"pos": pos, "r": 8.0, "life": 0.4, "color": color})

func _trick(id: String, text: String) -> void:
	if not g.blocks.on() and not g.trick_flags.has(id):
		g.trick_flags[id] = true
		g.ui._show_message(text, 2.2)
		_add_score(25, g.player.pos, "TRUQUE +")
		_ring(g.player.pos, Color.html("#ffe659"))

func _burst(at: Vector2, count: int, color: Color, speed: float) -> void:
	for i in range(count):
		var angle = randf() * TAU
		g.particles.append({"pos": at,
			"vel": Vector2.from_angle(angle) * randf_range(speed * 0.25, speed),
			"life": randf_range(0.22, 0.62), "color": color,
			"size": randf_range(1.5, 3.2)})
	while g.particles.size() > 140:
		g.particles.pop_front()

func _update_particles(delta: float) -> void:
	for i in range(g.particles.size() - 1, -1, -1):
		var p: Dictionary = g.particles[i]
		p.life -= delta
		p.vel.y += 190.0 * delta
		p.pos += p.vel * delta
		if p.life <= 0.0:
			g.particles.remove_at(i)

# ---------------------------------------------------------------- Camera
# Sidescroller classico: zona morta central de 72px, lookahead suave pela
# velocidade + lado que encara, vertical calma, corte seco ao atravessar
# portal/renascer, enquadra mago + Guardiao no chefao.
