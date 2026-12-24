extends SceneTree
## Joga no jogo de verdade as solucoes que o verificador achou (solucoes.json)
## e confere cada regra das salas em blocos.
## godot --headless --path . -s planejamento/simulador/confere_godot.gd
const DT := 1.0 / 60.0
var g: Node2D
var n := 0
var fails: Array[String] = ["os testes pararam no meio"] # sai no fim de _rules

func _initialize() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)

func _process(_d: float) -> bool:
	n += 1
	if n < 4:
		return false
	g.set_physics_process(false)
	var worst := 0.0
	for s in JSON.parse_string(FileAccess.get_file_as_string("res://planejamento/simulador/solucoes.json")):
		worst = maxf(worst, _replay(s))
	print("maior diferenca de posicao entre verificador e jogo: %.3f px" % worst)
	_rules()
	for f in fails:
		print("FALHOU: ", f)
	print("OK" if fails.is_empty() else "%d falhas" % fails.size())
	quit(0 if fails.is_empty() else 1)
	return true

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails.append(what)

func _room(cod: String) -> void:
	for i in range(g.blocks.Data.ROOMS.size()):
		if g.blocks.Data.ROOMS[i].cod == cod:
			g.blocks.start(i)
	g.input_lock = 0.0
	g.joy_x = 0.0

func _frame(count: int = 1) -> void:
	for i in range(count):
		if g.state == "playing":
			g._update_playing(DT)

func _screen(world: Vector2) -> Vector2:
	return g.get_canvas_transform() * world

func _replay(s: Dictionary) -> float:
	_room(s.cod)
	var index: int = g.blocks.index
	g.enemies.clear()
	g.blocks.room = g.blocks.room.duplicate(true) # so movimento
	g.blocks.room.fogo = []
	g.blocks.room.dardo = []
	if s.corrente:
		g.block_objects.pull(0)
	var worst := 0.0
	for a in s.acoes:
		var p: Dictionary = g.player
		if a[0] is String:
			var b := Vector2(a[1], a[2])
			var o := Vector2(a[3], a[4])
			g.room_time = 1.3 # runa que pisca: apagada
			_check(g.blocks.try_open(b, o), "%s: portal recusado em %s" % [s.cod, b])
			g.portals.blue.active = true
			g.portals.orange.active = true
			g.portals.blue.pos = b
			g.portals.orange.pos = o
			p.portal_inside = false
			p.portal_cd = 0.0
			_check(g.portal._check_portal_for(p, "player"), "%s: nao atravessou em %s" % [s.cod, b])
			g.portals.blue.active = false
			g.portals.orange.active = false
		else:
			g.joy_x = a[0]
			g.jump_queued = a[1] == 1.0
			for f in range(4):
				_frame()
				if g.blocks.index != index or g.state != "playing":
					break
		if g.blocks.index != index or g.state != "playing":
			break
		worst = maxf(worst, p.pos.distance_to(Vector2(a[-2], a[-1])))
	g.joy_x = 0.0
	var r: Dictionary = g.save.get_value("blocos", s.cod, {})
	_check(g.blocks.index != index or g.state != "playing", "%s: nao chegou na saida" % s.cod)
	_check(r.get("golpes", 1) == 0, "%s: levou golpe" % s.cod)
	return worst

func _rules() -> void:
	# runa acesa recusa, apagada deixa
	_room("1.1")
	var me: Vector2 = g.player.pos + Vector2(0, -14)
	_check(not g.portal._place_pair(me, Vector2(330, 80)), "runa acesa deixou passar")
	_check(g.blocks.charges == 1, "recusa gastou a carga")
	_check(g.portal._place_pair(me, Vector2(330, 212)), "runa apagada recusou")
	_frame(2)
	_check(g.player.pos.x > 300, "nao saiu da cela pelo portal")
	# um par por pulo, recarrega no chao
	_room("2.1")
	g.player.grounded = false
	g.player.pos.y = 150
	_check(g.portal._place_pair(Vector2(100, 100), Vector2(200, 60)), "primeiro par no ar recusado")
	_check(not g.portal._place_pair(Vector2(100, 100), Vector2(200, 60)), "segundo par no mesmo pulo abriu")
	g.portal._close_portals()
	_frame(90)
	_check(g.player.grounded and g.blocks.charges == 1, "carga nao voltou no chao")
	# buraco: -1 coracao e volta ao ultimo chao firme
	_room("2.5")
	g.player.pos = Vector2(180, 232)
	_frame(5)
	for i in range(4):
		_check(g.player.hp == 4.0 - i, "coracoes antes da queda %d: %s" % [i, g.player.hp])
		g.player.pos = Vector2(300, 240)
		g.player.grounded = false
		_frame(10)
		if i < 3:
			_check(g.player.pos == Vector2(180, 232), "nao voltou ao chao firme: %s" % g.player.pos)
	_check(g.mage_death.active(), "quarto golpe nao matou")
	var f := 0
	while g.mage_death.active() and f < 600:
		_frame()
		f += 1
	print("morte ate voltar a jogar: %.2f s" % (f * DT))
	_check(f * DT <= 1.0, "volta da morte passou de 1 s")
	_check(g.player.pos.x == 40 and g.player.hp == 4 and g.room_deaths == 1, "morte nao voltou ao comeco inteiro")
	# morte no chao, por tiro: a cena inteira tambem cabe em 2 s
	_room("2.1")
	g.player.hp = 1.0
	g.player_ctl._damage_player(8.0, Vector2.ZERO)
	f = 0
	while g.mage_death.active() and f < 600:
		_frame()
		f += 1
	print("morte por tiro ate voltar: %.2f s" % (f * DT))
	_check(f > 10 and f * DT <= 1.0, "cena de morte passou de 1 s")
	# volta longe da beira, e o dedo que ficou apertado nao derruba de novo na hora
	_room("2.5")
	g.enemies.clear()
	g.joy_x = 1.0
	while g.blocks.hits == 0:
		_frame()
	_check(g.player.pos.x == 180.0, "voltou colado na beira: %s" % g.player.pos.x)
	_frame(7)
	_check(g.player.pos.x == 180.0, "o dedo preso levou o mago de volta")
	g.joy_x = 0.0
	_frame()
	g.joy_x = 1.0
	_frame()
	_check(g.player.vel.x > 0.0, "soltou e apertou, mas nao andou")
	_check(g.blocks.where == {"vão 1": 1}, "lugar do golpe errado: %s" % g.blocks.where)
	g.joy_x = 0.0
	# escudo tranca a saida; magia nao fere; queda alta e fosso matam
	_room("2.3")
	var i23: int = g.blocks.index
	g.player.invuln = 99.0
	g.player.pos = Vector2(1185, 232)
	_frame(2)
	_check(g.blocks.index == i23, "saiu com inimigo de escudo vivo")
	var gob: Dictionary = g.enemies[1]
	g.projectiles.append({"pos": gob.pos + Vector2(-20, -12), "vel": Vector2(360, 0), "friendly": true, "damage": 30.0,
		"life": 1.0, "portal_cd": 0.0, "portal_inside": false, "redirected": false, "through_portal": false, "color": Color.CYAN})
	_frame(6)
	_check(gob.hp == gob.max_hp, "magia feriu inimigo de escudo")
	gob.pos.y = 130
	gob.grounded = false
	_frame(60)
	_check(not gob.dead, "queda baixa (102 px) matou")
	gob.pos.y = 70
	gob.grounded = false
	_frame(60)
	_check(gob.dead, "queda alta nao matou")
	g.player.pos = Vector2(900, 232) # longe da saida
	g.enemies[3].pos = Vector2(730, 240)
	g.enemies[3].grounded = false
	_frame(60)
	_check(g.enemies[3].dead, "fosso nao matou")
	g.player.pos = Vector2(1185, 232)
	_frame(2)
	_check(g.blocks.index == i23 + 1, "saida nao abriu depois dos dois mortos")
	# portal de verdade embaixo do goblin joga ele no alto
	_room("2.3")
	g.player.pos = Vector2(500, 232)
	g.player.invuln = 99.0
	gob = g.enemies[1]
	_check(g.portal._place_pair(gob.pos + Vector2(0, -12), Vector2(580, 40)), "par no goblin recusado")
	_frame(80)
	_check(gob.dead, "portal alto nao derrubou o goblin")
	# corrente: a magia derruba o candelabro, da beirada, sem portal
	_room("2.6")
	g.player.pos = Vector2(320, 232)
	g.combat._cast_magic()
	_frame(60)
	_check(g.block_objects.levers[0] == 0.0, "a magia soltou o candelabro sem portal")
	_check(g.portal._place_pair(g.player.pos + Vector2(0, -14), Vector2(462, 91)), "portal na fresta recusado")
	g.cast_cd = 0.0
	g.combat._cast_magic()
	_frame(40)
	_check(g.block_objects.levers[0] > 0.0, "magia pela fresta nao soltou o candelabro")
	# runa que pisca corta so acesa
	_room("2.7")
	g.room_time = 0.1
	_check(g.blocks.line_cut(Vector2(760, 200), Vector2(880, 200)), "pisca acesa nao cortou")
	g.room_time = 1.3
	_check(not g.blocks.line_cut(Vector2(760, 200), Vector2(880, 200)), "pisca apagada cortou")
	# caiu no meio do arrasto: ele e cancelado, nao abre portal no lugar velho
	_room("2.5")
	g.enemies.clear()
	g.player.pos = Vector2(300, 200)
	g.player.grounded = false
	g.input._pointer_down(5, _screen(Vector2(300, 187)))
	_check(not g.drag.is_empty(), "o arrasto nao comecou")
	while g.blocks.hits == 0:
		_frame()
	g.input._pointer_up(5, _screen(g.player.pos + Vector2(60, -90)))
	_check(not g.portals.blue.active, "arrasto de antes da queda abriu portal")
	_check(g.player.invuln > 0.0, "voltou sem protecao")
	# voltou em cima de um inimigo: nao apanha antes de poder sair
	_room("2.3")
	g.player.pos = Vector2(500, 232)
	_frame(3)
	g.enemies[1].pos = Vector2(500, 232)
	g.blocks._trap("teste")
	_frame(120)
	_check(g.player.hp == 3.0, "apanhou parado no lugar da volta")
	_frame(120)
	_check(g.player.hp < 3.0, "protecao nao acabou")
	# grade fechada corta a linha; caixa no botao abre
	_room("3.1")
	_check(g.blocks.line_cut(Vector2(760, 200), Vector2(860, 200)), "grade fechada nao cortou")
	g.block_objects.boxes[0].pos = Vector2(500, 232)
	_frame(2)
	_check(not g.blocks.line_cut(Vector2(760, 200), Vector2(860, 200)), "caixa no botao nao abriu")
	# caixas longe na lava: depois de cair ou morrer, a sala continua com saida
	for deadly in [false, true]:
		for case in [[[850.0, 1100.0], [300.0, 350.0]], [[600.0, 830.0], [600.0, 830.0]], [[600.0, 1100.0], [600.0, 350.0]]]:
			_room("5.4")
			for i in range(2):
				g.block_objects.boxes[i].pos = Vector2(case[0][i], 246)
				g.block_objects.boxes[i].floating = true
			g.player.hp = 1.0 if deadly else 4.0
			g.checkpoint = Vector2(360, 232)
			g.player.pos = Vector2(1200, 250)
			g.player.grounded = false
			f = 0
			while (g.blocks.hits == 0 or g.mage_death.active()) and f < 200:
				_frame()
				f += 1
			for i in range(2):
				_check(g.block_objects.boxes[i].pos.x == case[1][i], "5.4 morte=%s: caixa %d ficou em %s, esperado %s" % [
					deadly, i + 1, g.block_objects.boxes[i].pos, case[1][i]])
	# fogo so fere aceso; lava que persegue alcanca quem para
	_room("5.2")
	g.player.pos = Vector2(230, 232)
	g.room_time = 0.2
	_frame(10)
	_check(g.player.hp == 4.0, "fogo apagado feriu")
	g.room_time = 1.7
	_frame(3)
	_check(g.player.hp == 3.0 and g.blocks.where.has("fogo"), "fogo aceso nao feriu")
	_room("5.5")
	g.player.pos = Vector2(200, 232)
	_frame(200)
	_check(g.blocks.where.has("lava atrás"), "a lava nao alcancou o mago parado")
	_check(g.block_objects.lava_x < g.player.pos.x - 100.0, "a lava ficou colada na volta")
	# clique solto, sem arrastar, nao abre portal nem no chao nem no ar
	_room("2.5")
	g.enemies.clear()
	g.player.pos = Vector2(180, 232)
	for turn in range(2):
		g.input._pointer_down(6, _screen(Vector2(300, 190)))
		_frame(5)
		g.input._pointer_up(6, _screen(Vector2(302, 191)))
		_check(not g.portals.blue.active and not g.portals.orange.active, "clique sem arrastar abriu portal")
		g.jump_queued = true
		_frame(12)
	# o jeito do Ireno: pula, comeca um pouco abaixo do mago, solta do outro lado
	for late in [10, 18, 26]:
		var spot := Vector2(28, 30) if late == 26 else Vector2(0, -14) # caindo: abaixo e a frente; subindo: em cima dele
		_room("2.5")
		g.enemies.clear()
		g.player.pos = Vector2(150, 232)
		g.joy_x = 1.0
		while g.player.pos.x < 205.0:
			_frame()
		g.jump_queued = true
		_frame(late)
		g.input._pointer_down(6, _screen(g.player.pos + spot))
		var pressed: Vector2 = g.player.pos + spot
		for i in range(1, 9):
			_frame()
			g.input._pointer_move(6, _screen(pressed.lerp(Vector2(545, 190), i / 8.0)))
		g.input._pointer_up(6, _screen(Vector2(545, 190)))
		while not g.player.grounded and g.blocks.hits == 0:
			_frame()
		_check(g.blocks.hits == 0 and g.player.pos.x > 515.0, "arrasto %d quadros depois do pulo nao atravessou" % late)
		print("arrasto %.2f s depois do pulo: pousou em x %.0f" % [late * DT, g.player.pos.x])
	# o azul abre onde o arrasto comecou e nao vai atras do mago, nem perto dele
	for off in [Vector2(0, -14), Vector2(12, 18), Vector2(90, 20)]:
		_room("2.5")
		g.enemies.clear()
		g.player.pos = Vector2(200, 232)
		g.joy_x = 1.0
		g.jump_queued = true
		_frame(12)
		var spot: Vector2 = g.player.pos + off
		g.input._pointer_down(7, _screen(spot))
		g.input._pointer_move(7, _screen(Vector2(440, 120)))
		_frame(8)
		g.input._pointer_up(7, _screen(Vector2(440, 120)))
		_check(g.portals.blue.pos.distance_to(spot) < 1.0, "o azul saiu de onde foi clicado: %s, clique %s" % [g.portals.blue.pos, spot])
	# passou da grade, puxou a caixa e errou curto: ela volta ao botao e a grade abre
	for t in [["3.6", 520, 232, 800, 700], ["3.6B", 430, 232, 660, 560], ["3.6C", 725, 150, 910, 830], ["4.3B", 275, 176, 540, 450]]:
		_room(t[0])
		if t[0] == "3.6C":
			g.block_objects.levers[0] = INF
			g.blocks.rebuild_solids()
		g.block_objects.boxes[0].pos = Vector2(t[1], t[2])
		_frame(5)
		_check(g.block_objects.gates[0], t[0] + ": a caixa no botao nao abriu a grade")
		g.player.pos = Vector2(t[3], 232)
		_frame(2)
		_check(g.portal._place_pair(g.block_objects.boxes[0].pos + Vector2(0, -10), Vector2(t[4], 200)), t[0] + ": portal recusado")
		var closed := false
		for step in 90:
			if step == 40: # sai de baixo da grade, que nunca fecha em cima dele
				g.player.pos.x = maxf(g.player.pos.x, t[3] + 50.0)
			_frame(1)
			closed = closed or not g.block_objects.gates[0]
		_check(closed, t[0] + ": a grade nem fechou, o teste nao vale")
		_check(g.block_objects.gates[0], t[0] + ": arremesso curto prendeu o mago, caixa em %s" % g.block_objects.boxes[0].pos)
	# 3.5: o goblin que serve de peso aguenta cair do teto e abre a grade
	for height in [40, 60, 80, 100]:
		_room("3.5")
		g.player.pos = Vector2(430, 120)
		g.enemies[0].pos = Vector2(470, 120)
		_check(g.portal._place_pair(Vector2(470, 108), Vector2(635, height)), "3.5: portal recusado")
		_frame(90)
		_check(g.block_objects.gates[0], "3.5: goblin solto de y %d nao abriu a grade" % height)
	# clicar no caminho da queda tem de dar sempre o mesmo resultado
	for below in ([0, 10, 20, 24, 28, 35, 45, 60, 75] if g.blocks.FALL_COUNTS else []):
		for frames in [6, 9, 12, 15, 18, 21]:
			_room("5.2")
			g.player.pos = Vector2(490, 232)
			g.player.grounded = true
			g.joy_x = 1.0
			g.jump_queued = true
			_frame(24)
			var spot: Vector2 = g.player.pos + Vector2(below * 0.6, below - 13.5)
			var at: Vector2 = g.get_canvas_transform() * spot
			var to: Vector2 = g.get_canvas_transform() * (spot + Vector2(200, -70 - below))
			g.input._pointer_down(5, at)
			for step in frames:
				g.input._pointer_move(5, at.lerp(to, (step + 1.0) / frames))
				_frame(1)
			g.input._pointer_up(5, to)
			var crossed := false
			for step in 40:
				crossed = crossed or g.player.portal_inside
				_frame(1)
			_check(crossed, "queda pelo clique %d px abaixo, arrasto de %d quadros: passou direto" % [below, frames])
	g.joy_x = 0.0
	# nada de camera lenta nem pausa: mirando ou apanhando, o tempo corre igual
	_room("2.5")
	g.enemies.clear()
	g.player.pos = Vector2(180, 232)
	_frame(5)
	g.input._pointer_down(5, _screen(g.player.pos + Vector2(0, -14)))
	g.input._pointer_move(5, _screen(g.player.pos + Vector2(90, -90)))
	g.jump_queued = true
	_frame(10)
	_check(Engine.time_scale == 1.0, "mirar deixou o tempo lento")
	_check(g.player.pos.y < 190.0, "o pulo nao saiu na hora enquanto mirava")
	g.input._pointer_up(5, _screen(g.player.pos + Vector2(90, -60)))
	_frame(1)
	_check(g.player.pos.x > 240.0, "soltou no ar e nao atravessou")
	g.player_ctl._damage_player(1.0, Vector2.ZERO)
	g.input_lock = 0.0
	g._physics_process(DT)
	_check(g.freeze == 0.0, "o golpe parou o jogo")
	# voltar ao jogo antigo devolve a vida antiga
	g.rooms._reset_run()
	_check(not g.blocks.on() and g.player.hp == 100.0 and g.solids.size() == 17, "sala antiga mudou")
	fails.pop_front()
