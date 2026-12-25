# MAGO DOS PORTAIS — CONTINUIDADE

> Contexto geral, curto, para continuar o jogo sem começar do zero.
> Decisão do Ireno no chat vale mais que este documento. 2026-12-23.

## O jogo

Ação-plataforma em pixel art, **Godot 4.4+**, PC e Mobile (preparado para
console/gamepad). Um mago antigo escapa do calabouço onde foi preso por
magia e atravessa o castelo do feiticeiro usurpador abrindo **dois
portais temporários**: para passar, atirar através deles, derrubar
inimigos, devolver tiros e usar objetos pelo portal (caixa, placa de peso,
interruptor, pedra que recusa portal). Coleta gemas de baús e bosses;
a cada ~5 gemas, uma habilidade nova (a escolher). Simples de pegar no
celular, aprender jogando. Desafio bom exige portal.

- Repositório: `irenopaulino/CLAUDE-UNLIMITES-GAMES`
- Branch: `feature/mago-dos-portais` (PR #1 aberto, sem merge)
- Pasta: `MAGO-DOS-PORTAIS/`

## Lore (provisória, mutável)

Reino com rei bom e justo e um mago antigo, sábio e poderoso, conselheiro
dos reis, mantenedor da paz e muito respeitado pelo povo. O conselheiro
feiticeiro fez pacto com as trevas, matou o rei com magia negra, tomou o
trono e implantou tirania. O oráculo profetizou que o usurpador morreria
pelas mãos de um mago, então ele prendeu o mago no calabouço — não mata
porque não consegue, só pode prender por magia. O mago escapa e vai atrás
do feiticeiro. Estrutura em aberto: metroidvania ou side-scrolling
subindo o castelo; decidir depois do calabouço, primeira fase em qualquer
caminho.

## Onde está

- **Godot, nesta branch:** tutorial + 8 salas na torre de castelo, até o
  Guardião. Código modular em `scripts/`; ver `README.md` da pasta.
  Já com o mago novo, pulo duplo, cena de morte e efeitos do HTML.
- **Só em HTML de teste:** salas dos objetos novos, olho gigante (boss de
  área) e a **Fase 1 · O Calabouço** (`fase-1-calabouco.html` nesta pasta)
  — a fuga inteira, aguardando veredito do Ireno.
- **Inimigos:** goblin, morcego, cultista, Guardião; no calabouço, aranha
  comum, guerreiro caveira guarda, morcegos e cão infernal. Mesmo padrão
  de tamanho/ataque entre fases, mudando a skin; inimigo novo aos poucos.
  Boss final: **Cérbero**, ainda sem versão aprovada.
- **Próximo:** veredito da Fase 1, portar o HTML para a Godot sem refazer
  do zero, escolher habilidades e estrutura.

## Level design

Meta do Ireno (2026-12-23): uns 45 minutos por fase contando as mortes, e o
jogo todo bem acima de 2h30. Base para todas as fases: `LEVEL-DESIGN-BASE.md`.
Fase 1, com 50 salas: `FASE-1-LEVEL-DESIGN.md`. A fase inteira está no Godot em
blocos (2026-12-24): menu "Fase 1 em blocos (teste)", código em `scripts/blocks/`.
As regras novas valem só ali; as salas antigas não mudaram. Também no navegador:
`fase-1-blocos.html`. Falta: o Ireno jogar da 3.1 em diante, testar com pessoas
e corrigir. Arte de cenário só depois das salas testadas.

Versão de celular: `bash planejamento/celular/monta.sh saida.html` gera um HTML
único (Android e iPhone) que abre onde o jogador parou. Fonte do navegador não tem
setas nem emoji: texto do jogo só com letras e números.
Tela cheia (V37): o botao e da pagina (`pagina.html`, `#tela`), nao do Godot, porque o navegador so aceita o
pedido vindo de um toque nela. Fica no canto oposto ao da pausa; no meio da jogada some quando ja esta cheia.
Ele confere se a tela cresceu mesmo: se o aparelho negar, pausa o jogo e ensina a abrir no Chrome. Para o aviso
ter o botao de copiar o link, monte com `LINK=<endereco do jogo>`. iPhone nao tem tela cheia para jogo de pagina.

Mudar sala: edite `salas.js`, rode `node planejamento/simulador/exporta.js` e
confira com `godot --headless --path . -s planejamento/simulador/confere_godot.gd`
(joga as soluções no jogo), `grava.js` + `joga_godot.gd` (repete os puzzles
inteiros no jogo) `bug_portal.gd` (saída do portal nunca dentro da pedra) e `bug_caixa.gd` (o mago nunca
vaza pela caixa). Caixa boiando segura o mago: encostou caindo,
fica em cima; andando, para na beira (`hold_on_raft` em `block_objects.gd`). `varredura.gd` procura bug novo
(`PARTE=regras` e `PARTE=jogo VEZ=0 VEZES=3 RODADAS=3`, uma VEZ por processo). Alavanca que mexe em algo fora da tela: a câmera vai mostrar e volta (`look` em `block_camera.gd`).
Na travessia da lava o pouso tem de caber na tela de onde se pula, com UM portal:
5.4B e 5.4C encurtaram por isso. A fresta da alavanca puxa a mira (`slit_near`).
`simulador/passa_54b.gd` joga a 5.4B por toques com erro de gente (ERRO=3: 68/80).
Pegar no ar (V31): fase 5, D1 e D5 dao TRES portais no ar; as outras, um. Subir pelo portal gasta a queda
(`_climb`), a camera corre atras dele mesmo com o dedo arrastando (`chase`) e o toque vale onde ele
apareceu ha 0,17 s (`SEEN`, `CATCH`). E para ser possivel com treino, nao facil: `simulador/pega_no_ar.gd`
mede 3 seguidas em 94% treinado, 46% medio, 0% iniciante. Nao afrouxar.
Vao novo ou mudado passa por `simulador/mao_de_gente.gd` (um polegar anda, o outro arrasta e pula, so mira no
que esta na tela): treinado tem de passar e medio nao pode dar perto de 0%. A lava da 5.5 volta 400 px atras.

Contorno dourado = da para usar (caixa, bau, alavanca, lacre, gancho, placa). Sai do
proprio desenho (`_rim` em `block_art.gd`) e apaga depois de usado. Cenario nunca usa.
Vermelho = machuca: contorno na seteira e na grelha, ponta no espinho, e nevoa fraca em volta do
inimigo (`_mist` em `block_art.gd`; sem contorno duro, pedido do usuario).
Roxo = runa que barra portal. A fase inteira usa a mesma parede, sem pilar de enfeite, e o
cenario so usa pedra fria: quem manda nisso e `salas/fonte/unidade.py`, que vem por ultimo.

Posicao do cenario: `compoe` em `unidade.py` divide a sala em modulos (tocha na divisa, um assunto
no meio). Mudou algo la? Rode `python3 auditoria.py` em `salas/fonte`: tem de sair "sem erro".
Pedra macica (teto baixo, degrau) tem miolo escuro e fiada so na borda, para nao parecer parede.
Passagens: entrada = porta fechada e apagada; saida = arco aberto com luz dourada, com grade de
ferro enquanto houver guarda de escudo (`_exit` em `block_render.gd`).

Impacto (sombra do mago, recuo, clarao, onda, poeira no ar) mora em `scripts/fx/juice.gd`.
So visual: nunca escreve em corpo, velocidade ou relogio, nada de camera lenta nem de parar
o jogo, e nada de esticar sprite (quebra o pixel 1:1).

## Pixel art

Arte é uns 60% do jogo. Pixel art é desenho feito pixel a pixel numa
grade pequena (tela nativa 480×270, mago em ~20×21px), onde cada pixel é
uma decisão de forma, material ou luz. Não é imagem encolhida, vetorial
com filtro, foto pixelizada nem forma desenhada por código. Ordem:
desenho tecnicamente correto primeiro, estilo coerente depois, animação
só no fim.

Um estilo só em tudo: mesmo tamanho de pixel, mesma paleta-mestra
(76 cores em 16 grupos, em `arte/paleta/`; cada grupo diz para que serve;
arte nova só usa cor de lá; base/sombra/luz por material, sem degradê), mesmo contorno — em personagem, fundo, prop, HUD
e fonte. Misturar pixel ou estilo na tela lê como colagem. Silhueta lê de
longe; cor entra em blocos limpos, detalhe dentro da forma aprovada sem
sujar. Fundo na mesma paleta, mais apagado, para personagem, inimigo,
perigo e chão se distinguirem num relance no celular. Cor com significado
fixo: azul/laranja = portais, ciano = gema/magia, vermelho quente =
perigo.

Cenário se constrói por trecho, prop à mão, espaçado e variado — nada de
repetir em grade, filtro sobre fase anterior ou imagem estática atrás do
jogo. Torre: pedra, janelas grandes, montanhas, estrelas, uma lua
minguante, portões, estandartes, tochas. Calabouço: pedra escura, grade,
corrente, teia, rachadura, caveira.

Tela 1 da Fase 1 (cela do mago + sala do guarda) aprovada pelo Ireno em
`arte/cenario/fase-1/tela-1/`: `sem-luz.png` (só cores da paleta),
`com-luz.png` (alvo da luz, sem personagens), `previa.png` (imagem
aprovada) e `pecas/` (móveis e objetos separados). Ainda não está no jogo.
Luz se faz por cima de tudo, objetos e personagens juntos: ambiente
escuro, enfraquece aos poucos, com sombra na parede e no chão; fogo é
laranja, lua é azul. Nunca mancha de cor chapada pintada atrás dos
objetos. A luz pode criar tons fora da paleta; o desenho, não.

Portais (aprovados pelo Ireno em 2026-12-23, já no jogo): oval estreito de
ponta redonda, anel fino de 2 px e céu roxo com estrelas no meio, igual
nos dois. Sem fogo, sem espiral, sem garras. Abrem de um ponto de luz e
fecham numa fenda. Fonte em `arte/portal/fonte/portal.py`, que gera
`scripts/art/portal_art.gd`.

Animação reaproveita as partes do sprite aprovado; gerar por imagem não
serve, cada frame sai diferente. Arte avança por amostra parada aprovada
pelo Ireno antes de animar/integrar. Referência é direção, não cópia;
asset externo só o que ele traz/escolhe, com licença conferida e amostra
na cena em escala nativa; nada de asset pronto do framework/FROG. Antes
de entregar, olhar screenshot do jogo rodando e auditar: mesmo pixel,
paleta única, contorno íntegro, nada duplicado, sumido ou atrás de botão.

## Jeito de trabalhar

Tema e decisões vêm do Ireno; não mexer sem ele mandar. É um reino: nada de
tecnologia (botão, lâmpada, tela); tudo funciona por mecânica ou por magia. Só propor o que
entrega inteiro, limite dito antes. Teste em HTML leve com nome novo para
ele jogar no celular; refazer fase/arte é com calma, conferido antes de
mandar. Corrigir só o ponto reclamado, preservando o aprovado.

Chefe da fase (V33, sala O): o Olho-Polvo grande arromba a parede. Entrada, laser, queda e parede aberta para
a noite em `scripts/blocks/block_boss.gd`; pecas em `arte/inimigos/chefe/`, geradas por
`arte/inimigos/olho-polvo/chefe.py` (desenho aprovado pelo Ireno: nao redesenhar). Ele nao anda. A mira segue,
TRAVA 0,55 s e o raio sai: portal azul no caminho do raio e laranja do outro lado da cabeca devolve (6 acertos).
Correr na trava ou por o portal como escudo tambem salva. Depois de 2 acertos o raio varre; nos 2 ultimos, sao
dois seguidos. Pular adianta a entrada. Antes disso o olho espia por janelas da fase (`WINDOWS`).
`simulador/luta_chefe.gd` joga a luta por toques com reacao e erro de gente: treinada e comum vencem, lenta nao.

Abertura (V36): o jogo abre no menu, com a cela atras (`backdrop` em `block_rooms.gd`). JOGAR DO COMECO vai para a
1.1; CONTINUAR volta para onde parou. So a fase do calabouco: a torre de 8 salas saiu do menu (pedido do Ireno), o codigo
dela continua para o `--qa-test`. A cama da 1.1 guarda a cor, de proposito.
