# 20 — Mentes autônomas de mobs e o mundo que respira sem input

Dossiê de **leitura de código**, não de corrida: nenhuma engine rodou aqui e nenhum número
publicado foi re-medido por este arquivo. Entra na fila porque o dono pediu a pauta em
2026-11-22 no prompt que ele mesmo chamou de "Prompt Master — Inteligência Autônoma de Mobs +
Ecossistema Vivo", e o registro vem **antes** de qualquer linha de código (mandato 4 de
[`AGENTS.md`](../../AGENTS.md)). A página foi **escrita** contra a `main` de `99d1167` e
**re-derivada** contra a `main` de `bb13752`, o registro do pouso da 16: os dois `arquivo:linha`
que carregavam a árvore antiga foram re-lidos no arquivo de hoje, e o resto fica da leitura
original porque os arquivos citados não mudaram. A re-derivação é obrigatória porque a 16
**escreveu código**: as árvores de `9b2c65a` são `git rev-parse 9b2c65a:src` =
`64f137bcb1f8e95bd9a64fe7843e4e7b72f7326e` e `:tests` = `88a1541c2f9f6fc3dd0e1d237b3e5656d9eea3c9`,
**diferentes** das do pin `5b519f8` (`30873d664a9577…` e `975eac5a471dc1…`) — a frase desta página,
antes, dizia que eram byte a byte iguais, e isso deixou de ser verdade. O contrato daquela passada
passou a ser o do pin `9b2c65a` — **255 / 0** na suíte e **240 / 0** no runner de reações — e é
**histórico**: quem vale hoje é o do pouso da 24, nomeado no parágrafo abaixo. A razão de pedir um
contrato e não uma re-corrida não mudou, e é ela que se confere: esta página não toca `src/` nem
`tests/` — `git diff --name-only 7d44230 -- src tests` devolve vazio —, então o número do pin da
árvore vale para a árvore resultante **por identidade de árvore**, não por medição nova.

**Re-derivação de 2026-11-26, contra a `main` de `7d44230`.** A leitura acima é de quatro pernas atrás,
e a regra da casa é que citação velha é hipótese: desde `bb13752` pousaram a **12** (o lobo cava —
`fa94cb5`), a **17** (a fila de blocos e o único leitor de `block_changed` — `95d519a`), a **23** com
as Fases 1 e 2 (água com shader, partículas, chuva e o nó `Weather` — `05e8917` e o que veio depois),
a **24** (orçamento de tempo da malharia — `7b8924f`) e as **Fases 1–3 da 22** (oráculo nativo em
processo, crença em quarentena, curva UCB1 por tática). O contrato de referência desta página passa a
ser o do pouso da 24: suíte **278 / 0** e runner de reações **367 / 0** (`EXPECTED_CHECKS` em
[tests/aether_reactions_test.gd:162](../../tests/aether_reactions_test.gd#L162), a asserção em
[` :3303`](../../tests/aether_reactions_test.gd#L3303)), com a queda **16 / 0** e o bake-off **12 / 0**
nos braços A e C. E cinco afirmações desta página deixaram de ser verdade, todas na mesma direção —
**a árvore entregou pieces que a página ainda listava como ausentes**:

| A página dizia | A árvore de `7d44230` tem |
|---|---|
| "Nenhuma célula de mundo é escrita por criatura: os dois `set_block` de gameplay são os do jogador" | **três** escritores: o jogador ([player.gd:737](../../src/entities/player.gd#L737), [`:763`](../../src/entities/player.gd#L763)) e o lobo, que escreve `AIR` ao fim do cavar ([wolf.gd:1204](../../src/entities/wolf.gd#L1204)) |
| "`block_changed` tem zero consumidores em `src/`" | **um** ([block_update_queue.gd:35](../../src/world/block_update_queue.gd#L35), na `attach()` de [` :32`](../../src/world/block_update_queue.gd#L32)) — débito da 17, pago |
| "não existe clima, não existe shader, não existe partícula" | o nó `Weather` com `chuva`/`molhado` rampados e `WEATHER_SEED` ([weather.gd:16](../../src/rendering/weather.gd#L16), [`:28-29`](../../src/rendering/weather.gd#L28-L29)) e a porta `pedir_chuva()` ([`:53`](../../src/rendering/weather.gd#L53)) |
| "desistência vira fator de utilidade **a escrever**" | a curva já existe: `bandit_abrir()` ([mind.gd:199](../../src/ai/mind.gd#L199)), `bandit_vitoria()` ([`:216`](../../src/ai/mind.gd#L216)), `bandit_bonus()` ([`:237`](../../src/ai/mind.gd#L237)) somados pelo escorredor ([utility_scorer.gd:84-87](../../src/ai/utility_scorer.gd#L84-L87)) e abertos pelo lobo na troca de tática ([wolf.gd:873-875](../../src/entities/wolf.gd#L873-L875)) |
| "personalidade sorteada da semente do próprio lobo, nenhum pai contribui" | o acesso já é nomeado: `temperament(t)` ([mind.gd:72](../../src/ai/mind.gd#L72)), lido por três das quatro opções ([wolf.gd:813](../../src/entities/wolf.gd#L813), [`:825`](../../src/entities/wolf.gd#L825), [`:851`](../../src/entities/wolf.gd#L851)) |

Isto **não** encolhe o pedido nem o largo corte: as sete entregas continuam sete, e nenhuma espécie
nova existe hoje (o censo de `src/entities/` é o mesmo, com `falling_block*.gd` no lugar de ave). O que
muda é a **ordem do que se escreve**: onde a página propunha machinery, a árvore já tem o portador, e
machinery nova no lugar de um portador existente é exatamente o que o contrato chama de derivação sem
segundo comprador. Os ponteiros obsoletos do corpo (`main.gd:1075`, `main.gd:475`, `main.gd:133`,
`main.gd:88`, `main.gd:1273`, `main.gd:389`, `main.gd:993`, `wolf.gd:448-449`, `wolf.gd:911`,
`wolf.gd:1239-1254`, `wolf.gd:1312`, `wolf.gd:313`, `mind.gd:17/19-23/24-26/36-38`,
`voxel_body.gd:163`, `aether_reactions_test.gd:64`, `_dens`, `SPAWN_BANDS`, `PACK_LEASH`,
`_spawn_point_ok`) foram re-lidos um a um contra `7d44230` e **corrigidos no corpo** abaixo; o mapa
aritmético deles está no §2 e nos §§ que os citam.

Este é, de longe, o pedido mais largo já registrado: sete entregas (avaliação de alcance,
memória de falha, tabela de espécie, três grupos de criaturas novos, drops, troféu colocável e
os testes disso) tocando seis arquivos que a fila já escreve — `src/entities/wolf.gd`,
`src/main.gd`, `src/world/block_defs.gd`, `src/items/inventory.gd`, `src/ui/hud.gd` e, se a
metade sonora entrar, `src/audio/audio_director.gd`. O que esta página entrega, então, **não é
a lista de desejos**: é o corte. Cada §3 abaixo nomeia a decisão, o braço rejeitado e o número
que reabre o braço. Nada aqui foi escrito para agradar o prompt: três afirmações dele a leitura
devolve diferente (§9), e duas já foram pagas por pernas que pousaram.

**O que o prompt acerta, e é mais grave do que ele diz.** "Drops são fracos / inexistentes":
não são fracos — **não existem**. O `die()` do lobo ([wolf.gd:1324](../../src/entities/wolf.gd#L1324))
escreve BLOOD e FEAR no Éter ([`:1331-1332`](../../src/entities/wolf.gd#L1331-L1332)), arma o timer
de cadáver ([`:1333`](../../src/entities/wolf.gd#L1333), `const CORPSE_SECONDS: float = 6.0` em
[`:40`](../../src/entities/wolf.gd#L40)) e só **então** emite `died` ([`:1334`](../../src/entities/wolf.gd#L1334)).
O sinal tem **dois** consumidores em `src/`, e nenhum deles é um item: `_on_wolf_died`
([main.gd:528](../../src/main.gd#L528) conecta, corpo em [`:1128-1133`](../../src/main.gd#L1128-L1133)) faz
**uma** coisa — `stats["wolves_felled"] += 1` ([`:1133`](../../src/main.gd#L1133), o campo declarado em
[`:89`](../../src/main.gd#L89)) — e o diretor de áudio toca `wolf_died`
([audio_director.gd:219](../../src/audio/audio_director.gd#L219), corpo em
[` :491-492`](../../src/audio/audio_director.gd#L491-L492)). É isso que o §3.8 cobra. Desde a re-derivação de
2026-11-26 há um **terceiro** efeito colateral da morte que a página não citava: `bandit_vitoria()`
([wolf.gd:1345](../../src/entities/wolf.gd#L1345)) fecha a curva da tática que produziu o abate — ou
seja, o matador **já aprende** com a morte de hoje, e é nesse portão que o §3.11 pendura a espécie
nova em vez de abrir um ledger de aprendizado paralelo.

**O que o prompt pede e a árvore já entregou.** "Lobos presos diante de bloco" era a pauta da
**19**, que pousou: hoje o lobo salta contra obstáculo com `body.velocity.y = STEP_JUMP`
([wolf.gd:1259](../../src/entities/wolf.gd#L1259)), com `STEP_JUMP = 7.6` ([`:101`](../../src/entities/wolf.gd#L101))
e o ápice de 1,203 m **escrito no comentário de [`:97-100`](../../src/entities/wolf.gd#L97-L100)**;
e "variedade de vida pelo bioma" tem a metade de baixo pronta desde a **09** — `enum Biome`
([world_gen.gd:214](../../src/world/world_gen.gd#L214)) e `surface_block`
([`:1014`](../../src/world/world_gen.gd#L1014)) — que é exatamente onde a "preferência de habitat"
do §3.5 e as bandas do §3.12 vão buscar o número em vez de inventar um campo.

## 1. Premissas nomeadas

**A. Um corpo que persegue sabe, por número, se a coluna à frente está dentro do seu ápice —
e quando não está, ele para de gastar salto.** Falsificável em headless: montar o jogador sobre
um plinto de duas células e exigir que o lobo (i) **não** dispare o impulso, (ii) conte as
tentativas que fez, (iii) escreva uma crença com o motivo, (iv) mude de estratégia visível em vez
de continuar empurrando a parede. O par anti-farsa (ciclo 3 do contrato) é o degrau de **uma**
célula, que a 19 já verdeou: se a aritmética nova recusar o que a 19 aceita, ela está errada, não
o cenário.

**B. Espécie só existe se muda um número observável por criatura.** Com duas espécies no mundo,
a tabela tem de decidir alcance, cadência, tentativas e drop — e nenhuma das duas pode ser "um
lobo com outro nome". Falsificável: o mesmo cenário com arquétipos diferentes tem de **divergir**
no número de saltos, no raio de fuga e no ledger de drop; se convergir, a tabela é enfeite.

**C. O leito sonoro de pássaro toca sem nenhuma criatura no mundo.** Medido, não lido:
`const AMBIENCE` mapeia `"open": "amb_birds"` ([audio_director.gd:100](../../src/audio/audio_director.gd#L100)),
a cama é escolhida por `_pick_ambience()` ([`:617`](../../src/audio/audio_director.gd#L617)) a cada
`AMBIENCE_PERIOD := 1.0` ([`:36`](../../src/audio/audio_director.gd#L36), aplicado em
[` :253-254`](../../src/audio/audio_director.gd#L253-L254)) e a proveniência é CC0 conferida por SHA
([`docs/audio-provenance.md:27`](../audio-provenance.md#L27), [`:98`](../audio-provenance.md#L98)).
Isto **não** é um defeito do tipo da 19: é uma cama de ambiência, correta como ambiência de campo
aberto. O que ela prova é que o mundo já **promete** céu vivo, e hoje `src/entities/` tem
[wolf.gd](../../src/entities/wolf.gd), [player.gd](../../src/entities/player.gd),
[player_avatar.gd](../../src/entities/player_avatar.gd),
[fp_viewmodel.gd](../../src/entities/fp_viewmodel.gd) e [voxel_body.gd](../../src/entities/voxel_body.gd)
— nenhuma ave, nenhum outro animal.

**D. Matar devolve algo para o inventário, e o que devolve é tabela, não sorteio escondido.**
Falsificável: N mortes de uma espécie produzem um ledger com contagem por item e a chance rara
impressa (não "caiu uma cabeça porque sim"). A premissa incômoda que o prompt não diz: hoje
**item é id de bloco** — `_ids := PackedInt32Array()` ([inventory.gd:29](../../src/items/inventory.gd#L29))
— e não existe entidade de item no chão; os comentários do próprio registro declaram isso
([player.gd:728](../../src/entities/player.gd#L728),
[inventory.gd:130](../../src/items/inventory.gd#L130)).

**E. A mente propõe, as regras dispõem — inclusive para as espécies novas.** Nenhuma decisão de
movimento, alcance, voo ou dano vem do oráculo; a única saída do `MindOracle` que chega a quem
age é narrativa (mandato 2). Falsificável sem tocar no oráculo: o mesmo cenário com o oráculo
nunca consultado devolve a **mesma** sequência de `intent`, e isso já é cobrado hoje porque
`intent` entra no hash do journal ([tick_journal.gd:35](../../src/persistence/tick_journal.gd#L35)).

## 2. Estado real do código (lido, não medido)

- **O pulo já existe e já é condicionado — mas por uma sonda binária, não por aritmética.** A
  árvore de decisão do lobo corre em `_physics_process`
  ([wolf.gd:1215](../../src/entities/wolf.gd#L1215)) e o ramo é `if body.blocked_horizontal and
  _unstick <= 0.0:` ([`:1251`](../../src/entities/wolf.gd#L1251)) → `var degrau :=
  body.can_step_over(want)` ([`:1257`](../../src/entities/wolf.gd#L1257)) → `if body.on_ground and
  degrau:` ([`:1258`](../../src/entities/wolf.gd#L1258)) → impulso
  ([`:1259`](../../src/entities/wolf.gd#L1259)); o `elif not degrau:` ([`:1260`](../../src/entities/wolf.gd#L1260))
  é o **terceiro** ramo, aberto pela 12 com `_dig_arm()` ([`:1266`](../../src/entities/wolf.gd#L1266)).
  Isso importa para o §3.1 mais do que importava em 2026-11-22: a pergunta "subo ou cavoco?" já tem
  **uma** leitura de geometria só (`degrau`), e o comentário de [`:1261-1265`](../../src/entities/wolf.gd#L1261-L1265)
  diz que foi feito para filhote e adulto compartilharem a distância. A aritmética de alcance entra
  **nessa** variável, não ao lado dela. `can_step_over()`
  ([voxel_body.gd:176-181](../../src/entities/voxel_body.gd#L176-L181)) pergunta
  `can_stand_at(feet + (x, 1.0, z))` — altura **fixa de uma célula**, sem ápice, sem gravidade,
  sem `step_up`, e o comentário de [`:166-175`](../../src/entities/voxel_body.gd#L166-L175) já nomeia
  por que o `+1,0` não leva margem. O `STEP_JUMP` é 7,6 com gravidade 24
  ([voxel_body.gd:17](../../src/entities/voxel_body.gd#L17)), o que dá 1,203 m; `step_up` do
  integrador é 0,62 ([`:19`](../../src/entities/voxel_body.gd#L19)). Ou seja: hoje o lobo **acerta
  o degrau de um bloco e recusa parede de duas** — o que falta é a conta que generalize para
  qualquer corpo, mais a contagem de tentativas, mais a memória, mais a troca de estratégia.
- **Contador de tentativas: não existe.** `_unstick` ([wolf.gd:259](../../src/entities/wolf.gd#L259),
  decrementado por frame em [`:1239-1241`](../../src/entities/wolf.gd#L1239-L1241)) é um atraso
  anti-ritmo sorteado em [`:1252`](../../src/entities/wolf.gd#L1252), não uma memória de falha: não
  soma, não expira, não é lido por ninguém além do próprio ramo. O `_detour` ([`:1253`](../../src/entities/wolf.gd#L1253))
  é o desvio cego que ele sorteia junto — e os dois sorteios são **incondicionais por contrato**,
  porque movê-los para dentro de um `if` troca o riacho que
  [tests/simulation_rng_test.gd](../../tests/simulation_rng_test.gd) mede (o comentário de
  [`:1254-1256`](../../src/entities/wolf.gd#L1254-L1256) é a casa dizendo isso). Contar tentativas
  tem de nascer **depois** desses dois sorteios, nunca no lugar deles.
- **Crenças existem, e nenhuma delas é de alcance.** `Mind` tem `episodic`
  ([mind.gd:36](../../src/ai/mind.gd#L36)), `beliefs` ([`:37`](../../src/ai/mind.gd#L37)) e
  `relations` ([`:38`](../../src/ai/mind.gd#L38)), com o `remember()` que os escreve em
  [`:76`](../../src/ai/mind.gd#L76); o lobo grava `scent_blood`/`scent_work`
  ([wolf.gd:641](../../src/entities/wolf.gd#L641)), `hit_land` ([`:786`](../../src/entities/wolf.gd#L786)),
  `saw_player` ([`:964`](../../src/entities/wolf.gd#L964)), `hurt`
  ([`:1314`](../../src/entities/wolf.gd#L1314)), `win` ([`:1341`](../../src/entities/wolf.gd#L1341))
  e `fed` ([`:1350`](../../src/entities/wolf.gd#L1350)). Nenhum desses `kind` fala de altura nem de
  lugar impossível, e a chave `alvo_inalcancavel` do §3.3 não existe em `src/`.
- **Não há tabela de espécie nenhuma.** `SPECIES`, `archetype`, `species` dão **zero** ocorrências
  em `src/`. O que existe é a string `mind.kind = "wolf"` ([mind.gd:29](../../src/ai/mind.gd#L29)),
  semeada em `Mind.new("wolf", p_identity, 1000 + p_identity)`
  ([wolf.gd:317](../../src/entities/wolf.gd#L317)), e o comentário do motor de BT que **promete**
  a regra sem a implementar: "arvore instanciada por arquetype"
  ([bt_tree.gd:2](../../src/ai/behavior/bt_tree.gd#L2)). A promessa documentada está em
  [`docs/design/04-local-ai-architecture.md:44`](../design/04-local-ai-architecture.md#L44)
  ("Nós são instanciados por espécie/archetype, não por entidade") — esta página é a **primeira
  compradora** dela, e é por isso que a tabela entra aqui e não antes. O **furo #24** continua de pé:
  a árvore nasce por *entidade* (`setup()` [wolf.gd:303](../../src/entities/wolf.gd#L303) →
  `_build_tree()` [`:426`](../../src/entities/wolf.gd#L426)), não por arquétipo.
- **Personalidade já pondera, mas só dentro de quatro opções — e por acesso nomeado.**
  `_scorer.add_option` existe para `flee` ([wolf.gd:810](../../src/entities/wolf.gd#L810)),
  `hunt` ([`:822`](../../src/entities/wolf.gd#L822)), `investigate` ([`:848`](../../src/entities/wolf.gd#L848))
  e `patrol` ([`:860`](../../src/entities/wolf.gd#L860)); três delas leem `mind.temperament()`
  ([`:813`](../../src/entities/wolf.gd#L813), [`:825`](../../src/entities/wolf.gd#L825),
  [`:851`](../../src/entities/wolf.gd#L851)) e a chamada do escorredor já leva a curva na mão
  (`{"bandit": mind}` em [`:867`](../../src/entities/wolf.gd#L867)); a árvore tem seis Actions e seis
  Conditions construídas uma vez em `_build_tree()` ([`:426`](../../src/entities/wolf.gd#L426)) e
  o orçamento é o `SubtreeGuard` de **400 µs** ([`:452-453`](../../src/entities/wolf.gd#L452-L453),
  classe em [bt_tree.gd:117](../../src/ai/behavior/bt_tree.gd#L117), default 250 µs em
  [`:120`](../../src/ai/behavior/bt_tree.gd#L120)). Cercar **não** é folha: sai de `_seat_point()`
  ([wolf.gd:552](../../src/entities/wolf.gd#L552)) dentro da perseguição
  ([`:518`](../../src/entities/wolf.gd#L518)) — o que importa para o §3.4, porque a "mudança de
  estratégia" pedida pelo prompt já tem onde morar.
- **Os insumos da aritmética de alcance já estão no código, lidos para outra coisa.** O topo da
  coluna é consultado por `world.gen.surface_height(...)` em
  [wolf.gd:420](../../src/entities/wolf.gd#L420), [`:688`](../../src/entities/wolf.gd#L688) e
  [`:737`](../../src/entities/wolf.gd#L737), com o aviso escrito em
  [`:1034`](../../src/entities/wolf.gd#L1034) de quando ele **não** serve; a visada custa e por isso
  é condicionada a 30 m ([`:934`](../../src/entities/wolf.gd#L934)). O alcance do degrau **já é uma
  função do corpo** — `step_reach() = max(dims.x, dims.z) * 0,5 + 0,6`
  ([voxel_body.gd:162-163](../../src/entities/voxel_body.gd#L162-L163)) com o comentário dizendo que
  é ela que filhote e adulto devem ler — o que encolhe o §3.1: o que falta não é o *reach*, é o
  **ápice** comparado a ele. Não existe **pathfinding**
  nenhum: grep de `NavigationAgent` / A\* em `src/` devolve zero, e o comentário de
  [coords.gd:4](../../src/world/coords.gd#L4) diz que a rede e o pathfinding *vão* depender do
  sistema de coordenadas, não que dependem hoje. "Contornar", portanto, é steering + reeleição de
  alvo, não rota.
- **Censo e RNG da sessão são da matilha, e só dela.** `WOLF_COUNT := 5`
  ([main.gd:9](../../src/main.gd#L9)), `CENSUS_CAP := 12`
  ([`:18`](../../src/main.gd#L18)) com a conta da casa escrita no comentário de
  [`:10-17`](../../src/main.gd#L10-L17) — **12 × 400 µs = 4,8 ms dos 50 ms do passo** —, a fila de
  respawn `_respawn_queue` com `RESPAWN_DELAY := 45.0` ([`:30`](../../src/main.gd#L30)), o sorteio
  por `_population_rng` ([`:104`](../../src/main.gd#L104)), as bandas
  `SPAWN_BANDS` ([`:637`](../../src/main.gd#L637)) e o predicado `_spawn_point_ok()`
  ([`:849`](../../src/main.gd#L849)) com `SAFE_SPAWN_DIST := 32.0` ([`:24`](../../src/main.gd#L24)).
- **Desde a 16, a matilha tem toca — e isso muda o §3.9, não o resto.** O que não existia quando a
  página foi escrita e existe agora: `var _dens: Array = []` ([main.gd:149](../../src/main.gd#L149),
  "criada uma vez e só cresce"), `den_components()` ([`:759`](../../src/main.gd#L759)) exposto em
  `diagnostics()["den_components"]` ([`:1458`](../../src/main.gd#L1458)), o pedido de spawn carrying
  a toca (`_place_request(for_den)` [`:791`](../../src/main.gd#L791), `_entrada()`
  [`:828`](../../src/main.gd#L828)) e a pertença por entidade — `var den: int = -1`
  ([wolf.gd:186](../../src/entities/wolf.gd#L186)), gravado e lido no disco
  ([`:1388`](../../src/entities/wolf.gd#L1388), [`:1421`](../../src/entities/wolf.gd#L1421)). Consequência
  para esta perna: **espécie nova não pode herdar o censo da matilha por cima das tocas** — o teto de
  aves nasce ao lado de `_dens`, não dentro dele, e a `BIRD_CAP` do §3.6 é checada contra
  `den_components()` e não contra um número de lobos. Consequência para a leitura antiga: a mordaca
  `PACK_LEASH` de 18 m ([`:646`](../../src/main.gd#L646)) deixou de ter `_pack_leash()` como centro —
  a função não existe mais em `src/`, e o centro lido hoje é a própria entrada da toca
  ([`_entrada()`](../../src/main.gd#L828-L832)).
  **a boca da toca é derivada de `world.edits`**
  ([dossiê 27 §3.3](27-boca-da-toca.md)), então espécie nova que precise de abrigo lê edições, não
  ganha campo novo no save.
- **Item é id de bloco, e o espaço livre do registro é conhecido.** `enum Block` cobre 0–8 e
  19–22 ([block_defs.gd:10-24](../../src/world/block_defs.gd#L10-L24)), `COUNT = 23`
  ([`:37`](../../src/world/block_defs.gd#L37)); ids **9–18 estão reservados por documento**, com
  nomes, durezas e tiles na tabela de
  [`docs/design/10:188-197`](../design/10-world-layers-and-block-physics.md#L188-L197) e o enum no
  [`:237-239`](../design/10-world-layers-and-block-physics.md#L237-L239)
  (DEEPSLATE 9, GRAVEL 10, LAVA 11, BEDROCK 12, POWDER_SNOW 13, ANVIL 14, ROCK_LOOSE 15,
  TORCH 16, PLANT 17, SLAB 18). **Leitura de 2026-11-26, com a régua na mão:** a 17 pousou **sem**
  gastar o 18 — `grep -rn "SLAB\|PLANT" src` devolve três ocorrências, nenhuma delas um id do registro
  ([voxel_body.gd:173](../../src/entities/voxel_body.gd#L173) é o comentário "se um dia existir SLAB",
  e as outras duas são constantes de emissor de chuva em
  [rain_fx.gd:38-39](../../src/rendering/rain_fx.gd#L38-L39)); a 18 ainda não abriu, e o que ela
  acrescentou à fila foi o `PLANT` 17. O que a 17 gastou de `block_defs` foi a **tabela de
  gravidade** — `static var _gravity: PackedByteArray`
  ([block_defs.gd:84](../../src/world/block_defs.gd#L84), os `+18/−0` do pouso) — não um id. Drop de
  criatura, se vier como bloco, **não pode** ocupar a reserva 9–18: entra a partir de 23, e a
  numeração dos §§3.7 e 3.13 respeita isso.
- **A forma de um item não-cúbico não existe.** A malharia emite cubos; o atlas é gerado por uma
  função por tile com `ATLAS_SEED = 20260116` ([voxel_atlas.gd:7](../../src/world/voxel_atlas.gd#L7),
  [`:14`](../../src/world/voxel_atlas.gd#L14)), e a tabela de shapes para poste/cruzeta está
  declarada `[OPEN]` no próprio doc
  ([`docs/design/10:226-227`](../design/10-world-layers-and-block-physics.md#L226-L227)). É a mesma parede
  que o **dossiê** 18 escreveu na própria página para o `PLANT` — id que ainda não está registrado
  ([`block_defs.gd:10-24`](../../src/world/block_defs.gd#L10-L24) não tem o 17): ou o troféu é face Alpha
  num cubo registrado, ou a
  forma fica `[OPEN]` e dita. Uma peça nova da árvore **não** muda isso: o `Draw.ALPHA`
  ([block_defs.gd:31-35](../../src/world/block_defs.gd#L31-L35)) é a classe de desenho que a água e as
  folhas já usam, e é ela que um troféu colocável vai pedir — cubo com face Alpha, não malha nova.
- **O Éter tem três canais, e a morte já usa dois deles.** `enum Channel { WORK, BLOOD, FEAR,
  COUNT = 3 }` ([aether_field.gd:9](../../src/world/aether_field.gd#L9)); **canal de morte não
  existe** e é a pauta do dossiê 03. `EchoLedger`, que o prompt trata como peça a "registrar", é
  `[TARGET]` de P6: aparece em [`docs/design/02-innovations.md:22`](../design/02-innovations.md#L22)
  e [`:132`](../design/02-innovations.md#L132), zero ocorrências em `src/`.
- **O que muda sozinho hoje é o Éter, os corpos, a chuva e uma célula de cada vez — não mais só o
  jogador.** Difusão a 4 passadas/s (`AETHER_PERIOD := 0.25`, [main.gd:27](../../src/main.gd#L27)),
  recolha de cadáver 1×/s (`CORPSE_CHECK_PERIOD := 1.0`, [`:31`](../../src/main.gd#L31), corpo
  [`:1046`](../../src/main.gd#L1046)), clima com rampa própria e semente fixa
  (`WEATHER_SEED` [weather.gd:16](../../src/rendering/weather.gd#L16), estado em
  [`:28-29`](../../src/rendering/weather.gd#L28-L29), integrada por
  [`:62`](../../src/rendering/weather.gd#L62)) e malha com **duas** grandezas desde a 24:
  `MESH_BUDGET := 2` ([`:28`](../../src/main.gd#L28), usado em [`:450`](../../src/main.gd#L450)) e
  `MESH_FRAME_BUDGET_US = 8000` ([voxel_world.gd:55](../../src/world/voxel_world.gd#L55), perguntado
  em [`:797`](../../src/world/voxel_world.gd#L797) **e** em [`:812`](../../src/world/voxel_world.gd#L812)).
  **A frase antiga desta bala está superada**: não são mais "os dois `set_block` de gameplay do
  jogador" — o lobo remove voxel ao fim do cavar ([wolf.gd:1204](../../src/entities/wolf.gd#L1204),
  com o custo de malha que a 12 mediu no runner) e a fila da 17 escreve o bloco que pousa
  ([block_update_queue.gd:35](../../src/world/block_update_queue.gd#L35) →
  [falling_block_spawner.gd](../../src/entities/falling_block_spawner.gd)). Consequência direta para
  o §3.8: **existe hoje um caminho de escrita em massa com teto e fila**, e criatura que escrevesse no
  mundo teria de passar por ele, não chamar `set_block` cru.
- **O HotSet/LOD do doc 04 é alvo, não orçamento.** A escada HOT ≤48 / WARM ≤256 / AMBIENT ~2000
  está em [`docs/design/04:108-125`](../design/04-local-ai-architecture.md#L108-L125) e o corte por
  salience em [`:120`](../design/04-local-ai-architecture.md#L120); o `budget_governor.gd` que a
  seção nomeia **ainda não existe na `main`** — quem o escreve é a Fase 4 da 22, que está em worktree
  próprio com `src/tools/` fora da árvore de `7d44230` (`ls src` não tem `tools/`), e o contrato
  registra que **não há LOD por distância** — os lobos vivos avaliam a árvore a cada tick, perto ou
  longe. Quem paga o custo hoje é o teto de censo (12) e o `SubtreeGuard` de 400 µs. Isto é o que a
  fila decide: se a Fase 4 da 22 pousar **antes** desta perna, o §3.6 passa a reusar o governor em
  vez de criar o `BIRD_CAP` — e é por isso que a posição da 20 na fila serializada não é capricho.

## 3. O que a peça exige

### 3.1 O predicado de alcance, e onde ele mora

Exigência: uma função que responda, com número, "a coluna que eu quero alcançar está dentro do
que este corpo sobe?". **A árvore de `7d44230` já tem metade disso, e a metade que tem é uma
cláusula contra a página.** `step_reach()`
([voxel_body.gd:162-163](../../src/entities/voxel_body.gd#L162-L163)) devolve
`maxf(dims.x, dims.z) * 0.5 + 0.6`, e o comentário de
([`:156-161`](../../src/entities/voxel_body.gd#L156-L161)) diz por escrito que quem decide qual
célula está na frente — "o pulo daqui e a escavacao do lobo" — tem de ler **este** número "e nao um
segundo parecido", porque "`dims` e o que diz quanto um filhote de corpo 0,45 alcanca, e uma formula
copiada em outro arquivo deixaria de mudar com ele". O ramo de desemperto obedece: `can_step_over(want)`
é chamado em [wolf.gd:1257](../../src/entities/wolf.gd#L1257) e o **terceiro** ramo do mesmo `if` — o
cavar, da perna 12 — re-afirma a cláusula na própria frase
([`:1261-1265`](../../src/entities/wolf.gd#L1261-L1265), com `voxel_body.gd:162` citado nominalmente).
**Alcance horizontal, portanto, já é uma pergunta só.** Esta página foi escrita contra `bb13752`,
onde a função ainda não existia; quem a escreveu foi a 12, que pousou depois.

O que **não** existe é a pergunta **vertical**: nenhuma função devolve "quantas células acima este
corpo limpa". `can_step_over` pergunta sempre e somente a célula de `+1.0`
([voxel_body.gd:181](../../src/entities/voxel_body.gd#L181)), e o ápice do impulso — `STEP_JUMP` de
`7.6` ([wolf.gd:101](../../src/entities/wolf.gd#L101)) contra a gravidade de `24.0` do corpo
([voxel_body.gd:17](../../src/entities/voxel_body.gd#L17)) — vale 1,203 m e **só vive num comentário**
([wolf.gd:97-100](../../src/entities/wolf.gd#L97-L100)). Ninguém lê esse número em `src/`.

- **Braço A (escolhido primeiro): a pergunta nova mora no corpo, ao lado da que já existe** — um
  `clearance()` em `VoxelBody`, derivado de `STEP_JUMP` + `gravity` + `dims` do próprio corpo,
  consumido como **segunda** pergunta pelo ramo de
  [wolf.gd:1251-1266](../../src/entities/wolf.gd#L1251-L1266) quando o `+1.0` de `can_step_over`
  devolve falso. Um comprador, zero arquivos novos, nenhuma fórmula duplicada.
- **Braço B (rejeitado — e era o que a página escolhia): `_reach_estimate()` dentro de `Wolf`.**
  Rejeitado pelo motivo que a própria árvore escreveu: seria o segundo número de alcance lido de
  `dims` por fora, exatamente o veto de `voxel_body.gd:158-161`. A escolha de `bb13752` era correta
  contra `bb13752`; deixou de ser quando a 12 pôs a porta no corpo.
- **Braço C (o módulo `src/ai/reach.gd` do prompt) continua rejeitado** por regra da casa —
  *generalize no segundo chamador, não no primeiro*
  ([`AGENTS.md`](../../AGENTS.md), "Anti-bloat"). **O número que o reabre:** o dia em que um corpo
  que **não** é `VoxelBody` precisar da mesma conta (a ave do §3.6, se a resposta de voo pedir
  alcance) ou o urso do dossiê **28** com `dims` próprios e outro impulso. Aí `step_reach()` +
  `clearance()` deixam de ser método de corpo e passam a função de módulo com `dims` e `gravity` por
  entrada — extração, não criação.

### 3.2 As três alturas, e o que a aritmética muda de fato

Hoje a sonda responde "cabe uma célula?" e o comentário sabe que o ápice é 1,203 m
([wolf.gd:97-100](../../src/entities/wolf.gd#L97-L100)). O `+1.0` não é descuido: o comentário de
([voxel_body.gd:169-174](../../src/entities/voxel_body.gd#L169-L174)) explica que a célula do grid é
de exatamente uma unidade e que "uma margem de 0,05 custaria ao lobo, que mede 0,95, a propria celula
de 1,00 em que ele cabe", e fecha com a cláusula que esta perna **não** gasta: "Se um dia existir
SLAB de meia altura (id 18 reservado no registro de blocos), esse 1,0 vira pergunta do `BlockDefs`,
nao constante daqui". A perna 17 pousou **sem** gastar o 18 — o `enum Block` de
[block_defs.gd:10-23](../../src/world/block_defs.gd#L10-L23) continua cobrindo 0–8 e 19–22 —, então a
cláusula
continua em aberto e o dono dela é quem escrever o `SLAB`, não esta página. A aritmética nova não muda
o degrau de 1 m — a 19 já verdeou isso — e sim **três casos** que hoje são decisão por sorte de
geometria:

1. **plinto de duas células** (2,00 m > 1,203 m): recusa calculada, sem impulso gasto;
2. **degrau com altura entre as duas** (talude com bloco solto a 1,5 m): hoje o `can_step_over`
   de `+1.0` devolve falso e o lobo **empurra a parede** sem nunca saber que não alcança;
3. **corpo menor** (filhote, ave em pouso): o alcance **horizontal** já muda com `dims`
   ([voxel_body.gd:162-163](../../src/entities/voxel_body.gd#L162-L163)) e o **vertical não** —
   `STEP_JUMP` é constante de espécie ([wolf.gd:101](../../src/entities/wolf.gd#L101)), aplicada
   igualmente ao filhote de corpo 0,45 (`PHASE_SCALE` [`:89`](../../src/entities/wolf.gd#L89)) e ao
   adulto. Então hoje o ápice é por **espécie**, não por **corpo** — e é exatamente aí que a tabela
   do §3.5 tem de entrar, porque "mais forte, mais pesado, conforme a natureza dele" é um número de
   impulso, não um adjetivo.

### 3.3 Tentativas, desistência legível e memória

- **Contador por alvo, não por corpo:** `_reach_tries` zera quando o alvo muda de coluna. Teto por
  arquétipo (lobo adulto: 3; criatura cautelosa: 1; curiosa: 5), lido de `personality`
  ([mind.gd:31-35](../../src/ai/mind.gd#L31-L35)) com os três eixos já sorteados da semente na
  construção ([`:67-69`](../../src/ai/mind.gd#L67-L69)) e a porta de leitura `temperament(t)`
  ([`:72-73`](../../src/ai/mind.gd#L72-L73)) — sem RNG nova, porque o riacho é um débito lido, não um
  convite. **A página escrita contra `bb13752` tratava `personality` como sorteado e fixo; não é.**
  `remember()` ([`:76-83`](../../src/ai/mind.gd#L76-L83)) chama `_drift()`
  ([`:87-95`](../../src/ai/mind.gd#L87-L95)) e o comentário dele é a regra da casa em uma linha:
  "experiencia muda quem a criatura e, nao so o que ela sabe" — `hurt` sobe `caution` em
  `0.025 × |magnitude|` e derruba `aggression` em `0.010`, `win` sobe `aggression` em `0.020`, `fed`
  derruba `curiosity` em `0.010`. Consequência para esta perna, e ela é o oposto de um pedido de
  código novo: **o teto de tentativas lido de `caution` é uma grandeza que se move sozinha**, então a
  tabela de espécie do §3.5 dá a **base e a banda**, nunca o valor final — e um lobo que apanhou
  duas vezes na mesma coluna já é, por construção, um lobo que tenta menos.
- **Desistência escrita como crença**, não como log nem como campo na mão: a chave
  `"alvo_inalcancavel:<celula>"` entra por `reinforce(p_id, p_delta, p_source, p_tick)`
  ([mind.gd:129-138](../../src/ai/mind.gd#L129-L138)), que é o único escritor de `beliefs` da casa e
  já cria o dicionário com o formato `{confidence, source, visto_em, vezes}`
  ([`:132`](../../src/ai/mind.gd#L132), declarado em [`:37`](../../src/ai/mind.gd#L37)); o journal já
  hashiza crenças ordenadas por chave
  ([tick_journal.gd:29-35](../../src/persistence/tick_journal.gd#L29-L35)). Isso é o que o prompt
  chama de "ali é alto demais", e é a única forma de ele sobreviver ao tick seguinte. Escrever
  `beliefs[...]` direto violaria o "não montar premissa escrevendo campo na mão" do contrato.
- **A crença tem de fechar o comportamento**, senão é decoração: com ela ativa, a *utilidade* de
  `hunt` contra aquele alvo cai — o que é um braço do §3.4, não um campo novo. **E a crença não é
  redundante com o bandit que já existe.** `Mind` tem hoje uma curva UCB1 por **tática**
  (`bandit_abrir` [mind.gd:199](../../src/ai/mind.gd#L199), `bandit_vitoria`
  [`:216`](../../src/ai/mind.gd#L216), `bandit_bonus` [`:237`](../../src/ai/mind.gd#L237), conectada
  no escore em [`wolf.gd:867`](../../src/entities/wolf.gd#L867) pela chave `"bandit": mind`), e ela responde
  "esta **estratégia** vem vencendo?" — não "esta **coluna** é alcançável?". As duas grandezas têm
  chave diferente (tática × célula), então a crença de alcance continua sendo a única peça que sabe
  *onde*. O que muda é o §3.4: a troca de estratégia **já tem** um comprador de aprendizado, e esta
  perna não escreve segunda curva.

### 3.4 Troca de estratégia sem folha nova

O prompt lista "cercar, esperar, uivar para a alcateia". O que a árvore já faz: cercar
(`_seat_point` [wolf.gd:552](../../src/entities/wolf.gd#L552)), vir ao último avistamento
(`_leaf_stalk` [`:558`](../../src/entities/wolf.gd#L558)), seguir rastro
([`_leaf_investigate`:571](../../src/entities/wolf.gd#L571), com o poleiro de rastro em
`_scent_seat` [`:623`](../../src/entities/wolf.gd#L623)) e patrulhar
([`_leaf_wander`:656](../../src/entities/wolf.gd#L656)). Uivo existe como **som** (EVENTS `"howl"`
[audio_director.gd:59](../../src/audio/audio_director.gd#L59), tocado em
[` :530`](../../src/audio/audio_director.gd#L530) quando `intent` é `patrol`/`investigate`, com
`HOWL_COOLDOWN`) e como asset `wolf_howl.ogg`, mas **não** existe como sinal de chamada entre lobos:
o diretor **lê** `wolf.intent` e nunca escreve nada — é a direção da regra "a mente propõe, as regras
dispõem" ao contrário do pedido, e é por isso que a alcateia que o prompt imagina ainda não tem
ouvido. Decisão escrita antes do código:

- **A (escolhido): reeleição de alvo pela utilidade**, sem `Selector` nova. A crença de
  inalcançabilidade entra como fator nas quatro opções existentes
  ([`:810`](../../src/entities/wolf.gd#L810), [`:822`](../../src/entities/wolf.gd#L822),
  [`:848`](../../src/entities/wolf.gd#L848), [`:860`](../../src/entities/wolf.gd#L860)) e o lobo
  passa de `hunt` para `stalk`/`patrol` **por número**, visível em `intent` — que é exatamente o
  campo que o journal hashiza ([tick_journal.gd:35](../../src/persistence/tick_journal.gd#L35)),
  então a mudança é observável sem HUD.
- **B (não escolhido agora): o uivo como convocação** — custo: sinal novo entre lobos, um `intent`
  novo (o convocado tem o que responder) e `intent` entra no hash. Só reabre com o A verde e o dono
  pedindo alcateia auditiva.

### 3.5 A tabela de espécie entra com o segundo comprador

`SpeciesDef` — nome da casa, no estilo de [`block_defs.gd:132-146`](../../src/world/block_defs.gd#L132-L146)
e [`recipes.gd:31-43`](../../src/items/recipes.gd#L31-L43): dados construídos **uma vez**, nomes e
propriedades em código, sem arquivo `.tres` novo. Campos, todos derivados do que a árvore já
lida:

| Campo | De onde sai hoje |
|---|---|
| `dims`, `speed`, `step_jump`, `apice` | `DIMS` [wolf.gd:96](../../src/entities/wolf.gd#L96), `STEP_JUMP` [`:101`](../../src/entities/wolf.gd#L101), gravidade [voxel_body.gd:17](../../src/entities/voxel_body.gd#L17) |
| `reach`, altura da sonda | `step_reach()` [voxel_body.gd:162-163](../../src/entities/voxel_body.gd#L162-L163) — **já existe, já é a pergunta única**; a vertical do §3.1 é a que falta |
| `tries`, `cautela` | base `personality` [mind.gd:31-35](../../src/ai/mind.gd#L31-L35), banda sorteada [`:67-69`](../../src/ai/mind.gd#L67-L69), **deriva por experiência** [`:87-95`](../../src/ai/mind.gd#L87-L95) → a tabela declara base e banda, não valor final |
| `agressao`, `forca` (o "mais agressivos, mais fortes" do pedido) | agressão é `temperament("aggression")` [mind.gd:72](../../src/ai/mind.gd#L72), lido nas folhas em [wolf.gd:813](../../src/entities/wolf.gd#L813), [`:825`](../../src/entities/wolf.gd#L825), [`:851`](../../src/entities/wolf.gd#L851) — **e já tem porta de escala**: `bite_damage()` devolve `BITE_DAMAGE * PHASE_SCALE[phase]` ([` :342-343`](../../src/entities/wolf.gd#L342-L343), `BITE_DAMAGE := 8.5` em [`:24`](../../src/entities/wolf.gd#L24)) e `max_hp()` a mesma conta ([`:334`](../../src/entities/wolf.gd#L334)). **Força de espécie entra por esse multiplicador, não por uma constante nova.** O dano do jogador é outro número: `ATTACK_DAMAGE := 14.0` ([player.gd:51](../../src/entities/player.gd#L51)) |
| `habitat` | `biome_of` [world_gen.gd:978](../../src/world/world_gen.gd#L978), `biome_at` [`:994`](../../src/world/world_gen.gd#L994), `surface_block` [`:1014`](../../src/world/world_gen.gd#L1014), com o `enum Biome` de quatro valores [`:214`](../../src/world/world_gen.gd#L214) |
| `drops` | nada — é o §3.8, e a cabeça é o §3.13 |
| flags `voa`/`nada`/`pousa`/`foge_de_humano` | nado do lobo existe ([wolf.gd:1224-1229](../../src/entities/wolf.gd#L1224-L1229), `SWIM_RISE` [`:147`](../../src/entities/wolf.gd#L147), `SWIM_BUOYANCY` lido em [`:1223`](../../src/entities/wolf.gd#L1223)); voo não existe em lugar nenhum |

A regra de instanciação é a do doc 04 [`:44`](../design/04-local-ai-architecture.md#L44): a
**árvore é por arquétipo**, o estado é por entidade. Medir isso é o gate
`arvore_por_arquetype` do §5 — contar nós criados por spawn contra nós criados por tick, porque
o `Dictionary` do blackboard ainda é literal inline no tick
([wolf.gd:923](../../src/entities/wolf.gd#L923): `_tree.tick({"wolf": self, ...})`) e cada `Wolf`
ainda chama `_build_tree()` no próprio `setup()` — **o furo #24 continua aberto**, e a tabela de
espécie não o fecha sozinha: ela dá o dado que uma árvore por arquétipo consumiria.

### 3.6 Aves: bando com teto, mente só quando acorda

- **Teto numérico antes de qualquer folha:** o passo de simulação divide 50 ms com
  `HZ = 20` e `MAX_STEPS_PER_FRAME = 5` ([sim_clock.gd:5-7](../../src/core/sim_clock.gd#L5-L7)) e a
  conta da casa é 12 mentes × 400 µs = 4,8 ms — o `CENSUS_CAP := 12`
  ([main.gd:18](../../src/main.gd#L18)) mora num comentário que **ele mesmo** diz que é teto de
  censo, não orçamento liberado ([`:10-17`](../../src/main.gd#L10-L17)), e os 400 µs são o
  `SubtreeGuard` do lobo ([wolf.gd:452-453](../../src/entities/wolf.gd#L452-L453)), não uma regra da
  ave. Um bando de 24 aves rodando BT + utilidade **dobraria a soma com o censo de lobos parado**.
  A decisão é explícita: ave fora do horizonte corre **steering apenas**, sem `_tree.tick`, sem
  `_scorer`; dentro do horizonte (o mesmo 30 m já usado na visada,
  [wolf.gd:934](../../src/entities/wolf.gd#L934)) acorda e passa a ter mente. Isso é o HotSet do
  doc 04 [`:108-125`](../design/04-local-ai-architecture.md#L108-L125) **em versão mínima e com
  número**, não o HotSet prometido — o agregado continua `[TARGET]` e pertence ao dossiê 04.
- **O teto tem dono, e o comprador dele pode chegar antes desta perna.** A fila serializada coloca a
  **22 Fase 4** (LOD/orçamento do oráculo) antes da 20. Se ela pousar primeiro e publicar um
  governor com números no `diagnostics()`, esta perna **reusa o governor** e escreve a curva de
  acordar/dormir em cima dele; um `BIRD_CAP` solto ao lado de um orçamento com nome é exatamente a
  segunda régua que o contrato desta casa veta. Se a 22 Fase 4 **não** pousar antes, a perna 20
  escreve o teto da ave como constante própria, na classe que hospeda o bando, com o número do
  §4 — e nada de `budget_governor.gd`, que continua peça que nenhum documento de `src/` tem.
- **Ave não entra na lista que o censo do lobo guarda.** `CENSUS_CAP` é perguntado contra
  `wolves.size()` no nascimento ([main.gd:591-593](../../src/main.gd#L591-L593)) e contra o load
  ([`:1210-1213`](../../src/main.gd#L1210-L1213)); se a ave entrar ali, o teto de lobos passa a
  recusar **galinhas** e a recusa impressa passa a mentir sobre o que recusou. Ver §3.9.
- **Voo não é física nova:** corpo no chão existe; nada voa. `voa` quer dizer "y alvo acima do
  topo da coluna + altura de voo, sem colisão de apoio" e é decidido no §3.6.a com a checagem
  `passaro_nao_anda_no_chao`. Sem gravidade própria por corpo, a ave é um corpo que cai — então o
  caminho mínimo é a ave não usar `VoxelBody` no ar, e isso **tem de ser dito antes**, não depois
  de ver a galinha quicando.
- **Pouso:** `LEAVES` é id 7 ([block_defs.gd:18](../../src/world/block_defs.gd#L18)) e a copa é
  gerada; o poleiro é uma célula de `LEAVES` lida, não um ponto sorteado no ar.
- **Som:** não há asset de vocalização de ave. `assets/audio/sfx/` tem passo, lavra, quebra,
  colocação, `hit_flesh`, `splash`, `swing`, `ui` e o conjunto de lobo; o único pássaro do
  repositório é a **cama** `amb_birds` ([`docs/audio-provenance.md:98`](../audio-provenance.md#L98)).
  Ave que chia exige compra CC0 com SHA no registro de proveniência e ganho medido em
  `assets/audio/levels.json` (mandato 8) — **não é decisão de código** e por isso a metade sonora
  da entrega fica `[OPEN]` nesta pauta. O que a ave entrega **agora** é presença, voo, fuga e
  drop; o silêncio dela é honesto, o som inventado não seria.

### 3.7 Itens: ou o registro ganha ids, ou o inventário ganha um tipo

- **Braço A (escolhido primeiro): ids novos a partir de 23** — `MEAT`, `FEATHER`,
  `FEATHER_COLOR`, `HEAD_WOLF`, `HEAD_CHICKEN`, `HEAD_DUCK` —, entrando na tabela que `init_tables()`
  constrói **uma vez** ([block_defs.gd:89](../../src/world/block_defs.gd#L89); os blocos de nomes e
  durezas vão até [`:147`](../../src/world/block_defs.gd#L147)). A página contava "sete tabelas"; o
  registro tem **dez portas de leitura** nomeadas, e cada id novo precisa de decisão em todas:
  `is_solid` ([`:168`](../../src/world/block_defs.gd#L168)), `is_opaque`
  ([`:172`](../../src/world/block_defs.gd#L172)), **`has_gravity`
  ([`:178`](../../src/world/block_defs.gd#L178))**, `draw_of`
  ([`:183`](../../src/world/block_defs.gd#L183)), `stack_max`
  ([`:188`](../../src/world/block_defs.gd#L188)), `drop_of`
  ([`:193`](../../src/world/block_defs.gd#L193)), `hardness`
  ([`:198`](../../src/world/block_defs.gd#L198)), `display_name`
  ([`:202`](../../src/world/block_defs.gd#L202)), `tile_for`
  ([`:209`](../../src/world/block_defs.gd#L209)), `swatch`
  ([`:260`](../../src/world/block_defs.gd#L260)) — e `default_hotbar_blocks()`
  ([`:282`](../../src/world/block_defs.gd#L282)) **não** ganha item: um troféu não nasce na barra do
  jogador, isso é mudança de UI sem pedido. Vem com a propriedade que o prompt quer de graça: **é
  colocável**, porque colocar é `set_block` do slot selecionado
  ([player.gd:763](../../src/entities/player.gd#L763)).
- **A cláusula que a perna 17 acrescentou, e ela é uma armadilha de gate.** `has_gravity` existe
  porque agora há **fila de atualização de bloco** com a 17 como única dona
  ([block_update_queue.gd:35](../../src/world/block_update_queue.gd#L35)); um bloco de troféu que
  caísse na classe de gravidade entraria no pipeline de areia e o gate da 17
  (`tests/block_physics_test.gd`, **16 checagens**) passaria a medir um bife pendurado num grão.
  **Troféu é `has_gravity` falso e `is_solid` falso**, e isso é decisão escrita antes da linha.
- **A forma, com o material que a árvore tem.** Hoje há **três** superfícies por chunk —
  `_mat_opaque` (um `ShaderMaterial`, [voxel_world.gd:73](../../src/world/voxel_world.gd#L73),
  criado em [`:596`](../../src/world/voxel_world.gd#L596)), `_mat_water`
  ([`:74`](../../src/world/voxel_world.gd#L74), criado em [`:597`](../../src/world/voxel_world.gd#L597)) e
  `_mat_glass` ([`:75`](../../src/world/voxel_world.gd#L75), corpo em
  [`:601-607`](../../src/world/voxel_world.gd#L601-L607)) — commitidas por índice em
  [`:1030-1034`](../../src/world/voxel_world.gd#L1030-L1034), e uma face `Draw.ALPHA` vai **para o grupo
  do vidro** ([`:1002-1004`](../../src/world/voxel_world.gd#L1002-L1004)). Então um troféu Alpha não pede
  material novo: herda o do vidro, com o `roughness` de `0.25` dele e a banda de indiferença que é o
  **furo #48**. Quarto grupo de surface é outro preço — o comentário de
  [`:1027-1029`](../../src/world/voxel_world.gd#L1027-L1029) existe justamente porque índice de surface
  errado passa quieto na suíte de triângulos. **Escolha: reusar Alpha/vidro, e dizer que o troféu é
  do mesmo pano da janela.** O tile novo entra **por último** no atlas, senão o `ATLAS_SEED`
  compartilhado ([voxel_atlas.gd:7](../../src/world/voxel_atlas.gd#L7)) reescreve os tiles pinados
  das capturas.
- **Braço B (rejeitado agora): tipo de item fora do mundo.** Custo: `inventory.gd` inteiro troca
  a identidade de `int` para uma chave própria, `kit_counts()` ([inventory.gd:51](../../src/items/inventory.gd#L51))
  muda, o HUD e o painel de craft mudam, e a chave do save muda de forma — `FORMAT_VERSION`
  ([tick_journal.gd:4](../../src/persistence/tick_journal.gd#L4)) é conversa de versão, não de
  implementação. Reabre **só** se o dono pedir item que não é lugar-none no mundo (poção, semente,
  comida que se come com `hp`), que é um comprador novo, não este.
- **O número que decide A vs B** está no §5: se com A o item colocado no chão **bloqueia o
  clique** ou vira apoio de passo (o `can_step_over` do §3.2, [voxel_body.gd:176-181](../../src/entities/voxel_body.gd#L176-L181),
  enxergando um bife como parede — ele pergunta `can_stand_at`, não "é construível"), A está errado
  e a forma vai para `[OPEN]` explícito, não para B silencioso.

### 3.8 Drops: direto no inventário, sem entidade no chão

- **Braço A (escolhido): a morte escreve no inventário de quem matou**, do mesmo jeito que a
  lavra já faz — `drop := BlockDefs.drop_of(b)` e `inv.add(drop, 1)`
  ([player.gd:731](../../src/entities/player.gd#L731), [`:740`](../../src/entities/player.gd#L740))
  — com a porta de recusa que já existe (`space_for` [inventory.gd:132](../../src/items/inventory.gd#L132),
  comentada em [`:129-131`](../../src/items/inventory.gd#L129-L131)). **Mas a lavra e a morte não têm
  a mesma saída, e isso tem de ser dito antes do código:** a lavra *recusa o golpe* quando não cabe
  ([player.gd:732-733](../../src/entities/player.gd#L732-L733) zera `_mining_accum`), e uma morte não
  pode ser recusada — o bicho já caiu. O primitivo certo é o retorno de `add()`, que a casa já
  define como "devolve o que **NAO** entrou" ([inventory.gd:168-169](../../src/items/inventory.gd#L168-L169)):
  entrada parcial, sobra **contada e impressa** via `hud.show_message` (o canal que a 14 respeitou:
  feedback da ação do próprio jogador fica, letreiro de criatura não), nunca perdida em silêncio. Os
  comentários de [player.gd:312-313](../../src/entities/player.gd#L312-L313) e
  [inventory.gd:131](../../src/items/inventory.gd#L131) são a casa dizendo que hoje o que não coube
  simplesmente não acontece.
- **Quem entrega o drop é `_on_wolf_died`, e ela hoje só conta.** O corpo do handler é
  [main.gd:1128-1133](../../src/main.gd#L1128-L1133) e soma `stats["wolves_felled"]`
  ([`:1133`](../../src/main.gd#L1133)); a conexão está em [`:528`](../../src/main.gd#L528). É o
  lugar do drop, e é o lugar do **registro por espécie** do §3.13 — não um sinal novo.
- **Braço B: `DropItem` no mundo** (entidade física, coleta por proximidade, persistência no
  save). Rejeitado porque nada no pedido depende dele, e porque introduz estado de mundo novo sem
  gate — e o mundo que muda sozinho é a pauta das pernas 17/18/26, que já têm fila própria.
- A tabela pedida pelo prompt, com os números escritos **antes** do sorteio: lobo → 1–2 `MEAT` +
  2 % `HEAD_WOLF`; galinha → 1 `MEAT` + 2–3 `FEATHER` + 1 % `HEAD_CHICKEN`; pato → 1 `MEAT` +
  2–4 `FEATHER`; ave → 1–2 `FEATHER`/`FEATHER_COLOR` + 0,5 % cabeça. **Nenhuma dessas porcentagens é
  a palavra final sobre a cabeça** — o pedido do dono é "todos os animais… dropa um troféu da cabeça
  deles", e a forma honesta disso é o limiar contado do §3.13, não uma roleta rara. Chance rara
  **com semente**: o sorteio usa o riacho do próprio lobo/espécie, nunca `_population_rng`
  ([main.gd:104](../../src/main.gd#L104), semeada de verdade em
  [`:477`](../../src/main.gd#L477) com a `"population:%d"` que a suíte de RNG reproduz em
  [`:482`](../../src/main.gd#L482)) — a checagem `drop_nao_consome_rng_da_sessao` existe por
  isso, e o riacho novo é contado em `tests/simulation_rng_test.gd` (**27 checagens** hoje).

### 3.9 Censo, respawn e a matilha não podem ser compartilhados

A fila de respawn, o teto e as bandas do §2 são da matilha. Se a ave entrar por cima deles, três
checagens publicadas param de dizer o que dizem (censo, spawn seguro, convivência). Decisão:
**as aves têm censo próprio** (`BIRD_CAP`, número do §4 — com a cláusula do §3.6: se a 22 Fase 4
pousar antes, o teto é o governor dela, não uma constante nova) e **não** tocam `_respawn_queue`
([main.gd:110](../../src/main.gd#L110), consumida em [`:418-422`](../../src/main.gd#L418-L422), que é
devolver **vaga de lobo** à fila) nem `_population_rng` ([`:104`](../../src/main.gd#L104)); o lobo
continua as 5–12 mentes que o contrato já soma. Consequência honesta, e ela tem número: as
**283 checagens** do runner (pouso da 12) e as **367** de hoje (pouso da 24) incluem as do censo, do
spawn seguro e da convivência — se a ave mexer em `wolves.size()`, o `OK censo de checagens` deixa
de responder ao que respondia. Consequência de leitura: o F3 e o `diagnostics()`
([main.gd:1446](../../src/main.gd#L1446)) passam a ter de dizer quantos lobos e quantas aves —
separados, nunca um `animals` único, que é o jeito como um censo compartilhado vira mentira. As
chaves que já existem e **não** mudam de nome: `"wolves"` / `"wolves_alive"`
([`:1451`](../../src/main.gd#L1451)), `"dens"` / `"den_components"`
([`:1457-1458`](../../src/main.gd#L1457-L1458)), `"census_cap"` ([`:1468`](../../src/main.gd#L1468)).
Um `"birds"` ao lado é acréscimo; renomear `"wolves"` é quebrar três documentos por gosto.

**E há um elo na frente desta perna que toca o mesmo censo.** A fila serializada põe a **27**
(a boca da toca, `docs/planos/27-boca-da-toca.md`) antes da 20: ela deriva a boca do
`world.edits`, dá teto de boca por chunk e **reajusta spawn e bandas da matilha** — incluindo a
testemunha `esper_max_frames` do lote de malha. Quando a 20 abrir, as bandas de
[main.gd:637](../../src/main.gd#L637) e o predicado de [`:849`](../../src/main.gd#L849) já são os da
27, e a **re-derivação é obrigatória** (item 5 de "Branches": re-rome o gate na árvore resultante).
Nada desta página cita número de banda como constante dela.

### 3.10 Éter e journal: o que não se mexe, e o que muda sozinho

- **Nenhum canal novo.** A morte já imprinta BLOOD+FEAR
  ([wolf.gd:1331-1332](../../src/entities/wolf.gd#L1331-L1332), dentro de `die()` aberta em
  [`:1324`](../../src/entities/wolf.gd#L1324) com `intent = "morto"` em
  [`:1328`](../../src/entities/wolf.gd#L1328)); canal de morte é o dossiê 03 e
  `Channel.COUNT` ([aether_field.gd:9](../../src/world/aether_field.gd#L9)) entra no hash
  ([tick_journal.gd:38](../../src/persistence/tick_journal.gd#L38), e a projeção inteira em
  [`:16-44`](../../src/persistence/tick_journal.gd#L16-L44)). Esta perna **não** encosta em
  `Channel.COUNT`, `FORMAT_VERSION`, `GEN_VERSION` nem na projeção do journal.
- **O que muda sem ninguém querer:** a projeção hashiza os vivos ordenados por `identity` com
  `mind.identity`, `mind.kind`, `intent` e crenças
  ([tick_journal.gd:26](../../src/persistence/tick_journal.gd#L26),
  [`:35`](../../src/persistence/tick_journal.gd#L35)). Então qualquer `kind` novo, qualquer
  `intent` novo (voar, pousar, pastar) e qualquer crença nova **mudem os hashes de uma corrida
  com a árvore nova** — não porque a projeção mudou, mas porque o estado mudou. As checagens que
  juram hash inalterado *sem escolha nenhuma* (`journal_hash_inalterado_sem_escolha`, da 11) continuam
  valendo pelo que dizem: com zero aves e zero crença de alcance, o hash é o mesmo.
- **Os dois forks tipados que a segunda espécie obriga a encarar, e um já tem dono.**
  (1) `state_hash()` declara `var living: Array[Wolf]` e itera `for wolf: Wolf in roster`
  ([tick_journal.gd:22-26](../../src/persistence/tick_journal.gd#L22-L26)) — um `Bird` no `roster`
  **não compila** (o array é tipado) e, se alguém trocar para `Array`, o `sort_custom` de
  [`:26`](../../src/persistence/tick_journal.gd#L26) perde a garantia de ordem e o hash muda por
  *causa errada*. (2) `_on_attacked` é um `if target is Wolf:` sem `else`
  ([main.gd:1105-1107](../../src/main.gd#L1105-L1107)) e a mira itera `wolves`
  ([`:953-958`](../../src/main.gd#L953-L958)) — no dia da 20 um alvo não-lobo **não sofre dano e não
  imprime nada**. Esse é o **furo #76**, aberto pela página 27 com dono nomeado nesta perna; a 20
  chega nele junto com o fork (1), porque os dois são a mesma pergunta dita em dois arquivos: *quem é
  a criatura viva deste mundo?* A resposta cirúrgica é **uma base comum mínima** (`identity`, `alive`,
  `intent`, `mind`, `center()`, `take_damage()`) — **não** um `Entity` genérico com componentes, que é
  reescrever a casa. O número que decide o tamanho da base é o da checagem `duas_especies_no_jogo`:
  se só `is Wolf` e `Array[Wolf]` quebram, a base é essa lista; se quebrar mais, a lista estava errada.

### 3.11 O que as Fases 1–3 da perna 22 mudaram nesta página

A pauta 20 foi escrita quando o oráculo ainda era `HTTPRequest` e `Mind` não tinha curva de
resultado. Cinco pernas depois — 17, 18, 22 (F1–F3), 23, 24 pousadas — metade do que a página pedia
**já existe com outro nome**, e a segunda metade ganhou porta. Registrar isso é o que impede a 20 de
escrever a segunda curva da casa:

| A página pedia | A árvore de `7d44230` já tem | Consequência para a 20 |
|---|---|---|
| "memória de falha, para o bicho não insistir" | **UCB1 por tática** em `Mind`: `bandit_abrir` [mind.gd:199](../../src/ai/mind.gd#L199), `bandit_vitoria` [`:216`](../../src/ai/mind.gd#L216), `bandit_bonus` [`:237`](../../src/ai/mind.gd#L237), ligados no escore por `"bandit": mind` em [wolf.gd:867](../../src/entities/wolf.gd#L867) e alimentados na morte alheia em [`:1345`](../../src/entities/wolf.gd#L1345) | a 20 **não** escreve curva de aprendizado novo; escreve a **crença por célula** (§3.3), que é outra chave |
| "curvas de resposta por espécie (mais agressivo, mais cauteloso)" | `ResponseCurve` com oito tipos ([response_curve.gd:5](../../src/ai/response_curve.gd#L5)), `Option.add(id, getter, lo, hi, type, a, b)` ([utility_scorer.gd:24](../../src/ai/utility_scorer.gd#L24)) e o `evaluate_range` no tick ([`:72`](../../src/ai/utility_scorer.gd#L72)) | **espécie entra como parâmetro de curva**, não como `lerp` novo dentro de folha |
| "o LLM não manda no bicho" | `BeliefVerifier.aceitar/aceitar_ledger` ([belief_verifier.gd:50](../../src/ai/belief_verifier.gd#L50), [`:71`](../../src/ai/belief_verifier.gd#L71)) e a quarentena do oráculo ([mind_oracle.gd:210-218](../../src/ai/mind_oracle.gd#L210-L218)) | o mandato 2 saiu de "verdade por ausência" para **verificador com código**; a 20 herda a porta, não o portão |
| "personalidade por espécie" | `temperament(t)` [mind.gd:72](../../src/ai/mind.gd#L72) + **deriva por experiência** [`:87-95`](../../src/ai/mind.gd#L87-L95) | a tabela de espécie declara **base e banda** (§3.5), não valor final |
| "oráculo leve para muitos bichos" | transporte nativo `AfMindOracle` ([mind_oracle.gd:119](../../src/ai/mind_oracle.gd#L119)), `MODEL_ALIAS` [`:48`](../../src/ai/mind_oracle.gd#L48), `RETRY_COOLDOWN` 30 s [`:36`](../../src/ai/mind_oracle.gd#L36), cache em [`:225`](../../src/ai/mind_oracle.gd#L225) | a 20 **não** chama LLM por ave: o oráculo é do narrador, e a fala de bando continua `[TARGET]` |

**Nenhuma linha desta seção é código escrito.** Ela é a re-derivação de premissa que o item 1 e o
item 7 do ciclo de trabalho exigem: *citação velha é hipótese*, e a 22 F1–F3 moveu exatamente as
peças que a 20 ia construir.

### 3.12 A escada de fauna, com o habitat de cada degrau

O pedido do dono é literal: *"preciso de um mundo mais vivo, pássaros, patos, galinhas, isso tudo com
o habitat deles"*. Habitat, neste repositório, **já tem nome e já tem número**: o `enum Biome` de
quatro valores ([world_gen.gd:214](../../src/world/world_gen.gd#L214)) com `biome_of(x, z, h)`
([`:978`](../../src/world/world_gen.gd#L978)), `biome_at(x, z)` ([`:994`](../../src/world/world_gen.gd#L994))
e `surface_block` ([`:1014`](../../src/world/world_gen.gd#L1014)) — a 09 transformou bioma em código, e
é isso que a escada abaixo pisa. **Nenhuma faixa nova de mundo é inventada aqui.**

| Degrau | Espécie | Habitat lido do código | O que a árvore **não** tem e a perna escreve |
|---|---|---|---|
| 1 | **galinha** (TEMPERATE, junto de bancada/estrutura do jogador) | `Biome.TEMPERATE` [`:214`](../../src/world/world_gen.gd#L214); `surface_block` devolve GRASS/DIRT/SAND conforme a coluna [`:1014`](../../src/world/world_gen.gd#L1014) | corpo que **não** usa `VoxelBody` inteira (pastejo em superfície plana), fuga com raio curto, drop de `FEATHER` |
| 2 | **pato** (WETLAND, lâmina d'água) | `Biome.WETLAND` [`:214`](../../src/world/world_gen.gd#L214); água é id 8 ([block_defs.gd:19](../../src/world/block_defs.gd#L19)) e `SEA_LEVEL` existe em `VoxelConfig` | o **nado** já tem número no lobo (`SWIM_RISE` [wolf.gd:147](../../src/entities/wolf.gd#L147), corpo [`:1224-1229`](../../src/entities/wolf.gd#L1224-L1229)) — a ave reusa a pergunta de superfície líquida, não escreve flutuabilidade nova |
| 3 | **passarada** (céu, qualquer bioma aberto) | topo da coluna `surface_height` ([voxel_world.gd:1373](../../src/world/voxel_world.gd#L1373)); poleiro em `LEAVES` id 7 ([block_defs.gd:18](../../src/world/block_defs.gd#L18)) | **voo** não existe em lugar nenhum (§3.6); o bando é *steering* puro fora do horizonte |
| 4 | **lobo** (matilha com toca, 09→16→27) | `SPAWN_BANDS` [main.gd:637](../../src/main.gd#L637), `_spawn_point_ok()` [`:849`](../../src/main.gd#L849), `_dens` [`:149`](../../src/main.gd#L149) | já pago — é o degrau de referência, não tarefa |
| 5 | **urso** (FROZEN, caverna própria, hiberna) | `Biome.FROZEN` [`:214`](../../src/world/world_gen.gd#L214), neve id 5 ([block_defs.gd:16](../../src/world/block_defs.gd#L16)) | **dossiê 28**, não esta página |

A escada é o corte do pedido: **a 20 entrega os degraus 1–3 e o mecanismo (tabela + curva + censo
próprio); o degrau 5 é a 28 com dossiê e gate próprios**, porque o urso é a única peça do lote que
pede estado novo de mundo (caverna) e comportamento sazonal (hibernação) ao mesmo tempo.

**O elo que a leitura abre e que a 20 não vai pagar com código.** Desde a 23 Fase 2 existe
`Weather` ([src/rendering/weather.gd](../../src/rendering/weather.gd)) com `WEATHER_SEED`
([`:16`](../../src/rendering/weather.gd#L16)), `chuva`/`molhado` ([`:28-29`](../../src/rendering/weather.gd#L28-L29))
e `pedir_chuva()` ([`:53`](../../src/rendering/weather.gd#L53)) — e **`chuva` hoje é lida só por
`main.gd` e por `src/rendering/`** (a_sink `_apply_clima` em
[main.gd:1581-1583](../../src/main.gd#L1581-L1583) escreve o valor nos dois materiais; o CLI
`--weather=` entra em [`:1566-1568`](../../src/main.gd#L1566-L1568)). Uma criatura que segurasse a
referência do nó leria estado de mundo a partir do render, e é o contrário do que a casa faz.
**A casa já tem a porta, e ela tem nome:** o padrão `Callable` entregue por `main.gd` —
`wolves_provider` ([audio_director.gd:164](../../src/audio/audio_director.gd#L164), consumido em
[` :575`](../../src/audio/audio_director.gd#L575)), `bench_provider`
([player.gd:115](../../src/entities/player.gd#L115), lido em [` :231`](../../src/entities/player.gd#L231)),
`roster_provider` ([mind_oracle.gd:64](../../src/ai/mind_oracle.gd#L64)) — e o comentário do próprio
`Weather` nomeia a regra: "pela mesma porta do `llm_status_provider`: **leitura, nunca o objeto do
lado de lá**" ([weather.gd:100-101](../../src/rendering/weather.gd#L100-L101)). A 20 escolhe o
**braço A: nenhuma fauna reage ao clima nesta perna** (é o "não ficar exagerado" dele, aplicado à
sua própria pauta), e o fork fica registrado com as pontas:

- **B (quando o dono pedir "os pássaros somem quando chove"):** um `weather_provider: Callable`
  entregue no `_ready` do `main.gd`, lido pela curva do §3.5 como mais uma consideração. Custo: uma
  linha em `main.gd` + uma curva — **zero nó novo, zero campo de save**.
- **C (rejeitado):** mover `Weather` para dono de estado em `src/core/`. Custo: a CLI
  `--weather=`, a sonda §5.4 da 23 e `diagnostics()["weather"]`
  ([main.gd:1495](../../src/main.gd#L1495)) estão ligados no nó de render; mover o dono é reescrever
  a Fase 2 da 23 — perna que **já passou o gate dela**, e o contrato proíbe "melhorar" sistema que
  passou no próprio portão.
- Isso é o **furo #79**, dono perna 20, pago **só** quando o clima deixar de ser enfeite e virar
  requisito nomeado. Enquanto isso, ele fica aberto com o nome dele escrito — não silencioso.

### 3.13 O troféu de cabeça de **todo** animal, e o gancho de avanço

O pedido, na escrita dele: *"todos os animais se matar demais, droppa um trofeu da cabeca deles. que
depois vou usar isso pra avancarmos no mundo"*. Lido ao pé da letra, são **três** compromissos, e o
primeiro não é o que a página antiga dizia:

1. **Cobertura: toda espécie tem cabeça.** `HEAD_WOLF`, `HEAD_CHICKEN`, `HEAD_DUCK`,
   `HEAD_BIRD` (e `HEAD_BEAR` na 28) — ids **a partir de 23**, jamais na reserva 9–18
   ([block_defs.gd:10-23](../../src/world/block_defs.gd#L10-L23), `COUNT = 23` em
   [`:37`](../../src/world/block_defs.gd#L37), reserva em
   [`docs/design/10:230-231`](../design/10-world-layers-and-block-physics.md#L230-L231)). Uma espécie
   sem cabeça é o pedido não entregue.
2. **Gatilho: "se matar demais" é contagem, não roleta.** A forma honesta é um **limiar por
   espécie**: a cada abate, `stats` incrementa a chave da espécie, e ao atingir o limiar o próximo
   abate **garante** a cabeça (a roleta rara continua ao lado como chance extra). Onde mora a
   contagem importa, e a árvore tem uma armadilha nomeável: **`stats` é gravado e nunca lido** — a
   chave `"stats"` sai no dicionário de save ([main.gd:1173](../../src/main.gd#L1173)), mas o
   `load_game()` restaura `gen_version`, `wolves`, `edits`, `player`, `aether`, `dens`, `tick`,
   `elapsed` ([`:1198`](../../src/main.gd#L1198) em diante) e **não toca em `stats`**. Um registro de
   abates em `stats` acordaria zerado a cada load, que é a classe do achado do `COLOR` escrito e não
   lido (**furo #43**, pago pela 23). A 20 resolve **por construção**: o ledger de avanço é o
   **próprio inventário** — `count_of(b)` ([inventory.gd:114](../../src/items/inventory.gd#L114))
   pergunta quantas cabeças o jogador tem, e o inventário **já** é salvo e restaurado aditivo
   ([main.gd:1255-1260](../../src/main.gd#L1255-L1260)). **Nenhuma chave nova de save, nenhum
   `FORMAT_VERSION`.** O contador de abate vivo fica em `stats["wolves_felled"]`
   ([`:1133`](../../src/main.gd#L1133)) como está, e a checagem do gate é a que **confirma que o
   inventário atravessa o load com a cabeça dentro** — se um dia `stats` ganhar leitura explícita,
   isso é decisão de versão, escrita no status.
3. **Uso: "avançar no mundo" tem onde cair, e não é código novo.** Os cinco eixos de progressão do
   [`docs/design/05`](../design/05-progression-and-bosses.md) — Soma, Vínculo, Gnose, **Domínio**,
   Ressonância — estão tabelados em [`:11-15`](../design/05-progression-and-bosses.md#L11-L15), e
   **Domínio** é literalmente "sua pegada material: construções, obras, território controlado", com o
   critério "mudanças válidas no voxel + obras coletivas + acordos"
   ([`:14`](../design/05-progression-and-bosses.md#L14)). A 20 não implementa progressão (fora do
   escopo autorizado: "progressão e chefes" está na lista de *fora* do
   [`AGENTS.md`](../../AGENTS.md)); ela entrega a **peça que o gate de progressão vai consultar**: um
   item colocado, empilhável, com nome, tile e `count_of()` lido. O gancho fica escrito como contrato
   entre esta página e a futura perna de progressão, e é por isso que a cabeça é **bloco id** (braço A
   do §3.7) e não chave de inventário: "avançar no mundo" no mundo voxel desta casa significa **deixar
   algo no mundo**, e colocar já existe ([player.gd:763](../../src/entities/player.gd#L763)).
- **Os sete pontos que a cabeça toca, um por um:** `enum Block`
  ([block_defs.gd:10-23](../../src/world/block_defs.gd#L10-L23)) → a tabela de
  `init_tables()` ([`:89`](../../src/world/block_defs.gd#L89)) → o tile novo **no fim** do atlas
  ([voxel_atlas.gd:10](../../src/world/voxel_atlas.gd#L10), com o `ATLAS_SEED` de `20260116` do
  [`:7`](../../src/world/voxel_atlas.gd#L7) intocado) → o writer de drop na morte
  ([main.gd:1128-1133](../../src/main.gd#L1128-L1133)) → `count_of()`
  ([inventory.gd:114](../../src/items/inventory.gd#L114)) → o `swatch`/`display_name` do HUD
  ([block_defs.gd:202](../../src/world/block_defs.gd#L202), [`:260`](../../src/world/block_defs.gd#L260))
  → a checagem de **não-colisão** (§3.7: `is_solid` falso, `has_gravity` falso) e, por último, o
  re-rome do gate de 17/18/24 na árvore resultante.
- **Fauna e flora cirúrgicas, como ele pediu.** A cabeça de um bicho **não** entra em nenhuma das
  listas que movem o mundo: não é alvo da fila de gravidade da 17, não é substrato do crescimento da
  18, não é material de `DIG_MATERIALS` do cavar ([wolf.gd:102-115](../../src/entities/wolf.gd#L102-L115)
  continua neve/areia/terra/grama), não é receita de `recipes.gd` sem pedido. Cada uma dessas portas
  é um `if` que alguém poderia "aproveitar e já ligar" — **esta página proíbe**, e o §6 repete.

## 4. Custo — as quatro perguntas

- **Roda por frame, por tick ou às vezes?** A decisão de alcance: no **ramo de frame** que a 12 e a
  19 já montaram ([wolf.gd:1251-1266](../../src/entities/wolf.gd#L1251-L1266) — os três ramos do
  desemperto: `_unstick` sorteado, `can_step_over` → `STEP_JUMP`, `elif not degrau` → `_dig_arm()`),
  então é uma leitura de coluna por tentativa, não por tick. A mente das aves: no **tick de 20 Hz**
  (50 ms divididos — [sim_clock.gd:5-7](../../src/core/sim_clock.gd#L5-L7)) **só dentro do
  horizonte**; fora dele, steering de frame. A crença de inalcançabilidade: escrita uma vez por alvo
  perdido (`reinforce` [mind.gd:129-138](../../src/ai/mind.gd#L129-L138)), lida pela utilidade no
  mesmo tick. **E há uma quarta cadência que esta página não pode ignorar, porque a perna 24 deu nome
  a ela:** cada bloco que um bicho ou um troféu escreve passa por `_mark()`
  ([voxel_world.gd:1194-1212](../../src/world/voxel_world.gd#L1194-L1212)) e entra na fila de remalha
  sob o teto de **8 000 µs** ([`:55`](../../src/world/voxel_world.gd#L55), perguntado em duas
  unidades — [`:797`](../../src/world/voxel_world.gd#L797) antes de um chunk entrar e
  [`:812`](../../src/world/voxel_world.gd#L812) no laço de nível). Um chunk deste mundo custa
  **45,04 – 152,74 ms** medidos ([docs/melhorias-status.md](../melhorias-status.md), a re-medição de
  `95d519a`), ou seja: **não existe criatura que escreva no mundo de graça**, e por isso a escada de
  fauna do §3.12 pôs as aves fora de `world.edits`
  ([voxel_world.gd:62](../../src/world/voxel_world.gd#L62)) — quem pousa em copa não cava.
- **Quantas entidades são alcançadas?** Hoje: 5 lobos no boot (`WOLF_COUNT`
  [main.gd:9](../../src/main.gd#L9)) com teto de 12 ([`:18`](../../src/main.gd#L18)). A soma nova
  é o teto de aves, e ele **nasce da régua, não do gosto**: `BIRD_CAP` só é aprovado com o
  `worst_sim_ms` do lote ao lado do `worst_sim_ms` do mesmo cenário com as aves desligadas, e com
  `dropped_ticks == 0` nos dois. O número da casa que limita a conversa é 4,8 ms das 12 mentes
  ([`:10-17`](../../src/main.gd#L10-L17)) — aves não podem empurrar a soma para fora do passo. E o
  texto dessa própria linha diz por que ele não é licença: *"12 e teto de censo, nao orcamento
  liberado"*. O corolário desta perna: **a soma das árvores é uma grandeza; a fila de malha é
  outra**, e as duas têm tetos diferentes — o de decisão (400 µs por lobo, `SubtreeGuard`) e o de
  geometria (8 000 µs por frame). Uma ave que só voa gasta o primeiro; um urso que cava gasta os
  dois, e por isso o urso é a página 28.
- **Aloco no caminho quente?** A tabela de espécies: construída **uma vez**, no padrão do registro
  (`init_tables()` [block_defs.gd:89](../../src/world/block_defs.gd#L89), corpo em
  [`:122-147`](../../src/world/block_defs.gd#L122-L147)). A árvore por arquétipo: construída no
  spawn, nunca por tick — e isso é checagem (`arvore_por_arquetype`, §5 item 8), não intenção,
  porque o `Dictionary` do blackboard já aloca por mente por tick
  ([wolf.gd:923](../../src/entities/wolf.gd#L923)) e é débito declarado no contrato. O ledger de
  drop: um `Dictionary` por morte, fora do caminho quente. **O bando é o lugar onde esta pergunta se
  responde errada**: a casa já tem o precedente de *não* alocar — `pack_of()` devolve o buffer da
  sessão e o comentário diz que é isso que permite a leitura de 20 Hz sem alocar
  ([main.gd:984-990](../../src/main.gd#L984-L990)). Um `flock_of()` que montasse um `Array` novo por
  ave por tick seria a terceira alocação sem medição no HOT, ao lado das duas que o contrato já
  nomeia (o blackboard e o `PackedInt32Array` da difusão).
- **Como sei que ficou melhor — e o log existe?** Não existe log dessa régua ainda, então o
  primeiro passo da perna é **colheita**: contar por espécie decisões/tick, µs de árvore por
  arquétipo (o `tree_stats()` [wolf.gd:1372](../../src/entities/wolf.gd#L1372) já imprime µs e
  estouros, hoje só para o lobo), tentativas de alcance e drops por corrida, em headless. Só
  depois disso o corte de quem voa é discutível. Pedir "otimizar o voo" sem esse número é o que o
  terceiro mandato recusa. **E o número vem com a janela, desde o pouso da 24**: as réguas de timing
  desta máquina não são comparáveis entre janelas (a mesma árvore deu 12,94–15,48 ms de manhã e
  31,33–32,41 ms cinco horas depois), então quem publicar `worst_sim_ms` de ave publica o par
  corrida↔janela com o amostrador ligado
  ([tools/carga_por_janela.ps1](../../tools/carga_por_janela.ps1)) — é o **furo #31** pago, não uma
  cortesia de formatação.


## 5. Gate em headless

```sh
godot --headless --path . --check-only --script src/entities/wolf.gd
godot --headless --path . --script tests/aether_reactions_test.gd
godot --headless --path . tests/smoke_test.tscn
```

1. **`alcance_calcula_altura`** — nasce **vermelho**: plinto de 2 células com o jogador em cima;
   exige `saltos_gastos == 0` **e** a linha impressa com `apice=1,203 m` contra `altura=2,00 m`.
   A sonda atual de `+1.0` ([voxel_body.gd:176-181](../../src/entities/voxel_body.gd#L176-L181))
   recusa por geometria e **não** por conta, então a checagem pede o número, não o booleano.
2. **`degrau_de_um_bloco_continua_subindo`** — o par anti-farsa: a mesma cena da 19 com uma
   célula, verde e indisponível a regredir. Se 1 verdear e 2 vermelho, a aritmética está errada.
3. **`tentativas_ate_desistir`** — imprime `tentativas`, `teto_por_arquetype` e o tick em que a
   desistência aconteceu; o teto vem da tabela, não de um literal do ramo.
4. **`desistencia_vira_crenca`** — a chave de crença existe em `mind.beliefs` com a forma
   `{confidence, source, visto_em, vezes}` ([mind.gd:37](../../src/ai/mind.gd#L37), escrita por
   `reinforce` [`:129-138`](../../src/ai/mind.gd#L129-L138)) e sobrevive ao tick seguinte
   (a memória é lida, não reescrita — escrever o dicionário na mão é o que a regra da casa veta).
5. **`desistir_nao_e_empurrar_parede`** — depois de desistir, `blocked_horizontal` não pode
   acontecer mais que K vezes em 200 ticks **com o mesmo alvo**; imprime os dois contadores. É a
   checagem que o furo #18 ensinou: recusa sem número é recusa muda.
6. **`estrategia_muda_por_numero`** — distribuição de `intent` antes/depois da desistência, com o
   `hunt → stalk/patrol` visível. `intent` é campo hashiado
   ([tick_journal.gd:35](../../src/persistence/tick_journal.gd#L35)), então a mudança é medida pelo
   journal, não por log de conveniência.
7. **`especie_decide_numero`** — nasce **vermelho** (não existe segunda espécie): dois arquétipos
   no mesmo cenário, exigindo `saltos`, `raio_fuga` e `drops` **diferentes**. Convergir = tabela
   decorativa.
8. **`arvore_por_arquetype`** — conta nós de BT criados no spawn contra criados no tick; o teto
   do segundo é **zero**. Referencia o `Dictionary` por tick já registrado
   ([wolf.gd:923](../../src/entities/wolf.gd#L923)) como o que não se pode repetir, e é a checagem
   que paga o **furo #24** (§2 desta página: `setup()` → `_build_tree()` por lobo, nenhum `.tres`).
9. **`passaro_nao_anda_no_chao`** e **`passaro_pousa_em_copa`** — `y` médio acima do topo da coluna
   lido pela régua do mundo em execução (`surface_height`
   [voxel_world.gd:1373](../../src/world/voxel_world.gd#L1373); a homônima de geração em
   [world_gen.gd:312](../../src/world/world_gen.gd#L312) é a do terreno antes das edições, e a
   diferença entre as duas é justamente `world.edits`) e o poleiro é célula de `LEAVES` id 7
   ([block_defs.gd:18](../../src/world/block_defs.gd#L18)).
10. **`passaro_foge_na_aproximacao`** — distância em que a fuga dispara, impressa ao lado dos
    30 m da visada ([wolf.gd:934](../../src/entities/wolf.gd#L934)); o número é da tabela, não do
    `if`.
11. **`bando_tem_teto_e_o_passo_caibo`** — `worst_sim_ms` e `dropped_ticks` com `BIRD_CAP` aves
    vs as mesmas aves desligadas, na mesma semente; critério escrito antes da corrida:
    `dropped_ticks == 0` e a soma das árvores dentro do que o teto de 12 mentes já compromete
    ([main.gd:10-17](../../src/main.gd#L10-L17)).
12. **`lobo_morto_dropa_carne`** — nasce **vermelho contra a árvore de hoje**: `_on_wolf_died` é
    uma linha de contador ([`main.gd:1128-1133`](../../src/main.gd#L1128-L1133), `stats["wolves_felled"] += 1`)
    e zero drop. N mortes produzem o ledger impresso, com a recusa de espaço contando junto
    (`space_for` [inventory.gd:132](../../src/items/inventory.gd#L132)) e a sobra devolvida por
    `add()` ([`:168-169`](../../src/items/inventory.gd#L168-L169)) **impressa**, nunca perdida.
13. **`trofeu_e_colocavel_e_nao_e_ancora`** e **`trofeu_nao_tem_gravidade`** — a cabeça colocada
    vira célula no mundo ([player.gd:763](../../src/entities/player.gd#L763)), **não** é sólida
    (`is_solid` [block_defs.gd:168](../../src/world/block_defs.gd#L168)), **não** é opaca
    ([`:172`](../../src/world/block_defs.gd#L172)) e **não** cai
    ([`has_gravity` `:178`](../../src/world/block_defs.gd#L178)) — a cláusula que protege as pernas
    17/18: se o troféu entrasse na classe de gravidade, o gate da queda
    ([tests/block_physics_test.gd](../../tests/block_physics_test.gd)) passaria a medir um bife
    pendurado num grão; se entrasse no crescimento, o da 18 idem. E o `can_step_over` do lobo
    ([voxel_body.gd:176-181](../../src/entities/voxel_body.gd#L176-L181)) não pode ler um bife ou um
    troféu como parede. Paga o número do §3.7.
14. **`drop_nao_consome_rng_da_sessao`** — o riacho novo não toca `_population_rng`
    ([main.gd:104](../../src/main.gd#L104), semeada em [`:477`](../../src/main.gd#L477) e reproduzida
    em [`:482`](../../src/main.gd#L482)); a mesma semente devolve a mesma sequência de spawns já
    conferida por `tests/simulation_rng_test.gd` (**27 checagens**).
15. **`aves_nao_movem_o_censo_da_matilha`** — `WOLF_COUNT`, `CENSUS_CAP` e as contagens publicadas
    da matilha inalterados com aves vivas no mapa, e `diagnostics()`
    ([main.gd:1446](../../src/main.gd#L1446)) dizendo lobos e aves **separados** — a chave
    `"wolves"` continua sendo lobos (§3.9: renomeá-la é quebrar três documentos por gosto).
16. **`decisao_nao_vem_do_oraculo`** — o cenário de alcance rodado com o oráculo nunca consultado
    devolve a mesma sequência de `intent` (mandato 2; a cena de prova do oráculo é própria,
    `tests/live_oracle_probe.tscn`, e não entra aqui).
17. **`journal_hash_inalterado_sem_especies_vivas`** — com aves fora do cenário e nenhuma crença
    de alcance, os hashes do lote anterior se reproduzem; com aves vivas, a checagem **declara** a
    divergência em vez de escondê-la (§3.10).
18. **`EXPECTED_CHECKS` sobe com o lote** — o censo é contrato escrito: a constante está em
    [aether_reactions_test.gd:162](../../tests/aether_reactions_test.gd#L162) com **367** nesta
    leitura (a 16 subiu 225 → 240, a 12 → 283, a 22 Fase 3 e a 24 → 367) e a linha que a cobra é o
    rodapé `_check(_checks + 1 == EXPECTED_CHECKS, "censo de checagens", …)`
    ([`:3303`](../../tests/aether_reactions_test.gd#L3303)). O `EXPECTED_CHECKS` do áudio
    ([audio_test.gd:25](../../tests/audio_test.gd#L25), **73**) só se a metade sonora for aprovada
    com asset novo — e aí com SHA na proveniência antes do commit.
19. **`duas_especies_no_jogo`** — a checagem que paga o **furo #76** e é, por isso, a primeira que
    a perna deve conseguir escrever vermelha: um roster com lobo **e** ave exige que
    `_on_attacked` ([main.gd:1105-1107](../../src/main.gd#L1105-L1107), hoje um `if target is Wolf`
    sem `else`) aplique dano ao não-lobo, que `targets_under_crosshair()`
    ([`:953-958`](../../src/main.gd#L953-L958)) devolva os dois, e que `state_hash()` itere o roster
    misto sem trocar `Array[Wolf]` ([tick_journal.gd:22-26](../../src/persistence/tick_journal.gd#L22-L26))
    por `Array` a descoberto. Imprime `especies_no_roster`, `dano_aplicado`, `alvos_na_mira`. Sem
    esta checagem a segunda espécie entra muda: o alvo não-lobo **não sofre dano e não imprime
    nada**.
20. **`cabeca_de_toda_especie`** — cobertura, não exemplar: para **cada** espécie viva da tabela,
    uma morte produz o id de cabeça correspondente no inventário. Critério `especies_no_roster ==
    especies_com_cabeca`, impresso par a par; uma espécie sem linha é vermelha mesmo com as outras
    todas verdes. É a forma literal do pedido ("todos os animais ... droppa um trofeu da cabeca
    deles"), e o motivo de não ser uma checagem só do lobo.
21. **`trofeu_atravessa_o_load`** — colocar a cabeça, gravar, carregar, e `count_of()`
    ([inventory.gd:114](../../src/items/inventory.gd#L114)) devolvê-la — o `inv` vai ao disco em
    [main.gd:1176](../../src/main.gd#L1176) e volta em [`:1257-1258`](../../src/main.gd#L1257-L1258).
    A cláusula dura é **nenhuma chave nova de save**: `git diff --name-only main..HEAD --
    src/persistence` vazio e `FORMAT_VERSION` intocado, e a checagem imprime que o ledger lido é o
    inventário, não `stats` — que é gravado ([`:1173`](../../src/main.gd#L1173)) e **nunca lido no
    load** (§3.13).
22. **`chuva_nao_move_fauna`** — o braço (a) do §3.12 precisa de testemunha, senão é ausência com
    sorte: a mesma semente com `--weather=` ([main.gd:1566-1568](../../src/main.gd#L1566-L1568)) e
    sem ele devolve a **mesma** sequência de `intent` das aves. Espelha a checagem que a Fase 2 da
    23 já tem em [`tests/smoke_test.gd:1713`](../../tests/smoke_test.gd#L1713)
    (`chuva_nao_escreve_o_mundo`), e é o **furo #79** registrado com o número que o reabre.
23. **`fauna_nao_infla_o_edits`** — aves vivas, nenhum cavar: `world.edits`
    ([voxel_world.gd:62](../../src/world/voxel_world.gd#L62)) continua de tamanho inalterado e
    `pending_meshes()` ([`:1063`](../../src/world/voxel_world.gd#L1063)) volta a zero dentro da mesma
    janela do lote. É a cláusula que deixa o teto de 8 000 µs da perna 24
    ([`:55`](../../src/world/voxel_world.gd#L55)) fora da conta das aves, e a testemunha de que o
    **#75** da página 27 não ganhou um segundo comprador sem dono.

## 6. O que NÃO fazer

- **Nenhum `Channel.COUNT`, `FORMAT_VERSION` ou `GEN_VERSION`**
  ([aether_field.gd:9](../../src/world/aether_field.gd#L9),
  [tick_journal.gd:4](../../src/persistence/tick_journal.gd#L4),
  [world_gen.gd:26](../../src/world/world_gen.gd#L26)). Canal de morte é dossiê 03; árvore de
  parentesco é 13, que é última por causa disso.
- **Nada de LLM ou oráculo em movimento, alcance, voo, dano ou drop** — mandato 2, inegociável
  aqui e em qualquer espécie nova.
- **Nenhum `DropItem` no mundo nesta perna** (§3.8 B) e **nenhum tipo de item paralelo**
  (§3.7 B) sem o comprador que o justifique.
- **Nenhuma varredura de mapa para bando, poleiro ou habitat.** Habitat é `biome_of` lido pela
  coluna do ponto sorteado, não uma passada no mundo.
- **Nenhuma rota/A\* nova**: não existe pathfinding em `src/` (§2) e "contornar" é reeleição de
  alvo. Introduzir um navmesh aqui seria escopo de outra linha inteira.
- **Nenhuma facção humana, NPC, aldeia, domesticação ou "parede de troféus" como sistema** — o
  próprio prompt adiaria isso; aqui o troféu é item colocável, e a decoração com lógica é
  `[TARGET]`.
- **Nenhuma fauna reage ao clima nesta perna** (§3.12 braço a). O nó `Weather` existe desde a Fase 2
  da 23 e a porta tentadora é uma linha em `_sense`, mas ler `chuva` na decisão da ave abre o
  **furo #79** sem o segundo comprador e sem o par de corrida. A checagem `chuva_nao_move_fauna`
  (§5 item 22) existe justamente para este "não" ter testemunha.
- **Nenhum teto de ave solto se o governador da 22 Fase 4 pousar antes.** Se nascer um
  orçamento de mente com nome na árvore, `BIRD_CAP` é a **primeira linha dele**, não uma constante
  paralela; um teto por espécie ao lado de um orçamento com nome é a segunda régua que o contrato
  veta (§3.6). E não se escreve `budget_governor.gd` por aqui: o dono é a 22.
- **Nenhum quarto grupo de surface no mesher** (§3.7): o troféu entra como `ALPHA` no grupo do
  vidro — `Draw` tem três valores ([block_defs.gd:31-35](../../src/world/block_defs.gd#L31-L35)) e a
  malharia comita três surfaces por chunk. Material novo é decisão de outra perna.
- **Nenhum som de criatura sem asset CC0 comprado, com SHA na proveniência e ganho em
  `levels.json`** (mandato 8; `docs/audio-provenance.md` é o registro). E nenhum asset do Veloren,
  que tem 645 arquivos de áudio sob GPL-3.0.
- **Não subir `MESH_BUDGET` ([main.gd:28](../../src/main.gd#L28)), o teto do `SubtreeGuard`
  ([wolf.gd:452-453](../../src/entities/wolf.gd#L452-L453)), o `MESH_FRAME_BUDGET_US` da 24
  ([voxel_world.gd:55](../../src/world/voxel_world.gd#L55)) nem o `CENSUS_CAP`
  ([`:18`](../../src/main.gd#L18)) para acomodar as aves.** Se o número não cabe, o que desce é
  `BIRD_CAP`.
- **Não transladar os ids reservados 9–18** do doc 10 (a tabela em
  [`:184-197`](../design/10-world-layers-and-block-physics.md#L184-L197), o enum em
  [`:237-239`](../design/10-world-layers-and-block-physics.md#L237-L239)) — o registro de
  [block_defs.gd:10-23](../../src/world/block_defs.gd#L10-L23) cobre 0–8 e 19–22 com
  `COUNT = 23` no [`:37`](../../src/world/block_defs.gd#L37), drop de criatura começa em **23**,
  e o 17 já é da perna 18.
- **Não inserir tile no meio do atlas** ([voxel_atlas.gd:7](../../src/world/voxel_atlas.gd#L7),
  [`:10`](../../src/world/voxel_atlas.gd#L10), e a linha de reserva em
  [block_defs.gd:39](../../src/world/block_defs.gd#L39)): por último, ou as capturas pinadas deixam
  de ser a mesma imagem.


## 7. Commits atômicos

Um assunto por commit, suíte verde entre eles, número no commit a que ele responde. A ordem é a do
§3.11: **o que a árvore já tem entra como leitura, não como commit** — aqui só há código novo onde a
reuso falhou (`clearance()`, a base comum, a crença por célula, o bando, os ids, o drop).

(a) **Colheita**, sem peça nova de gameplay: contadores por espécie e por decisão, µs de árvore por
arquétipo ao lado do `tree_stats()` do lobo, e o `worst_sim_ms` de referência publicado **com a
janela amostrada** (§4, última pergunta). (b) §3.1 + §3.2 com as checagens 1 e 2, e o predicado
`clearance()` **no corpo** — braço (a) do §3.1, ao lado de `step_reach()`
([voxel_body.gd:162-163](../../src/entities/voxel_body.gd#L162-L163)), não no lobo. (c) §3.3 com 3 e
4 — a crença por célula escrita por `reinforce`, e **nenhuma curva nova**: o UCB1 do §3.11 já é o
comprador da troca de tática. (d) §3.4 com 5 e 6. (e) §3.5 — a tabela do que muda de espécie (número
de tentativas, raio de fuga, `agressao/forca`) com 7 e 8; aqui `arvore_por_arquetype` paga o
**#24**. (f) §3.10 — a **base comum mínima** (`identity`, `alive`, `intent`, `mind`, `center()`,
`take_damage()`) com 19, e ela vem **antes** de qualquer ave voar porque sem ela o segundo bicho não
sofre dano nem aparece na mira. (g) §3.12 degrau 1 — a **galinha**, no chão, `TEMPERATE`, com 20: é o
primeiro `especies_no_roster > 1` do repositório. (h) §3.12 degraus 2 e 3 — o **pato** no WETLAND
reusando `SWIM_RISE`, e a **passarada** com bando e poleiro, com 9, 10, 11 e 23; o degrau 2 não ganha
checagem própria porque 7 (`especie_decide_numero`) e 20 (`cabeca_de_toda_especie`) já o cobram pelo
nome — checagem que não pode falhar é remoção de código adiada. (i) §3.7 — os ids **≥ 23** com o
registro completo e as dez portas lidas, com 13 e 21. (j) §3.8 — o drop na morte pelo `add()` que
devolve a sobra, com 12 e 14. (k) §3.9 — o censo separado, com 15. (l) §3.10 e §3.12 braço (a) — a
recusa de espelho do journal e a de clima, com 16, 17 e 22. (m) status, `README.md`, índice de
`docs/planos/` e evidência em `docs/evidence/mobs-autonomos-20/` — a mesma pasta em que esta rodada de
documento já arquivou as três réguas (`ruler_plan_cites.log`, `ruler_plan_ids.log`,
`ruler_doc_anchors.log` e o `artifacts.sha256` conferido por `sha256sum -c`), no padrão das pernas
pousadas: uma pasta por linha de história, não uma por commit.

Branch `feat/mobs-autonomos-e-ecossistema-20`, base `main` no ponto atual, merge `--no-ff`. Dono: o
agente **`mente-eco-20`**. **Re-rome do gate na árvore resultante** (item 5 de "Branches"): a 20 chega
depois da 27, e a 27 escreveu as bandas de spawn e as tocas que o §3.9 desta página cita — os números
`SPAWN_BANDS`/`_spawn_point_ok` valem os lidos contra `7d44230` e **envelhecem** quando a 27 pousar.
O urso é a **página 28**, depois desta, e o dossiê 13 ("todo ser vivo") re-ancora a premissa de
espécie única dele quando a vez dele chegar — é por isso que 13 continua último.


## 8. O que este dossiê não fecha

Nenhum gate de fase (mandato 4). Não é o HotSet do doc 04
([`:108-125`](../design/04-local-ai-architecture.md#L108-L125)) — é um teto por espécie com número,
e o agregado continua `[TARGET]` do dossiê 04. Não é `EchoLedger` (P6, `[TARGET]` em
[`docs/design/02:22`](../design/02-innovations.md#L22)), não é canal de morte (03), não é
parentesco (13), não é pathfinding, não é domesticação, não é NPC humano, não é vocalização de ave.
Não re-mede nenhum número publicado. O contrato de referência desta revisão é o do pouso da 24 —
suíte **278 / 0** e runner de reações **367 / 0** — e a página chega a ele **por identidade de
árvore**, não por corrida: nenhuma linha de `src/` ou `tests/` foi escrita por esta re-derivação, o
que se confere com `git diff --name-only 7d44230 -- src tests` vazio na árvore de trabalho. Os
contratos que a página citava antes (**255 / 0** e **240 / 0** do pin `9b2c65a` da perna 16, e o
**252 / 0** do `5b519f8` da perna 11) continuam verdade histórica das árvores em que foram medidos;
deixaram de ser o número da `main` quando a 12 (`fa94cb5`), a 17 (`95d519a`), a 23 (`05e8917` e
depois) e a 24 (`7b8924f`) escreveram código.

Ficam escritos como **débito**, não como feito: o agregado das árvores de todas as mentes (lobos +
aves) nunca foi colhido — o `SubtreeGuard` é por lobo ([wolf.gd:452-453](../../src/entities/wolf.gd#L452-L453));
a **alocação** do bando no HOT não tem medição própria, só o teto derivado do código (§4, terceira
pergunta); o **dreno do `world.edits`** que um troféu colocado causa é conta da página 27 com o
**#75**, e esta perna é a segunda comprador dele; a **tabela de espécie multi-semente** depende da
colheita do item (a) — um censo por bioma nunca foi corrido, e o histograma do mundo (quantas
colunas há em `FROZEN` e em `WETLAND`) é pré-requisito tanto do `BIRD_CAP` quanto do urso da
página 28; e o **governador de orçamento da 22 Fase 4** pode chegar antes e engolir o `BIRD_CAP`
(§6), o que é o desfecho desejado, não um conflito.


## 9. Invenções do prompt, registradas aqui

- **"Não calcula se consegue alcançar com pulo"** — pela metade. O pulo existe, é condicionado a
  `on_ground and degrau` ([wolf.gd:1257-1259](../../src/entities/wolf.gd#L1257-L1259)) e a 19
  verdeou o degrau de um bloco; a 12 acrescentou o terceiro ramo (`not degrau` → `_dig_arm()`). O que
  **não** existe é a aritmética (a sonda é `+1.0` fixo,
  [voxel_body.gd:181](../../src/entities/voxel_body.gd#L181)), o contador de tentativas, a
  desistência e a memória — e é isso que a página cobra, não o pulo.
- **"Drops são fracos"** — são **zero**: dos dois consumidores de `died`, um só incrementa contador
  ([main.gd:1128-1133](../../src/main.gd#L1128-L1133)) e o outro só toca um som
  ([audio_director.gd:491-492](../../src/audio/audio_director.gd#L491-L492)); nenhum escreve no
  inventário.
- **"Drops como carne, pena e troféu"** — não há item fora de id de bloco: `item == bloco`
  ([inventory.gd:29](../../src/items/inventory.gd#L29)) e os grep de `MEAT`, `FEATHER`, `feather`,
  `carne` e `trophy` em `src/` devolvem **zero**. As outras duas palavras do prompt só aparecem
  coladas em outra coisa — `pena` dentro de "apenas" (4 ocorrências) e `cabeca` em texto de prompt,
  cabeçalho HTTP e comentário de anatomia/câmera (5) — e nenhuma delas é item. Vira ids 23+ ou
  `[OPEN]` de forma, com o braço B do §3.7 registrado como o que seria preciso pagar.
- **"Registrar no Éter / `EchoLedger` a morte (já é o espírito do projeto)"** — o registro já é
  código: BLOOD 1,1 + FEAR 0,55 ([wolf.gd:1331-1332](../../src/entities/wolf.gd#L1331-L1332), dentro
  de `die()` aberta em [`:1324`](../../src/entities/wolf.gd#L1324)).
  `EchoLedger` não existe em `src/` e é `[TARGET]`
  ([`docs/design/02:132`](../design/02-innovations.md#L132)); canal de morte é o dossiê 03, e esta
  perna não o toca.
- **"Respeitar o HotSet/LOD já previsto no doc 04"** — previsto, sim; em código, não. O contrato
  registra "não existe LOD por distância" e os orçamentos que são código hoje são o passo de
  50 ms ([sim_clock.gd:5-7](../../src/core/sim_clock.gd#L5-L7)), o `SubtreeGuard` de 400 µs
  ([wolf.gd:452-453](../../src/entities/wolf.gd#L452-L453)), o teto de 12 mentes cujo produto já
  está escrito no comentário de [main.gd:10-17](../../src/main.gd#L10-L17) e — desde a 24, que
  pousou depois de esta página ser escrita — o **teto de tempo da malharia**, 8 000 µs
  ([voxel_world.gd:55](../../src/world/voxel_world.gd#L55)).
- **"Já existe som de pássaros, então a imersão está quebrada"** — o som existe
  ([audio_director.gd:101](../../src/audio/audio_director.gd#L101),
  [`docs/audio-provenance.md:98`](../audio-provenance.md#L98)) e é **cama de ambiência**, escolhida
  pela regra `"open"` a cada 1 s — não um evento de criatura. É contexto legítimo para priorizar
  a ave, mas não é o tipo de defeito em execução que furou a fila para a 19, e por isso a 20
  **não** fura a fila.
- **"BT compartilhado por arquétipo, estado no Blackboard/Mind"** — é a regra documentada do doc 04
  [`:44`](../design/04-local-ai-architecture.md#L44) e o comentário de
  [bt_tree.gd:2](../../src/ai/behavior/bt_tree.gd#L2), e é por isso que a tabela do §3.5 entra com
  esta perna: ela é a primeira compradora. Não é peça a "ligar", é peça a escrever.
- **"O mundo ainda não respira sozinho"** — era verdade sobre o **mundo de blocos** quando a página
  foi escrita, e a 12 mudou isso: hoje há **três** escritores, o jogador
  ([player.gd:737](../../src/entities/player.gd#L737),
  [`:763`](../../src/entities/player.gd#L763)) e o lobo escrevendo `AIR` no fim do cavar
  ([wolf.gd:1204](../../src/entities/wolf.gd#L1204)). Falsa sobre o Éter sempre foi: ele difunde 4×/s
  ([main.gd:27](../../src/main.gd#L27)) e os corpos são recolhidos 1×/s
  ([`:31`](../../src/main.gd#L31), `_reap_corpses()` em [`:1046`](../../src/main.gd#L1046)). O que falta
  respirar é vida com input zero de **espécies que não sejam o lobo** — um bloco a menos por pata é
  fôlego do terreno, não do palco vivo que ele pediu, e é isso que a pauta compra.

**Nenhuma linha de código desta perna foi escrita e a branch não abre agora.** A fila serializada
([`AGENTS.md`](../../AGENTS.md), "Escopo autorizado agora") tem **dez** elos pousados desde que esta
página foi registrada — 09, 10, 15, 14, 11, 19, 16 (`9b2c65a`, registro `bb13752`), 12 (`fa94cb5`),
17 (`95d519a`) e 23 (`05e8917` com as Fases 1–3 depois) — mais a **24** (`7b8924f`), e a fila **viva**
de hoje é **26 → 22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 28 → 13**. A posição da 20 não é
preferência, são três choques lidos: **depois da 18** porque as duas escrevem
[`src/world/block_defs.gd`](../../src/world/block_defs.gd) e a 18 gasta o id 17 (`PLANT`) — o troféu
começa em 23 (§3.7); **depois da 27** porque as duas escrevem `src/entities/wolf.gd` e `src/main.gd`,
e as bandas de spawn que o §3.9 desta página cita são o corpo que a 27 mexe; **antes da 28** porque o
urso é o degrau 5 da escada do §3.12 e só tem onde existir depois de a base comum do §3.10 — o
**#76** — pagar a segunda espécie. A 13 continua última pelo motivo registrado desde 2026-11-20:
nenhuma mudança de `Channel.COUNT` cai no meio da fila. **Duas branches abertas em
`src/entities/wolf.gd` é o incidente do dossiê 03**, que apagou uma versão já conferida — é por isso
que a ordem está escrita aqui, antes do código, e não deduzida depois.

