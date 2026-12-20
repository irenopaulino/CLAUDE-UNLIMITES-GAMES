# Direcao de arte — Samurai do Futuro

Arte e 60% do jogo (Ireno). A referencia vigente sao os sprites que
ele fez e aprovou (samurai de kimono branco, androide, mercenario e
robo em cinzas/branco com acento laranja) e a paleta real deles:
20 cores + 5 azuis noturnos para ceu/profundidade.

## Fundo aprovado e integrado (2026-12-19)

Procedural Blade Runner v2, desenhado direto na grade nativa — nao e
imagem gerada reduzida nem filtro de pixel. Cidade futuristica
texturizada: fachadas com janelas/persianas/ar-condicionado/canos/
escadas de incendio, letreiros escritos e propagandas (RAMEN 24H,
CYBER, SUSHI BAR, NEO KYOTO, HOTEL, UDON 24H, KAIJU COLA, TAXI),
carros voadores, metro elevado, holofotes, chuva distante, torii,
pagode, cabos e lanternas.

Parallax em 4 camadas 960x270 para a vista 480x270:
ceu 0.05x, distante 0.25x, media 0.55x, frente/chao 1.0x.
Regenerar: `python3 tools/build_background_v2.py`
(saida em `assets/background_v2/`).

Contraste e regra do cenario: neon e detalhe concentrados acima da
faixa dos lutadores; base dos predios com nevoa azul escura; chao com
borda clara legivel. Fundo novo so entra com imagem aprovada antes.

## Regras

1. **Grade unica**: 1px de arte = 1px no viewport 480x270, nearest,
   sem mixels nem antialiasing.
2. **Paleta unica vigente**: 25 cores (sprites aprovados + azuis).
3. **Sem asset pronto** do PIXEL-ART-FRAMEWORK (framework = sistemas).
4. Personagens/props ainda usam o atlas anterior; as poses novas no
   estilo dos sprites aprovados sao o proximo passo de arte. Nao
   apresentar o atlas antigo como arte final aprovada.
