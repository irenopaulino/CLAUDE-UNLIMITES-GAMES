# Samurai do Futuro

Beat 'em up 2D em pixel art (Godot 4.4.1). Um samurai jogado no futuro
coleta 5 gemas magicas e 3 pecas de tecnologia, enfrenta robos,
androides e mercenarios, e abre o portal de volta ao seu tempo.

Migracao do prototipo HTML aprovado, mecanicas preservadas. Fundo
procedural Blade Runner v2 aprovado pelo Ireno e integrado: cidade
futuristica texturizada com letreiros escritos/propagandas, carros
voadores, metro elevado, torii e pagode, em 4 camadas de parallax.
Personagens/props ainda usam o atlas anterior ate as poses novas no
estilo dos sprites aprovados dele ficarem prontas. Nenhum asset pronto
do PIXEL-ART-FRAMEWORK — do framework so sistemas/codigo (`juice`,
`progress`).

## Grade e paleta (uniformidade)

- **Grade unica**: 1px de arte = 1px no viewport 480x270, tudo 1:1
  nearest, sem mixels. Heroi ~64px, mech ~74px, atlas 112x88/pose.
- **Paleta do fundo**: 25 cores — as 20 dos sprites aprovados pelo
  Ireno + 5 azuis noturnos. Neon/detalhe acima da faixa dos lutadores
  e nevoa escura na base dos predios para preservar contraste.
  Direcao completa em `docs/ART_DIRECTION.md`.
- **Trocar a paleta e facil** (sem refazer desenho nenhum):
  `python3 tools/swap_palette.py assets/palette_noturna.json`
  recolore todos os PNGs de uma vez — exemplo noturno incluso pra
  testar. Tambem aceita `--map "#antiga=#nova"` pra cores individuais.

## Rodar

Abra `project.godot` no Godot 4.4.1 e aperte F5.
Regenerar o fundo aprovado: `python3 tools/build_background_v2.py`
(camada ceu/distante/media/frente em `assets/background_v2/`).
Regenerar atlas/props antigos: `python3 tools/build_production_art.py`
e depois `python3 tools/clean_sprites.py`.
QA embutido: `godot --headless --path . -- --qa-test`
Screenshot: `godot --path . -- --shot=/caminho/shot.png`

## Controles

- A/D ou setas: mover · Espaco/W: pular (2x = pulo duplo, soltar = curto)
- J: combo de katana (horizontal -> ascendente -> finalizador; no ar = juggle)
- F/Shift: chute giratorio (quebra blindagem; no ar espeta e quica)
- K: shuriken · L: dash com i-frames (dash+J = investida)
- P/Esc: pausa · M: som · Gamepad e botoes touch na tela tambem funcionam
- Buffer de input e cancelamentos: dash/pulo/shuriken cortam a recuperacao

## Arquitetura (modular, por responsabilidade)

```
art_src/    folhas geradas a partir das referencias (fonte da arte)
assets/     atlas, props, background_v2/ (4 camadas parallax), icone
framework/  sistemas do PIXEL-ART-FRAMEWORK (juice, progress) — sem arte
tools/      build_background_v2.py (fundo aprovado) + pipelines antigos
scripts/
  core/     game.gd (estado+loop) · balance.gd · physics.gd
  world/    level_data.gd (fase como dados)
  player/   movimentacao, dash, dano
  combat/   combo, chute, shuriken, projeteis, ondas
  enemies/  robo blindado / androide / mercenario
  fx/       particulas, arcos de corte, shake, hit-stop
  render/   cenario em camadas de parallax + HUD + overlays
  input/    input_setup.gd (teclado/gamepad) · pointer_input.gd (touch)
  audio/    synth_audio.gd (synth seco; musica para de verdade)
  save/ qa/ save isolado · QA embutido
```

Sistemas recebem o coordenador (`g`) e falam via `g.<sistema>`; o estado
mora em `core/game.gd`. Unidades = as do HTML (mundo 960x540 logico,
renderizado em 480x270 nativo).

## Como expandir

- **Nova fase**: novo conjunto de dados em `world/level_data.gd`.
- **Novo inimigo/golpe**: stats em `core/balance.gd`, padrao nos
  sistemas, poses geradas na mesma grade/paleta e adicionadas ao atlas
  pelo pipeline.
- **Arte nova**: seguir a amostra aprovada e a paleta dos sprites;
  fundo so muda com imagem aprovada antes (`docs/ART_DIRECTION.md`).
  Nunca asset pronto, nunca outra grade.
- **Balanceamento**: tudo em `core/balance.gd`.

## Audio

100% sintetizado, seco, sem eco. Musica de acao a 140 bpm em loop
gerado por codigo. Pausa, mudo, vitoria e perder foco param a musica
na hora (`stop_music()`).

## Limitacoes conhecidas

- Touch/gamepad sem teste em aparelho real; exportacoes precisam dos
  templates do Godot; console exige licenca/templates das fabricantes.
- Poses geradas por imagem: consistencia entre frames e boa, mas nao e
  o refinamento de um artista humano dedicado frame a frame.
- Push no GitHub pela integracao so aceita texto: binarios de arte
  (PNG/WebP) ficam no ZIP. O fundo aprovado regenera so com
  `python3 tools/build_background_v2.py` (sem fonte externa).
