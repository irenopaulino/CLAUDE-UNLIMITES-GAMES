# Mago dos Portais

Jogo de ação plataforma em pixel art para **PC e Mobile**, preparado para
**gamepad/console**, feito na **Godot 4.4+** (GL Compatibility).

Um mago coleta gemas, solta magia e abre **dois portais** (azul e
laranja) com um único arrasto. Jogador, inimigos e projéteis que encostam
num portal saem no outro **continuando o movimento que entraram** — o
portal não tem direção própria, não tem seta e dura só **0,8 segundo**
(Assist na pausa: 0,8 / 1,2 / 1,6s, sem punir rank): é abrir e usar na
hora. Quem entra parado sai parado, sem pulinho. A primeira arena é uma **torre de castelo** de
pedra, com arcada de janelas grandes (montanhas, estrelas e lua
minguante) e portões de madeira com ferro.

Esta versão traz para a Godot tudo que foi refinado e validado na versão
HTML de teste (`mago-dos-portais.html`): controles simples, portal
temporário rápido, magia com mira automática só com linha de visão,
câmera de sidescroller, rebalanceamento, arte da torre em pixel art
nativa, campanha de salas de desafio e as melhorias do estudo
comparativo (Assist, rank por sala, combo por verbos diferentes, dica/
pular sala e respawn instantâneo).

## Como jogar

Abra `project.godot` na Godot 4.4+ e aperte **F5**.

Objetivo: atravessar o **tutorial + 8 salas de desafio** da torre, uma
ideia por sala — atravessar, embalo, atirar através, devolver o tiro,
derrubar, virar e resgatar, tudo junto e o **Guardião** no fim. Cada
sala tem dois tempos (uso seguro, respiro/checkpoint, teste), gemas
guiando o caminho como bônus e **rank S/A/B/C** ao passar do portão.
Guardiões de sala têm **escudo arcano**: só magia pelo portal, tiro
devolvido ou queda, conforme a sala — magia direta não resolve. Morreu,
um toque ou pulo adianta a cena e ele renasce no checkpoint; na 3ª morte vem dica, na 5ª dá para
pular a sala e voltar depois pela pausa (que também tem seletor de
salas e o Assist).

### Truques de portal

1. **Atravessar** — arraste do ponto onde você está até onde quer sair:
   o azul nasce onde o arrasto começa, o laranja onde solta. Encostou,
   atravessou.
2. **Atirar através** — a magia mira sozinha; se o inimigo está atrás de
   parede e os portais estão abertos, ela tenta atirar pelo azul e sair
   no laranja.
3. **Derrubar inimigo** — arraste debaixo do inimigo para cima: ele entra
   no portal de baixo e cai do alto, com dano de queda e atordoamento.
4. **Devolver tiro** — abra um portal na frente do projétil inimigo; ele
   sai pelo outro e passa a acertar os próprios inimigos.
5. **Ajustar** — pegue um portal aberto e arraste só ele para reposicionar
   (renova o tempo). Arrastar e voltar ao ponto de partida cancela;
   toque duplo fecha os portais.

Arrastar o portal desacelera o jogo para mirar com calma. Portal fora de
alcance é limitado e dentro de parede é empurrado para o lugar válido
mais próximo — nunca recusado. O Guardião é pesado demais para
atravessar (mas os tiros dele atravessam, e dá para devolver).

## Controles

### PC (teclado + mouse)

| Ação | Controle |
|---|---|
| Mover | A/D ou setas (sem inércia) |
| Pular (de novo no ar: pulo duplo) | Espaço / W / seta para cima |
| Portais | **Arrastar** com o botão esquerdo (azul → laranja) |
| Magia (mira automática) | F / J / clique direito |
| Fechar portais | R ou toque duplo |
| Pausa (Assist + seletor de salas) | P ou Esc; na pausa: A alterna Assist, 0–8 troca de sala |

### Mobile (touch)

- **Analógico** embaixo à esquerda: só andar, proporcional ao empurrão.
- **PULAR**: botão maior no canto inferior direito.
- **MAGIA**: acima/à esquerda do PULAR, em diagonal (mira automática).
- **II**: pausa pequena no canto superior esquerdo.
- **Arrastar** na tela cria os dois portais onde o dedo toca.

### Gamepad (e base para console)

| Ação | Controle |
|---|---|
| Mover | Analógico esquerdo / D-pad |
| Mirar | Analógico direito |
| Abrir o par de portais | LB / RB / LT / RT (azul no mago, laranja na mira) |
| Magia | X |
| Pular (de novo no ar: pulo duplo) | A |
| Fechar portais | B |
| Pausa / confirmar | Start / A |

Menus são navegáveis por foco (gamepad/teclado), sem depender de mouse.
O input inteiro passa por ações nomeadas do InputMap
(`scripts/input/input_setup.gd`), o save é abstraído (`scripts/save/save_game.gd`),
a resolução é adaptável e o render é GL Compatibility leve para mobile.

> **Console, com honestidade:** o projeto está *preparado* (input, UI,
> performance), mas exportar para PlayStation/Xbox/Switch exige templates e
> licenças das fabricantes ou um parceiro de porting. Não há build de
> console pronta neste repositório.

## Exportação

`export_presets.cfg` traz presets para **Windows, Linux, Android e Web**
(sem caminhos pessoais). É preciso instalar os templates de exportação da
Godot 4.4 e, no Android, configurar SDK/assinatura.

## O que foi reaproveitado x o que é novo

Reaproveitado do `PIXEL-ART-FRAMEWORK` (sistemas/ideias, reimplementados
neste projeto, sem alterar o framework):

- Viewport nativo 480×270 com nearest-neighbor e GL Compatibility.
- Camada de input por ações nomeadas (ideia do `controls.gd`).
- Save isolado por jogo (ideia do `progress.gd`).
- Game feel: partículas, screen shake e hit-stop (ideia do `juice.gd`).
- Áudio sintetizado por código com vozes independentes (ideia do
  `audio.gd`), seco e direto, sem ecos (sem reverb/delay).

Novo, criado para este jogo:

- **Toda a arte** (mago, inimigos, torre de castelo, portais, gemas):
  pixel art nativa desenhada como mapas de pixels em
  `scripts/art/pixel_art.gd` e gerada em textura em tempo de execução.
  Nenhum asset do framework/FROG é usado. Guardar a arte como texto
  também permite publicar pelo conector do GitHub, que só transporta
  arquivos UTF-8.
- Mecânica dos dois portais temporários, magia com mira automática e
  linha de visão, escudo arcano, campanha tutorial + 8 salas, rank por
  sala, combo por verbos diferentes, gemas com ímã, inimigos (goblin,
  morcego, cultista), Guardião, HUD, menus, controles touch e gamepad.

## Estrutura (arquitetura modular)

O jogo é o mesmo de sempre; o código é que foi organizado para crescer
sem virar um arquivo gigante. `scripts/core/game.gd` é o **coordenador**:
dono do estado e do loop, sem lógica de sistema. Cada sistema recebe o
coordenador (`g`) no construtor e só fala com os outros através dele
(`g.portal.…`, `g.ui.…`) — nada de referência cruzada bagunçada.

```
scripts/
  core/     game.gd (estado+loop) · balance.gd (TODO tuning) ·
            physics.gd (colisão AABB) · camera_system.gd
  blocks/   Fase 1 em blocos: regras novas, salas 1.1 a 2.7, sem arte
  rooms/    room_data.gd (salas como DADOS) · room_manager.gd
            (carregar sala, portão, rank, pular sala)
  portal/   portal_system.gd (par, prévia, travessia, anti-pingue-pongue)
  player/   player_controller.gd (mira, movimento, dano, respawn)
            mage_anim.gd (relógios e pose do mago, só visual)
            mage_death.gd (cena de morte; toque ou pulo adianta)
  enemies/  enemy_system.gd (fábrica, IA, escudo arcano, queda)
  combat/   combat_system.gd (magia, projéteis, linha de visão, pickups)
  objects/  object_system.gd (ponto de extensão: caixa/interruptor/…)
  ui/       ui_system.gd (HUD, overlays, pausa/Assist, touch)
  input/    input_setup.gd (InputMap) · pointer_input.gd (arrasto/analógico)
  fx/       effects.gd (juice, combo por verbos, partículas)
            mage_fx.gd (poeira, portal do pulo, rastro e batida da magia)
  render/   renderer.gd (desenho do mundo/torre)
  art/      pixel_art.gd (sprites em mapas de pixels, sem binários)
            mage_art.gd (quadros do mago, também em texto)
            portal_art.gd (quadros dos portais; gerado por arte/portal/fonte/portal.py)
            mage_clips.gd (tempos e peças dos efeitos e da morte)
  audio/    synth_audio.gd (som sintetizado, seco, sem eco)
  save/     save_game.gd (recordes, ranks, Assist)
  qa/       qa_tests.gd (--qa-test)
```

### Como adicionar uma sala

1. Em `scripts/rooms/room_data.gd`, adicione um dicionário em `ROOMS`
   seguindo o esquema documentado no topo do arquivo (solids, signs,
   gems, warns, hearts, enemies, guard, checkpoint…).
2. Adicione o tempo-meta em `ROOM_PAR` e a dica em `ROOM_HINTS`
   (mesma posição da sala).
3. Regras de design: dois tempos (uso seguro → respiro/checkpoint →
   teste), objetivo visível no spawn, trilha de gemas guiando e
   **impossível resolver sem portal** (escudo no guardião se precisar).
   Andar novo = mais salas na lista; o seletor da pausa acompanha.

### Como adicionar um inimigo

1. Stats em `scripts/core/balance.gd` (`ENEMY_STATS`).
2. Sprite em `scripts/art/pixel_art.gd`.
3. Comportamento em `scripts/enemies/enemy_system.gd` (fábrica já lê
   os stats; IA/dano/escudo ficam nesse arquivo).
4. Use nas salas: `["tipo", x, y, "escudo"]` em `room_data.gd`.

### Como adicionar um objeto (caixa, interruptor, …)

1. Declare na sala: `"objects": [["caixa", x, y]]` em `room_data.gd`.
2. Registre o tipo em `scripts/objects/object_system.gd` (`TYPES`:
   tamanho, atravessa portal?, colide?) e implemente update/draw dele
   ali — física em `core/physics.gd`, travessia em
   `portal/portal_system.gd`.
3. Sprite em `art/pixel_art.gd`, números em `core/balance.gd`.

### Ajuste de balanceamento

Velocidades, HP, danos, alcance/tempo do portal e da magia moram em
`scripts/core/balance.gd`. Ajuste fino é mexer só ali.

## Testes

```bash
godot --headless --path . --quit-after 30
godot --headless --path . -- --qa-test
```

O `--qa-test` verifica automaticamente: encostou-atravessou continuando o
movimento, parado saindo parado (sem pulinho), projétil atravessando,
tiro inimigo redirecionado, Guardião
pesado demais para o portal, portal ajustado para fora da parede e coleta
de gema. Touch e gamepad foram implementados, mas não testados em
aparelho/controle real nesta versão.
