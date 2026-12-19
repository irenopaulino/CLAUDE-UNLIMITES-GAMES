# Direcao de arte — Samurai do Futuro

Arte e 60% do jogo (Ireno). Um estilo so, coerente em tudo, aprovado
na amostra a partir das referencias dele: protagonista de kimono
branco/creme com sombra azulada, faixa laranja, hakama azul-marinho,
mascara e coque; inimigos roboticos escuros com acentos
vermelho/laranja; cenario rico e atmosferico com profundidade (cidade
futurista em ruinas, torii, neon) em tres areas — azul, magenta/roxo,
vermelho/laranja.

## Regras inegociaveis

1. **Grade unica de pixel**: 1 pixel de arte = 1 pixel no viewport
   480x270, tudo desenhado 1:1 com nearest neighbor. Heroi ~64px de
   altura, mech ~74px, celulas de atlas 112x88. Nenhum asset em
   resolucao diferente esticado, sem mixels, sem antialiasing.
2. **Paleta-mestra unica**: 128 cores em `assets/PALETTE.md`
   (+ `palette.gpl`, `palette.json`, `master_palette.png`). Heroi,
   inimigos, cenario, props, HUD e efeitos usam somente essas cores.
3. **Metodo**: gerar a arte como imagem a partir das referencias e da
   amostra aprovada -> pixelizar na grade -> limpar clusters.
   Nada de arte por equacao/codigo, nada de asset pronto do
   PIXEL-ART-FRAMEWORK (framework so sistemas/codigo: juice, progress).
4. **Consistencia**: a amostra aprovada e a ancora visual de toda
   geracao nova; um fator de escala unico por folha de poses, nenhuma
   pose esticada individualmente.

## Pipeline

`python3 tools/build_production_art.py` — fontes geradas em
`art_src/*.webp`, saida em `assets/` (atlas de 62 poses, props,
fundos far/mid por area, foreground, tiles de chao, paleta, icone).
