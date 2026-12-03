# 27 — A boca da toca: o lobo abre a entrada, e o lar da matilha reajustado

Dossiê de **leitura de código**, não de corrida: nenhuma engine rodou aqui e nenhum número
publicado foi re-medido por este arquivo. Entra na fila porque o dono pediu assim em 2026-11-26,
no mesmo prompt da pauta de fauna, e o registro vem **antes** de qualquer linha de `src/`
(mandato 4 de [`AGENTS.md`](../../AGENTS.md)). As duas frases dele que esta página responde:
"**veja o plano dos lobos, cavar buraco pra toca, reajuste pra não ficar exagerado**" e
"**deixar mais vivo e ajustar o spawn de lobos e tocas também**". Todas as citações
`arquivo:linha` foram re-derivadas contra a `main` de `7d44230` (o pouso da 24), não contra as
folhas que descrevem as pernas antigas.

**O que a leitura devolve, e é ela que corta o pedido.** O cavar **existe** e já pousou: a lavra do
lobo remove um voxel **gerado**, escreve em `world.edits` e imprinta WORK
([wolf.gd:1204](../../src/entities/wolf.gd#L1204), [`:1209`](../../src/entities/wolf.gd#L1209)),
com a cláusula de proveniência `not world.edits.has(pos)`
([`:1077-1078`](../../src/entities/wolf.gd#L1077-L1078)) e **dois** motivos nomeados no dossiê
[12](12-bicho-cavando-voxel.md) §3.2 — o empurrão sem degrau
([wolf.gd:1266](../../src/entities/wolf.gd#L1266)) e a entrada achada pelo nariz
([`:1165-1181`](../../src/entities/wolf.gd#L1165-L1181)). A toca **existe** e já pousou: centros em
`_dens` ([main.gd:149](../../src/main.gd#L149)), fundação até `DEN_COUNT`
([`:653`](../../src/main.gd#L653), aplicada em [`:794`](../../src/main.gd#L794)), separação mínima
([`:661`](../../src/main.gd#L661), conferida em [`:724`](../../src/main.gd#L724)) e componentes
conexos publicados no `diagnostics()` ([`:759`](../../src/main.gd#L759),
[`:1458`](../../src/main.gd#L1458)). **Entre os dois não existe nada**: `grep -n "boca\|cav\|escav"
src/main.gd` devolve zero ocorrências, e o próprio comentário da toca declara que nenhum outro
campo é guardado ([`:145-146`](../../src/main.gd#L145-L146)). "Cavar buraco pra toca" é, portanto,
**ligar as duas peças que já existem**, e não construir uma terceira. É isso que cabe nesta página
— e o "não ficar exagerado" entra como aritmética contra o orçamento de malha que a 24 acabou de
pinar ([voxel_world.gd:55](../../src/world/voxel_world.gd#L55)), não como adjetivo.

## 1. Premissas nomeadas

**A. Uma toca só é abrigo se tiver uma célula de entrada que um corpo passe.** Falsificável em
headless: fundar uma toca cuja célula de entrada está ocupada por neve e exigir que, sem input do
jogador, o lobo a deixe livre — e que `world.get_block(entrada)` mude de `SNOW` para `AIR`
**dentro do mesmo chunk** do centro. O par anti-farsa é a toca já desimpedida: ela **não cava
nada** (premissa B), senão a checagem verdeia por decoração.

**B. Boca é causada, não desenhada.** Se toda toca cavasse uma boca por padrão, a escavação seria
textura de mundo — e o mandato 1 recusa sucesso fingido. A frase falsificável: `edits_novos == 0`
num mundo onde as três tocas nascem sobre coluna desimpedida, e `edits_novos > 0` num palco onde
uma delas nasce enterrada. O número que decide é o **contador de motivação**, não a presença do
buraco.

**C. O teto é de dreno de malha, não de voxels.** Seis voxels num chunk são um remalha; seis voxels
espalhados por três chunks são três remalhas — e um remalha de chunk único custa
**45,04 – 152,74 ms** de trabalho `[MEASURED]` em `95d519a`, distribuído a no máximo
`MESH_FRAME_BUDGET_US = 8000` µs por frame ([voxel_world.gd:55](../../src/world/voxel_world.gd#L55),
as duas guardas em [`:797`](../../src/world/voxel_world.gd#L797) e
[`:812`](../../src/world/voxel_world.gd#L812)). Falsificável: `chunks_sujos == 1` e, no fim do lote,
`pending_meshes() <= 8` ([`:1063`](../../src/world/voxel_world.gd#L1063)) com `dropped_ticks == 0`.
Traduzido: **uma boca cabe em 6–19 frames de fila; três bocas simultâneas em três chunks já não
cabem no `esper_max_frames` medido no pouso da 24 (24–27/64)**.

**D. "Mais vivo" sem mente nova é sinal, não corpo.** O passo de simulação divide 50 ms
([sim_clock.gd:5-7](../../src/core/sim_clock.gd#L5-L7)) e a conta da casa é 12 mentes × 400 µs =
4,8 ms ([main.gd:10-17](../../src/main.gd#L10-L17)); o gargalo medido desta árvore nunca foi o
censo, foi o **boot** (936–962 ms de geração, 4 225–4 977 ms de malharia com a janela congelada —
[AGENTS.md](../../AGENTS.md), "O que doeu nas corridas históricas"). Então a premissa falsificável
desta página é: publicar a **distância do jogador a cada lobo vivo** e o **agregado dos `motivos`
de recusa** antes de mexer em qualquer constante de spawn, e mostrar que a boca aumenta o sinal
lido pelo jogador (WORK no Éter + voxel em `world.edits`) sem aumentar o número de mentes.

## 2. Estado real do código (lido, não medido)

- **A toca é um centro e nada mais.** `var _dens: Array = []`
  ([main.gd:149](../../src/main.gd#L149)) com o comentário que **proíbe** o segundo campo: "A
  COLUNA nao e guardada -- e `Vector2i(int(center.x), int(center.z))`, e uma lista com dois campos
  para o mesmo fato e um campo que pode mentir"
  ([`:145-146`](../../src/main.gd#L145-L146)). Fundação em `_place_request()`
  ([`:791`](../../src/main.gd#L791)) enquanto `_dens.size() < DEN_COUNT`
  ([`:794`](../../src/main.gd#L794)); entrada pela mordaca `_entrada()`
  ([`:828`](../../src/main.gd#L828)); sem toca, `_sem_toca()`
  ([`:839`](../../src/main.gd#L839)) deixa `den = -1` impresso. No disco a toca são **três floats**
  ([`:1183`](../../src/main.gd#L1183), lidos em [`:1271-1273`](../../src/main.gd#L1271-L1273)). O
  lobo guarda o **índice**: `var den: int = -1` ([wolf.gd:186](../../src/entities/wolf.gd#L186)),
  gravado em [`:1388`](../../src/entities/wolf.gd#L1388) e lido em
  [`:1421`](../../src/entities/wolf.gd#L1421).
- **O cavar tem um só acumulador e dois fornecedores.** `DIG_MATERIALS`
  ([wolf.gd:110-115](../../src/entities/wolf.gd#L110-L115): SNOW, SAND, DIRT, GRASS),
  `DIG_STEPS_BEFORE = 8` ([`:129`](../../src/entities/wolf.gd#L129)), `DIG_WORK = 0,42`
  ([`:138`](../../src/entities/wolf.gd#L138)), o sentinela `DIG_NONE`
  ([`:142`](../../src/entities/wolf.gd#L142)); `_dig_ok()`
  ([`:1077-1078`](../../src/entities/wolf.gd#L1077-L1078)), `_dig_cell(prefer)`
  ([`:1102`](../../src/entities/wolf.gd#L1102)), `_dig_arm()`
  ([`:1130`](../../src/entities/wolf.gd#L1130)), `_dig_reset()`
  ([`:1144`](../../src/entities/wolf.gd#L1144)) e `_dig_step(dt)`
  ([`:1159`](../../src/entities/wolf.gd#L1159)), chamado do tick em
  [`:925`](../../src/entities/wolf.gd#L925) e armado do frame em
  [`:1266`](../../src/entities/wolf.gd#L1266). **A cadência real está medida pela própria 12**: do
  oitavo passo em diante o corpo soma `dt` contra `BlockDefs.hardness`
  ([`:1196-1202`](../../src/entities/wolf.gd#L1196-L1202)) — neve 0,25 s, areia 0,30, terra 0,35,
  grama 0,38 ([block_defs.gd:136-139](../../src/world/block_defs.gd#L136-L139)) — e o comentário
  do ramo (b) publica **13 passos, 0,65 s até o buraco** na neve
  ([wolf.gd:1169-1170](../../src/entities/wolf.gd#L1169-L1170)), com três comprometimentos até
  cruzar aos 76 passos ([`:1160-1163`](../../src/entities/wolf.gd#L1160-L1163)). Ou seja: **a
  escavação já é auto-limitada por tempo** — uma boca não estoura nada porque não há como escavar
  mais de um voxel a cada ~0,65–3,8 s.
- **O orçamento que decide o tamanho já é código, e é de duas grandezas.** `MESH_BUDGET := 2`
  chunks por frame ([main.gd:28](../../src/main.gd#L28)) e `MESH_FRAME_BUDGET_US: int = 8000` µs
  ([voxel_world.gd:55](../../src/world/voxel_world.gd#L55)), perguntado **antes de um chunk entrar**
  ([`:797`](../../src/world/voxel_world.gd#L797)) **e antes de cada nível**
  ([`:812`](../../src/world/voxel_world.gd#L812)), com o chunk fatiado devolvido à fila. A conta de
  edição existe e separa span de trabalho ([`_record_edit_cost()` `:1222`](../../src/world/voxel_world.gd#L1222),
  publicado por `edit_mesh_cost()` [`:1243`](../../src/world/voxel_world.gd#L1243) e no `diagnostics()`
  [main.gd:1463](../../src/main.gd#L1463)); `mesh_frame_worst()`
  ([voxel_world.gd:1077](../../src/world/voxel_world.gd#L1077)) e `pending_meshes()`
  ([`:1063`](../../src/world/voxel_world.gd#L1063)) são as duas réguas que este gate usa. O `_mark()`
  que carimba o chunk ([`:1194-1212`](../../src/world/voxel_world.gd#L1194-L1212)) é o que transforma
  um `set_block` em fila de malha.
- **A geometria do lobo não exige poço.** `DIMS = (0,75; 0,95; 1,35)`
  ([wolf.gd:96](../../src/entities/wolf.gd#L96)) e `PHASE_SCALE = [0,45; 0,72; 1,0]`
  ([`:89`](../../src/entities/wolf.gd#L89)) — um adulto cabe em **uma** célula de altura (0,95 < 1,00)
  e o filhote cabe em metade de uma. Não há motivo geométrico para escavar vertical, e este dossiê
  não escava.
- **Spawn e bandas já têm três degraus e sete motivos contados.** `WOLF_COUNT := 5`
  ([main.gd:9](../../src/main.gd#L9)), `CENSUS_CAP := 12` ([`:18`](../../src/main.gd#L18)),
  `SAFE_SPAWN_DIST := 32,0` ([`:24`](../../src/main.gd#L24)), `RESPAWN_DELAY := 45,0`
  ([`:30`](../../src/main.gd#L30)), `PACK_COHESION_RADIUS := 24,0` ([`:39`](../../src/main.gd#L39)),
  `SPAWN_BANDS = [[16,46],[46,70]]` ([`:637`](../../src/main.gd#L637)), `SPAWN_ATTEMPTS := 24`
  ([`:638`](../../src/main.gd#L638)), `PACK_LEASH := 18,0` ([`:646`](../../src/main.gd#L646)),
  `DEN_COUNT := 3` ([`:653`](../../src/main.gd#L653)), `DEN_MIN_DIST := 48,0`
  ([`:661`](../../src/main.gd#L661)). `_spawn_home_point()`
  ([`:875`](../../src/main.gd#L875)) tenta **quatro** faixas — a mordaca em torno da toca
  ([`:880`](../../src/main.gd#L880)) e as bandas 1/2/3
  ([`:881-883`](../../src/main.gd#L881-L883), com a 3 indo até `_band_edge()`
  [`:860-863`](../../src/main.gd#L860-L863), o clamp de 6 m da borda) — e conta sete motivos de
  recusa ([`:885-886`](../../src/main.gd#L885-L886)): `perto`, `visivel`, `coluna`, `molhado`,
  `encaixado`, `vazia`, `perto_de_toca`. O predicado de segurança é único:
  `_spawn_point_ok()` ([`:849`](../../src/main.gd#L849)) exige ≥ 32 m **e** visada bloqueada.
- **O journal conta edições, não origens.** A projeção ordena **todas** as chaves de `world.edits`
  e as serializa com o id de bloco ([tick_journal.gd:17-20](../../src/persistence/tick_journal.gd#L17-L20));
  `FORMAT_VERSION = 1` ([`:4`](../../src/persistence/tick_journal.gd#L4)) e o roster é **tipado em
  `Wolf`** ([`:22-23`](../../src/persistence/tick_journal.gd#L22-L23)). Consequência para esta
  página: a boca entra no hash **como o que ela é** — uma edição do mundo — sem tocar na projeção.

## 3. O que a peça exige

### 3.1 A boca entra como **terceiro fornecedor do `_dig_scent`**, não como ramo novo

- **A (escolhido): a toca pede a célula, o nariz entrega.** O slot `_dig_scent` já é "o alvo veio
  do nariz, não do empurrão" ([wolf.gd:1165-1168](../../src/entities/wolf.gd#L1165-L1168)) e já
  carrega consigo a janela dos 8 passos, o acumulado de dureza, a cláusula de proveniência e o
  imprint de WORK — tudo em [`:1172-1210`](../../src/entities/wolf.gd#L1172-L1210). Esta perna
  acrescenta **um produtor** para esse slot: quando o lobo tem `den >= 0`
  ([`:186`](../../src/entities/wolf.gd#L186)) e a célula de entrada da sua toca está ocupada por um
  material de `DIG_MATERIALS`, ele escreve essa célula em `_dig_scent` na cadência de farejo que já
  existe (`SCENT_PERIOD`, [dossiê 12 §3.2 (b)](12-bicho-cavando-voxel.md)). Zero constante nova de
  acumulação, zero `intent` novo, zero arquivo novo, zero campo novo.
- **B (rejeitado): a fundação cava.** `main.gd` escrever os voxels da entrada num lote, no instante
  em que `_dens.append()` ([`:799`](../../src/main.gd#L799)) aceita o centro. Rejeitado por três
  leituras: (i) é o burst que a premissa C proíbe — 3 tocas × 3 chunks = 9 remalhas de uma vez
  contra o `MESH_BUDGET := 2` ([main.gd:28](../../src/main.gd#L28)) e o teto de 8 000 µs
  ([voxel_world.gd:55](../../src/world/voxel_world.gd#L55)); (ii) o mundo ganharia geometria **sem
  testemunha de comportamento** — a promessa do pedido é "o lobo abre a toca", não "a toca nasce
  aberta"; (iii) a 12 já tem a checagem que exige que a escavação seja **causada** por um estado
  que se mede (`abrir_passagem_depois_de_bloqueio`). Reabre com número: se `boca_e_gated_por_obstaculo`
  (§5.4) verdear e mesmo assim nenhuma boca aparecer numa sessão real de 120 s em headless, o
  culpado é o produtor (A está morto de fome), não o burst — e aí B entra como **plano B honesto**,
  com o lote medido no `mesh_frame_worst()`.
- **C (rejeitado): `intent` novo.** Um ramo "escavar_a_toca" na `Selector`
  ([wolf.gd:452-453](../../src/entities/wolf.gd#L452-L453)) custa re-derivar as assinaturas do
  journal, porque `intent` é campo hashiado ([tick_journal.gd:35](../../src/persistence/tick_journal.gd#L35)).
  Rejeitado pela regra da casa (mandato 3, item 6) e porque o slot do nariz entrega a mesma coisa
  com zero migração.

### 3.2 A boca é horizontal, de até seis células, e morre dentro de um chunk

O teto entra como **duas cláusulas verificáveis**, não como um tamanho de túnel:

1. **`DEN_MOUTH_CAP := 6`** — seis é o que a premissa C autoriza no pior caso medido: um chunk
   sujo = um remalha de 45,04–152,74 ms = **6 a 19 frames** de fila a 8 000 µs por frame, com o
   `esper_max_frames` já medido em 24–27/64 no pouso da 24. Seis células bastam para uma entrada de
   corpo único (o adulto tem 0,95 m de altura, cabe em uma célula: §2) e para a boca visível do lado
   de fora. O número **não** é geologia, é orçamento — e é por isso que mora em constante com o
   readback da régua no comentário, no molde de `DIG_STEPS_BEFORE`
   ([wolf.gd:129](../../src/entities/wolf.gd#L129)).
2. **um só chunk** — o predicado existe: `Coords.chunk_of(b)`
   ([coords.gd:31-35](../../src/world/coords.gd#L31-L35)). Uma célula cuja chave de chunk difere da
   célula anterior **não entra** na boca; a escavação para ali e o lobo volta a tentar na cadência
   de farejo. Consequência honesta: uma toca fundada perto da borda de chunk ganha uma boca curta.
   É aceitável **porque** o que se promete é "a entrada está livre", não "a toca tem formato".
3. **nada de vertical** — cavar para baixo criaria um poço que o jogador pode calçar e que a fila
   de gravidade da 17 ([`block_update_queue.gd`](../../src/world/block_update_queue.gd)) não
   preenche por cima; o §6 proíbe.

### 3.3 O estado da boca é **derivado do mundo**, não guardado pela toca

A pergunta que a página tem de responder antes do código é "onde mora o progresso da escavação", e
a resposta é em lugar nenhum: **a boca está aberta se e somente se a célula de entrada não está em
`DIG_MATERIALS`** — lida por `world.get_block` ([wolf.gd:1078](../../src/entities/wolf.gd#L1078)) e
pela cláusula `not world.edits.has(pos)` do `_dig_ok`. Vantagens medidas em linhas: `_dens` continua
três floats ([main.gd:1183](../../src/main.gd#L1183), [`:1271-1273`](../../src/main.gd#L1271-L1273)),
o comentário que proíbe o segundo campo
([`:145-146`](../../src/main.gd#L145-L146)) continua verdadeiro, `FORMAT_VERSION` não se move
([tick_journal.gd:4](../../src/persistence/tick_journal.gd#L4)) e **não existe migração de save**.
Perda assumida: se a perna 17 derrubar um bloco dentro da boca, o lobo re-cava — o que é
comportamento correto disfarçado de retrabalho, e custa um `set_block` por recomprometimento.

### 3.4 O reajuste de spawn e tocas — primeiro a colheita, depois a constante

O dono pediu "ajustar". Ajustar **o quê** é decisão que esta leitura **não toma no escuro**, e o
motivo é a regra da casa: *"se a resposta da última [pergunta] for 'não existe', o trabalho do bloco
é a colheita"* ([AGENTS.md](../../AGENTS.md), "As quatro perguntas"). Não existe hoje nenhum número
publicado de **quão longe** o jogador está dos lobos, nem de quantas tocas se fundam numa sessão
real — `den_components()` ([main.gd:759](../../src/main.gd#L759)) e `den_min_dist()`
([`:737`](../../src/main.gd#L737)) existem e são publicados ([`:1457`](../../src/main.gd#L1457)),
mas nunca foram lidos **como distribuição de presença** em corrida. Então:

- **(a) Colheita primeiro**, sem gameplay novo: por lobo vivo, a distância ao jogador em cada
  amostra; por toca, `ok`/recusa com os sete `motivos` agregados; e o `esper_max_frames` do lote.
  Isto é o commit (a) do §7 e a régua de todos os braços abaixo.
- **(b) `DEN_COUNT` 3 → 4** (braço B1, **não escolhido agora**): a geometria cabe — a caixa útil é
  116 × 116 m (clamp de 6 m em [main.gd:861-862](../../src/main.gd#L861-L862) sobre 128 × 128) e
  quatro pontos com separação ≥ `DEN_MIN_DIST = 48`
  ([`:661`](../../src/main.gd#L661) ) existem nela. O custo é a fundação passar a ser **recusada
  mais vezes**: cada fundação gasta `SPAWN_ATTEMPTS = 24`
  ([`:638`](../../src/main.gd#L638)) sorteios por tentativa × 4 faixas
  ([`:879-883`](../../src/main.gd#L879-L883)) e o `motivos["perto_de_toca"]` cresce com o quadrado
  das tocas. Entra **só** com a colheita (a) mostrando `motivos["perto_de_toca"]` baixo e a
  checagem `quatro_tocas_se_separam` (§5.8) verde.
- **(c) `DEN_MIN_DIST` 48 → 40** (B2, rejeitado): encolhe a recusa comprando a separação que é a
  resposta exata do furo #16 — o dono percorreu o vale inteiro vendo um lobo porque as tocas eram
  longe **demais**, e 48 m foi o número derivado do arco (`> PACK_COHESION_RADIUS` de 24 m, comentário
  [`:655-660`](../../src/main.gd#L655-L660)). Rebaixar sem número é desfazer a perna.
- **(d) Encurtar `SPAWN_BANDS` para 12–40** (B3, **rejeitado por gate já pousado**): a 14 gateou
  "nunca spawnar na frente do jogador" com `SAFE_SPAWN_DIST = 32` **e** visada bloqueada
  ([`_spawn_point_ok()` `:815`](../../src/main.gd#L849), dossiê
  [14](14-convivio-da-alcateia.md) §3.4). Aproximar a banda 1 para 12 m cria um sorteio que passa a
  existir quase todo em recusa, e o `motivos["perto"]`/`["visivel"]` estouram — a régua da 16 é
  justamente `soma(motivos) == buscas × SPAWN_ATTEMPTS`.
- **(e) Mais lobos** (B4, adiado com número): `WOLF_COUNT` ([`:9`](../../src/main.gd#L9)) e
  `CENSUS_CAP` ([`:18`](../../src/main.gd#L18)) **não** são o gargalo de µs — a conta é 4,8 ms de
  árvore contra 50 ms de passo ([`:10-17`](../../src/main.gd#L10-L17)) e o `worst_sim_ms` medido do
  pouso da 24 é 14,36 ms com `perdidos=0`. O que sobe com um lobo é **contrato**: a equação do boot
  que o journal exige (`wolves.size() + fila == Main.WOLF_COUNT`,
  [tests/tick_journal_test.gd:80-85](../../tests/tick_journal_test.gd#L80-L85)) e as checagens
  `censo_respeita_teto` / `load_leva_todo_o_censo` da 11. Entra quando (a) mostrar que o jogador
  está passando 120 s sem ver nenhum lobo — **aí a causa é distância, não contagem**, e a correção
  é B1, não B4.

### 3.5 Flora: a boca não toca planta nenhuma

O dono mandou ser "cirúrgico com a fauna e flora". Traduzido em cláusula: a lista que a boca remove
**é a que já existe** — `DIG_MATERIALS` ([wolf.gd:110-115](../../src/entities/wolf.gd#L110-L115)),
que contém o **bloco de solo** GRASS (id 1) e não contém nem a bancada (id 22) nem o mato
decorativo `[PLANT]` (id 17) que a perna 18 vai gastar
([block_defs.gd:11-24](../../src/world/block_defs.gd#L11-L24) hoje para em 0–8 e 19–22, `COUNT = 23`
em [`:37`](../../src/world/block_defs.gd#L37); os ids **9–18 seguem reservados** pelo doc
[10](../design/10-world-layers-and-block-physics.md), [`:230-231`](../design/10-world-layers-and-block-physics.md#L230-L231)).
Se a 18 pousar antes desta, a checagem `boca_nao_toca_planta` passa a ter comprador real; se esta
pousar antes, a checagem nasce com a asserção vazia **declarada vazia**, não verde por omissão.

## 4. Custo — as quatro perguntas

- **Roda por frame, por tick ou às vezes?** No **tick de 20 Hz**, dentro do `_dig_step` que já roda
  em [`:925`](../../src/entities/wolf.gd#L925), e **armado** na cadência de farejo (0,25 s), não por
  frame. O trabalho novo é uma `get_block` + um `Coords.chunk_of` por lobo com `den >= 0` por
  amostragem. Nada entra no `_physics_process` ([`:1215`](../../src/entities/wolf.gd#L1215)).
- **Quantas entidades são alcançadas?** Até 12 lobos (teto em [main.gd:18](../../src/main.gd#L18)),
  3 tocas ([`:653`](../../src/main.gd#L653)), ≤ 6 voxels por boca, ≤ 18 edições novas por mundo. O
  journal vê 18 chaves a mais em `edits` ([tick_journal.gd:17-20](../../src/persistence/tick_journal.gd#L17-L20)).
- **Aloco no caminho quente?** Não: nenhuma coleção nova, nenhum `Dictionary` novo, nenhuma closure
  nova — a boca reescreve um `Vector3i` que já existe (`_dig_scent`).
- **Como sei que ficou melhor — e o log existe?** Os instrumentos existem e são publicados:
  `pending_meshes()` ([voxel_world.gd:1063](../../src/world/voxel_world.gd#L1063)),
  `mesh_frame_worst()` ([`:1077`](../../src/world/voxel_world.gd#L1077)), `edit_mesh_cost()`
  ([`:1243`](../../src/world/voxel_world.gd#L1243)), `diagnostics()["dens"]/["edits"]`
  ([main.gd:1450-1457](../../src/main.gd#L1450-L1457)). O que **não** existe é a distribuição de
  presença do jogador × lobos — por isso a colheita é o commit (a), e por isso o número de
  `worst_sim_ms` desta perna só vale publicado **com a janela ao lado** (regra do furo #31 e do
  #56, [AGENTS.md](../../AGENTS.md)).

## 5. Gate em headless

```sh
godot --headless --path . --check-only --script src/entities/wolf.gd
godot --headless --path . --script tests/aether_reactions_test.gd
godot --headless --path . tests/smoke_test.tscn
```

1. **`boca_e_causada_por_entrada_ocupada`** — nasce **vermelho** (nenhum produtor de `_dig_scent`
   hoje): toca com a célula de entrada em SNOW; exige `edits_novos >= 1` e o par
   `antes=SNOW depois=AIR`, impresso com o `den` do lobo.
2. **`boca_nao_cobre_dois_chunks`** — `chunks_sujos == 1` no lote inteiro, com o `Coords.chunk_of`
   ([coords.gd:31](../../src/world/coords.gd#L31)) das seis células impresso lado a lado. É a
   checagem da premissa C.
3. **`voxel_por_comprometimento_e_um`** — `voxels_por_passo == 1` e o tempo entre dois voxels ≥
   `DIG_STEPS_BEFORE` + dureza (0,65 s na neve medida em [wolf.gd:1168-1169](../../src/entities/wolf.gd#L1168-L1169)).
   Vale como testemunha de que a boca **não** é lote (braço B do §3.1).
4. **`boca_e_gated_por_obstaculo`** — o par anti-farsa da premissa B: toca desimpedida devolve
   `edits_novos == 0` e `armou == 0`. Sem esta, a 1 verdeia por decoração.
5. **`dreno_da_boca_cabe_no_orcamento`** — `pending_meshes() <= 8`,
   `mesh_frame_worst().worst_frame_ms <= teto_dreno` e `dropped_ticks == 0`, com a janela amostrada
   ao lado do número. O teto não se move para a checagem passar.
6. **`boca_nao_toca_construcao_alheia`** — a cláusula do furo #22 (dossiê
   [12](12-bicho-cavando-voxel.md) §3.2) vale para a boca: nenhuma célula em `world.edits` **antes**
   do lobo é removida, `BENCH` é intocável, e a parede de teste do palco escreve com `record = false`
   (§2 da 12).
7. **`boca_sobrevive_ao_save_sem_campo_novo`** — save/load reproduz a boca aberta **e** o dicionário
   gravado continua com a mesma forma: `keys(dens[i]).size() == 3`
   ([main.gd:1183](../../src/main.gd#L1183), [`:1271-1273`](../../src/main.gd#L1271-L1273)); é a
   checagem que paga o **#77**.
8. **`quatro_tocas_se_separam`** — escrita agora, **corrida só se o braço B1 do §3.4 for aceito**:
   `den_components() == 4` com `den_min_dist() >= DEN_MIN_DIST` e a soma dos `motivos` igual a
   `buscas × SPAWN_ATTEMPTS` (a régua do furo #18, pouso da 16).
9. **`boca_nao_consome_rng_da_sessao`** — o produtor novo não toca `_population_rng`
   ([main.gd:104](../../src/main.gd#L104)) nem o `_rng` do lobo; a mesma semente devolve a mesma
   sequência já conferida por [tests/simulation_rng_test.gd](../../tests/simulation_rng_test.gd)
   (censo **27**).
10. **`boca_nao_esconde_o_eter`** — o WORK do voxel removido cai na mesma célula do do jogador
    ([wolf.gd:1209](../../src/entities/wolf.gd#L1209), offset 0,5 como em
    [player.gd:742](../../src/entities/player.gd#L742)) e `Channel.COUNT` continua **3**
    ([aether_field.gd:9](../../src/world/aether_field.gd#L9)): a boca não é canal novo.
11. **`lar_nao_nasce_sobre_copa`** — escrita agora, paga o **#80**: exige, na coluna aceita pelo
    sorteio, que o bloco lido em `world.surface_height()` **não** seja `LEAVES`
    ([voxel_world.gd:1373-1379](../../src/world/voxel_world.gd#L1373-L1379) devolve o primeiro sólido e
    folha é sólida — [block_defs.gd:103-120](../../src/world/block_defs.gd#L103-L120) não zera `LEAVES`),
    e imprime `copa_rejeitada` ao lado de `coluna`, `molhado` e `encaixado` no mesmo dicionário de
    motivos ([main.gd:885-886](../../src/main.gd#L885-L886)). Testemunha: a grade de 32 × 32 já medida
    devolve `7=68` de 1 024 ([tests/smoke_test.gd:51](../../tests/smoke_test.gd#L51)).
12. **Censo.** `EXPECTED_CHECKS` ([tests/aether_reactions_test.gd:162](../../tests/aether_reactions_test.gd#L162),
    **367** nesta leitura; a linha de asserção é [`:3303`](../../tests/aether_reactions_test.gd#L3303))
    sobe com as checagens deste lote, e o rodapé do `smoke_test.tscn` sobe junto — a régua da casa é
    "nenhuma checagem a menos", não "o número que eu digitei".

## 6. O que NÃO fazer (a cláusula "não ficar exagerado", em nove linhas)

- **Nenhuma câmara, túnel, poço ou "sala da alcateia"**. Uma boca de até 6 células horizontais em
  um chunk. A **câmara** é a pauta da perna [28](28-urso-do-gelo-e-o-trofeu-que-avanca.md), que é o
  segundo comprador da pergunta "quem escava um abrigo" — e é por isso que ela existe, não por gosto.
- **Nenhum `set_block` em lote na fundação da toca** (§3.1 B).
- **Nenhum campo novo em `_dens` nem chave nova no save** (§3.3; paga o #77).
- **Nenhum `intent` novo** (§3.1 C): `intent` é hashiado
  ([tick_journal.gd:35](../../src/persistence/tick_journal.gd#L35)).
- **Nenhum `Channel.COUNT`, `FORMAT_VERSION` ou `GEN_VERSION`**
  ([aether_field.gd:9](../../src/world/aether_field.gd#L9),
  [tick_journal.gd:4](../../src/persistence/tick_journal.gd#L4),
  [world_gen.gd:26](../../src/world/world_gen.gd#L26)).
- **Não subir `MESH_BUDGET`** ([main.gd:28](../../src/main.gd#L28)) **nem o teto da 24**
  ([voxel_world.gd:55](../../src/world/voxel_world.gd#L55)) para acomodar a boca: se o dreno não
  cabe, o que desce é `DEN_MOUTH_CAP`.
- **Nenhum id de bloco novo**: a boca remove materiais que já existem, não cria nada
  ([block_defs.gd:37](../../src/world/block_defs.gd#L37) continua 23).
- **Nenhuma varredura de mapa** atrás da entrada: a célula é a da toca do lobo, uma por amostragem.
- **Nenhum número de spawn mexido sem a colheita do §3.4 (a)** — e `SPAWN_BANDS` encurtada abaixo de
  `SAFE_SPAWN_DIST` não entra em hipótese algum (§3.4 d), porque o gate é da 14.

## 7. Commits atômicos

(a) Colheita de presença e de recusa, com o `esper_max_frames` do lote — nenhuma linha de gameplay;
(b) o produtor da boca em `_dig_scent` com 1, 3 e 4; (c) o teto de chunk e de cap com 2, 5 e 6;
(d) a prova de disco com 7, 9 e 10; (e) B1 com 8 e o portão de copa com 11, **só** se a colheita
autorizar; (f) status,
`README.md`, índice de `docs/planos/` e evidência em `docs/evidence/toca-cavada-27/` no padrão das
pernas pousadas — uma pasta por linha de história, com os logs arquivados e `artifacts.sha256`
conferido por `sha256sum -c`.

Branch `feat/toca-cavada-27`, base `main` no ponto atual, `merge --no-ff`, dono o agente
`toca-cavada-27`. A perna escreve `src/entities/wolf.gd`, `src/main.gd` e o runner de reações — os
mesmos arquivos de 20, 22, 26 e 18 — e por isso a posição dela na fila serializada está registrada
no [AGENTS.md](../../AGENTS.md) **antes** do código, não deduzida depois.

## 8. Furos e débitos que esta leitura abre, com dono

**A base do índice é 75, não 65, e a razão é uma régua que a casa não rodava.** Esta folha abriu com
**#71**, **#72**, **#73**. Contados contra as *demais refs*, os três colidem ou quase: a `main` para em
**#64** (varrida `git grep -E '#6[0-9]\b' HEAD -- '*.md'`) e as duas pernas em voo já escreveram furos
próprios que ainda não estão nela — `feat/agua-viva-rio-e-escoamento-26` abre **#67**, **#68** e
**#69** na sua página 26 (linhas 192, 206 e 215 **daquela branch**, com a renumeração contada no status
dela: "não existe **#65** nem **#66**") e `feat/oraculo-nativo-fase4b-22` tem **#71** e **#72** — a
frase "o **#71** é meu" está na linha 2 974 daquela cópia da página 22, o **#72** nasce na linha 3 145,
e a linha 3 153 discute o **#70** como sendo do amostrador da 17/24. **Nenhum desses quatro números é
ponteiro conferível**: a `main` tem 2 245 linhas naquele arquivo e nenhum `docs/planos/26-*.md`, e a
casa não tem régua de ponteiro entre refs — então eles saem escritos como prosa, que é a única forma de
não virar caso falso na `check_doc_anchors.py`. E o **#71** da 22 é de 25 de novembro, depois desta
página ter sido escrita. É a terceira vez que a casa pisa índice:
**#46→#50** e **#47→#49** no pouso da Fase 2 da 23, por colisão com o `load_pack` síncrono da 22. A
diferença desta vez é que a colisão foi vista **antes** de publicar, e a lição vira débito nomeado no
fim desta seção: a varredura de índice tem de rodar `git grep "furo #" $(git for-each-ref ...)`, não só
a árvore de trabalho. Os três furos abaixo passam, então, a **#75**, **#76** e **#77**, deixando
**#73–#74** como folga para as duas pernas em voo fecharem o que estiverem escrevendo agora — folga que
**encolheu**: quando esta folha abriu, a folga ia a **#74** e **#72** estava livre; **#72** foi tomado
pela 22 nesta mesma janela. **Depois desta folha fechar**, a leitura que escreveu o dossiê 28 trouxe um
quarto furo com número — **#80**, o portão de lar que aceita copa de árvore como chão, com **#78**
deixado de folga e **#79** já dono na página 20 — e ele entra aqui, e não na 28, porque quem mexe nos
portões de spawn é esta perna (§3.4).

- **#75 — `world.edits` não tem teto nem custo publicado por origem.** A boca soma até 18 chaves e
  o `state_hash` ordena e serializa **todas** elas por tick
  ([tick_journal.gd:17-20](../../src/persistence/tick_journal.gd#L17-L20)); hoje o `journal.worst_us`
  ([main.gd:1488](../../src/main.gd#L1488)) é lido com o mundo quase intacto. Dono: perna 27, com o
  par `edits=0` × `edits=18` no mesmo cenário. Antes de qualquer câmara da 28 — que é quem **realmente**
  multiplica edições.
- **#76 — o dano do jogador é um `if target is Wolf` sem else**
  ([main.gd:1105-1107](../../src/main.gd#L1105-L1107)), e a mira itera `wolves`
  ([`:953-958`](../../src/main.gd#L953-L958)). Enquanto não há segunda espécie é inofensivo; no dia
  da 20/28 um alvo não-lobo **não sofre dano e não imprime nada** — o pior tipo de silencioso. Dono:
  perna 20, com a checagem `dano_chega_a_especie_nao_lobo`. Esta página não toca nas linhas: quem
  abre o comprador abre o conserto.
- **#77 — a boca é o primeiro atributo de mundo da toca e a casa decide derivar, não guardar.**
  Se alguém guardar `boca` em `_dens`, o `dens` do save muda de forma
  ([main.gd:1183](../../src/main.gd#L1183), [`:1271-1273`](../../src/main.gd#L1271-L1273)) sem
  `FORMAT_VERSION` e o comentário de [`:145-146`](../../src/main.gd#L145-L146) passa a mentir. Dono:
  perna 27, com a checagem 7 pagando o número.
- **#80 — o portão de spawn lê a coluna pelo topo atual, e topo atual pode ser copa.** Acrescentado
  **depois** dos três de cima, pela leitura que escreveu o dossiê [28](28-urso-do-gelo-e-o-trofeu-que-avanca.md)
  (a numeração pula para **#80** porque **#78** fica de folga para as pernas em voo e **#79** já tem
  dono na página 20). `world.surface_height()` ([voxel_world.gd:1373-1379](../../src/world/voxel_world.gd#L1373-L1379))
  desce do teto do chunk e para no **primeiro sólido**, e `LEAVES` é sólido: `init_tables()` zera
  `_solid` só para `AIR` e `WATER` ([block_defs.gd:103-120](../../src/world/block_defs.gd#L103-L120)),
  com `LEAVES` ficando no `1` do laço. O portão do sorteio ([main.gd:906](../../src/main.gd#L906),
  seguido de `_volume_clear` em [`:911`](../../src/main.gd#L911) e `_spawn_point_ok` em
  [`:914`](../../src/main.gd#L914)) aceita, portanto, uma coluna cujo chão é o topo de uma árvore:
  `feet = y + 1` cai no ar acima da copada, e o `home` do lobo passa a ser um galho — com a ronda de
  `WANDER_RADIUS` (22 m) e a mordaca de 18 m medidas a partir dele. Não é hipótese: a grade de
  32 × 32 que a suíte já pinça devolve **68 de 1 024** colunas com `LEAVES` como bloco de topo
  (`BIOME_BASE_TOP_HIST = "1=476 3=6 4=161 5=313 7=68"`, [tests/smoke_test.gd:51](../../tests/smoke_test.gd#L51),
  conferida coluna a coluna em [`:1752-1757`](../../tests/smoke_test.gd#L1752-L1757)) — **6,6 %** das
  colunas amostradas. Dono: perna 27, porque é ela que mexe nos portões de lar (§3.4); a checagem é a
  11 do §5, com o motivo impresso no mesmo dicionário dos outros sete. A 28 é a segunda compradora:
  o habitat do urso precisa ler `biome_at` (coluna **gerada**), não o topo atual, justamente para não
  herdar esta confusão.
- **Débito de índice (pago pela re-derivação da 20, na mesma passada desta folha):** o corpo de
  `_on_wolf_died` mudou-se quando a 16 escreveu `src/main.gd`, e a página 20 carregava três ponteiros
  para a linha velha — que hoje é branca. A re-derivação de 2026-11-26 da escada de fauna rodou e os
  três foram reescritos contra o corpo atual
  ([`main.gd:1128-1133`](../../src/main.gd#L1128-L1133)); `check_doc_anchors.py` na página 20 desta
  árvore dá **497** ponteiros conferidos e **0** casos objetivos.
- **Como a régua lê ponteiro (aprendido ao escrever o parágrafo acima):** `check_doc_anchors.py` tem
  **dois** padrões — o de link `](…gd#LNN)` e o nu `caminho/arquivo.gd:NNN` em qualquer lugar do
  texto ([tools/check_doc_anchors.py:61-62](../../tools/check_doc_anchors.py#L61-L62)), inclusive dentro
  de crase. Um número de **outra árvore** escrito na forma conferível vira caso falso na régua da
  trabalho, porque a régua só conhece a árvore em que roda. Então os quatro números de branch do §8
  estão escritos como prosa ("linha 2 974 daquela cópia"), e o instrumento que falta é nomeado: **não
  existe varredura de ponteiro entre refs** — o que existe é `git grep` de texto.
- **Débito de régua (o que esta folha aprendeu ao renumerar):** nenhum documento do repositório
  publica a contagem de furos por ref, então um índice novo se escolhe olhando a `main` — e a `main`
  está **atrasada** em relação às duas pernas em voo. Dono: quem escreve o próximo furo; o
  instrumento é uma linha de `git grep` sobre `for-each-ref`, arquivada junto do número.
