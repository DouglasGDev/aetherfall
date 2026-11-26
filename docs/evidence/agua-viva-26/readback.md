# Evidência do gate vermelho da perna 26 — rio vivo e escoamento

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
  mesher, `water_sim.gd`) e é outra corrida, noutra árvore.
- **Nada de tempo publicado.** A checagem 7 está vermelha por **ausência nomeada** —
  `MESH_FRAME_BUDGET_US=-1`, `mesh_frame_worst=NAO`, `diagnostics[water_flow]=NAO` — porque o teto
  da perna 24 mora em `perf/malha-orcamento-de-tempo-24` e ainda não pousou na `main`. Nenhum
  `worst_frame_ms` desta pasta é número de gate.
- **Nada de shader.** Headless não compila shader; a prova de `SHADER ERROR 0` e do par de PNGs é a
  sonda com janela do §5.2 da página, ainda por correr.
- **Nenhum censo alheio tocado.** O gate vive em runner próprio, no precedente de
  `tests/block_physics_test.gd` da perna 17: o `EXPECTED_CHECKS` de
  [`tests/aether_reactions_test.gd:149`](../../../tests/aether_reactions_test.gd#L149) continua
  **364** nesta árvore (os **367** citados nos registros da perna 24 são da branch
  `perf/malha-orcamento-de-tempo-24`, não da `main` desta base) e o smoke não tem constante de censo
  — ele imprime a própria contagem em
  [`tests/smoke_test.gd:350`](../../../tests/smoke_test.gd#L350), lida na corrida do verde.
- A **stderr** destas quatro corridas não foi arquivada (`med_run.ps1` só grava o fluxo de erro
  quando `-Err` é passado), então as cinco falhas de extensão da 22 que todo clone sem `native/`
  mostra (**furo #38**) não aparecem aqui — nem podiam: este runner não instancia `AfMindOracle`.

O commit deste gate é `test/` puro: runner + `.uid` + estes quatro logs + o §5.1.1 da página. O
`artifacts.sha256` é gerado **por último**, depois de qualquer reescrita de log.
