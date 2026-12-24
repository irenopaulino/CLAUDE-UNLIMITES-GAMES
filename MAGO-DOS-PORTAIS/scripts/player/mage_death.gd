extends RefCounted
## Cena de morte: o mago cai ate o chao, some e volta no checkpoint.
## O mundo para enquanto ela roda; tocar na tela ou pular adianta.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Clips = preload("res://scripts/art/mage_clips.gd")
const SPEED := 1.0 / 0.72   # ritmo aprovado no HTML de teste
const BLOCK_SPEED := 12.0    # na fase em blocos o mago volta em menos de 1 s
const SKIP_AFTER := 0.6     # antes disto o toque nao adianta a cena
const GROUND_FRAME := 3     # quadro em que ele ja esta no chao
const VANISH_FRAME := 9     # quadro do som de portal
const PIT_Y := 300.0

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


func active() -> bool:
	return not g.player.death.is_empty()

func start() -> void:
	if active():
		return
	if g.player.pos.y > PIT_Y: # caiu no fosso: volta direto
		g.player_ctl._die_and_respawn()
		return
	g.player.hp = 0.0
	g.audio.sfx("morte")
	g.drag = {}
	Engine.time_scale = 1.0
	g.jump_queued = false
	g.projectiles.clear()
	g.portals.blue.active = false
	g.portals.orange.active = false
	g.player.death = {"falling": true, "t": 0.0, "frame": GROUND_FRAME, "frame_t": 0.0, "skip": false}

func update(delta: float) -> void:
	var d: Dictionary = g.player.death
	d.t += delta
	g.flash_a = maxf(0.0, g.flash_a - delta * 1.8)
	g.mage_fx.update(delta)
	g.fx._update_particles(delta)
	var skip: bool = d.skip or g.jump_queued or Input.is_action_just_pressed("jump")
	d.skip = false
	g.jump_queued = false
	if skip and d.t > (0.2 if g.blocks.on() else SKIP_AFTER):
		_finish()
		return
	if d.falling:
		g.player.vel.x = move_toward(g.player.vel.x, 0.0, 500.0 * delta)
		g.physics._move_entity(g.player, delta, true)
		if g.player.pos.y > PIT_Y:
			_finish()
		elif (g.player.grounded and d.t > (0.05 if g.blocks.on() else 0.2)) or d.t > (0.3 if g.blocks.on() else 2.0):
			d.falling = false
		return
	d.frame_t += delta * (BLOCK_SPEED if g.blocks.on() else SPEED)
	while d.frame < Clips.DEATH.size() and d.frame_t >= Clips.DEATH[d.frame][0]:
		d.frame_t -= Clips.DEATH[d.frame][0]
		d.frame += 1
		if d.frame == VANISH_FRAME:
			g.audio.sfx("some")
	if d.frame >= Clips.DEATH.size():
		_finish()

func _finish() -> void:
	g.player.death = {}
	g.mage_effects.clear()
	g.player_ctl._die_and_respawn()
