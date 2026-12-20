# Paleta-mestra — Samurai do Futuro

Paleta unica de **128 cores**, derivada da amostra aprovada pelo
Ireno e das referencias dele. **Todo** asset do jogo — heroi,
inimigos, cenario, props, HUD e efeitos — usa somente estas
cores. Nenhuma cor fora da paleta. Junto com a grade unica de
pixel (1px de arte = 1px no viewport 480x270), e a garantia de
uniformidade visual do jogo.

Gerada por `tools/build_production_art.py` (nao editar na mao;
mudar a paleta = mudar as fontes aprovadas e regenerar).
Arquivos: `palette.gpl` (GIMP/Aseprite), `palette.json`,
`master_palette.png` (amostra visual).

## Trocar a paleta (facil, sem refazer desenho)

Como todo asset so usa estas cores, trocar a paleta e remapear
cor -> cor em todos os PNGs de uma vez:

    python3 tools/swap_palette.py assets/palette_noturna.json
    python3 tools/swap_palette.py --map "#e8641e=#31e6ff"

`palette_noturna.json` e uma variacao de exemplo (azul noturno,
acentos quentes viram ciano). A ordem das 128 cores se mantem,
entao a troca e reversivel com outra paleta no mesmo formato.

## Azul (hakama/cenario azul) (41)

`#030b2d` `#050d37` `#110b31` `#000e3f` `#15102b` `#06103b` `#05133a` `#19102d` `#160e32` `#181a2d` `#1b1530` `#18232a` `#02164f` `#051952` `#1e1b39` `#211f38` `#021960` `#191650` `#21253d` `#052067` `#212e40` `#1c254e` `#2a274b` `#05247c` `#082679` `#323049` `#0c287a` `#331c67` `#34394e` `#0c2e8c` `#33247d` `#364065` `#373472` `#0f379e` `#183697` `#193eaa` `#442994` `#2f488c` `#355790` `#535877` `#562fa4`

## Ciano (tecnologia/neon azul) (5)

`#1e3934` `#667d83` `#31e6ff` `#6ee7ff` `#8ce6ff`

## Escuros (inimigos/contorno) (21)

`#000212` `#090110` `#010419` `#090514` `#0f0510` `#080719` `#030622` `#100519` `#110a16` `#030827` `#1e0a11` `#110b1f` `#16091d` `#160d1a` `#15101b` `#141021` `#141021` `#250c15` `#151427` `#1d1421` `#201a28`

## Kimono (brancos/cremes) (6)

`#c9a7ff` `#f0d9b5` `#e3b8ff` `#fbeac4` `#f4ecd8` `#faf2da`

## Laranja (faixa/acento/cenario quente) (8)

`#975234` `#e8641e` `#d47746` `#bf977a` `#ffb347` `#caae9e` `#ffd166` `#e9c197`

## Magenta (cenario magenta) (18)

`#2e1122` `#2e1420` `#360d24` `#3f1829` `#40202d` `#57214d` `#583552` `#88253f` `#76265d` `#a42749` `#77316d` `#933469` `#835667` `#ae3a96` `#c43e9c` `#cd49ae` `#ee55ae` `#ff78dc`

## Neutros azulados (sombra/metal) (2)

`#90877b` `#d0cbba`

## Roxo (cenario magenta/roxo) (13)

`#1d0d2a` `#2b1d2d` `#2c2634` `#38194e` `#432377` `#50227b` `#552574` `#66266f` `#57288b` `#7034ae` `#9739ab` `#b45cff` `#d18cff`

## Verde (orbe/tecnologia) (5)

`#214c2b` `#235e2f` `#29754a` `#96b8a9` `#59ffa0`

## Vermelho (luzes/perigo) (9)

`#3f151f` `#541825` `#56202d` `#671f31` `#77212c` `#d3362f` `#e33f2e` `#df5535` `#ff6b6b`
