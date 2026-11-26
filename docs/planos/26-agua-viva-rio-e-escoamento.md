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

**Emenda desta passada (o §3.2 virou código).** `src/world/world_gen.gd` é o único arquivo de execução
que esta perna escreveu até aqui (`git diff --numstat HEAD` = **+331/−2**, de **309** para **638 linhas**),
então **todos** os ponteiros dele nesta página foram re-derivados contra a árvore com o rio, um a um, e
o corpo de cada alvo foi lido — a regra 7 do ciclo de trabalho e o **#28** na face em que o número
continua dentro do arquivo e aponta outra coisa. Os ponteiros de `voxel_world.gd`, `voxel_atlas.gd`,
`block_defs.gd`, `block_update_queue.gd`, `main.gd` e `aether_field.gd` seguem sendo os da base, porque
esses arquivos não mudaram nesta branch (`git diff --name-only HEAD -- src tests` devolve `world_gen.gd`
mais quatro arquivos de `tests/`: dois de re-pino, um de premissa e o runner).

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

- **braço vermelho de origem**: contra o código da base a checagem do canal nasceu vermelha porque não
  havia canal nenhum — `grep -n "WATER" src/world/world_gen.gd` devolvia **uma** escrita de água no
  repositório inteiro, um `range(h + 1, SEA_LEVEL + 1)` que a base tinha em `:195-196`. O vermelho
  correu e está pineado no commit `7693eb1` (`16 checagens 9 falhas`). Hoje a mesma linha é
  `range(h + 1, river_water_top(gx, gz) + 1)`
  ([`world_gen.gd:526-527`](../../src/world/world_gen.gd#L526-L527)) e as três checagens do canal
  (§5.1 itens 1–3) estão **verdes** com o traçado de **249** células — `.tools/_s26_water_world_test.log`:
  `rio_e_canal_continuo nascente=34,99 foz=71,44 celulas=249 saltos=0 alcancadas=249 componentes=1
  thalweg_nascente=52 thalweg_foz=21 mar=true`, `leito_nunca_sobe violacoes=0 passos=248`,
  `rio_nao_e_cuba cubas=2044 canais_com_foz=1 celulas_de_canal=249`, rodapé `16 checagens 6 falhas`.
  O escoamento continua vermelho pela razão da base, não por canal nenhum: a única fila de física do
  mundo filtra por gravidade
  ([`block_update_queue.gd:89`](../../src/world/block_update_queue.gd#L89)) e a água não tem gravidade
  ([`block_defs.gd:156`](../../src/world/block_defs.gd#L156) é o único `_gravity` ligado, o da areia).
- **braço de indiferença**: onde não há canal, o mundo é **byte a byte o de hoje** — e isso deixou de
  ser promessa e passou a ser par de corridas arquivadas. A base desta árvore (clone limpo com o mesmo
  `src` da `main`: `git rev-parse main:src` = `git rev-parse HEAD:src` = **`2e3e362`**, `GEN_VERSION 4`)
  roda a **mesma** suíte com os ponteiros **velhos** e dá `divergentes=0/4 voxels=1048576
  full=75fb058ed409 rel16=f1fca48dc6d1 hist=1=491 3=6 4=145 5=313 7=69` (a linha da base corta os hashes
  em 12 caracteres) contra a mesma checagem imprimindo os 64 inteiros nesta árvore —
  `divergentes=0/4  voxels=1048576  full=dc13e4f6203ddcbc06943b5556c04ee8defcae96c1bfb63cfd54cdde5cc880e0
  rel16=f1fca48dc6d1db6e0ce0484ca5b16a8202ccedaafd0a0efcd1fc98d3ee71c9af  top=f15ff667ca32e90b26e286f87507a0527a86d1f66de8c450208c74310bef766e  hist=1=478 3=6 4=159 5=313 7=68`
  (`.tools_base_suite.log` × `.tools/_s26_suite3.log`): **`rel16` não se moveu** — as 16 colunas de
  relevo que a suíte compara estão fora do traçado — e o censo por id da grade de 32×32 devolve
  **+14 de areia, −13 de capim, −1 de folha** sobre **1 024** células amostradas, exatamente a ordem de
  grandeza que **249** células de canal em 16 384 (de 4 em 4) esperam: ~15. Neve e pedra intactas
  (`5=313`, `3=6`), `voxels=1048576` dos dois lados.

## 2. Estado real do código (lido, não medido)

### 2.1 A água do mundo tem um único writer, e ele era um nível

`generate_chunk` era — e continua sendo, agora com topo por coluna — a única linha em `src/` que escreve
`Block.WATER` no mundo gerado. **Na base (`36e842c`) era isto:**

```gdscript
# src/world/world_gen.gd:195-196 (base 36e842c)
for y in range(h + 1, VoxelConfig.SEA_LEVEL + 1):
    c.set_block(x, y, z, BlockDefs.Block.WATER)
```

É preenchimento por altura absoluta: se a coluna está abaixo de `SEA_LEVEL = 26`
([`voxel_config.gd:13`](../../src/world/voxel_config.gd#L13)), enche até 26; senão, não tem água nenhuma.
Não havia fluxo, fonte, nível por célula nem dreno. O que a §3.2/§3.3 escreveram no lugar do limite alto,
na árvore de hoje ([`world_gen.gd:526-527`](../../src/world/world_gen.gd#L526-L527)):

```gdscript
for y in range(h + 1, river_water_top(gx, gz) + 1):
    c.set_block(x, y, z, BlockDefs.Block.WATER)
```

Fora do canal `river_water_top` devolve `SEA_LEVEL`, e é isso que o par de sondas do §1 paga coluna por
coluna (`fora_do_canal=2044` dos dois lados). Os outros dois lugares que citam `WATER` em `src/` são
leitura: `place_falling_block` aceita bloco em cima de líquido
([`voxel_world.gd:328-330`](../../src/world/voxel_world.gd#L328-L330)) e `tile_for` devolve o tile 9
([`block_defs.gd:222-223`](../../src/world/block_defs.gd#L222-L223)).

### 2.2 O que o dono chama de rio é uma cuba

**Na base**, `surface_height` (`:94-108`) somava os três termos de ruído e o recorte de spawn, e devolvia
a altura natural sem perguntar nada sobre descida. Hoje o relevo natural mora em `_relief_height`
([`world_gen.gd:173-187`](../../src/world/world_gen.gd#L173-L187)) e `surface_height`
([`:162-167`](../../src/world/world_gen.gd#L162-L167)) é o leitor do corte — os mesmos três termos, na
mesma ordem:

```gdscript
# src/world/world_gen.gd:183-185
var bs: float = _basin.get_noise_2d(float(x), float(z))
var cuba: float = clampf((-bs - 0.18) / 0.60, 0.0, 1.0)
var h: float = 27.0 + n1 * 10.0 + mask * 23.0 - cuba * 22.0
```

O `_basin` é ruído de frequência `0,0055` e **1 oitava** ([`:100`](../../src/world/world_gen.gd#L100),
[`setup` `:134`](../../src/world/world_gen.gd#L134)) — manchas grandes e lisas. Uma mancha dessas afunda a
baixada até 22 blocos, o fundo dela fica abaixo de 26, e o §2.1 enche. O resultado é o que está na
tela: um espelho d'água **arredondado, sem direção, sem entrada e sem saída**, ladeado por areia porque
`biome_of` devolve `WETLAND` em `h <= SEA_LEVEL + 1`
([`world_gen.gd:461-462`](../../src/world/world_gen.gd#L461-L462)) e `surface_block` faz `WETLAND → SAND`
([`:498-499`](../../src/world/world_gen.gd#L498-L499)). É um lago. Chamar de rio era o que a tela faz, não
o código — e é por isso que a perna escreve o traçado (§3.2) em cima dessas cubas, não no lugar delas:
`rio_nao_e_cuba cubas=2044 canais_com_foz=1` diz que as duas coisas existem juntas.

Existe um segundo `-22 blocos` no mundo, e também não é rio: `_carved`
([chamada em `world_gen.gd:523`](../../src/world/world_gen.gd#L523), corpo em
[`537`](../../src/world/world_gen.gd#L537); na base, `:206`) abre cavernas e túneis **dentro da rocha**,
abaixo do topo, e só fora da plataforma de spawn.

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
[`voxel_world.gd:979-983`](../../src/world/voxel_world.gd#L979-L983) (a leitura da base era
`36e842c:src/world/voxel_world.gd:775-779`):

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

`_spawn_flatten` ([`world_gen.gd:191-199`](../../src/world/world_gen.gd#L191-L199); na base, `:112-120`)
substitui a altura por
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
| A projeção do rio (leito, acúmulo, correnteza) | `WorldGen` | É regra de geração, pura em `(x, z)` + seed. Já tem precedentes: `biome_of`/`biome_at` ([`world_gen.gd:460-481`](../../src/world/world_gen.gd#L460-L481)) são projeção lida, "nada aqui e gravado no mundo". |
| A coluna d'água que se move | `src/world/water_sim.gd` (novo) | O `BlockUpdateQueue` é da perna 17, é de gravidade e tem um valor por célula (§2.3). Água precisa de regra própria e do seu teto próprio. |
| A escrita no mundo | `VoxelWorld.set_block` | Continua a única mão que escreve voxel, com `record` e `block_changed` intactos ([`voxel_world.gd:302-312`](../../src/world/voxel_world.gd#L302-L312)). |

`main.gd` ganha **três linhas**: nó no `_ready`, `step` depois do `block_updates.flush` na
[`_sim_tick` `:343-344`](../../src/main.gd#L343-L344), e uma chave no `diagnostics()`
([`:1310`](../../src/main.gd#L1310)). O objeto-deus não vira simulador de fluido.

### 3.2 Rio: bacia por *burn-in* sobre o relevo, corte dentro de `surface_height`

**Decisão.** Cinco tabelas calculadas uma vez por `setup` (`_build_river`,
[`world_gen.gd:213-236`](../../src/world/world_gen.gd#L213-L236), chamada no fim de
[`setup` `:128`](../../src/world/world_gen.gd#L128) — a linha é [:148](../../src/world/world_gen.gd#L148)),
puras de `(x, z)` + seed, e consultadas por
`surface_height`: `_base`, `_down`, `_accum`, `_thal`, `_wtop` — cinco `PackedInt32Array` de 16 384 =
**320 KiB** — mais `_disc` (`PackedByteArray`, **16 KiB**) e `_river` (a lista das **249** células do
traçado, ~1 KiB). `_base[]` é o relevo **natural**, gravado antes de qualquer corte, e é sobre ele que a
bacia se acumula.

**O braço escrito nesta página antes do código — D8 célula a célula — falhou, e o número da falha está no
corpo da função que o substituiu.** A regra original era "`_down[i]` = o vizinho 4-oposto de menor
`base`, `-1` se nenhum for mais baixo", com a acumulação em ordem de altura decrescente. Primeira corrida
do traçado: **`celulas=7`** e **`flow_max=0,000`** — sete células de "rio" e nenhuma correnteza, porque o
ruído faz micro-fosso no fundo de cada vala, `_down` virava `-1` ali, e a maior bacia que a varredura
achou foi de **20** colunas contra o `RIVER_MIN_ACCUM` de **120**. Uma cuba fechada por soleira não é um
poço sem saída: a água sobe até transpor a soleira. Descrição a descrição, o D8 descrevia o caminho de
menor altura *vizinho*, e o que o pedido do dono precisa é o caminho **mínimo-máximo**.

**O que entrou no lugar — *burn-in* / preenchimento por soleira** (`_burn_in`,
[`world_gen.gd:252-297`](../../src/world/world_gen.gd#L252-L297)): cada célula é reivindicada **uma**
vez, pelo vizinho alcançado de menor nível, com `level[j] = max(base[j], level[cur])` — a água sobe até
transpor a soleira mais baixa antes de escolher por onde sair. A fila é de **baldes por nível**
(`0 … CHUNK_SIZE_Y`, linear no número de colunas: o relevo desta geração vale no máximo 27+10+23 = 60,
nenhum índice estoura), **FIFO dentro do balde**, desempate pela ordem fixa de `RIVER_NBR`
([`:42-46`](../../src/world/world_gen.gd#L42-L46)) — nunca `Dictionary`, nunca `RandomNumberGenerator`,
nunca ordem de varredura do chamador. Um detalhe de instrumento, e ele custou uma corrida: `Array` de
baldes e **não** `PackedInt32Array` dentro de `Array`, porque elemento de `Array` copiado por valor
devolve o dado **antes** do `append` (copy-on-write) e a fila perdia célula em silêncio.

A ordem de coleta que `_burn_in` devolve é **ordem topológica de `_down`** — o pai sai antes do filho —,
então `_accumulate` ([`:299-311`](../../src/world/world_gen.gd#L299-L311)) percorre essa ordem **ao
reves** e soma o `_accum` do filho no pai. Resultado: **`accum_max=6170`** numa bacia de 16 384 colunas
(`.tools/_s26_probe_river.log`), contra os 20 do D8.

O corte vem do acúmulo, e a monotonicidade é imposta por **mínimo corrente**, não por crescer o corte até
a descida fechar:

- `_eligible(i)` ([`:313-319`](../../src/world/world_gen.gd#L313-L319)) — cabeça candidata é
  `_accum ≥ RIVER_HEAD_ACCUM` **e** `base > SEA_LEVEL` (abaixo disso a coluna já é lago, e o §3.3 não pede
  corte ali) **e** `_disc[i] == 0`, a resposta do **#69** (§2.6);
- `_cut_of(i)` ([`:321-329`](../../src/world/world_gen.gd#L321-L329)) —
  `clampi(1 + floor(log(_accum / RIVER_MIN_ACCUM) * RIVER_CUT_GAIN), RIVER_MIN_CUT, RIVER_MAX_CUT)`. O
  **piso** `RIVER_MIN_CUT = 2` ([`:55`](../../src/world/world_gen.gd#L55)) é o que faz o rio ter cabeça:
  abaixo de `RIVER_MIN_ACCUM` o log é negativo, e sem piso a nascente nasceria como canion seco de um
  bloco;
- `_upstream_trunk(m)` ([`:331-362`](../../src/world/world_gen.gd#L331-L362)) — da boca sobe montante pelo
  **filho de maior bacia** (filho = a célula cujo `_down` é a atual), desempate por `RIVER_NBR`. Subindo, a
  bacia é estritamente menor, então o caminho é finito e sem laço — é por isso que a checagem 1 do gate
  pode exigir `alcancadas == celulas` de um conjunto que é uma linha (`alcancadas=249 celulas=249`);
- `_carve_trunk(n)` ([`:364-399`](../../src/world/world_gen.gd#L364-L399)) — boca candidata é toda célula
  elegível cujo jusante não é, e ganha o **tronco mais longo** entre os que cumprem as duas cláusulas
  lidas na boca: o leito encosta o mar (`<= SEA_LEVEL`) **e** a superfície se junta ao mar com no máximo
  **uma queda de dois blocos** (`topo <= SEA_LEVEL + 2`) — sem a segunda cláusula a foz era uma cachoeira
  de sete metros na entrada do lago, que é exatamente a cena que o dono vê como "não parece rio";
- as duas monotonicidades, na mesma passada: `_thal = mini(base - corte)` e `_wtop = mini(base - 1)`, o
  `_thal` dando o leito e o `_wtop` a lâmina (§3.3), com `max(..., SEA_LEVEL)` no fundo do `_wtop`. Duas
  grandezas e não uma porque na soleira o `base` **sobe** rio abaixo, e uma única mínima deixava a
  superfície da água subir ladeira acima — a checagem 2 hoje imprime **`violacoes=0 passos=248`** para o
  leito e a sonda **`superficie_sobe_rio_abaixo=0`** para a lâmina.

`surface_height` ([`:162-167`](../../src/world/world_gen.gd#L162-L167)) devolve `_thal[i]` na célula de
canal e `_base[i]` fora dela — e é a única leitura que os outros têm, o que é a razão da decisão abaixo.

**Por dentro de `surface_height`, e não como edits depois do `generate()`**: `surface_height` é a única
leitura de relevo que os outros têm. O mundo expõe a sua ([`voxel_world.gd`](../../src/world/voxel_world.gd)
é chamada em [`main.gd:322`](../../src/main.gd#L322) e [`:844`](../../src/main.gd#L844), e o Éter lê a direta
do gerador em [`main.gd:1006`](../../src/main.gd#L1006)), o lobo anda e fareja pela mesma coluna (o
*step-up* da perna 19 e `_scent_ground_y`), e o spawn seguro exige altura e visada no
`_spawn_point_ok` ([`main.gd:787`](../../src/main.gd#L787)). Um rio gravado como `edits` depois faria
**duas verdades** de relevo no mesmo mundo, e é exatamente a classe do furo #22 (bancada apontando para
o ar): quem pergunta a altura e quem pergunta ao bloco discordariam. A cláusula foi conferida no fruto,
não na intenção: na nascente do traçado, `thalweg_at(34,99) = 52` **é** o que `surface_height(34,99)`
devolve, e o bloco de topo ali é `SNOW` (id **5**) porque `biome_of` corta em `h >= 52`
([`world_gen.gd:461-462`](../../src/world/world_gen.gd#L461-L462)) — a altura cortada e o bloco vêm da
mesma fonte, `.tools/_s26_probe_spawn.log`:
`coluna=34,99 rio=true surface=52 thal=52 topo_id=5 flow=0.180`.

**Fork rejeitado — braço (b), rio como estado mutável do `VoxelWorld`.** Rejeitado porque a projeção tem
de sobreviver a `load` sem migrar save, e `apply_edits` escreve por `_write_raw` e **não** emite
`block_changed` ([`voxel_world.gd:214`](../../src/world/voxel_world.gd#L214)), enquanto o `load_game`
reconstrói o mundo pela seed e recusa gerador antigo em [`main.gd:1136`](../../src/main.gd#L1136):
um rio-edit precisaria de migração de save no meio da fila de versão. A cláusula que reabria era
"**+120 ms** no boot medido" — **foi exercitada e não disparou**: o par de corrida no mesmo instrumento
(sonda gitignored, duas amostras de cada lado, em `.tools/_s26_probe_river.log`,
`.tools/_s26_probe_river_b.log`, `.tools_base_probe26.log`, `.tools_base_probe26_b.log`) dá
`setup_ms` **0,0 → 43,5 / 44,6** (a passada do rio, que a base não tem) e `generate_ms`
**952,4 / 955,0 → 1 002,0 / 1 014,7** no produto em boot completo
(`tests/af_bakeoff.gd`, `.tools_base_bakeoff_A.log` × `.tools/_s26_bakeoff_A2.log` /
`_s26_bakeoff_C2.log`: `gen_ms=968,078 → 1 026,417 / 1 004,850`, **+36,8 … +58,3 ms**). O braço (b)
continua rejeitado, e o §4 leva o número.

### 3.3 Onde a água do rio nasce na geração — duas linhas, não uma

O corte sozinho faz uma vala seca: `range(h + 1, SEA_LEVEL + 1)` (§2.1) fica **vazia** quando o leito
escavado ainda está acima de 26, e é isso que **a maior parte** do canal é — o leito medido do traçado vai
de **21 a 52** com `SEA_LEVEL = 26`, e a sonda não conta colunas secas porque a regra nova as proíbe:
**`celulas_de_canal_sem_agua=0`** com lâmina de **1 a 5** blocos.
A regra, escrita antes do código e hoje em `river_water_top`
([`:447-452`](../../src/world/world_gen.gd#L447-L452)):

- **cama** `_thal = mini(base - corte)` e **superfície** `_wtop = mini(base - 1)` — um bloco abaixo do
  chão natural das margens, que é o que faz o rio ter barranca em vez de transbordar para o lado;
- **duas mínimas correntes independentes**, porque na soleira a `base` **sobe** rio abaixo: uma só faria a
  lâmina acompanhar o leito e subir a encosta. A testemunha são as duas tabelas no mesmo ponto, lado a
  lado (`.tools/_s26_probe_min.log`): nascente `(34,99)` com `base=54 thal=52 wtop=53` (lâmina de **1**
  bloco), boca `(71,44)` com `base=27 thal=21 wtop=26` (lâmina de **5**), e a célula do palco de reações
  `(8,91)` com `base=49 thal=46 wtop=48` — leito 46 e espelho 48, os mesmos dois números que a checagem do
  colisor imprime em `.tools/_s26_reacoes3.log`;
- fora do canal, `_wtop = -1` e a coluna cai no `max(..., SEA_LEVEL)` de sempre, isto é, **a linha atual
  não muda de letra** — pago pelo censo `colunas_com_agua=2293 no_canal=249 fora_do_canal=2044
  celulas_de_canal_sem_agua=0` com **2044 = as 2044 da base** (`.tools_base_probe26.log`);
- na junção, `_wtop` nunca desce abaixo de `SEA_LEVEL`: perto da foz o rio já está abaixo do mar e a foz
  vira estuário do jeito que o `SEA_LEVEL` já faz hoje — a lamina medida no traçado é de
  **1 a 5** blocos, sem célula de canal seca;
- a coluna do leito e das barrancas usa `surface_block`/`biome_of` com a altura **cortada**, o que alarga
  o `WETLAND` ao longo do canal e põe areia na margem — lido no leito do traçado: **areia=139, capim=0,
  outro=110** das 249 células. As 110 "outras" são o trecho alto (rocha/neve acima de 52), e é por isso
  que o censo da suíte move **−13 de capim, +14 de areia** na grade amostrada (§1, §7).

### 3.4 Cor por tipo sem bloco novo: `COLOR.a` da água vira correnteza

**Decisão.** `BlockDefs.Block.WATER` continua sendo o único bloco de água; o `Draw.LIQUID` continua um
grupo de malha; e o tipo passa a viajar no canal morto do §2.4:

```
COLOR.a de água = clamp(log(_accum / RIVER_MIN_ACCUM) * RIVER_FLOW_GAIN, 0, 1)   # 0 no lago, →1 no rio
```

lido do mesher pela projeção (`gen` já mora na classe: [`voxel_world.gd:63`](../../src/world/voxel_world.gd#L63)
segura `gen: WorldGen`, e `generate()` chama `gen.setup(p_seed)` em
[`voxel_world.gd:196`](../../src/world/voxel_world.gd#L196)) — então o mesher sabe o tipo da coluna sem
estado novo, sem save migrado e sem `block_changed`. No shader, `COLOR.a` passa a ter três compradores
em [`water_surface.gd`](../../src/world/water_surface.gd), **todos dentro do `fragment()`**: `mix` da paleta
para um `river_color`, ganho do detalhe de corrente (o tremeluzir) e espuma condicionada a `a > 0`.

**Nenhum comprador de `a` pode morar no `vertex()`, e a cláusula é medida.** A página punha "avanço de fase
em `wave_speed` proporcional à correnteza"; isso está **retirado**. A razão não é gosto — é a cláusula da
perna 23 §3.2, de que o deslocamento é função **exclusiva** do XZ de mundo, lida contra a árvore nova em
[`portador26_eixo.log`](../evidence/agua-viva-26/portador26_eixo.log):

- **442** pares de células de canal vizinhas no **mesmo** plano de topo (`1,78` por célula), com diferença de
  correnteza entre os dois lados chegando a **0,1905** — **18** pares acima de 0,02 e **8** acima de 0,05;
- **0** pares canal↔fora-do-canal no mesmo plano (`dmax_borda=0,1905`, `celulas_de_canal_sem_agua=0`): a
  junta em risco não é a borda do rio com o lago, é o rio **consigo mesmo** ao longo do traçado;
- com um multiplicador `k = 1` em `wave_speed`, a diferença de fase entre os dois lados cresce **0,219 rad/s**
  e a abertura máxima do corte sai **10,4 mm** depois de 1 s e **62,6 mm** depois de 6 s — buraco na
  superfície, criado por cor. A sonda imprime a cota linear `amp × min(dphi, π)` com
  `amp = 0,11 × 0,433 = 47,7 mm`, que satura em **149,6 mm**; o teto duro é menor e é o que vale — dois
  vértices coincidentes não podem diferir mais do que a excursão pico-a-pico da própria onda,
  **2 × 47,7 = 95,3 mm**.
- **multiplicar a *amplitude* por célula também está fora**: o mesmo Δa = 0,1905 sobre
  `wave_amp 0,11 × h_max 0,4333 = 47,7 mm` de deslocamento máximo devolve um degrau permanente de
  **9,1 mm** entre dois vértices coincidentes — miúdo, mas é fenda onde hoje a costura é vedada por
  construção, e "pequeno" não é a mesma coisa que "zero".

O que sobra é o que não tem geometria para abrir: tudo que `a` compra é **por pixel**. Paleta, brilho e
espuma podem saltar de uma célula para a vizinha sem que nenhum vértice se mova, e um degrau de cor na
linha onde o rio muda de velocidade é o que o olho lê como correnteza — é por isso que a cláusula fica
como regra, não como escolha de estilo: **`a` não entra em `vertex()`.**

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
para não tocar a sequência do RNG dos 14 pintores existentes (§2.5). A borda do tile é pintada com a cor
própria replicada, porque o `generate_mipmaps(false)` de
[`voxel_atlas.gd:36`](../../src/world/voxel_atlas.gd#L36) não conhece a borda — é o conserto local do
**#68** dentro do que esta perna paga. **Nenhum id de bloco muda**: `tile_for` recebe a **banda** por
parâmetro de chamada no mesher (a linha do `tile_for` já existe em
[`voxel_world.gd:442`](../../src/world/voxel_world.gd#L442), com default `-1` para todo chamador que não é
rio) e a banda vem de leitura de tabela em `WorldGen.river_band(x, z) -> int`, `(-1)` fora do canal.

**A `verify_plan_ids.py` só vê `river_band` escrito como token puro, e a página usou as duas formas.**
Citada como `WorldGen.river_band(x, z) -> int` — a forma desta seção — os pontos, os parênteses e a seta
tiram o nome do padrão da régua, que casa um identificador inteiro entre backticks, e a peça inexistente não
entra na lista de ausentes. Escrita como token, entra: [`regua26b_ids.log`](../evidence/agua-viva-26/regua26b_ids.log)
desta passada dá **170** identificadores com **21** ausentes contra os **166 · 20** arquivados na ponta de
`docs/` (§8), e o ausente a mais é ele. A contagem de tokens é do parágrafo, não do código: esta frase escreve
o nome entre backticks e por isso se conta, a mesma pena da linha que lista ausências e conta a si mesma. É o
**#28** pelo lado do identificador, com a consequência de sempre: os números descrevem o que a regex vê, não
o que a página cita. A peça era inexistente na árvore daquela régua (`grep -rn river_band src` devolvia vazio
nesta árvore) e ela era do item 4 — que a escreve: [`world_gen.gd:457`](../../src/world/world_gen.gd#L457).
Consequência contada, não medida aqui: quando a régua de ids for re-corrida no item 6, o **21** de ausentes
desta página tem de cair, e cair para menos de **20** seria outra coisa sumida do índice.

**O eixo das quatro bandas é a bacia, não a correnteza — e a página estava errada.** Como escrita antes do
código, esta seção dizia "escolhidos por **correnteza**". [`portador26_eixo.log`](../evidence/agua-viva-26/portador26_eixo.log)
mede as três candidatas sobre as **249** células do traçado e duas delas não têm o que pintar:

| Eixo | Distribuição medida | O que daria |
| --- | --- | --- |
| `flow_at` (correnteza) | quartis `[23, 6, 2, 218]`; histograma de 20 caixas fecha em `[23, 0, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 217]` | **três tiles quase vazios** e um com 87 % do rio — o rio inteiro teria uma textura só |
| lâmina (`wtop − thal`) | valores `{1: 34, 2: 7, 3: 26, 4: 7, 5: 175}` | o mesmo: 70 % das células numa única banda |
| **bacia `_accum`** | `min=15 max=6147`, histograma de 20 caixas `[2, 5, 5, 0, 5, 0, 5, 4, 5, 1, 5, 5, 25, 0, 3, 8, 16, 47, 64, 44]` | gradientes reais de montante a jusante |

A causa está na fórmula do §3.4, não no relevo: `flow_at` satura quando `_accum ≥ 120 · e^(1/1,2) ≈ 276`, e
**217 das 249** células já estão acima disso — a rampa contínua cobre a cabeceira, e é exatamente por isso
que ela serve ao **rio-vs-lago** (o que o dono pediu: "cor de rio quando for rio") e não serve ao gradiente
ao longo do rio. O gradiente vai no tile, com degraus geométricos de ×4 sobre `RIVER_MIN_ACCUM` —
`[120, 480, 1920]` → **`[21, 18, 39, 171]`** células nas quatro bandas, a mais vazia com 8 % do canal e a mais
cheia com 69 %, nenhum tile vazio.

**O que fica como limite honesto desta escolha:** `a` e tile são dois eixos com alcance diferente e a página
não vai chamar os dois de "correnteza". O `COLOR.a` diz **rio ou lago** (e a cabeceira pálida); os quatro
tiles dizem **onde dentro do rio** a célula está. Reabre com número: se a sonda de janela (§5.2) devolver
matiz do canal dentro da banda de indiferença do lago enquanto `distintos>1` no headless, o eixo continuo é
fraco e a alavanca é `RIVER_FLOW_GAIN`, não uma quinta textura.

## 4. Custo — as quatro perguntas

As três primeiras estão **respondidas com corrida** para a projeção (§3.2/§3.3, o que esta passada
entrega); o escoamento continua com a resposta derivada do plano, porque nenhuma linha dele existe ainda
(tarefa §5.1 itens 5–8). O par de base é sempre o **clone com o mesmo `src` da `main`** (`2e3e362`,
`GEN_VERSION 4`), não uma memória de corrida antiga.

| Pergunta | Resposta com número |
| --- | --- |
| Roda por frame, por tick ou às vezes? | A projeção: **uma vez** por `setup`. Medido (`setup_ms` da mesma sonda, duas amostras de cada lado): **0,0 → 43,5 / 44,6 ms** para construir `_base`/`_disc` + o *burn-in* + a acumulação + o tronco; depois disso `surface_height` não pergunta ruído nenhum fora do canal e a varredura de relevo **não ficou mais cara**: `relief_sweep_ms` **17,8 / 18,0** na base contra **17,8 / 18,1** nesta árvore, com **`soma_altura=655952` idêntica** nos quatro arquivos — a testemunha de que o relevo natural não se moveu, só o corte dentro do traçado. O escoamento: **por tick** (20 Hz), com teto próprio `FLOW_PER_TICK` e fila `FLOW_QUEUED` — ainda não existe. A malha do que ele escreveu: **por frame**, e o teto de 8 000 µs da perna 24 **não morava nesta árvore** — na de `53d55e1` o gate lia `MESH_FRAME_BUDGET_US=-1`; desde o merge `4168a99` ele lê **8000** com `mesh_frame_worst()` na classe ([`voxel_world.gd:55`](../../src/world/voxel_world.gd#L55)), e é contra ele que o escoamento passa a ser drenado (§7.2). O dreno em itens (`MESH_BUDGET = 2` em [`main.gd:28`](../../src/main.gd#L28)) continua coexistindo com o de tempo. |
| Quantas entidades alcança? | 16 384 colunas no mapa. O canal **medido**: **249** células — `.tools/_s26_probe_river.log` (`celulas=249`), com `colunas_ja_alagadas=2195` e **721** células acima de `RIVER_HEAD_ACCUM`. O "alvo de 400–1 200" que esta página punha antes do código **não se cumpriu**: o burn-in com `RIVER_MIN_ACCUM=120` e o disco do #69 fecham em **um** tronco de `nascente=34,99` a `foz=71,44`, `componentes=1`, `saltos=0`, `accum_max=6170`. Isso é um rio de 249 células num vale de 128×128, não dois mil; se o dono quiser mais rio, a alavanca é `RIVER_MIN_ACCUM`, e ela é constante nomeada com esse fim ([`world_gen.gd:47`](../../src/world/world_gen.gd#L47)). |
| Aloco no caminho quente? | Cinco `PackedInt32Array` de 16 384 = **320 KiB** + `_disc` (`PackedByteArray`) **16 KiB** + `_river` com as 249 células ≈ 1 KiB, alocados **uma vez** em `setup` ([`:217-225`](../../src/world/world_gen.gd#L217-L225)) e **nenhuma** alocação por consulta — os três números "a mais" sobre os três previstos da pauta (`_thal`, `_wtop`, `_disc`) vêm de o corte precisar de duas monotonicidades (§3.3) e do disco precisar de byte próprio (#69). A fila de baldes é `Array` de 65 baldes, viva só durante `_burn_in`. O `Dictionary` da fila do sim será o análogo do `_pending` da perna 17 ([`block_update_queue.gd:20`](../../src/world/block_update_queue.gd#L20)), limitado por `FLOW_QUEUED`. Débito da casa mantido: alocação do caminho quente continua sem colheita (AGENTS, "Alocação no caminho quente existe e não é medida"). |
| Como sei que ficou melhor? | **Boot do produto** (`tests/af_bakeoff.gd`, `gen_ms` = `setup_world` + `generate`): base **968,078** → rio **1 004,850 (C) / 1 026,417 (A)**, ou **+36,8 … +58,3 ms** — abaixo dos **+120 ms** que reabriam o braço rejeitado do §3.2. Da base só o **braço A** foi corrido, então a faixa compara os dois braços do rio contra um único braço da base; ela é faixa, não par. **Composta do dossiê 07** (`mesh_ms + 52·mean_us/1000`): base **10 643,4 ms** → rio **10 310,3 (A) / 10 457,0 (C)**, os dois braços **abaixo da base** e abaixo do teto herdado da 24 (`11 313,03`) — comparável entre os dois lados porque o `mean_build_us` da 24 **não** existia nesta árvore quando essa corrida rodou, então os dois usaram a mesma definição de `mean_us`; **não** comparável com o `9 942,32` da ponta 24, que é a régua com a definição nova (**#62**). *Superscrito em §7.2:* com a 24 dentro da árvore, os dois lados passam a sair em `mean_build_us` e o par novo é **8 349,93 → 8 517,78 (A)** e **8 467,87 → 8 283,36 (C)**. **Geometria**: `triangles_boot` **214 448 → 219 796** (+5 348) e `triangles_lote` **214 484 → 219 832**, os mesmos nos dois braços, com `corpo` **`c81486d5…`** igual entre A e C. **Água**: colunas alagadas **2 044 → 2 293** = `no_canal=249` + `fora_do_canal=2044` (a base intocada). Headless: as **3** checagens do rio verdes (§5.1) e as **5** que faltam vermelhas com a causa nomeada. Janela: a sonda do §5.2 **ainda não rodou** — nada nesta página afirma que o rio *parece* rio antes dela. |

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
   paga o **#67**. A unidade da amostra é o **grupo de face** (4 vértices contíguos por face em
   [`voxel_world.gd:963`](../../src/world/voxel_world.gd#L963)), não o filtro de posição no plano — ver
   §5.1, onde a troca está medida com as duas linhas.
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

**O vermelho correu antes do código, e está arquivado no commit `7693eb1`.** Quatro corridas em `d087a96`
(base `main` = `26c7f33`, `src` intocado: `git diff --name-only main...HEAD -- src` devolve **0**) dão o
mesmo rodapé `16 checagens 9 falhas 1/9 testes concluidos` — **10,458 / 11,147 / 11,099 / 11,218 s**, exit
1, `OK censo de checagens 16/16`, `SCRIPT ERROR` **0** nas quatro. A linha arquivada é a da quarta
([`gate_vermelho_run4.log`](../evidence/agua-viva-26/gate_vermelho_run4.log)); a terceira imprimiu a
própria string de formato (11 especificadores contra 10 argumentos) e por isso **não** mediu nada —
o motivo, a correção e o que cada uma das quatro vale estão em
[`readback.md`](../evidence/agua-viva-26/readback.md).

**Depois do código do rio, o gate fecha em 3 verdes e 5 vermelhas com causa nomeada.** A corrida arquivada
é [`rerome26_gate_agua.log`](../evidence/agua-viva-26/rerome26_gate_agua.log) — o mesmo comando, a mesma
máquina livre (`Get-CimInstance Win32_Process -Filter "Name like '%Godot%'"` = **vazio** antes do launch),
na árvore **depois** do merge `4168a99`; a corrida gêmea na árvore antes do merge deu o mesmo veredito em
`.tools/_s26_gate_final.log` (rascunho, não versionado — por isso a linha publicada aqui é a do re-rome). O
rodapé é

```
16 checagens 6 falhas 4/9 testes concluidos 10.092 s
```

com `OK censo de checagens 16/16`, `SCRIPT ERROR` **0** e exit 1. As **três** do rio saem verdes:

```
OK rio_e_canal_continuo nascente=34,99 foz=71,44 celulas=249 saltos=0 alcancadas=249 componentes=1 thalweg_nascente=52 thalweg_foz=21 mar=true sem_fim=false
OK leito_nunca_sobe violacoes=0 passos=248 celulas=249 jusante_fora=1
OK rio_nao_e_cuba cubas=2044 canais_com_foz=1 cubas_com_agua=2044 celulas_de_canal=249
```

As **quatro** do escoamento (itens 5–8) continuam vermelhas, e a assinatura impressa nelas é a da árvore
mergida:

```
gen.river_columns=sim gen=5/5 sim.gd=NAO sim=0/3 FLOW_PER_TICK=-1 FLOW_QUEUED=-1 WATER_MIN_DEPTH=-1 MESH_FRAME_BUDGET_US=8000 mesh_frame_worst=sim diagnostics[water_flow]=NAO
```

Antes do merge a mesma linha dizia `MESH_FRAME_BUDGET_US=-1 mesh_frame_worst=NAO`, e o `-1` não era falha
desta perna: a ponta `99bbbde` ainda não estava nesta árvore, então o que a checagem 7 registrava era "o
orçamento herdado ainda não mora aqui", com a causa no diff de merge e não no relógio. **O que mudou com
`4168a99` foi a letra, não o veredito** — os mesmos **6** vermelhos, o mesmo `4/9`, e o que falta passou a
ser só a fila de água. A frase do motivo no runner foi reescrita contra a árvore nova em `fa2ccb4`, sem
tocar em nenhuma regra nem em nenhum teto (§7.2). Isso é tarefa §5.1 item 7 / braço A do §3.5.

A checagem 4 **trocou de forma** de vermelho: sem `flow_at()` ela caía no ramo de ausência e imprimia a
medida do lago (`valores_unicos_no_grupo=1  vertices_no_quad=10  sem_tinta=420  vertices_do_grupo=420`,
com `gen.river_columns=NAO gen=0/5` na sentinela de contrato); com `flow_at()` na classe, ela entra no ramo
que compara rio e lago. A linha que a checagem imprimia contra `470c37b` era

```
FALHA cor_tem_portador a_rio=1.000 a_lago=-1.000 esp4=0.000 vertices_no_quad=6 flow_at=0.180 distintos_rio=1 distintos_lago=1 rio=34,99 wy=53 lago=71,50 wy=26 lago_n=10 lago_sem_tinta=420 lago_y=26.88..26.88 lago_vertices=420
```

e **a explicação que esta página deu dela estava errada**. O item de `vertices_no_quad=6` dizia "o mesher
emite a face de topo como dois triângulos não indexados". Não emite: `_emit_face` acrescenta **4 vértices e
6 índices por face** — o laço `for k in 4` em [`voxel_world.gd:963`](../../src/world/voxel_world.gd#L963) e
os seis `idx.append` em
[:1000-1005](../../src/world/voxel_world.gd#L1000) — e o surface de água é indexado como os outros dois. O
`6` e o `10` vinham do **filtro de posição** que a checagem usava: ele apanhava todo vértice com
`B ≤ 0,5` no plano de topo dentro do retângulo da célula, e os vizinhos que partilham o **mesmo plano**
têm cantos coincidentes com os desta — os mesmos **442** pares medidos em
[`portador26_eixo.log`](../evidence/agua-viva-26/portador26_eixo.log) (§3.4). No rio, `6 = 4` do quad
próprio `+ 2` do vizinho de mesma lâmina; no lago, `10`. Ou seja: a amostra não era um quad, era a média de
duas ou três células coladas — e como os vizinhos de canal vão carregar correnteza **diferente** por
construção, a régua velha podia ler `esp > 0` num mundo com a cor certa e reprovar por ruído de amostra.
Erro de premissa meu, escrito aqui com a correção em cima, não no commit histórico.

**A unidade passou a ser o grupo de face**, e a asserção não se moveu um caractere: `_top_alphas` agora
varre `verts` em blocos de 4 e só aceita o bloco cujos **quatro** cantos estão no plano de topo **e** dentro
do retângulo da célula — o topo do vizinho tem três cantos fora, então a condição é exclusiva. A linha de
hoje, em [`unidade26_cor_portador.log`](../evidence/agua-viva-26/unidade26_cor_portador.log):

```
FALHA cor_tem_portador a_rio=1.000 a_lago=1.000 esp_quad=0.000 vertices_no_quad=4 grupos=4 flow_at=0.180 distintos_rio=1 distintos_lago=1 rio=34,99 wy=53 lago=71,50 wy=26 lago_n=4 lago_grupos=105 lago_sem_tinta=420 lago_y=26.88..26.88 lago_vertices=420
```

O que a unidade nova devolve de diferente, e é o que a página não podia esconder antes:

- `vertices_no_quad=4`, `grupos=4`: o quad de topo do rio **aparece** como grupo de 4 num surface que tem
  4 grupos (= 16 vértices) no chunk amostrado, e um só deles é o topo desta célula; no lago,
  `lago_n=4` com `lago_grupos=105` sobre `lago_vertices=420 = 105 × 4` — 105 faces malhadas na coluna de
  água do chunk, uma delas o quad pedido. Os dois lados da comparação têm medida, que era o que faltava;
- `a_lago=1.000` **é medida**, não é mais a sentinela `-1.000`: o `COLOR.a` morto do **#67** deixa de ser
  alegação e passa a número nos dois lados — um alfa único em todo o grupo (`distintos_rio=1`,
  `distintos_lago=1`), `a_rio=1.000` contra `flow_at=0.180` na mesma célula, que é exatamente a contradição
  que a checagem compra. A asserção continua pedindo `a_lago == 0.0`, e o `1.000` medido é o vermelho certo;
- `esp_quad=0.000` agora significa **zero dentro de um quad**, não "zero sobre uma média de células".

A mudança de forma **não trocou o veredito**, e isso foi corrido duas vezes:
[`unidade26_cor_portador.log`](../evidence/agua-viva-26/unidade26_cor_portador.log) fecha
`16 checagens 6 falhas 4/9 testes concluidos 12,585 s` e
[`unidade26_cor_portador_b.log`](../evidence/agua-viva-26/unidade26_cor_portador_b.log)
`12,778 s`, as duas com `OK censo de checagens 16/16`, a mesma linha literal de `cor_tem_portador` e
**0** `SCRIPT ERROR` nos dois arquivos (e nos dois `.err`). Os segundos têm janela: o editor do dono estava
vivo nas duas corridas, então eles **não** se comparam ao `10,092 s` de `fa2ccb4` (§7.2) — o que se compara
é o veredito `16 / 6 / 4-9`, idêntico aos três.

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
| O orçamento herdado | `MESH_FRAME_BUDGET_US` e `mesh_frame_worst()` com `budget_us/level_us/scan_us/commit_us/frame_us` | lidos **por nome** da classe do loop — na base escrita da branch davam `-1`/`NAO` porque a 24 ainda não tinha pousado aqui; desde `4168a99` devolvem **8000**/`sim` (checagem 7, §7.2) |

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

`GEN_VERSION: 4 → 5` ([`world_gen.gd:9`](../../src/world/world_gen.gd#L9), com o motivo nas três linhas de
comentário acima dela, `:6-8`). Efeito imediato e desejado: save velho é **recusado com mensagem**
([`main.gd:1136`](../../src/main.gd#L1136)) — o precedente que o AGENTS manda citar. Nada de migração de
rio em save: a projeção nasce da seed.

Cinco números publicados deixam de valer. Os quatro abaixo são **re-derivados de corrida real nesta
revisão**, nunca editados à mão; o par de cada linha é a suíte/bake-off da **base** (clone
`C:/tmp/aetherfall-base26`, mesmo `src` da `main`, `git diff --name-only` vazio) contra a desta árvore:

| Assinatura | Onde | Base medida → rio medido | Por que se move |
| --- | --- | --- | --- |
| `BIOME_BASE_REL16_SHA` | [`tests/smoke_test.gd:31`](../../tests/smoke_test.gd#L31) | `f1fca48dc6d1…` → **o mesmo, literal inteiro `f1fca48dc6d1db6e0ce0484ca5b16a8202ccedaafd0a0efcd1fc98d3ee71c9af`** | **não se move, e é a testemunha**: as 4×4 = 16 colunas amostradas ([`:1545-1547`](../../tests/smoke_test.gd#L1545-L1547)) não caem no traçado. Um pin que não se moveu é número medido, não presunção — o log do rio imprime os 64 hex e casa com o da base no prefixo de 12 que a base imprimia |
| `BIOME_BASE_TOP_SHA`, `BIOME_BASE_TOP_HIST` | [`tests/smoke_test.gd:32-33`](../../tests/smoke_test.gd#L32-L33) | `2b630c0085cc…` / `1=491 3=6 4=145 5=313 7=69` → **`f15ff667ca32…`** / **`1=478 3=6 4=159 5=313 7=68`** | o corte altera altura, topo e bioma **dentro do canal**. O histograma da grade de 32×32 (1 024 células amostradas de 4 em 4) sai `−13 GRASS, +14 SAND, −1 LEAVES`, e `249/16 384` do mapa ≈ **15,5** células amostradas: o delta é o tamanho esperado do traçado, não uma troca de terreno fora dele |
| `BIOME_BASE_FULL_SHA` | [`tests/smoke_test.gd:38`](../../tests/smoke_test.gd#L38) | `75fb058ed409…` → **`dc13e4f6203d…`** | o byte a byte dos 1 048 576 voxels: é a checagem que a amostra de 4 em 4 já engoliu uma vez (limiar de umidade movido a propósito, `smoke_test.gd:34-37`), e por isso ela é a que manda |
| `tri == 214448` de `agua nao muda a malha` | [`tests/smoke_test.gd:550`](../../tests/smoke_test.gd#L550) e [`tests/af_bakeoff.gd:47`](../../tests/af_bakeoff.gd#L47) | **214 448 → 219 796** (+5 348) | mais água exposta = mais faces. A linha da suíte dá `base=219796 espelho=219796 sessao=219796` e os **dois** braços do bake-off dão o **mesmo** `219796/219796` — o que a checagem paga continua sendo a igualdade, não o valor |
| `REF_BODY_SHA` | [`tests/af_bakeoff.gd:53`](../../tests/af_bakeoff.gd#L53) | `619e891c95dc…` → **`c81486d5fdb6…`** | o corpo voxel mudou de letra. Igual entre os braços A e C (`corpo=c81486d5fdb6bf46` nas duas linhas `GATE`), que é o que faz o par ser uma medição e não duas |
| hashes do `TickJournal` | [`tick_journal.gd:36`](../../src/persistence/tick_journal.gd#L36) carimba `WorldGen.GEN_VERSION` nos metadados | — | **a projeção se move por decisão de versão**, não por vazamento. Aqui nenhuma corrida pareada foi corrida: a simulação ao vivo não é determinística nesta casa (mandato 3), então não existe par "hash igual com e sem rio" para publicar — o que existe é a cláusula de versão, escrita antes do código |

Duas coisas desta tabela têm de ser ditas como são, e não como se a régua fosse a mesma dos dois lados:

- **O formato impresso mudou nesta árvore.** A base imprimia `full=75fb058ed409  rel16=f1fca48dc6d1`
  (12 hex, sem `top=`); esta imprime os três SHA de 64 hex mais `top=`
  ([`tests/smoke_test.gd:1582-1584`](../../tests/smoke_test.gd#L1582-L1584)). A comparação é por **valor do
  hash**, não por substring, e é por isso que os pin passaram a ter os 64 caracteres escritos: um prefixo de
  12 hex na linha de veredito não é conferível contra o arquivo depois ([`readback.md`](../evidence/agua-viva-26/readback.md)
  tem o caso do especificador que imprimiu a própria string de formato).
- **Antes do re-pino, o vermelho existiu e está nos logs.** As duas primeiras corridas do bake-off nesta
  árvore — **os dois braços**, A e C — deram `11 checagens 2 falhas` com
  `FALHA triangles do boot == referencia 219796/214448` e
  `FALHA corpo do mundo == SHA de referencia c81486d5fdb6bf4609ff015c9457decc` — as duas assinaturas novas
  **contra** os pines velhos, que é a ordem certa: o número mediu antes de o pin obedecer. Depois do
  re-pino, os dois braços fecham `11 checagens 0 falhas` (`9.808 s` / `9.947 s`).

O censo **não** cresce com esta passada, e isso é decisão, não esquecimento: `tests/smoke_test.gd` dá
**278 checagens / 2 falhas** nos dois lados (base `64,0 s`, rio `65,3 s`), `tests/aether_reactions_test.gd`
dá **327 / 9** nos dois lados, com os **9** nomes idênticos entre base e rio (`extensao_carrega_classe` ×4,
`extensao_pack_no_processo`, `contrato_igal_ao_http`, `af_cache_determina_replay`, `budget_do_oraculo`,
`FALHA censo de checagens | 327/364`) — é o **furo #38**, `native/` não existe nesta árvore, e nenhuma
destas 11 falhas é do rio. **Re-derivado em §7.2:** com o pouso da 24 dentro da árvore o censo pedido do
runner passou a **367** e as duas colunas passam a **330 / 9** nos dois lados (base `7d44230` e branch),
com os mesmos nove nomes. Os runners restantes na árvore do rio: gate próprio **16 / 6** (§5.1),
`block_physics_test` **16 / 0 / 9/9** (`23,768 s`), RNG **27 / 0** (`2,896 s`), journal **128 / 0 / 7/7**
(`6,890 s`). Se as checagens do §3.4/§3.5 entrarem na suíte em vez do runner próprio, o número acima volta
a ser hipótese e o censo re-deriva na mesma linha (a ponta da 24 mexeu o censo do runner de reações três
vezes no mesmo dia: `367 → 366 → 367`).

### 7.1 A premissa de apoio que o rio expôs no runner de reações

`o colisor encolhe de verdade e o corpo continua apoiado` ( [`tests/aether_reactions_test.gd`](../../tests/aether_reactions_test.gd),
censo da perna 12) assercionava `on_ground` para o filhote recém-nascido. Com o canal aberto na semente do
produto, **duas** corridas seguidas do runner deram vermelho na checagem, e a segunda imprimiu o motivo:

```
FALHA o colisor encolhe de verdade e o corpo continua apoiado | altura_colisor=0.427 altura_adulto=0.950 no_chao=false andou=true pes=(8.70375, 48.72648, 91.90476) em_agua=true bloco_de_baixo=8
```

`(8, 91)` é uma célula do traçado — leito 46, topo da lâmina 48, `flow=1.000`
(`.tools/_s26_probe_min.log`: `coluna=8,91 rio=true base=49 thal=46 wtop=48 agua_topo=48 flow=1.000
corte=3`) — e `bloco_de_baixo=8` é `WATER`. O corpo não estava sem apoio: estava **flutuando**, que é o
apoio que a casa já reconhece nos outros dois lugares do código. A asserção pedia "pé na terra" onde a
mecânica dá "pé na água" — premissa falsa, não regressão do jogo.

O conserto é no **runner**, não no jogo: a checagem aceita `on_ground or in_water` e passa a imprimir
`apoio=terra|lamina|ar`, para que a próxima vez que o filhote nascer molhado o log diga **de quê** foi o
apoio em vez de negar que houve apoio. Terceira corrida: **327 checagens / 9 falhas / 41,504 s**, os mesmos
nove nomes da base conferidos um a um, `trips_solo=0`, `SCRIPT ERROR` **0**. Na árvore mergida a mesma
checagem fecha **330 / 9 / 41,196 s** com a linha `apoio=lamina … em_agua=true bloco_de_baixo=8` (§7.2).

O que fica escrito e não fica resolvido: a corrida do meio (21:24) deu **11** falhas porque somou
`FALHA nenhum estouro de subtree no budget | trips_solo=1 trips_matilha=0` — nem a base nem a terceira
corrida mostram o trip, e nenhuma das janelas desta perna foi amostrada pelo instrumento do **#31**. Com o
registrado em 2026-11-25 (as réguas de timing desta máquina não são comparáveis entre janelas), o `1` não é
atribuído ao rio **nem** descartado: é débito do **#31**, com o par vermelha↔verde da mesma árvore e o CPU do
Godot nos dois lados ainda faltando. Nenhum teto se moveu e nada foi silenciado para a corrida de 9 sair.

### 7.2 O re-rome contra a `main` que já tem a 24 (merge `4168a99`)

Item 5 de "Branches": a `main` andou, a árvore resultante é outra revisão, e número publicado é número
medido **nesta** revisão. O merge `4168a99` trouxe a perna 24 para dentro da branch da 26 — `+313/−109` em
`src/world/voxel_world.gd`, `MESH_FRAME_BUDGET_US = 8000` na classe, `mesh_frame_worst()`, o censo do
runner de reações em **367** e a composta em `mean_build_us`. As corridas desta seção são as primeiras
feitas **depois** do merge, todas serialmente, na janela 22:17–22:26 local desta máquina, com o piso
conferido antes: `Get-CimInstance Win32_Process -Filter "Name like '%Godot%'"` devolveu **vazio** (nenhum
outro processo do projeto vivo), e o `MED_RUN` está escrito dentro de cada log arquivado.

A coluna "base" é o clone limpo de `7d44230` (`C:/tmp/aetherfall-base26b`, `--import` frio 15,8 s / exit 0),
não o clone da base velha (`aetherfall-base26`, em `24462e4`): depois do pouso da 24 aquele já não é o
comparador certo, e é por isso que ele foi refeito.

| Runner | Base `7d44230` | Branch mergida (`4168a99` + `fa2ccb4`) | O que decide |
| --- | --- | --- | --- |
| `tests/water_world_test.gd` (gate próprio) | não existe na base | **16 / 6 / 4-9 / 10,092 s**, exit 1, `SCRIPT ERROR` 0 | o veredito do vermelho não se moveu com o merge; o que se moveu foi a **causa** da checagem 7 (`MESH_FRAME_BUDGET_US=8000 mesh_frame_worst=sim`) |
| `tests/smoke_test.tscn` | **278 / 2 / 66,7 s** | **278 / 2 / 63,6 s** | censo e veredito **idênticos** — as 2 falhas são as duas do **#38** (`portao aberto volta a pedir`, `recusa da fila nomeia o motivo`, ambas `motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore`), nenhuma do rio |
| `tests/af_bakeoff.gd --arm=A` | 12 / 0 / 10,492 s — `gen_ms=986,693 mesh_ms=5155,061 tri=214448 composta=8349,93` | 12 / 0 / 10,750 s — `gen_ms=1027,460 mesh_ms=5241,992 tri=219796 composta=8517,78` | +40,8 ms de geração, +86,9 ms de malha, +5 348 triângulos; composta **2,0 % acima da base** e **24,7 % abaixo do teto herdado 11 313,03** |
| `tests/af_bakeoff.gd --arm=C` | 12 / 0 / 10,770 s — `gen_ms=974,169 mesh_ms=4978,446 tri=214448 composta=8467,87` | 12 / 0 / 10,350 s — `gen_ms=1006,449 mesh_ms=5261,858 tri=219796 composta=8283,36` | o outro braço sai **2,2 % abaixo** da base pela mesma definição — o par A/C cerca a base, e é isso que torna a composta uma medição e não uma torcida |
| `tests/aether_reactions_test.gd` | **330 / 9 / 41,882 s** (`330/367`) | **330 / 9 / 41,196 s** (`330/367`) | os **nove** nomes idênticos nos dois lados (`extensao_carrega_classe` ×4, `extensao_pack_no_processo`, `contrato_igal_ao_http`, `af_cache_determina_replay`, `budget_do_oraculo`, censo) — **#38**, não o rio. A premissa do apoio (§7.1) só existe na branch: base imprime `no_chao=true andou=true`, branch imprime `apoio=lamina andou=true em_agua=true bloco_de_baixo=8` |
| `tests/block_physics_test.gd` | 16 / 0 / 9-9 / 23,478 s | 16 / 0 / 9-9 / 23,396 s | a fila de gravidade da 17 não vê o rio |
| `tests/simulation_rng_test.gd` | 27 / 0 / 2,707 s | 27 / 0 / 2,811 s | o RNG não se move com `GEN_VERSION 5` |
| `tests/tick_journal_test.gd` | 128 / 0 / 7-7 / 6,485 s | 128 / 0 / 7-7 / 6,712 s | a projeção continua a mesma peça; o que muda é o mundo que entra nela |

Quatro leituras desta mesa, e uma delas desfaz uma frase que a própria §7 escreveu:

1. **O par de pinos de geometria não se moveu com o merge, e isso é a prova cruzada da 24.** A base
   `7d44230` dá `tri=214 448` / `corpo=619e891c…` — **os mesmos** valores que a base velha (`26c7f33`, sem a
   24) dava — e a branch dá `219 796` / `c81486d5…` antes e depois do merge. Ou seja: `+313/−109` no mesher
   da perna 24 mudaram **quando** a geometria aparece, exatamente como o §10 daquela página afirmava, e a
   checagem que a 24 pediu como testemunha (`corpo do mundo == SHA de referencia`) agora tem uma segunda
   leitura, feita por outra perna. Nada aqui re-meça a 24: é consequência medida de passagem, não gate dela.
2. **A composta saiu da definição velha e isto é o #62 na prática.** §4 publicava base **10 643,4** → rio
   **10 310,3 / 10 457,0** em `mean_us`. Na árvore mergida os dois lados somam `52·mean_build_us`, e o par
   passa a **8 349,93 → 8 517,78 (A)** e **8 467,87 → 8 283,36 (C)**. Um braço fica **acima** da base e o
   outro **abaixo** — a afirmação "os dois braços abaixo da base" era da régua antiga e **não vale** nesta;
   o que vale é que os dois ficam a ≥ 24 % do teto herdado, com `esper_max_frames` 27/64 (A) e 22/64 (C)
   contra 24 e 26 da base, e `dropped_ticks=0` nos quatro arquivos.
3. **Nenhum censo desta perna cresceu, e agora o número é outro.** Base e branch em **330 / 367** — os
   **364** que a §7 citava eram o censo da base antiga; o **367** veio com a 24 (a ponta dela mexeu o
   número três vezes no mesmo dia: 367 → 366 → 367) e a fusão o trouxe inteiro. Se as checagens do
   §3.4/§3.5 entrarem na suíte em vez do runner próprio, esta linha volta a ser hipótese.
4. **O timing continua sem testemunha de janela.** `worst_sim_ms` 13,832 (A) e 13,884 (C) na branch contra
   14,044 e 14,560 na base, todos sob o teto de 25 ms — mas o amostrador do **#31** não correu nesta
   janela, então os quatro números valem como **grandeza contra o teto** e **não** como comparação entre
   árvores (registrado em 2026-11-25: as réguas desta máquina não são comparáveis entre janelas). O par
   vermelha↔verde da mesma árvore com o CPU do Godot nos dois lados segue sendo débito de quem rodar este
   gate com carga.

Os dezoito logs desta mesa estão em [`../evidence/agua-viva-26/`](../evidence/agua-viva-26/readback.md)
(`rerome26_*` na branch mergida, `base26_7d44230_*` no clone de controle), com `MED_RUN` dentro de cada
arquivo — `inicio`, `args`, `pid`, `fim`, `decorrido_s`, `exit`, `timeout_morto` — porque a regra que o
 **#58** deixou é essa: vínculo de revisão por `MED_RUN`, não por `mtime`.

## 8. Ordem na fila, e a exceção registrada antes do código

A fila viva era **24 → 22 → 18 → 20 → 13** quando esta página foi escrita. Esta perna entrava **depois da
24 e antes da 22**:

**24 → 26 → 22 → 18 → 20 → 13** (com a 23 Fase 5 atrás da 18).

A 24 cumpriu a sua posição — pouso `7b8924f` na `main` e merge `4168a99` nesta branch — então a fila viva
de hoje é **26 → 22 → 18 → 20 → 13**, com a 26 em voo.

O motivo é lido em arquivo, não em preferência:

1. A **24 estava em voo no mesmo arquivo** que este gate pisa — ela é dona de `voxel_world.gd` naquela
   rodada (`+313/−109` na ponta `99bbbde`) e o §3.4 (portador de cor) e o §3.6 (quem paga a malha do
   escoamento) **consomem** o orçamento que ela acabou de criar. Abrir a 26 antes seria o incidente do
   item 6 de "Branches" repetido; abrir depois da 24 é a ordem que o próprio AGENTS já escreveu
   ("Na branch da perna 24, desde `a537117` + `99bbbde`: tempo também"). **Cumprido:** a 24 pousou
   (`7b8924f` na `main`) e o re-rome que esta cláusula exigia está em §7.2.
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

O que já saiu do previsto e entrou, na ordem real do `git log --first-parent`, com o elo que o §8 previa
como "conflito de inserção lado a lado" resolvido **mantendo os dois blocos**:

| # | Commit | Assunto | Medida que o responde |
| --- | --- | --- | --- |
| 1 | `a8429aa` | item 1 (`docs/`): esta página e o registro do dono no `AGENTS.md`, **antes** de qualquer linha de `src/` | — (pauta; `grep -c "class WaterSim" src` dava 0 nela) |
| 2 | `d087a96` | merge da `main` `26c7f33` | prova linha a linha dos três documentos, zero perda do lado da `main` (§8, furo **#54**) |
| 3 | `7693eb1` | item 2 (`test/`): o runner nascendo vermelho, 16 checagens | [`gate_vermelho_run4.log`](../evidence/agua-viva-26/gate_vermelho_run4.log): `16 checagens 9 falhas 1/9 testes concluidos 11,218 s` — as quatro peças ausentes mais a checagem 4 medindo o `COLOR.a` morto, e as três do rio ainda sem projeto para verde |
| 4 | `24462e4` | docs do contrato de nomes (16 = 5+8+3), furos re-numerados **#67/#68/#69** | as três réguas rodadas na árvore dos documentos |
| 5 | `53d55e1` | item 3 (`feat/`): o rio na geração + os 4 re-pinos de assinatura | as três checagens verdes do rio, `tri=219 796`, `corpo=c81486d5…`, `GEN_VERSION 5` |
| 6 | `dc98c62` | item 3 bis (`test/`): a premissa do apoio no runner de reações (§7.1) | `330 / 9 / 41,196 s` na árvore mergida com `apoio=lamina … em_agua=true bloco_de_baixo=8` |
| 7 | `4168a99` | merge da `main` `7d44230` (o pouso da 24) | §7.2 — os 18 logs com `MED_RUN` dentro de cada arquivo |
| 8 | `fa2ccb4` | o motivo do vermelho da checagem 7 lido contra a árvore nova | o mesmo veredito `16 / 6 / 4-9 / 10,092 s` com a causa trocada, nenhuma regra alterada |
| 9 | `8c2efa7` | item 4 bis (`test/`): a unidade da amostra da checagem 4 trocada de "filtro de posição" para **grupo de face**, porque os 442 pares de vizinhos no mesmo plano não são um quad | [`unidade26_cor_portador.log`](../evidence/agua-viva-26/unidade26_cor_portador.log) `16 / 6 / 4-9 / 12,585 s` e a repetição [`_b.log`](../evidence/agua-viva-26/unidade26_cor_portador_b.log) `12,778 s`, mesma linha literal, `OK censo 16/16`, 0 `SCRIPT ERROR` nos quatro arquivos |
| 10 | este `docs/` | a correção das **duas premissas** que a página tinha publicado erradas — §3.4 (compradores de `a` no `vertex()`) e §3.7 (o eixo dos quatro tiles por correnteza) — com a sonda que as desfaz, e as três réguas re-corridas na árvore | [`portador26_eixo.log`](../evidence/agua-viva-26/portador26_eixo.log): os **442** pares de mesmo plano, os três eixos corridos e `celulas_de_canal_sem_agua=0`; [`regua26b_anchors.log`](../evidence/agua-viva-26/regua26b_anchors.log) **42 · 3 751 · 79**, [`regua26b_cites.log`](../evidence/agua-viva-26/regua26b_cites.log) **3 662 · 142 · 0**, [`regua26b_ids.log`](../evidence/agua-viva-26/regua26b_ids.log) **170 · 21** — o delta contra o §8 atribuído por medida no [readback §10](../evidence/agua-viva-26/readback.md) |
| 11 | este `feat/` | item 4: o portador de cor inteiro — `river_band()` + `RIVER_BAND_STEPS` na geração, os quatro tiles 23–26 no atlas com o selo de borda, `COLOR.a` = correnteza no mesher e os três compradores de `fragment()` | [`feat26_gate_agua.log`](../evidence/agua-viva-26/feat26_gate_agua.log) `16 / 5 / 5-9 / 13,544 s` com `OK cor_tem_portador a_rio=0.176 a_lago=0.000 esp_quad=0.000`; [`feat26_tile_probe.log`](../evidence/agua-viva-26/feat26_tile_probe.log) `tiles 0..22: pixels=5888 diferentes=0` e `borda_solta=0` nos quatro; [`feat26_suite.log`](../evidence/agua-viva-26/feat26_suite.log) **278 · 2 · 75,3 s** com `declarados=21 gravados=19 sem_fonte=0`; as **oito** corridas pareadas `feat26_pareo_*` com Δ de `composta` ≤ 2,6 % entre braços da mesma janela, mais a nona **sem par** (`…_feat_sempar.log`, 11 368) como face medida do **#60**; [`feat26_faces.log`](../evidence/agua-viva-26/feat26_faces.log) `faces_emitidas=2320` e 2 411 µs projetados contra um boot de 4 600 ms — [readback §11](../evidence/agua-viva-26/readback.md) |

Faltam, nesta ordem: o item 5 (`water_sim.gd`) e o item 6 (sonda de janela +
clone limpo + pin + as três réguas). O item 4 fechou com a checagem que ele pagava — `cor_tem_portador`
verde, `esp_quad=0.000`, censo de 16 intacto — e com o par pareado da malharia em Δ ≤ 2,6 %, e ele **não**
antecipou o 5: as cinco vermelhas que restam no runner são `sim.gd=NAO`, e o `cor_tem_portador` nunca esteve
esperando o simulador, esteve esperando o alfa vivo do **#67**.

## 10. O que este dossiê não fecha

Nenhum gate de fase (mandato 4), e a fila P0/P1 continua aberta exatamente nos mesmos elos: budget HOT
dos cinco lobos sem colheita, censo multi-semente sem corrida, bake-off de AF sem número. A perna 26
não toca em `src/ai/`, `native/`, nem em `block_defs.gd` além da tabela de tiles.

Três furos novos, cada um com dono escrito antes da linha:

- **#67** — o `COLOR.a` do grupo de água é escrito `1.0` em
  [`voxel_world.gd:979-983`](../../src/world/voxel_world.gd#L979-L983) (a leitura da base era
  `36e842c:src/world/voxel_world.gd:775-779`) e não tem comprador no shader: o
  espelho do **#43** do lado da água, aberto pela própria perna 23 ao fechar o outro lado. Dono: perna 26
  §3.4, pago pela checagem `cor_tem_portador`.
- **#68** — `generate_mipmaps(false)` ([`voxel_atlas.gd:36`](../../src/world/voxel_atlas.gd#L36)) sem
  tratamento de borda, num atlas onde **inserir um pintor desloca os tiles de todos os blocos seguintes**
  (RNG único, [`:13-29`](../../src/world/voxel_atlas.gd#L13-L29)). Dono: perna 26 §3.7 para os tiles do rio;
  o mip *bleed* geral dos tiles existentes continua débito do dono do repositório.
- **#69** — `_spawn_flatten` ([`world_gen.gd:191-199`](../../src/world/world_gen.gd#L191-L199); na base,
  `36e842c:src/world/world_gen.gd:112-120`) cria um disco de **6 m de raio com altura constante e influência até 16 m** do centro: o
  "vizinho mais baixo" não existe ali e qualquer traçado de descida precisa de regra explícita, senão o
  rio morre no disco ou corta o ponto de nascença do jogador. **Pago pelo §3.2:** `_disc[]` marca as
  células a `d < SPAWN_DISC = 16.0` e `_eligible`
  ([`:313-319`](../../src/world/world_gen.gd#L313-L319)) recusa nelas tanto a cabeça quanto a boca, então
  o traçado passa **fora** e não por dentro. Testemunha arquivada, `.tools/_s26_probe_spawn.log`:
  `centro=64,64 celulas_do_rio_no_disco_16m=0 celula_mais_perto=66,44 a 20.1 m` — nenhuma das 249 células
  do canal cai no disco, e a mais perto fica a 20,1 m do centro, fora da plataforma. Dono: perna 26 §3.2,
  **fechado por esta perna** na geração (o escoamento, §5.1 itens 5–8, ainda não existe).

Ficam abertos, e esta página não os toca: **#28, #31, #38, #41, #44, #45, #46, #48, #50–#64** (o **#64** é
o do launcher, publicado em `dc97073`, não desta perna). E uma frase que esta ponta **desmente**: a pauta
foi escrita contra a base `36e842c` dizendo que a `main` local estava **17 commits** à frente da
`origin/main` publicada. Depois do merge da `main` nesta branch (`d087a96`) a conferência é outra:
`git rev-parse main` e `git ls-remote --heads origin main` devolvem **o mesmo** `26c7f33`, ou seja,
**zero** commits de diferença, e o trabalho de outra mão está publicado. Esta perna continua dependendo da
árvore da `main` por um motivo lido: [`block_update_queue.gd`](../../src/world/block_update_queue.gd) só
existe depois do pouso da 17, e o §3.5 compara o `WaterSim` com ele. O pin desta perna continua sendo
o clone limpo da ponta dela, e o `push` continua palavra do dono.
