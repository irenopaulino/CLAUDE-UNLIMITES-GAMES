extends RefCounted
## Objetos interativos da sala (caixa, interruptor, superficie que
## recusa portal...): PONTO DE EXTENSAO. Hoje o registro esta vazio e
## o sistema e no-op; objeto novo entra aqui sem tocar nos outros.
##
## Como adicionar um objeto:
## 1. Declare na sala (rooms/room_data.gd): "objects": [["caixa", x, y]]
## 2. Registre o tipo em TYPES com tamanho e se atravessa portal.
## 3. Implemente update/draw do tipo abaixo (fisica: core/physics.gd,
##    travessia: portal/portal_system.gd _check_portal_for).
## 4. Sprite novo em art/pixel_art.gd; numeros em core/balance.gd.


# tipo -> {size, portal: atravessa portal?, solid: colide com entidades?}
const TYPES := {
	# "caixa": {"size": Vector2(18, 18), "portal": true, "solid": true},
	# "interruptor": {"size": Vector2(14, 14), "portal": false, "solid": false},
}

var g: Node2D

func _init(game: Node2D) -> void:
	g = game

func load_room_objects(data: Array) -> void:
	g.objects.clear()
	for o in data:
		var kind := String(o[0])
		if not TYPES.has(kind):
			push_warning("Objeto desconhecido na sala: " + kind)
			continue
		g.objects.append({
			"kind": kind, "pos": Vector2(o[1], o[2]), "vel": Vector2.ZERO,
			"size": TYPES[kind].size, "portal_cd": 0.0, "portal_inside": false,
		})

func update(_delta: float) -> void:
	pass # por tipo, quando houver objetos registrados

func draw() -> void:
	pass # por tipo, quando houver objetos registrados
