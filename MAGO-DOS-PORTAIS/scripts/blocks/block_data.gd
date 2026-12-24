extends RefCounted
## Salas da Fase 1 em blocos. GERADO por planejamento/simulador/exporta.js:
## mude planejamento/simulador/salas.js e gere de novo.
## Retangulos [x, y, largura, altura]; buracos [x0, x1, tipo];
## corrente [x, y, x do chao que cai, y, largura]; enemies [tipo, x, y, escudo].

const ROOMS := [
	{"cod":"1.1","name":"O selo racha","hint":"Como sair de uma cela sem porta?","width":480,"spawn":[120,232],"runa":[[0,24,18,208],[238,24,22,126]],"apagada":[[238,150,22,82]],"pisca":[],"parede":[],"plat":[],"buracos":[],"bau":[],"segredo":[],"corrente":[],"enemies":[["skeleton",400,232,""]]},
	{"cod":"1.2","name":"Por cima da runa","hint":"A runa corta a linha. E se eu pular antes?","width":960,"spawn":[40,232],"runa":[[430,110,24,122],[700,24,24,126]],"apagada":[[700,150,24,82]],"pisca":[],"parede":[],"plat":[],"buracos":[],"bau":[[880,232]],"segredo":[],"corrente":[],"enemies":[]},
	{"cod":"1.3","name":"Teto baixo","hint":"Não dá para pular aqui. E agora?","width":1200,"spawn":[40,232],"runa":[],"apagada":[],"pisca":[],"parede":[[260,24,330,150],[820,24,300,150]],"plat":[[660,118,70]],"buracos":[[300,520,"fosso"],[860,1080,"espinho"]],"bau":[],"segredo":[[695,118]],"corrente":[],"enemies":[["skeleton",760,232,""]]},
	{"cod":"2.1","name":"Curto, médio, longo","hint":"Qual movimento serve para cada fosso?","width":1300,"spawn":[40,232],"runa":[],"apagada":[],"pisca":[],"parede":[],"plat":[],"buracos":[[200,280,"fosso"],[420,570,"fosso"],[760,1080,"fosso"]],"bau":[],"segredo":[],"corrente":[],"enemies":[]},
	{"cod":"2.2","name":"Por baixo, por cima","hint":"Por onde a linha passa aqui?","width":1300,"spawn":[40,232],"runa":[[400,24,24,150],[900,84,24,148]],"apagada":[],"pisca":[],"parede":[],"plat":[],"buracos":[[260,580,"fosso"]],"bau":[],"segredo":[],"corrente":[],"enemies":[["goblin",700,232,""]]},
	{"cod":"2.3","name":"Empurrão","hint":"A magia não fere. O que fere?","width":1200,"spawn":[40,232],"runa":[],"apagada":[],"pisca":[],"parede":[],"plat":[],"buracos":[[300,440,"fosso"],[660,800,"fosso"]],"bau":[],"segredo":[],"corrente":[],"enemies":[["spider",370,120,""],["goblin",560,232,"fall"],["spider",730,110,""],["goblin",1000,232,"fall"]]},
	{"cod":"2.4","name":"Ache a runa apagada","hint":"Em que altura está a brecha?","width":1200,"spawn":[40,232],"runa":[[300,24,24,126],[620,110,24,122],[920,24,24,108],[920,170,24,62]],"apagada":[[300,150,24,82],[620,24,24,86],[920,132,24,38]],"pisca":[],"parede":[],"plat":[[440,84,70]],"buracos":[],"bau":[],"segredo":[[475,84]],"corrente":[],"enemies":[["bat",760,90,""],["bat",1080,100,""]]},
	{"cod":"2.5","name":"Ilhas no ar","hint":"Consigo mirar no meio do pulo?","width":1680,"spawn":[40,232],"runa":[],"apagada":[],"pisca":[],"parede":[],"plat":[],"buracos":[[220,520,"espinho"],[610,970,"espinho"],[1060,1480,"espinho"]],"bau":[],"segredo":[],"corrente":[],"enemies":[["bat",760,90,""]]},
	{"cod":"2.6","name":"O candelabro","hint":"O que nesta sala pode virar chão?","width":1400,"spawn":[40,232],"runa":[],"apagada":[],"pisca":[],"parede":[],"plat":[],"buracos":[[340,1090,"espinho"]],"bau":[],"segredo":[],"corrente":[[560,60,670,200,90]],"enemies":[]},
	{"cod":"2.7","name":"Prova: a ronda","hint":"Tudo isso com guarda e runa piscando?","width":1760,"spawn":[40,232],"runa":[[1540,24,24,90],[1540,154,24,78]],"apagada":[],"pisca":[[800,24,24,208]],"parede":[[1020,24,410,150]],"plat":[],"buracos":[[260,660,"fosso"],[1060,1350,"espinho"]],"bau":[[1700,232]],"segredo":[],"corrente":[],"enemies":[["spider",460,110,""],["skeleton",940,232,""]]},
]
