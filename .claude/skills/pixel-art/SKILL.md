---
name: pixel-art
description: Desenha e anima pixel art (sprites, personagens, inimigos, cenario, efeitos, spritesheets) no estilo do Mago dos Portais, com cada letra de um .txt valendo um pixel. Use sempre que pedirem sprite, pixel art, personagem, monstro, animacao de andar/pular/atacar/magia, tile ou melhoria de um desenho do jogo.
---

# Pixel art no estilo do Mago dos Portais

Cada sprite é um `.txt`: uma letra é um pixel, `.` é transparente. Você desenha escrevendo as letras,
transforma em imagem, **olha a imagem**, corrige as letras e repete.

A qualidade a alcançar está em `exemplos/referencia.png`. Abra essa imagem antes de começar.
Neste texto, `$S` é a pasta desta skill. Só precisa de Python com Pillow (`pip install pillow`).

## Passo a passo (não pule)

1. **Olhe a referência:** `exemplos/referencia.png` e, em texto, `exemplos/mago/pe.txt`.
   Leia `referencias/estilo.md`. Se for animar, leia também `referencias/animacao.md`.
2. **Parta do que já existe.** Copie o sprite mais parecido dos `exemplos/` e redesenhe por cima.
   Só comece do zero se nada servir. Pose nova do mago sempre sai dos arquivos do mago.
3. **Silhueta primeiro.** Desenhe a forma com uma cor só por material. Rode `ver`.
   Se não dá para reconhecer o personagem no tamanho pequeno, refaça a forma antes de sombrear.
4. **Sombra em poucos tons:** 3 por material (sombra, meio, luz), com a luz vindo da frente e de cima.
5. **Rode `confere`** e acerte os erros. `ERRO` é obrigatório; `AVISO` e pixel solto, julgue olhando.
6. **Rode `ver` e abra a imagem.** Responda para si mesmo as perguntas do fim deste arquivo.
   Alguma resposta ruim: corrija e volte ao passo 5. Conte com 3 a 6 voltas; a primeira nunca é a boa.
7. **Mostre ao usuário** o antes e depois (`compara`) ou o GIF, numa mensagem curta.
   Diga o que ficou fraco. Só coloque no jogo quando ele aprovar.

## Ferramenta

```
python3 $S/scripts/pixel.py numera a.txt --linhas 20-30     # régua de linha e coluna
python3 $S/scripts/pixel.py troca a.txt 23 "Pbbc" "Pbcc"    # troca segura: recusa se mudar o tamanho
python3 $S/scripts/pixel.py confere a.txt
python3 $S/scripts/pixel.py ver a.txt b.txt -o saida.png
python3 $S/scripts/pixel.py compara antes.txt depois.txt -o saida.png
python3 $S/scripts/pixel.py dobra a.txt 19,21 -o b.txt      # repete linhas: esticar
python3 $S/scripts/pixel.py tira a.txt 19,20 -o b.txt       # remove linhas: achatar
python3 $S/scripts/pixel.py gif anim.json -o saida.gif
python3 $S/scripts/pixel.py tira_de_quadros anim.json -o saida.png
python3 $S/scripts/pixel.py exporta *.txt -o folha.png      # PNG transparente + .json para o jogo
```

- **Não conte colunas de cabeça.** Use `numera` para achar e `troca` para mudar.
- Todas as linhas de um arquivo têm a mesma largura. Os quadros de uma animação têm o mesmo tamanho e a mesma âncora.
- `@ancora X Y` na primeira linha é o ponto do chão entre os pés (ou o centro, num efeito).
- `confere` avisa que `P` e `a` somem no escuro. No mago isso é normal: são contorno e vinco.
  Vira problema quando é uma **área** que some, como uma bota ou a sombra do casaco.

## Cores

As letras estão em `paleta.json`, com o nome de cada uma. Use as que existem: é isso que mantém
o jogo com um estilo só. Para um material novo (pele verde, metal), copie `paleta.json` para a pasta
do sprite e acrescente 3 letras. A ferramenta usa a paleta mais próxima do arquivo.

## O que nunca fazer

- Montar o boneco com triângulos, círculos e retângulos calculados por código. Fica duro e sem graça.
- Pôr detalhe que não aparece no tamanho do jogo: dobra demais, risco na barba, textura.
- Remendar por cima quando uma parte está confusa. Apague a parte e redesenhe inteira.
- Consertar uma curva com linha reta.
- Animar empurrando uma peça 1 pixel. Se o corpo desce 1 e a peça sobe 1, na tela ela fica parada. Desenhe a pose.
- Reduzir uma foto ou imagem grande para fingir pixel art.
- Dizer que ficou bom sem ter aberto a imagem.

## Perguntas antes de mostrar

1. No tamanho pequeno, dá para dizer quem é e o que está fazendo?
2. Braços e mãos se separam do corpo? Dá para apontar cada um?
3. A luz vem do mesmo lado em todas as partes?
4. Alguma parte some no fundo escuro?
5. Algum risco pode ser lido como outra coisa (sombra que parece boca, dobra que parece pescoço)?
6. Lado a lado com `referencia.png`, parece do mesmo jogo?
