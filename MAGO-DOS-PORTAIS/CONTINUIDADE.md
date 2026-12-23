# MAGO DOS PORTAIS — CONTINUIDADE / MINI GDD

> Documento de contexto para quem for continuar o jogo (Claude, Bambu ou o
> próprio Ireno). Resume o que o jogo é, a lore, as regras já decididas e
> onde cada coisa está. **Decisão do Ireno vale mais que este documento**:
> se ele mandar diferente no chat, é o que ele mandou. Última atualização:
> 2026-12-23.

## 1. O jogo em uma frase

Ação-plataforma em pixel art: um mago antigo escapa do calabouço onde foi
preso por magia e atravessa o castelo do feiticeiro usurpador abrindo
**dois portais temporários** — para passar, atirar através deles, fazer
inimigos caírem de alto, devolver tiros e virar o jogo contra quem o
prendeu.

- **Plataformas:** PC e Mobile, preparado para console (gamepad, UI
  navegável, sem dependência só de mouse/teclado). Preparado ≠ publicado:
  console exige templates/licenças das fabricantes ou parceiro de porting.
- **Engine:** Godot 4.4+ (GL Compatibility), viewport nativo 480×270,
  nearest-neighbor.
- **Repositório:** `irenopaulino/CLAUDE-UNLIMITES-GAMES`
- **Branch:** `feature/mago-dos-portais` (PR #1 aberto, **sem merge** —
  merge é decisão do Ireno)
- **Pasta do jogo:** `MAGO-DOS-PORTAIS/`

## 2. Lore (provisória e mutável — criada pelo Ireno em 2026-12-22)

Nada aqui é canon fechado; foi criada só para não começar no escuro.

Havia um reino com um **rei bom e justo** e um **mago muito poderoso**:
antigo, sábio, de índole boa, conselheiro dos reis e mantenedor da paz.
A autoridade informal dele era talvez maior que a do próprio rei, e o povo
o respeitava muito — se quisesse, poderia liderar uma rebelião.

O conselheiro do rei, um **feiticeiro**, fez um pacto com as forças das
trevas, matou o rei com magia negra, tomou o lugar dele e implantou uma
tirania. Mas o oráculo profetizou que o usurpador seria **morto pelas
mãos de um mago**. Então o feiticeiro mandou prender o mago no calabouço
— não o matou porque **não consegue**: o mago é poderoso demais e só pode
ser preso através de magia. Preso, ele não atrapalha a tirania nem lidera
o povo.

Um dia o mago escapa. O jogo é essa fuga e a ida atrás do feiticeiro para
matá-lo, cumprindo a profecia.

**Estrutura ainda em aberto** (decidir depois do calabouço, que é a
primeira fase em qualquer caminho):

- **Metroidvania:** mapa inteiro para explorar até a batalha final; ou
- **Side-scrolling por fases** subindo o castelo: calabouço → sala de
  ceia → corredores dos aposentos → torres → topo, boss final contra o
  feiticeiro. Risco apontado pelo Ireno: só castelo pode ficar monótono.
- Recomendação registrada (sem aprovação): híbrido, castelo como espinha
  e uma fase curta na vila no meio.

## 3. Pilares de design

1. **Um gesto, tudo acontece.** Um arrasto cria o par de portais. Sem
   menu de cor, sem modo, sem botão extra para a mecânica central.
2. **O portal é rápido e some.** Dura 0,8s por padrão: abrir e usar na
   hora. Não é uma porta permanente, é um truque.
3. **Desafio tem que exigir portal.** Sala que dá para resolver só na
   magia, sem portal, é inútil e deve ser refeita.
4. **Aprender jogando.** Objetivo ensinado na cena, com guia visual e
   movimento natural — não com texto longo. Simples de pegar, difícil de
   dominar.
5. **Mobile é a prova de fogo.** Poucos botões, gesto intuitivo, sem
   inércia nem lentidão. Se funciona no celular, funciona no resto.
6. **Arte é ~60% do jogo.** Um estilo coerente em tudo (ver §8).

## 4. Mecânica central

### Portais

- Um arrasto cria o par: **azul** onde o arrasto começa, **laranja** onde
  solta. Nascem onde o dedo/mouse toca, com prévia fantasma, linha ligando
  e alcance limitado; dentro de parede, são empurrados para o lugar
  válido mais próximo (nunca recusados — exceto pedra runada, §6).
- **Encostou, atravessou** — andando, parado, caindo ou abrindo o portal
  embaixo de si. Vale para jogador, inimigos, projéteis dos dois lados,
  corações e caixa.
- **Sem direção própria, sem seta, sem contador.** Quem atravessa
  continua o movimento com que entrou; quem entra parado sai parado.
  **Saída com o mínimo de empurrão possível** (regra corrigida pelo
  Ireno: nada de "pulinho" na saída). Embalo de queda é mantido.
- Duração padrão **0,8s**, recarga zero. **Assist** na pausa permite
  1,2s/1,6s, salvo no aparelho e **sem punir rank**.
- Pegar um portal aberto e arrastar só ele reposiciona e renova o tempo.
  Voltar ao ponto de partida cancela. Toque duplo (ou R) fecha.
- Arrastar desacelera o jogo para mirar com calma (o dedo é impreciso;
  o jogo compensa, não o jogador).
- O **Guardião é pesado demais para atravessar** — mas os tiros dele
  atravessam, e dá para devolver.

### Magia

- **Mira automática** no inimigo visível mais próximo (prioriza o da
  frente), **só com linha de visão**, alcance limitado (~340px); o tiro
  morre na parede. Sem mana, cooldown curto.
- Se o alvo está atrás de parede e os portais estão abertos, a mira vai
  para o portal azul: a magia sai pelo laranja. É assim que se atira
  "através".
- **Escudo arcano:** guardiões de sala são imunes à magia direta. Só caem
  por magia pelo portal, projétil devolvido ou queda — conforme a sala.
  Na luta direta com o Guardião final, magia vale.

### Verbos do portal (o que o jogo ensina, um por sala)

Atravessar · usar embalo · atirar através · devolver o tiro · derrubar
inimigo de alto · virar/resgatar · combinar tudo. Depois entram os
objetos novos (§6). O combo premia **encadear verbos diferentes** mais
que repetir o mesmo, com texto flutuante nomeando o truque.

### Controles

- **Mobile:** analógico virtual embaixo à esquerda (só andar,
  proporcional, sem inércia); **PULAR** maior no canto inferior direito;
  **MAGIA** acima/à esquerda em diagonal; pausa pequena no canto superior
  esquerdo. Arrastar na tela cria os portais. O HTML de teste gira e
  preenche a tela sozinho com o celular em pé, com toque remapeado —
  nunca mandar o jogador girar o celular.
- **PC:** A/D ou setas; Espaço/W pular; arrastar com o mouse cria os
  portais; F ou clique direito magia; R fecha portais; P/Esc pausa;
  Enter começar/reiniciar.
- **Gamepad:** analógico/D-pad move, analógico direito mira, gatilhos
  abrem o par, X magia, A pula, B fecha, Start pausa. Menus navegáveis
  por foco. (Implementado, sem teste em controle real ainda.)

### Câmera, morte e rank

- Câmera de sidescroller: zona morta central, lookahead suave na direção
  do movimento, vertical calma, corte seco ao atravessar portal/renascer,
  limitada à largura da sala; no chefão, enquadra mago e Guardião.
- **Respawn instantâneo** no checkpoint, vida cheia, invencibilidade
  breve. Na 3ª morte na sala, dica específica; da 5ª, botão de pular a
  sala (sem rank), com seletor de salas na pausa.
- **Rank S/A/B/C por sala**: tempo/meta, mortes, gemas, combo máximo e o
  que faltou para o rank acima. Melhor rank salvo.
- Inimigos acordam a ~300px, param na borda de fossos e, se caírem,
  voltam no chão onde nasceram — nunca caindo do céu. Sem morte barata:
  objetivo visível no spawn, respiro com coração/checkpoint entre os dois
  tempos de cada sala (uso seguro → respiro → teste de verdade), trilha
  de gemas guiando o caminho/arco.

## 5. Estrutura atual — o que está onde

### Na Godot (nesta branch)

Tutorial + **8 salas** da torre de castelo (atravessar, embalo, atirar
através, devolver tiro, derrubar, virar e resgatar, tudo junto e o
Guardião), com escudo arcano, Assist, rank, combo por verbos, dica/pular
e respawn. Arquitetura modular (ver §9).

### Só no HTML de teste (ainda não portado)

- Salas de objetos novos, na numeração do HTML: **8 A Caixa, 9 O
  Interruptor, 10 Pedra que Recusa**, Guardião como sala 11. (Atenção: a
  numeração do HTML e a da Godot divergem a partir daqui.)
- **Sala 12 · O Olho Gigante** (boss de área, §7).
- **Fase 1 · O Calabouço** — `fase-1-calabouco.html` nesta pasta, com
  contexto em `FASE-1-CALABOUCO.md`. É a **primeira fase inteira** do
  jogo (a fuga), não uma sala no fim. Aguarda o veredito do Ireno jogando
  a versão refeita e conferida com screenshot (2026-12-22).
- Música de suspense atual (§8).

### Fase 1 · O Calabouço (especificação do Ireno)

Fase longa de fuga no estilo já trabalhado: cela sem porta (escapa pelo
portal), corredores, armadilhas de **fogo, espinhos, lava e dardos**,
fossos, puzzles de caixa no botão e alavanca atrás de pedra runada (só
pelo portal), **baús de gemas**, inimigos para matar e saída. Estética de
masmorra: parede de pedra escura, tochas, correntes, teias, rachaduras,
poeira, caveiras, portas/janelas de cela e candelabros no parallax —
**props espaçados e variados, nada repetido em grade** (parede com tocha
repetida a cada tela foi rejeitada: vira papel de parede). Nada de filtro
escuro sobre a fase da torre, nada de imagem estática colocada atrás do
jogo: cenário construído peça por peça, jogável.

## 6. Objetos novos (HTML, aguardando validação/porte)

- **Caixa arcana:** atravessa portal, tem gravidade, pode ser empurrada,
  serve de degrau e de peso; caindo de alto em inimigo, causa dano alto.
  Se cair no fosso ou ficar presa longe, volta para casa — exceto se
  estiver segurando um botão.
- **Botão de pressão:** abre a grade enquanto caixa ou jogador estiver
  em cima.
- **Interruptor/alavanca:** só magia que passou pelo portal acerta (tiro
  inimigo devolvido também aciona).
- **Pedra runada que recusa portal:** prévia apagada com X/"RECUSA";
  soltar não coloca. Vale também arrastando portal existente. É a
  restrição que obriga a pensar onde o portal *não* pode ir.

## 7. Inimigos, bosses e gemas

**Regra de inimigos (Ireno, 2026-12-22):** mesmo padrão de características
de ataque e tamanhos entre mapas/fases, mudando só a skin (tipo Mario),
para o jogador não reaprender a cada mapa. Inimigo novo de verdade entra
aos poucos, conforme o jogo avança. Tamanho comum para inimigo comum —
bicho gigante lê como boss, seja qual for o stat.

- **Goblin:** rápido de chão, contato. **Morcego:** voador comum.
  **Cultista:** atira, recua. **Guardião:** chefão da torre, pesado
  demais para o portal.
- **Aranha:** inimigo comum, na escala dos outros (gigante parecia boss).
- **Guerreiro caveira:** guarda, um pouco maior que o goblin, atira e tem
  escudo (arquétipo do cultista com skin nova).
- **Cão infernal (Ember Hound):** inimigo comum rápido de chão, aprovado
  na cena; asset com licença comercial e crédito apreciado. Goblin/
  skeleton/orc do pacote PintSize e o pacote Debts in the Depths ficaram
  fora por estilo/escala; pacotes sem licença conhecida não entram.
- **Olho gigante voador roxo:** boss de área depois do Guardião. Padrão
  duro aprovado: vida 18, dois raios por aparição (três + teleporte falso
  abaixo da metade da vida), pupila só exposta enquanto carrega, magia
  direta tira 1, raio devolvido pelo portal tira 3 e interrompe.
- **Cerberus:** boss final (no lugar do cérebro cogitado antes). Nenhuma
  amostra desenhada foi aprovada como final — a base simples roxa da
  amostra 6 foi aprovada, o detalhamento da 7 foi rejeitado. **Não gerar
  por imagem** (cada frame sai diferente, sem consistência) e **não sair
  procurando asset** sem o Ireno mandar (gasta tempo/token dele).
- **Gemas:** baús e bosses dão gemas; **inimigo comum não dropa**. A cada
  ~5 gemas desbloqueia uma habilidade nova (quais, ainda não escolhido).
  Nas salas da torre, gemas também são bônus de pontos e guia de caminho.

## 8. Arte e áudio

### Arte — pixel art (leia antes de desenhar qualquer coisa)

Arte é ~60% do jogo para o Ireno. Esta é a parte que mais gerou rejeição
quando foi tratada como enfeite ou atalho; trate como sistema, com regra
e portão de aprovação, igual à mecânica.

#### O que é pixel art de verdade

Pixel art é desenho feito **pixel a pixel numa grade pequena**, onde cada
pixel é uma decisão: ele está ali porque forma a silhueta, separa um
material do outro ou cria um ponto de luz. Não é uma imagem grande
encolhida, nem um desenho vetorial com filtro, nem uma foto pixelizada.
Numa grade de ~20px de altura, não existe "detalhe pequeno": um pixel
errado é um olho torto, uma boca a mais, uma perna quebrada. Por isso
pixel art boa é **forma simples e limpa primeiro** — silhueta que se lê
de longe, blocos de cor (clusters) grandes e intencionais — e detalhe só
depois, dentro da forma aprovada, sem sujar.

Consequência prática: **desenho tecnicamente correto primeiro** (anatomia,
proporção, perspectiva e pose certos), **estilo coerente depois** (mesma
grade, paleta, contorno e sombra em tudo) e **animação só no fim**. Um
personagem bonito parado que quebra ao andar, ou um estilo lindo sobre um
desenho torto, é rejeitado do mesmo jeito.

#### Grade e escala deste jogo

- Resolução nativa **480×270**, nearest-neighbor, escala inteira sempre
  que possível. Pixel é quadrado, uniforme, sem anti-aliasing nos sprites
  e sem meio-pixel: nada de girar sprite, esticar fora da grade ou
  desenhar em coordenada fracionada.
- **Um tamanho de pixel em tudo** — personagem, inimigo, fundo, prop,
  HUD, fonte e efeito. Misturar tamanhos de pixel na mesma tela (mixels)
  é proibido e já foi cobrado várias vezes: lê como colagem de jogos
  diferentes. Escala diferente (ex.: sprite em 2x) só se o Ireno aprovar
  vendo na cena.
- Referência de escala atual: o mago vive numa grade de **20×21px**
  (chapéu, barba, manto, cajado); inimigos comuns ficam na mesma classe
  de tamanho dele, o guarda um passo acima, e só boss é grande. Portal
  limpo, oval concêntrico ~26×52, sem espiral/"S".
- Fonte também é arte: tamanho na escala do jogo, nunca fonte gigante
  destoando da grade.

#### Forma, cluster e contorno

- **Silhueta manda.** Antes de cor e detalhe, o personagem precisa ser
  reconhecível só pelo contorno preto: chapéu e barba do mago, orelhas do
  goblin, asas do morcego. Se a silhueta não lê, nenhum detalhe salva.
- **Cluster limpo:** cor entra em blocos de pixels vizinhos com intenção
  (uma dobra, um plano de luz, um material), não em pixels soltos
  espalhados (ruído), nem em degradê suave de dezenas de tons. Mancha
  aleatória e "textura" jogada por cima de forma limpa sujam o desenho —
  foi o que derrubou o detalhamento do Cerberus: a base simples aprovada
  piorou ao ganhar sombra/textura/brilho sem critério. Refinar é mexer
  **dentro da silhueta aprovada**, só nos pontos pedidos.
- **Contorno consistente:** mesmo tratamento em todos os sprites (neste
  jogo, contorno escuro de 1px na cor mais escura da paleta, não preto
  puro chapado em tudo). Contorno quebrado, borda branca de recorte ou
  resquício de fundo são defeito, não estilo.
- **Anatomia e perspectiva coerentes:** cabeça, tronco e membros em
  proporção e no mesmo ponto de vista (perfil 2D neste jogo). Sprite de
  frente deslizando de lado, cabeça ilegível ou perna rígida colada são
  rejeitados mesmo com a paleta certa.

#### Paleta

- **Paleta-mestra única e enxuta** para o jogo inteiro (a atual tem ~23
  cores nomeadas em `scripts/art/pixel_art.gd`: cada letra é uma cor,
  ex. `K` contorno, `H/h` chapéu roxo e seu brilho, `S` pele, `B/b`
  barba, `R/r` manto, `G` dourado, `C` ciano da gema/cajado). Cor nova
  entra na paleta-mestra, não solta num sprite só.
- Cada material tem **base + sombra + luz** no máximo, em degraus
  visíveis — volume por bloco de luz, não por degradê. Sombra é cor
  escolhida (mais escura e deslocada de matiz), não preto transparente
  por cima.
- Sprite desenhado por **índices/tons nomeados** (mapa de pixels em
  texto), para a paleta ser trocável depois (palette swap/skin) sem
  redesenhar. Dizer antes da produção se uma troca de cor é barata ou é
  redesenho — recolorir silhueta não é desenhar roupa com volume.
- Fundo usa a mesma paleta, em valor mais escuro/apagado que os
  personagens, para eles saltarem. Se o inimigo some no fundo, o fundo
  está errado, não o jogador.

#### Leitura e contraste (jogabilidade, não gosto)

- Jogador, inimigo, projétil, perigo (espinho, fogo, lava, fosso), chão
  pisável e saída precisam se distinguir **num relance**, em movimento,
  na tela do celular. Plataforma invisível/transparente, perigo da cor do
  fundo e personagem atrás de botão já foram entregues e rejeitados.
- Cor tem significado e se mantém: azul/laranja são os portais, ciano é
  gema/magia boa, vermelho/laranja quente é perigo e dano. Não reutilizar
  a cor do perigo como enfeite inofensivo.
- **Um estilo só por tela.** Nada de misturar sprite pintado, vetorial,
  foto recortada e pixel art nativa na mesma cena. Fundo em outro estilo
  que o personagem lê como colagem, mesmo se cada peça for bonita sozinha.

#### Fundo, parallax e cenário

- Fundo é pixel art na mesma grade e paleta, em camadas com parallax
  calmo: longe mais escuro e simples, perto com mais contraste, e o
  plano jogável (chão/plataforma) recortado exato na borda de colisão —
  o que se vê pisável é o que se pisa.
- **Prop colocado à mão, espaçado e variado.** Repetir o mesmo prop em
  grade (tocha, porta de cela e baú a cada tela) vira papel de parede e
  foi rejeitado com print. Cenário se constrói por trecho: cela, corredor,
  armadilha, puzzle, respiro, saída — cada trecho com cara própria.
- Não vale atalho: filtro escuro sobre a fase anterior, fundo de cor
  sólida, ou a imagem estática aprovada colada atrás do gameplay. A
  amostra parada é referência do que construir jogável, peça por peça.
- Arena da torre (definida pelo Ireno): torre de castelo toda de pedra,
  janelas grandes com montanhas, estrelas e **lua minguante (uma só)**,
  portões grandes de madeira/ferro, estandartes vermelhos, tochas, piso
  de lajes claras. Sem musgo verde. Calabouço: pedra escura, grade com
  cadeado, correntes, teias, rachaduras, poeira, caveiras, candelabros.

#### Animação

- Animação reaproveita as **mesmas partes** do sprite aprovado: idle,
  andar/correr, pular, atacar e tomar dano mantêm silhueta, paleta e
  proporções. Frame novo desenhado do zero a cada pose quebra a
  identidade — é por isso que **gerar sprite por imagem não serve como
  rota de produção**: cada frame sai diferente, sem grade, paleta nem
  anatomia consistentes. Imagem gerada bonita não é prova de asset
  jogável; só proponha rota de arte que entrega o personagem limpo,
  travado na paleta, animado e provado na cena.
- Movimento se lê no corpo inteiro: antecipação, ação e recuperação, com
  squash/stretch discreto dentro da grade. Pose aprovada não se remove
  ao corrigir outra coisa.
- Morte é estado terminal também na arte: animação, colisão, dano e IA
  param juntos; cadáver invisível que ainda machuca é bug.

#### O que NÃO é pixel art neste jogo (proibido como arte final)

- Vetorial/forma geométrica com filtro pixelado; imagem gerada
  pixelizada e "limpa" por cima; foto/Pinterest recortado; desenho por
  código/equação (círculos e retângulos empilhados fingindo personagem);
  asset pronto do `PIXEL-ART-FRAMEWORK`/FROG em outro projeto (framework
  é sistema e padrão técnico, a arte é nova, e o framework original fica
  intacto); referência do Ireno copiada como asset (referência é direção
  de estilo — personagem original, lançável comercialmente).

#### Asset externo e sprite que o Ireno traz

- Só quando ele traz ou escolhe. Antes de integrar: conferir **licença**
  no arquivo (e dizer na hora se não houver), crédito pedido, tamanho da
  célula × personagem desenhado dentro dela, animações presentes **e
  ausentes** (versão grátis pode ser seleção limitada da paga), pixel e
  paleta contra a cena, e ponto de vista (frente × perfil). Mostrar
  amostra **na cena, em escala nativa, do lado do mago**, e ele julga se
  pertence ao jogo antes de integrar.
- Sprite/template dele entra **inteiro e como veio**: sem cortar quadro,
  sem girar para fingir rolamento, sem reaproveitar animação de outro
  movimento chamando de função que falta. Se falta animação, dizer antes
  de construir — não depois que ele encontrar a função ausente.

#### Processo e portão de aprovação

1. **Pesquisar referência antes de desenhar** e extrair regra (grade,
   paleta, contorno, sombra, leitura), sem copiar terreno/personagem.
2. **Amostra parada primeiro** (idle ou fundo-chave) → aprovação do
   Ireno → só então animar, integrar ou produzir o conjunto. Amostra
   rejeitada se corrige cedo e barato; folha inteira rejeitada, não.
3. Se a referência está acima do que você desenha do zero, **dizer na
   hora do pedido, antes de construir**, nomeando o que faz e o que não
   faz, e oferecer as rotas reais (asset pronto, gerador, banco, asset
   trazido por ele) com custo, licença e coerência de cada uma. Nunca
   começar serviço pago sem aprovação.
4. **Olhar o próprio resultado antes de entregar**, lado a lado com a
   referência e com os sprites existentes, em screenshot do jogo rodando
   (abertura e trechos seguintes). Checklist mínimo: silhueta lê? mesmo
   pixel em tudo? paleta única? contorno íntegro, sem borda branca?
   anatomia/perspectiva certas? personagem/inimigo/perigo/chão se
   distinguem do fundo? prop repetido em grade? elemento duplicado (duas
   luas), plataforma sumida, personagem cortado ou atrás de botão? fonte
   na escala? Se qualquer item falha, corrige antes de mandar — estudo
   feito e screenshot tirado não substituem auditar item a item, nem
   autorizam chamar o resultado de profissional.

### Áudio

- **Som seco, sem eco** (sem reverb/delay). SFX com ataque/impacto de
  verdade, afinados na escala da trilha; suavizar demais fica "chato".
- Música atual (HTML): wizard misteriosa de suspense, 100 bpm nas salas
  e 116 no Guardião, Lá menor harmônica (Am–Am(maj7)–Fmaj7–E), melodia
  em pergunta-resposta, baixo pulsante, percussão marcada, arpejo,
  drone/pad e batida de coração no Guardião. Veredito do Ireno pendente.
- **Toda música já nasce com forma de parar de verdade:** bus próprio,
  `stopMusic`, pausa/mudo/vitória/esconder o app silenciam na hora, sem
  notas órfãs nem scheduler empilhado ao voltar de segundo plano. Esse
  bug já aconteceu duas vezes; não repetir.

## 9. Arquitetura (Godot)

Módulos por responsabilidade em `scripts/`: `core/` (game, **balance**
com todo o tuning, física, câmera), `rooms/` (salas como dados),
`portal/`, `player/`, `enemies/`, `combat/`, `objects/` (registro de
objetos), `ui/`, `input/`, `fx/`, `render/`, `art/`, `audio/`, `save/`,
`qa/`. Balanceamento central em `scripts/core/balance.gd`; o `README.md`
desta pasta explica como adicionar sala/inimigo/objeto. Arte como mapas
de pixels em texto gerados em runtime (o conector do GitHub só transporta
UTF-8, sem binários). QA embutido: `godot --headless --path . -- --qa-test`.

Limitações honestas: touch/gamepad sem teste em aparelho real;
exportações não geradas (faltam templates/SDK); console exige
licenças/templates das fabricantes ou parceiro de porting.

## 10. Como trabalhar com o Ireno (regras que já custaram caro)

- **O tema e a ideia vêm dele.** Não inventar tema, personagem ou
  história sem ele definir. Opções curtas podem destravar escolha, mas a
  ideia dele cabe por cima. Não mexer no jogo sem ele mandar; avançar por
  portões que ele aprova.
- **Só propor o que entrega inteiro.** Nada de amostra bonita como
  vitrine de um estilo que não foi provado em cena jogável, consistente e
  animado. Dizer o limite **antes** de construir, nunca depois da entrega
  rejeitada. Ao discutir capacidade, comparação técnica direta, com nomes
  e força.
- **Estudar antes de desenhar/projetar** quando ele pedir estudo — e o
  estudo termina em conclusão aplicável, não em garantia de qualidade.
- **Entrega de teste rápida e leve:** HTML executável no navegador, nome
  novo a cada versão (furar cache do celular), novidade visível logo no
  início, para **ele mesmo testar** — sem testes extensos antes da
  entrega (só checagem instantânea de sintaxe e screenshot para conferir
  a arte). Mas rápido não é versão de cinco segundos mudando uma linha:
  refazer fase/arte grande é **direito, sem pressa, e só mandar
  conferido**, com screenshot de prova.
- **Conteúdo novo aprovado entra no jogo existente**, no lugar pedido:
  fase é fase inteira, não sala no fim; inimigo novo não vira joguinho
  separado.
- **Corrigir só o ponto reclamado** e preservar o que já estava aprovado.
  Correção dada uma vez vale para todos os projetos e entregas seguintes;
  repetir o erro já corrigido é o que mais irrita.
- Sprite/template que ele traz entra **como é**: sem cortar quadro, sem
  inventar movimento, usando todos os movimentos que o arquivo realmente
  contém, cada um com suas funções e botões próprios. Asset externo só
  quando ele traz ou escolhe, com licença conferida, crédito como ele
  mandar e amostra na cena antes de integrar.
- Ele trabalha em rajadas curtas e diretas, em português informal,
  testando no celular. Responder no mesmo registro: direto, concreto, sem
  enrolação e sem se defender. Especificação longa dele é pedido literal,
  não inspiração vaga.

## 11. Estado e próximos passos (2026-12-23)

Aguardando o Ireno:

1. **Veredito jogando a Fase 1 do calabouço** refeita (`fase-1-calabouco.html`).
2. Validar objetos novos/salas 8–10 no HTML e aprovar o porte para a
   Godot (caixa, botão, interruptor, pedra que recusa + salas).
3. Testar o olho gigante (Sala 12) e o cão infernal no jogo.
4. Veredito da música de suspense atual.
5. Escolher as habilidades desbloqueadas a cada ~5 gemas.
6. Depois do calabouço: decidir a estrutura (metroidvania ×
   side-scrolling subindo o castelo × híbrido).
7. Revisão/merge do PR #1 (decisão dele, sem merge por conta própria).

Direção combinada para continuar a Fase 1: **não refazer o jogo do
zero** — manter mecânica, design e arte aprovada, e construir/corrigir a
Fase 1 direito dentro da Godot, na arquitetura modular existente, usando
o HTML como especificação jogável. Conferir com screenshot antes de
entregar.
