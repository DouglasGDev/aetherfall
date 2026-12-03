# O banco de malhas e os portadores de habitat — as seis corridas que a pauta 33 publica

Pedido do dono, 2026-12-02, que abre a perna:

> *"o mato essas copisas nao ta legal mas ja arrumou o bug, eu rpeciso que a logica dos matos ele
> renderizae na area mas que seja amtos mesmo, pegar alguns modelso de amtos, grams na internet pra
> trazer e nao esse modelo e atrebhlhar esses amtos mas que pro player ele nao fique crescendo assim
> do nada, ele renderize na area e depois de x tempo vai evoluindo, algo masi real sacou? trablhar o
> phisics tbm nessas coisas mas simpels e se algum bloco de terra com grama tiver na agua nascer
> outros tipos de vegitacao, mas isso se for caracterizado rio, lagoa e assim vai, sacou? algo que
> deixa mais vivo o mundo. pequenos detalhes e nao mato dessa forma que fica feio... preciso de algo
> modelado e leve, pegar na internet e palciar que vai nascer e dependendo do tempo de mapa ou que o
> jogo considerar ele ja nascer com x tamnho pra estimar idade dele, tamanho, cor, ciclo de vida
> mesmo... sacou?"*

Este arquivo é a testemunha das **seis corridas** que a
[`docs/planos/33-vegetacao-modelada-idade-e-vento.md`](../../planos/33-vegetacao-modelada-idade-e-vento.md)
publica. Nada aqui é número de cabeça: cada linha literal abaixo está no arquivo de log do mesmo nome,
e os instrumentos estão copiados para dentro desta pasta porque `.tools/` é gitignored — é a regra
que o **#243** deixou, paga antes de precisar dela de novo.

**Revésão medida.** Cinco das seis corridas rodam na árvore de trabalho de `feat/vegetacao-modelada-33`
com `HEAD = 9680fea7a8f4fcdb0637753372dd2131e22c6d26` (= `main` = `origin/main`) e os quatro arquivos
sujos da outra frente (`src/entities/player.gd`, `src/rendering/water_fx.gd`, `src/world/voxel_world.gd`,
`tests/water_world_test.gd`) intactos — nenhum dos instrumentos escreve no mundo, todos só leem,
então a sujeira alheia não entra em nenhuma linha abaixo. A exceção é o `voxel_world.gd` sujo, que é
lido pelos sondas como **malharia**; como nenhuma das seis corre `build_chunk_mesh` nem conta
triângulos de chunk, o número que poderia envelhecer com ele é `tri_em_cena` do capim procedural, que é
contado na **malha do desenhador**, não no chunk. E é por isso que o `219 696` do mundo, citado na pauta
como referência de razão, é o do pin da perna 29 (`a9d6c62`) e está marcado como tal — não re-medido
nesta árvore. A sexta corrida — a única que lê `assets/vegetation/` e, portanto, a única que só pôde
existir depois da instalação — roda em `2594fd4c3c90dff6dde00de78c156dad4ef4c4c4`, com
`src_tree=5b622c04dab4eb9dcca4794e81cf09eeea78df64`, **idêntico** ao de `9680fea`
(`git diff --name-only 9680fea 2594fd4 -- src tests` devolve **vazio**), então as linhas dela se comparam
com as das cinco anteriores por **identidade de árvore de código**, não por coincidência de janela.

**Engine.** `Godot Engine v4.7.2.stable.official.ed1daf0bf` (primeira linha de cada log), headless,
`--path .`, semente única `Main.SEED = 20261116`.

## As seis corridas

| arquivo de log | instrumento | comando | o que decide |
| --- | --- | --- | --- |
| `v32_banco_mallas.log` | `_veg32_measure.gd` | `godot --headless --path . --script .tools/_veg32_measure.gd` | o banco **inteiro** de 26 `.glb` do pacote: triângulos, superfícies, materiais, texturas, dimensão e altura de cada um — a régua que escolhe os dez carriers e os rejeita com número |
| `v33_load_assets.log` | `_veg33_load.gd` | `godot --headless --path . --script .tools/_veg33_load.gd` | quanto custa **carregar** os onze arquivos escolhidos no processo: triângulos, vértices, canal de cor, slot de textura, dimensão e µs por carga |
| `v33_load_installado.log` | `_veg33_instalado.gd` | `godot --headless --path . --script .tools/_veg33_instalado.gd` | a mesma régua no caminho **rastreado**: o `.import` gerado carrega, e a malha instalada em `assets/vegetation/` é a malha medida no banco (`iguais_ao_banco=11`) |
| `v33_classe_agua.log` | `_veg32_census` (braço `c5`) | `godot --headless --path . --script .tools/_veg32_deep.gd` | o que "rio, lagoa e assim vai" tem de portador **hoje**: 1 540 de canal, 2 044 de mar, **0** de lagoa, e as margens secas com grama em cima |
| `v33_carriers.log` | `_veg33_carriers.gd` | `godot --headless --path . --script .tools/_veg33_carriers.gd` | quantas colunas cada espécie **nova** aceitaria, contado pelo predicado dela e não por subtração de outra linha |
| `v33_base_boot.log` | `_veg33_base.gd` | `godot --headless --path . --script .tools/_veg33_base.gd` | a base da troca: o que o procedural custa hoje em triângulos e o que a proposta custa no pior caso e com a população de hoje, + o custo do plantio do boot |

Esta pasta guarda mais duas famílias de testemunha que **não** são corrida de mundo e por isso não entram
na tabela: os quatro braços **com janela** da questão do tom e do vento (`_veg33_sh_A.log` … `_veg33_sh_D.log`
com os oito PNGs `_a`/`_b` ao lado), que a §7 da pauta decide sozinha e cuja régua não é headless, e os
instrumentos da instalação rastreada (`_veg33_instala.py` + `v33_instala_proveniencia.log`,
`_veg33_provenance.py` + `v33_provenance.log`, `v33_sha256_install.txt`, `v33_sha256_disk.txt`), cujos
números vivem em [`../../vegetation-provenance.md`](../../vegetation-provenance.md).

## 1. O banco: 26 candidatas, uma régua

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
M plant_bushLargeTriangle tri=39 ...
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

Duas coisas a tabela inteira diz, e nenhuma é adjetivo. **Nenhuma** das 26 tem textura (`tex=0` em
todas) — o pacote traz os `.glb` com material de cor chapada, então trocar a malha procedural pela
modelada **não** abre comprador para o atlas nem para `Texture2D`. E **todas** fecham em `y=-0,05` —
a base geométrica de cada modelo está 5 cm **abaixo** da origem do nó, o que é o que faz a planta
encostada no bloco em vez de flutuar 5 cm acima dele. Essa linha é o **#253** (abaixo).

## 2. A carga: onze arquivos no processo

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

`comcor=0` em **onze de onze** e a sentinela do rodapé `com_canal_de_cor=0`: nenhum dos modelos traz
canal de cor de vértice, então a variação de tom por instância **não** tem onde cair vindo do asset —
só vindo de `set_instance_color`, que é o **#252**. E `mats=1` ou `2` com `texslot=0` em todos: a
perna troca geometria, não material com textura.

`musso_plao` e `musso_bush` são os **dois braços** do pool do musso corridos na mesma janela: o plão é
a forma que já existe em código (`ALTURA[4] = 0,1` com `DEITADA[4] = true`, um quad deitado de 1 × 1 m
e altura **zero**), trocá-lo por ele mesmo não é "modelo", e o `plant_bushSmall` é o que a perna
escolhe. O rejeitado fica na mesa com número (2 tri contra 16, `ay=0,00` contra `ay=0,21`).

## 2b. A mesma régua no caminho rastreado

A tabela do §2 foi corrida em `res://models/_veg32/` — bancada gitignored. O `_veg33_load.gd:19-21`
dizia o que faltava: *"quando o asset for instalado em `assets/`, o instrumento precisa re-correr
contra o caminho novo; até lá, esta folha é a testemunha do banco e não do jogo"*. Depois da
instalação, o caminho do jogo é `res://assets/vegetation/`, e um número publicado numa folha de
proveniência tem de ser o do caminho que o jogo abre. `_veg33_instalado.gd` é a gêmea do `_veg33_load.gd`
com a base trocada e uma cláusula a mais: cada arquivo carrega o par `tri`/`kb` **medido no banco** ao
lado do medido agora, e imprime `IGUAL` só se os dois baterem.

```
L33I capim tri=36 vert=84 comcor=0 texslot=0 mats=1 ax=0.23 ay=0.14 az=0.26 y=-0.00..0.14 kb=4 load_us=2011 banco=36/4 IGUAL
L33I samambaia tri=76 vert=148 comcor=0 texslot=0 mats=1 ax=0.39 ay=0.43 az=0.39 y=0.00..0.43 kb=6 load_us=1131 banco=76/6 IGUAL
L33I junco tri=32 vert=50 comcor=0 texslot=0 mats=1 ax=0.27 ay=0.28 az=0.27 y=0.00..0.28 kb=3 load_us=1497 banco=32/3 IGUAL
L33I musso_plao tri=2 vert=4 comcor=0 texslot=0 mats=1 ax=1.00 ay=0.00 az=1.00 y=0.00..0.00 kb=1 load_us=1013 banco=2/1 IGUAL
L33I flor_vermelha tri=76 vert=134 comcor=0 texslot=0 mats=2 ax=0.16 ay=0.29 az=0.18 y=0.00..0.29 kb=6 load_us=1057 banco=76/6 IGUAL
L33I flor_amarela tri=76 vert=134 comcor=0 texslot=0 mats=2 ax=0.16 ay=0.19 az=0.18 y=0.00..0.19 kb=6 load_us=1135 banco=76/6 IGUAL
L33I flor_roxa tri=76 vert=134 comcor=0 texslot=0 mats=2 ax=0.16 ay=0.24 az=0.18 y=0.00..0.24 kb=6 load_us=1108 banco=76/6 IGUAL
L33I taipa tri=276 vert=540 comcor=0 texslot=0 mats=1 ax=0.34 ay=0.55 az=0.31 y=0.00..0.55 kb=21 load_us=1042 banco=276/21 IGUAL
L33I cogumelo tri=48 vert=104 comcor=0 texslot=0 mats=2 ax=0.19 ay=0.15 az=0.22 y=0.00..0.15 kb=5 load_us=1169 banco=48/5 IGUAL
L33I nenufar tri=52 vert=98 comcor=0 texslot=0 mats=2 ax=0.19 ay=0.04 az=0.22 y=0.00..0.04 kb=5 load_us=1071 banco=52/5 IGUAL
L33I musso_bush tri=16 vert=48 comcor=0 texslot=0 mats=1 ax=0.38 ay=0.21 az=0.34 y=0.00..0.21 kb=3 load_us=977 banco=16/3 IGUAL
F33I malhas=11 iguais_ao_banco=11 tri_soma=766 kb_soma=66 carga_us=13211 por_carga_us=1201 com_canal_de_cor=0 wall_us=28243
```

Duas coisas **só** esta corrida afirma, e nenhuma das duas vem do `sha256sum`:

1. **O sidecar gerado carrega.** Cada linha acima nasceu de `load("res://assets/vegetation/<arquivo>.glb")`
   devolvendo um `PackedScene` com pelo menos um `MeshInstance3D` — o que só é verdade depois do
   `--import` ter escrito o `.import` ao lado, e é o que a conferência de hash, sozinha, não prova.
2. **A malha instalada é a malha medida.** `iguais_ao_banco=11` de 11, com `tri_soma=766` e `kb_soma=66`
   idênticos aos do rodapé do banco: o `--import` não retopologizou, não reescalou e não reamostrou
   nada. É a terceira testemunha independente da promessa "cópia byte a byte, sem reexport", ao lado da
   igualdade com o membro do zip (`_veg33_instala.py`, exit 1 se divergir) e do
   `sha256sum -c v33_sha256_install.txt` (11 `OK`).

O que **não** é idêntico é o tempo, e ele não é cláusula: `carga_us=13211` contra os `12986` do banco
(+1,7 %), `por_carga_us=1201` contra `1180`, `wall_us=28243` contra `26776`. Os onze arquivos estão noutro
diretório, noutro estado de cache do filesystem, e o primeiro `load_us` da lista carrega o aquecimento do
processo (`capim 2011` aqui contra `1706` ali; os outros dez ficam entre 977 e 1 497 nos dois lados). A
ordem de grandeza é o que se publica: **1,18 ms por arquivo**, contra os `936–962 ms` de geração e os
`4 225–4 977 ms` de malharia do boot medidos no status — os 13 ms dos onze `.glb` são **1,4 %** do menor
daqueles números. O `com_canal_de_cor=0` do rodapé repete o do banco, e o **#252** continua de pé depois
da instalação: a cor por instância não vem do asset.

## 3. A água por classe: o que "rio, lagoa" tem de portador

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

A resposta à cláusula do dono é **medida, não inventada**: `lagoa=0`. Não existe cuba parada fora do
canal nem do mar neste mundo — `AGUA_PARADA_FORA_DO_CANAL` por bioma é `[0, 0, 0, 2044]`, e os 2 044
são o **mar** no plano `y=27` (`PLANO_DA_AGUA ... 27.00=2044`). E a pergunta afirmativa da margem —
coluna seca com grama em cima **com água parada vizinha** — devolve **0**. Então a regra ripária não
pode nascer de uma classe de água que o mundo não tem: ela nasce de `river_band(x, z) >= 0`
(1 540 colunas) para o que está no canal e da **lâmina rasa** para o que está em cima dela, com a
cláusula da lagoa escrita como portador real (`water_cells_at == 1`) e não como bloco novo.

## 4. Os portadores por espécie nova

```
V33 semente=20261116 colunas=16384
COPA lida pelo estado colunas=929  por bioma [frozen,arid,temperate,wetland]=[9, 0, 896, 24]
TAIPA (seca, grama, no canal ou encostada) dentro_band=0 encostada=167  -> soma=167
FLOR (seca, grama, sem copa, temperate/wetland) ok=217  abaixo_da_faixa=6882  acima=98
COGUMELO (seca, grama, com copa) umid>=150: frozen=0 temperate=6 wetland=0  abaixo=41
NENUFAR (molhada, lamina==1 celula) no_canal=1325 fora_do_canal=146  -> soma=1471
APTAS pela regra embarcada (_recusa_motivo==REC_OK): capim=2543 samambaia=20 junco=3307 musso=6303
SOMBRA_DO_VIZINHO (seca, solo do capim, coluna ao lado com LEAVES/WOOD no topo)=613
```

Cada linha é a **pergunta direta**, não a subtração de outra: o instrumento foi re-escrito depois de a
primeira versão responder "cogumelo" subtraindo "flor" de um agregado, o que não podia falhar pelo
motivo certo. E `APTAS` é lido pelo código embarcado (`_recusa_motivo(i, sp) == REC_OK`), não pela
minha releitura da tabela — é o que torna os tetos propostos comparáveis com o campo real.

## 5. A base e a conta da proposta

```
B sp=1 tri_malha=6 pop_boot=645 tri_em_cena=3870
B sp=2 tri_malha=8 pop_boot=5 tri_em_cena=40
B sp=3 tri_malha=4 pop_boot=864 tri_em_cena=3456
B sp=4 tri_malha=2 pop_boot=986 tri_em_cena=1972
B32 soma_pop=2500 soma_tri=9338 teto_publicado=4096
B32 boot varridas=4969 postas=2500 us=133659 us_por_varridura=26.90
B33 proposta pools=10 instancias=15184 tri_pior_caso=500000 ram_kib=949
B33 mix_boot_pop=2500 mix_boot_tri=67024 razao_vs_hoje=7.18
B32 hoje pools=4 instancias=16384 tri_em_cena=9338 ram_kib=768
```

A linha `B33 proposta` é somada **pela máquina** a partir da tabela `(espécie, teto, triângulos da
malha .glb)` dentro do instrumento, e não por mim: a versão anterior do arquivo usava `2` triângulos
para o musso — o braço **rejeitado** do §2 da pauta, que era o `ground_grass` — e por isso devolvia
`tri_pior_caso=410400`. Corrigida a linha para o carrier escolhido (`plant_bushSmall`, 16 tri), a
mesma corrida dá **500 000**. É a face do **#60** dentro de um instrumento próprio: um teto somado à
mão está errado e a régua não vê.

O custo do plantio do boot rodou **duas vezes** nesta árvore, meia hora apartada:
`us=133125 / us_por_varridura=26.79` e `us=133659 / 26.90` — mesmo número, e é o que paga o **#249**
(a palavra "boot" nunca teve testemunha de custo).

## Furos que estas seis corridas abrem

- **#253** — as duas sondas medem a **mesma** malha e divergem em 0,05 m: `_veg33_load.gd:96` lê
  `m.get_aabb()` (a geometria crua) e imprime `y=0.00..0.14` para o capim, enquanto
  `_veg32_measure.gd:79` lê `x * mi2.get_aabb()` (a caixa **transformada pelo nó**) e imprime
  `y=-0.05..0.09`. As duas são verdadeiras e uma delas é a que pousa no mundo: o que decide a
  colocação da planta é a **segunda**, porque a instância carrega o transform do nó. A terceira
  corrida (§2b) fecha a dúvida de origem: lendo o mesmo `get_aabb()` cru no caminho rastreado ela
  devolve `y=-0.00..0.14` **idêntico** ao do banco, então o −0,05 é transform do nó, não efeito do
  `--import`. Dono: a passada que escreve o `_transforme` com malha `.glb` — e a régua dele é
  `chao_plantado`, que lê o vértice mais baixo **da instância** e exige que ele fique abaixo do topo
  do bloco.
- **#252** — `com_canal_de_cor=0` em onze de onze: nenhum asset traz cor de vértice, então o único
  canal por planta é `set_instance_color`, e ele está **duplamente** fechado em
  [`src/rendering/vegetation_fx.gd:146`](../../../src/rendering/vegetation_fx.gd#L146)
  (`use_colors = false`) e [`:447`](../../../src/rendering/vegetation_fx.gd#L447)
  (`vertex_color_use_as_albedo = false`). Dono: perna 33, que é a primeira compradora.
- **#251** — `COPA lida pelo estado colunas=929` contra `SOMBRA_DO_VIZINHO=613`: o estado só chama
  `copa` do pilar da própria coluna ([`vegetation.gd:501-505`](../../../src/world/vegetation.gd#L501-L505))
  e a coroa que faz sombra no trecho **ao lado** não entra nela. Dono: perna 33 §7.
- **#250** — nenhum portador de **idade do mundo**: `clock.tick` é gravado
  ([`main.gd:1171`](../../../src/main.gd#L1171)) e restaurado ([`:1319`](../../../src/main.gd#L1319)),
  mas `plantar_boot()` é chamado antes da restauração e `_pôr()` zera `_age[i]`
  ([`vegetation.gd:655`](../../../src/world/vegetation.gd#L655)) — a planta nasce com zero idade em um
  mundo de 10 568 ticks. Dono: perna 33 §6.
- **#249** — o plantio do boot nunca teve testemunha de custo; pago por esta corrida.
- **#248** — [`vegetation_fx.gd:150-152`](../../../src/rendering/vegetation_fx.gd#L150-L152) publica
  `786 KiB` para 4 × 4 096 × 48 B; a conta é **786 432 B = 768 KiB** (a linha confunde KB decimal com
  KiB binário), e o número medido pela sonda é `ram_kib=768`. Dono: perna 33, que reescreve a linha.
- **#254** — `--check-only` **não** vê método inexistente: as duas primeiras versões deste banco
  chamavam `get_material_count()` e `get_material_texture()`, que são API do Godot 3, e o `--check-only`
  saiu com exit 0 nas duas. A falha apareceu em execução, dentro de `_initialize`, e como o
  `SCRIPT ERROR` aborta antes do `quit()` o `SceneTree` seguiu rodando — **quatro** processos
  strandaram nesta bancada antes de o instrumento ganhar vigia de `process_frame`. É o **#216** com o
  mecanismo nomeado. Dono: a casa (instrumento), pago por esta folha com o vigia dentro do `_veg33_load.gd`.

## Como re-correr

```sh
# da raiz do repositório, com nenhuma engine viva na mesa (a primeira bateria em HEAD=9680fea,
# o _veg33_instalado.gd em HEAD=2594fd4 — mesmo src_tree, conferido por git diff --name-only)
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg32_measure.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg33_load.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg33_instalado.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg32_deep.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg33_carriers.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg33_base.gd
# a proveniência, sem engine: exit 1 se algum arquivo divergir do membro do zip
python docs/evidence/vegetacao-modelada-33/_veg33_instala.py
```

Os seis arquivos `.tools/` estão **fora** do git por design (a bancada é `.tools/`): as cópias desta
pasta são a testemunha do instrumento, os números entram na pauta como números do mundo, não do arquivo.
Diferente das outras cinco, a sexta régua lê o caminho **rastreado** — os onze `.glb` de
`assets/vegetation/` estão **no git**, cada um com o `.import` ao lado, e a origem, a licença CC0 e o
SHA-256 por arquivo estão em
[`../../vegetation-provenance.md`](../../vegetation-provenance.md). É por isso que ela só pôde correr
depois do `--import`: sem o sidecar, `load()` do `.glb` não devolve `PackedScene` nenhum.
