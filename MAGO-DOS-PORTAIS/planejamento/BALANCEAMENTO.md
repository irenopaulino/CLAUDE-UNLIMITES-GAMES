# Balanceamento da Fase 1 (2026-12-24)

Nada foi mudado no jogo. Alcance do portal, velocidade, ritmo e a 5.6 ficam como estão, por decisão do Ireno.

## Como foi medido

- Robô jogando no Godot de verdade, 0,2 s para arrastar, clicando no **ponto futuro** (abaixo e à frente do mago).
- Erro humano: 7 px no clique, 14 px na mira, 0,05 s no tempo. Inimigos fora; fogo, dardo e lava ligados.
- **Primeiras vezes:** média das jogadas que servem, sem ajuste fino. **Treinado:** as 4 jogadas mais seguras.
- Fosso, espinho e lava: errar custa 1 de 4 corações. Runa: errar só repete, sem dano.
- O robô já sabe o plano. Serve para **comparar salas entre si**, não para prever golpes.
  No teste do Ireno (versão antiga) a 2.5 deu 30 golpes e a 2.7 deu 72; o robô daria 2 e 5.
- **Tempo é estimativa**, não medida: execução + 10 a 28 s por jogada de puzzle + 3 a 10 vezes os golpes do robô.

## Tempo da fase (estimativa)

- Caminho principal: **39:03 a 93:27**. Desvios: mais 8:41 a 20:40.
- A meta de 45 min cabe na faixa. Só o cronômetro de gente nova confirma.

## Sala por sala

Trecho: chance nas primeiras vezes / treinado.

| Sala | Trechos medidos | Tempo estimado |
|---|---|---|
| 1.1 O selo racha | runa x0 76% / 97%; runa x238 52% / 100% | 0:30 a 1:00 |
| 1.2 Por cima da runa | runa x430 37% / 47%; runa x700 52% / 100% | 0:52 a 1:51 |
| 1.2B Por dentro do teto | não medido (puzzle ou chefe) | 0:28 a 1:06 |
| 1.3 Teto baixo | fosso 220 66% / 95%; espinho 220 79% / 94% | 0:32 a 1:12 |
| 2.1 Curto, médio, longo | fosso 80 97% / 100%; fosso 150 90% / 97%; fosso 320 83% / 99% | 0:32 a 0:54 |
| 2.2 Por baixo, por cima | fosso 320 83% / 95%; runa x900 37% / 47% | 0:53 a 1:55 |
| 2.3 Empurrão | fosso 140 92% / 99%; fosso 140 92% / 99% | 0:37 a 1:25 |
| 2.4 Ache a runa apagada | runa x300 48% / 90%; runa x620 37% / 49%; runa x920 45% / 64% | 1:16 a 2:44 |
| 2.4B O andar de cima | não medido (puzzle ou chefe) | 0:32 a 1:10 |
| 2.5 Ilhas no ar | espinho 460 54% / 80%; espinho 360 68% / 99%; espinho 300 79% / 95% | 0:54 a 2:13 |
| 2.6 O candelabro | não medido (puzzle ou chefe) | 0:18 a 0:38 |
| 2.7 Prova: a ronda | fosso 400 73% / 95%; espinho 330 25% / 39%; runa pisca 47% / 73%; runa x1540 90% / 99% | 1:33 a 4:24 |
| 3.1 A caixa atravessa | runa x420 29% / 40% | 0:31 a 1:08 |
| 3.1B Fora do caminho | runa x420 24% / 26%; fosso 140 92% / 98% | 1:08 a 2:32 |
| 3.2 Eu ou a caixa? | fosso 220 92% / 100%; espinho 100 95% / 100% | 0:36 a 1:22 |
| 3.3 Que tombo | não medido (puzzle ou chefe) | 0:35 a 1:15 |
| 3.4 Caixa na cabeça | não medido (puzzle ou chefe) | 0:38 a 1:18 |
| 3.4B Duas serventias | runa x760 37% / 39% | 1:00 a 2:11 |
| 3.5 O goblin no botão | não medido (puzzle ou chefe) | 0:24 a 0:45 |
| 3.5B Troca de guarda | não medido (puzzle ou chefe) | 1:10 a 2:44 |
| 3.6 Prova: a mesma caixa | runa x380 26% / 29%; espinho 120 92% / 99% | 1:05 a 2:27 |
| 3.6B Duas caixas, três portas | runa x840 37% / 45% | 1:28 a 3:17 |
| 3.6C O botão no ar | não medido (puzzle ou chefe) | 1:05 a 2:23 |
| 3.7 Devolva o dardo | não medido (puzzle ou chefe) | 0:18 a 0:37 |
| G O Guardião | não medido (puzzle ou chefe) | 1:30 a 4:00 |
| 4.1 Laranja atrás dele | não medido (puzzle ou chefe) | 0:31 a 1:09 |
| 4.2 Magia pela fresta | não medido (puzzle ou chefe) | 0:32 a 1:11 |
| 4.2B A caixa presa | runa x980 37% / 33% | 0:55 a 2:05 |
| 4.3 Fogo cruzado | não medido (puzzle ou chefe) | 0:34 a 1:14 |
| 4.3B O tiro emprestado | não medido (puzzle ou chefe) | 1:33 a 3:44 |
| 4.4 Corredor de dardos | espinho 320 37% / 67%; espinho 300 41% / 71% | 1:12 a 3:42 |
| 4.5 Porta com tempo | espinho 450 52% / 91%; runa x330 96% / 90% | 0:25 a 1:10 |
| 4.5B Segura a porta | não medido (puzzle ou chefe) | 0:51 a 1:49 |
| 4.6 Prova: o posto | espinho 460 54% / 86%; runa x640 99% / 100% | 0:47 a 2:05 |
| 5.1 Dois pares no ar | fosso 600 62% / 90% | 0:24 a 0:55 |
| 5.2 O fogo respira | lava 580 58% / 85% | 0:28 a 1:04 |
| 5.3 Cão na lava | lava 170 85% / 96%; lava 170 78% / 91% | 0:42 a 1:42 |
| 5.4 A caixa boia | não medido (puzzle ou chefe) | 0:34 a 1:13 |
| 5.4B Meia ponte | não medido (puzzle ou chefe) | 0:32 a 1:11 |
| 5.4C Volta pela caixa | não medido (puzzle ou chefe) | 1:24 a 3:17 |
| 5.5 A lava persegue | lava 620 50% / 72%; lava 420 21% / 27%; lava 460 53% / 91%; runa x970 44% / 86%; runa x1820 37% / 44% | 2:28 a 7:18 |
| 5.6 Prova: a fornalha | lava 650 58% / 94%; runa x380 30% / 56%; runa x900 41% / 48% | 1:28 a 3:43 |
| O O Olho-Polvo | não medido (puzzle ou chefe) | 3:00 a 8:00 |
| D1 O outro lado | fosso 660 53% / 85% | 0:29 a 1:13 |
| D2 Três batidas | runa pisca 46% / 53%; espinho 220 57% / 96%; runa pisca 26% / 33%; espinho 220 49% / 62%; runa pisca 0% / 35% | 1:46 a 4:13 |
| D3 Um pesa, outro cai | runa x560 41% / 43%; runa x690 37% / 36%; runa x1060 37% / 36% | 1:25 a 3:16 |
| D4 Contra o relógio | runa x330 96% / 99%; espinho 320 75% / 95%; runa x900 54% / 100%; espinho 200 83% / 95% | 0:26 a 1:00 |
| D5 Sem chão | lava 650 58% / 84%; lava 640 42% / 61%; lava 420 76% / 95% | 1:11 a 3:08 |
| D6 A sala grande | não medido (puzzle ou chefe) | 1:52 a 4:24 |
| D7 Um vigia, três serviços | não medido (puzzle ou chefe) | 1:29 a 3:24 |

A última runa da D2 deu 0%: é limite do robô, que não olha a batida. Não vale como medida.

## Picos e vales

- **Picos no caminho:** 5.5 último lago (21%, e nem treinado passa de 27%), 2.7 espinhos sob o teto (25% / 39%), 4.4 (37% e 41%).
- A **5.5 tem três lagos seguidos com a lava atrás**. A 5.6, que ele quer difícil, é mais segura (58% / 94%).
- A **2.7 é mais dura que a 4.4**, duas áreas depois.
- **Vales:** 2.1, 2.3 e 3.2 (92% ou mais em quase todo vão). A 3.5 se resolve em 1 jogada entre salas de 3 e de 5.
- Runa de passar por cima (110 a 142 de altura): 24% a 41% nas primeiras vezes. Aparece em 11 travessias; não fere, mas repete muito.
- Vãos de 450 a 660 dependem de um truque: **guardar o segundo pulo para depois do portal**. Sem ele o robô não achou jeito em 9 vãos; com ele, 50% a 60%. O jogo não ensina isso em lugar nenhum.

## Chefes (medido, 20 lutas cada)

| Chefe | Reação 0,30 s | 0,45 s | 0,60 s | Duração |
|---|---|---|---|---|
| Guardião | vence 19 (0,9 golpe) | vence 16 (1,8 golpe) | vence 1 | 15 a 22 s |
| Olho-Polvo | vence 3 (3,8 golpes) | 0 | 0 | 47 a 60 s |

- **Guardião é curto:** quem pegou a manha acaba em menos de 25 s. São 8 acertos, um tiro a cada 2,1 s.
- **Olho-Polvo:** o robô quase não se esquiva, então o número dele exagera a dificuldade. A diferença entre os dois chefes é real: o raio anda a 300, o tiro do Guardião a 165.
- Morrer devolve a vida inteira do chefe.

## Vida, dano e prêmios (lido no código)

- Tudo tira 1 de 4 corações. Entrar em sala nova enche os corações. Não há cura no meio da sala.
- Magia: 30 de dano, uma a cada 0,27 s. Morcego e olhinho caem em 1 tiro; goblin e caveira sem escudo, em 2 (meio segundo). São figurantes.
- **Baú e segredo não dão nada:** só o aviso e a contagem no resultado. O segundo par de portais vem da sala, não das gemas.
- Então nenhum desvio vale o risco hoje, a não ser pela contagem. D1 custa 53% por tentativa e o prêmio é igual ao baú da 1.2, que está no caminho.

## Ajustes propostos (nenhum aplicado)

1. **5.5, último lago:** subir o teto 12 px (parede `[1920, 24, 500, 150]` para `[1920, 24, 500, 138]`). Medido: primeiras vezes ficam em 22%, treinado vai de 27% para 61%. Continua difícil, mas treinar passa a valer. Encurtar o lago para 380 ou 340 não mudou nada: o aperto é o teto.
2. **2.7, espinhos sob o teto:** de 330 para 315 (`[1060, 1375]`). Medido: 25% / 39% vira 35% / 51%. Com 300 iria a 50% / 77%, fácil demais.
3. **Guardião:** de 8 para 10 acertos, com as viradas de fase em 7 e 3 de vida.
4. **3.5:** apagar o poleiro ou aceitar como aquecimento da 3.5B. Decisão do Ireno.
5. **Dica depois de 2 quedas** em 2.5, 4.5 e 4.6: "Guarde o segundo pulo para depois do portal". Usa o campo `dica`, que já existe.
6. **Baú com prêmio de verdade.** É preciso o Ireno decidir qual. A regra antiga diz: a cada 5 gemas, uma habilidade.

Itens 1 e 2 foram medidos numa cópia do jogo. O item 3 é conta, não foi medido.
