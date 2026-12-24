extends RefCounted
## Sons do que muda sozinho na sala: compara cada quadro com o anterior e so
## olha, nunca mexe no jogo. Assim as regras nao precisam saber de som.

const STRIDE := 31.0         # um passo a cada tantos pixels andados

var audio: Node
var was: Dictionary = {}
var walked := 0.0

func _init(owner: Node) -> void:
	audio = owner

func forget() -> void:
	was = {}
	walked = STRIDE * 0.6

## Verdadeiro se `key` mudou desde o ultimo quadro (o primeiro nao conta).
func _changed(key: String, value: Variant) -> bool:
	var known: bool = was.has(key)
	var before: Variant = was.get(key)
	was[key] = value
	return known and before != value

func look(g: Node2D) -> void:
	_steps(g)
	if g.blocks.on():
		_room(g)
		_enemies(g)

func _steps(g: Node2D) -> void:
	if not g.player.grounded or absf(g.player.vel.x) < 25.0:
		walked = STRIDE * 0.6 # o primeiro passo sai logo
		return
	walked += absf(g.player.vel.x) * g.get_physics_process_delta_time()
	if walked >= STRIDE:
		walked -= STRIDE
		audio.step()

func _room(g: Node2D) -> void:
	var room: Dictionary = g.blocks.room
	var o: RefCounted = g.block_objects
	for i in range(room.botao.size()):
		var b: Array = room.botao[i]
		var down: bool = o.button_down(b)
		if _changed("placa%d" % i, down):
			audio.sfx("placa_baixa" if down else "placa_sobe", Vector2(b[0], b[1]))
	for i in range(room.fogo.size()):
		var on: bool = o.fire_on(room.fogo[i])
		if _changed("fogo%d" % i, on) and on:
			audio.sfx("fogo", Vector2(room.fogo[i][0], 200))
	if not room.pisca.is_empty():
		var lit: bool = g.blocks.blink_on()
		if _changed("runa", lit):
			var near := INF
			for r in room.pisca:
				if absf(r[0] - g.cam_x) < absf(near - g.cam_x):
					near = r[0]
			audio.sfx("runa_liga" if lit else "runa_apaga", Vector2(near, 120))
	for i in range(o.boxes.size()):
		var b: Dictionary = o.boxes[i]
		if _changed("boia%d" % i, b.floating) and b.floating:
			audio.sfx("lava", b.pos)
	if _changed("saida", g.blocks.exit_locked()) and not g.blocks.exit_locked():
		audio.sfx("saida")

func _enemies(g: Node2D) -> void:
	for i in range(g.enemies.size()):
		var e: Dictionary = g.enemies[i]
		if not e.has("aim") or e.dead:
			continue
		if _changed("mira%d" % i, e.aim > 0.0) and e.aim > 0.0:
			audio.sfx(e.kind + "_mira", e.pos)
