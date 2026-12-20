extends RefCounted
## Fase como dados (mesmo layout aprovado no HTML): rua futurista com
## plataformas, 2 grades de energia (interruptor de shuriken + gerador),
## 5 gemas magicas, 3 itens de tecnologia, portal no fim, emboscadas.
## Para adicionar fase: novo dicionario aqui + carregar no coordenador.

const SOLIDS := [
	[0, 470, 1240, 70], [1320, 470, 1060, 70], [2460, 470, 1390, 70],
	[400, 382, 170, 16], [640, 298, 150, 16], [880, 372, 160, 16],
	[1480, 378, 170, 16], [1760, 292, 160, 16], [2020, 378, 170, 16],
	[2620, 378, 170, 16], [2920, 292, 160, 16], [3180, 378, 170, 16],
]
const GATES := [[1160, 110, 26, 360], [2386, 110, 26, 360]]
const SWITCH_POS := Vector2(962, 318)
const GENERATOR := [2296, 398, 52, 72]
const PORTAL_X := 3660.0
const GEMS := [[480, 340], [712, 256], [1560, 336], [1836, 250], [2996, 250]]
const TECHS := [[950, 330], [2100, 336], [3260, 336]]
const ENEMIES := [
	["robot", 720], ["mercenary", 1010],
	["android", 1420], ["robot", 1700], ["mercenary", 1980], ["android", 2180],
	["robot", 2680], ["android", 2980], ["mercenary", 3230], ["robot", 3460],
]
const WAVES := [
	{"x": 1260.0, "list": ["android", "android"]},
	{"x": 2520.0, "list": ["android", "mercenary"]},
	{"x": 3240.0, "list": ["android", "android", "robot"]},
]
const CHECKPOINTS := [1220.0, 2500.0]
const SIGNS := [
	[90, 430, "Colete 5 gemas + 3 pecas de tecnologia"],
	[560, 430, "J katana x3  ·  F chute quebra blindagem"],
	[900, 330, "Shuriken (K) no interruptor!"],
	[2150, 430, "Destrua o gerador com a katana"],
	[3560, 430, "O portal para casa"],
]
