extends SceneTree
## Joga no jogo de verdade as solucoes que o verificador achou (solucoes.json)
## e confere cada regra das salas em blocos.
## godot --headless --path . -s planejamento/simulador/confere_godot.gd
## MACACO=20 joga 20 rodadas de entradas aleatorias em vez de 1 (cada rodada a mais leva uns 25 s).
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
	g.block_boss.skip()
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
	if g.blocks.index == index and g.state == "playing": # o ultimo portal ja da na porta: um passo para ela contar (antes e depois do chefe a tela apaga)
		for k in range(40):
			if g.blocks.index == index and g.state == "playing":
				_frame()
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
	_bars()
	_locked_in()
	_small_ones()
	_monkey(int(OS.get_environment("MACACO")) if OS.has_environment("MACACO") else 1)
	# voltar ao jogo antigo devolve a vida antiga
	g.rooms._reset_run()
	_check(not g.blocks.on() and g.player.hp == 100.0 and g.solids.size() == 17, "sala antiga mudou")
	fails.pop_front()

## Encostado numa grade fechada ou runa acesa, clicar em cima dela e arrastar nao
## pode levar o mago para o outro lado.
func _bars() -> void:
	var leaks: Array[String] = []
	var tried := 0
	for r in g.blocks.Data.ROOMS:
		_room(r.cod)
		var bars: Array = r.grade.map(func(x: float) -> Rect2: return g.block_objects.gate_rect(x))
		bars.append_array(r.runa.map(func(v: Array) -> Rect2: return g.blocks.rect(v)))
		for bar in bars:
			for side in [-1.0, 1.0]:
				for y in [232.0, 190.0, 150.0]:
					var at := Vector2(bar.position.x - 7.6 if side < 0.0 else bar.end.x + 7.6, y)
					if at.x < 12.0 or at.x > r.width - 20.0 or not bar.grow(9.0).has_point(at + Vector2(0, -13.5)):
						continue
					_room(r.cod)
					g.enemies.clear()
					g.player.pos = at
					g.player.grounded = y == 232.0
					if not g.portal._fits(at, g.player.size):
						continue
					tried += 1
					var from := at + Vector2(-side * 22.0, -13.5)
					var to := from + Vector2(-side * 90.0, -40.0)
					g.input._pointer_down(3, _screen(from))
					g.input._pointer_move(3, _screen(to))
					g.input._pointer_up(3, _screen(to))
					var name := "%s x=%d" % [r.cod, bar.position.x]
					if (g.player.pos.x - bar.get_center().x) * side < 0.0 and name not in leaks \
							and g.blocks.line_cut(at + Vector2(0, -13.5), g.portals.blue.pos):
						leaks.append(name)
	_check(tried > 200, "o teste das barreiras nao rodou: %d" % tried)
	_check(leaks.is_empty(), "o clique atravessou %d grades/runas fechadas: %s" % [leaks.size(), leaks])

## Placa do lado de dentro: jogou o peso para fora, a grade fechou com ele dentro.
func _locked_in() -> void:
	var o = g.block_objects
	for t in [["3.5B", 725], ["D6", 575], ["4.3B", 685]]:
		for guard in [true, false]:
			_room(t[0])
			var x: float = g.blocks.room.grade[0]
			var w: Dictionary = g.enemies[0] if guard else o.boxes[0]
			if guard:
				o.boxes[0].pos = Vector2(60, 232)
			else:
				g.enemies[0].pos = Vector2(100, 232)
			w.pos = Vector2(t[1], 176)
			w.vel = Vector2.ZERO
			g.player.pos = Vector2(x + 90.0, 232)
			g.player.invuln = 99.0
			_frame(4)
			var name := "%s, %s" % [t[0], "guarda" if guard else "caixa"]
			_check(o.gates[0], name + ": o peso na placa nao abriu a grade")
			_check(g.portal._place_pair(w.pos + Vector2(0, -10), Vector2(x - 60.0, 200)), name + ": portal recusado")
			_frame(120)
			_check(o.gates[0] or w.pos.x > x, name + ": o mago ficou trancado sem peso")

func _small_ones() -> void:
	# o celular cancelou o toque (ligacao, gesto do sistema): nao e soltar
	_room("2.1")
	g.input._pointer_down(4, _screen(g.player.pos + Vector2(60, -60)))
	g.input._pointer_move(4, _screen(g.player.pos + Vector2(160, -90)))
	var ev := InputEventScreenTouch.new()
	ev.index = 4
	ev.position = _screen(g.player.pos + Vector2(160, -90))
	ev.canceled = true
	g.input._input(ev)
	_check(not g.portals.blue.active and g.drag.is_empty(), "toque cancelado pelo aparelho abriu portal")
	g.touch_ui_wanted = false
	g.ui._update_touch_visibility()
	# fogo encosta em mago protegido e depois um inimigo acerta: o golpe e do inimigo
	_room("5.2")
	var f: Array = g.blocks.room.fogo[0]
	g.player.pos = Vector2(f[0], 232)
	g.room_time = f[1] - f[3] + 0.1
	g.player.invuln = 9.0
	g.block_objects.hazards(DT)
	g.player.invuln = 0.0
	g.player_ctl._damage_player(1.0, Vector2.ZERO)
	_check(not g.blocks.where.has("fogo"), "golpe de inimigo contado como fogo")
	# o cultista de peso tem nome proprio
	_room("4.3B")
	g.block_enemies.kill(g.enemies[0])
	_check(not g.message.contains("goblin"), "4.3B: o recado chamou o cultista de goblin")

## Entradas aleatorias (sempre as mesmas) em todas as salas, do comeco de cada uma.
func _monkey(rounds: int) -> void:
	var rng := RandomNumberGenerator.new()
	for turn in rounds:
		for i in g.blocks.Data.ROOMS.size():
			rng.seed = turn * 100 + i
			var what := _monkey_room(i, rng, 1000 if turn == 0 else 3000)
			_check(what == "", "macaco, rodada %d, %s: %s" % [turn, g.blocks.Data.ROOMS[i].cod, what])
	g.joy_x = 0.0
	g.drag = {}

func _monkey_room(i: int, rng: RandomNumberGenerator, frames: int) -> String:
	_room(g.blocks.Data.ROOMS[i].cod)
	var room: Dictionary = g.blocks.room
	var o = g.block_objects
	var walk := 0
	var drag := -1
	var to := Vector2.ZERO
	var buried := 0
	var shut := 0
	var dead := 0
	for f in frames:
		walk -= 1
		if walk < 0:
			walk = rng.randi_range(5, 70)
			g.joy_x = [-1.0, 0.0, 1.0, 1.0][rng.randi() % 4]
		if rng.randf() < 0.03:
			g.jump_queued = true
		if rng.randf() < 0.02:
			g.combat._cast_magic()
		var things: Array = o.boxes.map(func(b: Dictionary) -> Vector2: return b.pos + Vector2(0, -10))
		for e in g.enemies:
			if not e.dead:
				things.append(e.pos + Vector2(0, -e.size.y * 0.5))
		var was: Vector2 = g.player.pos
		if drag < 0 and rng.randf() < 0.05:
			var from: Vector2 = was + Vector2(rng.randf_range(-20, 20), rng.randf_range(-40, 40))
			if not things.is_empty() and rng.randf() < 0.45:
				from = things[rng.randi() % things.size()]
			to = was + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 262)
			var marks: Array = things + room.botao.map(func(b: Array) -> Vector2: return Vector2(b[0], b[1] - 20.0))
			if not marks.is_empty() and rng.randf() < 0.4:
				to = marks[rng.randi() % marks.size()] + Vector2(0, rng.randf_range(-60, 0))
			g.input._pointer_down(3, _screen(from))
			drag = rng.randi_range(1, 20)
		elif drag > 0:
			drag -= 1
			g.input._pointer_move(3, _screen(to))
		elif drag == 0:
			drag = -1
			g.input._pointer_up(3, _screen(to))
			if was.distance_to(g.player.pos) > 1.0 and g.blocks.line_cut(was + Vector2(0, -13.5), g.portals.blue.pos):
				return "quadro %d: entrou no portal do outro lado de grade ou runa, em %s" % [f, was]
		if rng.randf() < 0.002: # pausa com o dedo apertado
			g.ui._show_pause()
			g.input._pointer_up(3, Vector2.ZERO)
			g.ui._resume_game()
			g.input_lock = 0.0
			drag = -1
		_frame()
		if g.state != "playing":
			g.ui._resume_game()
			return ""
		if g.blocks.index != i:
			return ""
		var p: Dictionary = g.player
		if not p.pos.is_finite() or not p.vel.is_finite():
			return "quadro %d: posicao invalida" % f
		if p.pos.x < 0.0 or p.pos.x > room.width or p.pos.y > 350.0 or p.pos.y < 24.0:
			return "quadro %d: mago fora do mundo, %s" % [f, p.pos]
		for b in o.boxes:
			if not b.pos.is_finite() or b.pos.x < 0.0 or b.pos.x > room.width or b.pos.y > 345.0 or b.pos.y < 24.0:
				return "quadro %d: caixa fora do mundo, %s" % [f, b.pos]
		dead = dead + 1 if g.mage_death.active() else 0
		buried = 0 if dead > 0 or g.portal._fits(p.pos, p.size) else buried + 1
		shut = shut + 1 if dead == 0 and _no_way_out() else 0
		if dead > 120:
			return "quadro %d: morte sem fim" % f
		if buried > 20:
			return "quadro %d: mago preso num solido, %s" % [f, p.pos]
		if shut > 300:
			return "quadro %d: trancado sem peso nem alavanca, %s" % [f, p.pos]
	return ""

## Entre duas grades fechadas, sem peso e sem alavanca: so refazendo a sala.
func _no_way_out() -> bool:
	var o = g.block_objects
	var left := 0.0
	var right: float = g.blocks.room.width
	for k in o.gates.size():
		var x: float = g.blocks.room.grade[k] + 6.0
		if o.gates[k]:
			continue
		if x <= g.player.pos.x:
			left = maxf(left, x)
		else:
			right = minf(right, x)
	if left == 0.0 or right == float(g.blocks.room.width):
		return false
	var inside := func(x: float) -> bool: return x > left and x < right
	return not (g.blocks.room.alavanca.any(func(a: Array) -> bool: return inside.call(a[0])) \
		or o.boxes.any(func(b: Dictionary) -> bool: return inside.call(b.pos.x)) \
		or g.enemies.any(func(e: Dictionary) -> bool: return not e.dead and e.shield == "weight" and inside.call(e.pos.x)))
