# Estilo

## Proporção
- Cabeça com chapéu ocupa mais da metade da altura. Corpo pequeno, em forma de sino.
- O mago tem uns 49 pixels de altura, numa tela de 480x270.
- Vista de três quartos, olhando para a direita. O jogo espelha para a esquerda.

## Rosto
- Quase vazio: dois olhos de 1x2 em alturas diferentes, nariz redondo e rosado, sobrancelha branca.
- Boca não. Num rosto deste tamanho, qualquer risco vira boca.

## Mão
- Pequena, 3x2 de pele mais contorno, sem dedos. Quem segura algo fica **colada** no objeto.

## Perspectiva
- O que está mais longe da câmera é menor e mais escuro. O braço de lá (o do cajado) é mais curto e mais fino
  que o braço de cá, e a mão de lá nunca é maior que a de cá. Compare os dois braços em `lanca.txt`.

## Contorno
- Cor escura do próprio material, nunca preto: roxo escuro no casaco, vinho na pele, marrom no ouro.
- Mais claro do lado que recebe luz (`Q` no lugar de `P`).
- 1 pixel de espessura, sem buraco e sem fileira dupla.

## Luz e cor
- Uma luz só: da frente (direita) e de cima. Frente clara, costas escuras.
- Sombra puxa para o frio (azul, roxo). Luz puxa para o quente (rosa, amarelo).
- Sombra em mancha com borda irregular. Uma faixa paralela ao contorno deixa a peça inchada.
- Nas costas, um filete contínuo de luz fria (`i`, `I`) separa o boneco da parede escura. Picotado vira sujeira.
- O fundo do calabouço é `191d30`, brilho 30. Área grande do boneco precisa de brilho 55 ou mais.
- Perna e bota de trás: mesma forma, cor mais apagada e fria que a da frente.
- Objeto que brilha ilumina o que está perto, com um filete só (`L`, `V` na barba).

## Pano
- Do lado de fora da curva o pano estica e fica liso. Do lado de dentro, amassa e enruga.
- O chapéu dobra para trás: frente lisa, 2 ou 3 vincos atrás, embaixo da ponta, sumindo para a frente.
- No máximo 3 vincos no boneco inteiro.

## Manchas
- Pense em manchas de cor, não em pixels. Pixel sozinho só para brilho ou nó da madeira.
- Tira de 1 pixel presa entre dois contornos é sujeira: junte com a mancha vizinha.
- Curva: o tamanho dos degraus muda aos poucos (4, 3, 2, 1, 1), sem ir e voltar.
