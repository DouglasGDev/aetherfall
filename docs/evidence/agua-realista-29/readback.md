# Água realista (perna 29) — cache frio, gate e janela com GPU real

Rodada de 2026-11-29. O pedido do dono foi **"pode fazer cache novo pra ver"**: derrubar o cache de
import desta worktree, reimportar a árvore do zero e então *olhar* — isto é, correr a validação que só
existe com janela ligada. Nada aqui foi commitado, adicionado ou empurrado: `git status --porcelain
-- src tests` devolve **8** arquivos modificados e nenhum commit na branch (HEAD continua `3faeb30`).

Duas coisas esta página faz de diferente das rodadas anteriores da perna: **o braço de controle da
janela** (água não desenhada, `agua_some`) e **a medição do cache como número** em vez de adjetivo.

## 1. Cache novo: o comando e o que a comparação devolveu

```sh
# worktree da perna: cache velho renomeado (reversível), não apagado
mv .godot .godot_velho_s29
/c/Aetherfall/.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --import
```

O log do import frio é `cache_frio_import.log` (mtime `2026-11-29 11:04:08 -0400` = `15:04:08Z`,
exit 0, cauda `[ DONE ] loading_editor_layout`). Ele não carrega bloco STAMP próprio — o vínculo dele
é o horário, e as duas corridas abaixo, que correm 2 e 3 minutos depois dele e carregam STAMP, leram
o cache que ele produziu.

Comparação das duas árvores de cache, arquivo por arquivo com `md5sum` sobre a lista ordenada:

| Grandeza | `.godot` (novo) | `.godot_velho_s29` |
| --- | --- | --- |
| arquivos | **220** | **220** |
| em `imported/` | **162** | **162** |
| `du -sb` | **8 203 789 B** | **8 203 789 B** |
| lista de caminhos (`diff`) | — | **0 linhas de diferença** |
| `uid_cache.bin` | `587275d020cf5e24f17b1696f5acb1a4` | **idêntico** |
| `global_script_class_cache.cfg` | `f47cc3504fbe687edfd82dede8a442eb` | **idêntico** |
| arquivos com md5 diferente | **1** | — |

O único arquivo que mudou foi `./editor/filesystem_cache10` (`1d99bd86…` no novo, `28a1bdec…` no
velho) — o varredor de sistema de arquivos do *editor*, que este projeto nem usa nesta perna: as
corridas abaixo são `--script`/`--headless`. Consequência para o **#44**: **não havia conteúdo velho
nessa árvore**. O cache desta worktree é reprodutível byte a byte em 219 de 220 arquivos, então
"limpar cache antigo" aqui não consertaria nada — e a cópia `.godot_velho_s29` continua na árvore
(decisão de manter/remover é do dono; 31 worktrees registradas, ~22 com cache de ~8 MB, **nenhuma**
delas comprovadamente descartável, e as de outras frentes não são minhas para tocar).

## 2. Gate da água re-corrido sobre o cache novo (headless)

```sh
/c/Aetherfall/.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . \
  --script res://tests/water_world_test.gd
```

Últimas linhas literais de `cache_frio_suite_agua.log`:

```
OK censo de checagens 26/26
26 checagens 0 falhas 19/19 testes concluidos 32.460 s
```

Vínculo: `STAMP_before utc=2026-11-29T15:06:31Z head=3faeb30f6499… src_tree=2adb0fe0… tests_tree=bfd5044b…
porcelain=8` e `STAMP_after utc=2026-11-29T15:07:04Z porcelain=8`; os quatro md5 do bloco de cabeçalho
batem antes e depois (`water_sim.gd 948fb9e5…`, `voxel_world.gd 32b13be8…`, `world_gen.gd 1bc57b7b…`,
`water_world_test.gd df6ae39c…`). `FALHA` **0**, `SCRIPT ERROR` **0**. As linhas `ERROR: GDExtension
dynamic library not found: 'res://native/af_mind/af_mind.gdextension'` são o **#38** de sempre (a
`.dll` mora em `native/af_mind/bin/`, coberto pelo `bin/` do `.gitignore`), não desta perna.

Nomes e números que interessam ao pedido do dono, direto do log:

```
OK rio_e_canal_continuo nascente=34,99 foz=71,44 celulas=1540 leito=249 saltos=0 alcancadas=249
   componentes=1 thalweg_nascente=52 thalweg_foz=21 mar=true sem_fim=false celulas_sem_mar=0 lacos=0 saltos_banco=0
OK leito_nunca_sobe violacoes=0 passos=1539 celulas=1540 jusante_fora=1
OK cor_tem_portador a_rio=0.176 a_lago=0.000 flow_at=0.180 distintos_rio=1 grupos=4
OK agua_entra_na_cava passos=7 fundo=true topo=true events_no_harness=7 quiet=true cava=[(6,46,71),(6,45,71)]
OK agua_nao_sobe subs=1535 nivel=47.969 fornecedores=3 acima=0 molhadas=2
OK escoamento_paga_o_orcamento worst_frame_ms=16.26 teto_dreno_ms=19.41 budget=8.00 janela_hitch=33.30
OK boca_do_rio_mais_larga secoes=249 media=9.76 | cabeca[0..23] media=1.96 | fim[225..248] media=13.33 | razao=6.81
OK nivel_tem_portador LEVEL_SUBS=32 SUB=8 identidade_unidade=true drop=0.120 fracionarias=9
OK superficie_move_vertice colunas_frac_expostas=9 sem_quad_no_plano=0 quad_no_plano_antigo=0
OK correnteze_medida colunas_lidas=16384 canal=1540 flow_sem_downstream=0 desvio_max=0.000000
OK campo_e_projecao volume_antes=58952 volume_depois=58952 celulas_do_grid=14738 desfazadas=0
```

## 3. Janela com GPU real — braço A (água desenhada), tag `frio`

```sh
/c/Aetherfall/.tools/Godot_v4.7.2-stable_win64_console.exe --path . \
  --script res://.tools/_s29_view.gd -- frio 0
```

`janela_frio_view.log` abre com a GPU nomeada — é isto que nenhuma corrida `--headless` pode dizer:

```
Vulkan 1.4.359 - Forward+ - Using Device #0: AMD - AMD Radeon RX 9060 XT
```

**`SHADER ERROR` 0** e **`SCRIPT ERROR` 0** no log e no `.out`; o `.err` só tem o `af_mind` do #38.
`SONDA tag=frio frames_ate_pronto=1 pending=0` (fila de malha vazia antes da primeira foto — senão o
par a/b não compara com o mesmo mundo), `tronco=250 ultimo=(72,44)`, sol `energia=1.60 sombras=true
rot=(-42.0,55.0,0.0)`, `ambiente=3 tonemap=2 neblina=true dens=0.0060 ceu=sim`.

A caixa medida é `900x380@180,300`, **342 000 pixels** por vista, duas fotos `a` e `b` separadas por
`create_timer(0.6)`. `ge3` = pixels que mudaram ≥ 3 níveis de canal entre `a` e `b`:

| vista | `fracao_ge3` | média RGB da caixa | nível/degraus da grade | raios |
| --- | --- | --- | --- | --- |
| graze | **0,4479** | (0.344,0.492,0.398) | `niveis=1 degraus=0/103 maior_salto=0.00` | `agua=20(14 sol/6 sombra) lamina_media=2.44` |
| plana | **0,6884** | (0.583,0.743,0.707) | `niveis=1 degraus=0/153 maior_salto=0.00` | `agua=20(20 sol/0 sombra) lamina_media=2.28` |
| boca | **0,2521** | (0.511,0.650,0.530) | `niveis=5 degraus=10/100 maior_salto=1.00` | `agua=11(9 sol/2 sombra) pedra_sol=9 lamina_media=1.25` |
| perto | **0,5089** | (0.386,0.538,0.420) | `niveis=1 degraus=0/153 maior_salto=0.00` | `agua=20(20 sol/0 sombra) lamina_media=2.03` |
| pique | **0,3770** | (0.443,0.638,0.469) | `niveis=1 degraus=0/155 maior_salto=0.00` | `agua=20(20 sol/0 sombra) lamina_media=1.90` |
| beira | **0,4675** | (0.507,0.684,0.563) | `niveis=1 degraus=0/157 maior_salto=0.00` | `agua=20(20 sol/0 sombra) lamina_media=1.90` |
| espelho | **0,5452** | (0.467,0.618,0.596) | `niveis=1 degraus=0/158 maior_salto=0.00` | `agua=15(15 sol/0 sombra) lamina_media=4.19` |

**Continuidade**: cinco das sete vistas têm a superfície da água num **único plano** amostrado
(`niveis=1`), com **zero** degraus e `maior_salto=0.00` — o canal do meio do rio é uma lâmina
contínua, não um degrau por bloco. A `boca` é a única com `niveis=5` e salto de `1.00`, e é a vista
onde o traçado desce para o mar: o `perfil` dela mostra `t23/28 → t22/27 → t21/26 → t-1/26`, ou seja,
**o leito** cai ~1 m por coluna e a superfície segue. Isso é casata do relevo, não costura de shader
— mas também é a única vista do lote onde a régua de continuidade não é `0.00`, e fica dita assim.

**Escoamento vivo na janela** (o `water_flow` do `diagnostics()` lido *depois* das fotos):

```
water_flow={ queued:0 events:6 reads:246 writes_total:3 worst_writes:1 flow_per_tick:24
  worst_cols:14 max_cols_per_tick:16 falls:0 spreads:73 transfers:73 refusals:54 overflow:0
  retomas:0 source_subs:93 drain_subs:0 subs_holding:-3 subs_dropped:0 sub:8 min_drop_sub:2
  level_subs:32 alvo_cols:1540 step:124 }
```

É a primeira testemunha **com janela** desta perna em que o solver está trabalhando de verdade: a
corrida anterior em janela (`_s29_view_rampa.log`, 2026-11-28 22:38, árvore antes do corte das
06:03) fechava com `source_subs=0 drain_subs=0 transfers=0 refusals=0 worst_writes=0` — nada escoava.
Aqui são **73** espalhamentos, **73** transferências, **93** subcélulas entrando pela fonte. O
`subs_holding=-3` é sinal documentado em [src/world/water_sim.gd:545-600](file:///c:/Aetherfall/.qoder/worktrees/agua-realista-29/src/world/water_sim.gd#L545)
(filme sem célula devolvido quando o evento levou a célula), não vazamento: `subs_dropped=0`,
`overflow=0` e a identidade de volume do gate (`volume_antes=58952 volume_depois=58952`) está verde.
`fx=presente salpicos=0 anis=0 bolhas=0 chuva=0.00` — os nós de FX existem na cena e não dispararam
nestas vistas, o que é esperado: nenhum corpo entrou na água durante os 0,6 s.

## 4. Janela — braço B de controle: a água **não desenhada** (`agua_some`)

A caixa medir "pixels que mudaram" não prova sozinha que foi a água mudar — pode ser HUD, céu ou o
próprio relevo remalhando. Por isso a sonda tem o ablativo estrutural `agua_some`: troca o `Shader`
do material por um que não desenha nada, **sem editar nenhum arquivo de `src/`**, um processo por
configuração.

```sh
/c/Aetherfall/.tools/Godot_v4.7.2-stable_win64_console.exe --path . \
  --script res://.tools/_s29_view.gd -- aguasome 0 agua_some=1
```

`SONDA tag=aguasome ABLACAO agua_some aplicada ao shader`, `SHADER ERROR` **0**, `SCRIPT ERROR` **0**,
mesmo STAMP (`head=3faeb30f… porcelain=8` antes e depois). A grade de nível do mundo é lida do
`water_sim`, não do pixel, então ela é **idêntica** nos dois braços (`boca niveis=5 degraus=10/100`) —
é a testemunha de que a única coisa que se moveu entre os dois processos foi o desenho.

| vista | A (água desenhada) | B (água não desenhada) | fatia da água |
| --- | --- | --- | --- |
| graze | 0,4479 | **0,0000** (`ge1=0`) | 100 % |
| plana | 0,6884 | **0,0000** (`ge1=0`) | 100 % |
| boca | 0,2521 | **0,0000** (`ge1=0`, par `a`/`b` com o **mesmo** md5) | 100 % |
| perto | 0,5089 | **0,0000** (`ge1=0`) | 100 % |
| pique | 0,3770 | **0,0000** (`ge1=0`) | 100 % |
| beira | 0,4675 | 0,0294 (`ge3=10 061`) | ≥ **93,7 %** |
| espelho | 0,5452 | 0,0034 (`ge3=1 154`) | ≥ **99,4 %** |

Cinco das sete vistas ficam **totalmente congeladas** sem a água: `ge1=0` — nenhum pixel da caixa muda
entre os dois instantes. A `boca` é a testemunha mais limpa: os dois PNGs do par saíram com o mesmo
bytes e mesmo md5 no braço B e `fracao_ge3=0,2521` no braço A. Isso é o que faltava para dizer que os
pixels que se mexem **são o shader da água**, e não o HUD, o céu ou o terreno.

**O resíduo das duas vistas não tem causa nomeada.** `beira` 0,0294 e `espelho` 0,0034 se mexem sem
água desenhada, e eu não corri nada que isole o porquê. O concorrente plausível — plausível, **não
medido** — é a própria edição de mundo do escoamento: os dois braços têm `water_flow` igual
(`writes_total=3 spreads=73`), as duas vistas são as de campo mais largo (olho em `y=35,5` e
`y=32,45`, mira mais longe), e uma escrita de bloco dentro do quadro remalha e muda pixel sem shader
nenhum. Fica escrito como resta desta rodada, não resolvido.

## 5. O que estas duas corridas provam, e o que não provam

Provam, com a GPU real ligada: **o `.gdshader` da água compila** (`SHADER ERROR` 0 no `Vulkan
1.4.359 Forward+` da RX 9060 XT), **a água aparece** (o canal **azul** da média da caixa sobe nos
sete enquadramentos quando ela é desenhada: `pique` 0.450→0.469 = **+0,019**, `perto` +0,026,
`graze` +0,032, `boca` +0,053, `beira` +0,087, `espelho` +0,111, `plana` 0.367→0.707 = **+0,340**),
**a superfície é
contínua** no canal (`niveis=1 maior_salto=0.00` em cinco vistas) e **move pixels de verdade**, agora
com o zero-reference do braço B que diz que o movimento é dela.

Não provam: (a) que o `fracao_ge3` sozinho seria movimento — ele precisava do controle, e o controle
é a seção 4; (b) nada sobre as vistas fora da caixa (o par de PNGs de uma vista pode diferir por
pixels **fora** dos 900×380 — é por isso que `controle/graze` tem arquivo diferente com `ge1=0`);
(c) nada sobre a chuva/FX de contato, que não disparou (`salpicos=0 anis=0`); (d) o gate de
**26 checagens** é o runner da própria perna — **na rodada do §5 a suíte longa e os demais gates
ainda não tinham sido re-corridos com o corte**, então nada *daquela* seção atualiza o censo
publicado de `docs/melhorias-status.md`. **Isso mudou**: a seção 9 abaixo traz as seis corridas da
suíte de 278 checagens na árvore do corte e os outros seis gates, cada um com o md5 do mesher que
correu.

Fica em aberto, do lado da perna, além do resíduo do parágrafo acima: (1) ~~o garfo da **alcateia**
na suíte (branch 278/3 contra base 278/2, `MATE_RADIUS=8.0` — (a) mexer no spawn ou (b) nomear a
premissa e re-derivar a régua), que é gameplay em `src/main.gd` e **não** é escopo de água~~ — **atribuído
na seção 9 por leitura, não por adjetivo**: o vermelho já existe na corrida pré-corte desta branch
(`voxel_world=32b13be8`, tri **219 968**), a linha sai byte a byte **idêntica** nas seis corridas do
corte, e o controle pré-perna na **mesma árvore commitada** (`pin26m`, 278/2) dá PASS. Ele viaja com o
**mundo** (`world_gen.gd`), não com o corte da lâmina — e continua **fora do escopo de água**, aberto
para o dono com os números em §9.4;
(2) re-derivar os ponteiros de `voxel_world.gd` (o arquivo cresceu ~+511 linhas e
`_water_blocks_below` não existe mais) e a prosa de `acima_da_fonte` na página 26;
(3) `git worktree remove C:/tmp/aetherfall-base29`, limpeza minha.

## 6. Arquivos deste lote

`cache_frio_import.log` · `cache_frio_suite_agua.log` ·
`janela_frio_view.{log,out,err}` · `janela_frio_{graze,plana,boca,perto,pique,beira,espelho}_{a,b}.png` ·
`janela_controle_agua_some.{log,out,err}` ·
`janela_controle_{graze,plana,boca,perto,pique,beira,espelho}_{a,b}.png` · `artifacts.sha256` ·
`readback.md` (esta folha). São **38** entradas no manifesto — o total daquele lote, cortado com `ls -1`,
que esconde ponto: o `.gdignore` citado logo abaixo já estava na pasta, então **38** de **39** arquivos,
e o parêntese "todos os arquivos da pasta" era alegação a mais; a regra corrigida é a do §9.9, **151**/151.
`$ wc -l < artifacts.sha256` → `38` · `$ sha256sum -c artifacts.sha256 | grep -c ': OK$'` → `38`, zero `FAILED`.
Pasta com `.gdignore`: o import do Godot não desenha daqui, e é assim que
o conserto local do **#45**/**#47** se cumpre. Nada foi movido dos logs originais em `.tools/` — são
cópias, e as testemunhas anteriores da perna não foram reescritas.

## 7. O par `degrau` — a foto que responde ao pedido, não ao critério

O pedido do dono é visual: *"a agua nao quero que seja blocos de agua, seja agua emsmo"*. Nenhuma
checagem headless decide isso, e a sonda com janela é o único instrumento que pode dizer que o shader
compila na GPU real e mostrar os pixels. As duas primeiras corridas do braço `degrau` enquadraram
quadros inúteis — a casca do mapa (`rim.meta`) e a cabeça do rio, uma célula molhada (`cabeca_carga.txt`)
— porque **todos os degraus deste mundo medem exatamente 1,000** (a face vertical é de um bloco), então
"maior salto" decide por ordem de aparecimento. Isso é o critério errado, não o mundo errado.

Antes de gastar a terceira janela, o rastejador headless `.tools/_s29_rank.gd` rodou o mesmo laço contra
`VoxelWorld.new()` + `generate(Main.SEED)` e imprimiu a tabela inteira: `tronco=250 pares_no_tronco=27
na_borda=17`, e o vencedor por largura é **k=229, col=(60,36)->(61,36), salto=1.000, faixa=9/9,
molhadas=49/49** — um degrau dentro de uma lâmina que cobre o disco inteiro. O critério da sonda passou a
ser a contagem de colunas molhadas no disco de raio 3, e a corrida confirmou o `k` previsto.

| | A — pré-corte (`C:/Aetherfall`) | B — corte (worktree 29) |
| --- | --- | --- |
| mesher / shader | `32b13be8…` / `9bab8c57…` | `a86b0918…` / `4ab1ebd9…` |
| `DEGRAU k` | 229/250 | 229/250 (mesmo `perfil`, mesma grade de `planos`) |
| raios da caixa | `AAAA…` 20/20 água, `pedra_sol=0`, `ceu=0` | idêntico |
| geometria lida | `niveis=2 degraus=8/162 maior_salto=1.00 secas=0` | idêntico |
| animação | `fracao_ge3=0.2776` | `fracao_ge3=0.2948` |
| `SHADER ERROR` / `SCRIPT ERROR` | 0 / 0 | 0 / 0 |
| PNG a / b | `0d707792…` / `502135c6…` | `aff20562…` / `cb849b7d…` |

Os quatro hashes de PNG são distintos entre si: os dois braços animam e são quadros diferentes um do
outro. O que a leitura das imagens devolve, e é isto que está em julgamento: em **A** a lâmina tem parede
vertical **entre colunas molhadas vizinhas** — o "bloco de água" do print dele; em **B** a parede interna
sumiu, o degrau virou rampa contínua e o brilho do sol correu para outro lugar porque a normal passou a
ser a da rampa. O que continua em degrau é a **beira** (água × terra seca), onde a parede é a única face
que fecha o volume — fica por decisão (§6 do dossiê: nenhum segundo mecanismo de esconder o degrau no
`fragment()`), não por sobra.

Testemunha de janela **parcial, e isso é dito**: A = 36 amostras / 6 com `pid` (`26052` cpu 93–133 %,
ram 440 MB = o motor; `44296` = o launcher de console), B = 45 / 5. O binário mora em
`C:/Aetherfall/.tools` nos dois braços, então o filtro `-proj` é o mesmo e a separação é **serial**, não
por caminho — a mesma face do **#53**. Concorrente nos dois lados: `QuantumEngine` (app de áudio JBL) em
~100 % de um núcleo em 26 das 36 amostras de A. Nada aqui é régua de timing — é pixel — então a
`fracao_ge3` se compara como ordem de grandeza, não como veredito.

Arquivos deste lote: `precut_view.{out,err}` · `corte_view.{out,err}` ·
`_s29_view_precut_degrau_{a,b}.png` · `_s29_view_corte_degrau_{a,b}.png` · `precut_carga.txt` ·
`corte_carga.txt` · `degrau_precut.meta` (STAMP-3, antes e depois) · `_s29_rank.out` (worktree,
rastejador headless). O manifesto foi regenerado com `ls -1 | grep -v '^artifacts.sha256$' | tr '\n'
'\0' | xargs -0 sha256sum -b` e conferido na pasta: **121** entradas, **121** `: OK`, zero `FAILED`.

## 8. `costura` — a régua de continuidade do §5.2, e o que ela devolveu contra a tese

O dossiê §5.2 nomeia esta testemunha: *"dos PNGs do braço `lamina`, recorta a caixa e conta, por linha
de varredura horizontal, quantas transições de luminância ≥ 12 níveis caem dentro da faixa de água … A
régua é comparativa — `base` contra `lamina` no mesmo enquadramento — e **não** é gate: é testemunha. O
gate é o §5.1, que é headless e determinístico."* Ela rodou seis vezes na mesma dupla de pares de PNG,
e o resultado da primeira **não** sustenta o corte. Nada aqui foi reescrito para caber: as quatro
formas ficam na pasta.

| corrida | o que media | o que saiu |
| --- | --- | --- |
| `costura_literal_a` | a forma literal do §5.2: Δ ≥ 12 níveis entre vizinhos, passo 1 px, um quadro | `precut 21 613` × `corte 22 982` transições — **contra** o corte, ~25/linha nos dois |
| `costura_media_a` | idem sobre a média de dois quadros, perfil alisado em 9 px | `H 1 609` × `1 856` — ainda contra; `V` 27 959 × 29 472; `C` 2/380 nos dois |
| `costura_controle_a` | os quatro frames individuais + as duas médias | mesma leitura, agora com dispersão: `|a-b|` 81 (precut) e 233 (corte) |
| `costura_tercos_a` | + cauda escura por terço vertical | cauda 0,19577 → 0,16308; longe 16 752 → 9 090 |
| `costura_banda_a` | + veredito impresso pela própria folha | veredito **errado da folha**: chamou `perto ×1,0` de "discrimina" |
| `costura_banda_b` | critério corrigido (≥ 2× a dispersão), mesmas imagens | as 37 linhas medidas **byte a byte iguais** a `_banda_a`; só o veredito mudou |

Duas coisas a mesa devolve, e as duas ficam ditas:

1. **`H` e `C` — as grandezas que a página pediu — não discriminam.** Alisar em 9 px derruba a
   contagem de 21 613 para 1 609, mas a diferença entre braços (247) não passa do dobro da dispersão
   entre os dois quadros do mesmo braço (233 → ×1,1), e na direção errada: o `corte` tem **mais**
   transições. Causa nomeada: o limiar de 12 níveis em passo de 1 px conta o tremeluzir do shader — o
   próprio §5.1 mede `fracao_ge3 = 0,28`, 28 % da caixa se move ≥ 3 níveis de um quadro para o outro —
   e o braço cortado expõe mais superfície de água ao céu, logo treme mais. `C` (linha com ≥ 25 % de
   pixels `V`) fica em 2/380 nos seis casos: com degrau de 1,00 m visto de raspão, a borda
   claro/escuro se distribui por muitas linhas e nunca se empilha em uma. A régua de emendas morre
   neste par de frames, e não por o corte não ter mexido na imagem.
2. **`T` — a cauda escura da histograma, insensível à fase por construção — discrimina, e onde a
   escada estava.** Agregado: 0,19577 → 0,16308 com ruído interno de 0,00739 (**×4,4**), e o brilho
   junto (0,08737 → 0,06256) — as duas caudas encolhem ao mesmo tempo, que é o desenho de uma folha só
   no lugar do alterna-claro-escuro, não de uma mudança de cor. Por banda: **longe ×22,7**
   (16 752 → 9 090, dispersão interna ≤ 338), **meio ×1,4** e **perto ×1,0** — e estes dois últimos o
   instrumento agora declara como *no limite*, não como sinal. Numa tomada rasante os degraus se
   empilham perto do horizonte e a água do pé já é lâmina nos dois braços, então é exatamente em
   `longe` que o corte tinha de mexer.

O que esta folha autoriza dizer, e o que não: **"a parede escura vertical saiu da imagem, e saiu na
banda onde o relevo tinha degrau"** — sim. **"as emendas do mosaico sumiram"** — não; a régua que conta
emendas (`H`, `C`) não chegou lá neste par de frames, e o veredito dela é *não discrimina*. O gate do
§5.1 continua sendo o que fecha a perna, e a foto do §7 acima é o que responde ao pedido do dono.

Instrumento: `.tools/_s29_costura.gd` no worktree (pasta gitignored, como os `.tools/` citados no
status) — o cabeçalho que ele mesmo imprime (`CAIXA 900x380@180,300`, `limite=12`, `alisa=4`,
`cauda=24`, máscara, os quatro PNGs de origem) é o que permite refazê-lo a partir desta folha. Luminância
Rec.601 dos **bytes** 0..255 do PNG, sem descompressão sRGB, para o número ser recomputável à mão.
Pré-gate `--check-only` **zero erros de script** antes das duas últimas corridas; timeout externo de
240 s no `_s29_costura_run.ps1`; `SHADER ERROR` / `SCRIPT ERROR` **0** em todos os `.err` deste lote (o
único ruído é o `GDExtension dynamic library not found` do **#38**, presente em toda corrida desta
árvore). Cada corrida escreveu em nome próprio (`-sufixo`), nenhuma testemunha foi sobrescrita — o
`_banda_a` com o veredito errado fica arquivado justamente porque é ele que mostra o critério sendo
corrigido. Concorrente: nada de timing aqui, são 342 000 pixels lidos do disco; o par de PNGs é o do §7
(md5 conferidos contra `degrau_precut.meta:22`).

Arquivos deste lote: `costura_{literal,media,controle,tercos,banda_a,banda_b}.{out,err}` — 12 arquivos,
as quatro primeiras formas incluidas porque sao elas que mostram por que a regua mudou. O manifesto foi
regenerado depois deles: `$ wc -l < artifacts.sha256` → **133** · `sha256sum -c` → **133** `: OK`,
**0** `FAILED` (o **121** do §7 era a pasta antes destes 12). Esses dois números são o selo *daquele*
instante: a folha do §9 acrescentou mais arquivos e o manifesto foi re-selado depois, então o comando
rodado hoje devolve o número do §9.9, não **133**.

---

## 9. A mesa fechada na árvore do corte — seis suítes, seis gates e o par vermelho↔verde

Esta seção é o que a cláusula (d) do §5 devia e não tinha: a suíte longa e os outros gates **corridos**
na árvore do corte. Cada braço traz o md5 do mesher que efetivamente correu (`src/world/voxel_world.gd`,
lido do `.meta` do próprio braço, antes **e** depois da corrida), o rodapé literal e a testemunha de
janela. Nada aqui é média de corridas: são arquivos separados, nenhum sobrescrito.

### 9.1 As seis corridas da suíte de 278 checagens

| arquivo | `voxel_world.gd` | rodapé | pior passo do teste inteiro | `agua nao muda a malha` |
| --- | --- | --- | --- | --- |
| `suite29_r2.out` | `a86b0918…` | **278 checagens 6 falhas 74,7 s** | `17,18 ms` PASS | `base=219968  espelho=219696  sessao=219696` **FAIL** |
| `suite29_r3.out` | `a86b0918…` | **278 checagens 3 falhas 70,6 s** | `17,87 ms` PASS | `base=219696  espelho=219696  sessao=219696` PASS |
| `suite29_mutacao.out` | `0f7a116b…` → `a86b0918…` | **278 checagens 5 falhas 70,1 s** | `18,23 ms` | PASS (219 696) |
| `suite29_corte_a.log/.out` | `a86b0918…` | **278 checagens 3 falhas 70,4 s** | `19,84 ms` PASS | PASS (219 696) |
| `suite29_corte_b.log/.out` | `a86b0918…` | **278 checagens 3 falhas 71,5 s** | `16,63 ms` PASS | PASS (219 696) |
| `suite29_corte_c.log/.out` | `a86b0918…` | **278 checagens 3 falhas 70,7 s** | `16,48 ms` PASS | PASS (219 696) |
| `suite29_prect.log` (controle, **pré**-corte) | `32b13be8…` | **278 checagens 4 falhas 70,2 s** | `39,77 ms` **FAIL** | PASS (`base=219968` ×3) |

`mutacao` conta como corrida do corte só no sentido de que **restitui** o mesher `a86b0918` no fim — o
braço mutado (`0f7a116b…`) dura o tempo da corrida e é exatamente o ponto do §9.5; ela não entra na
conta de timing. As cinco demais dão `pior passo` entre **16,48** e **19,84 ms** sob a régua de 25 ms,
todas com `perdidos=0`, e a linha é a mesma:

```
[PASS] espalhamento_nao_estoura_o_passo   perdidos=0  pior passo=16.48 ms (regua 25)  dens=3 componentes=4 separacao=49.7 m  tick=450
```

O `base=` dessa linha **não é medição**: [`tests/smoke_test.gd:649-650`](../../../tests/smoke_test.gd#L649)

```gdscript
_check("agua nao muda a malha", tri_a == 219696 and tri_b == 219696,
    "base=219696  espelho=%d  sessao=%d" % [tri_a, tri_b])
```

Então o `base=219968` do `r2` é a **referência velha digitada no literal**, não um terceiro mundo — o que
o `r2` mediu foi `espelho=219696`, e o re-pino do literal é o que o `r3` em diante mostra pago. A cadeia
220 910 → 219 968 → **219 696** e o `REF_BODY_SHA` `b26e09dd…` → `5d23b65e…` estão na **cópia de trabalho**,
não no commit: `git show HEAD:tests/smoke_test.gd` ainda imprime `"base=220910 …"` e
`git show HEAD:tests/af_bakeoff.gd` ainda tem `REF_TRIANGLES := 220910` / `REF_BODY_SHA := "b26e09dd…"`.

### 9.2 O censo por corrida, com o nome de cada vermelho

- **pré-corte (4)**: `alcateia existe na sessao real`, `portao aberto volta a pedir`,
  `recusa da fila nomeia o motivo` (os dois últimos `motivo=extensao ausente: AfMindOracle nao esta na
  ClassDB nesta arvore` = **#38**) e `espalhamento_nao_estoura_o_passo  pior passo=39.77 ms`.
- **`r2` (6)**: os três de cima sem o espalhamento + `agua nao muda a malha` (o literal velho) +
  `mascara_de_onda_do_bloco_isolado` e `coluna_de_agua_ondula_so_no_topo` com **`mascarados=0`** —
  a máscara do canto ainda não chegava ao vértice naquela árvore do mesher.
- **`r3`, `corte_a`, `corte_b`, `corte_c` (3)**: `alcateia` + os dois do **#38**. Nada da água.
- **`mutacao` (5)**: os três de cima + as duas checagens de máscara vermelhas com `mascarados=12`
  e `r=1.000..1.000` (§9.5).

Ou seja: na árvore do corte a suíte de 278 tem **um** vermelho que não é o **#38**, e ele não é da água.

### 9.3 A queda de 272 triângulos é do mesher, não do mundo

`219 968 → 219 696` = **272** = 136 paredes laterais × 2 triângulos. A prova de que nenhum voxel entrou
ou saiu é dupla, e as duas estão arquivadas:

1. a linha `bioma_nao_altera_terreno` é **byte a byte igual** entre o pré-corte (`32b13be8`) e o
   `corte_c` (`a86b0918`) — conferido sobre as duas linhas cruas com o BOM removido
   (`sed 's/^\xef\xbb\xbf//'`, teste `[ "$a" = "$b" ]` → `IGUAIS: sim`):
   `divergentes=0/4  voxels=1048576  full=beee673182fc…705d  rel16=250a1d40d542…aabb7  top=7225bb3a8d74…dbed  hist=1=484 3=6 4=163 5=313 7=58`;
2. o bake-off dos dois braços devolve `OBSERVACAO corpo_sha256=5d23b65ebea293e376d53e0f7b9710173568f36981e541a928aa8640cbe67034`
   — **idêntico em A e C** (§9.6).

É isso que a cláusula do §6 cobra: o corte muda **como** a água é malhada, não **o que** o mundo contém,
então os hashes do `TickJournal` não têm motivo para se mover com ele.

### 9.4 O vermelho do `alcateia`, atribuído por leitura — as três pontas

- **(a) controle pré-perna**, na **mesma árvore commitada**:
  [`../agua-viva-26/pin26m_suite_runner.log`](../agua-viva-26/pin26m_suite_runner.log) — clone limpo do
  merge `6f63a18`, `STAMP src_tree=2adb0fe00982…  tests_tree=bfd5044bf77b…  porcelain_src_tests=0`.
  `[PASS] alcateia existe na sessao real  pares_testados=15  esperado=15  maior_matilha_lida=2  grupos=3  separacao_tocas=55.9 m  lobos_vivos=6`,
  rodapé `278 checagens 2 falhas 72.8 s`. Vale por **identidade de árvore**: `git rev-parse` confere que o
  HEAD desta perna (`3faeb30`) tem os **mesmos** `src` e `tests` do `6f63a18`.
- **(b) pré-corte dentro da perna** (`suite29_prect.log`, mesher `32b13be8`, tri **219 968**): **FAIL**.
- **(c) corte** (`a86b0918`, tri **219 696**), cinco corridas: **FAIL**, com a linha **idêntica** nas sete
  corridas vermelhas:
  `[FAIL] alcateia existe na sessao real  pares_testados=10  esperado=10  maior_matilha_lida=1  grupos=3  separacao_tocas=49.7 m  lobos_vivos=5  vizinhos=[lobo0(1 viz) lobo1(1 viz) lobo2(0 viz) lobo3(1 viz) lobo4(1 viz)]`.

Conclusão com as pontas na mesa: o vermelho **não é do corte da lâmina** — ele já existia no pré-corte
desta branch e some apenas na árvore commitada do pouso da 26. Ele viaja com o **mundo**
(`src/world/world_gen.gd`, `GEN_VERSION` 5 → 7 da cópia de trabalho), não com o mesher. Fica **fora do
escopo de água** e é do dono: a coesão da matilha é a pauta 27 (bandas de spawn / `MATE_RADIUS`), e esta
folha entrega só os números — 6 lobos e `maior_matilha_lida=2` na árvore do pin, 5 lobos e `=1` na árvore
desta perna.

### 9.5 A prova de mutação: a checagem lê o canal, não uma constante

`suite29_mutacao.meta` declara o braço no próprio cabeçalho —
`MED_RUN inicio=… braco=suite29_mutacao MUTACAO chan_r=1.0 (nao e arvore do corte)` — e o par de md5
dentro dele é `0f7a116b…` (mutante, durante) / `a86b0918…` (restituído, depois). Veredito, linha literal:

```
[FAIL] mascara_de_onda_do_bloco_isolado   verts=24  tri=12  mascarados=12  fora_do_plano=0  verticais=16  g_max=0.247  r=1.000..1.000
[FAIL] coluna_de_agua_ondula_so_no_topo   verts=40  tri=20  mascarados=12  fora_do_plano=0  g_max=0.498  r=1.000..1.000
```

contra as mesmas duas **verdes** em `suite29_r3.out` com `r=0.247..0.247` e `mascarados=12` **igual**. O
que mudou foi o valor lido do canal, não a contagem de vértices — é isso que fazia dessas checagens algo
que *pode* falhar. O `.meta` diz também `sem amostrador: esta corrida nao publica numero de timing`, e
ela não publica.

### 9.6 Os outros seis gates, todos com o mesher do corte no `antes` **e** no `depois`

| braço | `REAL_EXIT` | rodapé literal | a linha que decide |
| --- | --- | --- | --- |
| `b29_bakeoffA` | 0 | `12 checagens 0 falhas 12,621 s` | `OK corte_nao_cobra_latencia_maior_que_o_pico  composta=10105.38 teto=11313.03 mesh_ms=6240.73 mean_build_us=74320.2 span_us=145697.1 esper_max_frames=30/64` |
| `b29_bakeoffC` | 0 | `12 checagens 0 falhas 12,356 s` | `composta=9952.30 … esper_max_frames=31/64`, `corpo_sha256=5d23b65e…` (igual ao A) |
| `b29_reacoes` | **1** | `330 checagens 9 falhas 48,714 s` + `FALHA censo de checagens \| 330/367` | `OK orcamento_de_malha_tem_nome_e_origem … MESH_FRAME_BUDGET_US=8000 em_VoxelWorld=true` — os nove vermelhos são os nomes do **#38**, nenhum do cavar/queda/água |
| `b29_journal` | 0 | `128 checagens 0 falhas 7/7 testes concluidos 7,706 s` | `OK contagem completa de checagens 128/128` |
| `b29_queda` | 0 | `16 checagens 0 falhas 9/9 testes concluidos 26,252 s` | `OK censo de checagens 16/16` |
| `b29_rng` | 0 | `27 checagens 0 falhas 3,264 s` | `OK censo de checagens \| 27/27` |

E o **par vermelho↔verde** da régua da própria perna, com o censo igual nos dois lados:

```
gate29_lamina_red2.out    30 checagens 5 falhas 19/23 testes concluidos 40,235 s   (voxel_world=32b13be8…)
gate29_lamina_verde2.out  30 checagens 0 falhas 23/23 testes concluidos 39,628 s   (voxel_world=a86b0918…)
        OK censo de checagens 30/30   nos dois
```

Sem o `mascarados` do corte a régua fica vermelha; com ele, os 23 testes concluem e as 30 checagens
passam — é o par que o §6 pedia, arquivado em nomes próprios.

Testemunha de janela: o amostrador corre com `-step 2`, então a cobertura honesta é ~1 amostra a cada 2 s
da vida do processo — `bakeoffA` 7 linhas com `pid=` sobre 46, `bakeoffC` 6/46, `reacoes` 25/111,
`queda` 13/61, `rng` 2/31, `journal` **1/41** (a mais fraca das seis; os concorrentes do mesmo trecho,
`QuantumEngine` e `CrossDeviceService`, seguem impressos). As linhas `sem-godot-no-projeto` depois do
último `pid=` são o processo **já encerrado**, não o instrumento cego: em `bakeoffA` a última amostra com
pid é `t=17:36:24` e o rodapé da corrida é `12,621 s` batendo com `inicio=17:36:11Z`.

### 9.7 Duas falhas do meu próprio wrapper, arquivadas como testemunha

- **`corte_a` — md5 com caminho relativo.** Seis linhas `/usr/bin/md5sum: src/world/voxel_world.gd: No
  such file or directory`, porque o `-WorkingDirectory` do `Start-Process` não move o diretório atual do
  *wrapper*. Corrigido com `Join-Path $raiz` antes do `corte_b`, cujos `.meta` trazem os seis hashes
  absolutos e `antes == depois`. O arquivo quebrado **fica** na pasta.
- **`corte_a`/`corte_b` — relógio local vestido de `Z`** (o **#58**, agora com número): o STAMP do
  `corte_a` diz `inicio=2026-11-29T14:29:16Z` e a primeira amostra do `_carga.txt` da mesma corrida diz
  `t=18:29:13`; no `corte_b`, `14:31:32Z` contra `18:31:29`. Quatro horas, a mesma corrida. A linha 17 do
  `.tools/_s29_suite_run.ps1` foi corrigida (`ToUniversalTime()`, com o motivo escrito no comentário) e o
  `corte_c` é a corrida limpa: `STAMP inicio=2026-11-29T18:37:58Z` contra `t=18:37:54` da primeira amostra
  — **4 s**, e as duas leituras têm fonte independente (o portador é `tools/carga_por_janela.ps1`,
  md5 `f3752713…`, com `$t` em UTC desde a linha 19 dele).
- **Saldo honesto do relógio nesta mesa.** Cruzamento limpo: `corte_c`, `r2` (`17:15:23Z` ↔ `17:15:23`),
  `r3` (`17:23:05Z` ↔ `17:23:05`) e os seis `b29_*` (todos a ±1 s). **Sem** cruzamento: `suite29_prect`
  (nenhum `_carga.txt` arquivado) e `corte_a`/`corte_b` (rotulados antes da correção). Nada nesta folha
  depende de ordem temporal para existir — o encadeamento pré-corte → corte é sustentado pelo **md5 do
  mesher** (`32b13be8` → `a86b0918`), que é independente de relógio, e o `gate29_lamina_red2` reforça:
  rodou `32b13be8`, a mesma árvore do pré-corte.
- **Furo de testemunha desta folha**: nenhum `.meta` deste lote nomeia o portador nem o md5 dele — o
  `pin26m` nomeia (`portador=…  portador_md5=c3c6e3ee…`) e os meus braços não. A comparação de §9.4 é,
  por isso, entre **duas builds do amostrador** (a do pin, com `pid=<id>:<origem>`, e a desta perna, com
  `pid=<id>`). O que se compara é veredito e rodapé, não a linha de amostra.

### 9.8 Consequência para o jogo que o dono roda

Os oito arquivos alterados desta perna estão **byte a byte iguais** entre o worktree e a árvore primária
`C:\Aetherfall` (branch `main`, `git status --porcelain -- src tests` com os mesmos 8), conferido por
`md5sum` par a par: `voxel_atlas a2cf09a7`, `voxel_world a86b0918`, `water_sim 948fb9e5`,
`water_surface 4ab1ebd9`, `world_gen 1bc57b7b`, `af_bakeoff b51564c0`, `smoke_test 742d294b`,
`water_world_test 5aacbfc4`. É a resposta medida ao "você não colocou as alterações no jogo": estão.

O preço, dito antes de ele abrir o `Rodar.bat`: `GEN_VERSION` é **5 no commit** (`git show HEAD:src/world/world_gen.gd:9`)
e **7 na cópia de trabalho** ([`src/world/world_gen.gd:26`](../../../src/world/world_gen.gd#L26)), e a
comparação de [`src/main.gd:1164-1165`](../../../src/main.gd#L1164) recusa o save antigo com
`"save de gerador antigo: recrie o mundo"`. O `saves/world_alpha.json` dele **não carrega** nesta árvore —
o mundo precisa ser recriado. Nada toca `Channel.COUNT` (3), `FORMAT_VERSION` (1) nem a projeção do
`TickJournal`; e nenhum commit, push ou merge foi feito por esta folha.

### 9.9 Arquivos deste lote e o manifesto

Dezesseis arquivos novos nesta pasta, nenhum sobrescrevendo testemunha alheia (`cp -n`):
`suite29_prect.log`, `suite29_corte_{a,b,c}.{out,err,log}`, `suite29_corte_{a,b,c}_carga.txt`,
`suite29_corte_{a,b,c}.meta` — 13 copiados da corrida limpa + os três `.meta` escritos à mão, com as
falhas do próprio wrapper literais dentro deles. Os seis `b29_*` e os quatro `gate29_lamina_*` já
estavam aqui desde o §5/§8. O §8 fechava com **133** entradas no manifesto e a pasta tinha 134 arquivos.
Depois daquele lote esta folha ainda ganhou **um** arquivo próprio — `sweep_indice_29_188-205.txt`, o stdout
da varredura de índice que o §11 descreve — e o selo foi re-feito **por último**, depois de toda prosa desta
rodada ter sido escrita (`readback.md` entra com o hash da versão final, não com o de antes):

```
$ ls -1A | wc -l                                   -> 152   (a pasta inteira, manifesto incluso)
$ ls -1  | wc -l                                   -> 151   (esconde .gdignore — ver abaixo)
$ ls -1A | grep -v '^artifacts\.sha256$' | wc -l    -> 151
$ wc -l < artifacts.sha256                         -> 151
$ sha256sum -c artifacts.sha256                    -> 151 : OK, 0 FAILED
$ comm -3 <(ls -1A | grep -v '^artifacts\.sha256$' | sort) \
          <(sed 's/^[0-9a-f]\{64\} \*//' artifacts.sha256 | sort) | wc -l -> 0
```

O **133** do §8 continua verdadeiro para *aquele* lote; ele só não descreve mais a pasta inteira.
A re-selagem foi feita **fora** da pasta — `... | xargs -0 sha256sum -b > /tmp/art29.sha256` e depois
`mv` para dentro — porque o intento anterior (`> artifacts.sha256.new` na própria pasta) criou o
arquivo **antes** do `ls`, e um dos 149 hashes era o próprio temp vazio. O manifesto atual **não**
lista a si mesmo (`grep -c 'artifacts.sha256' artifacts.sha256` → **0**), e as 151 linhas casam com o
padrão `^[0-9a-f]{64} \*[^ ]+$` (**0** fora do formato). A forma do comando é a do §7, que ali deu
**121**/121 — com uma correção de varredura, abaixo.

**A forma do `ls` mudou nesta passada, e o motivo é um arquivo.** Até aqui o selo era cortado com
`ls -1`, que esconde nome com ponto: nesta pasta ele devolve **151** nomes contra **152** do
`ls -1A`, e a diferença de **1** é exatamente `.gdignore` — o marcador que o §6 desta folha pôs para o
import do Godot não desenhar daqui, e que por isso saiu do selo sem que ninguém decidisse isso. Não foi
regra, foi cegueira de instrumento. A pergunta que a outra perna deixou sem dono — exclusão é regra ou
esquecimento — tem aqui resposta: **esquecimento de forma**, e a regra passa a ser escrita:

> **Selo da pasta de evidência (perna 29):** todo arquivo da pasta menos o próprio `artifacts.sha256`
> entra no manifesto, **com ponto no nome ou sem**. A corte é `ls -1A`, nunca `ls -1`. Quem decide que o
> selo é total é o par `comm -3` = **0** e `ls -1A` (menos o manifesto) = **entradas**.

O selo re-feito assim tem o `.gdignore` na primeira linha —
`9b72880863bf0095e8c200cd7e559529dac2aa3b97596431e80c843ff83c742f *.gdignore` — e a classe do defeito já
tem número e testemunha na outra perna: **#162**, "o corte do manifesto era cego a arquivo com ponto", na
folha `reproducao-dos-trips-na-regua-de-reacoes.md` da pasta `budget-hot-04` — linha **385** daquela
árvore, conferida nela. O arquivo **não existe nesta** (só na de trabalho daquela perna), e é por isso
que vai citado em prosa e não na forma `caminho:NNN`: a régua lê esse padrão contra o disco de quem
corre, e um número de outra árvore escrito na forma conferível aparece como caso que nunca foi afirmação
sobre agora.

---

## 10. Cache antigo: o que saiu com prova, o que ficou e por quê

O pedido do dono para esta perna trazia "remover caches antigos e validar", então a folha responde por
número, não por adjetivo. Antes de apagar qualquer coisa, cada candidato foi conferido por duas
perguntas: **é regenerável por definição?** e **é meu para apagar?**

**Saiu — bytecode de Python, os dois critérios cheios:** **7** diretórios `__pycache__`, **17** arquivos
`.pyc`, todos `git check-ignore` verdadeiro (`.gitignore:18` `__pycache__/`) e todos com
`ls -1 | grep -vc '\.pyc$'` = **0** (nada além de bytecode dentro). Os caminhos:
`tools/__pycache__` e `native/af_mind/__pycache__` na primária, `.tools/__pycache__` (**11** arquivos)
na primária, e `tools/__pycache__` em cada um dos quatro worktrees
`agent-general-purpose-ccdf2c0b`, `fase4b-22`, `fix-cites-102b`, `pin-fase4b-22`. Depois:
`find . -type d -name __pycache__` → **0**. A remoção não tocou em rastreio: `git status --porcelain`
da primária dá **8** linhas `M` (os oito arquivos da água do §9.8) e **zero** `D`/`??`. Duas ressalvas de
escopo, ambas da classe do §9.9: **(a)** o **8** é da primária sem filtro de caminho, e o `-- src tests`
desta worktree dá os mesmos **8** enquanto o `git status --porcelain` dela sem filtro dá **9** — o nono é
`docs/planos/README.md` (**+14/−3**), a linha do índice que esta própria perna escreveu; quem ler um dos
números tem de ler com o caminho que o produz. **(b)** a checagem `ls -1 | grep -vc '\.pyc$'` do parágrafo
acima usa `ls -1`, que não vê dotfile: ela confere que não havia *nada não-`.pyc` visível*, não que não
havia *nada*. As pastas já saíram (`find → 0`), então a régua não é re-corrida aqui — fica registrada como
forma velha que a regra do §11 proíbe de se repetir.

**Ficou — e cada um com o motivo, não por descuido:**

- **`.tools/` = 1,1 GB, 2 390 entradas.** Gitignored (`.gitignore:5`), mas **não é cache**: é a pasta dos
  instrumentos que as folhas citam por nome (`_s29_costura.gd`, `_s29_suite_run.ps1`) e dos logs que
  AGENTS.md e os dossiês apontam como testemunha (`med24_red.log`, `med51_*`, `suite_fix1..4`). Apagar
  destrói a reprodutibilidade de número publicado. Os maiores miúdos dela —
  `Godot_v4.7.2-stable_win64.exe` **180 858 888 B** · `godot.zip` **86 013 866 B** ·
  `aether-before.log` **78 825 306 B** · `llama/` 104 M · cinco `*-candidate/` de 39 M ·
  `backup_docs_passo5/` e `backup_docs_passo5_postfix/` de 30 M · `ab16-base/` 28 M — não têm **nenhuma**
  citação em markdown rastreado (`git grep -ln "aether-before" -- '*.md'`, `git grep -ln "godot.zip" -- '*.md'`,
  `git grep -ln "backup_docs_passo5" -- '*.md'` — os três **vazios**), e ainda assim ficam: os backups e
  os `*-candidate/` são árvores de outras pernas em voo (22 Fase 4/4b), e um log de 78 MB sem citação é
  testemunha órfã **suspeita**, não descartável comprovado. Dono: o dono do repositório.
- **`.godot/` = 8,3 MB por árvore, em **19** worktrees mais a primária (~158 MB).** É o cache de import do
  motor — regenerável, e o `--import` frio está medido em **15,5–15,8 s** nos pins da 26. Não foi apagado
  porque as outras frentes estão correndo gate nessas árvores e cuspir o cache alheio custa a elas um
  re-import. A validação de "cache novo" que o dono pediu veio por outro caminho, que a casa já usa: os
  **clone limpos** re-importados do zero (`pin26m-6f63a18` e os braços do §9.6) rodam sem cache nenhum.
- **`*.tmp` = 4 arquivos.** `.tools/_st_2.tmp` (86 905 B) e `_st_3.tmp` (83 304 B), mtime
  `2026-11-27T04:36`, ao lado de `_st_{before,ours,theirs}.md` — rascunho vivo do arrastão de conflitos
  de outra perna — e `pin-fase4b-22/.tools/_cmp_{a,b}.tmp` (583 B cada). Gitignored (`.gitignore:15`),
  mas são trabalho em voo de outra mão, não cache desta.

**Validação depois da limpeza:** `python tools/check_doc_anchors.py` roda na worktree e fecha com
**118** casos objetivos. O `__pycache__` **não** voltou — e isso é fato do instrumento, não sorte: um
script executado direto não é byte-compilado para cache, só módulo importado, então a régua sozinha não
recria o que saiu.

**A régua cobrou a minha própria página, e a cobrança é o ponto desta seção.** Cinco ponteiros de
[`docs/planos/29-lamina-de-agua-continua.md`](../../planos/29-lamina-de-agua-continua.md) saíram
`BRANCO`; ao reabrir o entorno de cada um, os vizinhos que **continuavam em faixa** tinham mudado de
alvo também — a classe do furo **#28**, aqui na folha que esta perna escreveu. Re-derivados contra a
cópia de trabalho:

| Alegação na página | Dizia | É hoje |
| --- | --- | --- |
| `water_bot_at` / `water_q_at` | `voxel_world.gd:226` / `:231` | `:251` / `:256` |
| chamada de `_scan_col_tops` (boot / `process()`) | `:839` / `:776` | `:865` / `:801` |
| escrita de `_mesh_worst_scan_us` (boot / `process()`) | `:845` / `:778` | `:872` / `:804` |
| chamada de `_scan_water_corners` (boot / `process()`) | `:839` / `:776` | `:866` / `:802` |
| as duas **funções** na tabela das quatro perguntas | `:839` / `:776` | `:861` / `:784` |
| a checagem `mascara_de_onda_do_bloco_isolado` | `smoke_test.gd:753-760` | `:769-774` |
| o contador `_water_attrs` | `:801-818` | `:819-847` |
| a porta da máscara / o contador `fora` | `:811` / `:813-814` | `:838` / `:842-843` |

Uma emenda que não é de linha, e é a mais séria das duas: o §2.4 da página citava **entre aspas** um
comentário de
`voxel_world.gd:854-857` — *"compartilhar o corpo com o caminho inteiro e o que faz a borda de fatia sair
do mesmo mesher que o boot usa"*. Essa frase **não existe** na cópia de trabalho nem em
`git show HEAD:src/world/voxel_world.gd`: `grep -c "compartilhar o corpo" src/world/voxel_world.gd` e o
mesmo sobre `git show HEAD:` devolvem **0** cada um, e `grep -rn "compartilhar o corpo" src docs`
devolvia, antes da emenda, **uma** linha só — a da própria página. Hoje o mesmo grep devolve **2**, e as
duas estão nesta folha (a citação acima e o comando que a confere). A citação foi trocada pelo comentário
real de `:867-870`, que diz o mesmo
papel dos dois chamadores com as palavras do código. Número inventado em aspas é o mandato 1 violado em
documento, e ele saiu daqui sem ninguém precisar apontar: a régua de âncoras abriu o caminho e a leitura
do alvo fechou.

---

## 11. Duas regras de escrita que saíram medidas da outra perna, e esta adota

A adjudicação r158 do índice não pedia resposta à perna 29 — pedia adoção de duas regras. Elas entram
aqui como regra de folha, com a medição da própria casa em cima, e não como cortesia.

**Regra 1 — o instrumento decide por NOME DE ARQUIVO, não por conteúdo.** Medido na outra folha, com os
dois braços da mesma varredura: sob o nome antigo, o `grep` de `#NN` colhia **274** ocorrências lidas como
prosa, **40** ids *cunhados*, e a banda 187–205 saía com **0 de 19** livres; sob o nome novo, os mesmos
bytes dão **275** ocorrências como colheita, **0** cunhados e **19 de 19** livres. A causa não é o script,
é a classe que o nome informa: arquivo que arquiva stdout de varredura leva `sweep_indice` no nome, e o
`.py` que confere leva o prefixo `_indice_sweep`. **Adoção aqui:** qualquer varredura de índice que esta
perna correr daqui para frente sai com esses nomes, e nenhuma folha da 29 volta a misturar colheita com
cunho no mesmo caminho. O caso que me toca, medido nesta folha: `grep -ohE '#[0-9]+' docs/planos/29-lamina-de-agua-continua.md docs/evidence/agua-realista-29/readback.md | sort | uniq -c`
devolve **31** ocorrências em **15** números distintos, e a lista se divide pela régua que a outra perna
mediu. **Vinte e três** são **citação** de furo que outra folha cunhou — os doze números 28, 38, 44, 45, 47,
53, 56, 58, 67, 68, 97 e 162, cada instância com verbo de citação ao lado ("pagando o **#67**", "o **#44**
da outra perna"). **Oito** são **colheita**, e as três faces delas são exatamente o que a regra separa: o
`#0` do banner `Using Device #0: AMD Radeon RX 9060 XT` copiado do stdout do Godot (quatro instâncias — a
linha 92 desta folha, duas nesta frase, uma na aritmética de arquivo adiante), o `#3` do link interno
inventado que a emenda abaixo descreve como removido (duas), e o `#87` de `svchost#87` — serviço do Windows
registrado em `origin/main` (duas). **Cunhado por esta folha: zero**, e a banda 187–205 sai com **0**
ocorrências nas duas folhas da 29 — testemunha arquivada em `sweep_indice_29_188-205.txt` (125 refs, 31
árvores de trabalho, nenhum hit). A auto-referência é o aprendizado, não adorno: a versão anterior desta
mesma frase media 27 ocorrências com 21 de citação e 6 de colheita, e os exemplos que a frase usa para dizer
"isto é citação" e "isto é colheita" são tokens dentro da contagem que a própria frase mede. O número
publicado vale para o estado do arquivo na hora do comando, com o comando ao lado, e mais nada: contar um
`#NN` sem ler o verbo que o acompanha é régua que mente, e foi assim que a casa já leu um nome de serviço do
Windows como furo de índice.

**Regra 2 — RESERVAR É CUNHAR.** Escrever "fica de folga o #NN" já tira o número do mundo: a folha
`reproducao-dos-trips-na-regua-de-reacoes.md` entrou **187** uma vez, em prosa deliberada, e o contador da
casa passa a **188**, com a banda livre em **188–205**. A régua de conferência é `git grep` **por refs**
(`git for-each-ref`), não só pelas árvores de trabalho, porque um id pode existir em branch alheia sem
existir na minha. **Adoção aqui:** esta perna não reserva número nenhum e não cunha número novo — o par de
cláusulas que ela fecha nesta rodada (**#67** portador da corrente, **#68** ordem do RNG e mip) é **citação**
do que a 26 e a 23 já registraram, e a varredura acima devolve **0** ocorrências em 187–205 nas duas folhas
da 29. Se a perna vier a abrir furo, cunha no ato, com verbo de cunho, e re-varre contra o contador da hora.

**A ressalva que a r158 trouxe e que vale para as minhas testemunhas:** "cópia literal, sem edição" é
verdadeira para **conteúdo** e falsa para **byte**. E a régua que eu usei para checar isso era o instrumento
quebrado da vez: `grep -c $'\r'` devolve, nesta casca, **150** sobre `artifacts.sha256` e **682** sobre
`readback.md` — os dois iguais ao número de linhas de arquivos que **não têm** um único CR. O motivo é que o
`$'\r'` chega ao `grep` como padrão vazio, que casa com toda linha. A forma que mede é
`tr -cd '\r' | wc -c`, e ela devolve a mesa real desta pasta:
`suite29_corte_a.out` **CR=416 / LF=416** e `suite29_corte_a.log` **CR=444 / LF=444** (CRLF por linha,
porque saem de processo do Windows), `suite29_prect.log` **CR=426 / LF=431** (**misto** — cinco linhas sem
CR na mesma testemunha), `artifacts.sha256` **CR=0 / LF=151** e `sweep_indice_29_188-205.txt`
**CR=0 / LF=39** (o que esta casca escreve é LF). Consequência operacional adotada: toda folha que aqui diz
"cópia literal" quer dizer *conteúdo literal*, e conferência byte a byte entre um stdout do Godot/PowerShell
e um log gravado daqui exige `tr -d '\r'` antes do `diff` — sem isso, os mesmos pares saem com diferença em
cada linha, exatamente o que a outra perna mediu com 180 pares. O `sha256sum -c` do §9.9 não é afetado: ele
compara o hash do conteúdo, não o terminador, e por isso os **151** `: OK` valem com CRLF ou sem ele.

**A lacuna de régua que nenhuma ferramenta desta casa vê:** um `Edit` cujo `old_string` carrega a quebra de
linha final e cujo `new_string` não carrega **colapsa duas linhas em uma**, e nem `check_doc_anchors.py`
nem `verify_plan_cites.py` registram nada — o ponteiro continua em faixa e o rótulo continua existindo. A
contramedida adotada é aritmética de arquivo: `wc -l` antes e depois de cada edição de prosa. Medido nesta
passada: **604** linhas no início da rodada de emendas → **624** depois do §9.9 (**+20**) → **631** depois
do acréscimo no §10 (**+7**) → **679** depois deste bloco (**+48**) → **691** depois de o §9.9 ter o selo
re-feito e o §10 a ressalva de escopo (**+12**, lido por diferença: duas edições daquele lote entraram sem o
`wc -l` do lado de antes, então o elo vale como soma e não como par) → **702** depois de a Regra 1 ter a
contagem re-escrita com a mesa na mão (**+11**) → **708** depois desta emenda (**+6**), e o tamanho re-medido
depois de escrito o número dá **708**: **±0**, que é o que a regra pede — um elo de cadeia que muda o próprio
tamanho se confere re-medicando, não interpolando. A conferência de `sed -n '92p'` segue caindo na linha do
banner `Device #0` — todas as edições desta rodada são abaixo dela, e um `Edit` que comesse uma quebra acima
teria movido o ponteiro que ele mesmo usa como prova. A aritmética pegou um erro meu na hora: a primeira versão
deste parágrafo trazia um link interno inventado (`#3-linha`), a emenda trocou-o pela citação de linha
verificada, e o `wc -l` dos dois lados da correção é **679** — **±0**, ou seja, a edição comeu um ponteiro
falso sem comer nenhuma quebra de linha. Régua que não vê a quebra comida não é régua de integridade de
arquivo, e a casa só descobre o buraco quando alguém reabre o parágrafo — aqui, com a linha de cima
medida, não por adjetivo.


## 12. A bateria serial de nove passos na árvore do puxe

As seções acima desta folha tratam do corte, do gate da água e das sondas individuais. Esta é a mesa
inteira: os **nove** gates da perna corridos **serialmente**, um processo por passo, na janela
**18:32:05 → 18:36:52** de 2026-11-30, cada um com vínculo de revisão antes e depois e testemunha de
janela. O driver está arquivado em [`w29_serie_driver.ps1.txt`](w29_serie_driver.ps1.txt) e o rastro dele
em [`w29_serie_journal.log`](w29_serie_journal.log) — **83** linhas, com BOM na primeira, cada linha no
formato `[hh:mm:ss] ` + corpo. Esse prefixo derrubou duas greps desta passada: `^(VALIDO|RODAPE|SERIE)`
não casa **nada**, porque a âncora de início de linha cai no relógio e não no rótulo.

### 12.1 Os nove passos, com o que o journal imprime de cada um

| passo | alvo | pid do invólucro | início → fim | `decorrido_s` | `exit` | `timeout_s` | `stderr_bytes` | amostras |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `agua` | `--script res://tests/water_world_test.gd` | 46416 | 18:32:05 → 18:32:55 | 49,4 | 0 | 420 | 0 | 11 |
| `suite` | `tests/smoke_test.tscn` | 23112 | 18:32:55 → 18:34:13 | 77,7 | 0 | 420 | 250 | 20 |
| `reacoes` | `--script res://tests/aether_reactions_test.gd` | 8372 | 18:34:13 → 18:35:26 | 72,7 | 0 | 480 | 255 785 | 19 |
| `blocos` | `--script res://tests/block_physics_test.gd` | 38728 | 18:35:26 → 18:35:57 | 30,9 | 0 | 420 | 0 | 8 |
| `bakeoff_A` | `--script res://tests/af_bakeoff.gd -- --arm=A` | 18056 | 18:35:58 → 18:36:12 | 14,9 | 0 | 420 | 0 | 4 |
| `bakeoff_C` | `… -- --arm=C` | 15204 | 18:36:13 → 18:36:28 | 14,9 | 0 | 420 | 0 | 4 |
| `rng` | `--script res://tests/simulation_rng_test.gd` | 41496 | 18:36:28 → 18:36:32 | 4,2 | 0 | 240 | 0 | 1 |
| `journal` | `--script res://tests/tick_journal_test.gd` | 34296 | 18:36:33 → 18:36:42 | 9,1 | 0 | 300 | 0 | 2 |
| `audio` | `--script res://tests/audio_test.gd` | 40784 | 18:36:42 → 18:36:52 | 9,7 | 0 | 300 | 250 | 3 |

Nove `exit=0`, nove `timeout_morto=False`, nove linhas `VALIDO` e o bookend do journal, lido literal:

```
[18:32:05] SERIE w29 comecou (arvore primaria, 13 arquivos sujos = a arvore da perna 29)
MED_RUN fim=18:32:55 decorrido_s=49.4 exit=0 timeout_morto=False
[18:32:55] VALIDO agua: nada dos 13 arquivos medidos mudou durante a corrida (HEAD=3faeb30f649917c5a35a890235f1bae591589a78)
MED_RUN fim=18:36:52 decorrido_s=9.7 exit=0 timeout_morto=False
[18:36:52] VALIDO audio: nada dos 13 arquivos medidos mudou durante a corrida (HEAD=3faeb30f649917c5a35a890235f1bae591589a78)
[18:36:52] SERIE w29 terminou
```

O `decorrido_s` do invólucro é **sempre** maior que o tempo do rodapé: 49,4 contra `48,471 s` na água,
77,7 contra `76,8 s` na suíte, 4,2 contra `3,255 s` no RNG. A diferença é o processo (motor + carga de
scripts) e não trabalho do teste, e por isso o número publicado de cada gate é o do rodapé, não o do
journal. Uma lacuna de instrumento fica registrada aqui, e não é nova: a linha `RODAPE <p>: ` do journal
sai **vazia** nos nove passos — o invólucro imprime o rótulo e não captura o rodapé. Então os rodapés desta
seção vêm do corpo de cada `.log`, relidos arquivo a arquivo, não do journal.

### 12.2 Os nove rodapés, literais, cada um do seu arquivo

```
w29_agua.log      OK censo de checagens 36/36
                  36 checagens 0 falhas 29/29 testes concluidos 48.471 s
w29_suite.log     == 279 checagens  0 falhas  76.8 s de teste ==
w29_reacoes.log   OK censo de testes completos | 77/77
                  OK censo de checagens | 367/367
                  367 checagens 0 falhas 70.726 s
w29_blocos.log    OK censo de checagens 16/16
                  16 checagens 0 falhas 9/9 testes concluidos 29.983 s
w29_bakeoff_A.log OK censo de checagens                         12/12
                  12 checagens 0 falhas 13.997 s
w29_bakeoff_C.log OK censo de checagens                         12/12
                  12 checagens 0 falhas 14.022 s
w29_rng.log       OK censo de checagens | 27/27
                  27 checagens 0 falhas 3.255 s
w29_journal.log   OK contagem completa de checagens 128/128
                  128 checagens 0 falhas 7/7 testes concluidos 8.276 s
w29_audio.log     == testes completos 7/7 ==
                  84 checagens  0 falhas  8.715 s
```

A contagem de erros é a que a regra da casa cobra antes de qualquer lote, porque um `SCRIPT ERROR` dentro
de um passo derruba checagens em silêncio e o "0 falhas" passa a contar menos com o mesmo rótulo:
`grep -c 'SCRIPT ERROR'` sobre os nove arquivos devolve **0** em todos os nove; o mesmo para `grep -c` de
`[FAIL]` e de `SHADER ERROR`. Somando os nove censos — 36 água + 279 suíte + 367 reações + 16 blocos +
12 + 12 bake-off + 27 RNG + 128 journal + 84 áudio — a mesa é **961 checagens, 0 falhas**. O censo do
runner de reações é [`tests/aether_reactions_test.gd:162`](../../../tests/aether_reactions_test.gd#L162)
(`const EXPECTED_CHECKS: int = 367`) e **não subiu com esta perna**: a 29 escreveu as checagens novas no
runner próprio da água. O censo desse gate
[`tests/water_world_test.gd:94`](../../../tests/water_world_test.gd#L94) passou a **36** nesta perna — era
**16** no pouso da 26 — e é o contrato que a bateria atesta.

### 12.3 Vínculo de revisão: dezoito STAMP, nove pares iguais, 26 hashes conferidos

Cada passo tem `w29_stamp_<passo>_{antes,depois}.log` — **17** linhas cada, uma de cabeçalho e **13** de
arquivo, no formato `md5=… bytes=… mtime=… arquivo=`. A conferência é por md5 do bloco normalizado
(`sed '1s/^<BOM>//; s/ FASE=[^ ]* AGORA=.*//'`), e os nove pares fecham IGUAIS:

| passo | hash do bloco (antes = depois) |
| --- | --- |
| `agua` | `18894dd3` |
| `suite` | `1b48c7b5` |
| `reacoes` | `25eea4a4` |
| `blocos` | `a465a97e` |
| `bakeoff_A` | `4db5f9a9` |
| `bakeoff_C` | `6028e931` |
| `rng` | `4bf35048` |
| `journal` | `45a1919a` |
| `audio` | `c6d203b1` |

O cabeçalho do `agua`, literal, é o que ata a bateria a uma árvore:

```
TAG=w29_agua FASE=antes AGORA=2026-11-30 18:32:05
HEAD=3faeb30f649917c5a35a890235f1bae591589a78
src_tree=2adb0fe00982f0c84a5a3cf046bb83dbd4fff312 tests_tree=bfd5044bf77b90a7be4ce7af3931d599c9d252ce
porcelain_src_tests=13
```

Os **13** arquivos medidos, com o md5 e o mtime da corrida:
`src/entities/player.gd` `abe2f21a…` 30 329 B 15:22:09 · `src/main.gd` `c1e737a8…` 66 974 B 16:56:25 ·
`src/rendering/water_fx.gd` `741d3064…` 27 746 B 16:50:13 · `src/world/opaque_surface.gd`
`f208ae00…` 15 742 B 15:42:45 · `src/world/voxel_atlas.gd` `a2cf09a7…` 13 173 B 28/11 19:29:16 ·
`src/world/voxel_world.gd` `a86b0918…` 78 868 B 29/11 14:25:37 · `src/world/water_sim.gd` `4ff045bd…`
61 315 B 16:49:47 · `src/world/water_surface.gd` `5961e1c8…` 39 578 B 16:55:31 · `src/world/world_gen.gd`
`1bc57b7b…` 60 612 B 29/11 01:17:00 · `tests/aether_reactions_test.gd` `3b44f251…` 374 672 B 16:09:51 ·
`tests/af_bakeoff.gd` `b51564c0…` 18 555 B 29/11 14:25:37 · `tests/smoke_test.gd` `164d41bd…` 181 795 B
15:38:45 · `tests/water_world_test.gd` `909d7bb6…` 160 558 B **18:28:13**. O mtime máximo do conjunto é
anterior ao `AGORA` do primeiro STAMP — 18:28:13 < 18:32:05 — que é a segunda metade da prova de que
nenhum passo correu contra código em escrita.

A conferência não parou no par antes/depois. Os mesmos **13** arquivos foram hashados nas **duas** árvores
(primária `C:/Aetherfall` e worktree `C:/Aetherfall/.qoder/worktrees/agua-realista-29`) e comparados por
nome: **`arquivos=13 hashes_testados=26 divergentes=0 faltando=0`**. Cada log desta seção existe na pasta
de evidência **e** em `.tools/`, e `cmp` sete deles — os dois maiores, o journal, um STAMP, um amostrador e
um `.err` — devolve **IGUAL** nos sete.

**O que isso ata, e o que não ata.** O HEAD é `3faeb30f…`, que é a `main` atual; a branch tem **zero
commits** e `porcelain_src_tests=13` (+5 458/−354 em 13 arquivos). Então a bateria não está pineada a um
commit: está pineada a uma **impressão digital de árvore** — `src_tree=2adb0fe0…`, `tests_tree=bfd5044b…` —
que a corrida produz e que nenhum objeto do repositório carrega ainda. O número vale para **esta** árvore.
O pin em clone limpo com `--import` frio (**#59**) não correu e não pode correr contra a branch: sem
commit, não há o que clonar. Fica escrito como débito, não como feito.

### 12.4 Testemunha de janela e amostrador: 72 amostras, zero cegas

Antes de cada passo, `w29_wait_<passo>.log`: nove arquivos, nove linhas `godot_no_projeto=0 pids=` +
`JANELA_LIVRE` — **9/9**. A guarda do **#31** é "um lote de timing não divide a mesa com outro Godot do
projeto", e ela foi cumprida passo a passo, não declarada.

Depois, `w29_carga_<passo>.log`, pelo amostrador já consertado nos pousos da 17 e da 24 (a chave da tabela
de desempenho é `IDProcess`, não `ProcessId`, que era o **#44**; e o `-proj` sem barra à frente não
embranquece mais, que era o **#56**). A aritmética da linha 1 é a pegadinha desta passada: o cabeçalho é
`AMOSTRA t=- proj=C:\Aetherfall`, e contar com `startswith('AMOSTRA t=')` superconta **um** por arquivo. A
forma que mede é casar dígito depois do `t=`:

| passo | amostras reais | `sem-godot` | pid do filho Godot | `cpu` min–max |
| --- | --- | --- | --- | --- |
| `agua` | 11 | 0 | 31388 | 81–103 % |
| `suite` | 20 | 0 | 37052 | 16–104 % |
| `reacoes` | 19 | 0 | 37780 | 15–162 % |
| `blocos` | 8 | 0 | 448 | 96–106 % |
| `bakeoff_A` | 4 | 0 | 46220 | 98–102 % |
| `bakeoff_C` | 4 | 0 | 40612 | 97–102 % |
| `rng` | 1 | 0 | 40436 | 97 % |
| `journal` | 2 | 0 | 25612 | 96–104 % |
| `audio` | 3 | 0 | 45828 | 78–101 % |
| **total** | **72** | **0** | — | — |

**72** amostras, **0** linhas `sem-godot`, e o pid do filho em cada passo casa com o `MED_RUN pid=` do
journal do mesmo passo — **9/9**. Diferente do pouso da 24, onde as testemunhas existiam mas o pid do
projeto não aparecia: aqui cada número de timing tem o processo que o produziu nomeado na janela. Duas
coisas a mesa diz, e as duas ficam publicadas com o número:

- **`QuantumEngine:14228`** — o app de áudio da JBL — aparece em **72 de 72** amostras, entre **91 %** e
  **113 %** de um núcleo. É carga concorrente real, do tipo que o **#31** existe para tornar visível, e ela
  esteve presente em **todas** as nove corridas. Nada foi silenciado e nenhum teto se moveu por causa dela;
  a régua de 25 ms continua a mesma e passou.
- O relógio do amostrador é **UTC** e o do journal é **local**: a primeira amostra do `agua` é
  `t=22:32:05` e o `RUN agua inicio=18:32:05` do journal são o mesmo instante, quatro horas apartados na
  letra. É o **#58**, aberto na perna 24 e aqui **confirmado vivo**, não consertado: nenhum número desta
  seção é vinculado por horário de amostra — só por `pid` e por arquivo.

### 12.5 `stderr_bytes`: a régua que parecia errada e era a codificação

Os `.err` têm cinco bytes (BOM + CRLF) em `agua`, `blocos`, os dois bake-offs, `rng` e `journal`, e 255 /
255 838 / 255 nos três passos que imprimem aviso de vazamento. A coluna do journal dizia `stderr_bytes=0`
para arquivos de cinco bytes, **250** para os de 255 e **255 785** para o de 255 838 — três pares que,
lidos como diferença, pareciam três erros de instrumento. São um só, e é de codificação: o invólucro mede
`.Length` de uma **string** já decodificada
`.tools/med_run.ps1:72` na primária (pasta gitignored, citada como caminho e não como ponteiro: nenhum
clone limpo a tem, e a casa já registra os `../.tools/...` como os únicos `LINK QUEBRADO` tolerados), e o
arquivo guarda **bytes**. A conta fecha
nos nove: `stderr_bytes = caracteres_decodificados − 2`, e os dois que faltam são dois dos três do BOM, que
a decodificação consome. No `w29_reacoes.log` há exatamente **32** caracteres não-ASCII, e o inventário deles
é **16×** `U+2500` (`─`, a régua de cabeçalho do próprio runner), **14×** `U+00E1` e **2×** `U+00E8` — 32
caracteres custando **48** bytes, o que explica a diferença de 51 com os 2 do BOM. O `w29_agua.err` é
`b'\xef\xbb\xbf\r\n'`: cinco bytes, zero caracteres, `stderr_bytes=0` correto.

O conteúdo dos dois `.err` de 255 bytes é um par que **preexiste** à perna e que ela não abre nem fecha:
`w29_suite.log` e `w29_audio.log` terminam com

```
WARNING: 12 ObjectDB instances were leaked at exit
   at: cleanup (core/object/object.cpp:2536)
ERROR: 6 resources still in use at exit
   at: clear (core/io/resource.cpp:822)
```

É o par de vazamento do quit que a casa já registra como débito (pousos da 16, da 24 e da 26), sai nos dois
runners que carregam a cena inteira, e **não** é `SCRIPT ERROR` nem `SHADER ERROR`: o motor encerra com
`exit=0` e o rodapé com `0 falhas`. Nada nesta bateria silenciou o aviso — ele está arquivado nos dois
arquivos `.err` selados no §14.

### 12.6 Os literais que decidem a perna, lidos do arquivo

Gate da água — [`w29_agua.log`](w29_agua.log), 36/36, com o que cada checagem devolve:

```
OK block_changed ouvido por este runner conexoes=3  consumidores_na_arvore=2
OK escoamento_paga_o_orcamento worst_frame_ms=15.89 teto_dreno_ms=21.50 budget=8.00 nivel=9.42 scan=3.12 commit=0.96 janela_hitch=33.30 | escritas_pico=4 teto_escritas=24 passos=7 frames_de_malha=67 chunks_malhados=5 quiet=true
OK orcamento_do_nivelamento worst_writes=12 teto_escritas=24 worst_cols=16 teto_colunas=16 pico=12 chaves_faltando=0 passos=9 frames=81 | quiet=true fila=0 perfil_qtd=416 esperado=416 d_mundo=0 recusas=75 retomas=0 | worst_frame_ms=14.37 teto_dreno_ms=18.07 janela_hitch=33.30
OK perfil_do_canal thalweg=249 colunas_lidas=249 sem_quadro_de_topo=0 cobertas_no_grid=0 | lamina niveis=92 degraus=92/248 maior_salto=0.810 faixa=27.17..53.88 | voxel niveis=28 degraus=27/248 maior_salto=1.000 faixa=26.88..53.88
OK lamina_sem_parede_interna pares_degrau_no_campo=136 4:136 | no_mesh laterais=73 paredes_internas=0 salto_interno=- paredes_na_borda=73 paredes_na_seca=0 alinhadas_tortas=0 | campo molhadas=3584 terra=970 | chunks=64 sem_malha=0 vertices=14628
OK puxe_da_correnteza drag_lido=1.6 | A col=3,56 wy=40 lam=5 |w|=1.0000 passos=20/molhados=20 tempo=1.00 deriva=0.481 piso_de=0.25 teto=0.90 apoio=0 rel_fim=0.219 y_min=37.72 | B plantado=true apoio=20/20 deriva=0.004 tol=0.072 | C col=99,52 lam=12 deriva=0.000 tol=0.05 | leito agua=249 rasas=67 sem_fundo=0 sem_fluxo=0 lago_ok=1525
OK cascata_publica_o_evento cascatas=1 livres=0 evt=1 bons=1 falls=0 transfers=7 passos=4 quiet=true fila=0 retomas=0 recusas=21 andaime pilares=9/9 aberta=36/36 fundo=45 vertida=1 receptor=1 | CASCATA=1 QUEDA_LIVRE=0 AER_LEDGE=48 AER_CEIL=255 cx=10 | primeiro_ruim=nenhum
OK aer_max_sem_fantasma campo=128,128 mundo=128,128 nbytes=16384/16384 max_live=144 max_bytes=144 live=5 nz=5 at=144 pico=144/144 bumps=5 pop=5 pop_pico=5 laterais=4/5 ceil=255 versao=8 evt=1 col=3,95 blocos=3
OK aeration_chega_ao_material cena_ok=true motivo= tex=true mat=true no_material=true identidade=true aer_tex=true aer_ligado=true envios=2 lida=117 pico_enviado=255 tamanho=(128.0, 128.0) quadros=6
OK aer_nao_reenvia_sem_versao chao=true (ligado=true envios=2) envios=2->2 lida=117->117 versao_do_sim=117 quadros=7->10 pico_enviado=255 live=10
```

A linha que responde ao pedido do dono em uma grandeza é a do `perfil_do_canal`: **92 níveis** de lâmina
contra **28** de voxel no mesmo talvegue de 249 colunas, com `maior_salto` de **0,810** contra **1,000**. O
degrau de 1 m é o teto do bloco; a lâmina fica **0,19 m** abaixo dele, que é o "a água parou de ter degrau de
caixa de metrô" em número. A do `puxe_da_correnteza` é a outra metade: `|w|=1,0000` com `deriva=0,481 m` em
20 passos molhados no braço A, `deriva=0,004` no B plantado (tolerância 0,072) e `deriva=0,000` no C de lago
parado (tolerância 0,05) — o corpo é arrastado onde há fluxo e não é onde não há.

Suíte — [`w29_suite.log`](w29_suite.log), 279/0, `diagnostico final:` na **linha 375** (JSON de uma linha
só; a primeira busca por `awk '/diagnostico final:/{f=1}'` caiu no bloco do censo do disco e devolveu o
diagnóstico errado, e a correção foi localizar por `grep -an` antes de ler). As chaves desta perna:

```
water_flow  writes_total=4 refusals=73 transfers=95 spreads=95 worst_cols=14 worst_writes=1 subs_dropped=0
            aer_version=1 alvo_cols=1540 reads=415 events=46 falls=0 source_subs=124 queued=0 retomas=0
water_fx    aer_envios=2 aer_lida=1 aer_pico_enviado=0 us_pico=148 us_por_quadro=23.388 us_total=31621
            quadros=1352 pool=24 teto_particulas=364 salpicos_disparados=1 salpicos_jogador=1
            jogador_col=(100, 52) jogador_plano=26.88 jogador_vy=-12.3999
triangles=219778  worst_sim_ms=17.677  dropped_ticks=0  tick=450  gen_ms=1097.565  mesh_ms=6784.315
edit_mesh count=25 mean_build_us=110972.2 mean_us=272025.44 worst_us=534488 pending=0
```

E os cinco literais que a casa cobra nomeados:

```
[PASS] nenhum tick perdido   perdidos=0  pior passo=14.10 ms
[PASS] cap de 5 passos por frame   passos=5  perdidos=1
[PASS] nenhum tick perdido no teste inteiro   perdidos=0  pior passo=17.68 ms  tick=450
[PASS] espalhamento_nao_estoura_o_passo   perdidos=0  pior passo=17.68 ms (regua 25)  dens=3 componentes=4 separacao=49.7 m  tick=450
[PASS] agua nao muda a malha   base=219696  espelho=219696  sessao=219696
[PASS] bioma_nao_altera_terreno divergentes=0/4 voxels=1048576 full=beee673182fc… rel16=250a1d40d542… top=7225bb3a8d74… hist=1=484 3=6 4=163 5=313 7=58
```

Note-se o par honesto dentro do mesmo arquivo: `triangles=219778` na linha de diagnóstico e `base=219696` na
checagem. Os dois são verdadeiros e medem coisas diferentes — o primeiro é a contagem do mundo da sessão
**com as edições do teste**, o segundo é o triângulo do mundo-espelho do `agua nao muda a malha`, cuja
referência é literal pinado no runner. O `worst_sim_ms` do diagnóstico (`17,677`) é o mesmo do rodapé do
espalhamento (`17,68 ms`), e ambos ficam **7,3 ms** abaixo da régua de 25. A assinatura de relevo
`hist=1=484 3=6 4=163 5=313 7=58` **não** é a da 26 (`1=476 3=6 4=161 5=313 7=68`): a perna 29 mexeu no
relevo por consequência do leito e da lâmina, e os quatro hashes do contrato estão re-derivados no §9.

Reações — [`w29_reacoes.log`](w29_reacoes.log), 367/0, com o budget de BT e o de malha:

```
OK nenhum estouro de subtree no budget | trips_solo=0 trips_matilha=0
CENARIO ESTREITO, NAO GATE P1: passos=17769 sim_step total=5464080 us pico=5469 us; BT last_us soma=157718 pico=321 trips=0
PASSOS DE MATILHA (sessao real, difusao incluida), NAO GATE P1: passos=1341 sim_tick total=4410645 us pico=19264 us; BT last_us soma=76366 pico=150 trips=0
OK orcamento_de_malha_tem_nome_e_origem … MESH_FRAME_BUDGET_US=8000 em_VoxelWorld=true MESH_BUDGET_em_VoxelWorld=false script=voxel_world.gd budget_itens_em_main=2 janela_hitch_us=33300
```

`trips_solo=0 trips_matilha=0` é o que a perícia do **#57** pedia nesta árvore: o pico de BT mais caro da
mesa é **321 µs** contra o guard de **400 µs** de
[`src/ai/behavior/bt_tree.gd:117-137`](../../../src/ai/behavior/bt_tree.gd#L117), com folga de 79 µs. O
`pico=19264 us` da matilha é o **passo de simulação** integral com difusão incluída, não o BT, e o próprio
log escreve `NAO GATE P1` nas duas linhas.

Bake-off — [`w29_bakeoff_A.log`](w29_bakeoff_A.log) e [`w29_bakeoff_C.log`](w29_bakeoff_C.log), 12/0 cada:

```
A  OK corte_nao_cobra_latencia_maior_que_o_pico  composta=11117.86 teto=11313.03 mesh_ms=6577.17
   mean_build_us=87321.0 span_us=179212.4 esper_max_frames=33/64
   OBSERVACAO edits_aceitas=30 remeshes=52 fila_inicial=0 esper_max_frames=33 worst_sim_ms=14.425 dropped_ticks=0 tick=529
C  composta=11106.56 teto=11313.03 mesh_ms=6499.55 mean_build_us=88596.5 span_us=179929.8 esper_max_frames=30/64
   OBSERVACAO … worst_sim_ms=14.590 … tick=534
A=C  OBSERVACAO corpo_sha256=5d23b65ebea293e376d53e0f7b9710173568f36981e541a928aa8640cbe67034
```

Os dois braços devolvem **o mesmo** `corpo_sha256`, igual ao `REF_BODY_SHA` de
[`tests/af_bakeoff.gd:97`](../../../tests/af_bakeoff.gd#L97), e os dois `composta=` ficam **195,17** e **206,47
ms** abaixo do teto de **11 313,03** — 1,7 % e 1,8 % de folga. **A ressalva do #62 vale inteira aqui e é
publicada com o número:** os dois lados desta mesa somam `52·mean_build_us`, enquanto a base que gerou o teto
somava span, então as duas grandezas **não** são comparáveis à base antiga. O que estes dois números
sustentam é que a perna 29 **não** estoura o orçamento que a 24 criou, e não que ficou abaixo do custo da 26
sob a definição antiga. Os pinos de geometria desta árvore são `REF_TRIANGLES := 219696`
([`tests/af_bakeoff.gd:73`](../../../tests/af_bakeoff.gd#L73)) e o SHA acima — a cadeia 220 910 → 219 968 →
**219 696** está no §9.1.

### 12.7 Duas testemunhas que esta seção acrescenta e não esconde

**A repetição do gate existe e é de jitter.** [`w29_gate_a.log`](w29_gate_a.log) é uma décima corrida do
gate da água, às **18:50:21**, com o mesmo veredito (`36 checagens 0 falhas 29/29 48.479 s`). O diff contra
o `w29_agua.log` da bateria tem exatamente **quatro** linhas, todas de tempo: `worst_frame_ms=17.18`,
`frames_de_malha=71`, `rebuild_us=85241`, `us_pico=148`. Ela **não** tem `MED_RUN` nem STAMP — não é corrida
vinculada, é amostra de variabilidade, e é assim que entra. Vale contra a tentação de ler um
`worst_frame_ms=` solto como grandeza da árvore: a mesma árvore devolve 14,37 / 15,89 / 17,18 em três janelas
diferentes.

**A mesa não fecha gate de fase.** A fila P0/P1 (budget HOT agregado, censo multi-semente, bake-off de AF)
continua aberta do mesmo jeito que estava no pouso da 26, e nenhum dos nove passos a toca: o `pico=321 µs` é
de uma mente no cenário estreito, não a soma das cinco. O `GEN_VERSION` é **7** nesta árvore
([`src/world/world_gen.gd:26`](../../../src/world/world_gen.gd#L26)) contra **5** na `main`
(`git show main:src/world/world_gen.gd`), então save velho do mundo atual é recusado com mensagem, e os
pinos de relevo e geometria publicados pela 26 deixam de valer para ela — re-derivados por corrida, como o §9
desta folha mostra. `Channel.COUNT` continua **3** e `FORMAT_VERSION` **1**; o que se move é o estado, não a
projeção.

## 13. A sonda com janela: sete braços, dois lotes, 23 pares medidos

Existe uma coisa que nenhuma corrida desta folha pode dizer, e ela está escrita no dossiê 23 §5.2 desde
que a perna existe: **headless não exercita o `RenderingDevice`**, então o `SHADER ERROR` de um `.gd` que
monta o material em código nunca aparece num log de suíte. A prova de que o shader compila numa GPU real
só vem de processo com janela, e é ela que esta seção arquiva. O que ela **não** prova, e não finge que
prova: orçamento de frame (nenhum dos sete braços colhe `worst_frame_ms`), determinismo, e — §13.7 — o
pixel que a aeração pinta, porque na janela o campo nasceu chato e morreu chato.

Os dois arquivos arquivados são `w29_sonda_serie_a_log.txt` (**88** linhas, CR **0**) e
`w29_sonda_serie_b_log.txt` (**104** linhas, CR **0**), com os drivers das duas mãos —
`w29_sonda_serie_a_driver.ps1.txt` e `w29_sonda_serie_b_driver.ps1.txt` — e os dois blocos de vínculo,
`w29_sonda_serie_a_md5.txt` e `w29_sonda_serie_b_md5.txt`. Os quatro estavam soltos na árvore de trabalho
na passada anterior e entram no selo do §14.

### 13.1 Invocação, instrumento e a caixa

O driver chama, braço por braço, `C:\Aetherfall\.tools\_cap29_arm.ps1 -tag … -vistas … -abla … -seg 420`
(driver A `:71`, driver B `:79`). O wrapper (`:5`, `:8`, `:9`, `:11-12`) sobe
`godot_vulkan.exe` com `-WorkingDirectory "C:\Aetherfall"` e
`--path . --script res://.tools/_s29_view.gd`, e mata o pid em `seg` imprimindo `TIMEOUT_KILLED pid=… seg=… exit 2`.
Disso sai uma consequência que tem de ir escrita, porque é dela que depende o que os números descrevem:

- **a sonda correu na árvore primária, não no worktree.** O instrumento que produziu estas 23 linhas é
  `C:\Aetherfall\.tools\_s29_view.gd` — **714** linhas, md5 `55b521f4`. A cópia do mesmo arquivo dentro do
  worktree tem **640** linhas e md5 `c5d4aa7b`, e **não tem** a vista `cascata` nem `_acha_cascata()`: foi
  acrescentada depois na primária. O log desmente a cópia do worktree sozinho — `B:29` e `B:58` imprimem
  `CASCATA SEM_QUEDA`, linha que só existe no arquivo de **714**.
- **o código de jogo julgado é o da perna 29.** Os **13** caminhos que o driver hashia são lidos de
  `C:\Aetherfall\$f` (driver A `:38`), e conferidos agora, braço a braço, os **13** são byte a byte
  **iguais** entre a primária e o worktree (`abe2f21a` `c1e737a8` `741d3064` `f208ae00` `a2cf09a7`
  `a86b0918` `4ff045bd` `5961e1c8` `1bc57b7b` `3b44f251` `b51564c0` `164d41bd` `909d7bb6`). A sonda mediu a
  perna 29; mediu-a pela janela da primária.
- os quatro argumentos depois de `--` (`_s29_view.gd:175-187`) são `tag`, **`pausa`**, `abla`, `vistas`. O
  `pausa` chega sempre como o literal `0` — o `420` é tempo do wrapper, não um número que a sonda leia.
- a caixa é fixa em todas as **23** linhas: `caixa=900x380@180,300`, `amostras=342000` (**900 × 380**).
  `_foto()` (`:665-667`) dispara atrás de `RenderingServer.frame_post_draw`, duas vezes; a régua é
  `d = |Δr| + |Δg| + |Δb|` por pixel, `ge1` = `d ≥ 1/255`, `ge3` = `d ≥ 3/255`, `fracao_ge3 = ge3 / 342000`,
  `media` = a média `(r,g,b)` do quadro **a**, `dt` = o vão entre os dois quadros.

### 13.2 Os sete braços, com o que cada um imprimiu

| braço | lote:linha de `BRACO` | vistas | `abla` passado | pid | stdout/stderr | recibo `ABLACAO` |
| --- | --- | --- | --- | --- | --- | --- |
| `s29ship` | A:4 | graze, plana, boca, perto, pique, beira, espelho, degrau | `nada` | 46936 | 109 / 2049 | — |
| `s29aer0` | A:37 | espelho, beira, degrau | `aer_base=0;aer_streak=0` | 43940 | 60 / 1276 | A:41, A:42 |
| `s29flow0` | A:57 | espelho, degrau | `flow_scroll=0` | 31224 | 48 / 5 | A:61 |
| `s29some` | A:73 | espelho, degrau | `agua_some` | 38040 | 47 / 5 | **nenhum** |
| `s29casc` | B:17 | cascata, degrau, espelho | `nada` | 38976 | 63 / 1276 | — |
| `s29some2` | B:45 | espelho, degrau, cascata | `agua_some=1` | 44044 | 64 / 1276 | B:49 |
| `s29sombr` | B:74 | espelho, degrau | `sem_sombra=1` | 47952 | 52 / 5 | B:77, B:78 |

Cada um dos sete tem a vigilícia antes (`A:3,36,56,72`, `B:16,44,73`) imprimindo `godot_vivos=0` com a
lista vazia, e o `ARMA … SAIU pid=… exit=` depois — o `exit=` **vazio** é o campo do wrapper, não o código
do programa, e não entra como testemunha de nada. Os números de `stdout`/`stderr` são **contagem de
linhas** de `Get-Content` (driver A `:75-76`, driver B `:76-77`), não bytes: os bytes estão nos arquivos
`_cap29_<tag>_view.out` / `.err` da primária, com nome por tag — `s29ship` tem **183 718** B de `.err` e
`s29flow0` **507** B, mtimes `18:43`–`18:50` —, então nenhum braço pisou a testemunha do outro, que é a
pena que o **#98** cobra.

O que enche o stderr não é defeito: `grep -c 'ERROR'` no `.err` do `s29ship` devolve **0**, e as linhas
são a boot do oráculo nativo em paralelo — `ggml_vulkan: 0 = AMD Radeon RX 9060 XT (AMD proprietary
driver)`, `load_backend: loaded Vulkan backend`, `create_tensor: loading tensor blk…` (**658** + **408** +
**96×N** linhas por nome de tensor). Serve como testemunha de que a **GPU real estava ligada**, que é
justamente o que o headless não tem. As três contagens saem zeradas nos sete braços:
`CONTAGEM … shader_error=0 outro_error=0 script_error=0` (A:6,39,59,75 / B:19,47,76).

Uma diferença de instrumento entre as duas mãos, e ela decide leitura: o filtro de `LINHA` do lote A
(driver A `:83-85`) cola `fracao_ge3`, `DEGRAU k=`, `niveis=`, `raios=`, `fx=…salpicos`, `ABLACAO` e
`frames_ate_pronto`; o do lote B (driver B `:83-85`) troca `DEGRAU k=`/`frames_ate_pronto` por `CASCATA`,
`fx_vivos` e `water_fx=`. Por isso o lote A não tem nenhuma linha `fx_vivos` nem rodapé `water_fx` — é
**lacuna de filtro, não ausência de print**. Onde este documento precisa do estado do FX no instante da
foto, ele usa as linhas do lote B e diz que é do lote B.

### 13.3 Os 23 pares medidos

| braço | vista | ge1 | ge3 | fracao_ge3 | media (quadro a) | dt |
| --- | --- | --- | --- | --- | --- | --- |
| s29ship | graze | 297527 | 232665 | 0,6803 | (0,480254, 0,619296, 0,562724) | 0,606 |
| s29ship | plana | 315087 | 271817 | 0,7948 | (0,617714, 0,726519, 0,647655) | 0,594 |
| s29ship | boca | 147840 | 108984 | 0,3187 | (0,545394, 0,700228, 0,517246) | 0,626 |
| s29ship | perto | 309187 | 256531 | 0,7501 | (0,567331, 0,704986, 0,600938) | 0,589 |
| s29ship | pique | 290568 | 217111 | 0,6348 | (0,558336, 0,737093, 0,576902) | 0,626 |
| s29ship | beira | 274696 | 192769 | 0,5637 | (0,618432, 0,754425, 0,650961) | 0,618 |
| s29ship | espelho | 261871 | 223023 | 0,6521 | (0,458334, 0,636791, 0,575597) | 0,605 |
| s29ship | degrau | 283668 | 198776 | 0,5812 | (0,607881, 0,765190, 0,628732) | 0,600 |
| s29aer0 | beira | 292269 | 226050 | 0,6610 | (0,623217, 0,760219, 0,656158) | 0,595 |
| s29aer0 | espelho | 256004 | 209874 | 0,6137 | (0,466163, 0,640969, 0,581910) | 0,607 |
| s29aer0 | degrau | 293280 | 223561 | 0,6537 | (0,607630, 0,765960, 0,629512) | 0,631 |
| s29flow0 | espelho | 273291 | 254707 | 0,7448 | (0,536286, 0,679341, 0,649430) | 0,606 |
| s29flow0 | degrau | 301039 | 229373 | 0,6707 | (0,606746, 0,765212, 0,627877) | 0,588 |
| s29some | espelho | 260148 | 209158 | 0,6116 | (0,464635, 0,638512, 0,582342) | 0,606 |
| s29some | degrau | 298511 | 233639 | 0,6832 | (0,609297, 0,765963, 0,628841) | 0,606 |
| s29casc | espelho | 264411 | 221734 | 0,6483 | (0,464160, 0,638065, 0,582336) | 0,607 |
| s29casc | degrau | 299659 | 233421 | 0,6825 | (0,608806, 0,765754, 0,628632) | 0,600 |
| s29casc | cascata | 300026 | 240120 | 0,7021 | (0,611840, 0,766322, 0,640173) | **2,599** |
| s29some2 | espelho | 44321 | 40872 | 0,1195 | (0,454131, 0,623204, 0,447379) | 0,607 |
| s29some2 | degrau | **0** | **0** | **0,0000** | (0,455460, 0,696026, 0,387367) | 0,606 |
| s29some2 | cascata | **0** | **0** | **0,0000** | (0,471956, 0,711428, 0,403547) | 0,621 |
| s29sombr | espelho | 254140 | 200667 | 0,5867 | (0,466806, 0,642737, 0,588044) | 0,612 |
| s29sombr | degrau | 298306 | 230417 | 0,6737 | (0,608688, 0,766603, 0,630880) | 0,606 |

Vinte e três pares, `dt` entre **0,588** e **0,631** em **22** deles, com a exceção de §13.9. O par
`s29ship·boca` (**0,3187**) é o enquadro com mais céu e menos espelho d'água, e o `s29ship·plana`
(**0,7948**) o de lâmina mais larga — a régua acompanha o que a vista mostra, que é o mínimo que se pode
exigir dela antes de usá-la para comparar braços.

### 13.4 O braço inerte, os cinco recibos, e a regra que ele paga

`_abla()` (`_s29_view.gd:132`) faz `if not "=" in par: continue` no `:140-141`. O `abla` de `s29some`
era `agua_some` — **sem `=`** — então o par foi descartado antes de tocar no material, e o braço passou
como se tivesse cortado. É o `s29some` do lote A, arquivado **como testemunha do erro**, e o driver B o
nomeia no próprio cabeçalho (`:5-9`): "o braço `s29some` passou `agua_some` sem `=` … Instrumento mudo que
parece guarda — a mesma classe do **#98** e do **#44**". Os números confirmam a acusação: a fração do
`s29some` (`0,6116` espelho / `0,6832` degrau) não cai para perto de zero nem se move para fora da banda
de ruído de §13.8, e o `media` dele bate no do braço-base em `b−r` com **+0,0004** (espelho) e
**−0,0013** (degrau). Um corte que não aconteceu não tem como aparecer.

O que separa braço que cortou de braço que sonhou que cortou é **recibo impresso**, e é ele que a casa
cobra: `:172` imprime `ABLACAO %s=%s` para uniform float e `:161` imprime `ABLACAO %s aplicada ao shader`
para troca estrutural. Cinco recibos existem nos dois lotes — `A:41 aer_base=0`, `A:42 aer_streak=0`,
`A:61 flow_scroll=0`, `B:49 agua_some aplicada ao shader`, `B:77-78 render_mode agora: render_mode
blend_mix, cull_disabled, specular_schlick_ggx, shadows_disabled;` + `sem_sombra aplicada ao shader` — e
**nenhum** no `s29some`. Braço sem recibo não entra em conclusão nenhuma nesta seção.

### 13.5 O corte estrutural devolve zero exato, e isso calibra a régua

`s29some2` com `agua_some=1` (recibo `B:49`) é o nada-da-água-desenhada, e ele deu:

- **degrau**: `ge1=0 ge3=0 fracao=0,0000` (`B:56`) — **342 000** pixels idênticos entre os dois quadros;
- **cascata**: `ge1=0 ge3=0 fracao=0,0000` (`B:68`) — idem;
- **espelho**: `ge1=44321 ge3=40872 fracao=0,1195` (`B:52`), e na mesma vista a linha por quadro do
  mesmo braço diz `fx_vivos=(s0/a2/b0)` (`B:53`).

Duas coisas isso fecha. (1) **O chão do instrumento é zero**, não "um resto de ruído de compressão": sem
a superfície de água, a pedra sob duas vistas não muda **um** pixel em 0,6 s. Toda fração não-nula das
outras **21** linhas é movimento real, não a régua vazando. (2) O resíduo de 0,1195 do espelho tem causa
nomeada e não é a água: os **2** anéis vivos do nó de FX (`a2`), que moram em
[../../../src/rendering/water_fx.gd](../../../src/rendering/water_fx.gd) e não no material cortado por
`agua_some`. O rodapé do mesmo braço diz `anis: 0` (`B:71`) — as duas frases são verdadeiras porque o
rodapé é colhido **depois** de todas as vistas e a vida do emissor é de segundos; o cabeçalho do driver B
(`:10-13`) já tinha lido isso na primeira mão e é por isso que a linha por vista existe.

### 13.6 A cor vem da composição da água, não da sombra que ela lança

A pergunta do par de braços estruturais era: "a pedra está azul porque a água a pinta, ou porque a água
lança sombra nela?". A grandeza que separa as duas é `b − r` do quadro `a` — azul acima de vermelho é o
tico da paleta da água; sombra pura escurece os três canais e não move a diferença.

| vista | base (`s29casc`) | sem água (`s29some2`) | Δ por tirar a água | sem sombra (`s29sombr`) | Δ por tirar a sombra |
| --- | --- | --- | --- | --- | --- |
| degrau | +0,0198 | **−0,0681** | **−0,0879** | +0,0222 | +0,0024 |
| espelho | +0,1182 | **−0,0068** | **−0,1249** | +0,1212 | +0,0031 |

Tirar a água do quadro move `b − r` em **−0,0879** e **−0,1249** — e cruza o zero nas duas vistas, ou
seja, sem a superfície a pedra volta a ser **vermelho acima de azul**, como o verde-terra do mundo é.
Tirar só a sombra move **+0,0024** e **+0,0031**, do tamanho da dispersão do instrumento (§13.8, banda de
**0,10**; a diferença entre os dois braços-base do mesmo `abla=nada` na mesma vista é **0,0010** em
degrau). Conclusão com número: **o tico é composição do material, não projeção de sombra**, e a paleta de
rio é o lugar onde ele se conserta. O braço `s29sombr` tem o recibo estrutural (`B:77-78`), então a
ausência de efeito é medida, não omissão.

### 13.7 Na janela o rio estava assentado — as três leituras de `aer_lida`

`aer_lida` **não conta leituras**. É a última versão que o `WaterFx` empurrou para o material
([../../../src/rendering/water_fx.gd:150](../../../src/rendering/water_fx.gd#L150), gravada em
[`:412](../../../src/rendering/water_fx.gd#L412) logo depois da reconstrução, com `aer_envios` somando em
[`:413](../../../src/rendering/water_fx.gd#L413) e o retorno antecipado em
[`:394](../../../src/rendering/water_fx.gd#L394) quando a versão do
[../../../src/world/water_sim.gd](../../../src/world/water_sim.gd) não se moveu — que começa em **0**
[`:205`](../../../src/world/water_sim.gd#L205) e sobe em [`:901`](../../../src/world/water_sim.gd#L901) e
[`:925`](../../../src/world/water_sim.gd#L925) por evento). As três mesas:

| mesa | `aer_envios` | `aer_lida` | `aer_pico_enviado` | quedas | fonte |
| --- | --- | --- | --- | --- | --- |
| sonda com janela (lote B) | **1** | **0** | **0** | **0** | `B:42`, `B:71`, `B:88` (três rodapés) |
| gate da água | **2** | **117** | **255** | — | `w29_agua.log:47` (`aeration_chega_ao_material`) |
| suíte | **2** | **1** | — | — | `w29_suite.log:375` (`water_flow.aer_version:1`, `writes_total:4`, `refusals:73`) |

**255** é o `AER_CEIL` ([`water_sim.gd:143`](../../../src/world/water_sim.gd#L143)): no gate o campo
satura e o material recebe a versão **117**; na janela o campo nunca bumpou, o FX subiu uma vez a versão
**0** e nunca mais. O `B:29` e `B:58` dizem a mesma coisa por outro caminho —
`CASCATA SEM_QUEDA quedas=0 col=(-9,-9) sem_plano=0 sem_vaga=0 -> degrau`: a vista nova caiu no degrau
porque o escoamento não registrou **nenhuma** queda na sessão. Consequência honesta, e ela limita o que o
§13 afirma: **a sonda não exercitou o pixel da aeração.** Ela exerceu compilação com GPU real, o
movimento da ondulação e a composição da cor. E é por isso que o braço `s29aer0` — os dois uniforms de
aeração em **0**, com os dois recibos no log (`A:41`, `A:42`) — não sai da banda de ruído (degrau
**0,6537** contra **0,5812** do base; espelho **0,6137** contra **0,6521**): com `pico_enviado=0` não
havia sinal para remover. Ler esse braço como "a aeração não pesa no quadro" seria mentira de
instrumento, e é exatamente a leitura que o §13.8 impede.

### 13.8 #188 — a régua de fração não é repetível entre processos na banda onde mora o efeito

**As sete linhas `vista=degrau` dos dois lotes imprimem o enquadro idêntico** — `raios=` com as
**20** amostras `A`, `niveis=2 degraus=8/162 maior_salto=1.00 secas=0` em **7 de 7** (contado por
`sort | uniq -c`) — e mesmo assim as seis frações com água desenhada vão de **0,5812** (`s29ship`) a
**0,6832** (`s29some`), uma banda de **0,1020**. No espelho a banda é **0,5867 → 0,7448**, de **0,1581**,
e aí o enquadro também não é idêntico: `raios=`, `agua=15(15 sol/0 sombra)`, `pedra_sol=2`,
`pedra_sombra=3` e `lamina_media=4,19` batem em **7 de 7**, mas `degraus=0/158 secas=1` só no `s29ship`
contra `degraus=0/153 secas=3` nos outros seis. Ou seja: **mesma cena, mesma coluna, mesma fórmula, 0,10
de diferença de processo para processo.** O motivo é a grandeza medida, não um defeito do enquadro:
`fracao_ge3` conta mudança ao longo de ~0,6 s de `TIME`, e em que fase do ciclo das ondas caem os dois
quadros depende do caminho de boot daquele processo (`_pausa=0`, e o `_s29_view.gd` não ancora `TIME`).

Isso é um furo de instrumento com consequência de leitura, e o índice foi varrido **antes** de cunhar,
com as duas varreduras que a casa hoje exige — porque as duas devolvem máximos diferentes: pelo **verbo**,
`git grep -oE 'furo #[0-9]+'` em **125** refs (`refs/heads` + `refs/remotes`) tem o maior cunhado em
**#147**; pelas **árvores**, `grep -rE '#1[0-9]{2}' --include='*.md'` nas **31** do `git worktree list`
(a primária, **27** sob `.qoder/worktrees`, `.tools/_base_wt` e duas em `C:/tmp`) tem **#187** como o
maior, e ele mora em prosa de uma folha **não rastreada** da perna do HOT, cuja testemunha renomeada é
`reproducao-dos-trips-na-regua-de-reacoes.md`. Antes deste cunho, o **#188** com cerquilha não aparecia
em **nenhuma** das duas varreduras; naquela outra folha o numeral **188** existe em **3** linhas
(553, 554, 555), e nas três como início da **banda livre** que
a perna declara (**188**–**205**), nunca como furo aberto. Este lote cunha
**#188**, então a banda livre daquela perna passa a **189**–**205** — e a razão de varrer pelo numeral *e*
pelo verbo está aqui: o numeral acha o número escrito sem o substantivo, o verbo separa banda declarada de
furo aberto. Re-corrida hoje, a varredura das árvores devolve **#188** como o maior e **6** linhas dele,
todas desta folha — o cunho contando a si mesmo, a mesma forma que a régua de citações descreve para si.
Ele entra, com dono nesta perna e a seguinte cláusula: **nenhum efeito de
uniform único pode ser aceito ou rejeitado pela `fracao_ge3` quando |Δ| cai dentro da banda da mesma
vista**; o que decide é o corte estrutural (§13.5, zero exato) ou uma grandeza por canal (§13.6, `b − r`).
O **#188** não abre trabalho novo — fecha a porta de uma conclusão que este lote quase publicou.

### 13.9 `dt=2,599`: uma linha das 23 não é comparável às outras 22

`B:39` — `s29casc · cascata … fracao_ge3=0,7021 … dt=2,599`. As outras 22 linhas têm `dt` entre **0,588**
e **0,631**. Um par fotografado numa janela de **2,6 s** viu ~4,3× o tempo de oscilação do resto da
tabela, então **0,7021** não se compara a nada dela, nem à linha do degrau do mesmo braço (**0,6825**).
A linha fica arquivada pelo que ela prova — a vista `cascata` rodou, o enquadro foi decidido pelo evento
do escoamento com testemunha de ausência (`B:30`-`B:38`: `k=229/250 c=(60,36)`, `olho_coluna=(58,35)`,
`plano_real=32.00`, `olho_acima_do_plano=2.00`, `submerso=nao`, `fluxo=(0,71,0,71)`, o perfil por coluna
e a régua `CORTE`) — e sai excluída de toda comparação de fração. Que a vista e o degrau dividissem o
mesmo `k=229/250 c=(60,36)` sem dividir o enquadro está na própria estrutura do instrumento: a linha da
tabela de vistas é `["cascata", -2.0, 2.0, 5, true]`, e os dois deslocamentos por vista é que fazem
`olho=(58.50, 34.00, 35.50) dir=(0.51,0.86)` aqui contra `(58.50, 34.40, 35.50) dir=(0.60,0.80)` no
degrau (`B:30` contra `A:30`).

### 13.10 Vínculo de revisão, o par `antes`/`depois`, e o que ficou fora do selo

O lote A imprime `MD5 antes: 13 arquivos` (`A:1`) e `MD5 depois: 13 arquivos` (`A:87`) apontando os dois
para o **mesmo** arquivo (`driver A:10`, `$md5file = _cap29_serie29_md5.txt`) e escreve com `Set-Content`
(`driver A:43`) — o `depois` **sobrescreveu** o `antes`. O arquivo arquivado
`w29_sonda_serie_a_md5.txt` tem **13** linhas e nenhum rótulo, i.e. só a metade de depois. O lote B conserta
isso no próprio desenho: nome de arquivo distinto (`driver B:16`), `Add-Content` com `--- antes ---` /
`--- depois ---` (`:45-46`), e `w29_sonda_serie_b_md5.txt` traz os **26** blocos com os **13** hashes
**idênticos** entre eles, mtimes inclusive. Recalculado agora contra os arquivos vivos:
B(antes) == B(depois) em **13/13** e A(arquivado) == B(antes) em **13/13** — as janelas de **18:43:21–18:44:24**
e **18:49:42–18:50:26** julgam a mesma árvore. A prova de que as duas metades não diferiam por escape de
CR foi feita com `tr -d '\r'` (os arquivos têm CR **13** no A e **28** no B; `grep -c $'\r'` é mudo nesta casca).

Duas ausências ficam escritas, não cobertas:

1. **não há SHA.** `git -C .qoder/worktrees/agua-realista-29 rev-parse HEAD` = `3faeb30` — a ponta da
   `fix/agua-fluido-realista-29` ainda é o pouso da 26 na `main` — e `git status --porcelain -- src tests`
   devolve os **13** arquivos como `M` nas **duas** árvores. O vínculo da sonda é md5 + mtime, e o pin em
   clone limpo (tarefa em aberto) só pode existir depois de um commit, que é palavra do dono. O
   instrumento em si — `.tools/_s29_view.gd` (md5 `55b521f4`, **714** linhas) e os dois drivers — **não**
   está entre os 13 caminhos hashiados: quem julga é a testemunha, e a testemunha não se auto-hashiou.
2. **as fotos.** Dos **46** PNGs (`23` pares) que as 23 linhas geraram, **8** foram copiados para esta
   pasta — `_s29_view_s29casc_{cascata,degrau}_{a,b}.png` e `_s29_view_s29some2_{cascata,degrau}_{a,b}.png`,
   os quatro pares do chão-zero e da vista nova — e **38** ficaram só em `C:\Aetherfall\.tools\`
   (gitignored, **200** arquivos `_s29_view_*.png` ali hoje, 35 MB o conjunto destes 46). Entre eles o par
   que sustenta o §13.5 por fora: o `espelho` do `s29some2`, que é a foto do resíduo de **0,1195**. Os
   **36** PNGs já selados nesta pasta são de lotes anteriores (`janela_frio`/`janela_controle`, **14**
   cada, e os quatro pares `cabeca`/`corte`/`precut`/`rim` de `degrau`), nenhum destes 46.

### 13.11 O que esta seção paga e o que deixa em aberto

Paga, com a linha do log em cima da mesa: **o shader compila com a GPU real ligada** — `SHADER ERROR`
**0** em sete processos, `outro_error` **0**, `script_error` **0**, e o stderr nomeando a placa; **a água
se move na janela** — **22** dos **23** pares com `fracao_ge3 > 0` e `dt ≈ 0,6 s`; **o corte estrutural zera
a régua**, então o zero é medida e não sorteio; **a cor é composição, não sombra** (§13.6); a cláusula
"água que entra onde deve" ganha testemunha de vista (`plano_real=32.00`, `submerso=nao`, `olho` a **2,00**
m do plano) onde o headless só via contadores.

Deixa, e deixa com dono: a aeração nunca foi vista em janela (§13.7 — o braço `aer0` é mudo porque o
campo estava chato, e o par com o escoamento andando na janela ainda não existe); **#188** fica aberto como
régua, com a cláusula de uso escrita acima; **38** dos 46 PNGs continuam fora do selo; o lote A não tem
metade `antes` do vínculo; a sonda correu na primária com um instrumento que **não** está no worktree nem
no hash. E nada aqui fecha gate de fase (mandato 4).

## 14. O selo re-cortado: de 223 para 235

Doze arquivos entraram nesta pasta desde o último corte do manifesto e nenhum deles estava selado,
conferido por `comm` entre a listagem do disco (`ls -1A`, menos o próprio manifesto) e os **223** nomes do
`artifacts.sha256`:

- quatro testemunhas de texto da sonda: `w29_sonda_serie_a_log.txt`, `w29_sonda_serie_a_md5.txt`,
  `w29_sonda_serie_b_log.txt`, `w29_sonda_serie_b_md5.txt` — os dois logs e os dois blocos de vínculo de
  revisão do §13.10, com o par do lote A declarado incompleto na própria folha;
- oito PNGs: `_s29_view_s29casc_{cascata,degrau}_{a,b}.png` e `_s29_view_s29some2_{cascata,degrau}_{a,b}.png`
  — os dois pares do chão-zero (`fracao_ge3=0,0000`) e o par da vista `cascata`.

A pasta leva `.gdignore` desde a abertura e ele **está** selado na linha **1** do manifesto, que é o
motivo de o corte ser com `ls -1A` e não com `ls -1` (**#162**): o sidecar de importação não é devido em
pasta ignorada, e o dotfile faz parte da prova. O re-corte é feito **por último**, depois de qualquer
linha escrita nesta folha, de fora da pasta, excluindo o manifesto dele mesmo:

```sh
cd "C:/Aetherfall/.qoder/worktrees/agua-realista-29/docs/evidence" && \
  ls -1A agua-realista-29 | grep -v -x 'artifacts.sha256' | \
  (cd agua-realista-29 && xargs -n1 sha256sum -b) > agua-realista-29/artifacts.sha256 && \
  (cd agua-realista-29 && sha256sum -c artifacts.sha256 | grep -c ': OK$')
```

Formato preservado (`<64-hex> *<nome>`, binário, LF), `readback.md` entra selado com o texto final, e a
conferência deve devolver **235** linhas `OK` e **0** `FAILED` — inclusive a si mesma, já que o manifesto
não lista a si próprio mas está listado quando o próximo corte rodar. Se um dos dois números discordar do
que está escrito acima, a discordância manda no texto e a folha é corrigida com o número medido.

O corte rodou, por esta ordem: a folha escrita, depois o selo. Medido na árvore de agora — a pasta tem
**236** arquivos regulares e **0** diretórios, o manifesto ficou com **235** linhas, `sha256sum -c` devolveu
**235** `: OK` e **0** `: FAILED`, CR no manifesto **0** e **0** linhas fora do formato `<64-hex> *<nome>`.
Os **doze** nomes novos conferidos um a um no arquivo selado: os quatro `w29_sonda_serie_{a,b}_{log,md5}.txt`
e os oito `_s29_view_{s29casc,s29some2}_{cascata,degrau}_{a,b}.png`. Os dois `w29_sonda_serie_{a,b}_driver.ps1.txt`
já estavam selados no corte de **223** — quem entrou foi o par `{log,md5}` de cada lote, não o par
`{driver,log}` — e a linha **1** continua sendo o `.gdignore` (`9b72880863bf…`), o que é a prova de que o
corte foi feito com `ls -1A`. Os dois números previstos acima são os medidos, então a cláusula de discórdia
não teve do que mexer nesta folha. A ordem tem testemunha: re-correr a folha depois do selo e conferir sem
re-cortar devolve **1** `: FAILED` — `readback.md` — e nada mais; é o número que manda selar por último.

A régua de âncoras corrida sobre esta folha — `python tools/check_doc_anchors.py
docs/evidence/agua-realista-29/readback.md`, o caminho explícito porque o corpus padrão poda `evidence/`
(`tools/check_doc_anchors.py`, `doc_files`) — devolveu **31** ponteiros, **28** links relativos e
**1** caso. O caso não era desta seção: a §9 citava a folha da outra perna na forma `caminho:NNN`, que a
régua resolve contra o disco de quem corre, e o arquivo mora só na árvore daquela perna. Reescrito em
prosa com a linha nomeada e a árvore declarada, o mesmo comando devolve **30 / 28 / 0 casos** — os
**28** links relativos são os `../../../` desta pasta chegando a `src/`, todos resolvendo. É o **#28** na
face inversa: um número de *outra* árvore escrito como ponteiro vivo não é cobertura a mais, é caso
fabricado. Que o corpus padrão não veja esta pasta é lido no instrumento: `doc_files` poda o diretório
`evidence` em `tools/check_doc_anchors.py:89`, e por isso a folha é conferida com o caminho explícito.

## Re-corte do selo depois das duas baterias do pouso (2026-12-01)

A cláusula da seção anterior — "se um dos números discordar do que está escrito acima, a discordância manda
no texto" — teve do que mexer aqui, e é esta folha quem obedece a si mesma. O corte de **236** arquivos e
**235** linhas descreve o estado em que a perna fechou a ponta `3465d40`, e continua verdadeiro *daquela*
árvore; depois do `merge --no-ff` que trouxe o pouso para a `main`, a pasta ganhou as duas baterias do
pouso e as três réguas, e o número mudou duas vezes.

Medido na árvore de agora, com o mesmo procedimento (corte fora da pasta, `mv` por último, `ls -1A` menos o
próprio manifesto): a pasta tem **321** entradas e **0** diretórios, o manifesto ficou com **320** linhas,
`sha256sum -c` devolve **320** `: OK` e **0** `: FAILED`, CR no manifesto **0**, linhas fora do formato
`<64-hex> *<nome>` **0**, auto-referência **0**, e o vão entre o corte e o arquivo é **0** por contagem
(**321 − 1 = 320**) e por `comm -3`. A linha **1** continua sendo o `.gdignore` (`9b72880863bf…`), que é a
prova de que o corte voltou a ser feito com `-A` e não com `ls -1`.

Os **85** nomes novos, pelos dois prefixos que a casa usa para não pisar testemunha (o **#97**, que a folha
da fila nomeia na linha desta perna): **59** `p29_*` e **26** `pin29m_*` — o clone limpo do merge, com
`_carga` e `_runner` por braço, o `import`, o par do journal e as duas re-corridas do trips. Os **59** da
árvore mergida somam exatamente, por nome: **9** pares `.log`/`.err` dos nove gates = **18**, mais **18**
`_carga`/`_meta`, mais **18** STAMP `antes`/`depois`, mais `p29_serie_journal.log` = **55**, e os **quatro**
`p29_regua_{anchors,cites,ids}.log` + `p29_regua_cites_TRACEBACK.log` desta fecham os **59**. O quinto
arquivo não é sobra de contagem: a régua de citações **quebrou** na primeira corrida (`ValueError` em
`tools/verify_plan_cites.py:38`, com a pilha inteira no `_TRACEBACK.log`) e foi o que fez o `p29_regua_cites.log`
que ela mesma deveria escrever ficar com a pilha em vez do veredito. O conserto é do instrumento, não do
corpus, e o log por baixo dele é do **endurecido**.
A comparação
dos dois cortes, nome a nome — o corte anterior recuperado do commit **`3465d40`** com
`git show 3465d40:docs/evidence/agua-realista-29/artifacts.sha256`, **235** linhas — devolve
**0** nomes perdidos, **85** novos e **1** hash mudado: `readback.md`, que é esta seção escrita depois do
corte velho. Os **235** nomes continuam todos presentes e **234** deles com o mesmo hash. Então a frase
honesta é **234 de 235 intocados**, e o `0` do `: FAILED` é propriedade do corte
**final**, não do acréscimo: selar antes de escrever a folha devolve exatamente **1** `: FAILED` com o nome
dela, que foi o que aconteceu entre os dois cortes aqui descritos.

Uma linha desta pasta e da folha da fila carregavam o mesmo rodapé no lugar errado, e a correção é dela
mesma: a bateria da árvore mergida deu, nas reações, `367 checagens 0 falhas 71.442 s` — lido no rodapé de
`p29_reacoes.log` — e a célula da perna 29 em `docs/planos/README.md` publicava **70,449 s**, que é o
rodapé da perna **26**, arquivo `merge26_reacoes_m26_runner.log`, linha 679 desta mesma árvore de docs. Os
dois números são de corridas diferentes da mesma grandeza, e nenhum instrumento da casa vê isso: **70,449**
não é ponteiro de arquivo, é tempo de rodapé transportado. É o **#28** na face que a régua não alcança, e o
registro fica aqui porque é desta pasta a testemunha que o desmente.

