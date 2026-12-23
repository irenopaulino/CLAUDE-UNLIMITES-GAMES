# MAGO DOS PORTAIS — CONTINUIDADE / MINI GDD

> Contexto geral para quem for continuar o jogo não começar do zero.
> Não é especificação fechada: decisão do Ireno no chat vale mais que
> este documento. Última atualização: 2026-12-23.

## O jogo

Ação-plataforma em pixel art, na **Godot 4.4+**, para **PC e Mobile**
(preparado para console/gamepad). Um mago antigo escapa do calabouço
onde foi preso por magia e atravessa o castelo do feiticeiro usurpador
abrindo **dois portais temporários** — para passar, atirar através deles,
derrubar inimigos de alto, devolver tiros e virar o jogo contra quem o
prendeu. Coleta gemas pelo caminho; baús e bosses dão gemas (inimigo
comum não dropa) e a cada ~5 gemas desbloqueia uma habilidade nova,
ainda a escolher.

- Repositório: `irenopaulino/CLAUDE-UNLIMITES-GAMES`
- Branch: `feature/mago-dos-portais` (PR #1 aberto, sem merge)
- Pasta do jogo: `MAGO-DOS-PORTAIS/`

## Lore (provisória, mutável — criada pelo Ireno)

Havia um reino com um rei bom e justo e um mago muito poderoso: antigo,
sábio, de índole boa, conselheiro dos reis e mantenedor da paz, respeitado
pelo povo a ponto de poder liderar uma rebelião. O conselheiro do rei, um
feiticeiro, fez pacto com as forças das trevas, matou o rei com magia
negra, tomou o lugar dele e implantou uma tirania. O oráculo profetizou
que o usurpador seria morto pelas mãos de um mago, então o feiticeiro
prendeu o mago no calabouço — não o matou porque não consegue: ele é
poderoso demais e só pode ser preso através de magia.

Um dia o mago escapa. O jogo é essa fuga e a ida atrás do feiticeiro para
matá-lo. A estrutura ainda está em aberto — metroidvania de mapa inteiro
ou side-scrolling por fases subindo o castelo (calabouço → sala de ceia →
aposentos → torres → topo) — para decidir depois do calabouço, que é a
primeira fase em qualquer caminho.

## A ideia central

Um arrasto cria o par de portais (azul onde começa, laranja onde solta).
O portal dura pouco (0,8s): é abrir e usar na hora. Encostou, atravessou
— jogador, inimigo e projétil saem do outro lado continuando o movimento
com que entraram, sem empurrão extra. A magia mira sozinha, mas só no que
o mago enxerga; atrás de parede, só atirando pelo portal. A graça do jogo
é estressar essa mecânica até secar: atravessar, usar embalo, atirar
através, devolver o tiro, derrubar, resgatar, e objetos que interagem com
o portal (caixa que atravessa, botão de pressão, interruptor que só a
magia pelo portal acerta, pedra que recusa portal). Desafio bom é o que
**exige** portal; se dá para resolver só na magia, está errado.

Simples de pegar, principalmente no celular: poucos botões, gesto
intuitivo, aprender jogando.

## Onde o jogo está

- **Na Godot (nesta branch):** tutorial + 8 salas de desafio na torre de
  castelo, até o Guardião. Código modular em `scripts/` (salas como
  dados, balanceamento central em `scripts/core/balance.gd`); o
  `README.md` da pasta explica a estrutura.
- **Só em HTML de teste, ainda não portado:** as salas dos objetos novos,
  o olho gigante como boss de área, a música atual e a **Fase 1 · O
  Calabouço** (`fase-1-calabouco.html` nesta pasta, contexto em
  `FASE-1-CALABOUCO.md`) — a primeira fase inteira, a fuga da cela com
  armadilhas, puzzles, baús de gemas e inimigos, aguardando o veredito do
  Ireno jogando.
- **Inimigos:** goblin, morcego, cultista e o Guardião já existem; aranha
  comum, guerreiro caveira como guarda, morcegos e cão infernal entram no
  calabouço. A ideia é manter o mesmo padrão de tamanho e ataque entre
  fases, mudando só a skin, com inimigo novo entrando aos poucos. Boss de
  área: olho gigante voador roxo. Boss final: **Cerberus** (ainda sem
  versão aprovada).
- **Próximos passos:** veredito da Fase 1, portar o que está só no HTML
  para a Godot, escolher as habilidades das gemas e, depois do calabouço,
  decidir a estrutura do jogo. Direção combinada: não refazer do zero —
  manter o que já foi aprovado e construir a Fase 1 direito na Godot,
  usando o HTML como referência jogável.

## Pixel art

Arte é uns 60% do jogo, então vale explicar direito.

**O que é:** pixel art é desenho feito pixel a pixel numa grade pequena,
onde cada pixel é uma decisão — ele forma a silhueta, separa um material
do outro ou cria um ponto de luz. Não é imagem grande encolhida, nem
vetorial com filtro pixelado, nem foto pixelizada, nem forma geométrica
desenhada por código fingindo personagem. Numa grade pequena (o mago vive
em ~20×21px, numa tela nativa de 480×270), um pixel errado é um olho
torto ou uma perna quebrada. Por isso a ordem é: **desenho tecnicamente
correto primeiro** (anatomia, proporção, perspectiva), **estilo coerente
depois**, **animação só no fim**.

**Um estilo só, em tudo.** Personagem, inimigo, fundo, prop, HUD e fonte
usam o mesmo tamanho de pixel, a mesma paleta e o mesmo tratamento de
contorno e sombra. Misturar tamanhos de pixel (mixels) ou estilos na
mesma tela lê como colagem de jogos diferentes e é o erro mais cobrado
neste projeto. A paleta é única e enxuta (a atual tem ~23 cores nomeadas
em `scripts/art/pixel_art.gd`), com base, sombra e luz por material, em
degraus visíveis — volume por bloco de cor, não por degradê suave. Os
sprites são mapas de pixels por cor nomeada, então trocar a paleta/skin
depois não exige redesenhar.

**Forma limpa antes de detalhe.** A silhueta precisa ler de longe, só pelo
contorno: chapéu e barba do mago, orelhas do goblin, asas do morcego. A
cor entra em blocos intencionais (clusters), não em pixel solto e ruído.
Detalhe, sombra e textura entram dentro da forma aprovada, sem sujar —
detalhar por cima de uma base limpa até virar mancha já derrubou amostra
aprovada aqui.

**Leitura é jogabilidade.** Jogador, inimigo, tiro, perigo, chão pisável
e saída se distinguem num relance, em movimento, na tela do celular. O
fundo usa a mesma paleta em tom mais escuro/apagado para o personagem
saltar; se o inimigo some no fundo, o fundo está errado. Cor tem
significado fixo: azul/laranja são os portais, ciano é gema/magia,
vermelho quente é perigo.

**Cenário se constrói, não se cola.** Fundo na mesma grade e paleta, em
camadas, com o plano jogável recortado exato onde se pisa. Prop é
colocado à mão, espaçado e variado por trecho — repetir tocha/porta/baú
em grade vira papel de parede. Não vale filtro escuro sobre a fase
anterior nem imagem estática aprovada colocada atrás do jogo: a amostra
parada é a referência do que construir jogável, peça por peça. A torre é
castelo de pedra com janelas grandes (montanhas, estrelas, uma lua
minguante só), portões grandes, estandartes e tochas; o calabouço é pedra
escura, grade, corrente, teia, rachadura e caveira.

**Animação mantém a identidade.** Os frames reaproveitam as mesmas partes
do sprite aprovado, com a mesma silhueta e paleta. É por isso que gerar
sprite por imagem não funciona como produção: cada frame sai diferente,
sem grade nem consistência. Imagem bonita não é prova de asset jogável.

**Como a arte avança:** referência pesquisada antes de desenhar (direção
de estilo, nunca cópia — personagem original), amostra parada primeiro
para o Ireno aprovar, e só depois animar/integrar. Asset externo só
quando ele traz ou escolhe, com licença conferida e amostra na cena, em
escala nativa, do lado do mago, antes de integrar; sprite que ele traz
entra inteiro, como veio. Não usar asset pronto do framework/FROG neste
jogo — framework é sistema, a arte é nova. E antes de entregar, olhar o
próprio resultado em screenshot do jogo rodando: mesmo pixel em tudo,
paleta única, contorno íntegro, nada duplicado, sumido ou atrás de botão.

## Jeito de trabalhar

O tema e as decisões vêm do Ireno; não inventar tema nem mexer no jogo
sem ele mandar, e avançar pelos portões que ele aprova. Só propor o que
entrega inteiro, dizendo o limite antes de construir. Entrega de teste é
HTML leve, com nome novo a cada versão, para ele mesmo testar no celular
— mas refazer fase ou arte grande é com calma, conferido com screenshot
antes de mandar. Corrigir só o ponto reclamado, preservando o que já foi
aprovado.
