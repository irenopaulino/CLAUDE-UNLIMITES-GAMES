# Fase 1 · O Calabouço — level design

> Plano de 2026-12-23, em papel. Ainda não está no jogo e ninguém jogou.
> Tempos e mortes são estimativas até o teste com gente.
> Mapas: `planejamento/fase-1/mapa-1.png` a `mapa-7.png`. Dados e conferência
> das medidas: `planejamento/fase-1/salas.py`.

## 1. Meta

- Uma fase dura **45 minutos** para quem joga pela primeira vez: uns 30 de
  tempo limpo e uns 13 de mortes.
- Cinco fases dão **3h45** só no caminho principal. Baús escondidos e rank
  vêm por cima. O jogo não pode acabar em duas horas.
- Speedrun não conta. Mede-se com 3 a 5 pessoas que nunca jogaram.

## 2. O que o mago alcança (medido com os números do jogo)

| Movimento | Alcance |
|---|---|
| Pulo | 122 px de largura, 67 de altura |
| Pulo duplo | 212 de largura, 103 de altura |
| Portal | 265 a partir do mago |
| Queda que machuca inimigo | mais de 69 px |
| Queda que mata goblin | uns 143 px |

Todo fosso cai numa destas medidas, para o jogador ler de longe:

| Fosso | Resposta |
|---|---|
| até 100 | pulo |
| 160 a 170 | pulo duplo |
| 210 a 240 | portal |
| 320 | pulo e portal no ar |
| 480 a 500 | apoio no meio, ou dois pares no ar |

## 3. Problemas encontrados no jogo de hoje

1. **O Guardião morre em 1,5 segundo** só com magia direta (testado).
2. **O goblin morre em meio segundo** (testado). Sozinho não é desafio.
3. **Emendar portais no ar cruza mais de 400 px** (testado) e pula a sala.
4. **Portal atravessa qualquer parede.** Sem bloqueio, não existe labirinto.
5. **Vida de 100 com dano de 8** aceita uns 12 golpes. Quase ninguém morre.

## 4. Regras novas

1. **Runa acesa corta o portal.** Se a linha entre azul e laranja cruza runa
   acesa, a linha fica vermelha e o portal não abre. Runa apagada deixa
   passar. Grade fechada também é de runa.
2. **Um par de portais por salto.** Recarrega ao pisar no chão. O segundo par
   no ar é a habilidade ganha depois do Guardião.
3. **Vida em 4 corações.** Golpe ou armadilha tira 1. Armadilha e fosso
   devolvem o mago ao último chão firme.
4. **Inimigo com escudo tranca a saída.** Não dá para passar correndo.
5. **Morreu, voltou na hora**, na entrada da sala ou no meio das longas.
   A espera depois da morte não passa de 2 segundos.

## 5. Como cada ideia é ensinada

Quatro passos, a estrutura usada nos Mario 3D: aparece segura, complica,
surpreende, vira prova. Nada de texto explicando o que a sala pode mostrar.

| Ideia | Segura | Complica | Surpreende | Prova |
|---|---|---|---|---|
| Atravessar | 1.1 | 1.2, 1.3 | 2.5 no ar | 2.6 |
| Runa | 1.1 | 1.2, 2.2 | 2.4 três alturas | 2.6 pisca |
| Caixa | 3.1 | 3.2 | 3.5 vira escudo | 3.6 |
| Derrubar | 2.2 no fosso | 3.3 | 3.4 caixa na cabeça | 3.6 |
| Devolver tiro | 3.7 | Guardião, 4.1 | 4.3 um acerta o outro | 4.5 |
| Alavanca | 3.7 | 4.2 | 4.5 pela fresta | 5.6 |
| Dois pares no ar | 5.1 | 5.4 | 5.5 com a caixa | 5.6 |

## 6. Inimigos

Inimigo solto só incomoda. O desafio é onde ele está e o que tem em volta.

| Inimigo | Entra | Papel | Como cai |
|---|---|---|---|
| Caveira | 1.1 | Trava o caminho | Magia; com escudo, tiro devolvido ou caixa |
| Goblin | 2.2 | Empurra para o fosso | Magia, fosso, queda |
| Aranha | 2.3 | Tapa o arco do pulo | Magia |
| Morcego | 2.4 | Persegue quem hesita no ar | Magia |
| Cultista | 3.4 | Atira de longe | Tiro devolvido ou caixa |
| Cão infernal | 5.3 | Rápido, não dá tempo de pensar | Lava, pelo portal |

No máximo **um inimigo novo por sala** e **três ativos na tela**. A sala que
estreia inimigo não estreia armadilha.

## 7. Armadilhas

Toda armadilha avisa antes e tem ritmo fixo, para o erro ser do jogador.

| Armadilha | Entra | Aviso | Ritmo |
|---|---|---|---|
| Fosso | 1.3 | Borda clara | — |
| Espinho | 1.3 | Sempre visível | — |
| Runa que pisca | 2.6 | Treme antes de acender | 2 s acesa, 2 s apagada |
| Dardo | 3.5 | Boca brilha 0,4 s | a cada 2,2 s |
| Fogo | 4.4 | Fagulha 0,5 s | 1,6 s apagado, 1,4 s aceso |
| Lava | 5.2 | Brilho e bolha | — |
| Lava que sobe | 5.4 | Tremor | devagar, sempre igual |

## 8. As 29 salas

| Sala | O que ela pergunta | Limpo | Mortes |
|---|---|---|---|
| **1.1 O selo racha** | Como sair de uma cela sem porta? | 45 s | 0 |
| **1.2 Por cima da runa** | A linha corta a runa. E se eu pular antes? | 60 s | 0 |
| **1.3 Largo demais** | Este fosso o pulo não alcança. E agora? | 75 s | 1 |
| **2.1 Curto, médio, longo** | Qual movimento para cada fosso? | 45 s | 0 |
| **2.2 Por baixo e por cima** | Por onde a linha passa? | 55 s | 1 |
| **2.3 Aranhas no fosso** | Pular agora ou limpar o caminho? | 60 s | 1 |
| **2.4 Ache a runa apagada** | Em que altura está a brecha? | 60 s | 1 |
| **2.5 Portal no ar** | E se eu abrir o portal durante o pulo? | 70 s | 2 |
| **2.6 Prova: a ronda** | Consigo tudo isso com guarda e runa piscando? | 70 s | 2 |
| **3.1 A caixa atravessa** | E se não for eu a atravessar? | 50 s | 0 |
| **3.2 A caixa no fosso** | Levo a caixa ou vou primeiro? | 60 s | 1 |
| **3.3 Que tombo** | A magia não fere. O que fere? | 60 s | 1 |
| **3.4 Caixa na cabeça** | O que mais posso derrubar? | 65 s | 1 |
| **3.5 A caixa é escudo** | Como avanço contra os dardos? | 65 s | 1 |
| **3.6 Prova: dois botões** | Em que ordem uso as caixas? | 80 s | 2 |
| **3.7 Devolva o dardo** | A armadilha pode trabalhar para mim? | 50 s | 0 |
| **O Guardião** | Só o tiro dele fere ele. Como? | 110 s | 3 |
| **4.1 Laranja atrás dele** | De que lado o tiro precisa sair? | 60 s | 1 |
| **4.2 Magia pela fresta** | Alcanço o que não posso tocar? | 65 s | 1 |
| **4.3 Fogo cruzado** | Consigo fazer um acertar o outro? | 65 s | 2 |
| **4.4 Corredor de dardos** | Qual é o ritmo? | 65 s | 2 |
| **4.5 Prova: o posto** | Guarda, fresta e fosso, em sequência | 85 s | 2 |
| **5.1 Dois pares no ar** | Até onde vai o poder novo? | 55 s | 1 |
| **5.2 O fogo respira** | Corro ou espero? | 55 s | 1 |
| **5.3 Cão na lava** | Ele é mais rápido. Onde abro o azul? | 60 s | 1 |
| **5.4 A lava sobe** | Decido o próximo salto sob pressão? | 60 s | 2 |
| **5.5 A caixa boia** | E se eu fizer o meu próprio chão? | 70 s | 1 |
| **5.6 Prova: a fornalha** | Tudo junto, até a porta do chefe | 100 s | 3 |
| **O Olho-Polvo** | Devolvo o raio com ele sumindo? | 150 s | 4 |
| **Total** | | **32,8 min** | **38** |

Cada morte custa uns 20 segundos, o que leva o total a **45,5 minutos**.

## 9. Ritmo da fase

A dificuldade sobe em dente de serra: a prova no fim de cada lugar aperta, e a
primeira sala do lugar seguinte alivia, sem perigo ou quase.

- **Mais calmas:** 2.1, 3.1, 3.7 (respiro antes do Guardião, e já ensina o
  que ele cobra), 5.1.
- **Picos:** 2.6, 3.6, Guardião, 4.5, 5.6, Olho-Polvo.
- **Pausa boa no celular:** cada lugar leva de 3 a 10 minutos. O jogo salva a
  cada sala.

## 10. Chefes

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

## 11. Gemas e segredos

Só baú e chefe dão gema. A trilha de gemas da versão de hoje sai.

| De onde | Gemas |
|---|---|
| Baús do caminho 1.2, 2.6 e 3.6 | 3 |
| Guardião | 2 → **5: abre a habilidade** |
| Baús 4.5 e 5.6 (este vale 2) | 3 |
| Olho-Polvo | 2 → **10: abre outra na Fase 2** |
| Segredos 1.3, 2.4, 3.3, 4.4 e 5.3 | 5, fora da conta do caminho |

A habilidade do meio da fase precisa estar garantida, porque a Fornalha
depende dela. Por isso as 5 primeiras gemas ficam no caminho.

## 12. Como saber se deu certo

O jogo grava, por sala: tempo limpo, tempo real, mortes e onde morreu.

| Sinal | Ajuste |
|---|---|
| Menos da metade do tempo previsto | Falta desafio |
| Mais que o dobro | Confusa: mostrar melhor a pergunta |
| Mais de 5 mortes numa sala | Aliviar ou pôr checkpoint |
| 2 pessoas erram igual no mesmo ponto | A sala explica mal, não é culpa delas |
| Alguém passa sem usar a ideia da sala | Fechar o atalho, ou assumir como truque |

O modo Assist (portal de 1,2 ou 1,6 s) continua igual e não muda o rank.

## 13. Molde das outras fases

Mesma conta: umas 29 salas, 5 lugares, chefe no meio e no fim, 4 ou 5 ideias.
Cada fase reaproveita tudo o que o jogador sabe e traz de 2 a 3 ideias novas.
Tema e lugares das fases 2 a 5: o Ireno define.

## 14. O que precisa ser construído

- **Já está no Godot:** pulo duplo, portais, escudos, goblin, morcego,
  cultista, Guardião (a refazer) e modo Assist.
- **Existe no HTML, falta portar:** caixa, botão, alavanca, grade, espinho,
  dardo, fogo, lava, aranha, caveira, cão, Olho.
- **Novo:** runa que corta a linha, runa que pisca, recarga no chão, corações,
  lava que sobe, caixa que boia, gravação por sala, cronômetro.

Ordem: regras da seção 4 e salas 1.1 a 2.6 em blocos, teste, depois o resto em
blocos, teste com gente de fora, e só então a arte de cada lugar.

## Referências

- Estrutura em quatro passos: https://mcvuk.com/business-news/publishing/video-nintendos-level-design-secrets-in-four-steps/
- Ensinar uma ideia por vez e testar cedo (Portal): https://gamedeveloper.com/design/analysis-of-game-concepts-and-player-learning-in-portal
  e https://gmtk.substack.com/p/valves-secret-weapon
- Cada sala como uma pequena história (Celeste): https://gdcvault.com/play/1024307/Level-Design-Workshop-Designing-Celeste
