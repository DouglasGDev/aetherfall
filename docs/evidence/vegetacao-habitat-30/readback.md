# Readback — censo de habitat e de custo do campo de vegetação (dossiê 30)

Sonda de **medição**, não de gate: ela não asserciona nada, só imprime o que o rascunho
`src/world/vegetation.gd` faz quando roda de verdade. A pauta
[`../../planos/30-vegetacao-viva-estado-e-multimesh.md`](../../planos/30-vegetacao-viva-estado-e-multimesh.md)
foi escrita **sem** estes números — ela os pedia; esta folha os devolve.

## Vínculo de revisão (STAMP)

A sonda roda em worktree próprio, `C:/Aetherfall/.qoder/worktrees/med-habitat-30`, ramo
`docs/medicao-habitat-30`, porque o centro do assunto — o rascunho — **não está em ref nenhum**:
ele vive como `??` na árvore primária, escrito por outra mão.

```
HEAD=ce2925091973110fe7637f97ccbc1acbe2b80dae   (main = mesmo SHA, gap zero)
src_tree=e1b771f49a8ca01b1090c9a55da91c72dfb34e4b
tests_tree=9b771c91e3cb21e6dd53670ee2600a22f194bdb2
porcelain_src_tests=?? src/world/vegetation.gd  ?? src/world/vegetation.gd.uid
```

O `src_tree` acima é o da **cabeça**, não o da pasta: `vegetation.gd` está fora dele. Por isso o
instantâneo medido é identificado por conteúdo:

| grandeza | valor |
| --- | --- |
| instantâneo selado e corrido | **717 linhas**, sha256 `94bd4793d68cd2d645f0e340287d7daf1220532e8e9e78fa5ac4a785df105e56`, mtime `2026-12-01 20:28:21 -0400` |
| rascunho na primária **depois** da corrida | **755 linhas**, sha256 `e74686d45d21b12057b48a9e23859fb61257b3cbaa819fe3158cf3d8b60ce3c3`, mtime `20:36:36` |
| leituras da mesma linha na pauta | 670 → 717 → 755 (quatro minutos entre duas) |

Consequência lida, não contornada: **todo número desta folha é do instantâneo de 717 linhas.** O
arquivo se moveu 38 linhas enquanto a sonda rodava, e é o **#28** com o prazo mais curto que a casa
tem — a pauta já o registra (§1, "Como ler os ponteiros").

## Como a sonda corre

```
godot --headless --path . --script res://.tools/_veg_habitat_probe.gd
```

Executado com `C:/Aetherfall/.tools/Godot_v4.7.2-stable_win64_console.exe` (o `godot` não está no
PATH desta máquina) na árvore importada a frio — a importação tem arquivo selado
([`_veg_import.log`](_veg_import.log), **336** linhas, `[ DONE ] loading_editor_layout` no fim, `SCRIPT ERROR`
**0**, `ERROR` **4**). O que o log da corrida decide, conferido nele e não em memória: **24** linhas das quais
**16** com prefixo `SONDA30`, `SCRIPT ERROR` **0**, sha256
`0adb54c1988697a5a4c8c3016abe0e4055d54e9d06ecdf45eaf579d22d55ed69`. **O exit code não tem linha no arquivo**:
esta folha afirmava `GODOT_EXIT=0`, e a string não existe no selo — a asserção foi lida do console no momento
da corrida, e console não é artefato. É a face (a) do **furo #214** da pauta, com o remédio escrito lá
(re-corrida em janela livre com o `echo "GODOT_EXIT=$?" >>` dentro do próprio log).

A sonda **instancia a classe real** (`preload("res://src/world/vegetation.gd")`), não reimplementa
as regras. Existiu um segundo instrumento nesta mesma janela —
`.tools/censo_habitat_30.gd`, 29 871 B, mtime 20:27, obra de outra mão — que re-implementa as
regras de habitat como aritmética local lida do arquivo **como texto**. Ele foi preterido por
isso: um instrumento que copia a regra não pode ser pego pela regra errada.

### O vermelho do instrumento, arquivado

A primeira corrida **não mediu nada**: `SCRIPT ERROR: Out of bounds get index '0' (on base:
'PackedByteArray')` em `BlockDefs.is_solid` ([`src/world/block_defs.gd:169`](../../../src/world/block_defs.gd))
dentro de `surface_height`, uma única linha `SONDA30` impressa e o resto do stdout tomado pelo erro.
Causa: a mesa de blocos é `static var` e `init_tables()` é chamada por quem monta o mundo — o boot
([`src/main.gd:147`](../../../src/main.gd)) e os três runners (`aether_reactions_test.gd:404`,
`fp_viewmodel_render_test.gd:42`, `simulation_rng_test.gd:50`). Um `--script` próprio não passa por
nenhum dos dois. É a família **#44/#56** do lado do instrumento: o log cresce, o número não existe.

**A testemunha selada é excerpto, e dizer isso é parte da testemunha.**
[`sonda_vermelho_instrucao.log`](sonda_vermelho_instrucao.log) tem **17** linhas e **1 032** bytes
(sha `3c0160db…`): os três `ERROR` do boot, a banner do motor, **1** linha `SONDA30`, **1** bloco
`SCRIPT ERROR` com o backtrace `is_solid ← is_solid_xyz (voxel_world.gd:1265) ← surface_height
(voxel_world.gd:1376) ← _initialize (.tools/_veg_habitat_probe.gd:48)` — que é o que sustenta a **causa**
acima, linha por linha — e uma última linha solta imprimindo **`240333`**, cuja grandeza ninguém registrou
(contagem de erros? bytes? código de saída?). O log **completo** daquela corrida media **93 MB** e a frase
que esta folha publicava antes, "**222 954** `SCRIPT ERROR`", foi lida dele **antes** de o excerpto ocupar o
lugar: nenhum dos dois números tem arquivo selado que o re-produza, e o selo carrega um valor que não
bate com a prosa. É o **#97** com outra face — lá o instrumento pisava a testemunha pelo nome fixo, aqui a
cópia **encolheu** a testemunha e o número ficou na frase — e por isso ele está aberto como **#214**, com a
conclusão qualitativa (o caminho do `--script` não inicializa a mesa) **inteira** preservada pelo excerpto.

## As linhas literais

[`sonda_ce29250_717.log`](sonda_ce29250_717.log): **16** linhas com prefixo `SONDA30` sobre **24** linhas de
arquivo — as **oito** primeiras são o boot (**3** blocos `ERROR` do `native/af_mind` ausente, o **#38**, + o
banner do engine + uma linha em branco), as **16** restantes estão transcritas abaixo na ordem do arquivo.

```
SONDA30 cab=ok seed=20261116 gen_version=7 grid=128x128 colunas=16384 sea=26 geracao_ms=1264.3
SONDA30 relevo bioma=[gelo=4962 arido=6 temperado=8876 pantano=2540] molhadas=3584 banda=1540 copas=0 acima_do_mar=14039
SONDA30 topo 1=7960 3=60 4=2522 5=4913 7=929
SONDA30 altura_sobre_o_mar 1-2=335 3-4=1285 5-8=1224 9-16=3117 <=0=2345 >16=8078
SONDA30 umidade_hist 0-49=7209 100-149=944 150-199=651 200-254=1171 255=2349 50-99=4060
SONDA30 aptidao_so_umidade capim=3779 samambaia=1950 junco=4171 musso=7147 | com_penalidade_12 capim=2128 samambaia=1349 junco=3538 musso=2578 | colunas_que_perdem_tudo=5572
SONDA30 boot varridas=4980 postas=2500 teto=2500 custo_ms=162.1 | censo nada=13884 capim=647 samambaia=0 junco=868 musso=985 vivas=2500
SONDA30 boot_recusas sem adulto vizinho=0 solo=2448 bioma=4548 copa=1261 umidade abaixo do piso=2868 umidade acima do teto=31 junco fora do canal=1270 coluna molhada e a especie nao e junco=601
SONDA30 boot_leituras=46512 amostradas=0
SONDA30 passo1200 total_ms=1823.9 media_us=1515.9 pior_us=4231 mudancas_teto=12 pior_mudancas=11 podadas=0 sujo_max=2502/4096 resyncs=0
SONDA30 censo_apos_60s nada=10164 capim=1846 samambaia=0 junco=2407 musso=1967 vivas=6220 (antes capim=647 samambaia=0 junco=868 musso=985)
SONDA30 fluxo nascidas=2776 crescidas=5269 espalhadas=944 mortas_idade=0 mortas_seca=0 mortas_disturbio=0 transbordos=0 leituras=531718
SONDA30 recusas_apos_60s sem adulto vizinho=66527 solo=3426 bioma=4581 copa=1261 umidade abaixo do piso=3853 umidade acima do teto=299 junco fora do canal=1481 coluna molhada e a especie nao e junco=1019
SONDA30 leituras_por_passo=404.3 consultas_por_amostra=4.21 teto_amostras=96
SONDA30 reprodutivel iguais=16384/16384 assin_a=224975818 assin_b=224975818
SONDA30 disturbio col=2,0 especie_antes=3 depois=3 mortas_disturbio=0
```

## O que cada linha devolve para a pauta

**1. A promessa de hash do §6 deixou de ser argumento e virou medida.** Dois `Vegetation` novos,
mesmo mundo, mesmo `plantar_boot()`, 400 passos cada: **`iguais=16384/16384`** e a mesma assinatura
`224975818` nos dois lados. O campo é reconstituível pela semente — que é exatamente a razão que o
`clear()` do rascunho declara e que a pauta §6 defendia com analogia ao rio. A checagem
`campo_reprodutivel_pela_semente` (§7 item 2) nasce **verde no instrumento** antes de existir como
gate: ela é falsificável e foi falsificada-em-nenhum-sentido.

**2. O custo do boot não é o custo do rio — é 3,5× ele.** A linha de teto do §4 comparava
`plantar_boot()` à projeção do rio (`setup_ms` de **43,7 – 46,8 ms**, medidos na perna 26). Medido
na 717: **`custo_ms=162.1`**. E o teto morde: `varridas=4980` de `BOOT_VARRIDURAS=8192`,
`postas=2500` com `teto=2500` — ou seja, **`BOOT_PLANTAS` é a constraint ativa, `BOOT_VARRIDURAS`
nunca é alcançada** (61 % das varreduras). Corolário para o `Rodar.bat`: 162 ms entram no boot que a
casa já mediu em ~7,5 s, ~2,2 % dele.

**3. `samambaia=0` — e o instrumento não sabe dizer por quê.** A espécie existe (`V_SAMAMBAIA = 2`),
tem linha em `BIOMAS_OK`, e **não planta uma coluna** nem no boot (`samambaia=0`) nem depois de 60 s
de campo crescendo (`samambaia=0`, com `nascidas=2776` no total). `COPA_OK = [0, 2, 1, 0, 0]` faz
dela a **única** espécie que exige copa. O comentário do autor em `:455-456` conta que ele já tinha
visto o zero — "nasceu zero plantas em 9 005" — e consertou o pilar do solo. **O zero continua.**
A causa não é legível **pelo instrumento**: `recusas()` agrega por **motivo** sobre todas as espécies
(`_recusas` são 8 slots de motivo, nenhum de espécie), então a coluna que diria "samambaia recusou 4 548×
por bioma" não existe. Ela pôde ser reconstruída aqui por cruzamento de duas linhas (**item 4**), que é o
jeito lento e não-repeatível de ler o mesmo fato — um runner não cruza nada. Isto é o **#205** abaixo.

**4. O predicado de copa foi lido na altura errada — por esta folha, e a resposta estava no mesmo
arquivo.** A versão anterior deste item publicava as **`copa=1261`** recusas como prova de que `_e_copa`
era verdadeiro em alguma coluna, contra o meu **`copas=0`**. É falso, e desfaz-se com duas linhas do log
selado. (a) `REC_COPA` tem **duas** branches excludentes na versão de 717 — `COPA_OK[sp] == 1 and not
_e_copa` (**512-515**) e `COPA_OK[sp] == 2 and _e_copa` — e `COPA_OK = [0, 2, 1, 0, 0]` dá `1` só à
samambaia, `2` só ao capim: com `copas=0` sobre as 16 384 colunas, `_e_copa` era falso em **todas** as
4 980 varridas, logo os 1 261 são **todos** samambaia recusando por **falta** de copa. (b) A linha do
histograma de topo, uma acima da que foi lida, diz `topo 1=7960 3=60 4=2522 5=4913 7=929` — **929 colunas
(5,67 %) têm `LEAVES` como próprio topo**, e nenhuma tem `WOOD`. Não há dois leitores discordando do mesmo
voxel: `surface_height()` **devolve a copa**, então uma janela em `+1..+2` é fadada a zero num mundo onde a
folha é o retorno. O rascunho de **755** mede a mesma razão sozinho ("466 de 8 192 com topo `LEAVES`" =
5,69 %, comentário de `_ler_ambiente`) e desce o pilar por causa disso, com o chão "**3 a 8 voxéis** abaixo"
e a nota de que um desenhador que chamasse `surface_height` de novo "plantaria a samambaia em cima da
folha". Duas árvores, duas amostras, mesma razão, nenhuma cópia da outra. **Consequência para o gate**: a
autoridade é o **chão descido** (`_e_topo` depois do laço), não o topo devolvido, e o custo por coluna muda
de forma — a shape de 717 gasta 11 consultas na coluna seca e 7 na molhada (média medida **9,34** =
`boot_leituras=46512` / `varridas=4980`); a de 755 gasta `9 + k` / `5 + k`, então a **média cai** e o **pior
sobe a 17**. `leituras_por_passo` do gate carrega o pior.

**5. O custo por passo cabe, e a unidade que morde é a mudança, não a amostra.** Sobre 1 200 passos
de 0,05 s: `media_us=1515.9` (**3,0 %** dos 50 ms do `SimClock`), `pior_us=4231`, `total_ms=1823.9`.
`mudancas_teto=12` e `pior_mudancas=11` — `MUDANCAS_POR_PASSO` é o teto que **encosta**, enquanto
`SUJO_MAX` fica em `2502/4096` e `podadas=0`, `resyncs=0`, `transbordos=0`. A leitura média é
**`consultas_por_amostra=4.21`**, `leituras_por_passo=404.3` de um teto de 96 amostras — o caminho
caro de 11 consultas do `_ler_ambiente` é o da coluna apta seca, não o da amostra típica: 88 % das
amostras saem antes. Nota de escala: **4 231 µs é 53 % do `MESH_FRAME_BUDGET_US` de 8 000 µs**, e os
dois gastos caem no mesmo frame — mas o teto de 8 000 é do mesher, e a vegetação não passa por ele
(§3 da pauta, **#204**). Nada aqui é régua de gate; é o piso do número que o gate vai escrever.

**6. Não há teto de população depois do boot.** `vivas` sai de **2 500** (o teto) para **6 220** em
60 s — 2,48× — com `nascidas=2776` e **`mortas_* = 0` nas três causas** (idade, seca, distúrbio) e
`transbordos=0`. `BOOT_PLANTAS` é cota do **boot**, não do campo. Duas metades do ciclo de vida não
têm testemunha nenhuma nesta corrida: **morrer nunca aconteceu**, e `VIDA_PASSOS`/`SECAS_MAX` não
foram alcançados em 1 200 passos. O gate precisa de um braço que **envelheça** o campo (ou de N
passos suficiente), senão a folha "morrer" do ciclo entra no histórico sem nunca ter corrido — que é
o padrão que a casa cobra ("um `SCRIPT ERROR` dentro de um passo de teste derruba checagens em
silêncio", mandato 1, aqui na forma mais suave: um zero que nunca foi testado).

**7. O `block_changed` que o `setup()` assina não matou nada.** O rascunho declara ser a terceira
leitora do sinal. A sonda plantou, achou uma coluna viva, e escreveu `AIR` no topo dela com o
`set_block` do mundo: **`especie_antes=3 depois=3 mortas_disturbio=0`** — o distúrbio não chegou.
Ou a conexão não produz o efeito que o comentário promete, ou o efeito exige outra condição que a
sonda não deu. A pauta §1 item 5 já tinha lido que as duas asserções de contagem são **de piso**
(`conns >= 1`), então nada em gate pousado acende por isso. **A porta do pastagem (§5) depende
justamente desta via** — a colheita entra por chamada explícita *porque* o sinal não cobre mordida —
e se o sinal também não cobre **derrubar o chão**, a premissa do §5 é mais larga do que a pauta diz.
Fica como vermelho a reproduzir pela perna de código, não como conclusão desta folha.

**8. A escolha `UMID_ALTURA_POR_BLOCO = 4` tem número agora.** O rascunho justifica o 4 contra o 12
em prosa ("a 12 por bloco ele virar deserto aritmético"). Re-rodada a fórmula da pauta com 12 por
bloco sobre a **mesma** umidade lida do `_ler_ambiente`: colunas aptas só pela umidade caem de
`capim=3779 samambaia=1950 junco=4171 musso=7147` para `2128 / 1349 / 3538 / 2578` — musso **−64 %**
— e **`colunas_que_perdem_tudo=5572`** (34 % do mapa) ficam sem nenhuma espécie. O planalto está
`>16` blocos acima do mar em **8 078** de 16 384 colunas, então a penalidade de altura é o filtro
dominante, e o 4 é o que impede o deserto. Promessa do autor **confirmada com número**.

**9. O relevo onde tudo isso se decide.** `bioma=[gelo=4962 arido=6 temperado=8876 pantano=2540]` —
a zona árida tem **6 colunas**, o que torna `UMID_MAX` do capim irrelevantes neste seed; `molhadas=3584`
(21,9 %); `banda=1540` — que **casa exatamente** com `celulas=1540` do `rio_e_canal_continuo` pousado
da perna 29, lida por um instrumento independente: duas leituras do mesmo rio concordando; `topo`
`1=7960 3=60 4=2522 5=4913 7=929`, a mesma distribuição da assinatura pinada
`1=484 3=6 4=163 5=313 7=58` (1 024 colunas) trazida para 16 384 — proporção conferida, não assumida.

## Furos abertos por esta folha

**#205 — os contadores de recusa agregam por motivo sobre todas as espécies, então uma espécie que
nasce zero é indecodável pelo instrumento publicado.** Medido: `samambaia=0` no boot e `samambaia=0`
depois de 60 s com `vivas=6220`, e a linha de recusas do mesmo passo (`sem adulto vizinho=66527
solo=3426 bioma=4581 copa=1261 …`) é **global** — `_recusas` são 8 slots indexados pelo motivo, sem
dimensão de espécie. O autor do rascunho já pagou este preço, em **duas** versões do arquivo: na selada
de **717** linhas o docstring do `COPA_OK` conta que a samambaia, "testada depois — nunca ganhava uma
célula" (linhas 99-105 daquela árvore); na de **755**, hoje na primária, o comentário de `_ler_ambiente`
diz "nasceu zero plantas em 9 005 (`samambaia=0`, veg_probe run 3)" e descreve o pilar descido
(linhas 452-457). Nenhuma das duas versões está em ref — as duas foram lidas com `sed` na árvore de
trabalho, não com `git show` — e o zero continua nesta semente. Dono: a perna de código da 30, com a
checagem de censo
**por espécie** no `recusas()` (motivo × espécie) pagando o número. Reabre sem custo para quem chegar
depois: a régua é uma linha em `stats()`.

**#206 — a pauta mediu a janela do próprio instrumento e publicou o número como se fosse do mundo.** A
primeira versão deste readback, e a folha 30 §11 com ela, liam `copas=0` (varredura `surface_height+1..+2`)
contra `copa=1261` (contador do rascunho) como **divergência entre dois leitores do mesmo voxel**, e
inferiam que o bucket só cresce onde `_e_copa` é verdadeiro. As duas coisas são falsas (**item 4**): a
folha **é** o topo que `surface_height` devolve em 929 colunas, e `REC_COPA` dispara em duas branches
opostas, então os 1 261 vieram todos da branch "falta copa". O número descrevia a janela da régua, não o
relevo. Dono: a pauta 30 §7 item 4, que nomeia o **chão descido** como autoridade e o **pior por coluna
(17 consultas)** como a grandeza do teto. Reabre, com número: a corrida do rascunho de 755 nesta semente tem
de devolver `samambaia > 0` nas duas janelas — o zero de hoje é consequência do predicado antigo, e enquanto
a shape nova não rodar a causa fica **deduzida**, não medida.

**#215 — um bucket de recusa que para de se mover é indistinguível de um bucket que nunca é escrito.**
Medido nas duas linhas de recusa do mesmo log: `copa=1261` no boot e **`copa=1261`** depois de 60 s, com os
outros seis buckets andando (`sem adulto vizinho` 0 → 66 527, `solo` 2 448 → 3 426, `bioma` 4 548 → 4 581,
`umidade abaixo do piso` 2 868 → 3 853, `acima do teto` 31 → 299, `junco fora do canal` 1 270 → 1 481,
`coluna molhada…` 601 → 1 019). Aqui a causa é geométrica (**#206**), mas o instrumento não a mostra: uma
régua que só olha o valor final de um contador vê nele a mesma coisa que veria num bug de escrita. É a
família do **#44** dentro do `stats()`. Dono: a pauta 30 §7 item 5, com o item 10 (motivo × espécie) como
pré-condição para a asserção ser expressável.

## O que esta folha **não** afirma

- Não há **nenhum** pixel medido aqui: a sonda é `--headless`, não exercita `RenderingDevice`, e o
  `VegetationFx` **não existe** — o custo de desenho (§3 e §7 item 9 da pauta) continua sem número,
  e é o **#204**.
- Não há gate: nenhuma linha desta folha é asserção. `EXPECTED_CHECKS` do runner proposto é
  `[TARGET] = 19` (`5` de abertura + `11` de gate + `3` de fechamento, pauta §7) — eram `17` quando esta
  folha foi escrita, e os dois a mais são exatamente os itens pagos por medição aqui: o censo por espécie
  (**#205**) e o `mortas_* = 0` das três causas.
- Os três censo pousados (reações **367**, bake-off **12**, áudio **84**) não se movem, porque nada
  aqui escreve `tests/`.
- Nenhum número desta folha vale para o rascunho de **755** linhas. A sonda precisa ser re-corrida
  contra ele antes de qualquer perna de código usar estas linhas como premissa.

## O selo (artefatos desta corrida)

A pasta leva `.gdignore` **antes** do primeiro artefato, que é a regra que o **#45** cobrou na 23 Fase 2 e
o **#47** na da 26: recorte de sonda dentro do projeto sem sidecar de import é `??` em todo clone limpo.
O instrumento sai do `.tools/` (gitignored) e entra aqui **por cópia byte a byte**, porque a casa já tem o
débito registrado de "a sonda correu com um instrumento que não está no worktree nem no hash" (pouso da
29). Conferido: `sha256sum` do original em
`C:/Aetherfall/.qoder/worktrees/med-habitat-30/.tools/_veg_habitat_probe.gd` = `0bf8385d85250528e3dc9d21c61ecccb6f37ccd58b0b370542c3499c6ea6325d`,
o mesmo da cópia selada, **257** linhas, CR **0**.

| arquivo selado | o que é |
| --- | --- |
| `.gdignore` | o guarda de import, contado no manifesto (furo **#162**: dotfile fora do selo) |
| `_veg_habitat_probe.gd` | a sonda que produziu as linhas literais acima — `--headless --script`, sem asserção |
| `sonda_ce29250_717.log` | a corrida boa **sobre** o instantâneo de **717** linhas de `vegetation.gd` (o `717` do nome é o arquivo-entrada, não o log: este tem **24** linhas) — `SCRIPT ERROR` **0**, 16 linhas `SONDA30`, sha `0adb54c1…`; **sem** linha de exit, o **#214** face (a) |
| `_veg_import.log` | a importação a frio da árvore onde a sonda correu — **336** linhas, `SCRIPT ERROR` **0**, `ERROR` **4**, `[ DONE ] loading_editor_layout` no fim, sha `1db34c843cf3…` |
| `sonda_vermelho_instrucao.log` | **excerpto** (17 linhas / 1 032 B) da corrida que não mediu nada: 1 `SCRIPT ERROR` com o backtrace que nomeia a causa, 1 linha `SONDA30` e a sentinela `240333` sem grandeza registrada — o #97 de cara nova, aberto como **#214** |
| `readback.md` | esta folha |
| `artifacts.sha256` | o manifesto, cortado por último e de fora da pasta |

**Duas coisas ficam fora do selo, e é decisão, não esquecimento.** A entrada da corrida — `src/world/vegetation.gd`
de **717** linhas, sha `94bd4793d68cd2d645f0e340287d7daf1220532e8e9e78fa5ac4a785df105e56`, ainda viva em
`C:/Aetherfall/.qoder/worktrees/med-habitat-30/src/world/vegetation.gd` — e o rascunho de **755** linhas da
primária (`e74686d45d21b12057b48a9e23859fb61257b3cbaa819fe3158cf3d8b60ce3c3`). Copiar qualquer uma das duas
para dentro desta branch **é** exercer a opção (a) do §10 da pauta — comitar código de outra mão — e essa é
palavra do dono, não desta folha. Quem precisar re-corrida lê o caminho acima e confere o sha.

**O corte do manifesto, e o que ele foi conferir.** `ls -1A` da pasta menos `artifacts.sha256` ele mesmo,
gravado **de fora** da pasta, com a lista de arquivos capturada **antes** do `rm`: **6** entradas —
`.gdignore`, `_veg_habitat_probe.gd`, `_veg_import.log`, `readback.md`, `sonda_ce29250_717.log`,
`sonda_vermelho_instrucao.log` — com `sha256sum -c` devolvendo **6** `: OK`, **0** `: FAILED` (exit **0**) e
CR **0** no arquivo do selo. O CR é do manifesto, não da pasta: os dois logs selados são stdout do console
de Windows e carregam CRLF — **24** `\r` nas **24** linhas de `sonda_ce29250_717.log` — e o selo confere
bytes, não codificação de linha. Este é o **terceiro** corte, e os dois anteriores têm testemunha com
número: o `readback.md` selado no primeiro era `5de33ea9…` e o `sha256sum -c` daquele corte devolvia **5**
`: OK` / **1** `: FAILED`; o do segundo era `d3ee486f…` e a **mesma** dupla (`5 OK` / `1 FAILED`) voltou
quando esta folha foi reescrita para corrigir o **#206** — os dois `FAILED` são a mesma coisa, a folha
mudou depois de selada, e é por isso que a regra é cortar **por último** e re-cortar a cada edição. As **16** linhas `SONDA30` transcritas em "As linhas literais" acima
foram conferidas contra o arquivo selado: `diff` entre o bloco e `grep '^SONDA30' sonda_ce29250_717.log`
devolve **vazio** (descontado o espaço final que o log escreve em cada linha), que é exatamente o que o
**#214** exige — número que cabe no arquivo. A re-corrida que poria a linha de exit dentro do log **não**
foi corrida nesta janela: `Get-CimInstance Win32_Process -Filter "Name like '%Godot%'"` dava **dois**
processos vivos às 21:1x, e a regra de medição serial da casa vale antes do desejo de fechar a asserção.
