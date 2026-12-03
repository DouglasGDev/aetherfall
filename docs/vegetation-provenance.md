# Proveniência da vegetação modelada

A flora do jogo é desenhada por [`src/rendering/vegetation_fx.gd`](../src/rendering/vegetation_fx.gd).
É **fato** desde `4fce49b`, o commit de assets da perna 33
([`docs/planos/33-vegetacao-modelada-idade-e-vento.md`](planos/33-vegetacao-modelada-idade-e-vento.md)):
as malhas viraram os onze `.glb` de **`assets/vegetation/`**, rastreados
com o `.import` ao lado, e a cruzeta procedural saiu de
[`src/rendering/vegetation_fx.gd`](../src/rendering/vegetation_fx.gd) — a checagem 19 do gate assina as
duas pontas (`malha vem de glb e nao de quad pools=10 gaveteiro=10 sem_malha=0 cru==assin(tri)=10/10
publicado=10/10 tri_min=16 tri_max=276 tri_malha=[36 76 32 16 76 76 76 276 48 52] cor_de_asset=true`,
`v33_gate39_verde.log`). Dez dos onze estão em cena; o décimo primeiro é o `ground_grass` do gaveteiro,
que a perna recusou por ter **2** triângulos. A instalação em si segue
o mesmo contrato do som ([`docs/audio-provenance.md`](audio-provenance.md)): **CC0, cópia byte a byte, sem
reexport.** O SHA-256 de `assets/vegetation/<arquivo>.glb` é o SHA-256 do membro dentro do zip que a
Kenney publica, o que deixa a conferência mecânica:

```sh
# na raiz do repositório; exit 1 se algum arquivo divergir do membro, faltar .import ao lado,
# ou o zip não bater no SHA publicado abaixo
python docs/evidence/vegetacao-modelada-33/_veg33_instala.py
```

O instrumento precisa do zip de fonte em disco (`C:/tmp/veg/kenney_nature-kit.zip`), porque é a
**igualdade com o membro** que ele prova. Sem o zip, a conferência fica no outro lado — o hash dos
arquivos rastreados:

```sh
# na raiz do repositório (os caminhos dentro da lista são relativos à raiz); exit 0, 11 × OK
sha256sum -c docs/evidence/vegetacao-modelada-33/v33_sha256_install.txt
```

Nada foi retopologizado, reescalado, reamostrado nem convertido: mexer no arquivo mudaria o hash e a
promessa de origem deixaria de ser verificável. Escala, cor e vento se aplicam em runtime, no nó e no
material — o arquivo em disco permanece o que o autor publicou.

## O pacote de origem

| Pacote | Autor | Onde | Licença (evidência lida) | SHA-256 do zip | Tamanho | Membros `.glb` | Arquivos usados |
|---|---|---|---|---|---|---|---|
| Nature Kit **2.1** | Kenney Vleugels (www.kenney.nl) | [kenney.nl/assets/nature-kit](https://kenney.nl/assets/nature-kit) | `License.txt` dentro do próprio zip: "License: (Creative Commons Zero, CC0)" — texto inteiro abaixo | `fa7974a0d342bfe63c38664ba9f8ec1a4aab8ea25f099bdc56870e33588c4d9d` | 10 537 521 B | **329** (`nomes_unicos=329`) | **11** |

A licença foi lida **no arquivo que viaja dentro do zip**, não na página: o membro `License.txt` tem
**611 bytes**, SHA-256 `cb96b75e3560ac78d7a53ce6f083f4cdb5c53faea6141b62d63458dcfe1e4b9d`, **23 CR** e
**22 LF** — ou seja, CRLF de ponta a ponta com a última linha sem terminador, medido por
`bytes.count(13)` / `bytes.count(10)` e não por `grep -c`, que é mudo para `\r`.

## Arquivo por arquivo

Os onze `.glb` que entraram, na ordem da tabela de espécies do dossiê 33 §9. A coluna `.import` diz se o
sidecar gerado pelo engine está ao lado — sem ele o arquivo é carga no disco e nunca chega ao jogo.

| Arquivo no disco | Espécie no jogo | bytes | SHA-256 | `.import` | vs. membro do zip |
|---|---|---|---|---|---|
| `grass_leafs.glb` | 1 capim | 4608 | `8bc4c0b17c2e64c34e1acbf7c4a2fd8c04cfcd7155328e61767887b2ced112c7` | sim | IGUAL |
| `crops_leafsStageA.glb` | 2 samambaia | 7144 | `f30d55780aa6668316a272eac8ea908e981d16fea7dc4fd1de4e68aa8170cee2` | sim | IGUAL |
| `plant_flatTall.glb` | 3 junco | 3480 | `b192523736f32754788de4dc7a5dcf30a58322b260ec8969120c91432a10b633` | sim | IGUAL |
| `ground_grass.glb` | (rejeitado — ver abaixo) | 1576 | `da741e8ab34ca70c0c85ccda21538558a798188db2f1e265885bcdd226a5cca2` | sim | IGUAL |
| `flower_redA.glb` | 5 flor vermelha | 7104 | `171930b7789ddbf735af3745576b5393750beb9133b9ff4a444bb6bb2986c020` | sim | IGUAL |
| `flower_yellowA.glb` | 6 flor amarela | 7120 | `8a3b08cd2ca411c21f9c581d5bda651d78b13c50cba45ad8fa0389398ead6d1d` | sim | IGUAL |
| `flower_purpleA.glb` | 7 flor roxa | 7112 | `f6fc34c96a03420a74fe36d4c2d0ec88f15204fcad99cd1416c3c4ecb22e48c4` | sim | IGUAL |
| `crops_bambooStageA.glb` | 8 taipa | 22092 | `7bafbd69c78b1f6b92fe72e8fd6d1b6ea4b25d6af141c0baa85c27b60aa34e41` | sim | IGUAL |
| `mushroom_tan.glb` | 9 cogumelo | 5804 | `455cbacdcdac82cc20420c3f21eaba3ff2fbceadb2e13d35a39d52130dba5a80` | sim | IGUAL |
| `lily_small.glb` | 10 nenufar | 5664 | `38184c9eeb560acabd4d7f1d16852422df056edf0b318c97854c250e048cad3c` | sim | IGUAL |
| `plant_bushSmall.glb` | 4 musso | 3212 | `a9620a7d1fb165ae68d323676f80dbb2a9e3aafb21110d18d18d90b07026b91d` | sim | IGUAL |

`conferidas=11 iguais=11 com_import=11/11 bytes_soma=74916` — a linha fechada do instrumento, na
testemunha [`docs/evidence/vegetacao-modelada-33/v33_instala_proveniencia.log`](evidence/vegetacao-modelada-33/v33_instala_proveniencia.log).
São **22** arquivos em `assets/vegetation/` (11 `.glb` + 11 `.glb.import`) e **zero** imagens: os
arquivos de textura, `.png`/`.jpg`/`.tga`/`.webp`/`.ktx`, somam **0** na pasta, e isso é o sentido de a
linha "nenhum arquivo de textura existe" continuar verdadeira depois desta perna.

## A licença, inteira

Copia do membro `License.txt` do zip, byte a byte (tabs preservadas):

```
	

	Nature Kit (2.1)

	Created/distributed by Kenney (www.kenney.nl)
	Creation date: 29-04-2020 01:02

			------------------------------

	License: (Creative Commons Zero, CC0)
	http://creativecommons.org/publicdomain/zero/1.0/

	This content is free to use in personal, educational and commercial projects.
	Support us by crediting Kenney or www.kenney.nl (this is not mandatory)

			------------------------------

	Donate:   http://support.kenney.nl
	Request:  http://request.kenney.nl
	Patreon:  http://patreon.com/kenney/

	Follow on Twitter for updates:
	http://twitter.com/KenneyNL
```

A atribuição que o próprio texto pede ("Support us by crediting Kenney", e ele diz que não é mandatório)
é o que a linha da tabela de pacotes em
[`THIRD_PARTY_LICENSES.md`](../THIRD_PARTY_LICENSES.md) entrega. Uma emenda de instrumento, e ela é
registrada porque a casa cobra testemunha completa: a folha de pauta desta perna arquivou a licença
**cortada** — `_veg33_provenance.py:74` imprimia `[:400]` de 611 bytes, então a metade de baixo do texto
não estava na evidência. O `_veg33_instala.py` imprime o inteiro, e a linha `cr=23 lf=22` existe para o
leitor conferir que o bloco acima não foi normalizado ao entrar aqui.

## O que o `--import` fez, e o que entrou no commit

O sidecar de cada arquivo **não** foi escrito à mão: ele é o que o engine produz. A instalação correu

```
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --import
```

com **exit 0**, **5,5 s** e a barra "(Re)Importando Recursos (11 steps)" — onze passos, um por `.glb`,
e os **11** sidecars apareceram ao lado dos arquivos. O `git status --porcelain` antes e depois difere
**só** por `?? assets/vegetation/`: nenhum arquivo rastreado foi tocado, e os quatro arquivos sujos da
frente da água (`src/entities/player.gd`, `src/rendering/water_fx.gd`, `src/world/voxel_world.gd`,
`tests/water_world_test.gd`) não passam por ali. Cada sidecar carrega o `uid://` que o engine sorteu
para o arquivo — é por ele que a cena referencia a malha sem caminho string:

| Arquivo | `uid` no sidecar |
|---|---|
| `grass_leafs.glb` | `uid://dl56ljc5jb6cr` |
| `crops_leafsStageA.glb` | `uid://02s03u1iyt2s` |
| `plant_flatTall.glb` | `uid://lxpij3v2xv3f` |
| `ground_grass.glb` | `uid://grn8dl186jff` |
| `flower_redA.glb` | `uid://c6vagu18kq6fe` |
| `flower_yellowA.glb` | `uid://c0j64acaccs7i` |
| `flower_purpleA.glb` | `uid://ht12xs8hrstw` |
| `crops_bambooStageA.glb` | `uid://7xuxe6kvqkyc` |
| `mushroom_tan.glb` | `uid://coghk6ro1qc8j` |
| `lily_small.glb` | `uid://b8mddiv28rw3p` |
| `plant_bushSmall.glb` | `uid://daa7khplh8bwi` |

Os parâmetros do import ficaram no **default** do engine — `meshes/generate_lods=true`,
`meshes/create_shadow_meshes=true`, `nodes/apply_root_scale=true` com `root_scale=1.0`,
`gltf/naming_version=2`. Isso é decisão desta perna, não esquecimento: o `apply_root_scale` com escala
**1,0** é o que garante que a malha entra no mundo do tamanho que o autor publicou, e o §4 do dossiê 33
amarra o `y=0` da base ao chão da coluna pelo nó, não pelo import.

## A malha de cada um, medida no engine

Não é o catálogo do site: é o que `load()` devolve nesta engine, lido por
[`docs/evidence/vegetacao-modelada-33/_veg33_instalado.gd`](evidence/vegetacao-modelada-33/_veg33_instalado.gd)
na sonda headless [`v33_load_installado.log`](evidence/vegetacao-modelada-33/v33_load_installado.log).
Essa sonda carrega **`res://assets/vegetation/`** — o caminho rastreado, o mesmo que o `Rodar.bat` do dono
abre — e não o banco gitignored. A antecedente,
[`_veg33_load.gd`](evidence/vegetacao-modelada-33/_veg33_load.gd) em
[`v33_load_assets.log`](evidence/vegetacao-modelada-33/v33_load_assets.log), media `res://models/_veg32/`
antes da instalação e prometia virar testemunha do instrumento quando o asset fosse instalado; virou, e a
promessa dela é o que a coluna `banco=` da corrida nova confere. `tri` é o total de triângulos da primeira
malha do cena; `ax/ay/az` são as dimensões da caixa **local**, em metros; `mats` e `texslot` são materiais
e slots de textura **da malha**.

| arquivo | tri | vert | mats | texslot | ax | ay | az | KB |
|---|---|---|---|---|---|---|---|---|
| `grass_leafs` | 36 | 84 | 1 | **0** | 0,23 | 0,14 | 0,26 | 4 |
| `crops_leafsStageA` | 76 | 148 | 1 | **0** | 0,39 | 0,43 | 0,39 | 6 |
| `plant_flatTall` | 32 | 50 | 1 | **0** | 0,27 | 0,28 | 0,27 | 3 |
| `ground_grass` | 2 | 4 | 1 | **0** | 1,00 | 0,00 | 1,00 | 1 |
| `flower_redA` | 76 | 134 | 2 | **0** | 0,16 | 0,29 | 0,18 | 6 |
| `flower_yellowA` | 76 | 134 | 2 | **0** | 0,16 | 0,19 | 0,18 | 6 |
| `flower_purpleA` | 76 | 134 | 2 | **0** | 0,16 | 0,24 | 0,18 | 6 |
| `crops_bambooStageA` | 276 | 540 | 1 | **0** | 0,34 | 0,55 | 0,31 | 21 |
| `mushroom_tan` | 48 | 104 | 2 | **0** | 0,19 | 0,15 | 0,22 | 5 |
| `lily_small` | 52 | 98 | 2 | **0** | 0,19 | 0,04 | 0,22 | 5 |
| `plant_bushSmall` | 16 | 48 | 1 | **0** | 0,38 | 0,21 | 0,34 | 3 |

`malhas=11 iguais_ao_banco=11 tri_soma=766 kb_soma=66 por_carga_us=1201 com_canal_de_cor=0`. A tabela é
idêntica nas duas árvores linha a linha — `iguais_ao_banco=11` é a asserção que a sonda faz sozinha, com
`tri`/`KB` do banco copiados dentro dela — e isso é o sentido de a instalação ter sido cópia byte a byte:
o `--import` gera o `.scn` ao lado, **não** retopologiza nem reescala. As duas consequências que importam
para o contrato de terceiros: **nenhuma** malha puxa textura (`texslot=0` em 11/11) e **nenhuma** tem canal
de cor no vertex (`comcor=0` em 11/11), então o pacote entra como geometria pura, sem payload de imagem —
a cor do vento e da idade é o `INSTANCE_CUSTOM` do material do projeto, e a imagem continua sendo, neste
sentido, código nosso. Os 66 KB de geometria são todo o payload de terceiro que a flora carrega.

O custo do `load()` dos onze, medido na mesma corrida: `carga_us=13211` **dentro do processo**, contra os
`carga_us=12986` do banco — **1,18 ms por arquivo**, com `wall_us=28243`. A régua contra a qual a perna 33
propõe qualquer aumento de custo de boot é a do dossiê 30 (`936–962 ms` de geração, `4,2–5,0 s` de
malharia): os 13 ms dos onze `.glb` são **1,4 %** do menor daqueles números, e por isso "buscar modelo da
internet" cabe no boot sem mexer em teto nenhum.


## O que foi rejeitado, e o número da rejeição

O banco de candidatos mediu **26** malhas do mesmo pacote
([`docs/evidence/vegetacao-modelada-33/v32_banco_mallas.log`](evidence/vegetacao-modelada-33/v32_banco_mallas.log),
`candidatos=26 tri_soma=2609`) e **15** ficaram de fora por custo ou por forma. Um caso é diferente e é
o único que explica um arquivo instalado que o jogo não desenha:

- **`ground_grass.glb` entra no disco e não entra na cena.** A régua do dossiê 33 §5 o mede como
  `tri=2 ax=1.00 ay=0.00 az=1.00` — um plano de um metro deitado, `ay=0,00`: nenhuma altura, portanto
  nenhuma curvatura para o vento do `vertex()` morder, e é exatamente o "mato feio" que o dono rejeitou.
  Ele está rastreado porque a checagem 1 do gate da perna conta **11** `.glb` em `assets/vegetation/` e a
  recusa vive na **escolha do gaveteiro** (a espécie 4 é `plant_bushSmall`, 16 tri, 0,21 m de altura), não
  na pasta. Rejeitar o arquivo sem rejeitar a linha do gate seria das duas coisas uma mentira.

## O que **não** veio para cá

- **Nenhum asset do Veloren.** O repositório deles distribui código **e** `assets/voxygen/**` sob um
  único `LICENSE` GPL-3.0 — 645 arquivos de áudio, 312,35 MB, medidos em 2026-11-18. A regra é o item 8
  de [`AGENTS.md`](../AGENTS.md): inspiração de idéias, não de arquivos. Nenhum `.glb`, `.mesh` ou
  material deles entra neste diretório.
- **Nenhum asset do Minecraft**, cujos arquivos são proprietários.
- **Nenhuma textura de terceiro**, e o `texslot=0` da tabela acima é a medição disso, não a afirmação do
  catálogo. As texturas de **bloco** continuam pixel a pixel em
  [`src/world/voxel_atlas.gd`](../src/world/voxel_atlas.gd).

## De onde sai cada número

| Número | Corrida | Testemunha |
|---|---|---|
| `zip_sha256`, `bytes=10537521`, `329` membros | re-hash do zip de fonte na passada da instalação | [`v33_instala_proveniencia.log`](evidence/vegetacao-modelada-33/v33_instala_proveniencia.log) linhas 1–2 |
| os 11 SHA + `conferidas=11 iguais=11` + `bytes_soma=74916` | `python docs/evidence/vegetacao-modelada-33/_veg33_instala.py`, exit 0 | mesma linha 14 do mesmo log |
| `License.txt` 611 B, `cb96b75e…`, `cr=23 lf=22` | mesma corrida, `bytes.count` | linha 15 do mesmo log |
| `--import`: exit 0, 5,5 s, 11 steps, 11 sidecars | `.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --import` na raiz, com `git status --porcelain` conferido antes e depois | stdout da corrida, arquivado com esta pasta |
| `tri`, `vert`, `mats`, `texslot`, `ax/ay/az`, `KB`, `por_carga_us=1201` | sonda headless `_veg33_instalado.gd` no caminho **rastreado** (watchdog de 120 quadros, pelo **#254**) | [`v33_load_installado.log`](evidence/vegetacao-modelada-33/v33_load_installado.log) com `iguais_ao_banco=11` |
| `por_carga_us=1180`, `carga_us=12986` do **banco** (a antecedente) | sonda headless `_veg33_load.gd` em `res://models/_veg32/` | [`v33_load_assets.log`](evidence/vegetacao-modelada-33/v33_load_assets.log) |
| `candidatos=26 tri_soma=2609` dos rejeitados | sonda `_veg32_measure.gd` no banco gitignored | [`v32_banco_mallas.log`](evidence/vegetacao-modelada-33/v32_banco_mallas.log) |
| `sha256sum -c` com **11** `OK`, exit 0 | conferência rodado na raiz contra a lista gerada dos próprios arquivos | [`v33_sha256_install.txt`](evidence/vegetacao-modelada-33/v33_sha256_install.txt) |

Os `uid` da tabela do import foram lidos dos **próprios sidecars rastreados** (`grep -o 'uid="…"'`), não
de memória, e a linha `imagens=0` veio de `ls assets/vegetation/ | grep -ci 'png|jpg|jpeg|tga|webp|ktx'`.
Nenhum número desta folha é digitado à mão; o [`v33_sha256_disk.txt`](evidence/vegetacao-modelada-33/v33_sha256_disk.txt)
arquivado na pasta é a testemunha **anterior** — ele hashia os arquivos em `models/_veg32/`, o banco
gitignored de onde a cópia saiu, e os caminhos daquela lista não são os desta pasta. E nenhuma linha de
`src/` sai desta folha: [`Channel.COUNT`](../src/world/aether_field.gd#L9) continua **3**, `FORMAT_VERSION`,
`GEN_VERSION` e a projeção do `TickJournal` seguem intocados, porque a instalação move **arquivos**, não
código.
