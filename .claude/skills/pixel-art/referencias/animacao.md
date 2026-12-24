# Animação

Cada pose é um arquivo desenhado. Aproveite a cabeça do quadro aprovado e redesenhe casaco, braços,
barra, ponta do chapéu e barba.

## Esticar e achatar (squash and stretch)
- Volume constante: **esticou, afina; achatou, alarga**.
- Estica no impulso e na queda rápida. Achata antes de pular e ao pousar.
- Mexe no corpo todo: copa do chapéu, casaco e barba. **Olhos, nariz e mão nunca deformam.**
- **Braço, manga e objeto na mão também não esticam nem afinam.** Quando mudam de direção, continuam com o
  mesmo comprimento e a mesma largura, e a mão segura sempre no mesmo ponto.
- **Objeto comprido e duro (cajado, espada, lança) só fica em pé ou deitado.** Inclinado, o cabo vira escadinha
  e parece torto. Para deitar, vire 90 graus pixel por pixel, espelhando para a luz continuar em cima.
  Do em pé para o deitado, troque direto num quadro rápido. Compare `puxa2.txt` e `lanca.txt`.
- **A raiz do braço não tem contorno.** A manga sai de baixo da barba e emenda na cor do casaco. Contorno só em cima,
  embaixo e no punho. Manga fechada dos quatro lados parece uma salsicha colada no corpo.
- Num golpe, quem dá força é a preparação e a inclinação do corpo, não um corpo comprido.
- Para esticar: `dobra` em linhas lisas da copa e do casaco. Para achatar: `tira` nas mesmas linhas.
  Depois acerte a largura à mão, 1 ou 2 pixels de cada lado.
- Compare `agacha.txt`, `pe.txt` e `estica.txt`.

## Receita de um golpe ou pulo
1. **Preparação:** vai para o lado contrário e achata. Segure 80 a 300 ms, senão o golpe não tem peso.
2. **Ação:** um ou dois quadros rápidos, 50 a 60 ms, na pose mais exagerada.
3. **Recuo:** volta um pouco e segura.
4. **Descanso:** pose parada, mais longa.

## Partes soltas
- Ponta do chapéu, aba, barba e barra chegam depois do corpo e apontam para onde ele **estava**.
  Subindo: tudo arrasta para baixo. Caindo: ponta do chapéu e barra sobem.
- São firmes, de feltro. Inclinam mantendo a forma. Se enrola, vira minhoca.

## Andar (8 quadros, 100 ms)
- Corpo: 0, +1, 0, -1, repetido duas vezes.
- O pé apoiado fica parado no chão. O boneco anda 4 pixels por quadro, então dentro do sprite o pé recua 4.
- O braço livre balança ao contrário do braço que segura o cajado. Cajado e mão andam juntos.
- Barra abre quando as pernas abrem e fecha quando elas se cruzam.

## Parado respirando (6 quadros, uns 1,5 s por respiração)
- Pés, barra e o que apoia no chão (cajado e a mão dele) não saem do lugar.
- O peito abre 1 pixel de cada lado e a cabeça sobe; depois murcha e ela desce. Dois pixels no total.
- Segure os extremos (cheio e vazio) uns 400 ms e passe rápido pelo meio, 160 ms por quadro.
- Ponta e aba do chapéu mudam um quadro **depois** da cabeça e no mesmo sentido dela. No sentido contrário, anula.
- Pisca a cada duas respirações, por uns 100 ms: o olho em pé (1x2) vira um risquinho deitado (2x1).

## Levar dano (uns 700 ms)
1. **Clarão:** um quadro só, 70 ms, com o boneco inteiro numa cor clara e o contorno da pele. Mesma silhueta do quadro seguinte.
2. **Tranco:** corpo no ar indo para trás, olho apertado, braço livre jogado. O chapéu sobe 2 pixels e aparece a testa.
3. **Pouso achatado**, com o olho ainda apertado, e volta ao parado.

## Morrer
- A morte tem que contar algo do personagem. O mago vive de portais, então um portal engole ele e sobra o chapéu.
- Ordem: dano, cansaço (segure 400 ms, é o que dá pena), some rápido, silêncio, e a última imagem parada mais de 1 s.
- Para afundar em algo: desça o boneco e corte na linha do meio do buraco. O buraco fica atrás dele e só a
  **beirada de cá** (`abismo_frente`) passa na frente.
- O que cai bate achatado, quica pouco e assenta. Não vira do avesso nem gira.

## Efeitos
- Tiro e clarão: centro branco (`R`), borda ciano (`r`, cor da joia), rastro que se apaga em azul (`q`, `J`).
- Começa grande e claro, vira anel, vira pontinhos, some. 3 ou 4 quadros.
- Projétil é esticado na direção em que voa, com rastro que se desfaz.

## Partículas
- Golpe, portal e pouso sem partícula ficam secos. Mas cada uma tem que vir de algum lugar: do ponto da pancada,
  da beirada do portal, do pé que bate no chão.
- **Cor diz o que é:** dourado (`R`,`h`,`g`) é pancada, branco e ciano (`R`,`r`,`q`) é magia, a mesma cor da joia e da borda do portal, cinza (`z`,`x`) é poeira.
- Vida de cada uma: ponto, cruz de 3, estrela de 5 ou 7, cruz de 3, ponto, some. Nunca some grande.
- Sai rápido e vai freando. Pancada faz arco e cai; poeira abre rente ao chão.
- **Brilho de magia não cai:** sai rápido, freia, flutua e pisca no lugar até apagar.
  Azul em forma de gota, com rabinho e caindo em arco, vira **água**. A forma certa é a estrela de 4 pontas.
- **Portal no chão tem o meio escuro** (`P`) e a borda acesa. Meio azul liso vira poça.
- Misture 2 ou 3 grandes com várias pequenas, saindo em quadros diferentes e **sem espelhar** os dois lados.
- Não tampe o rosto. Anel e poeira ficam atrás do boneco.
- Teste no tamanho do jogo: partícula de 1 pixel quase não aparece, só serve para o fim da vida.
- Carregar poder: as estrelas vêm de fora e aceleram para a joia, encolhendo. Soltar poder: o contrário.
- Rastro de tiro: a estrela nasce atrás dele e **fica no lugar** piscando. Não corre junto.
- Veja `efeitos/estrelas_*.txt`, `efeitos/pancada_*.txt`, `efeitos/lasca_*.txt`, `efeitos/magia_solta_*.txt` e `efeitos/suspiro_*.txt`.

## Arquivo de animação
```json
{"tamanho": [76, 142], "fundo": "191d30",
 "quadros": [{"ms": 260, "pecas": [["mago/pe", 34, 136]]}]}
```
Cada peça é `[arquivo sem .txt, x, y]`, e x e y dizem onde a **âncora** cai. A primeira peça fica atrás.
Veja prontos: `exemplos/parado.json`, `exemplos/andar.json`, `exemplos/pulo_duplo.json`, `exemplos/magia.json`,
`exemplos/dano.json`, `exemplos/morte.json`.

Sempre abra `tira_de_quadros` e confira: o pé escorrega? Alguma parte some por um quadro só?
A mão descola do objeto? Alguma peça pula de lugar?
