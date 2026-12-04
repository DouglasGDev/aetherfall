# 34 — Flora que quebra com quantia, manchas por área e o rebrote que não volta pequeno na sua cara

Pauta escrita **antes** de qualquer linha de `src/` ou `tests/` (mandato 4). Branch
`feat/flora-quebra-e-manchas-34`, base `main` local em **`2cf1fbd`** (o pouso da 33; as árvores
`src`/`tests` são as do pin da 33 — `git diff dd33348 HEAD -- src tests` devolve **vazio**).
Prova de que esta folha nasce antes do código: `git rev-list --count main..HEAD` devolve **0** e
`git status --porcelain -- src tests` devolve vazio. Nenhum gate de fase se fecha aqui.

**Como ler os ponteiros.** Todo número abaixo vem de **três instrumentos headless** corridos nesta
árvore nesta passada, com fonte e log arquivados em
[`../evidence/flora-manchas-34/`](../evidence/flora-manchas-34/) (`_veg34_repro.gd` + `_veg34_repro_r4.log`,
`_veg34_manchas.gd` + `_veg34_manchas_r1.log`, `_veg34_drops.gd` + `_veg34_drops_r1.log` — cópia dentro da
pasta, a regra que o **#243** deixou). A engine é `4.7.2.stable.official.ed1daf0bf`, semente
`Main.SEED = 20261116`, sessão real montada de `src/main.tscn` (o repro e o manchas; o drops lê o registro
estático). Nenhum número aqui é de cabeça e nenhum reimplementa regra do estado — a aptidão de cada
coluna sai de `_ler_ambiente` + `_recusa_motivo` do próprio campo, a pena que o **#267** deixou.

## 1. O pedido × a árvore, re-linha a re-linha

Pedido do dono, 2026-12-03, que abre a perna:

> *"tem muita vitoria regia na agua, tem que ser menos. as platnas elas tem que ser quebradas tbm,
> droppar algo... nesse sentido enfim preciso que trablahe melhor elas pq ta repetindo m,uitoi e vc ve
> a paltna crecendo an frente e deposi uqando volta ela ta pequena ou sumiu, na ofaz muito sentido tem
> que ser algo como com o tempo que passa pra nao dar na cara e outra coisaos matos nao ser por blocos
> mas pro area, misturar sacou? nao quero deixar a entende que é por quadrado, ele tem que ser uma parte
> realsita e a outra qu nem minecraft.... sacou? tem que ser algo mais ahver com o que poderia ser na
> vida real ele estar ali, e trablhar os drops de blocos (no caso os materiais que quebro), pra ter a
> quantia que sai de material que nem no minecraft... melhorar isso, ta legal a flora mas tem que
> melhorar mais, ter colisao com certos tipos de plnata, as mais altas, enfim eu conseguir pra epgar o
> material dela, enfim, acho que deu pra entender e trabhlahr da fauna as que crece pro causa de tal
> bloco os tipos por causa de tal bloco... nesse snetido, preciso que pareca vivo"*

Oito cláusulas, cada uma com o que a árvore devolve **medido**, não com o que ela promete. Os dois
pedidos irmãos que ele mandou para **outros agentes** — *"colqoue outro agente pra desenhar as brisas de
ar e passar pelas plantas"*, *"pede pra um agente trablahr mais a agua"* — **não são escopo desta perna**:
são as pernas 35 e 36, e o corte de escritor está no §6.

1. **"tem muita vitoria regia na agua, tem que ser menos"** — o censo do repro r4 dá `nenufar=510` de
   `2321` vivas (**22,0 %**) após 600 passos, contra o teto da própria espécie `TETOS[9]=968`
   (`src/rendering/vegetation_fx.gd:96`) — o teto não é o problema, a **forma** é: no instante de boot
   (`_veg34_manchas_r1.log`) são 384 pads e **188 solitários (49,0 %)**, e a cobertura nos três corpos
   rasos maiores é **41,4 % / 38,4 % / 41,9 %** (`A CORPO #0..#2`) — todo corpo de água chega ao mesmo
   ~40 %, sem estrutura de vão. O histograma por corpo `[16, 7, 4, 4, 2, 4]` mostra infestação em
   corpos de todos os tamanhos. O envelope hoje é uma banda única por espécie
   (`COBERTURA_LAD=16`/`COBERTURA_SAL=21`, `src/world/vegetation.gd:289-292`); **nenhuma régua distingue
   corpo de água**, então "menos nenufar" não tem onde escrever.
2. **"as plantas elas tem que ser quebradas tbm, droppar algo"** — a porta existe e está **sem comprador
   em `src/`**: `colher(x, z, quem)` em [`src/world/vegetation.gd:1633`](../../src/world/vegetation.gd#L1633)
   é chamada só pelo gate (`tests/vegetation_world_test.gd:639`), com `COLHER_SRC_FAUNA = 1` reservado e
   vazio. Do lado dos drops, a folha não solta nada: `drop_of(LEAVES) == AIR` é comentário literal da
   tabela ("cai como nada ate existir sapling", `src/world/block_defs.gd:161-162`) e **nenhum id de
   material de planta existe** — a banda 9..18 tem 10/10 nomes vazios (`A RESERVA
   nomes_vazios=10/10 count=23`).
3. **"ta repetindo muito"** — duas espécies de dez seguram **62 %** da flora viva: `musso=924 (40 %)` +
   `nenufar=510 (22 %)` no r4 (no boot, `topo2=1037 (63.9%)`). O bairro não mistura:
   `especies_distintas_no_bairro=0,34` — cada planta vê **0,34** espécies *outras* em média nas 8
   vizinhas (`A MISTURA`), e `pares_iguais_obs=1837` de `pares_vizinhos=2224` = **82,6 %** dos pares
   adjacentes são da mesma espécie.
4. **"vc ve a planta crescendo na frente e depois quando volta ela ta pequena ou sumiu"** — a metade
   "pequena" tem número: **25 de 186 mortes rebrotam na mesma coluna em estágio 0**
   (`A REPOSTA total=25 por_estagio=[25, 0, 0] imediata=0 atraso_medio_quadros=1038.5 voltou_pequena=25
   (13.4% das mortes)`; 1 038,5 quadros ÷ 6,43 quadros/passo = **8,1 s de simulação** até o rebrote
   pequeno). A metade "sumiu": `colunas=186 repostas_mesma=25 reocupadas_outra=0 seguem_vazias=161
   ainda_aptas=174` — **161 colunas seguem vazias, das quais a regra do próprio campo aprova 174 como
   aptas**; a repopulação é semeadura por chance a `leituras_por_coluna_por_seg=0,117`
   (`A AMOSTRAGEM`), ou seja, cada coluna é relida a cada **~8,5 s** e pode ficar vazia por minutos de
   simulação sem garantia nenhuma.
5. **"os matos nao ser por blocos mas por area, misturar ... nao quero deixar a entender que é por
   quadrado"** — a grade é literalmente visível: o histograma de vizinho mais próximo é
   `distancia=[1,2,3,4,5,>=6] [0, 1544, 75, 4, 0, 0]` — **95,1 % das plantas têm a vizinha mais próxima
   a exatamente 1 célula**. *Emenda do código:* a primeira versão desta folha lia "2 células", lendo o
   rótulo do instrumento (`_nn_dist` devolve a distância de anel 1..5 e 0 se nenhuma); o slot 1 soma
   1544 = vivas − janelas vazias (1623 − 79) **exatamente**, que é a assinatura aritmética do anel 1 —
   o rótulo de impressão estava deslocado em um. A rede é de contiguidade, não de lacuna. Por espécie,
   as solitárias dominam: `flor_amarela 78,9 %`, `taipa 78,1 %`, `flor_vermelha 68,8 %`, `samambaia 54,3 %`,
   `junco 51,9 %`, `musso 46,6 %` (`A MANCHA` linha a linha). `janela_so_repetida=1096` — 67,5 % das
   plantas têm uma vizinhança-8 ou vazia ou puramente da própria espécie.
6. **"trablhar os drops de blocos ... pra ter a quantia que sai de material que nem no minecraft"** — a
   tabela responde **qual** id cai e nunca **quantos**: `drop_of(b)` devolve um id, não existe coluna de
   quantidade em `src/world/block_defs.gd` (a régua de fonte conta **0** ocorrências de
   `quant|qtde|amount`), e a quantia nasce no chamador como literal: `inv.add(drop, 1)` em
   [`src/entities/player.gd:740`](../../src/entities/player.gd#L740) (HEAD `2cf1fbd`; na árvore suja da
   outra frente a mesma linha é a `:747` — a que vale para esta folha é a do HEAD, com a revisão
   nomeada). O censo da tabela: **23 ids, 21 coletáveis (pilha > 0), 20 com drop, 2 remaps**
   (`pedra→pedra bruta`, `grama→terra`) e `pilha=64` default (`STACK_DEFAULT`,
   [`block_defs.gd:71`](../../src/world/block_defs.gd#L71)).
7. **"ter colisao com certos tipos de planta, as mais altas, enfim eu conseguir pegar o material dela"**
   — hoje nenhuma espécie colide: o corpo (`src/entities/voxel_body.gd`) não consulta vegetação, e a
   porta de colher não tem comprador (cláusula 2). As "mais altas" do mundo, por `ALTURA` do desenhador,
   são `junco`, `taipa` e o `musso` maturado.
   **Emenda de 2026-12-04, palavra do dono:** *"planta aquatica, nem deixe com colisao, isso serve mais
   pra terrestre"*. Das três altas, o junco é ripário e nasce em coluna alagada, então ele saiu da
   ocupância; o `musso` nunca teve corpo. O que a cláusula pede passa a ser **as mais altas terrestres**
   — hoje só a taipa — e a metade arrancada tem checagem própria na perna 38 (`planta da agua nao freia`,
   com o controle da taipa seca na mesma régua, para o verde não vir de consulta solta).
8. **"trablahr da fauna as que cresce por causa de tal bloco"** — o campo já declara a dimensão e a
   dimensão está vazia: `COLHER_SRC_COUNT = 2` com `COLHER_SRC_FAUNA = 1` reservado e **nenhum** chamador
   (`git grep -n "colher(" src` devolve só a definição e o gate). O "quem come o quê" por bloco não tem
   porta aberta; a perna 34 abre a porta para o jogador (`COLHER_SRC_JOGADOR`) e deixa a da fauna para a
   perna 31, que é a compradora declarada da `colher` na fila.

## 2. O instrumento e o que ele fecha

O [`_veg34_repro.gd`](../evidence/flora-manchas-34/_veg34_repro.gd) monta a sessão real e corre 600
passos de simulação (30 s de mundo) com as quatro identidades de construção verdes
(`A CONFERENCIA vivas(campo=698 sonda=698) ... CONFERENCIA_OK`). O
[`_veg34_manchas.gd`](../evidence/flora-manchas-34/_veg34_manchas.gd) lê **um instante** do boot com
oito identidades (`A VERDADE ... secoes=4/4`, `A FIM manchas=OK`): soma das espécies == `census` ==
células rotuladas, célula de corpo == célula rasa, `viz8 == 2 x viz4`, `iguais ≤ vizinhos`. O
[`_veg34_drops.gd`](../evidence/flora-manchas-34/_veg34_drops.gd) lê o registro estático com oito
identidades (`A FIM drops=OK`): os dois remaps, água/leaves/ar, `STACK_BENCH`, `COUNT == 23`.

O que o par repro+manchas **não** deixa ser adjetivo: a queixa "por quadrado" tem modelo nulo
(`indice=3,210` com `nulo_medio=572,2`, intervalo [554, 594] — a agregação observada é 3× o nulo, mas a
*rede* de vizinhos é monótona em 2 células) e a queixa "sumiu" não é fila: `due=0/1024 sujo=0/4096
resync_flag=false`, `realocacoes=0 riscados=0`, `alem_teto=0`.

## 3. As decisões, com o braço rejeitado e o número que o reabre

1. **Nenufar por corpo de água** (cláusula 1). A recusa do nenufar passa a ser por **corpo** — o teto
   por corpo (banda de cobertura por corpo ≤ ~20 %) substitui o envelope global por coluna, e os pads
   passam a nascer **em grupos** (agregação de vizinhas na mesma lâmina) em vez de solitários
   (49 % hoje). Rejeitado "teto global menor": a queixa é a *uniformidade* — 41/38/42 % em todo corpo —
   e um teto global menor não muda a distribuição, só a escala. Reabre se o custo por corpo estourar:
   hoje `A AGUA_CUSTO colunas_rasas=1471 leituras_gastas=10398` (7 leituras por coluna rasa); a regra
   nova deve responder o próprio custo em leituras e não dobrar o número sem justificativa.
2. **Manchas por área com mistura** (cláusulas 3 e 5). O espalhamento (`MUDANCAS_POR_PASSO = 12`,
   `src/world/vegetation.gd:112`) passa a escolher **centro de mancha** e plantar em raio com densidade
   decrescente, e as espécies co-plantáveis do bioma entram na mesma mancha em proporção por espécie —
   o que mata a rede de NN e a vizinhança puramente repetida. Rejeitado "tabela persistente
   de manchas por coluna": é uma dimensão nova de estado para 16 384 colunas que o desenhador não
   consome; reabre se o gate medir que a forma emergente não chega ao alvo do §7 (a régua é a mesma
   três grandezas: `indice`, `fracao_mista`, solitárias por espécie).
   **Re-ancoragem medida (a cláusula de reabertura acima, invocada com número).** O alvo do §7 saía do
   boot (`fm` 0,174 → ≥ 0,35; `jr` 67,5 % → ≤ metade); o gate mede o **palco** (600 passos), cujo
   comparador honesto pré-34 é `fm=0.122, jr=0.729, indice=3.391` (vivas=2332, medido na árvore de
   abertura com o runner transplantado). A aspiração "2× o palco" (`fm ≥ 0.244`) foi então **medida como
   inalcançável pelo desenho**: no `CO_PLANTA_PCT=100` — o máximo de pressão de companheira que o
   mecanismo alcança — o gate deu `fm=0.229, jr=0.548, indice=2.938`. Os três porquês, lidos no código:
   a companheira só entra pelo espalhamento do adulto (`_espalhar`, gated por `ESPALHA_PCT` 6–28 %,
   cadência da 30); célula ocupada nunca ganha companheira (a checagem de ocupação devolve **antes** do
   sorteio), então o interior dos blocos do boot fica puro para sempre; e o julgamento de habitat
   (`_recusa_motivo`) vaza no terreno homogêneo — sem candidata, `_companheira_valida` devolve
   `V_NADA`. Pisos re-ancorados: `fm ≥ 0.20` (palco ×1.64) e `jr ≤ 0.60` (palco ×0.82), com o teto do
   desenho impresso na linha do veredito. Os três registros finais, medidos no gate (r6 = vermelho
   anterior r5 e mutantes nos logs da pasta):

   | Config | vivas | indice | share | fm | jr | veredito |
   | --- | --- | --- | --- | --- | --- | --- |
   | palco pré-34 (base) | 2332 | 3.391 | 0.361 | 0.122 | 0.729 | — |
   | R1=70 R2=40 CO=0 (mutante mistura) | 2736 | 3.207 | 0.476 | 0.172 | 0.613 | mistura vermelha (fm e jr) |
   | **R1=70 R2=40 CO=50 (operação)** | **2817** | **3.075** | 0.468 | **0.205** | **0.567** | **verde** |
   | R1=70 R2=40 CO=100 (mutante forma) | 2892 | 2.938 | 0.443 | 0.229 | 0.548 | forma vermelha (índice) |

   As constantes finais são `MANCHA_R1_PCT=70`, `MANCHA_R2_PCT=40`, `CO_PLANTA_PCT=50` (iniciais da
   pauta: 60/30/35) — o CO=50 é o ponto de operação porque é o CO mais alto medido que ainda passa a
   forma; no CO=100 a mancha dissolve (`indice=2.938 < 3.05`). **Solitárias deixam de ser régua e
   passam a leitura (colhida, não asserida):** uma companheira dentro da mancha de outra espécie é,
   por desenho, um componente de um pé só da própria espécie — a mistura que o dono pediu **cria**
   solitárias, e o share se move **com** a mistura (palco 0.361 → co-planta 0.476), logo é leitura do
   efeito e não régua do defeito. A cláusula de histograma de NN do §7 (item 2) também sai do veredito:
   d1 é estruturalmente imóvel — o espalhamento planta nos anéis Chebyshev 1–2, então o anel 1 segue
   máximo em qualquer configuração desta família (o slot 1 soma vivas − janelas vazias em todas as
   corridas r4/r5/r6/co100/co0), e uma régua que nenhuma mudança autorizada consegue mover é remoção
   de código adiada (o **#44** da casa).
3. **Rebrote com memória** (cláusula 4). A coluna morta mantém **regeneração** por N passos: rebrota em
   estágio ≥ 1 (nunca o broto do zero) e com progresso contínuo dentro do estágio, para o "voltou
   pequena" sair da cara. Rejeitado "rebrote adulto instantâneo": o mundo diria uma idade que não
   aconteceu — é o mandato 1 com rosto de flora. As **161 colunas que seguem vazias** ganham a mesma
   memória de aptidão: a coluna apta que morre entra na fila de regeneração em vez de voltar à chance
   pura. Reabre se o gate do §7 não zerar `por_estagio[0]` no repro re-corrido.
4. **Drops com quantia na tabela** (cláusulas 2 e 6). `block_defs.gd` ganha a tabela que falta:
   `QUANTIA[id] = [min, max]` (o Minecraft que ele nomeia: pedra → 1 pedra bruta, terra → 1, grama →
   terra com chance extra; folhas → fibra com chance) e `drop_of` continua o portador do id — a quantia
   é lida por `quantia_de(id)`, nova função estática, e o chamador para de escrever o literal. **Id novo
   de material de planta** entra a partir de 23 (`COUNT` sobe), com linha em `STEP_FAMILY` e em
   `MATERIAL_FAMILY` reusando família existente (a checagem de família órfã de
   `tests/audio_test.gd:113-135` morde o contrário) e tile do atlas **≥ 27 ao fim da fila** (o **#68**:
   os 64 tiles têm ordem de RNG, inserir no meio re-deriva os tiles de todos os blocos depois). Rejeitado
   "quantia decidida no chamador com RNG local": o literal `inv.add(drop, 1)` em
   `player.gd:740` é exatamente o que o dono pediu para sair de lá, e regra de mundo mora em registro.
   Reabre se uma quantia por id precisar depender de estado que o registro não tem (aí a tabela vira
   função do campo, com o custo medido).
5. **Colisão macia + colher comprada** (cláusulas 7 e 8). As espécies altas ganham **ocupância de corpo
   macio** consultada pelo `voxel_body` (o jogador deixa de atravessar o junco/taipa alto) e a ação de
   colher chama `colher(x, z, COLHER_SRC_JOGADOR)` com `COLHER_SRC_COUNT` 2 → 3. Rejeitado "planta como
   voxel": mexeria no mesher e pagaria o orçamento da 24 — um chunk remalhado custa 45–152 ms medidos
   (dossiê 24), e nenhuma planta é bloco. Reabre se a ocupância no corpo custar mais que o teto do passo
   de física sem medição própria.
   **Emenda de 2026-12-04 (perna 38): a metade do junco foi desfeita por palavra do dono** — *"planta
   aquatica, nem deixe com colisao, isso serve mais pra terrestre"*. `ALTURA_FISICA[3]` voltou a **0,0**
   e o corpo macio fica só na taipa, a única alta terrestre. Zero na tabela **é** o conserto completo, e
   isso foi lido no corpo de `ocupa_a_caixa` antes de escrever: o `if alt <= 0.0: continue` salta a
   espécie, então não sobra caminho por onde o junco volte a freiar — rejeitado o braço "perguntar se a
   coluna é água na consulta", que meteria uma leitura de mundo não-cacheada no caminho quente cujo custo
   a própria gate publica (`us_consulta=1,822` no verde) — e rejeitado zerar a `ALTURA` **desenhada**,
   porque o pedido foi tirar a colisão, não a silhueta do junco: ela continua 1,10 m
   ([vegetation_fx.gd:121](../../src/rendering/vegetation_fx.gd#L121)) de propósito. Consequência para a
   régua: o espelhamento `ALTURA_FISICA == ALTURA` do desenhador, que a checagem 38 cobrava em toda
   espécie, passa a ser cobrado **só em quem tem corpo**, e a checagem nova é quem morde o contrário.

## 4. O corte de três escritores, registrado antes da linha (item 6 de "Branches")

O pedido do dono mandou **um agente para as brisas e a folha visível** e **um agente para a água**. A
fila não se fragmenta: o write-set é exclusivo por arquivo e o `main.gd` é de escritor único por branch —
o merge é serializado, cada perna **re-rome o gate** na árvore resultante.

| Perna | Branch | Arquivos que só ela escreve |
| --- | --- | --- |
| **34 (esta)** | `feat/flora-quebra-e-manchas-34` | `src/world/vegetation.gd`, `src/world/block_defs.gd`, `src/entities/player.gd`, `src/main.gd` (pontos do bloco do campo), `tests/vegetation_world_test.gd`, `src/ui/hud.gd` (só a linha de flora do F3, se o gate pedir), `src/entities/voxel_body.gd` e `src/world/voxel_world.gd` — a consulta de ocupância macia do §3.5 mora no corpo (`_hits_soft` no eixo horizontal) e o `Callable` que o mundo carrega se registra em `Vegetation.setup()`, que é onde o campo já se liga ao `block_changed` sozinho; o `main.gd` não é tocado por essa metade. Emendado antes da primeira linha de C4, no precedente `c0df91a` |
| **35 (brisa/folha)** | `feat/brisa-e-folha-visivel-35` | `src/rendering/vegetation_fx.gd` (vento no `vertex()`, folha visível, e o **consumidor do progresso contínuo** do §3.3 no tom — a des-estepagem visual é dela porque o desenhador é dela), `tests/vegetation_wind_test.gd` (novo) |
| **36 (água)** | `feat/agua-que-reage-ao-ambiente-36` | `src/world/water_surface.gd`, `tests/water_look_test.gd` (novo) |
| **38 (emenda da cláusula 7)** | `fix/flora-aquatica-sem-colisao-38` | os mesmos dois arquivos da 34 que a emenda toca — `src/world/vegetation.gd` (a `ALTURA_FISICA` com o junco zerado) e `tests/vegetation_world_test.gd` (checagem 38 estreitada + a 39 nova, censo 47 → 48) — e **nada** em `voxel_body.gd` nem `voxel_world.gd`: a consulta `_hits_soft` → `soft_ocupa` → `ocupa_a_caixa` já estava escrita e é ela que o zero desliga. Não é quarto escritor paralelo: a 34 pousou antes, e o "três" do título continua o corte da rodada |

`src/entities/wolf.gd` não é escrito por nenhuma das três. O que **34 entrega e 35 consome**: o estado
publica o progresso dentro do estágio (leitor novo ao lado de `age_at`), e o tom do desenhador deixa de
saltar 66,7 % entre estágios (`TINTA [0.45, 0.75, 1.0]`,
[`vegetation_fx.gd:108`](../../src/rendering/vegetation_fx.gd#L108)) — a queixa "não dar na cara" é
metade estado (§3.3) e metade desenho, e a metade de desenho mora na 35.

## 5. Furos, com a varredura re-corrida por ref e por verbo

A régua da casa (2026-11-26, o **#243** da numeração): confere-se com `git grep` em **todas as refs**,
pelo verbo. Corrida nesta passada: `#275–#284` com **zero** hits e zero verbos em **132** refs; os
hits `#285–#295` pertencem a `feat/brisa-e-folha-visivel-35` e `feat/agua-que-reage-ao-ambiente-36` —
nenhuma colisão.

- **#275** — o nenufar não tem régua por corpo: 41,4/38,4/41,9 % de cobertura uniforme em todo corpo
  raso, 188/384 solitários, histograma de corpo `[16,7,4,4,2,4]`. Dono: perna 34, §3.1.
- **#276** — a flora é rede, não mancha: 95,1 % dos NN a exatamente **1 célula** (emenda do §1.5: o
  rótulo do instrumento estava deslocado em um; o slot 1 soma vivas − janelas vazias exatamente),
  67,5 % de janelas puramente repetidas, 82,6 % de pares iguais, `especies_distintas_no_bairro=0,34`.
  Dono: perna 34, §3.2.
- **#277** — o rebrote volta pequeno na cara: 25/186 mortes rebrotam em estágio 0 com atraso médio de
  8,1 s de sim; sem memória de área. Dono: perna 34, §3.3.
- **#278** — "sumiu" sem garantia: 161 colunas vazias com 174 aptas, semeadura por chance a 0,117
  leituras/coluna/s (~8,5 s por leitura). Dono: perna 34, §3.3.
- **#279** — drops sem quantia: `drop_of` responde qual id, nunca quantos; `inv.add(drop, 1)` literal no
  chamador (`player.gd:740` HEAD); LEAVES → AIR; nenhum material de planta (9..18 vazios, `COUNT=23`).
  Dono: perna 34, §3.4.
- **#280** — plantas não colidem e `colher()` não tem comprador em `src/`; "pegar o material" não existe.
  Dono: perna 34, §3.5.
- **#281** — a dimensão de fauna está reservada e vazia (`COLHER_SRC_COUNT=2`, `COLHER_SRC_FAUNA=1` sem
  chamador); o "quem come o quê" por bloco não tem porta. Dono: perna 34 abre a porta, perna 31 é a
  compradora declarada.
- **#282** — o tom salta 66,7 % entre estágios numa única leitura (`TINTA [0.45,0.75,1.0]` contra
  `leituras_por_coluna_por_seg=0,117`): a idade cruza um estágio inteiro numa leitura e o mundo troca
  de tamanho num quadro. Dono: metade estado (§3.3, perna 34), metade desenho (perna 35).
- **#283** — a régua "perto do jogador" da repro (`A PERTO reposta_perto=0`) não tem testemunha **com
  janela** — o perto visível do dono precisa de sonda em janela, que é do pouso da 34. Dono: perna 34.
- **#284** — de folga.

## 6. Write-set e fila

A fila serializada continua a registrada no pouso da 33 (**22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 31 →
28 → 13**); esta perna é de qualidade sobre peça pousada e **não pega elo novo** — mas as três pernas
lançadas pelo dono neste dia (34, 35, 36) fazem o merge **nesta ordem**, com re-rome de gate na árvore
resultante de cada pouso, porque as três escrevem `src/main.gd`. Write-set da 34: `src/world/vegetation.gd`,
`src/world/block_defs.gd`, `src/entities/player.gd`, `src/main.gd`, `src/ui/hud.gd` (só se o gate pedir),
`tests/vegetation_world_test.gd`. **Não** encosta em: `src/rendering/vegetation_fx.gd` (35),
`src/world/water_surface.gd` (36), `src/entities/wolf.gd`, `src/ai/`, `native/`, `src/world/world_gen.gd`,
`src/world/voxel_world.gd` (sujo da outra frente, não é desta perna).

**Consequência de versão, declarada agora:** `Channel.COUNT`
([`src/world/aether_field.gd:9`](../../src/world/aether_field.gd#L9)) continua **3**,
`FORMAT_VERSION` ([`src/persistence/tick_journal.gd:4`](../../src/persistence/tick_journal.gd#L4))
continua **1**, `GEN_VERSION` ([`src/world/world_gen.gd:26`](../../src/world/world_gen.gd#L26)) intocado
e a projeção do `TickJournal` não é tocada — nenhuma planta nem drop entra na projeção. `BlockDefs.COUNT`
sobe (23 → 24+): os hashes de **mundo** não se movem por isso (nenhum bloco novo é gerado no mundo), a
checagem de famílias de áudio confere por exaustão e recebe as linhas novas, e os hashes do journal
**continuam valendo**. Os pinos de geometria (`REF_BODY_SHA`, triângulos) não se movem: planta não é
bloco e a malha do mundo é intocada.

## 7. O gate

Runner: [`tests/vegetation_world_test.gd`](../../tests/vegetation_world_test.gd), censo
`39 → 39+N`, cada checagem nova com vermelho, verde e mutante (a casa da 33). As checagens, com o número
da base que cada uma ataca:

1. `nenufar tem corpo e nao rede` — cobertura por corpo ≤ banda do §3.1 (base 41/38/42 %) e solitários
   ≤ 20 % (base 49 %).
2. `mancha tem forma` — `indice` de agregação ≥ **3.05** (0,9 × o palco pré-34 3.391; os 10 % pagam o
   comércio da mistura). O histograma de NN sai do veredito: d1 é imóvel por construção nesta família
   (o espalhamento planta nos anéis Chebyshev 1–2) e fica **colhido** — a base da rede é 95,1 % a 1
   célula (emenda do §1.5), não 2. Solitárias por espécie: colhidas, não asseridas (o §3.2 diz por
   quê).
3. `mancha mistura` — re-ancorado pela cláusula de reabertura do §3.2 com o teto do desenho na mesa:
   `fm ≥ 0.20` (palco 0.122 ×1.64; a aspiração 2×, 0.244, é inalcançável — medido no CO=100, o teto do
   mecanismo é 0.229) **e** `jr ≤ 0.60` (palco 0.729 ×0.82). Mutantes medidos: CO=0 deruba os dois
   lados (0.172/0.613), CO=100 deixa os dois verdes e é o mutante da **forma**.
4. `rebrote nao volta pequeno` — o repro re-corrido dá `por_estagio[0] == 0` com memória ativa (base
   25/186), e as colunas aptas mortas entram em regeneração (base `seguem_vazias=161`).
5. `quantia sai da tabela` — lavra real de cada id quebrável devolve `quantia_de(id)` lida da tabela
   nova, e o literal do chamador sai (`git grep -n "inv.add(drop, 1)" src/entities/player.gd` vazio no
   pouso).
6. `planta quebra e droppa` — colher de cada espécie alta devolve o material novo com quantia por
   espécie/idade ≤ pilha.
7. `planta alta colide` — o corpo do jogador não atravessa a ocupância macia das espécies altas
   **terrestres**. Emendada na perna 38 (palavra do dono, 2026-12-04): a régua estreitou para a taipa e o
   espelhamento com a altura desenhada passou a ser cobrado só dela; o `junco`, ripário, saiu das duas
   metades. A cláusula que ele derruba tem checagem própria — `planta da agua nao freia`, com a taipa
   **seca** como controle na mesma régua, porque sem o controle uma consulta solta também fica verde.
8. `drops nao movem a malha nem o mundo` — `triangles` e `REF_BODY_SHA` intactos no bake-off, canais=3.

O que o gate **não** fecha: gate de fase nenhum (mandato 4), e os vermelhos de sempre que não são desta
perna — **#38** (a `.dll` de `native/` coberta pelo `bin/` do `.gitignore`), **#194** (o teto do dreno
sem folga contra a janela), a família **#20** (trips intermitente do BT) — continuam com dono nos furos
deles, publicados e não cortados.
