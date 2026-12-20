extends RefCounted
## QA embutido (--qa-test): regras criticas portadas do HTML.

var g: Node2D

func _init(game: Node2D) -> void:
	g = game

func run() -> void:
	var failures: Array[String] = []
	g.start_game()
	var p: Dictionary = g.p
	# 1) Corrida responsiva + pulo + pulo duplo
	for i in range(20):
		p.vx = g.physics.approach(p.vx, g.Balance.RUN_MAX_GROUND, 1.7)
	if p.vx < 7.0:
		failures.append("corrida nao atinge velocidade")
	p.ground = true
	g.player_ctl.do_jump()
	if p.vy > -14.0:
		failures.append("pulo fraco")
	g.player_ctl.do_jump()
	if p.jumps_left != 0 or p.flip_t <= 0:
		failures.append("pulo duplo nao funcionou")
	# 2) Combo encadeia 1->2->3 com buffer/cancel
	g.reset()
	p = g.p
	p.ground = true
	g.combat.do_katana()
	if p.atk_stage != "1":
		failures.append("combo nao comeca")
	p.atk_t = g.Balance.ATK["1"].cancel
	g.combat.do_katana()
	if p.atk_stage != "2":
		failures.append("combo nao encadeia para o ascendente")
	p.atk_t = g.Balance.ATK["2"].cancel
	g.combat.do_katana()
	if p.atk_stage != "3":
		failures.append("combo nao chega no finalizador")
	# 3) Blindagem do robo: golpe leve de frente nao fere, chute fere
	g.reset()
	p = g.p
	var robot: Dictionary = g.enemies[0]
	robot.x = 720.0
	robot.y = 414.0
	robot.face = -1
	p.x = 660.0
	p.y = 420.0
	p.face = 1
	var hp_before: int = robot.hp
	g.enemies_sys.hurt_enemy(robot, 2, 1.0, {"kb": 5.0, "vy": -1.0, "hs": 2, "shk": 2.0})
	if robot.hp != hp_before:
		failures.append("blindagem frontal nao bloqueou golpe leve")
	g.enemies_sys.hurt_enemy(robot, 3, 1.0, {"kb": 12.5, "vy": -6.0, "hs": 4, "shk": 5.0, "kick": true})
	if robot.hp >= hp_before:
		failures.append("chute nao quebrou a blindagem")
	# 4) Shuriken acerta o interruptor e abre a grade
	g.reset()
	p = g.p
	p.x = 880.0
	p.y = 300.0
	p.face = 1
	p.ground = false
	g.combat.do_shuriken()
	for i in range(40):
		g.combat.update_attacks()
		g.combat.update_projectiles()
	if not g.sw.on or not g.gates[0].open:
		failures.append("shuriken nao abriu a grade do interruptor")
	# 5) Dash tem i-frames e dash+katana vira investida
	g.reset()
	p = g.p
	p.ground = true
	g.player_ctl.do_dash()
	if p.inv <= 0 or p.dash <= 0:
		failures.append("dash sem i-frames")
	g.combat.do_katana()
	if p.atk_stage != "dash":
		failures.append("dash+katana nao virou investida")
	# 6) Musica para de verdade (pausa/mudo/vitoria)
	g.start_game()
	g.audio.start_music()
	g.toggle_pause()
	if g.audio.music_playing():
		failures.append("pausa nao parou a musica")
	g.toggle_pause()
	g.toggle_mute()
	if g.audio.music_playing():
		failures.append("mudo nao parou a musica")
	g.toggle_mute()
	# 7) Portal exige gemas + tecnologia
	g.reset()
	if g.portal_ready():
		failures.append("portal aberto sem coletaveis")
	for gem in g.gems:
		gem.got = true
	for tech in g.techs:
		tech.got = true
	if not g.portal_ready():
		failures.append("portal nao abriu com tudo coletado")
	if failures.is_empty():
		print("QA PASS: corrida/pulos, combo 1-2-3, blindagem+chute, shuriken/interruptor, dash/i-frames/investida, musica para, portal OK")
		g.get_tree().quit(0)
	else:
		for f in failures:
			push_error("QA FAIL: " + f)
		g.get_tree().quit(1)
