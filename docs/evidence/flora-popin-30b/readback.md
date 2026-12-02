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

## 6. O braço do load: a clause do dono que as cinco seções acima não mediam

Depois do pouso, o dono acrescentou a letra que estreita o caso: *"os bugs acontecem depois que o
jogo abre e carrega algo, depois que carrega, que da isso"*. As mesas de §1 a §4 julgam o **boot** —
o caminho em que o pool nasce e é preenchido uma vez. O caminho do load é outro e tem uma fase que o
boot não tem: `clear()` derruba o pool e a reconstrução entra em **fatias**. Foi isso que se correu,
na árvore do conserto (`4f11241`, `src/rendering/vegetation_fx.gd` com a capacidade nascendo em
[:153](../../src/rendering/vegetation_fx.gd#L153) e o `visible` saindo em
[:284](../../src/rendering/vegetation_fx.gd#L284)).

| braço | o que é | arquivo de log |
| --- | --- | --- |
| `pop30h` | a **régua chegando tarde**: vigia por quadro desenhado, e as 8 fatias já rodaram dentro do braço | `sonda_load_pop30h_vigia_tardia.log` (2 195 linhas, `SCRIPT ERROR` **0**, `SHADER ERROR` **0**) |
| `pop30i` | a régua **dentro da reconstrução**: `frame()` conduzido à mão, uma amostra por fatia | `sonda_load_pop30i.log` (2 215 linhas, `SCRIPT ERROR` **0**, `SHADER ERROR` **0**) |

O braço `loadflora` executa as duas linhas do load do jogo — [`main.gd:1236-1237`](../../src/main.gd#L1236-L1237)
são `vegetation.clear()` e `vegetation.plantar_boot()` — e nada mais:

```
SONDA tag=pop30i BRACO=loadflora census_antes=[13609, 744, 5, 995, 1031] census_depois=[13884, 645, 5, 864, 986] vivas=2775->2500 resync_pedido_pelo_campo=true seed=20261116->20261116 (TERMINAL)
```

`vivas=2775->2500` é o `BOOT_PLANTAS` do estado chegando de novo, e `seed=20261116->20261116` é o
`clear()` re-seando com a semente do mundo ([`vegetation.gd:311`](../../src/world/vegetation.gd#L311))
— o load replanta por semente, não por disco.

**A régua que precisou ser desenterrada.** Na primeira corrida ela mediu o mundo errado, e o
instrumento conta isso antes do resultado: `sonda_load_pop30h_vigia_tardia.log:2111` já imprime, na
**primeira** amostra, `DESENHADOq0 pool=vegetacao_1 desenhadas=645 bons=645 ... vivo=645` — os `645`
são a contagem **final** do pool, e a linha `:2131` fecha `VIGIA resync_concluido_em_quadros=5
resyncs=1`. Entre o `clear()` do braço e a primeira amostra da vigia, o `_physics_process` do próprio
desenhador ([`vegetation_fx.gd:175`](../../src/rendering/vegetation_fx.gd#L175)) já tinha conduzido a
reconstrução inteira — a vigia chegou num mundo onde o resync **acabou**. Não se publica aqui quantos
quadros foram: `resync_concluido_em_quadros=5` conta os que a vigia dirigiu, a cadência de física é do
engine e as duas grandezas não se somam. Julgar esse intervalo é medir o mundo em que o defeito não
existe — exatamente o que o §1 desta folha fez com a árvore velha.

O conserto é conduzir a cadência: o braço chama `fx3.set_physics_process(false)` e a vigia chama
`fx.frame()` uma vez por amostra. Ela devolve `fatias=8`, que é `RESYNC_FATIA = 2048` sobre
16 384 colunas (`128 × 128`):

```
SONDA tag=pop30i VIGIA fatias=8 resync_ate=-1 resyncs=1 escritos_acum=7786 drenagem_extra=2511
```

**O que a amostra olha, e por que não é a régua velha.** `_pegada_desenhada()` percorre só as vagas
`< visible_instance_count` — a janela que o engine desenha — e não o `instance_count` inteiro, que
nesta árvore é sempre 4 096: os `nulos` daquele teto são o pool vazio, não corpo na tela, e usá-los
acusaria o quadro bom. É o **#241** pago dentro do instrumento. A sentinela do estado não-publicado
(`TODAS(-1)`) aparece **0** vezes no log, ou seja, `visible` estava publicado em toda amostra e a
grandeza que a régua leu é a que o engine usou.

**O resultado, fatia a fatia.** Nos quatro pools, das 8 fatias + o quadro zero + a drenagem,
`desenhadas == bons` em toda linha impressa, com `nulos=0` e `tortos=0`:

```
SONDA tag=pop30i DESENHADOq0 pool=vegetacao_1 cap=4096 desenhadas=744 bons=744 nulos=0 tortos=0 maior=0.59m vaga=176 esc=(1.000,1.000,1.000) o=(79.50,37.00,31.50) vivo=744
SONDA tag=pop30i DESENHADOs1_e295 pool=vegetacao_1 cap=4096 desenhadas=115 bons=115 nulos=0 tortos=0 maior=0.59m vaga=7 esc=(1.000,1.000,1.000) o=(63.50,39.00,0.50) vivo=115
SONDA tag=pop30i DESENHADOs8_e219 pool=vegetacao_1 cap=4096 desenhadas=645 bons=645 nulos=0 tortos=0 maior=0.59m vaga=151 esc=(1.000,1.000,1.000) o=(67.50,39.00,23.50) vivo=645
SONDA tag=pop30i DESENHADOfim pool=vegetacao_1 cap=4096 desenhadas=647 bons=647 nulos=0 tortos=0 maior=0.59m vaga=151 esc=(1.000,1.000,1.000) o=(67.50,39.00,23.50) vivo=647
```

A fatia 1 cai a `115` porque `_limpar_pool()` corre **uma** vez, no quadro em que o campo pede resync
([`vegetation_fx.gd:194`](../../src/rendering/vegetation_fx.gd#L194)), e a partir daí o pool só recebe as
colunas já varridas — `RESYNC_FATIA = 2048` sobre o banco de colunas do mundo, que a própria vigia mede em
**8** fatias (`VIGIA fatias=8`, logo 16 384 colunas, 1/8 por quadro). A contagem desenhada **acompanha** a
escrita em vez de adiantar-se a ela, que é o que a cláusula `dessinc == 0` do gate protege: nas **60**
amostras `DESENHADO*` dos dois logs, `desenhadas == vivo` e `bons == desenhadas`, com `nulos` e `tortos`
somando **0**. As duas sentinelas do defeito não aparecem em nenhum dos dois logs:

```
grep -c "CORPO_SEM_TRANSFORM\|CORPO_GIGANTE" sonda_load_pop30i.log            -> 0
grep -c "CORPO_SEM_TRANSFORM\|CORPO_GIGANTE" sonda_load_pop30h_vigia_tardia.log -> 0
```

E os pixels do par de instantes do load, no mesmo enquadramento, 0,63 s apartados:

```
SONDA tag=pop30i BRACO=loadflora frac_mudou=0.0103 fracao_ge3=0.0058 dt=0.63 media_a=(0.525,0.637,0.559) media_b=(0.525,0.637,0.559)
SONDA tag=pop30i BRACO=loadflora MARCADOR_1990=0.0649=0.0649 bbox=0..1278 x 394..622 (100% x 37%)
```

`MARCADOR_1990=0.0649=0.0649` é a relva do balde verde com a mesma fração nos dois instantes — o
`MARCADOR_612=0.0000 bbox=VAZIO` da árvore do defeito era a folha que existia num quadro e não
existia dois quadros depois. Os arquivos são `load_a.png` e `load_b.png`.

**Veredito da cláusula, com o que ela não cobre.** Depois do load, na árvore pousada, a reconstrução
em fatias não desenha corpo sem transform escrito nem corpo grande: o pop-in não tem testemunha
nesse caminho. O que a corrida **não** exercita é o disco — ela roda as duas linhas de flora do
`load_game()`, não o `load_game()` inteiro, porque o slot é `user://saves/alpha` e escrevê-lo seria
pisar o save do dono. Fica como **#247**, com o que ele deixa de fora nomeado: `world.edits` lidos do
arquivo e a recusa por `GEN_VERSION` continuam sem testemunha desta folha (o teste de recusa é a
checagem da suíte, não uma sonda em janela).

## 7. Buracos que a seção 6 abriu

1. **#246 — uma régua de caminho fatiado tem de correr dentro do fatiamento.** Medido, não advertido:
   a vigia que amostra por quadro desenhado chegou depois das 8 fatias (`pop30h:2111` com o censo
   final na primeira amostra, `resyncs=1`) e o veredito dela seria verdade sobre outro intervalo.
   Consequência operacional para a casa: todo braço que julga um `RESYNC_FATIA`, um `FLOW_PER_TICK`
   ou um dreno de fila tem de **conduzir** a unidade fatiada (`set_physics_process(false)` + chamada
   à mão), porque entre o gatilho e o primeiro `await` o mundo já passou pelo estado que se queria
   ver. **Dono:** a perna que re-derivar este instrumento; o `loadflora` de `pop30i` é a forma certa.
2. **#247 — o load medido vai do `clear()` para frente, e o disco fica fora.** A razão é uma
   restrição, não um esquecimento: `SLOT := "alpha"` é o save do dono. **Dono:** o instrumento que
   rodar um load com slot de teste próprio (caminho novo, nunca `save_game()` no `alpha`).
