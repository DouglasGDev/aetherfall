# 29 — A água ainda é cubo: o degrau é geometria, não shader, e a lâmina contínua tem de ser

Branch `fix/agua-fluido-realista-29`. Dono do código: esta perna. Worktree:
`.qoder/worktrees/agua-realista-29`, da `main` `3faeb30`.

> **Este registro chega atrasado, e chegar atrasado é o furo que ele mesmo nomeia.** O mandato 4
> de [`AGENTS.md`](../../AGENTS.md) diz que o registro vem **antes** de qualquer linha de `src/`. A
> perna 29 escreveu `src/world/voxel_world.gd`, `water_surface.gd`, `water_sim.gd`, `world_gen.gd` e
> `voxel_atlas.gd` antes desta página existir — `ls docs/planos/ | grep 29` devolvia vazio. Nada aqui
> desfaz o que foi escrito; o que esta página faz é nomear, com número, a mudança de **forma** que o
> dono pediu depois de ver o resultado, e ela vem antes do código desta mudança. O §10 registra o
> atraso como débito, não como feito.

O pedido novo, nas palavras dele, depois de ver o jogo rodando com o que a perna já tinha (captura
de tela dele, primeira pessoa, rio de arenito):

> *"ta legal a agua mas a agua eu nao quero que seja nesse estilo de bloco ssacou, quero realsita,
> uma mistura de bloco vai ser outras coisas, a agua nao quero que seja blocos de agua, seja agua
> emsmo... quero com minecraft mas fluidos em si, realsitas..."*

E a frase que abriu a perna, que continua sendo o contrato inteiro:

> *"certo, a agua tem que melhorar, ter cor de rio quando for rio, trabalahr fsica dos fluidos, pois
> ela nao tem comportamento de fluido, nao entra onde deveria entrar e aswsim vai, melhorar isso pro
> favor e outras cosias que faltavam, textura, cresciemnto de mato, arvore, plantas e assim vai, tudo
> relacioado ao ambiente pra ser vivo."*

"Textura, crescimento de mato, árvore, plantas" **não** é desta perna: é a pauta 18 e a Fase 5 da 23
([`26-agua-viva-rio-e-escoamento.md`](26-agua-viva-rio-e-escoamento.md) §8 fixou a posição de cada
uma). O recorte autorizado para o escopo desta folha, na linha do roteador: **aparência realista da
água existente — movimento, continuidade/conexão, física de fluidos e escoamento; remover caches e
validar.** Escopo restrito à água.

---

## 1. Premissa nomeada

**O que o dono chama de "estilo de bloco" não é o material nem o shader: é o conjunto de faces.** A
premissa que o resto desta página exige é esta, e ela é falsificável em uma linha de log:

> A água deste mundo é desenhada como **uma caixa por coluna**. O plano de topo de cada coluna é um
> quad **plano** a uma altura **desta coluna**, e entre duas colunas vizinhas com níveis diferentes o
> mesher emite uma **parede vertical**. Uma lâmina contínua exige que a altura seja função do
> **canto da grade** — partilhado por quatro células — e que a parede exista só onde a água encontra
> a terra.

Duas consequências disso, cada uma com o instrumento que a decide:

1. se a altura é por **célula**, dois quads vizinhos no mesmo canto geométrico têm alturas
   diferentes, e a emenda é **geometricamente** aberta — nenhum trabalho no fragment a fecha;
2. se a parede interna for removida sem a altura por canto, o rio vira um **mosaico de buracos**: a
   caixa de cima some e a de baixo não alcança. Por isso o braço A (só tirar parede) não é opção — é
   a metade de uma opção.

E o que **não** é a premissa, lido no material antes de escrever: a água já tem onda de vértice,
normal analítica, refração, reflexão de tela, Fresnel, Beer-Lambert, correnteza advectada por canto e
espuma de margem ([`water_surface.gd:210-373`](../../src/world/water_surface.gd#L210)). Não é falta
de shader. É geometria.

## 2. Estado real do código (lido, não medido)

Todos os `arquivo:linha` desta seção são da **árvore de trabalho** da branch. A contagem, conferida
nesta passada: HEAD `3faeb30` (o mesmo SHA da `main`) com **13** arquivos `M` em `src`/`tests` — não os
8 que esta folha carregava — e `git diff --numstat HEAD -- src tests` devolve `water_world_test.gd`
**+2 328/−49**, `water_sim.gd` **+895/−140**, `voxel_world.gd` **+734/−47**, `world_gen.gd`
**+446/−27**, `water_surface.gd` **+359/−43**, `water_fx.gd` **+222/−8**, `opaque_surface.gd`
**+155/−4**, `smoke_test.gd` **+172/−23**, `aether_reactions_test.gd` **+46/−0**, `player.gd`
**+53/−1**, `af_bakeoff.gd` **+25/−4**, `voxel_atlas.gd` **+13/−8**, `main.gd` **+10/−0**. O
`voxel_world.gd` mede **1 754** linhas contra as **1 067** do commit — **+687**, não o "~+511" que esta
frase dizia.

Um ponteiro só vale para uma árvore ([`AGENTS.md`](../../AGENTS.md), item 7 do ciclo) e aqui há **três**
estados em jogo, não dois, o que obriga a seção a dizer qual é qual:

| Estado | O que existe nele |
|---|---|
| `3faeb30` (HEAD = `main`, 1 067 linhas) | **não há campo de nível**: `grep -c` do blob devolve **0** para cada um de `water_lvlq`, `water_level_at`, `water_cells_at`, `water_bot_at`, `water_q_at`, `water_ready`, `_wcol`, `LAMINA_W`, `ARRAY_TEX_UV2`, `water_corner_vel`, `_scan_water_corners` e `_ws_y`. Água contra água ali é *nenhuma face*: o `if nb != AIR` do caso `LIQUID` cai num `continue` **duas linhas depois** do próprio `if`, no blob, e o que esta seção chama de "parede do degrau" não existe naquela árvore. |
| intermediário **pré-corte** desta perna | **não está em nenhum ref** — nunca foi commitado. É dele o conjunto de números que esta folha citava (`_mesh_level:858-968`, `:895-899`, `:926-928`, `:1481-1482`) e é por isso que os três trechos do §2.2 abaixo vêm com o estado nomeado em prosa, nunca no forma `caminho:NNN` que a régua lê como disco. |
| disco (árvore de trabalho de hoje) | o corte aplicado. Todo link desta seção aponta para aqui e foi re-derivado linha a linha contra o arquivo aberto, nesta passada. |

Os números do blob de `3faeb30` aparecem **em prosa** (forma que [`AGENTS.md`](../../AGENTS.md) exige
para grandeza de outra árvore) porque as duas réguas da casa - `check_doc_anchors.py` com os padrões
`LINK`, `BARE` e `CONT` - só leem a árvore de trabalho: um `arquivo:NNN` de outro commit escrito na forma
conferível entra como caso objetivo, verde ou vermelho pelo motivo errado.

### 2.1 O campo de altura já existe, e é por coluna

A água tem um campo de nível **por coluna**, com resolução de um quarto de bloco, e foi esta perna que
o pôs ali (dossiê 26 §3.2, refeito aqui no §3.2):

| Leitura | Onde | O que devolve |
|---|---|---|
| `water_lvlq(x, z)` | [`voxel_world.gd:225`](../../src/world/voxel_world.gd#L225) | nível em quartos `bot*4 + q`, `-1` se seco |
| `water_level_at(x, z)` | [`:235`](../../src/world/voxel_world.gd#L235) | `bot + q/4` em metros, `-1,0` se seco |
| `water_cells_at(x, z)` | [`:244`](../../src/world/voxel_world.gd#L244) | `ceil(q/4)` — derivado, nunca guardado |
| `water_bot_at` / `water_q_at` | [`:251`](../../src/world/voxel_world.gd#L251) / [`:256`](../../src/world/voxel_world.gd#L256) | as duas metades cruas |
| `water_surface_y(x, z)` | [`:1389`](../../src/world/voxel_world.gd#L1389) | o plano **real** do topo: `lvl - WATER_TOP_DROP` |

O armazenamento é `water_bot`/`water_q` (`PackedInt32Array` de `_sx * _sz`,
[` :160`](../../src/world/voxel_world.gd#L160) e [` :161`](../../src/world/voxel_world.gd#L161),
indexados por [`_wcol:216`](../../src/world/voxel_world.gd#L216)), portado por `water_ready`
([`:173`](../../src/world/voxel_world.gd#L173)). Nada dessa tabela está no `3faeb30`: ali a única
grandeza de coluna era `_water_blocks_below(gx, y, gz)` — blocos inteiros abaixo, saturados em 4 —
declarada na linha 868 do blob e consumida na 446, e o `COLOR.g` do saída saía de lá dividida por 4.
Toda leitura acima é **O(1)** e independente de
chunk — o que importa para o §3.5: um canto na borda de dois chunks consulta o mesmo número, sem que
um precise do trabalho do outro. Não é sorte, é o desenho de
[`water_corner_vel`](../../src/world/voxel_world.gd#L534), cujo docstring está em
[`:530-533`](../../src/world/voxel_world.gd#L530):

> *"A média sai das tabelas do **gerador**, não do chunk, então o canto da borda de um chunk e o do
> vizinho respondem o mesmo número sem que um precise do trabalho do outro."*

Essa frase é o precedente exato do que esta perna precisa: `water_corner_vel`
([`:534`](../../src/world/voxel_world.gd#L534)) já resolve **valores de canto** a partir do campo
global, pela média das até quatro células que tocam o canto, dividindo pelo que existe dentro do mapa.
A altura da lâmina é o segundo morador dessa mesma casa.

### 2.2 Por que o rio parece uma escada — as três linhas

O corpo do mesher de água está em
[`_mesh_level:885-1021`](../../src/world/voxel_world.gd#L885). As três linhas abaixo são citadas na
**árvore de trabalho**, que é a única que a régua de âncoras lê; o que a `main` do pouso da 26
(`3faeb30`) tinha naquele mesmo lugar vai em prosa, com a linha do blob, porque as duas não são a
mesma peça — e o §2 já explicou que existe um terceiro estado, intermediário, que não está em ref
nenhum.

**(a) A parede do degrau nasceu e morreu dentro desta perna.**
Na `main` de `3faeb30` a regra era uma linha só — `if nb != BlockDefs.Block.AIR: continue`, duas
linhas abaixo do `if dr == BlockDefs.Draw.LIQUID`, blob linhas 432-434. Água contra água **não**
emitia face nenhuma ali, e água contra terra também não: o muro do degrau não existia na árvore
publicada. Ele foi criado numa revisão intermediária desta folha — a que esta página descreveu
quando foi escrita (`if n.y != 0 or nb != WATER: continue` mais o gate
`if water_lvlq(...) >= (y+1)*QUARTERS_PER_BLOCK: continue`, com o comentário *"com o vizinho mais
baixo ela é a parede do degrau, sem a qual o nível fracionário abriria uma janela para dentro do
oceano"*) — e nenhuma das três peças está hoje na árvore de trabalho nem em commit nenhum. O que o
corte deixou é [`voxel_world.gd:929-935`](../../src/world/voxel_world.gd#L929):

```gdscript
if n.y == 0:
    if water_lvlq(gx + n.x, gz + n.z) >= 0:
        continue
    if nb != BlockDefs.Block.AIR:
        continue
elif nb != BlockDefs.Block.AIR:
    continue
```

com o comentário reescrito em [`:921-928`](../../src/world/voxel_world.gd#L921) e a promessa dele no
docstring do campo ([`:184-186`](../../src/world/voxel_world.gd#L184)): *"duas células vizinhas com
níveis diferentes têm de desenhar o MESMO par de vértices ou a parede suprimida do §3.3 abre janela
para dentro do oceano"*. Face contra ar sempre sai; o que fecha o vão entre duas colunas passou a
ser o próprio pano, e a parede virou custo visual sem comprar nada — `paredes_internas` **136 → 0**,
contado no §7.

**(b) O recuo de topo era um número da célula.**
Na base o emissor recebia a constante `WATER_TOP_DROP` (blob linha 456) e `_emit_face` a aplicava a
todos os cantos igualmente — `if top_drop > 0.0 and corner.y == 1: py -= top_drop`, blob linhas
974-975. Quatro cantos, um número: o quad de topo é plano **por construção**, e a altura dele é
função de uma célula só. A página apontava isso como `voxel_world.gd:926-928` com `eh_topo` em
`:921`, linhas da revisão intermediária. Na árvore de trabalho o recuo foi embora do nível da
célula ([`voxel_world.gd:968-970`](../../src/world/voxel_world.gd#L968)):

```gdscript
drop = 0.0 if not eh_topo else (
    float(celulas) - float(q_c) / float(QUARTERS_PER_BLOCK)
) + WATER_TOP_DROP
```

`eh_topo` é `y == bot_c + celulas - 1` ([`:963`](../../src/world/voxel_world.gd#L963)) — predicado da
**coluna** — e o valor virou `(células − volume) + 0,12`: exatamente `0,12` quando o lençol é inteiro
(`q % 4 == 0`, o mundo gerado) e até `0,87` quando falta um quarto de bloco, que é como uma lâmina de
20 cm aparece num mundo de cubos de 1 m. E quando o canto foi lido nem o recuo manda no vértice:
[`_emit_face:1619-1622`](../../src/world/voxel_world.gd#L1619) pega a altura no campo (`_ws_y`) e só
usa `top_drop` no caminho velho, o que não tem coluna lida.

**(c) A normal da face é a normal do cubo — era.**
Na base, `_emit_face` gravava `norms.append(Vector3(n))` (blob linha 977): a normal do eixo da face,
sem gradiente, e o shader descartava o que vinha e reconstruía a normal só da onda
(`NORMAL = normalize(vec3(-wave_amp * w.y, 1.0, -wave_amp * w.z))`, `water_surface.gd` blob linha
183). Num plano inclinado isso mente: o tombamento da lâmina não entra no Fresnel nem na refração, e
mesmo com geometria contínua a resposta óptica ficaria de cara chata. A folha apontava `:1484` no
mesher e `:239` no shader — as duas linhas são da árvore intermediária. Na árvore de trabalho a
normal é do **quad**: [`:1623-1640`](../../src/world/voxel_world.gd#L1623) faz
`cross(v2 − v0, v3 − v1)` sobre as quatro alturas que vão ser gravadas,
[`norms.append(nrm)` está em `:1645`](../../src/world/voxel_world.gd#L1645) e o `NORMAL` do `vertex()`
carrega o gradiente em
[`water_surface.gd:371`](../../src/world/water_surface.gd#L371). O cubo de item continua com a normal
do eixo ([`:1733`](../../src/world/voxel_world.gd#L1733)) e é de propósito: aquilo não é lâmina.

### 2.3 O que o canal de água carrega, e onde ele deixou de ser por célula

[`voxel_world.gd:971-974`](../../src/world/voxel_world.gd#L971) ainda monta o `Vector3` de flags da
**célula** — `r` de topo, `g` de volume, `a` de `gen.flow_at(gx, gz)` —, e é essa a linha que a
página apontava como `:929-932` na revisão intermediária. Na `main` de `3faeb30` era diferente nas
duas pontas: as flags nasciam de uma consulta ao vizinho de cima dentro do próprio laço
(blob linhas 443-447) e o emissor só escrevia canal quando `top_drop > 0.0` (blob linha 982), ou
seja — célula do meio de lençol não tinha canal nenhum. O que a lâmina mudou é **quem manda no
vértice**: lido o canto, os três canais do plano vêm do canto e não da célula
([`:1674-1677`](../../src/world/voxel_world.gd#L1674)) — `r` é `_ws_n/4`, `g` é a média dos quartos,
`a` é a média da correnteza.

| Canal | Valor no vértice na árvore de trabalho | Comprador no shader |
|---|---|---|
| `COLOR.r` | `1.0`/`0.0` da célula ([`:972`](../../src/world/voxel_world.gd#L972)); com canto lido, `_ws_n[ci]/4` ([`:1675`](../../src/world/voxel_world.gd#L1675)) | gate da onda ([`:345`](../../src/world/water_surface.gd#L345), [`:360`](../../src/world/water_surface.gd#L360)) e a linha d'água da espuma ([`:516`](../../src/world/water_surface.gd#L516)) |
| `COLOR.g` | `min(q_c, 16)/16` — volume da coluna ([`:973`](../../src/world/voxel_world.gd#L973)); com canto lido, média dos quartos ([`:1676`](../../src/world/voxel_world.gd#L1676)) | `col_blocks = COLOR.g * 4.0` ([`:381`](../../src/world/water_surface.gd#L381)) |
| `COLOR.b` | `0.0` em topo/fundo, `1.0` em lateral ([`:1681`](../../src/world/voxel_world.gd#L1681)) | `wall` ([`:379`](../../src/world/water_surface.gd#L379)) — peso da refração de parede ([`:477`](../../src/world/water_surface.gd#L477)) e a espuma de linha |
| `COLOR.a` | `gen.flow_at(gx, gz)` — correnteza do rio ([`:974`](../../src/world/voxel_world.gd#L974)); com canto lido, `_ws_f[ci]` ([`:1677`](../../src/world/voxel_world.gd#L1677)) | `rio` ([`:386`](../../src/world/water_surface.gd#L386)): paleta, tremeluzir e espuma ([`:534`](../../src/world/water_surface.gd#L534)) |
| `TEX_UV2` | **canto**: `water_corner_vel` ([`:997-999`](../../src/world/voxel_world.gd#L997)) | advect da onda ([`:359`](../../src/world/water_surface.gd#L359)) e do campo de caústica ([`:396`](../../src/world/water_surface.gd#L396)) |

O único deles que já era de canto antes desta perna é o `UV2`, e o motivo está escrito no comentário
do material: a sonda mediu **442** pares de células de canal no mesmo plano de topo, com a correnteza
diferindo até **0,1905** entre os dois lados, e *"onda por célula abriria costura"* — furo #68 com
prazo, hoje em [`water_surface.gd:86-92`](../../src/world/water_surface.gd#L86). A folha citava
`:222-228`, que é linha da árvore intermediária; na base o mesmo comentário está nas blob linhas
44-49. **A régua dele é a que a lâmina aplicou à altura, ao `r`, ao `g` e ao `a`**: uma lâmina com
altura por canto e flags por célula troca o degrau geométrico por um degrau de cor — que é a mesma
classe de defeito, contada em outro canal.

### 2.4 A varredura que já existe, e é o modelo da que faltava

[`_scan_col_tops:1435-1456`](../../src/world/voxel_world.gd#L1435) varre as 256 colunas do chunk **uma
vez por rebuild**, descendo do topo até o primeiro sólido, e guarda o resultado em `_ct_top`
([`:126`](../../src/world/voxel_world.gd#L126)) com `resize` só quando o tamanho muda. Ela é chamada
nos **dois** caminhos: `build_chunk_mesh` ([`:865`](../../src/world/voxel_world.gd#L865), o do boot) e
`process()` ([`:801`](../../src/world/voxel_world.gd#L801), o do jogador editando), e o custo dela
entra no instrumento `_mesh_worst_scan_us` dos dois lados ([`:872`](../../src/world/voxel_world.gd#L872),
[`:804`](../../src/world/voxel_world.gd#L804)); a folha apontava `:1387-1408`, `:865` e `:801` na
árvore intermediária — o `_ct_top` em `:126` é o único desses que não se moveu. A razão de existir
dos dois chamadores está no comentário de [`:867-870`](../../src/world/voxel_world.gd#L867): *"Os dois
custos atomicos vao para o MESMO instrumento do caminho fatiado: o pior frame honesto e budget +
nivel + varredura + commit, e se a varredura e o comitimento só fossem medidos no boot, a composicao
publicada viria de outro caminho que nao o do jogador editando"*. A varredura de cantos entrou
**nesses dois lugares, não em um**, e dentro da mesma janela de relógio:
[`_scan_water_corners:1474`](../../src/world/voxel_world.gd#L1474) chamado logo abaixo da outra em
[` :866`](../../src/world/voxel_world.gd#L866) e [`:802`](../../src/world/voxel_world.gd#L802), antes
do `apos` que fecha o `scan_us` dos dois lados.

## 3. A lâmina: o que muda, com o braço rejeitado nomeado

### 3.1 Altura por canto (o corte)

Novo cache por chunk, ao lado do `_ct_top`: `_ws_y` e `_ws_n` de `PackedFloat32Array`/
`PackedInt32Array` de `(CHUNK_SIZE_X+1) * (CHUNK_SIZE_Z+1)` = **17 × 17 = 289** entradas, preenchidos
por `_scan_water_corners(c)` num dos dois pontos do §2.4. Para o canto `(i, j)`:

```
molhados = { (i-1,j-1), (i,j-1), (i-1,j), (i,j) }  filtrados por water_level_at(...) >= 0
piso(C)  = max over molhados de (water_bot_at(col) + water_cells_at(col) - 1)
_ws_y[C] = maxf( média dos water_surface_y, float(piso(C)) )   (fora do mapa não conta)
_ws_n[C] = quantos contaram                                      (1..4)
```

`water_surface_y` ([`:1341`](../../src/world/voxel_world.gd#L1341)) **já devolve o plano desenhado** —
nível menos `WATER_TOP_DROP` — então o recuo de 12 cm entra uma única vez, no canto, e não de novo na
emissão. O `piso(C)` é o **maior** dos pisos tocados de propósito: é o piso da mais alta das quatro
colunas, e garantir `_ws_y[C] >= piso` para ela garante para todas, que é o que impede o quad de topo de
uma célula afundar abaixo do próprio piso e inverter a célula.

Sem coluna molhada: `_ws_y` vale `-1` e `_ws_n` zero — a célula não tem pano e cai no ramo de sempre.
É a mesma aritmética de `water_corner_vel` ([`:509`](../../src/world/voxel_world.gd#L509)), inclusive
o "divide pelo que existe" da borda do mapa, que é o que impede a última coluna do mundo de ondular
mais devagar só por falta de vizinho.

**O `maxf` é do canto, não da célula que emite — e isso é medida, não preferência.** A régua foi corrida
na árvore da perna pela sonda `_s29_perfil.gd`, que mora em `.tools/` **do worktree** donde a perna rodou
e não em nenhuma árvore rastreada — `git check-ignore -v` devolve `.gitignore:10:.qoder/` sobre ela. Por
isso o nome aparece aqui como prosa e não como link: a régua de âncoras resolve `caminho:NNN` contra o disco
de quem corre, e o disco da `main` não tem a peça. O que sobrevive versionado são as duas saídas seladas
`perfil_lamina_run1.out` (17 linhas) e `perfil_lamina_run2.out` (19), em
[`docs/evidence/agua-realista-29/`](../evidence/agua-realista-29/readback.md) — as **15** primeiras linhas
são as mesmas nas duas corridas e a segunda acrescenta as duas linhas de mordida citadas abaixo. A
procedência do par foi conferida fora do selo: o md5 de `perfil_lamina_run1.out` (`dda7320e4cf1…`) é o mesmo
da saída `.tools/_s29_perfil_lamina.out` do worktree que correu a sonda.

- `ADJ tronco=1540 de_3584 pares_molhados=6683` e `ADJ d_q_pares_canal 0:2560 4:136`,
  `ADJ d_q_pares_resto 0:3987`, `ADJ pior_q=4 em_blocos=1.0` — **nenhum par de colunas molhadas
  vizinhas difere em mais de um bloco** no mundo em repouso. A média de quatro colunas não tem de onde
  descer um bloco inteiro.
- `CANTO lidos=66564 (129x129) molhados=4061` e `CANTO com_clamp=4 fracao=0.00098497906919
  media_mordida_bloco=0.5` — o clamp morde **4 cantos em 4 061** (0,098 %). O histograma arredonda a
  mordida para 2 quartos (`mordida_q 2:4`) e o exato do pior deles é `media=29.380` contra `piso=30`,
  ou seja 0,62 m. Não é um mecanismo que o rio use; é uma cerca para o caso transitório.
- `CANTO mordida_bits 9:4` — os quatro são `bits = 9`, ou seja só os cantos **diagonalmente** opostos
  (`(i-1,j-1)` e `(i,j)`) estão molhados: **não dividem face nenhuma**, logo nenhuma parede do §3.3
  depende deles. Estão numa feição só de borda (`mordida_em 71,39 … 70,40 … 69,41 … 68,42`, declive de
  0,62 m) e o que o clamp faz ali é a lâmina **encostar** na areia em contato de ponto, não abrir janela.

O que a forma antiga do §3.2 — `maxf(_ws_y, float(gy))`, avaliada por quem emite — quebraria é a
identidade que o §3.3 jura: `gy` é o índice da célula, então a célula de piso 30 e a de piso 27
escreveriam alturas diferentes **no mesmo canto**, e a checagem `canto_com_partilha` daria `Δy = 1,000`
com a parede suprimida — janela para dentro do oceano, exatamente o falso positivo que ela existe para
pegar. Com o clamp dentro de `_ws_y`, as duas células chamam a mesma função com o mesmo argumento e a
igualdade volta a ser identidade, não esperança.

### 3.2 O quad de topo deixa de ser um plano: quatro alturas

**O mecanismo é cache de membro, não array por face.** Esta página pedia um `alturas:
PackedFloat32Array` de quatro floats passado em cada `_emit_face`. A relida do caminho quente devolve o
preço disso: cada face de água do chunk emissaria um array novo, e o rebuild do mundo é justamente a
janela que a perna 24 orçou em **tempo** ([`MESH_FRAME_BUDGET_US = 8000`](../../src/world/voxel_world.gd#L55))
— alocação por face no laço emissor é o tipo de custo que a regra "aloco no caminho quente?" existe de
cobrar. O corte faz o inverso: **varre os cantos uma vez por chunk** e o emissor só lê por índice.

Ao lado do `_ct_top` de [`:126`](../../src/world/voxel_world.gd#L126) entram quatro arrays de membro, cada
um com `LAMINA_W * LAMINA_W = 17 × 17 = 289` entradas (`LAMINA_W := CHUNK_SIZE_X + 1`), indexadas pelo
canto **local** `j * LAMINA_W + i`:

| Cache | O que é | Quem lê hoje |
|---|---|---|
| `_ws_y` | altura do canto, com o recuo de `WATER_TOP_DROP` **dentro** do valor; `-1` = canto sem água | `py` do vértice de cima ([`:1481`](../../src/world/voxel_world.gd#L1481)) |
| `_ws_n` | quantas das 4 células tocantes estão molhadas | `COLOR.r` ([`:1503`](../../src/world/voxel_world.gd#L1503)) |
| `_ws_q` | quartos médios das colunas tocantes | `COLOR.g` |
| `_ws_f` | correnteza média das colunas tocantes | `COLOR.a` |

`_scan_water_corners(c)` entra ao lado de `_scan_col_tops`, nos dois mesmos pontos —
`build_chunk_mesh` ([`:866`](../../src/world/voxel_world.gd#L866)) e `process()`
([`:802`](../../src/world/voxel_world.gd#L802)) — e dentro da mesma janela de relógio que alimenta
`_mesh_worst_scan_us` ([:804](../../src/world/voxel_world.gd#L804), [:872](../../src/world/voxel_world.gd#L872)).
É escolha, não acidente: o instrumento do quadro que a perna 24 deixou é o único que a casa aceita como
testemunha de custo, e um scan que mora fora dele sai invisível no gate de budget.

`_emit_face` ([`:1464-1469`](../../src/world/voxel_world.gd#L1464)) ganha **um** parâmetro appended —
`canto0: Vector2i = Vector2i(-1, -1)`, depois de `topo`, para os 16 sítios chamadores não se moverem —
e o bloco de [`:1481-1482`](../../src/world/voxel_world.gd#L1481) passa a ser, para a água:

```gdscript
if corner.y == 1:
    if canto0.x >= 0:
        py = _ws_y[(canto0.y + corner.z) * LAMINA_W + (canto0.x + corner.x)]
    elif top_drop > 0.0:
        py -= top_drop
```

`canto0` é `(lx, lz)` — o canto local `(0, 0)` da célula emissora — e `(-1, -1)` é a sentinela
"comportamento atual": célula de meio, grupo opaco, vidro. Os quatro vértices vêm na ordem de
`FACE_CORNERS[f]`, e por isso o índice usa `corner.x`/`corner.z` e não o `k` do laço: o mesmo par de
números serve ao quad de topo (4 cantos do plano) e à saia lateral (os **dois** vértices de cima mudam,
a base continua em `float(gy)`), e é a base no leito que mantém a pilha contra a margem indo do fundo da
coluna até o plano da lâmina sem emenda. Como o canto sai de colunas **globais** (`water_lvlq`/`water_q`
são O(1) do campo, não do chunk) e a varredura percorre de `ox-1` a `ox+16`, o canto local `i = 16` do
chunk A e o `i = 0` do chunk B somam as mesmas quatro colunas: a solda não para na borda do chunk, que é
onde um cache por célula como o `_ct_top` pararia.

O recuo de 12 cm mora no **canto** (`_ws_y` já o leva) e é aplicado **uma vez**, não uma vez por célula
emissora — duas células vizinhas que desenham o mesmo canto leriam dois números se o `top_drop`
escalar ficasse no laço. A precedent da forma é `water_corner_vel`
([`:509`](../../src/world/voxel_world.gd#L509)), que já é isso com velocidade: média das células em
faixa, dividida pelo que existe.

`canto0` só é passado no **topo da coluna** (`eh_topo`, [`:921`](../../src/world/voxel_world.gd#L921)). As
células do meio continuam com o `drop == 0` de sempre — elas encostam exatamente em `y+1`, e é isso que
fecha a "fresta horizontal de 0,12 m entre cada par de quads laterais empilhados" que o comentário de
[`voxel_world.gd:922-925`](../../src/world/voxel_world.gd#L922) registra desde o dossiê 26.

Não há `maxf` aqui de propósito, porque o clamp já mora no canto (§3.1). Um `maxf` por célula emissora
leria `gy` e daria ao mesmo canto duas alturas conforme quem desenha; com o clamp dentro de `_ws_y`, a
altura de um canto é `maxf(média, piso)` ≥ piso de **cada** coluna que o toca, então nenhum quad de topo
inverte e as quatro células dividem o mesmo número. Consequência nomeada: o topo de uma coluna de dois
blocos com o vizinho a um bloco deixa de ser um platô.

A saia lateral (água contra terra, §3.3) usa as mesmas duas alturas de canto do topo e a base do leito,
então a borda da lâmina e a parede descem juntas — não existe mais "tampa plana em cima de caixa".

### 3.3 Parede só onde a água encontra a terra

O teste de [`:895-899`](../../src/world/voxel_world.gd#L895) passa a decidir **pela coluna do vizinho**,
não pelo voxel dele na altura da célula. A regra fica:

```gdscript
if n.y == 0:
    if water_lvlq(gx + n.x, gz + n.z) >= 0:
        continue      # vizinho tem coluna molhada: o pano do §3.1 sela essa fronteira
    if nb != BlockDefs.Block.AIR:
        continue      # água contra sólido: como hoje, nenhum muro de água dentro da terra
elif nb != BlockDefs.Block.AIR:
    continue          # topo/fundo coberto: como hoje (a coluna cheia não emite tampa)
```

Dois casos somem:

- vizinho molhado mais baixo — era a parede do degrau; o pano contínuo do §3.1 sela a mesma fronteira;
- vizinho molhado igual — já era suprimido, continua.

E um caso **não** muda de código mas muda de leitura, e foi a minha primeira versão desta seção que errou
aqui: a parede "contra a terra" que o dono vê é o `nb == AIR` de uma coluna **seca**, ou seja, o terreno
que desce abaixo do plano da lâmina. Os **970** do censo abaixo são pares *coluna × direção*, contados
pela sonda; quantos deles viram face no mesh é outra grandeza, porque um vizinho seco cujo voxel está
acima do topo da nossa coluna já era suprimido pelo ramo `nb != AIR`. A checagem do §5.1 imprime as duas,
rotuladas, e **não** assere igualdade entre elas.

**Falso positivo que a mudança introduz e que a checagem do §5.1 paga:** se os dois cantos compartilhados
não tiverem exatamente a mesma altura, a parede sumiu e abriu uma janela para dentro do oceano — o
medo que o comentário de [`:893-894`](../../src/world/voxel_world.gd#L893) registra. É por isso que a
altura é **do canto** e as duas células dividem o mesmo par de números: a igualdade não é esperança, é
identidade de função, e a checagem `canto_com_partilha` (§5.1) mede o `max |Δy|` entre quads que tocam o
mesmo canto.

**O censo de paredes do mundo do gate, antes do corte** (mesma sonda e mesmas testemunhas do §3.1):
`PAREDE terra=970 agua_mais_baixa=136 soldavel=136 nao_soldavel=0` com `PAREDE salto_q 4:136`. As três
grandezas que a mudança precisa estão nessa linha, na unidade **par coluna × direção horizontal** que a
sonda percorre: **970** são água contra coluna seca — a margem, que **fica** (o ramo `nb != AIR` acima
ainda come os que têm sólido na altura da célula, e o gate mede quantos chegam ao mesh), e é ela que o
dono vê como parede quando a água acaba; **136** são o degrau entre
colunas molhadas, todas com salto de exatamente um bloco (`4:136` quartos) — esses **todos** chegam ao
mesh hoje, porque o voxel do vizinho mais baixo é `AIR` na altura do nosso topo, e o `q_mod_4=0:3584` da
testemunha do §3.1 é o que impede um resto de quarto de empilhar um segundo muro mais abaixo; e
**todas as 136 soldam sem
o clamp** (`nao_soldavel=0`), que é o que permite suprimir a parede sem abrir janela em lugar nenhum do
mapa em repouso. Combinado com `mordida_bits 9:4` do §3.1 — os únicos cantos onde o clamp morde são pares
**diagonais**, que não dividem aresta nenhuma — não existe interface molhada deste mundo em que a
supressão do §3.3 e o clamp do §3.1 discorde. O preço honesto fica escrito: nesses quatro cantos a
lâmina sobe até 0,62 m acima da média e encosta na areia em contato de ponto, atrás da borda do rio —
água colada na margem, não uma janela, e com `cull_disabled` no material o pano vinco pinta dos dois
lados.

### 3.4 Flags interpolados por canto

`COLOR.r` deixa de ser o booleano `eh_topo` e passa a ser **quanto deste canto é água**:
`_ws_n / 4.0`, com `0.0` em todo vértice que não está no plano do topo — inclusive nas laterais, como
hoje ([`:1503`](../../src/world/voxel_world.gd#L1503)). Os compradores no shader ganham sentido novo
sem ganhar canal:

- [`water_surface.gd:235`](../../src/world/water_surface.gd#L235) `VERTEX.y += COLOR.r * wave_amp * w.x`
  passa a **morrer na margem**: um canto com 1 de 4 células molhadas ondula a 25 %. É o que impede a
  lâmina de descolar da areia — o "bloco solto" do print dele era isso também.
- a linha d'água da espuma ([`:347`](../../src/world/water_surface.gd#L347),
  `smoothstep(0.55, 0.98, COLOR.r)`) continua sendo a fronteira entre "água com três vizinhos" e "fim da
  água", sem código novo no fragment.

`COLOR.g` (volume) e `COLOR.a` (correnteza) passam de valor de célula para **média dos cantos**: a
mesma média do §3.1, sobre `water_q_at` e `gen.flow_at`, colhida na **mesma** varredura que escreve
`_ws_y` e guardada em `_ws_q`/`_ws_f`. O motivo é o do §2.3 — um canal descontínuo por célula desenha
mosaico de cor sobre uma geometria contínua — e o motivo de sair do scan e não do laço emissor é o
mesmo do §3.2: `water_q_at` e `flow_at` lidos por face pagariam quatro vezes o mesmo preço para os dois
quads que dividem o canto, e o preço de leitura no caminho quente é o que a perna 24 orçou.

**Isso quebra uma régua existente, e a quebra é a testemunha.**
[`tests/smoke_test.gd:769-774`](../../tests/smoke_test.gd#L769) julga `mascara_de_onda_do_bloco_isolado`
com o contador `_water_attrs` de [`:819-847`](../../tests/smoke_test.gd#L819), cuja porta era
`cols[k].r > 0.5` na base e hoje é `cols[k].r > 0.0` ([`:838`](../../tests/smoke_test.gd#L838)). Um bloco isolado tem os quatro cantos com
`_ws_n == 1` → `r = 0,25` → `masc` sairia **0** em vez de 12 sem re-derivação. O limiar era artefato de
um canal binário; a premissa que a checagem paga é *"a onda só existe no plano do topo, não no fundo da
coluna nem na lateral"*, e ela continua verdadeira. Re-derivação: `r > 0.0`, com o valor impresso. Os
outros números da checagem **não** se movem por razão estrutural — 24 vértices / 12 triângulos / 16
verticais, porque um bloco isolado não tem vizinho molhado nenhum e a saia dele continua sendo emitida.

### 3.5 Normal pelo gradiente, sem mentir na face chata

`_emit_face` passa a escrever, para os vértices de topo de água, a normal analítica do quad
(`cross(v2 - v0, v3 - v1)`, normalizada, com `y` forçado positivo), em vez de `Vector3(n)` de
[`voxel_world.gd:1484`](../../src/world/voxel_world.gd#L1484). E o shader deixa de **substituir** a
normal por uma reconstruída do zero — [`water_surface.gd:236-240`](../../src/world/water_surface.gd#L236)
passa a **perturbá-la**:

```glsl
vec3 g = normalize(NORMAL);
NORMAL = normalize(vec3(g.x - wave_amp * w.y * g.y, g.y, g.z - wave_amp * w.z * g.y));
```

Com `g = (0, 1, 0)` — todo plano de topo de mundo em repouso hoje — a expressão é **algebricamente
idêntica** à atual, e é isso que protege a banda de indiferença das checagens existentes. Numa face
vertical `g.y = 0` e a perturbção é nula, que é o que o `if (COLOR.b <= 0.0)` de
[`water_surface.gd:236`](../../src/world/water_surface.gd#L236) garantia por caminho de código; o teste
explícito fica porque "a normal de um muro é a normal do muro" é uma propriedade que não deve depender
de um produto dar zero por acaso.

### 3.6 Braço rejeitado: só tirar a parede (A), e água como entidade própria (C)

- **A — remover a parede lateral sem mexer na altura.** Rejeitado. É a metade do corte: as caixas de
  topo ficam planas por célula e vizinhas com níveis diferentes deixam um vão vertical aberto onde a
  parede estava. O número que reabre o braço: se `canto_com_partilha` (§5.1) devolver `max_Δy = 0,000`
  **com** as paredes ainda ligadas, a emenda já estava selada por outro mecanismo e a lâmina não
  precisa de §3.1 — condição que nenhum log desta casa mediu até hoje.
- **C — água como mesh próprio, fora do mesher de voxel** (uma malha de superfície por bacia, no estilo
  de um `WaterVolume` separado). Rejeitado com duas razões de código lido, não de gosto: (i) o mundo tem
  **64 chunks** malhados sob um teto de tempo por frame
  ([`voxel_world.gd:55`](../../src/world/voxel_world.gd#L55), guardas
  [`:322`](../../src/world/voxel_world.gd#L322) / [`:336`](../../src/world/voxel_world.gd#L336)) e uma
  segunda fonte de malha de água teria de entrar nesse orçamento sem existir nele; (ii) o solver
  ([`main.gd:360-361`](../../src/main.gd#L360)) escreve no grid pelo `set_block` do mundo e é **a segunda
  leitora** de `world.block_changed` ([`:75`](../../src/main.gd#L75)) — a malharia é o ponto único onde o
  nível vira pixel, e um segundo caminho de geometria criaria duas verdades sobre onde a água está. Isso
  é o mandato 1 em forma de malha. O braço volta à mesa se `mesh_ms` do §4 estourar com o corte aplicado.
- **B — altura por canto com suavização de dois passos (vizinhos dos vizinhos).** Não rejeitado,
  adiado: é um parâmetro a mais no §3.1 e o custo é medido igual. Entra só se o `maior_salto` do
  perfil do rio (§5.1, quarto) continuar grande depois do corte — a leitura de 2026-11-29 foi
  `boca niveis=5 degraus=10/100 maior_salto=1,00` num trecho onde o **leito** desce ~1 m por coluna,
  ou seja: lá o degrau é relevo, não shader, e suavizar a superfície sobre um leito em escada desenha
  água flutuando sobre areia.

## 4. Custo — as quatro perguntas, respondidas com número

| Pergunta | Resposta desta mudança |
|---|---|
| Roda por frame, por tick ou às vezes? | **Às vezes.** Só no rebuild de chunk: `build_chunk_mesh` ([`:861`](../../src/world/voxel_world.gd#L861)) e `process()` ([`:784`](../../src/world/voxel_world.gd#L784)). Nenhum trabalho em `_physics_process`, nenhum em `_sim_tick`. |
| Quantas entidades são alcançadas? | **289 cantos por chunk** rebuildado (`17 × 17`), contra as **256 colunas** da varredura que já existe. Os 64 chunks do mundo: 18 496 cantos no boot, e **4 061** deles molhados (`CANTO ... molhados=4061`, §3.1). A varredura percorre **18 × 18 = 324 células** por chunk (de `ox-1` a `ox+16`, para o canto da borda ver as duas colunas que o definem), com uma leitura de coluna cada, e depois **289 × 4 = 1 156 somas de índice** para formar os cantos. A régua antiga desta linha dizia "≤ 1 156 leituras por chunk" e estava errada por unidade: 1 156 é o número de **somás**, e as **leituras** são 324. |
| Aloco no caminho quente? | **Não por face.** Os quatro arrays de membro têm `resize` só quando o tamanho muda, o padrão do `_ct_top` ([:1389-1390](../../src/world/voxel_world.gd#L1389)), e a varredura usa um scratch de 324 posições reusado do mesmo jeito. O que **não** entra no caminho quente é o que a primeira versão desta página previa: um `PackedFloat32Array` por `_emit_face` (§3.2). O que cresce é o **conteúdo** da malha, não o número de alocações: mesmo vértice, altura lida do cache por índice em vez de um `top_drop` escalar. |
| Como sei que ficou melhor? | Dois números, um de geometria e um de quadro. **Geometria:** `paredes_no_degrau=0` e `max_Δy_por_canto=0,000` no gate §5.1, e o perfil de níveis por coluna ao longo do canal. **Quadro:** `_mesh_worst_scan_us` e `mesh_frame_worst()` — o scan novo **cai dentro da janela que já media o velho**, então a comparação é antes/depois do mesmo instrumento, não uma régua nova. A leitura de custo que a casa aceita é essa: as 324 leituras por chunk incluem **324 chamadas de `gen.flow_at`** (que tem um `log()`, [`world_gen.gd:944`](../../src/world/world_gen.gd#L944)) e o `flow_at` por célula emissora **continua** para as células de meio — ou seja, o corte **acrescenta** leitura de correnteza, e o número do acréscimo vem da corrida, não desta tabela. Sem número de janela, nada disso é publicado. |

O que **sobe** com o corte é o contrário do que a perna 24 cobra: menos faces por frame (as paredes
internas somem), logo `tri` do mundo **cai**. Queda de triângulo é o efeito esperado, não colateral —
e é por isso que três pinos de geometria se movem (§7).

## 5. Gate

Runner da água: [`tests/water_world_test.gd`](../../tests/water_world_test.gd) com
`EXPECTED_CHECKS = 26` ([`:71`](../../tests/water_world_test.gd#L71)) hoje. A mudança acrescenta
**quatro** checagens, censo **26 → 30**, cada uma nomeando a premissa e imprimindo o número que a
decide. Uma checagem que não pode falhar é remoção de código adiada ([`AGENTS.md`](../../AGENTS.md)).

As quatro medem **malha**, não campo. O motivo é a regra 3 do ciclo de trabalho — reproduzir antes de
corrigir, e julgar o que o corte toca: a sonda do §3.1 já me deu os números do campo, e o que o dono
reclama é o que a GPU desenha. Cada checagem pede a malha pelo caminho que o runner da 26 já tem
(`build_chunk_mesh` + `_water_surface(mesh, w.water_material())`), e os vértices são de **mundo**:
[`_emit_face:1483`](../../src/world/voxel_world.gd#L1483) escreve `Vector3(float(gx) + corner.x, py,
float(gz) + corner.z)` sem offset de chunk, então um canto compartilhado por dois chunks tem a mesma
chave XZ nos dois — é isso que torna a checagem 2 possível sem recompor a malha inteira.

1. **`lamina_sem_parede_interna`** — nenhuma face lateral de água fica entre duas colunas molhadas.
   A porta é o próprio canal: [`:1503-1506`](../../src/world/voxel_world.gd#L1503) escreve
   `COLOR.b = 1.0` só nas laterais (`f != 4 and f != 5`), então cada grupo de 4 vértices com `b > 0,5` é
   uma parede, e as duas células que ela separa saem de `(round(x), round(z))` lidas por `water_lvlq`.
  face **interna** = vizinho molhado; face **de borda** = vizinho seco. Saída:
   `pares_degrau_no_mesh=136 paredes_internas_no_mesh=0 paredes_na_borda_no_mesh=N`. Vermelho esperado
   de hoje: `paredes_internas_no_mesh=136`, com `salto_q 4:136` — todo degrau entre colunas molhadas é
   **exatamente um bloco**, nunca meio, nunca dois
   ([`perfil_lamina_run2.out`](../evidence/agua-realista-29/perfil_lamina_run2.out), e `run1` igual).
   O `970` da sonda **não** entra como asserção: é *par coluna × direção* contado no campo (§3.3), outra
   unidade, e a igualdade entre as duas grandezas seria mentira de instrumento. A checagem imprime as
   duas rotuladas e assere só `paredes_internas_no_mesh == 0`.
   O que ela **não** prova: que a lâmina é contínua. Prova que a parede saiu. Continuidade é o 2.
2. **`canto_com_partilha`** — dois vértices que caem no mesmo canto da grade têm o mesmo `y`. A porta é
   `COLOR.r > 0,0`: com o §3.4, `r = _ws_n / 4` é positivo **exatamente** nos vértices do plano do topo
   (topo e aresta de cima da saia), e zero no resto. Agrupar por `(round(x), round(z))` e medir
   `max(y) - min(y)` sobre as chaves com ≥ 2 vértices. Saída: `cantos_no_mesh=N com_partilha=M
   max_diferenca_dy=0,000`, com o histograma da sonda (`cantos_por_n=1:273 2:402 3:285 4:3101`, sobre os
   129 × 129 cantos, `molhados=4061`) impresso ao lado como testemunha de que a média não foi chamada só
   nos cheios. Vermelho de hoje: `max_diferenca_dy=1,000` — são as arestas dos mesmos 136 degraus, cada
   uma com dois vértices no plano da sua própria célula. É a checagem que paga o medo registrado em
   [`voxel_world.gd:893-894`](../../src/world/voxel_world.gd#L893): sem ela, remover a parede abre janela
   para dentro do oceano e o vermelho do 1 vira verde por acidente. **Por isso ela não pode ser contada
   por quad** — `_quad_no_plano` exige quatro vértices no mesmo plano, e o corte justamente acaba com
   isso: a unidade desta checagem é o vértice e a sua chave XZ.
3. **`normal_segue_o_declive`** — o `ARRAY_NORMAL` de cada vértice de topo é a normal do quad que ele
   define, não a constante da face. Para o grupo `i0..i0+3` de um topo, a referência é
   `normalize(cross(v[i0+2] - v[i0], v[i0+3] - v[i0+1]))`, que é a fórmula do §3.5 e dá **exatamente**
   `(0,1,0)` quando as quatro alturas são iguais (verificado na ordem de `FACE_CORNERS[4]`
   ([`:19`](../../src/world/voxel_world.gd#L19): os cantos vêm `(0,0) (0,1) (1,1) (1,0)`, o ciclo é
   próprio e o produto vetorial sai com `y > 0`). Saída: `grupos_topo=N normais_tortas=0 inclinados=M`,
   com `inclinado` := `n.y < 0,999`. Vermelho de hoje: `inclinados=0` — nenhuma face de topo deste mundo
   inclina, porque o `py` era `float(gy) + 1 - recuo` e o `norms.append(Vector3(n))` de
   [`:1484`](../../src/world/voxel_world.gd#L1484) escrevia a normal da face. `normais_tortas` é zero nos
   dois lados e a assereção que decide o verde é `inclinados > 0`, senão a checagem não pode falhar.
4. **`perfil_do_canal`** — varre o eixo do rio e imprime, **nas duas leituras**, `niveis_distintos`,
   `degraus` (quebras entre colunas vizinhas) e `maior_salto`: uma no plano da lâmina (os `y` dos
   vértices de topo), outra no voxel de topo (o que a régua media antes do corte). A asserção é a
   desigualdade `niveis_na_lamina > niveis_no_topo_do_voxel`. É a régua que distingue "a malha parou de
   fazer escada" de "o leito é escada": a leitura de hoje é `boca niveis=5 degraus=10/100
   maior_salto=1,00`, e `maior_salto` **não** vai a zero nem deve — o degrau do leito fica, é relevo
   (§10). O que tem de cair é o degrau da **superficie desenhada**, e o que sobe é o número de níveis,
   porque altura de canto é média de quatro colunas e para de sair redonda. Vermelho de hoje: os dois
   lados da desigualdade são **iguais**, porque a superfície era `gy + 1 - 0,12` — um deslocamento
   constante não cria nível. O teto do degrau no plano vem da sonda: `ADJ pior_q=4 em_blocos=1.0
   par=1,8(32)->1,9(33)` e, sobre os cantos, `span_q 0:3899 4:147 8:11 12:4 pior_span_q=12` — ou seja, um
   canto pode ter as suas quatro colunas discordando em até **3 m** (os quatro casos são a beira do
   banco), e é exatamente aí que o `maxf` do §3.1 morde.

**O número que decide se a identidade do 2 é alcançável sem parede: `nao_soldavel=0`.** A sonda conta
as 136 faces de degrau entre colunas molhadas e pergunta, para cada uma, se a média das duas superfícies
cai abaixo do piso da célula de topo da mais alta — o caso em que o `maxf` morderia e os dois quads
discordariam. Devolve `soldavel=136 nao_soldavel=0`: **nenhuma** parede de degrau precisa do clamp para
ser soldável. Os quatro cantos onde ele morde (`com_clamp=4 fracao=0,00098`, `mordida_q 2:4`, média a
0,50 m do piso) são todos `mordida_bits 9:4` — bit 0 `(-1,-1)` + bit 3 `(0,0)`, par **diagonal**, sem
aresta compartilhada, nos quatro cantos `71,39 70,40 69,41 68,42` de uma mesma feição de margem. Um par
diagonal não tem quad que divida uma aresta com o outro, então a discordância neles não abre janela: o
`canto_com_partilha`, que é por **chave de vértice**, continua `0,000`. É essa a leitura que autoriza o
corte — sem ela, o §3.3 abriria 136 buracos no rio.

Re-derivações obrigatórias dentro do gate — não são checagens novas, são réguas existentes que o corte
muda de unidade, e cada uma tem de continuar podendo falhar:

- **`_water_attrs` em [`smoke_test.gd:838`](../../tests/smoke_test.gd#L838)**: a porta `r > 0.5` da base vira
  `r > 0.0` (§3.4). O contador `fora` ([`:842-843`](../../tests/smoke_test.gd#L842)) **não** se move por
  acidente: num bloco isolado os quatro cantos tocam uma única coluna molhada, então as quatro alturas
  são o mesmo número e o quad continua planar — `fora_do_plano=0` é a testemunha de que o canto não
  inventa declive onde não há vizinho.
- **`_quad_no_plano` em [`water_world_test.gd:629-668`](../../tests/water_world_test.gd#L629)**: o filtro
  `absf(v.y - plano) > 0.001` é a definição de "topo de célula" **de antes** do corte, e a lâmina acaba
  com ela — um quad com quatro alturas de canto não tem plano. A re-derivação é o predicado do §3.4:
  grupo de topo é o bloco contíguo de 4 cujos vértices têm `COLOR.b <= 0,5` **e** `COLOR.r > 0,0` e caem
  no retângulo de `c`. O `plano` pedido passa de filtro a **esperança impressa** (desvio máximo do medio
  dos quatro), porque é exatamente essa a grandeza que o corte altera.
- **`cor_tem_portador` ([`:1304-1309`](../../tests/water_world_test.gd#L1304))**: assere
  `esp <= 0.001` — os quatro cantos do quad concordando no `COLOR.a`. Com a correnteza média de canto, a
  concordância intra-quad **deixa de ser a propriedade** (dois cantos de uma mesma célula tocam conjuntos
  de quatro colunas diferentes) e a propriedade que fica é a que o §3.2 jura: os cantos **compartilhados**
  carregam o mesmo número. A re-derivação move a régua de `esp` intra-quad para a diferença de alfa sobre
  o mesmo par de chave XZ, com o `esp` intra-quad impresso como testemunha da interpolação — e mantém
  `a_rio > 0`, `a_lago == 0`, que é o que a checagem pagava desde o #67.
- **`superficie_move_vertice` ([`:1734-1747`](../../tests/water_world_test.gd#L1734))**: pede
  `n_plano == 4` contra `water_surface_y(c)` e `quad_no_plano_antigo == 0`. Com o corte, o primeiro vira
  "o grupo foi achado pela chave do item acima" e a comparação passa a ser **média dos quatro `y`**
  contra o plano publicado, com o desvio impresso; o segundo continua decidido por geometria real — num
  trecho de colunas iguais os cantos são coplanares, e é aí que a asserção ainda morde.
- **O literal `219968`** das duas pinagens (§7).

Sonda com janela (a única que pode dizer que a água mudou pixels e não abriu costura): o harness que a
perna já tem, [`.tools/_s29_view.gd`](../../.tools/_s29_view.gd) — caixa de 900 × 380 px, dois PNGs 0,6 s
apartados, sete enquadramentos (`graze`, `plana`, `boca`, `perto`, `pique`, `beira`, `espelho`) e o braço
de controle estrutural `agua_some` que **não desenha água**. Os braços deste lote são três, não dois:
`base` (árvore de hoje), `lamina` (corte aplicado) e `agua_some` (controle). A métrica é a mesma
(`fracao_ge3`), e o que ela prova aqui é que o corte **não tirou movimento** — não que o movimento é
bom. Isso é o §5.2.

### 5.1 e 5.2 — o que a janela mede e o que ela não pode medir

`fracao_ge3` conta pixels que mudaram ≥ 3 níveis entre os dois quadros. Uma lâmina contínua e um
mosaico de caixas podem dar o **mesmo** número: a métrica é de movimento, não de continuidade. Por
isso a prova visual deste lote tem um instrumento novo e ele é geométrico, não fotográfico:

- **`costura`** — dos PNGs do braço `lamina`, recorta a caixa e conta, por linha de varredura
  horizontal, quantas transições de luminância ≥ 12 níveis caem dentro da faixa de água. Um rio em
  escada tem uma transição forte por degrau (a borda clara da tampa contra a parede escura); uma
  lâmina tem o gradiente contínuo do declive. A régua é comparativa — `base` contra `lamina` no mesmo
  enquadramento — e **não** é gate: é testemunha. O gate é o §5.1, que é headless e determinístico.
- **`costura`, medido — a forma literal não discrimina, e a folha diz isso com número.** Seis
  corridas na mesma dupla de PNGs, todas arquivadas em
  [`../evidence/agua-realista-29/readback.md`](../evidence/agua-realista-29/readback.md) §8. A conta
  cru do §5.2 deu `precut 21 613` × `corte 22 982` transições — **contra** o corte. Alisando em 9 px
  sobre a média de dois quadros: `1 609` × `1 856`, com a diferença entre braços (247) abaixo do dobro
  da dispersão entre os dois frames do mesmo braço (233 → ×1,1), e `C` — a linha de emenda que a
  página pediu — morto em 2/380 nos seis casos. Causa: um limiar de 12 níveis em passo de 1 px conta o
  tremeluzir do shader (o próprio §5.1 mede `fracao_ge3 = 0,28`), e o braço cortado expõe mais água ao
  céu, logo treme mais. O que decide é a terceira grandeza da mesma folha, insensível à fase por
  construção: a **cauda escura** da histograma da água cai de 0,19577 para 0,16308 contra ruído interno
  de 0,00739 (**×4,4**), e o brilho junto (0,08737 → 0,06256) — as duas caudas encolhem ao mesmo
  tempo, desenho de uma folha só no lugar do alterna-claro-escuro. Por banda, **longe ×22,7**
  (16 752 → 9 090), **meio ×1,4**, **perto ×1,0**: a parede escura some onde o relevo tinha degrau,
  e o critério de "discrimina" é ≥ 2× a dispersão interna — `meio` e `perto` saem declarados *no
  limite*, não como sinal. Consequência para a redação desta página: `costura` continua testemunha e
  nunca vira gate, e o que ela autoriza dizer é *"a parede vertical saiu do pixel, na banda onde a
  escada estava"* — não *"as emendas sumiram"*.

E o que nada prova: o mandato de que headless não exercita o `RenderingDevice`
([`23-elevacao-visual-agua.md`](23-elevacao-visual-agua.md), repetido em cada sonda desta casa)
continua de pé. As quatro checagens do §5.1 dizem que a **malha** é uma lâmina; a sonda diz que o
**pixel** continua vivo. As duas juntas não dizem "o dono achou bonito" — isso é palavra dele.

## 6. O que NÃO fazer

- Não tocar em `Channel.COUNT` ([`aether_field.gd:9`](../../src/world/aether_field.gd#L9), vale 3),
  `FORMAT_VERSION` ([`tick_journal.gd:4`](../../src/persistence/tick_journal.gd#L4), vale 1) nem na
  projeção do `TickJournal`. Nada disso foi tocado, e a testemunha é o diff e não a frase:
  `git diff --name-only 3faeb30 -- src/world/aether_field.gd src/persistence src/ai native
  src/entities/wolf.gd src/world/block_defs.gd` devolve **vazio** nesta árvore.
- **Emenda desta passada, com a leitura na mão (2026-11-30):** a cláusula acima vale para a **lâmina**
  e não vale para a **perna**. A lâmina é mesher puro — nenhum `set_block`, nenhum voxel que entra ou
  sai — e isso tem número: as quatro assinaturas de terreno saem `divergentes=0/4` com
  `full`/`rel16`/`top`/`hist` byte a byte **iguais** no run do pré-corte e no do corte (linha 40 e
  linha 46 de `suite29_r2.out` e `w29_suite.log`, §7). O que mudou de geração nesta perna foram as
  duas eras **anteriores** ao corte, e cada uma subiu o portão de load: `GEN_VERSION`
  ([`world_gen.gd:26`](../../src/world/world_gen.gd#L26)) foi **5 → 6** (banco largo) e **6 → 7**
  (rampa do banco + corte lateral), e a versão entra na projeção
  ([`tick_journal.gd:36`](../../src/persistence/tick_journal.gd#L36) inclui `WorldGen.GEN_VERSION`).
  Consequência honesta, escrita no lugar da previsão: **os hashes do journal desta árvore não são os
  publicados na `main`** — por decisão de versão, não por vazamento de código de render, e o save
  antigo é recusado com mensagem ([`main.gd:1154`](../../src/main.gd#L1154)). Fica como **débito, não
  como feito**: nenhum par base↔perna com `--tick-journal=` nos dois lados foi corrido, então "a
  lâmina sozinha não move o hash" é estrutural (o corte não escreve mundo) e **não** medido.
- Não subir `MESH_BUDGET` ([`main.gd:28`](../../src/main.gd#L28), itens/frame) nem mexer em
  `MESH_FRAME_BUDGET_US` para que o scan novo caiba no quadro. Quatro dossiês já o proíbem.
- Não subir `GEN_VERSION` ([`world_gen.gd:26`](../../src/world/world_gen.gd#L26)) **por causa do
  corte**: a lâmina é mesher, ela não muda geração, e cada subida recusa todos os saves existentes.
  Esta perna já subiu duas vezes — 5 → 6 no banco largo, 6 → 7 na rampa e no corte lateral, ambas
  antes do corte e cada uma com a corrida que a pede (§6 acima e §7) — e a terceira não tem o que
  comprar. Quem mexer na rampa depois disto re-rome o censo de triângulo inteiro, não só o deste
  corte.
- Nenhum id de bloco novo nos `9…18` reservados
  ([`block_defs.gd:39`](../../src/world/block_defs.gd#L39)); nenhuma linha em `src/ai/`, `native/`,
  `src/entities/wolf.gd`, `src/world/block_defs.gd` — o veto de escopo da perna 23 ("só visual") vale
  aqui com mais força: isto é visual **e** geométrico, não é gameplay.
- Não escrever no fragment um segundo mecanismo de "esconder o degrau" (fade de alfa por distância,
  `discard` na parede, normal falsa). É gambiarra da classe que o dono já vetou, e ela esconderia o
  número do §5.1 em vez de o pagar.
- Não correr gate de timing com o jogo do dono aberto, nem com outra carga na máquina. A janela dele
  **fechou**: `pid 41884` não existe mais nesta máquina, medido às 16:23 UTC de 2026-11-29 com duas
  consultas independentes — `Get-CimInstance Win32_Process -Filter "Name like '%Godot%'"` e
  `Get-Process -Name '*Godot*'`, ambas vazias — e a segunda com **controle positivo** na mesma forma
  (`Get-Process -Name '*explorer*'` devolve `pid 4560`), que é o que impede a consulta vazia de ser
  instrumento mudo (a lição do #44/#56: testemunha que imprime constante não testemunha). A guarda se
  refaz por `ExecutablePath` antes de **cada** corrida de quadro, não uma vez por lote.
- Não reusar nome de log: testemunha é arquivo, e `-Out` com o mesmo nome pisa a do vermelho (#97 da
  26). Vermelho e verde saem com sufixo próprio e vão para `docs/evidence/agua-realista-29/`.

## 7. Consequências de versão e os números que se movem

| Número | Na `main` de `3faeb30` | Nesta árvore, **medido** | Testemunha (arquivo da pasta de evidência, linha) |
|---|---|---|---|
| `REF_TRIANGLES` ([`af_bakeoff.gd:59`](../../tests/af_bakeoff.gd#L59) → disco [`:73`](../../tests/af_bakeoff.gd#L73)) | **220 910** | **219 696** — −272 do corte, −1 214 da base | `b29_bakeoffA_out.txt` linha 14 `219696/219696`; `w29_bakeoff_C.log` linha 19 idem; a base é `git show 3faeb30:tests/af_bakeoff.gd` |
| `agua nao muda a malha` ([`smoke_test.gd:570`](../../tests/smoke_test.gd#L570) → disco [`:649`](../../tests/smoke_test.gd#L649)) | `220910` nos dois lados | `base=219696  espelho=219696  sessao=219696` — **a igualdade `espelho == sessao` continua sendo o que a checagem paga** | `w29_suite.log` linha 45 |
| o degrau entre a era 7 e a lâmina | — | `base=219968  espelho=219696  sessao=219696` **vermelho**, e verde no braço seguinte com o pin re-derivado | `suite29_r2.out` linha 40 contra `suite29_corte_a.out` linha 40 (os três braços `a`/`b`/`c` deram o mesmo) |
| `REF_BODY_SHA` ([`af_bakeoff.gd:76`](../../tests/af_bakeoff.gd#L76) → disco [`:97`](../../tests/af_bakeoff.gd#L97)) | `b26e09dd5434…` | **`5d23b65ebea2…`** — moveu-se na era 7 (rampa do banco), **não** pelo corte, e é **idêntico nos dois braços** | `b29_bakeoffA_out.txt` e `b29_bakeoffC_out.txt` linha 24; `w29_bakeoff_A.log` e `w29_bakeoff_C.log` linha 29 |
| assinaturas de terreno ([`smoke_test.gd:37-44`](../../tests/smoke_test.gd#L37) → disco [`:49-56`](../../tests/smoke_test.gd#L49)) | `1=476 3=6 4=161 5=313 7=68`, `rel16=f1fca48d…` | `1=484 3=6 4=163 5=313 7=58`, `full=beee6731…`, `rel16=250a1d40…`, `top=7225bb3a…` — moveram-se nas eras 6/7; **o corte não as toca** (`divergentes=0/4`, mesmos quatro valores antes e depois) | `w29_suite.log` linha 46; o pré-corte `suite29_r2.out` linha 41 traz a **mesma** linha |
| censo de `water_world_test` ([`water_world_test.gd:54`](../../tests/water_world_test.gd#L54) → disco [`:94`](../../tests/water_world_test.gd#L94)) | 16 | **36** (16 → 26 → 30 → 36 dentro da perna) | `w29_agua.log` linha 52 `36 checagens 0 falhas 29/29 testes concluidos 48.471 s` |
| hashes do journal | — | **movem por versão** (`GEN_VERSION` = 7 entra na projeção), não por este corte; par base↔perna **não** corrido (§6) | `w29_journal.log` `128 checagens 0 falhas 7/7 testes` |
| `mascara_de_onda_do_bloco_isolado` ([`smoke_test.gd:815`](../../tests/smoke_test.gd#L815)) | `verts=24 tri=12 mascarados=12 fora=0 verticais=16 g_max≈0,25` | `verts/tri/masc/fora/verticais/g_max` **iguais**, com a porta do `masc` re-derivada (§3.4) e `r=0.247..0.247` | `w29_suite.log` linha 59 |

Quarto re-pino de triângulo da perna, e ele **tem** corrida — a frase desta folha dizia "ainda não tem
número" e foi escrita antes da mesa. A escada medida: `214 448` (era 4) → `219 796` (rio, perna 26) →
`220 910` (banco largo, **publicado** em `3faeb30`) → `219 968` (rampa + corte lateral, era 7) → **`219
696`** (lâmina). Os degraus até `220 910` são da `main`; o de `219 968` não tem commit próprio — esta
perna não tem nenhum — e a sua única testemunha dentro do repositório é o pin velho que o vermelho
imprime (`suite29_r2.out` linha 40, `base=219968`); a corrida que o produziu vive em `.tools/`,
gitignored, que é o **#97** com nome. O degrau final é o deste corte e vale por três testemunhas
independentes: o par vermelho↔verde acima, a aritmética do gate (`pares_degrau_no_campo=136` →
`paredes_internas=0`, `laterais=209 → 73`, `vertices=15172 → 14628` — linha 39 de `gate29_lamina_red2.out`
e `gate29_lamina_verde2.out`, e hoje `w29_agua.log` linha 39) e os dois braços do bake-off no mesmo
número com o mesmo `corpo_sha256`. −272 = 136 paredes × 2 triângulos, e é por isso que o número fecha
sem vir de cabeça: nada mais no mesher mudou de contagem.

A mesa completa da árvore do corte, nove gates **serialmente** com o piso conferido antes de cada braço
(`w29_wait_*.log` imprimindo `godot_no_projeto=0` / `JANELA_LIVRE` nos nove): água **36 / 0 / 48,471 s**,
suíte **279 / 0 / 76,8 s**, reações **367 / 0 / 70,726 s**, física de blocos **16 / 0 / 29,983 s**,
bake-off **A 12 / 0** e **C 12 / 0**, RNG **27 / 0 / 3,255 s**, journal **128 / 0 / 8,276 s**, áudio
**84 / 0 / 8,715 s** ⇒ **961 checagens / 0 falhas**. O `EXPECTED_CHECKS` de reações continua **367**
([`aether_reactions_test.gd:162`](../../tests/aether_reactions_test.gd#L162)): a 29 não escreve naquele
runner, e a suíte ganhou uma checagem (278 → 279) por causa do pin, não do censo.

E uma face que a régua do **#60**/**#62** já tinha nomeado e que esta mesa reproduz na própria perna: o
`composta` do gate de orçamento passou por **10 105,38 / 9 952,30 ms** na mesa de bancada (`b29_*`) e
**11 117,86 / 11 106,56 ms** na bateria, contra o mesmo teto de `11 313,03` — os dois braços passaram
nas duas mesas, mas a folga caiu de ~1 300 µs para ~200 µs **sem linha nenhuma no meio**. As janelas
não se comparam, e a testemunha delas está nos `w29_carga_*.log`: um concorrente a 96–104 % de núcleo
(`QuantumEngine`, o app de áudio) em todas as amostras. Consequência de redação, que é regra da casa
desde 2026-11-25 (2): **o `composta` deste lote vale como grandeza contra o teto, não como comparação
entre árvores**, e quem publicar o número publica a janela com ele.

## 8. Ordem na fila

A fila serializada registrada em 2026-11-26 é **22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 28 → 13**, com a
26 já pousada (`6f63a18`). A 29 não é elo novo: é a continuação da perna da água, e o dono mandou
aplicar — a autorização é a dele, na própria conversa, para a forma. O preço, escrito antes do código:
**18** e **20** re-romeiam o gate nesta árvore (item 5 de "Branches"), e `tests/aether_reactions_test.gd`
já tem `367` checagens pineadas
([`:162`](../../tests/aether_reactions_test.gd#L162)) que um re-rome de triângulo não toca — a 29 não
escreve naquele runner, e se precisar escrever, o censo e o pin andam juntos.

O fork que a perna abriu e **não** é decisão desta folha continua com o dono: o `alcateia existe na
sessao real` da suíte ficou vermelho com o banco alargado (`pares_testados=10 maior_matilha_lida=1
separacao_tocas=49,7 m`) porque o rio novo moveu as colunas que `_spawn_home_point` escolhe. As duas
saídas — (a) fazer o spawn de um casal caber em `MATE_RADIUS = 8,0`, (b) nomear a premissa na checagem e
re-derivar a régua — são dele, e nada do corte de lâmina depende delas.

## 9. Commits atômicos previstos

Um assunto por commit, suíte verde entre eles, número no commit a que responde (mandato 6):

1. `Dossie 29: a agua e caixa por construcao — leitura do mesher, a lamina e o braco rejeitado` — só
   esta página e o índice de planos.
2. `Lamina de agua por canto: scan 17x17, quatro alturas no topo, parede so na borda com a terra` —
   `voxel_world.gd` (§3.1–3.3) + as quatro checagens novas em `water_world_test.gd`, com o vermelho do
   corte ainda não aplicado arquivado **antes** do verde.
3. `Interpolacao por canto do mask, volume e correnteza + normal pelo gradiente no mesher e no shader`
   — `voxel_world.gd` restante + `water_surface.gd` (§3.4–3.5) + a re-derivação de `_water_attrs`.
4. `Re-pino do tri com corrida e da janela: os tres bracos, base lamina agua_some` — os dois testes de
   pin e a evidência da sonda.
5. `Documentos do pouso da 29` — status, AGENTS, readback, manifesto.

`push` e `merge --no-ff` na `main` são palavra do dono, e publicação se confere com
`git ls-remote --heads origin`. Esta folha não autoriza nenhum dos dois.

## 10. O que este dossiê não fecha

- **Nenhum gate de fase** (mandato 4). Nada aqui diz que a água está "realista": diz que a lâmina passa
  a ser contínua por construção, e mede isso em quatro checagens. O adjetivo é do dono.
- O degrau **de leito** na boca do rio (`maior_salto=1,00`) fica de pé: é relevo, e a página do braço B
  (§3.6) diz qual número o reabre.
- A cor por tipo de corpo d'água em **regime dinâmico** — o escoamento muda o nível da coluna e o
  `COLOR.g` acompanha, mas `gen.flow_at` é tabela do gerador: água que nasceu de transbordamento não tem
  correnteza nenhuma no pano. Débito com dono: perna 26 §3.4, não paga aqui.
- As **Fases 3→5 da 23** (vento na vegetação, atmosfera, materiais dos blocos) e a **pauta 18** (grama
  e mato) continuam sem linha escrita, e nada da frase do dono sobre "textura, crescimento de mato,
  árvore, plantas" foi feito — a autorização explícita desta perna é **água**.
- O atraso do registro: esta página é a primeira de `docs/planos/` que a perna escreve, depois de os
  arquivos de código já existirem na árvore. Fica escrito como furo de processo da 29, não como
  regularização.
- Débitos anteriores da perna, ainda abertos: os caches de outras frentes (31 worktrees) não são meus,
  `.godot_velho_s29` é palavra do dono, `C:/tmp/aetherfall-base29` pede `git worktree remove`, e a
  re-derivação dos ponteiros de `voxel_world.gd` em `docs/planos/26…:70,543,675` e no índice continua
  devvida.
