# 26 — Água viva: o rio não existe, a água não escoa, e a cor do rio não tem portador

Dossiê de **leitura de código**, aberto a pedido do dono em 2026-11-25, na própria conversa:
*"certo, a agua tem que melhorar, ter cor de rio quando for rio, trabalahr fsica dos fluidos, pois ela
nao tem comportamento de fluido, nao entra onde deveria entrar e aswsim vai, melhorar isso pro favor e
outras cosias que faltavam, textura, cresciemnto de mato, arvore, plantas e assim vai, tudo relacioado
ao ambiente pra ser vivo"*. O registro vem **antes** de qualquer linha de `src/`, como exige o mandato 4
de [`AGENTS.md`](../../AGENTS.md). Números de `arquivo:linha` desta página são da base da branch —
**`36e842c`**, a `main` local — conferidos nesta árvore arquivo por arquivo. Onde um número é da perna
24, que está em voo, a revisão `99bbbde` está escrita junto, porque as duas árvores têm `voxel_world.gd`
diferentes: **851 linhas** na base contra **1 055** na ponta da 24.

O pedido tem três partes e a leitura devolve três ausências diferentes, cada uma com dono e instrumento.
A quarta parte do pedido — textura, crescimento de mato, árvore, planta — **já tem página**: o
crescimento é o dossiê [`18-mundo-vivo-grama-e-mato.md`](18-mundo-vivo-grama-e-mato.md), a textura dos
blocos é a Fase 5 do [`23-elevacao-visual-agua.md`](23-elevacao-visual-agua.md), e a forma da folha é o
quarto grupo de malha que a perna 24 está reescrevendo agora. Nada disso entra aqui; o §8 diz onde cada
um fica na fila e por quê.

## 1. Premissa nomeada

**Não há rio no mundo: há cubas fechadas que o ruído de `_basin` afunda até abaixo do mar, e a água é o
preenchimento estático desse buraco. Rio é outra coisa — um canal contínuo, descendente, com nascente e
foz — e nada no repositório calcula descida. Água é outra coisa também: entra onde tem espaço abaixo e
do lado, e nada no repositório move uma célula de água.**

Falsificável em três instrumentos, cada um na grandeza que lhe compete:

- **headless (geração)** decide a forma do canal: a projeção tem de devolver um caminho 4-vizinho
  contínuo de uma nascente até uma célula que encosta o nível do mar, o leito **não sobe** em nenhum
  passo dele, e as cubas velhas de `_basin` continuam existindo como lago — rio e lago são coisas
  diferentes na saída, não no nome.
- **headless (escoamento)** decide o fluido: cavar um buraco encostado no canal faz a água entrar nele
  em passos finitos, e a coluna que cede não pode encher célula **acima** do nível da própria fonte.
- **janela** decide a cor: só a sonda com GPU ligada pode dizer que o rio *parece* rio, e é ela — não a
  suíte — que grepa `SHADER ERROR` e compara dois PNGs do mesmo enquadramento. Headless não compila
  shader nenhum; a casa não publica número de cor vindo de corrida que não desenha nada.

Os dois sentidos que o item 3 do ciclo de trabalho exige:

- **braço vermelho de origem**: contra o código de hoje, a checagem do canal nasce vermelha porque não
  há canal nenhum — `grep -n "WATER" src/world/world_gen.gd` devove **uma** escrita de água no
  repositório inteiro, e ela é um `range(h + 1, SEA_LEVEL + 1)`
  ([`world_gen.gd:195-196`](../../src/world/world_gen.gd#L195-L196)). O escoamento nasce vermelho porque a
  única fila de física do mundo filtra por gravidade
  ([`block_update_queue.gd:89`](../../src/world/block_update_queue.gd#L89)) e a água não tem gravidade
  ([`block_defs.gd:156`](../../src/world/block_defs.gd#L156) é o único `_gravity` ligado, o da areia).
- **braço de indiferença**: onde não há canal, o mundo é **byte a byte o de hoje**. A passada de
  acumulação não pode mover uma célula fora do canal nem fora do seu raio de corte, e é isso que a
  re-derivação das quatro assinaturas de terreno de [`tests/smoke_test.gd:24-31`](../../tests/smoke_test.gd#L24-L31)
  vai ter de mostrar coluna por coluna — elas mudam **porque o rio existe**, e a checagem tem de dizer
  *onde* mudaram, não só que mudaram.

## 2. Estado real do código (lido, não medido)

### 2.1 A água do mundo tem um único writer, e ele é um nível

`generate_chunk` é a única linha em `src/` que escreve `Block.WATER` no mundo gerado:

```gdscript
# src/world/world_gen.gd:195-196
for y in range(h + 1, VoxelConfig.SEA_LEVEL + 1):
    c.set_block(x, y, z, BlockDefs.Block.WATER)
```

É preenchimento por altura absoluta: se a coluna está abaixo de `SEA_LEVEL = 26`
([`voxel_config.gd:13`](../../src/world/voxel_config.gd#L13)), enche até 26; senão, não tem água nenhuma.
Não há fluxo, não há fonte, não há nível por célula, não há dreno. Os outros dois lugares que citam
`WATER` em `src/` são leitura: `place_falling_block` aceita bloco em cima de líquido
([`voxel_world.gd:328-330`](../../src/world/voxel_world.gd#L328-L330)) e `tile_for` devolve o tile 9
([`block_defs.gd:222-223`](../../src/world/block_defs.gd#L222-L223)).

### 2.2 O que o dono chama de rio é uma cuba

`surface_height` ([`world_gen.gd:94-108`](../../src/world/world_gen.gd#L94-L108)) soma três termos e um
recorte de spawn:

```gdscript
# src/world/world_gen.gd:104-106
var bs: float = _basin.get_noise_2d(float(x), float(z))
var cuba: float = clampf((-bs - 0.18) / 0.60, 0.0, 1.0)
var h: float = 27.0 + n1 * 10.0 + mask * 23.0 - cuba * 22.0
```

O `_basin` é ruído de frequência `0,0055` e **1 oitava** ([`:58`](../../src/world/world_gen.gd#L58),
[`setup` `:70`](../../src/world/world_gen.gd#L70)) — manchas grandes e lisas. Uma mancha dessas afunda a
baixada até 22 blocos, o fundo dela fica abaixo de 26, e o §2.1 enche. O resultado é o que está na
tela: um espelho d'água ** arredondado, sem direção, sem entrada e sem saída**, ladeado por areia porque
`biome_of` devolve `WETLAND` em `h <= SEA_LEVEL + 1`
([`world_gen.gd:129-130`](../../src/world/world_gen.gd#L129-L130)) e `surface_block` faz `WETLAND → SAND`
([`:165-168`](../../src/world/world_gen.gd#L165-L168)). É um lago. Chamar de rio é o que a tela faz, não o
código.

Existe um segundo `-22 blocos` no mundo, e também não é rio: `_carved`
([`world_gen.gd:206`](../../src/world/world_gen.gd#L206)) abre cavernas e túneis **dentro da rocha**, abaixo
do topo, e só fora da plataforma de spawn.

### 2.3 A fila que existe não aceita água

O `BlockUpdateQueue` (perna 17) é a única mecânica de célula-que-se-move no repositório, e ela é
construída para areia:

- a entrada filtra por gravidade: `if not BlockDefs.has_gravity(world.get_block(p)): return`
  ([`block_update_queue.gd:89`](../../src/world/block_update_queue.gd#L89));
- `has_gravity` tem **um** caso ligado — `_gravity[Block.SAND] = 1`
  ([`block_defs.gd:156`](../../src/world/block_defs.gd#L156), função em
  [`:169`](../../src/world/block_defs.gd#L169)); a água está explicitamente fora
  ([`block_defs.gd:107-112`](../../src/world/block_defs.gd#L107-L112): `_solid = 0`, `_opaque = 0`,
  `_draw = LIQUID`, `_drop = AIR`, `_hard = 0,05`, e `_gravity` nunca ligado);
- o estado é **um valor por célula** (`_pending: Dictionary` `:20`, gravado em `:95` como
  `_pending[p] = _step + RECHECK_DELAY`), com re-teste em 1 tick (`RECHECK_DELAY`
  [`:15`](../../src/world/block_update_queue.gd#L15)), teto de 256 resoluções/tick e 8 192 na fila
  ([`:13-14`](../../src/world/block_update_queue.gd#L13-L14)), e `_due()` ordena **por Y descendente**
  ([`:103-117`](../../src/world/block_update_queue.gd#L103-L117)) — que é a ordem certa para um bloco cair
  e a ordem errada para um líquido espalhar, onde o vizinho lateral importa tanto quanto o de baixo.

Ou seja: a água não entra onde deveria entrar porque **nenhum caminho do código a move**, não porque o
mesher não desenha. O mesher desenharia: `set_block` suja os chunks do vizinho
([`voxel_world.gd:302-312`](../../src/world/voxel_world.gd#L302-L312)) e emite `block_changed` (`:312`).

### 2.4 A cor da água é global, e o portador por coluna existe — escrito `1.0`

O material é um shader de GLSL embutido, sem recurso importado
([`water_surface.gd`](../../src/world/water_surface.gd), montado em
[`voxel_world.gd:114`](../../src/world/voxel_world.gd#L114), acessor `water_material()` em
[`:137-138`](../../src/world/voxel_world.gd#L137-L138)). A cor dele vem de **um par de uniformes globais**:

```glsl
// src/world/water_surface.gd:58-59
uniform vec4 shallow_color : source_color = vec4(0.34, 0.62, 0.63, 1.0);
uniform vec4 deep_color : source_color = vec4(0.02, 0.11, 0.24, 1.0);
```

e a mistura é uma função da **profundidade da coluna**, não do tipo de água: `body` por
`absorb_per_block` ([`:186`](../../src/world/water_surface.gd#L186)) sobre `col_blocks = COLOR.g * 4.0`
([`:175`](../../src/world/water_surface.gd#L175)). Um rio raso e rápido e um lago fundo têm a mesma cor; o
que muda entre eles é o verde-azulado do `shallow` para o azul do `deep`.

O portador por coluna existe e está vazio. O grupo de água escreve o `COLOR` em
[`voxel_world.gd:775-779`](../../src/world/voxel_world.gd#L775-L779):

```gdscript
cols.append(Color(
    water_flags.x if corner.y == 1 else 0.0,   # R: máscara de onda
    water_flags.y,                             # G: profundidade em quartos
    0.0 if f == 4 or f == 5 else 1.0,          # B: face vertical
    1.0))                                      # A: escrito, lido por ninguém
```

`R`, `G` e `B` têm comprador no shader (`:153`, `:173`, `:175`). **`A` não tem**: é constante `1.0`, e o
mesmo comentário do furo #43 se aplica do outro lado do canal — um atributo gravado e não lido é um
canal aberto, não um defeito fechado. É o **furo #67** desta página (escrito primeiro como #64; o índice
já tinha dono na `main` — ver o §10).

### 2.5 O atlas tem ordem de RNG, 41 slots sem dono e mip sem borda

Os 14 pintores consomem **um único** `RandomNumberGenerator` em sequência
([`voxel_atlas.gd:13-14`](../../src/world/voxel_atlas.gd#L13-L14), chamadas
[` :16-29`](../../src/world/voxel_atlas.gd#L16-L29), `_water` em `:25`, `_bench` por último em `:29`), e o
fruto fecha com `srgb_to_linear()` (`:35`) e `generate_mipmaps(false)` (`:36`). Consequência dura:
**inserir um pintor no meio muda os tiles de todos os blocos depois dele**, e `generate_mipmaps(false)`
sem tratamento de borda faz um tile **vizinho de índice** sangrar no mip do tile de água quando a
superfície amostra longe do centro da célula. Tiles livres: `23…63` (a grade é 8×8 = 64,
[`voxel_atlas.gd:5-6`](../../src/world/voxel_atlas.gd#L5-L6)); os `10…18` estão reservados pelo doc 10
([`block_defs.gd:39`](../../src/world/block_defs.gd#L39)) e os ids de bloco `9…18` pelo mesmo documento
([`block_defs.gd:5-8`](../../src/world/block_defs.gd#L5-L8)). É o **furo #68**.

### 2.6 A plataforma de spawn é um disco plano no meio do relevo

`_spawn_flatten` ([`world_gen.gd:111-119`](../../src/world/world_gen.gd#L111-L119)) substitui a altura por
um `base` fixo dentro de `d ≤ 6` do centro e o mistura ao ruído até `d = 16`. Dentro do disco,
`surface_height` é **constante**: não existe "vizinho mais baixo", e qualquer descida que entre ali tem
de decidir por ordem fixa de vizinhos, não por altura. Um traçado ingênuo ou **morre no disco** ou
**atravessa o spawn por dentro**, e o spawn é onde o jogador nasce. É o **furo #69**, e ele tem de ser
decidido antes do traçado, não depois.

## 3. O que a peça exige

### 3.1 Dono do estado

Três donos, e nenhum deles é `main.gd`:

| Estado | Dono | Por quê |
| --- | --- | --- |
| A projeção do rio (leito, acúmulo, correnteza) | `WorldGen` | É regra de geração, pura em `(x, z)` + seed. Já tem precedentes: `biome_of`/`biome_at` ([`world_gen.gd:129-146`](../../src/world/world_gen.gd#L129-L146)) são projeção lida, "nada aqui e gravado no mundo". |
| A coluna d'água que se move | `src/world/water_sim.gd` (novo) | O `BlockUpdateQueue` é da perna 17, é de gravidade e tem um valor por célula (§2.3). Água precisa de regra própria e do seu teto próprio. |
| A escrita no mundo | `VoxelWorld.set_block` | Continua a única mão que escreve voxel, com `record` e `block_changed` intactos ([`voxel_world.gd:302-312`](../../src/world/voxel_world.gd#L302-L312)). |

`main.gd` ganha **três linhas**: nó no `_ready`, `step` depois do `block_updates.flush` na
[`_sim_tick` `:343-344`](../../src/main.gd#L343-L344), e uma chave no `diagnostics()`
([`:1310`](../../src/main.gd#L1310)). O objeto-deus não vira simulador de fluido.

### 3.2 Rio: acumulação D8 sobre o relevo, corte dentro de `surface_height`

**Decisão.** Duas tabelas calculadas uma vez por `setup`, puras da seed, e consultadas por
`surface_height`:

1. `_down[]` — para cada uma das 16 384 colunas, o vizinho 4-oposto de **menor** `base`; empate resolvido
   por **ordem fixa de índice de vizinho**, nunca por sorteio nem por ordem de visita; sem vizinho mais
   baixo ⇒ `-1` (fosso ou disco do §2.6).
2. `_accum[]` — contagem de colunas que drenam por cada célula, acumulada numa passada em ordem de
   **altura decrescente** (a mesma classe de ordem do `_due()` da perna 17, `Y` descendente) para que o
   resultado não dependa da ordem de varredura.

O corte vem do acúmulo, com *burn-in* que impõe a monotonicidade:

- `canal = _accum ≥ RIVER_MIN_ACCUM` e a célula não está dentro do disco de spawn (§2.6);
- `corte = clamp(1 + floor(log(_accum / RIVER_MIN_ACCUM) * RIVER_CUT_GAIN), 1, RIVER_MAX_CUT)`;
- segunda passada, na mesma ordem decrescente: `thalweg = base - corte` **não pode subir** ao descer por
  `_down` — onde subir, o corte cresce até não subir. Isto é o que torna o §3.5 "água nunca sobe"
  verdade **por construção**, e não por sorte de ruído;
- `surface_height` devolve `thalweg` na célula de canal e `base` fora dela.

**Por dentro de `surface_height`, e não como edits depois do `generate()`**: `surface_height` é a única
leitura de relevo que os outros têm. O mundo expõe a sua ([`voxel_world.gd`](../../src/world/voxel_world.gd)
é chamada em [`main.gd:322`](../../src/main.gd#L322) e [`:844`](../../src/main.gd#L844), e o Éter lê a direta
do gerador em [`main.gd:1006`](../../src/main.gd#L1006)), o lobo anda e fareja pela mesma coluna (o
*step-up* da perna 19 e `_scent_ground_y`), e o spawn seguro exige altura e visada no
`_spawn_point_ok` ([`main.gd:787`](../../src/main.gd#L787)). Um rio gravado como `edits` depois faria
**duas verdades** de relevo no mesmo mundo, e é exatamente a classe do furo #22 (bancada apontando para
o ar): quem pergunta a altura e quem pergunta ao bloco discordariam.

**Fork rejeitado — braço (b), rio como estado mutável do `VoxelWorld`.** Rejeitado porque a projeção tem
de sobreviver a `load` sem migrar save, e `apply_edits` escreve por `_write_raw` e **não** emite
`block_changed` ([`voxel_world.gd:214`](../../src/world/voxel_world.gd#L214)), enquanto o `load_game`
reconstrói o mundo pela seed e recusa gerador antigo em [`main.gd:1129-1138`](../../src/main.gd#L1129-L1138):
um rio-edit precisaria de migração de save no meio da fila de versão. Reabre com o número: se a passada
de acumulação custar mais de **+120 ms** no boot medido (hoje **936–962 ms** `[MEASURED]`, tabela de
orçamentos do AGENTS), o estado pré-calculado passa a valer o save migrado.

### 3.3 Onde a água do rio nasce na geração

O corte sozinho faz uma vala seca: `range(h + 1, SEA_LEVEL + 1)` (§2.1) fica **vazia** quando o leito
escavado ainda está acima de 26, e é isso que a maior parte do canal será. A regra, escrita aqui antes
do código:

- **cama** `bed = base - corte`, **lâmina** até `água_topo = base - 1` — um bloco abaixo do chão natural
  das margens, que é o que faz o rio ter barranca em vez de transbordar para o lado;
- fora do canal, `água_topo` continua sendo `SEA_LEVEL`, ou seja, **a linha atual não muda de letra**;
- na junção, `max(base - 1, SEA_LEVEL)`: perto da foz o rio já está abaixo do mar e a foz vira estuário
  largo do jeito que o `SEA_LEVEL` já faz hoje;
- a coluna do leito e das barrancas usam `surface_block`/`biome_of` com a altura **cortada**, o que
  alarga o `WETLAND` ao longo do canal e põe areia na margem — comportamento desejado, e é parte do que
  as assinaturas do §7 vão registrar.

### 3.4 Cor por tipo sem bloco novo: `COLOR.a` da água vira correnteza

**Decisão.** `BlockDefs.Block.WATER` continua sendo o único bloco de água; o `Draw.LIQUID` continua um
grupo de malha; e o tipo passa a viajar no canal morto do §2.4:

```
COLOR.a de água = clamp(log(_accum / RIVER_MIN_ACCUM) * RIVER_FLOW_GAIN, 0, 1)   # 0 no lago, →1 no rio
```

lido do mesher pela projeção (`gen` já mora na classe: [`voxel_world.gd:63`](../../src/world/voxel_world.gd#L63)
segura `gen: WorldGen`, e `generate()` chama `gen.setup(p_seed)` em
[`voxel_world.gd:156`](../../src/world/voxel_world.gd#L156)) — então o mesher sabe o tipo da coluna sem
estado novo, sem save migrado e sem `block_changed`. No shader, `COLOR.a` passa a ter três compradores
em [`water_surface.gd`](../../src/world/water_surface.gd): `mix` da paleta para um `river_color`, avanço de
fase em `wave_speed` proporcional à correnteza, e espuma de barranca condicionada a `a > 0`.

**Fork rejeitado — bloco `WATER_RIVER` novo.** Custaria um id novo (a reserva `9…18` do doc 10 está em
[`block_defs.gd:5-8`](../../src/world/block_defs.gd#L5-L8), e um id **fora** dela é decisão de save format
que o dono não tomou), um `Draw` novo ou a água dividida em dois grupos de surface com dois materiais e
duas planilhas de `tile_for`, e o `has_gravity`/`is_opaque`/`_hard`/`_drop` todos com linha nova. O
portador existe de graça e é o espelho exato do achado que a perna 23 já registrou (#43). Reabre com o
número: se `COLOR.a` não chegar ao `fragment()` legível na sonda de janela — `fracao` de pixels do canal
deslocados para a paleta do rio **< 0,5** com o corte verde no headless — o portador é fraco e o bloco
volta à mesa.

### 3.5 Escoamento: `src/world/water_sim.gd`, braço de coluna

**Braço A (escolhido) — fila de propagação por coluna, sem campo de nível.** Estado mutável zero fora do
mundo: o simulador guarda uma fila de **células a tentar**, com relógio interno próprio (sem RNG, sem
dependência do `clock.tick`, igual ao `_step` do `BlockUpdateQueue` — [`block_update_queue.gd:20-24`](../../src/world/block_update_queue.gd#L20-L24)),
e três regras:

1. **cai**: célula de água com `AIR` logo abaixo ⇒ a água desce uma célula (escreve embaixo, apaga
   em cima);
2. **esparrama**: sem `AIR` abaixo, mas com vizinho lateral `AIR` **e** lâmina da coluna própria
   maior que `WATER_MIN_DEPTH` ⇒ cede uma célula ao vizinho, nunca acima do nível da fonte;
3. **drena**: célula de água cuja coluna vizinha mais baixa tem leito abaixo dela segue a descida do
   §3.2 — o canal é autossustentado pela fonte (o `thalweg`), não por uma pilha de blocos criados.

Massa é conservada **por coluna** (a lâmina de quem cede diminui), não por célula, e isso é o que o dono
vai ver: abrir um canal para o lado faz a água entrar, e o nível final assenta no nível da fonte.

**Braço B (rejeitado, com o número que reabre) — campo de nível por célula** (`PackedByteArray` de
1 048 576 células, 0…15). Compra superfície real, pressão e balde, e custa: um `block_changed` por
célula por tick contra o orçamento da perna 24, migração de save (o campo é estado, entra no disco), um
quarto grupo de mesher para a superfície inclinada, e a projeção de cor do §3.4 substituída por leitura
de nível. **Reabre quando** o A não fechar a checagem `agua_nao_sobe` (§5.1 item 6, que imprime
`acima_da_fonte=0`) em três posições de cava diferentes, ou quando o dono pedir balde/represa como
mecânica.

**Fork de reuso rejeitado**: estender o `BlockUpdateQueue` para líquido. Custaria a régua da perna 17 —
o `ticks=1000 leituras=0` que prova que "a fila não varre" e o teto de 256 resoluções/tick passam a
ser **compartilhados** com a água, e o `_due()` de Y descendente (§2.3) teria de ganhar ordenação por
tipo. Duas físicas diferentes dentro de um orçamento de uma só é o tipo de acoplamento que a casa
regista como débito, não como economia.

### 3.6 Onde roda no tick, e quem paga a malha

Ordem na `_sim_tick`: `block_updates.flush(clock.tick)` ([`main.gd:343`](../../src/main.gd#L343)) →
**`water_sim.step(dt)`** → `block_spawner.step(dt)` ([`:344`](../../src/main.gd#L344)). O escoamento roda
**depois** da fila de gravidade e **antes** do spawner porque a queda de um bloco sobre a água é o caso
que a perna 17 já desenha: se o escoamento visse a célula ainda em voo, escreveria água em cima de um
bloco que ainda não pousou.

Cada escrita é um `set_block(p, b, true)` → o chunk suja → a malha drena pelo **orçamento da perna 24**,
que é a régua nova deste lote e já existe na branch dela: `MESH_FRAME_BUDGET_US = 8000` com **duas**
guardas — antes de o chunk entrar e antes de cada nível — no `process()` de
`99bbbde:src/world/voxel_world.gd:322` e `:336`, corpo em `:309-359`. Ponteiros de **outra árvore**, por
isso em texto e não como link: a mesma linha `:322` é branca na base desta perna, e um link que casa
numa célula vazia é a face do **#28** que a regra 7 do ciclo de trabalho cobra. O escoamento **não** pode
aumentar `MESH_BUDGET` ([`main.gd:28`](../../src/main.gd#L28) — quatro dossiês o proíbem) nem o teto da 24:
se o lote de um flood estourar o frame, o trabalho continua no frame seguinte pela fila, e isso é o
contrato do dossiê 24.

O quiesce do save precisa do sim junto: `settle_block_updates`
([`main.gd:1298-1307`](../../src/main.gd#L1298-L1307)) roda a fila da areia até `queued == 0`; a água em
trânsito tem de esvair na mesma janela, senão o save grava um estado que o jogo ainda estava mudando —
a mesma promessa de `no_disco=6 fantasma_no_disco=0` da perna 17. A função passa a incluir
`water_sim.stats()["queued"]` e o `diagnostics()` passa a publicar o par (`passos`, `escritas`, `fila`).

### 3.7 Textura de rio no atlas

Quatro tiles novos (`23…26`) pintados **depois** de `_bench` ([`voxel_atlas.gd:29`](../../src/world/voxel_atlas.gd#L29)),
para não tocar a sequência do RNG dos 14 pintores existentes (§2.5), escolhidos por **correnteza** e não
por bloco: `tile_for` recebe o `flow` por parâmetro de chamada no mesher (a linha já existe em
[`voxel_world.gd:605`](../../src/world/voxel_world.gd#L605)) e **nenhum id de bloco muda**. A borda do tile
é pintada com a cor própria replicada, porque o `generate_mipmaps(false)` de `:36` não conhece a borda —
é o conserto local do **#68** dentro do que esta perna paga.

## 4. Custo — as quatro perguntas

| Pergunta | Resposta com número |
| --- | --- |
| Roda por frame, por tick ou às vezes? | A projeção: **uma vez** por `setup` (16 384 colunas, duas passadas em ordem de altura). O escoamento: **por tick** (20 Hz), com teto próprio `FLOW_PER_TICK` e fila `FLOW_QUEUED`. A malha do que ele escreveu: **por frame**, dentro do teto de 8 000 µs da perna 24. |
| Quantas entidades alcança? | 16 384 colunas no mapa; o canal é **alvo de 400–1 200 células** para o mundo 128×128 (número a medir na primeira corrida, não a prometer); 64 chunks potencialmente sujos por tick no pior caso, drenados a `MESH_BUDGET = 2` ([`main.gd:28`](../../src/main.gd#L28)) e `MESH_FRAME_BUDGET_US = 8000` na branch da 24. |
| Aloco no caminho quente? | `_down`/`_accum`/`_corte` são **três** `PackedInt32Array` de 16 384 ≈ **192 KB** por mundo, alocados uma vez; o `Dictionary` da fila do sim é o análogo do `_pending` da perna 17 ([`block_update_queue.gd:20`](../../src/world/block_update_queue.gd#L20)), limitado por `FLOW_QUEUED`. Nenhuma alocação por célula escoada — e isso é o débito registrado: a casa ainda não colhe alocação do caminho quente (AGENTS, "Alocação no caminho quente existe e não é medida"). |
| Como sei que ficou melhor? | Headless: as 8 checagens do §5.1 com a linha literal, o `mesh_frame_worst()` da perna 24 (`budget_us/level_us/scan_us/commit_us/frame_us`) e a composta do dossiê 07. Janela: a sonda do §5.2, `SHADER ERROR 0` e o par de PNGs. Boot e malha contra a medição da perna 24 (chunk único **45,04–152,74 ms**, piso de quadro **6,06 ms**, `[MEASURED]` em `95d519a`), com o **#60** na mesa: a composta é régua de par (corrida, janela amostrada), não de número solto. |

## 5. Gate

### 5.1 Headless — runner próprio, `tests/water_world_test.gd`

Runner novo, no precedente da perna 17 (`tests/block_physics_test.gd`), com o seu `EXPECTED_CHECKS`
e **sem tocar** nos censo de `tests/aether_reactions_test.gd` (que a perna 24 e a 22 Fase 4 estão
escrevendo agora — colisão de arquivo, item 6 de "Branches"). Oito checagens, todas nascendo vermelhas:

1. `rio_e_canal_continuo` — o conjunto de canal forma **um** caminho 4-vizinho de uma nascente a uma foz;
   imprime `nascente=x,z foz=x,z celulas=N saltos=0`.
2. `leito_nunca_sobe` — `thalweg[_down[c]] <= thalweg[c]` em toda célula de canal;
   imprime `violacoes=0 passos=M`.
3. `rio_nao_e_cuba` — as cubas de `_basin` continuam alagadas **e** o canal chega ao mar: distingue lago
   de rio na saída, não no nome. Imprime `cubas=N canais_com_foz=M`.
4. `cor_tem_portador` — malha um chunk com canal e lê o `COLOR.a` do grupo de água: `>0` na célula de
   rio, `==0` no lago, **igual nos quatro cantos** do quad de topo; imprime as amostras. Esta é a que
   paga o **#67**.
5. `agua_entra_na_cava` — cava uma poça encostada no canal e corre passos finitos: as células viram
   `WATER`; imprime `passos=N fundo=T topo=B`.
6. `agua_nao_sobe` — nenhuma célula acima do nível da fonte é molhada; imprime `acima_da_fonte=0`.
7. `escoamento_paga_o_orcamento` — escritas/tick ≤ `FLOW_PER_TICK` **e** o frame do lote fica abaixo do
   teto da 24; imprime `worst_frame_ms teto_dreno_ms budget=8.00` com as três peças lidas **depois** do
   dreno (é o conserto do **#61** aplicado a esta checagem, não o erro repetido).
8. `quiesce_esgota_a_agua` — `settle_block_updates()` devolve `quiet=true` com a fila do sim em zero e
   `agua_no_disco` igual ao estado vivo; imprime `passos=N fila=0`.

A saída do mesher fora do canal **não** ganha checagem nova de geometria: as quatro assinaturas do §7 já
são a testemunha, e checagem que não pode falhar é remoção de código adiada (ciclo, item 7).

**O vermelho correu, e está arquivado no commit `7693eb1`.** Quatro corridas em `d087a96` (base `main`
= `26c7f33`, `src` intocado: `git diff --name-only main...HEAD -- src` devolve **0**) dão o mesmo rodapé
`16 checagens 9 falhas 1/9 testes concluidos` — **10,458 / 11,147 / 11,099 / 11,218 s**, exit 1,
`OK censo de checagens 16/16`, `SCRIPT ERROR` **0** nas quatro. A linha arquivada é a da quarta
([`gate_vermelho_run4.log`](../evidence/agua-viva-26/gate_vermelho_run4.log)); a terceira imprimiu a
própria string de formato (11 especificadores contra 10 argumentos) e por isso **não** mediu nada —
o motivo, a correção e o que cada uma das quatro vale estão em
[`readback.md`](../evidence/agua-viva-26/readback.md). A checagem 4 já sai vermelha com a medida do
defeito, não com a sentinela: `valores_unicos_no_grupo=1` sobre **420** vértices do grupo de água,
`sem_tinta=420` e topo plano em `26.88` (= `SEA_LEVEL 26 + 1 − WATER_TOP_DROP 0,12`, lido de
[`voxel_config.gd:13`](../../src/world/voxel_config.gd#L13) e
[`voxel_world.gd:34`](../../src/world/voxel_world.gd#L34)) — o `COLOR.a` morto que o **#67** descreve.

#### 5.1.1 O contrato de nomes que o runner exige

O vermelho é **por nome**, não por `call`: a perna 17 mediu que chamar um método ausente imprime
`SCRIPT ERROR` e **aborta o passo**, e passo abortado perde checagem em silêncio (mandato 1). Então o
runner procura cada peça por `has_method`, `get_script_constant_map()` e `ResourceLoader.exists()`, e quem
implementar com outro nome recebe a linha `FALHA` com a ausência escrita, não um stack. A lista é a
assinatura do contrato — os mesmos nomes que as tabelas do §3 usam:

| Peça | Nome exigido | Onde o runner olha |
| --- | --- | --- |
| Projeção do rio | `river_columns() -> Array[Vector2i]`, `is_river(x, z)`, `thalweg_at(x, z) -> int`, `downstream_of(x, z) -> Vector2i` (`(-1,-1)` = sem jusante), `flow_at(x, z) -> float` | `WorldGen` (`GEN_METHODS`, checagens 1–3 e 4) |
| O simulador | o arquivo `res://src/world/water_sim.gd` existe, `extends RefCounted`, com `setup(world)`, `step(dt) -> int`, `stats() -> Dictionary` | `SIM_PATH` + `SIM_METHODS` (checagens 5–8) |
| Os tetos | `FLOW_PER_TICK`, `FLOW_QUEUED`, `WATER_MIN_DEPTH` como constantes do script | `SIM_CONSTS` via `get_script_constant_map()` (checagens 5 e 7) |
| A testemunha no F3 | a chave `water_flow` dentro de `diagnostics()`, com `queued`, `writes_last_tick`, `writes_total`, `flow_per_tick`, `worst_writes` | `DIAG_KEY` (checagens 7 e 8) |
| O orçamento herdado | `MESH_FRAME_BUDGET_US` e `mesh_frame_worst()` com `budget_us/level_us/scan_us/commit_us/frame_us` | lidos **por nome** da classe do loop, porque a base desta branch ainda não tem a 24 (checagem 7) |

`EXPECTED_CHECKS = 16`: **5** de abertura (argumento limpo, `main.tscn` instanciada, os três andaimes
vivos) + **8** do gate + **3** de fechamento (limpeza dos nós do runner, todos os testes devolvendo
`true`, o censo). Checagem nova move este número na mesma linha.

### 5.2 Sonda em janela — o único instrumento que pode dizer "parece rio"

Cena de sonda em `.tools/`, com GPU real: `SHADER ERROR 0` (headless não compila shader nenhum) e o par
de PNGs do **mesmo** enquadramento, um com `--water=rio` e outro controle na base, comparados por
**deslocamento de matiz dentro da caixa projetada do canal** — a lição do furo do gate anterior: medir o
defeito na unidade da reclamação, não um substituto. Números da sonda vão para `docs/evidence/` com
`.gdignore` (a regra do #45/#47), `artifacts.sha256` gerado por último.

## 6. O que NÃO fazer

- **Nenhum id de bloco novo, nenhum canal do Éter novo, nenhuma mudança de formato de save além do
  `GEN_VERSION`**: `9…18` continuam reservados ([`block_defs.gd:5-8`](../../src/world/block_defs.gd#L5-L8)),
  `Channel.COUNT` fica **3** ([`aether_field.gd:9`](../../src/world/aether_field.gd#L9)) e `FORMAT_VERSION`
  fica **1** ([`tick_journal.gd:4`](../../src/persistence/tick_journal.gd#L4)).
- **Não** mexer `MESH_BUDGET` nem o teto da 24 para "acomodar" o escoamento (§3.6).
- **Não** escrever água por `apply_edits` nem por `_write_raw`: a fila da perna 17 e o re-malhe dependem
  do `block_changed` ([`voxel_world.gd:312`](../../src/world/voxel_world.gd#L312)).
- **Não** tocar em `src/ai/`, `native/`, `src/entities/wolf.gd` nem em `block_defs.gd` além da tabela de
  tiles — é visual/mundo, e a cláusula do dono na perna 23 vale aqui por analogia.
- **Não** fazer o crescimento de grama/mato/árvore (dossiê 18), a textura dos materiais dos blocos
  (23 Fase 5), folha em *cross-plane* (quarto grupo de mesher, arquivo da 24), nem balde/represa.
  Ideia boa de fase futura vira linha de backlog, não código agora.

## 7. Consequências de versão e as assinaturas re-pinadas

`GEN_VERSION: 4 → 5` ([`world_gen.gd:6`](../../src/world/world_gen.gd#L6)). Efeito imediato e desejado:
save velho é **recusado com mensagem** ([`main.gd:1136`](../../src/main.gd#L1136)) — o precedente que o
AGENTS manda citar. Nada de migração de rio em save: a projeção nasce da seed.

Cinco números publicados deixam de valer e são re-derivados de **corrida real nesta revisão**, nunca
editados à mão:

| Assinatura | Onde | Por que se move |
| --- | --- | --- |
| `BIOME_BASE_REL16_SHA`, `BIOME_BASE_TOP_SHA`, `BIOME_BASE_TOP_HIST`, `BIOME_BASE_FULL_SHA` | [`tests/smoke_test.gd:24-31`](../../tests/smoke_test.gd#L24-L31), comparados em `bioma_nao_altera_terreno` ([`:1563-1571`](../../tests/smoke_test.gd#L1563-L1571)) | o corte altera altura, topo e bioma **dentro do canal**; fora dele nada muda, e a checagem nova do §5.1 imprime onde mudou |
| `tri == 214448` de `agua nao muda a malha` | [`tests/smoke_test.gd:538-539`](../../tests/smoke_test.gd#L538-L539) e [`tests/af_bakeoff.gd:41`](../../tests/af_bakeoff.gd#L41) | mais água exposta = mais faces |
| `REF_BODY_SHA` | [`tests/af_bakeoff.gd:45`](../../tests/af_bakeoff.gd#L45) | o corpo voxel mudou de letra |
| hashes do `TickJournal` | [`tick_journal.gd:36`](../../src/persistence/tick_journal.gd#L36) carimba `WorldGen.GEN_VERSION` nos metadados | **a projeção se move por decisão de versão**, não por vazamento: é a decisão explícita de versão que o AGENTS pede, registrada aqui antes do código |

O censo de `tests/smoke_test.gd` cresce com as checagens do §5.1 que entrarem nele, e os runners têm de
ser lidos de novo depois do merge da 24 (a ponta `99bbbde` mexe o censo do mesmo dia: `367 → 366 → 367`).

## 8. Ordem na fila, e a exceção registrada antes do código

A fila viva é **24 → 22 → 18 → 20 → 13**. Esta perna entra **depois da 24 e antes da 22**:

**24 → 26 → 22 → 18 → 20 → 13** (com a 23 Fase 5 atrás da 18).

O motivo é lido em arquivo, não em preferência:

1. A **24 está em voo no mesmo arquivo** que este gate pisa — ela é dona de `voxel_world.gd` nesta
   rodada (`+313/−109` na ponta `99bbbde`) e o §3.4 (portador de cor) e o §3.6 (quem paga a malha do
   escoamento) **consomem** o orçamento que ela acabou de criar. Abrir a 26 antes seria o incidente do
   item 6 de "Branches" repetido; abrir depois da 24 é a ordem que o próprio AGENTS já escreveu
   ("Na branch da perna 24, desde `a537117` + `99bbbde`: tempo também").
2. A **22 Fase 4** escreve `tests/aether_reactions_test.gd` (+173/−1 na ponta) — o mesmo runner que a 24
   toca. Esta perna usa runner próprio (§5.1), então o choque entre 26 e 22 é de **merge**, não de
   arquivo, e nenhuma das duas precisa esperar a outra por colisão de escrita.
3. A **18** é a segunda consumidora de `set_block` em massa (grama que cresce) e passa a rodar **depois**
   da 26 porque o teto de malha do escoamento é régua onde o crescimento drena, e porque o `PLANT` dela
   é o id 17 — dentro da reserva `9…18` — logo, ela é dona daquela discussão, não esta perna.
4. A **23 Fase 5** (textura dos materiais dos blocos) fica atrás da 18 pelo motivo já registrado na
   perna 23: cada fase dela exige o gate da anterior fechado.

Consequências aceitas: **re-rome do gate na árvore resultante** (item 5 de "Branches") quando a 24 pousar
antes, e o número pineado é sempre do **clone limpo com `--import`** do commit desta branch (item 6).
Um deles é mecânico e vale escrever agora, não no momento do conflito: o registro desta perna no
`AGENTS.md` entra **no mesmo ponto** em que entrou o da 24 (imediatamente antes de
`## Ciclo de trabalho`), então o merge das duas é conflito de inserção lado a lado, resolvido **mantendo os
dois blocos na ordem da fila** (24, depois 26) — perder metade é o **furo #54**, não resolução.

## 9. Commits atômicos previstos

Um assunto por commit, suíte verde entre eles, o número de cada medição no commit a que responde:

1. `docs/`: esta página + o registro do dono no `AGENTS.md` + a rodada no `docs/melhorias-status.md`
   (**antes** de qualquer linha de `src/`);
2. `test/`: o runner `tests/water_world_test.gd` com as 8 checagens **vermelhas**, log arquivado com as
   linhas literais e o vínculo de revisão;
3. `feat/`: o rio na geração (projeção + `surface_height` + `GEN_VERSION 5`) e as 4 assinaturas
   re-derivadas de corrida real;
4. `feat/`: o portador de cor (`COLOR.a` no mesher + `river_color`/correnteza no shader) + os 4 tiles do
   atlas pintados por último;
5. `feat/`: `water_sim.gd` + as três linhas em `main.gd` + o quiesce + a chave no `diagnostics()`;
6. `docs/`: a medição (headless + sonda de janela), o pin do clone limpo e as três réguas.

## 10. O que este dossiê não fecha

Nenhum gate de fase (mandato 4), e a fila P0/P1 continua aberta exatamente nos mesmos elos: budget HOT
dos cinco lobos sem colheita, censo multi-semente sem corrida, bake-off de AF sem número. A perna 26
não toca em `src/ai/`, `native/`, nem em `block_defs.gd` além da tabela de tiles.

Três furos novos, cada um com dono escrito antes da linha:

- **#67** — o `COLOR.a` do grupo de água é escrito `1.0` em
  [`voxel_world.gd:775-779`](../../src/world/voxel_world.gd#L775-L779) e não tem comprador no shader: o
  espelho do **#43** do lado da água, aberto pela própria perna 23 ao fechar o outro lado. Dono: perna 26
  §3.4, pago pela checagem `cor_tem_portador`.
- **#68** — `generate_mipmaps(false)` ([`voxel_atlas.gd:36`](../../src/world/voxel_atlas.gd#L36)) sem
  tratamento de borda, num atlas onde **inserir um pintor desloca os tiles de todos os blocos seguintes**
  (RNG único, [`:13-29`](../../src/world/voxel_atlas.gd#L13-L29)). Dono: perna 26 §3.7 para os tiles do rio;
  o mip *bleed* geral dos tiles existentes continua débito do dono do repositório.
- **#69** — `_spawn_flatten` ([`world_gen.gd:111-119`](../../src/world/world_gen.gd#L111-L119)) cria um
  disco de **12 m de raio onde a altura é constante**: o "vizinho mais baixo" não existe ali e qualquer
  traçado de descida precisa de regra explícita (excluída a área, com o motivo), senão o rio morre no
  disco ou corta o ponto de nascença do jogador. Dono: perna 26 §3.2.

Ficam abertos, e esta página não os toca: **#28, #31, #38, #41, #44, #45, #46, #48, #50–#64** (o **#64** é
o do launcher, publicado em `dc97073`, não desta perna). E uma frase que esta ponta **desmente**: a pauta
foi escrita contra a base `36e842c` dizendo que a `main` local estava **17 commits** à frente da
`origin/main` publicada. Depois do merge da `main` nesta branch (`d087a96`) a conferência é outra:
`git rev-parse main` e `git ls-remote --heads origin main` devolvem **o mesmo** `26c7f33`, ou seja,
**zero** commits de diferença, e o trabalho de outra mão está publicado. Esta perna continua dependendo da
árvore da `main` por um motivo lido: [`block_update_queue.gd`](../../src/world/block_update_queue.gd) só
existe depois do pouso da 17, e o §3.5 compara o `WaterSim` com ele. O pin desta perna continua sendo
o clone limpo da ponta dela, e o `push` continua palavra do dono.
