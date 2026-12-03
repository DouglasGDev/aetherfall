class_name Wolf
extends AnimalBase
## Mente local completa (docs/design/04): percepcao via campo de Eter (O(1), sem
## raycast por frame) -> utilidade escolhe a acao -> Behavior Tree executa -> memoria
## grava o que aconteceu e muda a decisao do proximo encontro.
##
## Locomocao: a patrulha so sorteia terra seca (sem agua acima do leito); se um
## estímulo levar o lobo a agua, ele boia, rema (nado como o do jogador) e depois
## de SHORE_AFTER segundos a margem mais proxima passa a mandar no rumo.
##
## Contrato com o Player: body_aabb() e target_name().

signal bit_player(wolf: Wolf, amount: float)
signal wounded(wolf: Wolf, amount: float)
signal died(wolf: Wolf, pos: Vector3)
signal acted(kind: String, pos: Vector3)

const ACTOR_PLAYER: int = 1
const MAX_HP: float = 42.0
const SPEED_WALK: float = 2.6
const SPEED_RUN: float = 5.4
const SPEED_FLEE: float = 6.1
const BITE_RANGE: float = 1.95
const BITE_DAMAGE: float = 8.5
const BITE_COOLDOWN: float = 1.15
const WANDER_RADIUS: float = 22.0
const SCENT_RADIUS: int = 3          # em celulas de Eter
const SCENT_Y_RADIUS: int = 1         # celulas acima/abaixo da camada do lobo
const SCENT_MIN: float = 0.06
const SCENT_PERIOD: float = 0.25
const INSPECT_SECONDS: float = 2.0
const SCENT_MEMORY_SECONDS: float = 30.0
const SCENT_MEMORY_CAP: int = 32
const SCENT_RENEWAL: float = 0.06
const SIGHT_MEMORY_SECONDS: float = 6.0
## Raio do anel de cerco (dossie 10 §3.4): `BITE_RANGE` menos a folga do corpo, para
## o assento parar a alcance de mordida em vez de subir em cima da presa -- cinco
## corpos no mesmo voxel e o mesmo mal que `_volume_clear` registra no spawn.
const ENCIRCLE_RING: float = BITE_RANGE - 0.45
const CORPSE_SECONDS: float = 6.0
## Leitura compartilhada de "estou sozinho": o lobo nunca aloca lista vazia, e sim
## aponta para esta, que ninguem escreve.
const NO_PACK: Array = []
## Contagio do medo (dossie 10 §3.6): quanto o panico de UM vizinho em `flee`,
## dentro da coesao, soma no meu proprio `_fear_level`. E uma soma por vizinho, e
## nao uma media: dois em panico somam o dobro (o que satura e a curva de terror
## do escorredor, sigmoid 9,0 em torno de 0,42 na consideracao "terror no ar").
## O valor medido do par de bracos esta em `contagio_medo_muda_intent_do_observador`:
## com um vizinho em panico o `_fear_level` do lobo 1 sai de 0 para 0,55, `flee`
## marca 0,37 contra o chao de fundo 0,22 do `patrol`, e a margem passa o
## `min_lead` de 0,05 -- a margem depende da cautela sorteada da mente, nao e um
## numero valido para qualquer lobo.
const PACK_PANIC_FEAR: float = 0.55
## Contagio de confianca (dossie 10 §3.6): a coragem contra o jogador passa a ser
## tambem a de quem esta perto. `PACK_TRUST_GATE` e a mesma soleira de
## `Mind.believes` -- so confianca acima dela amortce; abaixo, o vizinho nao conta
## para nenhum lado. `PACK_TRUST_DAMP` e o que sai do `_courage` do observador por
## unidade de confianca lida, e o leva de 1,0 para baixo da porta de 0,5 que a
## consideracao "coragem contra este ator" cobra na opcao `hunt`: um vizinho
## amansado fecha a porta do colega. O medo de apanhar (trust negativo, o que
## `take_damage` escreve) nao da coragem a quem olha.
## Medido nos tres bracos de `amortece_confianca_fecha_a_porta_de_hunt_dos_colegas`:
## vizinho com trust 0,60 da `_courage` 0,46, `hunt` vetada com score 0,0 e os dois
## colegas em `patrol` enquanto o amansado fica com a porta aberta e em `hunt`; o
## MESMO vizinho com trust 0,30 -- abaixo da soleira -- devolve `_courage` 1,0 e os
## tres caam de novo, entao e o 0,35 que decide e nao a presenca de confianca.
## Estado do codigo, nao meta: hoje nada em `src/` escreve trust positivo --
## `take_damage` e o unico chamador de `adjust_trust` e passa -0,35 -- entao esta
## porta so tem o que amortecer quando o amansamento existir (dossies 14 e 11).
const PACK_TRUST_GATE: float = 0.35
const PACK_TRUST_DAMP: float = 0.9
## Fases de vida (dossie 11 §3.1). A idade entra por limiar de tick e nao por
## segundo de parede: `sim_step` e chamado uma vez por passo de 20 Hz, entao
## `age_ticks` e exatamente o numero de passos que o animal viveu -- e o mesmo
## relogio que o journal grava, o que faz da fase uma funcao reproduzivel do tick
## e nao da maquina. Usar `Time.get_ticks_*` aqui daria outro bicho conforme o
## ritmo do processador (dossie 11 §6).
enum Phase { CUB, JUVENILE, ADULT }
## 1 200 passos = 60 s de filhote, 4 800 = 240 s de jovem. Numeros de ecologia,
## nao de budget: escolhidos para o ciclo de vida caber numa sessao de jogo sem
## fazer o censo virar um relojoeiro -- e para os dois limiares serem alcanaveis
## num cenario headless por `sim_step` direto (~0,6 s de rodada).
const CUB_STEPS: int = 1200
const JUVENILE_STEPS: int = 4800
## Escala de corpo por fase, na ordem exata do enum (mesma armadilha de `FUR_COLORS`
## e `WorldGen.Biome`: trocar a ordem de um lado repinta os lobos sem erro nenhum).
## 0,45 do adulto no filhote e o corpo que ainda nao alcana `BITE_RANGE` de uma
## presa em pe; 1,0 no adulto e o corpo historico medido nas rodadas 09 e 14.
const PHASE_SCALE: Array[float] = [0.45, 0.72, 1.0]
const PHASE_NAMES: Array[String] = ["filhote", "jovem", "adulto"]
## Corpo do adulto: referencia do envelope de spawn (dossie 14 §3.4) e o `dims` da
## fase ADULT. Continua constante de proposito -- `main._spawn_point_ok` e
## `_volume_clear` cobrem que a COLUNA cabe no corpo que o animal vai ter quando
## crescer, senao um filhote nascido num oco apertado encaixaria no muro ao virar
## adulto. Quem define o corpo de cada animal e `dims`, abaixo.
const DIMS := Vector3(0.75, 0.95, 1.35)
# O impulso contra um degrau: com a gravidade de 24 do integrador
# (voxel_body.gd:17) o apice e v^2/2g = 7,6^2/48 = 1,203 m, que limpa os 1,00 m da
# celula com folga de pouso. O 5,2 que estava aqui dava 0,563 m -- 44 % de um bloco --
# e era exatamente o lobo pulsando encostado num talude que o dono ve.
const STEP_JUMP: float = 7.6
## Materiais de pata (dossie 12 §3.2 "Alvo"): neve, areia, terra e grama. E uma
## lista de MATERIAL, nao de dureza, e a diferenca e medida -- dureza no produto e
## TEMPO de lavra (`player.gd:663-664` soma `_mining_accum += delta` contra
## `target_hardness` sem teto de bloco, e `:685` escreve AIR em qualquer alvo),
## entao se a porta fosse a regua o `STONE 0,95` do jogador cairia tambem e o
## lobo abriria tunel em penhasco. Os dois bracos que dao dente a esta frase, em
## `cavar_respeita_a_lista`: STONE (dureza alta) e GLASS (dureza 0,10, a mais baja
## da tabela) continuam inteiros depois da mesma janela de empurrao.
const DIG_MATERIALS: Array[int] = [
	BlockDefs.Block.SNOW,
	BlockDefs.Block.SAND,
	BlockDefs.Block.DIRT,
	BlockDefs.Block.GRASS,
]
## Passos de 20 Hz parado empurrando antes de a pata comecar a valer: um
## esbarron breve num talude nao e obra, e sem esta janela todo corpo que encosta
## remove um bloco. O numero saiu de `[TARGET]` a medida de
## `abrir_passagem_depois_de_bloqueio`, nos dois sentidos que o §3.2 (a) pede. Que o
## desvio natural nao cobre o entupimento: o mesmo muro de dois blocos de neve prende
## o lobo os 200 passos inteiros da janela quando a pata esta vetada (por
## proveniencia na neve registrada, por material na pedra) e nunca gasta um salto --
## cavar aqui nao e ruido sobre uma saida que ja existia. E que a janela nao atrasa a
## obra: do primeiro quadro encostado (passo 15) a primeira boca vao 13 passos, com o
## acumulo da neve dentro de um unico comprometimento (`maior_run=13`, tres
## comprometimentos ate cruzar aos 76 passos). O que reabre esta linha e a propria
## checagem: se um dia o vaivem do `_detour` trocar de celula antes de a dureza
## fechar, `maior_run` cai abaixo da obra e o ramo morre inerte.
const DIG_STEPS_BEFORE: int = 8
## O WORK que a pata deixa e o MESMO numero da lavra do jogador
## (`_on_acted("break")` em main.gd:913-918), nao um valor proprio: a intencao do
## §3.5 e "o outro predador esta trabalhando aqui", e um valor diferente faria do
## rastro de bicho uma categoria que nenhuma curva de utilidade sabe pesar. O
## caminho tambem nao e novo -- `_imprint` logo abaixo, com o vies de bioma da
## perna 09. Consequencia registrada pelo proprio dossiê: WORK deixa de ser
## pegada exclusiva do jogador, e e `work_de_bicho_nao_confundido` (checagem 3,
## dossie 12 §5.3) que mede se a curva distingue a origem ou nao.
const DIG_WORK: float = 0.42
## "Sem alvo", no molde do `_mining_voxel` do jogador (player.gd:136): nao existe
## voxel (-999,-999,-999) dentro dos limites do mundo, entao o sentinela nunca
## colide com uma celula de verdade e `world.get_block` dele devolve AIR.
const DIG_NONE := Vector3i(-999, -999, -999)
# agua: o lobo nao nada por lazer. A patrulha sorteia terra seca; se acabar na
# agua (fuga, perseguicao), boia e rema como o jogador nada e procura a margem.
const SWIM_SPEED_FACTOR: float = 0.55
const SWIM_BUOYANCY: float = 0.15
const SWIM_RISE: float = 1.6
const SWIM_SINK_MAX: float = -1.6
const SHORE_AFTER: float = 2.0
# golpe do jogador: empurrada + tempo sem steering (o steering normal comeria o knockback)
const STAGGER_TIME: float = 0.45
const KNOCKBACK_SPEED: float = 5.0
const KNOCKBACK_LIFT: float = 2.4
# Pelo por bioma do `home`, na ordem exata do enum `WorldGen.Biome` (0 frozen,
# 1 arid, 2 temperate, 3 wetland): o indice da tabela e o id do bioma, entao
# trocar a ordem de um dos dois lados repinta os lobos sem erro nenhum. Tabela
# na propria classe (e nao `.tres`) porque o consumidor e um so. A linha de
# temperate e a cor historica do lobo: a maioria da matilha nasce nela e sai
# visualmente igual.
const FUR_COLORS: Array[Color] = [
	Color(0.78, 0.80, 0.84),    # frozen
	Color(0.62, 0.47, 0.27),    # arid
	Color(0.40, 0.36, 0.31),    # temperate
	Color(0.24, 0.29, 0.26),    # wetland
]

var world: VoxelWorld = null
var aether: AetherField = null
var hp: float = MAX_HP
var prey_provider: Callable = Callable()
var _prey: Herbivore = null
var _prey_scan: float = 0.0
var _meal_cd: float = 0.0
var prey_bites: int = 0
var carcass_eaten: float = 0.0
var hunger: float = 0.35
var home := Vector3.ZERO
var home_biome: int = WorldGen.Biome.TEMPERATE
## Toca a que este bicho pertence (dossie 16 §3.1): o INDICE na lista de tocas da
## sessao, nao um lugar -- o lugar e `home`, e a toca e o ponto em torno do qual
## esse lugar foi sorteado. Escrito por quem poe o animal no mundo (sorteio, fila e
## parto, todos em `main.gd`) e nunca pelo lobo: a pertença e estado do censo, e o
## dono do censo e a sessao. -1 e "sem toca", o estado de um disco anterior a perna
## ou de uma sessao em que nenhuma fundacao coube -- e impresso, nao disfarçado.
## Nenhum comportamento aqui pergunta por este numero: quem decide a ronda e o que
## o lobo le (`_pack`), e a toca muda só o que o sorteio escreve (§6).
var den: int = -1
var kills: int = 0
## Idade e corpo do animal (dossie 11 §3.2). Quem nasce do `setup()` -- o boot e a
## fila de reposicao -- ja entra adulto, com a idade no limiar do adulto: o lote
## novo acrescenta a porta do filhote na sessao, nao muda o que a matilha
## historica e. Assim nenhum numero medido nas rodadas 09 e 14 se move.
var phase: Phase = Phase.ADULT
var age_ticks: int = JUVENILE_STEPS
var dims: Vector3 = DIMS
## Cooldown de acasalamento, em segundos de simulacao (dossie 11 §3.4). O numero
## mora no animal porque a recusa tem de ser por lobo -- um par que gerou nao pode
## gerar de novo no passo seguinte, e a sessao que decide o valor, nao o corpo.
## Quem zera a mao no cenario monta a premissa; quem vence o tempo anda pelo mesmo
## `dt` do passo de 20 Hz que envelhece a idade.
var mate_cd: float = 0.0

var _player: Player = null
var _sim_clock: SimClock = null
## A matilha chega injetada, pelo mesmo caminho do `entity_provider` do jogador
## (dossie 10 §3.1): a sessao e a dona da lista, o lobo so le. Sem provedor -- o
## fixture do runner arma lobos soltos -- a leitura e vazia e nenhuma rotina de
## grupo roda, entao o lote novo nao toca no comportamento ja gateado.
var pack_provider: Callable = Callable()
## O trust da propria mente para com o jogador, publicado como escalar para a sessao
## copiar na leitura da matilha. Um `mind.trust()` por lobo por tick de 20 Hz, e nao
## um `str(ator)` por par: ler alcateia nao pode alocar no caminho quente (dossie 10
## §4). Vale o do passo anterior, exatamente como `intent` -- mesma cadencia, mesmo
## atraso.
var trust_toward_player: float = 0.0
var _rng := RandomNumberGenerator.new()
var _scorer: UtilityScorer = UtilityScorer.new()
var _tree: BtTree.BtNode = null
var _guard: BtTree.SubtreeGuard = null

# percepcao: recalculada uma vez por tick de simulacao
var _pack: Array = NO_PACK
# Quantos vizinhos da leitura estao em `flee` neste tick, e a maior confianca no
# jogador entre eles acima de `PACK_TRUST_GATE`. Contados em `_sense()`, uma vez
# por tick, consumidos ali mesmo por `_fear_level` e `_courage`, e colhidos pelo
# runner para que os dois numeros do contagio saiam no log em vez de ficarem na
# conversa (dossie 10 §3.6).
var _pack_panic: int = 0
var _pack_trust: float = 0.0
var _dist_player: float = 999.0
var _los_player: bool = false
var _fear_here: float = 0.0
var _blood_here: float = 0.0
var _work_here: float = 0.0
var _scent_pos: Vector3 = Vector3.ZERO
var _scent_strength: float = 0.0
var _scent_found: bool = false
var _scent_cell := Vector3i.ZERO
var _scent_channel: int = AetherField.Channel.WORK
var _scent_cd: float = 0.0
var _scent_clock: float = 0.0
var _inspect_left: float = 0.0
var _checked_scents: Dictionary = {}
var _fear_away := Vector3.ZERO
var _searched_sighting_tick: int = -1
var _reaction: String = "patrulhando"
var _fear_level: float = 0.0
var _hp_ratio: float = 1.0
var _threat: float = 0.0
var _courage: float = 1.0
var _top_line: String = "-"
# A tatica de pe na decisao anterior (Fase 3 §5.6): a TROCA e o evento que abre
# tentativa na curva de resultado — sem comparar com o valor de antes, cada
# `_think` viraria tentativa nova e a media da curva seria ruido de 20 Hz.
var _tatica_anterior: String = ""

# execucao
var _move_target: Vector3 = Vector3.ZERO
var _speed: float = SPEED_WALK
var _unstick: float = 0.0
var _detour: float = 0.0
## Escavacao (dossie 12 §3.1): a celula-compromisso, os passos de empurrao antes
## de a pata valer e o tempo de lavra acumulado. Estado transitorio de proposito:
## nao e escrito no `to_dict` e e zerado no `from_dict`, como `_cross_target`.
## Salvar o meio de um buraco abriria uma boca que ninguem viu fechar -- e o
## §3.1 pede exatamente que o acumulador more no tick, nao no disco.
var _dig_pos: Vector3i = DIG_NONE
var _dig_steps: int = 0
var _dig_accum: float = 0.0
## O alvo do ramo (b) (dossie 12 §3.2): a celula do solido que tapa a entrada do
## rastro, lida no fim da inspecao. Vive separado de `_dig_pos` porque a validade
## dele nao e geometrica: no tick da entrega o corpo esta parado em cima do assento
## (`_leaf_investigate` zera o `want`) e `_dig_cell` comeca no `want`, entao a
## re-derivacao pela faixa do corpo descartaria o alvo no proprio passo em que ele
## nasce. Depois da entrega o lobo volta a patrulhar e pode ate empurrar o mesmo
## bloco -- ai os dois ramos querem o mesmo buraco, e nada aqui decide qual dos dois
## o abriu primeiro. Estado transitorio de proposito: nada de disco (a clausula do
## load e o commit (f) que paga).
var _dig_scent: Vector3i = DIG_NONE
var _heading: float = 0.0
var _wander_cd: float = 0.0
var _saw_cd: float = 0.0
var _bite_cd: float = 0.0
var _corpse_timer: float = 0.0
var _swim_time: float = 0.0
## Chao do estado ensopado, nao porta de tudo (dossie 14 §3.2): `SHORE_AFTER` diz
## ha quanto tempo o lobo esta na agua, mas o RUMO de travessia e um compromisso
## proprio -- `_cross_target` vale `_cross_cd` (a cadencia do nariz, `SCENT_PERIOD`
## = 5 passos de 20 Hz) e vence antes se a intencao trocar. Re-escolher a direcao a
## cada passo de 50 ms e exatamente o "parece desorganizado" do pedido, e o anel de
## `_shore_point` e caro demais para rodar 100 vezes por segundo por lobo (dossie
## 14 §4). Todo o tempo aqui desconta `dt` de simulacao: nada de `Time.get_ticks_*`.
var _cross_cd: float = 0.0
var _cross_target: Vector3 = Vector3.ZERO
var _cross_intent: String = ""
var _stagger: float = 0.0
var _swim_phase: float = 0.0
var _visual: AnimalVisual = null
var _fur: StandardMaterial3D = null


func setup(p_world: VoxelWorld, p_aether: AetherField, p_player: Player,
		p_spawn: Vector3, p_identity: int, p_clock: SimClock) -> void:
	world = p_world
	aether = p_aether
	_player = p_player
	_sim_clock = p_clock
	identity = p_identity
	species = "wolf"
	home = p_spawn
	# Uma pergunta por lobo, sem cadencia: o bioma de onde o lobo nasceu ja esta
	# nos ruidos que geraram aquela coluna, e nao em dado novo do mundo.
	home_biome = world.gen.biome_at(int(home.x), int(home.z))
	body.setup(world, p_spawn, dims)
	_rng.seed = ("wolf:%d:%d" % [world.gen.world_seed, identity]).hash()
	_heading = _rng.randf() * TAU
	mind = Mind.new("wolf", p_identity, 1000 + p_identity)
	name = "Wolf%d" % p_identity
	_move_target = p_spawn
	_build_visual()
	_build_scorer()
	_build_tree()


func body_aabb() -> AABB:
	return body.aabb()


## Teto de vida do animal, na fase dele. `MAX_HP` continua sendo o numero do
## adulto -- e o que o `state_dict` do jogador e a barra de vida comparam -- mas
## quem pergunta "quanta vida este bicho tem proporcionalmente" tem de perguntar
## o teto dele, senao o filhote de 18,9 hp aparece ferido para sempre.
func max_hp() -> float:
	return MAX_HP * PHASE_SCALE[phase]


## Dano de mordida na fase dele: boca de filhote nao arranca o mesmo que boca de
## adulto. Na pratica o filhote nunca morde (a porta de coragem fecha a cacada --
## dossie 11 §3.3, medido em `filhote_nao_morde`), mas o numero tem de vir da
## fase e nao de uma constante única para que um jovem que morde nao fira como um
## lobo de 46 kg.
func bite_damage() -> float:
	return BITE_DAMAGE * PHASE_SCALE[phase]


func phase_name() -> String:
	return PHASE_NAMES[phase]


func is_adult() -> bool:
	return phase == Phase.ADULT


## A fase que a idade devolve. A conta e so comparacao com o contador do proprio
## animal: nenhum relogio de parede entra aqui (dossie 11 §6).
static func phase_of_age(age: int) -> Phase:
	if age >= JUVENILE_STEPS:
		return Phase.ADULT
	if age >= CUB_STEPS:
		return Phase.JUVENILE
	return Phase.CUB


## A fase vinda do disco, conferida antes de virar corpo: um numero fora do enum
## indexaria `PHASE_SCALE` fora da tabela e o load morreria no meio de uma matilha
## ja recarregada. A recusa e impressa (mandato 1 -- nada de clamp silencioso) e o
## animal entra adulto, que e o unico corpo que este save sempre teve.
static func phase_of_save(v: int) -> Phase:
	if v < 0 or v >= PHASE_SCALE.size():
		print("load: fase %d fora do enum das fases, entrando adulto" % v)
		return Phase.ADULT
	return Phase.values()[v]


## Cruzar um limiar e um evento e nao uma conta por passo: a comparacao com a fase
## atual nao dispara nada entre limiares, e o corpo so e reescrito no tick em que
## muda. O `age_ticks` de um adulto do boot comeca em `JUVENILE_STEPS` de
## proposito: sem historia de filhote nesta sessao ele nao pode regredir para CUB
## no primeiro passo, e a fase nunca contradiz a idade impressa no F3.
func _grow() -> void:
	var want: Phase = phase_of_age(age_ticks)
	if want <= phase:
		return
	set_phase(want)


## Re-escreve o corpo inteiro na escala nova: o colisor do voxel (`VoxelBody.dims`
## e um var, e `aabb()`/`center()` derivam dele, entao o chassis muda de verdade e
## nao so o desenho) e a escala do visual, que e o Node3D pai das caixas fixas de
## `_build_visual`. Nao mexe em `age_ticks`: a idade e a causa da fase e nao o
## contrario -- quem cria um filhote poe o contador em zero por fora, e o load poe
## o contador do disco e depois a fase do disco. A proporcao de vida atravessa o
## crescimento: perder hp ao ficar mais alto seria um dano que ninguem causou.
func set_phase(p_phase: Phase) -> void:
	var ratio := clampf(hp / max_hp(), 0.0, 1.0)
	phase = p_phase
	dims = DIMS * PHASE_SCALE[p_phase]
	body.dims = dims
	if _visual:
		_visual.scale = Vector3.ONE * PHASE_SCALE[p_phase]
	hp = ratio * max_hp()


func target_name() -> String:
	if not alive:
		return "lobo morto"
	return "lobo (%s)" % intent


func center() -> Vector3:
	return body.center()


## O vies de bioma e do chamador, nao do campo: `AetherField.imprint` continua
## sem saber que existe voxel, e e a fronteira que mantem a difusao barata
## (dossie 09). So roda em evento (mordida, golpe, morte); a altura vem do
## relevo gerado, nao da superficie atual, porque cavar nao troca o clima da
## coluna.
func _imprint(pos: Vector3, ch: int, amount: float) -> void:
	var h: int = world.gen.surface_height(int(pos.x), int(pos.z))
	aether.imprint(pos, ch, amount * world.gen.imprint_bias(int(pos.x), int(pos.z), h, ch))


# ------------------------------------------------------------------ arvore de comportamento

func _build_tree() -> void:
	var flee := BtTree.Sequence.new().with([
		BtTree.Condition.new().init("intento=flee", _cond_intent("flee")),
		BtTree.Action.new().init("fugir", _leaf_flee),
	])
	var hunt := BtTree.Sequence.new().with([
		BtTree.Condition.new().init("intento=hunt", _cond_intent("hunt")),
		BtTree.Selector.new().with([
			BtTree.Sequence.new().with([
				BtTree.Condition.new().init("ao alcance da mordida", _cond_range),
				BtTree.Cooldown.new().init("cd mordida",
					BtTree.Action.new().init("morder", _leaf_bite), BITE_COOLDOWN),
			]),
			BtTree.Action.new().init("perseguir presa visivel", _leaf_chase),
			BtTree.Sequence.new().with([
				BtTree.Condition.new().init("lembra da presa", _cond_hunt_memory),
				BtTree.Action.new().init("vir ao ultimo avistamento", _leaf_stalk),
			]),
		]),
	])
	var sniff := BtTree.Sequence.new().with([
		BtTree.Condition.new().init("intento=investigate", _cond_intent("investigate")),
		BtTree.Condition.new().init("ha rastro", _cond_scent),
		BtTree.Action.new().init("seguir rastro", _leaf_investigate),
	])
	var prey_hunt := BtTree.Sequence.new().with([
		BtTree.Condition.new().init("intento=hunt_prey", _cond_intent("hunt_prey")),
		BtTree.Action.new().init("cacar herbivoro", _leaf_prey),
	])
	var patrol := BtTree.Action.new().init("patrulhar", _leaf_wander)
	_guard = BtTree.SubtreeGuard.new().init("mente.lobo",
		BtTree.Selector.new().with([flee, prey_hunt, hunt, sniff, patrol]), 400)
	_tree = _guard


func _sense_prey(dt: float) -> void:
	_prey_scan = maxf(0.0, _prey_scan - dt)
	_meal_cd = maxf(0.0, _meal_cd - dt)
	if _prey_scan > 0.0:
		return
	_prey_scan = 0.5
	_prey = null
	if not prey_provider.is_valid() or hunger <= 0.6 or phase == Phase.CUB:
		return
	var best: float = 24.0
	for candidate: Herbivore in prey_provider.call():
		if candidate.finished():
			continue
		var distance := center().distance_to(candidate.center())
		if distance < best and world.line_of_sight(center(), candidate.center()):
			best = distance
			_prey = candidate


func _prey_available() -> bool:
	return is_instance_valid(_prey) and not _prey.finished() and hunger > 0.6 \
		and phase != Phase.CUB and center().distance_to(_prey.center()) < 24.0


func _leaf_prey(_ctx: Dictionary) -> bool:
	if not _prey_available():
		return false
	var distance := center().distance_to(_prey.center())
	_move_target = _prey.body.feet_pos
	_speed = SPEED_WALK * 0.55 if distance > 8.0 and _prey.alive else SPEED_RUN
	_reaction = "espreitando presa" if distance > 8.0 else "perseguindo presa"
	if distance > BITE_RANGE:
		return true
	_speed = 0.0
	if not world.line_of_sight(center(), _prey.center()):
		return true
	if not _prey.alive:
		_reaction = "comendo carcaca"
		if _meal_cd <= 0.0:
			var eaten := _prey.consume_carcass(0.25)
			if eaten > 0.0:
				hunger = maxf(0.0, hunger - eaten)
				carcass_eaten += eaten
				mind.remember(_sim_clock.tick, "fed", _prey.center(), _prey.identity, eaten)
			_meal_cd = 1.0
		return true
	if _bite_cd <= 0.0:
		_bite_cd = BITE_COOLDOWN
		_prey.take_damage(bite_damage(), identity + 2, center())
		prey_bites += 1
		acted.emit("blood", _prey.center())
		if not _prey.alive:
			kills += 1
			mind.remember(_sim_clock.tick, "win", _prey.center(), _prey.identity, 1.0)
			mind.bandit_vitoria(intent)
	return true


func _cond_intent(p_intent: String) -> Callable:
	return func(_ctx: Dictionary) -> bool: return intent == p_intent


func _cond_range(_ctx: Dictionary) -> bool:
	return alive and _los_player and _dist_player <= BITE_RANGE


func _cond_hunt_memory(_ctx: Dictionary) -> bool:
	var atom := mind.last_atom("saw_player")
	return _player.alive and not atom.is_empty() and int(atom["tick"]) > _searched_sighting_tick \
			and _sim_clock.tick - int(atom["tick"]) <= int(SIGHT_MEMORY_SECONDS * SimClock.HZ)


func _hunt_distance() -> float:
	if _los_player:
		return _dist_player
	var atom := mind.last_atom("saw_player")
	return center().distance_to(atom["pos"]) if not atom.is_empty() else 999.0


func _cond_scent(_ctx: Dictionary) -> bool:
	return _scent_found


# ------------------------------------------------------------------ folhas

func _leaf_flee(_ctx: Dictionary) -> bool:
	var away := _fear_away
	_reaction = "evitando medo"
	if _los_player:
		away = center() - _player.position3()
		_reaction = "fugindo do jogador visivel"
	elif _threat > 0.0:
		var hurt := mind.last_atom("hurt")
		if not hurt.is_empty():
			away = center() - Vector3(hurt["pos"])
			_reaction = "fugindo do ultimo golpe"
	away.y = 0.0
	if away.length_squared() < 0.01:
		away = Vector3(-sin(_heading), 0.0, -cos(_heading))
	_move_target = center() + away.normalized() * 14.0
	_speed = SPEED_FLEE
	# Reagir ao medo alheio nao pode realimentar o campo para sempre.
	if _threat > 0.0:
		# Re-imprint da fuga fica sem vies: a folha roda todo tick com _threat > 0, e ruido+altura ali e o custo que o dossie 09 recusa no caminho quente.
		aether.imprint(center(), AetherField.Channel.FEAR, 0.06)
	return true


func _leaf_chase(_ctx: Dictionary) -> bool:
	if not _los_player:
		return false
	var n := _hunt_pack_size()
	if n <= 1:
		# Um participante sozinho: a perseguicao literal de antes, direto ao corpo.
		_reaction = "perseguindo presa visivel"
		_move_target = _player.position3() + Vector3(0.0, 0.4, 0.0)
	else:
		var rank := _hunt_pack_rank()
		_reaction = "fechando cerco no assento %d de %d" % [rank, n]
		_move_target = _seat_point(_player.position3(), rank, n)
	_speed = SPEED_RUN if _dist_player > 6.0 else SPEED_WALK
	return true


## Quantos lobos estao no cerco neste tick: eu mais os vizinhos que a leitura da
## sessao devolve em `hunt`. O espacamento angular sai daqui, entao o assento e
## funcao de quem caa de fato, nao do censo da matilha nem de um N fixo.
## O filhote nunca entra nesta conta -- e nao por um filtro de fase aqui: o portao
## do scorer (dossie 11 §3.3) impede que ele alguma vez publique `hunt`, entao o
## mesmo portao fecha a mordida, o assento e a linha do debug.
func _hunt_pack_size() -> int:
	var n := 1
	for e: Dictionary in _pack:
		if String(e["intent"]) == "hunt":
			n += 1
	return n


## Minha posicao na fila do cerco: quantos participantes de identidade menor estao
## na leitura. Como a leitura e mutua e a identidade e unica, os assentos nunca
## se repetem enquanto o conjunto de participantes for o mesmo para todos.
func _hunt_pack_rank() -> int:
	var rank := 0
	for e: Dictionary in _pack:
		if String(e["intent"]) == "hunt" and int(e["identity"]) < identity:
			rank += 1
	return rank


## Assento angular em torno da presa: `TAU/n` por participante, medido no eixo do
## mundo (a leitura da sessao e a mesma para todos, entao o angulo de cada um sai
## do rank e nao da direcao em que cada um chegou -- duas referencias dariam dois
## anis girados). O `y` fica no da presa para a locomocao nao ter de adivinhar.
func _seat_point(prey: Vector3, rank: int, n: int) -> Vector3:
	var a := TAU * float(rank) / float(n)
	return Vector3(prey.x + cos(a) * ENCIRCLE_RING, prey.y + 0.4,
			prey.z + sin(a) * ENCIRCLE_RING)


func _leaf_stalk(_ctx: Dictionary) -> bool:
	var atom: Dictionary = mind.last_atom("saw_player")
	_move_target = atom["pos"]
	var offset := _move_target - center()
	offset.y = 0.0
	if offset.length_squared() <= 2.25:
		_searched_sighting_tick = int(atom["tick"])
		return false
	_reaction = "buscando ultimo avistamento"
	_speed = SPEED_WALK
	return true


func _leaf_investigate(ctx: Dictionary) -> int:
	if _stagger > 0.0:
		_inspect_left = 0.0
		_reaction = "atordoado"
		_move_target = body.feet_pos
		_speed = 0.0
		return BtStatus.RUNNING
	_move_target = _scent_seat()
	var offset := _move_target - body.feet_pos
	offset.y = 0.0
	if offset.length_squared() > 1.44:
		_reaction = "seguindo sangue" if _scent_channel == AetherField.Channel.BLOOD else "seguindo trabalho"
		_speed = SPEED_WALK
		_inspect_left = 0.0
		return BtStatus.RUNNING
	_move_target = body.feet_pos
	_speed = 0.0
	_reaction = "farejando"
	if _inspect_left <= 0.0:
		_inspect_left = INSPECT_SECONDS
	_inspect_left = maxf(0.0, _inspect_left - float(ctx["dt"]))
	if _inspect_left > 0.0:
		return BtStatus.RUNNING
	_remember_scent()
	# Dossie 12 §3.2 (b), o segundo motivo para cavar: a inspecao acabou sobre uma
	# celula cuja coluna tem solido dentro da propria faixa -- a entrada do rastro
	# esta tapada. Aqui, e so aqui, o nariz entrega o bloco ao pata; a obra em si e
	# o mesmo acumulador do ramo (a) (§3.4 A), e nenhuma linha nova de arvore,
	# nenhuma string nova de `intent` (o journal hashia `intent`, nao a reacao).
	# A lista de material decide aqui, nao no passo seguinte: pedra na frente da
	# entrada e parede, e parede se contorna -- deixar o alvo armado para
	# `_dig_step` recusa-lo seria escrever um compromisso que nao pode virar obra.
	var entrada := _scent_entry_cell(_scent_cell)
	_dig_scent = entrada if _dig_ok(entrada) else DIG_NONE
	_reaction = "rastro examinado"
	_scent_found = false
	_scent_strength = 0.0
	_scent_cd = 0.0
	return BtStatus.SUCCESS


## Assento de celula de rastro (dossie 14 §3.3.(i)): `_find_scent` devolve o
## CENTRO da celula, entao N lobos sobre o mesmo rastro recebem exatamente o mesmo
## ponto e cinco corpos param no mesmo voxel -- o mesmo mal que `_volume_clear`
## recusa no spawn. Fica com o centro quem tem a menor identidade; os demais se
## espalham em angulo deterministico do proprio rank a uma celula de Eter
## (`AETHER_CELL` = 4 blocos) do centro, ou seja, do lado de la da borda da
## celula. Precedencia por "quem chegou primeiro" pediria posse da celula escrita
## no lobo, e a perna 10 nao deixou estado novo no caminho quente: a identidade e o
## unico sinal mutuo, unico e sem alocacao que a leitura da sessao ja devolve, e o
## rank sai igual para todos porque a leitura e mutua. Sem leitura -- o lobo
## sozinho da fixture e do jogo antes da alcateia -- o centro e o alvo de sempre.
func _scent_seat() -> Vector3:
	var n := 1
	var rank := 0
	for e: Dictionary in _pack:
		if String(e["intent"]) != "investigate":
			continue
		n += 1
		if int(e["identity"]) < identity:
			rank += 1
	if rank == 0:
		return _scent_pos
	var a := TAU * float(rank) / float(n)
	var folga := float(aether.cell)
	return _scent_pos + Vector3(cos(a) * folga, 0.0, sin(a) * folga)


func _remember_scent() -> void:
	var kind := "scent_blood" if _scent_channel == AetherField.Channel.BLOOD else "scent_work"
	mind.remember(_sim_clock.tick, kind, _scent_pos, 0, _scent_strength / (AetherField.MAX_VALUE * 1.35))
	# Inclui a borda difusa: o mesmo cheiro nao deve provocar uma volta por celula.
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var c := _scent_cell + Vector3i(dx, 0, dz)
			if not aether.in_bounds(c):
				continue
			var strength := aether.sample_cell(c, AetherField.Channel.BLOOD) \
					+ aether.sample_cell(c, AetherField.Channel.WORK) * 0.35
			_checked_scents.erase(c)
			if _checked_scents.size() >= SCENT_MEMORY_CAP:
				_checked_scents.erase(_checked_scents.keys()[0])
			_checked_scents[c] = Vector2(strength, _scent_clock + SCENT_MEMORY_SECONDS)


func _leaf_wander(_ctx: Dictionary) -> bool:
	var n: int = _pack.size() + 1
	# Com um lobo so a ronda e exatamente a de antes: o centro e o proprio lar e a
	# fatia e o circulo inteiro. Nada aqui depende de provedor para funcionar.
	_reaction = "patrulhando" if n <= 1 else "rondando setor da matilha"
	_speed = SPEED_WALK
	if _wander_cd > 0.0 and center().distance_squared_to(_move_target) > 2.0:
		return true
	_wander_cd = _rng.randf_range(4.0, 9.0)
	if n <= 1:
		_pick_wander(home, 0.0, TAU)
		return true
	var arc := TAU / float(n)
	var seat := float(_territory_rank()) * arc
	if not _pick_wander(_territory_center(n), seat, arc):
		# Setor inteiro em agua nao e prisao: o lobo volta a sortear o circulo
		# completo em torno do proprio lar, que e a ronda de um lobo so.
		_pick_wander(home, 0.0, TAU)
	return true


## Sorteia ate oito pontos na fatia dada do territorio e grava o primeiro que tem
## terra seca. Devolve falso so quando a agua ganhou as oito tentativas.
func _pick_wander(origin: Vector3, seat: float, arc: float) -> bool:
	for _t in 8:
		var a := seat + _rng.randf() * arc
		var r := _rng.randf_range(5.0, WANDER_RADIUS)
		var p := origin + Vector3(cos(a) * r, 0.0, sin(a) * r)
		p.x = clampf(p.x, 4.0, float(VoxelConfig.world_size_x()) - 4.0)
		p.z = clampf(p.z, 4.0, float(VoxelConfig.world_size_z()) - 4.0)
		if not _dry_ground(p):
			continue
		p.y = float(world.surface_height(int(p.x), int(p.z))) + 0.2
		_move_target = p
		return true
	return false


## Centro compartilhado da ronda (dossie 10 §3.2): o baricentro das posicoes que a
## matilha le, e nao o `home` sorteado um por lobo -- cinco lares espalhados nunca
## foram territorio. A leitura da sessao e mutua, entao todos os membros chegam no
## mesmo numero e cada um particiona o circulo do seu proprio ponto de vista.
func _territory_center(n: int) -> Vector3:
	if n <= 1:
		return home
	var sum := center()
	for e: Dictionary in _pack:
		var pos: Vector3 = e["pos"]
		sum += pos
	return sum / float(n)


## Qual fatia do circulo este lobo patrulha: quantos vizinhos tem identidade menor
## que a dele. `identity % n` daria a mesma fatia a identidades nao consecutivas e
## nao distribui nada; o rank comparado e sempre distinto dentro da matilha e nao
## aloca lista nenhuma (dossie 10 §4).
func _territory_rank() -> int:
	var rank := 0
	for e: Dictionary in _pack:
		if int(e["identity"]) < identity:
			rank += 1
	return rank


## Terra seca neste ponto: sem agua acima do leito na coluna.
func _dry_ground(p: Vector3) -> bool:
	var b := Coords.to_block(p)
	if b.x < 1 or b.z < 1 or b.x >= VoxelConfig.world_size_x() - 1 or b.z >= VoxelConfig.world_size_z() - 1:
		return false
	return not world.is_water_xyz(b.x, world.surface_height(b.x, b.z) + 1, b.z)


## Ponto de margem mais proximo: raio crescente em 8 direcoes, primeira coluna seca.
func _shore_point() -> Vector3:
	var me := body.feet_pos
	for r in [1.6, 2.6, 4.0, 6.0, 8.0]:
		for i in 8:
			var a := TAU * float(i) / 8.0 + 0.3
			var p := me + Vector3(cos(a) * r, 0.0, sin(a) * r)
			if _dry_ground(p):
				var b := Coords.to_block(p)
				p.y = float(world.surface_height(b.x, b.z)) + 0.2
				return p
	return me


## Rumo de travessia com compromisso (dossie 14 §3.2): enquanto o alvo escolhido
## esta de pe e dentro da janela de `SCENT_PERIOD`, reusa -- o anel de
## `_shore_point()` nao roda. Sem saida nenhuma no anel o alvo molhado fica onde
## esta: o nado segue o caminho que ja existe e nao ha fallback que finja ter
## achado terra (mandato 1).
func _demand_shore() -> void:
	if _cross_cd > 0.0 and _cross_intent == intent and _dry_ground(_cross_target):
		_move_target = _cross_target
		return
	var shore := _shore_point()
	if not _dry_ground(shore):
		_cross_cd = 0.0
		return
	_move_target = shore
	_cross_target = shore
	_cross_intent = intent
	_cross_cd = SCENT_PERIOD


## Filtro de validade do alvo (dossie 14 §3.1): a arvore decide PARA ONDE e o chao
## decide se esse para onde existe. Depois do `_tree.tick` e o unico ponto que
## cobre as quatro folhas que escrevem alvo sem perguntar pelo solo (`_leaf_flee`,
## `_leaf_chase`, `_leaf_stalk`, `_leaf_investigate`) sem copiar o teste cinco
## vezes -- e sem brigar com o escorredor, que decide intencao e nao geometria.
## Uma pergunta por lobo por passo de 20 Hz, fora dos 400 us do `SubtreeGuard`.
## Alvo em terra derruba o compromisso: a travessia acabou.
func _resolve_dry_target() -> void:
	if _dry_ground(_move_target):
		_cross_cd = 0.0
		return
	_demand_shore()


func _leaf_bite(_ctx: Dictionary) -> bool:
	if _bite_cd > 0.0:
		return false
	if not _bite_turn():
		# Assento esperando: a folha devolve falso, a arvore cai em `perseguir` e o
		# lobo continua circundando a presa ate ser a sua vez.
		return false
	_bite_cd = BITE_COOLDOWN
	bit_player.emit(self, bite_damage())
	var pp := _player.position3()
	_imprint(pp, AetherField.Channel.BLOOD, 0.18)
	mind.remember(_sim_clock.tick, "hit_land", pp, ACTOR_PLAYER, 0.3)
	mind.reinforce("prey_wounded", 0.22, "perception")
	return true


## Escalonamento da mordida (dossie 10 §3.5): com n participantes do cerco, o
## assento r morde nos ticks `tick % n == r`. A janela de `BITE_COOLDOWN` sao 23
## ticks e o periodo e no maximo n, entao dois assentos nunca chegam ao alcance no
## mesmo tick e a matilha distribui a pressao em vez de morder toda junto. A
## referencia e o `clock.tick` da sessao: `Time.get_ticks_*` daria outro padrao
## conforme a maquina, e o journal nao e reproduzivel com relogio de parede.
func _bite_turn() -> bool:
	var n := _hunt_pack_size()
	if n <= 1:
		return true
	return _sim_clock.tick % n == _hunt_pack_rank()


# ------------------------------------------------------------------ decisao por utilidade

func _build_scorer() -> void:
	_scorer.min_lead = 0.05
	_scorer.min_interval = 0.6

	var flee := _scorer.add_option("flee")
	flee.add("terror no ar", func(_c: Dictionary) -> float: return _fear_level,
			0.0, 1.0, ResponseCurve.Type.SIGMOID, 9.0, 0.42, 1.7, false)
	flee.add("cautela", func(_c: Dictionary) -> float: return mind.temperament("caution"),
			0.0, 1.0, ResponseCurve.Type.LINEAR, 1.0, 0.0, 0.9, false)
	flee.add("ferido", func(_c: Dictionary) -> float: return 1.0 - _hp_ratio,
			0.0, 1.0, ResponseCurve.Type.QUADRATIC, 1.0, 0.0, 1.5, false)
	flee.add("ameaca recente", func(_c: Dictionary) -> float: return _threat,
			0.0, 1.0, ResponseCurve.Type.SATURATING, 3.0, 0.0, 1.2, false)
	flee.add("ainda de pe", func(_c: Dictionary) -> float: return _hp_ratio,
			0.01, 0.02, ResponseCurve.Type.LINEAR, 1.0, 0.0, 0.0, true)

	var hunt := _scorer.add_option("hunt")
	hunt.add("fome", func(_c: Dictionary) -> float: return hunger,
			0.25, 1.0, ResponseCurve.Type.LINEAR, 1.0, 0.0, 1.4, false)
	hunt.add("agressao", func(_c: Dictionary) -> float: return mind.temperament("aggression"),
			0.0, 1.0, ResponseCurve.Type.LINEAR, 1.0, 0.0, 1.0, false)
	hunt.add("alvo a vista", func(_c: Dictionary) -> float: return 1.0 if _los_player else 0.0,
			0.0, 1.0, ResponseCurve.Type.STEP, 1.0, 0.0, 1.5, false)
	# faixa invertida (hi < lo): longe pontua zero, perto pontua 1.
	hunt.add("proximidade percebida", func(_c: Dictionary) -> float: return _hunt_distance(),
			26.0, 0.0, ResponseCurve.Type.LINEAR, 1.0, 0.0, 1.1, false)
	hunt.add("presa percebida", func(c: Dictionary) -> float:
		return 1.0 if (_player.alive and (_los_player or _cond_hunt_memory(c))) else 0.0,
			0.0, 1.0, ResponseCurve.Type.LINEAR, 1.0, 0.0, 0.0, true)
	hunt.add("coragem contra este ator", func(_c: Dictionary) -> float: return _courage,
			0.5, 1.0, ResponseCurve.Type.LINEAR, 1.0, 0.0, 0.0, true)
	# Dossie 11 §3.3: o filhote fica FORA do ramo de caca -- nao morde, nao persegue,
	# nao ocupa assento no cerco. O portao mora aqui e nao na arvore porque `intent`
	# tem tres leitores: a arvore, o assento angular (`_hunt_pack_size`/`_rank`
	# contam vizinhos POR INTENT, dossie 10 §3.5) e o F3/journal. Travar so o
	# `Selector` deixaria o filhote no papel de cacador aos olhos dos irmaos -- o
	# cerco ficaria com um assento a mais, vazio -- e com o numero mentindo no debug.
	# O jovem (0,72 do corpo) ja caa: o portao e da fase filhote, nao da idade.
	hunt.add("filhote nao caa", func(_c: Dictionary) -> float:
			return 0.0 if phase == Phase.CUB else 1.0,
			0.0, 1.0, ResponseCurve.Type.LINEAR, 1.0, 0.0, 0.0, true)

	var prey_hunt := _scorer.add_option("hunt_prey")
	prey_hunt.add("presa alcancavel", func(_c: Dictionary) -> float:
		return 1.0 if _prey_available() else 0.0,
		0.0, 1.0, ResponseCurve.Type.LINEAR, 1.0, 0.0, 0.0, true)
	prey_hunt.add("fome de carne", func(_c: Dictionary) -> float: return hunger,
		0.6, 1.0, ResponseCurve.Type.LINEAR, 1.0, 0.0, 1.8, false)
	prey_hunt.add("seguranca para cacar", func(_c: Dictionary) -> float: return 1.0 - _fear_level,
		0.25, 1.0, ResponseCurve.Type.LINEAR, 1.0, 0.0, 1.3, false)
	prey_hunt.add("sem ameaca imediata", func(_c: Dictionary) -> float: return 1.0 - _threat,
		0.5, 1.0, ResponseCurve.Type.LINEAR, 1.0, 0.0, 0.0, true)

	var sniff := _scorer.add_option("investigate")
	sniff.add("rastro no ar", func(_c: Dictionary) -> float: return _scent_strength,
			0.05, 1.0, ResponseCurve.Type.SATURATING, 2.4, 0.0, 1.6, false)
	sniff.add("curiosidade", func(_c: Dictionary) -> float: return mind.temperament("curiosity"),
			0.0, 1.0, ResponseCurve.Type.LINEAR, 1.0, 0.0, 0.9, false)
	sniff.add("sem pressa", func(_c: Dictionary) -> float: return 1.0 - _fear_level,
			0.0, 1.0, ResponseCurve.Type.LINEAR, 1.0, 0.0, 0.8, false)
	sniff.add("ha rastro", func(_c: Dictionary) -> float: return _scent_strength,
			SCENT_MIN, SCENT_MIN + 0.02, ResponseCurve.Type.LINEAR, 1.0, 0.0, 0.0, true)

	# chao de fundo: patrulha vale pouco de proposito, para perder de qualquer
	# estimulo real sem precisar de pesos negativos.
	var patrol := _scorer.add_option("patrol")
	patrol.add("nada melhor a fazer", func(_c: Dictionary) -> float: return 0.22,
			0.0, 1.0, ResponseCurve.Type.LINEAR, 1.0, 0.0, 1.0, false)


func _think(elapsed: float) -> void:
	intent = _scorer.choose(elapsed, {"wolf": self, "elapsed": elapsed, "pack": _pack,
			"bandit": mind}, intent)
	_top_line = _scorer.top_line()
	# Fase 3 §5.6: a curva de resultado se alimenta da TROCA de tatica — a
	# entrada num papel abre tentativa (com resultado provisorio 0), e a
	# vitoria (`on_kill`) sobe a resposta da tatica que estava de pe. O Mind
	# recusa vitoria sem tentativa aberta: dado solto nao entra na curva.
	if intent != _tatica_anterior:
		mind.bandit_abrir(intent)
		_tatica_anterior = intent


## A leitura da matilha e uma chamada por tick de 20 Hz, nunca por frame: o Array
## devolvido e o buffer da sessao, reescrito no lugar a cada passo, entao ler nao
## aloca nada (dossie 10 §4 -- se fosse cinco arrays novos por tick, nao entraria).
func _read_pack() -> void:
	_pack = pack_provider.call() if pack_provider.is_valid() else NO_PACK


# ------------------------------------------------------------------ tick de simulacao (20 Hz)

func sim_step(elapsed: float, dt: float) -> void:
	if not alive:
		return
	_bite_cd = maxf(_bite_cd - dt, 0.0)
	_wander_cd = maxf(_wander_cd - dt, 0.0)
	_saw_cd = maxf(_saw_cd - dt, 0.0)
	_cross_cd = maxf(_cross_cd - dt, 0.0)
	mate_cd = maxf(mate_cd - dt, 0.0)
	_scent_clock += dt
	_scent_cd = maxf(_scent_cd - dt, 0.0)
	_threat = maxf(_threat - dt * 0.05, 0.0)
	hunger = clampf(hunger + dt * 0.006, 0.0, 1.0)
	# Dossie 11 §3.1 e §4: a idade anda no relogio da sessao, aqui e nao no
	# `elapsed` de parede que chega como parametro -- o mesmo tick que o journal
	# grava e o mesmo que decide a fase, senao o bicho envelheceria conforme o
	# ritmo do frame. Uma comparacao por passo, e o corpo so muda no limiar.
	age_ticks += 1
	_grow()
	mind.decay(dt / 60.0)
	if body.in_water:
		_swim_time += dt
		# preso na agua por tempo demais: a margem mais proxima manda, acima de
		# qualquer outra intencao da arvore (a mordida no jogador pode esperar).
		# O rumo e o compromisso de travessia, e a promessa e cumprida de novo no
		# fim do passo por `_resolve_dry_target()` (dossie 14 §3.1) -- esta
		# atribuicao aqui, sozinha, e sobrescrita por qualquer folha com alvo.
		if _swim_time > SHORE_AFTER:
			_speed = SPEED_WALK * SWIM_SPEED_FACTOR
			_demand_shore()
	else:
		_swim_time = 0.0
	_read_pack()
	_sense()
	_sense_prey(dt)
	_think(elapsed)
	if intent != "investigate":
		_inspect_left = 0.0
	_tree.tick({"wolf": self, "elapsed": elapsed, "tick": _sim_clock.tick, "dt": dt, "pack": _pack})
	_resolve_dry_target()
	_dig_step(dt)


func _sense() -> void:
	var me := center()
	_hp_ratio = hp / max_hp()
	var pp := _player.position3() + Vector3(0.0, 0.9, 0.0)
	_dist_player = me.distance_to(pp)
	# LOS e a unica leitura cara da percepcao: so roda quando pode importar.
	_los_player = _dist_player < 30.0 and _player.alive and world.line_of_sight(me, pp)
	_fear_here = aether.sample(me, AetherField.Channel.FEAR)
	_blood_here = aether.sample(me, AetherField.Channel.BLOOD)
	_work_here = aether.sample(me, AetherField.Channel.WORK)
	trust_toward_player = mind.trust(ACTOR_PLAYER)
	if _scent_cd <= 0.00001:
		_find_scent()
	# Contagio (dossie 10 §3.6): a fuga e a confianca de quem esta perto sao leitura,
	# nao corpo -- o vizinho nao escreve em mim, eu somo o que a sessao devolve. Sem
	# provedor a lista e vazia e o numero e literalmente o de antes.
	_pack_panic = 0
	_pack_trust = 0.0
	for e: Dictionary in _pack:
		if String(e["intent"]) == "flee":
			_pack_panic += 1
		var t: float = float(e["trust"])
		if t >= PACK_TRUST_GATE:
			_pack_trust = maxf(_pack_trust, t)
	_fear_level = clampf(_fear_here * 0.85 + _threat * 0.9 + _blood_here * 0.35
			+ float(_pack_panic) * PACK_PANIC_FEAR, 0.0, 1.5)
	# Memoria vira comportamento: quem ja apanhou deste ator evita ca-lo enquanto estiver
	# ferido. A porta de coragem da opcao "hunt" e exatamente este numero.
	var fears_actor: bool = mind.believes("danger_from_actor_%d" % ACTOR_PLAYER)
	_courage = 0.0 if (fears_actor and _hp_ratio < 0.62) else 1.0
	_courage = clampf(_courage - _pack_trust * PACK_TRUST_DAMP, 0.0, 1.0)
	if not _los_player:
		mind.reinforce("player_visible_recent", -0.02, "perception")
		mind.reinforce("prey_wounded", -0.01, "perception")
	elif _saw_cd <= 0.0:
		_saw_cd = 2.0
		mind.remember(_sim_clock.tick, "saw_player", pp, ACTOR_PLAYER, 0.4)
		mind.reinforce("player_visible_recent", 0.12, "perception")


## Varre o quadrado de SCENT_RADIUS na camada do lobo atras do rastro mais forte e, se ela
## nao devolve nada utilizavel, repete o quadrado nas SCENT_Y_RADIUS camadas acima e abaixo.
## BLOOD e WORK sao lidos em toda camada varrida; FEAR so na do lobo, porque o empurrao da
## fuga e horizontal e a suite ja o mede ali.
func _find_scent() -> void:
	_scent_cd = SCENT_PERIOD
	for c: Vector3i in _checked_scents.keys():
		if _checked_scents[c].y <= _scent_clock:
			_checked_scents.erase(c)
	var c0 := aether.cell_of_world(center())
	var best := 0.0
	var best_cell := c0
	var channel: int = AetherField.Channel.WORK
	_fear_away = Vector3.ZERO
	# Camada propria primeiro, vizinhas depois: com rastro no nivel do lobo o nariz nao desce
	# nem sobe, e cada camada vizinha custa 49 leituras a mais num scan que roda 4x por segundo.
	for k in (2 * SCENT_Y_RADIUS + 1):
		var dy: int = 0 if k == 0 else (-1 if k % 2 == 1 else k / 2)
		if dy != 0 and best > SCENT_MIN:
			continue
		for dz in range(-SCENT_RADIUS, SCENT_RADIUS + 1):
			for dx in range(-SCENT_RADIUS, SCENT_RADIUS + 1):
				var c := Vector3i(c0.x + dx, c0.y + dy, c0.z + dz)
				var blood := aether.sample_cell(c, AetherField.Channel.BLOOD)
				var work := aether.sample_cell(c, AetherField.Channel.WORK) * 0.35
				var v := blood + work
				if dy == 0:
					var fear := aether.sample_cell(c, AetherField.Channel.FEAR)
					var offset := Vector3(dx, 0.0, dz)
					if offset.length_squared() > 0.0:
						_fear_away -= offset * maxf(fear - _fear_here, 0.0) / offset.length_squared()
				if _checked_scents.has(c) and v < _checked_scents[c].x + SCENT_RENEWAL:
					continue
				if v > best:
					best = v
					best_cell = c
					channel = AetherField.Channel.BLOOD if blood > work else AetherField.Channel.WORK
	if best_cell != _scent_cell or best <= SCENT_MIN:
		_inspect_left = 0.0
	_scent_cell = best_cell
	_scent_channel = channel
	_scent_strength = best
	_scent_found = best > SCENT_MIN
	var cell_pos := aether.cell_center(best_cell)
	_scent_pos = Vector3(cell_pos.x, _scent_ground_y(best_cell), cell_pos.z)


## O primeiro solido descendo pela coluna do centro da celula de Eter, na janela de
## `2 * AETHER_CELL` passos. Um so caminho para as duas leituras que a coluna tem
## agora -- o chao do nariz (abaixo) e a entrada de rastro (dossie 12 §3.2 (b),
## acima) -- porque o §3.2 diz que o alvo do ramo (b) e "a celula do solido, lida
## pela MESMA coluna que `_scent_ground_y` percorre": com duas varreduras proprias
## os dois lados podiam discordar e o buraco aberto nao seria o bloco que o nariz
## leu. Sem solido na janela, `DIG_NONE`.
func _scent_column_solid(c: Vector3i) -> Vector3i:
	var cell_pos := aether.cell_center(c)
	var bx := int(cell_pos.x)
	var bz := int(cell_pos.z)
	var top := c.y * aether.cell + aether.cell - 1
	for y: int in range(top, top - 2 * aether.cell, -1):
		if world.is_solid_xyz(bx, y, bz):
			return Vector3i(bx, y, bz)
	return DIG_NONE


## Chao do rastro: a primeira superficie solida descendo do topo da camada encontrada.
## surface_height() nao serve aqui porque devolve o topo da coluna inteira — para um
## rastro dentro de caverna isso e o teto, e o episodio lembrado diria que o sangue
## estava na superficie. Sem solido na janela, fica no topo da propria camada.
func _scent_ground_y(c: Vector3i) -> float:
	var solido := _scent_column_solid(c)
	if solido == DIG_NONE:
		return float(c.y * aether.cell + aether.cell - 1)
	return float(solido.y) + 0.6


## A entrada de rastro tapada (dossie 12 §3.2 (b)): o solido que a coluna devolve
## so e entrada quando esta NA CAMADA DO PROPRIO CORPO -- a mesma grandeza que
## `_dig_cell` usa para escolher a celula do empurrao (`feet + dims.y * 0,5`,
## piso), lida aqui porque o §3.4 A nao permite uma segunda regua geometrica. As
## duas palavras que essa igualdade recusa sao os dois preditos falsos do ramo: um
## solido ABAIXO da camada e o chao do vale, e remove-lo seria abrir o relevo sob o
## nariz; um solido ACIMA e o teto de outra camada, e a pata abriria um buraco a
## quatro metros acima de um corpo que nem encosta nele. Com a igualdade o item
## tambem se termina sozinho: aberta a boca da camada, a coluna passa a devolver o
## chao de baixo, a leitura nao casa, e nada re-arma -- sem contador de furos por
## inspecao nem cadencia nova.
## `DIG_NONE` quando a coluna nao tem solido na janela ou quando o corpo nao esta na
## camada do achado; a lista de material fica com quem cave, nao com o nariz.
func _scent_entry_cell(c: Vector3i) -> Vector3i:
	var solido := _scent_column_solid(c)
	if solido == DIG_NONE:
		return DIG_NONE
	if solido.y != floori(body.feet_pos.y + dims.y * 0.5):
		return DIG_NONE
	return solido


# ------------------------------------------------------------------ escavacao (dossie 12)


## Celula escavavel: material da lista E construcao de ninguem (dossie 12 §3.2).
## A segunda metade e o que fecha o furo #22 por construcao: `main._benches` so e
## alimentada pelos sinais do `Player` (main.gd:927-930) e nunca por um bicho,
## entao uma pata que removesse uma bancada deixaria a lista de crafting
## apontando para o ar ate o proximo load. `world.edits` e justamente o registro
## de quem escreveu -- relevo gerado nao esta nele, entao e escavavel; o que foi
## posto por alguem nao esta na lista de ninguem por acidente. Os dois bracos de
## `cavar_nao_toca_construcao_alheia` mudam SO este campo, com o mesmo DIRT.
func _dig_ok(p: Vector3i) -> bool:
	return DIG_MATERIALS.has(world.get_block(p)) and not world.edits.has(p)


## A celula da frente que o corpo esta tocando, no MESMO alcance do degrau
## (`VoxelBody.step_reach`, voxel_body.gd:162) e na MESMA direcao do passo (`want`,
## o vetor do pe ao alvo, reescrito em `_physics_process`): o §3.2 pede que quem
## pula e quem cava respondam a um unico predicado de geometria, nao a dois
## parecidos que divergem quando o corpo muda de tamanho.
##
## Devolve a primeira celula valida da FAIXA de corpo naquele ponto, e nao o voxel
## de um ponto so, por um motivo lido no envelope: `DIMS.z = 1,35` (linha 96) faz
## o corpo adulto atravessar duas celulas de z a qualquer hora, entao um alvo
## unico trocaria de celula a cada deriva do pe -- e nunca abriria um entupimento
## de duas celulas, porque o corpo seguiria batendo na vizinha. A faixa e
## deterministica (nenhum `randf`, portanto nenhum dreno novo no riacho que
## tests/simulation_rng_test.gd mede) e o lobo consome a faixa em ordem: cavada
## a primeira, a segunda passa a ser a primeira no passo seguinte.
##
## `prefer` e a unica parte que nao e geometria: se a celula ja comprometida
## ainda esta na faixa e ainda e escavavel, ela continua sendo o alvo. Sem isso o
## desvio do desemperto (`_detour`, lido em `_physics_process`) jogaria o corpo de
## um lado para o outro e a primeira celula da faixa trocaria a cada vaivem,
## zerando a obra para sempre -- o corpo encostaria num muro de neve e nunca o
## atravessaria.
func _dig_cell(prefer: Vector3i = DIG_NONE) -> Vector3i:
	var want := _move_target - body.feet_pos
	want.y = 0.0
	if want.length_squared() < 1e-8:
		return DIG_NONE
	var p := body.feet_pos + want.normalized() * body.step_reach() \
			+ Vector3(0.0, dims.y * 0.5, 0.0)
	var y: int = floori(p.y)
	var x0: int = floori(p.x - dims.x * 0.5)
	var x1: int = floori(p.x + dims.x * 0.5)
	var z0: int = floori(p.z - dims.z * 0.5)
	var z1: int = floori(p.z + dims.z * 0.5)
	var first := DIG_NONE
	for dz in range(z0, z1 + 1):
		for dx in range(x0, x1 + 1):
			var c := Vector3i(dx, y, dz)
			if not _dig_ok(c):
				continue
			if c == prefer:
				return c
			if first == DIG_NONE:
				first = c
	return first


## Compromete a celula do empurrao (dossie 12 §3.2 (a)), chamada pelo ramo novo do
## desemperto. Trocar de alvo zera a obra: o acumulo de um talude abandonado nao
## pode financiar a proxima boca.
func _dig_arm() -> void:
	var c := _dig_cell(_dig_pos)
	if c != _dig_pos:
		_dig_pos = c
		_dig_steps = 0
		_dig_accum = 0.0


## Fim de obra (ou de compromisso): os dois alvos e o acumulo voltam ao nada juntos.
## Limpar tambem `_dig_scent` e o que decide que uma boca concluida nao financia a
## proxima. Nao ha buraco aqui: o nariz re-arma no fim de cada inspecao, e a
## inspecao so recomeca quando a leitura da celula passa a renovacao do cache
## (`SCENT_RENEWAL`) -- na cena da checagem 6 e o WORK da propria boca que reabre o
## farejo depois de 13 passos de patrulha (§3.2 (b)).
func _dig_reset() -> void:
	_dig_pos = DIG_NONE
	_dig_scent = DIG_NONE
	_dig_steps = 0
	_dig_accum = 0.0


## A obra em si, no tick de 20 Hz e nao no frame de 60 Hz (dossie 12 §3.1):
## `DIG_STEPS_BEFORE` passos de empurrao e depois `dt` acumulado contra a dureza
## do material -- a mesma grandeza que o jogador acumula contra `target_hardness`
## (player.gd:663), entao depois da janela cada boca pede 5 passos de acumulo na
## neve e 7 na terra, sem uma linha de permissao nova. Roda no FIM do `sim_step`,
## depois de `_resolve_dry_target()` e FORA dos 400 us do `SubtreeGuard`: escrever
## no mundo dentro do orcamento da arvore mudaria o numero que `tree_stats()`
## publica para a BT, e o orcamento e da arvore, nao do corpo.
func _dig_step(dt: float) -> void:
	if _dig_pos == DIG_NONE:
		# O ramo (b) (dossie 12 §3.2): o alvo veio do nariz, nao do empurrao, e por
		# isso ele nao pode ser re-derivado pela faixa do corpo -- quem chega
		# farejando PARA na frente da entrada (`_leaf_investigate` zera o `want` no
		# ramo da chegada), entao `_dig_cell` devolve DIG_NONE e a geometria do ramo
		# (a) descartaria o compromisso no proprio passo em que ele nasce. Entra
		# quando a pata do empurrao esta parada, e a janela dos 8 passos e a mesma:
		# um so acumulador, nenhuma constante nova, nenhuma string nova de `intent`
		# (o journal hashia `intent`, nao a reacao). Na neve sao 13 passos, 0,65 s
		# ate o buraco, e medido que nos 13 passos o corpo ja voltou a patrulhar e
		# empurra a propria tapa: os dois ramos querem este buraco, e o que e do
		# nariz e a entrega no tick da inspecao, nao o caminho ate ele.
		if _dig_scent == DIG_NONE:
			return
		if not _dig_ok(_dig_scent):
			_dig_scent = DIG_NONE
			return
		_dig_pos = _dig_scent
		_dig_steps = 0
		_dig_accum = 0.0
		return
	# A obra vale enquanto o alvo vale. Para o alvo do nariz a validade e a unica
	# clausula que ele tem: material na lista e nao construicao de alguem. Para o do
	# empurrao e a geometria, e a re-derivacao ja traz a clausula dentro de si
	# (`_dig_cell` so devolve celula que passa em `_dig_ok`). Quando os dois ramos
	# olham a MESMA celula vale a regra do nariz, mais fraca -- e e o caso em que o
	# corpo encostou na entrada que veio farejando, ou seja, os dois querem o mesmo
	# buraco.
	if _dig_pos == _dig_scent:
		if not _dig_ok(_dig_pos):
			_dig_reset()
			return
	elif _dig_cell(_dig_pos) != _dig_pos:
		_dig_arm()
		return
	_dig_steps += 1
	if _dig_steps <= DIG_STEPS_BEFORE:
		return
	_dig_accum += dt
	if _dig_accum < BlockDefs.hardness(world.get_block(_dig_pos)):
		return
	# `record = true` (dossie 12 §3.3): o buraco tem de aparecer em `world.edits`
	# e no readback do save, senao a clausula do §1 -- "o mundo tem de registrar
	# isso" -- nao seria observada por nada.
	world.set_block(_dig_pos, BlockDefs.Block.AIR, true)
	# O centro do voxel, o mesmo offset do `acted.emit` do jogador
	# (player.gd:690) para que as duas origens caiam na MESMA celula de Eter: com
	# um canto qualquer, a diferenca de leitura entre os dois bracos seria do
	# arredondamento do `cell_of_world`, nao da fonte (dossie 12 §3.5).
	_imprint(Vector3(_dig_pos) + Vector3(0.5, 0.5, 0.5), AetherField.Channel.WORK, DIG_WORK)
	_dig_reset()


# ------------------------------------------------------------------ locomocao (60 Hz)

func _physics_process(delta: float) -> void:
	if not alive:
		_corpse_timer -= delta
		if _visual:
			_visual.animate(0.0, delta, false)
			if _corpse_timer <= 0.0:
				_visual.visible = false
		return
	body.apply_gravity(delta, SWIM_BUOYANCY if body.in_water else 1.0)
	if body.in_water:
		# boia: a cabeca empurra pra cima quando mergulha e o afundar e limitado
		var head := Coords.to_block(body.feet_pos + Vector3(0.0, dims.y - 0.15, 0.0))
		if world.is_water_xyz(head.x, head.y, head.z):
			body.velocity.y = lerpf(body.velocity.y, SWIM_RISE, clampf(delta * 12.0, 0.0, 1.0))
		body.velocity.y = maxf(body.velocity.y, SWIM_SINK_MAX)
	var want := _move_target - body.feet_pos
	want.y = 0.0
	if _stagger > 0.0:
		# atordoado pelo golpe: sem steering, a empurrada do knockback carrega o corpo
		_stagger -= delta
		body.velocity.x = lerpf(body.velocity.x, 0.0, clampf(delta * 2.5, 0.0, 1.0))
		body.velocity.z = lerpf(body.velocity.z, 0.0, clampf(delta * 2.5, 0.0, 1.0))
	elif want.length_squared() > 0.04:
		var dir := want.normalized()
		if _unstick > 0.0:
			dir = dir.rotated(Vector3.UP, _detour)
			_unstick -= delta
		var swim_speed := _speed * (SWIM_SPEED_FACTOR if body.in_water else 1.0)
		var target_v := dir * swim_speed
		body.velocity.x = lerpf(body.velocity.x, target_v.x, clampf(delta * 9.0, 0.0, 1.0))
		body.velocity.z = lerpf(body.velocity.z, target_v.z, clampf(delta * 9.0, 0.0, 1.0))
		_heading = atan2(-body.velocity.x, -body.velocity.z)
	else:
		body.velocity.x = 0.0
		body.velocity.z = 0.0
	body.move_and_collide(delta)
	if body.blocked_horizontal and _unstick <= 0.0:
		_unstick = _rng.randf_range(0.35, 0.8)
		_detour = (1.0 if _rng.randf() < 0.5 else -1.0) * _rng.randf_range(0.7, 1.3)
		# Os dois sorteios acima continuam incondicionais: a regra nova decide apenas se a
		# velocidade vertical e escrita, e mover um randf() para dentro de um if trocaria o
		# riacho que tests/simulation_rng_test.gd mede.
		var degrau := body.can_step_over(want)
		if body.on_ground and degrau:
			body.velocity.y = STEP_JUMP
		elif not degrau:
			# Terceiro ramo do desemperto (dossie 12 §3.2 (a)): o mesmo bloqueio que
			# nao da para subir e o que pede uma pata. Uma pergunta de geometria so,
			# lida em `degrau` -- o cava nao re-pergunta o alcance por conta propria
			# (voxel_body.gd:162), entao filhote e adulto passam a subir e escavar na
			# mesma distancia, e um `reach` copiado nao envelhece sozinho.
			_dig_arm()
	if body.feet_pos.y < -6.0:
		body.feet_pos = home
		body.velocity = Vector3.ZERO
	_animate(delta)
	global_position = body.feet_pos


func _animate(delta: float) -> void:
	_visual.rotation.y = _heading
	var speed := Vector3(body.velocity.x, 0.0, body.velocity.z).length()
	var action := "eat" if intent == "hunt_prey" and is_instance_valid(_prey) \
		and not _prey.alive and speed < 0.15 else ""
	if body.in_water:
		_swim_phase += delta * 6.5
		_visual.position.y = sin(_swim_phase * 0.5) * 0.05
		speed = maxf(speed, 1.0)
		action = ""
	else:
		_visual.position.y = 0.0
	_visual.animate(speed, delta, alive, action)


# ------------------------------------------------------------------ combate & memoria

func take_damage(amount: float, from_actor: int, hit_from: Vector3) -> void:
	if not alive:
		return
	last_attacker = from_actor
	hp = maxf(hp - amount, 0.0)
	_threat = 1.0
	_stagger = STAGGER_TIME
	var me := center()
	var push := me - hit_from
	push.y = 0.0
	if push.length_squared() > 0.0001:
		body.velocity += push.normalized() * KNOCKBACK_SPEED
		body.velocity.y = maxf(body.velocity.y, KNOCKBACK_LIFT)
	_imprint(me, AetherField.Channel.BLOOD, amount * 0.05)
	_imprint(me, AetherField.Channel.FEAR, amount * 0.035)
	mind.remember(_sim_clock.tick, "hurt", hit_from, from_actor, amount / max_hp())
	mind.adjust_trust(from_actor, -0.35)
	mind.reinforce("danger_from_actor_%d" % from_actor, 0.3, "perception")
	if hp > 0.0:
		wounded.emit(self, amount)
		acted.emit("blood", me)
	else:
		die()


func die() -> void:
	if not alive:
		return
	alive = false
	intent = "morto"
	_speed = 0.0
	var me := center()
	_imprint(me, AetherField.Channel.BLOOD, 1.1)
	_imprint(me, AetherField.Channel.FEAR, 0.55)
	_corpse_timer = CORPSE_SECONDS
	died.emit(self, me)
	acted.emit("kill", me)


func on_kill(p_actor: int) -> void:
	kills += 1
	feed(_player.position3())
	mind.remember(_sim_clock.tick, "win", _player.position3(), p_actor, 0.6)
	# Fase 3 §5.6: a vitoria entra na curva da tatica que a produziu — o intent
	# de pe quando o alvo caiu. `mind.remember` registra o episodio; a curva e
	# a outra ponta da mesma palavra "win", agora com dono.
	mind.bandit_vitoria(intent)


func feed(p_pos: Vector3) -> void:
	hunger = maxf(hunger - 0.45, 0.0)
	mind.remember(_sim_clock.tick, "fed", p_pos, 0, 0.3)


## O dono da sessao so libera o corpo depois que ele sai de cena.
func finished() -> bool:
	return not alive and _corpse_timer <= 0.0


## F3 do lobo. A fase e a idade entram no primeiro grupo porque sao as unicas
## colunas que dizem de que bicho se esta falando -- um filhote de 18,9 hp com o
## `hp` do adulto ao lado pareceria um adulto gravemente ferido, e o dossie 11 §6
## nao deixa rotular o censo de "lobos vivos" sem isso.
func debug_line() -> String:
	var fmt := "lobo%d %-9s %-12s hp %3.0f/%3.0f  %s\n     idade %d passos (escala %.2f) | "\
			+ "medo %.2f  sangue %.2f  trabalho %.2f  "\
			+ "mem %d  crencas %d  %s\n     %s | %s %.2f em %s | checadas %d"
	return fmt % [identity, phase_name(), intent, hp, max_hp(), _top_line, age_ticks,
			PHASE_SCALE[phase], _fear_level, _blood_here, _work_here,
			mind.episodic.size(), mind.beliefs.size(), tree_stats(), _reaction,
			AetherField.CHANNEL_NAMES[_scent_channel], _scent_strength, _scent_cell, _checked_scents.size()]


func tree_stats() -> String:
	return "bt %d us (estouros %d)" % [_guard.last_us, _guard.trips]


func state_dict() -> Dictionary:
	return {
		"identity": identity, "home": [home.x, home.y, home.z],
		"feet": [body.feet_pos.x, body.feet_pos.y, body.feet_pos.z],
		"hp": hp, "alive": alive, "hunger": hunger, "kills": kills,
		# Dossie 11 §3.5: fase, idade e cooldown sao estado do animal, entao vao
		# para o disco com ele. Nada disso toca a projeção do journal:
		# `TickJournal.state_hash` monta os lobos a partir de `identity`,
		# `mind.identity`, `mind.kind`, `intent` e `mind.beliefs`
		# (tick_journal.gd:16-44) e nao le `state_dict()`. `FORMAT_VERSION`
		# continua 1 -- a igualdade de hash e a checagem 7 do gate
		# (`_test_journal_hash_inalterado_sem_escolha`), nao um numero desta linha.
		"phase": phase, "age_ticks": age_ticks, "mate_cd": mate_cd, "den": den, "mind": mind.to_dict(),
	}


func load_state(d: Dictionary) -> void:
	_prey = null
	_prey_scan = 0.0
	_meal_cd = 0.0
	last_attacker = -1
	home = Vector3(float(d["home"][0]), float(d["home"][1]), float(d["home"][2]))
	# O load move o `home` sem reconstruir o visual: sem re-derivar o bioma aqui,
	# o lobo voltaria com a cor do ponto sorteado nesta sessao e nao do seu lar.
	home_biome = world.gen.biome_at(int(home.x), int(home.z))
	if _fur:
		_fur.albedo_color = FUR_COLORS[home_biome]
	body.feet_pos = Vector3(float(d["feet"][0]), float(d["feet"][1]), float(d["feet"][2]))
	body.velocity = Vector3.ZERO
	# Dossie 11 §3.5: chaves aditivas com default explícito. Um save anterior ao
	# lote nao tem fase nem idade, e o animal que ele gravou existiu adulto; a
	# recusa por `gen_version` nao cobre isso de proposito, porque o terreno nao
	# mudou -- mudou a entidade. A ordem e idade, fase, hp: `set_phase` re-escala
	# a vida pela proporcao, entao o `hp` do disco tem de ser lido contra o teto
	# ja novo, e nao contra o corpo sorteado desta sessao.
	age_ticks = int(d.get("age_ticks", JUVENILE_STEPS))
	set_phase(phase_of_save(int(d.get("phase", Phase.ADULT))))
	hp = float(d.get("hp", max_hp()))
	alive = bool(d.get("alive", true))
	hunger = float(d.get("hunger", 0.35))
	kills = int(d.get("kills", 0))
	# Default 0,0 = pronto: um save anterior ao lote gravou um animal que nunca
	# namorou, e "sem chave" nao pode significar "casado ha 300 s".
	mate_cd = float(d.get("mate_cd", 0.0))
	# Dossie 16 §5.9, mesma regua aditiva: o disco anterior a perna nao tem toca, e
	# o animal que ele gravou tambem nao tinha nenhuma. `-1` e "sem toca" e nao um
	# indice adivinhado -- fundar um lar para um bicho que o disco nao mostrou seria
	# inventar lugar, e um indice fora do range faria o proximo `pack_of` ler a toca
	# de outro.
	den = int(d.get("den", -1))
	mind.from_dict(d.get("mind", {}))
	_move_target = home
	_checked_scents.clear()
	# Dossie 12 §3.1: a cova comecada antes do save recomeca depois dele, e o que
	# sobrevive e o mundo (a chave AIR em `world.edits`), nao a intencao de quem a
	# abriu. O `_dig_reset` e o mesmo fim-de-obra da pata, nao uma limpeza avulsa,
	# para que os quatro campos nao possam nunca divergir um do outro -- sem esta
	# linha o `dt` de uma vida anterior voltaria contando como se o bicho tivesse
	# cavado com o jogo fechado, e o bloco-alvo seria o de um mundo que ja nao e
	# este (a chave pode ter sumido no load).
	_dig_reset()
	# A leitura da matilha e do passo: depois do load o mundo em volta mudou, entao
	# ela volta a vazia ate o proximo rebuild da sessao.
	_pack = NO_PACK
	_scent_cd = 0.0
	_scent_clock = 0.0
	_scent_found = false
	_scent_strength = 0.0
	_inspect_left = 0.0
	_fear_away = Vector3.ZERO
	_searched_sighting_tick = -1
	_reaction = "patrulhando"
	_swim_time = 0.0
	_swim_phase = 0.0
	_stagger = 0.0
	# O compromisso de travessia e geometria do passo, e nao historia: depois do load
	# o mundo em volta mudou, entao ele so pode valer de novo se for re-escolhido.
	_cross_cd = 0.0
	_cross_intent = ""
	if _visual:
		_visual.visible = true
		_visual.position.y = 0.0
		_visual.animate(0.0, 0.0, true)
	if not alive:
		intent = "morto"
		_speed = 0.0
		_corpse_timer = CORPSE_SECONDS
		if _visual:
			_visual.animate(0.0, CORPSE_SECONDS, false)


func _build_visual() -> void:
	_visual = AnimalVisual.new()
	_visual.name = "Visual"
	add_child(_visual)
	_visual.setup("wolf", DIMS)
	_fur = _visual.fur_material
	_fur.albedo_color = FUR_COLORS[home_biome]
