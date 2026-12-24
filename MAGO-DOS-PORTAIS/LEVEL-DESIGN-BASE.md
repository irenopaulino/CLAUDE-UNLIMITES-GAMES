# Base de level design

> Vale para todas as fases. A Fase 1 aplica isto em `FASE-1-LEVEL-DESIGN.md`.
> Estudo e testes de 2026-12-23. O que depende de gente jogando está marcado.

## 1. O que o estudo mostrou

As fontes foram lidas pelos resumos da busca; os sites não abriram daqui.
São relatos, críticas e poucos estudos: servem de direção, não de prova.

| O que afasta | Nossa regra |
|---|---|
| Dano dobrado até em armadilha e volta longa até o chefe (Silksong) [1][2] | Armadilha tira 1 de 4 corações. Volta em menos de 1 s, sem piscar, perto de onde errou |
| Morte que parece injusta, área de dano maior que o desenho [3] | Todo perigo avisa, e a área que fere é menor que o desenho |
| Refazer o puzzle resolvido por causa de um pulo errado [4] | O que foi resolvido fica resolvido. Puzzle e precisão ficam em trechos separados |
| Ficar perdido e voltar por corredor vazio [5][6] | Desvio aparece antes de dar para alcançar e volta por atalho |
| Salto brusco de dificuldade [7] | Uma novidade por sala; depois da prova vem alívio |
| Perseguição sem checkpoint e difícil de ler (Ori) [8] | Cada ilha da perseguição é checkpoint, sempre na mesma direção |
| Botão virtual impreciso [9] | Ímã no portal, folga no pulo. Sem câmera lenta (decisão do Ireno, 2026-12-24). Portal é sempre arrasto: começa na entrada, solta na saída (clique único foi testado e o Ireno recusou). O azul abre e fica exatamente onde o arrasto começou: o mago é que cai nele, o portal nunca vai atrás do mago (decisão do Ireno) |

| O que prende | Como usamos |
|---|---|
| Controle que perdoa sem o jogador notar (Celeste) [10] | Pulo atrasado e adiantado já existem; ímã no mago é novo |
| Sentir que ficou melhor e que escolheu o caminho [11] | Mesmo golpe, situação mais difícil; mais de uma solução é bem-vinda |
| Tentar de novo na hora (Super Meat Boy) [12] | Sem tela de morte |
| O "ah, entendi!" do puzzle, com poucas peças [13] | Só entra na sala o que serve para resolver. Dica só se pedir |
| Poder novo que abre lugar já visto [14] | Os dois pares no ar abrem o desvio D1, visto na 1.3 |

A maior perda de jogador de Celeste acontece nos três primeiros capítulos [15].
**O começo da Fase 1 é a parte que mais merece teste com gente.**

## 2. Os cinco tipos de desafio

| Tipo | O que testa | Erro que não pode acontecer |
|---|---|---|
| Puzzle | Entender | Exigir dedo rápido depois de entender |
| Ambiente | Ver que o cenário serve (candelabro, dardo, caixa que boia) | Objeto útil parecer enfeite |
| Precisão | Pulo e mira | Surpresa que só se aprende morrendo |
| Armadilha | Ler o ritmo | Ritmo aleatório |
| Combate | Usar portal como arma | Vencer só apertando MAGIA |

Exploração corre por fora: baú escondido e desvio opcional, sempre mais difícil
que o caminho.

## 3. Curva

- Cada ideia passa por quatro salas: **segura, complica, surpreende, prova**.
- A dificuldade sobe até a prova e alivia na sala seguinte.
- Nunca duas novidades na mesma sala. Nunca três salas seguidas do mesmo tipo
  sem trocar a ideia.
- O difícil de verdade é opcional. O caminho aceita quem é mediano.

## 4. Régua de medidas

Alcance máximo medido, de beira a beira:

| Movimento | Máximo |
|---|---|
| Pulo duplo | 240 px |
| Parede ou plataforma, só pulando | 100 px de altura |
| Um par aberto do chão | 400 px |
| Um par aberto no ar | 520 px |
| Dois pares no ar | 800 px |
| Um par em túnel de 58 px de altura | 460 px |

Acerto por tentativa de um robô que erra como gente (novato / médio / treinado):

| Vão | Largura | Acerto |
|---|---|---|
| Aberto, um par | 400 | 86 / 97 / 100% |
| | 460 | 64 / 85 / 100% |
| | 480 | 53 / 37 / 84% |
| Túnel, um par | 320 | 63 / 92 / 99% |
| | 360 | 25 / 72 / 53% |
| Dois pares | 600 | 86 / 99 / 100% |
| | 680 | 59 / 82 / 98% |
| | 700 | 47 / 48 / 99% |

Perto do limite o robô acha poucas manobras e os números balançam: leia como
faixa, não como valor exato. O tamanho do erro humano é **hipótese nossa**, a
corrigir com o teste. A ordem entre as larguras é o que importa.

| Uso | Acerto do médio |
|---|---|
| Sala que ensina | 95% ou mais |
| Sala comum | 85 a 95% |
| Prova | 70 a 85% |
| Desvio opcional | 50 a 70% |

**A descoberta principal:** até uns 400 px, o portal deixa qualquer fosso fácil.
Alargar um pouco não cria desafio. O que cria é teto baixo, vão perto do
limite, ritmo e pressão.

## 5. Regras que todo objeto segue

Volta da queda: a 40 px da beira, ignorando por 0,15 s o dedo já apertado.
O jogador vê onde vai pisar antes de decidir: a câmera mostra o outro lado do vão.
Câmera (`scripts/blocks/block_camera.gd`): mago no meio e 320 px de mundo para cada
lado, mais que o alcance do portal (265). Por isso ela não escolhe lado: virar, no
chão ou no ar, não a move. Desliza por mola, altura fixa, parada durante o arrasto.
No celular o jogo ocupa a tela toda.

1. Runa acesa e grade fechada cortam a linha do portal. Runa apagada, não.
2. Um par por salto; recarrega no chão. Dois, depois do Guardião.
3. Quatro corações. Fosso, espinho e lava devolvem ao último chão firme.
4. Inimigo com escudo tranca a saída.
5. Volta na hora, com o que já foi resolvido mantido.
6. Caixa perdida, ou presa atrás de grade fechada, volta ao lugar. Caindo ou
   morrendo, a que ficou boiando fora de alcance também volta.
7. Goblin que serve de peso volta ao lugar se morrer.
8. Fresta menor que o mago só deixa passar magia.
9. Botão "Refazer a sala" sempre à mão.
10. É um reino: nada de tecnologia. Tudo funciona por mecânica ou por magia
    (peças em `FASE-1-LEVEL-DESIGN.md`).

## 6. Como criar uma sala nova

1. Escreva **a pergunta** da sala em uma frase. Sem pergunta, não há sala.
2. Ponha os dados em `planejamento/simulador/salas.js`, com a `ideia` exigida.
3. `node testa.js 2.4` mostra se tem solução, se dá para passar sem a ideia e
   se alguma jogada trava a sala.
4. `node dificuldade.js 2.4` mostra o acerto de cada travessia. Compare com a
   seção 4.
5. `node roteiro.js 2.4` joga do começo ao fim. Sala com objeto precisa de um
   gabarito novo dentro do arquivo.
6. `node monta.js` atualiza `fase-1-blocos.html`; `node mapas.js`, os mapas.
7. `node exporta.js` leva para o Godot as salas dos lugares já montados; objeto
   novo (caixa, grade, lava) precisa antes entrar em `scripts/blocks/`.
8. Gente joga em blocos. Só depois entra a arte.

## 7. O que os testes não provam

- Se é divertido, bonito ou claro para quem nunca viu.
- Quanto tempo uma pessoa leva pensando.
- Combate: o robô de erro humano mede travessias, não luta.
- Travamento foi testado por amostra de jogadas, não por todas.

## Fontes

1. https://www.techradar.com/gaming/hollow-knight-silksong-has-barely-been-out-for-a-day-and-players-are-already-complaining-about-its-difficulty-level-i-feel-like-theyre-really-overusing-double-damage
2. https://gamerant.com/hollow-knight-silksong-boss-runback-hard/
3. https://vulgarknight.com/peppered-an-existential-platformer-review/
4. https://gamecritix.co.uk/halver-review/
5. https://www.resetera.com/threads/do-any-of-you-actually-enjoy-struggling-to-figure-out-where-to-go-in-metroidvanias.593628/page-2
6. https://www.nintendojo.com/features/editorials/the-backtracking-metroidvania-paradox
7. http://www.fdg2015.org/papers/fdg2015_paper_57.pdf
8. https://stuff.tv/review/ori-and-the-will-of-the-wisps-review
9. https://medium.com/@watsonwelch/the-making-of-terraria-mobile-part-2-touch-controls-706cbdc61d64
10. https://maddymakesgames.com/articles/celeste_and_forgiveness/
11. https://link.springer.com/content/pdf/10.1007%2Fs11031-006-9051-8.pdf
12. https://www.gamedeveloper.com/game-platforms/-i-super-meat-boy-i-s-mcmillen-explains-why-so-hard-
13. https://www.thepipettepen.com/enigmatology-the-art-of-puzzle-design/
14. https://dreamnoid.com/articles/how-to-create-your-own-metroidvania
15. https://completionist.me/steam/app/504230
