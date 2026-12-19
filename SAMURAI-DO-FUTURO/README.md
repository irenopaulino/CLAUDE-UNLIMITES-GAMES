# Samurai do Futuro

Beat 'em up 2D em pixel art (Godot 4.4.1). Um samurai jogado no futuro
coleta 5 gemas magicas e 3 pecas de tecnologia, enfrenta robos, androides
e mercenarios, e abre o portal de volta ao seu tempo.

Migracao do prototipo HTML aprovado (`samurai-do-futuro.html`), com as
mecanicas preservadas e arte nova. Sistemas do PIXEL-ART-FRAMEWORK como
fundamento (input nomeado, save isolado, audio por vozes, parallax/clima,
game feel); nenhum asset/arte do framework/FROG foi usado.

## Rodar

Abra `project.godot` no Godot 4.4.1 e aperte F5.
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
scripts/
  core/     game.gd (estado+loop) · balance.gd (todo o tuning) · physics.gd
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
- **Arte**: poses sao mapas de pixels (38x38) com a paleta `PAL`; cenario
  procedural em camadas em `render/renderer.gd`. Manter densidade de pixel
  unica, sem mixels, sem AA.
- **Balanceamento**: tudo em `core/balance.gd`.

## Audio

100% sintetizado, seco, sem eco. Musica de acao a 140 bpm (taiko, baixo,
shamisen, chimbal) em loop gerado por codigo. Pausa, mudo, vitoria e
perder foco param a musica na hora (`stop_music()`).

## Limitacoes conhecidas

- Touch/gamepad sem teste em aparelho real; exportacoes (Web/Android/PC)
  precisam dos templates do Godot; console exige licenca/templates das
  fabricantes ou parceiro de porting.
- Arte desenhada por codigo/mapas de pixels: direcao cinematografica
  (cidade neon, chuva, parallax) dentro do teto de um prototipo solo,
  nao arte AAA de estudio.
