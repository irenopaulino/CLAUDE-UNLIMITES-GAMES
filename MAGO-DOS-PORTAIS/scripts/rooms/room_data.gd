extends RefCounted
## Dados das salas (tutorial + 8 desafios). Sala e DADO, nao codigo:
## adicionar sala = adicionar um dicionario em ROOMS (ver README).
##
## Esquema de cada sala:
##   name       nome no HUD          width   largura do mundo (px)
##   spawn      [x,y] nascimento     gate    [x,y] portao de saida
##   checkpoint [x,y] ou []          guard   tipo que tranca o portao ("" = livre)
##   boss       true so no Guardiao  solids  [[x,y,w,h], ...] chao/plataformas/paredes
##   signs      [[x,y,"texto"]]      gems    [[x,y], ...] trilha-guia + bonus
##   warns      [[x,y]] seta ambar   hearts  [[x,y], ...]
##   enemies    [[tipo,x,y,escudo]]  escudo: "" | "portal" | "return" | "fall"
## Regras de design: 2 tempos (uso seguro, respiro/checkpoint, teste),
## objetivo visivel no spawn, impossivel resolver sem portal.

const TUTORIAL_SOLIDS := [
	[-90, 232, 570, 90], [540, 232, 420, 90], [960, 232, 520, 90], [1480, 232, 580, 90],
	[150, 192, 92, 10], [285, 152, 84, 10], [425, 112, 78, 10], [610, 190, 92, 10],
	[745, 150, 92, 10], [878, 190, 72, 10], [980, 132, 18, 100], [1045, 182, 92, 10],
	[1185, 142, 92, 10], [1325, 182, 92, 10], [1560, 186, 104, 10],
	[1748, 150, 112, 10], [1898, 192, 92, 10],
]
const TUTORIAL_SIGNS := [
	[90, 196, "Arraste = portais"], [285, 120, "Azul, depois laranja: entre!"],
	[1010, 196, "Devolva o tiro pelo portal"], [1500, 196, "Portão = salas de desafio!"],
]
const TUTORIAL_GEMS := [[170,168],[230,140],[326,128],[400,104],[464,92],[520,150],
	[655,166],[791,126],[914,166],[1090,158],[1230,118],[1370,158],[1610,162],[1804,126]]
const TUTORIAL_WARNS := [[492,232],[922,232],[1442,232]]
const TUTORIAL_HEARTS := [[660,202],[1520,202]]
const ROOM_PAR := [120.0, 35.0, 30.0, 40.0, 45.0, 40.0, 45.0, 60.0, 75.0]
const ROOM_HINTS := [
	"Arraste: azul onde comeca, laranja onde solta.",
	"Abra o azul em voce e o laranja do outro lado.",
	"Caia no azul e ponha o laranja no alto, mirando a plataforma.",
	"Ponha o laranja na frente do cultista e atire no azul.",
	"Abra os portais na linha do tiro dele: devolva pra ele.",
	"Azul embaixo do goblin, laranja bem alto: ele cai.",
	"Atire pelo portal no morcego e traga as gemas altas.",
	"Um verbo de cada vez: parede, fosso, cultista.",
	"Devolva os tiros do Guardiao e use as plataformas.",
]
const ROOMS := [
	{"name": "Sala 1 · Atravessar", "width": 820, "spawn": [70,232], "gate": [760,232],
	 "checkpoint": [440,232], "guard": "",
	 "solids": [[-40,232,900,90],[300,150,22,82],[600,20,26,212],[140,182,80,10]],
	 "signs": [[90,196,"Parede sem porta? Portal!"]],
	 "gems": [[255,150],[311,118],[368,150],[470,200],[545,160],[613,90],[690,170]],
	 "warns": [], "hearts": [[455,202]], "enemies": []},
	{"name": "Sala 2 · Embalo", "width": 940, "spawn": [70,232], "gate": [880,232],
	 "checkpoint": [455,232], "guard": "",
	 "solids": [[-40,232,300,90],[410,232,190,90],[810,232,170,90],
		[60,186,80,10],[130,140,90,10],[480,186,80,10],[540,140,90,10]],
	 "signs": [[90,196,"Caia no portal, saia no alto!"]],
	 "gems": [[175,112],[280,84],[350,110],[405,160],[585,112],[680,80],[745,110],[800,165]],
	 "warns": [[260,232],[600,232]], "hearts": [[470,202]], "enemies": []},
	{"name": "Sala 3 · Atirar através", "width": 900, "spawn": [70,232], "gate": [835,232],
	 "checkpoint": [470,232], "guard": "cultist",
	 "solids": [[-40,232,980,90],[560,60,22,172],[640,170,110,10],[150,182,80,10]],
	 "signs": [[90,196,"Escudo arcano: só magia pelo portal!"]],
	 "gems": [[190,158],[330,200],[505,150],[571,38],[650,110],[695,140]],
	 "warns": [], "hearts": [[475,202]],
	 "enemies": [["goblin",340,232,""],["cultist",695,170,"portal"]]},
	{"name": "Sala 4 · Devolver o tiro", "width": 920, "spawn": [70,232], "gate": [855,232],
	 "checkpoint": [470,232], "guard": "cultist",
	 "solids": [[-40,232,1000,90],[280,182,100,10],[530,190,90,10],[500,196,16,36],
		[680,150,130,12],[660,70,18,44],[660,58,150,14],[792,72,18,78]],
	 "signs": [[90,196,"Escudo dele só cai com o tiro dele!"]],
	 "gems": [[330,152],[470,200],[575,158],[640,120],[745,118]],
	 "warns": [], "hearts": [[470,202]],
	 "enemies": [["cultist",330,182,""],["cultist",745,150,"redirected"]]},
	{"name": "Sala 5 · Derrubar", "width": 920, "spawn": [70,232], "gate": [855,232],
	 "checkpoint": [475,232], "guard": "goblin",
	 "solids": [[-40,232,280,90],[430,232,170,90],[810,232,170,90],
		[285,150,95,10],[645,110,95,10]],
	 "signs": [[80,196,"Magia não fere. Derrube pelo portal!"]],
	 "gems": [[332,118],[475,200],[692,78],[770,160]],
	 "warns": [[240,232],[600,232]], "hearts": [[475,202]],
	 "enemies": [["goblin",332,150,"fall"],["goblin",692,110,"fall"]]},
	{"name": "Sala 6 · Virar e resgatar", "width": 920, "spawn": [70,232], "gate": [855,232],
	 "checkpoint": [480,232], "guard": "bat",
	 "solids": [[-40,232,1000,90],[150,182,80,10],[740,150,100,10],[790,96,90,10]],
	 "signs": [[80,196,"Morcego com escudo: atire pelo portal!"]],
	 "gems": [[190,158],[300,200],[480,200],[650,150],[790,120],[835,66]],
	 "warns": [], "hearts": [[480,202]],
	 "enemies": [["bat",390,105,""],["bat",690,90,"portal"]]},
	{"name": "Sala 7 · Tudo junto", "width": 980, "spawn": [70,232], "gate": [920,232],
	 "checkpoint": [455,232], "guard": "cultist",
	 "solids": [[-40,232,560,90],[690,232,330,90],[300,120,22,112],[740,80,20,152],[800,160,105,10]],
	 "signs": [[80,196,"Parede, fosso e cultista. Você sabe tudo."]],
	 "gems": [[255,140],[311,92],[380,160],[455,200],[565,150],[630,180],[750,52],[852,128]],
	 "warns": [[520,232]], "hearts": [[455,202]],
	 "enemies": [["goblin",420,232,""],["bat",610,95,""],["cultist",852,160,"portal"]]},
	{"name": "Sala 8 · O Guardião", "width": 860, "spawn": [80,232], "gate": [790,232],
	 "checkpoint": [], "guard": "boss", "boss": true,
	 "solids": [[-40,232,940,90],[170,184,92,10],[365,140,92,10],[560,184,92,10]],
	 "signs": [[100,196,"Devolva os tiros dele!"]],
	 "gems": [[216,154],[411,110],[606,154]],
	 "warns": [], "hearts": [[411,112]], "enemies": [["boss",640,232,""]]},
]

