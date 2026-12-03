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
publica **e das corridas do gate do estado, que o §6 acrescenta, e das duas corridas do desenhador, que o
§7 acrescenta, e da bateria de gate que o §8 acrescenta — o verde de 36 checagens, o braço da árvore antes
da perna e os doze mutantes**. Nada aqui é número de cabeça: cada linha literal abaixo está no arquivo de log do mesmo nome,
e os instrumentos estão copiados para dentro desta pasta porque `.tools/` é gitignored — é a regra
que o **#243** deixou, paga antes de precisar dela de novo.

**Revisão medida.** Cinco das seis corridas rodam na árvore de trabalho de `feat/vegetacao-modelada-33`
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

**Revisão das checagens de estado (§6).** Dezessete testemunhas: **onze** corridas do gate, **quatro**
do `_nicho_probe33.gd`, a sonda `_veg33_pocket.gd` e a suíte da casa. O censo do runner divide as onze em
três famílias, e cada família tem a sua árvore:

| censo | corridas | árvore |
| --- | --- | --- |
| **22** | `_gate33_ordemD.log` | a de trabalho **antes** de a checagem da ordem entrar no runner (o vermelho desta checagem antes do conserto é ela) |
| **23** | `_gate33_ordemD_c15{,_docs,_final}.log` verdes, `_gate33_mutante_ordemA{,_final}.log` vermelhos | a árvore que virou **`039a80d`** (`EXPECTED_CHECKS = 23` em `git show 039a80d:tests/…:106`) |
| **24** | `_gate33_nenufar_vivo.log` e os dois mutantes vermelhos, `_gate33_nenufar_verde.log` e `_restaurado.log` verdes | **em cima de `039a80d`** (`src_tree=9b362dbd968d…`, `tests_tree=197c2183b890…`), com `src/world/vegetation.gd` **+58/−4** (md5 `a1df143d…`), `src/rendering/vegetation_fx.gd` **+10/−6** (`0e2ca06e…`) e o runner **+127/−3** (`d30fcdb1…`) ainda sem commit |

O commit que carregar esta linha é o pin das cinco de 24 — é a pena que a casa cobra desde o erratum do
pouso da 30b, onde cinco verdes foram medidos 11 s antes do commit que os citava. Os quatro arquivos
sujos da outra frente continuam intactos nesta janela: nenhum gate do §6 escreve no mundo, todos só lêem,
e o `world.edits` aparece na linha `desenhador nao escreve o mundo edits=0->0 pending_meshes=0->0
triangles=219696->219696` de cada uma das cinco.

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

`musso_plao` e `musso_bush` são os **dois braços** do pool do musso corridos na mesma janela: o plano é a
forma que já existe em código — a perna `DEITADA[k]` de `_malha()`
([`vegetation_fx.gd:407-414`](../../../src/rendering/vegetation_fx.gd#L407-L414)), com `LARGURA[3] = 0,92`
e a chapa de `ALTURA_PLANO = 0,02` ([`:42`](../../../src/rendering/vegetation_fx.gd#L42) e
[`:46`](../../../src/rendering/vegetation_fx.gd#L46)) — e o asset `ground_grass` do banco é a mesma ideia
vinda de arquivo (`tri=2 ax=1,00 ay=0,00`): trocá-la por ela mesma não é "modelo", e o `plant_bushSmall`
é o que a perna escolhe. O rejeitado fica na mesa com número (2 tri contra 16, `ay=0,00` contra `ay=0,21`).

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

## 6. As checagens do estado: a ordem da aptidão, a idade do mundo e a ninfa no plano

Esta seção não é das seis corridas do título — é a testemunha do que o código do estado mudou, e entra
aqui porque os logs nasceram em `.tools/`, que é gitignored (**#243**). O censo do runner sobe em três
saltos, cada um com o par vermelho↔verde e a mutação: **21 → 22** (`idade do boot segue o tempo do
mundo`, paga o **#250** do §6 da pauta), **22 → 23** (`ordem da aptidao da coluna propria`, paga o braço
D do fork do §11) e **23 → 24** (`nenufar pisa o plano da agua`, que é o **#263** aberto e pago aqui).

### 6a. A ordem: quatro braços corridos antes de escolher

O instrumento é `_nicho_probe33.gd`, em quatro versões. A **v1 está arquivada como desqualificada** e não
como prova: o `SCRIPT ERROR` dentro de `_aptidao` (`res://src/world/vegetation.gd:681`) truncou a corrida
no meio e o rodapé imprimiria um censo de uma árvore que não rodou inteira — `P1 censo_apos_boot
capim=0 samambaia=0 junco=0 musso=2238` é o estado de um plantio abortado, não do mundo. É a cobrança do
mandato 1 com o rosto desta perna: contagem conferida **antes** do lote.

A v2 responde quantas colunas **passam** em cada aptidão e quem **leva** quando duas passam na mesma
coluna; a v3 roda os braços A/B/C e a v4 o D. As linhas que decidem a ordem, literais da v4:

```
P3 ordem=D(flor antes da taipa) vencedores: capim=2326 samambaia=15 junco=2184 musso=3748
   flor_vermelha=149 flor_amarela=60 flor_roxa=8 taipa=99 cogumelo=5 nenufar=959
P4 ordem=D(flor antes da taipa) previsao_boot(postas=2500): capim~355 samambaia~2 junco~333 musso~572
   flor_vermelha~23 flor_amarela~9 flor_roxa~1 taipa~15 cogumelo~1 nenufar~146
P5 portador_taipa band>=0_ou_encostada=1945 solo_seco=167 umid_ok=167 piso=120 teto=255
```

Contra o braço A (a ordem que estava em código antes desta perna), a diferença é **flor_amarela=60** e
**flor_roxa=8**: eles existiam como aptidão e não venciam coluna nenhuma, porque o capim e o musso
julgam antes. O D é o que pousa. As quatro corridas do gate (`_gate33_ordemD.log` com 22, depois
`_c15`, `_c15_docs` e `_c15_final` com 23) dão a linha `ordem da aptidao ... especies_com_nicho=10/10
esmagadas=-` nas três grandezas de `ms` (**1 294 / 1 480 / 1 501**).

A prova de que a checagem morde pelo motivo certo é a mutação `_gate33_mutante_ordemA.log` (e a
re-corrida `_mutante_ordemA_final.log`, depois do instrumento ganhar a soma): **23 checagens 2 falhas
15/16** com

```
FALHA ordem da aptidao da coluna propria ... esmagadas=flor_vermelha(passa=149 vence=0 comida_soma=149 ...
```

ou seja, trocar a ordem de volta não quebra o mundo — quebra **uma** espécie, e a checagem nomeia qual,
com a contagem de quem a comeu.

### 6b. A ninfa: o balde que era vermelho e a classe que o pocket mediu

Vermelho (`_gate33_nenufar_vivo.log`, exit 1, a checagem escrita antes do conserto):

```
FALHA nenufar pisa o plano da agua ninfas=320 censo=320 fora_do_plano=0 na_lama=1 folga=-2.120..0.880
  | solos=3153 ok=3153 | fx_base_y=true fx_ground_at=false vivas=3473/16384
  | lama i=1192 col=40,9 b=31.880 lama=34.000
24 checagens 2 falhas 16/17 testes concluidos 27.365 s
```

Uma ninfa em **1 471** colunas pisava lama, não plano: o carimbo `b=31.880` é o plano da água e `34.000`
é o topo do chão da coluna. O `_veg33_pocket.gd` abre a coluna `40,9` célula a célula e a resposta está
no despejo (`_veg33_pocket.log`) — **não é um pântano raso, é uma bacia fechada de nascente sob uma laje**:

```
P4 COL 40,9 surface_height=33 bot=31 q=4 cells=1 level=32.000 plano=31.880
P4  y=33 id= 3 pedra    solid=true
P4  y=32 id= 0 ar       solid=false
P4  y=31 id= 8 agua     solid=false
P4  y=30 id= 1 grama    solid=true
```

Uma célula de água (`cells=1`) com **pedra em cima e ar embaixo d'ela** — o inverso do que "lâmina rasa"
evoca. Isso é projeto do reconstrutor do campo, não defeito: a busca desce do teto até a **primeira**
célula de água e **não para no primeiro sólido**, justamente para copa de árvore não marcar como seca uma
coluna molhada ([`voxel_world.gd:313-318`](../../src/world/voxel_world.gd#L313-L318)). Quem consome o
portador depois dele, porém, tem de saber que `plano < topo do terreno` é possível. A régua do mundo
inteiro, na mesma corrida:

```
P4 MUNDO molhadas=3584 lamina1=1471 a_vista=1453 tampada=18 pior_folga=-10.120 em=9,6
```

**18 de 1 471 (1,2 %)** — classe não-vazia, então a cláusula é código exercido e não especulação. O
conserto entra no **estado** (a aptidão passa a exigir lâmina rasa **à vista**: `_e_lamina == 1` **e**
`_e_agua > _e_topo + 1.0`), não numa guarda do desenhador, porque a ninfa não boia onde tem laje: a folha
ficaria dentro da pedra. As duas metades ficam no mesmo balde `REC_NENUFAR_FORA` — renomeado para
`"nenufar fora da lamina rasa a vista"` — porque o portador recusado é o mesmo; um balde novo (`REC_COUNT
10 → 11`) **não** entra, e o motivo é uma checagem que já existe: a 5 assere `vivos == rec_count`, então um
balde que só dispara em 1,2 % das colunas deixaria o gate intermitente com causa.

Verde, duas vezes e com a mutação no meio (`_gate33_nenufar_verde.log` e, depois dos dois mutantes,
`_gate33_nenufar_restaurado.log` — a restauração é re-corrida porque um mutante revertido sem re-corrida
é afirmação, não fato):

```
OK nenufar pisa o plano da agua ninfas=319 censo=319 fora_do_plano=0 na_lama=0 folga=0.880..0.880
  | solos=3153 ok=3153 | fx_base_y=true fx_ground_at=false vivas=3472/16384 | -
24 checagens 0 falhas 17/17 testes concluidos 27.216 s
```

`folga` agora é um **ponto** (0.880 = o `WATER_TOP_DROP` de 0,120 mais a folga de uma célula de ar), e a
coluna `40,9` deixou de ser ninfa: a população cai de **320** para **319** e o balde sobe de
`nenufar fora da lamina rasa=2659` (vermelho) para `nenufar fora da lamina rasa a vista=2661` (verde). As
duas grandezas **não** se subtraem — o censo de ninfas é por **coluna viva** e o balde conta **amostras
recusadas** (a mesma coluna pode ser amostrada em mais de um passo, e o espalhamento tenta quatro
vizinhas por mudança) — então os +2 e o −1 são duas leituras do mesmo conserto, não um par que devesse
bater.

Os dois mutantes, cada um mordendo uma cláusula diferente:

- `_gate33_nenufar_mutanteA.log` — `_pôr()` carimbando solo para toda espécie (`_base[i] = _e_topo + 1.0`):
  **2 falhas**, `fora_do_plano=101 na_lama=101 folga=0.000..0.880` com o nome da primeira
  (`plano i=14 col=14,0 b=31.000 mundo=31.880`). Cai a cláusula do plano.
- `_gate33_nenufar_mutanteB.log` — o desenhador voltando a ler `ground_at(i) + 1.0` em vez do carimbo:
  **2 falhas**, com as três contagens de mundo **intactas** (`fora_do_plano=0 na_lama=0 folga=0.880..0.880`)
  e só as duas de texto vermelhas (`fx_base_y=false fx_ground_at=true`). Cai a cláusula de fonte — que é a
  que existe porque headless não lê transform (**#254**/**#257**).

A suíte da casa na mesma árvore (`_suite33_nenufar.log`): **279 checagens 0 falhas 78.5 s**, exit 0,
`SCRIPT ERROR` **0**, `pior passo=18.97 ms` contra a régua de 25, e o balde novo chegando ao `diagnostics()`
de `main.gd` com a letra trocada (`recusa_nenufar fora da lamina rasa a vista":5268`) — ou seja, a string
que o F3 imprime é a do estado, não uma cópia no runner.

**Re-corrido no commit do conserto** (`b879169`), porque os logs acima são da árvore de trabalho e o
mandato 3 da casa é número medido na revisão: gate **24 checagens / 0 falhas / 17 de 17 testes /
27,573 s** (`_gate33_base_y_final.log`) e suíte **279 / 0 / 77,5 s** (`_suite33_base_y.log`), os dois com
`SCRIPT ERROR` **0**, `pior passo=18,96 ms` e o mesmo balde no `diagnostics()` (`5268`). Os dois mutantes
foram re-corridos na árvore do commit e saem **linha por linha iguais** aos arquivados —
`_gate33_nenufar_mutanteA2_por.log` com `fora_do_plano=101 na_lama=101 folga=0.000..0.880 plano i=14
col=14,0 b=31.000 mundo=31.880` e `_gate33_nenufar_mutanteB2_fx.log` com as contagens de mundo intactas e
só `fx_base_y=false fx_ground_at=true` — o que confere a atribuição de cada braço à linha que ele toca.
E o A2 devolve uma leitura que o log velho não permitia ver: **101, não 319**. Das 319 ninfas, **218**
tiveram o carimbo de nascimento **re-escrito pelo `_amostrar`** antes do fim dos 4 680 passos — o
re-carimbo do plano é código exercido, e não a guarda decorativa que um leitor (com razão) suspeitaria de
um campo que já nasceu com a base certa.

## 7. O desenhador: dez pools de `.glb`, um canal por instância e o vento no shader

As duas corridas desta seção julgam a árvore de **`dee011f`**, o commit que carrega os dois arquivos. A
identidade é conferida por bytes, não por adjetivo: `git diff --name-only dee011f --
src/rendering/vegetation_fx.gd tests/vegetation_world_test.gd` devolve **vazio** e os dois `md5sum` do
disco batem com os dos blobs do commit — desenhador `75022068f7c6a1c77548ad15d89739f0` (808 linhas, CR 0),
runner `d8f6766def5160258fc504ca8f30ace6` (1 434 linhas, CR 0). A sujeira da outra frente continua sendo
os mesmos quatro arquivos de sempre e nenhum dos dois braços escreve neles.

**Gate (`_gate33_fx_verde.log`).** O censo **continua em 24**, e isso é decisão de escopo, não esquecimento:
as doze checagens novas do §10 da pauta vêm no commit seguinte, porque a regra da casa é um assunto por
commit com suíte verde entre eles. O que corre aqui é a adaptação aos nomes novos.

```
OK estado e desenhador expoe o contrato por nome estado=26/26 desenhador=9/9
OK instancias tem teto e numero pools=10 tetos=[2600, 32, 3400, 6400, 128, 128, 128, 192, 640, 1536]
  teto_soma_lido=15184 teto_soma_publicado=15184 instancias=2565/2565 escritos=2588 alem_teto=0 |
  capim=607/2600 samambaia=4/32 junco=597/3400 musso=999/6400 flor_vermelha=49/128 flor_amarela=13/128
  flor_roxa=2/128 taipa=23/192 cogumelo=1/640 nenufar=270/1536 pior_us=11038 us_por_quadro=991.8
  janela_us=33300 (colhido, nao asserido)
OK quadro de realocacao reescreve o pool pools=10 janela=40 | realocacoes=0 riscados=0 reescritos=0
  deficit_pior_quadro=0 deficit_da_janela=0 | escritos=573 quadros_com_escrita=40 vivos=2565->2965 |
  cap=[2600, 32, 3400, 6400, 128, 128, 128, 192, 640, 1536] des=[746, 4, 741, 1090, 52, 13, 2, 22, 1, 294]
  tetos=[2600, 32, 3400, 6400, 128, 128, 128, 192, 640, 1536] chaves=true
24 checagens 0 falhas 17/17 testes concluidos 27.727 s
```

`SCRIPT ERROR` **0** e `SHADER ERROR` **0** no log inteiro (27,7 s no rodapé, 28,7 s de parede). As duas
checagens que a reescrita tocou são a 9 e a 13: a 9 passa a ler o **vetor** `tetos()` e confere contra a
soma aritmética feita dentro dela mesma (`teto_soma_lido == teto_soma_publicado == 15184`), e a 13 compara
a capacidade de cada pool com `TETOS[k]` da espécie em vez de um escalar compartilhado. O teto por espécie
é o que a pauta derivou por portador (§9), e nenhum dos dez foi estourado na sessão real: o mais cheio é
`musso=999/6400`.

**Sonda (`_sonda33_diag_glb.log`, instrumento em `_sonda33_diag.gd`).** A pergunta que o gate não responde
headless — *a malha veio do `.glb` ou é `null`?* — tem três testemunhas e as três batem:

```
V33 boot fx=true(Node3D) veg=true(RefCounted)
V33 nodes = 10        V33 instancias = 2583     V33 alem_teto = 0    V33 realocacoes = 0
V33 tri_malha = [36, 76, 32, 16, 76, 76, 76, 276, 48, 52]
V33 surf_malha = [1, 1, 1, 1, 2, 2, 2, 1, 2, 2]
V33 tri_em_cena = 82784   V33 tri_pior_caso = 500000
V33 ram_kib = 949     V33 bytes_por_vaga = 64
V33 canal_custom = true   V33 canal_cor_mm = false   V33 asset_ausente = 0
V33 malha_de_asset = true V33 cor_de_asset = true
V33 vento_uniform = 0.45  V33 fases_vento = 32
V33 tem_mundo = false V33 tem_eter = false V33 tem_jogador = false
```

`asset_ausente = 0` com `malha_de_asset = true` é o negativo do **#44**: um pool com malha ausente desenharia
nada e o censo de instâncias continuaria verde, e é por isso que a sonda existe ao lado do gate. O desenhador
não tem caminho procedural — se o `.glb` falta, ele conta e não desenha.

As quatro somas conferem por aritmética, não por adjetivo:

- `instancias = 2583` = Σ `desenhadas` (612+4+604+1006+49+13+2+22+1+270);
- `tri_em_cena = 82 784` = Σ `desenhadas × tri_malha`
  (612·36 + 4·76 + 604·32 + 1006·16 + 49·76 + 13·76 + 2·76 + 22·276 + 1·48 + 270·52);
- `tri_pior_caso = 500 000` = Σ `tetos × tri_malha`, que é o número que a pauta propõe como teto do lote;
- `ram_kib = 949` = `teto_soma × bytes_por_vaga / 1024` = 15 184 × 64 / 1024.

E a identidade entre corridas, que é o sentido de a sonda existir: os dez `tri_malha` são **os mesmos dez**
`tri=` e os dez `surf_malha` são **os mesmos dez** `surf_total=` do `_veg33_mat.log` do passo dos assets. A
malha que o pool carrega é a que a sonda de banco mediu — não uma forma montada à mão dentro do desenhador. Contra o mundo, a razão
é a que a pauta publica: **82 784** de flora em cena contra **219 696** de malha do mundo (o número do pin
da 29), e no pior caso dos tetos 500 000 — razão 2,3× o mundo, motivo de os dez tetos virem de portador e
não de gosto.

**O que a sonda não prova.** Headless não acorda o `RenderingDevice`, então nenhuma destas duas corridas
afirma que o shader compila — essa é a prova da sonda com janela, que corre no braço da pauta §10 e é o
próximo passo desta perna. Não há régua de volume para `MultiMeshInstance3D` (**#241**/**#244**), e o
`resync_andamento = false` da sonda diz só que o boot não estava fatiando naquele quadro, não que o
caminho do load está vigiado — o braço `loadflora` da 30b continua sendo a testemunha desse caminho.

**O preço, das duas mãos.** Contra as janelas verdes da 30b (`pior_us` 5 806–10 137 µs, `us_por_quadro`
510–874 µs, quatro pools), o desenhador de dez pools mede `pior_us=11038` / `us_por_quadro=991,8` no gate e
`pior_us=12949` / `us_por_quadro=853,4` na sonda. Ou seja: o pior quadro subiu **~9–28 %** e a média por
quadro **~2–23 %**, com **6** pools a mais escrevendo transform e custom data — e o teto continua a
**33 300 µs**, com folga de **2,6×** no pior caso medido. Nada aqui se vende como otimização: a cláusula
da perna é *visual*, e o número que ela cobra é que o custo do corpo modelado caiba no quadro que a 30b
já tinha aberto.

## 8. O gate das doze: censo 36, o braço da árvore antes da perna e doze mutantes

O §10 da pauta prometia **24 → 36** — mais doze checagens, cada uma com o número que a decide e cada uma
capaz de falhar pelo motivo certo. Esta seção é as três coisas corridas: o **verde**, o **braço da árvore
antes da perna** e os **doze mutantes**. A aritmética do censo não mudou de forma: `_test_setup` são
**5** checagens de abertura, **28** entradas de `TESTS` depois dela julgam uma cada, e `_finish` fecha com
**3** ⇒ `EXPECTED_CHECKS = 36` ([`tests/vegetation_world_test.gd:211`](../../tests/vegetation_world_test.gd#L211)).

**STAMP da bateria.** Os catorze logs correm serialmente (`_veg33_bateria.sh`, copiado para esta pasta),
cada um com a própria linha `STAMP gate33` dentro — `head=d2e9332bc`, `src_tree=992201e581bc`,
`tests_tree=f1e2fc43c359`, `runner_md5=6daaf397e5b9672a2337715b9a70e40d`, `porcelain_src_tests=5`. O
`porcelain=5` é a sujeira da **outra** frente mais o runner desta perna ainda sem commit naquela janela; os
três arquivos de `src` sujos (`git diff --name-only HEAD -- src` → `player.gd`, `water_fx.gd`,
`voxel_world.gd`) não são escritos por esta perna e nenhuma das doze checagens novas chama `set_block`,
remalha ou lê chunk — a única grandeza de mundo que elas tocam é leitura (`surface_height`,
`water_cells_at`, `water_surface_y`, `gen.river_band`) e `world.edits` continua `0->0` na linha
`desenhador nao escreve o mundo` do mesmo log. O relógio da linha é **local** (**#58**); o vínculo é o
`STAMP`, não a hora. `SCRIPT ERROR` **0** em catorze logs.

### As doze linhas, verbatim do verde

`v33_gate36_verde.log`, rodapé `36 checagens 0 falhas 29/29 testes concluidos 33,425 s`:

```
OK assets estao no git glb=11 usados=10/11 sem_import=0 nao_rastreados=0/11 imagens=0 git_rc=0 pasta=sim gaveteiro_fora=1 ausentes=-
OK proveniencia bate por arquivo linhas=11 sha_iguais=11/11 bytes_iguais=11/11 import=11/11 no_zip=11/11 sha_fora_do_formato=0 bytes_soma=74916/74916
OK malha vem de glb e nao de quad pools=10 gaveteiro=10 sem_malha=0 cru==assin(tri)=10/10 (surf)=10/10 publicado=10/10 tri_min=16 tri_max=276 tri_malha=[36 76 32 16 76 76 76 276 48 52] surf_malha=[1 1 1 1 2 2 2 1 2 2] cor_de_asset=true
OK chao plantado bake_bate=10/10 (origin do no) cru_na_face=10/10 assin_cravado=10/10 delta=[-0.0500..-0.0500] em_cima=0 vivas=3472 nulos=0 fenda=[0.0225..0.0500]
OK instancias tem teto por especie pools=10 tetos=[capim=2600 samambaia=32 junco=3400 musso=6400 flor_vermelha=128 flor_amarela=128 flor_roxa=128 taipa=192 cogumelo=640 nenufar=1536] distintos=8 com_4096=0 const_velha=0 soma=15184/15184/15184 colunas=16384 cabem=10/10 capacidade_iguala_teto=10/10 alem_teto=0 instancias=2965
OK canal custom paga RAM vagas=15184 bytes_por_vaga=64 (48+16) ram_kib=949 derivado=949 delta=0 sem_custom=711 preco_custom=238 pools=10
OK tom vem de canal unico pools=10 custom_mm=10/10 cor_mm=0/10 materiais_distintos=1 shader_override=10/10 canal_no=true/false shader_le_custom=true shader_le_cor=true vento_uniform=0.45 fases_vento=32
OK idade sobrevive ao load load tick=10568: postas=2500 vivas=2500 com_idade=2500/2500 idade=[150..6995] | load tick=300: vivas=2500 com_idade=2500/2500 idade=[180..300] par_diferente=true | main: clear@linha_1242 replanta@linha_1243 ordem=true
OK nasce com tamanho da idade vivas=3472 discrepantes=0 adultos=2375 estagios_lidos=3/3 | estado_ESTAGIOS=3 tinta=[0.45, 0.75, 1.00] tinta_bate_estagios=true cresce_ate_1=true
OK riparia exige portador plantadas: taipa=21(junta=0) junco=946(junta=0) nenufar=319(junta=0) tampadas=0 | grade: banda=1540 lamina1=1471 (dentro=1325 fora=146) colunas=16384
OK sombra do vizinho tem numero copa_propria=929 | vizinho_pelo_instrumento_do_dossie=613 (o 613 do §7) vizinho_pelo_estado_em_solo_de_capim=281 (o que a clausula usa) topo_grama=281 sombra_vizinha_toda=1170 | caso3=1(cogumelo) passa_pelo_caso3=7 recusa_copa_tendo_sombra=0 teto_cogumelo=640
OK tri de flora tem testemunha pools=10 chaves_faltando=0 tri_do_asset=10/10 em_cena=94812/94812 pior_caso=500000/500000 teto=500000 tri_por_planta=32.0 vivas=2965 mundo=219696 (colhido, nao asserido: triangle_count e cego a instancia)
```

Quatro números da pauta voltam **por corrida** e não por memória, que é o que o §10 pedia na régua final:
`banda=1540` e `lamina1=1471 (dentro=1325 fora=146)` do §7; `ram_kib=949` e os `971 776 B` do §9;
`tri_pior_caso=500000`; e o `mundo=219696` — que é o número do pin da 29 **re-medido** nesta árvore pelo
`triangle_count()` do mundo, batendo com o publicado, o que nenhuma das doze checagens novas precisava mexer.

E a testemunha de que o refatoramento não moveu régua nenhuma: a checagem 15 saiu
`colunas=16384/16384 sem_vence=0 especies_com_nicho=10/10 esmagadas=-` com
`vence/passa capim=2326/2543 samambaia=15/20 junco=2184/3307 musso=3748/6303 flor_vermelha=149/149
flor_amarela=60/60 flor_roxa=8/8 taipa=99/167 cogumelo=5/7 nenufar=956/956` — **byte a byte** a linha do
`_gate33_fx_verde.log` de 24 checagens, com o `ms` indo de `1431` a `1523`. A checagem agora lê o mapa
memoizado de `_portadores()` em vez de varrer sozinha, e o par `1431 → 1523` é o preço de o mapa carregar
junto os cinco vetores por coluna que as checagens 26 e 27 julgam.

### O braço da árvore antes da perna

O §10 previa, para a checagem 1, que o vermelho viesse de "roda na árvore antes da instalação: **0/11**".
Ele veio, e veio para as doze de uma vez: o worktree desacoplado de `9680fea` (a ponta da `main` antes de
`bdd2ed5` abrir a 33) tem `assets/vegetation/` **inexistente**, `docs/vegetation-provenance.md`
**inexistente**, o desenhador da 30 com `TETO_POR_ESPECIE = 4096` e `_malha()` **procedural**, e o estado
sem `base_y`. Log: `v33_gate36_arvore_antes_da_33.log`, rodapé
`35 checagens 29 falhas 2/29 testes concluidos 23,500 s`, `SCRIPT ERROR` **0**.

| checagem | a linha do vermelho na árvore de `9680fea` |
| --- | --- |
| 17 | `ausencia: DIR_ASSET ausente em vegetation_fx.gd` |
| 18 | `ausencia: DIR_ASSET ausente` (o doc não é alcançado: a ausência da pasta decide antes) |
| 19 | `ausencia: desenhador sem: _ache_mesh _tri_de` |
| 20 | `ausencia: desenhador sem: _ache_mesh _tr_de` |
| 21 | `ausencia: desenhador sem: tetos teto_soma` |
| 22 | `ausencia: BYTES_TRANSFORME=-1 BYTES_CUSTOM=-1 vagas=16384` |
| 23 | `pools=4 custom_mm=0/4 cor_mm=0/4 materiais_distintos=0 shader_override=0/4` (vermelho **por número**, não por ausência: os quatro pools da 30 existiam e pintavam material por espécie) |
| 24 | `ausencia: campos de load ausentes` (o `_campo("load")` não monta: o estado da 30 não tem `base_y`, e `_novo_campo` recusa contrato incompleto) |
| 25 | `ausencia: campo de prova ausente` |
| 26 | `ausencia: mapa de portadores ausente` |
| 27 | `ausencia: mapa de portadores ausente` |
| 28 | `ausencia: desenhador sem: _tri_de` |

Duas coisas este braço ensinou e as duas viraram código nesta mesma folha:

1. **`call` sem nome conferido derruba o passo.** A primeira corrida do braço imprimiu
   `SCRIPT ERROR: Invalid call. Nonexistent function 'tetos'` em duas checagens **velhas** (a 9 e a 13,
   heranças da 30 que nunca precisaram perguntar porque `tetos()` nasceu com a 33) e o censo caiu para
   **33/36** com `2/29 testes concluidos` — vinte e sete falhas em que dezenove checagens simplesmente
   **não existiram**. É o mandato 1 na sua forma medida, e a régua é contar antes de assentar. O conserto são
   três linhas de `_has_method_in` nos dois `fx.call("tetos")`/`fx.call("teto_soma")` e uma chave nova,
   `_faltam_em()`, que nomeia **só** os ausentes: a mensagem conjuntiva antiga diria "`_malha` ausente" numa
   árvore onde `_malha` existia — era o quad procedural, exatamente a peça que esta perna removeu.
2. **`_malha` existir não é a malha ser do pacote.** Na mesma árvore a checagem 19 não caiu por ausência de
   `_malha`, e sim por `_ache_mesh`/`_tri_de`: o procedural da 30 **devolve** `ArrayMesh`. Foi isso que obrigou
   a cláusula `tri_min >= 16` a existir — a única que distingue as dez formas de 36–276 triângulos das quatro
   de 2–8 sem depender de nenhum nome de função.

### Os doze mutantes

Gerados por `_veg33_mutantes.py` (cópia na pasta): cada mutante é uma cópia do runner com **exatamente uma**
linha trocada, conferida pelo gerador — `linhas_tocadas=1` nos doze, e o gerador recusa âncora ambígua
(`MUTANTE … linhas_tocadas=` é a única testemunha de que o arquivo mutants não divergiu do runner). A
lista fechada está em `v33_gate36_mutantes_gerados.log`. Cada log carrega o próprio `STAMP` e o rodapé;
**onze** saem com `36 checagens 2 falhas` — a checagem visada e `todos os testes devolveram true`, que é
consequência dela — e o censo **não** se move, que é a prova de que cada teste emite uma checagem também no
vermelho.

| mutante | o que a linha trocada finge | a linha FALHA |
| --- | --- | --- |
| `byteflip` | um byte do `grass_leafs.glb` invertido no espelho `.tools/veg33mut/` | `sha_iguais=10/11 bytes_iguais=11/11 import=11/11 bytes_soma=74916/74916` |
| `quad` | a superfície esperada fixada em `1` (a forma da cruzeta) | `cru==assin(tri)=10/10 (surf)=5/10` — as cinco de duas superfícies |
| `semoffset` | o `origin.y` do nó ignorado no assado | `bake_bate=0/10 (origin do no)` |
| `teto4096` | os dez pools com o teto herdado da 30 | `tetos=[capim=4096 samambaia=4096 …]`, `distintos=1` |
| `ramsemcustom` | a RAM derivada sem os 16 B do canal | `ram_kib=949 derivado=711 delta=238` |
| `coron` | os dois canais de cor ligados (**#252**) | `custom_mm=10/10 cor_mm=10/10` |
| `loadtick0_jovem` | o load replantando com tick **0** no mundo de 300 passos | `idade=[180..300]` vira `[150..6995]`, `par_diferente=false` |
| `loadtick0_velho` | o load replantando com tick **0** no mundo de 10 568 passos | **verde** — os `36 checagens 0 falhas`. É o **#266** |
| `estagio0` | todo estágio lido como broto | `discrepantes=2455` |
| `ripario` | a ninfa aceita lâmina de **três** células | `nenufar(319 junta=319)` |
| `sombraunida` | a pergunta do vizinho unificada na própria coluna | `vizinho_pelo_instrumento_do_dossie=929` contra `copa_propria=929` |
| `trifora` | a contagem do pacote trocada por `+1` | `tri_do_asset=0/10` |

O `byteflip` não toca em arquivo rastreado: o espelho é `.tools/veg33mut/` (gitignored), montado por
`_veg33_byteflip.py`, que imprime `sha_original=8bc4c0b17c2e64c3 sha_espejo=d64fbb68a362c296 diferentes=True`
e a expectativa `sha_iguais=10/11 bytes_iguais=11/11 import=11/11` — conferida linha a linha contra o log do
mutante. Os dois vereditos são a mesma grandeza lida por dois caminhos, que é o que a casa chama de
testemunha em vez de adjetivo.

### O que o gate das doze **não** prova

- **Shader.** Headless não acorda o `RenderingDevice`: `vento_uniform=0.45`, `shader_le_custom=true` e
  `shader_le_cor=true` são a **string** do programa e os flags do `MultiMesh`, não um pixel. A cláusula
  "sem shader não é prova" do §10 continua pertencendo à sonda com janela — `vento_e_tom_em_janela` e
  `shaders_error_falha_a_sonda` (**#255**) — e ela é o próximo passo desta perna.
- **Transform.** `chao plantado` julga o vértice mais baixo da **malha** contra o carimbo do estado
  (`base_y`), não a vaga instanciada: headless não lê `get_instance_transform`
  (`.tools/_mm_headless_probe.gd`, `P4 iguais=false origin=(0,0,0)`), que é a mesma limitação com que a
  checagem 13 foi desenhada na 30b.
- **Disco.** A checagem 24 corre `clear()` + `plantar_boot(tick)` — as duas linhas do `main.gd` — mas o
  **save** não entra: `SLOT="alpha"` é o arquivo do dono e instrumento nenhum desta casa escreve nele.
  Débito **#247**, com a `world.edits` do arquivo e a recusa por `GEN_VERSION` sem testemunha de janela.
- **Portador do load.** `idade=[150..6995]` no lado velho é a mesma caixa que `tick = 0` devolve, e o
  mutante que finge o tick ignorado ali **passa verde**: quem decide é o lado novo do par (**#266**). Um
  `TICK_VELHO` abaixo de `max(VIDA_PASSOS) - 1 = 6999` reabre o braço — e o número que o reabre é esse.

## 9. As três dentes do desenhador: censo 36 → 39, com vermelho por mutação

A queixa do dono — *"essas cópias não tá legal"* (copiaço de uma cor só) e *"trabalhar o physics ...
mato se debatendo"* (a taipa varrendo ~15× o capim) — é o **#268/#270/#271/#272**, e nenhuma das
checagens 19–28 do §8 a julgava. Entram três dentes no runner (censo **36 → 39**), cada um com o par
verde↔vermelho e a mutação que o faz falhar **pelo motivo certo**, como manda a regra da casa.

**O verde** (log `v33_gate39_verde.log`, exit 0, `SCRIPT ERROR` **0**, `39 checagens 0 falhas
32/32 testes concluidos 32,649 s`) — as três linhas literais:

```
OK cor da folha troca a generica pools=10 genericas_vivas=0 cores_distintas=12 (piso=10)
OK altura e no metro do mundo pools=10 assado_bate=10/10 cru_fora_do_metro=9/10 vao_cru_min=0.040
OK vento e proporcional a altura pools=10 canal_b_bate=10/10 taipa=2.00 capim=0.50 razao=4.0 shader_b=true shader_cor=true
```

**A mutação M-A** — troca do `FOLHA` desligada (`vegetation_fx.gd:672` → `var final_cor: Color = cor`),
a folha fica no menta genérico do pacote. A 29 sai vermelha pelas **duas** cláusulas ao mesmo tempo
(`v33_gate39_mut_corgenerica.log`), e as 30/31 ficam verdes:

```
FALHA cor da folha troca a generica pools=10 genericas_vivas=1184 cores_distintas=8 (piso=10)
39 checagens 2 falhas 31/32 testes concluidos 32,750 s
```

**A mutação M-B** — reescalamento desligado (`vegetation_fx.gd:660` → `var esc: float = 1.0`), a
altura do mundo some e a folha volta aos 14–55 cm crus. A 30 sai vermelha por `assado_bate`, **zero** de
dez batendo com o design dentro de 1 mm (`v33_gate39_mut_semescala.log`); as 29/31 ficam verdes:

```
FALHA altura e no metro do mundo pools=10 assado_bate=0/10 cru_fora_do_metro=9/10 vao_cru_min=0.040
39 checagens 2 falhas 31/32 testes concluidos 32,560 s
```

**A mutação M-C** — o canal de altura virando constante (`vegetation_fx.gd:587` →
`return Color(fase, g, 0.5, jit)`), o `.b` deixando de ser `ALTURA[sp]`. A 31 sai vermelha pelas duas
cláusulas de grandeza (`v33_gate39_mut_canalbconst.log`): só os dois pools cujo design é 0,50 batem, e a
razão taipa/capim desaba de 4,0 para 1,0. As 29/30 ficam verdes, porque o assado da **malha** não passa
pelo `_costume`:

```
FALHA vento e proporcional a altura pools=10 canal_b_bate=2/10 taipa=0.50 capim=0.50 razao=1.0 shader_b=true shader_cor=true
39 checagens 2 falhas 31/32 testes concluidos 32,628 s
```

Cada mutação move **um** arquivo em **uma** linha e derrube **uma** dente sem tocar as outras duas — é a
prova de que os três julgam coisas diferentes (cor, geometria, canal), não a mesma premissa repetida.

### O `cru_fora` é `> 0`, não `== pools` (o #249 pago com a régua na mão)

A primeira versão da dente 30 pedia que **toda** espécie chegasse do `.glb` a mais de 5 cm do design. A
corrida devolveu `cru_fora_do_metro=9/10`: uma erva mínima do pacote tem vão cru de **0,040 m** contra
design de **0,08 m** — **4 cm**, dentro da janela, e não é defeito de código, é propriedade do pacote.
Exigir 10/10 é afirmar algo sobre o conjunto de `.glb` (que nenhum veio perto da altura do mundo) e não
sobre o #271 — é a face geométrica do **#44** invertida: o verde dependeria de um acidente do asset. A
cláusula honesta é `cru_fora > 0` — ao menos uma espécie muda de escala, o que prova que o reescalamento
move geometria — e `vao_cru_min > 0`, que é a leitura tendo acontecido. O número que reabre o `== pools`
é um pacote em que nenhuma espécie nasça perto do design, e ele não é este.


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
- **#252** — `com_canal_de_cor=0` em onze de onze: nenhum asset traz cor de vértice, então a cor por planta
  tinha de escolher um canal. O desenhador escolhe **um só** — `INSTANCE_CUSTOM` (`use_custom_data = true`,
  [`src/rendering/vegetation_fx.gd:237`](../../../src/rendering/vegetation_fx.gd#L237), escrito em
  [`:369`](../../../src/rendering/vegetation_fx.gd#L369)) carregando fase **e** tom — e o `use_colors` do
  `MultiMesh` continua `false` ([`:236`](../../../src/rendering/vegetation_fx.gd#L236)). A cor **base** por
  espécie não vem de material nem de instância: vem do `COLOR` gravado na malha pelo `_assar`
  ([`:609`](../../../src/rendering/vegetation_fx.gd#L609)) e lido no `fragment()`
  ([`:116`](../../../src/rendering/vegetation_fx.gd#L116)), que é o precedente da água.
  *Ponteiros re-derivados nesta passada:* a folha escrevia `:146` e `:451`, e o `:451` era o
  `vertex_color_use_as_albedo = false` do `StandardMaterial3D` velho — peça que a reescrita **aposentou**,
  porque o material agora é um `ShaderMaterial` compartilhado. A segunda fechadura deixou de ser código e
  passou a ser testemunha publicada: `canal_custom=true`, `canal_cor_mm=false`, `cor_de_asset=true` no
  `diagnostics()` (§7). Dono: perna 33, que é a primeira compradora — e paga.
- **#251** — `COPA lida pelo estado colunas=929` contra `SOMBRA_DO_VIZINHO=613`: o estado só chama
  `copa` do pilar da própria coluna ([`vegetation.gd:659-667`](../../../src/world/vegetation.gd#L659-L667);
  `9680fea:src/world/vegetation.gd:501-505` na base da pauta)
  e a coroa que faz sombra no trecho **ao lado** não entra nela. Dono: perna 33 §7.
- **#250** — nenhum portador de **idade do mundo**: `clock.tick` é gravado
  ([`main.gd:1171`](../../../src/main.gd#L1171)) e restaurado (`9680fea:src/main.gd:1319`, hoje
  [`:1325`](../../../src/main.gd#L1325)), mas `plantar_boot()` é chamado antes da restauração e `_pôr()`
  zerava `_age[i]` (`9680fea:src/world/vegetation.gd:655`, hoje o carimbo está em
  [`:965`](../../../src/world/vegetation.gd#L965)) — a planta nascia com zero idade em um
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
- **#263** — `water_surface_y()` pode devolver um plano **abaixo** do topo do terreno: **18 de 1 471**
  colunas com lâmina de uma célula têm o plano tampado por um bloco sólido (`pior_folga=-10,120`, a
  coluna `40,9` é `grama 30 / água 31 / ar 32 / pedra 33`), porque o reconstrutor do campo desce até a
  primeira célula de água e **não para no primeiro sólido** de propósito
  ([`voxel_world.gd:313-318`](../../src/world/voxel_world.gd#L313-L318)). Quem lê o portador como "há
  lâmina rasa logo acima do chão" erra nessas 18: o `nenufar` nasceu nelas por espalhamento e ficou com a
  folha **dentro da pedra**. Dono: perna 33, pago pela cláusula `a vista` do `_recusa_motivo` e pela
  checagem `nenufar pisa o plano da agua` (§6b). O número é **263** e não 261, e a correção é a face do
  costume da casa: esta ficha nasceu escrita como **#261** depois de uma varredura que achou **#259** e
  **#260** tomados em `feat/relogio-clima-ceu-32` — e a **mesma** branch tomou **#261** e **#262** depois
  dela (`47e293e`, 2026-12-02 23:58), sem que nenhuma das duas mãos se visse. Re-varrido nesta árvore
  pelo verbo e por ref: **137** refs naquela hora e **138** na re-corrida desta linha, e nenhum token
  `#2NN` acima de **#262** existe em `*.md` de uma delas — **#263 em diante** está livre à hora desta
  ficha, que é o que o registro do pouso da 26 chama de foto de índice.
- **#264** — **erro de unidade**, não de adjetivo: a fórmula do §6 da pauta dividia o relógio do mundo pela
  cadência de amostragem (`idade = min(VIDA_PASSOS[sp], tick // 96)`) quando `clock.tick` **já é** passo
  de 20 Hz, a mesma grandeza das duas tabelas de ciclo. Para o `tick = 10 568` do rodapé a conta devolvia
  **62**, e 62 está abaixo do `CRESCER_PASSOS` mais baixo das dez espécies (**140**, o piso lido pelo
  gate) — ou seja, estágio **0** para sempre, exatamente o *"não evolui"* que o dono descreveu, consertado
  no documento que o publicou. A fórmula errada tinha uma família, e ela é lida nos dois números: o **170**
  está declarado no comentário de `9680fea:src/world/vegetation.gd:179` (hoje
  [`:270`](../../../src/world/vegetation.gd#L270)), que diz "a coluna é olhada, em média, a cada
  `n / AMOSTRAS_POR_PASSO` ≈ 170 passos", e o **96** é o valor da própria constante
  (`9680fea:src/world/vegetation.gd:50`, hoje [`:92`](../../../src/world/vegetation.gd#L92)) — nem uma
  conversão cabe entre cadência de leitura e idade de planta. Dono: perna 33, pago por
  `_idade_do_boot()` ([`:951`](../../../src/world/vegetation.gd#L951)) e pela checagem
  `idade do boot segue o tempo do mundo` com as três cláusulas (teto pelo mundo, piso existindo,
  parâmetro chegando ao estado).
- **#265** — `musso` **não é erro de digitação de documento**: a palavra é chave viva em quatro lugares —
  `SP_NOMES` ([`vegetation.gd:45`](../../../src/world/vegetation.gd#L45)), `NOMES`
  ([`vegetation_fx.gd:57`](../../../src/rendering/vegetation_fx.gd#L57)), a string do F3
  ([`hud.gd:280-282`](../../../src/ui/hud.gd#L280-L282), que lê `vg.get("musso", -1)`) e a lista de chaves
  do gate ([`vegetation_world_test.gd:56`](../../../tests/vegetation_world_test.gd#L56)) — então trocá-la é
  mexer no contrato de `diagnostics()` publicado, e **esta perna não faz isso dentro do commit do nenufar**.
  A mesma classe tem segundo membro, este só em comentário e **pago por esta folha**: `plão` por `plano`,
  uma vez em cada linha de [`vegetation_fx.gd:43-44`](../../../src/rendering/vegetation_fx.gd#L43-L44),
  trocado na mesma passada do nenufar porque é linha neutra — o `wc -l` do arquivo não se moveu e nenhum
  ponteiro da pauta envelheceu com ele.
  Proveniência medida: `git log -1 -S musso -- src/world/vegetation.gd` = `314e89d`, ou seja, **já estava
  na `main`** quando a 33 abriu — é furo da casa com dono, não defeito desta folha; o que ela paga é a
  ficha com o write-set nomeado, porque um leitor que corrige a palavra no documento perde a chave que o
  F3 imprime.
- **#266** — **o tick do load é invisível para o mundo velho.** `_idade_do_boot`
  ([`vegetation.gd:951-955`](../../../src/world/vegetation.gd#L951)) faz `teto = min(VIDA_PASSOS[sp] - 1, tick)`
  — **limita**, nunca levanta — e `max(VIDA_PASSOS) - 1 = 6999` fica abaixo dos `10 568` passos de
  `TICK_VELHO`. Correr o load com `plantar_boot(0)` nesse palco devolve o **mesmo** `idade=[150..6995]` de
  correr com o tick: a checagem 24 na primeira forma (`com_idade == vivas`, `max <= tick`) saiu **verde** com
  o mutante que ignorava o disco — `v33_gate36_mut_loadtick0_velho.log`, `36 checagens 0 falhas`. Medido, não
  deduzido, e pago na mesma passada: a checagem vira **par** (`TICK_VELHO` × `TICK_CARIMBO`), o mutante do
  lado novo morde (`idade=[180..300]` → `[150..6995]`, `par_diferente=false`) e a cláusula que decide passa a
  ser a **diferença** entre os dois, não a existência da idade. Consequência para quem vier: um `TICK_VELHO`
  abaixo de 6999 reabre o braço simples, e o número que nomeia a fronteira é esse. Dono: pago por esta
  passada, com a face do **#250** que restou aberta no disco — **#247**.
- **#267** — **`SOMBRA_DO_VIZINHO=613` e `_sombra_vizinha` não são a mesma pergunta.** A ficha do **#251** no
  §7 da pauta compara `COPA=929` com `613`, e o `613` vem de `_veg33_carriers.gd:110-120`: "o bloco no **topo
  da coluna vizinha** é LEAVES/WOOD?" — `surface_height` do vizinho. O predicado que o `COPA_OK == 3` consulta
  é outro: `_sombra_vizinha` varre `JANELA_SOMBRA = 5` voxéis acima do **próprio** chão
  ([`vegetation.gd:828-845`](../../../src/world/vegetation.gd#L828)). No mesmo conjunto (seca ∧ solo do
  capim) os dois devolvem **613** e **281**. A folha publicava um como se fosse o outro, e o gate agora imprime
  os três na mesma linha — `v33_gate36_verde.log`: `copa_propria=929 | vizinho_pelo_instrumento_do_dossie=613
  (o 613 do §7) vizinho_pelo_estado_em_solo_de_capim=281 (o que a clausula usa) … sombra_vizinha_toda=1170`.
  Dono: a re-derivação do §7/§9 da pauta no commit de documentos desta perna, com o portador do teto do
  cogumelo nomeado como a leitura que a cláusula usa (281 ≤ 640), não a que o instrumento mediu.

## 10. A sonda com janela: o shader compila na GPU real, o vento move pixels e o braço inválido sai com exit 0

O §7 e o §8 fecham com a mesma confissão: headless não acorda o `RenderingDevice`, então nenhuma das
corridas acima afirma que o `_SH_VENTO` **compila** nem que o deslocamento de vértice **chega a um
pixel**. Esta seção é a corrida que falta, no braço que a pauta §10 prometia — quatro braços num
processo só, em janela, com a GPU real ligada (`Vulkan 1.4.359 - Forward+ - Using Device #0: AMD - AMD
Radeon RX 9060 XT` impresso no banner), a `src/main.tscn` inteira e a semente `20261116`.

**O instrumento** é `.tools/_veg33_janela.gd` (cópia rastreada aqui:
[`_veg33_janela.gd`](_veg33_janela.gd)). A cena roda o boot até `tri > 100 000` com a fila de malha
vazia, a HUD e o corpo do jogador saem do quadro, uma `Camera3D` propia entra no olho do jogador e um
passeio de `GUINADAS = 8` escolhe o enquadro com mais folha **antes** de qualquer braço correr — os
quatro julgam o mesmo quadro, e o que muda entre eles é só o `material_override` do mesmo nó
([`_braco`](_veg33_janela.gd#L202), [`_aplica`](_veg33_janela.gd#L232)). As quatro réguas por braço são:
a **testemunha de cena** (`pools`, `desenhadas`, `malha_tri`, o nome do material) impressa **antes** dos
pixels, e três baldes sobre `176 640` amostras (`1280 × 720`, passo 2, topo e rodapé excluídos) — `frio`,
`quente` e `fora` — mais a fração de pixels que mudou entre dois quadros `0,6 s` apartados.

**As linhas, verbatim de `v33_janela.log`** (exit **0**, `SCRIPT ERROR` **0**, `SONDA33` **20** linhas):

```
SONDA33 tag=v33j frames_ate_pronto=1 tri=219696 pools=10 instancias=1623 resync=false
SONDA33 tag=v33j PIOR yaw=0 frio=50448
SONDA33 tag=v33j BRACO=real ESTADO camera=true current=true pools=10 desenhadas=1666 malha_tri=70648 material=ShaderMaterial/
SONDA33 tag=v33j BRACO=real tam=1280x720 amostras=176640 frio=50425 quente=0 fora=126215 frac_mudou=0.0269
SONDA33 tag=v33j BRACO=vento_so ESTADO camera=true current=true pools=10 desenhadas=1697 malha_tri=71744 material=ShaderMaterial/S33VentoSo
SONDA33 tag=v33j BRACO=vento_so tam=1280x720 amostras=176640 frio=38458 quente=0 fora=138182 frac_mudou=0.1731
SONDA33 tag=v33j BRACO=sem_shader ESTADO camera=true current=true pools=10 desenhadas=1737 malha_tri=73212 material=StandardMaterial3D/StandardMaterial3D
SONDA33 tag=v33j BRACO=sem_shader tam=1280x720 amostras=176640 frio=51270 quente=0 fora=125370 frac_mudou=0.0034
SONDA33 tag=v33j BRACO=api_ruim ESTADO camera=true current=true pools=10 desenhadas=1770 malha_tri=74452 material=ShaderMaterial/S33ApiRuim
SONDA33 tag=v33j BRACO=api_ruim tam=1280x720 amostras=176640 frio=39075 quente=0 fora=137565 frac_mudou=0.0013
SONDA33 tag=v33j FIM
```

### O que cada braço decide

- **`real` — o material adotado compila e move pixels.** `material=ShaderMaterial/` (vazio depois da
  barra porque `Shader.new()` não ganha `resource_name`, ao contrário dos dois braços sintéticos) com
  **zero** `SHADER ERROR` e `frac_mudou=0.0269` contra o **0.0034** do braço estático: **×7,9**. É a
  testemunha que faltava às cláusulas [`vegetation_fx.gd:172-173`](../../../src/rendering/vegetation_fx.gd#L172)
  — `VERTEX.x/z += ... * vento * tom_inst.b * curv` — lida na GPU com as dez malhas `.glb` de verdade,
  não um `QuadMesh` montado dentro da sonda. O `malha_tri=70648` da linha de cena é o corpo dos dez
  pools em quadro contra os `219696` do mundo: a flora é **32 %** da geometria desenhada.
- **`vento_so` — a régua se move com vento puro.** [`_SH_VENTO_SO`](_veg33_janela.gd#L64): mesmo
  deslocamento de vértice, fragmento cinza chato, nenhum `INSTANCE_CUSTOM`. `frac_mudou=0.1731` prova
  que a régua **vê** movimento de vértice, então o 0,0269 do `real` não é "sonda fraca demais" — é
  amplitude menor, **por construção e com aritmética lida no código**: o controle usa o `uniform vento`
  no default próprio (**0.45**, [`_veg33_janela.gd:66`](_veg33_janela.gd#L66)), o material embarcado é
  `VENTO = 0.14` ([`vegetation_fx.gd:115`](../../../src/rendering/vegetation_fx.gd#L115), empurrado no
  uniform em [`:852`](../../../src/rendering/vegetation_fx.gd#L852)) **e** multiplica por
  `tom_inst.b = ALTURA[sp]` em metros, que é abaixo de 1 para quase toda espécie. 0,45 / 0,14 = **3,2×**
  do gap; o resto é o termo de altura — que é justamente o dente 31 do gate (§9). O balde
  `frio` cair de 50 425 para **38 458** é a outra leitura da mesma linha: o fragmento cinza tirou a
  folha do balde verde, e **12 000 pixels** é a impressão da flora no quadro.
- **`sem_shader` — o tom tem portante sem shader.** [`_sem_shader()`](_veg33_janela.gd#L257) troca o
  `ShaderMaterial` por um `StandardMaterial3D` com `vertex_color_use_as_albedo = true` e **nenhum**
  `vertex()`, o caminho do braço D da escolha de forma. `frio=51270` — **mais** verde que o braço real —
  diz que a cor da folha vem do `COLOR` assado na malha e não do `fragment()`: se o shader caísse, a
  idade na cor continuaria desenhada (o vento, não). E o **0.0034** é o **chão da régua neste quadro**:
  não é zero, e esta folha **não** atribui causa — o quadro não é flora sozinha (mundo, água, céu), e o
  que os 0,34 % são não foi medido aqui. O parâmetro honesto é que a diferença entre os braços se lê
  **contra** o chão, não contra zero.
- **`api_ruim` — o negativo proposital que paga o #255.**
  [`_SH_API_RUIM`](_veg33_janela.gd#L80) chama `get_multimesh_color(INSTANCE_ID)`, que **não é**
  built-in do 4.7.2. O veredito é a razão de o braço existir: **10** blocões de
  `SHADER ERROR: No matching function found for: 'get_multimesh_color'.` + **10** de
  `ERROR: Shader compilation failed.` num processo que termina com **exit 0** e ainda pinta
  `frio=39075` pixels verdes no mesmo enquadro. Um gate que confere *(exit code, pixels não-zero)*
  lê isto como "shader ok". A regra que o braço instala, então: **grepar o stdout**, e atribuir por
  **linha de fonte citada** (`E   6->  cor_mm = get_multimesh_color(INSTANCE_ID);`) — os dez blocos
  citam a linha 6 do shader ruím e **nenhum** cita as linhas do `_SH_VENTO` nem do `_SH_VENTO_SO`
  (`grep "^SHADER ERROR" | grep -vc get_multimesh_color` → **0**).

### Os dois limites desta corrida, escritos como limites

**A ordem das linhas do log não é ordem de causa.** Os dez blocos de erro caem fisicamente entre as
linhas 2085 e 2294 do arquivo — **antes** da linha de cena do próprio `api_ruim`, que está na 2302. Isso
é intercalação de fluxo (stdout com buffer, stderr sem), não um erro do braço antes de ele existir: é a face do
**#98** nesta corrida, e é por isso que a atribuição acima se faz pelo texto citado e pela contagem, não
pela posição.

**`quente=0` nos quatro braços não é defeito do tom.** A plataforma onde o jogador nasce é relva, e o
braço não anda o mundo atrás de planta velha — o `passeio` escolhe o enquadro com mais **frio**. A
afirmação da idade na cor não é julgada aqui: ela é julgada headless pelo dente 29 do gate
(`genericas_vivas=0`, `cores_distintas=12`, §9). O que a sonda com janela compra é **compilação**,
**movimento** e **portante**, e são essas três palavras que as linhas acima pagam.

**A janela é uma só, numa semente só.** `20261116`, o olho do jogador do boot, sem slot de teste no
disco — o **#247** da 30b continua aberto e vale para esta perna igual: o caminho do load com
reconstrução em fatias tem testemunha no braço `loadflora` da 30b, não aqui.

**STAMP da corrida.** `head=ec59a8c`, `src_tree=7b3d8860755a`, `tests_tree=6a4731447fb0`;
`git status --porcelain -- src tests` = **4** arquivos, e são os quatro da outra frente
(`src/entities/player.gd`, `src/rendering/water_fx.gd`, `src/world/voxel_world.gd`,
`tests/water_world_test.gd`) — **nenhum** arquivo desta perna estava sujo quando a janela rodou, então a
árvore julgada é a commitada. O relógio da linha é **local** (**#58**); o vínculo é o `STAMP` acima,
conferido contra o git depois da corrida.

**Os quadros.** Oito PNGs saem da corrida, o par `a`/`b` de cada braço —
`_veg33_janela_real_{a,b}.png`, `_veg33_janela_vento_so_{a,b}.png`, `_veg33_janela_sem_shader_{a,b}.png`,
`_veg33_janela_api_ruim_{a,b}.png` — 1 280 × 720 cada. A pasta leva `.gdignore` desde a abertura da
perna, que é o conserto local do **#47** e a razão de nenhum deles pedir `.png.import` no clone limpo.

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

# o gate do estado (§6), a sonda que explicou o vermelho da ninfa e a suíte da casa
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/vegetation_world_test.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_nicho_probe33.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg33_pocket.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . tests/smoke_test.tscn

# o que a malha importada traz (§7): as constantes da engine, o fmt= decodificado por superfície,
# a cadeia do nó contra a caixa crua — e o diagnostics() do desenhador na sessão real
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg33_bits.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg33_mat.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .tools/_veg33_peso.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://.tools/_veg33_diag.gd

# o gate das doze (§8): a sonda de projeto, o gerador de mutantes, o espelho com um byte trocado e a
# bateria serial (verde + braço da árvore antes da 33 + doze mutantes, cada log com o próprio STAMP)
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://.tools/_veg33_api_probe.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://.tools/_veg33_gate_probe.gd
python docs/evidence/vegetacao-modelada-33/_veg33_mutantes.py
python docs/evidence/vegetacao-modelada-33/_veg33_byteflip.py
bash docs/evidence/vegetacao-modelada-33/_veg33_bateria.sh
# o braço da árvore antes da perna precisa de worktree próprio, porque a bancada roda no res:// do projeto:
#   git worktree add C:/tmp/veg33-pre 9680fea --detach
#   cp tests/vegetation_world_test.gd C:/tmp/veg33-pre/tests/
#   cd C:/tmp/veg33-pre && <binário> --headless --path . --import
#   cd C:/tmp/veg33-pre && <binário> --headless --path . --script res://tests/vegetation_world_test.gd

# a sonda com janela (§10) — a ÚNICA testemunha de que o shader compila na GPU real. O pré-gate vem
# antes (**#254**: um SCRIPT ERROR dentro de _initialize aborta antes do quit() e o processo strandeda):
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --check-only --script res://.tools/_veg33_janela.gd
.tools/Godot_v4.7.2-stable_win64_console.exe --path . --script res://.tools/_veg33_janela.gd > .tools/_veg33_janela_v33j.log 2>&1
# e a régua do #255, que é o stdout e não o exit code (exit foi 0 com dez blocos de erro dentro):
grep -c "^SHADER ERROR" .tools/_veg33_janela_v33j.log                              # 10
grep "^SHADER ERROR" .tools/_veg33_janela_v33j.log | grep -vc get_multimesh_color  # 0
grep -c "SCRIPT ERROR" .tools/_veg33_janela_v33j.log                               # 0
```

Os arquivos `.tools/` estão **fora** do git por design (a bancada é `.tools/`): as cópias desta
pasta são a testemunha do instrumento, os números entram na pauta como números do mundo, não do arquivo.
Diferente das outras cinco, a sexta régua lê o caminho **rastreado** — os onze `.glb` de
`assets/vegetation/` estão **no git**, cada um com o `.import` ao lado, e a origem, a licença CC0 e o
SHA-256 por arquivo estão em
[`../../vegetation-provenance.md`](../../vegetation-provenance.md). É por isso que ela só pôde correr
depois do `--import`: sem o sidecar, `load()` do `.glb` não devolve `PackedScene` nenhum.
