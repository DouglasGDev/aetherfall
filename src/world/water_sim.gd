class_name WaterSim
## Escoamento de água por **coluna** (dossie 26 §3.5, braço A, re-escrito na perna 29): uma fila de
## colunas a tentar, com relógio interno, e quatro regras. A fila da era da célula decidia célula por
## célula e por isso **não nivelava nada**: duas colunas vizinhas com o mesmo ar em cima trocavam volume
## sem que nenhuma comparação de nível existisse em lugar nenhum do arquivo. O nível agora é uma grandeza
## lida (`water_bot`/`water_q`, em quartos de bloco) e a regra decide por ele.
##
## Águas não são duas — um `Block.WATER`, um material, **um campo de nível**, uma regra. Rio, lago e mar
## são condições de contorno do mesmo fluido, não substâncias diferentes, e é por isso que nada aqui
## escolhe comportamento por bioma: o que muda de rio para mar é só o `alvo` da regra 4, coluna a coluna,
## lido do gerador.
##
## As quatro regras, cada uma com contador próprio no `stats()` para a suíte ler:
##
## 1. **cai** — a corrida de água tem `AIR` contíguo embaixo ⇒ o lençol inteiro desce até o ar acabar
##    (`_falls`). Não é o `_recv_y`: a descida dele para no leito de quem cede, e um bolso abaixo da
##    própria laje continua sem boca — a varredura que atravessava sólidos teleportava uma lâmina para o
##    bolso que já existe embaixo de uma ponte (medido: `y=45` prometendo `28` sob a rocha de `44`).
## 2. **iguala** — vizinho com nível **efetivo** diferente em, no mínimo, `MIN_DROP_SUB` sub-quartos ⇒
##    cede a metade da diferença (`_spreads`). A metade é o que faz o par convergir em vez de se
##    re-empurrar para sempre: `dl = 2 -> t = 1 -> dl = 0`. O nível efetivo é o que o grid guarda
##    (`bot·4 + q` quartos) **mais o resto** que o solver carrega em `_acc`, `SUB` restos por quarto: a
##    malharia só conhece quartos e continua assim, mas a conta da água não tem por que parar ali. Foi o
##    quantum que segurou o tanque selado em rampa — `desvio_medio_absoluto=0,78`, `superficie_chata=false`
##    com `degrau=1 < limiar=2` — porque todo perfil cujo vizinho difere menos que a banda é ponto fixo
##    exato de uma regra com diferença inteira, e um passo de 25 cm é grosso demais para uma lâmina de 1 m.
## 3. **segura** — quem recebe conta quantos quartos cabem **nela** antes de o lençol não ter mais ar onde
##    morar (`_folga`), então uma bacia fechada sobe até encher a caixa e para; e um buraco cavado abaixo
##    do nível do rio **tem nível** — a célula onde ele pode receber — mesmo estando seco.
## 4. **escoa** — só em coluna de canal (`gen.is_river`), e como **condição de contorno** do trajeto, não
##    como sede da coluna: acima do espelho `(river_water_top + 1) * quartos` a coluna devolve o excedente
##    (`_drain_s`) em qualquer ponto do caminho, abaixo dele ela **repõe** (`_source_s`) — em qualquer ponto
##    também, não só na cabeça d'água. A fonte só na nascente esteve medida como ramo morto: 400 passos no
##    rio intacto devolvem `fonte=0` porque o gerador já escreveu o espelho célula a célula (`lv == alvo_s`)
##    e a cabeça d'água, no nível dela, nunca tem fome. Os **69** colunas de canal que um censo achou **810**
##    sub-quartos abaixo do espelho (`.tools/_s29_destino_v2.log`, 03:24) saíam todos com `fila=.` — fora da
##    fila, onde a regra 4 não chega — e o buraco daquele censo era de **barranca**, porque a sonda só cava
##    fora do traçado: nenhuma coluna de canal foi posta abaixo do próprio espelho por evento. A pergunta que
##    aquele parágrafo deixou em aberto está respondida por corrida re-rodida na árvore de hoje
##    (`.tools/_s29_destino_v7_081633.log`, com a mesma sonda `.tools/_s29_deficit.gd` de 04:08 — depois
##    dela nenhuma linha de código desta perna foi escrita, só este comentário):
##    `abaixo=0 soma_abaixo=0 secas=0 fila_sem_trabalho=0` em **todas** as quatro armas, em todo passo
##    impresso, e o balanço fecha armadura a armadura — `MARGEM` +95 = fonte 97 − gota 2, `TALVEGUE` +64 =
##    fonte 64, `BALDE` −36 = −dreno 36, `INTATO` 0 = 0, com `gota` = `subs_dropped` lido do `stats()`. O que
##    o v2 tinha de diferente, lido só do log e sem causa bissectada: ele fechava com `fonte=0 lar=0` — a
##    regra 4 não contabilizava nada — enquanto o déficit crescia passo a passo (`abaixo` 2→43 no INTATO em
##    200 passos, 69 no braço cavado com `queued=1271` ainda cheio). Não afirmei que era uma regra a menos:
##    afirmei, com as duas linhas na mesa, que hoje a fonte e o dreno disparam e a conta bate.
##    Um contorno que repõe de um lado e drena do outro é o que faz o rio ter nascente sem ter fim.
##    O mesmo espelho é **teto de quem recebe** na regra 2 (`teto_r` em `_iguala`) e **piso de quem dá**
##    quando o vizinho não tem espelho (`piso_h`): sem o teto, o degrau superior enche, o dreno esvazia, o
##    inferior volta a ter fome e a fila nunca iraria (`_s29_mapa_v7.log`: `PEND_total=1520 canal=1520
##    fora=0` num rio intacto); sem o piso, o canal no próprio nível continua doando para a barranca, que não
##    tem nível a respeitar, e o rio se estaciona acima do mar sem que ninguém tenha cavado (o mesmo censo:
##    `alto` sobe **+258** com **176** colunas e `baixo +0`, `queued` preso em 1 271). O piso é cobrado só
##    onde a célula de recepção **não está abaixo do chão que o gerador fez para a própria coluna**
##    (`_chao_aberto`): sem a exceção, o mesmo censo com a **margem** cavada passa a escrever **zero**
##    (`_s29_destino_v3.log`: `CAVA FIM escreve_total=0`, `dentro=74240 (+0)`, `secas=0`) e o buraco abaixo da
##    linha d'água fica seco — que é o pedido do dono dentro de um solver quieto. Fonte e dreno contados
##    em sub-quartos porque um passo pode mover menos de um quarto. Fora do canal não há fonte nem
##    dreno: o mar e a caixa do tanque fecham o próprio balanço por conservação, e é isso que deixa o teste
##    de volume dizer alguma coisa.
##
## Regras 1 a 3 conservam volume **por construção**: cada transferência tira de uma coluna o que põe na
## outra, e `t` inteiro sobre sub-quartos não cria nem destrói nada. O que uma coluna não tem como guardar
## — o filme abaixo de um quarto, quando o grid diz seco — sai pela boca do `subs_dropped`, com número,
## porque volume que some sem contador é o mandato 1 violado em silêncio. A regra 4 **não** conserva, e isso é
## decisão escrita, não vazamento: o espelho do talvegue é a boca por onde o rio entra e por onde a cheia
## sai, e um lençol que corre tem de ter as duas. O preço de abrir as duas ao mesmo tempo foi medido e é
## nomeado: quando a fonte era por coluna **sem** o teto do receptor, o mapa contava `no_alvo=249 fora=0
## desvio_medio=0,0` nas 249 células do talvegue — o nível do rio não era superfície livre, era o espelho
## obedecido célula a célula (`.tools/_s29_mapa_v6.log`) — e a malharia pagava `escreve=8513` escritas por um
## volume que mudou em **7** sub-quartos (`fonte=13488` contra `lar=13481`), porque a regra 2 tirava e a
## regra 4 devolvia no mesmo passo. As duas cláusulas do parágrafo acima são o que separa hoje uma da outra:
## a regra 2 para **no** espelho, a regra 4 só age **fora** dele.
##
## O orçamento é em **escritas de célula**, não em movências: com nível fracionário uma coluna pode subir
## um quarto de bloco sem trocar voxel nenhum, e um teto que contasse chamadas não limitaria o que a
## malharia paga. Cada regra recebe a metade do que ainda cabe no passo — o `break` entre colunas sozinho
## não segurava nada, porque uma única coluna gastava mais que o teto todo (`pior_passo=34` contra 24). `setup` é depois da geração pelo mesmo motivo da fila de gravidade — `generate` escreve
## sem emitir sinal, e o primeiro `block_changed` de um mundo gerado seria o boot movendo o rio.

const FLOW_PER_TICK: int = 24          # teto de ESCRITAS de célula por passo de 20 Hz
const FLOW_QUEUED: int = 2048          # teto de memória da fila (colunas, não células)
## Teto de colunas *examinadas* por passo. Sem ele o `FLOW_PER_TICK` não limitaria nada: uma fila cheia de
## colunas que recusam gastaria leitura sem escrever, e leitura é o que o §4 do dossie 26 cobra.
const MAX_COLS_PER_TICK: int = 16
## Unidade interna do solver: **1 sub-quarto = 1/32 de bloco (3 cm)**. O grid continua em quartos
## (`VoxelWorld.QUARTERS_PER_BLOCK`), e é por isso que a malharia não paga nada novo — o resto mora em
## `_acc`, dentro do escoamento. Sem ele a regra 2 só sabe comparar degraus de 25 cm, e um lençol de 1 m
## de lâmina não tem como ficar chato: `t = dl/2` com `dl = 1 quarto` é zero, então a rampa medida na sonda
## do tanque (`desvio_medio_absoluto=0,78`, `topo_min=16 topo_max=20`) era ponto fixo da aritmética, não
## estado transitório.
const SUB: int = 8
## Meio quarto, em sub-quartos: a partir daqui o nível **tem célula**. `_aplica` arredonda para o quarto
## mais próximo, então uma lâmina de 4 sub-quartos (12,5 cm) é desenhada como um bloco d'água com conta
## devedora de 4, e não como `AIR` com filme invisível. O número é o teto do erro entre o que a malharia
## mostra e o que a conta guarda — medido na sonda do tanque (`.tools/_s29_tanque_probe_054315.log`) como
## `perfil=14 14 15 13 14 14 12 -1 -1` com `molhadas=7` de 9: com o piso em `SUB` (8), metade do volume de
## uma coluna de 12 sub-quartos não tinha para onde ir **e a coluna do lado ficava seca para sempre**,
## porque o doador nunca conseguia fechar um quarto inteiro sem descer abaixo de si mesmo.
const HALF_SUB: int = SUB / 2
## Banda morta **em sub-quartos**. Não pode ser zero: `t = dl/2` com `dl` ímpar nunca zera a diferença, e o
## grão ficaria na fila para sempre — `quiet` é exigido por três checagens do gate (§5.1 itens 5, 7 e 8).
## Com banda 1 sub, o degrau residual máximo entre vizinhos é 3 cm; com banda 2, um par em 1 sub congela e
## o `quiet` chega. É o preço de ter relógio que para, e ele fica publicado como número.
const MIN_DROP_SUB: int = 2
const RECHECK_DELAY: int = 1           # tick; a frente avança um nível por passo de 20 Hz
const QUARTERS: int = VoxelWorld.QUARTERS_PER_BLOCK
## O nível de uma coluna na unidade do solver: quartos → sub-quartos. Usado em todo o arquivo, porque as
## duas grandezas nunca se misturam numa comparação.
const LEVEL_SUBS: int = QUARTERS * SUB

## ------------------------------------------------------------------ aeração (perna 29, frente "como a água cai")
##
## Quanto ar a água daquela **coluna** carrega, 0..255. Não é voxel, não é célula e não é FX: é estado do
## fluido, e mora aqui porque aqui está quem sabe que a coluna desceu (`_cai`) e que o leito tem degrau
## (`_iguala`). O pedido do dono — "ajustar melhor como a água cai" — tem duas metades, e esta é a do
## **branco que fica**: a partícula do impacto dura 0,55 s (`SPLASH_LIFE` em `water_fx.gd:19`) e a água
## turva continua no quadro depois dela; sem campo, a poça de mergulho volta a ser azul límpido no frame
## seguinte à bolha, que é o que fazia a cachoeira ler como "um cano despejando em vidro".
##
## O portador é uma **textura de mundo** (L8, 1 texel por coluna) e não um atributo de vértice porque os
## quatro canais de `COLOR` da água estão gastos — máscara de topo, altura da coluna, id da face,
## correnteza (`voxel_world.gd:1678-1682`) — e `Mesh.ARRAY_TEX_UV2` leva a velocidade dos cantos
## (`voxel_world.gd:1587`, alimentado em `:997-999`). Um campo novo no mesh reabriria `agua_nao_muda_a_malha`, o `REF_BODY_SHA`
## do bake-off e o orçamento de malha da perna 24; a textura não toca a malha nenhuma, e por isso o
## `tri=220 910` publicado continua valendo com a aeração ligada.
##
## Os números, cada um com a unidade em que foi escolhido:
##
## * `AER_FALL = 64` por **bloco descido** ⇒ uma queda de 4 blocos ou mais satura (`4 × 64 = 256 > 255`)
##   e um degrau de um bloco entra com 25 % do branco. É a rampa que a sonda da mesa lê: o teto
##   geométrico da coluna no shader é `COLOR.g × 4 = 4` blocos (`water_surface.gd:339`), então
##   "quatro ou mais é branco total" é o mesmo teto que a cor de corpo já usa, não um número solto.
## * `AER_LEDGE = 48` por **bloco de degrau de leito** — menor que a queda livre de propósito: água
##   passando por cima de uma soleira com a lâmina em cima dela tem menos altura de queda que o lençol
##   que desce ar livre, e a brancura tem de contar isso.
## * `AER_DECAY = 8` por passo de 20 Hz ⇒ `255 / 8 ≈ 32` passos = **1,6 s** para uma coluna saturada
##   secar. O número é lido contra as vidas do FX que a acompanha: `SPLASH_LIFE 0,55 s` e
##   `BUBBLE_LIFE 1,4 s` (`water_fx.gd:19`, `:29`) — o branco do fluido sobrevive **um pouco** à
##   partícula, que é a ordem em que o olho espera (o respingo some, a água turva fica).
const AER_CEIL: int = 255
const AER_FALL: int = 64
const AER_LEDGE: int = 48
const AER_DECAY: int = 8
## Os dois motivos de queda que o `queda_sink` publica. Um enum próprio (não `enum` de arquivo para não
## entrar no `stats()` como chave nova por engano): a diferênça importa para quem consome, porque a
## cascata não tem impacto — ela tem lábio.
const QUEDA_LIVRE: int = 0
const CASCATA: int = 1

const LATERAIS: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var world: VoxelWorld = null

var _pending: Dictionary = {}          # Vector2i -> passo interno em que testar
## Relógio interno, monotonico de verdade — o mesmo motivo do `BlockUpdateQueue._step`: o quiesce do save
## roda passos À FRENTE do `clock.tick` (dossie 17 §3.7), e agendar pelo tick do mundo deixaria grão
## marcado para o passado, ou seja, preso para sempre.
var _step: int = 0
var _events: int = 0
var _reads: int = 0
var _writes: int = 0
var _writes_last: int = 0
var _worst_writes: int = 0
var _cols_last: int = 0
var _worst_cols: int = 0
var _falls: int = 0
var _spreads: int = 0
var _refusals: int = 0
var _overflow: int = 0
var _retomas: int = 0
var _source_s: int = 0
var _drain_s: int = 0
## O resto abaixo de um quarto, por coluna (`Vector2i -> 0..SUB-1`). É a peça que falta para a regra 2
## enxergar diferença onde o grid não enxerga: `q = 16` e `q = 16 + 5 restos` são a mesma célula molhada e
## níveis diferentes. Nunca é lido de fora — quem quer o número lê `subs_holding` no `stats()`.
var _acc: Dictionary = {}
var _subs_holding: int = 0
var _subs_dropped: int = 0
## Quantas colunas o gerador marca como canal, lida uma vez no `setup` para o `stats()` não varrer o
## mundo: é o denominador com que a sonda da foz diz se o escoamento alcançou a largura pedida.
var _alvo_cols: int = 0
## ------------------------------------------------------------------ aeração: estado, e a porta de saída
##
## O campo por coluna (`x + z · _aer_w`), alocado **uma vez** no `setup`. `PackedByteArray` e não
## `Dictionary` porque o mundo é 128 × 128 = 16 384 colunas = 16 KB: um dicionário aqui seria alocação no
## caminho quente (o débito que o AGENTS registra para o blackboard do lobo) para guardar um byte por
## coluna, e o `aer_bytes()` precisa de um buffer contíguo para alimentar a `Image` sem copiar célula a
## célula.
var _aer: PackedByteArray = PackedByteArray()
var _aer_w: int = 0
var _aer_h: int = 0
## As colunas com aeração **viva**. É a peça que faz o decaimento custar O(eventos) e não O(16 384): sem
## esta lista, todo passo de 20 Hz varreria o mapa inteiro para subtrair 8 de quase tudo — e a difusão do
## Éter já foi tirada do tick exatamente por conta desse tipo de varredura (dossiê 05). A lista é
## compactada no próprio lugar, então não aloca por passo.
var _aer_live: Array[Vector2i] = []
## Muda em **toda** escrita do campo (bump e decaimento). É o que permite ao consumidor reconstruir a
## textura só quando há novidade: com o mundo quieto a lista vive está vazia, a versão não se move e
## nenhum upload acontece. É a forma numérica do "sem custo novo quando não chove nem cai" da cláusula
## `chuva = 0` do shader.
var _aer_version: int = 0
var _aer_bumps: int = 0
var _aer_pico: int = 0
## Maior população simultânea da lista viva, em colunas: é a **extensão espacial** do branco que a sonda
## lê, e não um número decorativo — sem o respingo lateral do `_aerar` uma queda de um bloco daria
## exatamente 1 e a mancha não teria corpo nenhum mesmo com filtro bilinear.
var _aer_pop: int = 0
var _aer_pop_pico: int = 0
## A porta de saída do **evento** de queda, no sentido inverso do `rain_fx.ring_sink`
## (`main.gd:266-270`) — ali a gota entrega o anel ao FX; aqui o solver entrega ao FX que acabou de
## acontecer uma queda, com altura e motivo. `Callable` e não referência a `WaterFx` para o escoamento
## continuar sem **nenhuma** dependência de render: `WaterSim` é `RefCounted` de mundo, e um ponteiro de
## volta para o FX seria o primeiro caminho do simulado para o desenhado fora de `main.gd`. Quem liga os
## dois é o boot, e um sink ausente é silêncio — nunca erro.
var queda_sink: Callable = Callable()


func setup(p_world: VoxelWorld) -> void:
	world = p_world
	_alvo_cols = p_world.gen.river_columns().size()
	# As dimensões vêm do `VoxelConfig` e não do mundo: o campo é **por coluna de mundo**, e o índice
	# `x + z · w` tem de bater com o `wpos.xz / vec2(textureSize(aeration, 0))` do fragment, que é o
	# tamanho do atlas de mundo inteiro — se um dia o mundo deixar de ser quadrado, a textura acompanha
	# sem nenhuma linha nova aqui.
	_aer_w = VoxelConfig.world_size_x()
	_aer_h = VoxelConfig.world_size_z()
	_aer.resize(_aer_w * _aer_h)
	p_world.block_changed.connect(_on_block)


## Estado volatório da sessão: o load restaura um mundo já em repouso, e um grão pendente vindo do disco
## seria uma coluna que se move sozinha depois do load. Os contadores ficam cumulativos porque são a
## medida da sessão, não do último load. O `_acc` vai junto com a fila pelo motivo contrário: o disco só
## guarda **células**, então o resto que existia antes do save não tem mais a que coluna pertencer —
## recomeçar em zero é a única leitura honesta do que voltou do `water_rebuild`.
func clear() -> void:
	_pending.clear()
	_acc.clear()
	_subs_holding = 0
	# A aeração é volatória pelo MESMO motivo do `_acc`: ela não vai ao disco e não é reconstruída por
	# `water_rebuild`, então deixá-la passar do load seria um banco de neve branca num mundo que acabou
	# de ser relido como quieto. A versão sobe **uma vez** com a limpeza, para o consumidor descer a
	# textura junto com o resto da sessão em vez de ficar segurando o branco anterior.
	_aer.fill(0)
	_aer_live.clear()
	_aer_pop = 0
	_aer_version += 1


## Um passo da fila. Devolve quantas **escritas** o passo custou — a unidade que o gate confere contra
## `FLOW_PER_TICK` e que a malharia paga. O `dt` não entra: a cadência é o tick de 20 Hz, e escalar a regra
## pelo tempo de um passo faria a mesma fila decidir diferente num frame longo.
func step(_dt: float) -> int:
	_step += 1
	_writes_last = 0
	_cols_last = 0
	# O decaimento vem **antes** das regras, e não depois: o evento deste passo publica o branco no valor
	# cheio e o passo seguinte começa a descontá-lo. Invertida, uma queda de um bloco apareceria no
	# quadro já 8/255 mais fraca do que é, e uma coluna que saturou no limite de 255 nem mostraria o
	# teto — a régua `aer_pico == AER_CEIL` do gate passaria a depender da ordem de duas linhas.
	_aer_decair()
	if not _pending.is_empty():
		for c: Vector2i in _due():
			# A guarda ANTES do `erase`: romper com a coluna ainda na fila é o que impede o `queued` de
			# zerar deixando decisão por tomar — um "quiet" assim seria o mandato 1 violado.
			if _cols_last >= MAX_COLS_PER_TICK or _writes_last >= FLOW_PER_TICK:
				break
			_pending.erase(c)
			_cols_last += 1
			_settle(c)
	_worst_writes = maxi(_worst_writes, _writes_last)
	_worst_cols = maxi(_worst_cols, _cols_last)
	return _writes_last


## Os números que a suíte e o F3 leem. `queued`, `writes_last_tick`, `writes_total`, `flow_per_tick` e
## `worst_writes` são o contrato do §5.1.1; `reads`, `falls`, `spreads`, `refusals` e `overflow` são a
## testemunha de que a fila anda por evento e recusa por regra, não por varredura nem por acaso.
## `source_subs`/`drain_subs` são o preço da regra 4 confessado na unidade em que ele acontece: um passo de
## regra 4 pode mover menos de um quarto, e um contador em quartos arredondado para baixo esconderia
## exatamente o volume que este lote passou a trocar. `transfers` é a grandeza que a correnteza do shader tem
## de acompanhar, e o par `subs_holding`/`subs_dropped` é a contabilidade do que cabe abaixo de um quarto: o
## primeiro é volume vivo preso no acumulador, o segundo é a única perda que a regra 2 admite — e ela tem de
## aparecer em número para o `conservado` da sonda significar alguma coisa.
func stats() -> Dictionary:
	return {
		"queued": _pending.size(), "events": _events, "reads": _reads,
		"writes_total": _writes, "writes_last_tick": _writes_last,
		"worst_writes": _worst_writes, "flow_per_tick": FLOW_PER_TICK,
		"cols_last_tick": _cols_last, "worst_cols": _worst_cols,
		"max_cols_per_tick": MAX_COLS_PER_TICK,
		"falls": _falls, "spreads": _spreads, "transfers": _falls + _spreads,
		"refusals": _refusals, "overflow": _overflow, "retomas": _retomas,
		"source_subs": _source_s, "drain_subs": _drain_s,
		"subs_holding": _subs_holding, "subs_dropped": _subs_dropped,
		"sub": SUB, "min_drop_sub": MIN_DROP_SUB, "level_subs": LEVEL_SUBS,
		"alvo_cols": _alvo_cols, "step": _step,
		# A aeração confessa o **campo** e não só o evento: `aer_live` é o que o decaimento ainda não
		# consumiu (a régua de repouso), `aer_pop_pico` é a extensão espacial que o respingo lateral
		# comprou, e `aer_version` é o contrato com o consumidor — a textura sobe quando ele se move e
		# **não** sobe quando o mundo está quieto, que é a metade barata da cláusula de custo.
		"aer_version": _aer_version, "aer_live": _aer_live.size(), "aer_pop": _aer_pop,
		"aer_pop_pico": _aer_pop_pico, "aer_bumps": _aer_bumps, "aer_pico": _aer_pico,
		"aer_ceil": AER_CEIL, "aer_fall": AER_FALL, "aer_ledge": AER_LEDGE,
		"aer_decay": AER_DECAY, "aer_size": Vector2i(_aer_w, _aer_h),
		"queda_sink": queda_sink.is_valid(),
	}


## Leitura **sem efeito** do resto de uma coluna. Existe porque `_rem` é a boca de quem decide e, ao
## consultar, confessa um órfão (a célula hospedante morreu por lavra ou areia que caiu) e limpa a conta:
## um gate que mede planicidade não pode mover o que está medindo, e a diferença entre os dois é
## justamente o que a checagem `campo_e_projecao` quer ver numerada. Seco ou fora do mapa devolve 0.
func rem_at(x: int, z: int) -> int:
	if world == null or world.water_q_at(x, z) <= 0:
		return 0
	return int(_acc.get(Vector2i(x, z), 0))


## O nível **efetivo** da coluna em sub-quartos (`nivel_subs`), ou -1 se seca — a mesma sentinela de
## `water_lvlq`. É a grandeza do pedido ("um fluido só, com superfície chata") e não é o que o grid guarda:
## a projeção tem resolução de um quarto (25 cm), o campo tem de um sub-quarto (~3 cm). Quem afirma
## planicidade afirma sobre este número; quem conta células lê o outro.
func nivel_subs(x: int, z: int) -> int:
	var q: int = world.water_lvlq(x, z) if world != null else -1
	return -1 if q < 0 else q * SUB + rem_at(x, z)


## O alvo da regra 4 na **unidade do nível efetivo**, para o gate conferir `nivel_subs` contra ele sem
## reconstruir a aritmética do quartos→sub-quartos do lado de fora. Fora do canal devolve -1, que é a
## sentinela de `_alvo_q` e significa "esta coluna não tem contorno": a caixa do tanque e a bacia seca
## fecham o balanço por conservação, e um gate que lesse 0 ali estaria chamando de nível a altura do mar.
func alvo_de(x: int, z: int) -> int:
	var alvo: int = _alvo_q(x, z)
	return -1 if alvo < 0 else alvo * SUB


# ------------------------------------------------------------------ entrada

## A regra do pedido, literal: uma célula que vira ar ou água muda a conta de cinco colunas — a dela
## própria, que pode ter perdido o chão ou ganhado volume, e as quatro vizinhas, que podem ter com quem
## nivelar. Sólido não abre caminho nenhum para líquido, então não enqueue nada: é assim que o
## `reads == 0` de um mundo parado continua sendo verdade.
func _on_block(pos: Vector3i, _prev: int, now: int) -> void:
	_events += 1
	if now != BlockDefs.Block.WATER and now != BlockDefs.Block.AIR:
		return
	_try_col(Vector2i(pos.x, pos.z))
	for d: Vector2i in LATERAIS:
		_try_col(Vector2i(pos.x + d.x, pos.z + d.y))


func _try_col(c: Vector2i) -> void:
	if _pending.has(c):
		return
	if world == null:
		return
	_reads += 1
	# Seca não tem o que decidir — e quem a esvazia emite `AIR`, que a re-enfileira quando ela voltar a ter
	# volume. Sem este teste a fila lotaria de colunas mortas e o `queued` nunca zeraria.
	if world.water_q_at(c.x, c.y) <= 0:
		return
	if _pending.size() >= FLOW_QUEUED:
		# Expansão maior que a fila: a frente fica adiada, nunca perdida de vista.
		_overflow += 1
		return
	_pending[c] = _step + RECHECK_DELAY


## Ordem fixa em X e depois Z. Não é a Y decrescente da fila da perna 17: a chave aqui é coluna, não
## célula, então não há altura para desempatar — e uma ordem de dicionário dependeria da ordem de inserção,
## ou seja, do histórico da sessão, que é o que o mandato 3 recusa como causa de número diferente.
func _due() -> Array:
	var out: Array = []
	for c: Vector2i in _pending:
		if int(_pending[c]) <= _step:
			out.append(c)
	out.sort_custom(_ordem_fixa)
	return out


static func _ordem_fixa(a: Vector2i, b: Vector2i) -> bool:
	if a.x != b.x:
		return a.x < b.x
	return a.y < b.y


# ------------------------------------------------------------------ decisão

## Uma coluna por passo: o lençol cai, o nível se iguala com os quatro vizinhos e por último o `alvo` do
## canal segura o que sobrou. Cada regra recebe o **teto de células que ainda cabem no passo** e, ao
## esbarra nele, devolve falso para a coluna voltar à fila — nunca abandoná-la no meio de uma decisão.
func _settle(c: Vector2i) -> void:
	if world == null:
		return
	var x: int = c.x
	var z: int = c.y
	var fechado: bool = _cai(x, z, _resto() / 2)
	for d: Vector2i in LATERAIS:
		if _resto() < 2:
			fechado = false
			break
		if not _iguala(x, z, x + d.x, z + d.y, _resto() / 2):
			fechado = false
	if fechado and _resto() >= 2:
		fechado = _contorno(x, z, _resto() / 2)
	if not fechado:
		# Testemunha de que o teto adiou trabalho em vez de perdê-lo: a régua do gate lê `retomas` e
		# `queued` juntos — retomar sem a fila esvaziar seria a frente andando em círculos.
		_retomas += 1
		_try_col(c)


## Escritas que ainda cabem neste passo. A guarda tinha de vir **antes** da decisão: medida na sonda do
## tanque, uma coluna sozinha estourava o teto (`pior_passo=34` contra `teto=24`) porque o `if` antigo só
## olhava entre colunas, e uma única igualação pode escrever mais do que o resto todo do passo.
func _resto() -> int:
	return maxi(0, FLOW_PER_TICK - _writes_last)


## Regra 1. O campo guarda `bot` como o piso da **corrida contígua do topo**, então água presa sob um bloco
## não está no campo e não cai por aqui — volta a ser vista quando a queda do lençol de cima fechar o
## buraco, que é a mesma cláusula que o `water_rebuild` e o apagamento do `water_project` escrevem.
## Devolve falso quando o poço é mais fundo do que o passo paga: o lençol desce o que cabe e a coluna volta
## para a fila, em vez de escrever mais células do que o teto ou de ficar flutuando para sempre.
func _cai(x: int, z: int, teto_celulas: int) -> bool:
	var q: int = world.water_q_at(x, z)
	if q <= 0:
		return true
	var bot: int = world.water_bot_at(x, z)
	var y: int = bot - 1
	while y >= 0:
		_reads += 1
		if world.get_block(Vector3i(x, y, z)) != BlockDefs.Block.AIR:
			break
		y -= 1
	var novo: int = y + 1
	if novo >= bot:
		return true
	var altura: int = bot - novo
	var desce: int = mini(altura, teto_celulas)
	if desce <= 0:
		return false
	world.water_set_col(x, z, bot - desce, q)
	_gasta(world.water_project(x, z))
	_falls += 1
	# A aeração entra **por bloco descido**, então uma queda de seis blocos drenada em três passos soma
	# seis blocos de branco e não três: o ar incorporado é função da altura, não de quantas vezes o
	# solver teve fila para pagar a descida.
	_aerar(x, z, AER_FALL * desce)
	# O evento visual sai uma única vez, no passo em que o lençol **chão** — `desce >= altura`. Disparar
	# em todo passo faria um poço fundo salpicar quatro vezes seguidas com a mesma altura, e a régua de
	# orçamento de partículas do smoke não foi escrita para multiplicar por profundidade.
	if desce >= altura and queda_sink.is_valid():
		queda_sink.call(x, z, altura, QUEDA_LIVRE)
	return desce >= altura


## Regras 2 e 3 juntas, porque a terceira é o teto da segunda: quem cede é o de nível maior, e quem recebe
## tem a altura resolvida pela própria geometria — úmido é a corrida que o campo já conta, seco é a
## primeira célula de `AIR` com suporte ao alcance do doador — e o alcance tem as duas pontas: o topo do
## molhado é o teto da descida, o leito de quem cede é o piso. Daí sai a diferença entre "a água entra onde
## deve" e "a água sobe sozinha": uma soleira se transpõe **por baixo**, pela boca que existe na linha
## d'água do doador (medido: sem o piso, o `vaso` fechava em `passos=1 transfers=0 recusas=8` com seis
## colunas secas ao lado de três cheias), nunca por cima e nunca para o bolso embaixo da própria laje.
##
## Devolve falso **só** quando o orçamento de escritas cortou a transferência no meio — recusa por folga ou
## por banda morta é a conta fechada deste par, e re-enfileirar por isso seria fila infinita.
func _iguala(x: int, z: int, nx: int, nz: int, teto_celulas: int) -> bool:
	var q_a: int = world.water_q_at(x, z)
	var q_b: int = world.water_q_at(nx, nz)
	if q_a <= 0 and q_b <= 0:
		return true
	var bed_a: int = world.water_bot_at(x, z)
	var bed_b: int = world.water_bot_at(nx, nz)
	# O topo do molhado é lido ANTES de a coluna seca perguntar onde ela receberia: o seco não tem nível
	# próprio, e "-1 = mais baixo" seria mentira — o que decide é o leito que o `_recv_y` achar.
	var topo_a: int = _topo(bed_a, q_a)
	var topo_b: int = _topo(bed_b, q_b)
	var ef_a: int = bed_a * LEVEL_SUBS + q_a * SUB + _rem(x, z)
	var ef_b: int = bed_b * LEVEL_SUBS + q_b * SUB + _rem(nx, nz)
	if q_a <= 0:
		# `piso` = o leito de **quem cede** (`bed_b`, molhado: o retorno acima garante que um dos dois tem
		# água). A boca do arco fica nessa altura; o bolso abaixo dela continua fora de alcance.
		var ry_a: int = world._recv_y(x, z, topo_b, bed_b)
		if ry_a < 0:
			_refusals += 1
			return true
		bed_a = ry_a
		ef_a = ry_a * LEVEL_SUBS
	if q_b <= 0:
		var ry_b: int = world._recv_y(nx, nz, topo_a, bed_a)
		if ry_b < 0:
			_refusals += 1
			return true
		bed_b = ry_b
		ef_b = ry_b * LEVEL_SUBS
	var dl: int = absi(ef_a - ef_b)
	var alta: bool = ef_a >= ef_b
	var hx: int = x if alta else nx
	var hz: int = z if alta else nz
	var rx: int = nx if alta else x
	var rz: int = nz if alta else z
	var bot_h: int = bed_a if alta else bed_b
	var ef_h: int = ef_a if alta else ef_b
	var bot_r: int = bed_b if alta else bed_a
	var ef_r: int = ef_b if alta else ef_a
	# A banda morta é o que faz o `quiet` existir, e ela passou a ser medida em **sub-quartos**: o que
	# segurou o tanque em rampa foi o quantum da comparação, não a lógica. Com diferença inteira de quartos,
	# todo perfil cujo vizinho difere menos que a banda é ponto fixo exato da regra 2 — medido como
	# `desvio_medio_absoluto=0,78`, `superficie_chata=false` e `degrau=1 < limiar=2` (dossie 29 §5.1 item 1
	# vermelho). Um passo de `SUB` = 8 divisões por quarto faz a mesma rampa ter diferença acima da banda, e
	# o `quiet` continua alcançável porque `t = dl / 2` nunca inverte o par: troca-se a granularidade, não a
	# condição de repouso.
	if dl < MIN_DROP_SUB:
		return true
	# Piso **do doador**, cobrado só do lado de quem não tem espelho **e onde o chão continua sendo o que o
	# gerador fez**. A cláusula abaixo fecha a torneira pelo lado de quem recebe, e sozinha ela não basta: o
	# canal para de beber e continua doando para a barranca, que não tem nível nenhum a respeitar. Medido
	# no censo do rio intacto (`_s29_destino_v2.log`, 400 passos sem ninguém cavar): `dentro=73054` perde
	# **364** sub-quartos e todos chegam em coluna `alto` — `+258` com **176** colunas, `baixo +0` — água
	# estacionada acima do nível do mar que nenhum evento criou, e a fila presa em `queued=1271` porque
	# cada doação re-enfileira os dois parceiros. O empurra-e-puxa que derrubou a v7 precisava de um
	# receptor **de canal** para existir (a regra 4 devolvendo o que a regra 2 tinha tirado); aqui o
	# receptor não tem espelho, então este corte não reabre aquela bomba.
	#
	# O piso sem exceção, porém, matava a metade que o pedido nomeia — e isso foi medido, não temido: com
	# ele ligado em toda coluna sem espelho, o censo com a margem cavada passa a escrever **zero**
	# (`_s29_destino_v3.log`: `CAVA FIM passo=400 queued=0 escreve_total=0`, `dentro=74240 (+0)`,
	# `alto=4672 (+0)`, `no=1540 acima=0 abaixo=0 secas=0`) — o buraco de dois blocos aberto na barranca,
	# com o fundo **um bloco abaixo** da lâmina do rio, fica seco porque o doador está exatamente no próprio
	# espelho e não tem excesso por prescrição nenhuma. A prescrição é a condição de contorno do vale, não
	# a física: o relevo gerado é o estado que o gerador **escolheu** como equilíbrio, e o que o fluido tem
	# de responder é ao que saiu dele. Daí a exceção pela altura do chão — `_chao_aberto` pergunta à
	# coluna se a célula de recepção está **abaixo** do `gen.surface_height` dela, que é onde o corte do
	# leito e a rampa da encosta já foram descontados: abaixo dali houve remoção de material, acima é
	# planície. Por ela o buraco cavado enche até o próprio nível do terreno e a barranca continua seca,
	# sem contador novo e sem o ledger de origem que o **#75** ainda não tem.
	# Devolve **verdadeiro**, como a recusa do seco: fechar a conta do par é o que deixa a fila irar.
	var piso_h: int = _alvo_q(hx, hz) * SUB
	if piso_h >= 0 and _alvo_q(rx, rz) < 0 and ef_h <= piso_h and not _chao_aberto(rx, rz, bot_r):
		return true
	# A outra metade da exceção de cima: se a cláusula `piso_h` deixa o canal encher o que foi cavado, o
	# buraco cavado não pode transformar-se em nascente de planície. O `piso_h` não alcança este par porque
	# o doador **não tem espelho** (`_alvo_q` devolve -1 e a cláusula nem olha), e é por esse caminho que a
	# água atravessa a barranca: medido em `_s29_destino_v5.log`, 400 passos com a margem cavada devolvem
	# `fonte=970`, `dentro=74240 (+0)` e `fora=398342 (+966)` decomposto em `ganho_cavado=95 (1 col)` mais
	# **`ganho_planicie=871 (25 col)`** — e as 25 colunas nomeadas têm `vivo == chao_gen`, ou seja, ninguém
	# as cavou. A checa é a doadora: `bot` abaixo do próprio chão gerado significa que o volume dela mora
	# num oco feito por evento; o receptor com `bot` **no ou acima** do próprio chão é terreno intacto, e
	# para ali a cheia não passa. O rio continua entrando no buraco até a borda dele (o `bot` do buraco é
	# o mesmo chão, então o par doador-receptor se resolve em `dl < MIN_DROP_SUB` e para sozinho), a
	# planície seca fica seca, e a fonte do espelho volta a ser reposição de oco escavado em vez de
	# torneira aberta rio abaixo. No tanque, na bacia e no mar a cláusula é inativa por construção: nenhuma
	# coluna deles tem `bot` abaixo do `gen.surface_height` próprio, que é justamente o leito que o gerador
	# escreveu. Devolve verdadeiro, como toda recusa: fechar a conta do par é o que deixa a fila irar.
	if piso_h < 0 and _alvo_q(rx, rz) < 0 and _chao_aberto(hx, hz, bot_h) and not _chao_aberto(rx, rz, bot_r):
		_refusals += 1
		return true
	# Teto **do receptor**, lido da condição de contorno do canal: uma coluna que já está no próprio espelho
	# não recebe. Sem esta cláusula a regra 2 (que compara níveis absolutos) e a regra 4 (que impõe um espelho
	# escalonado) brigam em cada degrau do trajeto: o de cima cede, o de baixo recebe, a regra 4 drena o
	# excedente do degrau de baixo, o degrau de baixo volta a ter fome, e o par se re-enfileira para sempre —
	# medido como fila que não iraria (`queued 1532 -> 1520` em 376 passos, `quiet=false` em três checagens do
	# gate). O teto é **só** onde há espelho: fora do canal `_alvo_q` devolve -1 e a superfície continua livre,
	# que é o que o tanque selado, a bacia e o mar pedem como física. Um buraco cavado na barranca **abaixo**
	# da lâmina do rio continua enchendo pelo vizinho, mas não é esta cláusula que garante isso — fora do canal
	# ela não existe (`teto_r = -1`), e quem segura a água aqui em cima é o `piso_h`, que deixa de valer
	# justamente quando a célula de recepção está abaixo do chão gerado da própria coluna. O que este par de
	# cláusulas mata é o rio subir a encosta sem que ninguém tenha cavado, não a sede de um vaso seco.
	var teto_r: int = _alvo_q(rx, rz) * SUB
	if teto_r >= 0 and ef_r >= teto_r:
		return true
	# Metade da diferença, nunca mais do que o doador tem **acima do próprio leito**, e nunca mais do que o
	# teto de escritas do passo paga. O teto entra antes da `_folga` porque a folga varre células até o que a
	# transferência precisa: pedir menos é varrer menos.
	#
	# Houve um tempo em que o piso do doador **não** subia ao `alvo`, e a razão era legítima: a cláusula foi
	# cortada junto com a fonte por coluna porque, com a torneira só na nascente, ela não fechava o circuito —
	# o degrau de cima ainda tinha água de sobra e o de baixo bebia até passar do próprio espelho, onde a
	# regra 4 devolvia o excedente, e a fila nunca iraria (`_s29_mapa_v7.log`: `PEND_total=1520` das 1 520
	# colunas **dentro** do canal, `fora=0`). Quem fecha esse circuito é o teto do receptor, e ele ficou.
	# O piso volta agora, e só para o receptor **sem espelho**, que é justamente o lado que o teto não
	# alcança: sem nível próprio, a coluna da barranca não tem onde parar, e com a fonte aberta em toda coluna
	# abaixo do espelho o par doador-espelho passa a ser reservatório infinito. As duas metades juntas são o
	# que separa a cheia do vazamento: acima do espelho o rio invade; no espelho, não.
	var v_h: int = ef_h - bot_h * LEVEL_SUBS
	if v_h <= 0:
		# Nada a dar: o par está resolvido pela condição de contorno do canal, não adiado por teto. Devolver
		# falso aqui re-enfileiraria a coluna a cada passo — a fila que o quiesce do gate procura nunca iraria.
		return true
	var v_r: int = ef_r - bot_r * LEVEL_SUBS
	var querido: int = mini(dl / 2, v_h)
	if teto_r >= 0:
		# O corte entra antes da `_folga` e do teto de escritas porque as duas contas seguintes partem do
		# `pedido`: pedir até o espelho é o que impede a regra 4 de desfazer no mesmo passo o que a regra 2
		# acabou de escrever.
		querido = mini(querido, teto_r - ef_r)
	var pedido: int = mini(querido, teto_celulas * LEVEL_SUBS)
	if pedido <= 0:
		return false
	var t: int = mini(pedido, _folga(rx, rz, bot_r, pedido))
	var sobra: int = v_h - t
	if sobra > 0 and sobra < HALF_SUB and (teto_r < 0 or v_h <= teto_r - ef_r):
		# O doador não pode fechar em **filme**: abaixo de `HALF_SUB` o arredondamento devolve zero quartos,
		# a célula vira `AIR` e o volume sai pela boca do `subs_dropped` — fluido invisível ao disco e à
		# malharia é o mandato 1 violado em silêncio. Diminuir o `t` até a dívida caber no quarto que o
		# receptor vai mostrar não sobe o receptor acima do doador, porque `t` já era menor que a metade da
		# diferença: a renorma é **monótona para baixo** e por isso não inverte o par. A cláusula do teto é
		# a de sempre — quando o espelho do canal é o que limitou o pedido, não se pede mais do que ele.
		t = v_h - HALF_SUB
	if t < (HALF_SUB if v_r <= 0 else 1):
		# Seco só recebe o que vira célula: a partir de `HALF_SUB` o arredondamento põe um quarto no grid, e
		# abaixo disso a célula continuaria `AIR` com o acumulador hospedando volume que nenhum quadro
		# desenha. Recusa **fecha** a conta do par — re-enfileirar por isso faria a fila infinita e o
		# `quiet` que três checagens do gate exigem nunca chegaria.
		_refusals += 1
		return true
	_aplica(hx, hz, bot_h, ef_h - t)
	_aplica(rx, rz, bot_r, ef_r + t)
	_spreads += 1
	# Degrau de **leito** entre doador e receptor — `bot_h > bot_r`, sendo `bot` a célula mais baixa da
	# corrida molhada — é água passando por cima de uma soleira: cascata, e não escoamento de plano. O
	# branco vem do **salto** e não do volume transferido, por isso o multiplicador é o degrau em blocos
	# e não `t`: duas colunas gêmeas trocando 40 sub-quartos sobre terreno chato não fazem espuma nenhuma,
	# enquanto um lábio de um bloco com meia lâmina borbulhando faz. Quem recebe é o alvo, porque é ali que
	# a água bate.
	var salto: int = bot_h - bot_r
	if salto > 0:
		_aerar(rx, rz, AER_LEDGE * salto)
		if queda_sink.is_valid():
			queda_sink.call(rx, rz, salto, CASCATA)
	# Os dois lados voltam para a fila. Isto não é redundância com o `block_changed`: uma transferência de
	# um ou dois sub-quartos não muda célula nenhuma, não emite sinal nenhum, e a frente morria no meio do
	# lençol — foi assim que a sonda mediu domo parado (`degrau=3` contra `limiar=2`, `quiet=true`).
	_try_col(Vector2i(hx, hz))
	_try_col(Vector2i(rx, rz))
	return not (pedido < querido and t >= pedido)


## A célula `(x, y, z)` está **abaixo** do chão que o gerador escolheu para esta coluna? Se sim, o
## material que devia enchê-la saiu — o corte do leito e a rampa da encosta já estão dentro de
## `gen.surface_height`, então o que sobra é a lavra do jogador, o cavar do lobo e a areia que caiu.
##
## A pergunta vai ao **gerador** e não ao `world.edits` por dois motivos medidos, e nenhum é gosto.
## (1) O ledger não tem origem: `water_project` apaga célula de água por `set_block` com o `record`
## default, então `edits[pos] == AIR` é igualmente verdadeiro para o buraco do jogador e para a poça
## que o próprio solver encheu e esvaziou — a exceção passaria a lembrar da cheia e reabrir a torneira
## que o `piso_h` acabou de fechar. É o **#75** (`world.edits` sem custo por origem) cobrando a conta
## dentro de outra perna. (2) O teste pelo gerador é **monótono** durante o enchimento: `_recv_y` devolve
## a primeira `AIR` apoiada, que sobe conforme a lâmina sobe, então a exceção vale célula por célula até o
## chão original da própria coluna e **para ali** — o buraco enche até a altura do terreno e o rio não
## inunda a planície por prescrição nenhuma. Custa um índice de array, não uma consulta de dicionário.
func _chao_aberto(x: int, z: int, y: int) -> bool:
	return y < world.gen.surface_height(x, z)


## O resto que o grid não consegue guardar, em sub-quartos (`-HALF_SUB..HALF_SUB`, porque `_aplica`
## arredonda para o quarto mais próximo), de uma coluna molhada. Seco — e
## fora do mapa, que `water_q_at` devolve como seco — devolve 0 **e limpa a conta**: o `water_recolher` do
## `block_changed` recalha `q` a partir do grid e não sabe do acumulador, então um evento externo (a lavra do
## jogador, a areia que cai) pode derrubar a célula que hospedava o resto. Esse volume sai pelo
## `subs_dropped` com número, em vez de virar fluido invisível ao disco e à malharia. Custa uma consulta de
## dicionário e uma de coluna, não uma varredura de voxels, então `leituras` continua medindo só o grid.
##
## O sinal do resto decide para onde ele vai, e os dois casos são contas diferentes. **Positivo** é filme
## sem célula: a coluna perde o que o grid já não mostra e o `subs_dropped` paga. **Negativo** é dívida
## contra um quarto que o grid *mostrava* e a conta não tinha — o evento levou a célula, então o
## `subs_holding` devolve a dívida (o volume real que saiu foi `q·SUB + rem`, não `q·SUB`) e ela **não**
## entra no contador de perda: um `subs_dropped` que diminui é testemunha que mente, e é a classe do
## **#44** (a régua que imprime constante) pela outra ponta.
func _rem(x: int, z: int) -> int:
	var c: Vector2i = Vector2i(x, z)
	var antes: int = int(_acc.get(c, 0))
	if antes == 0:
		return 0
	if world.water_q_at(x, z) <= 0:
		_acc.erase(c)
		_subs_holding -= antes
		_subs_dropped += maxi(antes, 0)
		return 0
	return antes


## A única boca por onde o solver escreve o campo. Recebe o **nível efetivo em sub-quartos**, divide-o em
## quartos (o que o grid guarda) e resto (o que o `_acc` guarda), e ajusta a contagem de volume preso: o que
## não coube em quarto nenhum numa coluna que o grid diz seca é perdido e confessado, nunca emendado calado.
##
## O arredondamento é para o quarto **mais próximo**, não para baixo, e o resto pode ser negativo. Com
## truncamento, todo nível entre `n·32` e `n·32 + 7` era desenhado `n` quartos e o erro médio beirava meio
## quarto (medido: `perfil=14 14 15 13 14 14 12` contra um alvo de 10,67 com duas colunas secas); com o
## arredondamento o erro cai para `HALF_SUB` = 4 sub-quartos = 12,5 cm e uma coluna de quatro sub-quartos
## passa a **existir** no grid, que é o que permite a um lençol fino avançar sobre terreno seco. A conta
## continua exata célula a célula: `v = q·SUB + rem` com `|rem| ≤ HALF_SUB`, e é por isso que o balanço de
## volume do gate não se move — o que muda é só onde a fronteira do invisível fica.
func _aplica(x: int, z: int, bot: int, eff: int) -> void:
	var v: int = maxi(eff - bot * LEVEL_SUBS, 0)
	var q: int = (v + HALF_SUB) / SUB
	var c: Vector2i = Vector2i(x, z)
	var antes: int = int(_acc.get(c, 0))
	if q <= 0:
		# `v` abaixo de meio quarto é o filme sem célula: some do campo e aparece no contador.
		_acc.erase(c)
		_subs_holding -= antes
		_subs_dropped += v
		world.water_set_col(x, z, -1, 0)
	else:
		var rem: int = v - q * SUB
		if rem != 0:
			_acc[c] = rem
		else:
			_acc.erase(c)
		_subs_holding += rem - antes
		world.water_set_col(x, z, bot, q)
	_gasta(world.water_project(x, z))


static func _topo(bot: int, q: int) -> int:
	return -1 if q <= 0 else bot + (q + QUARTERS - 1) / QUARTERS - 1


## Regra 3. Quantos **sub-quartos** a coluna suporta antes de o lençol não ter mais ar onde morar: contados
## do próprio topo — da célula de `AIR` que o `_recv_y` acabou de prometer, se ela estava seca — para cima,
## parando no primeiro não-`AIR`. Varrendo até o teto do mundo, cada exame custaria 64 leituras; parando no
## que a própria transferência precisa, custa no máximo o que vai ser escrito.
##
## O topo é lido do **grid** (`water_q_at`), não do nível efetivo: com o arredondamento por proximidade o
## resto pode ser negativo, e `(eff - bot·32) / SUB` truncaria uma coluna de 4 sub-quartos em zero quartos,
## ou seja, ofereceria ao doador uma célula que já está ocupada. A folga é a casa geométrica do lençol, e a
## geometria é o que o disco e a malharia vêem.
##
## Esta função é **geométrica**: só o ar conta — mas o ar conta **duas vezes**. A célula que a coluna já
## ocupa tem `LEVEL_SUBS` sub-quartos e o lençol mora dentro dela, então o que falta para o teto da própria
## célula molhada é casa tanto quanto a célula `AIR` de cima, e é isso que faz o lençol encher um corredor
## sob uma soleira em vez de parar a meio bloco dele. Contar só as células vazias de cima foi o que deixou
## o `vaso` parado **fora do equilíbrio** com a fila irada: `.tools/_s29_tanque_probe_060118.log` fecha em
## 5 passos com `perfil=39 38 37 15 12 11 14 13 13` e `molhadas=9` — as três colunas do meio cabem **32**
## sub-quartos cada (a célula de cima é pedra), receberam 15 e o par doador-receptor devolveu `folga=0`.
## Volume que tem onde morar e não entra é o "não entra onde deveria entrar" dentro de um solver quieto, e
## o `d_subs=0` da mesma linha prova que não foi a conta que faltou: foi a casa.
##
## O `alvo` do canal não corta aqui, e sim em `_contorno` —
## quem põe o nível do rio de volta no espelho é a regra 4, e ela é a única que conhece o espelho. Cortar
## pela geometria era a causa medida do poleiro: a cava da sonda chegou em `ef=1535` com o vizinho de canal
## em `alvo=1472`, e o par devolveu `dl=63 pedito=31 folga=0` — recusa **por teto do receptor**, não por
## falta de diferença. O resultado nos 400 passos daquela árvore foi `d_cai=0` (a regra 1 de fato fechada),
## `d_lar=0` (a regra 4 ainda nunca alcançada, porque coluna pinada no espelho não tem `lv > alvo_s`) e
## +213 quartos criados com zero removidos: água parada acima do nível do rio, que é o "não entra onde
## deveria entrar" em aritmética. Sem o corte, o canal recebe, passa do espelho e a regra 4 drena o excedente
## rio abaixo — a cascata que o escoamento precisa. O que impõe o nível é `_iguala`, em três cláusulas: o
## receptor nunca sobe acima do doador (`pedido <= dl/2`), em coluna de canal nunca sobe acima do próprio
## espelho (`teto_r`), e um doador de canal **no** espelho não doa para quem não tem espelho (`piso_h`) — a
## terceira é o que impede a fonte por coluna de virar reservatório infinito aberto na barranca.
func _folga(x: int, z: int, bot: int, precisa: int) -> int:
	var q: int = world.water_q_at(x, z)
	var y: int = bot
	# O espaço que falta **dentro** da célula do topo. Zero em coluna seca: ali o leito ainda é `AIR` e a
	# varredura de baixo já conta a célula inteira.
	var topo: int = 0
	if q > 0:
		# `q·SUB + rem` é o volume acima do leito com exatidão (o arredondamento por proximidade preserva a
		# identidade), então o resto da divisão por `LEVEL_SUBS` é quanta célula do topo está gasta.
		var gasto: int = (q * SUB + _rem(x, z)) % LEVEL_SUBS
		topo = 0 if gasto <= 0 else LEVEL_SUBS - gasto
		y = _topo(bot, q) + 1
	var livres: int = 0
	while y < VoxelWorld.CHUNK_SIZE_Y and topo + livres * LEVEL_SUBS < precisa:
		_reads += 1
		if world.get_block(Vector3i(x, y, z)) != BlockDefs.Block.AIR:
			break
		livres += 1
		y += 1
	return maxi(topo + livres * LEVEL_SUBS, 0)


## Regra 4. O alvo só existe em coluna de canal, e é o nível que o gerador já escreveu no terreno: o
## preenchimento de `generate` põe água de `h+1` até `river_water_top`, então a superfície fica um bloco
## acima do topo — o mesmo número que a malharia empurra para baixo com o recuo de topo, e é por isso que
## em repouso esta regra não escreve célula nenhuma. Fora do canal devolve -1 de propósito: a caixa do
## tanque, a bacia seca e o mar fecham o próprio balanço por conservação, e um alvo genérico injetaria
## fonte num volume que a suíte confere como fechado.
func _alvo_q(x: int, z: int) -> int:
	if world == null or not world.gen.is_river(x, z):
		return -1
	return (world.gen.river_water_top(x, z) + 1) * QUARTERS


## Drena a cheia e repõe o nível em **qualquer** coluna de canal, conforme a coluna esteja acima ou abaixo
## do próprio espelho — é a condição de contorno do trajeto, não uma bomba num ponto só. Fonte e dreno com
## nomes próprios no `stats()` porque são a quebra declarada de conservação, e a régua de volume do tanque
## continua verde justamente por não alcançá-los: fora do canal `_alvo_q` devolve -1 e a função nem olha.
## Devolve falso quando o orçamento cortou a conta: o canal continua no passo seguinte.
func _contorno(x: int, z: int, teto_celulas: int) -> bool:
	var alvo: int = _alvo_q(x, z)
	if alvo < 0:
		return true
	var q: int = world.water_q_at(x, z)
	# Canal **seco** não se inunda daqui: o que repõe uma coluna seca é a regra 2, do vizinho que ainda tem
	# água acima do próprio leito, e não o espelho. Criar do nada a coluna que o `water_recolher` achou seca
	# seria volume onde nenhum evento existiu — o mandato 1 com o nome do furo #41 — e é também o ramo mais
	# caro da regra: o `para_dentro` de uma coluna seca é `alvo_s - bot·32`, um quarto de coluna por passo,
	# pago pelo orçamento de escritas que a perna 24 criou.
	if q <= 0:
		return true
	var bot: int = world.water_bot_at(x, z)
	var lv: int = bot * LEVEL_SUBS + q * SUB + _rem(x, z)
	# O alvo do gerador é escrito em quartos; multiplicado por `SUB` ele vira um nível **exato** em
	# sub-quartos, então esta regra é também o lugar onde o resto de uma coluna de canal se desfaz.
	var alvo_s: int = alvo * SUB
	if lv == alvo_s:
		return true
	var cabem: int = teto_celulas * LEVEL_SUBS
	if lv > alvo_s:
		# Nunca drena abaixo do próprio leito: um buraco aberto por baixo (a lavra do jogador) faz o alvo
		# ficar sob o `bot`, e o que a coluna tem é `lv - bot`, não `lv - alvo`.
		var para_fora: int = mini(lv - alvo_s, lv - bot * LEVEL_SUBS)
		var tira: int = mini(para_fora, cabem)
		if tira <= 0:
			return false
		_drain_s += tira
		_aplica(x, z, bot, lv - tira)
		_try_col(Vector2i(x, z))
		return tira >= para_fora
	# Abaixo do espelho, **toda** coluna de canal repõe o próprio nível. Já foi fonte em toda coluna uma vez,
	# e isso é o que transformava o trajeto inteiro em contorno prescrito em vez de superfície livre: medido
	# no mapa, `no_alvo=249 fora=0 desvio_medio=0,0` nas 249 células do talvegue. O custo aparecia na unidade
	# da malharia, não na da conta — `escreve=8513` escritas de célula para um volume que mudou em **7**
	# sub-quartos (`fonte=13488` contra `lar=13481`) — porque a regra 2 esvaziava na vizinha e a regra 4
	# enchia de volta **no mesmo passo**, e o rio remalhava para sempre sem ninguém ter cavado nada, contra o
	# teto de 8 000 µs que a perna 24 criou. A peça que faltava para a fonte por coluna ser barrada era o teto
	# do receptor, e ele chegou depois: com ele a regra 2 só desce uma coluna de canal **até** o espelho,
	# então encher abaixo do espelho é fechar uma conta que a regra 2 abriu, não o ciclo das duas. Que o ramo
	# está **quieto** hoje é o censo que diz (`_s29_destino_v2.log`): 400 passos no rio intacto devolvem
	# `fonte=0` porque o gerador escreve exatamente o espelho (`lv == alvo_s` em toda coluna) e a nascente, no
	# próprio nível, não tem fome. Os **69** colunas de canal que o mesmo censo acha abaixo do espelho somando
	# **810** sub-quartos (`abaixo=69 soma_abaixo=810`) saem todos com `fila=.` — fora da fila, onde este ramo
	# não é chamado, já que `_settle` só chega aqui quando as regras 1 e 2 fecharam a coluna. E o buraco da
	# janela CAVA é de **barranca**: a sonda só cava fora do traçado, então nenhuma coluna de canal foi posta
	# abaixo do próprio espelho por evento. A regra 2 iguala vizinhos; só esta sobe ao nível prescrito, e em
	# nenhum dos dois casos ela foi chamada.
	var para_dentro: int = alvo_s - lv
	var peca: int = mini(para_dentro, cabem)
	if peca <= 0:
		return false
	var poe: int = mini(peca, _folga(x, z, bot, peca))
	if poe <= 0:
		return true
	_source_s += poe
	_aplica(x, z, bot, lv + poe)
	# A fonte mudou o nível sem necessariamente mudar célula, e é ela que empurra o rio rio abaixo: sem
	# re-enfileirar, a coluna do canal ficaria uma passada e o escoamento pararia na cabeça d'água.
	_try_col(Vector2i(x, z))
	return not (peca < para_dentro and poe >= peca)


## Escrita contada na unidade que o teto cobra: o que o `water_project` devolve é quantas células do grid
## trocaram, e é isso — não a chamada — que a malharia vai remalar. O `record` default do `set_block` põe a
## água em `world.edits`: o quiesce do item 8 só tem o que conferir se o disco vê o mesmo grid que a
## sessão vê, e a malha do que mudou é o orçamento da perna 24 pagando (`_touch_chunks_of`).
func _gasta(feitas: int) -> void:
	_writes += feitas
	_writes_last += feitas


# ------------------------------------------------------------------ aeração (campo por coluna)

## O evento turva a água: `ganho` em 0..`AER_CEIL` somado na coluna e **metade nos quatro vizinhos**.
##
## O respingo lateral é a metade espacial do pedido, e ele mora aqui e não no shader por um motivo de
## custo lido: um raio em GLSL seria um laço por pixel sobre uma textura que já é filtrada, e a coluna já
## tem quatro vizinhos à mão no mesmo índice. Com o lateral, uma queda satura a própria coluna e deixa os
## lados em 32/255 — a textura interpola entre os dois e a mancha sai com ~3 colunas de diâmetro com borda
## macia; sem ele, sairia com **uma** coluna de borda dura mesmo com filtro bilinear, que é exatamente o
## "termo quadrado" que o dono apontou. Sem o lateral a régua `aer_pop_pico > 4` do gate fica vermelha.
func _aerar(x: int, z: int, ganho: int) -> void:
	if _aer.is_empty() or ganho <= 0:
		return
	_aer_poe(x, z, ganho)
	for d: Vector2i in LATERAIS:
		_aer_poe(x + d.x, z + d.y, ganho / 2)
	_aer_pop = _aer_live.size()
	_aer_pop_pico = maxi(_aer_pop_pico, _aer_pop)


## Uma escrita do campo: bounds, saturação, registro na lista viva e a versão que o consumidor observa.
## `_aer[i] == 0` é o único instante em que a lista cresce — uma coluna já viva não entra duas vezes, e é
## isso que mantém o decaimento O(eventos) em vez de O(eventos escritos).
func _aer_poe(x: int, z: int, ganho: int) -> void:
	if ganho <= 0 or x < 0 or z < 0 or x >= _aer_w or z >= _aer_h:
		return
	var i: int = x + z * _aer_w
	if int(_aer[i]) == 0:
		_aer_live.append(Vector2i(x, z))
	_aer[i] = mini(AER_CEIL, int(_aer[i]) + ganho)
	_aer_bumps += 1
	_aer_pico = maxi(_aer_pico, int(_aer[i]))
	_aer_version += 1


## Um passo de vida para o branco: as colunas vivas perdem `AER_DECAY` e as que zeram saem da lista,
## compactada **no próprio lugar** (escrever em índice `n <= k` e `resize` no fim é o único modo de fazer
## isso sem alocar um array por passo — o débito de alocação do caminho quente que o AGENTS registra).
## Custo com o mundo quieto: a lista está vazia e a função retorna na primeira linha, sem tocar o campo e
## sem mexer na versão — o consumidor não sobe textura nenhuma.
func _aer_decair() -> void:
	if _aer.is_empty() or _aer_live.is_empty():
		return
	var n: int = 0
	for k: int in _aer_live.size():
		var c: Vector2i = _aer_live[k]
		var i: int = c.x + c.y * _aer_w
		var v: int = int(_aer[i]) - AER_DECAY
		if v <= 0:
			_aer[i] = 0
		else:
			_aer[i] = v
			_aer_live[n] = c
			n += 1
	_aer_live.resize(n)
	_aer_pop = n
	_aer_version += 1


## A aeração crua de uma coluna, 0..`AER_CEIL`. Crua e não normalizada de propósito: quem pinta divide por
## 255 na textura, quem confere no gate quer ver o número inteiro que o solver escreveu. Fora do mapa ou
## antes do `setup` devolve 0 — silêncio, não erro.
func aer_at(x: int, z: int) -> int:
	if _aer.is_empty() or x < 0 or z < 0 or x >= _aer_w or z >= _aer_h:
		return 0
	return int(_aer[x + z * _aer_w])


## O tamanho do campo em colunas, e é ele que o consumidor dá à `Image` — a textura carrega a própria
## dimensão, então o shader divide `wpos.xz` por `vec2(textureSize(aeration, 0))` em vez de ler um
## `uniform vec2` que o boot teria de manter em dia com o mundo.
func aer_size() -> Vector2i:
	return Vector2i(_aer_w, _aer_h)


func aer_version() -> int:
	return _aer_version


## O buffer cru, **sem copiar**: `PackedByteArray` é compartilhado por referência com escrita-ao-modificar,
## então entregar `_aer` direto a um `Image.create_from_data`/`set_data` — que só lê — custa zero, e um
## `duplicate()` aqui seria 16 KB alocados por passo de 20 Hz para não modificar nada. Quem recebe não
## escreve neste array; se um dia escrever, o motor copia e a aeração deixa de existir no solver — é por
## isso que a porta é `const`-leitura e o campo não tem setter público.
func aer_bytes() -> PackedByteArray:
	return _aer


## O máximo **de hoje** no campo, lido da lista viva — e não um laço sobre os 16 384 bytes. A
## razão é uma invariável, não uma pressa: fora de `_aer_live` o campo é zero por construção,
## porque `_aer_poe` só escreve numa célula depois de colocá-la na lista (quando ela estava em
## zero) e `_aer_decair` zera e compacta na mesma passada. Então o máximo da lista é o máximo do
## mapa. A checagem `aer_max_sem_fantasma` do gate confere esta frase contra `aer_bytes()`, que é
## o único jeito de o atalho ficar vermelho se a invariável romper.
func aer_max_live() -> int:
	var m := 0
	for k: int in _aer_live.size():
		var c: Vector2i = _aer_live[k]
		m = maxi(m, int(_aer[c.x + c.y * _aer_w]))
	return m


## Quantas colunas têm aeração não-nula agora. Publicado no `stats()` como `aer_live` e exposto
## aqui por nome para o consumidor não ter de abrir o dicionário a cada frame.
func aer_live() -> int:
	return _aer_live.size()
