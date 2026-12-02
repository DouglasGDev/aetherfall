# Vegetação viva (perna 30) — testemunhos das duas baterias e das três corridas do gate

Folha de evidência da **perna de código** `feat/vegetacao-viva-30`. A evidência da **pauta** — a sonda
de habitat que mudou o §6, o §9 e o #206 desta folha — mora em
[`../vegetacao-habitat-30/readback.md`](../vegetacao-habitat-30/readback.md) e não se confunde com esta.

Nada aqui é reescrito de cabeça: cada número abaixo foi colhido por `grep`/`awk` nos arquivos desta
pasta, e o comando que o colhe está impresso junto dele quando a contagem não é óbvia na linha.

## 1. As duas árvores medidas, e o que muda entre elas

| | bateria 1 | bateria 2 |
| --- | --- | --- |
| HEAD | `7454200a49e9c95f284e1da0dfba870ed895bde2` | `3bf62c3ad127234e16a8eafa1a20fd1714e2ee91` |
| `src_tree` | `c5e01466472d4e2dff6660a389ec9f1476983744` | **idêntica** |
| `tests_tree` | `ead8f1cb70e56e9c446e0e80cb910b76d045f8af` | `61d990a11e5cda17287663c7181f7f741a65d98e` |
| `porcelain_src_tests` (20 carimbos) | 0 | 0 |
| janela | 03:04:28 → 03:10:37 | 03:12:58 → 03:19:10 |
| nomes de `src`+`tests` tocados pela branch contra a base (`git diff --name-only ce29250 3bf62c3 -- src tests \| wc -l`) | **8** | **8** |
| nomes que mudam **entre** as duas pontas (`git diff --name-only 7454200 3bf62c3`) | — | **2** |

Os **8** nomes são `src/main.gd` (+79), `src/rendering/vegetation_fx.gd` (+429), `src/ui/hud.gd` (+13),
`src/world/vegetation.gd` (+887) e `tests/vegetation_world_test.gd` (+926), mais os três `.uid` das três
peças novas — cinco arquivos de código, três sidecars. A base da branch é `ce29250` (`git merge-base main
HEAD`), e é ela que autoriza a frase "nenhum arquivo de `src/` já existente foi reescrito por exclusão":
os quatro `+N / 0` acima, exceto `vegetation.gd`, que nasce do commit de adoção.

A diferença entre as duas pontas é **uma linha de documento** (o §5 da folha) e **o corpo de um método
do runner da vegetação** (`_test_disturbio_mata_a_coluna`, +7/−5). Prova por arquivo, não por adjetivo:
`diff` das listas de `md5=` dos dois carimbos `w30_stamp_vegetacao_antes.log` devolve **exatamente uma**
linha trocada —

```
< md5=ad1a06fd43fa05f9966a593448d280c1 bytes=42735 arquivo=tests/vegetation_world_test.gd   (bateria 1)
> md5=08cbdd99686d50fc3452353bd5b03922 bytes=42881 arquivo=tests/vegetation_world_test.gd   (bateria 2)
```

— e os outros **12** (`src/main.gd`, `src/ui/hud.gd`, `src/world/vegetation.gd`,
`src/rendering/vegetation_fx.gd`, `src/world/voxel_world.gd`, `src/world/water_sim.gd`,
`src/world/world_gen.gd`, `tests/smoke_test.gd`, `tests/aether_reactions_test.gd`, `tests/af_bakeoff.gd`,
`tests/water_world_test.gd`, `tests/block_physics_test.gd`) **byte a byte os mesmos** nas duas janelas.
É isto que autoriza dizer que os vermelhos de §3 abaixo são de janela e não de árvore: o runner que os
imprime (`tests/aether_reactions_test.gd`, md5 `b6170f67…`) não mudou, e nenhuma linha de `src/` mudou.

Cada passo tem carimbo `antes`/`depois` com HEAD, `src_tree`, `tests_tree`, `porcelain_src_tests` e os
13 md5 (`bat1_w30_stamp_<passo>_<antes|depois>.log`, `bat2_w30_stamp_...`). O veredito da guarda está no
diário: **10** linhas `VALIDO` em cada um dos dois diários (**20** nas duas baterias), `VOID` **0**, e
`HEAD` igual dentro dos 10 pares de cada lote.

## 2. Os dez rodapés, cada uma das duas janelas

Bateria 1 (`bat1_w30_serie_journal.log`, rodapé lido do log do passo — o diário desta corrida tinha o
rodapé **vazio**, face (a) do **#218**):

| passo | rodapé medido | exit | `script_error` | stderr |
| --- | --- | --- | --- | --- |
| vegetacao | `20 checagens 0 falhas 13/13 testes concluidos 28.208 s` | 0 | 0 | 5 B |
| suite | `== 279 checagens  0 falhas  75.8 s de teste ==` | 0 | 0 | 255 B |
| reacoes | `367 checagens 31 falhas 118.609 s` | **1** | 0 | 5 B |
| agua | `36 checagens 0 falhas 29/29 testes concluidos 46.709 s` | 0 | 0 | 5 B |
| blocos | `16 checagens 0 falhas 9/9 testes concluidos 33.921 s` | 0 | 0 | 5 B |
| bakeoff_A | `12 checagens 0 falhas 14.873 s` | 0 | 0 | 5 B |
| bakeoff_C | `12 checagens 0 falhas 14.996 s` | 0 | 0 | 5 B |
| rng | `27 checagens 0 falhas 3.224 s` | 0 | 0 | 5 B |
| journal | `128 checagens 0 falhas 7/7 testes concluidos 8.582 s` | 0 | 0 | 5 B |
| audio | `84 checagens  0 falhas  8.385 s` | 0 | 0 | 255 B |

Bateria 2 (`bat2_w30_serie_journal.log`, com o driver já consertado — o rodapé e a contagem de `FALHA`
saem no diário):

| passo | rodapé medido | exit | `script_error` | `falha_linhas` | stderr |
| --- | --- | --- | --- | --- | --- |
| vegetacao | `20 checagens 0 falhas 13/13 testes concluidos 27.448 s` | 0 | 0 | 0 | 5 B |
| suite | `== 279 checagens  0 falhas  75.2 s de teste ==` | 0 | 0 | 0 | 255 B |
| reacoes | `367 checagens 32 falhas 119.378 s` | **1** | 0 | 32 | 5 B |
| agua | `36 checagens 0 falhas 29/29 testes concluidos 46.336 s` | 0 | 0 | 0 | 5 B |
| blocos | `16 checagens 0 falhas 9/9 testes concluidos 33.689 s` | 0 | 0 | 0 | 5 B |
| bakeoff_A | `12 checagens 0 falhas 14.774 s` | 0 | 0 | 0 | 5 B |
| bakeoff_C | `12 checagens 0 falhas 14.912 s` | 0 | 0 | 0 | 5 B |
| rng | `27 checagens 0 falhas 3.430 s` | 0 | 0 | 0 | 5 B |
| journal | `128 checagens 0 falhas 7/7 testes concluidos 8.675 s` | 0 | 0 | 0 | 5 B |
| audio | `84 checagens  0 falhas  8.450 s` | 0 | 0 | 0 | 254 B |

Os **nove** censos da casa estão intactos nas duas janelas — 279, 367, 36, 16, 12, 12, 27, 128, 84 — e o
décimo é o novo: **20** do runner da vegetação, com `OK censo de checagens 20/20` e **20** linhas `OK`
no log (`grep -cE "^\s*OK" bat2_w30_vegetacao.log` = 20). `SCRIPT ERROR` é **0** em vinte passos;
o único exit **1** é `reacoes`, e a lista dele é a do §3.

## 3. Os vermelhos de `reacoes`, com nome e com par

| família | bateria 1 | bateria 2 | dono |
| --- | --- | --- | --- |
| `contrato` | 14 | 14 | **#38** |
| `extensao_pack_no_processo` | 8 | 8 | **#38** |
| `af_cache_determina_replay` | 5 | 5 | **#38** |
| `budget_do_oraculo` | 2 | 2 | **#38** |
| `budget_do_oraculo_nao_estoura_a_arvore` | 1 | 1 | **#38** |
| `dreno_nao_passa_do_teto_com_as_pecas_atomicas` | **0** (verde) | **1** | **#194** |
| `nenhum estouro de subtree no budget` | 1 | 1 | família **#20** |
| soma | **31** | **32** | |

`grep -oE "FALHA (contrato|extensao_pack_no_processo|...)" | sort | uniq -c` nos dois logs. Trinta dos
nomes são o **#38** — a `.dll` de `native/af_mind/bin/` é coberta pelo `bin/` do `.gitignore`, então em
worktree e em clone limpo ela não existe; **nenhum** é deste código, e a prova é a identidade de
`src_tree` do §1.

O trigésimo-primeiro é o trips, e ele não repete o braço entre as janelas:

```
bateria 1  FALHA nenhum estouro de subtree no budget | trips_solo=0 trips_matilha=1
bateria 2  FALHA nenhum estouro de subtree no budget | trips_solo=2 trips_matilha=1
```

É a mesma face que o pouso da 29 publicou (`solo=1` no pin, `matilha=1` no re-pino r1, `0/0` no r2),
com o guard de 400 µs e o `pid` do worker da janela do #217 a 26–107 % de um núcleo. Nenhuma das duas
árvores toca `src/entities/wolf.gd` (`git diff --name-only` vazios), então isto é a régua sem o piso do
próprio harness, não um defeito da flora.

O trigésimo-secondo é o **#194**, e a bateria 1 é o par verde dele:

```
bateria 1  OK   dreno_nao_passa_do_teto_com_as_pecas_atomicas | worst_frame_ms=14.53 teto_dreno_ms=30.38 budget=8.00 nivel=15.86 scan=5.41 commit=1.12 frames=35/256 janela_hitch=33.30
bateria 2  FALHA dreno_nao_passa_do_teto_com_as_pecas_atomicas | worst_frame_ms=17.49 teto_dreno_ms=35.37 budget=8.00 nivel=20.69 scan=5.46 commit=1.22 frames=40/256 janela_hitch=33.30
```

O frame do lote (**17,49 ms**) cabe no teto (**35,37**); o que estoura é a segunda cláusula — o teto
passa da janela de travada de **33,30 ms** — e o teto é montado com o `nivel` lido **naquela janela**:
**20,69** contra **15,86**, +4,83 ms. Na mesma bateria 2, o runner da água — que roda dez minutos
depois, na mesma máquina, com a mesma malha — mede o nível do próprio palco e fica verde com folga de
11,69 ms:

```
OK escoamento_paga_o_orcamento worst_frame_ms=15.83 teto_dreno_ms=21.61 budget=8.00 nivel=9.86 scan=2.78 commit=0.97 janela_hitch=33.30
```

Dois `nivel` (9,86 e 20,69) na mesma árvore, na mesma meia hora, são a régua do **#194** medida por
dentro: a grandeza que decide o veredito não é o frame, é a flutuação do nível entre estágios. Esta
perna **não** move teto nem toca `tests/aether_reactions_test.gd`.

## 4. Geometria e corpo: a cláusula "só visual" com três grandezas independentes

```
bat1/bat2 w30_suite.log    [PASS] agua nao muda a malha  base=219696  espelho=219696  sessao=219696
bat1/bat2 w30_vegetacao    OK desenhador nao escreve o mundo | triangles=219696->219696 | instancias=2553 frames=0+12
bat1/bat2 w30_bakeoff_*.log OBSERVACAO corpo_sha256=5d23b65ebea293e376d53e0f7b9710173568f36981e541a928aa8640cbe67034
```

O `corpo_sha256` é o **mesmo string** nos **quatro** braços das **duas** baterias, e é o `REF_BODY_SHA`
pineado pela perna 29 — a flora não adiciona, não remove e não move um voxel. Os triângulos estão
escritos em três lugares da suíte e batem com o número da era 7 da água.

| braço | bateria 1 | bateria 2 |
| --- | --- | --- |
| A | `composta=11052.84 teto=11313.03` | `composta=10972.14 teto=11313.03` |
| C | `composta=11043.41 teto=11313.03` | `composta=11054.02 teto=11313.03` |
| A / C `esper_max_frames` | 32/64 · 31/64 | 30/64 · 32/64 |
| A / C `worst_sim_ms` | 16,113 · 16,534 | 16,249 · 16,608 |

Quatro compostas abaixo do teto, com a folga mais fina de **259,01 ms (2,29 %)** — e o teto é o
`10 285,48 × 1,1` da **definição antiga** (span), razão pela qual isto não re-valida o corte da 24: é o
**#62** continua aberto. `dropped_ticks=0` nos quatro braços, `remeshes=52` e `edits_aceitas=30`
idênticos nos dois braços e nas duas janelas.

Passo de simulação, na suíte:

```
bateria 1  [PASS] nenhum tick perdido no teste inteiro  perdidos=0  pior passo=19.00 ms  tick=450
bateria 2  [PASS] nenhum tick perdido no teste inteiro  perdidos=0  pior passo=18.58 ms  tick=450
```

Ambos abaixo da régua de 25 ms da casa, com o `espalhamento_nao_estoura_o_passo` verde nas duas
(`dens=3 componentes=4 separacao=49.7 m`). A regra de 2026-11-25 (2) manda publicar a janela com o
número: os dois valores acima são das janelas 03:04–03:10 e 03:12–03:19 locais do mesmo dia, com a
máquina serializada e **92/89** amostras do amostrador trazendo o `pid` do worker (abaixo).

O custo do desenhador, na checagem que o colhe sem asserir (`instancias tem teto e numero`, última
coluna, campo `(colhido, nao asserido)`):

```
bateria 1  OK instancias tem teto e numero pools=4 teto_lido=4096 teto_publicado=4096 instancias=2553/2553 escritos=2553 alem_teto=0 | capim=669 samambaia=5 junco=884 musso=995 pior_us=10137 us_por_quadro=874.4 janela_us=33300
bateria 2  OK instancias tem teto e numero pools=4 teto_lido=4096 teto_publicado=4096 instancias=2553/2553 escritos=2553 alem_teto=0 | capim=669 samambaia=5 junco=884 musso=995 pior_us=5877 us_por_quadro=511.2 janela_us=33300
```

A **população é idêntica** nas duas — os mesmos quatro baldes, a mesma soma **2 553**, `escritos=2553`,
`alem_teto=0` — e o **custo não é**: **+72,5 %** no pico (`5877` → `10137`) e **+71 %** na média por quadro
(`511,2` → `874,4`) de uma janela para a outra, na **mesma árvore de `src`** (§1). As duas ficam **3,3×** e
**5,7×** abaixo da janela de travada de **33 300 µs**. Consequência: o número que a folha publica como
custo do desenhador é o da bateria 2, e o critério que reabre o braço B do §8 do dossiê — "este `pior_us`
estourar a janela" — tem de ser lido **por janela**, com a maior das duas testemunhas como pior caso.

## 5. Testemunha de janela, e o `.err` que não é desta perna

`bat*_w30_carga_<passo>.log`: **89** amostras na bateria 1 e **92** na 2, e **todas** elas trazem o par
de `pid=` da família do projeto — o lançador de 7 MB e o worker. Zero `sem-godot-no-projeto`, que é o
**#56** pago e a face que a 29 publicou como 70/81. As duas primeiras linhas de cada janela, verbatim:

```
bat1  AMOSTRA t=07:04:59 load=25% ram_livre=11449/32687 MB pid=55452 cpu=0% ram=7MB pid=11296 cpu=103% ram=119MB alheias= [CrossDeviceService:10872=113%] [QuantumEngine:14228=97%]
bat2  AMOSTRA t=07:13:28 load=26% ram_livre=11356/32687 MB pid=56284 cpu=0% ram=7MB pid=57092 cpu=100% ram=118MB alheias= [Qoder#1:39580=100%] [QuantumEngine:14228=94%]
```

O horário é local e o do amostrador é UTC (**#58**), motivo pelo qual o vínculo destas corridas é o
`MED_RUN pid=` + o `VALIDO` do diário, e não o relógio.

O stderr de **oito** dos dez passos tem **5 bytes** — só o BOM, nenhuma linha do motor. Os dois que
carregam o par de ruído de quit são `suite` (`12 ObjectDB instances were leaked at exit` /
`6 resources still in use`) e `audio`, e o número **não** é desta perna: a base selada da 29 tem o
mesmo par no mesmo passo
([`../agua-realista-29/p29_suite.err`](../agua-realista-29/p29_suite.err): `12` / `6`), a suíte das duas
baterias dá `12` / `6` **igual** com a branch inteira montada, e o runner da vegetação — que também
instancia a `main.tscn` real, com o estado e os quatro `MultiMeshInstance3D` vivos — fecha com
**5 bytes**. O par já está registrado como achado **medido e não atribuído** no status da casa. O que
mudou entre as janelas é o `audio`: `12`/`6` na bateria 1, `8`/`4` na 2 — e o script é o mesmo arquivo,
`git diff --name-only 7454200 3bf62c3` devolve **dois** nomes (a folha e o runner da vegetação) e
`git show <ponta>:tests/audio_test.gd | md5sum` dá `3ce87c86cbaace51aa951827b0664d28` nas duas. É
intermitência da própria contagem, não efeito da flora.

## 6. O gate em três corridas: o vermelho, o verde sem pin e o verde que vale

| arquivo | `MED_RUN` (verbatim, abreviado nos hashes) | rodapé | exit |
| --- | --- | --- | --- |
| `gate_r1.log` | `head=9fee8939… src_tree=36a45b83… tests_tree=9b771c91… utc=2026-12-02T06:54:53Z runner=tests/vegetation_world_test.gd` | `20 checagens 2 falhas 12/13 testes concluidos 32.997 s` | **1** |
| `gate_r2_green.log` | `head=9fee8939… src_tree=36a45b83… tests_tree=9b771c91… utc=2026-12-02T06:58:28Z runner=… modo=worktree-pauta-30` | `20 checagens 0 falhas 13/13 testes concluidos 28.044 s` | 0 |
| `gate_r3_green_pin.log` | `head=7454200a… src_tree=c5e01466… tests_tree=ead8f1cb… utc=2026-12-02T07:02:34Z runner=… modo=worktree-pauta-30 porcelain_src_tests=0` | `20 checagens 0 falhas 13/13 testes concluidos 27.990 s` | 0 |

r1 tem **23 113** linhas, mtime 2026-12-02 02:55:27 e **2 566** linhas `SCRIPT ERROR` — das quais **uma** é
a causa e **2 565** são consequência. A de causa, verbatim (`grep -c` dela no arquivo = **1**):

```
SCRIPT ERROR: Invalid assignment of property or key 'instances' with value of type 'int' on a base object of type 'MultiMesh'.
   at: VegetationFx.setup (res://src/rendering/vegetation_fx.gd:126)
```

As duas `FALHA` dele, verbatim, com o eco que fecha a cadeia causal:

```
FALHA instancias tem teto e numero pools=4 teto_lido=4096 teto_publicado=4096 instancias=2553/2553 escritos=0 alem_teto=0 | capim=669 samambaia=5 junco=884 musso=995 pior_us=4673337 us_por_quadro=399006.2 janela_us=33300 (colhido, nao asserido)
FALHA todos os testes devolveram true 12/13
```

É o Godot 3 dentro do Godot 4: `MultiMesh.instances` saiu do motor na 4 e virou `instance_count`. A
atribuição inválida mata o `setup()` na **primeira** iteração do laço de pools, antes dos três `append`, e
`_mm`, `_mmi` e `_pend_list` ficam **vazios** — o nó continua em `_physics_process` ([`:144`](../../../src/rendering/vegetation_fx.gd#L144))
marcando coluna, e cada marca estoura o array vazio. As **2 565** de `Out of bounds` são isso. As duas bases
discriminam o sítio sem parear linha a linha, e cada número abaixo tem o comando que o colhe:

```
grep -c "Out of bounds" gate_r1.log                                        -> 2565
grep -c "SCRIPT ERROR" gate_r1.log                                         -> 2566   (2565 + a de causa)
grep -c "get index '0' (on base: 'Array\[Array\]')"    gate_r1.log        -> 669    (_marcar, :287)
grep -c "get index '1' (on base: 'Array\[Array\]')"    gate_r1.log        -> 5      (_marcar)
grep -c "get index '2' (on base: 'Array\[Array\]')"    gate_r1.log        -> 884    (_marcar)
grep -c "get index '3' (on base: 'Array\[Array\]')"    gate_r1.log        -> 995    (_marcar)
grep -c "get index '0' (on base: 'Array\[MultiMesh\]')" gate_r1.log       -> 12     (_grava, :222, FRAMES_FX)
```

**669 + 5 + 884 + 995 = 2 553** de `_marcar` — os mesmos quatro números que a corrida verde imprime como
`capim=669 samambaia=5 junco=884 musso=995`, somando **2 553** uma vez e os **2 553** do `instancias=` da
mesma linha — mais os **12** de `_grava`, fechando **2 565**. Contar `index '0'` solto no arquivo devolve
**681**, porque as doze de `_grava` também são índice `0`, de outra base: a régua que esta folha passa a
exigir é o comando com a **base** dentro do padrão, não o índice nu (face do **#214**, e ela estava errada
na primeira versão deste parágrafo).

Com a atribuição morta, a coluna movida não tem onde cair: `escritos=0` contra `instancias=2553`, e
`pior_us=4673337` — **140× a janela de travada** de 33 300 µs e **603× o `pior_us` do verde** da mesma casca
(`7750`) — é o engine imprimindo o próprio erro, não o desenhador desenhando. Nos dois verdes o arquivo não
tem **nenhuma** linha `SCRIPT ERROR` (`grep -c` = **0** em r2 e r3). A contagem do eco é `12/13`, não
`10/13`: o runner tem **13** funções de teste, uma delas aborta, e as **20** checagens somam 5 de abertura +
12 de gate + 3 de fechamento.

**Por que o número de gate desta pasta é o de r3 e não o de r2:** r1 e r2 carregam **os três mesmos
identificadores de árvore** e devolvem vereditos opostos. O conserto que decide o par
(`mm.instances = 0` → `mm.instance_count = 0`) virou commit `6605f82` às **03:01:48** locais — três minutos
**depois** da corrida verde — e o runner de **20** checagens só entrou no ref em `7454200` (**03:02:24**):
o `tests_tree` das duas primeiras é `9b771c91…`, a árvore de `tests` da `main` **sem** o arquivo da
vegetação. O carimbo, portanto, descreve uma revisão que não contém a coisa corrida. Está escrito como
**#219** no §11 da folha; a régua que falta é o `MED_RUN` carimbar os **md5 dos arquivos de trabalho**, como
já fazem os `bat*_w30_stamp_<passo>_<antes|depois>.log` desta pasta (**13** por passo). r3 é a primeira
corrida com `porcelain_src_tests=0` **e** o rodapé dentro do commit que o carimbo nomeia — e é a que vale
para `7454200`, cujo `tests_tree` é `ead8f1cb…`.

Faltava dizer o que a re-leitura do pouso mostrou, e isso entra aqui, não no commit: **a bateria 2 também é
um verde dentro do commit que o carimbo nomeia, e na árvore exata da ponta.** O `MED_RUN` dos seus vinte
carimbos é `head=3bf62c3…` com `porcelain_src_tests=0` e o runner em md5 `08cbdd99686d50fc3452353bd5b03922`
(§1), e `3bf62c3` já contém os **926** linhas do runner — o passo `vegetacao` dela fecha
`20 checagens 0 falhas 13/13 testes concluidos 27.448 s`. A identidade das árvores se confere por git, não
por adjetivo: `git diff --name-only 3bf62c3 6b9d541 -- src tests` devolve **vazio** e os dois carregam
`src=c5e01466…`, `tests=61d990a1…` — as mesmas árvores do merge `7df37d5`. Ou seja: **r3** prende o número a
`7454200`, **bat2** prende o mesmo número à ponta medida, e o **§7** abaixo prende a bateria inteira ao
merge em clone limpo. Quem publicar o gate da vegetação cita o §7 e nomeia qual das três revisões carimba.

## 7. O pin em clone limpo do merge `7df37d5`

O débito que a folha deixava em §13.8 era este: nenhum número da perna tinha corrida em **clone limpo do
merge**. A série `pin30m_*` (23 arquivos nesta pasta: onze `*_runner.log`, onze `*_carga.log`, um diário)
roda em `C:\tmp\aetherfall-pin-30m` — `git clone` do repositório, `git checkout 7df37d5` detached,
`git status --porcelain` **vazio** — com `--import` frio como passo **1** e os dez gates depois, seriais,
entre **03:57:41** e **04:03:20** locais. O carimbo é o mesmo dos passos das baterias e é ele que quita a
cláusula do **#219**:

```
STAMP head=7df37d5f6b383f688a8d8152ca6ee6ac7f010a6a   src_tree=c5e01466472d4e2dff6660a389ec9f1476983744
STAMP tests_tree=61d990a11e5cda17287663c7181f7f741a65d98e   porcelain_src_tests=0
STAMP dll=ausente (furo #38: bin/ esta no .gitignore)
```

São as **mesmas** árvores de `6b9d541` (a ponta medida pelas baterias) e de `3bf62c3` — o merge não
acrescenta nada sobre o que foi corrido, que é o que `git diff --name-only 6b9d541 7df37d5 -- src tests`
vazio diz, agora com o rodapé dentro da revisão que o carimbo nomeia.

| passo | rodapé (verbatim, `pin_serie_journal.log`) | amostras com `pid` / cegas |
| --- | --- | --- |
| `import` | *(linha muda — ver o **#220** abaixo; o log tem 349 linhas, `SCRIPT ERROR` **0**, `ERROR` **0**, terminando em `[ DONE ] loading_editor_layout`)* | 4 / 0 |
| `vegetacao` | `20 checagens 0 falhas 13/13 testes concluidos 27.395 s` | 12 / 0 |
| `suite` | `== 279 checagens  2 falhas  75.9 s de teste ==` | 36 / 0 |
| `reacoes` | `330 checagens 11 falhas 53.631 s` | 25 / 0 |
| `agua` | `36 checagens 0 falhas 29/29 testes concluidos 46.946 s` | 23 / 0 |
| `blocos` | `16 checagens 0 falhas 9/9 testes concluidos 33.531 s` | 15 / 0 |
| `bakeoffA` | `12 checagens 0 falhas 14.847 s` | 6 / 0 |
| `bakeoffC` | **`12 checagens 1 falhas 15.725 s`** | 6 / 0 |
| `rng` | `27 checagens 0 falhas 3.466 s` | 0 / 0 |
| `journal` | `128 checagens 0 falhas 7/7 testes concluidos 8.825 s` | 3 / 0 |
| `audio` | `84 checagens  0 falhas  8.802 s` | 3 / 0 |

**O gate da vegetação fecha em clone limpo**, com as vinte linhas `OK` no arquivo (`grep -cE "^OK"
pin_vegetacao_runner.log` = **20**) e `SCRIPT ERROR` **0**. As três grandezas da cláusula "só visual"
repetem-se aqui, vindas de outros três arquivos: `triangulos=219696` e
`agua nao muda a malha base=219696 espelho=219696 sessao=219696` na suíte,
`corpo_sha256=5d23b65ebea293e376d53e0f7b9710173568f36981e541a928aa8640cbe67034` nos dois braços do bake-off
— **o mesmo corpo da perna 29** —, e `edits=0->0 pending_meshes=0->0 triangles=219696->219696` no desenhador.
O custo do desenhador segue colhido, não asserido: `pior_us=9293 us_por_quadro=802.9` contra a janela de
travada de `33300` µs — **3,6×** de folga, entre os `10137` da bateria 1 e os `5877` da bateria 2.

Os **14** vermelhos do pin somam-se dos três logs que os imprimem — `grep -ac '\[FAIL\]' pin_suite_runner.log`
= **2**, `grep -ac '^FALHA' pin_reacoes_runner.log` = **11**, `grep -ac '^FALHA' pin_bakeoffC_runner.log` = **1**
— e pertencem a três famílias conhecidas, mais o braço C do parágrafo seguinte. **Nenhum é da flora.** São
**onze** do **#38**: oito nomes no runner (**4** × `extensao_carrega_classe`, `extensao_pack_no_processo`,
`contrato_igal_ao_http`, `af_cache_determina_replay`, `budget_do_oraculo`) + o censo `330/367`, que é
consequência deles, + os **2** da suíte, com
`motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore` e o carimbo
`dll=ausente` logo acima; o `dreno_nao_passa_do_teto_com_as_pecas_atomicas` do **#194**,
`worst_frame_ms=14.26 teto_dreno_ms=34.35 budget=8.00 nivel=20.00 scan=5.29 commit=1.07 frames=32/256
janela_hitch=33.30` — o frame passa folgadíssimo e quem estoura é a segunda cláusula, agora a **quarta**
janela com `nivel ≥ 19,55` (29,81 / 31,52 / 32,20 / 33,88 na 29, 35,37 na bateria 2, 34,35 aqui); e o
`nenhum estouro de subtree no budget` da família **#20**, com `trips_solo=9 trips_matilha=0` — o maior
contador das cinco janelas desta perna, outra vez sem o piso do próprio harness na árvore de hoje.

**O braço C do bake-off voltou vermelho**, e isso fica publicado, não cortado:
`FALHA corte_nao_cobra_latencia_maior_que_o_pico composta=11660.94 teto=11313.03 mesh_ms=7186.36
mean_build_us=86049.6 span_us=204829.2 esper_max_frames=31/64` — **347,91 ms** acima do teto herdado,
enquanto o braço A da mesma janela fecha `composta=10990.91`. As seis corridas do mesmo par em três janelas
dão `11052,84 / 11043,41` (bateria 1), `10972,14 / 11054,02` (bateria 2), `10990,91 / 11660,94` (pin). A
dispersão de **688,80 ms** entre o verde mais barato e o vermelho (**6,3 %**) é maior que a folga do
critério, que é de **1,00 ms** — é exatamente o **#60** e o **#62** medidos na perna 24, agora com a face
inversa: lá o teto segurou em cinco braços e caiu no vermelho de árvore nova, aqui ele cai na sexta janela
da **mesma** árvore. `dropped_ticks=0` e `esper_max_frames` entre **29** e **31** de **64** nos dois braços,
então nada moveu o teto: quem decide é o dono da régua, com o par base↔corte corrido no instrumento novo.

**#220 — a última linha não-branca de um log do engine pode ser só uma sequência de escape, e o rodapé
que o diário colhe fica mudo para quem lê.** O conserto do **#218** — colher a última linha **não-branca**
em vez de `Select-Object -Last 1` sobre log que termina em linha branca — está aplicado no driver desta
série e colheu os dez rodapés de gate com número. No `import`, ele colheu **`\x1b[0m`**: o `--import` frio
termina com `[ DONE ] loading_editor_layout`, e a linha seguinte contém apenas o reset de cor que o
`Format-` do engine emite. `Trim()` não a considera branca, o diário a grava, e `cat` a imprime como
`RODAPE import: ` **vazia** — que é a cara do **#218** com a causa trocada. A testemunha é o byte:
`grep -a "RODAPE import" pin_serie_journal.log | od -c` fecha `i m p o r t : 033 [ 0 m \n`. Dono:
`tools/carga_por_janela.ps1` e o driver da bateria — a régua que falta é **desbastar as sequências de
escape antes de testar se a linha é branca**, não mais um passo no laço. O import não tem rodapé de teste
por natureza; o artefato dele é o log com contagem de `SCRIPT ERROR` e a sentinela final, como o **#215**
já decidiu, e foi assim que ele ficou registrado acima.

**A face nova do #217, na variante `-pids` do amostrador.** As linhas de carga deste pin dizem
`pid=56728:pid cpu=0% ram=7MB pid=51408:pid cpu=103% ram=121MB` — o sufixo `:pid` sai nos dois processos,
então a linha continua sem responder **qual deles é o worker**, que é a cobrança do **#217**; o rótulo que
falta é `launcher=`/`worker=`, não um `:pid` repetido. E o braço `rng` tem uma única linha
(`AMOSTRA t=- proj=… pids=51220,57028,53624,53544`, `t=-` e nenhum `cpu=`), com o diário registrando
`com_pid=0 cegas=0 tot=0`: **3,466 s** de corrida não cabem no intervalo de amostragem, então a testemunha
de janela desse braço é honestamente vazia — é ausência medida, não processo ocioso.

## 8. Índice do que está nesta pasta

`bat1_*` (71 arquivos) e `bat2_*` (71): os dez logs de passo, os dez `.err`, os vinte carimbos, os vinte
diários de amostrador (`w30_carga_*`), os dez de espera (`w30_wait_*`) e o diário da série.
`gate_r1.log`, `gate_r2_green.log` e `gate_r3_green_pin.log` são as três corridas do §6 — os dois verdes
entraram renomeados (`veg30_gate_r2.log`, `veg30_gate_r3_pin.log` na casca da primária) exatamente para não
pisarem um ao outro nem ao vermelho, que é a regra que o **#97** deixou. `pin_*` (23 arquivos) é a série do
clone limpo do merge, descrita no §7: os onze `pin_<passo>_runner.log`, os onze `pin_<passo>_carga.log` e o
`pin_serie_journal.log` — copiados com o prefixo justamente para não pisarem os `bat*_w30_*` que já têm o
mesmo nome de passo, pela mesma razão do parágrafo anterior. A soma é **170** arquivos com esta folha e o
`.gdignore` — o selo está em `artifacts.sha256` (**170** linhas, `sha256sum -c` com **170** `: OK` e **0**
`: FAILED`), cortado `ls -1A` menos ele próprio, **por último e de fora da pasta**; a pasta fica com **171**
nomes em disco porque o manifesto não se auto-sela (**#162**).
