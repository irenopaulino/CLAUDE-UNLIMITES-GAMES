extends RefCounted
## Impacto da fase em blocos: recuo, sombra do mago, clarao, onda e poeira no ar.
## So visual: olha o que mudou desde o quadro passado e nunca escreve em corpo,
## velocidade ou relogio do jogo. Nada para nem acelera o tempo.
## A cor fala a mesma lingua da sala: vermelho machuca, dourado se usa, azul e magia.
## (g = game.gd, dono do estado.)

const GHOST_TIME := 0.22
const GHOST_EVERY := 0.035
const MAX_GHOSTS := 8
const PUSH_TIME := 0.14
const PUSH_PIXELS := 5.0
const POP_TIME := 0.08      # silhueta clara antes de virar fumaca
const MOTES := 26           # poeira parada no ar, atras de todo mundo
const MOTE_COLORS := [Color("#3e4262"), Color("#565b7e")]
const SPARK_COLORS := [Color("#ffcf4a"), Color("#c8701f"), Color("#8b1c2d")]
const BLUE := Color("#38b6ff")
const ORANGE := Color("#ff8a29")
const MAGIC := Color("#56d4f0")
const GOLD := Color("#ffcf4a")
const RED := Color("#ff2a44")
const PALE := Color("#b4e6f2")

var g: Node2D
var dice := RandomNumberGenerator.new() # proprio: efeito nao gasta o sorteio do jogo
var was: Dictionary = {}
var ghosts: Array = []
var pops: Array = []        # bichos que acabaram de morrer
var pushes: Dictionary = {} # indice do bicho -> [lado, tempo]
var flashes: Array = []     # clarao curto, lido por block_light.gd
var shots: Array = []       # tiros do quadro passado
var silhouettes: Dictionary = {}
var beat := 0.0

func _init(game: Node2D) -> void:
	g = game


# ---------------------------------------------------------------- pecas

## Onda curta de pixel, menor que o anel de morte.
func ripple(at: Vector2, color: Color, time: float = 0.22) -> void:
	g.rings.append({"pos": at, "r": 5.0, "life": time, "color": color})

func flash(at: Vector2, radius: float, power: float, color: Color, time: float = 0.18) -> void:
	flashes.append({"pos": at, "r": radius, "power": power, "color": color, "t": 0.0, "time": time})

## Fagulhas num leque em volta de `dir`.
func spray(at: Vector2, dir: Vector2, count: int, ramp: String, speed: float, wide: float = 0.7, weight: float = 160.0) -> void:
	for i in range(count):
		g.fx._bit(at, dir.rotated(dice.randf_range(-wide, wide)) * dice.randf_range(speed * 0.4, speed),
			ramp, dice.randf_range(0.16, 0.34), dice.randi_range(1, 2), weight)

## Fagulhas que nascem em volta e correm para o centro.
func gather(at: Vector2, count: int, ramp: String, radius: float, time: float) -> void:
	for i in range(count):
		var side := Vector2.from_angle(dice.randf() * TAU)
		g.fx._bit(at + side * radius, side.rotated(0.5) * -radius / time, ramp, time, 2, 0.0)

func ghost(tone: Color) -> void:
	if ghosts.size() >= MAX_GHOSTS:
		ghosts.pop_front()
	var pose: Dictionary = g.mage_anim.pose()
	ghosts.append({"name": pose.name, "pos": g.player.pos + Vector2(0, pose.dy), "flip": g.player.face < 0, "color": tone, "t": 0.0})

# ---------------------------------------------------------------- o que mudou

func watch(delta: float, fresh: bool) -> void:
	if fresh:
		_look_again()
		return
	_age(delta)
	beat += delta
	_mage(delta)
	_portals()
	_foes()
	_shots()
	_room()

func _look_again() -> void:
	for list in [ghosts, pops, flashes, shots]:
		list.clear()
	pushes.clear()
	var o: RefCounted = g.block_objects
	var p: Dictionary = g.player
	was = {"pos": p.pos, "cd": p.portal_cd, "hp": p.hp, "vx": p.vel.x, "ground": p.grounded, "trail": 0.0, "step": 0.0,
		"tone": BLUE, "air_jump": p.air_jump, "found": g.blocks.found.size(),
		"levers": o.levers.map(func(v: float) -> bool: return v > 0.0),
		"afloat": o.boxes.map(func(b: Dictionary) -> bool: return b.floating),
		"foes": g.enemies.map(func(e: Dictionary) -> float: return e.hp),
		"dead": g.enemies.map(func(e: Dictionary) -> bool: return e.dead)}
	for key in ["blue", "orange"]:
		was[key] = g.portals[key].pos if g.portals[key].active else Vector2.INF

func _age(delta: float) -> void:
	for list in [[ghosts, GHOST_TIME], [pops, POP_TIME], [flashes, 0.0]]:
		for i in range(list[0].size() - 1, -1, -1):
			var f: Dictionary = list[0][i]
			f.t += delta
			if f.t >= f.get("time", list[1]):
				list[0].remove_at(i)
	for i in pushes.keys():
		pushes[i][1] -= delta
		if pushes[i][1] <= 0.0:
			pushes.erase(i)

func _mage(delta: float) -> void:
	var p: Dictionary = g.player
	var mid: Vector2 = p.pos + Vector2(0, -16)
	var crossed: bool = p.portal_cd > was.cd
	if crossed:
		var from_blue: bool = mid.distance_to(g.portals.orange.pos) < mid.distance_to(g.portals.blue.pos)
		was.tone = ORANGE if from_blue else BLUE
		was.trail = 0.26
		was.step = 0.0
		ripple(g.portals.blue.pos, BLUE)
		ripple(g.portals.orange.pos, ORANGE)
		flash(mid, 58.0, 0.5, was.tone)
	elif p.pos.distance_to(was.pos) > 40.0: # voltou da queda ou da morte: a magia o remonta
		was.trail = 0.0
		gather(mid, 16, "magic", 30.0, 0.26)
		ripple(mid, MAGIC, 0.3)
		flash(mid, 60.0, 0.5, MAGIC, 0.3)
	if p.hp < was.hp and p.hp > 0.0 and p.pos.y < 300.0:
		spray(mid, Vector2.UP, 10, "danger", 150.0, 1.5, 420.0)
		ripple(mid, RED)
	if was.air_jump and not p.air_jump and not p.grounded: # segundo pulo: empurra o ar
		was.tone = MAGIC
		was.trail = 0.12
		spray(p.pos, Vector2.DOWN, 7, "magic", 120.0, 0.9, 0.0)
	if was.trail > 0.0:
		was.trail -= delta
		was.step -= delta
		if was.step <= 0.0 and p.vel.length() > 90.0:
			was.step = GHOST_EVERY
			ghost(was.tone)
	if p.grounded and was.ground and absf(was.vx) > 100.0 and absf(p.vel.x) < 10.0: # freou
		var way := signf(was.vx)
		for i in range(3):
			g.fx._dust(p.pos + Vector2(way * 5.0, -1), Vector2(way * dice.randf_range(20.0, 55.0), -dice.randf_range(6.0, 22.0)))
	if not p.grounded and p.vel.y > 300.0 and _every(0.05, delta): # vento da queda
		var bit: Dictionary = g.fx._bit(p.pos + Vector2(dice.randf_range(-11.0, 11.0), -34), Vector2(0, 40), "dust", 0.14, 1, 0.0)
		if not bit.is_empty():
			bit.tall = 7.0
	was.pos = p.pos
	was.cd = p.portal_cd
	was.hp = p.hp
	was.vx = p.vel.x
	was.ground = p.grounded
	was.air_jump = p.air_jump

func _portals() -> void:
	for key in ["blue", "orange"]:
		var tone: Color = BLUE if key == "blue" else ORANGE
		var now: Vector2 = g.portals[key].pos if g.portals[key].active else Vector2.INF
		if now != was[key]:
			if now != Vector2.INF: # abriu
				spray(now, Vector2.RIGHT, 12, key, 120.0, PI, 0.0)
				ripple(now, tone)
				flash(now, 60.0, 0.45, tone, 0.22)
			elif was[key] != Vector2.INF: # fechou: tudo e puxado para dentro
				gather(was[key], 10, key, 24.0, 0.2)
			was[key] = now
		elif now != Vector2.INF and _calm() and _every(0.11, 1.0 / 60.0): # aberto: engole poeira
			gather(now, 1, key, 26.0, 0.34)

func _foes() -> void:
	for i in range(mini(g.enemies.size(), was.foes.size())):
		var e: Dictionary = g.enemies[i]
		var mid: Vector2 = e.pos + Vector2(0, -e.size.y * 0.5)
		if e.kind == "eye": # block_boss.gd cuida do impacto dele
			continue
		if e.dead and not was.dead[i]:
			if e.pos.y < 250.0:
				var last := e.duplicate()
				last.merge({"flash": 1.0, "aim": 0.0, "shield": "", "hp": e.max_hp, "hidden": 0.0}, true)
				pops.append({"foe": last, "t": 0.0})
				flash(mid, 72.0, 0.6, PALE, 0.24)
				spray(mid, Vector2.UP, 6, "magic", 60.0, 0.6, -40.0) # a alma sobe
			elif g.blocks.over_hole(e.pos.x, 0.0, "lava"):
				_splash(e.pos.x)
		elif e.hp < was.foes[i]:
			push(i, signf(e.pos.x - g.player.pos.x))
			ripple(mid, PALE, 0.16)
			flash(mid, 40.0, 0.4, PALE, 0.12)
		if not e.dead and e.aim > 0.0 and _calm() and _every(0.06, 1.0 / 60.0): # vai atirar: junta o perigo
			gather(mid, 1, "danger", 20.0, 0.2)
		was.foes[i] = e.hp
		was.dead[i] = e.dead

func push(i: int, side: float) -> void:
	pushes[i] = [side if side != 0.0 else 1.0, PUSH_TIME]

## Escudo segurou o golpe: onda e recuo curto, sem clarao de dano.
func blocked(at: Vector2, foe: Dictionary) -> void:
	ripple(at, MAGIC, 0.18)
	push(g.enemies.find(foe), signf(foe.pos.x - at.x))

## Quantos pixels o desenho do bicho esta fora do lugar agora.
func pushed(e: Dictionary) -> float:
	if pushes.is_empty():
		return 0.0
	for i in pushes:
		if i >= 0 and i < g.enemies.size() and is_same(g.enemies[i], e):
			return roundf(pushes[i][0] * PUSH_PIXELS * pushes[i][1] / PUSH_TIME)
	return 0.0

func _shots() -> void:
	for p in shots: # magia que sumiu com vida sobrando: bateu
		if p.friendly and p.life > 0.0 and not _flying(p):
			spray(p.pos, -p.vel.normalized(), 8, "magic", 130.0, 1.0)
			ripple(p.pos, MAGIC, 0.14)
			flash(p.pos, 34.0, 0.5, MAGIC, 0.12)
	shots = g.projectiles.duplicate()
	for p in shots:
		if not p.has("mark"):
			p.mark = p.pos
			if p.friendly:
				spray(p.pos, p.vel.normalized(), 5, "magic", 150.0, 0.5, 0.0)
				flash(p.pos, 30.0, 0.4, MAGIC, 0.1)
			else:
				spray(p.pos, p.vel.normalized(), 5, "danger", 110.0, 0.6, 0.0)
		elif not p.friendly and not p.redirected and p.pos.distance_to(p.mark) > 12.0:
			p.mark = p.pos
			g.fx._bit(p.pos + Vector2(0, dice.randf_range(-2.0, 2.0)), Vector2.ZERO, "danger", 0.22, 2, 0.0)

func _flying(p: Dictionary) -> bool:
	for q in g.projectiles:
		if is_same(p, q):
			return true
	return false

func _room() -> void:
	var o: RefCounted = g.block_objects
	var room: Dictionary = g.blocks.room
	for i in range(mini(o.boxes.size(), was.afloat.size())):
		var b: Dictionary = o.boxes[i]
		if b.floating and not was.afloat[i]:
			_splash(b.pos.x)
		was.afloat[i] = b.floating
	for i in range(mini(o.levers.size(), was.levers.size())):
		var on: bool = o.levers[i] > 0.0
		if on and not was.levers[i]:
			var at := Vector2(room.alavanca[i][0], room.alavanca[i][1])
			ripple(at, GOLD, 0.26)
			flash(at, 48.0, 0.5, GOLD, 0.22)
		was.levers[i] = on
	if g.blocks.found.size() > was.found:
		var at: Vector2 = g.player.pos + Vector2(0, -8)
		ripple(at, GOLD, 0.34)
		flash(at, 80.0, 0.6, GOLD, 0.45)
	was.found = g.blocks.found.size()

## Caiu na lava: gotas altas e clarao.
func _splash(x: float) -> void:
	var at := Vector2(x, 246)
	for k in range(14):
		g.fx._bit(at + Vector2(dice.randf_range(-9.0, 9.0), 0), Vector2(dice.randf_range(-60.0, 60.0), -dice.randf_range(70.0, 190.0)),
			"fire", dice.randf_range(0.4, 0.7), dice.randi_range(2, 3), 420.0)
	flash(at, 90.0, 0.6, ORANGE, 0.35)

## Verdadeiro mais ou menos uma vez a cada `gap` segundos.
func _every(gap: float, delta: float) -> bool:
	return dice.randf() < delta / gap

## Efeito de ambiente cede a vez quando ha acao.
func _calm() -> bool:
	return g.particles.size() < g.fx.MAX_AMBIENT

# ---------------------------------------------------------------- desenho

## Atras de todos: poeira fria no ar e faisca das tochas. Sem estado, so o relogio.
func draw_air() -> void:
	var now: float = g.elapsed
	var left: float = g.cam_x - g.view_w * 0.5
	for i in range(MOTES):
		var a := float(i) * 2.399
		var x := left + fposmod(i * 97.0 + now * (3.0 + i % 4) + sin(now * 0.5 + a) * 9.0 - left, g.view_w)
		var y := 44.0 + fposmod(i * 53.0 - now * (1.5 + i % 3), 176.0)
		if sin(now * 0.8 + a) > -0.2 and x < g.room_width - 16.0 and x > 2.0 and not g.physics._point_in_solid(Vector2(x, y), 1.0):
			g.draw_rect(Rect2(floorf(x), floorf(y), 1, 1), MOTE_COLORS[i % 2])
	for f in g.block_render.light.fires.get(g.blocks.room.cod, []):
		if absf(f[1] - g.cam_x) > g.view_w * 0.5 + 8.0 or not f[0] in ["tocha", "fornalha"]:
			continue
		for k in range(2):
			var t: float = now * 0.8 + k * 0.5 + f[1] * 0.37
			var turn := int(t)
			t -= turn
			if (turn * 7 + k + int(f[1])) % 3 == 0:
				continue # falha de vez em quando: fogo nao e relogio
			var at := Vector2(f[1] + sin(t * 5.0 + turn) * 4.0, f[2] - 14.0 - t * 24.0)
			g.draw_rect(Rect2(at.round(), Vector2.ONE), SPARK_COLORS[int(t * 3.0)])

## Atras do mago: silhueta em xadrez de pixel, sem transparencia lisa.
func draw_ghosts() -> void:
	for f in ghosts:
		var tex: Texture2D = _silhouette(f.name, f.t > GHOST_TIME * 0.5)
		g.draw_set_transform(f.pos.round() + Vector2(1.0 if f.flip else 0.0, 0), 0.0, Vector2(-1.0 if f.flip else 1.0, 1.0))
		g.draw_texture(tex, g.mage_sprites[f.name].offset, f.color)
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func draw_pops() -> void:
	for f in pops:
		g.block_render.draw_enemy(f.foe)

func _silhouette(pose: String, thin: bool) -> Texture2D:
	var key := pose + ("-" if thin else "+")
	if not silhouettes.has(key):
		var src: Image = g.mage_sprites[pose].tex.get_image()
		if src.is_compressed():
			src.decompress()
		var out := Image.create(src.get_width(), src.get_height(), false, Image.FORMAT_RGBA8)
		for y in range(src.get_height()):
			for x in range(src.get_width()):
				var on := (x % 2 == 0 and y % 2 == 0) if thin else (x + y) % 2 == 0
				if on and src.get_pixel(x, y).a > 0.5:
					out.set_pixel(x, y, Color.WHITE)
		silhouettes[key] = ImageTexture.create_from_image(out)
	return silhouettes[key]

## Brilho que passa de vez em quando no que da para usar e ainda nao foi usado.
func draw_glint(at: Vector2) -> void:
	var t := fposmod(g.elapsed + at.x * 0.013, 2.8)
	if t > 0.28:
		return
	var arm := 2.0 if t > 0.07 and t < 0.21 else 1.0
	at = at.round()
	g.draw_rect(Rect2(at - Vector2(arm, 0), Vector2(arm * 2.0 + 1.0, 1)), Color("#fff2c4"))
	g.draw_rect(Rect2(at - Vector2(0, arm), Vector2(1, arm * 2.0 + 1.0)), Color("#fff2c4"))
