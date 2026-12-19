extends RefCounted
## QA embutido (--qa-test): regras criticas do portal/escudo/rank.
## Sistema sem estado proprio: le/escreve no coordenador (g = game.gd),
## que e dono do estado. Comunicacao entre sistemas passa por g.<sistema>.

const Balance = preload("res://scripts/core/balance.gd")
const RoomData = preload("res://scripts/rooms/room_data.gd")

var g: Node2D

func _init(game: Node2D) -> void:
	g = game


func _run_qa() -> void:
	# Verificacao automatica da mecanica refinada (godot --headless -- --qa-test).
	var failures: Array[String] = []
	g.ui._start_game()
	# 1) Encostou, atravessou: sai continuando o movimento que entrou.
	g.portals.blue = {"active": true, "pos": Vector2(120, 205), "dir": Vector2.RIGHT, "pulse": 0.0}
	g.portals.orange = {"active": true, "pos": Vector2(320, 90), "dir": Vector2.UP, "pulse": 0.0}
	g.portals.life = Balance.PORTAL_LIFE
	g.player.pos = Vector2(120, 218)
	g.player.vel = Vector2(0, -200)
	g.player.portal_cd = 0.0
	g.player.portal_inside = false
	if not g.portal._check_portal_for(g.player, "player") or g.player.vel.y >= 0.0:
		failures.append("jogador nao atravessou continuando o movimento")
	# 1b) Parado sai parado, sem pulinho para fora da plataforma.
	g.player.pos = Vector2(120, 218)
	g.player.vel = Vector2.ZERO
	g.player.portal_cd = 0.0
	g.player.portal_inside = false
	if not g.portal._check_portal_for(g.player, "player") or g.player.vel != Vector2.ZERO:
		failures.append("saida de portal inventou velocidade (pulinho)")
	# 2) Projetil atravessa; tiro inimigo devolvido acerta inimigo.
	var shot = {"pos": Vector2(120, 205), "vel": Vector2(330, 0), "friendly": true,
		"damage": 30.0, "life": 2.0, "portal_cd": 0.0, "portal_inside": false,
		"redirected": false, "color": Color.CYAN}
	if not g.portal._check_portal_for(shot, "projectile"):
		failures.append("projetil nao atravessou o portal")
	g.projectiles.clear()
	var goblin: Dictionary = g.enemies[0]
	goblin.pos = Vector2(320, 110)
	goblin.hp = 45.0
	goblin.dead = false
	var enemy_shot = {"pos": Vector2(120, 205), "vel": Vector2(165, 0), "friendly": false,
		"damage": 8.0, "life": 2.0, "portal_cd": 0.0, "portal_inside": false,
		"redirected": false, "color": Color.RED}
	g.projectiles.append(enemy_shot)
	g.combat._update_projectiles(1.0 / 60.0)
	if not enemy_shot.redirected:
		failures.append("tiro inimigo nao foi redirecionado")
	# 3) Guardiao pesado demais nao atravessa (sala 8).
	g.rooms._load_room(8)
	var boss: Dictionary = g.enemies[0]
	boss.pos = Vector2(320, 113)
	boss.portal_cd = 0.0
	boss.portal_inside = false
	if g.portal._check_portal_for(boss, "enemy"):
		failures.append("guardiao atravessou o portal (devia ser pesado demais)")
	# 4) Portal dentro de parede e ajustado para fora; gema coleta.
	g.rooms._load_room(0)
	g.player.pos = Vector2(920, 232)
	if g.physics._point_in_solid(g.portal._assist_point(Vector2(989, 180), null), 7.0):
		failures.append("portal nao foi ajustado para fora da parede")
	g.player.pos = g.gems[0].pos + Vector2(0, 15)
	g.rooms._check_gems_and_gate(0.016)
	if g.gems_collected < 1:
		failures.append("gema nao foi coletada")
	if failures.is_empty():
		print("QA PASS: salas/portais (encostou-atravessou sem pulinho/projetil/devolucao/guardiao), parede e gema OK")
		g.get_tree().quit(0)
	else:
		for f in failures:
			push_error("QA FAIL: " + f)
		g.get_tree().quit(1)
