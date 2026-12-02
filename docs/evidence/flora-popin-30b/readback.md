# A sonda em janela do pop-in da flora — as duas árvores, o mesmo instrumento

Queixa do dono, 2026-12-02: *"ta com popins, bug visual depois que foi mexido nisso, tem que arrumar
e reaplicar na main"*, com dois quadros — o primeiro com uma lâmina verde-clara do tamanho de um
prédio cortando o quadro, o segundo, depois da primeira tentativa de conserto, com lâminas de relva
enormes e uma folha escura de arestas retas.

Este arquivo é a testemunha. Ele existe porque **headless não exercita o `RenderingDevice`**: nenhuma
corrida da suíte pode dizer o que o quadro mostra, e o conserto do pop-in é justamente uma mudança
de desenho. O instrumento é `_pop30_view.gd` (cópia aqui dentro; o original mora em `.tools/`,
gitignored) e corre com janela, GPU real ligada (`Vulkan 1.4.359 - Forward+ - Device #0: AMD Radeon
RX 9060 XT`), olho **do jogador** (`olho=(64.50,32.62,64.50)`), semente única `20261116` e passeio de
8 guinadas.

## As duas corridas que formam o par

| braço | árvore | arquivo de log |
| --- | --- | --- |
| `pop30pre` | `7df37d5` — o pouso da perna 30, **com** o defeito | `sonda_pre_fix_pop30pre.log` (120 linhas, `SCRIPT ERROR` **0**, `SHADER ERROR` **0**) |
| `pop30g` | `d8cdf7b` — o conserto, **sem** o defeito | `sonda_pos_fix_pop30g.log` (2 174 linhas, `SCRIPT ERROR` **0**, `SHADER ERROR` **0**) |

A árvore velha foi corrida no worktree destacado `.qoder/worktrees/pre-fix-30` (`git worktree add
--detach 7df37d5`), com o mesmo script, `--import` frio antes (exit 0, `SCRIPT ERROR` 0) e o quarto
argumento `cap=off`, que desliga no instrumento o reparo de capacidade: **sem aquela chave, correr a
sonda na árvore velha consertaria a árvore velha** e o par sairia idêntico por causa do instrumento,
não por causa do mundo.

Existe um terceiro log, `sonda_pos_fix_pop30f.log` — a primeira corrida na árvore consertada. Ele
**não** é o par desta mesa: 5 `SCRIPT ERROR` de `Invalid access to property or key 'global_aabb' on a
base object of type 'MultiMeshInstance3D'` abortaram `_vizinho()` antes de qualquer linha de vizinho,
e o log não tem uma `VIZINHO` sequer. As linhas de contabilidade e de braço dele coincidem com as de
`pop30g` (`frac_mudou=0.0115` contra `0.0110`), mas a testemunha de vizinhança só existe a partir de
`pop30g`.

## 1. A contabilidade: escrito e perdido, não "nunca escrito"

`cheios` é o número de vagas cujo transform lido de volta tem escala **ou** posição — a régua que
separa "a escrita nunca chegou ao buffer" de "chegou e o buffer perdeu".

Árvore com o defeito (`sonda_pre_fix_pop30pre.log:63`, antes do braço `nada`):

```
CONTABILnada_antes vivos=[737 5 988 1028] count=[737 5 988 1028] cheios=[2 5 3 1] pend=[0 0 0 0] escritos_acum=2758 relocalizadas=0 resyncs=0 frames=189
CONTABILnada       vivos=[744 5 995 1031] count=[744 5 995 1031] cheios=[1 5 2 2] pend=[0 0 0 0] escritos_acum=2775 relocalizadas=0 resyncs=0 frames=205
```

Árvore consertada (`sonda_pos_fix_pop30g.log:2109`):

```
CONTABILnada_antes vivos=[743 5 993 1029] count=[4096 4096 4096 4096] cheios=[743 5 993 1029] pend=[0 0 0 0] escritos_acum=2770 relocalizadas=0 resyncs=0 frames=201
```

O volume de escrita é o **mesmo** nos dois lados (`escritos_acum` 2 758 contra 2 770, `pend=[0 0 0 0]`
nos dois). O que muda é o que sobra: na árvore velha, de 737 vagas vivas **2** têm um transform lido de
volta; na consertada, **743 de 743**. A causa está em uma linha de código:

- `7df37d5:src/rendering/vegetation_fx.gd:224-226` — `if mm.instance_count != _vivo[k]: mm.instance_count = _vivo[k]`, **antes** do laço que escreve. A cada quadro em que a população mudou (e ela muda quase todos), isso é um `resize()` que re-aloca o `PackedFloat32Array` e zero-preenche as vagas: tudo o que os quadros anteriores escreveram some, e só o fatio sujo daquele quadro volta.
- `d8cdf7b:src/rendering/vegetation_fx.gd:153` — a capacidade nasce uma vez em `setup()` como `mm.instance_count = TETO_POR_ESPECIE` (4 096) e nunca é reescrita; o que passa a variar por quadro é `visible_instance_count` (`:284` na mesma revisão), escrito **depois** dos transform.

## 2. O quadro: 8,7 % de massa escura que não existe dois quadros depois

`frac_mudou` é a fração de pixels que mudou entre duas fotos do mesmo enquadramento a ~0,6 s de
distância; `MARCADOR_<balde>` é o maior balde dominante-em-verde do pior quadro do passeio, medido nos
dois instantes do braço.

Árvore com o defeito (`sonda_pre_fix_pop30pre.log:110-112`):

```
BRACO=nada frac_mudou=0.1063 fracao_ge3=0.0987 dt=0.63 media_a=(0.564,0.688,0.664) media_b=(0.537,0.665,0.633)
BRACO=nada MARCADOR_612=0.0000=0.0000 bbox=VAZIO
PIOR yaw=270 frac=0.0871 balde=612 cor=(0.157,0.408,0.282)
```

Árvore consertada (`sonda_pos_fix_pop30g.log:2164-2165`):

```
BRACO=nada frac_mudou=0.0110 fracao_ge3=0.0067 dt=0.61 media_a=(0.525,0.637,0.559) media_b=(0.525,0.637,0.559)
BRACO=nada MARCADOR_1990=0.0648=0.0649 bbox=0..1278 x 394..622 (100% x 37%)
PIOR yaw=0 frac=0.0649 balde=1990 cor=(0.471,0.784,0.408)
```

Três coisas se leem aqui, e nenhuma é adjetivo.

- **Instabilidade.** 10,63 % do quadro muda em 0,63 s na árvore velha contra 1,10 % em 0,61 s na
  consertada — **×9,7**. A média dos dois instantes é quase a mesma imagem no lado consertado
  (`0.525,0.637,0.559` idêntica nos dois) e visivelmente diferente no lado velho. Isso é o "popin".
- **A massa tem cor de erva sombreada, não de erva ao sol.** O balde escolhido no passeio da árvore
  velha é `612` = `(0.157,0.408,0.282)`, escuro, e ele **não** aparece nos dois quadros do braço
  (`MARCADOR_612=0.0000=0.0000 bbox=VAZIO`): existe em um quadro do passeio e não existe 0,6 s
  depois. No lado consertado o marcador é `1990` = `(0.471,0.784,0.408)`, o verde claro da relva,
  estável nos dois instantes com a caixa de pixels cobrindo 100 % da largura e 37 % da altura do
  quadro — que é o horizonte de relva, não uma folha.
- **Passeio dependente de direção.** Na árvore velha o `612` aparece em `yaw=270` (`frac=0.0871`) e
  some em `yaw=315` (`frac=0.0000`); na consertada o `1990` está nos oito ângulos, com `frac` entre
  0,0185 e 0,0649.

## 3. O que os pixels dizem e a leitura da CPU não sustenta

`prefix_passeio6.png` (o ângulo `yaw=270` da árvore velha) e `fix_passeio6.png` (o mesmo ângulo, a
mesma semente, a árvore consertada) foram abertos e vistos, os dois. No primeiro, lâminas verde-escuras
do tamanho de um prédio ocupam os ~60 % esquerdos do quadro e cortam o céu, e há uma folha plana no
topo; no segundo, relva de altura normal espalhada no terreno, árvores e rio.

O que fecha o diagnóstico é o **desacordo** entre as duas testemunhas do mesmo quadro na mesma
revisão. A leitura da CPU, no mesmo instante (`sonda_pre_fix_pop30pre.log:40-43`):

```
MM nome=vegetacao_1 visivel=true contagem=737 malha_h=0.55 escala=0.000..0.450 zero=735 acima2m=0
MM nome=vegetacao_2 visivel=true contagem=5   malha_h=0.90 escala=0.750..1.000 zero=0 acima2m=0
MM nome=vegetacao_3 visivel=true contagem=988 malha_h=1.50 escala=0.000..0.450 zero=985 acima2m=0
MM nome=vegetacao_4 visivel=true contagem=1028 malha_h=0.00 escala=0.000..0.450 zero=1027 acima2m=0
```

`acima2m=0` nos quatro pools: **nenhuma** instância da CPU tem mais de 2 m, e a maior escala lida é
1,000 sobre uma malha de 1,50 m. O quadro mostra uma lâmina que ocupa metade da tela. Ou seja — o GPU
desenha o que **não está** nos dados lidos, que é exatamente o efeito de re-alocar o `instance_count`
a cada quadro sobre um storage buffer que o engine já tinha publicado. Na árvore consertada as duas
testemunhas concordam (`contagem=4096`, `cheios == vivos`, `acima2m=0`, e o quadro é normal).

## 4. Buracos de instrumento que esta mesa abriu (e não escondeu)

1. **A régua de volume é vazia para `MultiMeshInstance3D`.** O corte que ela queria fazer — "um corpo
   com caixa de 178 551 m³ é o suspeito" — inverte-se com a árvore consertada na mesa
   (`sonda_pos_fix_pop30g.log:2091`): `VIZINHO_base#0 vol=444253` contra os `vol=178551` da árvore
   velha. Um MultiMesh espalhado de forma **saudável** tem caixa do tamanho do mapa, sempre; a régua
   acusaria mais forte o quadro bom. O que salvou o braço foi a bypass de flora (os quatro pools
   entram na lista sem pedir volume), e o número que decide é o par `count`/`vis` por pool
   (`vis=-1` na árvore velha — `visible_instance_count` nunca foi publicado — contra `vis=1029` na
   consertada). Nenhuma checagem de gate usa volume.
2. **Um braço que `frame()` re-escreve é transitório.** `publica_teto` zera `visible_instance_count`
   para perguntar "a folha vem do `visible`?", mas o `_grava()` republica o valor em um ou dois
   quadros, então as duas fotos do braço podem ter sido tiradas já depois da publicação. O negativo
   dele é mais fraco do que a mesa dizia e fica registrado como tal.
3. **A testemunha de uma corrida mora na árvore onde ela correu.** Os PNGs de `pop30pre` foram
   escritos em `.qoder/worktrees/pre-fix-30/.tools/`, não nos `.tools/` da primária. Um `cp` da
   pasta antes de qualquer `git worktree remove` é o que transformou isso em arquivo; foi por isso
   que os vinte PNGs estão aqui e não em `.tools/`.
4. **`global_aabb` não é acessível por propriedade em `MultiMeshInstance3D`** embora a classe seja
   `GeometryInstance3D`: `vi.global_aabb` derruba o script com 5 `SCRIPT ERROR` e **silencia a
   testemunha inteira** (foi o `pop30f`). A forma que funciona é `vi.get("global_aabb")` com
   verificação de tipo, e o conserto está no `_vizinho()` da cópia aqui dentro.

## 5. O que esta mesa não faz

Não roda gate, não mede tempo e não publica número de `worst_sim_ms`. As quatro janelas de tempo
desta perna são a bateria do pouso, serial, com amostrador. Aqui só se responde uma pergunta: **de
qual corpo vem a folha** — e a resposta medida é: do `MultiMesh` da flora, pela via da re-alocação
por quadro de `instance_count`, com o conserto visível no mesmo enquadramento da mesma semente.
