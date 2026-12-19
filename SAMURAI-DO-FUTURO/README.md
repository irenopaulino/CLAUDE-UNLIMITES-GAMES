# Samurai do Futuro

Beat 'em up 2D em pixel art (Godot 4.4.1). Um samurai jogado no futuro
coleta 5 gemas magicas e 3 pecas de tecnologia, enfrenta robos, androides
e mercenarios, e abre o portal de volta ao seu tempo.

Migracao do prototipo HTML aprovado (`samurai-do-futuro.html`), com as
mecanicas preservadas e apresentacao reconstruida sobre o
PIXEL-ART-FRAMEWORK (direcao Blue Lake, bioma noite): o coordenador
estende `framework/world.gd` (atlas, parallax em 3 bandas, clima de
vaga-lumes, gate de folhas, UI/paletas), os atlas/fontes originais
ficam em `source_assets/` e o terreno e composto das texturas
originais do framework casando com a colisao da fase
(`tools/build_framework_art.py`, seguindo `docs/ART_DIRECTION.md`).
Personagens nao existem no framework: as poses aprovadas sao assadas
em `assets/characters.png` com sombreamento em clusters e desenhadas
pelo `stamp()` do framework. Save via `framework/progress.gd`,
particulas de coleta via `framework/juice.gd`.

## Rodar

Abra `project.godot` no Godot 4.4.1 e aperte F5.
Se os binarios de arte nao estiverem presentes (clone so de texto),
regenere tudo a partir do framework: `python3 tools/build_framework_art.py`
(ele acha `../PIXEL-ART-FRAMEWORK` no repositorio).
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
framework/  modulos do PIXEL-ART-FRAMEWORK (world/ui/juice/progress/...)
source_assets/ atlas do bioma noite + fontes (terreno recomposto p/ a fase)
assets/     characters.png/.json (atlas dos personagens)
tools/      build_framework_art.py (pipeline de arte)
scripts/
  core/     game.gd (estado+loop, estende framework/world.gd) · balance.gd · physics.gd
  world/    level_data.gd (fase como dados)
  player/   movimentacao, dash, dano
  combat/   combo, chute, shuriken, projeteis, ondas
  enemies/  robo blindado / androide / mercenario
  fx/       particulas, arcos de corte, shake, hit-stop
  render/   cenario em camadas de parallax + HUD + overlays
  art/      pixel_art.gd (poses frame a frame, paleta unica)
  input/    input_setup.gd (teclado/gamepad) · pointer_input.gd (touch)
  audio/    synth_audio.gd (synth seco; musica para de verdade)
  save/ qa/ save isolado · QA embutido
```

Sistemas recebem o coordenador (`g`) e falam via `g.<sistema>`; o estado
mora em `core/game.gd`. Unidades = as do HTML (mundo 960x540 logico,
renderizado em 480x270 nativo, 1 char de pose = 1 px, nearest neighbor).

## Como expandir

- **Nova fase**: novo conjunto de dados em `world/level_data.gd` e carregar
  no coordenador (solidos, grades, coletaveis, inimigos, emboscadas).
- **Novo inimigo**: stats em `core/balance.gd`, padrao em
  `enemies/enemy_system.gd`, poses em `art/pixel_art.gd` (EPOSES).
- **Novo golpe**: entrada em `Balance.ATK` (dur/active/cancel/dano/poses)
  e regra em `combat/combat_system.gd`.
- **Arte**: seguir `docs/ART_DIRECTION.md`. Cenario = atlas do framework
  em `source_assets/`; terreno novo se compoe com
  `tools/build_framework_art.py` a partir das texturas originais casando
  com a colisao. Poses (38x38, paleta `PAL`) sao assadas no atlas de
  personagens pelo mesmo script. Densidade unica, sem mixels, sem AA.
- **Balanceamento**: tudo em `core/balance.gd`.

## Audio

100% sintetizado, seco, sem eco. Musica de acao a 140 bpm (taiko, baixo,
shamisen, chimbal) em loop gerado por codigo. Pausa, mudo, vitoria e
perder foco param a musica na hora (`stop_music()`).

## Limitacoes conhecidas

- Touch/gamepad sem teste em aparelho real; exportacoes (Web/Android/PC)
  precisam dos templates do Godot; console exige licenca/templates das
  fabricantes ou parceiro de porting.
- Cenario/UI/clima sao os do framework (bioma noite adaptado: torii,
  lanternas, runas de tecnologia, grade de energia). Personagens sao
  poses do prototipo assadas em atlas com sombreamento em clusters —
  nao ha samurai/robo no framework, entao eles nao tem o refinamento
  dos sprites originais do FROG.
