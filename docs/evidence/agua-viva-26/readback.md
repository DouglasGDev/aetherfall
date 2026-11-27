# Evidência da perna 26 — rio vivo e escoamento

Duas mesas vivem nesta pasta. **§1–§5** são o gate nascendo vermelho na base `26c7f33` (HEAD `d087a96`,
nenhuma linha de `src/` escrita); **§6–§7** são o re-rome depois de `53d55e1` escrever o rio e de `4168a99`
trazer a perna 24 para dentro da árvore. As duas são testemunhas de revisões **diferentes** e os números
delas não se substituem — onde um literal de §1–§5 deixou de valer, §7 diz qual passou a valer e por quê.

Tudo aqui foi **lido dos logs desta pasta**, linha a linha. Nenhum número vem de memória nem de
corrida de outra perna. Horários são os que o `MED_RUN` imprime, em **hora local** — o furo **#58**
continua aberto (`med_run.ps1` grava local, `tools/carga_por_janela.ps1` grava UTC), então nada
desta pasta vincula corrida a janela de amostragem por horário.

## 1. A árvore medida, e o que ela **não** tem

| Fato | Lido com |
| --- | --- |
| branch `feat/agua-viva-rio-e-escoamento-26`, HEAD `d087a96` | `git rev-parse HEAD` |
| base da branch: merge de `main` = `26c7f33` (que é também `origin/main`) | `git rev-parse refs/heads/main refs/remotes/origin/main` |
| **nenhuma linha de `src/` escrita por esta perna** | `git diff --name-only main...HEAD -- src` devolve **0** arquivos |
| árvores do HEAD: `src` = `2e3e3622fa89736d394f79ed89a4e00cace66e9e`, `tests` = `0dc616493ca499d2ea818adaf1eb21a8bd7f9008` | `git rev-parse HEAD:src HEAD:tests` |

Ou seja: o `src` medido é **byte a byte o da `main`** — o vermelho abaixo não é defeito de
rebase nem de árvore em escrita, é a ausência das peças que o dossiê
[26](../../planos/26-agua-viva-rio-e-escoamento.md) §3 compra. O runner do gate
([`tests/water_world_test.gd`](../../../tests/water_world_test.gd), 874 linhas, md5
`e10d34aeef7aba5cf6913a874657016a`) ainda estava **fora do índice** quando as corridas rodaram;
ele entra no commit deste gate.

Comando de cada corrida, envolvido pelo runner de medição da casa
(`C:/Aetherfall/.tools/med_run.ps1` — gitignored, vive na árvore primária, que mata a árvore de
processos no prazo: regra 3 do contrato):

```
Godot_v4.7.2-stable_win64_console.exe --headless --path C:/Aetherfall/.qoder/worktrees/agua-viva-26 --script tests/water_world_test.gd
```

## 2. As quatro corridas e por que só a quarta é testemunha

| Corrida | Rodapé literal | `SCRIPT ERROR` | O que ela vale |
| --- | --- | --- | --- |
| [gate_vermelho_run1.log](gate_vermelho_run1.log) | `16 checagens 9 falhas 1/9 testes concluidos 10.458 s` | **0** | vermelho válido, mas a checagem 4 imprimia `a_lago=-1.000` — sentinela, não medida |
| [gate_vermelho_run2.log](gate_vermelho_run2.log) | `16 checagens 9 falhas 1/9 testes concluidos 11.147 s` | **0** | mesmo par, repetido (dispersão do instrumento: 0,7 s) |
| [gate_vermelho_run3.log](gate_vermelho_run3.log) | `16 checagens 9 falhas 1/9 testes concluidos 11.099 s` | **0** | **inválida como testemunha da checagem 4**: a string de formato saiu literal (`valores_unicos_no_grupo=%d ...`) — 11 especificadores contra 10 argumentos na linha de ausência |
| [gate_vermelho_run4.log](gate_vermelho_run4.log) | `16 checagens 9 falhas 1/9 testes concluidos 11.218 s` | **0** | **esta é a linha arquivada** |

O censo fecha nas quatro — `OK censo de checagens 16/16` — e o exit é **1** em todas, com
`timeout_morto=false`. O par run3↔run4 é a regra da casa aplicada ao instrumento: uma linha que
imprime o próprio `%d` não mediu nada, e o veredito dela não pode ser publicado. O rodapé não se
moveu entre as quatro (16/9/1/9), porque as mudanças foram no medidor, não no medido.

## 3. O censo 16 = 5 + 8 + 3, com a linha literal de cada um

De `gate_vermelho_run4.log`. As **oito** do gate são as do §5.1 da página; as cinco de abertura
existem para que o vermelho das oito signifique "peça ausente" e não "runner não subiu".

```
OK runner sem --tick-journal externo args=[]
OK instanciar unica main.tscn real
OK boot real concluiu lobos=5 fila=0 tick=0
OK tres mundos de prova da mesma semente gen sem malha  seed=20261116  sim_na_geometria=false  sim_no_escoamento=false  sim_no_custo=false
OK block_changed ouvido por este runner conexoes=2  consumidores_na_arvore=1
```

A linha do `block_changed` é a testemunha do débito que a 17 fechou: **um** consumidor em `src/`
([`block_update_queue.gd:35`](../../../src/world/block_update_queue.gd#L35)) mais a inscrição deste
runner = **2** conexões. Este gate é o **segundo** comprador do sinal, e o número diz isso antes de
qualquer linha de código.

As oito vermelhas, cada uma com a **causa nomeada** — nenhuma é "deu falso":

| # | Checagem | Motivo impresso (resumo da linha literal) |
| --- | --- | --- |
| 1 | `rio_e_canal_continuo` | `sem river_columns() nao ha conjunto de canal para caminhar` — o mundo só tem as cubas de `_basin` |
| 2 | `leito_nunca_sobe` | `sem thalweg_at nem downstream_of nao ha par para comparar` — relevo é `base - ruido` |
| 3 | `rio_nao_e_cuba` | `as cubas de _basin sao o unico agua do mundo, e nenhuma delas tem foz` |
| 4 | `cor_tem_portador` | `sem flow_at() o mesher nao tem o que escrever no COLOR.a e o canal continua constante` |
| 5 | `agua_entra_na_cava` | `cava_possivel=false sim=false: sem water_sim.gd nada escoe` |
| 6 | `agua_nao_sobe` | `a assercao de hoje e verdadeira por ausencia de movimento, nao por regra de nivel` |
| 7 | `escoamento_paga_o_orcamento` | `sem fila propria nao ha escritas por tick a contar, e o teto da perna 24 ainda nao mora nesta arvore` |
| 8 | `quiesce_esgota_a_agua` | `o quiesce de hoje drena block_updates e block_spawner apenas` |

As três de fechamento:

```
OK limpeza somente dos nós deste runner palco_livre=true
FALHA todos os testes devolveram true 1/9
OK censo de checagens 16/16
```

Cada checagem emite **exatamente uma** `_check` em qualquer caminho (vermelho por ausência, vermelho
por medida, verde), e é isso que faz o censo valer 16 no vermelho igual ao verde — o contrato que o
mandato 1 desta casa cobra antes de qualquer lote.

## 4. O que a checagem 4 mede, e é o **#67** na unidade da reclamação

```
medida aqui valores_unicos_no_grupo=1  amostra_lago=71,50 wy=26 topo=26.88 vertices_no_quad=10
sem_tinta=420 y_do_grupo=26.88..26.88 vertices_do_grupo=420
```

**`valores_unicos_no_grupo=1`** é o número: varrendo o **grupo inteiro** de água do chunk, o alfa do
`COLOR` tem **um** valor só em **420** vértices. Não é amostra de duas células comparadas — é a
constância do canal em todo o grupo, lida do array que a malharia produziu. O `sem_tinta=420` bate
com `vertices_do_grupo=420`: **nenhum** vértice de água tem `COLOR.r` diferente de zero na amostra
do lago, exatamente o que
[`voxel_world.gd`](../../../src/world/voxel_world.gd) faz ao escrever o alfa como constante no ramo
de água de `_emit_face`. O `topo=26.88` e a faixa `26.88..26.88` conferem o chão do instrumento:
`SEA_LEVEL (26) + 1 - WATER_TOP_DROP (0,12)` — a coluna de água parada do mar, plana, e por isso o
`y` não varia. A amostra é `71,50` (x,z), uma célula onde o relevo afunda abaixo do mar e a
geração pôs água.

Ocorre um detalhe de premissa que as duas primeiras corridas escondiam e precisa ficar escrito,
porque é o tipo de verde que não prova nada: uma coluna de água **coberta** não tem quad de topo
emitido — o mesher só emite face LIQUID quando o vizinho é `AIR` — então não há vértice de onde ler
o canal, e a leitura devolvia a sentinela `-1`. A checagem agora amostra só coluna com topo exposto
(`_water_top_exposto`) e, se não achar, confessa em vez de comparar sentinela.

## 5. O que esta pasta **não** afirma

- **Nada verde.** O verde das oito só existe depois dos commits de código (rio na geração, cor no
  mesher, `water_sim.gd`) e é outra corrida, noutra árvore. *(é a frase de `d087a96`: `53d55e1` escreveu
  o rio e as três do relevo passaram a verde — as **6** vermelhas restantes e o censo delas estão em §6.)*
- **Nada de tempo publicado.** A checagem 7 está vermelha por **ausência nomeada** —
  `MESH_FRAME_BUDGET_US=-1`, `mesh_frame_worst=NAO`, `diagnostics[water_flow]=NAO` — porque o teto
  da perna 24 mora em `perf/malha-orcamento-de-tempo-24` e ainda não pousou na `main`. Nenhum
  `worst_frame_ms` desta pasta é número de gate. *(leitura de `d087a96`; na árvore mergida o primeiro
  literal mudou de letra — §7 item 1.)*
- **Nada de shader.** Headless não compila shader; a prova de `SHADER ERROR 0` e do par de PNGs é a
  sonda com janela do §5.2 da página, ainda por correr.
- **Nenhum censo alheio tocado.** O gate vive em runner próprio, no precedente de
  `tests/block_physics_test.gd` da perna 17: o `EXPECTED_CHECKS` de
  [`tests/aether_reactions_test.gd:149`](../../../tests/aether_reactions_test.gd#L149) continua
  **364** nesta árvore (os **367** citados nos registros da perna 24 são da branch
  `perf/malha-orcamento-de-tempo-24`, não da `main` desta base) e o smoke não tem constante de censo
  — ele imprime a própria contagem em
  [`tests/smoke_test.gd:350`](../../../tests/smoke_test.gd#L350), lida na corrida do verde.
  *(leitura de `26c7f33`; com o merge `4168a99` a `main` trouxe o censo **367** dela e a prévia do
  §7.1 do dossiê passou a imprimir as três colunas de apoio — §7 item 3.)*
- A **stderr** destas quatro corridas não foi arquivada (`med_run.ps1` só grava o fluxo de erro
  quando `-Err` é passado), então as cinco falhas de extensão da 22 que todo clone sem `native/`
  mostra (**furo #38**) não aparecem aqui — nem podiam: este runner não instancia `AfMindOracle`.

O commit deste gate é `test/` puro: runner + `.uid` + estes quatro logs + o §5.1.1 da página. O
`artifacts.sha256` é gerado **por último**, depois de qualquer reescrita de log.

## 6. A mesa re-romedida, depois de `53d55e1` e do merge `4168a99`

Item 5 de "Branches": a `main` andou, a árvore resultante é outra revisão, número publicado é número
medido **nesta**. As onze corridas desta seção (`rerome26_*`) rodam na branch mergida e as sete
(`base26_7d44230_*`) num **clone limpo de `7d44230`** feito para ser a base nova — o clone da base velha
(`C:/tmp/aetherfall-base26`, em `24462e4`) deixou de ser comparador quando a 24 pousou, e foi refeito.

| Fato | Lido com |
| --- | --- |
| branch `feat/agua-viva-rio-e-escoamento-26`, HEAD `fa2ccb4` | `git rev-parse HEAD` |
| `main` local **e** remota = `7d44230` | `git rev-parse refs/heads/main` + `git ls-remote --heads origin refs/heads/main`, os dois iguais |
| merge da `main` na branch: `4168a99`, pais `dc98c62` e `7d44230` | `git rev-parse 4168a99^1 4168a99^2` |
| rio em `src/`: `src/world/world_gen.gd` **+333/−2** (309 → **640** linhas), `GEN_VERSION = 5` em `:9` | `git show 53d55e1 --numstat`, `wc -l`, `grep -n` |
| árvores do HEAD: `src` = `fe3987a46b587b8fc4a7d2decefd6c4a1d77c1ec`, `tests` = `f3d101835b3b039fccf26e2df3158737f2d24684` | `git rev-parse HEAD:src HEAD:tests` |
| runner do gate: 878 linhas, md5 `54072342934a4431cfc93b494e231708` | `grep -c "" ` + `md5sum` |
| janela serial 22:17–22:26 local, nenhum outro processo do projeto vivo | `Get-CimInstance Win32_Process -Filter "Name like '%Godot%'"` → **vazio** antes do lote |
| `SCRIPT ERROR` **0** em **todos** os 27 logs da pasta (os 18 desta mesa + os 4 do vermelho da mesa 1 + os 5 das réguas de §8) | `grep -c "SCRIPT ERROR" *.log` → nenhuma linha com contagem ≠ 0 |

### O gate da água na árvore mergida — 6 vermelhas com nome, 3 verdes com número

`rerome26_gate_agua.log`: rodapé `16 checagens 6 falhas 4/9 testes concluidos 10.092 s`, exit **1**,
`OK censo de checagens 16/16`. As três do relevo passaram a verde com o rio e imprimem a geometria:

```
OK rio_e_canal_continuo nascente=34,99 foz=71,44 celulas=249 saltos=0 alcancadas=249 componentes=1 thalweg_nascente=52 thalweg_foz=21 mar=true sem_fim=false
OK leito_nunca_sobe violacoes=0 passos=248 celulas=249 jusante_fora=1
OK rio_nao_e_cuba cubas=2044 canais_com_foz=1 cubas_com_agua=2044 celulas_de_canal=249
```

As cinco que faltam, cada uma com a peça ausente nomeada na própria linha: `cor_tem_portador`
(`a_rio=1.000 a_lago=-1.000` sobre `lago_vertices=420`, `sem_tinta=420`), `agua_entra_na_cava`,
`agua_nao_sobe`, `escoamento_paga_o_orcamento` e `quiesce_esgota_a_agua`. A assinatura impressa nelas é
a mesma em cinco e mudou de letra com o merge:

```
gen.river_columns=sim gen=5/5 sim.gd=NAO sim=0/3 FLOW_PER_TICK=-1 FLOW_QUEUED=-1 WATER_MIN_DEPTH=-1 MESH_FRAME_BUDGET_US=8000 mesh_frame_worst=sim diagnostics[water_flow]=NAO
```

A **gêmea** desta corrida, na árvore **antes** do merge `4168a99`, estava só em rascunho gitignored e foi
arquivada agora em [`rerome26_gate_pre_merge.log`](rerome26_gate_pre_merge.log): `pid=7676`, 21:53:47 →
21:53:58, exit **1**, `OK censo de checagens 16/16`, `SCRIPT ERROR` **0** e o rodapé

```
16 checagens 6 falhas 4/9 testes concluidos 10.074 s
```

As três verdes são byte a byte as mesmas (`celulas=249`, `passos=248`, `cubas=2044`) e os cinco vermelhos
também; o que difere é a sentinela do orçamento herdado — `-1`/`NAO` antes, **8000**/`sim` depois, porque a
ponta `99bbbde` da perna 24 entrou nesta árvore com o merge. É a testemunha de que **o vermelho era a fila
de água, não o relógio**: o veredito não se moveu com o pouso da 24, só a letra.

### As sondas do rio

```
setup_ms=45.4  gen_version=5  celulas=249          (rerome26_probe_river.log)
nascente=34,99 thal=52 flow=0.180 | boca=71,44 thal=21 flow=1.000  SEA=26
leito=21..52 corte_maximo=10 lamina=1..5 superficie_sobe_rio_abaixo=0 SEA=26
colunas_com_agua=2293  no_canal=249  fora_do_canal=2044  celulas_de_canal_sem_agua=0
relief_sweep_ms=18.3 soma_altura=655952 colunas=16384
leito: areia=139 capim=0 outro=110
celulas=249 bacia_abaixo_do_min=21 flow_no_piso=23 flow_no_teto=217   (rerome26_probe_floor.log)
centro=64,64 celulas_do_rio_no_disco_16m=0 celula_mais_perto=66,44 a 20.1 m   (rerome26_probe_spawn.log)
```

`soma_altura=655952` é o valor da base: fora da coluna de topo do canal o relevo não se moveu, e essa é a
testemunha de que o corte é local. O disco do spawn não toca o rio — a perna não ganhou nadador de
favor, e a cláusula da 14 continua falsificável.

### Os cinco runners de contrato, base contra branch

| Log | Base `7d44230` | Branch `fa2ccb4` | Literal que decide |
| --- | --- | --- | --- |
| `*_suite.log` | **278 / 2 / 66,7 s** | **278 / 2 / 63,6 s** | `agua nao muda a malha base=214448` → `base=219796`; `rel16=f1fca48dc6d1…` **idêntico** dos dois lados; `hist=1=491 3=6 4=145 5=313 7=69` → `1=478 3=6 4=159 5=313 7=68`; `divergentes=0/4` nos dois |
| `*_bakeoff_A.log` | 12 / 0 / 10,492 s | 12 / 0 / 10,750 s | `gen_ms=986.693 mesh_ms=5155.061 tri=214448 composta=8349.93 corpo=619e891c` → `1027.460 / 5241.992 / 219796 / 8517.78 / c81486d5` |
| `*_bakeoff_C.log` | 12 / 0 / 10,770 s | 12 / 0 / 10,350 s | `composta=8467.87` → `8283.36` (o braço que **desce** — o par A/C cerca a base) |
| `*_reacoes.log` | **330 / 9 / 41,882 s** | **330 / 9 / 41,196 s** | `FALHA censo de checagens 330/367` dos dois lados; base `no_chao=true andou=true`, branch `apoio=lamina andou=true em_agua=true bloco_de_baixo=8` |
| `*_block_physics.log` | 16 / 0 / 9-9 / 23,478 s | 16 / 0 / 9-9 / 23,396 s | `pousou_por_apoio=true stranded=0` idêntico — a fila da 17 não vê o rio |
| `*_rng.log` | 27 / 0 / 2,707 s | 27 / 0 / 2,811 s | `27/27` dos dois lados com `GEN_VERSION 5` na branch |
| `*_journal.log` | 128 / 0 / 7-7 / 6,485 s | 128 / 0 / 7-7 / 6,712 s | `128/128` — a projeção é a mesma peça; o mundo que entra nela mudou |

Os **nove** vermelhos do runner de reações são os mesmos nomes nos dois lados (`extensao_carrega_classe` ×4,
`extensao_pack_no_processo`, `contrato_igal_ao_http`, `af_cache_determina_replay`, `budget_do_oraculo`,
`censo de checagens`) — **#38**, `native/` fora do clone, nada do rio.

## 7. O que a mesa nova troca nas afirmações de §1 a §5

1. **O teto da 24 passou a existir nesta árvore.** Em §5 ele era ausência (`MESH_FRAME_BUDGET_US=-1`,
   `mesh_frame_worst=NAO`); na branch mergida é `MESH_FRAME_BUDGET_US=8000`, `mesh_frame_worst=sim`, lido
   **por nome** ([`tests/water_world_test.gd:248-257`](../../../tests/water_world_test.gd#L248-L257)). O
   vermelho continuou vermelho — `9 → 6` foi o rio entrando, não o teto — e a checagem 7 passou a dever o
   pagamento ao orçamento da 24. O motivo impresso dela foi re-linha em `fa2ccb4`
   ([:744](../../../tests/water_world_test.gd#L744)).
2. **A régua composta mudou de definição no meio da régua — o #62 em corrida.** §4 da página publicou
   base **10 643,4** → rio **10 310,3 / 10 457,0** somando `mean_us`; na árvore mergida os dois lados somam
   `mean_build_us` e o par passa a **8 349,93 → 8 517,78 (A)** e **8 467,87 → 8 283,36 (C)**. A frase "os
   dois braços abaixo da base" **não vale** nesta definição — o que vale é que os dois ficam a ≥ 24 % do
   teto herdado `11 313,03`, com `esper_max_frames` 27/64 (A) e 22/64 (C) contra 24 e 26, `dropped_ticks=0`
   nos quatro arquivos e `edit_mean_us` 121 552,8 / 136 485,4 → 125 221,2 / 113 683,5.
3. **Nenhum censo desta perna cresceu, e o número de referência é outro.** Base e branch em **330 / 367**:
   os **364** de §5 eram a base `26c7f33`; **367** veio com a 24 pelo merge. A suíte continua **278 / 2**
   exatamente nos dois lados, com as **2** falhas sendo o #38.
4. **O que não se troca: `worst_sim_ms` continua sem testemunha de janela.** Branch 13,832 (A) / 13,884 (C)
   contra base 14,044 / 14,560 — todos sob os 25 ms — mas o amostrador do **#31** não correu nesta janela,
   então os quatro valem como **grandeza contra o teto** e **não** como comparação entre árvores. O par
   vermelha↔verde da *mesma* árvore com o CPU do Godot nos dois lados continua débito.
5. **A afirmação de §1 "nenhuma linha de `src/` escrita por esta perna" é história da mesa 1.** Na mesa 2,
   `git diff --numstat 7d44230..HEAD -- src tests` devolve **seis** caminhos: `src/world/world_gen.gd`
   **+333/−2** (nenhum outro `src/`), `tests/aether_reactions_test.gd` +18/−4 (a premissa do apoio),
   `tests/af_bakeoff.gd` +11/−3 e `tests/smoke_test.gd` +19/−7 (as assinaturas re-pinadas), o runner
   +878/−0 e o `.uid` dele. A árvore `src` do HEAD é `fe3987a4…`, não `2e3e3622…`.

A mesa 2 entra em commits separados pelo que cada um responde: o runner e o `.uid` nasceram em
`7693eb1` (874/0) e cresceram em `53d55e1` (+6/−3) e `fa2ccb4` (+3/−2) até as 878 linhas do quadro
acima; o rio em `src/` é `53d55e1`; a premissa do apoio é `dc98c62`; `470c37b` carrega `docs/` +
evidência — os dezoito logs, §6/§7 daqui, §7.2 da página 26, a Rodada (19) do status e as âncoras
re-derivadas — e `004b820` carrega a conferência das três réguas contra a árvore commitada. O
`artifacts.sha256` é regenerado **por último** em cada um deles, depois de qualquer reescrita de log:
o manifesto desta árvore contra o de `470c37b` tem **29** nomes dos dois lados e **27** hashes
idênticos — os cinco velhos (.gdignore + os quatro do vermelho) entre eles — e os dois que se movem
são exatamente os dois arquivos que esta conferência reescreve, `readback.md` e `regua26_cites.log`.

## 8. As três réguas na árvore do rio, com o par da base

Item 7 do ciclo de trabalho: o bloco cresceu `src/world/world_gen.gd` (+333), `tests/smoke_test.gd`
(+19), `tests/af_bakeoff.gd` (+11) e o próprio status (+40 linhas), então **toda** citação de `arquivo:linha`
que aponta para dentro desses quatro arquivos envelheceu por translação. A régua de âncoras é o instrumento
que conta isso, e ela roda nos dois lados:

| Régua | Base `7d44230` (clone limpo) | Branch, ponta de `docs/` | O que a diferença é |
| --- | --- | --- | --- |
| `tools/check_doc_anchors.py` | **41** arquivos · 3 548 ponteiros · 215 rótulos · 4 240 links · **79** casos objetivos | **42** arquivos · 3 749 ponteiros · 216 rótulos · 4 457 links · **79** casos objetivos | **+1 arquivo** (esta página), **+201 ponteiros**, **+217 links** — o dossiê 26, a Rodada (19) e o registro do `AGENTS.md`. Os **79** casos são o **mesmo multiconjunto** dos da base: conferido por diferença de contagem por (arquivo-citador, alvo+motivo), devolve **zero** entradas novas e **zero** sumidas (`regua26_anchors.log` contra `regua_base26b_anchors.log`) |
| `tools/verify_plan_cites.py` (corpus de 53 → **55** arquivos) | 3 461 citações conferidas · **137** arquivos citados inexistentes · **0** números fora do arquivo | 3 660 · **142** · **0** | As **5** ausências novas são **todas** o mesmo caminho: `src/world/water_sim.gd`, citado por `AGENTS.md`, status, página 26, índice — e por esta página, que é a ausência que a régua conta contra si mesma (furo da casa: a frase que lista as ausências conta a si mesma). A peça que §3.5 nomeia e que esta perna ainda deve (tarefa 23 da mesa). Nenhum número saiu do arquivo |
| `tools/verify_plan_ids.py` na página 26 | — (a página não existe na base) | **166** identificadores em backticks · **20** ausentes em `src/`, `tests/` e `native/` | Os 20 são três classes, cada uma conferida no corpo da página: peças que ela declara comprar (`WaterSim`, `flow_per_tick`, `river_color`, `worst_writes`, `writes_last_tick`, `writes_total`, `setup_ms`, `generate_ms`, `relief_sweep_ms`), chaves do instrumento gitignored (`MED_RUN`, `mtime`, `decorrido_s`, `timeout_morto` — o `MED_RUN` está **dentro** de 23 dos 27 logs desta pasta, lido por `grep`), ids de outra perna ou rejeitados (`PLANT` = id 17 da 18, `WATER_RIVER` = o fork rejeitado no §3.3), e os cinco SHA de commit (`a8429aa`, `d087a96`, `dc98c62`, `fa2ccb4`, `dc97073`) |

As duas réguas de log arquivado foram **re-corridas depois dos dois commits de `docs/`** — `470c37b`, que
escreveu o §8, e `004b820`, que o conferiu contra a própria árvore — e é isso que as torna testemunha desta
árvore e não da anterior: `regua26_anchors.log` e `regua26_ids.log` saem **byte a byte iguais** aos da
corrida feita com a página ainda não commitada (o `diff` contra a saída nova devolve vazio), porque as
**189** linhas que esta página ganhou desde `fa2ccb4` (`git diff --numstat fa2ccb4 --` desta folha, o
número da árvore de trabalho) não escrevem nenhum ponteiro vivo. A de citações é a que mexe,
e mexe duas vezes: com o §8 escrito ela deu 3 662 / 142 contra os 3 660 / 141 arquivados, porque a frase
que nomeia a peça ausente se conta como ausência (+1) e os números velhos da atribuição, escritos na
forma `arquivo:NNN`, eram lidos como vivos (+2); ao reescrever aquela atribuição — o parágrafo logo
abaixo, que agora nomeia os números sem a forma de ponteiro — as duas citações caíram e a ausência ficou:
**3 660 / 142**, que é o da tabela. O número é fixo nesse estado: re-corrido uma segunda vez com a frase
já escrita, não se move. Número publicado é número medido na revisão publicada (mandato 3,
item 6 do ciclo), e aqui a revisão publicada são os commits de `docs/`, não a ponta de código.

### De quem é cada translação, medida nos três pontos

A régua conta *casos*, não *causas*. A causa se mede no arquivo, nos três pontos que a mesa usa: a base da
mesa 1 (`26c7f33`), a base nova (`7d44230`, com a 24 dentro) e a ponta.

| Alvo | `26c7f33` | `7d44230` | ponta | Quem moveu |
| --- | --- | --- | --- | --- |
| `src/world/world_gen.gd` (tamanho) | 309 | 309 | **640** | esta perna — `git diff --numstat 7d44230..HEAD -- src` devolve **uma** linha (+333/−2) |
| emissor do `COLOR` da água | linha 776 | **980** | 980 | o **pouso da 24** (`voxel_world.gd` foi 851 → 1 055 linhas); entre a base nova e a ponta o arquivo não perdeu **uma** linha |
| `pior passo=` na suíte | 389 | 389 | **395** | esta perna (`smoke_test.gd` 3 736 → 3 748) |
| `pack_pairs` na asserção | 443 | 443 | **449** | os mesmos +6 desta perna |
| `["planar e queda", …]` na `_steps` | 224 | 224 | **230** | idem |
| `diag["edit_mesh"]` no bake-off | 152 | **159** | **167** | a 24 primeiro (+39 no arquivo), esta perna depois (+8) |

Duas atribuições que esta folha publicava sobre si mesma caem dessa tabela, e os instrumentos delas são
diferentes — por isso vale escrever qual régua viu cada uma:

1. **O emissor do `COLOR` não se moveu nesta perna.** O texto anterior daqui atribuía a movência a "a 24
   e a 23"; medido entre `7d44230` e a ponta, `voxel_world.gd` é a **mesma árvore**, e quem levou o bloco
   de 776 para 980 foi o pouso da 24, antes desta mesa começar. É o caso que a régua de âncoras **não
   vê**: a linha 777 da ponta tem texto (`res.normal = normal`), então um ponteiro velho para 775-779
   sai verde e simultaneamente morto — a face objetiva do **#28**, que só a conferência alvo a alvo pega.
2. **Os números dos runners eram BRANCO, e a régua viu.** As linhas 153, 154, 345, 346 e 358 de
   `tests/smoke_test.gd`, e a 152 de `tests/af_bakeoff.gd`, estão **vazias** na ponta: essas caíram na
   classe BRANCO dos casos e por isso saem re-derivadas para 394-395, 449, 230 e 167 nesta passada. Mas
   na base nova as mesmas linhas tinham *outro conteúdo* — 345-346 era o comentário do `_finish`, 358 era
   o `_check("64 chunks gerados")`, 153-154 eram um laço de comparação —, ou seja: os números que as
   folhas carregavam já estavam errados **antes** desta perna e nenhuma régua os veria, porque estavam
   dentro do arquivo. A terceira classe re-derivada aqui é interna ao status (`2659`→`2699`,
   `2226/2228`→`2266/2268`, `2541`→`2581`), e essa o crescimento do próprio status causou.

O inventário vivo, para conferir sem re-derivar: **110** ponteiros de `world_gen.gd` em 15 arquivos do
corpus, **231** de `voxel_world.gd` em 13, **114** de `smoke_test.gd` em 17 e **24** de `af_bakeoff.gd`
em 5 — todos resolvidos contra a ponta, com os **79** casos objetivos da tabela de cima.

Uma armadilha desta passada, e é a classe do **#28** vista de cima: um número velho escrito **entre parênteses
para dizer "era assim na base"** ainda é lido pela régua como ponteiro se vier na forma `arquivo:NNN` ou
`:NNN` — as quatro primeiras re-derivações ficaram vermelhas como BRANCO exatamente por isso, e só saem dos
casos quando o número velho perde a forma de ponteiro (prosa corrida: "linha 152 naquela árvore") ou ganha
o prefixo de revisão (`36e842c:src/world/world_gen.gd:195-196`), que a regex não resolve contra a árvore de
trabalho. Registrar a leitura velha é obrigatório; escrevê-la no formato de ponteiro é contar ela duas vezes.

## 9. O eixo do tile e a fase de vértice, medidos antes de escrever o `feat/`

Sonda: `portador26_eixo.log`, corrida `--headless --script .tools/_s26_eixo.gd` com
`MED_RUN fim=23:50:53 decorrido_s=0.6 exit=0 timeout_morto=False`. O script é gitignored (`#25`/`#45`:
sonda descartável não entra no índice); o **log** entra, e é ele que sustenta as três decisões abaixo.
Corrida feita com o editor do dono vivo na mesa — os `0,6 s` são o `decorrido_s` do invólucro e valem
como grandeza do trabalho da sonda, não como comparação de timing entre árvores.

**Decisão 1 — o eixo dos quatro tiles é a bacia, não a correnteza.** A página dizia "por correnteza".
Medido sobre as **249** células do canal:

| Eixo | Distribuição | Consequência |
| --- | --- | --- |
| `flow_at` | quartis `[23, 6, 2, 218]`; 20 caixas `[23, 0, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 217]` | três tiles quase vazios, um com 87 % do rio |
| lâmina | `{1: 34, 2: 7, 3: 26, 4: 7, 5: 175}` | 70 % numa banda só |
| **`_accum`** | `min=15 max=6147`; 20 caixas `[2, 5, 5, 0, 5, 0, 5, 4, 5, 1, 5, 5, 25, 0, 3, 8, 16, 47, 64, 44]` | gradiente real de montante a jusante |

A causa está na fórmula, não no relevo: `flow_at` satura em `_accum ≥ 120 · e^(1/1,2) ≈ 276` e **217 das
249** já passaram. Degraus geométricos ×4 sobre `RIVER_MIN_ACCUM` — `[120, 480, 1920]` — dão
**`[21, 18, 39, 171]`** células nas quatro bandas: nenhum tile vazio, nenhum com 87 %.

**Decisão 2 — `COLOR.a` não entra no `vertex()`.** Um multiplicador de frequência por célula abre a
superfície entre vizinhos: **442** pares de células de canal no **mesmo** plano (`1,78` por célula),
Δcorrenteza máxima **0,1905**, **18** pares acima de 0,02 e **8** acima de 0,05, contra **0** pares
canal↔fora-do-canal no mesmo plano. Com `k = 1` a diferença de fase cresce **0,219 rad/s** e a abertura
máxima sai **10,4 mm** a 1 s e **62,6 mm** a 6 s. Amplitude por célula também não: o mesmo Δa sobre
`wave_amp 0,11 × h_max 0,4333 = 47,7 mm` dá degrau permanente de **9,1 mm**. Os três compradores de `a`
são, portanto, de `fragment()`.

**Decisão 3 — `celulas_de_canal_sem_agua=0` e o eixo da borda.** A sonda confirma que nenhuma célula do
traçado ficou seca depois do corte do §3.2 (o risco que a checagem 4 nomeia), e que a borda rio/lago não
produz par de mesmo plano — ou seja, a junta que a correnteza poderia abrir é interna ao rio, e é ela que
a decisão 2 fecha.

## 10. As três réguas depois da unidade e das duas premissas corrigidas

O §8 publicou as réguas na ponta de `docs/` anterior (`004b820`: **3 749** ponteiros · **4 457** links ·
**3 660** citações conferidas · **142** arquivos citados ausentes · **0** fora do arquivo · página 26 com
**166** identificadores e **20** ausentes). Depois disso esta passada escreveu código de teste (`8c2efa7`)
e reescreveu §3.4, §3.7 e §5.1 da página 26 mais esta folha, então os números voltaram a ser hipótese até
serem re-corridos na árvore de trabalho — é o item 6 do ciclo, não um acréscimo de contagem.

| Régua | Esta árvore | Delta contra o §8 | O que o delta é |
| --- | --- | --- | --- |
| `tools/check_doc_anchors.py` | **42** arquivos · **3 751** ponteiros · **216** rótulos · **4 473** links · **79** casos objetivos (`regua26b_anchors.log`) | **+2 ponteiros**, **+16 links**, **0** casos novos | as ligações vivas que a prosa nova escreveu (`voxel_world.gd:196` no lugar de `:156`, `voxel_atlas.gd:36`, os dois ponteiros do `_emit_face` e os quatro logs que a linha 10 da mesa do §9 nomeia). Os **79** casos são o mesmo multiconjunto do §8, conferido agora: as 79 linhas de caso de
`regua26_anchors.log` e as deste `regua26b_anchors.log`, ordenadas e comparadas por `diff`, devolvem
**zero** linhas de diferença — nenhum caso novo, nenhum sumido, e a comparação por (arquivo-citador,
alvo+motivo) contra a base já estava no §8 |
| `tools/verify_plan_cites.py` (mesmo corpus de **55**) | **3 662** conferidas · **142** ausentes · **0** fora do arquivo (`regua26b_cites.log`) | **+2** conferidas, **0** ausências, **0** fora do arquivo | **atribuído por medida, não por inferência**: o corpus re-corrido com os dois arquivos desta troca substituídos pelas cópias de `git show 8c2efa7:` — escritas na **mesma pasta** com nome temporário, para as ligações relativas resolverem como resolvem — devolve **3 660 / 142 / 0**, isto é, exatamente os números do §8. As cópias temporárias saíram antes do commit e não estão no índice |
| `tools/verify_plan_ids.py` | página 26: **170** identificadores · **21** ausentes; esta folha: **64** · **25** (`regua26b_ids.log`) | **+4** tokens e **+1** ausente na página (o §8 media **166 · 20**) | o ausente novo é `river_band`, a peça que o §3.7 declara comprar e que `grep -rn river_band src` devolve **0** nesta árvore. A régua só o viu porque o parágrafo novo o escreve como token puro — citá-lo como `WorldGen.river_band(x, z)` escapa do padrão, que é a face do **#28** no identificador |

Duas coisas ficam registradas como limite do instrumento, não como verde:

1. **+2 conferidas na régua de citações não significa "duas citações novas boas"** — significa que dois
   números de linha entraram na forma que a regex resolve e caíram dentro do arquivo. A conferência alvo a
   alvo continua sendo a que decide se o ponteiro aponta para o que a frase diz, e foi ela que mexeu em
   `voxel_world.gd:156 → :196` (a linha 156 naquela árvore era outra coisa).
2. **A régua de ids é um contador de forma.** Os **21** ausentes da página 26 continuam nas três classes do
   §8 (peças que a página declara comprar, chaves do gitignored, ids de outra perna ou rejeitados, SHA de
   commit), e a folha soma **25** porque carrega três hashes de arquivo além dos cinco de commit. Nenhum
   deles é defeito de execução, e nenhum deixa de ser checado por estar fora da lista: `river_band` esteve
   ausente da lista até esta passada, existindo igualmente como dívida.

## 11. O `feat/` do item 4 — o portador de cor escrito, e as cinco medidas que ele pagou

A árvore é a de `12bbb5d` com os cinco arquivos de `src/world/` tocados e **nenhum** de `tests/`:
`block_defs.gd` +21/−2, `voxel_atlas.gd` +61/0, `voxel_world.gd` +27/15, `water_surface.gd` +53/8,
`world_gen.gd` +24/0 — **+186/−25** por `git diff --numstat`. O contrato de 16 checagens não se moveu
porque o elo não compra checagem nova: ele compra a que o `test/` já tinha escrito vermelha,
`cor_tem_portador`, cujo motivo era o alfa morto do **#67**.

### A checagem que este elo paga

```
OK cor_tem_portador a_rio=0.176 a_lago=0.000 esp_quad=0.000 vertices_no_quad=4 grupos=4 flow_at=0.180 …
```
(`feat26_gate_agua.log`, rodapé `16 checagens 5 falhas 5/9 testes concluidos 13,544 s`.)

O que é asserção está no corpo do runner: os quatro cantos do mesmo quad (`vertices_no_quad=4`), `a_rio > 0`,
`a_lago == 0`, a **dispersão dentro do quad** `esp_quad ≤ 0,001` e rio≠lago. O `flow_at=0.180` ao lado do
`a_rio=0.176` é testemunha impressa, não asserção — e a diferença entre os dois é **um byte** do canal:
`COLOR` é um `PackedColorArray`, um byte por componente, então a correnteza chega ao shader quantizada em
1/255 (0,176 = 45/255). A cláusula do §3.4 é a regularidade dentro do quad, e é `esp_quad=0.000` que a decide.

As cinco vermelhas que sobram são 5–8 mais o resumo `todos os testes devolveram true`, todas com
`sim.gd=NAO  sim=0/3  FLOW_PER_TICK=-1  diagnostics[water_flow]=NAO` no mesmo rodapé — é o item 5, e este
elo não as toca.

### O atlas, provado byte a byte e não por argumento

```
tiles 0..22: pixels=5888 diferentes=0
banda 0 -> tile 23 (topo) / 23 (base) / 23 (lateral)      …  banda 3 -> tile 26 (topo) / 26 (base) / 26 (lateral)
sem banda -> tile 9  banda -1 explicito -> 9
grama com banda -> tile 0 (o parametro nao toca bloco nenhum de terra)
canal=249 pop_bandas=[21, 18, 39, 171] fora_de_0..3=0
tile 23: borda_solta=0 media=(0.0341,0.1498,0.2345,0.7196) distintos=55    …    tile 26: borda_solta=0 media=(0.0078,0.0727,0.1573,0.7199) distintos=45
dist(9,23)=0.1211 … dist(23,24)=0.0271 … dist(25,26)=0.0450
```
(`feat26_tile_probe.log`.) A linha que fecha a objeção de "mexer no atlas troca a textura de tudo": a sonda
re-pinta o atlas **velho** na mesma `ATLAS_SEED`, chamando os 14 pintores na ordem que eles tinham, e compara
pixel a pixel contra a textura nova nos 23 tiles que já existiam — 5 888 pixels, **zero** diferentes. É por
isso que os quatro pintores entram por último (§3.7): cada pintor consome o conveyor do RNG, e inserir no
meio da sequência seria o **#68** pela frente do aleatório.

`pop_bandas=[21, 18, 39, 171]` são os mesmos quatro números da sonda de eixo do §9 — o mapa banda→tile não
re-misturou as células — e `fora_de_0..3=0` diz que nenhuma célula de canal caiu fora dos quatro degraus. As
médias aprofundam monotonicamente de 23 para 26 em R e G, o alfa fica em 0,720 ± 0,001 (a opacidade não
mudou contra o tile 9: `dalpha ≤ 0,0029`) e a distância de cor mais curta entre tiles vizinhos é 0,0271, isto
é, o degrau mais fino ainda é distinguível do degrau acima. O `borda_solta=0` nos quatro é o selo local do
**#68**; o vazamento entre tiles do atlas continua aberto e é do dono do repositório.

### A suíte: o que se moveu é o que devia mover

```
== 278 checagens  2 falhas  75.3 s de teste ==
[PASS] material_da_agua_e_shader   shader=true  surface=1  declarados=21  gravados=19  sem_fonte=0
[PASS] agua nao muda a malha       base=219796  espelho=219796  sessao=219796
```
(`feat26_suite.log`, contra `rerome26_suite.log` da mesma árvore: **278 · 2 · 65,3 s** com `declarados=17
gravados=15`.) O censo não se move — nenhuma checagem nova foi escrita. As duas vermelhas são as mesmas do
`rerome`, ambas `motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore` (**#38**), e zero
`SCRIPT ERROR`. O que se moveu é a lista de uniformes: **+4 declarados, +4 gravados, `sem_fonte=0` nos dois
lados**, que é exatamente a cláusula do §3.1 — nome gravado sem declaração correspondente na SOURCE é no-op
silencioso, porque headless não compila shader nenhum para avisar. E `agua nao muda a malha` continua
219 796 nos três braços, o número que a página 23 escreveu para o re-rome de 17 e 18 não acharem triângulo
deslocado por causa alheia.

### O gate de malharia da perna 24, pareado na mesma janela

Oito corridas, braços alternados, uma janela só (`feat26_pareo_A_base_1.log` … `_C_feat_2.log`), com o
amostrador ligado sobre a sequência inteira (`feat26_janela_pareo.log`):

| # | braco | árvore | composta | Δ vs base do par | mesh_ms | Δ | mean_build_us | esper_max_frames |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | A | base `12bbb5d` | 7 385,66 | — | 4 623,34 | — | 53 121,6 | 20/64 |
| 2 | A | feat | 7 395,85 | **+0,14 %** | 4 659,33 | +0,78 % | 52 625,4 | 20/64 |
| 3 | A | base | 7 520,38 | — | 4 748,97 | — | 53 296,3 | 20/64 |
| 4 | A | feat | 7 553,39 | **+0,44 %** | 4 617,99 | −2,76 % | 56 449,9 | 22/64 |
| 5 | C | base | 7 392,64 | — | 4 609,41 | — | 53 523,6 | 20/64 |
| 6 | C | feat | 7 583,53 | **+2,58 %** | 4 633,45 | +0,52 % | 56 732,3 | 21/64 |
| 7 | C | base | 7 817,95 | — | 4 873,11 | — | 56 631,6 | 24/64 |
| 8 | C | feat | 7 814,23 | **−0,05 %** | 4 800,84 | −1,48 % | 57 949,8 | 23/64 |

As oito fecham `12 checagens 0 falhas`, com `triangles_boot=219796`, `triangles_lote=219832` e
`corpo=c81486d5fdb6bf46` **idênticos** nos dois braços e nas duas árvores: o portador de cor não mudou
geometria nem corpo do mundo. É este par que autoriza a frase, e não a nona corrida:

```
FALHA corte_nao_cobra_latencia_maior_que_o_pico  composta=11368.00 teto=11313.03 mesh_ms=6770.37 mean_build_us=88416.1
```
(`feat26_pareo_A_feat_sempar.log`, 00:27.) **A mesma árvore, quatro minutos depois, devolveu 7 395,85** — um
fator de ×1,54 entre janelas, quando a folga do critério contra o teto herdado é de 1,00 ms. Isso é o
**#60** com caso medido, e a face nova dele: a corrida vermelha **não tem braço base na mesma janela nem
amostrador ligado** (o amostrador começou às 00:31:38), então ela não tem o que o #60 exige — o par
(corrida, janela amostrada) dos dois lados — e por isso ela não decide nada. O **#58** aparece junto: as
amostras do amostrador são UTC (`t=04:31:59`) e o `MED_RUN` é hora local (`inicio=00:31:55`), então o
pareamento aqui foi feito por **sequência de `pid`**, não por relógio — 43 amostras viram o processo do
projeto vivo (`t=04:31:38Z…04:36:03Z`, que cobre também a sonda de faces das 00:36 locais), `load=2…72 %`,
um motor por corrida, e `QuantumEngine`/`Qoder`/`CrossDeviceService` presentes em todas as janelas sem que
nenhum deles seja nosso para calar. O teto de 11 313,03 ms continua sendo o da
definição antiga da régua (**#62**) e nada deste elo o moveu; o que se publica é o par, não a folga.

### As quatro perguntas do AGENTS, cada uma com o número da sonda

`feat26_faces.log` — a sonda que percorre o grid com o predicado do mesher, para a pergunta três não ser
estima:

```
agua celulas=13447 faces_emitidas=2320 colunas_distintas=2293
banda por_coluna=0.5 us (2293 chamadas)  flow por_coluna=0.5 us  soma_por_varredura=2397.1 us
projectado_no_mesh faces×banda + colunas×flow = 2411 us = 2.411 ms de um boot de 4600 ms (0.0524 %)
```

- **Roda por frame, por tick ou às vezes?** Nenhuma das duas: `river_band` é chamada dentro de
  `_mesh_level`, uma vez por **face de água emitida**, e `flow_at` uma vez por **coluna** cujo primeiro face
  saiu — o boot malha 64 chunks, o lote do bake-off remalha 52.
- **Quantas entidades são alcançadas?** 2 320 faces e 2 293 colunas, medidas, num mundo com 13 447 células
  de água. Fora do canal, `river_band` devolve `-1` e o tile continua sendo o 9 de sempre.
- **Aloco no caminho quente?** Não: `river_band` lê `_thal`/`_accum` por índice e devolve `int`, `flow_at`
  devolve `float`; nenhuma `Packed*Array` nova por face, nenhum `Dictionary` novo — o `Vector3` de
  `water_flags` substituiu o `Vector2` que já existia e continua lido uma vez por bloco.
- **Como sei que ficou melhor?** Não publiquei "ficou melhor": publiquei "não ficou pior", que é o que o par
  mede. A conta projetada (2,411 ms em 4 600 ms = **0,05 %**) e o Δ medido do par (**≤ 2,6 %**, oscilando
  para os dois lados) são a mesma resposta vinda de dois instrumentos diferentes.

### O que §11 **não** afirma

1. **Nenhum pixel.** `SHADER ERROR 0`, o par de PNG do mesmo enquadramento e o "parece rio" são o §5.2 da
   página e ainda não correram nesta árvore — é o item 6, e a sonda do tile confere o **índice** que
   `tile_for` devolve, não a cor que a janela mostra. Headless não exercita o `RenderingDevice`.
2. **Nenhuma das cinco vermelhas restantes é tocada aqui.** Elas pedem `src/world/water_sim.gd`
   (`sim.gd=NAO`), que é o item 5.
3. **As três réguas não foram re-corridas nesta árvore.** Consequência já escrita: `river_band` e
   `RIVER_BAND_STEPS` deixaram de ser ausências na `verify_plan_ids.py` da página 26, e o §10 acima carrega
   **21** ausentes contados na árvore do `test/`. Re-correr é item 6, e o número velho não vale para a
   árvore nova — é o item 6 do ciclo de trabalho, não uma economia.
4. **O teto de 11 313,03 ms não foi re-baseado** (**#62**) e a dispersão entre janelas medida aqui (×1,54 na
   mesma árvore) é testemunha contra a régua, não a favor do corte.

## 12. O `feat/` do item 5 — a fila escrita, ligada no mundo, e os dois furos de instrumento que o gate cobrou

**O comando, com a testemunha.** `tests/water_world_test.gd` pelo `.tools/med_run.ps1` na worktree —
`sim26_gate_agua_commit.log`: `MED_RUN pid=11780`, `inicio=01:15:32`, `fim=01:16:01`,
`decorrido_s=29.5 exit=0 timeout_morto=False`:

```
16 checagens 0 falhas 9/9 testes concluidos 28.200 s
```

`grep -c` nos dois arquivos da corrida dá **0** `SCRIPT ERROR` e **0** `WARNING` — conferido por contagem, não
por "não vi nenhuma". As duas outras verdes do mesmo par de mãos são a mesma árvore: `sim26_gate_agua.log`
(`pid=19048`, **23,023 s**) e `sim26_gate_agua_amostrado.log` (`pid=31264`, **21,784 s**), esta última com a
janela amostrada em `sim26_janela_amostrado.log`.

### O que foi escrito

[`src/world/water_sim.gd`](../../src/world/water_sim.gd) — **219 linhas** (mais o `.uid`, que entra no mesmo
commit para o clone limpo não imprimir `??`). É o braço A do §3.5: fila de **células a tentar** com relógio
interno, e os tetos `FLOW_PER_TICK = 24` (escritas, não passos — 1 movência = 2 escritas),
`MAX_TRIES_PER_TICK = 16` (exames, ⇒ no máximo **224** leituras de grid por passo), `FLOW_QUEUED = 2048`,
`WATER_MIN_DEPTH = 2`, `RECHECK_DELAY = 1`.

| Lugar em `src/main.gd` | Linha hoje | O que entra | Por que ali |
| --- | --- | --- | --- |
| estado | [`:79`](../../src/main.gd#L79) | `var water_sim: WaterSim = null` | o dono da fila é a `main`, não um nó: o escoamento escreve pelo `set_block` do mundo e não põe corpo no ar |
| boot | [`:183`](../../src/main.gd#L183) | `setup_water_flow()` logo depois de `setup_block_physics(self)` | anexa **depois** da geração — o primeiro `block_changed` de uma pilha gerada seria o boot movendo o rio (mesmo argumento da perna 17) |
| tick | [`:360-361`](../../src/main.gd#L360) | `if water_sim != null: water_sim.step(dt)` | depois do `block_updates.flush(clock.tick)` e antes de `block_spawner.step`, **dentro** do cronômetro do passo (§3.6) |
| load | [`:1184-1185`](../../src/main.gd#L1184) | `water_sim.clear()` | um grão pendente vindo do disco seria uma coluna se mexendo sozinha sobre um grid restaurado |
| quiesce | [`:1335-1345`](../../src/main.gd#L1335), com `_settled()` em [`:1350-1355`](../../src/main.gd#L1350) | a fila drena no `while` do save | o `while` e o retorno têm de perguntar a mesma coisa — daí a condição extraída, não duplicada |
| diagnóstico | [`:1391`](../../src/main.gd#L1391) | `"water_flow": water_sim.stats() if water_sim != null else {}` | sem a chave, "o escoamento tem orçamento próprio" é adjetivo; a checagem 8 e o F3 leem por nome |

**O §3.1 da página prometia "três linhas" em `main.gd`; são seis lugares.** A diferença não é crescimento por
gosto: o §3.1 contava estado + boot + tick. As três que faltam são contrato — o quiesce do item 8 e a chave do
`diagnostics()` (ambos §3.6, conferidos por nome na §5.1.1) e o `clear()` do load, que é a condição de
repouso do disco. Está registrado aqui como **desvio de página**, e a página é re-derivada no item 6 com a
mesma na mão, não o contrário.

**Uma peça de instrumento, e ela é pré-requisito de compilação:** o `class_name WaterSim` novo não é visto por
`--check-only` antes de o cache de classes ser reimportado. `--check-only src/main.gd` devolvia
`Parse Error: Could not find type "WaterSim"` (e `Identifier "WaterSim" not declared` em `:1313`) até correr
`Godot ... --headless --path . --import` na worktree — `.godot/global_script_class_cache.cfg` passou a conter
a classe e o gate curto ficou limpo. Não é defeito do código: é a ordem do comando, e ela vale para qualquer
perna que introduz um `class_name`.

### As quatro vermelhas que este `feat/` paga, com a linha literal

```
OK agua_entra_na_cava passos=2 fundo=true topo=false fonte=48 events_no_harness=4 fila_final=0 quiet=true cava=[(6, 49, 85), (6, 48, 85)]
OK agua_nao_sobe acima_da_fonte=0 molhadas=1 fonte=48 cava=[(6, 49, 85), (6, 48, 85)]
OK escoamento_paga_o_orcamento worst_frame_ms=11.28 teto_dreno_ms=17.36 budget=8.00 nivel=6.80 scan=1.53 commit=1.03 janela_hitch=33.30 | escritas_pico=2 teto_escritas=24 passos=2 frames_de_malha=15 chunks_malhados=5 quiet=true
OK quiesce_esgota_a_agua passos=2 fila=0 gatilho=2 ticks=0 agua_viva=1 agua_no_disco=1 agua_pos_load=1 quiet=true slot_ok=true cava=[(6, 49, 85), (6, 48, 85)]
```

O par delas é `sim26_gate_sem_sim.log` — **`16 checagens 5 falhas 5/9 testes concluidos 12,417 s`**, onde a
quinta é o rodapé `todos os testes devolveram true 5/9` e as quatro acima estavam no `ausencia:` que foram
escritas para imprimir. Nenhum teto se moveu entre os dois logs: o `MESH_FRAME_BUDGET_US=8000` que a checagem 7
cobra já morava na árvore desde o merge `4168a99`, e a linha literal do vermelho diz
`MESH_FRAME_BUDGET_US=8000` **junto** com `sim.gd=NAO` — a régua da perna 24 estava lá, só não tinha o que
medir. Repare no `passos=2` e no `escritas_pico=2`: a fila esgota em dois passos de 20 Hz e o passo mais caro
custou **2 escritas** — uma movência, porque `set_block(alvo)` + `set_block(origem)` são a unidade — contra o
teto de 24, que são **12** movências. A promessa do §3.5 é de volume no lugar certo, não de vazão.

### Dois furos de instrumento que o gate cobrou **antes** de ficar verde

**Renumerados nesta passada, e o motivo é colisão de índice.** Estes dois furos nasceram aqui escritos como
**#75** e **#77**; a `main` já tinha esses dois números dados a outras peças quando a re-derivação do item 6
abriu o status dela — **#75** lá é "`world.edits` não tem teto nem custo publicado por origem" e **#77** é
"a boca da toca é o primeiro atributo de mundo da toca", ambos da perna 27 na lista de furos de
[`docs/melhorias-status.md`](../../melhorias-status.md) **da primária** (número de linha não se publica aqui:
o arquivo desta árvore é o da base, e um ponteiro `:NNNN` válido lá seria branco cá — a regra do furo **#28**).
Dois significados para um número no mesmo corpus é o defeito que esta casa já teve na Fase 2 da 23 ("o
**#46** desta perna virou **#50** e o **#47** escrito no `_steps` virou **#49**", AGENTS.md, registro de
2026-11-25). Passam a **#84** e **#85**, livres conferidos por varredura literal de `#NN` em `docs/`,
`README.md`, `AGENTS.md`, `src/`, `tests/` e `tools/` da primária e das 20 worktrees sob
`.qoder/worktrees/` — inclusive as pernas 22 Fase 4/4b e 23 Fase 2, que estão vivas — e os dois comentários de
`tests/water_world_test.gd` que citavam os índices velhos acompanham a mudança.

**#84 — a cava escolhida não era uma cava.** A escolha do palco era por *posição* (`top - wy == CAVA_DEPTH - 1`).
A sonda do palco ([`sim26_probe_cava.gd`](sim26_probe_cava.gd), `pid=23096`, exit 0, em
`sim26_cava_probe.log`) mede o que aquele critério devolve:

```
CAVA primeiro={ "rio": "34,99", "wy": 53, "borda": "35,99", "top": 55, "delta": 2, "lamina": 1, "alvo_na_fonte": 2, "celulas_cavadas": "35,55,99 e 35,54,99" }
CAVA lamina_do_primeiro=1 WATER_MIN_DEPTH=2 deixa_ceder=false
CAVA primeira_satisfivel=7,85->6,85 wy=48 lamina=3 cavadas=6,49,85 e 6,48,85 piso=2
CAVA delta1=184 delta1_com_lamina_ge3=125
```

A primeira coluna tem **lâmina 1**: afundar duas células ali não abre caixa d'água, abre um sulco na barranca,
e a regra 2 de `water_sim` (`_lamina(p) <= WATER_MIN_DEPTH` ⇒ não cede) recusa — corretamente. De **184**
colunas com `delta == 1`, **125** têm lâmina ≥ 3, ou seja, o critério velho não era raro nem era impossível,
era só a escolha errada. O `_cava()` passou a exigir `delta == CAVA_DEPTH - 1` **e**
`_lamina(...) >= CAVA_LAMINA_MIN (3)`, e a coluna escolhida agora **sai impressa** nas checagens 5, 6 e 8
(`cava=[(6, 49, 85), (6, 48, 85)]`) — uma premissa que não se imprime não pode ser contestada pela corrida.

**#85 — a premissa que o próprio instrumento moveu.** Com o #84 pago, o gate voltou vermelho na checagem 6 com
`cava=[(4, 49, 83), (4, 48, 83)]` contra o `(6, 49, 85)` da checagem 5 (`sim26_gate_reescolha_red.log`,
`pid=26216`, `fim=01:06:45`, **exit 1**, `16 checagens 2 falhas 8/9 testes concluidos 21,003 s`). Causa: a
checagem 5 **drena** a fila e escreve no mundo; a checagem 6 re-perguntava `_cava()` a um grid que a irmã
acabou de escoar. É o irmão de **tempo** do #84 — a mesma classe de defeito, a escolha do palco re-derivada por
quem consome o palco — e por isso ganhou número próprio em vez de virar nota do #84. Conserto: `_cava()`
memoiza por harness (`h["cava_escolhida"]`) e a checagem 5 publica a cava que usou. No log do verde as três
linhas acima carregam o **mesmo** `cava=`, que é o que torna as três a mesma pergunta.

Os dois têm **dono e régua nesta folha** — a régua é a própria linha `cava=` impressa nas checagens 5, 6 e 8 —
e entram numerados na rodada do `docs/melhorias-status.md` (item 6); o §9 da página é a tabela de commits, não
a lista de furos, e é o mesmo caminho que o **#67/#68/#69** tiveram no elo 4 dela. **Nenhum dos dois consertos
toca em teto:**
o #84 muda o **palco**, o #85 muda **quando** o palco é lido. A alternativa — afrouxar a checagem 6 para
aceitar qualquer coluna — está registrada como o que o mandato 1 proíbe (verde pelo motivo errado).

### A mesa das três corridas, e o que isso limita

`sim26_janela_amostrado.log` (a janela da corrida amostrada, amostras em UTC, corrida em hora local — **#58**)
imprime em todas as linhas do lote os **outros** processos do mesmo motor na mesa e a carga alheia:

```
AMOSTRA t=05:09:27 load=24% ram_livre=17090/32687 MB pid=31424 cpu=0% ... pid=31176 cpu=99% ram=115MB pid=31264 cpu=0% ... pid=13744 cpu=99% ... alheias= [QuantumEngine:14228=82%]
AMOSTRA t=05:09:46 load=54% ... alheias= [cargo#1:31496=462%] [VaultPlugin:22280=110%]
```

Os três `pid` além do medido (`31264`) estão na lista porque o filtro do amostrador é
`ExecutablePath.StartsWith(proj)` com `proj=C:\Aetherfall`, e o executável compartilhado mora em
`C:\Aetherfall\.tools\` — ou seja, **qualquer** corrida de qualquer árvore (primária, worktree da 22, esta) casa.
O log não separa de que árvore são o `31176` e o `13744`, e não se deve afirmar que são; o que ele prova é que
havia **outros dois** processos do mesmo motor a 88–104 % de um núcleo durante a janela, mais
`QuantumEngine` / `rustc` / `cargo` / `VaultPlugin` alheios. Face do **#56/#53**: o pareamento só é seguro pelo
`MED_RUN pid=`, nunca pela lista. Então: **nenhuma das três corridas desta seção tem janela livre**, e por isso
o `worst_frame_ms=11,28` e o `teto_dreno_ms=17,36` valem como **grandeza contra o teto da checagem** — que é o
contrato do §5.1.1 — e **não** como comparação entre árvores. É a mesma pena dos **#31/#56** que o pouso da 17
registrou; o par vermelha↔verde com a mesa livre segue sendo débito deste elo, e a régua de 25 ms da suíte vai
ter de rodar com a mesa vazia.

### O que `block_changed` passou a ser, re-derivado contra esta árvore

`grep -rn block_changed src` devolve **12** linhas: **8** de comentário, **1** de declaração
([`voxel_world.gd:6`](../../src/world/voxel_world.gd#L6)), **1** de emit ([`:603`](../../src/world/voxel_world.gd#L603))
e **2** de `connect` — [`block_update_queue.gd:35`](../../src/world/block_update_queue.gd#L35) e
[`water_sim.gd:66`](../../src/world/water_sim.gd#L66). O sinal tem, desde este commit, **duas** leitoras em
`src/`, e o bloco de comentários de [`main.gd:70-79`](../../src/main.gd#L70) já carrega a mudança de tempo
("a fila **era** o UNICO leitor", `:70`) ao lado da frase nova ("a segunda leitora de `world.block_changed`
em `src/`", [`:75`](../../src/main.gd#L75)). As frases que este ponto torna velhas — e a re-derivação delas é
item 6, não item 5 — estão em
`docs/melhorias-status.md` (**"Hoje o diretório tem exatamente uma conexão"**, `:9727`; a seção do pouso da
17, `:9924`), `docs/evidence/fisica-de-blocos-17/readback.md:170-171`, `docs/planos/12-bicho-cavando-voxel.md:27`
("a fila e o UNICO leitor", citando `main.gd:70`) e o AGENTS.md da primária nas três ocorrências de "sem
consumidor / exatamente uma conexão". Nenhuma delas é **falsa sobre a árvore em que foi escrita**; todas são
falsas sobre esta, e é por isso que ficam nomeadas aqui em vez de corrigidas de passagem.

### O que §12 **não** afirma

1. **Nenhum pixel.** A sonda com janela do §5.2 (`SHADER ERROR 0`, o par de PNG do mesmo enquadramento, o
   "parece rio") não correu nesta árvore. Headless não exercita o `RenderingDevice`, e o `agua_nao_sobe` verde
   confere **coluna molhada**, não cor na tela.
2. **Nenhuma das outras suítes.** Os logs `rerome26_*` desta pasta — suíte **278 / 2**, reações **330 / 9**,
   `block_physics` **16 / 0**, RNG **27 / 0**, journal **128 / 0**, bake-off **12 / 0** — são da árvore
   **anterior** ao `water_sim.gd`. O `water_sim` escreve no mundo durante o tick e no quiesce do save, então
   nada do que §12 afirma cobre os outros contratos; eles estão em **§13**, corridos depois desta seção.
3. **Não há pin aqui.** Nenhum clone limpo deste commit foi corrido nesta seção, e "número publicado = número
   medido nesta revisão" (ciclo, item 6) não se satisfaz com a worktree. O `28,200 s` acima é da worktree; o
   pin do clone de `e7e48e6` existe e está em **§14**, corrido depois.
4. **As três réguas não rodaram aqui.** Consequência direta do `block_changed` acima: a `verify_plan_ids.py` da
   página 26 deixa de ter `FLOW_PER_TICK`, `FLOW_QUEUED`, `WATER_MIN_DEPTH`, `water_sim` e
   `diagnostics[water_flow]` na lista de ausências, e o **21** do §10 é número de outra árvore.
5. **A janela livre não existiu**, § acima: o vermelho↔verde da *mesma* árvore com a mesa desocupada continua
   débito deste elo, e nenhuma das três corridas fecha o **#31**.

## 13. As cinco suítes re-corridas com a fila ligada, e a testemunha que não deixa o Δ virar causa

Depois do §12, no mesmo dia e serialmente (nunca dois lote com régua ao mesmo tempo), os outros contratos
correram nesta árvore. `MED_RUN` de cada um, com o rodapé literal do arquivo arquivado:

| Runner | pid / fim / exit | Rodapé | Contra o re-rome (`rerome26_*`, sem fila) |
| --- | --- | --- | --- |
| `tests/smoke_test.tscn` | `28468` / 01:24:15 / **1** | `== 278 checagens  2 falhas  73.0 s de teste ==` | **278 / 2** — iguais |
| `tests/aether_reactions_test.gd` | `22512` / 01:25:31 / **1** | `330 checagens 9 falhas 50.155 s` | **330 / 9** — iguais |
| `tests/block_physics_test.gd` | `28360` / 01:26:01 / 0 | `16 checagens 0 falhas 9/9 testes concluidos 28.279 s` | **16 / 0** — iguais |
| `tests/simulation_rng_test.gd` | `30996` / 01:26:20 / 0 | `27 checagens 0 falhas 3.118 s` | **27 / 0** — igual |
| `tests/tick_journal_test.gd` | `29068` / 01:26:30 / 0 | `128 checagens 0 falhas 7/7 testes concluidos 7.860 s` | **128 / 0** — igual |
| `tests/af_bakeoff.gd --arm=A` | `23420` / 01:26:44 / 0 | `12 checagens 0 falhas 12.584 s` | **12 / 0** — igual |
| `tests/af_bakeoff.gd --arm=C` | `31176` / 01:26:58 / 0 | `12 checagens 0 falhas 13.250 s` | **12 / 0** — igual |
| `tests/af_bakeoff.gd --arm=A` (com amostrador) | `23644` / 01:27:41 / 0 | `12 checagens 0 falhas 12.875 s` | — |

**Os dois exit 1 não são desta perna, e a lista de nomes prova:** `grep -o "FALHA [a-z_]*"` no log das reações
devolve `extensao_carrega_classe` ×4, `extensao_pack_no_processo`, `contrato_igal_ao_http`,
`af_cache_determina_replay`, `budget_do_oraculo`, `censo` — o **furo #38**, exatamente os nove do re-rome, com
`native/af_mind` ausente da worktree (o `.err` das sete corridas carrega as mesmas três linhas de erro —
`ERROR: GDExtension dynamic library not found: 'res://native/af_mind/af_mind.gdextension'` com os dois `at:` e o
`ERR_FILE_NOT_FOUND` de cima, 447–452 bytes em todas). Na suíte, os dois `[FAIL]` são `portao aberto volta a pedir` e
`recusa da fila nomeia o motivo`, ambos com `motivo=extensao ausente: AfMindOracle nao esta na ClassDB`.
Zero `SCRIPT ERROR` em todos os `.log`. O censo não se moveu em nenhum runner: a fila nova não acrescenta
checagem fora do gate da água, e não derruba nenhuma dentro dele.

**As duas invariâncias que valem mais que qualquer tempo aqui:**

```
OK triangles do boot == referencia            219796/219796
OK corpo do mundo == SHA de referencia        c81486d5fdb6bf4609ff015c9457decc
```

— idênticos nos dois braços e nas três corridas do bake-off, e iguais aos do re-rome (`219796`, `c81486d5…`).
O `water_sim` anexa depois da geração e o bake-off não chama `step()`, então a geometria e o corpo do mundo
**não podem** se mover — e não se moveram. É essa a régua que o §12 precisava: quem temeria que a fila mudasse
a malha tem o par de SHA, não um adjetivo.

**E o número de tempo que esta seção se recusa a ler como efeito.** A composta do braço A saiu
`composta=10035.11` (sem amostrador) e `composta=10173.60` (com), contra `composta=8517.78` do re-rome — **+18
a +20 %** — com `mesh_ms` 6267–6425 contra 5242. Não publico isso como custo da fila, e o motivo é a janela:
`sim26_janela_bakeoff.log` imprime em **todas** as 19 amostras do lote outro processo do mesmo motor a **92–103 %** (`pid=22608`), mais um
segundo (`31192`) em 7 delas e `QuantumEngine` a 85–101 %; `sim26_janela_suite.log` dá o mesmo
panorama nas **110** amostras do lote da suíte. Duas corridas da **mesma** árvore, a 60 segundos de distância, já se
movem 1,4 % uma contra a outra (`10035,11` × `10173,60`), o que é da ordem da dispersão que o **#60** mediu
(×1,54). Então: **a composta continua abaixo do teto herdado de 11 313,03 ms** — que é o contrato da checagem
— e **o Δ contra o re-rome não tem testemunha**, pelo mesmo débito dos **#31/#56**. A régua livre é item 6.

**Uma nota de instrumento que estas corridas pagaram de graça:** o `pid` **não identifica** uma corrida ao longo
do tempo. `31176` aparece em `sim26_janela_amostrado.log` às 05:09:27 UTC como um Godot **estrangeiro** a 99 %
e em `sim26_bakeoff_C.log` às 01:26:58 como o `MED_RUN pid=` **desta** corrida — Windows reciclou o número entre
as duas janelas. Pareamento é `(pid, janela)`, nunca `pid` sozinho, e é a face nova do **#58** (as duas
grandezas de relógio que o par já carrega).

**As três réguas de timing que estes runners imprimem passaram com a mesa carregada**, o que é a forma honesta
de dizer que passaram sem folga: `nenhum tick perdido` `perdidos=0  pior passo=12,09 ms` na suíte,
`espalhamento_nao_estoura_o_passo perdidos=0 pior passo=21,15 ms (regua 25)` no `smoke` e
`worst_sim_ms=13.96 ms pico_do_passo=13962 us media=2842.1 us/passo total=3978916 us em 1400 passos` nas
reações. Nenhum teto foi movido e nada foi silenciado para chegar aí.

### O que §13 **não** afirma

1. **Não há pin aqui.** As oito linhas acima são da **worktree**. O clone limpo de `e7e48e6` com `--import`
   frio é **§14**, e é ele que pineia número no documento.
2. **Não há janela livre** em nenhuma das corridas desta seção — ver os dois logs `sim26_janela_*.log`. Nada
   aqui é comparação entre árvores.
3. **Nenhum pixel**: a sonda do §5.2 continua não corrida, e `block_physics`/reações não exercitam o
   `RenderingDevice`.
4. **As três réguas de documento não rodaram nesta árvore** (item 4 do §12), e o `artifacts.sha256` regenerado
   deste commit é a única contagem nova dele.

## 14. O clone limpo de `e7e48e6`, o `--import` que cai no fim sem perder nada, e o par que desfaz o vermelho do clone

Item 6 do ciclo de trabalho: **número publicado = número medido nesta revisão**. A revisão pineada é
`e7e48e6715eb923729b0f4be34c7b95ada8fd965` e o clone é `C:/tmp/aetherfall-pin-26`, `git rev-parse HEAD` igual
ao da branch. As duas árvores conferidas dos dois lados:

| Árvore | branch `e7e48e6` | clone |
| --- | --- | --- |
| `HEAD:src` | `d91bb1cd4d60db06cf678e15b2492a9e37842db8` | `d91bb1cd4d60db06cf678e15b2492a9e37842db8` |
| `HEAD:tests` | `07e9244ed3fda311688a38da9f030ab2c1e9af14` | `07e9244ed3fda311688a38da9f030ab2c1e9af14` |

Não há derivação entre as duas árvores de código, então o que o clone medir vale por **identidade de árvore**
sobre o que está commitado — que é o que a 22 Fase 4 pediu como prova no pouso da 17, e aqui não precisou de
run extra para valer.

### As quatro corridas de `--import`, e as duas hipóteses que elas matam

| # | Braço | `MED_RUN` pid / fim / decorrido | exit | Arquivo |
| --- | --- | --- | --- | --- |
| 1 | frio, `…_win64_console.exe` | `13940` / 01:30:56 / 22,2 s | **−1073741819** | [`pin26_import_frio_console_1.log`](pin26_import_frio_console_1.log) |
| 2 | quente, mesmo exe | `25812` / 01:44:57 / 5,5 s | 0 | [`pin26_import_quente.log`](pin26_import_quente.log) |
| 3 | frio, `…_win64.exe` (sem console) | `28172` / 01:45:53 / 16,8 s | 0 | [`pin26_import_frio_semconsole.log`](pin26_import_frio_semconsole.log) |
| 4 | frio, **mesmo exe do braço 1** | `14140` / 01:46:11 / 13,0 s | **0** | [`pin26_import_frio_console_2.log`](pin26_import_frio_console_2.log) |

O braço 1 é o que motivou a série: o código de saída é `0xC0000005` e, ainda assim, o log termina com

```
[   0% ] reimport | Started (Re)Importando Recursos (81 steps)
[ DONE ] reimport
[   0% ] loading_editor_layout | Started Carregando editor (5 steps)
[ DONE ] loading_editor_layout
```

com os dois `[ DONE ] reimport` impressos, `.godot/global_script_class_cache.cfg` contendo `WaterSim`,
`git status --porcelain -- src tests` **vazio** no clone, e o `.err` (607 B) carregando apenas os blocos
esperados de `native/af_mind` ausente — o **furo #38**, não um erro desta perna. Vinte e cinco segundos
depois, **o gate correu nesse mesmo clone e deu 16/0** (§ abaixo). As três hipóteses:

1. *"o código da 26 derruba o import"* — **morta pelos braços 3 e 4**: mesma árvore, mesma máquina, sete e
   quinze minutos depois, `exit=0`.
2. *"é o `…_console.exe` no caminho do `--import`"* — **morta pelo braço 4**: o mesmo executável, com o
   `.godot` apagado de novo, devolve `exit=0` em 13,0 s. (Teste feito porque os dois pins da perna 24 usaram
   o exe **sem** console e saíram 0 — `med24_mainpin_import.log` 15,5 s e `med24_pouso_pin_import.log` 15,1 s
   na primária.)
3. *"é a janela"* — **é o que sobra**, e sem testemunha: o amostrador deste lote só liga às 05:35:54 UTC
   (= 01:35:54 local, **#58**), e o braço 1 correu 01:30:34 — **cinco minutos antes** da primeira amostra. No
   lote amostrado, o mesmo arquivo imprime `MsMpEng` a 143–253 %, `rustc` a 225 % e `link` a 277 % de um núcleo
   (`pin26_carga_bloco.log`, 05:36:04–05:36:08), o que diz como a mesa estava *depois*, não como ela estava às
   01:30. Vizinhança, não pareamento.

Fica como **#86**, com a régua que o fecha escrita antes de qualquer uso: **um `--import` frio pode terminar
em `0xC0000005` no *teardown* sem perder a importação**. A consequência operacional é sobre o instrumento, e
é ela que vale para as próximas pernas — **o `exit` do `med_run` não é o veredito do pin**; o veredito é o par
(a classe no `global_script_class_cache.cfg`, o gate verde no clone), e é por isso que os dois estão impressos
aqui. O que **#86** ainda **não** tem: reprodução (1 de 2 no braço 1, 0 de 1 no braço 4), stack, e o `-verbose`
que nomearia o objeto. Dono: quem re-correr um pin frio com o amostrador ligado e `--verbose` no `--import`.
Nada nesta folha afirma que o crash é da água, nem que ele não é.

### O gate no clone, com as linhas literais

`pin26_gate.log` — `pid=30900`, 01:31:34 → 01:31:56, **exit 0**, zero `SCRIPT ERROR`:

```
16 checagens 0 falhas 9/9 testes concluidos 21.283 s
OK block_changed ouvido por este runner conexoes=3  consumidores_na_arvore=2
OK rio_e_canal_continuo nascente=34,99 foz=71,44 celulas=249 saltos=0 alcancadas=249 componentes=1 thalweg_nascente=52 thalweg_foz=21 mar=true sem_fim=false
OK agua_entra_na_cava passos=2 fundo=true topo=false fonte=48 events_no_harness=4 fila_final=0 quiet=true cava=[(6, 49, 85), (6, 48, 85)]
OK agua_nao_sobe acima_da_fonte=0 molhadas=1 fonte=48 cava=[(6, 49, 85), (6, 48, 85)]
OK escoamento_paga_o_orcamento worst_frame_ms=10.84 teto_dreno_ms=15.28 budget=8.00 nivel=5.42 scan=1.31 commit=0.55 janela_hitch=33.30 | escritas_pico=2 teto_escritas=24 passos=2 frames_de_malha=13 chunks_malhados=5 quiet=true
OK quiesce_esgota_a_agua passos=2 fila=0 gatilho=2 ticks=0 agua_viva=1 agua_no_disco=1 agua_pos_load=1 quiet=true slot_ok=true cava=[(6, 49, 85), (6, 48, 85)]
```

O que se pedia ao pin era a **reprodução**, e ela está nos quatro números que o §12 publicou da worktree e o
clone devolveu iguais: `cava=[(6, 49, 85), (6, 48, 85)]`, `celulas=249 saltos=0 componentes=1`,
`thalweg_nascente=52 thalweg_foz=21 mar=true`, `passos=2 fundo=true topo=false fonte=48`. O que **não** é
igual é o tempo do dreno — `worst_frame_ms=10,84 / teto_dreno_ms=15,28 / nivel=5,42` aqui contra
`11,28 / 17,36 / 6,80` no §12, mesma árvore, veredito igual. É a face do **#61** que aquele furo descreve (o
`teto_dreno` monta-se com o `level_us` lido **antes** do dreno), e aqui ela aparece como folga de 4,5 ms entre
duas corridas do mesmo binário: a checagem passa nas duas, e nenhum dos dois números serve para comparar
árvores.

### As sete suítes no clone, e os três vermelhos que não são do clone

| Runner | pid / fim / exit | Rodapé | Contra a worktree (§13) |
| --- | --- | --- | --- |
| `tests/smoke_test.tscn` | `26364` / 01:33:21 / **1** | `== 278 checagens  2 falhas  71.1 s de teste ==` | **278 / 2** — iguais |
| `tests/aether_reactions_test.gd` | `26272` / 01:34:12 / **1** | `330 checagens 10 falhas 49.520 s` | **330 / 9** — **+1**, § abaixo |
| `tests/block_physics_test.gd` (1ª) | `31296` / 01:34:42 / **1** | `16 checagens 2 falhas 8/9 testes concluidos 28.470 s` | **16 / 0** — **+2**, § abaixo |
| `tests/block_physics_test.gd` (2ª) | `20184` / 01:36:30 / 0 | `16 checagens 0 falhas 9/9 testes concluidos 28.086 s` | **16 / 0** — igual |
| `tests/simulation_rng_test.gd` | `23588` / 01:34:46 / 0 | `27 checagens 0 falhas 3.372 s` | **27 / 0** — igual |
| `tests/tick_journal_test.gd` | `27636` / 01:34:55 / 0 | `128 checagens 0 falhas 7/7 testes concluidos 7.409 s` | **128 / 0** — igual |
| `tests/af_bakeoff.gd --arm=A` | `15176` / 01:35:10 / 0 | `12 checagens 0 falhas 12.946 s` | **12 / 0** — igual |
| `tests/af_bakeoff.gd --arm=C` | `15172` / 01:35:24 / 0 | `12 checagens 0 falhas 12.414 s` | **12 / 0** — igual |

Os censo não se moveram em nenhum runner, e as duas invariâncias de geometria saem byte a byte as do §13 e as
do re-rome:

```
OK triangles do boot == referencia            219796/219796
OK corpo do mundo == SHA de referencia        c81486d5fdb6bf4609ff015c9457decc
  [PASS] agua nao muda a malha                  base=219796  espelho=219796  sessao=219796
GATE braco=A ... edit_count=52 triangles_lote=219832 corpo=c81486d5fdb6bf46
```

A composta do bake-off no clone: **10 063,18 ms** (A) e **9 874,50 ms** (C) contra o teto herdado de
**11 313,03 ms** — a mesma leitura da worktree (`10 035,11` / `10 173,60`), com a mesma recusa deste documento
de ler o Δ como efeito: `mean_build_us` 72 663 / 72 143 aqui contra os 52 × `span_us` (147 025 / 149 095) que
o **#62** já nomeou como as duas grandezas que o teto antigo somava.

### O vermelho do clone era a janela, e o par com testemunha prova antes de qualquer afirmação

`queda_nao_custou_tempo_de_ninguem` caiu no clone (`pin26_block_vermelho.log`) com
`B cascata no tick 500: ticks=1000 worst=27.20 ms ... teto do passo=25.0 ms dos 50 ms do budget` — 2,2 ms
acima do teto — e as reações caíram com a décima falha, `nenhum estouro de subtree no budget | trips_solo=0
trips_matilha=1`, que a worktree não tinha. Lido assim, o par "clone vermelho × worktree verde" tentaria virar
causa de perna. Ele **não vira**, e a razão é um experimento de dez segundos com amostrador ligado, na ordem
clone→worktree, com as duas árvores de código idênticas (`src d91bb1cd…`, `tests 07e9244e…` nos dois lados):

```
[clone   ] MED_RUN pid=20184 01:36:01 -> 01:36:30 exit=0  16 checagens 0 falhas 9/9 28.086 s
           OK queda_nao_custou_tempo_de_ninguem A worst=14.79 | B worst=16.17 ms
[worktree] MED_RUN pid=22500 01:36:30 -> 01:37:05 exit=1  16 checagens 2 falhas 8/9 33.269 s
           FALHA queda_nao_custou_tempo_de_ninguem A worst=16.88 | B worst=41.53 ms  teto=25.0
```

Ou seja: **a mesma revisão commitada ficou verde no clone e vermelha na worktree, corrida imediatamente
depois**, e o `worst` do braço B moveu 16,17 → 41,53 ms (+157 %) sem nenhuma linha de código entre as duas. A
testemunha é `pin26_carga_bloco.log` (`tools/carga_por_janela.ps1 -n 75 -step 1 -proj C:\Aetherfall`, amostras
em UTC):

| Janela | Amostras | Motor da corrida | `engine-probe:26492` | `load` |
| --- | --- | --- | --- | --- |
| **verde** (clone, 05:36:00–05:36:28) | 16 | `pid=3280` a 93–105 % | acima de 500 % em **2** (808, 823) | 11–67 % |
| **vermelha** (worktree, 05:36:29–05:37:02) | 18 | `pid=27500` a 79–106 % | **752–831 % em 14** e **1223/1282/1350 % em 3** | ≥ 63 % em 17 de 18, **100 %** em 2 |

O processo estrangeiro que decide o par é `engine-probe` — **8 a 13 núcleos** durante a janela vermelha inteira
e só as duas últimas amostras da verde. A régua de 25 ms mede o passo de simulação **deste** processo com a
máquina disputada por outro; ela não separa as duas coisas. Isso é a pena dos **#31 / #56 / #60** na forma mais
limpa que ela já apareceu nesta casa: duas corridas da *mesma* árvore, a dez segundos de distância, vereditos
opostos, com testemunha dos dois lados. Consequência publicada, não escondida: **o `16 / 0` do clone e o
`16 / 0` da worktree valem, e o `27,20 ms` do clone vermelho vale como número de janela carregada** — nenhum
deles vale como comparação entre árvores, e o par vermelha↔verde com a mesa livre continua débito deste elo
(o **#31** não fecha aqui; fecha a régua, não a causa).

Uma correção de leitura que este próprio documento carregava: o item 2 de "O que §12 **não** afirma" nega as
outras suítes com a frase literal **"Nenhuma das outras suítes"**, e o §13 — que é o título que diz "as cinco
suítes re-corridas com a fila ligada" — imprime **oito** linhas, todas da **worktree**. Com §14 a folha passa a
ter **nove** corridas da worktree (o gate do §12 + as oito do §13) e **oito** do clone (o gate + sete, com
`block_physics` duas vezes), cobrindo os **sete** runners nos dois lados. O que falta nas duas metades é a
janela livre, não a corrida.

### O que §14 **não** afirma

1. **Nenhum pixel.** A sonda com janela do §5.2 (`SHADER ERROR 0`, o par de PNG do mesmo enquadramento) continua
   não corrida nesta árvore — o pin é headless, e headless não exercita o `RenderingDevice`.
2. **Nenhuma das três réguas de documento** rodou aqui; isso é item 6 e está depois desta folha.
3. **O pin é de `e7e48e6`.** O commit seguinte, `3dc1d55`, renumerou os dois furos do §12 (**#75→#84**,
   **#77→#85**) e escreveu **comentário** em `tests/water_world_test.gd`: `src` continua `d91bb1cd…` e `tests`
   passa a `3bc9ce2e…`. A única corrida re-feita ali é o gate
   ([`sim26_gate_pos_renumero.log`](sim26_gate_pos_renumero.log), `pid=26336`, 01:50:02, exit 0,
   **`16 checagens 0 falhas 9/9 testes concluidos 24.151 s`**); as outras sete não foram re-corridas e os
   números delas desta folha são os de `e7e48e6`.
4. **O crash do import não tem dono de código.** Ele tem número (**#86**), tem as quatro corridas e tem a
   afirmação negativa que elas sustentam (não é da água, não é do exe); não tem stack nem reprodução.
5. **Nada foi pushado.** A branch está em `3dc1d55` local; `git ls-remote --heads origin` continua sendo a
   única prova de publicação, e o `push` é palavra do dono.

## 15. A era larga: o commit do banco, as quatro referências que ele derrubou e as vinte e seis corridas arquivadas

`d8f9af9` são **34 arquivos**: quatro de código — `src/world/world_gen.gd` **+93/−4**,
`tests/smoke_test.gd` **+80/−27**, `tests/water_world_test.gd` **+70/−15**, `tests/af_bakeoff.gd`
**+27/−4** — mais **30** de evidência (**20** `.log`, **5** `.png`, **3** `.err`, o corpo da sonda
arquivado em `rio26_sonda.gd.txt` **+822** e o `artifacts.sha256` regenerado **+61/−1**). A folha parava em
`e7e48e6`: o traçado estreito (leito 249) e a fila de água. Este §15 é o lote que responde à outra metade
da reclamação do dono — "não parece um rio de verdade" não se fecha com um sulco de uma célula de largura —
e com `RIVER_BANK_RINGS = 2` o canal passa de 249 a **443** células, com o `leito=249 banco=194` impresso
na checagem.

### A árvore medida, e o que ela tem embaixo

| | `d8f9af9` (esta) | `e7e48e6` (§12–§14) | `7d44230` = `main` = `origin/main` |
| --- | --- | --- | --- |
| `HEAD:src` | `c5c4dd7671fa92c378b3062bfa4e94ee3089da39` | `d91bb1cd4d60db06cf678e15b2492a9e37842db8` | `c0716d48bed2d82c498a21ec000a824ba4cc4bed` |
| `HEAD:tests` | `017647e47e59f7fc123b39a8e882ae1ff4361796` | `07e9244ed3fda311688a38da9f030ab2c1e9af14` | `3c85830feaf3932e66c501588c5f66513134d356` |

`git merge-base HEAD main` devolve `7d44230`, então a branch está em cima da `main` de hoje — o re-rome do
item 5 de "Branches" foi cumprido no merge `4168a99` e não há dívida de árvore aberta. Contra
`git ls-remote --heads origin refs/heads/feat/agua-viva-rio-e-escoamento-26` o remoto devolve **vazio**:
nenhuma linha desta perna foi publicada.

### O verde do gate largo, com as letras que mudaram de valor

```
16 checagens 0 falhas 9/9 testes concluidos 19.959 s
OK rio_e_canal_continuo nascente=34,99 foz=71,44 celulas=443 leito=249 saltos=0 alcancadas=249 componentes=1 thalweg_nascente=52 thalweg_foz=21 mar=true sem_fim=false celulas_sem_mar=0 lacos=0 saltos_banco=0
OK leito_nunca_sobe violacoes=0 passos=442 celulas=443 jusante_fora=1
OK rio_nao_e_cuba cubas=2044 canais_com_foz=1 cubas_com_agua=2044 celulas_de_canal=443
OK agua_entra_na_cava passos=2 fundo=true topo=false fonte=40 events_no_harness=4 fila_final=0 quiet=true cava=[(5, 41, 55), (5, 40, 55)]
OK agua_nao_sobe acima_da_fonte=0 molhadas=1 fonte=40 cava=[(5, 41, 55), (5, 40, 55)]
OK escoamento_paga_o_orcamento worst_frame_ms=9.83 teto_dreno_ms=14.14 budget=8.00 nivel=3.45 scan=1.97 commit=0.72 janela_hitch=33.30 | escritas_pico=2 teto_escritas=24 passos=2 frames_de_malha=12 chunks_malhados=5 quiet=true
```

([`largo26_gate.log`](largo26_gate.log), `pid=17024`, 02:59:27 → 02:59:48, exit **0**, `SCRIPT ERROR` **0**,
`OK censo de checagens 16/16` — o **censo não se moveu**: o lote reescreveu as cláusulas das checagens 2 e
3 e o `saltos_banco` novo, não o número de checagens.)

| Grandeza | clone pineado de `e7e48e6` (§14) | esta árvore | o que a diferença é |
| --- | --- | --- | --- |
| `celulas` / `leito` / banco | `celulas=249` (campo `leito` não existia) | `celulas=443 leito=249` | o leito **não cresceu uma célula**: os 194 novos são os dois anéis de barranca |
| `saltos` / `saltos_banco` | `saltos=0` | `saltos=0` / `saltos_banco=0` | nenhum salto no traçado **e** nenhum salto de banco — a clausula que a largura precisava para não virar escada |
| `violacoes` / `passos` / `jusante_fora` | 0 / 248 / 1 | 0 / **442** / **1** | `jusante_fora = celulas − passos`: continua **uma** célula fora do canal, a foz (`thalweg_foz=21 ≤ SEA 26`). O par monotônico cresceu de 199 passos, e nenhum deles inverteu |
| `cava` / `fonte` | `[(6,49,85),(6,48,85)]` / 48 | `[(5,41,55),(5,40,55)]` / **40** | **mudou o sítio, não a cláusula** — ver o parágrafo abaixo |
| `worst_frame_ms` / `teto_dreno_ms` | 10,84 / 15,28 | 9,83 / 14,14 | **não comparável**: é o **#61** (o teto monta-se com o `level_us` lido antes do dreno) e a pena do 2026-11-25 (réguas de timing não atravessam janelas) |
| rodapé | 21,283 s | 19,959 s | mesma razão da linha anterior |

A cava moveu porque `_cava()` ([`tests/water_world_test.gd:427-452`](../../tests/water_world_test.gd#L427-L452))
percorre o dicionário do canal e devolve o **primeiro** candidato com geometria satisfeita
(`top − wy == CAVA_DEPTH − 1` **e** lâmina ≥ `WATER_MIN_DEPTH + 1`): com os 194 bancos dentro daquele
dicionário, o primeiro aceita passou a ser a coluna `z=55`, não a `z=85`. O que a checagem afirma não é
*qual* coluna — é que a 5 e a 6 cavam **a mesma**, e é isso que o **#85** memoriza: as duas linhas acima
imprimem `cava=[(5, 41, 55), (5, 40, 55)]` byte a byte iguais, com `molhadas=1` e
`acima_da_fonte=0`.

### As quatro referências que o lote derrubou, cada uma com o vermelho antes do pino

1. **`agua nao muda a malha`** ([`tests/smoke_test.gd:570`](../../tests/smoke_test.gd#L570)). Vermelho
   arquivado (`largo26_suite_red.log`:47, 02:59:58): `[FAIL] agua nao muda a malha base=219796
   espelho=220910 sessao=220910`. O número novo é **220 910** (+1 114 sobre o estreito) e a checagem continua
   pagando a **igualdade** `espelho == sessao == referencia`, não o valor. Verde na mesma árvore:
   `largo26_suite.log`:47 `base=220910 espelho=220910 sessao=220910`.
2. **`bioma_nao_altera_terreno`** — três dos quatro pinos caíram, um não
   (`largo26_suite_red.log`:48 `divergentes=3/4`). O que se moveu: `BIOME_BASE_TOP_SHA`
   `f15ff667ca32…` → **`46e8dbd528cb…`**, `BIOME_BASE_TOP_HIST` `1=478 3=6 4=159 5=313 7=68` →
   **`1=476 3=6 4=161 5=313 7=68`**, `BIOME_BASE_FULL_SHA` `dc13e4f6203d…` → **`21bc96792b73…`**. O que **não**
   se moveu: `BIOME_BASE_REL16_SHA`, o literal `f1fca48dc6d1db6e0ce0484ca5b16a8202ccedaafd0a0efcd1fc98d3ee71c9af`
   — **as 16 colunas de relevo amostradas não caem no traçado nem nos dois anéis**, na terceira árvore
   seguida. E o histograma é a testemunha magra que a página recusa como prova da largura: mexe **2** células
   de 1 024 (`−2 GRASS`, `+2 SAND`) porque o banco recua **altura, não tipo de bloco** —
   [`largo26_probe_bed.log`](largo26_probe_bed.log) (`pid=29720`, 04:30:42 → 04:30:43, 1,6 s, exit 0) mede
   `coluna=8,96 rio=true thal=47 wtop=48 biome=0` com `y=47 bloco=5(neve)` sobre `y=46 bloco=2(terra)` e
   `y=48 bloco=8(agua)` — nenhum id novo entra, a chave do histograma continua `{1,3,4,5,7}`.
3. **`REF_TRIANGLES`** do bake-off ([`tests/af_bakeoff.gd:59`](../../tests/af_bakeoff.gd#L59)). Vermelho com
   o ref ainda velho, nos **dois** braços: `largo26_bakeoff_ref_velho_A.log` (03:19:46 → 03:19:59,
   `pid=5740`, exit **1**) e `_C.log` (03:19:59 → 03:20:12, `pid=22412`, exit **1**), ambos
   `FALHA triangles do boot == referencia 220910/219796`.
4. **`REF_BODY_SHA`** do mesmo arquivo. As duas corridas de cima somam a segunda falha cada:
   `FALHA corpo do mundo == SHA de referencia b26e09dd5434a919773dd94a8494a3a8` — o **novo** corpo batendo no
   **pino velho** (`c81486d5…`), com `triangles_lote=220946` igual nos quatro logs. Depois do re-pino, os dois
   braços reviram `OK triangles do boot == referencia 220910/220910` e
   `OK corpo do mundo == SHA de referencia b26e09dd5434a919773dd94a8494a3a8`
   (`largo26_bakeoff_A.log` 03:21:22, `_C.log` 03:21:35, **12 checagens 0 falhas**).

Um quinto ponteiro fica pendente desta lista e **não** está no commit acima: uma palavra no comentário de
`tests/af_bakeoff.gd:48` (`dossie 26 §3.1` → `§3.2`), que é a seção onde a largura foi decidida. Ele sai no
`test/` desta passada, antes do `docs/`, para o `pin` pegar a árvore fechada.

### A suíte em três corridas: 5 → 4 → 2, e o vermelho que era régua

| Corrida | `MED_RUN` | Rodapé | Vermelhos |
| --- | --- | --- | --- |
| [`largo26_suite_red.log`](largo26_suite_red.log) | 02:59:58 → 03:01:08, `pid=25652`, exit 1 | **278 / 5** / 69,0 s | `agua nao muda a malha`, `bioma_nao_altera_terreno`, `chuva_nao_escreve_o_mundo`, `portao aberto volta a pedir`, `recusa da fila nomeia o motivo` |
| [`largo26_suite_testemunha.log`](largo26_suite_testemunha.log) | 03:08:39 → 03:09:49, `pid=20440`, exit 1 | **278 / 4** / 69,3 s | `chuva_nao_escreve_o_mundo`, `espalhamento_nao_estoura_o_passo` (**29,05 ms**), os dois da extensão |
| [`largo26_suite.log`](largo26_suite.log) | 03:13:44 → 03:14:55, `pid=25356`, exit 1 | **278 / 2** / 69,3 s | `portao aberto volta a pedir`, `recusa da fila nomeia o motivo` — os dois do **#38**, `motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore` |

O censo **278** não se moveu em nenhuma das três, e o `SCRIPT ERROR` é **0** nas três (`.err` arquivado:
`largo26_suite.err`, 702 B, só os blocos de `native/af_mind`). A queda 5 → 4 é o re-pino dos itens 1–2; a
queda 4 → 2 é a régua de chuva reescrita, com os dois vermelhos arquivados e o verde com o número novo —
a cadeia completa está no dossiê §7.3 (**#87**), e o que ela prova é que a cláusula da Fase 2 da 23 estava
verde **por renúncia** desde que foi escrita.

Sobre o quarto vermelho da corrida do meio: `espalhamento_nao_estoura_o_passo` voltou verde na corrida
seguinte, **na mesma árvore e cinco minutos depois**, com `pior passo=29.05 ms` contra
`pior passo=14.63 ms` (`largo26_suite.log`:373) e `perdidos=0` nas duas. Nenhuma linha de código separa as
duas corridas, então a leitura é a pena registrada em 2026-11-25 — a régua de 25 ms desta máquina mede a
janela, não a árvore — e o par vermelha↔verde com a mesa livre continua débito do **#31**. Nada aqui foi
silenciado nem re-ajustado: o teto é o mesmo das duas linhas.

### Os cinco runners, com as janelas

| Runner | `MED_RUN` (início → fim, pid) | Rodapé | Censo |
| --- | --- | --- | --- |
| [`largo26_reacoes.log`](largo26_reacoes.log) | 03:17:26 → 03:18:13, `pid=30892`, exit 1 | `330 checagens 9 falhas 45.565 s` | `FALHA censo de checagens \| 330/367` |
| [`largo26_block.log`](largo26_block.log) | 03:18:56 → 03:19:24, `pid=25168`, exit 0 | `16 checagens 0 falhas 9/9 testes concluidos 26.210 s` | `OK censo de checagens 16/16` |
| [`largo26_rng.log`](largo26_rng.log) | 03:18:44 → 03:18:48, `pid=31464`, exit 0 | `27 checagens 0 falhas 3.010 s` | `OK censo de checagens \| 27/27` |
| [`largo26_journal.log`](largo26_journal.log) | 03:18:48 → 03:18:56, `pid=11984`, exit 0 | `128 checagens 0 falhas 7/7 testes concluidos 7.299 s` | — |
| bake-off A / C | 03:21:22 → 03:21:35 `pid=30884` / 03:21:35 → 03:21:49 `pid=25324`, exit 0 | `12 checagens 0 falhas 11.728 s` / `13.192 s` | composta **9 323,82** / **10 407,72** contra o teto herdado **11 313,03** |

Os **nove** vermelhos do runner de reações são todos a mesma causa — oito `extensao ausente:
AfMindOracle` (`extensao_carrega_classe` ×4, `extensao_pack_no_processo`, `contrato_igal_ao_http`,
`af_cache_determina_replay`, `budget_do_oraculo`) mais o censo que os conta: é o **#38**, decisão do dono,
e a base `26c7f33`/`7d44230` devolve os mesmos nomes. A checagem do colisor fecha verde com a segunda
coluna molhada da perna (`largo26_reacoes.log`:334, `apoio=lamina … bloco_de_baixo=5`) e a de budget
imprime `trips_solo=0 trips_matilha=0` (`:617`) — uma das oito leituras da mesma régua contadas no dossiê
§7.1. A
composta dos dois braços, com as dez leituras das três eras e o que ela **não** autoriza dizer, está no
dossiê §7.4 (**#62**); a testemunha de que a queda não veio do relógio está no §6 desta folha.

Duas corridas a mais deste lote não estão na tabela porque não são do banco largo, e o commit delas é
este: [`rerome26_reacoes_pre24.log`](rerome26_reacoes_pre24.log) é a **terceira** corrida do runner de
reações — a árvore da branch **antes** do merge `4168a99`, `327 checagens 9 falhas 41,504 s`, a linha nova
`apoio=lamina … bloco_de_baixo=8` em `:335` e `trips_solo=0 trips_matilha=0` em `:626` — e
[`base26_26c7f33_reacoes.log`](base26_26c7f33_reacoes.log) é o clone da base velha, `327 / 9 / 43,681 s`,
com o **mesmo** rodapé e os **mesmos nove** nomes dos três logs de cima. Os dois saem de um
`> arquivo 2>&1`, **sem** as linhas `MED_RUN`: o watchdog não os cobriu, então eles têm rodapé e **não**
têm janela nem `pid`. É a forma do **#58** vista do outro lado — quando o instrumento não roda, a
testemunha que sobra é só o número final, e ela não decide nada que dependa de *quando* a corrida foi.
O [`largo26_probe_bed.err`](largo26_probe_bed.err) (452 B) vai com a sonda do leito pelo mesmo motivo das
38 stderr já arquivadas: é ele que prova que as quatro linhas `GDExtension dynamic library not found` do
**#38** estavam presentes também na corrida de 1,6 s, e não só nas cinco de runner.

### A sonda com janela na árvore larga, e o chão que ela recusa medir

As duas corridas de [`sonda26_k_rio.log`](sonda26_k_rio.log) (02:53:25 → 02:53:48, `pid=31276`) e
[`sonda26_l_rio.log`](sonda26_l_rio.log) (02:56:37 → 02:57:02, `pid=31320`) rodam **com janela** —
`args=--path … res://.tools/rio26_sonda.tscn`, sem `--headless` — e as duas imprime
`Vulkan 1.4.359 - Forward+ - Using Device #0: AMD - AMD Radeon RX 9060 XT`. `SHADER ERROR`: **0** nos dois
logs, `SONDA ok` nos dois, exit **0** nos dois, e cinco PNGs arquivados ao lado desta folha
(`largo26_rio-…`, `largo26_rio_abl-…`, `largo26_rio_verm-…`, `largo26_lago-…`, `largo26_lago_abl-…`). A
pasta leva um `.gdignore` **versionado**, então os cinco não repetem o sintoma do **#45** — que aliás já
foi pago na `main` por `423423d`, os quatro `.png.import` da água.

| Grandeza | `k` | `l` | o que vale |
| --- | --- | --- | --- |
| `cor_rio_lago` | **0,43359** | **0,43551** | a resposta ao dono, contra chão de instrumento `chao_pareado` **0,00157** / **0,00176** |
| `cor_portador` | **0,11228** | **0,10922** | o `COLOR.a` tem valor próprio no **mesmo mirante**: 62× o chão |
| `cor_verm` | **0,27877** | **0,27591** | pintar o portador de vermelho puro mexe a caixa na mesma ordem |
| `move_rio` | 0,3194 | 0,3832 | **não reproduz** — é o mandato 3 (simulação ao vivo não determinística), não o instrumento |
| `chao_espacial` | `0.00000` | `-1.00000` | **não medido**: `CAND lista=lago2 aceitos=28` e `MATIZ sitio=lago2 enquadramento=0 tentativas_recusadas=3584`, idênticos nas duas → o **#95** |

A lista de candidatos do rio é a da era larga: `CAND lista=rio aceitos=140 recusados={"canal_pouco": 166,
"janela_fora_do_mundo": 137}`, e `canal_pouco` é uma cláusula que só existe depois do banco
([`rio26_sonda.gd.txt`](rio26_sonda.gd.txt):426) — é assim que se sabe, pelo próprio log, que a sonda correu
na árvore larga. As quatro grandezas publicadas (as três de cor e o chão pareado) reproduzem dentro de
±0,003; a fração de movimento não reproduz e **não é publicada como grandeza**.

### O clone limpo do tip: `0d162fd`, e o que ele confirma por identidade de árvore

O pin desta vez é do tip **depois** do `test/` e do `docs/`, não do commit de código:
`git clone C:/Aetherfall` → `C:/tmp/aetherfall-pin-26b`, `git rev-parse HEAD` =
**`0d162fd7260574cbbbb144c58e99b95c42f60a31`**, com `HEAD:src` = `c5c4dd7671fa92c378b3062bfa4e94ee3089da39`
(**byte a byte o de `d8f9af9`**) e `HEAD:tests` = `47593024c87cf1f169045ba7f1890a96750a53d2` — diferente do
de `d8f9af9` (`017647e4…`) pela única palavra do `71952fc` no comentário de `tests/af_bakeoff.gd:48`. É por
isso que o clone é do tip: o `tests` pineado tem de ser o da árvore que se publica.

| Corrida (`--path C:/tmp/aetherfall-pin-26b`) | `MED_RUN` | Rodapé | O que reproduz da árvore de trabalho |
| --- | --- | --- | --- |
| `--import` frio | 05:12:50 → 05:13:08, `pid=25224`, exit **0** | 17,3 s, `SCRIPT ERROR` **0** | `git status --porcelain` devolve **vazio** depois do import — o **#25** já foi pago na `main` por `a620352`, e este é o primeiro pin da perna que não imprime os dois `??` |
| [`pin26b_suite.log`](pin26b_suite.log) | → 05:14:43, 70,7 s, exit 1 | **278 / 2 / 69,4 s** | o mesmo censo e os mesmos dois nomes do `largo26_suite.log` — os dois do **#38** |
| [`pin26b_gate.log`](pin26b_gate.log) | 21,2 s, exit **0** | **16 / 0 / 9/9 / 20,175 s** | o verde do banco largo, fora da worktree |
| [`pin26b_reacoes.log`](pin26b_reacoes.log) | 47,6 s, exit 1 | **330 / 9 / 46,384 s** | os mesmos **oito** `extensao ausente` + o censo `330/367`; `apoio=lamina … bloco_de_baixo=5` e `trips_solo=0 trips_matilha=0` |
| [`pin26b_block.log`](pin26b_block.log) | 27,6 s, exit 0 | **16 / 0 / 9/9 / 26,605 s** | o gate da 17 na árvore da 26 |
| [`pin26b_rng.log`](pin26b_rng.log) | 3,7 s, exit 0 | **27 / 0 / 2,923 s** | — |
| [`pin26b_journal.log`](pin26b_journal.log) | 8,4 s, exit 0 | **128 / 0 / 7/7 / 7,625 s** | a projeção do journal intacta |
| [`pin26b_bakeoff_A.log`](pin26b_bakeoff_A.log) / [`_C.log`](pin26b_bakeoff_C.log) | 12,6 s / 13,0 s, exit 0 | **12 / 0 / 11,548 s** · **12 / 0 / 12,091 s** | `220910/220910` e `b26e09dd…` nos dois braços; composta **9 143,16** / **9 608,11** contra o teto herdado **11 313,03** |

Nove `SCRIPT ERROR` em nove logs? **Zero**, conferido log a log (`.err` dos nove arquivados ao lado:
`pin26b_suite.err` 702 B, `pin26b_reacoes.err` 1 271 B, `pin26b_import_frio.err` 607 B, os outros seis
452 B — os blocos de `native/af_mind` do **#38** e mais nada). E o `.err` do import expõe um furo do
próprio watchdog, que esta folha passa a registrar como **#98**: em `.tools/med_run.ps1` o
`Set-Content -LiteralPath $Out` é a linha **69** e o `[void]$log.Add("MED_RUN stderr_bytes=…")` é a **72** —
a linha que ele imprime no stdout **nunca** entra no log arquivado, porque o arquivo já foi escrito. Nos
nove `pin26b_*.log` a contagem de `stderr_bytes` é **0**, e o `602` que ele anunciou na janela do import não
fecha com nenhum dos dois números do arquivo (607 B em disco, 598 B com o CR removido). A testemunha nasce
e morre no stdout de quem chamou: quem redireciona para `/dev/null` fica sem ela, e fica sem saber que
ficou.

Dezoito arquivos entram com este parágrafo: os **nove** `.log` e os **nove** `.err` do clone, e o
`artifacts.sha256` regenerado por último sobre os **190** itens da pasta (147 do `d8f9af9` + 25 deste
`docs/` + 18 do pin, menos o manifesto). Os hashes dos **172** nomes já listados não se movem, exceto o
desta folha.

**Oito arquivos entram com o fecho, e eles são da régua, não da corrida.** Os quatro pares
`regua26c_anchors_1.log` / `_2.log`, `regua26c_cites_*`, `regua26c_ids_pagina26_*` e
`regua26c_ids_folha_*` são as três réguas corridas **duas vezes cada** na árvore final, com a linha 1
nomeando qual das duas corridas é o arquivo; os corpos dos quatro pares saíram **byte a byte iguais** ao
`diff`, que é a testemunha de que a régua é função da árvore e não da janela. O manifesto vai regenerado por
último sobre os **198** nomes medidos com `ls -a` nesta pasta (**190** de antes do parágrafo mais os **8**
novos, ele próprio fora da lista). A regeneração move **um** hash entre os **190** já listados — o desta
folha — e não perde nome nenhum. Os números da árvore final, com o corpus na mão: âncoras **42 · 3 799 ·
216 · 4 613 · 139** (**61** BRANCO + **73** rótulo fora do corpo + **5** link quebrado, **zero** na página
26 e **zero** nesta folha), cites **3 640 / 132 / 0**, e os **132** fecham por raiz — **90** em `.tools/`,
que é rasgo e tem **0** arquivos rastreados, **31** em `src/` e **11** em `tests/` —, ids da página **242 /
42**. É a mesma régua da linha 20 do §9 (**42 · 3 776 · 216 · 4 580 · 139**) lida **23 ponteiros** e **33
links** depois, e a diferença é esta folha mais o status mais a folha de contrato: prosa, não código.

Duas coisas a tabela não compra. A composta do clone (**9 143,16** / **9 608,11**) **não** se compara às
duas da worktree (**9 323,82** / **10 407,72**) como se fosse a mesma régua em dois códigos: são janelas
diferentes na mesma árvore, e a dispersão de 1 084 ms entre os braços C é maior que a folga que sobra do
teto — é o **#60** com o par na mão, e o **#62** porque a definição da composta mudou de grandeza sem
mudar de teto. E o `apoio=lamina` com `bloco_de_baixo=5` no clone é a mesma cláusula com **outro bloco
debaixo** que o do log pre-24 (`=8`, §7.1): a cava do rio re-escolhida pelo banco largo (`(5,41,55)`),
não a do estreito.

### Os índices do lote sobem para #95–#98, e a varredura de índice é foto, não estado

**Colisão de índice, outra vez, e desta vez com uma branch viva e não mergida.** Os três furos que a era
larga abriu como **#88/#89/#90** sobem para **#95/#96/#97** e o do watchdog, que ia ser **#91**, passa a
**#98** — commit `c2c0663`, 10 linhas de prosa, zero de código. O motivo é lido com horário:
`git grep -nE "#9[0-9]|#8[89]" feat/oraculo-nativo-fase4b-22 -- docs` devolve na página 22 o **#88**
("o `user://saves/world_alpha.json` é um só para todas as árvores") e o **#90** ("a testemunha deste lote
virou constante num dos lados"), **mais #92/#93/#94** — e esses dois primeiros **não** são os defeitos
desta perna. A varredura que publicou **#84/#85** rodou às **01:50:23** (o `3dc1d55`); os índices alheios
entraram na branch às **03:20:12**, e o meu `#88/#89/#90` entrou no `docs/` às **05:11:22** (`0d162fd`).
A varredura não estava errada, estava **velha**: num corpus onde três pernas escrevem ao mesmo tempo,
"livre conferido por varredura" vale até o próximo commit de outra folha, e a régua que precisa ser
corrida é `git grep` em **todas as branches**, não só nas árvores de trabalho. Quem confere depois disso
vê o outro lado também se movendo — às **05:25:52** a 4b tinha três commits a mais desde a minha leitura.

**Na `main` o índice mais alto em prosa é #64**, e é isso que torna o `#91` livre mas não seguro: a
varredura literal em `origin/main` achou `#87` e `#91` apenas dentro de linhas `AMOSTRA …
[svchost#87:20584=23%]` de log de carga — serviço do Windows, não furo. Um índice se confere pelo verbo
que o acompanha ("furo #NN", "**#NN**" em prosa de dossiê), não pelo `#NN` solto no corpus.

O bloco inteiro da perna passa a ser **#84–#87** (cava-lâmina, memoização, crash do `--import`, divisor
seco da cláusula de chuva) e **#95–#98**, com **#88–#94** de fora — a 4b e o passe de âncoras dela. A
soma dos **38** identificadores que o `verify_plan_ids.py` devolve ausentes na página 26 fecha por balde,
com a régua na mão: **10** hex (nove SHAs desta história mais `c81486d5…`), **3** tokens do watchdog
(`MED_RUN`, `decorrido_s`, `timeout_morto`), **2** prefixos de nome (`base26b` de log, `feat26` de
branch), **15** campos e asserções da sonda, **4** campos de gate/bake-off, **2** ids de bloco de outras
pernas (`PLANT` da 18, `WATER_RIVER` que esta recusa criar), **1** nome de régua (`cites`) e **1** palavra
de git (`mtime`) = **38**. O **31** que a linha 20 do §9 do dossiê publicava era do corpo antes de o §7.4 e
o §9 acrescentarem os nomes; está corrigido no commit do pin.

**E o parágrafo do pin moveu a própria régua que ele confere — é o **#94** dentro desta folha.** Medido no
tip `a7a06d0`, com o arquivo do `c2c0663` re-copiado para o lado como testemunha: **238 / 38** no
`c2c0663` contra **241 / 41** no tip, e os três nomes a mais são exatamente os que o §"O clone limpo do
tip" escreve em backticks — `a620352`, `c2c0663` e `stderr_bytes` (os dois primeiros são SHAs, o terceiro é
a linha do watchdog que o **#98** nomeia). A soma re-fecha nos mesmos baldes com **+2 hex** e **+1 token**:
**12** hex, **4** tokens do watchdog, **2** prefixos de nome, **15** campos da sonda, **4** de
gate/bake-off, **2** ids de bloco, **1** nome de régua, **1** palavra de git = **41**. Um número de censo
publicado num parágrafo que é ele próprio uma linha do censo só vale para a árvore em que foi corrido, e é
por isso que os dois pares acima têm commit no nome. A linha 23 do §9 da página, escrita depois deste
parágrafo, acrescenta o décimo terceiro hex ao citar o mesmo SHA, e fecha a página em **242 / 42** na
árvore do commit de documentos — que é o **#94** se repetindo uma folha depois de nomeado.

### O que §15 **não** afirma

1. **O pin é do tip `0d162fd`, não de `d8f9af9`.** A corrida acima rodou no clone de `0d162fd`, cuja
   árvore `src` é a de `d8f9af9` e cuja `tests` difere pela palavra do `71952fc`; o pin anterior desta
   folha (`e7e48e6`, guardado em `b934a6c`) continua sendo o do traçado estreito. Os números da **sonda
   com janela** (§5.2, `cor_rio_lago`, `cor_portador`, `cor_verm`) seguem sendo da árvore de trabalho:
   headless não compila shader, e o clone limpo não tem braço com janela nesta passada.
2. **Nenhuma das vinte e seis corridas deste § tem testemunha de amostrador.** O `MED_RUN` dá a janela de
   parede (`inicio`/`fim`/`decorrido_s`/`exit`) em **vinte e quatro** delas — as **quinze** da worktree e as
   **nove** do clone, incluindo o `--import`; o que falta é o CPU do Godot na janela. O amostrador do
   **#31** não foi ligado nem na era larga nem no pin, então `9,83 ms`, `29,05 → 14,63 ms`, `45,565 s` e as
   **quatro** compostas (duas da worktree, duas do clone) valem **contra o teto deles** e não **entre
   árvores**; é o **#56/#60/#61** na mesma forma que a 17 e a 24 publicaram. O `pid` existe em vinte e
   quatro, o `cpu=` da janela não existe em nenhuma.
3. **Nove dos dezessete logs da worktree rodam com `--path .`** (a suíte, os quatro runners e os **quatro**
   bake-offs), **seis** trazem o caminho absoluto da worktree — o gate, as duas suítes vermelhas, a sonda do
   leito e as duas janelas — e **duas** não têm linha de argumento nenhuma, que são `rerome26_reacoes_pre24`
   e `base26_26c7f33_reacoes`, nomeadas depois da tabela de runners. As **nove** do clone trazem todas o
   caminho absoluto `C:/tmp/aetherfall-pin-26b`, que é o instrumento do pin: um `--path .` num clone não
   responderia "qual clone". A identificação de árvore não
   é o argumento: é o rodapé (278 checagens, `base=220910`, `celulas=443`) casando com `d8f9af9`.
4. **A régua composta não fechou o #62**, e este § não diz que a árvore larga ficou "mais rápida": diz que
   os dois braços ficam **abaixo do teto herdado** e que a dispersão entre janelas (226 / 742 ms) é da
   mesma ordem da folga que sobra (1 647,46 / 905,31 ms).
5. **O `lago2` continua não medido** (**#95**) e o `move_rio` continua sem pareamento (mandato 3).
6. **As três réguas rodaram nesta árvore**, com os números na rodada do status (o commit delas é o último,
   e a folha parava aqui antes desta passada). O que elas mudaram **aqui**: quatro ponteiros de
   `src/main.gd` do §3.1 e do §3.6 do dossiê estavam **dentro do arquivo e fora do conteúdo** — `:343-344`
   e `:344` caem hoje em linha branca, porque o pouso da 24 empurrou o corpo de `_sim_tick`, e `:1310` era
   comentário de `setup_water_flow`, não a chave do `diagnostics()`. Re-derivados contra esta árvore:
   flush `:352`, spawner `:362`, `water_flow` `:1391`, `_sim_tick` `:352-362`. O `:1298-1307` do quiesce
   virou `:1335-1345` com a `_settled()` de `:1350-1355`, e a frase saiu do futuro: a condição já pergunta
   as três filas. É o **#28** na forma que ele sempre teve — a varredura numérica não abre a frase, e
   `casos objetivos` não vê um ponteiro que casa numa linha de comentário.
7. **Nada foi pushado.** A branch está local, `git ls-remote --heads origin` continua sendo a única prova
   de publicação, e o `push` é palavra do dono.
8. **A régua de identificadores achou um nome inventado nesta folha e ele não era meu**: a célula de
   testemunha da linha 15 do §9 do dossiê dizia `buraco_baixou` e `lamina_final` **verdes**, e nenhuma
   das duas palavras existe em `tests/water_world_test.gd` nem no [`sim26_gate_agua_commit.log`](sim26_gate_agua_commit.log)
   citado ao lado. Corrigida na mesma passada, com as letras que o log imprime (`agua_entra_na_cava`
   `fundo=true topo=false fila_final=0 quiet=true`, `quiesce_esgota_a_agua` `agua_no_disco=1 quiet=true`,
   as duas com `cava=[(6, 49, 85), (6, 48, 85)]`). É o **#96** do lado do nome: um log arquivado e uma
   frase que o log não sustenta.
