extends RefCounted
## Colisao AABB simples contra os solidos da sala (sem RigidBody).
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Balance = preload("res://scripts/core/balance.gd")
const RoomData = preload("res://scripts/rooms/room_data.gd")

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


func _entity_rect(e: Dictionary) -> Rect2:
	return Rect2(e.pos.x - e.size.x * 0.5, e.pos.y - e.size.y, e.size.x, e.size.y)

func _move_entity(e: Dictionary, delta: float, gravity: bool) -> float:
	# Retorna a velocidade vertical do impacto ao pousar (dano de queda).
	if gravity:
		e.vel.y = minf(e.vel.y + Balance.GRAVITY * delta, 540.0)
	var was_grounded: bool = e.grounded
	var fall_speed: float = e.vel.y
	e.pos.x += e.vel.x * delta
	for solid in g.solids:
		if _entity_rect(e).intersects(solid):
			if e.vel.x > 0.0:
				e.pos.x = solid.position.x - e.size.x * 0.5 - 0.1
			elif e.vel.x < 0.0:
				e.pos.x = solid.end.x + e.size.x * 0.5 + 0.1
			e.vel.x = 0.0
	e.pos.x = clampf(e.pos.x, 12.0, g.room_width - 20.0)
	e.pos.y += e.vel.y * delta
	e.grounded = false
	for solid in g.solids:
		if _entity_rect(e).intersects(solid):
			if e.vel.y >= 0.0 and e.pos.y - solid.position.y < 22.0:
				e.pos.y = solid.position.y
				e.vel.y = 0.0
				e.grounded = true
			elif e.vel.y < 0.0:
				e.pos.y = solid.end.y + e.size.y + 0.1
				e.vel.y = 0.0
	if e.grounded and not was_grounded:
		return fall_speed
	return 0.0

func _point_in_solid(p: Vector2, grow: float = 0.0) -> bool:
	for solid in g.solids:
		if solid.grow(grow).has_point(p):
			return true
	return false
