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
  ([`world_gen.gd:1044-1045`](../../src/world/world_gen.gd#L1044-L1045)) e as três checagens do canal
  (§5.1 itens 1–3) estão **verdes** com o traçado — na primeira medida, com **249** células de leito
  ([`rerome26_gate_agua.log`](../evidence/agua-viva-26/rerome26_gate_agua.log) linhas 21–23):
  `rio_e_canal_continuo nascente=34,99 foz=71,44 celulas=249 saltos=0 alcancadas=249 componentes=1
  thalweg_nascente=52 thalweg_foz=21 mar=true`, `leito_nunca_sobe violacoes=0 passos=248`,
  `rio_nao_e_cuba cubas=2044 canais_com_foz=1 celulas_de_canal=249`, rodapé `16 checagens 6 falhas` —
  e no lote largo do **banco** que a reclamação do §3.2 pediu: `celulas=443 leito=249`, `passos=442`,
  `celulas_de_canal=443` e rodapé `16 checagens 0 falhas 9/9 testes concluidos 19,959 s`
  ([`largo26_gate.log`](../evidence/agua-viva-26/largo26_gate.log)).
  O escoamento estava vermelho pela mesma razão da base, e não por canal nenhum: a única fila de física
  do mundo filtra por gravidade
  ([`block_update_queue.gd:89`](../../src/world/block_update_queue.gd#L89)) e a água não tem gravidade
  ([`block_defs.gd:165`](../../src/world/block_defs.gd#L165) é o único `_gravity` ligado, o da areia) —
  por isso a resposta foi a **fila própria** do §3.5, e não ligar gravidade na água. Com ela escrita, as
  quatro checagens restantes fecham (`agua_entra_na_cava passos=2 fundo=true topo=false fonte=40`,
  `agua_nao_sobe acima_da_fonte=0`, `escoamento_paga_o_orcamento worst_frame_ms=9.83 teto_dreno_ms=14.14`,
  `quiesce_esgota_a_agua fila=0 agua_no_disco=1`) no mesmo `largo26_gate.log`.
- **braço de indiferença**: onde não há canal, o mundo é **byte a byte o de hoje** — e isso deixou de
  ser promessa e passou a ser par de corridas arquivadas. A base desta árvore (clone
  `C:/tmp/aetherfall-base26`, HEAD `24462e4` com o `src` da `main` de `26c7f33`:
  `git rev-parse 26c7f33:src` = `git rev-parse HEAD:src` = **`2e3e3622fa89…`**, `GEN_VERSION 4`)
  roda a **mesma** suíte com os ponteiros **velhos** e dá `divergentes=0/4 voxels=1048576
  full=75fb058ed409 rel16=f1fca48dc6d1 hist=1=491 3=6 4=145 5=313 7=69` (a linha da base corta os hashes
  em 12 caracteres) contra a mesma checagem imprimindo os 64 inteiros nesta árvore —
  `divergentes=0/4  voxels=1048576  full=dc13e4f6203ddcbc06943b5556c04ee8defcae96c1bfb63cfd54cdde5cc880e0
  rel16=f1fca48dc6d1db6e0ce0484ca5b16a8202ccedaafd0a0efcd1fc98d3ee71c9af  top=f15ff667ca32e90b26e286f87507a0527a86d1f66de8c450208c74310bef766e  hist=1=478 3=6 4=159 5=313 7=68`
  ([`base26_26c7f33_suite.log`](../evidence/agua-viva-26/base26_26c7f33_suite.log) ×
  [`feat26_suite.log`](../evidence/agua-viva-26/feat26_suite.log)): **`rel16` não se moveu** — as 16 colunas de
  relevo que a suíte compara estão fora do traçado — e o censo por id da grade de 32×32 devolve
  **+14 de areia, −13 de capim, −1 de folha** sobre **1 024** células amostradas, exatamente a ordem de
  grandeza que **249** células de leito em 16 384 (de 4 em 4) esperam: ~15. Neve e pedra intactas
  (`5=313`, `3=6`), `voxels=1048576` dos dois lados. Com o banco do §3.2 dentro, a mesma linha da mesma
  suíte sai `full=21bc96792b73…  rel16=f1fca48dc6d1…  top=46e8dbd528cb…  hist=1=476 3=6 4=161 5=313 7=68`
  ([`largo26_suite.log`](../evidence/agua-viva-26/largo26_suite.log) linha 48): o delta vira
  **+16 de areia, −15 de capim** sobre a base e `rel16` continua o **mesmo hash de 64 caracteres** — que
  é a testemunha de que a largura é local, pois nenhuma das 16 colunas fora do traçado virou nada. E as
  duas bases medidas (`26c7f33` com o `src` velho, `7d44230` já com o corte da malharia da 24) imprimem a
  **mesma** linha `full=75fb058ed409`: mudar *quando* a malha nasce não muda *o que* o mundo contém, que
  é a cláusula de versão que esta perna herdou da 24 e confere aqui por hash, não por frase.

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
na árvore de hoje ([`world_gen.gd:1044-1045`](../../src/world/world_gen.gd#L1044-L1045)):

```gdscript
for y in range(h + 1, river_water_top(gx, gz) + 1):
    c.set_block(x, y, z, BlockDefs.Block.WATER)
```

Fora do canal `river_water_top` devolve `SEA_LEVEL`, e é isso que o par de sondas do §1 paga coluna por
coluna (`fora_do_canal=2044` dos dois lados). Os outros dois lugares que citam `WATER` em `src/` são
leitura: `place_falling_block` aceita bloco em cima de líquido
([`voxel_world.gd:1173-1177`](../../src/world/voxel_world.gd#L1173-L1177); a leitura foi feita em `95d519a`
como `:328-330`, antes do corte da malha da perna 24 empurrar o corpo do arquivo para baixo) e `tile_for`
devolve o tile 9 ([`block_defs.gd:233-242`](../../src/world/block_defs.gd#L233-L242)).

### 2.2 O que o dono chama de rio é uma cuba

**Na base**, `surface_height` (`:94-108`) somava os três termos de ruído e o recorte de spawn, e devolvia
a altura natural sem perguntar nada sobre descida. Hoje o relevo natural mora em `_relief_height`
([`world_gen.gd:326-340`](../../src/world/world_gen.gd#L326-L340)) e `surface_height`
([`:312-320`](../../src/world/world_gen.gd#L312-L320)) é o leitor do corte — os mesmos três termos, na
mesma ordem:

```gdscript
# src/world/world_gen.gd:336-338
var bs: float = _basin.get_noise_2d(float(x), float(z))
var cuba: float = clampf((-bs - 0.18) / 0.60, 0.0, 1.0)
var h: float = 27.0 + n1 * 10.0 + mask * 23.0 - cuba * 22.0
```

O `_basin` é ruído de frequência `0,0055` e **1 oitava** ([`:240`](../../src/world/world_gen.gd#L240),
[`setup` `:282`](../../src/world/world_gen.gd#L282)) — manchas grandes e lisas. Uma mancha dessas afunda a
baixada até 22 blocos, o fundo dela fica abaixo de 26, e o §2.1 enche. O resultado é o que está na
tela: um espelho d'água **arredondado, sem direção, sem entrada e sem saída**, ladeado por areia porque
`biome_of` devolve `WETLAND` em `h <= SEA_LEVEL + 1`
([`world_gen.gd:979-980`](../../src/world/world_gen.gd#L979-L980)) e `surface_block` faz `WETLAND → SAND`
([`:1016-1017`](../../src/world/world_gen.gd#L1016-L1017)). É um lago. Chamar de rio era o que a tela faz, não
o código — e é por isso que a perna escreve o traçado (§3.2) em cima dessas cubas, não no lugar delas:
`rio_nao_e_cuba cubas=2044 canais_com_foz=1` diz que as duas coisas existem juntas.

Existe um segundo `-22 blocos` no mundo, e também não é rio: `_carved`
([chamada em `world_gen.gd:1041`](../../src/world/world_gen.gd#L1041), corpo em
[`1055`](../../src/world/world_gen.gd#L1055); na base, `:206`) abre cavernas e túneis **dentro da rocha**,
abaixo do topo, e só fora da plataforma de spawn.

### 2.3 A fila que existe não aceita água

O `BlockUpdateQueue` (perna 17) é a única mecânica de célula-que-se-move no repositório, e ela é
construída para areia:

- a entrada filtra por gravidade: `if not BlockDefs.has_gravity(world.get_block(p)): return`
  ([`block_update_queue.gd:89`](../../src/world/block_update_queue.gd#L89));
- `has_gravity` tem **um** caso ligado — `_gravity[Block.SAND] = 1`
  ([`block_defs.gd:165`](../../src/world/block_defs.gd#L165), função em
  [`:178-179`](../../src/world/block_defs.gd#L178-L179)); a água está explicitamente fora
  ([`block_defs.gd:116-121`](../../src/world/block_defs.gd#L116-L121): `_solid = 0`, `_opaque = 0`,
  `_draw = LIQUID`, `_drop = AIR`, `_hard = 0,05`, e `_gravity` nunca ligado);
- o estado é **um valor por célula** (`_pending: Dictionary` `:20`, gravado em `:95` como
  `_pending[p] = _step + RECHECK_DELAY`), com re-teste em 1 tick (`RECHECK_DELAY`
  [`:15`](../../src/world/block_update_queue.gd#L15)), teto de 256 resoluções/tick e 8 192 na fila
  ([`:13-14`](../../src/world/block_update_queue.gd#L13-L14)), e `_due()` ordena **por Y descendente**
  ([`:103-117`](../../src/world/block_update_queue.gd#L103-L117)) — que é a ordem certa para um bloco cair
  e a ordem errada para um líquido espalhar, onde o vizinho lateral importa tanto quanto o de baixo.

Ou seja: a água não entra onde deveria entrar porque **nenhum caminho do código a move**, não porque o
mesher não desenha. O mesher desenharia: `set_block` suja os chunks do vizinho
([`voxel_world.gd:1142-1158`](../../src/world/voxel_world.gd#L1142-L1158); lido em `95d519a` como `:302-312`)
e emite `block_changed` ([`:1157`](../../src/world/voxel_world.gd#L1157); ali `:312`, e `:603` no pouso desta
perna).

### 2.4 Na base lida: a cor da água é global, e o portador por coluna existe — escrito `1.0`

O material é um shader de GLSL embutido, sem recurso importado
([`water_surface.gd`](../../src/world/water_surface.gd), montado em
[`voxel_world.gd:597`](../../src/world/voxel_world.gd#L597) e com o acessor `water_material()` em
[`:620-621`](../../src/world/voxel_world.gd#L620-L621) — os dois números foram lidos na base
(`95d519a`/`36e842c`) como `:114` e `:137-138`, e o que os empurrou foi o corte da malha da perna 24
no merge `7b8924f`, não esta perna). A cor dele vem de **um par de uniformes globais**:

```glsl
// src/world/water_surface.gd:58-59 (base 36e842c) — o par como a página o abriu
uniform vec4 shallow_color : source_color = vec4(0.34, 0.62, 0.63, 1.0);
uniform vec4 deep_color : source_color = vec4(0.02, 0.11, 0.24, 1.0);
```

Na árvore do pouso da 29 o par está em [`:147-148`](../../src/world/water_surface.gd#L147-L148): o
`shallow` com o **mesmo texto**, número movido só pela malha da 24 e pelo escoamento desta perna; o `deep`
não é mais o mesmo texto — a lâmina da 29 escureceu-o para `vec4(0.015, 0.10, 0.14, 1.0)` no commit
`9dc6a28`, e nenhuma linha desta página.

e a mistura é uma função da **profundidade da coluna**, não do tipo de água: `body` por
`absorb_per_block` ([`:453`](../../src/world/water_surface.gd#L453), lido na base como `:186`) sobre
`col_blocks = COLOR.g * 4.0` ([`:381`](../../src/world/water_surface.gd#L381), ali `:175`). **Na base lida**
um rio raso e rápido e um lago fundo têm a mesma cor — o que muda entre eles é só o verde-azulado do
`shallow` para o azul do `deep` ([`:457`](../../src/world/water_surface.gd#L457)). É essa cláusula que a
perna quebra de propósito: o alfa do `COLOR` passa a correnteza
([`:386`](../../src/world/water_surface.gd#L386)) e a rampa do lago é puxada por ela para o tom do canal
([`:458`](../../src/world/water_surface.gd#L458)), com a checagem `cor_tem_portador`
([`tests/water_world_test.gd:1496`](../../tests/water_world_test.gd#L1496)) pagando o número.

**Na base lida**, o portador por coluna existe e está vazio. O grupo de água escreve o `COLOR` em
[`voxel_world.gd:1678-1682`](../../src/world/voxel_world.gd#L1678-L1682) (era `979-983` na `main` antes deste
merge; `36e842c` tinha o bloco em `775-779`):

```gdscript
# src/world/voxel_world.gd:775-779 (base 36e842c) — o corpo como a página o abriu
cols.append(Color(
    water_flags.x if corner.y == 1 else 0.0,   # R: máscara de onda
    water_flags.y,                             # G: profundidade em quartos
    0.0 if f == 4 or f == 5 else 1.0,          # B: face vertical
    1.0))                                      # A: escrito, lido por ninguém
```

`R`, `G` e `B` têm comprador no shader (base `:153`, `:173`, `:175`; na árvore mergida,
[`water_surface.gd`](../../src/world/water_surface.gd) [`:345`](../../src/world/water_surface.gd#L345),
[`:379`](../../src/world/water_surface.gd#L379), [`:381`](../../src/world/water_surface.gd#L381)).
**`A` não tinha**: era constante `1.0`, e o mesmo comentário do furo #43 se aplicava do outro lado do
canal — um atributo gravado e não lido é um canal aberto, não um defeito fechado. É o **furo #67** desta
página (escrito primeiro como #64; o índice já tinha dono na `main` — ver o §10), **pago por esta perna**:
o quarto componente passa a `water_flags.z` ([`voxel_world.gd:1682`](../../src/world/voxel_world.gd#L1682))
e o `fragment()` o compra em [`water_surface.gd:386`](../../src/world/water_surface.gd#L386).

### 2.5 Na base lida: o atlas tem ordem de RNG, 41 slots sem dono e mip sem borda

Os 14 pintores consomem **um único** `RandomNumberGenerator` em sequência
([`voxel_atlas.gd:13-14`](../../src/world/voxel_atlas.gd#L13-L14), chamadas
[` :16-29`](../../src/world/voxel_atlas.gd#L16-L29), `_water` em `:25`, `_bench` por último em `:29`), e o
fruto fecha com `srgb_to_linear()` (`:35`) e `generate_mipmaps(false)` (`:36`) — **na base**. Na árvore
mergida os 14 continuam em [` :16-29`](../../src/world/voxel_atlas.gd#L16-L29) com `_water` em
[` :25`](../../src/world/voxel_atlas.gd#L25), mas `_bench` deixou de ser o último: os quatro pintores do rio
entraram depois ([`:33-36`](../../src/world/voxel_atlas.gd#L33-L36)) e o comentário da entrada
([`:30-32`](../../src/world/voxel_atlas.gd#L30-L32)) nomeia este **#68** como o motivo de irem ao fim e não
ao meio — o que empurra `srgb_to_linear()` para [` :42`](../../src/world/voxel_atlas.gd#L42) e
`generate_mipmaps(false)` para [` :43`](../../src/world/voxel_atlas.gd#L43). Consequência dura:
**inserir um pintor no meio muda os tiles de todos os blocos depois dele**, e `generate_mipmaps(false)`
sem tratamento de borda faz um tile **vizinho de índice** sangrar no mip do tile de água quando a
superfície amostra longe do centro da célula. Tiles livres: `23…63` na base (a grade é 8×8 = 64,
[`voxel_atlas.gd:5-6`](../../src/world/voxel_atlas.gd#L5-L6)) → **`27…63`, 37 slots**, desde que esta perna
gastou `23…26` ([`block_defs.gd:59-62`](../../src/world/block_defs.gd#L59-L62)); os `10…18` estão
reservados pelo doc 10 ([`block_defs.gd:39`](../../src/world/block_defs.gd#L39)) e os ids de bloco `9…18`
pelo mesmo documento ([`block_defs.gd:5-8`](../../src/world/block_defs.gd#L5-L8)). É o **furo #68**.

### 2.6 A plataforma de spawn é um disco plano no meio do relevo

`_spawn_flatten` ([`world_gen.gd:344-352`](../../src/world/world_gen.gd#L344-L352); na base, `:112-120`)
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
| A projeção do rio (leito, acúmulo, correnteza) | `WorldGen` | É regra de geração, pura em `(x, z)` + seed. Já tem precedentes: `biome_of`/`biome_at` ([`world_gen.gd:978-995`](../../src/world/world_gen.gd#L978-L995)) são projeção lida, "nada aqui e gravado no mundo". |
| A coluna d'água que se move | `src/world/water_sim.gd` (novo) | O `BlockUpdateQueue` é da perna 17, é de gravidade e tem um valor por célula (§2.3). Água precisa de regra própria e do seu teto próprio. |
| A escrita no mundo | `VoxelWorld.set_block` | Continua a única mão que escreve voxel, com `record` e `block_changed` intactos ([`voxel_world.gd:1142-1158`](../../src/world/voxel_world.gd#L1142-L1158); lido em `95d519a` como `:302-312`) — e a própria fila do §3.5 escreve só por ela: na árvore desta perna a fila chamava `set_block` direto; na do pouso da 29 ela passa pela porta nomeada do campo ([`water_sim.gd:710`](../../src/world/water_sim.gd#L710)/[` :718`](../../src/world/water_sim.gd#L718) → `water_set_col`) e pelo projeto ([`water_sim.gd:719`](../../src/world/water_sim.gd#L719) → `water_project`), que é onde mora a única chamada de `set_block` do lado da água ([`voxel_world.gd:446`](../../src/world/voxel_world.gd#L446), corpo em [` :444`](../../src/world/voxel_world.gd#L444)) — uma mão a mais, e ela é do mundo, não do sim. |

`main.gd` ganha **três linhas**: nó no `_ready`, `step` depois do `block_updates.flush` na
[`_sim_tick` `:362-372`](../../src/main.gd#L362-L372), e uma chave no `diagnostics()`
([`:1401`](../../src/main.gd#L1401)). O objeto-deus não vira simulador de fluido.

### 3.2 Rio: bacia por *burn-in* sobre o relevo, corte dentro de `surface_height`

**Decisão.** Cinco tabelas calculadas uma vez por `setup` (`_build_river`,
[`world_gen.gd:366-392`](../../src/world/world_gen.gd#L366-L392), chamada no fim de
[`setup` `:276`](../../src/world/world_gen.gd#L276) — a linha é [:296`](../../src/world/world_gen.gd#L296)),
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
[`world_gen.gd:408-448`](../../src/world/world_gen.gd#L408-L448)): cada célula é reivindicada **uma**
vez, pelo vizinho alcançado de menor nível, com `level[j] = max(base[j], level[cur])` — a água sobe até
transpor a soleira mais baixa antes de escolher por onde sair. A fila é de **baldes por nível**
(`0 … CHUNK_SIZE_Y`, linear no número de colunas: o relevo desta geração vale no máximo 27+10+23 = 60,
nenhum índice estoura), **FIFO dentro do balde**, desempate pela ordem fixa de `RIVER_NBR`
([`:59-63`](../../src/world/world_gen.gd#L59-L63)) — nunca `Dictionary`, nunca `RandomNumberGenerator`,
nunca ordem de varredura do chamador. Um detalhe de instrumento, e ele custou uma corrida: `Array` de
baldes e **não** `PackedInt32Array` dentro de `Array`, porque elemento de `Array` copiado por valor
devolve o dado **antes** do `append` (copy-on-write) e a fila perdia célula em silêncio.

A ordem de coleta que `_burn_in` devolve é **ordem topológica de `_down`** — o pai sai antes do filho —,
então `_accumulate` ([`:455-463`](../../src/world/world_gen.gd#L455-L463)) percorre essa ordem **ao
reves** e soma o `_accum` do filho no pai. Resultado: **`accum_max=6170`** numa bacia de 16 384 colunas
([`rerome26_probe_river.log`](../evidence/agua-viva-26/rerome26_probe_river.log), linha 9), contra os 20 do D8.

O corte vem do acúmulo, e a monotonicidade é imposta por **mínimo corrente**, não por crescer o corte até
a descida fechar:

- `_eligible(i)` ([`:469-471`](../../src/world/world_gen.gd#L469-L471)) — cabeça candidata é
  `_accum ≥ RIVER_HEAD_ACCUM` **e** `base > SEA_LEVEL` (abaixo disso a coluna já é lago, e o §3.3 não pede
  corte ali) **e** `_disc[i] == 0`, a resposta do **#69** (§2.6);
- `_cut_of(i)` ([`:477-479`](../../src/world/world_gen.gd#L477-L479)) —
  `clampi(1 + floor(log(_accum / RIVER_MIN_ACCUM) * RIVER_CUT_GAIN), RIVER_MIN_CUT, RIVER_MAX_CUT)`. O
  **piso** `RIVER_MIN_CUT = 2` ([`:72`](../../src/world/world_gen.gd#L72)) é o que faz o rio ter cabeça:
  abaixo de `RIVER_MIN_ACCUM` o log é negativo, e sem piso a nascente nasceria como canion seco de um
  bloco;
- `_upstream_trunk(m)` ([`:489-512`](../../src/world/world_gen.gd#L489-L512)) — da boca sobe montante pelo
  **filho de maior bacia** (filho = a célula cujo `_down` é a atual), desempate por `RIVER_NBR`. Subindo, a
  bacia é estritamente menor, então o caminho é finito e sem laço — é por isso que a checagem 1 do gate
  pode exigir `alcancadas == celulas` de um conjunto que é uma linha (`alcancadas=249 celulas=249`);
- `_carve_trunk(n)` ([`:522-556`](../../src/world/world_gen.gd#L522-L556)) — boca candidata é toda célula
  elegível cujo jusante não é, e ganha o **tronco mais longo** entre os que cumprem as duas cláusulas
  lidas na boca: o leito encosta o mar (`<= SEA_LEVEL`) **e** a superfície se junta ao mar com no máximo
  **uma queda de dois blocos** (`topo <= SEA_LEVEL + 2`) — sem a segunda cláusula a foz era uma cachoeira
  de sete metros na entrada do lago, que é exatamente a cena que o dono vê como "não parece rio";
- as duas monotonicidades, na mesma passada: `_thal = mini(base - corte)` e `_wtop = mini(base - 1)`, o
  `_thal` dando o leito e o `_wtop` a lâmina (§3.3), com `max(..., SEA_LEVEL)` no fundo do `_wtop`. Duas
  grandezas e não uma porque na soleira o `base` **sobe** rio abaixo, e uma única mínima deixava a
  superfície da água subir ladeira acima — a checagem 2 hoje imprime **`violacoes=0 passos=248`** para o
  leito e a sonda **`superficie_sobe_rio_abaixo=0`** para a lâmina.

`surface_height` ([`:312-320`](../../src/world/world_gen.gd#L312-L320)) devolve `_thal[i]` na célula de
canal e `_base[i]` fora dela — e é a única leitura que os outros têm, o que é a razão da decisão abaixo.

**A largura, escrita depois do primeiro verde, porque o verde não respondia à reclamação.** O tronco
cortado deu `celulas=249`, `violacoes=0`, `superficie_sobe_rio_abaixo=0` — um rio *geográfico* de uma
célula. A reclamação do dono é de aspeto ("não parece um rio de verdade"), e fita de uma célula com capim
nos dois lados não tem frente: não há água em borda, não há onde a correnteza aparecer larga. Então
`_widen_channel(tronco)` ([`:828-887`](../../src/world/world_gen.gd#L828-L887)) arrasta de um a dois anéis
de banco para os lados — `RIVER_BANK_RINGS = 2` ([`:114`](../../src/world/world_gen.gd#L114)), com o anel
extra só onde a bacia já é larga (`RIVER_BANK_WIDE_ACCUM = 4 × RIVER_MIN_ACCUM`,
[`:121`](../../src/world/world_gen.gd#L121)) — leito **uma célula mais alto por anel** e **o mesmo espelho**
do tronco, que é o que faz não haver cachoeira na borda do canal.

Quem entra é decidido **por altura, não por raio**: o banco tem de estar a no máximo um bloco acima do
espelho (`_base[j] <= espelho + 1` — terreno alto é encosta, e encosta alagada é transbordamento, a
cláusula que o §3.3 escreve como o que **não** fazer) **e** o leito novo tem de ficar pelo menos um bloco
abaixo do chão natural (`cama + anel <= _base[j] - 1`, porque corte nunca eleva terreno). Um canal de
corte fundo perto da foz tem os dois lados encaixados no talude e **não** alarga: largo onde o vale é
largo. `_down` e `_accum` do banco passam a ser os do tronco que o reclamou — decisão, não vazamento,
porque `_accumulate` já fechou e `flow_at`/`river_band` precisam responder "rio" na largura inteira.

**Custo para o contrato, e ele é o motivo de a checagem 1 ter sido partida em duas.** `_down` é árvore de
pai único, então o fio **nunca** "chega" a uma célula de banco: `alcancadas == celulas` do canal inteiro era
falsa por construção, não por defeito. A checagem 1 agora diz as duas coisas com nomes próprios — (i) o
**leito** é uma linha contínua que deságua, sobre `thalweg_columns()`
([`:894-898`](../../src/world/world_gen.gd#L894-L898), o prefixo `_thalweg_len` de `_river`), e (ii) a
**faixa** inteira drena pelo canal, caminhando célula a célula. Medido na árvore do banco largo
([`largo26_gate.log`](../evidence/agua-viva-26/largo26_gate.log), 02:59:27, `16 checagens 0 falhas 9/9
20 s`): `celulas=443 leito=249 saltos=0 alcancadas=249 componentes=1 celulas_sem_mar=0 lacos=0
saltos_banco=0` e `leito_nunca_sobe violacoes=0 passos=442 jusante_fora=1`. O `jusante_fora=1` é a célula
de banco cujo `_down` sai do conjunto antes da foz — contado, impresso, e **não** zero: a régua que
existia não o via porque não havia banco.

**Por dentro de `surface_height`, e não como edits depois do `generate()`**: `surface_height` é a única
leitura de relevo que os outros têm. O mundo expõe a sua ([`voxel_world.gd`](../../src/world/voxel_world.gd)
é chamada em [`main.gd:341`](../../src/main.gd#L341) e [`:872`](../../src/main.gd#L872), e o Éter lê a direta
do gerador em [`main.gd:1034`](../../src/main.gd#L1034)), o lobo anda e fareja pela mesma coluna (o
*step-up* da perna 19 e `_scent_ground_y`), e o spawn seguro exige altura e visada no
`_spawn_point_ok` ([`main.gd:815`](../../src/main.gd#L815)). Um rio gravado como `edits` depois faria
**duas verdades** de relevo no mesmo mundo, e é exatamente a classe do furo #22 (bancada apontando para
o ar): quem pergunta a altura e quem pergunta ao bloco discordariam. A cláusula foi conferida no fruto,
não na intenção: na nascente do traçado, `thalweg_at(34,99) = 52` **é** o que `surface_height(34,99)`
devolve, e o bloco de topo ali é `SNOW` (id **5**) porque `biome_of` corta em `h >= 52`
([`world_gen.gd:981`](../../src/world/world_gen.gd#L981)) — a altura cortada e o bloco vêm da
mesma fonte, [`rerome26_probe_spawn.log`](../evidence/agua-viva-26/rerome26_probe_spawn.log) linha 12:
`coluna=34,99 rio=true surface=52 thal=52 topo_id=5 flow=0.180`.

**Fork rejeitado — braço (b), rio como estado mutável do `VoxelWorld`.** Rejeitado porque a projeção tem
de sobreviver a `load` sem migrar save, e `apply_edits` escreve por `_write_raw` e **não** emite
`block_changed` ([`voxel_world.gd:726-736`](../../src/world/voxel_world.gd#L726-L736)), enquanto o `load_game`
reconstrói o mundo pela seed e recusa gerador antigo em [`main.gd:1164`](../../src/main.gd#L1164):
um rio-edit precisaria de migração de save no meio da fila de versão. A cláusula que reabria era
"**+120 ms** no boot medido" — **foi exercitada e não disparou**, e agora com o par medido no *mesmo*
instrumento dos dois lados: `.tools/_probe_boot26.gd` chama apenas `WorldGen.setup()` e
`VoxelWorld.setup_world()/generate()`, nenhum método de rio, e por isso roda na árvore de
`GEN_VERSION 4` sem migrar nada. Duas corridas por árvore, seis saídas do mesmo lote serial
(máquina ociosa conferida antes do primeiro launch, `03:53:39 → 03:55:40`, `exit=0` em todas):
`setup_ms` **0,0 / 0,0 → 45,3 / 51,7** e `generate_ms` **959,6 / 1 037,4 → 1 011,4 / 1 012,8**
([`boot26_feat_a.log`](../evidence/agua-viva-26/boot26_feat_a.log) ×
[`boot26_feat_b.log`](../evidence/agua-viva-26/boot26_feat_b.log) ×
[`boot26b_7d44230_a.log`](../evidence/agua-viva-26/boot26b_7d44230_a.log) ×
[`boot26b_7d44230_b.log`](../evidence/agua-viva-26/boot26b_7d44230_b.log), e o mesmo par contra a
`26c7f33` em [`boot26_26c7f33_a.log`](../evidence/agua-viva-26/boot26_26c7f33_a.log) /
[`boot26_26c7f33_b.log`](../evidence/agua-viva-26/boot26_26c7f33_b.log): `setup_ms=0.0`,
`generate_ms=966.9 / 970.0`). O `setup_ms=0.0` da base é lido, não pressuposto: o `setup()` de lá
só monta os cinco `FastNoiseLite` (o relevo é amostrado em `generate()`), e é a passada do rio —
bacia, talvegue, alargamento — que faz o `setup()` desta árvore custar 45–52 ms. Somando as duas
grandezas, o boot sai **1 058,1 / 1 063,1 ms** na branch contra **959,6 / 1 037,4** na `7d44230` e
**966,9 / 970,0** na `26c7f33`: o delta máximo honesto (a ponta da branch contra a corrida mais
barata de qualquer das duas bases) é **+103,5 ms**, abaixo dos 120, e a dispersão da própria base
pareada já é **77,8 ms** — 75 % do delta. Como a emenda de 2026-11-25 proíbe comparar réguas de
timing *entre janelas*, note-se que esta é uma janela só: os seis launches cabem em dois minutos, com
a máquina ociosa, e é isso que autoriza subtrair os lados.
No produto em boot completo (`tests/af_bakeoff.gd`, censo **12** dos dois lados, par pareado com a
malharia da perna 24 dentro da árvore) a mesma comparação sai `gen_ms` **974,169 / 986,693 →
1 035,255 / 1 038,239** — **+48,5 / +51,5 ms** — com `triangles_boot` **214 448 → 220 910** e
`mesh_ms` **4 978,4 / 5 155,1 → 5 817,6 / 6 380,8**
([`base26_7d44230_bakeoff_A.log`](../evidence/agua-viva-26/base26_7d44230_bakeoff_A.log) /
[`_C`](../evidence/agua-viva-26/base26_7d44230_bakeoff_C.log) ×
[`largo26_bakeoff_A.log`](../evidence/agua-viva-26/largo26_bakeoff_A.log) /
[`_C`](../evidence/agua-viva-26/largo26_bakeoff_C.log)); o acréscimo de malharia é o re-pin do §7, não
o custo de *geração* que a cláusula media. A era anterior, censo **11** e canal de 249 células, dá
`gen_ms` **968,078 → 1 004,850 / 1 026,417** e, na sonda, `setup_ms` **0,0 → 43,5 / 44,6** com
`generate_ms` **952,4 / 955,0 → 1 002,0 / 1 014,7**
([`base26_26c7f33_bakeoff_A.log`](../evidence/agua-viva-26/base26_26c7f33_bakeoff_A.log) ×
[`repin26_bakeoff_A.log`](../evidence/agua-viva-26/repin26_bakeoff_A.log) /
[`_C`](../evidence/agua-viva-26/repin26_bakeoff_C.log) ×
[`base26_26c7f33_probe.log`](../evidence/agua-viva-26/base26_26c7f33_probe.log) /
[`_b`](../evidence/agua-viva-26/base26_26c7f33_probe_b.log) ×
[`carve26_probe_river.log`](../evidence/agua-viva-26/carve26_probe_river.log) /
[`_b`](../evidence/agua-viva-26/carve26_probe_river_b.log)). O braço (b) continua rejeitado, e o §4
leva o número.

### 3.3 Onde a água do rio nasce na geração — duas linhas, não uma

O corte sozinho faz uma vala seca: `range(h + 1, SEA_LEVEL + 1)` (§2.1) fica **vazia** quando o leito
escavado ainda está acima de 26, e é isso que **a maior parte** do canal é — o leito medido do traçado vai
de **21 a 52** com `SEA_LEVEL = 26`, e a sonda não conta colunas secas porque a regra nova as proíbe:
**`celulas_de_canal_sem_agua=0`** com lâmina de **1 a 5** blocos.
A regra, escrita antes do código e hoje em `river_water_top`
([`:965-975`](../../src/world/world_gen.gd#L965-L975)):

- **cama** `_thal = mini(base - corte)` e **superfície** `_wtop = mini(base - 1)` — um bloco abaixo do
  chão natural das margens, que é o que faz o rio ter barranca em vez de transbordar para o lado;
- **duas mínimas correntes independentes**, porque na soleira a `base` **sobe** rio abaixo: uma só faria a
  lâmina acompanhar o leito e subir a encosta. A testemunha são as duas tabelas no mesmo ponto, lado a
  lado ([`carve26_probe_min.log`](../evidence/agua-viva-26/carve26_probe_min.log) ×
  [`largo26_probe_min.log`](../evidence/agua-viva-26/largo26_probe_min.log)): nascente `(34,99)` com
  `base=54 thal=52 wtop=53` (lâmina de **1** bloco), boca `(71,44)` com `base=27 thal=21 wtop=26`
  (lâmina de **5**) — os dois números idênticos das duas eras — e a célula do palco de reações, que o
  alargamento **moveu**: era `(8,91)` com `base=49 thal=46 wtop=48`, hoje é `(8,96)` com
  `base=49 thal=47 wtop=48 flow=0.526` (`corte=2`). Leito 47 e espelho 48 são os dois números que a
  checagem do colisor imprime em [`largo26_reacoes.log`](../evidence/agua-viva-26/largo26_reacoes.log)
  linha 334 (`apoio=lamina pes=(8.343994, 48.71807, 96.69629) em_agua=true bloco_de_baixo=5`) contra os
  [`sim26_reacoes.log`](../evidence/agua-viva-26/sim26_reacoes.log) da era estreita, mesma linha 334,
  `pes=(8.70375, 48.72648, 91.90476) bloco_de_baixo=8`. O bloco de baixo mudou de id com a célula, e a
  mudança é lida, não presumida: o leito de `(8,96)` a 47 cai no ramo `_temp < -0.35` de `biome_of`
  ([`world_gen.gd:981-987`](../../src/world/world_gen.gd#L981-L987)) e vira `SNOW` em vez do `WATER` que a
  coluna anterior tinha embaixo do corpo — `apoio=lamina` é a mesma grandeza dos dois lados, que é o que a
  checagem decide;
- fora do canal, `_wtop = -1` e a coluna cai no `max(..., SEA_LEVEL)` de sempre, isto é, **a linha atual
  não muda de letra** — pago pelo censo `colunas_com_agua=2487 no_canal=443 fora_do_canal=2044
  celulas_de_canal_sem_agua=0` com **2044 = as 2044 da base**
  ([`largo26_probe_river.log`](../evidence/agua-viva-26/largo26_probe_river.log) ×
  [`base26_26c7f33_probe.log`](../evidence/agua-viva-26/base26_26c7f33_probe.log): `colunas_com_agua=2044`,
  o lago natural puro); a era estreita dava `2293 / 249 / 2044` e o `fora_do_canal` é o único dos três que
  não se move nem com o raio de banco;
- na junção, `_wtop` nunca desce abaixo de `SEA_LEVEL`: perto da foz o rio já está abaixo do mar e a foz
  vira estuário do jeito que o `SEA_LEVEL` já faz hoje — a lamina medida no traçado é de
  **1 a 5** blocos, sem célula de canal seca;
- a coluna do leito e das barrancas usa `surface_block`/`biome_of` com a altura **cortada**, o que alarga
  o `WETLAND` ao longo do canal e põe areia na margem — lido no leito do traçado: **areia=186, capim=22,
  outro=235** das **443** células do canal alargado (era estreita: **areia=139, capim=0, outro=110** das
  249). As 235 "outras" são o trecho alto (rocha/neve acima de 52), e é por isso que o censo da suíte move
  **+16 de areia, −15 de capim** na grade amostrada (§1, §7). O `capim=0` da era estreita virou `capim=22`
  com o banco: as duas linhas são a mesma regra lida em conjuntos diferentes, e o número que a suíte
  confere é o de hoje.

### 3.4 Cor por tipo sem bloco novo: `COLOR.a` da água vira correnteza

**Decisão.** `BlockDefs.Block.WATER` continua sendo o único bloco de água; o `Draw.LIQUID` continua um
grupo de malha; e o tipo passa a viajar no canal morto do §2.4:

```
COLOR.a de água = clamp(log(_accum / RIVER_MIN_ACCUM) * RIVER_FLOW_GAIN, 0, 1)   # 0 no lago, →1 no rio
```

lido do mesher pela projeção (`gen` já mora na classe: [`voxel_world.gd:63`](../../src/world/voxel_world.gd#L63)
segura `gen: WorldGen`, e `generate()` chama `gen.setup(p_seed)` em
[`voxel_world.gd:639`](../../src/world/voxel_world.gd#L639)) — então o mesher sabe o tipo da coluna sem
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

Ordem na `_sim_tick`: `block_updates.flush(clock.tick)` ([`main.gd:362`](../../src/main.gd#L362)) →
**`water_sim.step(dt)`** → `block_spawner.step(dt)` ([`:372`](../../src/main.gd#L372)). O escoamento roda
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
([`main.gd:1345-1355`](../../src/main.gd#L1345-L1355)) rodava a fila da areia até `queued == 0`; a água em
trânsito tinha de esvair na mesma janela, senão o save grava um estado que o jogo ainda estava mudando —
a mesma promessa de `no_disco=6 fantasma_no_disco=0` da perna 17. A condição saiu duplicada e virou
`_settled()` ([`:1360-1365`](../../src/main.gd#L1360-L1365)), que pergunta as três filas — areia, grãos em
voo e `water_sim.stats()["queued"]` — e `diagnostics()` publica o par (`passos`, `escritas`, `fila`).

### 3.7 Textura de rio no atlas

Quatro tiles novos (`23…26`) pintados **depois** de `_bench` ([`voxel_atlas.gd:29`](../../src/world/voxel_atlas.gd#L29)),
para não tocar a sequência do RNG dos 14 pintores existentes (§2.5). A borda do tile é pintada com a cor
própria replicada, porque o `generate_mipmaps(false)` de
[`voxel_atlas.gd:36`](../../src/world/voxel_atlas.gd#L36) — a linha da base lida; na árvore mergida ela é
[` :43`](../../src/world/voxel_atlas.gd#L43), empurrada pelos quatro pintores que esta própria seção pede —
não conhece a borda: é o conserto local do **#68** dentro do que esta perna paga. **Nenhum id de bloco muda**:
`tile_for` recebe a **banda** por parâmetro de chamada no mesher (a declaração com default `-1` para todo
chamador que não é rio está em [`block_defs.gd:209`](../../src/world/block_defs.gd#L209), os chamadores logo
abaixo) e a banda vem de leitura de tabela em
`WorldGen.river_band(x, z) -> int`, `(-1)` fora do canal.

**Os dois ponteiros acima são de árvore, e um nunca foi da base declarada.** `_bench` continua na linha
[`voxel_atlas.gd:29`](../../src/world/voxel_atlas.gd#L29) da mergida, mas deixou de ser o último pintor: os
quatro `_river` entram depois dele, em [` :33-36`](../../src/world/voxel_atlas.gd#L33-L36), e o comentário de
[` :30-32`](../../src/world/voxel_atlas.gd#L30-L32) nomeia este **#68** como o motivo de irem ao fim e não ao
meio. E a `voxel_world.gd:442` do `tile_for` é linha de `4d1d731` — a `main` desta leitura, **não** da base
`36e842c`, onde a `:442` é `_axis_sign`. Na mergida, o chamador que passa a banda está em
[`voxel_world.gd:986`](../../src/world/voxel_world.gd#L986) e os dois que não passam em
[` :1001`](../../src/world/voxel_world.gd#L1001) e [` :1721`](../../src/world/voxel_world.gd#L1721); a razão de a
banda entrar por parâmetro e não dentro de `tile_for(b, face)` está escrita no próprio mesher, em
[` :981-984`](../../src/world/voxel_world.gd#L981-L984). É a face do **#28** que nenhuma régua desta casa vê: os
números seguem dentro do arquivo e não-brancos nos dois casos.

**A `verify_plan_ids.py` só vê `river_band` escrito como token puro, e a página usou as duas formas.**
Citada como `WorldGen.river_band(x, z) -> int` — a forma desta seção — os pontos, os parênteses e a seta
tiram o nome do padrão da régua, que casa um identificador inteiro entre backticks, e a peça inexistente não
entra na lista de ausentes. Escrita como token, entra: [`regua26b_ids.log`](../evidence/agua-viva-26/regua26b_ids.log)
desta passada dá **170** identificadores com **21** ausentes contra os **166 · 20** arquivados na ponta de
`docs/` (§8), e o ausente a mais é ele. A contagem de tokens é do parágrafo, não do código: esta frase escreve
o nome entre backticks e por isso se conta, a mesma pena da linha que lista ausências e conta a si mesma. É o
**#28** pelo lado do identificador, com a consequência de sempre: os números descrevem o que a regex vê, não
o que a página cita. A peça era inexistente na árvore daquela régua (`grep -rn river_band src` devolvia vazio
nesta árvore) e ela era do item 4 — que a escreve: [`world_gen.gd:951-963`](../../src/world/world_gen.gd#L951-L963).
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
| Roda por frame, por tick ou às vezes? | A projeção: **uma vez** por `setup`. Medido (`setup_ms` da mesma sonda, duas amostras de cada lado, na era do banco): **0,0 / 0,0 → 43,7 … 46,8 ms** para construir `_base`/`_disc` + o *burn-in* + a acumulação + o tronco + o `_widen_channel`; depois disso `surface_height` não pergunta ruído nenhum fora do canal e a varredura de relevo **não ficou mais cara**: `relief_sweep_ms` **17,8 / 18,0** na base contra **17,9 / 17,9 / 18,1 / 18,5** nesta árvore, com **`soma_altura=655952` idêntica** nos seis arquivos — a testemunha de que o relevo natural não se moveu, só o corte dentro do traçado ([`base26_26c7f33_probe.log`](../evidence/agua-viva-26/base26_26c7f33_probe.log) / [`_b`](../evidence/agua-viva-26/base26_26c7f33_probe_b.log) × [`largo26_probe_river.log`](../evidence/agua-viva-26/largo26_probe_river.log) / [`_b`](../evidence/agua-viva-26/largo26_probe_river_b.log) × [`largo26_probe_tronco.log`](../evidence/agua-viva-26/largo26_probe_tronco.log) / [`_b`](../evidence/agua-viva-26/largo26_probe_tronco_b.log)). O escoamento: **por tick** (20 Hz), com teto próprio `FLOW_PER_TICK` e fila `FLOW_QUEUED` — ainda não existe. A malha do que ele escreveu: **por frame**, e o teto de 8 000 µs da perna 24 **não morava nesta árvore** — na de `53d55e1` o gate lia `MESH_FRAME_BUDGET_US=-1`; desde o merge `4168a99` ele lê **8000** com `mesh_frame_worst()` na classe ([`voxel_world.gd:55`](../../src/world/voxel_world.gd#L55)), e é contra ele que o escoamento passa a ser drenado (§7.2). O dreno em itens (`MESH_BUDGET = 2` em [`main.gd:28`](../../src/main.gd#L28)) continua coexistindo com o de tempo. |
| Quantas entidades alcança? | 16 384 colunas no mapa. O canal **medido**: **443** células — **249** de leito mais **194** de banco ([`largo26_probe_tronco.log`](../evidence/agua-viva-26/largo26_probe_tronco.log), `celulas=443`, `leito=249 banco=194`), com `colunas_ja_alagadas=2195` e **876** células com bacia `>= RIVER_MIN_ACCUM` (=120). A frase desta linha dizia "**721** células acima de `RIVER_HEAD_ACCUM`" e estava errada nos dois pontos, ambos corrigidos com a sonda na mão: o contador imprime `celulas_com_bacia_acima_do_minimo`, isto é, contra `RIVER_MIN_ACCUM`, e não contra `RIVER_HEAD_ACCUM` (=14, [`world_gen.gd:66`](../../src/world/world_gen.gd#L66)); e **721** era a leitura da era estreita ([`carve26_probe_river.log`](../evidence/agua-viva-26/carve26_probe_river.log)), os **155** que faltam para 876 são as células de banco que herdam o `_accum` do tronco que as reclamou ([`world_gen.gd:882`](../../src/world/world_gen.gd#L882)) — herança deliberada, registrada no comentário da função, porque `flow_at` e `river_band` precisam responder "rio" na largura inteira. O "alvo de 400–1 200" que esta página punha antes do código **se cumpre no canal medido (443)**, não na rede: o burn-in com `RIVER_MIN_ACCUM=120` e o disco do #69 fecham em **um** tronco de `nascente=34,99` a `boca=71,44`, `componentes=1`, `saltos=0`, `accum_max=6170`. Isso é um rio de 443 células num vale de 128×128, não dois mil; se o dono quiser mais rio, a alavanca é `RIVER_MIN_ACCUM`, e ela é constante nomeada com esse fim ([`world_gen.gd:64`](../../src/world/world_gen.gd#L64)). |
| Aloco no caminho quente? | Seis `PackedInt32Array` de 16 384 = **384 KiB** + `_disc` (`PackedByteArray`) **16 KiB** + `_river` com as 249 células ≈ 1 KiB, alocados **uma vez** em `setup` ([`:370-380`](../../src/world/world_gen.gd#L370-L380)) e **nenhuma** alocação por consulta — os quatro números "a mais" sobre os três previstos da pauta (`_thal`, `_wtop`, `_encosta`, `_disc`) vêm de o corte precisar de duas monotonicidades (§3.3), do banco precisar de encosta seca em array próprio porque `_thal` responde "rio" e uma célula seca respondendo "rio" encheria de água um chão acima do espelho — quem lê `_encosta` é só `surface_height` ([:264-268](../../src/world/world_gen.gd#L264-L268)) — e do disco precisar de byte próprio (#69). A sexta tabela não existia quando esta linha foi escrita: ela chega com a perna 29, é o que move o total de **320** para **384 KiB**, e o comentário do gerador já carrega o número (**seis**, [`:245-246`](../../src/world/world_gen.gd#L245-L246)); o resize dela está no intervalo citado logo acima, em `:377-378`. A fila de baldes é `Array` de 65 baldes, viva só durante `_burn_in`. O `Dictionary` da fila do sim será o análogo do `_pending` da perna 17 ([`block_update_queue.gd:20`](../../src/world/block_update_queue.gd#L20)), limitado por `FLOW_QUEUED`. Débito da casa mantido: alocação do caminho quente continua sem colheita (AGENTS, "Alocação no caminho quente existe e não é medida"). |
| Como sei que ficou melhor? | **A pergunta do dono não é de orçamento**: é "parece um rio de verdade?", e quem responde é a sonda com janela do §5.2 (distância RGB entre rio e lago no mesmo enquadramento, com o chão pareado da própria janela). O resto desta linha é o custo. **Boot do produto** (`tests/af_bakeoff.gd`, `gen_ms` = `setup_world` + `generate`, censo **12** dos dois lados, árvore pareada com a perna 24 dentro): base `7d44230` **974,169 (C) / 986,693 (A)** → rio **1 035,255 (A) / 1 038,239 (C)**, ou **+48,6 (A) / +64,1 (C) ms** por braço — abaixo dos **+120 ms** que reabriam o braço rejeitado do §3.2, e o par é par: os dois braços corridos dos dois lados. (A primeira versão desta linha publicava **+51,5 ms** para o braço C; era `1 038,239 − 986,693`, isto é, o C do rio contra a **A** da base, pareado por posição na frase e não por braço. Os operandos ficam escritos aqui porque é assim que o número se confere: `base26_7d44230_bakeoff_A.log:34` e `_C.log:34`.) Na era anterior ao merge, censo **11**, era **968,078 → 1 004,850 (C) / 1 026,417 (A)** com só o braço A da base corrido — faixa, não par, e por isso a régua de cima é a que vale. **Composta do dossiê 07** em `mean_build_us`: A **8 349,93 → 9 323,82** e C **8 467,87 → 10 407,72 ms** — os dois braços **acima da base** e **abaixo** do teto herdado da 24 (`11 313,03`), com a folga mínima do lote de **905,31 ms** no braço C. O clone limpo do tip (`0d162fd`, mesmo `src` de `d8f9af9`, duas horas e três pastas depois) fecha a mesma régua em **9 143,16 (A) / 9 608,11 (C)** — **−180,66 / −799,61 ms** contra o verde da worktree, árvore parada — então nenhum dos quatro é "o número da era larga", e a mesa completa está no §7.4. O que esta linha **não** afirma mais: a frase antiga punha o alargamento como o autor de **+806 / +1 940 ms** contra a era `rerome`, e os operandos atravessam o commit do escoamento (`e7e48e6`) — o passo que se vê na régua é do escoamento, não da largura, e a largura devolve uma faixa que **se sobrepõe** à da era estreita (`A 9 097,42–9 323,82` e `C 9 665,57–10 407,72` no lote largo contra `A 10 035,11–10 063,18` e `C 9 874,50–10 465,89` em `sim26`/`pin26`). A mesa completa, braço a braço e era a era, está no §7.4, com a dispersão de **226 / 742 ms** medida dentro da **mesma** árvore — que é o tamanho do erro que esta linha tinha. A testemunha de que a régua não é decorativa está arquivada: o braço sem par do mesmo palco devolve `FALHA ... composta=11368.00` acima do teto ([`feat26_pareo_A_feat_sempar.log`](../evidence/agua-viva-26/feat26_pareo_A_feat_sempar.log)). Não comparável com o `9 942,32` da ponta 24, que é a mesma régua lida na definição antiga (**#62**, §7.4). **Geometria**: `triangles_boot` **214 448 → 220 910** (+6 462) e `triangles_lote` **214 484 → 220 946**, os mesmos nos dois braços, com `corpo` **`619e891c…` → `b26e09dd…`** igual entre A e C. **Água**: colunas alagadas **2 044 → 2 487** = `no_canal=443` + `fora_do_canal=2044` (a base intocada, célula por célula). Headless: **16 checagens / 0 falhas / 9/9 testes** no gate da perna ([`largo26_gate.log`](../evidence/agua-viva-26/largo26_gate.log)) e **278 checagens / 2 falhas** na suíte, as duas do **furo #38** (`portao aberto volta a pedir` e `recusa da fila nomeia o motivo`, ambas `motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore`) e nenhuma desta perna ([`largo26_suite.log`](../evidence/agua-viva-26/largo26_suite.log) linhas 303 e 306). |

## 5. Gate

### 5.1 Headless — runner próprio, `tests/water_world_test.gd`

Runner novo, no precedente da perna 17 (`tests/block_physics_test.gd`), com o seu `EXPECTED_CHECKS`
e **sem tocar** nos censo de `tests/aether_reactions_test.gd` (que a perna 24 e a 22 Fase 4 estão
escrevendo agora — colisão de arquivo, item 6 de "Branches"). As **oito** checagens nomeadas abaixo, cada
uma no seu `TESTS`, mais um `_test_setup` que confere o contrato de nomes antes de qualquer chamada e um
fechamento de três: **16** checagens no censo **da árvore desta perna** (`EXPECTED_CHECKS = 5 + 8 + 3`,
[`water_world_test.gd:94`](../../tests/water_world_test.gd#L94)), todas nascendo vermelhas. O mesmo
[`:94`](../../tests/water_world_test.gd#L94) é **36** na árvore do pouso da 29 — a emenda está logo abaixo
da lista, e nenhuma linha dela é desta página:

1. `rio_e_canal_continuo` — o conjunto de canal forma **um** caminho 4-vizinho de uma nascente a uma foz;
   imprime `nascente=x,z foz=x,z celulas=N saltos=0`.
2. `leito_nunca_sobe` — `thalweg[_down[c]] <= thalweg[c]` em toda célula de canal;
   imprime `violacoes=0 passos=M`.
3. `rio_nao_e_cuba` — as cubas de `_basin` continuam alagadas **e** o canal chega ao mar: distingue lago
   de rio na saída, não no nome. Imprime `cubas=N canais_com_foz=M`.
4. `cor_tem_portador` — malha um chunk com canal e lê o `COLOR.a` do grupo de água: `>0` na célula de
   rio, `==0` no lago, **igual nos quatro cantos** do quad de topo; imprime as amostras. Esta é a que
   paga o **#67**. A unidade da amostra é o **grupo de face** (4 vértices contíguos por face em
   [`voxel_world.gd:1598`](../../src/world/voxel_world.gd#L1598)), não o filtro de posição no plano — ver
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

**Emenda do pouso da 29 — o censo deste runner é 36, e nenhuma linha desta página o moveu.** A mesma
[`tests/water_world_test.gd:94`](../../tests/water_world_test.gd#L94) é hoje
`const EXPECTED_CHECKS: int = 36`, com o comentário da linha de cima declarando a soma
(**5** abertura + **28** gate + **3** fechamento,
[`:93`](../../tests/water_world_test.gd#L93)). O delta é todo da perna da lâmina: as **oito** checagens
nomeadas acima continuam sendo as oito primeiras do `TESTS`
([`:64`](../../tests/water_world_test.gd#L64)–[`:71`](../../tests/water_world_test.gd#L71)) e a 29 acrescentou
**20** depois delas ([`:72`](../../tests/water_world_test.gd#L72)–[`:91`](../../tests/water_world_test.gd#L91):
nivelamento no tanque, controle de renorma, vaso comunicante, portador do nível, superfície que move
vértice, correnteza medida, orçamento do nivelamento, fonte e sorvedouro, campo e projeção, boca mais
larga, lâmina sem parede interna, canto com partilha, normal pelo declive, perfil do canal, puxe da
correnteza, queda que mexe o FX, cascata, aeração sem fantasma, aeração no material, aeração sem re-envio)
sem reescrever uma linha das oito desta página. Consequência de leitura, e é a razão de o número antigo
continuar publicado: `OK censo de checagens 16/16` nos logs arquivados abaixo (o vermelho `7693eb1`, o
re-rome `4168a99`, o verde do pouso `6f63a18`) é a régua **daquele** `tests/`, e o mesmo comando na árvore
da 29 devolve `36 checagens 0 falhas 29/29 testes concluidos 40,458 s` — exit 0, com o par de STAMP em
`HEAD=a9d6c62` e os 13 md5 iguais antes e depois
([`p29_agua.log`](../evidence/agua-realista-29/p29_agua.log),
[`p29_stamp_agua_antes.log`](../evidence/agua-realista-29/p29_stamp_agua_antes.log) /
[`_depois`](../evidence/agua-realista-29/p29_stamp_agua_depois.log)).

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
na árvore **depois** do merge `4168a99`, com o rodapé

```
16 checagens 6 falhas 4/9 testes concluidos 10.092 s
```

A corrida gêmea na árvore **antes** do merge está arquivada em
[`rerome26_gate_pre_merge.log`](../evidence/agua-viva-26/rerome26_gate_pre_merge.log): mesmo runner, mesmo
seed, saída 21:53:47 contra as 22:18:44 do re-rome, e o rodapé

```
16 checagens 6 falhas 4/9 testes concluidos 10.074 s
```

ou seja, **o mesmo veredito com 18 ms de diferença** — as mesmas três verdes, os mesmos cinco vermelhos de
gate mais a linha agregada. O que muda entre os dois arquivos é a **letra da sentinela**, não a contagem:
`MESH_FRAME_BUDGET_US=-1 mesh_frame_worst=NAO` antes do merge contra `=8000 mesh_frame_worst=sim` depois.

com `OK censo de checagens 16/16`, `SCRIPT ERROR` **0** e exit 1 nos dois. As **três** do rio saem verdes:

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
6 índices por face** — o laço `for k in 4` em [`voxel_world.gd:1611`](../../src/world/voxel_world.gd#L1611) e
os seis `idx.append` em
[:1699-1704](../../src/world/voxel_world.gd#L1699-L1704) — e o surface de água é indexado como os outros dois. O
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

**O gate fecha verde com a fila de água, e fecha de novo depois do alargamento.** A primeira vez está em
[`sim26_gate_agua_commit.log`](../evidence/agua-viva-26/sim26_gate_agua_commit.log) — a árvore **commitada**
de `e7e48e6`, porque é o número que o próprio commit carrega: `16 checagens 0 falhas 9/9 testes concluidos
28,200 s`, exit **0**, `OK censo de checagens 16/16`, `SCRIPT ERROR` **0**, corrida 01:15:32 → 01:16:01 com a
máquina livre. O par gêmeo imediatamente antes do commit, na mesma árvore de trabalho, é
[`sim26_gate_agua.log`](../evidence/agua-viva-26/sim26_gate_agua.log) (`23,023 s`, 01:08:25) e o re-rome do
renumêro de comentários `3dc1d55` é [`sim26_gate_pos_renumero.log`](../evidence/agua-viva-26/sim26_gate_pos_renumero.log)
(`24,151 s`, 01:49:36). A terceira corrida verde é a da árvore do §3.2 com o banco de duas anéis, em
[`largo26_gate.log`](../evidence/agua-viva-26/largo26_gate.log): `16 checagens 0 falhas 9/9 testes
concluidos 19,959 s`, exit **0**, 02:59:27 → 02:59:48, censo `16/16` e zero `SCRIPT ERROR`. As
oito linhas verdes da árvore larga:

```
OK rio_e_canal_continuo nascente=34,99 foz=71,44 celulas=443 leito=249 saltos=0 alcancadas=249 componentes=1 thalweg_nascente=52 thalweg_foz=21 mar=true sem_fim=false celulas_sem_mar=0 lacos=0 saltos_banco=0
OK leito_nunca_sobe violacoes=0 passos=442 celulas=443 jusante_fora=1
OK rio_nao_e_cuba cubas=2044 canais_com_foz=1 cubas_com_agua=2044 celulas_de_canal=443
OK cor_tem_portador a_rio=0.176 a_lago=0.000 esp_quad=0.000 vertices_no_quad=4 grupos=4 flow_at=0.180 distintos_rio=1 distintos_lago=1 rio=34,99 wy=53 lago=71,50 wy=26 lago_n=4 lago_grupos=105 lago_sem_tinta=420 lago_y=26.88..26.88 lago_vertices=420
OK agua_entra_na_cava passos=2 fundo=true topo=false fonte=40 events_no_harness=4 fila_final=0 quiet=true cava=[(5, 41, 55), (5, 40, 55)]
OK agua_nao_sobe acima_da_fonte=0 molhadas=1 fonte=40 cava=[(5, 41, 55), (5, 40, 55)]
OK escoamento_paga_o_orcamento worst_frame_ms=9.83 teto_dreno_ms=14.14 budget=8.00 nivel=3.45 scan=1.97 commit=0.72 janela_hitch=33.30 | escritas_pico=2 teto_escritas=24 passos=2 frames_de_malha=12 chunks_malhados=5 quiet=true
OK quiesce_esgota_a_agua passos=2 fila=0 gatilho=1 ticks=0 agua_viva=1 agua_no_disco=1 agua_pos_load=1 quiet=true slot_ok=true cava=[(5, 41, 55), (5, 40, 55)]
```

Duas leituras dessa mesa, e a segunda é a que a página devia antes de dizer "verde":

- **as três do relevo ficaram mais fortes, não mais fracas.** O mesmo `nascente=34,99 foz=71,44` e os mesmos
  `alcancadas=249 componentes=1` agora valem sobre **443** células (`celulas=443 leito=249`), a caminhada de
  `leito_nunca_sobe` passou de `passos=248` para **442** violando **0**, e a checagem 1 ganhou três
  testemunhas que a era estreita não tinha: `celulas_sem_mar=0` (toda célula de canal chega ao mar pelo
  canal), `lacos=0` e `saltos_banco=0` (o banco não aponta para fora do traçado). O `jusante_fora=1` é a
  boca — uma célula sem jusante é o rio terminando no mar, não um defeito;
- **quatro números se moveram entre as duas corridas verdes, e nenhum é do simulador.** `fonte` saiu de
  **48** para **40** e a `cava` de `(6, 49, 85)` para `(5, 41, 55)`: o andaime escolhe o ponto de lavra
  sobre o canal, então quando o §3.2 mudou o canal, mudou o lugar da cava. `gatilho` caiu de **2** para
  **1** pela mesma razão (a coluna amostrada tem outra profundidade de lâmina). Nada em
  `water_sim.gd` foi tocado entre as duas árvores (`git log --oneline e7e48e6..d8f9af9 --
  src/world/water_sim.gd` devolve **vazio**; o único `src/` do meio é `world_gen.gd`, **+93/−4**), e é por
  isso que a comparação publicada é **veredito contra veredito** (`16/0/9-9` nos dois), não `28,200 s`
  contra `19,959 s` — as duas janelas são diferentes e a régua desta máquina não atravessa janelas (emenda
  de 2026-11-25 no AGENTS).

#### 5.1.1 O contrato de nomes que o runner exige

O vermelho é **por nome**, não por `call`: a perna 17 mediu que chamar um método ausente imprime
`SCRIPT ERROR` e **aborta o passo**, e passo abortado perde checagem em silêncio (mandato 1). Então o
runner procura cada peça por `has_method`, `get_script_constant_map()` e `ResourceLoader.exists()`, e quem
implementar com outro nome recebe a linha `FALHA` com a ausência escrita, não um stack. A lista é a
assinatura do contrato — os mesmos nomes que as tabelas do §3 usam:

| Peça | Nome exigido | Onde o runner olha |
| --- | --- | --- |
| Projeção do rio | `river_columns() -> Array[Vector2i]`, `thalweg_columns() -> Array[Vector2i]`, `is_river(x, z)`, `thalweg_at(x, z) -> int`, `downstream_of(x, z) -> Vector2i` (`(-1,-1)` = sem jusante), `flow_at(x, z) -> float` | `WorldGen` (`GEN_METHODS` com **6** nomes, checagens 1–3 e 4) |
| O simulador | o arquivo `res://src/world/water_sim.gd` existe, `extends RefCounted`, com `setup(world)`, `step(dt) -> int`, `stats() -> Dictionary` | `SIM_PATH` + `SIM_METHODS` (checagens 5–8) |
| Os tetos | `FLOW_PER_TICK`, `FLOW_QUEUED`, `WATER_MIN_DEPTH` como constantes do script | `SIM_CONSTS` via `get_script_constant_map()` (checagens 5 e 7) |
| A testemunha no F3 | a chave `water_flow` dentro de `diagnostics()`, com `queued`, `writes_last_tick`, `writes_total`, `flow_per_tick`, `worst_writes` | `DIAG_KEY` (checagens 7 e 8) |
| O orçamento herdado | `MESH_FRAME_BUDGET_US` e `mesh_frame_worst()` com `budget_us/level_us/scan_us/commit_us/frame_us` | lidos **por nome** da classe do loop — na base escrita da branch davam `-1`/`NAO` porque a 24 ainda não tinha pousado aqui; desde `4168a99` devolvem **8000**/`sim` (checagem 7, §7.2) |

`EXPECTED_CHECKS = 16`: **5** de abertura (argumento limpo, `main.tscn` instanciada, os três andaimes
vivos) + **8** do gate + **3** de fechamento (limpeza dos nós do runner, todos os testes devolvendo
`true`, o censo). Checagem nova move este número na mesma linha. **Moveu**: a linha
[`tests/water_world_test.gd:94`](../../tests/water_world_test.gd#L94) é **36** na árvore do pouso da 29,
e as vinte a mais são do gate dela, não deste contrato — ver a emenda acima, §5.1. A tabela de nomes acima
continua a mesma: as **8** checagens que ela descreve seguem sendo as oito primeiras do `TESTS`.

As sentinelas `gen=5/5` e `gen=0/5` citadas no §5.1 são **literais de corrida**, não o contrato de hoje:
o denominador sai de `GEN_METHODS.size()` ([`water_world_test.gd:394`](../../tests/water_world_test.gd#L394))
e a lista tinha **5** nomes até `d8f9af9` acrescentar `thalweg_columns()` — que é exatamente a peça sem a
qual a checagem 1 não pode exigir continuidade depois do banco: `river_columns()` virou uma **faixa**, e
"o canal é um caminho" é uma asserção sobre o **fio d'água**. Que os seis existem hoje é testemunhado pela
própria corrida verde — o campo `leito=249` da linha `OK rio_e_canal_continuo` só sai de
`thalweg_columns()` — e não por uma sentinela de ausência, que a árvore larga não imprime.

### 5.2 Sonda em janela — o único instrumento que pode dizer "parece rio"

A reclamação do dono é de **aspeto**, e um número de headless não responde aspeto: nenhuma corrida da
suíte exercita o `RenderingDevice`, portanto nenhuma delas compila o shader da água. A sonda roda com
janela, GPU real (`Vulkan 1.4.359 - Forward+ - Using Device #0: AMD Radeon RX 9060 XT` nos três logs), e a
caixa de medida é **96 × 96 px ao centro do enquadramento** (`HALF := 48`, `FRACAO_MIN := 0.45` de
vizinhança `7 × 7` do que o sítio afirma ser). Seis caixas por corrida: `rio`, `lago`, `lago2` e três
re-medidas do mesmo lugar — `rio_abl`, `lago_abl`, `rio_verm`. O código da sonda vive em `.tools/`
(gitignored, como manda o §5.2) e está **arquivado** nesta pasta como
[`rio26_sonda.gd.txt`](../evidence/agua-viva-26/rio26_sonda.gd.txt); os cinco PNGs arquivados são os
quadros `t1` da corrida `l`, com o nome carregando a coluna medida (`-3128` = `(3,56)`, `-106548` =
`(104,52)`).

**A régua não é a que esta seção escrevia, e isso é resultado, não troca de critério.** O texto antigo
pedia "deslocamento de **matiz**". A quarta corrida devolveu `matiz rio_vs_lago=0,00907` contra chão
`0,00213` — razão **4,26** e ainda assim abaixo do limiar absoluto — **na mesma corrida** em que as caixas
dizem `rio s=0,5850 v=0,3469` contra `lago s=0,3231 v=0,7537`. O portador da 26 distingue rio de lago
**escurecendo e saturando**, quase sem girar matiz: o `river_color` escolhido é um petróleo da mesma
família do azul-esverdeado do lago. A régua passou a ser a **distância RGB** entre as médias da caixa — a
grandeza do que a reclamação aponta — e o matiz continua impresso como testemunha do motivo pelo qual a
página pedia matiz: `matiz_rio_lago` **0,00961** (`k`) e **0,00946** (`l`), estáveis os dois e inúteis os
dois.

**Verde exige três asserções e um chão medido**, e nenhuma das três se compra com geometria. As duas
corridas são [`sonda26_k_rio.log`](../evidence/agua-viva-26/sonda26_k_rio.log) (`k`, `pid=31276`,
02:53:25 → 02:53:48, exit **0**) e [`sonda26_l_rio.log`](../evidence/agua-viva-26/sonda26_l_rio.log)
(`l`, `pid=31320`, 02:56:37 → 02:57:02, exit **0**). Cada asserção vale `≥ PISO_RGB` (**0,05**) **e**
`> 3 × chão_pareado`; com o chão medido abaixo, a cláusula que decide é o piso absoluto, não a razão:

| Asserção | O que exige | `k` 02:53:25 | `l` 02:56:37 | Δ |
| --- | --- | --- | --- | --- |
| (a) `rio_tem_cor` | o rio está a mais de três choes do lago **e** acima do piso | `cor_rio_lago=0.43359` | **0.43551** | 0,00192 |
| (b) `cor_portador` | zerar `river_gain`, `river_foam` e `current_gain` no **mesmo mirante da mesma coluna** mexe a caixa | `cor_portador=0.11228` | **0.10922** | 0,00306 |
| (c) `cor_verm` | pintar o portador de vermelho puro mexe a mesma caixa na mesma ordem | `cor_verm=0.27877` | **0.27591** | 0,00286 |
| chão | `drgb(lago, lago_abl)` — o mesmo gesto em coluna onde `COLOR.a = 0` por aritmética | `0.00157` | **0.00176** | 0,00019 |

As duas corridas reproduzem **as quatro grandezas dentro de ±0,003** e escolhem os mesmos sítios — os
cinco blocos `idx`/`coluna`/`lamina` de `k` são byte a byte os de `l` (`rio (3,56) lamina=5`, `lago (104,52)
lamina=12`), porque a lista é ordenada com desempate por índice de célula. `SHADER ERROR` **0** nas duas,
`SONDA ok` nas duas, exit **0** nas duas. O que **não** reproduz é a fração de movimento: `move_rio`
**0,3194** contra **0,3832** — e isso é a não-determinismo da simulação ao vivo registrada no mandato 3,
não defeito do instrumento, pelo qual a grandeza publicada não é essa.

Duas réguas caíram antes de chegar aqui, cada uma com o número que a derrubou:

- **(b) já foi outra frase.** A régua era a fração da distância rio↔lago que **sobrevive** à ablação
  (`rio_abl_vs_lago / rio_vs_lago`) e a corrida `i` devolveu **1,168** — maior que um. Não é portador morto
  nem caixa contaminada: é a asserção pedindo o impossível. Boa parte da separação vem dos **tiles do
  atlas** (`BlockDefs.tile_for(b, FACE_TILE[f], gen.river_band(gx, gz))` — faixa do rio **23…26** contra o
  tile **9** do lago, gravado no vértice pela malharia) e **nenhum uniform de runtime alcança o atlas**. A
  grandeza que o portador sozinho responde é a diferença **pareada do mesmo sítio**, que valeu **0,12522**
  na corrida `i` e **0,11228 / 0,10922** nas duas de cima. O piso é o mesmo de (a): um número novo
  inventado aqui seria comprar verde com a régua, não com a árvore;
- **o chão também passou a ser pareado.** Ele era medido num **segundo lago**, e dois lagos de lâmina 12 e
  9 deram `chao_espacial=0,0434` — um terço do trabalho inteiro do portador — porque absorção é cor, não
  ruído. Com a lâmina conferida (`LAMINA_FOLGA := 2`), a corrida `j` mostrou que a lista de lagos
  compatíveis tem **28** colunas e **nenhuma** enquadra dentro da faixa de depressão.

**E é aqui que abre o furo #95, dono perna 26.** Nas duas corridas de cima a sonda ainda imprime
`lago2` e dele deriva `chao_espacial` e `razao_espacial`: `CAND lista=lago2 aceitos=28` e
`MATIZ sitio=lago2 enquadramento=0 tentativas_recusadas=3584 recusas={"pe": 2425, "borda": 848, "angulo":
311}`, idêntico nas duas. O veredito sai com `chao_espacial=-1.00000` e `razao_espacial=-1.00…` — **um
sentinela, não uma medida** — e `k`, escrita antes do sentinela negativo, imprimia `0.00000` no mesmo
campo, que é o **pior** valor possível para uma razão de ruído: a régua leria "os dois lagos são
indistinguíveis" onde o que houve foi "nenhum dos dois foi enquadrado". As asserções (a)–(c) **não** usam
esse chão (usam o pareado), a linha `lago2=0` no veredito existe justamente para a ausência não virar
verde silencioso, e a página publica o campo como o que ele é: **não medido**. O #95 fecha quando a sonda
ou larga o segundo lago, ou alarga a faixa de depressão dele com o motivo escrito — e nada disso é
código de `src/`.

**O braço de controle é na base, com as MESMAS colunas fixadas por argumento**, e ele não mede nada:
[`base26b_sonda_pino.log`](../evidence/agua-viva-26/base26b_sonda_pino.log)
(`--rio=3,56 --lago=104,52`, 03:23:23 → 03:23:36, `pid=26236`, exit **0**) devolve
`SONDA ... gen_version=4 tem_river_columns=0`,
`CAND lista=rio forcado aceitos=0 recusados={"sem_agua": 1}` e
`VEREDITO insuficiente=1 sitios_medidos=1 (nenhum numero desta corrida e publicado)`. Na árvore da base, a
coluna que esta perna chama de rio **não é água** — que é exatamente a reclamação de origem, agora com a
unidade dela. A primeira corrida desta sonda deu `rio_tem_cor=1` com o rio **sem enquadramento**, porque o
`0,50000` do placeholder de distância virou o número mais alto da mesa; desde então falta sítio é
`insuficiente=1` e nenhum verde sai de lugar não medido.

Dois cuidados com esta linha, ambos de instrumento e ambos escritos antes de alguém confiar no prefixo do
nome. **(1)** O arquivo se chama `base26b_*`, mas a própria primeira linha dele imprime
`arvore=C:/tmp/aetherfall-base26/` — o clone que está em **`24462e4`**, não o `base26b` de `7d44230`. Ou
seja: **era A, sem a perna 24 dentro**, e o prefixo afirma a era B. É o **furo #96**, dono esta perna, e o
conserto é renomear o arquivo ou re-correr no clone certo — **nenhum veredito desta página depende disso**,
porque as duas bases foram conferidas por `git show <rev>:src/world/world_gen.gd` e as duas têm
`GEN_VERSION = 4` e `river_columns` **ausente** (contagem **0** nos três pontos: `24462e4`, `26c7f33`,
`7d44230`), então a afirmação "na base o sítio do rio não é água" vale nas duas eras. **(2)** Os outros
logs de base desta mesa têm o prefixo `base26_` com a **revisão no sufixo** (`base26_7d44230_*`,
`base26_26c7f33_*`), e os de `7d44230` imprimem `mean_build_us`/`span_us` e `teto=11313.03` — campos que
só existem depois da 24 —, corridos com `--path .`. A convenção de nome, aqui, não identifica árvore: a
identificação é o **cabeçalho do log** (arquivo + `MED_RUN args`) e os campos que só a era tem.

**O que a ablação devolve e a página não vai endossar:** `rio_abl_vs_lago` (**0,51380** / **0,51406**) é
**maior** que `rio_vs_lago` (0,43359 / 0,43551), ou `fracao_que_sobrou` **1,185 / 1,180**. Lido direito:
desligar o portador **aumenta** a distância entre os dois sítios, porque a separação rio↔lago é crédito
**somado** do relevo cortado, da lâmina, dos tiles do atlas e do portador — e a (b) existe justamente para
não atribuir isso ao `COLOR.a`. O que se publica como resposta ao dono é o par: o sítio do rio tem cor
distinta do lago a **0,436** de RGB contra um chão de instrumento de **0,0018**, e o portador tem valor
próprio de **0,109** no mesmo mirante, **62×** o chão.


## 6. O que NÃO fazer

- **Nenhum id de bloco novo, nenhum canal do Éter novo, nenhuma mudança de formato de save além do
  `GEN_VERSION`**: `9…18` continuam reservados ([`block_defs.gd:5-8`](../../src/world/block_defs.gd#L5-L8)),
  `Channel.COUNT` fica **3** ([`aether_field.gd:9`](../../src/world/aether_field.gd#L9)) e `FORMAT_VERSION`
  fica **1** ([`tick_journal.gd:4`](../../src/persistence/tick_journal.gd#L4)).
- **Não** mexer `MESH_BUDGET` nem o teto da 24 para "acomodar" o escoamento (§3.6).
- **Não** escrever água por `apply_edits` nem por `_write_raw`: a fila da perna 17 e o re-malhe dependem
  do `block_changed` ([`voxel_world.gd:1157`](../../src/world/voxel_world.gd#L1157)).
- **Não** tocar em `src/ai/`, `native/`, `src/entities/wolf.gd` nem em `block_defs.gd` além da tabela de
  tiles — é visual/mundo, e a cláusula do dono na perna 23 vale aqui por analogia.
- **Não** fazer o crescimento de grama/mato/árvore (dossiê 18), a textura dos materiais dos blocos
  (23 Fase 5), folha em *cross-plane* (quarto grupo de mesher, arquivo da 24), nem balde/represa.
  Ideia boa de fase futura vira linha de backlog, não código agora.

## 7. Consequências de versão e as assinaturas re-pinadas

`GEN_VERSION: 4 → 5` ([`world_gen.gd:26`](../../src/world/world_gen.gd#L26), com o motivo nas três linhas de
comentário acima dela, `:6-8`). Efeito imediato e desejado: save velho é **recusado com mensagem**
([`main.gd:1164`](../../src/main.gd#L1164)) — o precedente que o AGENTS manda citar. Nada de migração de
rio em save: a projeção nasce da seed.

Seis números publicados deixam de valer, e em **duas passadas**: o traçado (`53d55e1`, leito de 249
células) e a largura do banco (`d8f9af9`, canal de 443). Nenhuma linha abaixo foi editada à mão — cada
lado é leitura de corrida arquivada, e a tabela traz os **três**: a **base** (clone
`C:/tmp/aetherfall-base26`, mesmo `src` da `main`, `git diff --name-only` vazio, `GEN_VERSION = 4` e
nenhuma linha de rio), o leito estreito e o canal largo desta árvore. A base tem duas eras porque a
`main` andou no meio da perna (com a 24 dentro: `7d44230`, e o bake-off passa de **11** para **12**
checagens por causa do `corte_nao_cobra_latencia_maior_que_o_pico` daquela perna, não do rio); nenhum
veredito desta tabela depende de era, e o caso está nomeado no §5.2 como **furo #96**:

| Assinatura | Onde | base → leito 249 → canal 443 | Por que se move |
| --- | --- | --- | --- |
| `BIOME_BASE_REL16_SHA` | [`tests/smoke_test.gd:49`](../../tests/smoke_test.gd#L49) | `f1fca48dc6d1…` → **o mesmo, literal inteiro `f1fca48dc6d1db6e0ce0484ca5b16a8202ccedaafd0a0efcd1fc98d3ee71c9af`** → **e o mesmo de novo com o banco** | **não se move nas duas passadas, e é a testemunha**: as 4×4 = 16 colunas amostradas ([`:1747-1749`](../../tests/smoke_test.gd#L1747-L1749)) não caem no traçado **nem nos dois anéis que o `_widen_channel` reclamou**. Um pin que não se moveu duas vezes é número medido, não presunção — o log do rio imprime os 64 hex e casa com o da base no prefixo de 12 que a base imprimia |
| `BIOME_BASE_TOP_SHA`, `BIOME_BASE_TOP_HIST` | [`tests/smoke_test.gd:50-51`](../../tests/smoke_test.gd#L50-L51) | `2b630c0085cc…` / `1=491 3=6 4=145 5=313 7=69` → `f15ff667ca32…` / `1=478 3=6 4=159 5=313 7=68` → **`46e8dbd528cb2d7c31aa9916be99c7dda365f0cf7eafece07185d9c9045b6fe4`** / **`1=476 3=6 4=161 5=313 7=68`** | o corte altera altura, topo e bioma **dentro do canal**. Estreito: `−13 GRASS, +14 SAND, −1 LEAVES` contra `249/16 384` ≈ **15,5** células amostradas. Largo: o canal cresce **+194** células e o histograma mexe só **2** (`−2 GRASS, +2 SAND`), porque o banco recua **altura, não tipo de bloco** — o leito novo continua neve onde era neve, medido em [`largo26_probe_bed.log`](../evidence/agua-viva-26/largo26_probe_bed.log): `coluna=8,96 rio=true thal=47 wtop=48 biome=0` com `y=47 bloco=5(neve)` sobre `y=46 bloco=2(terra)` e `y=48 bloco=8(agua)`. É por isso que a **contagem** sozinha seria testemunha fraca da largura: quem a decide são os dois SHAs |
| `BIOME_BASE_FULL_SHA` | [`tests/smoke_test.gd:56`](../../tests/smoke_test.gd#L56) | `75fb058ed409…` → `dc13e4f6203d…` → **`21bc96792b73b75ae774b936222267c4d8ea659b612465c4534d021bdc23d142`** | o byte a byte dos 1 048 576 voxels: é a checagem que a amostra de 4 em 4 já engoliu uma vez (limiar de umidade movido a propósito, `smoke_test.gd:40-43`), e por isso ela é a que manda — nas duas passadas |
| `tri == 214448` de `agua nao muda a malha` | [`tests/smoke_test.gd:649`](../../tests/smoke_test.gd#L649) e [`tests/af_bakeoff.gd:73`](../../tests/af_bakeoff.gd#L73) | **214 448 → 219 796** (+5 348) → **220 910** (+1 114) | mais água exposta = mais faces: o traçado abriu a lâmina no capim e cada banco recuado abre mais uma face de água no espelho. A linha da suíte dá `espelho=220910 sessao=220910` e os **dois** braços do bake-off dão o **mesmo** `220910/220910` com `triangles_lote=220946` nos quatro logs — o que a checagem paga continua sendo a igualdade `espelho == sessao == referencia`, não o valor |
| `REF_BODY_SHA` | [`tests/af_bakeoff.gd:97`](../../tests/af_bakeoff.gd#L97) | `619e891c95dc…` → `c81486d5fdb6…` → **`b26e09dd5434…`** (pleno `b26e09dd5434a919773dd94a8494a3a8610098f7d20886a7d2ec0d3aaa998e67`) | o corpo voxel mudou de letra duas vezes, com o mundo. Igual entre os braços A e C nos **quatro** logs da largura (`corpo=b26e09dd5434a919` nas duas linhas `GATE` verdes e nas duas vermelhas), que é o que faz o par ser uma medição e não duas |
| hashes do `TickJournal` | [`tick_journal.gd:36`](../../src/persistence/tick_journal.gd#L36) carimba `WorldGen.GEN_VERSION` nos metadados | — | **a projeção se move por decisão de versão**, não por vazamento. Aqui nenhuma corrida pareada foi corrida: a simulação ao vivo não é determinística nesta casa (mandato 3), então não existe par "hash igual com e sem rio" para publicar — o que existe é a cláusula de versão, escrita antes do código |

Quatro coisas desta tabela têm de ser ditas como são, e não como se a régua fosse a mesma dos dois lados:

- **O formato impresso mudou nesta árvore.** A base imprimia `full=75fb058ed409  rel16=f1fca48dc6d1`
  (12 hex, sem `top=`); esta imprime os três SHA de 64 hex mais `top=`
  ([`tests/smoke_test.gd:1784-1786`](../../tests/smoke_test.gd#L1784-L1786)). A comparação é por **valor do
  hash**, não por substring, e é por isso que os pin passaram a ter os 64 caracteres escritos: um prefixo de
  12 hex na linha de veredito não é conferível contra o arquivo depois ([`readback.md`](../evidence/agua-viva-26/readback.md)
  tem o caso do especificador que imprimiu a própria string de formato).
- **Antes de cada re-pino, o vermelho existiu — mas só o da largura tem a corrida arquivada.** Os dois
  braços do bake-off na árvore do banco largo deram `12 checagens 2 falhas` contra o `REF_TRIANGLES`
  ainda em 219 796 ([`largo26_bakeoff_ref_velho_A.log`](../evidence/agua-viva-26/largo26_bakeoff_ref_velho_A.log)
  03:19:46, [`_C.log`](../evidence/agua-viva-26/largo26_bakeoff_ref_velho_C.log) 03:19:59, com
  `FALHA triangles do boot == referencia 220910/219796` e
  `FALHA corpo do mundo == SHA de referencia b26e09dd5434a919773dd94a8494a3a8`), e os **mesmos** dois
  braços reviram verdes depois do pin ([`largo26_bakeoff_A.log`](../evidence/agua-viva-26/largo26_bakeoff_A.log)
  `12 / 0 / 11,728 s`, [`_C.log`](../evidence/agua-viva-26/largo26_bakeoff_C.log) `12 / 0 / 13,192 s`) —
  ordem certa: o número mediu antes de o pin obedecer. A passada **estreita** teve o mesmo par de
  vermelhos (`11 checagens 2 falhas` com `219796/214448` e `c81486d5fdb6bf4609ff015c9457decc`), corrida
  na mesma janela de 21:1x do dia 25, e **o log não existe mais**: o `med_run.ps1` escreve `-Out` por
  nome fixo e a corrida verde seguinte levou o mesmo caminho. O que sobreviveu são os verdes
  (`repin26_bakeoff_A.log` / `_C.log`, `11 / 0` / `9,808 s` e `9,947 s`, com `219796/219796` e
  `c81486d5fdb6bf4609ff015c9457decc` nas linhas `OK`) e a cadeia de pinos na suíte — `base=214448
  espelho=214448` na base ([`base26_7d44230_suite.log`](../evidence/agua-viva-26/base26_7d44230_suite.log)),
  `219796` ×3 no leito estreito ([`pin26_suite.log`](../evidence/agua-viva-26/pin26_suite.log),
  [`sim26_suite.log`](../evidence/agua-viva-26/sim26_suite.log)), `220910` ×3 no largo. É o
  **furo #97**, dono perna 26: *o instrumento pisa a própria evidência quando o verde reusa o nome do
  vermelho*, e a régua que o fecha é nomeada aqui — `-Out` com sufixo de veredito, ou cópia para
  `docs/evidence/` **antes** da corrida que o substitui, que é o que esta passada passou a fazer (os
  `_red` / `_testemunha` do lote largo existem por causa disso).
- **A checagem nomeia quais pinos se moveram, e não só que algum se moveu.** O contador é o próprio
  veredito: `divergentes=k/4` conta rel16, top, hist e full um a um
  ([`tests/smoke_test.gd:1775-1786`](../../tests/smoke_test.gd#L1775-L1786)). Na árvore do banco largo
  ele saiu **`divergentes=3/4`** ([`largo26_suite_red.log`](../evidence/agua-viva-26/largo26_suite_red.log):48)
  com o `rel16` de fora — exatamente a linha que a tabela afirma não se mover — e **`divergentes=0/4`**
  no verde do lote ([`largo26_suite.log`](../evidence/agua-viva-26/largo26_suite.log):48). Na passada
  estreita o mesmo contador saiu **0/4** já re-pinado em quatro logs diferentes
  (`feat26` / `pin26` / `rerome26` / `sim26_suite.log`), com os três SHAs da coluna do meio da tabela.

O censo **não** cresce com nenhuma das duas passadas, e isso é decisão, não esquecimento:
`tests/smoke_test.gd` dá **278 checagens** em todas as árvores medidas — base era A
(`base26_26c7f33_suite.log` `278 / 2 / 64,0 s`), base era B (`base26_7d44230_suite.log` `278 / 2 / 66,7 s`),
leito estreito (`pin26_suite.log`, `sim26_suite.log`) e banco largo (`largo26_suite.log` `278 / 2 / 69,3 s`,
03:13:44→03:14:55) — e as **duas** falhas dos quatro lados são o **furo #38** (`portao aberto volta a
pedir` e `recusa da fila nomeia o motivo`, ambas `motivo=extensao ausente: AfMindOracle nao esta na ClassDB
nesta arvore`): `native/` não existe nesta árvore e nenhuma delas é do rio. A progressão do lote largo é
**5 → 4 → 2** e cada nome tem testemunha: `largo26_suite_red.log` fecha `278 / 5 / 69,0 s` com os dois
pinos velhos (`agua nao muda a malha`, `bioma_nao_altera_terreno`), os dois do #38 e
`chuva_nao_escreve_o_mundo` (**#87**, §7.3); `largo26_suite_testemunha.log` fecha `278 / 4 / 69,3 s` com os
pinos já escritos e **um vermelho novo no lugar** — `espalhamento_nao_estoura_o_passo pior passo=29.05 ms
(regua 25)`, que é o **#31/#60** (a régua de timing desta máquina não é comparável entre janelas, emenda de
2026-11-25) e **não** do rio; `largo26_suite.log` fecha `278 / 2` só com o #38, com `worst_sim_ms=14.632`
contra os `29.047` da testemunha e os `15.61` do vermelho — mesma árvore, três janelas, nenhuma das três
fora do que o #31 já cobre. `tests/aether_reactions_test.gd` dá **330 / 9** nos dois lados da era B
(`base26_7d44230_reacoes.log` `41,882 s`, [`largo26_reacoes.log`](../evidence/agua-viva-26/largo26_reacoes.log)
`45,565 s`) com os **9** nomes idênticos (`extensao_carrega_classe` ×4, `extensao_pack_no_processo`,
`contrato_igal_ao_http`, `af_cache_determina_replay`, `budget_do_oraculo`,
`FALHA censo de checagens | 330/367`) — e aqui a passada estreita dava **327 / 9** com o censo pedido em
**364**, porque a 24 escreveu no mesmo runner entre as duas eras. Os runners restantes na árvore do banco
largo, todos com log arquivado: gate próprio **16 / 6** vermelho e **16 / 0 / 9/9** verde (`19,959 s`,
§5.1), `block_physics_test` **16 / 0 / 9/9** (`26,210 s`, [`largo26_block.log`](../evidence/agua-viva-26/largo26_block.log)),
RNG **27 / 0** (`3,010 s`, [`largo26_rng.log`](../evidence/agua-viva-26/largo26_rng.log)), journal
**128 / 0 / 7/7** (`7,299 s`, [`largo26_journal.log`](../evidence/agua-viva-26/largo26_journal.log)), bake-off
**12 / 0** nos dois braços. Se as checagens do §3.4/§3.5 entrassem na suíte em vez do runner próprio, o
número acima volta a ser hipótese e o censo re-deriva na mesma linha (a ponta da 24 mexeu o censo pedido do
runner de reações três vezes no mesmo dia: `367 → 366 → 367`).

### 7.1 A premissa de apoio que o rio expôs no runner de reações

`o colisor encolhe de verdade e o corpo continua apoiado` ( [`tests/aether_reactions_test.gd`](../../tests/aether_reactions_test.gd),
censo da perna 12) assercionava `on_ground` para o filhote recém-nascido. Com o canal aberto na semente do
produto, **duas** corridas seguidas do runner deram vermelho na checagem, e a segunda imprimiu o motivo:

```
FALHA o colisor encolhe de verdade e o corpo continua apoiado | altura_colisor=0.427 altura_adulto=0.950 no_chao=false andou=true pes=(8.70375, 48.72648, 91.90476) em_agua=true bloco_de_baixo=8
```

`(8, 91)` é uma célula do traçado — leito 46, topo da lâmina 48, `flow=1.000`
([`largo26_probe_min.log`](../evidence/agua-viva-26/largo26_probe_min.log): `coluna=8,91 rio=true base=49
thal=46 wtop=48 agua_topo=48 flow=1.000 corte=3`; a mesma linha em
[`carve26_probe_min.log`](../evidence/agua-viva-26/carve26_probe_min.log) antes do banco) — e
`bloco_de_baixo=8` é `WATER`. O corpo não estava sem apoio: estava **flutuando**, que é o
apoio que a casa já reconhece nos outros dois lugares do código. A asserção pedia "pé na terra" onde a
mecânica dá "pé na água" — premissa falsa, não regressão do jogo.

O conserto é no **runner**, não no jogo: a checagem aceita `on_ground or in_water` e passa a imprimir
`apoio=terra|lamina|ar`, para que a próxima vez que o filhote nascer molhado o log diga **de quê** foi o
apoio em vez de negar que houve apoio. Terceira corrida: **327 checagens / 9 falhas / 41,504 s**
([`rerome26_reacoes_pre24.log`](../evidence/agua-viva-26/rerome26_reacoes_pre24.log), a linha nova em
`:335` com `apoio=lamina … bloco_de_baixo=8`, o trip em `:626`), os mesmos
nove nomes da base conferidos um a um, `trips_solo=0`, `SCRIPT ERROR` **0**. Este log e os dois clones de
base abaixo saem de um `> arquivo 2>&1` direto, **sem** o `MED_RUN` do watchdog: a janela não existe
neles, só o rodapé. Na árvore mergida a mesma checagem fecha **330 / 9 / 41,196 s** com a linha
`apoio=lamina … em_agua=true bloco_de_baixo=8` (§7.2).

O banco largo re-corre a mesma checagem e a linha sai **diferente no bloco, igual no apoio**
([`largo26_reacoes.log`](../evidence/agua-viva-26/largo26_reacoes.log):334, `MED_RUN` 03:17:26→03:18:13,
rodapé `330 checagens 9 falhas 45,565 s`):

```
OK o colisor encolhe de verdade e o corpo continua apoiado | altura_colisor=0.427 altura_adulto=0.950 apoio=lamina andou=true pes=(8.343994, 48.71807, 96.69629) em_agua=true bloco_de_baixo=5
```

`bloco_de_baixo` passou de **8** (água) para **5** (neve), e isso não é o apoio mudando de natureza — é a
**coluna do pé** mudando. A sonda que mede o leito célula a célula
([`largo26_probe_bed.log`](../evidence/agua-viva-26/largo26_probe_bed.log), `1,6 s` / exit 0, corpo em
`.tools/_probe_bed26.gd`) devolve as duas como rio, com o leito uma célula mais alto na do lote largo:

| coluna | `rio` | `thal` | `wtop` | `biome` | de `y=45` a `49` |
| --- | --- | --- | --- | --- | --- |
| (8,91) — passada estreita | true | 46 | 48 | 0 (congelado) | terra, **neve**, água, água, ar |
| (8,96) — banco largo | true | 47 | 48 | 0 (congelado) | —, terra, **neve**, água, ar |

Com o pé em `y=48.71807`, o bloco lido em `floor(y)-1` é **47**, que na (8,96) é o leito de neve sob uma
lâmina de **uma** célula; na (8,91) o mesmo índice caía em água, porque ali o leito está em 46 e a lâmina
tem duas. `apoio=lamina` é o veredito nas duas árvores, e é só isso que a checagem afirma. O que moveu o
filhote de (8,91) para (8,96) **não** é atribuído à largura: a simulação ao vivo não é determinística
(mandato 3), então a coluna de nascimento é sorteio do palco entre duas árvores diferentes. O que o lote
largo acrescenta é uma **segunda** coluna molhada — com o leito mais alto, a lâmina mais fina e o mesmo
apoio —, que é a cláusula do §3.1 valendo fora do fio do talvegue.

O que fica escrito e não fica resolvido: a corrida do meio (21:24) deu **11** falhas porque somou
`FALHA nenhum estouro de subtree no budget | trips_solo=1 trips_matilha=0` — nem a base nem a terceira
corrida mostram o trip, e nenhuma das janelas desta perna foi amostrada pelo instrumento do **#31**. Com o
registrado em 2026-11-25 (as réguas de timing desta máquina não são comparáveis entre janelas), o `1` não é
atribuído ao rio **nem** descartado: é débito do **#31**, com o par vermelha↔verde da mesma árvore e o CPU do
Godot nos dois lados ainda faltando. O lote largo re-cobrou a conta e devolveu o trip do **outro** lado:
[`pin26_reacoes.log`](../evidence/agua-viva-26/pin26_reacoes.log):617, no **clone limpo** de `e7e48e6`
(01:33:21→01:34:12, `--path C:/tmp/aetherfall-pin-26`), fecha `330 checagens 10 falhas 49,520 s` com
`trips_solo=0 trips_matilha=1`. Contagem honesta das **oito** leituras da checagem nesta perna — **sete** com log arquivado, a de 21:24 sem
log por causa do **#97**: **2** trips, **um de cada lado**, **zero** nos dois clones de base
([`base26_26c7f33_reacoes.log`](../evidence/agua-viva-26/base26_26c7f33_reacoes.log) `327 / 9 / 43,681 s`
e [`base26_7d44230_reacoes.log`](../evidence/agua-viva-26/base26_7d44230_reacoes.log) `330 / 9 / 41,882 s`,
os dois com `trips_solo=0 trips_matilha=0`) e **zero** nas quatro corridas de branch que restam — e os **9** do lote largo
(`largo26_reacoes.log`, 03:17) não são os **10** do pin porque o trip não apareceu, não porque alguém o
calou. O mesmo arquivo tem os outros
**9** nomes do **#38**, conferidos um a um. Nenhum teto se moveu e nada foi silenciado para a corrida de 9
sair.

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

### 7.3 O divisor seco: a cláusula de chuva estava verde por renúncia (**#87**)

`chuva_nao_escreve_o_mundo` — cláusula do §5.1 da perna 23, corpo em
[`tests/smoke_test.gd:1672-1720`](../../tests/smoke_test.gd#L1672-L1720) — tinha duas metades e a
numérica **nunca rodou** na árvore estreita. A asserção era `molhada <= 4,0 * seca` com
`seca`/`molhada` = `absf()` do Δ de nível do Éter em duas janelas, e ela vinha condicionada a
`banda_val := edits_na_janela == 0`: com o lobo cavando dentro da janela molhada, `world.edits` crescia,
`banda_val` saía **falsa** e a régua se declarava sem dono — o que é verdade, mas deixa a cláusula
inteira nas mãos da varredura estrutural **sem que ninguém conte quantas vezes a renúncia aconteceu**. Na
passada estreita a janela saiu `edits_na_janela=1` em todas as corridas, e o verde era o verde da renúncia.

O banco largo trocou o lado da moeda e a régua apareceu. Os dois vermelhos estão arquivados, com os
mesmos números: [`largo26_suite_red.log`](../evidence/agua-viva-26/largo26_suite_red.log):417
(`MED_RUN` 02:59:58→03:01:08, rodapé `278 checagens 5 falhas 69,0 s`) e
[`largo26_suite_testemunha.log`](../evidence/agua-viva-26/largo26_suite_testemunha.log):418
(03:08:39, `278 / 4 / 69,3 s`):

```
[FAIL] chuva_nao_escreve_o_mundo              assinatura_ok=true  edits_na_janela=0  banda_val=true  edits_globais=15->15  eter_seco=0.000000  eter_chuva=1.162527  canais=3  fx_sem_eter=true  rain_sem_eter=true  weather_sem_eter=true
```

`banda_val=true` — nenhuma edição na janela — e a régua passou a valer contra um divisor que é **zero**. A
linha do próprio log ([`largo26_suite.log`](../evidence/agua-viva-26/largo26_suite.log):417) diz as duas
janelas: `janela_seca=23 ticks nivel 0.0000->0.0000 delta +0.000000` contra
`janela_chuva=30 ticks nivel 7.6002->6.4377 delta -1.162527`. A janela seca é medida com o campo
**vazio**, e um campo não-vazio **decai sempre** — `keep = pow(0.5, elapsed / HALF_LIFE[ch])` em
[`src/world/aether_field.gd:120`](../../src/world/aether_field.gd#L120), com `[90,0, 55,0, 120,0]` de
meia-vida em [`:13`](../../src/world/aether_field.gd#L13). Então a desigualdade **não pode** valer para
nenhum mundo que tenha Éter: o `1,162527` que ficou vermelho era **perda de massa**, não injeção, e o
`absf()` era justamente a peça que transformava a perda em "ganho" para a conta. A testemunha está na
mesma linha: os três canais caem juntos
(`[0.33068, 2.64679, 4.62276] -> [0.26727, 2.15540, 4.01503]`) e **nenhum** sobe.

O conserto troca a régua pela que a cláusula sempre quis dizer — **nenhum canal sobe** na janela molhada
(`cresceram == 0`, tolerância de `1e-6` por canal, com `canais_lidos` conferindo `Channel.COUNT` nos dois
instantes) — e mantém a renúncia, agora sobre **injetor com nome**: `world.edits` cresceu (o cavar da
perna 12) **ou** `stats["wolves_felled"]` se moveu — o contador é a testemunha da morte
([`src/main.gd:1099`](../../src/main.gd#L1099), conectado em `:494`), e o que escreve BLOOD e FEAR no
campo é o `die()` do lobo ([`src/entities/wolf.gd:1331-1332`](../../src/entities/wolf.gd#L1331-L1332),
antes do `died.emit` em [`:1334`](../../src/entities/wolf.gd#L1334)). São os dois únicos produtores de
Éter com dono em `src/`, e a suspensão sai **por motivo impresso**, não em silêncio. A régua abandonada
continua no log como
`banda_abandonada_seco=…_molhado=…`, para que o número que motivou a troca não suma do arquivo. Verde na
árvore do lote, [`largo26_suite.log`](../evidence/agua-viva-26/largo26_suite.log):418:

```
[PASS] chuva_nao_escreve_o_mundo              assinatura_ok=true  edits_na_janela=0  abates_na_janela=0  injetor_com_nome=false  canais_ganharam=0/3  deltas=-0.0634 -0.4914 -0.6077  janela_ticks=30  nivel=7.6002->6.4377  banda_abandonada_seco=0.000000_molhado=1.162527  canais=3  fx_sem_eter=true  rain_sem_eter=true  weather_sem_eter=true
```

Por que isto é furo e não melhora: **#87** pertence à classe "a suíte pode ficar verde sem que a régua
rode". Uma asserção suspensa por condição de execução, sem contador de suspensões, não é régua — é uma
saída de emergência que ninguém mede quantas vezes foi usada, e é a mesma forma do que o mandato 1 chama
de *fallback que finge sucesso*. Dono: perna 26, pago neste lote com o par vermelho↔verde acima. Fica
**aberto** e escrito como débito: a renúncia continua sendo saída legítima (`injetor_com_nome=true`
suspende a metade numérica de propósito, porque a chuva não é a dona daquele Δ) e nada nesta árvore conta
**corridas com renúncia** — a linha impressa é testemunha, não métrica. Se a cláusula precisar de
frequência, o contador mora no `_check`, não no `print`. Nada aqui toca `Channel.COUNT` (continua **3** na
linha), `FORMAT_VERSION` nem a projeção do journal: o que mudou é a régua que olha para o campo, não o
campo.

### 7.4 A composta na era do banco largo: doze leituras, quatro árvores e um teto que não coube na dispersão (**#62**, **#60**)

A régua composta do dossiê 07 mudou de grandeza no pouso da 24 (o somando passou de `span` para
`mean_build_us`) e o teto herdado não mudou com ela — isso é o **#62**, e a página 24 o deixou aberto.
Esta perna é a primeira que roda os **dois braços** em **quatro eras** dentro da mesma janela de trabalho,
então ela é a testemunha. Braço a braço, era a era, cada número da linha de `corte_nao_cobra_latencia…`
do bake-off arquivado:

| Era (árvore do log) | Braço A | Braço C | `mesh_ms` A / C | `mean_build_us` A / C |
| --- | --- | --- | --- | --- |
| base `7d44230` (clone `C:/tmp/aetherfall-base26b`) | **8 349,93** | **8 467,87** | 5 155,06 / 4 978,45 | 61 439,8 / 67 104,4 |
| rio estreito **sem** escoamento (`4168a99`+`fa2ccb4`, 22:2x) | 8 517,78 | 8 283,36 | 5 241,99 / 5 261,86 | 62 995,9 / 58 105,9 |
| rio estreito **com** escoamento (`sim26` de `e7e48e6`; no clone do pin `b934a6c`: A `10 063,18`, C `9 874,50`) | 10 035,11 | 10 465,89 | 6 390,27 / 6 425,14 | 70 093,1 / 77 706,7 |
| canal largo — vermelho do ref velho (03:19:46 / 03:19:59) | 9 097,42 | 9 665,57 | 5 358,37 / 5 826,38 | 71 904,8 / 73 830,4 |
| canal largo — verde do lote (03:21:22 / 03:21:35) | **9 323,82** | **10 407,72** | 5 817,60 / 6 380,82 | 67 427,3 / 77 440,3 |
| clone limpo do tip `0d162fd` (mesmo `src` de `d8f9af9`, ~2 h depois, 05:1x) | **9 143,16** | **9 608,11** | 5 629,80 / 5 920,87 | 67 564,6 / 70 908,6 |

Quatro leituras, e a terceira é a que dói:

1. **Todos os doze números ficam abaixo do teto herdado `11 313,03`**, e a folga mínima é
   **847,14 ms** (era estreita com escoamento, braço C `10 465,89`) contra os **905,31 ms** do pior verde
   deste lote (`C 10 407,72`). Nenhum vermelho de composta foi comprado por janela, e o único que existe
   no arquivo é o do braço sem par — `feat26_pareo_A_feat_sempar.log`:27 `composta=11368.00` — que é a
   testemunha de que a régua morde.
2. **Quem move a composta é o escoamento, não a largura.** Estreito sem → estreito com:
   **+1 517,33 (A)** e **+2 182,53 (C)**; estreito com → largo, tomando a faixa de cada era:
   A `10 035,11–10 063,18` → `9 097,42–9 323,82`, C `9 874,50–10 465,89` → `9 665,57–10 407,72` — as duas
   faixas **se sobrepõem**, então a largura de 194 células a mais **não é separável do ruído de janela**
   nesta régua. O que ela deixa separado é geométrico e não temporal: `triangles_boot` +1 114 e as 194
   células de banco nas duas assinaturas de corpo (§7).
3. **A dispersão dentro da mesma árvore é maior que a folga do teto, e isso é o #60 com a marca da 26.**
   No lote largo, a mesma árvore correu os dois braços em duas janelas 90 s separadas: A saiu
   **9 097,42 → 9 323,82 (+226,40 ms)** e C **9 665,57 → 10 407,72 (+742,15 ms)**. A folga de C contra o
   teto era **1 647,46 ms** na primeira janela e **905,31 ms** na segunda: os 742 ms de dispersão são
   **45 %** da folga que havia e **82 %** da que sobrou — um verde pode virar vermelho sem nenhuma linha
   de código. O clone limpo do tip, duas horas depois e em outro diretório, **aumentou** a marca em vez
   de reduzi-la: com o mesmo `src` de `d8f9af9`, A caiu **9 323,82 → 9 143,16 (−180,66 ms)** e C caiu
   **10 407,72 → 9 608,11 (−799,61 ms)**. É a mesma árvore de código, três pastas diferente, e a folga de
   C foi de 905,31 a **1 704,92 ms** sem que nada fosse corrigido — o que desqualifica qualquer leitura
   isolada desta coluna como comparação entre árvores. A `gen_ms` das quatro
   corridas, pelo contrário, cabe em **16,93 ms** (`1 021,314–1 038,239` no C, `1 027,081–1 035,255` no
   A): o ruído todo mora no lado da malha, não no da geração. Consequência para quem rodar este gate
   depois: a folga de 10 % do teto não é folga de medição, e o par (corrida, janela amostrada) continua
   sendo o que decide — o amostrador do **#31** **não** correu nesta janela, então nenhum dos dez números
   acima vale como comparação entre árvores, só como grandeza contra o teto.
4. **A soma é de duas grandezas de janelas diferentes, e é isso que o #62 cobra.** `composta = mesh_ms +
   52 · mean_build_us`: no braço A do lote largo o `mesh_ms` subiu **+459,23 ms** entre as duas janelas e
   o termo de edição **caiu −232,83 ms** (`mean_build_us` 71 904,8 → 67 427,3), sobrando +226,40 — os dois
   termos se movem em sentidos opostos com a árvore parada, o que torna a composta insensível a mudança
   de sinal de qualquer um deles. A definição antiga (`52 · span`) nem sequer é o teto escrito
   (`11 313,03 = 10 285,48 × 1,1` é da era do `span`), então **"ficou abaixo do teto" é verdade e "ficou
   mais rápido" não é afirmação que esta mesa sustente**. Dono do #62: perna 24; esta perna entrega a
   testemunha, não o conserto.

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
| 9 | `470c37b` | docs da mesa 2: os **dezoito** logs do re-rome na árvore mergida, as sete corridas da base nova, as três réguas e as âncoras que o rio envelheceu | §7.2 — a tabela dos oito runners com `MED_RUN` dentro de cada arquivo, base `7d44230` de um lado e `4168a99`+`fa2ccb4` do outro |
| 10 | `004b820` | a mesa 2 conferida contra a própria árvore: as três réguas re-corridas **depois** do commit de docs | o `cites` que conta a si mesmo (**3 662** com **142** ausências) e as duas frases de contagem que o arquivo não sustentava |
| 11 | `16b84e1` | ponta das réguas: o `cites` no ponto fixo `3 660/142`, os dois commits de docs nomeados na testemunha, o inventário de translação medido nos três pontos e o `artifacts.sha256` regenerado por último | **27** hashes iguais contra `470c37b`, e os dois que se movem são a folha e o log |
| 12 | `8c2efa7` | item 4 bis (`test/`): a unidade da amostra da checagem 4 trocada de "filtro de posição" para **grupo de face**, porque os 442 pares de vizinhos no mesmo plano não são um quad | [`unidade26_cor_portador.log`](../evidence/agua-viva-26/unidade26_cor_portador.log) `16 / 6 / 4-9 / 12,585 s` e a repetição [`_b.log`](../evidence/agua-viva-26/unidade26_cor_portador_b.log) `12,778 s`, mesma linha literal, `OK censo 16/16`, 0 `SCRIPT ERROR` nos quatro arquivos |
| 13 | `12bbb5d` | a correção das **duas premissas** que a página tinha publicado erradas — §3.4 (compradores de `a` no `vertex()`) e §3.7 (o eixo dos quatro tiles por correnteza) — com a sonda que as desfaz, e as três réguas re-corridas na árvore | [`portador26_eixo.log`](../evidence/agua-viva-26/portador26_eixo.log): os **442** pares de mesmo plano, os três eixos corridos e `celulas_de_canal_sem_agua=0`; [`regua26b_anchors.log`](../evidence/agua-viva-26/regua26b_anchors.log) **42 · 3 751 · 79**, [`regua26b_cites.log`](../evidence/agua-viva-26/regua26b_cites.log) **3 662 · 142 · 0**, [`regua26b_ids.log`](../evidence/agua-viva-26/regua26b_ids.log) **170 · 21** — o delta contra o §8 atribuído por medida no [readback §10](../evidence/agua-viva-26/readback.md) |
| 14 | `56b8015` | item 4: o portador de cor inteiro — `river_band()` + `RIVER_BAND_STEPS` na geração, os quatro tiles 23–26 no atlas com o selo de borda, `COLOR.a` = correnteza no mesher e os três compradores de `fragment()` | [`feat26_gate_agua.log`](../evidence/agua-viva-26/feat26_gate_agua.log) `16 / 5 / 5-9 / 13,544 s` com `OK cor_tem_portador a_rio=0.176 a_lago=0.000 esp_quad=0.000`; [`feat26_tile_probe.log`](../evidence/agua-viva-26/feat26_tile_probe.log) `tiles 0..22: pixels=5888 diferentes=0` e `borda_solta=0` nos quatro; [`feat26_suite.log`](../evidence/agua-viva-26/feat26_suite.log) **278 · 2 · 75,3 s** com `declarados=21 gravados=19 sem_fonte=0`; as **oito** corridas pareadas `feat26_pareo_*` com Δ de `composta` ≤ 2,6 % entre braços da mesma janela, mais a nona **sem par** (`…_feat_sempar.log`, 11 368) como face medida do **#60**; [`feat26_faces.log`](../evidence/agua-viva-26/feat26_faces.log) `faces_emitidas=2320` e 2 411 µs projetados contra um boot de 4 600 ms — [readback §11](../evidence/agua-viva-26/readback.md) |

| 15 | `e7e48e6` | item 5: `src/world/water_sim.gd` — fila, relógio e teto próprios, as **seis** ligações em `main.gd`, o quiesce e a chave no `diagnostics()`, e as duas premissas de palco que o gate cobrou no caminho (**#84** lâmina, **#85** memoização — escritos na época como #75/#77) | [`sim26_gate_agua_commit.log`](../evidence/agua-viva-26/sim26_gate_agua_commit.log) `16 / 0 / 9/9 / 28,200 s` (01:15:32, exit 0) com `agua_entra_na_cava` `fundo=true topo=false fila_final=0 quiet=true` e `quiesce_esgota_a_agua` `agua_no_disco=1 quiet=true` — as duas com `cava=[(6, 49, 85), (6, 48, 85)]`, que é a lâmina de **#84** impressa; as cinco suítes na **mesma** árvore: suíte **278 · 2 · 73,0 s**, reações **330 · 9 · 50,155 s**, RNG **27 · 0 · 3,118 s**, journal **128 · 0 · 7/7 · 7,860 s**, blocos **16 · 0 · 9/9 · 28,279 s**; bake-off `10 035,11 (A) / 10 465,89 (C)` — [readback §12–§13](../evidence/agua-viva-26/readback.md) |
| 16 | `3dc1d55` | renumeração dos dois furos de `e7e48e6`: **#75→#84**, **#77→#85**, por colisão de índice com a `main`, que já dera 75 e 77 a duas peças da perna 27 | o gate re-corrido na árvore dos comentários: [`sim26_gate_pos_renumero.log`](../evidence/agua-viva-26/sim26_gate_pos_renumero.log) `16 / 0 / 9/9 / 21,283 s` — só comentário mudou, e a régua que o confere é o próprio gate |
| 17 | `b934a6c` | pin do clone limpo de `e7e48e6` com `--import` frio (`C:/tmp/aetherfall-pin-26`) | `src=d91bb1cd…`, `tests=07e9244e…`; suíte **278 · 2 · 71,1 s**, bake-off **12 / 0** nos dois braços com `10 063,18 / 9 874,50`, gate **16 / 0 / 9/9 / 21,283 s**, reações **330 · 10 · 49,520 s** (`trips_matilha=1`, §7.1); os quatro logs de import, com o crash do fim (**#86**) arquivado ao lado do verde — [readback §14](../evidence/agua-viva-26/readback.md) |
| 18 | `d8f9af9` | item 3b: o banco alarga (`RIVER_BANK_RINGS=2`, `RIVER_BANK_WIDE_ACCUM=4×`, canal **249 → 443**) e a corrida devolve a cláusula de chuva sem a renúncia que a mantinha verde (**#87**) | gate [`largo26_gate.log`](../evidence/agua-viva-26/largo26_gate.log) `16 / 0 / 9/9 / 19,959 s` com `celulas=443 leito=249 saltos=0 componentes=1 salto_banco=0` e `leito_nunca_sobe violacoes=0 passos=442 jusante_fora=1`; os **quatro** re-pinos da §7 medidos antes de escritos (`largo26_bakeoff_ref_velho_A/C.log` `12 / 2` → `largo26_bakeoff_A/C.log` `12 / 0`); a suíte em **5 → 4 → 2** (§7.3); a sonda do leito [`largo26_probe_bed.log`](../evidence/agua-viva-26/largo26_probe_bed.log) `1,6 s` exit 0 — [readback §15](../evidence/agua-viva-26/readback.md) |
| 19 | este `test/` | o comentário do re-pino em `tests/af_bakeoff.gd` apontava o §3.1 da página; a largura do banco é o **§3.2**, onde `_widen_channel` foi decidido | nenhum número se move: é comentário, e o ponteiro é o que a régua de âncoras confere (`verify_plan_cites.py`) |
| 20 | este `docs/` | §7.1 com a testemunha do lote largo nomeada, **§7.3** (o divisor seco, **#87**), o readback **§15** inteiro, as quatro âncoras de `src/main.gd` re-derivadas e a linha 15 do §9 trocada pelas letras que o log imprime | [`rerome26_reacoes_pre24.log`](../evidence/agua-viva-26/rerome26_reacoes_pre24.log) `327 / 9 / 41,504 s` e [`base26_26c7f33_reacoes.log`](../evidence/agua-viva-26/base26_26c7f33_reacoes.log) `327 / 9 / 43,681 s`, os dois **sem** `MED_RUN`; as três réguas nesta árvore: âncoras **42 arquivos · 3 776 ponteiros · 216 rótulos · 4 580 links · 139 casos** (zero na página 26 e zero na folha), cites **3 350 / 112 / 0** (com o [`readback.md`](../evidence/agua-viva-26/readback.md) no corpus — **3 320** sem ele), ids na página 26 **238 identificadores / 38 ausentes** (o **31** que esta linha dava era de antes de o §7.4 e o §9 acrescentarem os nomes; re-contado no commit seguinte, e a soma fecha: **10** hex, **3** tokens do watchdog, **2** prefixos de log, **15** campos e asserções da sonda, **4** de gate/bake-off, **2** ids de bloco de outras pernas, **1** nome de régua e **1** palavra de git) — [readback §15](../evidence/agua-viva-26/readback.md) |
| 21 | `c2c0663` | os três furos do lote sobem para **#95/#96/#97**: colisão de índice com `feat/oraculo-nativo-fase4b-22`, que já dera **#88** (o `world_alpha.json` único) e **#90** (a testemunha que vira constante pelo parser) a outros dois defeitos, e assinou **#92/#93/#94** | 10 linhas de prosa, zero de código; a régua de âncoras **idêntica** à do commit 20 — **42 · 3 776 · 216 · 4 580 · 139** — e o censo de ids **238 / 38** também, o que é a testemunha de que mover número de furo não moveu ponteiro nenhum |
| 22 | este `docs/` | pin do tip no clone limpo `C:/tmp/aetherfall-pin-26b` (**`0d162fd`**, o tip antes do commit 21) com `--import` frio, e o §7.4 re-derivo com a sexta era | `src=c5c4dd76…` (o de `d8f9af9`) e `tests=47593024…`; `--import` **17,3 s** exit **0** e `git status` **vazio** depois dele (**#25** pago por `a620352`); suíte **278 / 2 / 69,4 s** (os dois do **#38**), gate **16 / 0 / 9/9 / 20,175 s**, reações **330 / 9 / 46,384 s** com `apoio=lamina` e `trips_solo=0 trips_matilha=0`, block **16 / 0 / 26,605 s**, RNG **27 / 0 / 2,923 s**, journal **128 / 0 / 7/7 / 7,625 s**, bake-off **12 / 0** nos dois braços com composta **9 143,16 / 9 608,11** — e o **#98**, o `stderr_bytes` que o watchdog nunca escreve no `-Out`. O pin vale no tip de hoje **por identidade de árvore**: `git diff --name-only 0d162fd c2c0663 -- src tests` devolve vazio |
| 23 | `docs/melhorias-status.md` + `AGENTS.md` | a rodada da perna com **#84–#87** e **#95–#98** e as réguas, e a folha de contrato com a posição da 26 na fila | **Rodada 2026-11-26 (20)** no status (**11 551 → 11 752** linhas) e o registro da 26 na folha de contrato (**+24** linhas), com as três réguas re-corridas na árvore final **duas vezes cada** e os oito arquivos arquivados como [`regua26c_anchors_1.log`](../evidence/agua-viva-26/regua26c_anchors_1.log) e pares (`_1`/`_2`, corpos byte a byte iguais): âncoras **42 · 3 799 · 216 · 4 613 · 139** (**61** BRANCO + **73** rótulo fora do corpo + **5** link quebrado, **zero** na página 26 e **zero** na folha), cites **3 640 / 132 / 0** no corpus de **42** arquivos nomeado linha a linha na rodada, e os **132** fecham por raiz — **90** em `.tools/` (rasgo gitignored, **0** arquivos rastreados ali), **31** em `src/`, **11** em `tests/`. O par de lá (**3 350 / 112**) não é comparável ao de aqui: foi corrido sem o corpus de **42** publicado, e os **132** só fecham com a raiz na mão. O **#94** se paga nas duas folhas: a página passou de **238 / 38** a **241 / 41** pelos três nomes do parágrafo do pin, e a folha de **161 / 51** a **162 / 52** pelo `a7a06d0` que o mesmo parágrafo cita — e esta linha, ao escrever o mesmo SHA outra vez, é o décimo terceiro hex da página: **242 / 42** na árvore deste commit, número que vale aqui e não na linha 20 |

O que **não** está mais na lista, e por quê: o item 5 (`water_sim.gd`) e o item 3b (a largura, que o
previsto não tinha — ele foi acrescentado pelo pedido do dono na conversa, lido como "não parece um rio de
verdade" e escrito como cláusula no §3.2) já fecharam nos commits 15 e 18, cada um com a checagem que paga
o seu número. O item 4 fechou com `cor_tem_portador` verde, `esp_quad=0.000` e censo de 16 intacto, e
**não** antecipou o 5: as cinco vermelhas que restavam no runner eram `sim.gd=NAO`, e o portador nunca
esteve esperando o simulador — esteve esperando o alfa vivo do **#67**. Do item 6 falta, nesta passada: o
pin do **tip** (o de `b934a6c` é o da era estreita com escoamento), as três réguas na árvore final e a
rodada no status — e a sonda com janela do §5.2 já correu, com o par de PNGs do lote largo na pasta.

## 10. O que este dossiê não fecha

Nenhum gate de fase (mandato 4), e a fila P0/P1 continua aberta exatamente nos mesmos elos: budget HOT
dos cinco lobos sem colheita, censo multi-semente sem corrida, bake-off de AF sem número. A perna 26
não toca em `src/ai/`, `native/`, nem em `block_defs.gd` além da tabela de tiles.

Três furos novos, cada um com dono escrito antes da linha:

- **#67** — o `COLOR.a` do grupo de água era escrito `1.0` e não tinha comprador no shader. A linha, nas três
  árvores por onde este parágrafo passou: `775-779` na base lida (`36e842c`), `979-983` na `main` pré-merge
  (`4d1d731`) e [`voxel_world.gd:1678-1682`](../../src/world/voxel_world.gd#L1678-L1682) na mergida, onde o `a`
  sai do [` :1682`](../../src/world/voxel_world.gd#L1682) e o comentário de
  [` :1655`](../../src/world/voxel_world.gd#L1655) nomeia este **#67** como o canal que estava escrito e lido por
  ninguém. É o espelho do **#43** do lado da água, aberto pela própria perna 23 ao fechar o outro lado. Dono:
  perna 26 §3.4, **pago por esta perna**: o comprador está em
  [`water_surface.gd:386`](../../src/world/water_surface.gd#L386) e a checagem que paga o número é
  `cor_tem_portador` ([`tests/water_world_test.gd:1496`](../../tests/water_world_test.gd#L1496)).
- **#68** — `generate_mipmaps(false)` ([`voxel_atlas.gd:43`](../../src/world/voxel_atlas.gd#L43); era a `:36`
  da base lida, e foi esta própria perna que a empurrou) sem tratamento de borda, num atlas onde **inserir um
  pintor desloca os tiles de todos os blocos seguintes** (RNG único,
  [`:13-14`](../../src/world/voxel_atlas.gd#L13-L14) consumido em ordem pelos pintores de
  [` :16-36`](../../src/world/voxel_atlas.gd#L16-L36) — os quatro do rio vão ao fim, e o comentário de
  [` :30-32`](../../src/world/voxel_atlas.gd#L30-L32) é a testemunha disso na árvore). Dono: perna 26 §3.7 para
  os tiles do rio;
  o mip *bleed* geral dos tiles existentes continua débito do dono do repositório.
- **#69** — `_spawn_flatten` ([`world_gen.gd:344-352`](../../src/world/world_gen.gd#L344-L352); na base,
  `36e842c:src/world/world_gen.gd:112-120`) cria um disco de **6 m de raio com altura constante e influência até 16 m** do centro: o
  "vizinho mais baixo" não existe ali e qualquer traçado de descida precisa de regra explícita, senão o
  rio morre no disco ou corta o ponto de nascença do jogador. **Pago pelo §3.2:** `_disc[]` marca as
  células a `d < SPAWN_DISC = 16.0` e `_eligible`
  ([`:469-471`](../../src/world/world_gen.gd#L469-L471)) recusa nelas tanto a cabeça quanto a boca, então
  o traçado passa **fora** e não por dentro. Testemunha arquivada, [`rerome26_probe_spawn.log`](../evidence/agua-viva-26/rerome26_probe_spawn.log) linha 13:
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
