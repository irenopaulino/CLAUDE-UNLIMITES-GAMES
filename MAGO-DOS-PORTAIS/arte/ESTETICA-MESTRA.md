# Estética mestra

Regra do Ireno: **todo o jogo tem o mesmo estilo e a mesma estética. Nenhum elemento pode destoar.**
Vale para sala, objeto, inimigo, efeito, tela, letra e ícone. O que não passa aqui não entra no jogo.

**Padrão aprovado:** o mago e a tela 1 (a cela). **Meta de luz e acabamento:** o jogo Eastward, como referência; nenhum desenho dele entra aqui.

1. **Uma paleta.** Só cores de `paleta/paleta-mestra.json`. Na sala, a cor pode mudar pela luz, nunca pela tinta.
2. **Um tamanho de pixel.** 1 pixel do desenho = 1 pixel do jogo. Nada ampliado, reduzido, girado ou borrado.
3. **Um traço.** Contorno escuro colorido de 1 px (`251736` nos objetos), falhado onde a luz bate. Nunca preto puro.
4. **Três tons por material** (sombra, meio, luz), mais um brilho pequeno. O desenho é chapado e nítido: sem degradê e sem luz pintada nele.
5. **Uma luz, feita pelo jogo.** Ela é macia e vem por cima do desenho (mapa `-luz.png` e clarão em `block_light.gd`), sem degraus nem pontilhado. A chama é uma massa amarela lisa, sem borda vermelha; quem dá o calor é o clarão. Fogo é laranja dourado, lua é azul, magia é ciano ou roxa. Sombra esfria para azul e roxo, não só escurece. Um foco por trecho, o resto na penumbra. A mesma luz cai na parede, no objeto e no personagem.
6. **Um clima por lugar, feito só com luz.** Pedra, arco, chão, móvel e traço são os mesmos na fase inteira.
7. **Um mundo.** Tudo funciona por mecânica (peso, corrente, alavanca, engrenagem) ou por magia (runa, lacre). Nada de tecnologia.
8. **Azul e laranja puros são só do portal.** Ciano é magia, vermelho vivo é perigo.
9. **O que se pisa, mata ou aciona aparece primeiro.** O fundo tem menos contraste do que o que importa.

Antes de entrar no jogo: `python3 arte/paleta/confere.py` e uma foto do jogo rodando, com o mago ao lado.

## Cheio e vazio (V34, pedido do Ireno na 3.2)

De longe tem de dar para saber o que e pedra e o que e buraco. **Pedra macica** (teto baixo, chao, em volta da sala)
mostra sempre os blocos grandes em fiada: nunca miolo liso ou preto. **Fosso** e preto, com a borda quebrada e
nada embaixo. **Vala de espinho** tem fundo de pedra. Codigo: `cantaria`, `bloco` e `buraco` em
`arte/cenario/fase-1/salas/fonte/unidade.py`. A lava nao entra nisso.

**Chao, parede e frente nao se parecem (V35).** Chao = lajes grandes deitadas, juntas tortas para o fundo, sem
tijolo, a faixa mais clara da tela. Parede = reboco e tijolo miudo, apagada, com rodape e sombra no pe.
Frente, debaixo de onde se pisa = pedra na sombra. Atras de fosso a sobra de piso fica escura: claro e so onde da
para pisar. Codigo: `piso_velho` e `cantaria` em `unidade.py`, luz em `luz_macia.py`.
