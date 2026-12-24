// Fase 1 em dados. Unidade = pixel do jogo. Chao y=232, teto y=24, tela = 480.
// buracos [x0,x1,tipo]  plat [x,y,larg]  parede/runa/apagada/pisca [x,y,l,a]
// caixa [x,y]  botao [x,y,grade]  grade x  (o mago e leve demais para o botao)
// alavanca [x,y,grade,chaoQueCai,tipo]  tipo: magia (sua magia, direta ou pelo portal),
//   corrente (magia; derruba o candelabro), lacre (so tiro inimigo)
// quem [tipo,x,y,escudo]  escudo: "" magia | queda | tiro | pesado (so caixa) | peso (aperta botao)
// dardo [x,y,lado,ritmo]  fogo [x,desligado,ligado,atraso]
// ideia = o que a sala exige; o teste tira isso e a sala tem de ficar impossivel
(function (raiz, f) { typeof module === "object" ? module.exports = f() : raiz.SALAS = f(); })(this, function () {
  const C = 232, S = [];
  // caixa de pedra oca, 108 x 42: por dentro cabe um portal, nao cabe o mago
  const caixote = (x, y) => [[x, y, 108, 10], [x, y + 32, 108, 10], [x, y + 10, 10, 22], [x + 98, y + 10, 10, 22]];
  const s = (lugar, cod, nome, tipo, larg, pergunta, ideia, r) => S.push(Object.assign({ lugar, cod, nome, tipo, larg, pergunta, ideia }, r));
  // ---------------------------------------------------------------- 1 Cela
  s(1, "1.1", "O selo racha", "P", 480, "Como sair de uma cela sem porta?", ["portal"],
    { ini: [120, C], runa: [[0, 24, 18, 208], [238, 24, 22, 126]], apagada: [[238, 150, 22, 82]], quem: [["caveira", 400, C, ""]] });
  s(1, "1.2", "Por cima da runa", "P", 960, "A runa corta a linha. E se eu pular antes?", ["portal", "runa"],
    { runa: [[430, 110, 24, 122], [700, 24, 24, 126]], apagada: [[700, 150, 24, 82]], bau: [[880, C]] });
  s(1, "1.2B", "Por dentro do teto", "P", 1000, "A parede vai até o chão. E o teto?", ["portal", "runa"],
    { runa: [[0, 128, 250, 14], [330, 128, 254, 14], [560, 142, 24, 90]], apagada: [[250, 128, 80, 14]], quem: [["morcego", 760, 90, ""]] });
  s(1, "1.3", "Teto baixo", "E", 1200, "Não dá para pular aqui. E agora?", ["portal"],
    { parede: [[260, 24, 330, 150], [820, 24, 300, 150]], buracos: [[300, 520, "fosso"], [860, 1080, "espinho"]], plat: [[660, 118, 70]], quem: [["caveira", 760, C, ""]], segredo: [[695, 118]] });
  // ---------------------------------------------------------------- 2 Corredor
  s(2, "2.1", "Curto, médio, longo", "E", 1300, "Qual movimento serve para cada fosso?", ["portal"],
    { buracos: [[200, 280, "fosso"], [420, 570, "fosso"], [760, 1080, "fosso"]] });
  s(2, "2.2", "Por baixo, por cima", "P", 1300, "Por onde a linha passa aqui?", ["portal", "runa"],
    { buracos: [[260, 580, "fosso"]], runa: [[400, 24, 24, 150], [900, 84, 24, 148]], quem: [["goblin", 700, C, ""]] });
  s(2, "2.3", "Empurrão", "R", 1200, "A magia não fere. O que fere?", ["portal", "inimigo"],
    { buracos: [[300, 440, "fosso"], [660, 800, "fosso"]], quem: [["aranha", 370, 120, ""], ["goblin", 560, C, "queda"], ["aranha", 730, 110, ""], ["goblin", 1000, C, "queda"]] });
  s(2, "2.4", "Ache a runa apagada", "P", 1200, "Em que altura está a brecha?", ["portal", "runa"],
    { runa: [[300, 24, 24, 126], [620, 110, 24, 122], [920, 24, 24, 108], [920, 170, 24, 62]], apagada: [[300, 150, 24, 82], [620, 24, 24, 86], [920, 132, 24, 38]], plat: [[440, 84, 70]], quem: [["morcego", 760, 90, ""], ["morcego", 1080, 100, ""]], segredo: [[475, 84]] });
  s(2, "2.4B", "O andar de cima", "P", 1400, "Em frente não tem saída. Onde ficou o caminho?", ["portal", "runa"],
    { runa: [[320, 128, 640, 14], [760, 142, 24, 90], [1040, 128, 100, 14], [1116, 24, 24, 104]], apagada: [[960, 128, 80, 14]], quem: [["caveira", 640, C, ""], ["morcego", 900, 70, ""], ["goblin", 1240, C, ""]], segredo: [[730, C]] });
  s(2, "2.5", "Ilhas no ar", "E", 1680, "Consigo mirar no meio do pulo?", ["portal", "ar"],
    { buracos: [[220, 520, "espinho"], [610, 970, "espinho"], [1060, 1520, "espinho"]], quem: [["morcego", 760, 90, ""]] });
  s(2, "2.6", "O candelabro", "P", 1400, "O que nesta sala pode virar chão?", ["portal", "alavanca", "fresta"],
    { buracos: [[340, 1090, "espinho"]], parede: [[430, 24, 108, 46], ...caixote(430, 70)], alavanca: [[518, 91, -1, [670, 200, 90], "corrente"]] });
  s(2, "2.7", "Prova: a ronda", "E", 1760, "Tudo isso com guarda e runa piscando?", ["portal"],
    { buracos: [[260, 660, "fosso"], [1060, 1390, "espinho"]], parede: [[1020, 24, 410, 150]], pisca: [[800, 24, 24, 208]], runa: [[1540, 24, 24, 90], [1540, 154, 24, 78]], quem: [["aranha", 460, 110, ""], ["caveira", 940, C, ""]], bau: [[1700, C]] });
  // ---------------------------------------------------------------- 3 Deposito
  s(3, "3.1", "A caixa atravessa", "P", 1060, "E se não for eu a atravessar?", ["portal", "caixa"],
    { runa: [[420, 120, 24, 112]], caixa: [[300, C]], botao: [[500, C, 0]], grade: [800] });
  s(3, "3.1B", "Fora do caminho", "P", 1300, "A placa ficou lá atrás. Quem volta?", ["portal", "caixa"],
    { runa: [[420, 120, 24, 112]], buracos: [[560, 700, "fosso"]], caixa: [[860, C]], botao: [[260, C, 0]], grade: [1060], quem: [["goblin", 780, C, ""]] });
  s(3, "3.2", "Eu ou a caixa?", "P", 1360, "Quem vai primeiro?", ["portal", "caixa"],
    { parede: [[340, 24, 300, 150]], buracos: [[380, 600, "fosso"], [1160, 1260, "espinho"]], caixa: [[260, C]], botao: [[760, C, 0]], grade: [960], quem: [["goblin", 1060, C, ""]] });
  s(3, "3.3", "Que tombo", "R", 1300, "De que altura ele precisa cair?", ["portal", "inimigo"],
    { parede: [[600, 24, 220, 130]], plat: [[1080, 84, 70]], quem: [["goblin", 400, C, "queda"], ["goblin", 710, C, "queda"]], segredo: [[1115, 84]] });
  s(3, "3.4", "Caixa na cabeça", "P", 1300, "Este é pesado demais para o portal. E a caixa?", ["portal", "caixa"],
    { plat: [[920, 170, 100]], caixa: [[460, C]], quem: [["caveira", 640, C, "pesado"], ["cultista", 970, 170, "pesado"]] });
  s(3, "3.4B", "Duas serventias", "P", 1400, "Uma caixa só. Quantos problemas ela resolve?", ["portal", "caixa"],
    { runa: [[760, 110, 24, 122]], caixa: [[300, C]], botao: [[920, C, 0]], grade: [1120], quem: [["caveira", 560, C, "pesado"]] });
  s(3, "3.5", "O goblin na placa", "P", 1400, "Não tem caixa. O que mais pesa?", ["portal", "inimigo"],
    { plat: [[420, 120, 70]], runa: [[560, 108, 20, 124], [690, 108, 20, 124]], botao: [[635, C, 0, 56]], grade: [960], quem: [["goblin", 300, C, "peso"]] });
  s(3, "3.5B", "Troca de guarda", "P", 1240, "A caixa abre a porta. E quem segura a porta?", ["portal", "caixa", "inimigo"],
    { plat: [[250, 176, 90], [560, 176, 70], [690, 176, 70]], parede: caixote(830, 89), caixa: [[150, C]], botao: [[295, 176, 0, 42], [295, 176, 2, 42], [725, 176, 0, 36], [884, 121, 1, 44]], grade: [440, 1050, 1090], quem: [["goblin", 595, 176, "peso"]] });
  s(3, "3.6", "Prova: a mesma caixa", "P", 1500, "Duas placas e uma caixa só?", ["portal", "caixa"],
    { runa: [[380, 120, 24, 112]], caixa: [[280, C]], botao: [[520, C, 0], [1120, C, 1]], grade: [760, 1260], buracos: [[900, 1020, "espinho"]], bau: [[1440, C]] });
  s(3, "3.6B", "Duas caixas, três portas", "P", 1760, "Qual caixa fica e qual vem comigo?", ["portal", "caixa"],
    { runa: [[840, 120, 24, 112]], caixa: [[230, C], [290, C]], botao: [[430, C, 0], [960, C, 1], [1330, C, 2]], grade: [620, 1140, 1500], bau: [[1700, C]] });
  s(3, "3.6C", "A placa no ar", "P", 1360, "A placa existe. E o chão dela?", ["portal", "caixa", "alavanca", "fresta"],
    { parede: caixote(400, 53), alavanca: [[488, 74, -1, [680, 150, 90], "corrente"]], caixa: [[180, C]], botao: [[725, 150, 0, 42]], grade: [880], quem: [["caveira", 1120, C, "pesado"]] });
  s(3, "3.7", "Devolva o dardo", "D", 1060, "A armadilha pode trabalhar para mim?", ["portal", "alavanca"],
    { parede: [[640, 130, 24, 102]], dardo: [[640, 200, -1, 2.2]], alavanca: [[760, 200, 0, null, "lacre"]], grade: [900] });
  s(4, "G", "O Guardião", "C", 960, "Só o tiro dele fere ele. Como?", ["portal", "tiro"],
    { plat: [[150, 166, 92], [434, 128, 92], [720, 166, 92]], quem: [["GUARDIÃO", 700, C, "tiro"]] });
  // ---------------------------------------------------------------- 4 Posto
  s(5, "4.1", "Laranja atrás dele", "R", 1200, "De que lado o tiro precisa sair?", ["portal", "tiro"],
    { parede: [[400, 196, 16, 36]], plat: [[980, 150, 100]], quem: [["cultista", 700, C, "tiro"], ["cultista", 990, 150, "tiro"]] });
  s(5, "4.2", "Magia pela fresta", "P", 1300, "Eu não caibo ali. E a minha magia?", ["portal", "alavanca", "fresta"],
    { parede: [...caixote(596, 53), ...caixote(956, 125)], alavanca: [[684, 74, 0, null, "magia"], [976, 146, 1, null, "magia"]], grade: [780, 1160] });
  s(5, "4.2B", "A caixa presa", "P", 1500, "Como solto a caixa sem entrar lá?", ["portal", "caixa", "alavanca", "fresta"],
    { parede: caixote(470, 53), alavanca: [[558, 74, 0, null, "magia"]], caixa: [[840, C]], runa: [[980, 110, 24, 122]], botao: [[1120, C, 1]], grade: [720, 1300] });
  s(5, "4.3", "Fogo cruzado", "P", 1240, "Atrás dele tem parede. Quem mais atira?", ["portal", "tiro", "dardo"],
    { parede: [[300, 150, 24, 82], [900, 150, 24, 82]], dardo: [[1240, 90, -1, 2.2]], quem: [["cultista", 346, C, "tiro"], ["cultista", 640, C, "tiro"]] });
  s(5, "4.3B", "O tiro emprestado", "P", 1420, "O tiro sai na direção em que entrou. E se o atirador mudar de lugar?", ["portal", "caixa", "tiro", "inimigo"],
    { plat: [[230, 176, 90], [650, 176, 70]], parede: [...caixote(330, 53), ...caixote(1040, 89)], caixa: [[130, C]], botao: [[275, 176, 0, 42], [685, 176, 0, 36], [1094, 121, 2, 44]], alavanca: [[418, 74, 1, null, "lacre"]], grade: [520, 800, 1260], quem: [["cultista", 600, C, "peso"]] });
  s(5, "4.4", "Corredor de dardos", "E", 1660, "Qual é o ritmo?", ["portal"],
    { parede: [[300, 24, 1060, 138]], buracos: [[420, 740, "espinho"], [920, 1220, "espinho"]], fogo: [[830, 1.6, 1.4, 0]], dardo: [[1450, 205, -1, 3]], plat: [[1470, 84, 70]], segredo: [[1505, 84]] });
  s(5, "4.5", "Porta com tempo", "E", 1400, "Dá tempo?", ["portal", "alavanca"],
    { runa: [[330, 24, 16, 70]], alavanca: [[400, 56, 0, null, "magia"]], buracos: [[480, 930, "espinho"]], grade: [1100], tempo: 4 });
  s(5, "4.5B", "Segura a porta", "P", 1400, "A porta fecha rápido. Quem pode ficar segurando?", ["portal", "caixa", "alavanca"],
    { caixa: [[260, C]], alavanca: [[430, 90, 0, null, "magia"], [760, 90, 0, null, "magia"]], botao: [[860, C, 1]], grade: [600, 1060], tempo: 5, quem: [["goblin", 1180, C, ""]] });
  s(5, "4.6", "Prova: o posto", "R", 1700, "Guarda, fresta e fosso, na sequência?", ["portal", "tiro", "alavanca"],
    { buracos: [[1130, 1590, "espinho"]], runa: [[640, 24, 24, 106], [640, 176, 24, 56]], alavanca: [[760, 152, 0, null, "magia"]], grade: [880], quem: [["caveira", 460, C, "tiro"], ["goblin", 1000, C, ""], ["goblin", 1080, C, ""]], bau: [[1650, C]] });
  // ---------------------------------------------------------------- 5 Fornalha
  s(6, "5.1", "Dois pares no ar", "E", 1200, "Até onde vai o poder novo?", ["portal", "dois"],
    { buracos: [[220, 820, "fosso"]], cargas: 2 });
  s(6, "5.2", "O fogo respira", "E", 1480, "Corro ou espero?", ["portal", "dois"],
    { buracos: [[500, 1080, "lava"]], fogo: [[230, 1.6, 1.4, 0], [370, 1.6, 1.4, 1.5], [1310, 1.6, 1.4, 0]], cargas: 2 });
  s(6, "5.3", "Cão na lava", "R", 1300, "Ele é mais rápido. Onde abro o azul?", ["portal", "inimigo"],
    { buracos: [[520, 690, "lava"], [880, 1050, "lava"]], plat: [[1140, 84, 70]], quem: [["cão", 380, C, "queda"], ["cão", 800, C, "queda"]], segredo: [[1175, 84]], cargas: 2 });
  s(6, "5.4", "A caixa boia", "P", 1600, "E se eu levar o meu próprio chão?", ["portal", "caixa"],
    { buracos: [[400, 1480, "lava"]], caixa: [[300, C], [350, C]], cargas: 2 });
  s(6, "5.4B", "Meia ponte", "P", 1900, "A caixa só leva até a metade. E o resto?", ["portal", "caixa", "alavanca", "fresta"],
    { dica: "Suba na caixa! De cima dela dá para ver a alavanca.", buracos: [[400, 1760, "lava"]], caixa: [[330, C]], parede: [[700, 24, 108, 46], ...caixote(700, 70)], alavanca: [[788, 91, -1, [1220, 200, 160], "corrente"]], cargas: 2 });
  s(6, "5.4C", "Volta pela caixa", "P", 1920, "Passei. E como a caixa passa?", ["portal", "caixa", "alavanca", "fresta"],
    { caixa: [[150, C]], botao: [[300, C, 0]], grade: [620], parede: caixote(740, 53), alavanca: [[828, 74, 0, null, "magia"]], buracos: [[960, 1780, "lava"]], cargas: 2 });
  s(6, "5.5", "A lava persegue", "E", 2540, "Decido rápido com a lava atrás?", ["portal"],
    { buracos: [[400, 860, "lava"], [1080, 1700, "lava"], [1960, 2380, "lava"]], runa: [[970, 24, 24, 126], [1820, 110, 24, 122]], apagada: [[970, 150, 24, 82]], parede: [[1920, 24, 500, 150]], persegue: 105, cargas: 2 });
  s(6, "5.6", "Prova: a fornalha", "P", 2040, "Tudo junto, até a porta do chefe?", ["portal", "caixa", "alavanca", "inimigo"],
    { runa: [[380, 120, 24, 112], [900, 90, 24, 142]], caixa: [[280, C]], botao: [[520, C, 0]], alavanca: [[1010, 60, 1, null, "magia"]], grade: [680, 1120], buracos: [[1240, 1890, "lava"]], quem: [["cão", 1040, C, "queda"]], bau: [[1980, C]], cargas: 2 });
  s(7, "O", "O Olho-Polvo", "C", 960, "Devolvo o raio com ele sumindo?", ["portal", "tiro"],
    { plat: [[150, 182, 92], [434, 140, 92], [720, 182, 92]], quem: [["OLHO-POLVO", 700, 110, "tiro"], ["olhinho", 600, 70, ""], ["olhinho", 790, 60, ""], ["olhinho", 620, 150, ""]], cargas: 2 });
  // ---------------------------------------------------------------- desvios
  s(8, "D1", "O outro lado", "E", 1300, "Vi o baú na 1.3. Agora eu alcanço?", ["portal", "dois"],
    { buracos: [[240, 900, "fosso"]], runa: [[560, 24, 24, 110]], cargas: 2, bau: [[1240, C]] });
  s(8, "D2", "Três batidas", "E", 1500, "Consigo entrar no ritmo das runas?", ["portal"],
    { pisca: [[360, 24, 24, 208], [700, 24, 24, 208], [1040, 24, 24, 208]], buracos: [[430, 650, "espinho"], [770, 990, "espinho"]], bau: [[1440, C]] });
  s(8, "D3", "Um pesa, outro cai", "P", 1700, "Caixa e goblin: quem fica em qual placa?", ["portal", "caixa", "inimigo"],
    { plat: [[420, 120, 70]], runa: [[560, 108, 20, 124], [690, 108, 20, 124], [1060, 120, 24, 112]], botao: [[635, C, 0, 56], [1180, C, 1]], grade: [900, 1420], caixa: [[1000, C]], quem: [["goblin", 260, C, "peso"]], bau: [[1640, C]] });
  s(8, "D4", "Contra o relógio", "E", 1700, "E com o dobro do caminho?", ["portal", "alavanca"],
    { runa: [[330, 24, 16, 70], [900, 24, 24, 126]], apagada: [[900, 150, 24, 82]], alavanca: [[400, 56, 0, null, "magia"]], buracos: [[480, 800, "espinho"], [1040, 1240, "espinho"]], grade: [1420], tempo: 6, bau: [[1640, C]] });
  s(8, "D5", "Sem chão", "E", 2200, "Dois pares, três ilhas, nenhum erro?", ["portal", "dois"],
    { buracos: [[240, 890, "lava"], [950, 1590, "lava"], [1640, 2060, "lava"]], runa: [[1260, 24, 24, 110]], cargas: 2, bau: [[2150, C]] });
  s(8, "D6", "A sala grande", "P", 1960, "Quem fica, quem vai e quem atira?", ["portal", "caixa", "tiro", "inimigo"],
    { plat: [[250, 176, 90], [540, 176, 70], [630, 176, 70], [1300, 176, 70]], parede: [...caixote(960, 89), ...caixote(1010, 143)], caixa: [[150, C]], botao: [[295, 176, 0, 42], [295, 176, 3, 42], [575, 176, 0, 36], [1014, 121, 1, 44], [1335, 176, 1, 36]],
      alavanca: [[1098, 164, 2, null, "lacre"]], grade: [470, 1170, 1720, 1760], quem: [["goblin", 665, 176, "peso"], ["caveira", 900, C, "pesado"], ["cultista", 1480, C, "peso"]], bau: [[1890, C]] });
  s(8, "D7", "Um vigia, três serviços", "P", 1560, "Ele atira, ele pesa. O que mais ele faz?", ["portal", "tiro", "inimigo"],
    { parede: [...caixote(110, 53), ...caixote(860, 53)], alavanca: [[198, 74, 0, null, "lacre"], [880, 74, 1, null, "lacre"]], plat: [[1200, 176, 70]], botao: [[1235, 176, 2, 36]], grade: [640, 1080, 1400], quem: [["cultista", 540, C, "peso"]], bau: [[1500, C]] });
  return S;
});
