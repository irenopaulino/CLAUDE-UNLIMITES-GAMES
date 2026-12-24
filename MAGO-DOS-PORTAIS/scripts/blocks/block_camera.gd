extends RefCounted
## Camera da fase em blocos. Tres regras:
##   1. nunca pula: tudo passa por uma mola, com velocidade maxima;
##   2. virar o corpo nao mexe nela: so muda de lado quem anda de verdade;
##   3. perto de um buraco ela mostra onde pisar do outro lado.
## A altura e fixa: a sala inteira cabe na tela, pulo nao balanca o cenario.

const LEAD := 50.0          # quanto olha para a frente andando
const TURN := 28.0          # px andados para o outro lado antes de a camera virar
const TURN_AIR := 60.0
const TURN_WAIT := 0.5      # ou esse tempo parado, olhando para la
const REST := 12.0          # passinho menor que isto nao mexe na camera
const EASE := 0.42          # mola: segundos para quase chegar
const EASE_FAST := 0.13     # logo depois de portal ou queda
const FAST_TIME := 0.4
const MAX_SPEED := 380.0
const SIGHT_FAR := 170.0    # a beira comeca a contar aqui...
const SIGHT_NEAR := 60.0    # ...e conta inteira aqui
const LANDING := 50.0       # quanto do outro lado aparece
const EDGE := 50.0          # mago a no minimo isto da borda da tela
const CUT := 420.0          # morte longe do comeco: corta, nao atravessa a sala
const HEIGHT_TOUCH := 24.0  # com botoes na tela, o chao sobe um pouco

var g: Node2D
var speed := 0.0
var side := 1.0             # lado para onde a camera olha
var turned := 0.0           # px andados contra o lado atual
var waited := 0.0
var rest_x := 0.0
var fast := 0.0
var last_x := 0.0

func _init(game: Node2D) -> void:
	g = game


func half() -> float:
	return g.view_w * 0.5

## Comeco de sala: ja nasce no lugar.
func snap() -> void:
	side = g.player.face
	turned = 0.0
	waited = 0.0
	fast = 0.0
	speed = 0.0
	rest_x = g.player.pos.x
	last_x = rest_x
	g.cam_x = target()
	g.cam_y = _height()

## Portal, queda ou morte: desliza rapido ate o lugar novo.
func jump() -> void:
	var moved: float = g.player.pos.x - last_x
	if absf(moved) > 60.0:
		side = signf(moved)
	turned = 0.0
	rest_x = g.player.pos.x
	last_x = rest_x
	fast = FAST_TIME
	if absf(target() - g.cam_x) > CUT:
		snap()

func update(delta: float) -> void:
	var x: float = g.player.pos.x
	g.cam_y = lerpf(g.cam_y, _height(), 1.0 - exp(-delta * 6.0))
	if not g.drag.is_empty() and absf(x - g.cam_x) < half() - 30.0:
		speed = 0.0 # mirando: a tela fica parada debaixo do dedo
		return
	_turn(x - last_x, delta)
	last_x = x
	rest_x = clampf(rest_x, x - REST, x + REST)
	fast = maxf(0.0, fast - delta)
	_spring(target(), EASE_FAST if fast > 0.0 else EASE, MAX_SPEED * (4.0 if fast > 0.0 else 1.0), delta)

func _turn(step: float, delta: float) -> void:
	if step * side < 0.0:
		turned += absf(step)
	elif step != 0.0:
		turned = 0.0
	waited = waited + delta if step == 0.0 and g.player.face != side and g.player.grounded else 0.0
	if turned > (TURN if g.player.grounded else TURN_AIR) or waited > TURN_WAIT:
		side = -side
		turned = 0.0
		waited = 0.0

## Onde a camera quer estar.
func target() -> float:
	var x := rest_x
	var out := x + side * LEAD
	for e in g.enemies:
		if not e.dead and g.block_enemies.is_boss(e): # luta: mago e chefe na tela
			return _inside(x + clampf((e.pos.x - x) * 0.45, EDGE - half(), half() - EDGE))
	for h in g.blocks.room.buracos:
		var ahead: bool = x < h[1] if side > 0.0 else x > h[0]
		if not ahead:
			continue
		var gap: float = maxf(0.0, h[0] - x if side > 0.0 else x - h[1])
		var weight := 1.0 - smoothstep(SIGHT_NEAR, SIGHT_FAR, gap)
		if weight <= 0.0:
			continue
		var see: float = h[1] + LANDING - half() if side > 0.0 else h[0] - LANDING + half()
		see = clampf(see, x - half() + EDGE, x + half() - EDGE)
		out = lerpf(out, maxf(out, see) if side > 0.0 else minf(out, see), weight)
	return _inside(out)

func _inside(x: float) -> float:
	if g.room_width <= g.view_w:
		return g.room_width * 0.5
	return clampf(x, half(), g.room_width - half())

func _height() -> float:
	return HEIGHT_TOUCH if g.touch_ui_wanted else 0.0

## Mola criticamente amortecida: acelera e freia macio, sem passar do ponto.
func _spring(goal: float, ease_time: float, top: float, delta: float) -> void:
	var w := 2.0 / ease_time
	var k := w * delta
	var decay := 1.0 / (1.0 + k + 0.48 * k * k + 0.235 * k * k * k)
	var reach := top * ease_time
	var off := clampf(g.cam_x - goal, -reach, reach)
	var aim: float = g.cam_x - off
	var push := (speed + w * off) * delta
	speed = (speed - w * push) * decay
	g.cam_x = aim + (off + push) * decay
