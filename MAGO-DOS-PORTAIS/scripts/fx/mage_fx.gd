extends RefCounted
## Efeitos do mago: clipes no lugar (poeira, portal, estilhaco, batida),
## estrelas soltas e o rastro da magia. So visual.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Clips = preload("res://scripts/art/mage_clips.gd")
const STAR_FRAME := 0.06
const TRAIL_STEP := 22.0 # pixels de voo entre duas estrelas do rastro
const TRAIL_SIDES := [-9.0, 7.0, -4.0, 11.0, 3.0]
const MAX_ACTIVE := 70

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


func play(clip: String, pos: Vector2, flip: bool = false, back: bool = false) -> void:
	g.mage_effects.append({"clip": clip, "pos": pos, "flip": flip, "back": back, "t": 0.0})

## Estrela solta: sai rapido, freia e pisca no lugar.
func _star(pos: Vector2, vel: Vector2, sizes: Array) -> void:
	g.mage_effects.append({"sizes": sizes, "pos": pos, "vel": vel, "back": false, "t": 0.0})

func update(delta: float) -> void:
	for i in range(g.mage_effects.size() - 1, -1, -1):
		var f: Dictionary = g.mage_effects[i]
		f.t += delta
		if f.has("sizes"):
			f.pos += f.vel * delta
			f.vel *= maxf(0.0, 1.0 - 9.0 * delta)
			if f.t >= f.sizes.size() * STAR_FRAME:
				g.mage_effects.remove_at(i)
		elif frame_at(Clips.CLIPS[f.clip], f.t).is_empty():
			g.mage_effects.remove_at(i)
	while g.mage_effects.size() > MAX_ACTIVE:
		g.mage_effects.pop_front()

## Rastro: a estrela fica no lugar enquanto a magia segue.
func trail(p: Dictionary, delta: float) -> void:
	var step: float = p.vel.length() * delta
	p.flown = float(p.get("flown", 0.0)) + step
	p.trail = float(p.get("trail", 0.0)) + step
	if p.trail <= TRAIL_STEP:
		return
	p.trail = 0.0
	p.stars = int(p.get("stars", 0)) + 1
	var dir: Vector2 = p.vel.normalized()
	var side: float = TRAIL_SIDES[p.stars % 5]
	_star(p.pos - dir * 8.0, Vector2(-dir.y, dir.x) * side * 6.0,
		[2, 3, 2, 1, 0] if p.stars % 3 else [2, 3, 4, 3, 1, 0])

## Fim da magia: bateu em algo ou acabou o alcance.
func spell_end(p: Dictionary) -> void:
	if p.life > 0.0:
		play("batida", p.pos, p.vel.x < 0.0)
	else:
		_star(p.pos, Vector2.ZERO, [4, 3, 2, 1, 0])

## Pecas do efeito no instante atual.
func pieces(f: Dictionary) -> Array:
	if f.has("sizes"):
		return Clips.STARS[f.sizes[mini(f.sizes.size() - 1, int(f.t / STAR_FRAME))]]
	var frame := frame_at(Clips.CLIPS[f.clip], f.t)
	return [] if frame.is_empty() else frame[1]

## Quadro do clipe no tempo t; vazio quando o clipe acabou.
static func frame_at(clip: Array, t: float) -> Array:
	for frame in clip:
		if t < frame[0]:
			return frame
		t -= frame[0]
	return []
