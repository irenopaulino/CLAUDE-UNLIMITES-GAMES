# Direção de arte Blue Lake
A identidade deve ser reconhecível mesmo em jogos com novos personagens, universos e mecânicas.

## Referência concreta
- Viewport original: **480×270**; padrão de abertura: 960×540; nearest-neighbor e aspecto preservado.
- Atlas `art0..4.png`: céu, três bandas de parallax, personagens e animações. Os pixels são a unidade de escala visual. Consulte as regiões no JSON; o sapo de referência está em 25×17 pixels de tela, não imponha esse tamanho a um personagem humano.
- `ground0..4.png`: terreno com volume, contorno e textura em clusters. Os atlas de terreno preservam a relação visual com a geometria.
- `gate0..4.png`: quatro regiões da abertura orgânica de folhas; mantenha o efeito de entrada em jogos compatíveis com a temática. Caso o tema exija outra matéria, substitua somente a arte das quatro regiões e preserve o movimento.
- `text.ttf`, `title.ttf` e glifos 5×7: tipografia de texto/título; todos os botões e estados selecionáveis devem compartilhar a mesma linguagem visual.
- `menu_lake.webp`: composição original do menu, apenas referência de arte.
- Paletas reais em `framework/ui.gd`: bosque/dia, pântano, noite, primavera, chuva. Extraia da referência do bioma uma família coerente de cores, sem alterar globalmente a identidade.

## Regras para novos assets
1. Crie arte raster em resolução nativa. Amplie somente por nearest-neighbor. Alinhe pixels ao grid; não misture densidades.
2. Contorno escuro cromático e consistente; luz topo/esquerda, sombras agrupadas, volume em clusters, dithering seletivo.
3. Formas orgânicas, silhueta legível, profundidade por contraste: fundos mais suaves, planos próximos mais definidos, protagonista destacável.
4. Plataforma física e suporte visual coerentes; sem blocos ou galhos repetidos mecanicamente. Não use suavização vetorial ou blur.
5. Cada clima possui partículas coerentes: partículas diurnas não são vaga-lumes; noite, chuva e primavera têm comportamentos próprios. Não recubra o foco com efeitos.
6. Animações por poses com antecipação, impacto, recuperação e leitura do movimento. Use o módulo de gamefeel sem congelar UI/input.
7. Novas interfaces devem parecer pertencer ao mesmo jogo/estúdio. Não confundir estilo com logo ou personagens do FROG.

## Gate de aprovação
Antes de produzir um conjunto de sprites, monte uma cena real de referência na escala do jogo, lado a lado com um bioma original. Verifique densidade, contorno, sombra, legibilidade, integração no parallax e paleta. Verifique se colisão, arte, controles e câmera coincidem. Não apresente mockups como assets implementados.
