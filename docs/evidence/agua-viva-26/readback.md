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

Oito corridas, braços alternados, uma janela só (`feat26_pareo_A_base1.log` … `_C_feat2.log`), com o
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
