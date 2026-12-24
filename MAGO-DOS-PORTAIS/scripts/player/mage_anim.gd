extends RefCounted
## Animacao do mago: relogios e escolha da pose. So visual, nao mexe na fisica.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const WALK_SPEED := 24.0 # acima disto conta como andando
const STEP_PIXELS := 9.0 # pixels andados por quadro do andar
const CAST_TIME := 0.3
const HURT_TIME := 0.38
const IDLE := [
	[0.16, "parado_0"], [0.16, "parado_1"], [0.42, "parado_2"], [0.16, "parado_3"],
	[0.16, "parado_4"], [0.42, "parado_5"], [0.16, "parado_0"], [0.16, "parado_1"],
	[0.42, "parado_2"], [0.16, "parado_3"], [0.16, "parado_4"], [0.16, "parado_5"],
	[0.11, "parado_pisca"], [0.20, "parado_5"],
]

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


## Relogios em segundos desde o ultimo evento (9 = faz tempo).
static func new_state() -> Dictionary:
	return {"jump": 9.0, "air_jump": 9.0, "land": 9.0, "cast": 9.0, "hurt": 9.0,
		"air": 0.0, "idle": 0.0, "dist": 0.0}

## Avanca os relogios; roda antes dos eventos do quadro.
func tick(delta: float) -> void:
	for key in ["jump", "air_jump", "land", "cast", "hurt"]:
		g.player.pose[key] += delta

## Le o resultado do movimento; roda depois da fisica do mago.
func update(delta: float) -> void:
	var t: Dictionary = g.player.pose
	var speed := absf(g.player.vel.x)
	if g.player.grounded:
		if t.air > 0.15:
			t.land = 0.0
		t.air = 0.0
	else:
		t.air += delta
	if g.player.grounded and speed > WALK_SPEED:
		t.dist += speed * delta
	if g.player.grounded and speed <= WALK_SPEED and t.cast > CAST_TIME:
		t.idle += delta
	else:
		t.idle = 0.0

## Pose do momento: {"name", "dy", "feet"} (feet vazio = corpo inteiro).
func pose() -> Dictionary:
	var t: Dictionary = g.player.pose
	var walking := absf(g.player.vel.x) > WALK_SPEED
	var airborne: bool = not g.player.grounded and t.air > 0.05
	var step := str(int(t.dist / STEP_PIXELS) % 8)
	if t.hurt < 0.07:
		return _pose("dano_0", -1)
	if t.hurt < 0.26:
		return _pose("dano_1")
	if t.hurt < HURT_TIME and not airborne:
		return _pose("dano_2", 3)
	if t.cast < CAST_TIME:
		var cast := "lanca" if t.cast < 0.09 else "coice"
		if airborne:
			return _pose(cast + "_c", 0, "pes_ar")
		return _pose(cast + "_c", 0, "pes_" + step) if walking else _pose(cast)
	if airborne:
		if t.air_jump < 0.05:
			return _pose("agacha", 6)
		if t.air_jump < 0.17 or t.jump < 0.12:
			return _pose("estica", -5)
		if g.player.vel.y < -140.0:
			return _pose("sobe", -3)
		if g.player.vel.y < 70.0:
			return _pose("topo")
		return _pose("cai" if g.player.vel.y < 230.0 else "cai2")
	if walking:
		return _pose("meio", 3) if t.land < 0.05 else _pose("andar_" + step)
	if t.land < 0.08:
		return _pose("agacha", 6)
	if t.land < 0.15:
		return _pose("meio", 3)
	var cycle := 0.0
	for frame in IDLE:
		cycle += frame[0]
	var left := fmod(t.idle, cycle)
	for frame in IDLE:
		if left < frame[0]:
			return _pose(frame[1])
		left -= frame[0]
	return _pose("parado_0")

func _pose(frame_name: String, dy: int = 0, feet: String = "") -> Dictionary:
	return {"name": frame_name, "dy": dy, "feet": feet}
