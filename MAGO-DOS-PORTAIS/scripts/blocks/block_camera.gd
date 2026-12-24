extends RefCounted
## Camera da fase em blocos. A ideia: tudo o que o portal alcanca (265 px) ja
## esta na tela, dos dois lados, com o mago no meio. Por isso ela nunca precisa
## escolher um lado: virar, no chao ou no ar, nao mexe um pixel.
##   1. o lugar dela depende so de onde o mago esta, nunca de para onde olha;
##   2. anda por mola, sem cortar; parada enquanto ele arrasta um portal,
##      menos depois de atravessar: ai ela corre ate ele, com ou sem dedo na tela;
##   3. altura fixa: a sala inteira cabe na tela.

const LOOK := 0.8           # segundos parada mostrando; o jogo nao para
const LOOK_MAX := 3.0      # nem que a viagem seja longa
const VIEW_MIN := 640.0     # largura de mundo na tela: 320 para cada lado
const REST := 12.0          # passinho menor que isto nao mexe na camera
const EASE := 0.25          # mola: segundos para quase chegar
const MAX_SPEED := 1100.0
const CHASE_EASE := 0.09    # depois do portal: o mago volta ao meio antes do arrasto seguinte
const CHASE_SPEED := 4000.0
const CUT := 420.0          # morte longe do comeco: corta, nao atravessa a sala
const DRAG_EDGE := 40.0     # arrastando, so anda se o mago for sair da tela
const BOTTOM := 290.0       # mundo que aparece no pe da tela
const BOTTOM_TOUCH := 300.0 # com botoes na tela, o chao sobe um pouco

var g: Node2D
var speed := 0.0
var rest_x := 0.0
var look_x := 0.0
var chase := false          # correndo atras dele depois do portal
var away := false          # indo mostrar ou voltando
var look_t := 0.0           # segundos que faltam mostrando o que a alavanca fez
var look_left := 0.0        # e o limite, contando a viagem

func _init(game: Node2D) -> void:
	g = game


func half() -> float:
	return g.view_w * 0.5

## Comeco de sala: ja nasce no lugar.
func snap() -> void:
	speed = 0.0
	chase = false
	look_t = 0.0
	away = false
	rest_x = g.player.pos.x
	g.cam_x = target()
	g.cam_y = _height()

## Portal, queda ou morte: a mola leva; so corta se for longe demais.
func jump() -> void:
	look_t = 0.0
	away = false
	rest_x = g.player.pos.x
	chase = true
	if absf(target() - g.cam_x) > CUT:
		snap()

## A alavanca mexeu em algo fora da tela: a camera vai mostrar. Qualquer gesto do jogador traz de volta.
func look(x: float, wide: float) -> void:
	if absf(x - g.cam_x) + wide > half() - DRAG_EDGE:
		look_x = clampf(x, minf(half(), g.room_width * 0.5), maxf(g.room_width - half(), g.room_width * 0.5))
		look_t = LOOK
		look_left = LOOK_MAX
		away = true

## O jogador agiu: ninguem joga sem ver o mago. Se ele esta fora da tela, corta para ele.
func stop_looking() -> void:
	look_t = 0.0
	away = false
	if not _sees_mage():
		snap()

func _sees_mage() -> bool:
	return absf(g.player.pos.x - g.cam_x) < half() - DRAG_EDGE

func looking() -> bool:
	return away

func update(delta: float) -> void:
	var x: float = g.player.pos.x
	if looking():
		if absf(g.player.vel.x) > 1.0 or g.player.vel.y < 0.0 or g.player.invuln > 0.0 or not g.drag.is_empty():
			stop_looking()
		else:
			look_left -= delta
			if absf(look_x - g.cam_x) < 30.0 or look_left <= 0.0: # chegou: agora conta
				look_t -= delta
			g.cam_y = _height()
			_spring(look_x if look_t > 0.0 else target(), delta)
			if look_t <= 0.0 and _sees_mage():
				away = false
			return
	g.cam_y = _height()
	rest_x = clampf(rest_x, x - REST, x + REST)
	if chase and absf(target() - g.cam_x) < 4.0:
		chase = false
	if not chase and not g.drag.is_empty() and absf(x - g.cam_x) < half() - DRAG_EDGE:
		speed *= exp(-delta * 16.0) # freia macio e espera o arrasto
		g.cam_x += speed * delta
		return
	_spring(target(), delta)

func target() -> float:
	if g.room_width <= g.view_w: # sala cabe na tela: camera parada
		return g.room_width * 0.5
	return clampf(rest_x, half(), g.room_width - half())

func _height() -> float:
	return (BOTTOM_TOUCH if g.touch_ui_wanted else BOTTOM) - g.view_h * 0.5 - 135.0

## Mola criticamente amortecida: acelera e freia macio, sem passar do ponto.
func _spring(goal: float, delta: float) -> void:
	var ease := CHASE_EASE if chase else EASE
	var top := CHASE_SPEED if chase else MAX_SPEED
	var w := 2.0 / ease
	var k := w * delta
	var decay := 1.0 / (1.0 + k + 0.48 * k * k + 0.235 * k * k * k)
	var off := clampf(g.cam_x - goal, -top * ease, top * ease)
	var aim: float = g.cam_x - off
	var push := (speed + w * off) * delta
	speed = (speed - w * push) * decay
	g.cam_x = aim + (off + push) * decay
