extends RefCounted
## Balanceamento central: TODO numero de tuning mora aqui.
## Ajuste fino = mexer neste arquivo, sem cacar literal no codigo.

const VIEW := Vector2(480, 270)
const GRAVITY := 820.0
const AIR_JUMP_SPEED := 250.0      # segundo pulo (o primeiro e 338)

# Portal: temporario e rapido, sem direcao propria (regra do Ireno).
const PORTAL_RANGE := 265.0        # alcance maximo do arrasto
const PORTAL_FRAME := 0.035         # quadro do abrir/fechar (so visual)
const PORTAL_LIFE := 0.8           # duracao padrao (Assist: 0.8/1.2/1.6)
const ASSIST_OPTIONS := [0.8, 1.2, 1.6]
const BLUE := Color(0.22, 0.714, 1.0)
const ORANGE := Color(1.0, 0.541, 0.161)

const GEMS_REQUIRED := 5           # legado do tutorial (salas: gema e bonus)

# Magia: mira automatica, sem mana, so com linha de visao.
const MAGIC_RANGE := 340.0
const MAGIC_DAMAGE := 30.0
const MAGIC_COOLDOWN := 0.27

# Inimigos: hp / velocidade / tamanho. Novo inimigo = nova entrada aqui
# + sprite em art/pixel_art.gd + comportamento em enemies/enemy_system.gd.
const ENEMY_STATS := {
	"goblin": {"hp": 45.0, "speed": 33.0, "size": Vector2(16, 24)},
	"bat": {"hp": 30.0, "speed": 46.0, "size": Vector2(20, 14)},
	"cultist": {"hp": 55.0, "speed": 24.0, "size": Vector2(16, 24)},
	"boss": {"hp": 180.0, "speed": 30.0, "size": Vector2(30, 46)},
}
const ENEMY_ACTIVATION := 300.0    # so acorda perto do mago
const HEART_HEAL := 35.0
const PLAYER_INVULN := 1.6
