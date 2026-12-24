# Fase 1 · O Calabouço — level design

> Versão 3, de 2026-12-24: 43 salas no caminho (com os 2 chefes) e 7 desvios. Regras aprovadas
> pelo Ireno, com a fase inteira já em blocos no Godot. Princípios, medidas e regras: `LEVEL-DESIGN-BASE.md`.
> Jogável em blocos: `fase-1-blocos.html`. Mapas: `planejamento/fase-1/`.
> Dados: `planejamento/simulador/salas.js`.

## 1. Tempo

- Meta: 45 minutos na primeira vez, contando os erros.
- Estimativa do caminho: 45 minutos, supondo 100 s por puzzle, 50 s por
  precisão, 60 s por combate e 4 min por chefe. Os desvios somam uns 5.
- **É conta, não medida.** O robô, que já sabe tudo, faz as 36 salas em 6
  minutos. O resto é a pessoa pensar e errar, e só o cronômetro mostra.
- Se der menos, entram salas novas. Não se estica corredor.

## 2. O que o teste pegou

| Problema | Correção |
|---|---|
| Vários fossos "de portal" da versão 1 dava para pular (o pulo duplo cruza 240) | Vãos refeitos pela régua |
| 4.3: morto o primeiro cultista, o segundo ficava invencível | Entrou um dardo, que nunca acaba |
| 3.1: a caixa podia ficar presa atrás da grade | Caixa volta ao lugar |
| 4.2: dava para acertar a alavanca sem usar a fresta | Alavanca dentro de pedra oca |
| 2.6: a corrente estava longe demais para a magia | Corrente mais perto |
| 3.5: o goblin saía de cima da placa | O cercado inteiro virou placa |
| 4.1: o cultista do alto não via o mago | Foi para a beira |
| Guardião nascia entalado na plataforma | Plataformas mais altas |
| Quase todas as travessias com 97% de acerto | Vãos maiores, túneis, dois pares |

No jogo do Godot apareceu um **bug real**: em 6 de 132 travessias sorteadas, o
mago saiu do portal dentro do chão e foi jogado para fora do mundo. Corrigido.

### Primeiro teste no celular (Ireno, 2026-12-23)

| Sala | Tempo | Golpes | Mortes |
|---|---|---|---|
| 1.1 | 0:14 | 1 | 0 |
| 1.2 | 0:22 | 0 | 0 |
| 1.3 | 0:24 | 1 | 0 |
| 2.1 | 0:33 | 6 | 1 |
| 2.2 | 0:47 | 3 | 0 |
| 2.3 | 0:39 | 4 | 1 |
| 2.4 | 0:44 | 0 | 0 |
| 2.5 | 1:24 | 30 | 7 |
| 2.6 | 0:15 | 2 | 0 |
| 2.7 | 5:00 | 72 | 18 |

- **Quedas em cadeia:** o mago voltava a 17 px da beira e o dedo ainda no
  analógico o derrubava de novo; um tropeço comia os 4 corações em 1 s. Agora
  volta a 40 px e ignora por 0,6 s o dedo que já estava apertando.
- **2.7:** ele não travou por ser difícil. A câmera centralizada escondia o chão
  depois dos espinhos e ele não sabia o que fazer. Agora, a até 150 px da beira,
  a câmera adianta até mostrar o outro lado. Os vãos **não** foram facilitados.
- Só não cabe na tela, parado na beira, o fim do vão de 460 px da 2.5 (aparece
  no meio do pulo) e o da 2.6, onde o candelabro aparece.
- **Opinião dele:** gostoso de jogar, nada injusto, "se facilitar, facilita
  demais". Quer **mais puzzles e mais longo**.
- **Puzzles rápidos demais:** média de 28 s, contra os 100 s da estimativa. A
  meta de 45 minutos não se sustenta com puzzles de um passo só.
- **2.6:** a mira automática acerta a corrente sozinha e resolve o puzzle.
- Os números antigos de golpes não servem de régua por causa da cadeia. O
  resultado copiado agora diz onde foi cada golpe.

**O que mudou depois disso (2026-12-24, a pedido dele: "já monta tudo")**

- Fase inteira no Godot em blocos: 44 salas, com os dois chefes. As 8 salas com
  B no nome são puzzles novos de dois ou mais passos.
- **2.6:** a corrente fica dentro de uma caixa de pedra; a magia só chega por
  um portal aberto lá dentro.
- **Volta do golpe:** sem piscar. Queda 0,2 s, morte 0,6 s. A proteção dura 1 s
  e se estende só se ele voltou em cima de um inimigo. A queda cancela o
  arrasto que estava em andamento.
- **Portal no ar (24/12):** a técnica boa é clicar no ponto futuro, no caminho da
  queda. O portal fica onde clicou; se o mago cair por ali com o dedo ainda
  arrastando, vale. Difícil por estratégia, nunca por erro do jogo.
- Os desvios ainda não têm porta nas salas: entram no fim, depois do Olho-Polvo.
- Falta ele jogar da 3.1 em diante. O tempo da fase inteira ainda não foi medido.

### Puzzles parrudos (24/12, a pedido dele)

Seis salas de 4 a 8 jogadas, sem mecânica nova: 3.5B, 3.6C, 4.3B, 5.4C, D6 e D7.
Difícil de pensar, fácil de executar. Usam duas combinações das regras atuais:

- **Fresta de pedra:** nela cabe a caixa, não cabe o goblin nem o mago.
- **Cultista com escudo de peso:** não morre, atira, afunda a placa e pode ser
  carregado pelo portal. O tiro sai na direção em que entrou.

Sala com mais de uma grade mostra bolinhas: a mesma quantidade na placa (ou
alavanca) e na grade que ele abre.

**Arremesso curto não prende (24/12):** se o mago passou da grade, puxou a caixa
da placa e ela caiu do lado de lá, a caixa volta à placa. Vale para goblin e
cultista de peso, em todas as salas.

### Regra do reino (24/12, do Ireno)

**Nada de tecnologia.** Tudo funciona por mecânica ou por magia, e quem olha a
peça entende para que ela serve. Em texto para o jogador, nunca "botão".

| Peça (nome nos dados) | O que é no reino | Move por |
|---|---|---|
| `botao` | Placa de pedra que afunda com o peso | Mecânica |
| `grade` | Grade de ferro puxada por corrente | Mecânica |
| `alavanca` tipo magia | Alavanca de ferro, virada pela magia do mago | Mecânica |
| `alavanca` tipo lacre | Lacre mágico; só tiro inimigo quebra | Magia |
| `alavanca` tipo corrente | Corrente que, solta, derruba o lustre ou a ponte | Mecânica |
| `tempo` | Contrapeso: a grade desce sozinha | Mecânica |
| `dardo` | Fresta na parede que solta flecha | Mecânica |
| `fogo` | Grelha no chão; o fogo sobe de tempo em tempo | Mecânica |
| `runa`, `apagada`, `pisca` | Runa: acesa corta o portal, apagada deixa passar | Magia |

## 3. As 50 salas

| Sala | Tipo | O que ela pergunta |
|---|---|---|
| **1.1 O selo racha** | Puzzle | Como sair de uma cela sem porta? |
| **1.2 Por cima da runa** | Puzzle | A runa corta a linha. E se eu pular antes? |
| **1.2B Por dentro do teto** | Puzzle | A parede vai até o chão. E o teto? |
| **1.3 Teto baixo** | Precisão | Não dá para pular aqui. E agora? |
| **2.1 Curto, médio, longo** | Precisão | Qual movimento serve para cada fosso? |
| **2.2 Por baixo, por cima** | Puzzle | Por onde a linha passa aqui? |
| **2.3 Empurrão** | Combate | A magia não fere. O que fere? |
| **2.4 Ache a runa apagada** | Puzzle | Em que altura está a brecha? |
| **2.4B O andar de cima** | Puzzle | Em frente não tem saída. Onde ficou o caminho? |
| **2.5 Ilhas no ar** | Precisão | Consigo mirar no meio do pulo? |
| **2.6 O candelabro** | Puzzle | O que nesta sala pode virar chão? |
| **2.7 Prova: a ronda** | Precisão | Tudo isso com guarda e runa piscando? |
| **3.1 A caixa atravessa** | Puzzle | E se não for eu a atravessar? |
| **3.1B Fora do caminho** | Puzzle | A placa ficou lá atrás. Quem volta? |
| **3.2 Eu ou a caixa?** | Puzzle | Quem vai primeiro? |
| **3.3 Que tombo** | Combate | De que altura ele precisa cair? |
| **3.4 Caixa na cabeça** | Puzzle | Este é pesado demais para o portal. E a caixa? |
| **3.4B Duas serventias** | Puzzle | Uma caixa só. Quantos problemas ela resolve? |
| **3.5 O goblin na placa** | Puzzle | Não tem caixa. O que mais pesa? |
| **3.5B Troca de guarda** | Puzzle | A caixa abre a porta. E quem segura a porta? |
| **3.6 Prova: a mesma caixa** | Puzzle | Duas placas e uma caixa só? |
| **3.6B Duas caixas, três portas** | Puzzle | Qual caixa fica e qual vem comigo? |
| **3.6C A placa no ar** | Puzzle | A placa existe. E o chão dela? |
| **3.7 Devolva o dardo** | Armadilha | A armadilha pode trabalhar para mim? |
| **O Guardião** | Chefe | Só o tiro dele fere ele. Como? |
| **4.1 Laranja atrás dele** | Combate | De que lado o tiro precisa sair? |
| **4.2 Magia pela fresta** | Puzzle | Eu não caibo ali. E a minha magia? |
| **4.2B A caixa presa** | Puzzle | Como solto a caixa sem entrar lá? |
| **4.3 Fogo cruzado** | Puzzle | Atrás dele tem parede. Quem mais atira? |
| **4.3B O tiro emprestado** | Puzzle | O tiro sai na direção em que entrou. E se o atirador mudar de lugar? |
| **4.4 Corredor de dardos** | Precisão | Qual é o ritmo? |
| **4.5 Porta com tempo** | Precisão | Dá tempo? |
| **4.5B Segura a porta** | Puzzle | A porta fecha rápido. Quem pode ficar segurando? |
| **4.6 Prova: o posto** | Combate | Guarda, fresta e fosso, na sequência? |
| **5.1 Dois pares no ar** | Precisão | Até onde vai o poder novo? |
| **5.2 O fogo respira** | Precisão | Corro ou espero? |
| **5.3 Cão na lava** | Combate | Ele é mais rápido. Onde abro o azul? |
| **5.4 A caixa boia** | Puzzle | E se eu levar o meu próprio chão? |
| **5.4B Meia ponte** | Puzzle | A caixa só leva até a metade. E o resto? |
| **5.4C Volta pela caixa** | Puzzle | Passei. E como a caixa passa? |
| **5.5 A lava persegue** | Precisão | Decido rápido com a lava atrás? |
| **5.6 Prova: a fornalha** | Puzzle | Tudo junto, até a porta do chefe? |
| **O Olho-Polvo** | Chefe | Devolvo o raio com ele sumindo? |
| **D1 O outro lado** | Precisão | Vi o baú na 1.3. Agora eu alcanço? |
| **D2 Três batidas** | Precisão | Consigo entrar no ritmo das runas? |
| **D3 Um pesa, outro cai** | Puzzle | Caixa e goblin: quem fica em qual placa? |
| **D4 Contra o relógio** | Precisão | E com o dobro do caminho? |
| **D5 Sem chão** | Precisão | Dois pares, três ilhas, nenhum erro? |
| **D6 A sala grande** | Puzzle | Quem fica, quem vai e quem atira? |
| **D7 Um vigia, três serviços** | Puzzle | Ele atira, ele pesa. O que mais ele faz? |

## 4. Como cada ideia cresce

| Ideia | Segura | Complica | Surpreende | Prova |
|---|---|---|---|---|
| Atravessar | 1.1 | 1.3, 2.1 | 2.5 no ar | 2.7 |
| Runa | 1.1 | 1.2, 2.2 | 2.4 três alturas | 2.7 pisca |
| Cenário | 2.6 candelabro | 3.7 dardo | 4.3 dardo no inimigo | 5.4 caixa boia |
| Peso | 3.1 | 3.2 | 3.5 goblin | 3.6 |
| Derrubar | 2.3 | 3.3 | 3.4 caixa na cabeça | 5.3 |
| Devolver tiro | 3.7 | Guardião, 4.1 | 4.3 | 4.6, Olho-Polvo |
| Alavanca | 2.6 | 4.2 pela fresta | 4.5 com tempo | 5.6 |
| Dois pares | 5.1 | 5.2 | 5.5 com pressa | 5.6 |

**Respiros:** 2.1, 3.1, 3.7, 5.1. **Picos:** 2.7, 3.6, Guardião, 4.6, 5.6 e
Olho-Polvo.

## 5. Desvios e segredos

Aparecem antes de dar para resolver, ficam fora do caminho e voltam por atalho.

| Desvio | Visto na | Abre com |
|---|---|---|
| D1 O outro lado | 1.3 | Dois pares |
| D2 Três batidas | 2.7 | Nada, só habilidade |
| D3 Um pesa, outro cai | 3.6 | Nada, só cabeça |
| D4 Contra o relógio | 4.5 | Nada, só habilidade |
| D5 Sem chão | 5.2 | Dois pares |
| D6 A sala grande | a definir | Nada, só cabeça |
| D7 Um vigia, três serviços | a definir | Nada, só cabeça |

As 5 primeiras gemas ficam no caminho (baús 1.2, 2.7, 3.6 e 2 do Guardião),
porque a Fornalha depende da habilidade. Depois: baús 4.6 e 5.6 (vale 2) e 2 do
Olho-Polvo. Segredos (1.3, 2.4, 3.3, 4.4, 5.3) e desvios contam à parte.

## 6. Chefes

**Guardião.** Magia direta não fere. Azul na frente do tiro, laranja atrás
dele: o tiro sai na mesma direção e o acerta por trás. Cai com **8 tiros
devolvidos**.
- Vida cheia: 1 tiro por vez.
- Depois de 3 acertos: 3 tiros em leque.
- Depois de 6: 5 tiros, mais rápido.

**Olho-Polvo.** Vida 18 e raio devolvido tira 3, como já estava decidido.
- Os olhinhos protegem o Olho: enquanto houver um vivo, ele não abre a pupila.
- A pupila carrega, brilha e solta o raio. É a hora de devolver.
- Ele some e aparece em outro lugar. Abaixo da metade da vida, três raios por
  aparição e um sumiço falso.


Os dois estão completos no teste em blocos. Um leque devolvido conta um acerto só.

## 7. Como saber se deu certo

Três a cinco pessoas que nunca jogaram. A página grava tempo, golpes, mortes e
a nota de cada sala; "Copiar resultado" manda tudo.

| Sinal | Ajuste |
|---|---|
| Menos da metade do tempo previsto | Falta desafio |
| Mais que o dobro, ou pediu dica | Mostrar melhor a pergunta |
| Mais de 5 mortes numa sala do caminho | Aliviar |
| "Injusta" de duas pessoas | Refazer a sala |
| Passou sem usar a ideia | Fechar o atalho ou assumir como truque |

## 8. Ordem de construção

1. Jogar em blocos e corrigir.
2. Regras da base e a fase inteira no Godot, ainda em blocos. **Feito.**
3. Teste com gente de fora.
4. Corrigir o que o teste mostrar, e só então a arte de cada lugar.
