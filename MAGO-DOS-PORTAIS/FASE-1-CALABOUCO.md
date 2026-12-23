# Mago dos Portais — handoff pra continuar (Ireno, 2026-12-23)

## Onde está o quê
- Repositório: `irenopaulino/CLAUDE-UNLIMITES-GAMES`
- Branch: `feature/mago-dos-portais` (PR #1 aberto, sem merge — merge é decisão do Ireno)
- Jogo Godot na pasta: `MAGO-DOS-PORTAIS/`
- Link: https://github.com/irenopaulino/CLAUDE-UNLIMITES-GAMES/tree/feature/mago-dos-portais/MAGO-DOS-PORTAIS
- A versão Godot/GitHub tem: tutorial + 8 salas, arquitetura modular, Assist de duração do portal, rank por sala, combo por verbos diferentes, dica/pular sala, respawn instantâneo.
- NÃO estão na Godot/GitHub (só em HTML de teste): salas 8–10 refeitas (A Caixa, O Interruptor, Pedra que Recusa), Guardião como sala 11 na versão nova, música de suspense atual, olho gigante (Sala 12) e a Fase 1 do calabouço.
- Fase 1 do calabouço: arquivo HTML único `fase-1-calabouco.html`, nesta mesma pasta `MAGO-DOS-PORTAIS/` (refeita e conferida com screenshot em 2026-12-22, colocada nesta branch em 2026-12-23 a pedido do Ireno pra continuar daqui). Foi feita com o Bambu (Muse), não no Claude Code. Aguarda o veredito do Ireno jogando. Direção combinada com o Ireno: não refazer o jogo do zero — manter mecânica/design/arte aprovada e construir/corrigir a Fase 1 direito na Godot, na arquitetura modular existente, conferindo com screenshot antes de entregar.

## O jogo
- Ação pixel art: mago coleta gemas, solta magia e abre dois portais (arrasto cria o par: início azul, soltar laranja).
- Portal dura 0,8s por padrão (Assist: 1,2/1,6s, sem punir rank), sem contador, sem direção própria. Encostou, atravessou — andando, parado, caindo ou abrindo embaixo de si. Saída com o mínimo de empurrão possível; quem entra parado sai parado.
- Magia: mira automática no inimigo visível mais próximo, só com linha de visão; tiro morre na parede. Sala que dá pra resolver só na magia sem portal é inútil — guardiões têm escudo arcano que só cai por magia pelo portal, tiro devolvido ou queda.
- PC + Mobile, preparado pra console (gamepad, UI navegável). Mobile: analógico só pra andar, PULAR grande, MAGIA em diagonal, HTML gira/preenche a tela sozinho com toque remapeado.

## Lore provisória (mutável, criada pelo Ireno em 2026-12-22)
Rei bom e justo; o conselheiro feiticeiro fez pacto com as trevas, matou o rei com magia negra e implantou tirania. O oráculo profetizou que o usurpador morreria pelas mãos de um mago, então ele prendeu o mago antigo e poderoso no calabouço — não mata porque não consegue, só pode prender por magia. O mago escapa e vai atrás do feiticeiro. Estrutura em aberto: metroidvania de mapa inteiro ou side-scrolling subindo o castelo; decidir depois do calabouço, que é a primeira fase inteira em qualquer caminho (não é uma sala no fim).

## Fase 1 · O Calabouço (especificação do Ireno)
Fase longa de fuga no estilo já trabalhado: cela sem porta (escapa pelo portal), corredores, armadilhas de fogo/espinhos/lava/dardos, fossos, puzzles de caixa no botão e alavanca atrás de pedra runada (só pelo portal), baús de gemas, saída. Parallax com portas/janelas de cela, candelabros, rachaduras, teias, poeira, caveiras, correntes — props espaçados e variados, nada repetido em grade/papel de parede.

## Inimigos (decisões do Ireno)
- Mesmo padrão de características de ataque e tamanhos entre mapas/fases, mudando só a skin (tipo Mario); inimigo novo de verdade entra aos poucos.
- Aranha: inimigo comum, na escala dos outros (gigante parecia boss). Guerreiro caveira: guarda, um pouco maior que o goblin. Morcegos comuns. Cão infernal (Ember Hound, licença comercial com crédito apreciado) aprovado como inimigo comum rápido.
- Olho gigante voador roxo: boss de área (Sala 12, depois do Guardião), vida 18, dois raios por aparição (três + teleporte falso abaixo da metade), pupila só exposta carregando, raio devolvido pelo portal tira 3 e interrompe.
- Cerberus é o boss final (no lugar do cérebro). Nenhuma amostra desenhada foi aprovada como final; não gerar por imagem (frames inconsistentes) nem procurar asset sem o Ireno mandar.
- Baús e bosses dão gemas; inimigo comum não dropa. A cada ~5 gemas desbloqueia habilidade nova (ainda não escolhida).

## Regras de trabalho do Ireno (valem pra qualquer IA)
- Tema/ideia vêm dele; não inventar tema, personagem ou história sem ele definir. Não mexer no jogo sem ele mandar; avançar por portões que ele aprova (amostra primeiro → aprovação → animar/integrar/portar).
- Arte é ~60% do jogo: UM estilo coerente, mesmo tamanho de pixel em tudo (sem mixels), paleta-mestra única, pixel art nativa (nada de vetorial com filtro nem imagem pixelizada como arte final), contraste pra ler a cena. Pesquisar referência antes de desenhar; referência é direção, não cópia. Não usar assets prontos do PIXEL-ART-FRAMEWORK/FROG em outro projeto.
- Só propor o que entrega inteiro; dizer o limite ANTES de construir. Olhar o próprio resultado (screenshot) e auditar contra as regras antes de entregar; versão rápida mudando uma linha não transforma a fase — refazer direito, sem pressa, só mandar conferido.
- Conteúdo novo aprovado entra no jogo existente, no lugar pedido (fase é fase inteira, não sala no fim; nada de joguinho separado).
- Entregar HTML de teste leve, com nome novo pra furar cache, novidade visível no início, pra ele mesmo testar no celular — sem testes extensos antes da entrega.
- Som seco, sem eco; SFX com ataque/impacto, afinados na escala da trilha. Toda música já nasce com forma de parar de verdade (pausa/mudo/vitória/esconder o app silenciam na hora).
- Corrigir só o ponto reclamado e preservar o que já estava aprovado.
