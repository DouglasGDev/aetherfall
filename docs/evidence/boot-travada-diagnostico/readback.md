# Travadas ao carregar o jogo — o par PC × código

Folha de números do pedido do dono: **"nao sei se ~e o pc mas ao carregar o game, da umas travadas,
verifique por favor"**. A pergunta tem duas metades e a folha responde as duas com número: **o que trava**
e **se é a máquina**. Nenhum número aqui é de cabeça — cada linha citada existe nos `.log` desta pasta, e
cada arquivo desta pasta tem o `STAMP` da árvore que o produziu.

## 0. A resposta, e a linha que a decide

**Não é o PC.** A travada de vários segundos ao carregar é **o carregamento do gguf dentro do
`add_child`, chamado no thread principal**, e ela existe com o oráculo desligado também — em versão menor.
As três peças, cada uma com a linha:

| Afirmação | Testemunha |
| --- | --- |
| O quadro de **9 130,65 ms** (A) e **11 189,01 ms** (A2) é o passo do pack que carrega o modelo | `bh2_bh_A_llm.log:48` → `passo 1->2 load_ms=335 gguf carregado (estado 3)`; `bh2_bh_A2_llm.log:48` → `passo 1->2 ... gguf carregado (estado 3)` |
| A ponte mede esse bloco como **8 953 ms** / **11 034 ms** | `bh2_bh_A_llm.log:49` → `LLM_PONTE load_ms=8953 open_ms=335`; `bh2_bh_A2_llm.log:49` → `LLM_PONTE load_ms=11034 open_ms=73` |
| O jogo **não publica esse número**: o F3 imprime `open_ms` (335 / 73 ms) no rótulo "load" | `:49` imprime os dois lado a lado com a ressalva `(o F3 publica open_ms como load)`; `af_mind_runtime.gd:171` faz `af_load_ms = float(ext.open_ms())`; o `ext.load_ms()` tem **zero** chamadores em `src/` |
| **Sem** o oráculo o mundo ainda trava ~7 s no primeiro quadro | `bh2_bh_B_sem.log:40` → `TRAVADA #0 t=7025 ms periodo_ms=7022.98 origem=malha+compila+flora+tick`, com `BOOT_BLOQUEIO ... llm_ligado=false` (`:36`) |
| A máquina estava livre nas duas janelas de bh2 e **ocupada** na de bh1 | censo `tools/carga_por_janela.ps1` abaixo — o `llama-server` estrangeiro só existe em bh1 |
| A simulação de 20 Hz **nunca** atrasou | `dropped_ticks=0` nos seis braços; `worst_step_ms` 13,48 – 19,06 ms |

A travada tem **duas causas distintas e as duas são código**: um bloco de ~7 s no boot (geração + malharia +
flora + compilação de shader dentro do `add_child`) e um bloco de **9–11 s** quando o pack avança o passo
`1->2`, que é o `llama_model_load_from_file`. O segundo é o que ele sente como "travadas ao carregar", e é
**27× sub-noticiado** pelo jogo.

## 1. Vínculo de revisão — o que correu em que árvore

Duas séries de três braços, **seriais**, cada braço com o `STAMP` de 14 chaves e o `MED_RUN` do wrapper.
As chaves que diferem entre as séries, lidas nos logs:

| Chave | bh1 (série 1) | bh2 (série 2) |
| --- | --- | --- |
| `head=` | `3f76745adad0b823758f9fa3b0de61b6ffd6f3af` | `844828927bad2ed5425d5a3752e2cb1926a81539` |
| `src_tree=` | `c0499ee7c784…` | `211af26c94dfccc4ad1dd158bf9302b1063ae2b2` |
| `tests_tree=` | `9a3d4d8407a2…` | `87d760da6a838ad5d16ed883984a2d73b1c785e7` |
| `probe_md5=` | `9e4e44545a372cf639e2650a06f9a3e` | `015f65834f8d38c05b5aef67690217ed` |
| `cena_md5=` | — (a cena não era carimbada) | `8e639c883d5aa4d4356c448134b9c041` |
| `dll=` | `8a45ca3a6f50561ad87f229c335e4458` | `8a45ca3a6f50561ad87f229c335e4458` |
| `gguf=` | `2740937888` | `2740937888` |
| `porcelain_src_tests` | 5 | 5 → 6 → 7 |
| `concorrente_vivo_na_janela=` | `[pid=46124 …] [pid=44092 …]` | `[nenhum]` |

O instrument novo (`bh2_boot_hitch.gd`, `015f6583…`) é **byte a byte** o `.tools/boot_hitch.gd` da árvore de
trabalho hoje — conferido por md5, não por memória. Os dois `head` são **ancestrais** do `main` atual
(`ba7b8f6cd5574ef109b1b4f69087ce0d7972430f`), ambos na branch `fix/flora-aquatica-sem-colisao-38` no momento
da corrida, e entre eles o diff de código é **exatamente dois arquivos**:

```
$ git diff --name-only 3f76745 8448289 -- src tests
src/world/vegetation.gd
tests/vegetation_world_test.gd
```

`MED_RUN` dos seis braços — o `decorrido_s` é o que prova que as séries são **corridas reais** e não
reimpressões:

```
bh1 A_llm  exe=...Godot_v4.7.2-stable_win64_console.exe  timeout_s=200  decorrido_s=53.6  exit=0  timeout_morto=False
bh1 B_sem  ...                                                          timeout_s=160  decorrido_s=52.3  exit=0  timeout_morto=False
bh1 A2_llm ...                                                         timeout_s=200  decorrido_s=52.4  exit=0  timeout_morto=False
bh2 A_llm  ...                                                         timeout_s=200  decorrido_s=51.1  exit=0  timeout_morto=False
bh2 B_sem  ...                                                         timeout_s=160  decorrido_s=49.6  exit=0  timeout_morto=False
bh2 A2_llm ...                                                         timeout_s=200  decorrido_s=50.1  exit=0  timeout_morto=False
```

Nenhum braço foi morto por timeout e nenhum saiu com código diferente de zero.

## 2. Por que as duas séries não se comparam em grandeza

Duas razões, e as duas estão nos logs — é o **#60**/**#31** da casa com as duas metades na mesa:

1. **Janelas diferentes, com concorrente nomeado numa delas.** A série bh1 rodou com um
   **`llama-server` estrangeiro a 536–588 % de um núcleo** durante as três corridas (§5). A série bh2 não
   tem processo estrangeiro nenhum no censo.
2. **Código diferente.** Os dois `head` diferem em `src/world/vegetation.gd` (o arquivo acima), que é
   justamente o que a sonda carimba em `veg=`. O `mesh_ms` médio cai de **5 954 / 6 206 / 5 964** para
   **4 950 / 4 965 / 4 916** entre as séries.

O que **sobrevive** à comparação é o **mecanismo**, não a grandeza: em ambas as séries o maior quadro do
braço com oráculo é atribuído a `llm`, em ambas o braço sem oráculo tem o quadro de boot e **zero** buckets
`llm+*`, e em ambas a identidade dos ms congelados fecha. **Nenhum número de bh1 é usado como medida de
custo do código de hoje** — ele entra como testemunha do mecanismo e como a metade "PC" do par.

## 3. A cadeia do mecanismo, lida no código

Ordem real, com o arquivo e a linha em que cada elo está hoje:

1. [`src/main.gd:155`](../../src/main.gd#L155) — `func _ready()`.
2. [`src/main.gd:165`](../../src/main.gd#L165) — `_start_llm_host()` roda **antes** da geração do mundo. O
   comentário de [`:158-164`](../../src/main.gd#L158-L164) diz a regra: *"o `load_pack` do gguf e uma chamada
   sincrona da extensao e o frame que o executa trava o tempo do load"*.
3. [`src/ai/af_mind_runtime.gd:165`](../../src/ai/af_mind_runtime.gd#L165) —
   `ext.load_pack(MindOracle.MODEL_ALIAS, _resolved_model())`.
4. [`native/af_mind/src/mind_pack.cpp:566`](../../native/af_mind/src/mind_pack.cpp#L566) —
   `llama_model_load_from_file`, com o relógio fechando em
   [`:574`](../../native/af_mind/src/mind_pack.cpp#L574) `g.load_ms = ms_decorrido(t0, t1, freq)`.
5. [`native/af_mind/src/register_types.cpp:247`](../../native/af_mind/src/register_types.cpp#L247) e
   [`:754`](../../native/af_mind/src/register_types.cpp#L754) — `load_ms` **está ligado** à classe da
   extensão.
6. **Ninguém chama.** `grep -rn "ext.load_ms" src` → **0 ocorrências**; `ext.open_ms` → **1**, em
   [`af_mind_runtime.gd:171`](../../src/ai/af_mind_runtime.gd#L171).

O elo que decide o sintoma é o 6: o número existe, é medido pela ponte, é exposto ao GDScript, e não tem
comprador. O que o jogo mostra no F3
([`:93`](../../src/ai/af_mind_runtime.gd#L93), `"llm: %s  ctx %d  load %.0f ms …"`) é o `open_ms` — a
abertura do contexto, **335 ms** e **73 ms** nas duas corridas — contra **8 953** e **11 034 ms** do
carregamento do modelo. Razão medida: **8953 / 9130,65 = 98,05 %** e **11034 / 11189,01 = 98,62 %** do
quadro. O `open_ms` é **3,7 %** e **0,65 %** do que ele representa.

**O cadenciamento é o outro meio do bug.** [`af_mind_runtime.gd:30`](../../src/ai/af_mind_runtime.gd#L30)
escreve *"cada passo do pack roda em um frame proprio"* e
[`main.gd:162`](../../src/main.gd#L162) repete *"anda um passo por frame"* — mas
[`af_mind_runtime.gd:32`](../../src/ai/af_mind_runtime.gd#L32) é
`const STEP_PERIOD := 1.0`, e `_cd = STEP_PERIOD` em [`:142`](../../src/ai/af_mind_runtime.gd#L142)/[`:153`](../../src/ai/af_mind_runtime.gd#L153).
O período é **um segundo**, não um frame. Isso não cria a travada (o bloco é síncrono dentro do passo) mas
define onde ela cai: os passos `0->1->2->3` aparecem nos frames **#1, #149, #292, #404** (A) e
**#1, #147, #300, #411** (A2), espaçados de um segundo de relógio de jogo — lido nos `t=` das próprias
`LLM_QUADRO`.

## 4. Os seis braços, com a linha literal de cada rodapé

### 4.1 Bloco de boot (dentro de `add_child`)

```
bh1 A_llm  BOOT_BLOQUEIO  main_ready_ms=8413  gen_ms=1434.3  mesh_ms=5954.1  resto_ms=1025  llm=true
bh1 B_sem  BOOT_BLOQUEIO  main_ready_ms=8405  gen_ms=1350.5  mesh_ms=6206.4  resto_ms=848  llm=true
bh1 A2_llm BOOT_BLOQUEIO  main_ready_ms=8272  gen_ms=1526.1  mesh_ms=5964.7  resto_ms=781  llm=true
bh2 A_llm  BOOT_BLOQUEIO  main_ready_ms=6927  gen_ms=1170.0  mesh_ms=4950.9  resto_ms=806  host_existe=true  llm_ligado=true
bh2 B_sem  BOOT_BLOQUEIO  main_ready_ms=6874  gen_ms=1234.9  mesh_ms=4965.1  resto_ms=674  host_existe=true  llm_ligado=false
bh2 A2_llm BOOT_BLOQUEIO  main_ready_ms=6869  gen_ms=1260.1  mesh_ms=4916.8  resto_ms=692  host_existe=true  llm_ligado=true
```

`resto = main_ready − gen − mesh` confere inteiro nos seis: 8413−1434,3−5954,1 = **1024,6** → 1025;
8405−1350,5−6206,4 = **848,1** → 848; 8272−1526,1−5964,7 = **781,2** → 781; 6927−1170,0−4950,9 = **806,1** →
806; 6874−1234,9−4965,1 = **674,0** → 674; 6869−1260,1−4916,8 = **692,1** → 692.

O `llm=true` do braço **sem** oráculo em bh1 é o **#342**: a linha imprimia o `llm` de uma fonte e o
`CONFIG` de outra (`bh1_bh_B_sem.log:36` diz `llm=true`, `:180` diz `llm=false` na mesma corrida). A v2
separou as duas perguntas em `host_existe` e `llm_ligado`
([`.tools/boot_hitch.gd:131-140`](../../.tools/boot_hitch.gd#L131-L140)), e é por isso que os três números
de bh2 são lidos e os de bh1 não.

### 4.2 Distribuição do período de quadro

```
bh1 A_llm  PERIODO_MS p50=6.45 p90=21.30 p99=45.97 max=8636.25 (quadro #0) media=15.85
bh1 B_sem  PERIODO_MS p50=6.20 p90=16.47 p99=43.43 max=8611.94 (quadro #0) media=10.64
bh1 A2_llm PERIODO_MS p50=6.35 p90=17.31 p99=43.05 max=10684.81 (quadro #216) media=15.20
bh2 A_llm  PERIODO_MS p50=6.13 p90=11.38 p99=20.26 max=9130.65 (quadro #292) media=11.03
bh2 B_sem  PERIODO_MS p50=6.15 p90=11.20 p99=19.63 max=7022.98 (quadro #0) media=8.14
bh2 A2_llm PERIODO_MS p50=6.19 p90=11.52 p99=20.58 max=11189.01 (quadro #300) media=11.82
```

Na árvore de hoje, **p99 = 19,63 – 20,58 ms** com e sem oráculo: fora do boot e do passo do pack, o quadro
não passa de ~21 ms nos 99 % piores. **Isso é o "PC está ok"** — a máquina entrega 6,1 ms de mediana e não
tem cauda própria. As caudas de bh1 (`p99` 43–46 ms, `media` 15,85) são do concorrente, §5.

### 4.3 Contagem de travadas

bh2 imprimiu a linha; bh1 imprimiu o **template cru** (`#341`) — os `%d`/`%.2f` literais em
`bh1_bh_A_llm.log:162`, `bh1_bh_B_sem.log:182`, `bh1_bh_A2_llm.log:135`. As contagens de bh1 vêm das
tabelas ORIGEM (§6), não desta linha:

```
bh2 A_llm  TRAVADAS >=33,3ms=5 (0.12%)  >=2xp50=326  ms_congelados_acima_da_janela=17208  frames_com_mais_de_uma_origem=163
bh2 B_sem  TRAVADAS >=33,3ms=3 (0.05%)  >=2xp50=380  ms_congelados_acima_da_janela=7009   frames_com_mais_de_uma_origem=211
bh2 A2_llm TRAVADAS >=33,3ms=5 (0.13%)  >=2xp50=306  ms_congelados_acima_da_janela=18726  frames_com_mais_de_uma_origem=168
```

### 4.4 Os frames acima da janela, um por um (bh2)

```
A_llm  #0    t=7226  periodo=7145.81  malha+compila+flora+tick  veg=5.70 compila=10 build=64 estado=ocioso
A_llm  #1    t=7431  periodo=204.83   llm+compila+tick          compila=52  estado=carregando  passo 0->0
A_llm  #149  t=8668  periodo=358.74   llm+tick                              estado=carregando  passo 0->1 "pack base aberto (estado 2)"
A_llm  #292  t=18655 periodo=9130.65  llm+tick                              estado=carregando  passo 1->2 "gguf carregado (estado 3)"
A_llm  #404  t=19987 periodo=535.62   llm+tick         veg=0.21            estado=pronto      passo 2->3 "estado de fila 4"
B_sem  #0    t=7025  periodo=7022.98  malha+compila+flora+tick  veg=5.75 compila=10 build=64 estado=ocioso
B_sem  #1    t=7077  periodo=52.27    compila+tick              compila=52          estado=ocioso
B_sem  #3214 t=29646 periodo=34.06    malha+tick                mesh=19.15 pend=2   estado=ocioso
A2_llm #0    t=7012  periodo=7011.10  malha+compila+flora+tick  veg=7.41 compila=10 build=64 estado=ocioso
A2_llm #1    t=7092  periodo=80.25    llm+compila+tick          compila=52          estado=carregando  passo 0->0
A2_llm #147  t=8052  periodo=87.20    llm+tick                                      estado=carregando  passo 0->1
A2_llm #300  t=20154 periodo=11189.01 llm+flora+tick          veg=2.21            estado=carregando  passo 1->2
A2_llm #411  t=21467 periodo=525.81   llm+tick                veg=0.16            estado=pronto      passo 2->3
```

Leitura, sem adjetivo:

- **Todo** quadro acima de 33,3 ms nos braços com oráculo é **boot** (`#0`) ou **passo do pack**. Não há um
  terceiro tipo.
- O `#0` existe **nos três braços**, inclusive `--llm=off`. É a segunda causa, independente da primeira.
- `#292`/`#300` são o `load` do gguf: **9,13 s** e **11,19 s**.
- `#404`/`#411` (**535,62** e **525,81 ms**) são `estado=pronto` no passo **`2->3`** — o **primeiro passo
  depois do carregamento** também custa meio segundo. Isto não é o load; é o cadenciamento com o pack já
  aberto, e é a razão de a travada parecer "umas travadas" em vez de uma só.
- No braço sem oráculo há **dois** frames de regime estacionário e ambos mal passam da janela: **52,27 ms**
  (`compila=52`, shader) e **34,06 ms** (`mesh=19,15`, `pend=2` — um chunk de malha dentro do frame).
- No bh1 com oráculo, o bucket `sem_origem` é **24** frames (A) e **12** (A2), contra **0** no bh2 —
  §6 e **#345**.

### 4.5 O que o mundo fez durante

```
bh1 A_llm  MUNDO  pend_final=0  built_soma=121  dropped_ticks=0  worst_step_ms=16.90
bh1 B_sem  MUNDO  pend_final=0  built_soma=136  dropped_ticks=0  worst_step_ms=19.06
bh1 A2_llm MUNDO  pend_final=0  built_soma=118  dropped_ticks=0  worst_step_ms=16.69
bh2 A_llm  MUNDO  pend_final=0  built_soma=134  dropped_ticks=0  worst_step_ms=13.48
bh2 B_sem  MUNDO  pend_final=0  built_soma=159  dropped_ticks=0  worst_step_ms=15.07
bh2 A2_llm MUNDO  built_soma=137  dropped_ticks=0  worst_step_ms=16.95
```

`dropped_ticks=0` e `worst_step_ms ≤ 19,06 ms` nos seis braços contra o teto de 50 ms do `SimClock`
([`src/core/sim_clock.gd:5-7`](../../src/core/sim_clock.gd#L5-L7)). **A simulação nunca atrasou.** As
travadas são bloqueio do thread principal no carregamento, não passo de simulação — o que elimina a família
de suspeitos do Éter, do escoamento e do BT antes de qualquer otimização.

## 5. A metade PC: o par de janelas com o amostrador

`tools/carga_por_janela.ps1` corrido dentro de cada braço (o STAMP carimba `portador_md5=f3752713…`), censo
por [`bh_carga_census.awk`](bh_carga_census.awk). A cláusula que decide o censo é
`if ($0 ~ /^AMOSTRA t=-/) next` — o cabeçalho do portador tem `t=-`, e contá-lo como amostra é o **#344**.

| Braço | amostras | `load_max` / média | `ram_livre_min` | engine (`pid` / `cpu_max` / `ram_max`) | estrangeiro |
| --- | --- | --- | --- | --- | --- |
| bh1 A_llm | 23 | 77 % / 51,1 % | **115 MB** | 48300 / 178 % / 2 746 MB | **`llama-server:47916` 536 %** (19 amostras), QuantumEngine 110 % |
| bh1 B_sem | 23 | 85 % / 44,3 % | 2 016 MB | 50208 / 110 % / 667 MB | **`llama-server` 588 %** (21), QuantumEngine |
| bh1 A2_llm | 22 | 92 % / 55,0 % | **22 MB** | 48328 / 147 % / 2 506 MB | **`llama-server` 569 %** (19), QuantumEngine |
| bh2 A_llm | 19 | 58 % / 29,8 % | 412 MB | 47284 / 149 % / 2 249 MB | QuantumEngine 106 % — **nenhum llama-server** |
| bh2 B_sem | 23 | 58 % / 26,5 % | 2 577 MB | 44100 / 113 % / 665 MB | **nenhum** |
| bh2 A2_llm | 22 | 49 % / 25,1 % | 481 MB | 34392 / 154 % / 3 149 MB | **nenhum** |

**Isto é a resposta da metade "é o PC?":**

1. **Não é falta de máquina.** Em bh2, com a mesa limpa, o mesmo mundo com o mesmo modelo carrega e o
   `p50` fica em **6,13–6,19 ms** com `load_max` de 49–58 %. A máquina dá conta do jogo; o gargalo é
   síncrono, não de throughput.
2. **Havia, sim, um processo estrangeiro na primeira janela** — um `llama-server` usando **até 5,88 núcleos**
   por 19–21 amostras em cada braço de bh1, com RAM livre caindo a **22 MB** de 32 687 MB. Ele **não é
   nosso**: é o servidor HTTP de modelo do dossiê 22, e a regra da casa é não derrubar processo de fora.
   O driver registra a decisão por escrito: *"o concorrente não foi morto (nao e nosso)"*
   ([`bh2__bh_serie.ps1`](bh2__bh_serie.ps1), cabeçalho).
3. **Por isso as séries valem como atribuição e não como veredito de teto** — o STAMP diz
   `valor=ATRIBUICAO com concorrente nomeado; nao veredito de teto de timing (#60/#31)` nos seis braços.
4. **O `llama-server` estrangeiro explica a diferença de cauda entre as séries e nada mais.** Em bh1 os
   `p99` são 43–46 ms com 24/33/12 frames `sem_origem`; em bh2 os `p99` são 19,6–20,6 ms com **zero**
   `sem_origem`. A sonda não separa o composer do Windows nem outro app — está no `FORA` (§9) — e o
   **#345** fica aberto para isso ter testemunha automática, não leitura humana.

### 5.1 Furo de instrumento na varredura de concorrente

`bh2_bh_A_llm.log` carimba `STAMP concorrente_vivo_na_janela= [nenhum]` **e** o censo do mesmo braço mostra
`QuantumEngine` em 19 de 19 amostras. As duas frases não se contradizem por acaso: a varredura do driver é

```powershell
Get-CimInstance Win32_Process -Filter "Name like '%odot%'"
```

rodada **depois** de `$launcher.WaitForExit()` e `Stop-Process $samp`, excluindo só `$launcher.Id`
([`bh2__bh_serie.ps1`](bh2__bh_serie.ps1)). Ela vê **apenas processos com "godot" no nome**, **apenas após
o fim do braço**, e por isso um `llama-server` vivo durante todo o braço sai como `[nenhum]`. É o **#346**,
mesma classe do **#56** (filtrar por nome, não por `ExecutablePath`) e do **#44** (a testemunha que vira
constante). O **#345** tem aqui o mecanismo nomeado: em bh1 a mesma linha imprimiu **dois** pids —
`[pid=46124 cpu_s=0 rss_mb=0.2]` e `[pid=44092 cpu_s=4613.2 rss_mb=1.5]` — e o de 4 613 s de CPU é um
**órfão da própria casa**, nascido porque a série anterior não encerrou o processo.

### 5.2 O `pid` do `MED_RUN` não é o da engine

Os seis `MED_RUN` imprimem `pid=` (36528, 46596, 50668, 32216, 37652, 55312) e **nenhum deles aparece com
CPU no censo** — o pid do `MED_RUN` é o do **wrapper de console**, não o do processo que renderiza. O
processo real é o do STAMP de carga (48300 / 50208 / 48328 / 47284 / 44100 / 34392). É o **#348**: quem
atribuir carga por `MED_RUN pid=` mede zero.

## 6. A contabilidade: cada ms congelado tem dono

A régua é **`Σ ms_somados − 33,333 × Σ travadas == ms_congelados_acima_da_janela`** — o que sobra do quadro
depois de devolver a janela de 33,3 ms a ele. Em bh2 o lado direito é **impresso**; em bh1 é **derivado** da
ORIGEM, porque a linha saiu crua (#341). As somas de travadas de bh1 fecham com a contagem das linhas
`TRAVADA #` cruas do mesmo log (112 / 140 / 85), §7.

| Braço | Σ `ms_somados` | Σ travadas | menos janela | `ms_congelados` | origem |
| --- | --- | --- | --- | --- | --- |
| bh1 A_llm | 23 121,3 | 112 | 3 733,296 | **19 388,0** | derivado |
| bh1 B_sem | 14 371,0 | 140 | 4 666,620 | **9 704,4** | derivado |
| bh1 A2_llm | 23 320,4 | 85 | 2 833,305 | **20 487,1** | derivado |
| bh2 A_llm | 17 375,6 | 5 | 166,665 | **17 208,9** → 17 208 | **impresso** ✓ |
| bh2 B_sem | 7 109,4 | 3 | 99,999 | **7 009,4** → 7 009 | **impresso** ✓ |
| bh2 A2_llm | 18 893,3 | 5 | 166,665 | **18 726,6** → 18 726 | **impresso** ✓ |

Os três "impresso" fecham com o derivado **a menos de um ms de truncamento**, o que prova que a ORIGEM e a
linha `TRAVADAS` da v2 contam a mesma coisa — e é a única régua da folha que confere o instrumento a si
mesmo.

A fatia do oráculo sobre o ms congelado, nos braços com oráculo:

```
bh1 A_llm   llm+* = 134,4+8595,8+1097,9+125,5 = 9953,6 / 23121,3 = 43,05 %
bh1 A2_llm  llm+* =  93,2+10684,8+614,6+132,5 = 11525,1 / 23320,4 = 49,42 %
bh2 A_llm   llm+* =  204,8+10025,0            = 10229,8 / 17375,6 = 58,87 %
bh2 A2_llm  llm+* =  80,2+11189,0+613,0       = 11882,2 / 18893,3 = 62,89 %
bh1 B_sem   llm+* = 0 buckets, 0 ms           = 0 %
bh2 B_sem   llm+* = 0 buckets, 0 ms           = 0 %
```

**Mais de metade de todo o tempo congelado acima da janela, na árvore de hoje, é o oráculo.** O resto é o
bloco de boot, que aparece igual no braço desligado.

## 7. As tabelas ORIGEM, completas

```
bh1_bh_A_llm.log:163-171
ORIGEM llm+compila+tick   travadas=  1  ms_somados=  134.4
ORIGEM llm+flora+tick     travadas=  1  ms_somados= 8595.8
ORIGEM llm+malha+tick     travadas=  1  ms_somados= 1097.9
ORIGEM llm+tick           travadas=  1  ms_somados=  125.5
ORIGEM malha              travadas=  5  ms_somados=  205.3
ORIGEM malha+compila+flora+tick travadas=  1  ms_somados= 8636.3
ORIGEM malha+tick         travadas= 20  ms_somados=  839.3
ORIGEM sem_origem         travadas= 24  ms_somados=  914.8
ORIGEM tick               travadas= 58  ms_somados= 2572.0

bh1_bh_B_sem.log:183-188
ORIGEM compila+tick       travadas=  1  ms_somados=   62.5
ORIGEM malha              travadas=  7  ms_somados=  250.8
ORIGEM malha+compila+flora+tick travadas=  1  ms_somados= 8611.9
ORIGEM malha+tick         travadas= 24  ms_somados=  954.7
ORIGEM sem_origem         travadas= 33  ms_somados= 1302.3
ORIGEM tick               travadas= 74  ms_somados= 3188.8

bh1_bh_A2_llm.log:136-144
ORIGEM llm+compila+tick   travadas=  1  ms_somados=   93.2
ORIGEM llm+flora+tick     travadas=  1  ms_somados= 10684.8
ORIGEM llm+malha+tick     travadas=  1  ms_somados=  614.6
ORIGEM llm+tick           travadas=  1  ms_somados=  132.5
ORIGEM malha              travadas=  4  ms_somados=  147.3
ORIGEM malha+compila+flora+tick travadas=  1  ms_somados= 8449.7
ORIGEM malha+tick         travadas= 24  ms_somados= 1004.8
ORIGEM sem_origem         travadas= 12  ms_somados=  462.8
ORIGEM tick               travadas= 40  ms_somados= 1730.7

bh2_bh_A_llm.log:58-60
ORIGEM llm+compila+tick   travadas=  1  ms_somados=  204.8
ORIGEM llm+tick           travadas=  3  ms_somados= 10025.0
ORIGEM malha+compila+flora+tick travadas=  1  ms_somados= 7145.8

bh2_bh_B_sem.log:46-48
ORIGEM compila+tick       travadas=  1  ms_somados=   52.3
ORIGEM malha+compila+flora+tick travadas=  1  ms_somados= 7023.0
ORIGEM malha+tick         travadas=  1  ms_somados=   34.1

bh2_bh_A2_llm.log:58-61
ORIGEM llm+compila+tick   travadas=  1  ms_somados=   80.2
ORIGEM llm+flora+tick     travadas=  1  ms_somados= 11189.0
ORIGEM llm+tick           travadas=  2  ms_somados=  613.0
ORIGEM malha+compila+flora+tick travadas=  1  ms_somados= 7011.1
```

**Zero buckets `llm+*` nos dois braços `--llm=off`** é a asserção causal da folha, e ela tem três
testemunhas independentes além desta tabela (§8).

A régua tem uma assimetria que fica escrita: `baldes`/`over_abs`/`congelado` são contados
**dentro** de `if period >= HITCH_US` ([`.tools/boot_hitch.gd:365-372`](../../.tools/boot_hitch.gd#L365-L372))
sobre a janela da corrida, enquanto `>=2xp50` vive em loop separado
([`:374-376`](../../.tools/boot_hitch.gd#L374-L376)) e `_multi` em
([`:92`](../../.tools/boot_hitch.gd#L92), incrementado em
[`:318-332`](../../.tools/boot_hitch.gd#L318-L332)) varre **a janela inteira**. Uma linha imprime três
populações diferentes sem nomear a de cada número — **#358**.

## 8. O instrumento provado por três vias que não se tocam

### 8.1 stderr × ORIGEM × linhas cruas (bh1)

O `TRAVADAS` de bh1 saiu cru (#341), então a contagem veio das linhas `TRAVADA #` do próprio log — e as
linhas existiam porque a **formatação do `print` falhou no GDScript 4**, escrevendo no stderr. Os três
números fecham:

| Braço | linhas `TRAVADA #` cruas | buckets de ORIGEM | Σ travadas de ORIGEM | `not all arguments converted` no stderr | `a number is required` no stderr |
| --- | --- | --- | --- | --- | --- |
| bh1 A_llm | **112** | 9 | **112** | **3** | **112** |
| bh1 B_sem | **140** | 6 | **140** | **3** | **140** |
| bh1 A2_llm | **85** | 9 | **85** | **3** | **85** |

112 linhas de `a number is required` = 112 frames congelados = 112 linhas `TRAVADA #`. É o **#341** com a
ficha completa: um rodapé que imprime `%s` não mede nada, mas o erro que ele levanta **conta os frames**.
Os três `not all arguments converted` por braço são as três linhas de rodapé com `%` a mais (a v1 tinha
`VAO` e `VEREDITO` no mesmo defeito). Em bh2 a contagem dos mesmos dois padrões é **0 / 0** — o conserto é
medido, não declarado.

### 8.2 `load_backend` liga, ou não liga

```
bh1_bh_A_llm_stderr.log   ... load_backend ...  3 ocorrências
bh1_bh_B_sem_stderr.log   ... load_backend ...  0
bh1_bh_A2_llm_stderr.log  ... load_backend ...  3
bh2_bh_A_llm_stderr.log   ... load_backend ...  3
bh2_bh_B_sem_stderr.log   ... load_backend ...  0   (arquivo inteiro = 5 bytes, 1 linha)
bh2_bh_A2_llm_stderr.log  ... load_backend ...  3
```

O engine só reclama de backend quando a extensão de IA é instanciada e o pacote é aberto. **Nos seis
braços** isso casa com o `llm` / `llm_ligado` e com a presença ou não dos buckets `llm+*` — inclusive o
`bh2_bh_B_sem_stderr.log` de **5 bytes / 1 linha**, que é o log de um braço que não teve **nenhum** erro.

### 8.3 O que cada série escreveu no diário da série

`bh1_journal.log` (11 linhas) carrega as linhas `RODAPE` com o **template cru**:

```
RODAPE ... VEREDITO %s  travadas=%d  maior_quadro=%.2f ms no quadro #%d ...  stderr_bytes = 215059
RODAPE ... VEREDITO %s  travadas=%d ...                                               stderr_bytes = 38905
RODAPE ... VEREDITO %s  travadas=%d ...                                               stderr_bytes = 207742
```

— a **segunda testemunha** do #341, em arquivo separado do log da corrida. `bh2_bh_journal.log` (22
linhas) fecha com os vereditos medidos (`ok travadas=5 …`, `stderr_bytes = 183747 / 5 / 183747`).

Os `stderr_bytes` do diário batem com os arquivos da pasta (**215 059 / 38 905 / 207 742** e
**183 747 / 5 / 183 747**), o que prova que o diário viu estes mesmos logs.

E o diário tem um defeito próprio, com prova por `diff`: **as linhas 1–11 de `bh2_bh_journal.log` são
byte a byte as 11 linhas de `bh1_journal.log`**. Conferido assim:

```
$ sed 's/\r$//' bh2_bh_journal.log | sed -n '1,11p' > /tmp/a
$ sed 's/\r$//' bh1_journal.log > /tmp/b
$ diff /tmp/a /tmp/b && echo IDENTICOS
IDENTICOS
```

Mecanismo lido no driver: `$journal = Join-Path $dir "bh_journal.log"` com `Add-Content` que **acrescenta e
nunca zera**, no mesmo `$dir = "C:\tmp\bh_boot"` fixo das duas séries
([`bh2__bh_serie.ps1:15`](bh2__bh_serie.ps1#L15), [`:22`](bh2__bh_serie.ps1#L22); o `bh1__bh_serie.ps1` usa
os mesmos dois caminhos). É o **#352**: um diário de série que não é zerado **engole a série anterior**, e
o `decorrido_s`/as horas (08:19:59→08:22:43 vs 08:51:15→08:53:52) são a única coisa que separa as duas.

## 9. Fora do escopo — a cláusula, copiada do log

```
FORA: a sonda nao separa o custo do composer do Windows nem de outro app; roda em janela 1280x720 com o
vsync do motor; nao mede alocacoes; `p50` aqui inclue o boot, entao o >=2xp50 da v2 nao e comparavel com o
desta folha; o par com o amostrador de CPU e obrigatorio para dizer PC x codigo.
```

Presente em `bh1_bh_A_llm.log:188` e `bh2_bh_A_llm.log:77`, entre outros. A cláusula foi **usada**: o par
com o amostrador é o §5, e é ele que responde "é o PC?" em vez de deixar a pergunta no adjetivo.

Dois itens que a folha **não** mede, declarados antes de qualquer conclusão:

- **`user://` intocado.** A sonda não salva nem carrega slot nenhum — a linha está no código
  ([`.tools/boot_hitch.gd:141`](../../.tools/boot_hitch.gd#L141):
  `print("user:// intocado: a sonda nao salva nem carrega slot nenhum (o #310 fica fora do escopo)")`), e
  nenhuma corrida desta pasta passa por `SaveManager`. O **#310** (clone limpo não isola `user://`) fica
  intacto e **não** foi exercitado aqui.
- **Caminho do load do save fora.** O dono falou de "ao carregar o game", e esta sonda mede o **boot**. Se
  a travada dele aparece depois de carregar um `alpha` salvo, o caminho é `load_game()` em
  [`src/main.gd:1263`](../../src/main.gd#L1263) — a recusa por `GEN_VERSION` em
  [`:1269-1271`](../../src/main.gd#L1269-L1271) ("save de gerador antigo: recrie o mundo"), o encerramento
  do journal em [`:1272-1274`](../../src/main.gd#L1272-L1274) e o replantio com re-sincronia em fatia em
  [`:1339-1341`](../../src/main.gd#L1339-L1341) (`clear()` → `plantar_boot(tick)` → `load_state`) — e ele
  **não tem testemunha nesta folha**. É o **#359**, com o mesmo rosto do **#247** da 30b.

## 10. O que `VAO` publica e o que ele de fato soma (#343)

```
bh2 A_llm  VAO  main_ready=6927 ms  primeiro_frame=7145.81 ms  vao_total=14073 ms
bh2 B_sem  VAO  main_ready=6874 ms  primeiro_frame=7022.98 ms  vao_total=13897 ms
bh2 A2_llm VAO  main_ready=6869 ms  primeiro_frame=7011.10 ms  vao_total=13880 ms
```

`vao_total` é `main_ready + primeiro_frame`. Isso **conta o bloco de `_ready` duas vezes**, porque o relógio
do quadro nasce **antes** do `add_child` ([`:120-125`](../../.tools/boot_hitch.gd#L120-L125) — o comentário
que o diz está em [`:120-121`](../../.tools/boot_hitch.gd#L120-L121)) e o primeiro `periodo` já contém o
`_ready`. A prova é aritmética, nos três braços, com a forma
`vao_total − t == main_ready − (t − periodo)`:

| Braço | `vao_total − t` | `main_ready − (t − periodo)` |
| --- | --- | --- |
| A_llm (#0, t=7226) | 14073 − 7226 = **6847** | 6927 − (7226 − 7145,81) = **6846,81** |
| B_sem (#0, t=7025) | 13897 − 7025 = **6872** | 6874 − (7025 − 7022,98) = **6871,98** |
| A2_llm (#0, t=7012) | 13880 − 7012 = **6868** | 6869 − (7012 − 7011,10) = **6868,10** |

Os três fecham a menos de **0,2 ms** de arredondamento de `t`. **A grandeza honesta do "vazio até o primeiro
quadro" é o `t=` da linha** — 7226 / 7025 / 7012 ms — e não os ~13,9 s de `vao_total`. Dono: a sonda.

## 11. Memória, com as duas fontes conferidas

```
bh2 A_llm  LLM_PONTE  rss=692->2019 MB delta=1327  vram=5516->8391 MB delta=2875  gguf=2603 MB  gpu_offload=1  hybrid=1
bh2 A2_llm LLM_PONTE  rss=691->2990 MB delta=2300  vram=5521->8391 MB delta=2870  gguf=2603 MB  gpu_offload=1  hybrid=1
```

Contra o portador independente, no mesmo intervalo: `ram_max` de **2 249 MB** (A) e **3 149 MB** (A2) para o
pid da engine — a ponte lê o RSS do processo inteiro e o amostrador lê o mesmo processo por outra via, e os
dois têm a mesma ordem de grandeza. O **custo do modelo é ~1,3–2,3 GB de RSS e ~2,87 GB de VRAM**, e o braço
desligado custa **665 MB** de RAM no engine (`bh2_bh_B_sem`). Com 32 GB, ele sobra: a VRAM é o limite apertado
(8,39 GB de 16 GB usados na RX 9060 XT, mas com o resto da mesa vivo).

Duas letras erradas neste bloco, ambas furo:

- **`vram=211 MB` nas seis linhas `LLM`.** É a `RENDER_VIDEO_MEM_USED` **do engine**
  ([`:213`](../../.tools/boot_hitch.gd#L213), impressa em
  [`:395-402`](../../.tools/boot_hitch.gd#L395-L402)) — os 211 MB aparecem **inclusive no braço com o oráculo
  desligado**, enquanto a ponte reporta 5 516→8 391 MB. Uma grandezas no mesmo instrumento em duas linhas
  vizinhas: **#354**. O número honesto é o `vram %.1f GB` do F3
  ([`af_mind_runtime.gd:93`](../../src/ai/af_mind_runtime.gd#L93) ←
  [`_vram_gb()` `:202`](../../src/ai/af_mind_runtime.gd#L202)).
- **`gguf=2603 MB`** é `llama_model_size()` ([`mind_pack.cpp:579`](../../native/af_mind/src/mind_pack.cpp#L579)),
  o modelo **na RAM**, enquanto o STAMP carimba `gguf=2740937888` (**2 613 MB**) do arquivo em disco. Os dois
  números são reais e diferentes; a folha os lê como dois, o rótulo não diz. **#357**.

## 12. Furos abertos por esta passada, cada um com dono e a linha que o prova

Nenhum índice abaixo foi escolhido de cabeça: a varredura é **por ref** (`git grep -E '#3[3-5][0-9]\b'` em
`git for-each-ref`) **e** nas worktrees do disco, pelo **verbo** (`furo #NN` em prosa), como manda o
registro de 2026-11-26 — porque **#261**/#262 mostram que uma varredura três horas e meia antes de os
índices alheios entrarem é foto.

| # | Furo | Dono | Testemunha |
| --- | --- | --- | --- |
| **#341** | Um rodapé que imprime o template cru **não mede nada** — mas o `SCRIPT ERROR` que ele levanta no stderr **conta os frames**, e virou a régua de bh1 | a sonda (pago em bh2) | `bh1_bh_A_llm.log:162` `%d` literal; `bh1_journal.log` RODAPE idem; stderr 112× `a number is required` |
| **#342** | Duas fontes do mesmo `llm` numa corrida: o `BOOT_BLOQUEIO` lia uma, o `CONFIG` outra | a sonda (pago em bh2) | `bh1_bh_B_sem.log:36` `llm=true` × `:180` `llm=false`; conserto em `.tools/boot_hitch.gd:131-140` |
| **#343** | `VAO vao_total = main_ready + primeiro_frame` **conta o `_ready` duas vezes** | a sonda | aritmética dos três braços em §10 |
| **#344** | O cabeçalho do portador (`AMOSTRA t=-`) entra na contagem de amostras | a casa, instrumento | cláusula `^AMOSTRA t=-` em `bh_carga_census.awk`; o driver já tinha `^AMOSTRA t=\d` |
| **#345** | Concorrente estrangeiro **dentro de uma série inteira** contamina a cauda e só sai por leitura humana do censo | a casa, instrumento | `llama-server:47916` 536–588 % em 19/21/19 amostras de bh1, ausente em bh2 |
| **#346** | `concorrente_vivo_na_janela=[nenhum]` é **falso por escopo**: filtro por nome `'%odot%'`, varrido **depois** do processo sair | a sonda (driver) | §5.1; STAMP de bh2 × QuantumEngine em 19/19 do censo |
| **#347** | O F3 publica `open_ms` com o rótulo **"load"**, e o `load_ms` real está ligado na extensão **sem nenhum chamador** | perna 22 (dono do runtime) | `af_mind_runtime.gd:171`, `:15`, `:93`; `main.gd:158-164`; `grep -rn "ext.load_ms" src` → **0**; `register_types.cpp:247`/`:754` |
| **#348** | `MED_RUN pid=` é o **wrapper de console**, não a engine — atribuir carga a ele mede zero | a casa, instrumento | seis pids de MED_RUN com 0 % CPU no censo; §5.2 |
| **#349** | `--llm=off` é **bandeira da sonda**, não do jogo: `grep` em `src/` → 0 ocorrências. Não existe botão in-game | perna 22 | §13, item 3 |
| **#350** | `porcelain_src_tests` **deriva 5→6→7 dentro de uma série**, e nada no log diz qual arquivo entrou | a casa, instrumento | STAMPs dos seis braços |
| **#351** | **BOM na linha 1** de todo log da casa esconde `head=` dos padrões ancorados | a casa, instrumento (face do **#305**) | `grep -a -n "^.\{0,4\}arm="` → "No matches found"; só `grep -a -o "STAMP head=[0-9a-f]*"` recupera |
| **#352** | O diário da série **acrescenta a um caminho fixo e nunca zera**: a série 2 chegou com as 11 linhas da série 1 dentro | a sonda (driver) | `diff` de §8.3 → `IDENTICOS`; `bh2__bh_serie.ps1:15`/`:22` |
| **#353** | A v1 arquivada **não é** o bytes que rodaram: os dois drivers carimbam o md5 do mesmo caminho vivo, reescrito no lugar entre as séries | a sonda | `bh1_boot_hitch_intermediario.gd` = `bb33ee71…` ≠ STAMP bh1 `9e4e4454…` ≠ atual `015f6583…` |
| **#354** | Duas grandezas chamadas `vram` no mesmo instrumento: 211 MB (engine) e 5 516→8 391 MB (ponte), no braço **desligado** também | a sonda | `bh2_bh_B_sem.log:50` `vram=211 MB` com `llm_ligado=false` |
| ~~#355~~ | ~~`resto` negativo no `BOOT_BLOQUEIO`~~ — **desfeito**: positivo nos seis braços, reproduzindo cada inteiro impresso (§4.1). **O slot volta para a reserva** | — | aritmética de §4.1 |
| **#356** | A prosa diz "um passo por frame" (`:30`, `main.gd:162`) e a constante diz `STEP_PERIOD := 1.0` segundo (`:32`) | perna 22 | §3, último parágrafo |
| **#357** | `gguf MB` vem de `llama_model_size()` (modelo na RAM), o STAMP vem dos bytes do arquivo — dois números, um rótulo | a sonda | `mind_pack.cpp:579` vs STAMP `gguf=2740937888`; §11 |
| **#358** | `TRAVADAS` imprime **três populações** numa linha sem nomear as janelas: `>=33,3ms`/`congelados` são da janela, `>=2xp50` e `frames_com_mais_de_uma_origem` varrem tudo | a sonda | `.tools/boot_hitch.gd:365-372` vs `:374-376` vs `:92`/`:318-332`; §7, fim |
| **#359** | A queixa diz "**ao carregar** o game" e a sonda mede o **boot**: o caminho do load de slot continua sem testemunha | a sonda (rosto do **#247**) | §9, fim |

**Um caso que a conferência desta folha achou dentro dela mesma, e pagou.** Os **29** ponteiros
`arquivo#LNN` do `readback.md` foram conferidos um a um contra a árvore de trabalho: **28** caem em linha
em faixa e não-branca, **1** não. A linha que descrevia o caminho do load citava
`src/main.gd:1198-1201` — heredado da folha de orçamentos do AGENTS.md — e na árvore de `ba7b8f6` essa
faixa é **branco + `_toggle_debug()`**: o `load_game()` mora em [`src/main.gd:1263`](../../src/main.gd#L1263),
com a recusa por `GEN_VERSION` em [`:1269-1271`](../../src/main.gd#L1269-L1271) e o replantio em fatias em
[`:1339-1341`](../../src/main.gd#L1339-L1341). §9 foi reescrito com os três ponteiros novos, e a régua
re-corrida **depois** da emenda fecha **32** âncoras com **0** casos — o `#202` da casa, medido e não
alegado. É o **#28**
com o rosto desta perna — in-range e não-branco é condição necessária, não suficiente — e a mesma família
do **#273** da 33: um número de linha copiado de outra folha envelhece sem que nenhuma régua numérica o
veja. O AGENTS.md, na tabela de orçamentos, ainda carrega o `:1198-1200` velho e **não** foi editado por
esta passada (o arquivo está sujo de outra mão — item 6 de "Branches").

## 13. O que a folha conclui, e o que ela não conclui

**Conclui, com número:**

1. A travada **não é o PC**. Na janela limpa, o mesmo hardware entrega `p50` de **6,13–6,19 ms** e
   `p99 ≤ 20,6 ms` no jogo rodando; não há cauda de máquina.
2. **~59 % / ~63 %** de todo o ms congelado acima da janela é o carregamento do modelo (**#347**: 98,05 % /
   98,62 % do quadro, **27×** sub-noticiado pelo F3).
3. Existe uma **segunda** travada que independe do oráculo: o bloco de `_ready` de **6,87–6,93 s** dentro de
   `add_child` (gen 1,17–1,26 s + malha 4,92–4,97 s + resto 0,67–0,81 s), presente no braço `--llm=off`.
4. Existe uma **terceira**: **525,81 / 535,62 ms** no primeiro passo com o pack **já `pronto`**
   (`passo 2->3`, `estado de fila 4`) — meio segundo fora do load, que é o que faz a queixa ser "umas
   travadas" no plural.
5. A simulação nunca atrasou (`dropped_ticks=0`, `worst_step_ms ≤ 19,06 ms`): o problema **não** está no
   hot path de 20 Hz, e qualquer otimização de simulação aqui seria fora do alvo.

**Não conclui:**

- Onde exatamente dentro dos **4,92 s de malharia** o tempo do boot mora (a sonda só tem `mesh_ms` agregado;
  o `MESH_FRAME_BUDGET_US` da perna 24 já drena o que vem **depois** do primeiro quadro, não o primeiro).
- O que ele vê **depois de carregar um save** (#359) — não tem testemunha desta folha.
- Se `--llm=off` resolve a experiência dele: **não existe botão in-game** (#349), e a sonda desliga
  escondendo o hospedeiro, o que não é o que um jogador pode escolher.
- Nenhuma mudança de código foi escrita por esta passada, e **nenhum gate de fase se fecha aqui**
  (mandato 4). A fila serializada **não ganha elo**: isto é diagnóstico de defeito sobre peça já pousada.

## 14. Onde o conserto mora, nomeado sem ser escrito

| elo | lugar | o que falta |
| --- | --- | --- |
| a ponte | [`af_mind_runtime.gd:171`](../../src/ai/af_mind_runtime.gd#L171) | ler `ext.load_ms()` (ou publicar os dois com nomes diferentes) — o `load_ms` real hoje não chega a ninguém |
| o rótulo | [`af_mind_runtime.gd:15`](../../src/ai/af_mind_runtime.gd#L15), [`:93`](../../src/ai/af_mind_runtime.gd#L93), [`main.gd:158-164`](../../src/main.gd#L158-L164) | a frase "load" precisa dizer qual das duas grandezas é |
| a cadência | [`af_mind_runtime.gd:32`](../../src/ai/af_mind_runtime.gd#L32) | `STEP_PERIOD = 1.0` contra a prosa de "um passo por frame" (#356) |
| o bloco síncrono | [`mind_pack.cpp:566`](../../native/af_mind/src/mind_pack.cpp#L566) | carregar fora do frame de `_ready` é decisão de arquitetura da perna 22, não desta folha |

Nenhuma dessas linhas foi tocada. O pedido foi **verificar**, e a verificação está acima.

## 15. As três réguas, corridas num commit fixo — e por que não na mesa

A obrigação da casa é correr `check_doc_anchors.py`, `verify_plan_cites.py` e `verify_plan_ids.py` na
árvore do fecho. A árvore do fecho **não é correível**: [`AGENTS.md`](../../AGENTS.md) e
[`docs/melhorias-status.md`](../../docs/melhorias-status.md) estão sujos e em escrita por outra mão nesta
janela (medido: `+192/−0` e `+247/−3` com mtime de segundos antes da corrida) e o
[`src/world/voxel_world.gd`](../../src/world/voxel_world.gd) sujo tem **+34** linhas sobre o blob — que é o
**#223** mordendo a régua, não o documento. Então a medição saiu da mesa: a árvore rastreada de
**`50f0fae`** foi exportada inteira (`git archive 50f0fae | tar -x`, **2 944** arquivos) e as três réguas
foram corridas ali, com o corpus pela regra da casa (`*.md` menos `docs/evidence/` menos
`THIRD_PARTY_LICENSES.md` = **50** folhas, lista arquivada em
`bt_regua_corpus_50f0fae.txt`). Documento e alvo saem da **mesma** revisão — o `--ref` da própria régua não
faz isso, porque ele traz os documentos do git e julga os alvos contra o disco.

**Âncoras** (`bt_regua_ancoras_50f0fae.log`, exit **1**): **50** arquivos · **6 012** ponteiros ·
**249** rótulos · **6 717** links · **218** casos objetivos, com a aritmética das classes fechando o censo —
**90** `BRANCO` + **115** `ROTULO FORA DO CORPO` + **13** `LINK QUEBRADO` + **0** `FORA DO ARQUIVO` = 218.
Por alvo: [`src/entities/wolf.gd`](../../src/entities/wolf.gd) **105**, [`src/main.gd`](../../src/main.gd)
**94**, [`tests/vegetation_world_test.gd`](../../tests/vegetation_world_test.gd) **2**,
[`src/entities/player.gd`](../../src/entities/player.gd) **2**, [`tests/smoke_test.gd`](../../tests/smoke_test.gd)
**1**, [`src/world/block_defs.gd`](../../src/world/block_defs.gd) **1**, e os **13** links —
**10** da família `.tools/` e **3** para `docs/evidence/flora-aquatica-sem-colisao-38/`.
**Zero** caso em [`src/world/vegetation.gd`](../../src/world/vegetation.gd),
[`src/rendering/vegetation_fx.gd`](../../src/rendering/vegetation_fx.gd) ou em qualquer arquivo desta
folha — dos 218, **nenhum** é aberto pelo diagnóstico, e os **13** link se explicam abaixo.

**Cites** (`bt_regua_cites_50f0fae.log`, exit **0**): **5 537** citações com número de linha conferidas ·
**176** arquivos citados que não existem · **0** números fora do arquivo. Os 176 têm duas famílias e a
divisão é medida, não interpolada: **123** pares `.tools/…` — a pasta é gitignored, então **não existe em
nenhum commit**, em nenhuma árvore — e **53** pares em **26** alvos, todos da classe "peça que a página
declara comprar ou aposentar" (`src/entities/bear.gd` da 28, `tests/vegetation_wind_test.gd` da 35,
`tests/water_look_test.gd` da 36, `tests/llm_server_boot_probe.tscn` aposentada no Passo 4 da 22,
`src/ai/llm_server_host.gd` removido pela mesma perna).

**Ids** (`bt_regua_ids_50f0fae.log`, exit **0**; a ferramenta não imprime totais, então os cinco números
saem agregados do log pelo script `bt_regua_agrega_ids.py`, arquivo desta pasta, com a saída arquivada em
`bt_regua_agrega_ids.log`): **50** folhas ·
**47** com ausência · **5 849** citados · **1 364** ausências · **804** tokens distintos.

Os dois agregadores rodam **de dentro desta pasta** e reproduzem as linhas de cima letra por letra —
`python bt_regua_agrega_ancoras.py` e `python bt_regua_agrega_ids.py` — e a saída de cada um está
arquivada (`bt_regua_agrega_ancoras.log`, `bt_regua_agrega_ids.log`). O das âncoras existe por um motivo
medido: a extração ingênua (`sed` + `awk '{print $1}'` + `uniq -c`) fecha **215** em vez de **218**, porque
**115** das linhas têm espaço dentro do nome da classe — `ROTULO FORA DO CORPO [setup_water_flow] em
1486-1499` — e o `$1` corta no meio da frase. O script confere o censo parseado contra o rodapé do próprio
log e imprime `batem=True`.

### 15.1 Os 218 contra os 268 da mesa — a régua julgava o arquivo sujo

A folha do pouso da perna 38 publica **268** casos na árvore de trabalho, com a distribuição
**105** `wolf.gd` + **94** `main.gd` + **58** `voxel_world.gd` + **7** `player.gd` + **4** nos runners e
`block_defs.gd`. No commit, os mesmos dois arquivos grandes ficam **idênticos** (105 e 94) e a conta fecha:

```
268 − 218 = 58 (voxel_world) + 5 (player 7→2) − 13 (link que só quebra fora da mesa)
```

Ou seja: **63 dos 268 casos não existem em revisão nenhuma** — foram fabricados por julgar ponteiros
contra o mesher sujo da outra frente, e os **13** que a mesa não tem nascem porque na primária o `.tools/`
está no disco e a pasta da 38 também. É o **#223** com o número dos dois lados, e é a razão pela qual
esta folha publica **218** e não o censo que a régua imprimiu na mesa.

### 15.2 Dois furos de instrumento que saem desta corrida

**#360** — *a régua de documento corrida num **export parcial** do commit fabrica casos.* A primeira
tentativa desta passada foi `git archive 50f0fae AGENTS.md README.md docs src tests native tools`, que é
a lista de pastas que um olhar apressado julga completa. Ela devolveu **49** `LINK QUEBRADO`; a exportação
**inteira** da árvore rastreada devolve **13**. Os **36** a mais não são ponteiros ruins — são arquivos que
faltavam no palco: a régua resolve `LICENSE`, `.gitignore`, `Rodar.bat`, `project.godot`,
`THIRD_PARTY_LICENSES.md` e `default_bus_layout.tres` a partir da raiz, e uma raiz filtrada faz um link
bom cair no branco. A regra que sai daqui é curta: **medir em export completo (`git archive <sha> | tar -x`),
nunca por lista de pastas**. Dono: a casa (instrumento de régua).

**#361** — *a régua não distingue "evidência ainda não comitada" de "evidência que nunca existiu".* Dos
**13** `LINK QUEBRADO`, **3** apontam para `docs/evidence/flora-aquatica-sem-colisao-38/`
(`stamp_green_pos.txt` × **2** e `_p38_greenpos.ps1` × **1**) — arquivos que **existem** na mesa da perna 38
e estão **não rastreados** ali, então não aparecem no export de `50f0fae`. Um documento pode citar uma
testemunha que mora fora do git, e o veredito da régua é o mesmo de um caminho inventado; só a leitura do
`git status` de outra mesa diz qual dos dois é. Dono: a perna 38, no pouso dela (publicados os arquivos,
os três casos somem). Os **10** restantes são a família `.tools/` e, esses sim, sem dono: a pasta é
gitignored por decisão e as folhas que a citam já nomeiam a ausência.

### 15.3 O que esta seção não faz

Nenhuma linha de `src/`, `tests/`, `AGENTS.md` ou `docs/melhorias-status.md` foi escrita por esta corrida:
as três réguas são leitura, o export é cópia, e os quatro arquivos sujos da outra frente não aparecem em
nenhum numstat desta pasta. O `push` continua palavra do dono.

## 16. As três réguas na árvore do fecho (`762c154`) — a cadeia com o número de cada degrau

§15 mediu a **base** (`50f0fae`, a folha do diagnóstico). Esta seção mede o **fecho**: o merge
`762c154` (*"Documentos do pouso da 38"*), que é a primeira revisão que contém a 38 comutada. As três
réguas foram re-corridas num export completo do SHA (`git archive 762c154 | tar -x`, a regra do **#360**),
com o corpus saído da regra e não da memória — `git ls-files '*.md'` menos `docs/evidence/` e a licença de
terceiro dá **50** folhas, e a lista é **byte a byte a mesma** nos três pontos da cadeia (`diff` vazio
`50f0fae`↔`762c154` e `762c154`↔`0973468`), conferido por `git ls-tree -r --name-only` em cada revisão.
Log de cada corrida: `bt_regua_ancoras_762c154.log`, `bt_regua_cites_762c154.log`,
`bt_regua_ids_762c154.log`, com os três agregados (`bt_regua_agrega_ancoras_762c154_v2.log`,
`bt_regua_agrega_ids_762c154.log`) e as duas conferências (`bt_fecho_delta_e_atribuicao.log`,
`bt_fecho_cites_premissa_e_cabecalho.log`, `bt_ids_por_folha_50f_vs_762.log`).

### 16.1 Âncoras: base → fecho, com o censo por classe

| grandeza | base `50f0fae` | fecho `762c154` | degrau |
| --- | --- | --- | --- |
| arquivos | 50 | 50 | 0 |
| ponteiros conferidos | 6 012 | 6 067 | **+55** |
| rótulos conferidos | 249 | 253 | **+4** |
| links relativos conferidos | 6 717 | 6 775 | **+58** |
| casos objetivos (rodapé) | 218 | **217** | **−1** |

As classes do fecho, lidas pelo agregador e não por `awk` (**ROTULO FORA DO CORPO** tem espaço no nome —
foi assim que a extração ingênua fechou 215 em vez de 218 na base):
**90** `BRANCO` + **115** `ROTULO FORA DO CORPO` + **12** `LINK QUEBRADO` + **0** `FORA DO ARQUIVO` =
**217**, com `casos_parseados=217 rodape_log=217 batem=True` e exit **1**. Por alvo:
`src/entities/wolf.gd` **105**, `src/main.gd` **94**, `tests/vegetation_world_test.gd` **2**,
`src/entities/player.gd` **2**, `src/world/block_defs.gd` **1** — soma **204** — mais os **12**
`LINK QUEBRADO` = **217**. O instrumento separa as duas contas de propósito (o contador por alvo está no
`else:` do teste de classe), então **"por alvo" nunca é o censo**; quem somar 204 e publicar 204 erra.
Família dos 12: `.tools` (gitignored) **10**, `docs/evidence/musso-no-terra-37/` **1**,
`evidence/musso-no-terra-37/` **1**.

Os **+55/+4/+58** são obra do próprio pouso da 38: `AGENTS.md` **+193/−0** e
`docs/melhorias-status.md` **+247/−3** entre as duas revisões, dois arquivos do corpus, e o **−1** de
caso é o `LINK QUEBRADO` que nasceu e morreu no intervalo (§16.4).

### 16.2 O par mesa↔export, com o cabeçalho idêntico — o #223 com os dois lados na mão

A mesma régua, o mesmo corpus de **50** folhas, dois palco:

```
export 762c154  arquivos: 50  ponteiros: 6067  rotulos: 253  links: 6775  casos objetivos: 217
mesa (disco)    arquivos: 50  ponteiros: 6067  rotulos: 253  links: 6775  casos objetivos: 268
```

O cabeçalho é **idêntico** — é o censo de ponteiros, e ponteiros não mudaram — e o rodapé diverge **51**.
A aritmética, com as classes da mesa (`120 BRANCO + 148 ROTULO + 0 LINK + 0 FORA = 268`):

```
268 − 58 (voxel_world sujo) − 5 (player 7→2) + 12 (links que só quebram fora da mesa) = 217
268 − 217 = 51 = 63 fabricados − 12 herdados
```

Ou seja: na árvore do fecho a mesa **ainda** fabrica **63** casos contra arquivos que nenhum commit tem
(`voxel_world.gd` e `player.gd` estão sujos da frente da água) e **perde 12** que só quebram longe do
disco. O número que descreve uma revisão é o do export. Uma nota de instrumento, porque ela é que torna o
par lêvel: a linha de cabeçalho da régua imprime **"corpus na arvore de trabalho" sempre**, mesmo quando
alimentada com um stage fora do repositório — o rótulo é constante, não estado; o palco está gravado no
log da conferência (`bt_regua_fecho_reconferencia.log`).

Corroboração independente, lida na pasta da outra mão e ali arquivada:
`docs/evidence/flora-aquatica-sem-colisao-38/_p38_regua_ancoras_fecho7.log`, `_fecho8.log` e
`_fecho9.log` (commit `0973468`) trazem o **mesmo** cabeçalho (50 · 6 067 · 253 · 6 775) e o **mesmo**
rodapé **268** da minha corrida na mesa. Três corridas, a mesma árvore suja, o mesmo número — elas
confirmam a régua, não a revisão.

### 16.3 Cites: +48 conferidas, **as mesmas 176 ausências**, o mesmo conjunto de alvos

| | base | fecho |
| --- | --- | --- |
| citações com número conferidas | 5 537 | **5 585** |
| arquivos citados que não existem | 176 | **176** |
| números de linha fora do arquivo | 0 | **0** |

exit **0** nos dois lados. A split das 176, com o log de premissa na mão: **123** pares em `.tools/`
(presentes na primária, ausentes no export — o **#360** com outro rosto) + **53** fora de `.tools/`, sobre
**26** alvos distintos, e o **conjunto de alvos é idêntico** entre `50f0fae` e `762c154` (diff vazio). Os
top alvos: `tick_clock.gd` **7**, `bear.gd` **6**, `llm_server_boot_probe.tscn` **5**,
`llm_server_host.gd` **4**, `wolf_multiseed_census_test.gd` **3**, `entity_store.gd` **3** — todos da
classe "peça que a página declara comprar ou aposentar". Os **+48** são prosa citada (as duas folhas do
pouso da 38), não peça nova que falta: foi assim que a conferência decidiu, e a premissa está no log
(`762c154_eh_ancestor=sim`, conferido por `git merge-base --is-ancestor`, então a comparação é antes/depois
e não entre pontas laterais).

### 16.4 Ids, folha a folha, com os dez tokens nomeados

| agregado | base `50f0fae` | fecho `762c154` |
| --- | --- | --- |
| folhas | 50 | 50 |
| folhas com ausência | 47 | 47 |
| identificadores citados | 5 849 | **5 872** |
| ausências | 1 364 | **1 380** |
| tokens distintos | 804 | **814** |

A régua **não imprime totais** — os números acima saem de `bt_regua_agrega_ids.py`, é a face do **#195**
que esta casa já paga em toda régua agregada. O **+23 / +16 / +10** está atribuído por folha, com o diff
dos dois conjuntos na mão (`bt_ids_por_folha.py`, `bt_ids_por_folha_50f_vs_762.log`), e não de cabeça:

- `AGENTS.md`: citados **451 → 459** (+8), ausências **118 → 125** (+7), 7 tokens novos;
- `docs/melhorias-status.md`: citados **1 256 → 1 271** (+15), ausências **402 → 411** (+9), 9 tokens novos.

A **união** dos dois conjuntos de tokens novos tem exatamente **10** elementos — que é o **+10** de
distintos, e nenhuma outra folha moveu: `a366306`, `ba7b8f6`, `ba7b8f6cd557…`,
`ba7b8f6cd5574ef109b1b4f69087ce0d7972430f`, `af03ef12004d2c767b446f03ab2bbdb81d62a7d2`, `c5e1c40`,
`reimport`, `loading_editor_layout`, `imported_arquivos`, `porcelain`, `preload_reimporting_scene` *(os
onze listados aqui reduzem-se a dez distintos porque `ba7b8f6` é prefixo do SHA cheio, e a régua conta os
dois como um token só no conjunto final)*. Todos são SHA de commit, sentinela de log ou chave de STAMP —
a família do **#195**, e ficam porque a folha que nomeia um pouso precisa nomear as pontas dele.

### 16.5 Os 12 `LINK QUEBRADO`: 3 somem, 2 nascem, e o #361 se cumpre com nome

O conjunto de links quebrados foi comparado elemento a elemento entre a base e o fecho
(`bt_fecho_delta_e_atribuicao.log`): **13 − 3 + 2 = 12**.

- **Somem 3**, exatamente os três que o §15.2 previa: `docs/melhorias-status.md:2033` e
  `:13624` → `_p38_green_pos_stamp.txt`/`stamp_green_pos.txt`, e `:2059` → `_p38_greenpos.ps1`. A pasta da
  38 entrou rastreada no intervalo (`git ls-tree` por pathspec da raiz: **12** arquivos em `50f0fae` →
  **43** em `762c154`). É a predição do **#361** cumprida por corrida, não por reescrita.
- **Nascem 2**: `AGENTS.md:3100` → `docs/evidence/musso-no-terra-37/` e
  `docs/melhorias-status.md:14449` → `evidence/musso-no-terra-37/`. A pasta existe na mesa com **4**
  arquivos (`ls -1A`: `.gdignore`, `_veg37_musso_r2.gd`, `musso_r2_aaa6d7b.log`,
  `musso_r2_checkonly_aaa6d7b.log`) e tem **0** rastreados tanto em `762c154` quanto em `0973468`. É o
  **#361** de novo, com rosto de outra perna, e o mesmo caminho citado duas vezes — uma com o prefixo
  `docs/`, outra sem.

### 16.6 O gap `762c154 → 0973468`: o que ele move e o que não move, e por que não re-corri atrás

Treze arquivos, lidos por `git diff --name-status`: **9** `A` (os `_p38_regua_{ancoras,cites,ids}_fecho{7,8,9}.log`
da outra mão) e **4** `M` (`AGENTS.md` **+29/−17**, `docs/melhorias-status.md` **+30/−14**,
`docs/evidence/flora-aquatica-sem-colisao-38/artifacts.sha256` **+10/−1**, `.../readback.md` **+80/−25**).
Conferências:

- `git diff --name-only 762c154 0973468 -- src tests` devolve **vazio** → **nenhum alvo de ponteiro mudou
  de linha** no gap, então nenhum dos 217 casos pode ter nascido de código;
- o corpus continua **50** folhas com a lista byte a byte igual;
- `git ls-tree -r --name-only` dá **2 944** (`50f0fae`), **2 975** (`762c154`), **2 984** (`0973468`), e
  **2 975 + 9 = 2 984** bate com os nove `A` do diff — a árvore confere o censo de arquivos novos.

O que isto **não** autoriza dizer: que os números de §16 valem em `0973468`. Duas das folhas do corpus
(`AGENTS.md`, `docs/melhorias-status.md`) cresceram **+59/−31** entre as duas pontas, e ponteiro é texto —
a régua de âncoras contaria outros **6 067**. Então §16 descreve **`762c154`**, nominalmente, e a corrida
na mesa de `0973468` já está arquivada por outra mão (§16.2). Esta passada não persegue a ponta: o HEAD
andou duas vezes durante a própria rodada (`2245e9c` às 12:35, `0973468` às 13:21), e número que corre
atrás de tip móvel não é gate, é perseguição — o contrato da casa é publicar o número **com** a revisão
onde ele foi medido.

### 16.7 Uma correção de número do próprio log da conferência

`bt_regua_fecho_reconferencia.log` publica `arquivos_extraidos=2979` para o stage de `762c154`. O número
está **alto em 4** e a causa é o instrumento contando a si mesmo: a contagem foi feita com `find <stage>
-type f | wc -l` **depois** de as três réguas terem escrito as saídas dentro do mesmo palco. O `diff` dos
dois stage da era `762c154` devolve exatamente:

```
> ./ancoras.out   > ./cites.out   > ./ids.out   > ./bt_corpus_762c154.txt
```

A medida limpa, refeita nesta passada com um só comando, é **2 975** arquivos para `762c154`, **2 944**
para `50f0fae` e **2 984** para `0973468` — cada um igual ao `git ls-tree -r --name-only <sha> | wc -l` da
sua revisão, que é a forma conferível. O log velho fica como está (é testemunha do que correu) e a
correção mora aqui. É o **#202** na face do instrumento: quem conta o palco depois de pisar nele mede o
pé.

### 16.8 #362 — pathspec de git resolve contra o **cwd**, e foi assim que uma pasta pareceu rastreada

**#362** — *conferência de rastreamento rodada de dentro de uma subpasta devolve falso negativo, e o falso
negativo lê-se como achado.* A mesma contagem de `git ls-tree -r --name-only <sha> -- <caminho>` corrida de
`docs/evidence/boot-travada-diagnostico/` devolveu `flora38=0` nas **duas** revisões; corrida da raiz do
repositório devolve **12** e **43**. O mesmo mecanismo fez a pasta `docs/evidence/musso-no-terra-37/`
parecer rastreada numa leitura e **0** em outra. Regra que sai daqui e vale para a casa: **todo pathspec de
`git status`, `git ls-tree` e `git diff` resolve contra o diretório de trabalho atual, não contra a raiz do
repositório** — nenhuma afirmação de rastreamento se deriva de subpasta, e o `cd` da shell é parte do
instrumento, não do cenário. Dono: a casa (mesma família do **#56**, do **#44** e do **#317**: a
testemunha vira constante quando o filtro não casa). Não colidiu: varredura por ref nas **145** refs
(`git grep -c -E "#362\b" $(git for-each-ref) -- '*.md'`) devolve **0** refs com hit, contra **4** para
`#359`, **4** para `#358` e **4** para `#347` — o instrumento foi validado com número que tem dono antes
de publicar o índice livre.

### 16.9 O que esta seção não faz

Nenhuma linha de `src/`, `tests/`, `AGENTS.md` ou `docs/melhorias-status.md` foi escrita por esta corrida,
e nenhum dos arquivos da outra frente foi tocado. Nenhuma das três réguas desta seção é régua de tempo,
então a regra da janela serial (registro de 2026-11-25 (2)) não se aplica aqui e nenhum `worst_sim_ms` é
publicado por ela. Nada fecha gate de fase (mandato 4). O commit desta folha alcança **uma** pasta
(`docs/evidence/boot-travada-diagnostico/`), e o `push` continua palavra do dono, com prova em
`git ls-remote --heads origin`.
