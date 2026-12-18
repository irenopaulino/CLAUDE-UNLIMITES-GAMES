# PIXEL ART FRAMEWORK
**Base independente de criação de jogos 2D em pixel art — direção artística Blue Lake Tales.**

## Começar
Godot 4.4+ (compatibilidade GL). Importe `project.godot` e F5. A demonstração visual permite escolher plataforma (1) ou voo (2); B troca bioma, M música, Esc pausa, F tela cheia. Setas/WASD movem, Espaço pula ou acelera no voo. Os controles touch são configuráveis.
Esta é uma base de produção, não um novo jogo completo.

Para iniciar outro jogo sem modificar a base, execute:
```bash
python3 tools/new_game.py "Meu Novo Jogo" ../meu-novo-jogo
```
O comando copia o projeto e altera seu nome e a chave de save; abra a cópia no Godot. Substitua as mecânicas de exemplo pela mecânica do novo jogo.

## Arquitetura
- `framework/world.gd`: renderização de atlasses com nearest, parallax X/Y, clima, transição de folhas.
- `framework/ui.gd`: paletas e funções de UI extraídas do código original (painel, glifos 5×7, botões).
- `framework/audio.gd`: buses e vozes independentes de música/SFX.
- `framework/controls.gd`: teclado, toque simultâneo e ações configuráveis.
- `framework/juice.gd`: partículas, hit-stop e shake sem depender de um gênero.
- `framework/progress.gd`: saves isolados por identificador.
- `examples/`: duas mecânicas intercambiáveis, sem impor regras de sapo aos jogos futuros.
- `source_assets/`: arquivos originais verificados do FROG; atlas e metadados dos cinco biomas, fontes, áudio e arte de menu para referência.
- `docs/ART_DIRECTION.md`: regras de produção e aprovação estética.
- `docs/ASSET_MANIFEST.json`: procedência dos binários originais.

## Origem e limites
Baseada na branch main de [irenopaulino/FROG](https://github.com/irenopaulino/FROG), commit de referência **431ba8f080d16d441ee9e1cc9527c93c414105df**. Nenhum arquivo do FROG foi alterado.
A geometria original vem em coordenadas de mundo duas vezes maiores que os pixels de renderização; a demonstração converte para pixels nativos. Os atlas de chão são imagens já compostas para as fases existentes, não tiles genéricos: novos mapas precisam de novas imagens coerentes com sua colisão. Não há promessa de reutilização de mapa, personagens, inimigos ou bosses como sistemas universais. As mecânicas de exemplo são didáticas. O HUD e o menu da demonstração são novos, mas reutilizam o sistema visual original. O menu original permanece como referência, não como logotipo obrigatório.
O framework não inclui campanha, bosses, ranking completo ou geração automática de assets. O preset Web exige templates do Godot; não há publicação automática.
