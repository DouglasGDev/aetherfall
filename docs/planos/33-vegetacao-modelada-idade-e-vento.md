# 33 — Vegetação modelada: o `.glb` cai do zip com licença conferida, a idade não tem portador e o vento não pode reescrever transform

Pauta escrita **antes** de qualquer linha de `src/` ou `tests/` (mandato 4). Branch
`feat/vegetacao-modelada-33`, base `main` em **`9680fea`** (= `origin/main`, gap zero), árvore primária.
Prova de que esta folha nasce antes do código: `git diff --name-only main...HEAD -- src tests` devolve
**vazio** e `git rev-list --count main..HEAD` devolve **0** — nenhum commit de perna existe ainda.
Nenhum gate de fase se fecha aqui.

**Como ler os ponteiros.** Todo `arquivo:linha` abaixo foi aberto e conferido nesta árvore nesta passada
(`src/rendering/vegetation_fx.gd` 515 linhas, `src/world/vegetation.gd` 887, `src/main.gd` 1 515). Os
números de mundo vêm de **seis corridas headless** e de **quatro braços com janela**, todas arquivadas em
[`../evidence/vegetacao-modelada-33/`](../evidence/vegetacao-modelada-33/) com os instrumentos copiados
para dentro (a regra que o **#243** deixou). A engine é `4.7.2.stable.official.ed1daf0bf`, semente única
`Main.SEED = 20261116`.

## 1. O pedido × a árvore, re-linha a re-linha

Pedido do dono, 2026-12-02, que abre a perna:

> *"o mato essas copisas nao ta legal mas ja arrumou the bug, eu rpeciso que a logica dos matos ele
> renderizae na area mas que seja amtos mesmo, pegar alguns modelso de amtos, grams na internet pra trazer
> e nao esse modelo e atrebhlhar esses amtos mas que pro player ele nao fique crescendo assim do nada, ele
> renderize na area e depois de x tempo vai evoluindo, algo masi real sacou? trablhar o phisics tbm nessas
> coisas mas simpels e se algum bloco de terra com grama tiver na agua nascer outros tipos de vegitacao,
> mas isso se for caracterizado rio, lagoa e assim vai, sacou? algo que deixa mais vivo o mundo. pequenos
> detalhes e nao mato dessa forma que fica feio... preciso de algo modelado e leve, pegar na internet e
> palciar que vai nascer e dependendo do tempo de mapa ou que o jogo considerar ele ja nascer com x tamnho
> pra estimar idade dele, tamanho, cor, ciclo de vida mesmo... sacou?"*

Seis cláusulas, cada uma com o que a árvore devolve **medido**, não com o que ela promete.

1. **"nao esse modelo" / "nao mato dessa forma que fica feio"** — na **base** a malha era **código**: o
   `_malha()` de `9680fea:src/rendering/vegetation_fx.gd:403` montava `ABAS[k]` (idem `:40`) lâminas
   verticais cruzadas em torno de Y com `LARGURA` (idem `:42`) e `ALTURA` (idem `:41`), ou um plano
   deitado de 2 cm para o musso (`DEITADA` idem `:45`, `ALTURA_PLANO` idem `:46`). As cinco constantes
   **não existem mais** nesta árvore — `git grep -n "ABAS\|LARGURA\|DEITADA\|ALTURA_PLANO" dd33348 --
   src/rendering/vegetation_fx.gd` devolve vazio — e o custo delas em triângulos é o número da queixa:
   **6 / 8 / 4 / 2** por espécie (`B sp=1 tri_malha=6`, `sp=2 tri_malha=8`, `sp=3 tri_malha=4`,
   `sp=4 tri_malha=2`, lidos na base). É literalmente o objeto da queixa, e a perna troca
   **geometria**, não material com textura: o [`_malha()`](../../src/rendering/vegetation_fx.gd#L634)
   de hoje ([`:634-676`](../../src/rendering/vegetation_fx.gd#L634-L676)) carrega o `.glb` da espécie,
   assa o transform do nó e a cor do material nos vértices e devolve um `ArrayMesh`.
2. **"pegar na internet … modelado e leve"** — o banco existe e foi **medido inteiro**: 26 candidatas de
   um pacote CC0, `V32 candidatos=26` … `F32 tri_soma=2609 kb_soma=213 us=62051`. "Leve" tem número:
   a maior das dez escolhidas tem **276 tri** e **21 KiB**; o pior caso da proposta inteira tem testemunha
   no §9. A licença não é adjetivo: `zip_sha256=fa7974a0d342bfe6…`, `zip_membros_glb=329 nomes_unicos=329`,
   `conferidas=11 iguais=11` — cada arquivo instalado é **byte a byte** o membro do zip, e o `License.txt`
   do próprio pacote diz `(Creative Commons Zero, CC0)`. Isso é o que satisfaz o mandato 8 (zero derivação
   GPL): não entra código nem asset de terceiro sem licença conferida por arquivo, e aqui a conferência foi
   corrida, não citada ([`../evidence/vegetacao-modelada-33/v33_provenance.log`](../evidence/vegetacao-modelada-33/v33_provenance.log)).
3. **"nao fique crescendo assim do nada … depois de x tempo vai evoluindo"** — o ciclo já existe no
   estado: na base, `CRESCER_PASSOS [0, 200, 320, 260, 240]`, `VIDA_PASSOS [0, 4000, 6000, 7000, 5000]`,
   três estágios e `age_at(i)` moravam em `9680fea:src/world/vegetation.gd:77`, `:78`, `:43` e `:751`.
   Hoje as duas tabelas carregam os **onze** valores
   ([`:164`](../../src/world/vegetation.gd#L164)/[`:165`](../../src/world/vegetation.gd#L165)),
   `ESTAGIOS` está em [`:100`](../../src/world/vegetation.gd#L100) e `age_at(i)` em
   [`:1708`](../../src/world/vegetation.gd#L1708) — leitura que o desenhador já escala por
   `TINTA [0.45, 0.75, 1.0]`
   ([`vegetation_fx.gd:108`](../../src/rendering/vegetation_fx.gd#L108)). **O que faltava era a idade sobreviver**
   — e é o que o §6 pagou: na base `_pôr()` zerava `_age[i]` (`9680fea:src/world/vegetation.gd:655`; a
   mesma escrita hoje é [`:1487-1490`](../../src/world/vegetation.gd#L1487-L1490), com `idade` por
   parâmetro) e o `plantar_boot()` do load — `9680fea:src/main.gd:1237` — rodava **antes** da restauração
   do relógio (idem `:1319`), num mundo onde o `clock.tick` é gravado
   ([`:1171`](../../src/main.gd#L1171)). Hoje a chamada leva o tick lido do disco
   ([`main.gd:1249`](../../src/main.gd#L1249)) e a restauração continua mais abaixo
   ([`:1331`](../../src/main.gd#L1331)). É o **#250** e é §6.
4. **"trablhar o phisics tbm … mas simpels"** — vento por planta tem de viver no **GPU**. Reescrever os
   transform por quadro é exatamente o mecanismo que o contrato do pop-in proíbe: a 30b mediu o preço de
   tocar o pool (`pior_us=5 806 / 9 653 µs` num quadro de **só mudança**, contra a janela de travada de
   **33 300 µs**) e a régua da casa que poderia ver isso — `triangle_count()` — **não percorre MultiMesh**
   (**#204**, da perna 30). §8 decide o portador com pixels.
5. **"se algum bloco de terra com grama tiver na agua nascer outros tipos … se for caracterizado rio,
   lagoa"** — a classe existe **metade**: `AGUA POR CLASSE rio=1540 mar=2044 lagoa=0`. Não há cuba parada
   fora do canal neste mundo — `AGUA_PARADA_FORA_DO_CANAL` por bioma é `[0, 0, 0, 2044]` e os 2 044 são o
   mar no plano `27.00` — e a pergunta afirmativa "coluna seca com grama em cima **com água parada vizinha**"
   devolve **0**. Então a regra ripária nasce de `river_band(x, z) >= 0` (1 540 colunas, o portador que a
   26 deixou) mais a **lâmina rasa** (`water_cells_at == 1`), e não de bloco novo. §7.
6. **"idade … tamanho, cor, ciclo de vida"** — tamanho existe (estágio → escala). **Cor por planta não tinha
   portador**, e o portador que existia estava **duplamente fechado**: `mm.use_colors = false` e
   `m.vertex_color_use_as_albedo = false` (os dois em `9680fea:src/rendering/vegetation_fx.gd:146` e
   `:447`). E o comentário de `9680fea:src/rendering/vegetation_fx.gd:47-50` nomeava a própria condição de
   reabertura:
   *"o número que reabre aquela recusa é esta perna precisar de tint por instância — ela não precisa, porque
   estágio entra por escala e espécie por material"*. Esta perna **é** a que precisa: cor é função da
   idade, e idade é por planta, não por espécie. O canal reaberto é **um só** — `use_colors` continua
   `false` ([`:318`](../../src/rendering/vegetation_fx.gd#L318)) e `use_custom_data` passa a
   `true` ([`:319`](../../src/rendering/vegetation_fx.gd#L319)), com o motivo escrito em
   [`:315`](../../src/rendering/vegetation_fx.gd#L315). É o **#252** e é §5.

**Uma cláusula a leitura devolve menor do que o pedido parece**: *"pequenos detalhes"* não é escopo de
textura. `tex=0` em **26 de 26** candidatas — o pacote traz material de cor chapada, sem `Texture2D` —
então trocar a malha **não** abre comprador para o atlas nem para a Fase 5 da 23 (materiais dos blocos).
Isso está no §2 como recusa com número, não como economia de frase.

## 2. O corte: quatro peças, e o que cada recusa custa

Entra, nesta ordem de dependência:

1. **Asset rastreado** — os onze `.glb` estão em `assets/vegetation/`, com o `.import` ao lado (moravam em
   `models/_veg32/`, gitignored pela linha 21 do `.gitignore`, até o commit do asset), com SHA-256 por
   arquivo em [`../vegetation-provenance.md`](../vegetation-provenance.md) e a licença no
   `THIRD_PARTY_LICENSES.md`. A sonda do caminho rastreado confere que a malha instalada é a malha medida:
   `iguais_ao_banco=11`, `tri_soma=766`, `por_carga_us=1201`
   ([`v33_load_installado.log`](../evidence/vegetacao-modelada-33/v33_load_installado.log)). Sem este passo
   o fruto não chega ao `Rodar.bat` do dono.
2. **Portador de idade** — `_pôr()` recebe idade, o boot e o load calculam idade a partir do tempo de mundo
   decorrido (§6).
3. **Espécies novas com portador de lugar** — seis espécies ripárias/de clareira (`taipa`, três cores de
   `flor`, `cogumelo`, `nenufar`), cada uma com o censo de colunas que a aceita **perguntado diretamente**
   (§7), não por subtração.
4. **Malha `.glb` + cor por instância + vento no vertex** (§5 e §8).

Ficam **fora**, cada recusa com o número que a reabre:

| Recusado | Por quê, com número | O que reabre |
| --- | --- | --- |
| Textura / atlas nos vegetais | `tex=0` em 26/26 no banco e `texslot=0` em 11/11 na carga | uma perna que traga atlas próprio de flora; não é esta |
| Id de bloco novo (`PLANT`-voxel, `JUNCO`, `TACO`) | os `9…18` continuam reservados ([`block_defs.gd:10-24`](../../src/world/block_defs.gd#L10-L24)) e a casa do `PLANT` é a **18** | a 18 pousar; aí `9…18` renumera e esta perna não chega antes dela |
| Reescrever transform por quadro para o vento | `pior_us=5 806–10 137 µs` por quadro de só mudança contra `33 300 µs` de janela, e é o mecanismo do pop-in | se o `INSTANCE_CUSTOM` deixar de levar fase (GPU sem canal custom), medido em janela |
| `ground_grass` como musso | `tri=2 ax=1.00 ay=0.00` — um plano de altura **zero**; é o quad deitado que já existe em código trocando ele mesmo por ele mesmo | nunca; rejeitado com número e fica na mesa (§4) |
| LOD por distância / `HotSet` | é P2 e não existe; o teto por espécie (§9) é o que limita hoje | quando a razão `mix_boot_tri / tri_em_cena` (7,18) encostar no teto de frame **medido em janela** |
| `VegetationManager`, `.tres` por espécie | recusados pela perna 30 com a sonda na mesa (4 980 varreduras para 2 500 postas, 162,1 ms de boot) | idem, §2 da pauta 30 continua valendo |

## 3. O banco: 26 candidatas, uma régua, e o que ela decide

Instrumento `_veg32_measure.gd`, log `v32_banco_mallas.log`. A régua percorre **todas** as superfícies,
materiais, texturas, dimensões e altura de cada `.glb` — é ela que escolhe os dez carriers e rejeita os
outros dezesseis com número, não com gosto.

```
V32 candidatos=26
M grass tri=132 surf=1 mats=1 tex=0 ax=0.38 ay=0.25 az=0.39 y=-0.05..0.20 kb=11
M grass_large tri=224 surf=1 mats=1 tex=0 ax=0.41 ay=0.25 az=0.41 y=-0.05..0.20 kb=18
M grass_leafs tri=36 surf=1 mats=1 tex=0 ax=0.23 ay=0.14 az=0.26 y=-0.05..0.09 kb=4
M grass_leafsLarge tri=144 surf=1 mats=1 tex=0 ax=0.48 ay=0.14 az=0.49 y=-0.05..0.09 kb=13
M ground_grass tri=2 surf=1 mats=1 tex=0 ax=1.00 ay=0.00 az=1.00 y=-0.05..-0.05 kb=1
M plant_flatTall tri=32 surf=1 mats=1 tex=0 ax=0.27 ay=0.28 az=0.27 y=-0.05..0.23 kb=3
M plant_flatShort tri=44 surf=1 mats=1 tex=0 ax=0.28 ay=0.24 az=0.28 y=-0.05..0.19 kb=3
M plant_bushSmall tri=16 surf=1 mats=1 tex=0 ax=0.38 ay=0.21 az=0.34 y=-0.05..0.16 kb=3
M plant_bush tri=32 surf=1 mats=1 tex=0 ax=0.40 ay=0.24 az=0.40 y=-0.05..0.19 kb=4
M plant_bushLarge tri=60 ...  M plant_bushDetailed tri=104 ...  M plant_bushTriangle tri=30 ...
M crops_leafsStageA tri=76 ... ay=0.43  M crops_leafsStageB tri=84 ... ay=0.68
M crops_bambooStageA tri=276 surf=1 mats=1 tex=0 ax=0.34 ay=0.55 az=0.31 y=-0.05..0.50 kb=21
M crops_bambooStageB tri=564 ... ay=0.89 kb=39
M flower_redA tri=76 surf=2 mats=2 tex=0 ... ay=0.29  M flower_yellowA tri=76 ... ay=0.19
M flower_purpleA tri=76 ... ay=0.24  M flower_redB tri=98 ...  M flower_yellowB tri=154 ...
M mushroom_tan tri=48 surf=2 mats=2 tex=0 ... ay=0.15  M mushroom_red tri=48 ... ay=0.20
M lily_small tri=52 surf=2 mats=2 tex=0 ax=0.19 ay=0.04 az=0.22 y=-0.05..-0.01 kb=5
M lily_large tri=86 surf=3 mats=3 tex=0 ... ay=0.10 kb=7
F32 tri_soma=2609 kb_soma=213 us=62051
```

Duas coisas a tabela inteira diz. **Nenhuma** das 26 tem textura — o pacote é cor chapada, e é isso que
permite dizer que a perna troca geometria sem abrir frente de material. **Todas** fecham em `y=-0,05`: a
base geométrica de cada modelo está 5 cm **abaixo** da origem do nó. Essa linha é a que faz a planta
encostada no bloco em vez de flutuar — e é a que diverge entre as duas sondas (**#253**, §13), porque uma
lê a geometria crua e a outra lê a caixa transformada pelo nó. **A que pousa no mundo é a segunda**: a
instância carrega o transform.

## 4. A carga: os onze arquivos no processo

Instrumento `_veg33_load.gd`, log `v33_load_assets.log`. Não é o mesmo número do §3: carregar custa, e a
casa não instala arquivo sem saber o preço da carga.

```
L33 capim tri=36 vert=84 comcor=0 texslot=0 mats=1 ax=0.23 ay=0.14 az=0.26 y=-0.00..0.14 kb=4 load_us=1706
L33 samambaia tri=76 vert=148 comcor=0 texslot=0 mats=1 ax=0.39 ay=0.43 az=0.39 y=0.00..0.43 kb=6 load_us=1026
L33 junco tri=32 vert=50 comcor=0 texslot=0 mats=1 ax=0.27 ay=0.28 az=0.27 y=0.00..0.28 kb=3 load_us=1068
L33 musso_plao tri=2 vert=4 comcor=0 texslot=0 mats=1 ax=1.00 ay=0.00 az=1.00 y=0.00..0.00 kb=1 load_us=1089
L33 flor_vermelha tri=76 vert=134 comcor=0 texslot=0 mats=2 ax=0.16 ay=0.29 az=0.18 y=0.00..0.29 kb=6 load_us=1552
L33 flor_amarela tri=76 vert=134 comcor=0 texslot=0 mats=2 ax=0.16 ay=0.19 az=0.18 y=0.00..0.19 kb=6 load_us=1160
L33 flor_roxa tri=76 vert=134 comcor=0 texslot=0 mats=2 ax=0.16 ay=0.24 az=0.18 y=0.00..0.24 kb=6 load_us=1057
L33 taipa tri=276 vert=540 comcor=0 texslot=0 mats=1 ax=0.34 ay=0.55 az=0.31 y=0.00..0.55 kb=21 load_us=1035
L33 cogumelo tri=48 vert=104 comcor=0 texslot=0 mats=2 ax=0.19 ay=0.15 az=0.22 y=0.00..0.15 kb=5 load_us=1119
L33 nenufar tri=52 vert=98 comcor=0 texslot=0 mats=2 ax=0.19 ay=0.04 az=0.22 y=0.00..0.04 kb=5 load_us=1036
L33 musso_bush tri=16 vert=48 comcor=0 texslot=0 mats=1 ax=0.38 ay=0.21 az=0.34 y=0.00..0.21 kb=3 load_us=1138
F33 malhas=11 tri_soma=766 kb_soma=66 carga_us=12986 por_carga_us=1180 com_canal_de_cor=0 wall_us=26776
```

`com_canal_de_cor=0` em **onze de onze** — nenhum asset traz cor de vértice, então a variação de tom por
planta **não** vem do arquivo: só vem de `set_instance_color` ou de `INSTANCE_CUSTOM`, e é isso que o §5
decide (**#252**). `carga_us` é **1 026 – 1 706 µs por arquivo**, 12,99 ms pelo onze: carga é boot, não
frame, e o `--import` frio do clone limpo entra aí. O rodapé fecha em `wall_us=26776` — a carga cabe na
janela de boot medida pela casa (`4 225–4 977 ms` de malharia), e não no tick.

`musso_plao` e `musso_bush` são os **dois braços** corridos na mesma janela e é assim que a escolha fica
barata de conferir: o plano é a forma que já existia em código na base (`DEITADA[3]=true`, com a chapa de
`ALTURA_PLANO=0,02` em `9680fea:src/rendering/vegetation_fx.gd:46`),
2 triângulos e `ay=0,00`; o `plant_bushSmall` é 16 triângulos e `ay=0,21`. O rejeitado fica na mesa com o
número dele em vez de sumir da tabela.

## 5. O spike de shader: quatro braços, decidido em pixels e não em documentação

A pergunta do §4 da pauta 30 era *"como o campo chega à tela"*. A pergunta desta perna é mais estreita e não
tinha resposta em lugar nenhum: **um `ShaderMaterial` num `MultiMeshInstance3D` consegue carregar, ao mesmo
tempo, cor por instância e deslocamento de vértice por instância?** Se não conseguir, a cláusula "idade →
cor" e a cláusula "física → vento" brigam pelo mesmo canal e a perna tem de escolher uma. Headless não
responde isso — o `RenderingDevice` não acorda (`§11` da pauta 30, e é a mesma pena da Fase 1 da 23). Então
a resposta veio de quatro corrida **com janela**, uma por braço, serial, com a bancada livre.

Instrumento `_veg33_shader.gd`. Quatro pools de 400 instâncias cada, `use_custom_data = true` e
`use_colors = true` ligados nos quatro braços, `INSTANCE_CUSTOM.r` = fase (0..1 pela posição na fila),
`INSTANCE_CUSTOM.g` = tom, `set_instance_color(i, …)` alternando vermelho/verde por paridade. Captura em
dois instantes de `TIME` separados por `VAZAO=30` quadros, régua sobre a caixa central: 1 15 200 amostras
(stride 2 em 960 × 540), baldes `r > g+40 ∧ r > b+40` → `vermelho`, `g > r+40 ∧ g > b+40` → `verde`, e
`|ΔL1| > 12` por pixel → `mudou`.

| braço | material | `SHADER ERROR` | `vermelho` | `verde` | `frac_mudou` | o que isso paga |
| --- | --- | --- | --- | --- | --- | --- |
| **A** | `ShaderMaterial`, `ALBEDO = mix(quente, frio, INSTANCE_CUSTOM.g)`, `VERTEX.x += sin(TIME·2,5 + 2π·INSTANCE_CUSTOM.r) · vento · curvatura²` | **0** | **1 745** | **1 061** | **0,0100** | os **dois** pedidos cabem num canal só: tom **e** fase por instância, com a malha `.glb` |
| **B** | idem, mas `get_multimesh_color(INSTANCE_ID)` | **1** (`No matching function found … at: (null)`, `Shader compilation failed`) | 0 | 0 | 0,0000 | a API **não existe** em 4.7.2 — e o processo saiu com **exit 0** com o frame todo em fundo (**#255**) |
| **C** | `ShaderMaterial` sem canal custom: cinza chapado, fase de `VERTEX.z` | 0 | **0** | **0** | **0,0180** | controle: a régua **se move** (0,0180) sem que nenhum balde de cor encha — os baldes não são ruído |
| **D** | `StandardMaterial3D` + `vertex_color_use_as_albedo = true`, sem shader | 0 | **1 729** | **885** | **0,0000** | a idade na cor tem portante **sem shader nenhum** — e o vento não tem |

As três linhas literais que sustentam a tabela, do mesmo log:

```
S33SH arm=A instancias=400 custom=1 cores=1
S33SH arm=A camera=@Camera3D@4:<Camera3D#34007418327> vis=true count=400 desenhadas=400 aabb=<null>
S33SH arm=A tam=960x540 amostras=115200 vermelho=1745 verde=1061 frac_mudou=0.0100
```

**O que a perna adota, com isso: o braço A.** Um material por espécie com `INSTANCE_CUSTOM` carregando
`r` = fase do vento e `g` = tom da idade, com `use_custom_data` **desligado** na base
(`9680fea:src/rendering/vegetation_fx.gd:147`) e ligado nesta árvore em
[`vegetation_fx.gd:319`](../../src/rendering/vegetation_fx.gd#L319). Isso abre o **#252**
pelo lado certo: a cor por planta deixa de ser uma escolha entre shader e material, e passa a ser um canal
que o desenhador escreve **junto** com o transform, uma vez por mudança, sem tocar `instance_count`.

Duas coisas o spike **não** compra, e é preciso escrever assim para a folha não virar promessa. (1) Os
quatro braços ligaram `use_colors` **e** `use_custom_data` juntos, então nada aqui diz o que acontece quando
os dois canais alimentam o mesmo albedo — o braço A não usa a cor do `MultiMesh` (usa a do custom), e o D
não usa o custom. A perna adota **A com `use_colors = false`** e a checagem `tom_vem_de_canal_unico` morde
se alguém ligar os dois. (2) O preço real do `ShaderMaterial` por pool — compilação, troca de material — não
foi colhido aqui; os `frac_mudou` são pixels, não µs.

E o achado que vale mais que a tabela: **o primeiro braço A deu `vermelho=0 verde=0 frac_mudou=0,0000` com
`SHADER ERROR=0` e `exit=0`**, com os dois PNGs 100 % `(5,8,5)` a 1280 × 720. Não era "não há cor": era a
cena montada dentro de `_initialize()`, os nós **fora** da árvore, a câmera nunca `current`, o frame puro
fundo — e a régua de pixels imprimindo um zero honesto para uma cena que nunca foi desenhada. A testemunha
que nomeou a causa foi uma linha de cena (`_estado()`, com `camera=@Camera3D@4 … vis=true desenhadas=400`)
e não uma hipótese nova. É o **#258**, e é regra de instrumento da casa: **sonda com janela imprime a cena
antes de imprimir o pixel.**

## 6. Idade: o portador que faltava e o "x" do dono

Medido na base: nenhuma linha da perna 30 grava idade. `clock.tick` é gravado no save
([`main.gd:1171`](../../src/main.gd#L1171)) e restaurado em `9680fea:src/main.gd:1319` — hoje
[`:1331`](../../src/main.gd#L1331); o caminho do load chamava `vegetation.clear()` +
`vegetation.plantar_boot()` em `9680fea:src/main.gd:1236-1237`, hoje
[`:1248-1249`](../../src/main.gd#L1248-L1249) — **antes** da restauração; e `_pôr()` zerava `_age[i]` em
`9680fea:src/world/vegetation.gd:655`, inclusive no `set_block` que replanta. Resultado no rodapé de uma corrida da 30: **10 568** passos de simulação com toda planta nascendo
em zero — o vale é jovem para sempre, e "depois de x tempo vai evoluindo" só vale dentro da sessão.

A porta já existia e não foi reescrita: `age_at(i)` vivia em `9680fea:src/world/vegetation.gd:751`, hoje
[`:1708`](../../src/world/vegetation.gd#L1708), e é a leitura pública; `ground_at(i)` vivia em
`9680fea:src/world/vegetation.gd:758`, hoje [`:1741`](../../src/world/vegetation.gd#L1741), e é a altura do
chão **sob** a copa (o `surface_height` devolve o topo da copa, e a 30 pagou esse achado como **#206**). A
terceira porta é nova e é o §6b: `base_y(i)` ([`:1749`](../../src/world/vegetation.gd#L1749)) — o
carimbo de **onde a folha pisa**, que o desenhador não pode deduzir porque não segura referência ao mundo. O que entrou é o carimbo no plantio, e o
"x" do dono virou aritmética do relógio da casa e não parede:

- `plantar_boot()` e o `clear()`+replanta do load passam a receber a idade do mundo por argumento
  ([`main.gd:1249`](../../src/main.gd#L1249) lê `d["tick"]`, **não** `clock.tick`, porque a restauração vem
  mais abaixo — o mesmo número, pela mesma porta). A conta é `_idade_do_boot()`
  ([`:1476`](../../src/world/vegetation.gd#L1476)): sorteio entre `min(CRESCER_PASSOS[sp], teto)` e
  `teto = min(VIDA_PASSOS[sp] - 1, tick_de_mundo)`.
- **A fórmula publicada aqui estava errada e o gate é quem viu** — é o **#264**. Ela escrevia
  `idade = min(VIDA_PASSOS[sp], tick // AMOSTRAS_DA_COLUNA)` com a cota de amostragem (`96` em
  `9680fea:src/world/vegetation.gd:50`, hoje [`:107`](../../src/world/vegetation.gd#L107), sobre 16 384
  colunas ≈ 170 passos — o número que o comentário de `9680fea:src/world/vegetation.gd:179`, hoje
  [`:379`](../../src/world/vegetation.gd#L379), já declarava). Para `tick = 10 568` isso devolve **62**, e 62
  está abaixo do `CRESCER_PASSOS` **mais baixo** das dez espécies (o piso lido pelo gate é **140**) — ou
  seja: estágio 0 para sempre, exatamente o *"não evolui"* que o dono descreveu. O erro é de **unidade**:
  `clock.tick` já é passo de 20 Hz, a mesma grandeza das duas tabelas; a cadência diz com que frequência a
  coluna é **olhada**, não com que idade ela nasce. Nenhuma conversão cabe entre elas.
- O estágio **vem da idade** na entrada ([`_estagio_da_idade()`](../../src/world/vegetation.gd#L1455)), então o
  dono vê o que pediu: *"ele ja nascer com x tamanho pra estimar idade dele"*. `TINTA[estagio]` já é escala;
  nasce adulta quem tem idade para isso.
- A cor acompanha a idade pelo canal do §5 (`INSTANCE_CUSTOM.g`), e **não** por escala, porque escala é o
  tamanho e tamanho é o que o `chao_plantado` do **#253** confere.

O que a checagem `idade do boot segue o tempo do mundo` devolve na árvore do carimbo
(`docs/evidence/vegetacao-modelada-33/_gate33_nenufar_restaurado.log`):

```
OK idade do boot segue o tempo do mundo piso_crescer=140 teto_vida=6999 | carimbo: tick=300 postas=2500
vivas=2500 idade=[180..300] maduro: tick=10568 postas=2500 vivas=2500 idade=[150..6995] | novo(tick 0):
minima_lida=150 postas=2500
```

As três leituras separam as três premissas: o **teto** limita pelo mundo (`tick=300` → `max=300`, nunca
acima), o **piso** existe (`min=150` com `tick 0`, donde o campo novo continua colonizável — sem piso o
adulto some e `_espalhar` morre) e o **parâmetro chegou** ao estado (`tick_de_mundo` devolvido na saída é o
que foi passado — sem essa cláusula, um `plantar_boot()` sem argumento deixaria os dois braços em tick zero
e o teto de 300 ficaria verde por constante).

O fork e o número que reabre cada braço estão no §11. O que **não** é fork: nenhuma mudança em
`CRESCER_PASSOS`, `VIDA_PASSOS` ou `ESTAGIOS` — o ciclo da 30 passou no gate dela e mexer nele é o "melhorar
o que já passou" vetado.

## 7. Ripária por classe de água: o portador é o rio, e a lagoa não existe

Instrumento `_veg32_deep.gd`, log `v33_classe_agua.log`:

```
CANAL band>=0=1540  molhada=3584  molhada_em_canal=1540  molhada_sem_canal=2044
MARGEM_SECA=539  dela com GRAMA no topo=166  -> beira de rio=166  beira de lago/mar=0
MARGEM GRAMA com agua PARADA vizinha (pergunta afirmativa)=0
AGUA POR CLASSE rio=1540 mar=2044 lagoa=0   PROFUNDA(>=2 celulas) rio=215 mar=1898 lagoa=0
PLANO_DA_AGUA(forada do canal, quarto de celula) 27.00=2044
BAND 0=21 1=26 2=370 3=1123 4=0 5=0 6=0
FLOW(x0,125) 0=0 1=23 2=3 3=3 4=1 5=1 6=0 7=1509
MARGEM_TOPO por id: { 1: 166, 7: 13, 3: 3, 5: 210, 4: 147 }
AGUA_PARADA_FORA_DO_CANAL por bioma (0 frozen 1 arid 2 temperate 3 wetland)=[0, 0, 0, 2044]
TOPO por id (1 GRASS 2 DIRT 3 STONE 4 SAND 5 SNOW 6 WOOD 7 LEAVES): { 4: 2522, 1: 7960, 7: 929, 3: 60, 5: 4913 }
```

Traduzido em decisão, sem adjetivo: **"rio" tem portador** (`river_band(x, z) >= 0` — 1 540 colunas, com a
distribuição da faixa `BAND 0=21 1=26 2=370 3=1123` e a correnteza legível: `FLOW … 7=1509`, ou 1 509 de
1 540 na célula de fluxo máxima); **"mar" tem portador** (`molhada_sem_canal=2044`, tudo no plano 27, tudo
wetland); **"lagoa" não tem** (`lagoa=0`, `AGUA_PARADA_FORA_DO_CANAL=[0,0,0,2044]` — as 2 044 são o mar). E
a cláusula literal do dono — bloco de **terra com grama** tocando água — tem portador seco: das 539 colunas
de margem seca, **166** têm GRAMA no topo (`beira de rio=166`, `beira de lago/mar=0`).

Então a regra ripária desta perna é:

- **na borda do canal** (`river_band(x, z) >= 0` e coluna seca em cima) → `taipa` (bambu). Medido:
  `TAIPA dentro_band=0 encostada=167 -> soma=167`. O `dentro_band=0` é a aritmética da pergunta — dentro do
  canal a coluna está molhada e o predicado pede solo —, e os 167 são a margem encostada, quase os mesmos
  166 da grama: **a taipa mora na beira, não na água**.
- **em cima da lâmina rasa à vista** (`water_cells_at(x, z) == 1` **e** o plano da água acima do topo
  do terreno) → `nenufar`. Medido no censo de relevo: `NENUFAR no_canal=1325 fora_do_canal=146 ->
  soma=1471`. Os 146 fora do canal são a lâmina parada do mar raso e das poças de banco — é o que a casa tem
  **hoje** no lugar da lagoa, e a cláusula da lagoa entra por esse predicado, não por bloco novo: se a
  26/29 um dia afundar uma cuba, o nenufar já tem onde nascer.
  A metade "**à vista**" não era hipótese e virou código: das **1 471** colunas com lâmina de uma célula,
  **18 (1,2 %)** têm o plano tampado por um bloco sólido — `lamina1=1471 a_vista=1453 tampada=18
  pior_folga=-10.120`, com a coluna `40,9` aberta célula a célula em `grama 30 / água 31 / ar 32 / pedra 33`
  (**#263**, §6b do [readback](../evidence/vegetacao-modelada-33/readback.md)). O reconstrutor do campo
  desce até a primeira célula de água e **não** para no primeiro sólido de propósito
  ([`voxel_world.gd:313-318`](../../src/world/voxel_world.gd#L313-L318)), então `water_surface_y()` pode
  devolver um plano **abaixo** do terreno. O conserto entra no estado — a aptidão exige a lâmina à vista
  ([`vegetation.gd:1224-1225`](../../src/world/vegetation.gd#L1224-L1225)) — e não numa guarda do desenhador, porque a
  folha nasceria dentro da pedra.
- **na clareira úmida** → `flor` (`FLOR ok=217`, com a testemunha da faixa `abaixo_da_faixa=6882
  acima=98` — a umidade é o que limita, não o solo) e, **com sombra do vizinho**, `cogumelo`. Medido:
  `COGUMELO umid>=150: frozen=0 temperate=6 wetland=0` contra `SOMBRA_DO_VIZINHO=613`.

Essas duas linhas de cogumelo são o **#251** com número: a copa é lida pelo pilar da **própria** coluna
([`vegetation.gd:994-999`](../../src/world/vegetation.gd#L994-L999)) e a coroa que faz sombra no trecho ao
lado não entra nela. `COPA lida pelo estado colunas=929` — o mesmo `7: 929` do topo de LEAVES no censo de
relevo — contra 613 colunas secas de solo de capim que **têm** sombra vizinha. A perna escreve a sombra do
vizinho como pergunta explícita no `_ler_ambiente` e o gate confere os dois números separados, porque se um
deles for igual ao outro a regra virou duplicata.

`APTAS pela regra embarcada (_recusa_motivo==REC_OK): capim=2543 samambaia=20 junco=3307 musso=6303`. As
quatro espécies que já existem têm 12 173 colunas aptas e uma população de boot de 2 500; `samambaia=20` é
o número honesto de uma espécie que quase não tem niche neste mundo (a pauta 30 já tinha medido
`samambaia=0` em duas janelas). Esta perna **não** infla a samambaia para ela parecer viva: o teto dela vem
do portador, com folga pequena (§9), e o que a reabre está no §11.

## 8. Vento no vertex, não no `_transforme`

A restrição não é estética, é o contrato do pop-in que pousou na 30b: **capacidade nasce no teto e nunca é
reescrita** ([`vegetation_fx.gd:339`](../../src/rendering/vegetation_fx.gd#L339), com a guarda de derivação
em [`:475`](../../src/rendering/vegetation_fx.gd#L475)), e o que varia por quadro é
`visible_instance_count`, escrito **depois** dos transform ([`:473`](../../src/rendering/vegetation_fx.gd#L473)).
Animar no CPU seria escrever `Transform3D` por planta por quadro — sobre a população de boot medida
(`B32 soma_pop=2500`) e o teto proposto (15 184) — no mesmo caminho que hoje custa 5,8–10,1 ms por quadro
**de só mudança**. Então:

- **O que vai para o GPU**: a oscilação. `curvatura = max(VERTEX.y, 0.0)` ao quadrado
  (braço A) é o que faz a base ficar e a ponta mexer, e como vem do **vértice da malha `.glb`**, funciona
  para as 10 geometrias sem nenhuma tabela por espécie. A fase vem de `INSTANCE_CUSTOM.r`, derivada da
  **coluna** (estável entre quadros), não do `VERTEX.z` — o braço C mostra por quê: com fase geométrica as
  400 instâncias balançam em uníssono, e `frac_mudou` sobe (0,0180) exatamente igual.
- **O que fica no CPU, e só quando muda**: posição, escala de estágio e o **tom** do `INSTANCE_CUSTOM`. Os
  três moram no mesmo `_grava()` que já existe, pagos pela mesma janela que a 30b fechou em
  `realocacoes=0 riscados=0 reescritos=0`.
- **Onde não entra**: `ShadersGLES3`/`Environment` nenhum, `GPUParticles3D` nenhum, nem leitura de tela. É
  um `spatial` de `vertex()`+`fragment()` com um `uniform float vento`, o segundo `.gdshader` da casa se a
  Fase 2 da 23 contar o seu — e aqui a contagem importa porque o §3.1 da 23 conditionava a discussão do
  formato de arquivo a "mais de um `.gdshader`". Esta perna escreve o material como **constante `.gd`**
  (o precedente é a própria 23: `water_surface.gd` emite o código do shader como string), então
  arquivos `.gdshader`: **0 antes, 0 depois**. Se a perna mudar de ideia e cair em `.gdshader`, é o §3.1 da
  23 que reabre, com essa frase.

O que "simpels" quer dizer, neste desenho: **uma** função de fase, **uma** constante de amplitude,
**um** uniform. Sem vento por bioma, sem rajada, sem interação com o jogador — nada disso tem portador
medido hoje e o `Weather` da Fase 2 da 23 é dono do clima, não o mato.

## 9. Custo: teto por espécie, RAM, triângulos, e a razão contra hoje

Instrumento `_veg33_base.gd`, log `v33_base_boot.log`. A tabela de tetos **não** é digitada: o instrumento
soma `(espécie, teto, triângulos da malha .glb)` e imprime o resultado — a versão anterior somava à mão e
usava os 2 triângulos do `ground_grass` **rejeitado** no lugar dos 16 do `plant_bushSmall`, o que dava
`tri_pior_caso=410400` em vez de **500000**. É a face do **#60** dentro de um instrumento próprio e paga
com a régua, não com a revisão de olho.

```
B sp=1 tri_malha=6 pop_boot=645 tri_em_cena=3870
B sp=2 tri_malha=8 pop_boot=5   tri_em_cena=40
B sp=3 tri_malha=4 pop_boot=864 tri_em_cena=3456
B sp=4 tri_malha=2 pop_boot=986 tri_em_cena=1972
B32 soma_pop=2500 soma_tri=9338 teto_publicado=4096
B32 boot varridas=4969 postas=2500 us=133659 us_por_varridura=26.90
B32 hoje pools=4 instancias=16384 tri_em_cena=9338 ram_kib=768
B33 proposta pools=10 instancias=15184 tri_pior_caso=500000 ram_kib=949
B33 mix_boot_pop=2500 mix_boot_tri=67024 razao_vs_hoje=7.18
```

| espécie | portador medido | teto proposto | tri/instância | `.glb` |
| --- | --- | --- | --- | --- |
| 1 capim | `APTAS capim=2543` | 2 600 | 36 | `grass_leafs` |
| 2 samambaia | `APTAS samambaia=20` | 32 | 76 | `crops_leafsStageA` |
| 3 junco | `APTAS junco=3307` | 3 400 | 32 | `plant_flatTall` |
| 4 musso | `APTAS musso=6303` | 6 400 | 16 | `plant_bushSmall` |
| 5 flor vermelha | `FLOR ok=217` ÷ 3 cores | 128 | 76 | `flower_redA` |
| 6 flor amarela | idem | 128 | 76 | `flower_yellowA` |
| 7 flor roxa | idem | 128 | 76 | `flower_purpleA` |
| 8 taipa | `TAIPA encostada=167` | 192 | 276 | `crops_bambooStageA` |
| 9 cogumelo | `SOMBRA_DO_VIZINHO=613` | 640 | 48 | `mushroom_tan` |
| 10 nenufar | `NENUFAR soma=1471` | 1 536 | 52 | `lily_small` |

Cada teto é o portador arredondado para cima com folga, **nenhum** é o `TETO_POR_ESPECIE = 4096` da 30
copiado dez vezes — e é isso que faz a proposta ter **menos** instâncias que hoje (15 184 contra 16 384) e
**mais** RAM: `ram_kib=949` contra `768`, porque o canal custom custa **16 B por instância** além dos 48 B
do transform. O preço do §5 é esse: 181 KiB para ter vento e cor. O comentário de
`9680fea:src/rendering/vegetation_fx.gd:152` publicava `786 KiB` para a conta 4 × 4 096 × 48 B, que é
**786 432 B = 768 KiB** — **#248**, **pago** por esta perna: a linha viva
([`:97-99`](../../src/rendering/vegetation_fx.gd#L97-L99)) escreve os dois portes como constantes
([`:100-101`](../../src/rendering/vegetation_fx.gd#L100-L101)) e a régua do `ram_kib` é medida pela sonda,
não digitada.

**Triângulos, com a referência marcada como referência.** Hoje a flora desenha `9 338` tri (população de
boot). Com a malha `.glb` e **a mesma população**, desenha `67 024` — **×7,18**. Com os dez pools cheios até
o teto, `500 000`. Para dimensionar, a malha do **mundo** neste projeto é **219 696** triângulos
([`af_bakeoff.gd` `REF_TRIANGLES`](../../tests/af_bakeoff.gd#L73), número do pin da perna 29, `a9d6c62`,
**não** re-medido nesta árvore) — mas essa régua **não vê a flora**: `triangle_count()` percorre `chunks` e
nada mais, e é o **#204** que a pauta 30 abriu. Então o número de triângulos de planta não tem testemunha
hoje em nenhum gate da casa, e a checagem `tri_de_flora_tem_testemunha` (§10) existe para isso.

O que isso decide sobre a perna, dito antes do código: a GPU desta máquina (RX 9060 XT) não é o gargalo
provável em 500 mil triângulos de plantas, e a pauta **não** publica isso como medida — não há corrida
nessa árvore. O gargalo provável é o caminho que a casa já mede: `us_por_quadro` do desenhador na janela.
A régua então é a sonda com janela (§10, braço `vento`), com o par `pior_us` / `us_por_quadro` lido **dentro**
do fatiamento, que é a lição do **#246**. Se `pior_us` passar da janela de 33 300 µs com a flora cheia, o
LOD do §11 reabre com número.

E o custo do boot, que a palavra "boot" nunca teve (**#249**): `varridas=4969 postas=2500 us=133659
us_por_varridura=26.90`, corrido **duas vezes** meia hora apartada — `133125 / 26.79` e `133659 / 26.90`.
O mesmo número. Isso é o chão contra o qual a perna propõe qualquer aumento de `BOOT_PLANTAS`: 26,9 µs por
coluna varrida.

## 10. O gate: runner da própria perna, censo em 24, e a cláusula do "sem shader não é prova"

O gate mora no runner que a 30 criou — [`tests/vegetation_world_test.gd`](../../tests/vegetation_world_test.gd),
`EXPECTED_CHECKS: int = 24` em `d2e9332:tests/vegetation_world_test.gd:118` (na árvore do pouso a constante
está em [`:229`](../../tests/vegetation_world_test.gd#L229) e vale **39**, §10 abaixo) — porque a 30 abriu a
precedente de runner próprio para flora e as outras frentes estão escrevendo o `aether_reactions_test.gd`.
A perna já subiu o censo **três vezes** e cada elo tem corrida: **21 → 22** com
`idade do boot segue o tempo do mundo` (`piso_crescer=140 teto_vida=6999 | carimbo: idade=[180..300]`),
**22 → 23** com `ordem da aptidao da coluna propria` (`colunas=16384/16384 sem_vence=0
especies_com_nicho=10/10 esmagadas=-`) e **23 → 24** com `nenufar pisa o plano da agua`
(`ninfas=319 censo=319 fora_do_plano=0 na_lama=0 folga=0.880..0.880`). As três têm vermelho antes do
conserto e mutante depois, no §6/§6b do
[readback](../evidence/vegetacao-modelada-33/readback.md).

A proposta do desenhador é **24 → 36**: mais doze checagens, cada uma com o número que a decide, cada uma
capaz de falhar pelo motivo certo.

| # | checagem | o que assere, com o número | como se prova capaz de falhar |
| --- | --- | --- | --- |
| 1 | `assets_estao_no_git` | os 11 `.glb` em `assets/vegetation/`, cada um com `.import` ao lado, `git ls-files` contando **11** | roda na árvore antes da instalação: 0/11 |
| 2 | `proveniencia_bate_por_arquivo` | SHA-256 de cada arquivo do disco **igual** ao do `../vegetation-provenance.md`, `iguais=11` | um byte trocado em um arquivo → `iguais=10` |
| 3 | `malha_vem_de_glb_e_nao_de_quad` | `_malha(sp).get_surface_count()` igual ao `surf=` medido do asset (ex. junco `surf=1`, nenufar `surf=2`) | deixar o procedural num pool → `surf=1` contra `surf=2` |
| 4 | `chao_plantado` | o vértice mais baixo **da instância** fica ≤ topo do bloco (`y=-0,05` do §3), 0 flutuantes em N amostras | ignorar o offset do nó (#253) → `flutuando=N` |
| 5 | `instancias_tem_teto_por_especie` | `sum(teto) = 15184`, `alem_teto=0`, nenhuma espécie com teto herdado de 4096 | copiar `TETO_POR_ESPECIE` para os 10 pools → `instancias=40960` |
| 6 | `canal_custom_paga_ram` | `ram_kib` derivado por `count × (48+16)`, dentro de ±1 do publicado (949) | ligar `use_custom_data` sem reescrever o comentário → número da folha ≠ número do nó |
| 7 | `tom_vem_de_canal_unico` | exatamente **um** dos dois canais de cor ativo por material (`use_colors=false`, custom `=true`) | ligar os dois → vermelho com o nome do canal em conflito (**#252**) |
| 8 | `idade_sobrevive_ao_load` | plantas vindas do caminho de load com `age_at(i) > 0` quando `d["tick"] > 0`, `com_idade=2500/2500` | o **#250** está pago no **boot** (checagem 22, `idade=[180..300]`) e ainda **não** no load: um `plantar_boot()` que volte a rodar antes da restauração do `tick` devolve `com_idade=0`. O braço com slot de save próprio é o débito **#247** |
| 9 | `nasce_com_tamanho_da_idade` | estágio lido da idade batel com `CRESCER_PASSOS`, `discrepantes=0` | plantar com carimbo e estágio fixo 0 → `discrepantes=N` |
| 10 | `riparia_exige_portador` | taipa só com `river_band >= 0` ou encostada; nenufar só com `water_cells_at == 1`; **0** fora do portador | plantar nenufar em seco → `fora_do_portador=…` |
| 11 | `sombra_do_vizinho_tem_numero` | `copa_propria` ≠ `sombra_vizinha` (929 vs 613 medidos) e o cogumelo responde pelo **segundo** | trocar os dois predicados → igualdade, e a checagem morde (**#251**) |
| 12 | `tri_de_flora_tem_testemunha` | soma de `tri_malha × vivos` exposta em `diagnostics()`, comparada ao teto do §9 | nenhuma chave nova → `-1` e a asserção cai (**#204**) |

**A cláusula que nenhuma checagem daqui substitui**: headless não exercita o `RenderingDevice`, então
**nenhuma** corrida da suíte pode afirmar que o shader compila, que o `INSTANCE_CUSTOM` chega ao
`fragment()` ou que o vento se move. O §5 é a única prova disso na perna, e a forma dele é a do contrato
da casa: sonda **com janela**, dois PNGs do mesmo enquadramento em instantes diferentes de `TIME`, baldes
de cor e `frac_mudou`, **e a linha de cena impressa antes do pixel** (**#258**). O gate da perna publica,
além das doze:

- `vento_e_tom_em_janela` — os braços A/C/D re-corridos na árvore do desenhador com as malhas `.glb`, com o
  par `vermelho`/`verde` **não-zero** em A e D, `frac_mudou` **não-zero** em A e C e **zero** em D,
  `SHADER ERROR` **0** nos três, e `SCRIPT ERROR` **0**. Vermelho em A com `SHADER ERROR ≥ 1` é o motivo
  nomeado, não a ausência de cor.
- `shaders_error_falha_a_sonda` — o braço B re-corrido **de propósito** como controle negativo: o log tem
  de sair **vermelho pela contagem de `SHADER ERROR`** mesmo com `exit=0` do processo. Sem esta checagem o
  gate leria "nenhum shader desenhado" como "shader ok" — é o **#255** pago pela própria existência do braço.

E a régua que a casa cobra em todo pouso: as seis corridas deste arquivo — banco, carga, **instalado**,
classe de água, portadores e base — re-corridas na árvore do código, porque os portadores mudam com a
regra nova (§7) e um número de pauta transportado para o pouso sem re-corrida é o **#28** na forma mais
fácil de ver.

## 11. O fork com o número que reabre cada braço

| Assunto | **A** (escolhido) | **B** (rejeitado) | O que reabre B |
| --- | --- | --- | --- |
| Portante da cor/tom | `INSTANCE_CUSTOM` (`use_custom_data = true`), 16 B/instância — braço A do §5, `vermelho=1745 verde=1061` | `set_instance_color` + `vertex_color_use_as_albedo` — braço D, `vermelho=1729 verde=885`, mas `frac_mudou=0,0000` | se o custom precisar carregar uma **terceira** grandeza e faltar canal, D volta como portante da cor e o custom fica só com a fase |
| Vento | vertex shader com fase por instância (A) | reescrever transform no `_grava()` | medido em janela: `pior_us` do desenhador acima da janela de 33 300 µs **com** o shader desligado — então o problema não é o shader |
| Idade no load | replantar **depois** da restauração do `tick` ([`main.gd:1331`](../../src/main.gd#L1331)) com carimbo de idade derivado | carimbar idade determinística por **coluna** (hash da semente), independente do tick | se o par de saves do dono divergir em censo por causa da ordem das linhas, a (b) volta e o custo é o `us_por_varridura=26,90` do §9 subir |
| "lagoa" do dono | `water_cells_at == 1` no mar raso e nas poças de banco (146 colunas) — portador real | nova classe de água no gerador, `GEN_VERSION` subindo de novo | **nunca** por esta perna: `GEN_VERSION` é portão de load ([`main.gd:1198-1200`](../../src/main.gd#L1198-L1200)) e mexer nele recusa todos os saves existentes. Se a lagoa vier, vem por pauta de mundo, não de flora |
| População da samambaia | teto 32 (portador 20, folga ×1,6) | inflar para as 1 113 colunas de copa temperada | quando o **#251** fechar: sombra do vizinho é o predicado que falta, e aí o portador dela é o número que re-deriva o teto, não a copa própria |
| Cheio dos pools | 15 184 instâncias de teto, 67 024 tri na população de hoje | LOD por distância / cota por anel | `pior_us` **em janela** passando 33 300 µs com a flora no teto, medido dentro do fatiamento (#246) |

## 12. Fila, write-set e consequências de versão

**Fila.** A serializada continua **22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 31 → 28 → 13** e esta perna não
pega elo novo por decisão dela: é perna de **defeito/qualidade** sobre peça já pousada — como a 19, a 29 e a
30b —, aberta porque o dono apontou o mato feio e mandou modelar. O elo **30** saiu da frente
(`7df37d5` → `4f11241`), e a 33 herda exatamente a árvore dele. O preço aceito, com a direção certa: **a 18,
a 20, a 31 e a 27 re-romam o gate na árvore deste pouso**, porque todas passam por
[`src/world/vegetation.gd`](../../src/world/vegetation.gd) (a porta `colher()` é da 31) ou por
`src/main.gd` — e mover fila é palavra do dono, registrado em [`AGENTS.md`](../../AGENTS.md) antes da linha.

**Write-set lido em arquivo, não em intenção.** `src/rendering/vegetation_fx.gd` (malha `.glb`, o canal
custom, `use_custom_data`, o material com shader, `diagnostics()` com as chaves novas, o comentário do
**#248**) e `src/world/vegetation.gd` (as tabelas por espécie crescendo de 5 → 11: `UMID_MIN/MAX`
[`180-181`](../../src/world/vegetation.gd#L180-L181), `BIOMAS_OK` [`190-202`](../../src/world/vegetation.gd#L190-L202),
`COPA_OK` [`225`](../../src/world/vegetation.gd#L225), `SOLO_OK` [`233-245`](../../src/world/vegetation.gd#L233-L245),
`CRESCER_PASSOS`/`VIDA_PASSOS` [`164-165`](../../src/world/vegetation.gd#L164-L165) — **valores** novos para as
seis espécies novas, os quatro existentes intactos — mais o carimbo de idade em `_pôr()`
([`:1490`](../../src/world/vegetation.gd#L1490)), a ordem de aptidão (`ORDEM_APTIDAO`
[`92-95`](../../src/world/vegetation.gd#L92-L95)), a cláusula "à vista" da ninfa
([`:1224-1225`](../../src/world/vegetation.gd#L1224-L1225)), o carimbo do piso de desenho `_base[]` com o leitor
`base_y()` ([`:1749`](../../src/world/vegetation.gd#L1749)) e a sombra do vizinho em `_ler_ambiente()` —
**+58/−4** no estado e **+10/−6** no desenhador, que passa a montar o transform sobre o carimbo),
`tests/vegetation_world_test.gd` (as três checagens que já subiram o censo de 21 para **24** e mais as doze
do desenhador, até **36**),
`src/main.gd` **três** pontos no máximo (a ordem do replanta no load e, se necessário, uma chave de
diagnóstico), `assets/vegetation/` (11 `.glb` + 11 `.import`), [`../vegetation-provenance.md`](../vegetation-provenance.md),
[`../../THIRD_PARTY_LICENSES.md`](../../THIRD_PARTY_LICENSES.md) e [`README.md`](../../README.md).

**Não encosta**, e isso é verificável por `git diff --name-only`: `src/world/block_defs.gd` (nenhum id
novo — os `9…18` seguem reservados, `COUNT = 23`
([`:37`](../../src/world/block_defs.gd#L37)) não se move), `src/world/voxel_world.gd` (a flora não é
voxel), `src/world/world_gen.gd`, `src/ai/`, `native/`, `src/entities/wolf.gd`, `Channel.COUNT`
([`aether_field.gd:9`](../../src/world/aether_field.gd#L9) continua **3**), `FORMAT_VERSION`
([`tick_journal.gd:4`](../../src/persistence/tick_journal.gd#L4) continua **1**), `GEN_VERSION`
([`world_gen.gd:26`](../../src/world/world_gen.gd#L26)) e a projeção do `TickJournal`.

**Consequência de versão, declarada agora e não no commit.** Nada dos quatro portões muda — mas o **estado**
muda por uma razão e por outra não. A planta ganha idade no load, e idade não entra na projeção (o journal
projeta edições, lobos e crenças, não flora); então uma corrida com a flora modelada **reproduz** os hashes
publicados da mesma semente. O que **não** reproduz é o `state_hash` de sessões com crescimento diferente, e
isso já é verdade desde a 30 pelo mandato 3 (a simulação ao vivo não é determinística). Se um hash se mover
**sem** mudança de estado, o defeito é desta perna e a testemunha é o par de journal com e sem o replanta
carimbado.

**Fica escrito como débito, não como feito.** (1) `pior_us`/`us_por_quadro` do desenhador com os dez pools e
a malha `.glb` só existem depois da sonda — não há número hoje. (2) A **aeração** e a flora nunca foram vistas
na mesma janela; a sonda da 29 continua sem esse par. (3) O **#204** continua: nenhuma régua da casa conta
triângulo de planta, e o `tri_de_flora_tem_testemunha` é a primeira — ela vale na perna, não no `diagnostics()`
do mundo. (4) A contagem de renúncias do **#87** segue sem testemunha e não é desta folha.

## 13. Índice de furo aberto por esta folha, e como re-correr

A varredura antes de numerar, no costume da casa: `git grep -hoE '#2[0-9][0-9]'` sobre **138** refs
(locais e remotos), pelo **token**, conferida depois pelo **verbo**. O máximo que ela devolve é **#262**;
a folha do pouso da 30b parava em **#254**. Da tabela abaixo, **#255–#258** foram abertos pelas passadas
anteriores desta folha e **#263–#265** por esta — e o buraco **#259–#262** no meio tem nome: `#259` e `#260`
são da perna 32, e o número que esta ficha carregava antes era **#261**, que virou **#263** com a colisão
medida, porque `feat/relogio-clima-ceu-32` tomou **#261** e **#262** no próprio pouso em `47e293e`
(2026-12-02 23:58), três horas e meia depois da varredura que declarou a faixa livre. É a face do costume
que o registro de 2026-11-26 nomeou — **índice de furo é namespace móvel, e a varredura que o declara
livre é foto** — e as duas mãos nunca se viram. Nenhum número desta folha foi escolhido de cabeça.

**A re-corrida da varredura, na árvore deste pouso** (`merge dd33348`), com o comando e a contagem:
`git for-each-ref --format='%(refname)' refs/heads refs/remotes` devolve **138** refs e
`git grep -h -o -E '#2(6[6-9]|7[0-2])\b' <138 refs> -- '*.md'` devolve **#266 ×6, #267 ×2, #268 ×2,
#270 ×2, #271 ×4, #272 ×2** — e o `-l` por ref nomeia **dois** refs apenas (`refs/heads/feat/vegetacao-modelada-33`
e `refs/heads/main`, que é o merge desta folha) sobre **um** arquivo
([`readback.md`](../evidence/vegetacao-modelada-33/readback.md)): nenhum ref remoto carrega um só hit, porque a
perna nunca foi empurrada. **`#269` devolve zero em `*.md`** em todos os 138 refs e existe **três** vezes só em
[`src/rendering/vegetation_fx.gd`](../../src/rendering/vegetation_fx.gd) — é a ficha que esta linha escreve.
Fora de `docs/`, os **114** hits dos sete tokens caem todos em `src/`, `tests/` e nas cópias de instrumento da
pasta de evidência desta perna. O máximo que o índice carrega em qualquer ref é **#272**, e ele é desta folha.

Uma coisa a varredura obriga a escrever aqui, e não no commit: **`#268` chegou a duas famílias dentro da
própria perna.** A passada do estado e da cota (`11a5486`) fixou o número na cláusula
`portador <= cota < 2 × portador` da checagem 21 ([`tests/vegetation_world_test.gd:1471`](../../tests/vegetation_world_test.gd#L1471)),
e a passada do desenhador (`73a0a41`) escreveu `#268 / #270` para o albedo genérico do pacote
([`vegetation_fx.gd:28`](../../src/rendering/vegetation_fx.gd#L28)). As duas leituras continuam vivas e as duas
têm medida; esta tabela as descreve **nas duas linhas**, com o outro número ao lado onde o código o escreve, em
vez de renumerar um corpo já commitado — que é a pena do **#46/#47** (índice duplicado entre passadas) aplicada
por dentro: renumerar agora romperia a âncora de quem cita o número no teste.

| furo | o que é, com a medida | dono |
| --- | --- | --- |
| **#248** | `9680fea:src/rendering/vegetation_fx.gd:152` publica `786 KiB` para 4 × 4 096 × 48 B; a conta é **786 432 B = 768 KiB** (KB decimal lido como KiB binário) e a sonda mede `ram_kib=768` — **pago**: na árvore do pouso a linha é [`vegetation_fx.gd:99`](../../src/rendering/vegetation_fx.gd#L99) e o custo virou medido pela checagem `canal custom paga RAM` (`ram_kib=359 derivado=359 delta=0`, 5 744 × 64 B, [`:333`](../../src/rendering/vegetation_fx.gd#L333)) | esta perna (reescreve a linha) |
| **#249** | "boot" nunca teve testemunha de custo no plantio | **pago** por esta folha: `us=133659`, `us_por_varridura=26.90`, duas corridas |
| **#250** | nenhum portador de **idade do mundo**: o `_pôr()` da base zerava `_age[i]` (`9680fea:src/world/vegetation.gd:655`, assinatura em `:652`) e o boot roda antes da restauração do `tick` | esta perna §6 |
| **#251** | `COPA lida pelo estado colunas=929` contra `SOMBRA_DO_VIZINHO=613`: a coroa que sombreia o trecho ao lado não entra no pilar da própria coluna | esta perna §7 |
| **#252** | `com_canal_de_cor=0` em 11/11 e o canal da instância **duplamente** fechado na base (`9680fea:src/rendering/vegetation_fx.gd:146` e `:447`) | esta perna §5, com `use_custom_data` reaberto em [`vegetation_fx.gd:319`](../../src/rendering/vegetation_fx.gd#L319) |
| **#253** | duas sondas, a mesma malha, 0,05 m de divergência: `get_aabb()` cru (`y=0.00..0.14`) vs a caixa transformada pelo nó (`y=-0.05..0.09`) — e só a segunda é a que pousa no mundo | esta perna, com a régua `chao_plantado` |
| **#254** | `--check-only` **não** vê método inexistente: `get_material_count()`/`get_material_texture()` (API do Godot 3) passaram com exit 0 duas vezes, o erro apareceu em execução dentro de `_initialize` e o `SceneTree` seguiu vivo — **quatro** processos strandaram até o instrumento ganhar vigia de `process_frame`. É o **#216** com o mecanismo nomeado | a casa (instrumento); pago por esta folha com o vigia dentro do `_veg33_load.gd` |
| **#255** | **um `SHADER ERROR` não faz o processo falhar**: o braço B saiu com `exit=0`, `Shader compilation failed` no stdout e o frame todo em fundo (`vermelho=0 verde=0`). Um gate que confere exit code + pixels não-zero lê "não há shader" como "shader ok" | esta perna, com `shaders_error_falha_a_sonda` no gate |
| **#256** | não existe régua de volume para `MultiMeshInstance3D`: `aabb=<null>` em **4/4** braços (o `get("global_aabb")` do **#244**) e o fallback `get_aabb()` é caixa de tamanho zero — o par `count`/`desenhadas` por pool é a única testemunha | a passada que re-derivar o instrumento de janela |
| **#257** | o domínio **medido** do pré-gate: `--check-only` vê erro de **tipo** (exit 1, `Cannot assign a value of type "Vector2" as "Vector3"`, `.tools/_veg33_preparse.gd`) e **não** vê método inexistente (exit 0, #254). Um gate que só chama `--check-only` não cobre a API renomeada entre 3 e 4 | a casa (instrumento) |
| **#258** | cena montada dentro de `_initialize()` fica **fora** da árvore: `look_at` falha, a câmera nunca fica `current`, o frame é puro fundo, `exit=0` e `SCRIPT ERROR` 0; e `root.size` setado ali é ignorado (1280×720 contra 960×540 no caminho adiada). Régua de pixel imprimindo zero honesto para cena nunca desenhada | a casa (instrumento); pago por esta folha com `_estado()` **dentro** da sonda |
| **#263** | **18 de 1 471** colunas com lâmina de uma célula têm o plano de água tampado por um sólido (`lamina1=1471 a_vista=1453 tampada=18 pior_folga=-10.120`): o reconstrutor do campo desce até a primeira célula de água e **não** para no primeiro sólido, de propósito, então "tem lâmina" não implica "o nenufar vê o céu" | esta perna §7, com a cláusula `a vista` e a checagem `nenufar pisa o plano da agua` |
| **#264** | a fórmula do §6 dividia o relógio do mundo pela cadência de amostragem (`idade = min(VIDA_PASSOS[sp], tick // 96)`) quando `clock.tick` **já é** passo de 20 Hz: para o `tick=10 568` do rodapé devolvia **62**, abaixo do `CRESCER_PASSOS` mais baixo (**140**), ou seja, estágio **0** para sempre | esta perna §6, paga por `_idade_do_boot()` ([`:1476`](../../src/world/vegetation.gd#L1476)) |
| **#265** | `musso` é **chave viva** de `diagnostics()` — `SP_NOMES` ([`vegetation.gd:44`](../../src/world/vegetation.gd#L44)), a `NOMES` da base (`9680fea:src/rendering/vegetation_fx.gd:57`, hoje a tabela **não existe** e o desenhador lê `Vegetation.SP_NOMES[sp]` em [`vegetation_fx.gd:1013`](../../src/rendering/vegetation_fx.gd#L1013)), o F3 ([`hud.gd:280-282`](../../src/ui/hud.gd#L280-L282)) e a lista do gate ([`vegetation_world_test.gd:73`](../../tests/vegetation_world_test.gd#L73)) — e a régua de âncoras não vê que um rótulo reescrito perde a chave; o segundo membro da classe (`plão` por `plano`, só comentário) é pago por esta folha | a casa (nome publicado); a ficha com o write-set é desta passada |
| **#266** | **o tick do load é invisível para o mundo velho**: `_idade_do_boot()` ([`vegetation.gd:1476-1480`](../../src/world/vegetation.gd#L1476)) faz `teto = min(VIDA_PASSOS[sp] - 1, tick)` — **limita**, nunca levanta — e `max(VIDA_PASSOS) - 1 = 6999` fica abaixo dos `10 568` passos de `TICK_VELHO`. O mutante que ignorava o disco saiu **verde** (`v33_gate36_mut_loadtick0_velho.log`: `36 checagens 0 falhas`), porque `idade=[150..6995]` é a mesma caixa com e sem o carimbo | **pago** por esta folha: a checagem 24 virou **par** (`TICK_VELHO` × `TICK_CARIMBO`), o lado novo morde (`[180..300]`, `par_diferente=false`) e a cláusula que decide passou a ser a **diferença**. Um `TICK_VELHO` abaixo de **6999** reabre o braço simples, e o número que nomeia a fronteira é esse. Fecha a face do **#250** que restava no disco (**#247**) |
| **#267** | **`613` e `_sombra_vizinha` não são a mesma pergunta**: o `613` do §7 veio do instrumento (`_veg33_carriers.gd:110-120` — "o bloco no **topo da coluna vizinha** é LEAVES/WOOD?", `surface_height` do vizinho), enquanto o predicado que a cláusula consulta varre `JANELA_SOMBRA = 5` voxéis acima do **próprio** chão ([`vegetation.gd:1290-1301`](../../src/world/vegetation.gd#L1290)). No mesmo conjunto (seca ∧ solo do capim) os dois devolvem **613** e **281**, e a folha publicava um como se fosse o outro | **pago** por esta folha: o gate imprime os três na mesma linha — `v33_gate36_verde.log`: `copa_propria=929 \| vizinho_pelo_instrumento_do_dossie=613 (o 613 do §7) vizinho_pelo_estado_em_solo_de_capim=281 (o que a clausula usa) … sombra_vizinha_toda=1170`. O que é constante é a **diferença entre as duas perguntas**, não o número: no pin do pouso (`pin33m_vegetacao_runner.log`) a mesma linha dá `copa_propria=929`, `1361` pelo instrumento e `1014` pelo estado — a flora modelada mudou a população, a cláusula continua lendo o **1014** (≤ 640 de cota do cogumelo re-derivada a cada censo) e o `281` velho é a leitura da árvore de `11a5486` |
| **#268** | **duas faces, ambas medidas dentro da mesma perna.** (a) *cota*: copiar o `TETO_POR_ESPECIE = 4096` da 30 para os dez pools daria **40 960** vagas com a checagem 9 **verde** — ela só soma — e o teto herdado não deriva do estado; a cláusula `portador <= cota < 2 × portador` ([`vegetation_world_test.gd:1471`](../../tests/vegetation_world_test.gd#L1471)) foi escrita com a samambaia cotada em **32** contra um portador de **312**. (b) *cor*: o pacote CC0 vem **sem textura** (`tex=0` em 26 de 26, §2) e a única cor que carrega é um menta genérico **compartilhado** — `(0.451, 0.929, 0.863)` linear, medido superfície a superfície em `_veg33_oque_e.gd` ([`vegetation_fx.gd:28-34`](../../src/rendering/vegetation_fx.gd#L28)) — que é literalmente o copiaço de uma cor só da queixa do dono | esta perna §7/§9 pela face (a) e §5 pela face (b); as duas famílias continuam vivas no corpo commitado (`11a5486` e `73a0a41`) e esta tabela as descreve **sem renumerar** |
| **#269** | o `COLOR` de vértice é consumido como **linear** pelo `fragment()`, mas `FOLHA` é tom de paleta escrito em sRGB: assar cru dá folha **quase branca** ao sol, e o albedo do pacote já chega linear (`baseColorFactor` do glTF) e passa cru — duas matemáticas no mesmo canal ([`vegetation_fx.gd:35-38`](../../src/rendering/vegetation_fx.gd#L35), a linha viva em [`:672`](../../src/rendering/vegetation_fx.gd#L672)). **Zero hits em `*.md` nos 138 refs** antes desta linha, apesar de o código carregá-la — é a ficha que o parágrafo acima escreve | esta perna §5; a régua é a 29 mordendo por mutação: **M-A** troca só a condicional do `:672` e a checagem cai pelas duas cláusulas (`genericas_vivas=1184 cores_distintas=8`), com o braço cru arquivado como controle |
| **#270** | `genericas_vivas == 0` — nenhum vértice **sobrou** num dos três `CANAIS_GENERICOS` depois da troca ([`vegetation_world_test.gd:2003`](../../tests/vegetation_world_test.gd#L2003)). O par `cores_distintas >= pools` (**piso=10**) existe porque um `FOLHA` todo igual zeraria a genérica e devolveria o copiaço pela porta do adversário | esta perna §9, com o verde `pools=10 genericas_vivas=0 cores_distintas=12` e o vermelho de M-A |
| **#271** | o `.glb` cru tem **14–55 cm** de altura real e a relva desaparecia ao lado de um voxel de 1 m: `_malha()` reescala para `ALTURA[sp]` **metros do mundo** e crava o pé `CRAVA` abaixo da origem, e o `COLOR.a` do vértice passa a ser a **fração de altura** ([`vegetation_fx.gd:39-43`](../../src/rendering/vegetation_fx.gd#L39)) | esta perna §9: `assado_bate=10/10 cru_fora_do_metro=9/10 vao_cru_min=0.040` no verde, **M-B** (`:660` → `var esc: float = 1.0`) devolve `assado_bate=0/10` |
| **#272** | o vento era proporcional à **coordenada crua** do `.glb`, o que fazia a taipa varrer ~15× o capim — a segunda metade da queixa (*"trabalhar o phisics ... mato se debatendo"*): o `.b` do canal custom passa a ser `ALTURA[sp]`, e a curva do shader escala por metro de folha ([`vegetation_fx.gd:112`](../../src/rendering/vegetation_fx.gd#L112), [`:150-153`](../../src/rendering/vegetation_fx.gd#L150-L153), corpo em [`:582`](../../src/rendering/vegetation_fx.gd#L582)) | esta perna §9: `canal_b_bate=10/10 taipa=2.00 capim=0.50 razao=4.0 shader_b=true shader_cor=true`, **M-C** (`:587` → `return Color(fase, g, 0.5, jit)`) devolve `canal_b_bate=2/10 razao=1.0` |

**E um furo velho que esta perna paga por fora do índice:** **#222** — o `STAMP runner_md5=` era o md5 de
um caminho **fixo** no driver (`.tools/w_pouso26.ps1:74`), então os onze braços de uma bateria carimbavam o
runner de reações e o md5 do runner da vegetação nunca entrava no carimbo. Esta folha escreve
`w_pouso33.ps1` com `-runner` por braço, e a série do pin (`_pouso33_pin.ps1`) passa a **nomear o runner de
cada arm** — os dois drivers correm de `.tools/` (gitignored) e a testemunha rastreada é a cópia da pasta de
evidência: [`w_pouso33.ps1`](../evidence/vegetacao-modelada-33/w_pouso33.ps1),
[`_pouso33_ponta.ps1`](../evidence/vegetacao-modelada-33/_pouso33_ponta.ps1) e
[`_pouso33_pin.ps1`](../evidence/vegetacao-modelada-33/_pouso33_pin.ps1), no costume do **#243**.

**Como re-correr as seis corridas de mundo** (da raiz, `HEAD=9680fea` para as cinco primeiras e
`2594fd4` — mesmo `src_tree` — para a do caminho rastreado, nenhuma engine viva na mesa):

```sh
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg32_measure.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg33_load.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg33_instalado.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg32_deep.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg33_carriers.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg33_base.gd
```

**Como re-correr os quatro braços com janela** — serial, um processo por braço, pré-gate antes, e a linha de
cena antes do pixel:

```sh
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --check-only --script .tools/_veg33_shader.gd
for ARM in A B C D; do .tools/Godot_v4.7.2-stable_win64_console.exe --path . --script .tools/_veg33_shader.gd -- bras=$ARM; done
```

A testemunha completa — logs, os oito PNGs dos quatro braços, o run de proveniência, a corrida do caminho
rastreado e os onze SHA-256 de disco mais os onze de instalação — está em
[`../evidence/vegetacao-modelada-33/`](../evidence/vegetacao-modelada-33/) (33 arquivos
rastreados mais um `.gdignore` de **0 bytes**, que é o conserto local do **#47** re-usado pela segunda
pasta: oito PNGs nascem dentro do projeto e a folha do pouso da 23 não repete o passo dos quatro
`caixa-*.png` — instrumentos copiados para dentro porque `.tools/` é gitignored — **#243**). O selo `artifacts.sha256` desta
pasta corta-se **depois** do gate do código, não agora: uma folha de pauta pineada contra um selo que ainda
não contém as corridas da árvore do código seria o **#202** alegado em vez de medido.
