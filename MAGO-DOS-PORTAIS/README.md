# Mago dos Portais

Jogo de ação plataforma em pixel art para **PC e Mobile**, preparado para
**gamepad/console**, feito na **Godot 4.4+** (GL Compatibility).

Um mago coleta gemas, solta magia e abre **dois portais** (azul e
laranja) com um único arrasto. Jogador, inimigos e projéteis que encostam
num portal saem no outro **continuando o movimento que entraram** — o
portal não tem direção própria, não tem seta e dura só **0,8 segundo**:
é abrir e usar na hora. A primeira arena é uma **torre de castelo** de
pedra, com arcada de janelas grandes (montanhas, estrelas e lua
minguante) e portões de madeira com ferro.

Esta versão traz para a Godot tudo que foi refinado e validado na versão
HTML de teste (`mago-dos-portais.html`): controles simples, portal
temporário rápido, magia com mira automática, câmera de sidescroller,
rebalanceamento e a arte da torre em pixel art nativa.

## Como jogar

Abra `project.godot` na Godot 4.4+ e aperte **F5**.

Objetivo: coletar pelo menos **5 gemas** (há 12 na fase), derrotar o
**Guardião das Gemas** e entrar no portão no fim da fase.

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
| Pular | Espaço / W / seta para cima |
| Portais | **Arrastar** com o botão esquerdo (azul → laranja) |
| Magia (mira automática) | F / J / clique direito |
| Fechar portais | R ou toque duplo |
| Pausa | P ou Esc |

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
| Pular | A |
| Fechar portais | B |
| Pausa / confirmar | Start / A |

Menus são navegáveis por foco (gamepad/teclado), sem depender de mouse.
O input inteiro passa por ações nomeadas do InputMap
(`scripts/input_setup.gd`), o save é abstraído (`scripts/save_game.gd`),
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
  `scripts/pixel_art.gd` e gerada em textura em tempo de execução.
  Nenhum asset do framework/FROG é usado. Guardar a arte como texto
  também permite publicar pelo conector do GitHub, que só transporta
  arquivos UTF-8.
- Mecânica dos dois portais temporários, magia com mira automática,
  combo/pontos, gemas com ímã, inimigos (goblin, morcego, cultista),
  Guardião, fase, HUD, menus, controles touch e gamepad.

## Estrutura

- `project.godot` — projeto Godot 4.4+, 480×270, paisagem.
- `main.tscn` — cena principal (monta o jogo por código).
- `scripts/main.gd` — gameplay, portais, inimigos, fase, HUD, touch.
- `scripts/pixel_art.gd` — sprites novos em mapas de pixels (personagens
  e torre de castelo).
- `scripts/input_setup.gd` — InputMap (PC/gamepad).
- `scripts/synth_audio.gd` — sons e música sintetizados.
- `scripts/save_game.gd` — save isolado (recordes/vitórias).
- `assets/icon.svg` — ícone novo.

## Testes

```bash
godot --headless --path . --quit-after 30
godot --headless --path . -- --qa-test
```

O `--qa-test` verifica automaticamente: encostou-atravessou continuando o
movimento, projétil atravessando, tiro inimigo redirecionado, Guardião
pesado demais para o portal, portal ajustado para fora da parede e coleta
de gema. Touch e gamepad foram implementados, mas não testados em
aparelho/controle real nesta versão.
