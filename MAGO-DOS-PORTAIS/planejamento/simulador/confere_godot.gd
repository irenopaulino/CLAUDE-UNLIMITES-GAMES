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

func _replay(s: Dictionary) -> float:
	_room(s.cod)
	var index: int = g.blocks.index
	g.enemies.clear()
	if s.corrente:
		g.blocks.drop_chain()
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
	_check(f * DT <= 2.0, "volta da morte passou de 2 s")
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
	_check(f > 10 and f * DT <= 2.0, "cena de morte passou de 2 s")
	# volta longe da beira, e o dedo que ficou apertado nao derruba de novo na hora
	_room("2.5")
	g.enemies.clear()
	g.joy_x = 1.0
	while g.blocks.hits == 0:
		_frame()
	_check(g.player.pos.x == 180.0, "voltou colado na beira: %s" % g.player.pos.x)
	_frame(35)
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
	g.player.pos = Vector2(325, 232)
	g.combat._cast_magic()
	_frame(60)
	_check(g.blocks.chain_down, "magia nao soltou o candelabro")
	# runa que pisca corta so acesa
	_room("2.7")
	g.room_time = 0.1
	_check(g.blocks.line_cut(Vector2(760, 200), Vector2(880, 200)), "pisca acesa nao cortou")
	g.room_time = 1.3
	_check(not g.blocks.line_cut(Vector2(760, 200), Vector2(880, 200)), "pisca apagada cortou")
	# voltar ao jogo antigo devolve a vida antiga
	g.rooms._reset_run()
	_check(not g.blocks.on() and g.player.hp == 100.0 and g.solids.size() == 17, "sala antiga mudou")
	fails.pop_front()
