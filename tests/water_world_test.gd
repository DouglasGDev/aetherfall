extends SceneTree
## Gate da água: leito e escoamento da perna 26 mais o campo por coluna da correção 29.
##
## O runner nasce VERMELHO contra a árvore que não tem as peças, e é assim que ele prova que as
## trinta e seis checagens têm dente: cada uma procura a peça pelo nome (`has_method`, o mapa de
## constantes do script, `ResourceLoader.exists`) e imprime a assinatura da ausência na própria
## linha FALHA. Nenhum `call` solto em função inexistente: medido na perna 17 que um `call` num
## nome ausente imprime `SCRIPT ERROR` e ABORTA o passo em curso — e checagem perdida em
## silêncio é o mandato 1, não um teste que falhou.
##
## Runner próprio, e não mais dezoito linhas em `tests/aether_reactions_test.gd`: as pernas 24 e
## 22 Fase 4 escreveram aquele arquivo em paralelo (item 6 de "Branches"), e o censo dele se moveu
## `367 → 366 → 367` num único dia. É o motivo que o §5.1 da página registra, não preferência.
##
## Duas coisas herdadas do precedente da perna 17 (`tests/block_physics_test.gd`) de propósito:
## (a) `_run` não quebra no primeiro vermelho — as vinte e oito linhas substantivas precisam aparecer
## na corrida vermelha, uma por checagem — e (b) cada teste emite exatamente UMA `_check` em todo
## caminho possível, para o censo (`EXPECTED_CHECKS`) valer igual no vermelho e no verde.
##
## O andaime é cavado com `record = false` nas checagens 5, 6 e 7: elas medem propagação, e
## carimbo de construção alheia não pode entrar na conta. A checagem 8 é a exceção escrita, não
## omissão: ela existe justamente para responder o que o disco vê, então a cava dela é gravada
## como a lavra do jogador é gravada. Os cenários do campo também são selados e escritos com
## `record = false`: o grid é projeção, não edit record de uma física que ainda não terminou.

const Main = preload("res://src/main.gd")
const MAIN_SCENE: PackedScene = preload("res://src/main.tscn")

const WORLD_PATH: String = "res://src/world/voxel_world.gd"
const GEN_PATH: String = "res://src/world/world_gen.gd"
const SIM_PATH: String = "res://src/world/water_sim.gd"
## O arrasto do corpo mora no integrador do jogador, e a régua lê a constante **por nome** do mapa
## de constantes do script: re-digitar `1,6` aqui seria a checagem passar contra um número seu.
const PLAYER_PATH: String = "res://src/entities/player.gd"
## O corpo de partículas e do campo de aeração mora no nó de render, não no solver: a checagem que
## cobra o `aeration` ligado precisa do caminho **por nome** para distinguir "a peça não existe"
## de "a peça existe e não foi ligada", que é a diferença entre furo e erro de leitura desta folha.
const FX_PATH: String = "res://src/rendering/water_fx.gd"

## O contrato de nomes que este gate exige. A página grava a mesma lista no §5.1.1: quem
## implementar com outro nome recebe o vermelho por nome, não um `call` que aborta o passo.
const GEN_METHODS: Array[String] = [
	"river_columns", "thalweg_columns", "is_river", "thalweg_at", "downstream_of", "flow_at"]
## As seis bocas de aeração entram junto com o evento de queda: a checagem 26 do §5.1 confere o
## campo pelo `aer_bytes()` cru e não só pelo `aer_at()` do ponto, então o contrato precisa das duas
## pontas — o valor por coluna e o mapa inteiro que supostamente contém só as colunas vivas.
const SIM_METHODS: Array[String] = [
	"setup", "step", "stats", "nivel_subs", "rem_at", "alvo_de",
	"aer_at", "aer_size", "aer_version", "aer_bytes", "aer_max_live", "aer_live"]
const SIM_CONSTS: Array[String] = [
	"FLOW_PER_TICK", "FLOW_QUEUED", "MAX_COLS_PER_TICK", "MIN_DROP_SUB", "SUB", "LEVEL_SUBS",
	"QUEDA_LIVRE", "CASCATA", "AER_CEIL", "AER_FALL", "AER_LEDGE", "AER_DECAY"]
const FIELD_METHODS: Array[String] = [
	"water_rebuild", "water_lvlq", "water_level_at", "water_cells_at",
	"water_cell_vel", "water_corner_vel"]
const FIELD_CONSTS: Array[String] = ["QUARTERS_PER_BLOCK", "WATER_TOP_DROP"]
const FIELD_STATS: Array[String] = [
	"rebuild_us", "cols_read", "touches", "cell_writes", "ready", "wet_cols", "volume_q"]
## A chave do escoamento no `diagnostics()` — sem ela o teto da fila é adjetivo (§3.5, §3.6).
const DIAG_KEY: String = "water_flow"

const TESTS: Array[StringName] = [
	&"_test_setup",
	&"_test_rio_e_canal_continuo",
	&"_test_leito_nunca_sobe",
	&"_test_rio_nao_e_cuba",
	&"_test_cor_tem_portador",
	&"_test_agua_entra_na_cava",
	&"_test_agua_nao_sobe",
	&"_test_escoamento_paga_o_orcamento",
	&"_test_quiesce_esgota_a_agua",
	&"_test_nivelamento_no_tanque",
	&"_test_controle_de_renorma",
	&"_test_vaso_comunicante",
	&"_test_nivel_tem_portador",
	&"_test_superficie_move_vertice",
	&"_test_correnteze_medida",
	&"_test_orcamento_do_nivelamento",
	&"_test_fonte_e_sorvedouro",
	&"_test_campo_e_projecao",
	&"_test_boca_do_rio_mais_larga",
	&"_test_lamina_sem_parede_interna",
	&"_test_canto_com_partilha",
	&"_test_normal_segue_o_declive",
	&"_test_perfil_do_canal",
	&"_test_puxe_da_correnteza",
	&"_test_queda_do_rio_mexe_o_fx",
	&"_test_cascata_publica_o_evento",
	&"_test_aer_max_sem_fantasma",
	&"_test_aeration_chega_ao_material",
	&"_test_aer_nao_reenvia_sem_versao",
]
# 5 abertura + 28 checagens do gate + 3 fechamento. Toda checagem nova move este número.
const EXPECTED_CHECKS: int = 36

const WATER: int = BlockDefs.Block.WATER
const AIR: int = BlockDefs.Block.AIR
## A pedra do pilar que divide o vaso em dois vasos. Entra por nome do enum e não por número: o
## id do meio da tabela é justamente o que a perna 18 vem mexendo, e um literal aqui envelheceria
## mudo — o pilar deixaria de ser pedra e a checagem 12 continuaria verde porque só contava célula.
const STONE: int = BlockDefs.Block.STONE

## Passos do dreno no harness. 900 × 0,05 s = 45 s de relógio simulado para uma cava de duas
## células: folga de sobra contra o `FLOW_PER_TICK`, e é o número que impede a checagem 5 de
## passar por "a fila esvaziou no passo 1 porque nada foi enqueueado".
const MAX_DRAIN_STEPS: int = 900
## Profundidade da cava aberta na barranca — duas células, o mínimo que distingue "molhou a
## borda" de "encheu o buraco".
const CAVA_DEPTH: int = 2
## Lâmina mínima da coluna-fonte, em **células** de `WATER` contíguas: três. É a cláusula de
## conservação do §3.5 lida como critério, não como adjetivo — a fonte cede uma célula para a
## cava e precisa continuar molhada, senão a checagem 5 não distingue "a água entrou na cava" de
## "a fonte secou", e o `MIN_DROP_SUB` do solver (a banda morta, em sub-quartos de ~3 cm, abaixo da
## qual um par não troca nada) deixa de ter testemunha.
const CAVA_LAMINA_MIN: int = 3
## A janela de travada do §5.2 da página: nenhum teto composto de malharia pode ser publicado
## acima dela, senão o corte apenas trocou de vítima (furo #41).
const HITCH_WINDOW_MS: float = 33.30
## Passo do braço flutuante do puxe: 20 × `SimClock.STEP` = 1,0 s de relógio simulado. É o tempo em
## que o corpo afunda **2,05 m** (`0,34·g` com teto de 2,4 m/s: 0,29 s para atingir o teto e o resto
## a velocidade de corte), e é o bastante para o arrasto ter o que mostrar — 1/1,6 = 0,63 s de e-fold,
## então em um segundo o corpo já percorreu quase metade do transporte puro.
const PUXE_STEPS: int = 20
## Lâmina mínima da coluna escolhida, em células: quatro, porque a suspensão do braço A é
## `lam − 1` e o corpo afunda 2,05 m no primeiro segundo — com três ele tocaria o leito antes do
## passo 20 e o braço A viraria o B. A sonda `.tools/_puxe_probe.gd`, corrida nesta árvore, mede o
## talvegue com lâmina em {1: 34, 2: 7, 3: 26, 4: 7, 5: 175} sobre 249 colunas: 182 satisfeitas.
const PUXE_LAMINA_MIN: int = 4
## Piso do braço A, em fração do transporte puro (`|w|·t` de tempo molhado). A série fechada do
## arrasto dá 0,478 — o corpo **alcança** a correnteza, não é teletransportado para ela. Com o
## `WATER_DRAG` ablatado a 0 a composição galileana (`v = rel + w`, `rel = −w` no repouso e `rel`
## nunca decaindo) devolve **exatamente 0,000**: o verde não vem de folga apertada, vem de o número
## do vermelho ser zero.
const PUXE_PISO: float = 0.25
## Teto do mesmo braço: 0,90 do transporte puro. É a outra metade da premissa — um corpo que
## grudasse na correnteza no primeiro passo daria 1,0 e a checagem não distinguiria "levado pelo
## rio" de "teleportado para a velocidade do rio". O arrasto da casa fica a 47 %.
const PUXE_TETO: float = 0.90
## Tolerância do braço B (plantado) relativa ao A: o pé no leito derruba `FRICTION·dt` = 0,65 m/s
## por passo contra os 0,077 m/s que uma correnteza de 1 m/s reconquista no mesmo passo, então o
## corpo não anda — o que se aceita aqui é o resto de um passo de contato com a flag velha, não
## deriva.
const PUXE_TOL_PLANTADO: float = 0.15
## Tolerância do braço C (lago sem correnteza), em metros: é o controle de que o A mede o rio e não
## ruído do integrador, queda ou `escape_embedded`.
const PUXE_TOL_LAGO: float = 0.05
## Lado e altura da caixa da cascata. A **altura é o degrau**: o doador fecha em `fundo + rows - 1`
## (pousado no topo da soleira) e o receptor em `fundo`, então o `salto` que o `_iguala` anuncia é
## `rows - 1` por construção geométrica. `QUEDA_SOLTURA` sai daí e não de um literal digitado contra
## o `AER_LEDGE` do solver — se o andaime mudar de altura, a régua muda junto e continua dizendo o
## que mede em vez de passar contra um número seu.
const CACH_LADO: int = 3
const CACH_ROWS: int = 4
const QUEDA_SOLTURA: int = CACH_ROWS - 1
## Passos máximos da cava na sessão viva. A cava de três células fecha no primeiro passo (`_resto()`
## dá `teto_celulas = 12` num passo limpo, e 12 ≥ 3), então 40 é folga de dez. O número existe para o
## vermelho dizer "o rio não caiu" em vez de "o andaime desistiu cedo".
const QUEDA_PASSOS: int = 40

var _checks: int = 0
var _failures: int = 0
var _completed: int = 0
var _started_us: int = 0
var _mouse_mode: int = Input.MOUSE_MODE_VISIBLE
var _main: Main = null
var _world: VoxelWorld = null
var _stage: Node3D = null
var _log: Array = []
var _h_geo: Dictionary = {}
var _h_flow: Dictionary = {}
var _h_cost: Dictionary = {}
## Os mundos dos cenários da perna 29, um por nome. Dicionário e não três variáveis porque os
## nomes são os dos cenários (`tanque`, `vaso`, `renorma`, ...), e a lista cresce com o gate.
var _campos: Dictionary = {}
## Constantes lidas por nome, uma vez cada. O mapa existe porque cinco checagens pedem o mesmo
## `SUB`/`LEVEL_SUBS`/`MIN_DROP_SUB` e cada leitura é um `load()` do script: reimplementar a
## régua em número é o que faria o verde sobreviver a uma mudança de unidade.
var _unidade: Dictionary = {}
## O censo da lâmina (itens 20→23): as quatro checagens julgam a MESMA malha do mundo do gate, e
## malhar os 64 chunks custa ~4,6 s. Colher uma vez é o que impede pagar quatro vezes o mesmo
## `generate_meshes_all()` e chamar de contrato o que é só custo de harness.
var _lamina: Dictionary = {}
var _lamina_pronto: bool = false
## O cenário da cascata é este runner no papel do `WaterFx`: o `queda_sink` do harness aponta para
## `_captura_queda` e os eventos têm de ser colhidos **no instante** em que o solver os emite, porque
## `_aer_decair()` é a primeira linha de `step()` — ler o campo depois do dreno mediria o branco já
## desfeito, não o branco que o evento escreveu. `_probe` guarda o sim observado e `_queda_evt` a
## lista que ele encheu; os dois são limpos no `_cleanup` porque a memória é por cenário.
var _probe: Dictionary = {}
var _queda_evt: Array = []
## A cava da sessão viva roda uma única vez: os passos dela andam o relógio do `_main` e mexem no rio
## que as checagens de geometria já leram, então é cenário memoizado e não pergunta por checagem.
var _q_sessao: Dictionary = {}


func _initialize() -> void:
	_started_us = Time.get_ticks_usec()
	_mouse_mode = Input.mouse_mode
	# Sem await: o encerramento roda mesmo se um passo abortar por erro.
	_run.call_deferred()
	_finish.call_deferred()


func _run() -> void:
	for test_name: StringName in TESTS:
		if call(test_name) == true:
			_completed += 1
		else:
			print("VERMELHO %s nao devolveu true" % test_name)


func _check(ok: bool, label: String, detail: String = "") -> bool:
	_checks += 1
	print("%s %s %s" % ["OK" if ok else "FALHA", label, detail])
	if not ok:
		_failures += 1
	return ok


# ------------------------------------------------------------- abertura

func _test_setup() -> bool:
	var safe_args: bool = true
	for arg: String in OS.get_cmdline_user_args():
		safe_args = safe_args and not arg.begins_with("--tick-journal=")
	if not _check(safe_args, "runner sem --tick-journal externo",
			"args=%s" % str(OS.get_cmdline_user_args())):
		return false
	_main = MAIN_SCENE.instantiate() as Main
	if not _check(_main != null, "instanciar unica main.tscn real"):
		return false
	# Desabilitar antes de entrar na árvore impede físicas e remalharia por frame: o que este
	# gate corre é passo a passo, pelo corpo real de `_physics_process`, nunca por sorte de
	# quadro do harness.
	_main.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(_main)
	_world = _main.world
	var fila := int(_main.diagnostics()["pending_respawns"])
	if not _check(_main.is_node_ready() and _world != null and _main.clock != null
			and _main.player != null and _main.wolves.size() + fila == Main.WOLF_COUNT,
			"boot real concluiu", "lobos=%d fila=%d tick=%d" % [
				_main.wolves.size(), fila, _main.clock.tick]):
		return false
	_stage = Node3D.new()
	_stage.name = "PalcoAguaViva26"
	root.add_child(_stage)
	_h_geo = _make_harness("geometria")
	_h_flow = _make_harness("escoamento")
	_h_cost = _make_harness("custo")
	# Os três mundos são gerados sem malharia, exceto os chunks que a checagem 4 e a 7 pedem:
	# o que o gate mede é projeção, grid e fila, e o `generate_meshes_all` de 4,6 s não entra
	# em nenhuma das oito linhas.
	_check(_h_geo.has("world") and _h_flow.has("world") and _h_cost.has("world")
			and _h_geo["world"] != _h_flow["world"] and _h_flow["world"] != _h_cost["world"],
			"tres mundos de prova da mesma semente",
			"gen sem malha  seed=%d  sim_na_geometria=%s  sim_no_escoamento=%s  sim_no_custo=%s" % [
				Main.SEED, str(_h_geo.get("sim") != null), str(_h_flow.get("sim") != null),
				str(_h_cost.get("sim") != null)])
	if _world == null:
		return false
	_world.block_changed.connect(_on_block)
	# O escoamento é o SEGUNDO consumidor de `block_changed` em `src/` (o primeiro é a fila da
	# perna 17). Ler a contagem de conexões aqui é o que impede a checagem 5 de passar por uma
	# fila que nunca ouviu o evento.
	var conns: int = _world.get_signal_connection_list("block_changed").size()
	return _check(_world.has_signal("block_changed") and conns >= 1,
			"block_changed ouvido por este runner",
			"conexoes=%d  consumidores_na_arvore=%d" % [conns, conns - 1])


func _on_block(pos: Vector3i, prev: int, now: int) -> void:
	_log.append([pos, prev, now])


## Mundo de prova independente: grid + campo + escoamento, sem HUD, sem malha de mundo
## inteiro e sem lobos. O sim entra por `load` para que a ausência do arquivo derrube apenas a
## checagem que o exige, nunca a compilação do runner inteiro.
func _make_harness(label: String) -> Dictionary:
	if _stage == null:
		return {}
	var stage := Node3D.new()
	stage.name = label
	_stage.add_child(stage)
	var w := VoxelWorld.new()
	w.setup_world(stage)
	w.generate(Main.SEED)
	# Sem `AetherField` no harness: nenhuma checagem pergunta ao Éter, e o campo é o único
	# estado que o escoamento não toca (§3.5 — massa conservada por coluna, no grid).
	var h := {"stage": stage, "world": w, "log": [], "sim": null}
	if ResourceLoader.exists(SIM_PATH, "GDScript"):
		var ss: GDScript = load(SIM_PATH)
		var sim = ss.new()
		# O campo de nível nasce do próprio mundo: `generate` fecha com `water_rebuild()`, então
		# pedir um rebuild por aqui seria varrer 16 384 colunas duas vezes por harness e chamar de
		# contrato o que é só custo.
		sim.call("setup", w)
		h["sim"] = sim
	# O log próprio do harness: sem ele a checagem 5 não teria como dizer que a água entrou
	# pelo caminho do evento, e `block_changed` é justamente a porta pela qual o escoamento fica
	# sabendo da cava (§3.5). A fila da perna 17 entrou no mundo pela mesma porta.
	var blog: Array = h["log"]
	w.block_changed.connect(func(pos: Vector3i, prev: int, now: int) -> void:
		blog.append([pos, prev, now]))
	return h


# ------------------------------------------------------------------ helpers

## Sessão viva, nunca assumida: um `_main` nulo abortaria as oito linhas.
func _session_ok() -> bool:
	return _main != null and is_instance_valid(_main) and _world != null


func _has_method_in(obj: Object, m: String) -> bool:
	return obj != null and obj.has_method(m)


func _gen(h: Dictionary) -> Variant:
	var w = h.get("world")
	return null if w == null else (w as VoxelWorld).gen


## Quantos dos nomes da lista a peça realmente expõe. A contagem sai na linha FALHA para o
## registro dizer qual metade faltava, não só que faltava.
func _names_in(obj: Object, nomes: Array[String]) -> int:
	var n: int = 0
	if obj == null:
		return 0
	for nome: String in nomes:
		if obj.has_method(nome):
			n += 1
	return n


## O número de uma constante do script, lido do mapa e não re-digitado no teste — o mesmo
## motivo da `_ch_const` da suíte: repetir um número contra ele mesmo não é checagem.
## Constante ausente (ou não numérica) devolve -1, e nenhum -1 passa em asserção nenhuma.
func _scr_const(path: String, nome: String) -> float:
	if not ResourceLoader.exists(path, "GDScript"):
		return -1.0
	var scr: GDScript = load(path)
	if scr == null:
		return -1.0
	var cm: Dictionary = scr.get_script_constant_map()
	for k in cm:
		if String(k) == nome:
			var v = cm[k]
			if v is int or v is float:
				return float(v)
			return -1.0
	return -1.0


## Quantas das constantes do script existem de fato no mapa de constantes. A assinatura imprime o
## par (existe, exigido) para o vermelho dizer qual nome está torto em vez de culpar o número.
func _const_count(path: String, nomes: Array[String]) -> int:
	if not ResourceLoader.exists(path, "GDScript"):
		return 0
	var scr: GDScript = load(path)
	if scr == null:
		return 0
	var cm: Dictionary = scr.get_script_constant_map()
	var n: int = 0
	for nome: String in nomes:
		if cm.has(nome):
			n += 1
	return n


## Quantas chaves do dicionário publicado existem. Separa "a peça não devolve o número" de
## "a peça devolve outro nome", que é a diferença entre furo e erro de leitura desta folha.
func _keys_in(d: Dictionary, nomes: Array[String]) -> int:
	var n: int = 0
	for k: String in nomes:
		if d.has(k):
			n += 1
	return n


## A assinatura da ausência: o que falta, e o estado lido de onde a peça deveria estar.
func _signature(extra: String) -> String:
	var g: Variant = _gen(_h_geo)
	var w: Variant = _h_geo.get("world")
	var sim: Variant = _h_geo.get("sim")
	var dg: Dictionary = _main.diagnostics() if _session_ok() else {}
	return ("ausencia: %s || gen.river_columns=%s gen=%d/%d sim.gd=%s sim=%d/%d "
		+ "campo=%d/%d const_campo=%d/%d diag_campo=%d/%d "
		+ "FLOW_PER_TICK=%.0f FLOW_QUEUED=%.0f MAX_COLS_PER_TICK=%.0f MIN_DROP_SUB=%.0f "
		+ "SUB=%.0f LEVEL_SUBS=%.0f "
		+ "QUARTERS_PER_BLOCK=%.0f WATER_TOP_DROP=%.2f "
		+ "MESH_FRAME_BUDGET_US=%.0f mesh_frame_worst=%s diagnostics[%s]=%s") % [
		extra,
		"sim" if _has_method_in(g, "river_columns") else "NAO",
		_names_in(g, GEN_METHODS), GEN_METHODS.size(),
		"sim" if ResourceLoader.exists(SIM_PATH, "GDScript") else "NAO",
		_names_in(sim, SIM_METHODS), SIM_METHODS.size(),
		_names_in(w, FIELD_METHODS), FIELD_METHODS.size(),
		_const_count(WORLD_PATH, FIELD_CONSTS), FIELD_CONSTS.size(),
		_keys_in((w as VoxelWorld).water_diagnostics() if w != null else {}, FIELD_STATS),
		FIELD_STATS.size(),
		_scr_const(SIM_PATH, "FLOW_PER_TICK"), _scr_const(SIM_PATH, "FLOW_QUEUED"),
		_scr_const(SIM_PATH, "MAX_COLS_PER_TICK"), _scr_const(SIM_PATH, "MIN_DROP_SUB"),
		_scr_const(SIM_PATH, "SUB"), _scr_const(SIM_PATH, "LEVEL_SUBS"),
		_scr_const(WORLD_PATH, "QUARTERS_PER_BLOCK"), _scr_const(WORLD_PATH, "WATER_TOP_DROP"),
		_scr_const(WORLD_PATH, "MESH_FRAME_BUDGET_US"),
		"sim" if _has_method_in(w, "mesh_frame_worst") else "NAO",
		DIAG_KEY, "sim" if dg.has(DIAG_KEY) else "NAO"]


## O conjunto de canal como Dictionary Vector2i -> true. Vazio quando a projeção não existe, e
## quem chama traduz vazio em ausência nomeada, nunca em "o rio não existe" como fato de mundo.
func _canal(h: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var g: Variant = _gen(h)
	if not _has_method_in(g, "river_columns"):
		return out
	var raw = g.call("river_columns")
	if not (raw is Array):
		return out
	for e: Variant in (raw as Array):
		if e is Vector2i:
			out[e as Vector2i] = true
	return out


## O **leito** como Dictionary Vector2i -> true: o fio d'água, sem os bancos que a largura
## reclamou. Vazio quando a projeção não expõe `thalweg_columns()`, e quem chama traduz vazio
## em ausência nomeada — a checagem 1 não pode confundir "a peça não existe" com "o leito tem
## zero células", porque a segunda frase passaria como verdade por construção.
func _leito(h: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var g: Variant = _gen(h)
	if not _has_method_in(g, "thalweg_columns"):
		return out
	var raw = g.call("thalweg_columns")
	if not (raw is Array):
		return out
	for e: Variant in (raw as Array):
		if e is Vector2i:
			out[e as Vector2i] = true
	return out


func _thalweg(h: Dictionary, c: Vector2i) -> int:
	var g: Variant = _gen(h)
	if not _has_method_in(g, "thalweg_at"):
		return -1
	return int(g.call("thalweg_at", c.x, c.y))


func _downstream(h: Dictionary, c: Vector2i) -> Vector2i:
	var g: Variant = _gen(h)
	if not _has_method_in(g, "downstream_of"):
		return Vector2i(-1, -1)
	var raw = g.call("downstream_of", c.x, c.y)
	return raw if raw is Vector2i else Vector2i(-1, -1)


## A cadeia de jusante a partir de `start`: quantos saltos não foram 4-vizinhos, onde parou e
## se a correnteza tem fim. `sem_fim` é laço protegido — um `_down` que aponta para si mesmo
## não pode travar o gate.
func _cadeia(h: Dictionary, celulas: Dictionary, start: Vector2i) -> Dictionary:
	var visit: Array = [start]
	var set: Dictionary = {start: true}
	var saltos: int = 0
	var cur := start
	var guard: int = 0
	while guard <= celulas.size() + 4:
		guard += 1
		var nxt := _downstream(h, cur)
		if nxt == Vector2i(-1, -1) or not celulas.has(nxt):
			return {"cells": visit, "saltos": saltos, "foz": cur, "sem_fim": false}
		if set.has(nxt):
			return {"cells": visit, "saltos": saltos, "foz": cur, "sem_fim": true}
		if absi(nxt.x - cur.x) + absi(nxt.y - cur.y) != 1:
			saltos += 1
		set[nxt] = true
		visit.append(nxt)
		cur = nxt
	return {"cells": visit, "saltos": saltos, "foz": cur, "sem_fim": true}


## Componentes conexos 4-vizinho do conjunto de canal: é o número que diz "um rio" em vez de
## "um monte de células com acúmulo alto".
func _componentes(celulas: Dictionary) -> int:
	var visto: Dictionary = {}
	var comp: int = 0
	for c0 in celulas:
		if visto.has(c0):
			continue
		comp += 1
		var fila: Array = [c0]
		visto[c0] = true
		var i: int = 0
		while i < fila.size():
			var c: Vector2i = fila[i]
			i += 1
			for d: Vector2i in VIZINHOS:
				var n := Vector2i(c.x + d.x, c.y + d.y)
				if celulas.has(n) and not visto.has(n):
					visto[n] = true
					fila.append(n)
	return comp


const VIZINHOS: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]


## A superfície de água de uma coluna: o y do WATER mais alto, -1 se a coluna não tem água.
## Desce do topo do mundo em vez de chamar `surface_height` porque a pergunta é "onde está a
## água", e o leito cortado do §3.2 é exatamente o que torna as duas coisas diferentes.
func _water_top(w: VoxelWorld, x: int, z: int) -> int:
	for y in range(VoxelConfig.CHUNK_SIZE_Y - 1, -1, -1):
		if w.get_block(Vector3i(x, y, z)) == WATER:
			return y
	return -1


## O topo da lâmina **com face de topo emitida**: a célula acima tem de ser `AIR`. Lida do grid,
## não da projeção, porque a pergunta é "o mesher desenhou o quad?" — uma coluna cujo WATER mais
## alto tem sólido em cima não tem quad nenhum, e a checagem 4 mediria o andaime em vez do canal.
func _water_top_exposto(w: VoxelWorld, x: int, z: int) -> int:
	var y: int = _water_top(w, x, z)
	if y < 0 or y + 1 >= VoxelConfig.CHUNK_SIZE_Y:
		return -1
	return y if w.get_block(Vector3i(x, y + 1, z)) == AIR else -1


## Coluna alagada fora do canal — a cuba que o §5.1 item 3 exige continuar existindo. A altura
## vem da projeção do gerador, não da varredura do grid, porque o censo roda sobre as 16 384
## colunas: `VoxelWorld.surface_height` desce até 64 células por coluna, e a varredura custaria
## mais que o gate. A verdade de grid volta a ser lida por celcula amostrada, em `_water_top`.
func _colunas_alagadas(w: VoxelWorld, canal: Dictionary, fora_do_canal: bool) -> Array:
	var out: Array = []
	var g: WorldGen = w.gen
	for x in VoxelConfig.world_size_x():
		for z in VoxelConfig.world_size_z():
			if g.surface_height(x, z) >= VoxelConfig.SEA_LEVEL:
				continue
			if fora_do_canal and canal.has(Vector2i(x, z)):
				continue
			out.append(Vector2i(x, z))
	return out


## A cava encostada no rio: a célula da barranca que está acima do nível da lâmina, aberta em
## duas células. Sem canal não há onde encostar — daí o `{}` — e é isso que a checagem 5 nomeia.
## A cava encostada no rio, escolhida por **geometria satisfeita**, não por ordem de tabela.
##
## As checagens 5 e 6 pedem juntas `fundo == WATER` e "nenhuma célula acima da fonte molhada",
## e as duas só coexistem quando o fundo cavado cai EXATAMENTE no nível da lâmina: o fundo é
## `top - (CAVA_DEPTH - 1)`, logo `top - wy == CAVA_DEPTH - 1` (= 1 com a cava de duas células).
## Com `top - wy == 2` o fundo fica uma célula acima da fonte, a água teria de subir para
## molhá-lo, e a asserção da 6 nega a da 5 — o par fica insatisível por geometria e não por
## falta de escoamento, que é justamente a classe do **#84**.
## `docs/evidence/agua-viva-26/sim26_probe_cava.gd`, corrida em `sim26_cava_probe.log`, mede os
## 291 candidatos do mundo-pinado: 184 com `delta == 1` e 125 desses com lâmina ≥ 3, e o primeiro
## da ordem de `river_columns()` é `delta=2, lamina=1` (`34,99 -> 35,99`). A seleção antiga
## devolvia esse primeiro candidato, não o primeiro que as checagens podem molhar.
##
## A lâmina mínima é a cláusula de conservação do §3.5: uma coluna rasa demais para ceder não é
## candidata, e aceitá-la faria a checagem 5 falhar pela conservação em vez do caminho.
##
## A escolha é **memorizada por mundo de prova** e feita no mundo intacto: a checagem 5 cava e
## drena `this h`, e a 6 lê o mesmo buraco. Reescolher depois do dreno devolve outro candidato —
## medido na primeira corrida com o `water_sim` na árvore, a 5 molhando `(6,49,85)/(6,48,85)` e a 6
## cavando `(4,49,83)/(4,48,83)` e achando `molhadas=0` porque ninguém abriu aquela célula. A
## asserção da 6 é sobre a coluna que a 5 encheu; uma cava re-escolhida entre as duas perguntas
## assaria um buraco que nenhum passo molhou — isso é o **#85**, irmão de tempo do **#84**.
func _cava(h: Dictionary) -> Dictionary:
	if h.has("cava_escolhida"):
		return h["cava_escolhida"]
	var w: VoxelWorld = h.get("world")
	var canal: Dictionary = _canal(h)
	if w == null or canal.is_empty():
		return {}
	for c in canal:
		var wy: int = _water_top(w, c.x, c.y)
		if wy < 1:
			continue
		for d: Vector2i in VIZINHOS:
			var nb := Vector2i(c.x + d.x, c.y + d.y)
			if canal.has(nb) or not VoxelConfig.in_world_bounds(Vector3i(nb.x, 1, nb.y)):
				continue
			var top := w.surface_height(nb.x, nb.y)
			if top - wy != CAVA_DEPTH - 1:
				continue
			if _lamina_em_coluna(w, c.x, c.y, wy) < CAVA_LAMINA_MIN:
				continue
			var cells: Array = []
			for k in CAVA_DEPTH:
				cells.append(Vector3i(nb.x, top - k, nb.y))
			var escolha := {"rio": c, "wy": wy, "cava": cells, "fonte": wy, "borda": top,
					"delta": top - wy, "lamina": _lamina_em_coluna(w, c.x, c.y, wy)}
			h["cava_escolhida"] = escolha
			return escolha
	h["cava_escolhida"] = {}
	return {}


## Quantos `WATER` contíguos a coluna tem descendo de `wy` — a lâmina que o §3.5 conserva.
## O nome diz "na coluna": o censo da malha inteira é `_lamina`, e os dois já colidiram no parse.
func _lamina_em_coluna(w: VoxelWorld, x: int, z: int, wy: int) -> int:
	var n: int = 0
	var y: int = wy
	while y >= 0 and w.get_block(Vector3i(x, y, z)) == WATER:
		n += 1
		y -= 1
	return n


func _dig(h: Dictionary, sc: Dictionary, record: bool) -> int:
	var w: VoxelWorld = h["world"]
	var abertos: int = 0
	for cell: Vector3i in sc["cava"]:
		if w.set_block(cell, AIR, record):
			abertos += 1
	return abertos


## Drena o escoamento do harness passo a passo, pagando a malha pelo caminho do produto a cada
## passo (`process` com o teto de itens da main). Retorna o pico de escritas do tick, o pior
## quadro de malharia do lote e quantos frames de malha o lote custou.
func _drenar(h: Dictionary, max_steps: int) -> Dictionary:
	var sim = h.get("sim")
	var w: VoxelWorld = h["world"]
	if sim == null:
		return {"passos": 0, "quiet": false, "pico": -1, "worst_ms": 0.0, "frames": 0,
			"fila": -1}
	var passos: int = 0
	var pico: int = 0
	var worst_ms: float = 0.0
	var frames: int = 0
	while passos < max_steps:
		var wrote: int = int(sim.call("step", SimClock.STEP))
		pico = maxi(pico, wrote)
		passos += 1
		var guard: int = 0
		while w.pending_meshes() > 0 and guard < 64:
			w.process(Main.MESH_BUDGET)
			worst_ms = maxf(worst_ms, w.last_mesh_ms())
			frames += 1
			guard += 1
		if int(_hstats(h).get("queued", -1)) == 0 and w.pending_meshes() == 0:
			break
	var st: Dictionary = _hstats(h)
	return {"passos": passos, "quiet": int(st.get("queued", -1)) == 0, "pico": pico,
		"worst_ms": worst_ms, "frames": frames, "fila": int(st.get("queued", -1))}


func _hstats(h: Dictionary) -> Dictionary:
	var sim = h.get("sim")
	if sim == null or not _has_method_in(sim, "stats"):
		return {}
	var raw = sim.call("stats")
	return raw if raw is Dictionary else {}


## Malha os chunks em volta de uma célula: a checagem 4 lê o `COLOR` do grupo de água, e a 7
## precisa que exista malha para o re-malhe do escoamento ter o que pagar.
func _mesh_around(w: VoxelWorld, c: Vector2i) -> int:
	var feitos: int = 0
	for d: Vector2i in VIZINHOS:
		var cell := Vector3i(c.x + d.x, 1, c.y + d.y)
		if not VoxelConfig.in_world_bounds(cell):
			continue
		var ch := w.chunk_at(cell)
		if ch != null:
			w.build_chunk_mesh(ch)
			feitos += 1
	var ch0 := w.chunk_at(Vector3i(c.x, 1, c.y))
	if ch0 != null:
		w.build_chunk_mesh(ch0)
		feitos += 1
	return feitos


## O surface que carrega a material da água, pelo mesmo motivo da suíte: o índice nunca é
## fixo, os grupos de draw são acrescentados condicionalmente.
func _water_surface(mesh: Mesh, mat: Material) -> int:
	if mesh == null:
		return -1
	for i in mesh.get_surface_count():
		if mesh.surface_get_material(i) == mat:
			return i
	return -1


## Census do `COLOR.a` do quad de topo de UMA célula. A unidade é o **grupo de face**: a
## malharia acrescenta 4 vértices e 6 índices por face (`_emit_face`, `voxel_world.gd:963` e
## `:1000`), então os quatro cantos do quad de topo de `c` são um bloco contíguo de `verts` e
## só ele. Filtrar por posição e plano — como esta checagem fazia contra `b0ed929` — apanha
## também os cantos coincidentes dos vizinhos que partilham o MESMO plano de topo: medido 6 no
## rio e 10 no lago, e no rio os vizinhos vão carregar correnteza diferente por construção
## (§3.4), então a régua velha comparava a média de duas células e chamava aquilo de quad.
func _top_alphas(mesh: Mesh, wi: int, c: Vector2i, wy: int) -> Dictionary:
	return _quad_no_plano(mesh, wi, c, float(wy) + 1.0 - VoxelWorld.WATER_TOP_DROP)


## Os quatro vértices do quad de topo de `c` **no plano que chamarem** — o corpo da checagem 4,
## exposto porque a perna 29 precisa procurar o mesmo grupo num plano que já não é o topo da
## célula. A malharia emite a lâmina em `bot + q/4 - WATER_TOP_DROP` (`voxel_world.gd:884-886`),
## então com `q = 3` o quad está a `0,63` do piso da coluna e o filtro antigo (`wy + 1 - recuo`)
## não o veria: a checagem 14 diria "a malha não moveu o vértice" quando o que não achou foi o
## andaime. `wy` continua sendo o que a checagem 4 tem em mão (o `WATER` mais alto exposto), e é
## por isso que `_top_alphas` virou uma linha e não uma segunda cópia do laço.
func _quad_no_plano(mesh: Mesh, wi: int, c: Vector2i, plano: float) -> Dictionary:
	var out := {"n": 0, "min": 2.0, "max": -1.0, "todos": 0, "b0": 0, "grupos": 0,
		"ymin": 1e9, "ymax": -1e9}
	var arr: Array = mesh.surface_get_arrays(wi)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	out["todos"] = verts.size()
	for i in verts.size():
		out["ymin"] = minf(float(out["ymin"]), verts[i].y)
		out["ymax"] = maxf(float(out["ymax"]), verts[i].y)
		if cols[i].b <= 0.5:
			out["b0"] = int(out["b0"]) + 1
	var ng: int = int(verts.size()) / 4
	for g in ng:
		out["grupos"] = int(out["grupos"]) + 1
		var i0: int = g * 4
		# Um grupo é o topo desta célula quando os QUATRO cantos estão no plano pedido (a
		# lateral tem dois, e o fundo da célula está em `wy`, não em `plano`) e os quatro caem
		# no retângulo de `c`. Nenhum outro grupo satisfaz os dois: o topo do vizinho tem três
		# cantos fora. Numa caixa selada isso é ainda mais apertado — só a face de topo sobrevive
		# ao culling (piso e anel são sólidos, laterais morrem contra a parede), então existe um
		# grupo por coluna molhada e nenhum ambíguo.
		var dentro := true
		for k in 4:
			var v: Vector3 = verts[i0 + k]
			if absf(v.y - plano) > 0.001:
				dentro = false
				break
			var vx := int(round(v.x))
			var vz := int(round(v.z))
			if not (vx == c.x or vx == c.x + 1) or not (vz == c.y or vz == c.y + 1):
				dentro = false
				break
		if not dentro:
			continue
		for k in 4:
			out["n"] = int(out["n"]) + 1
			out["min"] = minf(float(out["min"]), cols[i0 + k].a)
			out["max"] = maxf(float(out["max"]), cols[i0 + k].a)
	return out


## O quad de topo de `c` **pelo contrato do canto** (§3.2/§3.4), não pelo plano da célula. Os
## quatro vértices de um lençol têm `b <= 0,5` (não é muro) e `r > 0` (está no plano de topo, não
## no fundo da caixa, onde `r` é zero por construção) e cobrem os quatro cantos da célula cada um
## uma vez — muro repete canto, então o `if canto.has(...)` é o que separa os dois. A régua antiga
## exigia os quatro no MESMO `y`; com a lâmina o `y` é o do canto e vizinhos de nível diferente
## fazem um quad inclinado de propósito, então ela procurava um grupo que o corte desfez — o
## vermelho era da régua, não da malha, e é por isso que ela se re-deriva aqui em vez de relaxar.
func _quad_de_topo(mesh: Mesh, wi: int, c: Vector2i) -> Dictionary:
	var out := {"n": 0, "canto": {}, "grupos": 0}
	var arr: Array = mesh.surface_get_arrays(wi)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	for g in int(verts.size()) / 4:
		var i0: int = g * 4
		var canto: Dictionary = {}
		var serve := true
		for k in 4:
			var v: Vector3 = verts[i0 + k]
			if cols[i0 + k].b > 0.5 or cols[i0 + k].r <= 0.0:
				serve = false
				break
			var chave := Vector2i(int(round(v.x)) - c.x, int(round(v.z)) - c.y)
			if chave.x < 0 or chave.x > 1 or chave.y < 0 or chave.y > 1 or canto.has(chave):
				serve = false
				break
			canto[chave] = v.y
		if not serve:
			continue
		out["grupos"] = int(out["grupos"]) + 1
		out["n"] = 4
		out["canto"] = canto
	return out


## A altura que a malharia DEVE gravar no canto global (`bx`, `bz`): a média dos planos das quatro
## colunas que o tocam, com o teto do piso sólido mais alto — reescrita a partir das bocas
## públicas (`water_lvlq`, `water_q_at`, `water_bot_at`), que é a mesma classe de referência que a
## checagem 15 usa ao comparar o `COLOR.a` do mesh com `gen.flow_at`. Independente do cache
## `_ws_y` do mesher: se os dois divergem, a régua vermelha é desta casa.
func _canto_de_agua(w: VoxelWorld, bx: int, bz: int) -> float:
	var qd: int = int(_unid("QUARTERS_PER_BLOCK"))
	if qd <= 0:
		return -1.0
	var soma := 0.0
	var piso := -1.0
	var n := 0
	for dz in 2:
		for dx in 2:
			var gx: int = bx - 1 + dx
			var gz: int = bz - 1 + dz
			var lq: int = w.water_lvlq(gx, gz)
			if lq < 0:
				continue
			var q: int = w.water_q_at(gx, gz)
			soma += float(lq) / float(qd) - float(VoxelWorld.WATER_TOP_DROP)
			piso = maxf(piso, float(w.water_bot_at(gx, gz) + (q + qd - 1) / qd - 1))
			n += 1
	return -1.0 if n == 0 else maxf(soma / float(n), piso)


## Quantos valores diferentes o canal carrega no grupo inteiro — a testemunha do #67: um
## atributo constante não é portador de nada.
func _alfa_distintos(mesh: Mesh, wi: int) -> int:
	var arr: Array = mesh.surface_get_arrays(wi)
	var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var vals: Dictionary = {}
	for col: Color in cols:
		vals[snappedf(col.a, 0.001)] = true
	return vals.size()


## A testemunha do lado do lago, impressa também no caminho do rio: se o quad de topo não aparece
## na amostra, a linha diria `a_lago=-1,000` sem dizer em qual dos três filtros o vértice caiu.
func _amostra_lago(t: Dictionary) -> String:
	return ("lago_n=%d lago_grupos=%d lago_sem_tinta=%d lago_y=%.2f..%.2f lago_vertices=%d") % [
		int(t["n"]), int(t["grupos"]), int(t["b0"]), float(t["ymin"]), float(t["ymax"]),
		int(t["todos"])]


func _rodar_sim(h: Dictionary) -> bool:
	return h.get("sim") != null


# ------------------------------------------------- cenários da perna 29 (itens 10→19)

## Mundo de prova novo, criado uma única vez por nome. As caixas abaixo escrevem no grid e
## derramam água sem pedir licença, então dividir por cenário é o que impede a checagem 18
## (`water_rebuild`, que relança o campo do tanque) de decidir a leitura da 16, e a cava molhada
## da 5 de aparecer dentro do tanque da 10.
func _campo(nome: String) -> Dictionary:
	if not _campos.has(nome):
		_campos[nome] = _make_harness(nome)
	return _campos[nome]


## As três unidades do nível, lidas cada uma pela boca pública do seu dono: o grid (`get_block`),
## o campo (`water_lvlq` / `water_level_at` / `water_surface_y`) e o solver (`nivel_subs`, que é o
## campo **mais** o resto). Uma checagem que lesse só uma delas não veria a discordância que o
## item 13 procura — e o portador do pedido é justamente o meio dos três.
func _nivel_de(w: VoxelWorld, sim, c: Vector2i) -> Dictionary:
	var bot: int = w.water_bot_at(c.x, c.y)
	var cells: int = w.water_cells_at(c.x, c.y)
	return {
		"bot": bot, "q": w.water_q_at(c.x, c.y), "lvlq": w.water_lvlq(c.x, c.y),
		"nivel": w.water_level_at(c.x, c.y), "plano": w.water_surface_y(c.x, c.y),
		"cells": cells, "celulas_grid": _celulas_de_agua(w, c, bot, cells),
		"subs": int(sim.call("nivel_subs", c.x, c.y)) if sim != null else -1,
		"rem": int(sim.call("rem_at", c.x, c.y)) if sim != null else -1,
		"alvo": int(sim.call("alvo_de", c.x, c.y)) if sim != null else -1,
		}


func _celulas_de_agua(w: VoxelWorld, c: Vector2i, bot: int, cells: int) -> int:
	var n: int = 0
	for y in cells:
		if w.get_block(Vector3i(c.x, bot + y, c.y)) == WATER:
			n += 1
	return n


## Quantas das colunas pedidas estão molhadas **no grid** — a unidade com que "entrou onde deveria
## entrar" é dita, não o nível do campo: o lençol pode marcar duas células de coluna e o grid ter
## uma célula molhada, e é a célula que o jogador vê.
func _molhadas_em(w: VoxelWorld, colunas: Array) -> int:
	var n: int = 0
	for c: Vector2i in colunas:
		if _water_top(w, c.x, c.y) >= 0:
			n += 1
	return n


## A contagem de volume na unidade do solver: quartos do campo × SUB, mais o que o acumulador
## hospedava, menos o que já caiu pela boca do `_aplica`. As três peças existem porque o grid só
## conhece quartos — volume que sai do campo sem virar célula existe, e é ele que fecha a conta ou
## denuncia o vazamento. Um tanque selado só pode mudar de volume por essa conta.
func _subs(sim, w: VoxelWorld) -> Dictionary:
	var st: Dictionary = sim.call("stats") if sim != null else {}
	var q: int = int(w.water_diagnostics().get("volume_q", -1))
	return {"q": q, "subs": q * int(st.get("sub", 0)) + int(st.get("subs_holding", 0)),
		"dropped": int(st.get("subs_dropped", 0))}


## O maior |Δnível| entre colunas molhadas vizinhas DO CENÁRIO, em sub-quartos, mais o censo que
## dá sentido a ele. A unidade é a do solver: "superfície chata" é afirmação sobre o nível efetivo,
## e um resto de 3 cm que o grid não consegue guardar continua sendo superfície chata — com o
## censo na mesma linha, um deserto de uma célula não passa por plano.
func _espalhamento(sim, colunas: Array) -> Dictionary:
	var out := {"max_delta": -1, "pares": 0, "molhadas": 0, "secas": 0, "fracionarias": 0,
		"min_subs": 1e9, "max_subs": -1e9}
	var set: Dictionary = {}
	for c: Vector2i in colunas:
		set[c] = true
	for c: Vector2i in colunas:
		var s: int = int(sim.call("nivel_subs", c.x, c.y))
		if s < 0:
			out["secas"] = int(out["secas"]) + 1
			continue
		out["molhadas"] = int(out["molhadas"]) + 1
		out["min_subs"] = minf(float(out["min_subs"]), float(s))
		out["max_subs"] = maxf(float(out["max_subs"]), float(s))
		if int(sim.call("rem_at", c.x, c.y)) > 0 or s % 8 != 0:
			out["fracionarias"] = int(out["fracionarias"]) + 1
		for d: Vector2i in VIZINHOS:
			var n := Vector2i(c.x + d.x, c.y + d.y)
			if not set.has(n) or n.x <= c.x and n.y <= c.y and not (n.x > c.x or n.y > c.y):
				continue
			var sn: int = int(sim.call("nivel_subs", n.x, n.y))
			if sn < 0:
				continue
			out["pares"] = int(out["pares"]) + 1
			out["max_delta"] = maxi(int(out["max_delta"]), absi(s - sn))
	return out


## Maciço seco: **todo** o retângulo `x0-1 .. x0+lado`, `z0-1 .. z0+lado`, `y0 .. y1` é sólido
## **e** nenhuma coluna dele é canal ou tem uma gota de água. É a cláusula que faz do tanque um
## tanque: fora do canal a regra 4 não tem alvo (fonte e dreno têm de sair zero), e sem coluna
## molhada vizinha a água que aparecer dentro da caixa só pode ter vindo do que este gate derramou.
##
## A varredura era só do INTERIOR na primeira versão e isso não era detalhe de gosto: a caixa vai
## de `fundo` a `teto - 1`, o piso é `fundo - 1` e o tecto é `teto`, então o anel das paredes e a
## laje de cima nunca eram perguntados. Numa barranca com uma pedra solta sobre o chão a "caixa
## selada" tinha janela para o céu, e a checagem 10 imprimiria `quiet=true` num tanque que vaza —
## verde por construção em vez de verde por física, que é o mandato 1 pela esquerda. O anel entra
## na conta agora; o que continua de fora é tudo acima de `y1`, que é ar e é onde o tecto existe.
func _macico(w: VoxelWorld, x0: int, z0: int, lado: int, y0: int, y1: int) -> bool:
	if y0 < 1 or y1 >= VoxelConfig.CHUNK_SIZE_Y:
		return false
	for x in range(x0 - 1, x0 + lado + 1):
		for z in range(z0 - 1, z0 + lado + 1):
			if not VoxelConfig.in_world_bounds(Vector3i(x, y0, z)):
				return false
			if w.gen.is_river(x, z) or int(w.water_lvlq(x, z)) >= 0:
				return false
			for y in range(y0, y1 + 1):
				if not BlockDefs.is_solid(w.get_block(Vector3i(x, y, z))):
					return false
	return true


## A primeira coluna do mapa, em ordem fixa de X e depois Z — a mesma cláusula de determinismo do
## `_due()` do escoamento, que recusa uma fila que dependa da ordem de inserção — cujo maciço cabe
## na rocha abaixo do chão. A procura é cara (`(lado+2)² × (rows+2)` leituras por candidato) e por
## isso é memorizada no mundo de prova: seis cenários a percorrendo de novo custaria mais que o gate.
##
## A câmara é **`fundo = topo - rows` a `topo - 1`**, com o piso em `fundo - 1` e o tecto no próprio
## `topo` — o bloco que o gerador pôs como superfície da coluna. A fórmula antiga (`fundo = topo -
## rows + 1`, maciço até `topo + 1`) pedia rocha **acima** do chão, onde por definição há ar: a
## procura devolvia `{}` em toda coluna dos 122×122 candidatos, `_caixa` devolvia `{}`, e as dez
## checagens da perna cairiam no vermelho de "peça ausente" acusando o `water_sim` por um bug do
## andaime. O contador de candidatos percorridos fica no harness porque a linha FALHA precisa dizer
## se a caixa não existe porque o maciço não cabe no mundo ou porque o andaime não sabe procurá-lo.
func _acha(h: Dictionary, w: VoxelWorld, lado: int, rows: int) -> Dictionary:
	if h.has("acha"):
		return h["acha"]
	var out: Dictionary = {}
	var lidos := 0
	for x in range(3, VoxelConfig.world_size_x() - lado - 3):
		for z in range(3, VoxelConfig.world_size_z() - lado - 3):
			var topo: int = w.gen.surface_height(x, z)
			var fundo: int = topo - rows
			if fundo - 1 < 3 or topo >= VoxelConfig.CHUNK_SIZE_Y:
				continue
			lidos += 1
			if _macico(w, x, z, lado, fundo - 1, topo):
				out = {"x0": x, "z0": z, "fundo": fundo, "teto": topo}
				break
		if not out.is_empty():
			break
	h["acha_lidos"] = lidos
	h["acha"] = out
	return out


## A caixa cavada, com piso, paredes e tecto de rocha, reconstruída no campo e com a fila de
## malha zerada **antes** de qualquer gota: o custo que a checagem 16 cobra do escoamento não pode
## vir carregado do custo de abrir a caixa. `record = false` porque caixa é terreno, não lavra —
## nada deste cenário pode aparecer em `world.edits` nem no save que a checagem 8 confere.
func _caixa(h: Dictionary, lado: int, rows: int, dentro: Callable = Callable()) -> Dictionary:
	if h.has("caixa"):
		return h["caixa"]
	var w: VoxelWorld = h.get("world")
	if w == null:
		return {}
	var s: Dictionary = _acha(h, w, lado, rows)
	if s.is_empty():
		h["caixa"] = {}
		return {}
	var fundo: int = int(s["fundo"])
	var colunas: Array[Vector2i] = []
	var cells: Array[Vector3i] = []
	for dx in lado:
		for dz in lado:
			var c := Vector2i(int(s["x0"]) + dx, int(s["z0"]) + dz)
			colunas.append(c)
			for y in rows:
				cells.append(Vector3i(c.x, fundo + y, c.y))
	var abertos: int = 0
	for p: Vector3i in cells:
		if w.set_block(p, AIR, false):
			abertos += 1
	var pilares: int = 0
	if dentro.is_valid():
		pilares = int(dentro.call(w, colunas, fundo, rows))
	w.water_rebuild()
	var guard: int = 0
	while w.pending_meshes() > 0 and guard < 256:
		w.process(Main.MESH_BUDGET)
		guard += 1
	var out := {"colunas": colunas, "cells": cells, "fundo": fundo, "teto": int(s["teto"]),
		"aberta": abertos, "pilares": pilares, "fila apos": w.pending_meshes(),
		"molhadas": _molhadas_em(w, colunas), "x0": int(s["x0"]), "z0": int(s["z0"])}
	h["caixa"] = out
	return out


## Despeja `alturas` células de água na coluna, do piso para cima, pela API do mundo: é o
## `block_changed` que faz o escoamento ficar sabendo, e é por isso que a água entra **depois** do
## `setup` do sim — o mesmo motivo pelo qual o `generate` do mundo não enqueueia nada.
func _despeja(w: VoxelWorld, c: Vector2i, fundo: int, alturas: int) -> int:
	var n: int = 0
	for y in alturas:
		if w.set_block(Vector3i(c.x, fundo + y, c.y), WATER, false):
			n += 1
	return n


## O número de uma constante lida **por nome** e com busca entre dois arquivos: primeiro o
## escoamento, depois o mundo, e o resultado fica em `_unidade` porque a checagem 13 pergunta a
## mesma grandeza coluna por coluna sobre 3 584 colunas molhadas. Isso é o que faz da régua do
## item 13 uma identidade **entre donos** e não uma comparação de um número consigo mesmo: se o
## `SUB` do sim deixar de bater com o `QUARTERS_PER_BLOCK` do grid, a multiplicação do meio para
## de fechar e a checagem vê — uma régua que lesse os dois do mesmo mapa de constantes não veria.
## Ausente devolve -1, e nenhum -1 passa em asserção nenhuma.
func _unid(nome: String) -> float:
	if _unidade.has(nome):
		return float(_unidade[nome])
	var v: float = _scr_const(SIM_PATH, nome)
	if v < 0.0:
		v = _scr_const(WORLD_PATH, nome)
	_unidade[nome] = v
	return v


## A **soleira**, não a parede: pedra no meio da caixa do piso até `rows - 1`, deixando a última
## linha livre para a água passar por baixo. Com `range(rows)` a caixa virava dois tanques
## estanques e o item 12 mediría o item 10 duas vezes. É o `dentro` do `_caixa`, com a assinatura
## que ele chama, e `record = false` pelo mesmo motivo da caixa aberta — terreno, não lavra. O
## `x0` sai do mínimo das colunas e não do harness porque a caixa é achada pelo `_acha`, que não
## devolve o canto para quem já tem a lista em mão.
func _pilares(w: VoxelWorld, colunas: Array, fundo: int, rows: int) -> int:
	var x0: int = 1 << 30
	for c: Vector2i in colunas:
		x0 = mini(x0, c.x)
	var n: int = 0
	for c: Vector2i in colunas:
		if c.x - x0 != 1:
			continue
		for y in range(1, rows):
			if w.set_block(Vector3i(c.x, fundo + y, c.y), STONE, false):
				n += 1
	return n


## A **soleira de cachoeira**, que é o espelho do `_pilares`: pedra do piso até `rows - 2`, deixando a
## **última** linha livre. O `_pilares` abre o piso para a comunicação por baixo — e é por isso que a
## cascata precisa de outra folha e não de um parâmetro: aqui o doador tem de terminar **alto**,
## pousado no topo do pilar em `fundo + rows - 1`, para que o `salto = bot_h - bot_r` do `_iguala`
## seja `rows - 1` e não zero. Com o `range(1, rows)` do `_pilares` o doador ficaria com o piso aberto
## e cairia ele mesmo (`_cai`), emitindo `QUEDA_LIVRE` no lugar da cascata que esta checagem procura.
## Mesmo `record = false` e mesmo `x0` lido do mínimo das colunas, pelas mesmas duas razões de lá.
func _soleira(w: VoxelWorld, colunas: Array, fundo: int, rows: int) -> int:
	var x0: int = 1 << 30
	for c: Vector2i in colunas:
		x0 = mini(x0, c.x)
	var n: int = 0
	for c: Vector2i in colunas:
		if c.x - x0 != 1:
			continue
		for y in range(rows - 1):
			if w.set_block(Vector3i(c.x, fundo + y, c.y), STONE, false):
				n += 1
	return n


## O cenário de caixa fechada que a perna 26 não tinha: abrir uma câmara selada na rocha, verter
## água **por cima** em colunas nomeadas, deixar o escoamento irar e devolver a conta. É o corpo
## da sonda `.tools/_s29_campo_probe.gd` (`_caixa`, linhas 260–343) transplantado para o gate, com
## a mesma ordem de operações por um motivo medido: o `water_rebuild()` do `_caixa` vem **antes**
## do derrame, porque a caixa é terreno gerado pelo andaime, e o snapshot de volume vem **depois**
## do derrame, porque o que a checagem 10 cobra é que os *passos* não criem nem destruam água — a
## própria escrita das células de água é o experimento, não o objeto dele.
##
## Não emite `_check`: quem chama é que sabe qual cláusula daquele cenário é a tese. Devolve `{}`
## quando a caixa não cabe ou quando a unidade do solver não existe, e o chamador traduz vazio em
## assinatura de ausência.
func _derrame(h: Dictionary, lado: int, rows: int, alvos: Array, alturas: Array,
		parede: bool, max_passos: int = MAX_DRAIN_STEPS) -> Dictionary:
	if h.get("sim") == null:
		return {}
	var ls: int = int(_unid("LEVEL_SUBS"))
	if ls <= 0:
		return {}
	var dentro := Callable()
	if parede:
		dentro = _pilares
	var cx: Dictionary = _caixa(h, lado, rows, dentro)
	if cx.is_empty():
		h["derrame"] = {}
		return {}
	if h.has("derrame"):
		return h["derrame"]
	var w: VoxelWorld = h["world"]
	var sim = h["sim"]
	var fundo: int = int(cx["fundo"])
	var colunas: Array = cx["colunas"]
	var derramadas: int = 0
	for i: int in alvos.size():
		derramadas += _despeja(w, colunas[alvos[i]], fundo,
			int(alturas[i]) if i < alturas.size() else 1)
	var antes: Dictionary = _subs(sim, w)
	var st0: Dictionary = _hstats(h)
	var d: Dictionary = _drenar(h, max_passos)
	var st: Dictionary = _hstats(h)
	var depois: Dictionary = _subs(sim, w)
	var esp: Dictionary = _espalhamento(sim, colunas)
	var perfil := ""
	var soma: int = 0
	for c: Vector2i in colunas:
		var nivel: int = int(sim.call("nivel_subs", c.x, c.y))
		var acima: int = nivel - int(w.water_bot_at(c.x, c.y)) * ls
		perfil += "%d " % (0 if nivel < 0 else acima)
		if nivel >= 0:
			soma += acima
	d["colunas"] = colunas
	d["fundo"] = fundo
	d["aberta"] = int(cx["aberta"])
	d["pilares"] = int(cx["pilares"])
	d["derramadas"] = derramadas
	d["esperado"] = derramadas * ls
	d["perfil"] = perfil
	d["perfil_qtd"] = soma
	d["molhadas"] = int(esp["molhadas"])
	d["secas"] = int(esp["secas"])
	d["espalh"] = int(esp["max_delta"])
	d["fracionarias"] = int(esp["fracionarias"])
	d["com_resto"] = 0
	for c: Vector2i in colunas:
		if int(sim.call("rem_at", c.x, c.y)) != 0:
			d["com_resto"] = int(d["com_resto"]) + 1
	d["antes"] = antes
	d["depois"] = depois
	d["d_mundo"] = int(depois["subs"]) - int(antes["subs"])
	d["st"] = st
	d["holding"] = int(st.get("subs_holding", -1))
	d["dropped"] = int(st.get("subs_dropped", -1))
	d["transfers"] = int(st.get("transfers", -1))
	d["recusas"] = int(st.get("refusals", -1))
	d["retomas"] = int(st.get("retomas", -1))
	d["fonte"] = int(st.get("source_subs", -1))
	d["dreno"] = int(st.get("drain_subs", -1))
	d["holding_antes"] = int(st0.get("subs_holding", -1))
	d["dropped_antes"] = int(st0.get("subs_dropped", -1))
	h["derrame"] = d
	return d


## A boca do `queda_sink` no lugar do `WaterFx`. Cada campo do dicionário é um **inteiro lido no
## instante**, atrás do `_has_method_in` correspondente: o evento é o único momento em que o branco
## daquele passo existe — `_aer_decair()` abre o `step()` seguinte — e `aer_bytes()` devolve o buffer
## compartilhado, então varrer aqui vê o mapa de agora e varrer depois do dreno veria o de sempre.
## Não aloco nada por fora: a lista é do runner e o cenário é um, e um `duplicate()` de 16 KB por
## evento seria pagar pelo direito de ler o que o solver já entregou por referência.
func _captura_queda(x: int, z: int, blocos: int, motivo: int) -> void:
	var sim = _probe.get("sim")
	var w: VoxelWorld = _probe.get("w")
	if sim == null or w == null:
		return
	var bytes: PackedByteArray = sim.call("aer_bytes") if _has_method_in(sim, "aer_bytes") \
			else PackedByteArray()
	var nz: int = 0
	var mx: int = 0
	for i: int in bytes.size():
		var v: int = int(bytes[i])
		if v != 0:
			nz += 1
		mx = maxi(mx, v)
	var motivos: Dictionary = _probe.get("motivos", {})
	motivos[motivo] = int(motivos.get(motivo, 0)) + 1
	_probe["motivos"] = motivos
	_queda_evt.append({
		"x": x, "z": z, "blocos": blocos, "motivo": motivo,
		"at": int(sim.call("aer_at", x, z)) if _has_method_in(sim, "aer_at") else -1,
		"live": int(sim.call("aer_live")) if _has_method_in(sim, "aer_live") else -1,
		"max_live": int(sim.call("aer_max_live")) if _has_method_in(sim, "aer_max_live") else -1,
		"versao": int(sim.call("aer_version")) if _has_method_in(sim, "aer_version") else -1,
		"nbytes": bytes.size(), "max_bytes": mx, "nz": nz,
		"bot": int(w.water_bot_at(x, z)), "q": int(w.water_q_at(x, z)),
		})


## O cenário da cascata: a mesma caixa selada do `_derrame`, com a soleira do lado errado para o
## `_pilares` e com **duas** colunas vertidas — o receptor seco embaixo e o doador cheio em cima do
## degrau. Não emite `_check`: quem chama decide a cláusula. Devolve `{}` quando a caixa não cabe ou
## quando o sim não existe, e o chamador traduz vazio em assinatura de ausência.
##
## A água entra por dois caminhos diferentes de propósito: o receptor pelo `_despeja` (o caminho do
## `block_changed`, que é como o jogo rega o mundo) e o doador por `set_block` direto na última
## linha, porque `_despeja` verte **do piso para cima** e o piso do meio é pedra — não existe chamada
## do andaime que pouse uma célula em cima de um pilar. É o mesmo `set_block` que a lavra do jogador
## usa, com o mesmo `record = false` da caixa.
##
## O `queda_sink` é instalado aqui e **restaurado no fim**: o harness é um mundo vivo dentro do mesmo
## processo das outras checagens, e uma boca pendurada depois deste cenário faria o `WaterSim` da
## cachoeira chamar um runner que já decidiu o que queria ver.
func _cachoeira() -> Dictionary:
	var h: Dictionary = _campo("cachoeira")
	if h.get("sim") == null:
		return {}
	if h.has("cachoeira"):
		return h["cachoeira"]
	var cx: Dictionary = _caixa(h, CACH_LADO, CACH_ROWS, _soleira)
	if cx.is_empty():
		h["cachoeira"] = {}
		return {}
	var w: VoxelWorld = h["world"]
	var sim = h["sim"]
	var fundo: int = int(cx["fundo"])
	var colunas: Array = cx["colunas"]
	_probe = {"sim": sim, "w": w, "motivos": {}}
	_queda_evt = []
	sim.set("queda_sink", Callable(self, "_captura_queda"))
	var rec: Vector2i = colunas[1]
	var don: Vector2i = colunas[4]
	var receptor: int = _despeja(w, rec, fundo, 1)
	var vertida: int = 0
	if w.set_block(Vector3i(don.x, fundo + CACH_ROWS - 1, don.y), WATER, false):
		vertida = 1
	var d: Dictionary = _drenar(h, MAX_DRAIN_STEPS)
	var st: Dictionary = _hstats(h)
	sim.set("queda_sink", Callable())
	var out := {"cx": cx, "rec": rec, "don": don, "fundo": fundo, "receptor": receptor,
		"vertida": vertida, "evt": _queda_evt, "motivos": _probe.get("motivos", {}),
		"st": st, "pilares": int(cx["pilares"]), "aberta": int(cx["aberta"]),
		"passos": int(d.get("passos", -1)), "quiet": bool(d.get("quiet", false)),
		"fila": int(d.get("fila", -1)), "transfers": int(st.get("spreads", -1)),
		"cascatas": int(_probe.get("motivos", {}).get(int(_unid("CASCATA")), 0)),
		"livres": int(_probe.get("motivos", {}).get(int(_unid("QUEDA_LIVRE")), 0)),
		"falls": int(st.get("falls", -1)), "retomas": int(st.get("retomas", -1)),
		"recusas": int(st.get("refusals", -1))}
	h["cachoeira"] = out
	return out


## O caso do item 11, e é o único cenário deste gate que **apaga** água: o tanque já derramado é
## esvaziado na coluna de maior resto positivo, pela API do mundo e com `record = false` — a lavra
## do jogador tem exatamente o mesmo efeito sobre o campo, então isso não é um estado que nenhum
## passo seguinte espera. A pergunta é a confissão do órfão: o `_aplica` arredonda o quarto e o que
## não cabe em quarto morre em `_acc`. Se a coluna some do grid sem que o solver confesse o resto
## que hospedava, volume sai do mundo sem contador — o mandato 1 violado em silêncio, e é por isso
## que a checagem cobra os dois números (`subs_dropped` sobe `rem`, `subs_holding` cai `rem`) e não
## só a fila irada. Portado de `.tools/_s29_tanque_probe.gd:135-172`.
func _orfao(h: Dictionary) -> Dictionary:
	if h.get("sim") == null:
		return {}
	var w: VoxelWorld = h["world"]
	var sim = h["sim"]
	var d: Dictionary = _derrame(h, 3, 3, [0, 1, 2], [1, 1, 1], false)
	if d.is_empty():
		return {}
	var colunas: Array = d["colunas"]
	var fundo: int = int(d["fundo"])
	var melhor := -1
	var rem_max := 0
	for i: int in colunas.size():
		var r: int = int(sim.call("rem_at", (colunas[i] as Vector2i).x, (colunas[i] as Vector2i).y))
		if r > rem_max:
			rem_max = r
			melhor = i
	if melhor < 0:
		return {"sem_resto": true, "colunas": colunas, "rem_max": rem_max}
	var c: Vector2i = colunas[melhor]
	var st0: Dictionary = _hstats(h)
	var antes: Dictionary = _subs(sim, w)
	var apagadas: int = 0
	for y in range(fundo, fundo + 8):
		if w.set_block(Vector3i(c.x, y, c.y), AIR, false):
			apagadas += 1
	var q: Dictionary = _drenar(h, 200)
	var st: Dictionary = _hstats(h)
	var depois: Dictionary = _subs(sim, w)
	return {"col": c, "rem_antes": rem_max, "apagadas": apagadas,
		"d_dropped": int(st.get("subs_dropped", -1)) - int(st0.get("subs_dropped", -1)),
		"d_holding": int(st.get("subs_holding", -1)) - int(st0.get("subs_holding", -1)),
		"d_mundo": int(depois["subs"]) - int(antes["subs"]),
		"antes": antes, "depois": depois, "perfil": str(d["perfil"]),
		"rems": _rems(sim, colunas), "st": st}.merged(q)


func _rems(sim, colunas: Array) -> String:
	var out := ""
	for c: Vector2i in colunas:
		out += "%d " % int(sim.call("rem_at", c.x, c.y))
	return out


## Quantas colunas de canal há **de cada lado** do fio, na perpendicular ao fluxo. A função
## antiga (`_ponte`) percorria a cadeia de `downstream_of()` e devolvia o comprimento do caminho
## — que é uma grandeza de comprimento, não de largura, e era o motivo pelo qual a checagem da
## boca passava verde sem que a boca existisse: o tronco do rio tem 249 células em cascata e a
## régua chamava isso de "largura da cabeça". Aqui a passada é na perpendicular a `dir`, célula a
## célula, e para no primeiro não-canal: a faixa de banco que o `_widen_channel` acrescenta é
## `is_river` e portanto conta, mas conta **na mesma régua** nas duas pontas, então não pode
## fabricar a diferença que a checagem 19 exige.
func _pega_lado(gen: WorldGen, c: Vector2i, passo: Vector2i, teto: int) -> int:
	var n: int = 0
	var cur: Vector2i = c
	for i in teto:
		cur = Vector2i(cur.x + passo.x, cur.y + passo.y)
		if not gen.is_river(cur.x, cur.y):
			break
		n += 1
	return n


## A seção do canal em `c`: o próprio fio mais os dois ombros perpendiculares à correnteza. O
## `(1,0)` de reserva existe porque a foz pode não ter jusante nomeado — e uma seção que não é
## medida porque o rio acabou não pode entrar na média das últimas colunas como se fosse estreita.
func _secao_canal(gen: WorldGen, c: Vector2i, teto: int) -> int:
	var d: Vector2i = gen.downstream_of(c.x, c.y)
	var dir := Vector2i(1, 0) if d.x < 0 else Vector2i(d.x - c.x, d.y - c.y)
	var perp := Vector2i(-dir.y, dir.x)
	return 1 + _pega_lado(gen, c, perp, teto) + _pega_lado(gen, c, -perp, teto)


## O **leito em ordem**: `thalweg_columns()` devolve nascente → boca, e é a ordem que dá sentido
## às palavras "cabeça" e "boca". O `_leito()` de cima perde a ordem porque é conjunto; a checagem
## 19 precisa da lista, não do censo.
func _leito_lista(h: Dictionary) -> Array:
	var out: Array = []
	var g: Variant = _gen(h)
	if not _has_method_in(g, "thalweg_columns"):
		return out
	var raw = g.call("thalweg_columns")
	if not (raw is Array):
		return out
	for e: Variant in (raw as Array):
		if e is Vector2i:
			out.append(e)
	return out


## Quantas das 4 096 colunas do mapa têm o escoamento como canal, colhido **antes** de o primeiro
## cenário cavá-las. É o denominador da barreira de tempo: uma caixa com uma célula de água é
## barata para qualquer solver, e sem o censo o orçamento só diria que o gate não fez nada.
func _canal_perto(w: VoxelWorld) -> Dictionary:
	var out := {"n": 0, "c": Vector2i(-1, -1)}
	for x in VoxelConfig.world_size_x():
		for z in VoxelConfig.world_size_z():
			if w.gen.is_river(x, z):
				out["n"] = int(out["n"]) + 1
				if out["c"].x < 0:
					out["c"] = Vector2i(x, z)
	return out


# ------------------------------------------------------------------- gate
# §5.1 item 1 — o canal é UM caminho, não uma nuvem de células com acúmulo alto. Desde a
# largura da faixa (`_widen_channel`, `RIVER_BANK_RINGS`), isso são duas asserções com nomes
# próprios: o LEITO é uma linha contínua que deságua, e a FAIXA inteira drena pelo canal.
# Medido na árvore do banco largo (`docs/evidence/agua-viva-26/largo26_gate.log`, 2026-11-26):
# `celulas=443 leito=249 saltos=0 alcancadas=249 componentes=1 sem_fim=false
# celulas_sem_mar=0 lacos=0 saltos_banco=0` — o leito é 249 das 443 células, e as 194 de banco
# entram na asserção (ii) porque `downstream_of` é uma árvore de pai único: o fio nunca
# "chega" ao banco, quem chega é o banco ao fio.

func _test_rio_e_canal_continuo() -> bool:
	var h: Dictionary = _h_geo
	var g: Variant = _gen(h)
	var canal: Dictionary = _canal(h)
	if canal.is_empty():
		return _check(false, "rio_e_canal_continuo", _signature(
			"a projecao do rio nao existe: sem river_columns() nao ha conjunto de canal para "
			+ "caminhar, e a arvore de hoje so tem as cubas fechadas de _basin "
			+ "(o termo `cuba` em _relief_height, src/world/world_gen.gd)"))
	var leito: Dictionary = _leito(h)
	if leito.is_empty():
		return _check(false, "rio_e_canal_continuo", _signature(
			"o canal existe mas o fio d'agua nao tem nome: sem thalweg_columns() a assercao de "
			+ "que o rio e UMA linha continua nao tem sobre o que ser feita, porque "
			+ "river_columns() hoje devolve a faixa (leito + bancos de RIVER_BANK_RINGS)"))
	# (i) O LEITO é um caminho: a cadeia a montante do ponto mais alto percorre o fio inteiro,
	# só em 4-vizinhos, sem laço, e deságua no mar.
	var nascente: Vector2i = leito.keys()[0]
	for c: Vector2i in leito:
		if _thalweg(h, c) > _thalweg(h, nascente):
			nascente = c
	var cadeia_leito: Dictionary = _cadeia(h, leito, nascente)
	var foz: Vector2i = cadeia_leito["foz"]
	var chega_ao_mar: bool = _thalweg(h, foz) <= VoxelConfig.SEA_LEVEL \
			and _thalweg(h, foz) >= 0
	var leito_ok: bool = _has_method_in(g, "downstream_of") \
			and (cadeia_leito["cells"] as Array).size() == leito.size() \
			and int(cadeia_leito["saltos"]) == 0 and not bool(cadeia_leito["sem_fim"]) \
			and chega_ao_mar
	# (ii) A FAIXA inteira drena: toda célula de canal — leito e banco — chega ao mar caminhando
	# só por dentro do canal. É a cláusula que a largura abriu: um banco com `_down` torto ou
	# órfão continuaria verde enquanto o fio estivesse certo, e é exatamente isso que a corrida
	# com `alcancadas=249` contra `celulas=443` deixou de poder esconder.
	var sem_mar: int = 0
	var lacos: int = 0
	var saltos_banco: int = 0
	for c: Vector2i in canal:
		var cai: Dictionary = _cadeia(h, canal, c)
		if bool(cai["sem_fim"]):
			lacos += 1
			continue
		var ft: int = _thalweg(h, cai["foz"] as Vector2i)
		if ft < 0 or ft > VoxelConfig.SEA_LEVEL:
			sem_mar += 1
		if c != nascente and int(cai["saltos"]) > 0:
			saltos_banco += 1
	var comp: int = _componentes(canal)
	var ok: bool = leito_ok and comp == 1 and sem_mar == 0 and lacos == 0
	var ev: String = ("nascente=%d,%d foz=%d,%d celulas=%d leito=%d saltos=%d alcancadas=%d "
		+ "componentes=%d thalweg_nascente=%d thalweg_foz=%d mar=%s sem_fim=%s "
		+ "celulas_sem_mar=%d lacos=%d saltos_banco=%d") % [
		nascente.x, nascente.y, foz.x, foz.y, canal.size(), leito.size(),
		int(cadeia_leito["saltos"]), (cadeia_leito["cells"] as Array).size(), comp,
		_thalweg(h, nascente), _thalweg(h, foz),
		str(chega_ao_mar), str(bool(cadeia_leito["sem_fim"])), sem_mar, lacos, saltos_banco]
	return _check(ok, "rio_e_canal_continuo", ev)


# §5.1 item 2 — a monotonicidade é o que torna "água nunca sobe" (§3.5) verdade por construção.

func _test_leito_nunca_sobe() -> bool:
	var h: Dictionary = _h_geo
	var canal: Dictionary = _canal(h)
	if canal.is_empty() or not _has_method_in(_gen(h), "downstream_of"):
		return _check(false, "leito_nunca_sobe", _signature(
			"sem thalweg_at nem downstream_of nao ha par para comparar: o relevo de hoje e "
			+ "base - ruido, e nao base - corte monotono: nada impede o leito de subir"))
	var violacoes: int = 0
	var passos: int = 0
	for c: Vector2i in canal:
		var d := _downstream(h, c)
		if d == Vector2i(-1, -1) or not canal.has(d):
			continue
		passos += 1
		if _thalweg(h, d) > _thalweg(h, c):
			violacoes += 1
	return _check(violacoes == 0 and passos > 0, "leito_nunca_sobe",
		"violacoes=%d passos=%d celulas=%d jusante_fora=%d" % [
			violacoes, passos, canal.size(), canal.size() - passos])


# §5.1 item 3 — rio e lago se distinguem na saída, não no nome.

func _test_rio_nao_e_cuba() -> bool:
	var h: Dictionary = _h_geo
	var w: VoxelWorld = h["world"]
	var canal: Dictionary = _canal(h)
	if canal.is_empty():
		return _check(false, "rio_nao_e_cuba", _signature(
			"sem canal nao ha o que distinguir: as cubas de _basin sao o unico agua do mundo, "
			+ "e nenhuma delas tem foz (o termo `cuba` em _relief_height e o range de agua "
			+ "em generate_chunk, src/world/world_gen.gd)"))
	var cubas: Array = _colunas_alagadas(w, canal, true)
	var fozes: int = 0
	for c: Vector2i in canal:
		var d := _downstream(h, c)
		if (d == Vector2i(-1, -1) or not canal.has(d)) and _thalweg(h, c) <= VoxelConfig.SEA_LEVEL:
			fozes += 1
	var agua_fora: int = 0
	for c: Vector2i in cubas:
		if _water_top(w, c.x, c.y) >= 0:
			agua_fora += 1
	return _check(fozes >= 1 and cubas.size() >= 1 and agua_fora >= 1, "rio_nao_e_cuba",
		"cubas=%d canais_com_foz=%d cubas_com_agua=%d celulas_de_canal=%d" % [
			cubas.size(), fozes, agua_fora, canal.size()])


# §5.1 item 4 — paga o #67: o `COLOR.a` do grupo de água deixa de ser constante e passa a
# carregar a correnteza da coluna, com comprador no shader (§3.4).

func _test_cor_tem_portador() -> bool:
	var h: Dictionary = _h_geo
	var w: VoxelWorld = h["world"]
	var canal: Dictionary = _canal(h)
	var g: Variant = _gen(h)
	# A metade do lago é mensurável mesmo sem a peça nova, e é ela que deixa o vermelho dizer
	# o que está morto: hoje todo vértice de água carrega o mesmo alfa 1,0.
	var lagos: Array = _colunas_alagadas(w, canal, true)
	var amostra_lago := Vector2i(-1, -1)
	var wy_lago: int = -1
	for c: Vector2i in lagos:
		var y := _water_top_exposto(w, c.x, c.y)
		if y >= 0:
			amostra_lago = c
			wy_lago = y
			break
	var a_lago := -1.0
	var distintos := -1
	var tl: Dictionary = {"n": -1, "b0": -1, "todos": -1, "grupos": -1, "ymin": 0.0, "ymax": 0.0}
	if amostra_lago.x >= 0:
		w.build_chunk_mesh(w.chunk_at(Vector3i(amostra_lago.x, 1, amostra_lago.y)))
		var mesh: Mesh = w.chunk_at(Vector3i(amostra_lago.x, 1, amostra_lago.y)).mesh_instance.mesh
		var wi := _water_surface(mesh, w.water_material())
		if wi >= 0:
			distintos = _alfa_distintos(mesh, wi)
			tl = _top_alphas(mesh, wi, amostra_lago, wy_lago)
			if int(tl["n"]) == 4:
				a_lago = float(tl["min"])
	if canal.is_empty() or not _has_method_in(g, "flow_at"):
		return _check(false, "cor_tem_portador", _signature(
			("sem flow_at() o mesher nao tem o que escrever no COLOR.a e o canal continua constante: "
			+ "medida aqui valores_unicos_no_grupo=%d  amostra_lago=%d,%d wy=%d topo=%.2f "
			+ "vertices_no_quad=%d sem_tinta=%d y_do_grupo=%.2f..%.2f vertices_do_grupo=%d") % [
				distintos, amostra_lago.x, amostra_lago.y, wy_lago,
				float(wy_lago) + 1.0 - VoxelWorld.WATER_TOP_DROP, int(tl["n"]), int(tl["b0"]),
				float(tl["ymin"]), float(tl["ymax"]), int(tl["todos"])]))
	var rio := Vector2i(-1, -1)
	var wy_rio: int = -1
	for c: Vector2i in canal:
		var y := _water_top_exposto(w, c.x, c.y)
		if y >= 0:
			rio = c
			wy_rio = y
			break
	if rio.x < 0:
		return _check(false, "cor_tem_portador", _signature(
			("nenhuma celula de canal tem agua malhavel: o corte do §3.2 secou o canal, o que "
			+ "e outra forma de nao ter rio  celulas=%d") % canal.size()))
	w.build_chunk_mesh(w.chunk_at(Vector3i(rio.x, 1, rio.y)))
	var m_r: Mesh = w.chunk_at(Vector3i(rio.x, 1, rio.y)).mesh_instance.mesh
	var wi_r := _water_surface(m_r, w.water_material())
	if wi_r < 0:
		return _check(false, "cor_tem_portador", _signature(
			("o chunk do canal %d,%d nao devolve surface com o material da agua: nao ha COLOR "
			+ "a ler") % [rio.x, rio.y]))
	var tr := _top_alphas(m_r, wi_r, rio, wy_rio)
	var a_rio := float(tr["min"])
	var esp := float(tr["max"]) - float(tr["min"])
	var d_rio := _alfa_distintos(m_r, wi_r)
	var ok: bool = wi_r >= 0 and int(tr["n"]) == 4 and a_rio > 0.0 and a_lago == 0.0 \
			and esp <= 0.001 and absf(a_rio - a_lago) > 0.0
	return _check(ok, "cor_tem_portador", (("a_rio=%.3f a_lago=%.3f esp_quad=%.3f vertices_no_quad=%d "
		+ "grupos=%d flow_at=%.3f distintos_rio=%d distintos_lago=%d rio=%d,%d wy=%d lago=%d,%d wy=%d") % [
		a_rio, a_lago, esp, int(tr["n"]), int(tr["grupos"]), float(g.call("flow_at", rio.x, rio.y)),
		d_rio, distintos, rio.x, rio.y, wy_rio, amostra_lago.x, amostra_lago.y, wy_lago])
		+ " " + _amostra_lago(tl))


# §5.1 item 5 — a reclamação do dono na unidade dela: "não entra onde deveria entrar".

func _test_agua_entra_na_cava() -> bool:
	var h: Dictionary = _h_flow
	var sc: Dictionary = _cava(h)
	if sc.is_empty() or not _rodar_sim(h):
		return _check(false, "agua_entra_na_cava", _signature(
			("cava_possivel=%s sim=%s cava=%s: sem water_sim.gd nada escoe, e a agua de hoje "
			+ "so existe onde a geracao a pos (o range de agua em generate_chunk, "
			+ "src/world/world_gen.gd) -- abrir um buraco na "
			+ "barranca nao muda nenhuma celula") % [
				str(not sc.is_empty()), str(_rodar_sim(h)), str(sc.get("cava", []))]))
	var w: VoxelWorld = h["world"]
	var abertos := _dig(h, sc, false)
	var d: Dictionary = _drenar(h, MAX_DRAIN_STEPS)
	var fundo := sc["cava"][CAVA_DEPTH - 1] as Vector3i
	var topo := sc["cava"][0] as Vector3i
	var no_fundo := w.get_block(fundo) == WATER
	var no_topo := w.get_block(topo) == WATER
	var log: Array = h["log"]
	return _check(abertos == CAVA_DEPTH and int(d["passos"]) > 0 and bool(no_fundo),
		"agua_entra_na_cava", ("passos=%d fundo=%s topo=%s fonte=%d events_no_harness=%d "
		+ "fila_final=%d quiet=%s cava=%s") % [
			int(d["passos"]), str(no_fundo), str(no_topo), int(sc["fonte"]), log.size(),
			int(d["fila"]), str(bool(d["quiet"])), str(sc["cava"])])


# §5.1 item 6 — a cláusula de massa do §3.5: a poça assenta no espelho de **quem a abastece**, nunca
# acima dele. "A fonte" não é a coluna que o andaime escolheu: `_cava` devolve a primeira coluna de
# canal cujo topo fica um bloco acima do próprio nível d'água, e a cava tem até quatro vizinhos
# molhados com espelhos diferentes. Medido em `.tools/_s29_cava5_072758.log`: a coluna nomeada
# (5,71) está a 46,0 enquanto (7,71) e (6,72) estão a 48,0 — e é destes dois que a poça enche,
# porque o buraco (6,71) está fora do canal (`alvo=-1`, regra 4 não injeta nele) e o volume que
# ele ganha saiu do `source_subs=95` do canal, subs por subs contra os 95 subs da própria poça.
# Comparar com a coluna nomeada era vermelho contra o número certo; o teto honesto é o **máximo**
# entre os vizinhos molhados, e a asserção continua estreita (sem folga): a regra 2 move metade da
# diferença, então passar do abastecedor é impossível por construção e um `subs > teto` é defeito.

func _test_agua_nao_sobe() -> bool:
	var h: Dictionary = _h_flow
	var sc: Dictionary = _cava(h)
	if sc.is_empty() or not _rodar_sim(h):
		return _check(false, "agua_nao_sobe", _signature(
			("sem escoamento nao ha coluna para censar, e a assercao de hoje e verdadeira por "
			+ "ausencia de movimento, nao por regra de nivel: nada empurra agua para cima | cava=%s")
			% str(sc.get("cava", []))))
	var ls: int = int(_unid("LEVEL_SUBS"))
	if ls <= 0:
		return _check(false, "agua_nao_sobe", _signature(
			"LEVEL_SUBS lido por nome devolveu %d: sem a unidade do campo o teto nao tem como "
			+ "virar borda de celula" % ls))
	var w: VoxelWorld = h["world"]
	var sim = h["sim"]
	var buraco: Vector3i = sc["cava"][0] as Vector3i
	var col := Vector2i(buraco.x, buraco.z)
	var meu_subs: int = int(_nivel_de(w, sim, col)["subs"])
	# O teto hidráulico, e o censo que faz dele uma afirmação sobre a célula que o jogador vê.
	var teto := -1
	var fornecedores := 0
	var molhadas := 0
	for d: Vector2i in VIZINHOS:
		var n := Vector2i(col.x + d.x, col.y + d.y)
		if not VoxelConfig.in_world_bounds(Vector3i(n.x, 1, n.y)):
			continue
		var sn: int = int(sim.call("nivel_subs", n.x, n.y))
		if sn < 0:
			continue
		fornecedores += 1
		teto = maxi(teto, sn)
	for cell: Vector3i in (sc["cava"] as Array):
		if w.get_block(cell) == WATER:
			molhadas += 1
	var y0: int = (teto + ls - 1) / ls
	var acima := 0
	for y in range(maxi(y0, 0), VoxelConfig.CHUNK_SIZE_Y):
		if w.get_block(Vector3i(col.x, y, col.y)) == WATER:
			acima += 1
	return _check(fornecedores >= 1 and teto >= 0 and meu_subs >= 0 and meu_subs <= teto \
			and acima == 0 and molhadas >= 1, "agua_nao_sobe",
		("subs=%d nivel=%.3f teto=%d teto_nivel=%.3f fornecedores=%d acima=%d molhadas=%d "
		+ "fonte=%d borda=%d y0=%d cava=%s") % [
			meu_subs, float(meu_subs) / float(ls), teto, float(teto) / float(ls), fornecedores,
			acima, molhadas, int(sc["fonte"]), int(sc["borda"]), y0, str(sc["cava"])])


# §5.1 item 7 — o escoamento paga a própria malha, com as peças lidas DEPOIS do dreno
# (o conserto do #61 aplicado aqui, não o erro repetido).

func _test_escoamento_paga_o_orcamento() -> bool:
	var h: Dictionary = _h_cost
	var sc: Dictionary = _cava(h)
	if sc.is_empty() or not _rodar_sim(h):
		return _check(false, "escoamento_paga_o_orcamento", _signature(
			"sem fila propria nao ha escritas por tick a contar: o teto da perna 24 ja mora "
			+ "nesta arvore (o MESH_FRAME_BUDGET_US lido por nome vale aqui) e e ele que o "
			+ "escoamento tera de pagar, dentro do orcamento de gravidade"))
	var w: VoxelWorld = h["world"]
	# Malha prévia ao redor da cava: sem isto `pending_meshes` fica zero e a checagem passaria
	# sem que ninguém pagasse nada — a régua precisa de trabalho para existir.
	var malhas := _mesh_around(w, sc["rio"] as Vector2i)
	var teto_us := _scr_const(WORLD_PATH, "MESH_FRAME_BUDGET_US")
	var fpt := _scr_const(SIM_PATH, "FLOW_PER_TICK")
	_dig(h, sc, false)
	var d: Dictionary = _drenar(h, MAX_DRAIN_STEPS)
	# As três peças do teto, lidas depois do dreno: `mesh_frame_worst()` é máximo corrente.
	var pecas: Dictionary = {}
	if _has_method_in(w, "mesh_frame_worst"):
		var raw = w.call("mesh_frame_worst")
		if raw is Dictionary:
			pecas = raw
	var teto_dreno := (teto_us / 1000.0) + float(pecas.get("level_us", 0)) / 1000.0 \
			+ float(pecas.get("scan_us", 0)) / 1000.0 + float(pecas.get("commit_us", 0)) / 1000.0
	var worst := maxf(float(d["worst_ms"]), float(pecas.get("frame_us", 0)) / 1000.0)
	var ok: bool = fpt > 0.0 and teto_us > 0.0 and int(d["pico"]) <= int(fpt) \
			and bool(d["quiet"]) and malhas > 0 and pecas.has("level_us") \
			and worst <= teto_dreno and teto_dreno <= HITCH_WINDOW_MS
	return _check(ok, "escoamento_paga_o_orcamento", ("worst_frame_ms=%.2f teto_dreno_ms=%.2f "
		+ "budget=%.2f nivel=%.2f scan=%.2f commit=%.2f janela_hitch=%.2f | escritas_pico=%d "
		+ "teto_escritas=%.0f passos=%d frames_de_malha=%d chunks_malhados=%d quiet=%s") % [
		worst, teto_dreno, teto_us / 1000.0, float(pecas.get("level_us", 0)) / 1000.0,
		float(pecas.get("scan_us", 0)) / 1000.0, float(pecas.get("commit_us", 0)) / 1000.0,
		HITCH_WINDOW_MS, int(d["pico"]), fpt, int(d["passos"]), int(d["frames"]),
		malhas, str(bool(d["quiet"]))])


# §5.1 item 8 — o quiesce do save passa a esgotar a água, não só a gravidade.

func _test_quiesce_esgota_a_agua() -> bool:
	if not _session_ok():
		return _check(false, "quiesce_esgota_a_agua", _signature("sessao ausente"))
	var dg: Dictionary = _main.diagnostics()
	var h := {"world": _world, "log": []}
	var sc: Dictionary = _cava(h)
	if sc.is_empty() or not dg.has(DIAG_KEY) or not _has_method_in(_main, "settle_block_updates"):
		return _check(false, "quiesce_esgota_a_agua", _signature(
			("o quiesce do save drena a fila de gravidade e os graos em voo, e so esses dois: "
			+ "sem a fila de agua no diagnostics() o disco pode gravar o mundo com agua no meio "
			+ "do caminho  cava_possivel=%s") % str(not sc.is_empty())))
	# A cava aqui e gravada (`record = true`): a pergunta e o que o disco ve, e a lavra do
	# jogador e gravada pelo mesmo motivo. O `load_game()` no fim devolve a sessão ao que era.
	_dig(h, sc, true)
	var ticks := 0
	# O gatilho e lido DEPOIS da lavra: `dg` acima é o snapshot que prova a chave, e o `queued`
	# de antes do `set_block` é zero por construção — a fila só existe porque o sinal chegou.
	dg = _main.diagnostics()
	var fila_no_gatilho := int((dg.get(DIAG_KEY, {}) as Dictionary).get("queued", 0))
	while ticks < 6 and fila_no_gatilho == 0:
		_tick(1)
		ticks += 1
		dg = _main.diagnostics()
		fila_no_gatilho = int((dg.get(DIAG_KEY, {}) as Dictionary).get("queued", 0))
	var window: Array = (sc["cava"] as Array).duplicate()
	window.append(Vector3i((sc["cava"][0] as Vector3i).x, int(sc["fonte"]) + 1,
			(sc["cava"][0] as Vector3i).z))
	var settle = _main.call("settle_block_updates")
	var st: Dictionary = _main.diagnostics().get(DIAG_KEY, {})
	var agua_viva := 0
	for cell: Vector3i in window:
		if _world.get_block(cell) == WATER:
			agua_viva += 1
	_main.save_game()
	var rd: Dictionary = SaveManager.read_slot(Main.SLOT)
	var disk_ok: bool = bool(rd.get("ok", false))
	var agua_disco := 0
	if disk_ok:
		var disk: Dictionary = (rd["data"] as Dictionary).get("edits", {})
		for cell: Vector3i in window:
			if int(disk.get(Coords.block_key(cell), -1)) == WATER:
				agua_disco += 1
	_main.load_game()
	var agua_pos_load := 0
	for cell: Vector3i in window:
		if _world.get_block(cell) == WATER:
			agua_pos_load += 1
	var quiet: bool = settle is Dictionary and bool((settle as Dictionary).get("quiet", false))
	var fila_final := int(st.get("queued", -1))
	var steps := int((settle as Dictionary).get("steps", -1)) if settle is Dictionary else -1
	return _check(quiet and fila_final == 0 and fila_no_gatilho >= 1 and disk_ok \
			and agua_viva == agua_disco and agua_pos_load == agua_viva and steps > 0,
			"quiesce_esgota_a_agua", ("passos=%d fila=%d gatilho=%d ticks=%d agua_viva=%d "
			+ "agua_no_disco=%d agua_pos_load=%d quiet=%s slot_ok=%s cava=%s") % [
				steps, fila_final, fila_no_gatilho, ticks, agua_viva, agua_disco,
				agua_pos_load, str(quiet), str(disk_ok), str(sc["cava"])])


## §5.1 item 10 — **nivelamento no tanque**: a cláusula que a perna 26 não tinha como satisfazer.
## A fila da era da célula nivelava volume sem comparar nível em lugar nenhum, então um tanque
## selado ficava em rampa para sempre. Aqui a caixa é maciça por todo o anel (`_macico`), a água
## entra por cima em três colunas, e a régua é o **nível efetivo** do solver: o maior |Δ| entre
## vizinhos tem de cair abaixo da banda morta, a fila tem de irar, e o volume do mundo não pode
## ter se movido — porque fora do canal (item 17) não há fonte nem dreno, e conservação é o que
## faz a afirmação de planicidade dizer alguma coisa. Medido na sonda do tanque
## (`.tools/_s29_campo_probe_071412.log`): `passos=5 quiet fila=0 perfil=12 11 11 11 11 10 11 10 9
## rem=-4 3 3 3 3 2 3 2 1 molhadas=9 transfers=32 d_mundo=0 espalh=1`.
func _test_nivelamento_no_tanque() -> bool:
	var h: Dictionary = _campo("tanque")
	if not _rodar_sim(h):
		return _check(false, "nivelamento_no_tanque", _signature(
			"sem escoamento nao ha nivel a nivelar: a fila por celula da perna 26 troca volume "
			+ "entre vizinhos sem comparar nivel nenhum, entao 'chato' nao e saida dela"))
	var d: Dictionary = _derrame(h, 3, 3, [0, 1, 2], [1, 1, 1], false)
	if d.is_empty():
		return _check(false, "nivelamento_no_tanque", _signature(
			"a caixa selada de lado=3 rows=3 nao cabe na rocha deste mundo: sem tanque nao ha "
			+ "experimento, e o _acha percorre o mapa inteiro antes de devolver vazio"))
	var ls: int = int(_unid("LEVEL_SUBS"))
	var banda: float = _unid("MIN_DROP_SUB")
	var ok: bool = int(d["derramadas"]) == 3 and bool(d["quiet"]) and int(d["fila"]) == 0 \
			and ls > 0 and int(d["esperado"]) == 3 * ls \
			and int(d["perfil_qtd"]) == int(d["esperado"]) and int(d["d_mundo"]) == 0 \
			and int(d["dropped"]) == 0 and int(d["transfers"]) > 0 and int(d["passos"]) > 0 \
			and banda > 0.0 and int(d["espalh"]) >= 0 and float(d["espalh"]) < banda \
			and int(d["molhadas"]) == 9 and int(d["secas"]) == 0
	return _check(ok, "nivelamento_no_tanque", ("derramadas=%d esperado=%d perfil_qtd=%d "
		+ "d_mundo=%d dropped=%d holding=%d transfers=%d recusas=%d | passos=%d quiet=%s "
		+ "fila=%d pico=%d molhadas=%d secas=%d espalh=%d banda=%.0f | perfil=%s rems=%s") % [
		int(d["derramadas"]), int(d["esperado"]), int(d["perfil_qtd"]), int(d["d_mundo"]),
		int(d["dropped"]), int(d["holding"]), int(d["transfers"]), int(d["recusas"]),
		int(d["passos"]), str(bool(d["quiet"])), int(d["fila"]), int(d["pico"]),
		int(d["molhadas"]), int(d["secas"]), int(d["espalh"]), banda,
		str(d["perfil"]), _rems(h["sim"], d["colunas"])])


## §5.1 item 11 — **controle de renorma**: o resto que o solver hospeda tem de confessar quando a
## coluna dele deixa de existir. O `_aplica` arredonda para o quarto mais próximo e o que não cabe
## em quarto mora em `_acc`; se a coluna é apagada do grid (a lavra do jogador faz exatamente
## isso) e o acumulador não sai pela boca do `subs_dropped`, volume desaparece sem contador — o
## mandato 1 violado em silêncio. A coluna escolhida é a de **maior resto positivo** e o critério é
## o par exato: `dropped` sobe `rem`, `holding` cai `rem`. Testemunha da sonda
## (`.tools/_s29_tanque_probe_060316.log`): `col=(3, 95) rem_antes=3 celulas_apagadas=2 passos=4
## fila=0 d_dropped=3 d_holding=-3`.
func _test_controle_de_renorma() -> bool:
	var h: Dictionary = _campo("renorma")
	if not _rodar_sim(h):
		return _check(false, "controle_de_renorma", _signature(
			"sem o acumulador do escoamento nao ha resto a confessar: o `_acc` e a unica razao "
			+ "pela qual uma coluna tem volume que o grid nao guarda"))
	var o: Dictionary = _orfao(h)
	if o.is_empty():
		return _check(false, "controle_de_renorma", _signature(
			"sem tanque nao ha coluna para apagar (lado=3 rows=3 na rocha deste mundo)"))
	if bool(o.get("sem_resto", false)):
		return _check(false, "controle_de_renorma", ("o tanque irou com resto zero ou negativo em "
			+ "toda coluna do cenario: nao ha huero a confessar, e a ausencia de testemunha e "
			+ "vermelho dela mesma, nao verde por nada a provar | rem_max=%d colunas=%d") % [
			int(o["rem_max"]), (o["colunas"] as Array).size()])
	var ok: bool = int(o["rem_antes"]) > 0 and int(o["apagadas"]) >= 1 \
			and int(o["d_dropped"]) == int(o["rem_antes"]) \
			and int(o["d_holding"]) == -int(o["rem_antes"]) \
			and bool(o["quiet"]) and int(o["fila"]) == 0
	return _check(ok, "controle_de_renorma", ("col=%s rem_antes=%d apagadas=%d d_dropped=%d "
		+ "d_holding=%d passos=%d quiet=%s fila=%d | d_mundo=%d rems=%s") % [
		str(o["col"]), int(o["rem_antes"]), int(o["apagadas"]), int(o["d_dropped"]),
		int(o["d_holding"]), int(o["passos"]), str(bool(o["quiet"])), int(o["fila"]),
		int(o["d_mundo"]), str(o["rems"])])


## §5.1 item 12 — **vaso comunicante**: com uma soleira no meio, os dois lados têm de chegar ao
## mesmo nível **por baixo** dela, e a caixa continua selada. É o item 10 com a geometria que a
## régua de "superfície chata" exige não poder trapacear: uma parede até o tecto daria `espalh`
## grande e a checagem viraria afirmação sobre a parede, não sobre o fluido. A soleira vai de
## `fundo+1` a `fundo+rows-1`, deixando o piso livre — `pilares=6` medidos para `rows=3`.
func _test_vaso_comunicante() -> bool:
	var h: Dictionary = _campo("vaso")
	if not _rodar_sim(h):
		return _check(false, "vaso_comunicante", _signature(
			"sem escoamento nao ha comunicacao entre as duas metades: a soleira e pedra, quem "
			+ "passa por baixo dela e a regra 2 do nivel efetivo"))
	var d: Dictionary = _derrame(h, 3, 3, [0, 1, 2], [2, 2, 2], true)
	if d.is_empty():
		return _check(false, "vaso_comunicante", _signature(
			"a caixa com soleira nao cabe na rocha deste mundo (lado=3 rows=3, pilar na coluna do "
			+ "meio de fundo+1 a fundo+rows-1)"))
	var ls: int = int(_unid("LEVEL_SUBS"))
	var banda: float = _unid("MIN_DROP_SUB")
	var ok: bool = int(d["pilares"]) == 6 and int(d["derramadas"]) == 6 and bool(d["quiet"]) \
			and int(d["fila"]) == 0 and ls > 0 and banda > 0.0 \
			and int(d["perfil_qtd"]) == int(d["esperado"]) and int(d["esperado"]) == 6 * ls \
			and int(d["d_mundo"]) == 0 and int(d["dropped"]) == 0 \
			and int(d["transfers"]) > 0 and int(d["passos"]) > 0 \
			and int(d["espalh"]) >= 0 and float(d["espalh"]) < banda \
			and int(d["molhadas"]) == 9 and int(d["secas"]) == 0
	return _check(ok, "vaso_comunicante", ("pilares=%d derramadas=%d aberta=%d esperado=%d "
		+ "perfil_qtd=%d d_mundo=%d dropped=%d holding=%d | transfers=%d recusas=%d passos=%d "
		+ "quiet=%s fila=%d molhadas=%d secas=%d | espalh=%d banda=%.0f perfil=%s") % [
		int(d["pilares"]), int(d["derramadas"]), int(d["aberta"]), int(d["esperado"]),
		int(d["perfil_qtd"]), int(d["d_mundo"]), int(d["dropped"]), int(d["holding"]),
		int(d["transfers"]), int(d["recusas"]), int(d["passos"]), str(bool(d["quiet"])),
		int(d["fila"]), int(d["molhadas"]), int(d["secas"]),
		int(d["espalh"]), banda, str(d["perfil"])])


## §5.1 item 13 — **o nível tem portador**: a grandeza que a checagem 10 chama de "nível" tem de
## existir nas três bocas ao mesmo tempo, e cada igualdade abaixo é entre **donos diferentes**.
## Não dá para afirmar `nivel_subs == q*SUB + rem` como checagem: é a definição da função
## (`src/world/water_sim.gd:217-219`), e asserir uma definição contra ela mesma é checagem que não
## pode falhar. O que pode falhar é:
## - `LEVEL_SUBS == QUARTERS_PER_BLOCK * SUB` lido de **dois arquivos** — se o grid mudar de
##   quartos sem o solver mudar, a unidade do pedido se parte;
## - `lvlq == bot*Q + q` — o campo compacto contra as duas arrays que o portador expõe;
## - `|nivel - (bot + q/Q)| <= 1e-4` e `|plano - (nivel - WATER_TOP_DROP)| <= 1e-4` — a unidade
##   do pedido contra a célula do grid e contra o plano que a malharia grava;
## - `bot*LEVEL_SUBS + q*SUB + rem == subs` — a grade **mais** o resto contra o nível efetivo;
## - `-SUB < rem < SUB` — o resto cabe numa fração de quarto, senão a conta perdeu um quarto;
## - `celulas_grid == cells` — o grid vê tantas células de água quantas o campo promete.
## E o censo que dá sentido a tudo: tem de existir coluna fracionária **e** coluna com resto, ou a
## régua foi corrida num mundo inteiro em quartos e não mediu o que a perna 29 acrescentou.
func _test_nivel_tem_portador() -> bool:
	var h: Dictionary = _campo("tanque")
	if not _rodar_sim(h):
		return _check(false, "nivel_tem_portador", _signature(
			"sem solver nao ha nivel efetivo: as tres bocas do nivel sao grid, campo e `_acc`, e "
			+ "a terceira so existe porque o escoamento carrega o resto"))
	var d: Dictionary = _derrame(h, 3, 3, [0, 1, 2], [1, 1, 1], false)
	if d.is_empty():
		return _check(false, "nivel_tem_portador", _signature("sem tanque nao ha coluna a conferir"))
	var w: VoxelWorld = h["world"]
	var sim = h["sim"]
	var ls: int = int(_unid("LEVEL_SUBS"))
	var qs: int = int(_unid("SUB"))
	var qd: int = int(_unid("QUARTERS_PER_BLOCK"))
	var drop: float = _unid("WATER_TOP_DROP")
	var colunas: Array = d["colunas"]
	var desf := 0
	var torta := 0
	var banda := 0
	var ident := 0
	var nivel_torto := 0
	var plano_torto := 0
	var molh := 0
	var fracs := 0
	var restos := 0
	for c: Vector2i in colunas:
		var n: Dictionary = _nivel_de(w, sim, c)
		if int(n["lvlq"]) < 0:
			continue
		molh += 1
		var bot: int = int(n["bot"])
		var q: int = int(n["q"])
		if int(n["lvlq"]) != bot * qd + q:
			desf += 1
		if int(n["celulas_grid"]) != int(n["cells"]):
			torta += 1
		if q % qd != 0:
			fracs += 1
		var rem: int = int(n["rem"])
		if rem != 0:
			restos += 1
		if rem <= -qs or rem >= qs:
			banda += 1
		if bot * ls + q * qs + rem != int(n["subs"]):
			ident += 1
		if absf(float(n["nivel"]) - (float(bot) + float(q) / float(qd))) > 0.0001:
			nivel_torto += 1
		if absf(float(n["plano"]) - (float(n["nivel"]) - drop)) > 0.0001:
			plano_torto += 1
	var ok: bool = ls > 0 and qs > 0 and qd > 0 and drop >= 0.0 and ls == qd * qs \
			and molh == 9 and fracs > 0 and restos > 0 \
			and desf == 0 and torta == 0 and banda == 0 and ident == 0 \
			and nivel_torto == 0 and plano_torto == 0
	return _check(ok, "nivel_tem_portador", ("LEVEL_SUBS=%d QUARTERS_PER_BLOCK=%d SUB=%d "
		+ "identidade_unidade=%s drop=%.3f colunas=%d molhadas=%d fracionarias=%d com_resto=%d | "
		+ "fora_do_lvlq=%d celulas_tortas=%d resto_fora_da_banda=%d identidade_torta=%d "
		+ "nivel_fora_do_quarto=%d plano_fora_do_nivel=%d") % [
		ls, qd, qs, str(ls == qd * qs), drop, colunas.size(), molh, fracs, restos,
		desf, torta, banda, ident, nivel_torto, plano_torto])


## §5.1 item 14 — **a superfície move o vértice**: o portador do nível tem de chegar à malha. O
## plano que a checagem 4 da perna 26 procurava (`wy + 1 - recuo`) é o plano de uma coluna cheia;
## com o nível fracionário da perna 29 a lâmina mora em `bot + q/Q - recuo`, e o par abaixo é o
## que distingue os dois mundos: **4** vértices no plano publicado e **zero** no plano antigo.
## Diferente da sonda, aqui o censo é fechado — a sonda cortava em 4 achadas (`achadas >= 4`), o
## que era testemunha de amostra, não de régua; um oitavo colunha fora do plano passaria verde.
## Cada chunk é malhado uma vez. Medido: `q=2 plano=46,380 velho=46,880 n_plano=4 n_velho=0`.
##
## Re-derivado pelo §3.2: o `y` do vértice deixou de ser o plano da COLUNA e passou a ser o do
## CANTO (média das quatro colunas que o tocam, com o teto do piso), então "os quatro no plano
## publicado" deixou de ser a propriedade que a malha tem — e continuar assinando ela era trocar
## o corte por um verde. As três asserções de hoje são as que substituem a mesma promessa com
## dente: existe um grupo de lençol sobre a célula (`sem_quad`), cada um dos quatro vértices bate
## com a altura re-derivada do próprio canto (`cantos_tortos`, 1e-3), e o grupo é único (`ambiguos`).
## A quarta fica como estava: **zero** grupos no plano inteiro antigo, que é a testemunha de que o
## vértice se moveu. Vermelho garantido nos dois sentidos: um mesher aplainado por coluna cai em
## `cantos_tortos`, um que esqueça o `COLOR.r` do plano cai em `sem_quad`.
func _test_superficie_move_vertice() -> bool:
	var h: Dictionary = _campo("tanque")
	var w: VoxelWorld = h.get("world")
	if w == null or not _has_method_in(w, "water_surface_y") \
			or not _has_method_in(w, "water_material"):
		return _check(false, "superficie_move_vertice", _signature(
			"sem o portador publicado nao ha plano a comparar com a malha: `water_surface_y` e a "
			+ "boca do nivel, e o grupo de agua so existe porque o material e o do shader"))
	var d: Dictionary = _derrame(h, 3, 3, [0, 1, 2], [1, 1, 1], false)
	if d.is_empty():
		return _check(false, "superficie_move_vertice", _signature("sem tanque nao ha coluna a espiar"))
	var qd: int = int(_unid("QUARTERS_PER_BLOCK"))
	var colunas: Array = d["colunas"]
	var vistas := 0
	var sem_quad := 0
	var cantos_tortos := 0
	var ambiguos := 0
	var no_plano_velho := 0
	var sem_grupo := 0
	var chunks: Dictionary = {}
	var pior := ""
	var pior_d := 0.0
	var afastamento := 0.0
	for c: Vector2i in colunas:
		var q: int = int(w.water_q_at(c.x, c.y))
		if q <= 0 or qd <= 0 or q % qd == 0:
			continue
		var wy: int = _water_top_exposto(w, c.x, c.y)
		if wy < 0:
			continue
		vistas += 1
		var ch: VoxelChunk = w.chunk_at(Vector3i(c.x, 1, c.y))
		if ch == null:
			sem_grupo += 1
			continue
		# A chave e o proprio chunk, nao uma divisao por constante: o que a regula quer dizer e
		# "cada chunk do cenario e malhado uma vez", e isso so se prova com a identidade dele.
		var key: int = ch.get_instance_id()
		if not chunks.has(key):
			w.build_chunk_mesh(ch)
			chunks[key] = ch.mesh_instance.mesh
		var mesh: Mesh = chunks[key]
		var wi := _water_surface(mesh, w.water_material())
		if wi < 0:
			sem_grupo += 1
			continue
		var velho: float = float(wy) + 1.0 - VoxelWorld.WATER_TOP_DROP
		var g: Dictionary = _quad_de_topo(mesh, wi, c)
		if int(g["grupos"]) != 1:
			if int(g["grupos"]) == 0:
				sem_quad += 1
			else:
				ambiguos += 1
			pior = "col=%s q=%d grupos=%d" % [str(c), q, int(g["grupos"])]
		else:
			var canto: Dictionary = g["canto"]
			var soma := 0.0
			for dx in 2:
				for dz in 2:
					var ref: float = _canto_de_agua(w, c.x + dx, c.y + dz)
					var lido: float = float(canto[Vector2i(dx, dz)])
					soma += lido
					var desvio: float = absf(lido - ref)
					if desvio > 0.001:
						cantos_tortos += 1
						if desvio > pior_d:
							pior_d = desvio
							pior = "col=%s q=%d canto=%d,%d lido=%.3f ref=%.3f" % [
								str(c), q, dx, dz, lido, ref]
			var plano: float = float(w.water_surface_y(c.x, c.y))
			afastamento = maxf(afastamento, absf(soma / 4.0 - plano))
		if int(_quad_no_plano(mesh, wi, c, velho)["n"]) != 0:
			no_plano_velho += 1
	var ok: bool = vistas > 0 and sem_quad == 0 and cantos_tortos == 0 and ambiguos == 0 \
			and no_plano_velho == 0 and sem_grupo == 0 and qd > 0
	return _check(ok, "superficie_move_vertice", ("colunas_frac_expostas=%d sem_quad_no_canto=%d "
		+ "cantos_tortos=%d grupos_ambiguos=%d quad_no_plano_antigo=%d chunks_malhados=%d "
		+ "sem_grupo=%d recuo=%.3f afastamento_max=%.3f | pior=%s") % [
		vistas, sem_quad, cantos_tortos, ambiguos, no_plano_velho, chunks.size(), sem_grupo,
		float(VoxelWorld.WATER_TOP_DROP), afastamento, pior if pior != "" else "-"])


## §5.1 item 15 — **a correnteza medida**: o `COLOR.a` da água é o portador da velocidade, e o
## portador tem de concordar com o gerador em todo o mapa, não numa amostra. Três asserções e um
## censo: magnitude contra `flow_at`, direção contra `downstream_of`, e **zero fora do canal** (a
## cláusula que impede a barranca de parecer rio). A quarta é a identidade do canto: o vértice do
## quad é a **média** das quatro células que o cercam, senão o advectar do shader abre emenda entre
## dois quads vizinhos — o #68 da perna 26, que aqui vira régua em vez de nota. Medido na sonda do
## campo (`.tools/_s29_campo_probe_071412.log`): `canal=1540 desvio_max=0,000000
## direcao_torta=0 fora_do_canal_nao_zero=0 max_abs=1,0000` e `CANTO amostras=1849
## pior_desvio=0,00000000`. Os cantos são amostrados de 3 em 3 colunas pelo custo: o censo
## completo das 16 384 × 4 leituras × 2 portadores não cabe num gate serial com os outros dezoito.
func _test_correnteze_medida() -> bool:
	var h: Dictionary = _h_geo
	var w: VoxelWorld = h.get("world")
	if w == null or not _has_method_in(w, "water_cell_vel") \
			or not _has_method_in(w, "water_corner_vel"):
		return _check(false, "correnteze_medida", _signature(
			"sem o portador de velocidade no mundo nao ha com o que comparar `flow_at`: o "
			+ "portador e o que o shader advecta, o gerador e o que o define"))
	var g: Variant = _gen(h)
	if not _has_method_in(g, "downstream_of") or not _has_method_in(g, "flow_at"):
		return _check(false, "correnteze_medida", _signature(
			"a fonte da correnteza nao existe nesta arvore (downstream_of/flow_at no gerador)"))
	var canal := 0
	var sem_down_com_flow := 0
	var fora_nao_zero := 0
	var direcao_torta := 0
	var paradas := 0
	var lidas := 0
	var desvio_mag := 0.0
	var max_abs := 0.0
	for z in VoxelConfig.world_size_z():
		for x in VoxelConfig.world_size_x():
			var v: Vector2 = w.water_cell_vel(x, z)
			var f: float = float(g.flow_at(x, z))
			var dxi: Vector2i = g.downstream_of(x, z)
			lidas += 1
			max_abs = maxf(max_abs, v.length())
			if dxi.x < 0:
				if f > 0.0:
					sem_down_com_flow += 1
				if v.length() > 0.0001:
					fora_nao_zero += 1
				continue
			canal += 1
			desvio_mag = maxf(desvio_mag, absf(v.length() - f))
			if f > 0.0 and v.length() <= 0.0001:
				paradas += 1
			var esperado := Vector2(float(dxi.x - x), float(dxi.y - z)).normalized()
			if esperado.distance_to(v.normalized()) > 0.0001:
				direcao_torta += 1
	var pior_canto := 0.0
	var cantos := 0
	for z in range(0, VoxelConfig.world_size_z(), 3):
		for x in range(0, VoxelConfig.world_size_x(), 3):
			var soma := Vector2.ZERO
			var n := 0
			for dz in 2:
				for dx in 2:
					var cx: int = x - 1 + dx
					var cz: int = z - 1 + dz
					if VoxelConfig.in_world_bounds(Vector3i(cx, 0, cz)):
						soma += w.water_cell_vel(cx, cz)
						n += 1
			if n == 0:
				continue
			var media := soma / float(n)
			pior_canto = maxf(pior_canto, media.distance_to(w.water_corner_vel(x, z)))
			cantos += 1
	var n_cols: int = VoxelConfig.world_size_x() * VoxelConfig.world_size_z()
	var ok: bool = canal > 0 and cantos > 0 and lidas == n_cols \
			and sem_down_com_flow == 0 and fora_nao_zero == 0 \
			and direcao_torta == 0 and desvio_mag <= 0.001 and pior_canto <= 0.001 and max_abs > 0.0
	return _check(ok, "correnteze_medida", ("colunas_lidas=%d mapa=%d canal=%d "
		+ "flow_sem_downstream=%d fora_do_canal_nao_zero=%d direcao_torta=%d desvio_max=%.6f | "
		+ "cantos=%d pior_canto=%.8f max_abs=%.4f paradas=%d") % [
		lidas, n_cols, canal, sem_down_com_flow, fora_nao_zero, direcao_torta, desvio_mag,
		cantos, pior_canto, max_abs, paradas])


## §5.1 item 16 — **o orçamento do nivelamento**: a pergunta que a perna 24 abriu e a perna 26
## deixou pela metade. O teto do escoamento é em **escritas de célula**, e com nível fracionário uma
## coluna pode subir um quarto sem trocar voxel nenhum — então `FLOW_PER_TICK` sozinho não limitaria
## nada se o passo examinasse colunas sem conta: quem segura a leitura é `MAX_COLS_PER_TICK`. A
## régua lê os dois máximos correntes do `stats()` **depois** do dreno (a lição do #61, aplicada no
## gate desta perna e não adiada) e o cenário é o lote largo: 13 colunas derramadas numa caixa
## 5×4, com malha paga pelo caminho do produto a cada passo. Medido:
## `.tools/_s29_campo_probe_071412.log` → `orcamento ... passos=9 quiet fila=0 pico=12 worst_ms=14,06
## frames=69 perfil_qtd=416 esperado=416 d_mundo=0 recusas=75`.
func _test_orcamento_do_nivelamento() -> bool:
	var h: Dictionary = _campo("orcamento")
	var w: VoxelWorld = h.get("world")
	if w == null or not _rodar_sim(h):
		return _check(false, "orcamento_do_nivelamento", _signature("sem harness nao ha lote a cobrar"))
	var d: Dictionary = _derrame(h, 5, 4, range(0, 25, 2), [], false)
	if d.is_empty():
		return _check(false, "orcamento_do_nivelamento", _signature(
			"a caixa de lado=5 rows=4 nao cabe na rocha: sem lote de 25 colunas o teto de colunas "
			+ "examinadas nao tem o que limitar"))
	var st: Dictionary = d["st"]
	var faltam: int = 2 - _keys_in(st, ["worst_writes", "worst_cols"])
	var fpt: float = _unid("FLOW_PER_TICK")
	var mcpt: float = _unid("MAX_COLS_PER_TICK")
	# As peças do teto lidas DEPOIS do dreno: `mesh_frame_worst()` é máximo corrente, e montar o
	# teto com uma amostra de antes do lote é a assimetria do #61.
	var pecas: Dictionary = {}
	if _has_method_in(w, "mesh_frame_worst"):
		var raw = w.call("mesh_frame_worst")
		if raw is Dictionary:
			pecas = raw
	var teto_us := _scr_const(WORLD_PATH, "MESH_FRAME_BUDGET_US")
	var teto_dreno := (teto_us / 1000.0) + float(pecas.get("level_us", 0)) / 1000.0 \
			+ float(pecas.get("scan_us", 0)) / 1000.0 + float(pecas.get("commit_us", 0)) / 1000.0
	var worst := maxf(float(d["worst_ms"]), float(pecas.get("frame_us", 0)) / 1000.0)
	var ok: bool = faltam == 0 and fpt > 0.0 and mcpt > 0.0 and teto_us > 0.0 \
			and int(st.get("worst_writes", 1 << 30)) <= int(fpt) \
			and int(st.get("worst_cols", 1 << 30)) <= int(mcpt) \
			and int(d["pico"]) <= int(fpt) and bool(d["quiet"]) and int(d["fila"]) == 0 \
			and int(d["passos"]) > 0 and int(d["frames"]) > 0 \
			and int(d["perfil_qtd"]) == int(d["esperado"]) and int(d["d_mundo"]) == 0 \
			and worst <= HITCH_WINDOW_MS
	return _check(ok, "orcamento_do_nivelamento", ("worst_writes=%d teto_escritas=%.0f "
		+ "worst_cols=%d teto_colunas=%.0f pico=%d chaves_faltando=%d passos=%d frames=%d | "
		+ "quiet=%s fila=%d perfil_qtd=%d esperado=%d d_mundo=%d recusas=%d retomas=%d | "
		+ "worst_frame_ms=%.2f teto_dreno_ms=%.2f janela_hitch=%.2f") % [
		int(st.get("worst_writes", -1)), fpt, int(st.get("worst_cols", -1)), mcpt,
		int(d["pico"]), faltam, int(d["passos"]), int(d["frames"]),
		str(bool(d["quiet"])), int(d["fila"]), int(d["perfil_qtd"]), int(d["esperado"]),
		int(d["d_mundo"]), int(d["recusas"]), int(d["retomas"]),
		worst, teto_dreno, HITCH_WINDOW_MS])


## §5.1 item 17 — **fonte e sorvedouro só no canal**: a regra 4 é condição de contorno do trajeto,
## não sede da coluna. Numa caixa selada fora do traçado não há alvo — `_alvo_q` devolve a
## sentinela e `alvo_de` publica −1 — e portanto `source_subs` e `drain_subs` têm de sair **zero**:
## o balanço do tanque fecha por conservação, que é justamente o que faz o `d_mundo == 0` do item
## 10 dizer alguma coisa. Se a regra 4 vazasse para fora do canal, o tanque encheria do nada e a
## régua de planicidade passaria verde num mundo que cria água. Medido no tanque: `d_mundo=0`,
## `transfers=32`, e o censo do mapa (`_s29_campo_probe_071412.log` → CONTA) com as 3 584 colunas
## molhadas do boot fechando em quartos sem resto.
func _test_fonte_e_sorvedouro() -> bool:
	var h: Dictionary = _campo("tanque")
	if not _rodar_sim(h):
		return _check(false, "fonte_e_sorvedouro", _signature(
			"sem o contador da regra 4 nao ha como dizer que o tanque nao ganhou agua do nada: "
			+ "`source_subs`/`drain_subs` sao a boca e o ralo do canal, e fora dele os dois zero"))
	var d: Dictionary = _derrame(h, 3, 3, [0, 1, 2], [1, 1, 1], false)
	if d.is_empty():
		return _check(false, "fonte_e_sorvedouro", _signature("sem tanque nao ha contorno a negar"))
	var sim = h["sim"]
	var colunas: Array = d["colunas"]
	var com_alvo := 0
	var sem_alvo := 0
	for c: Vector2i in colunas:
		if int(sim.call("alvo_de", c.x, c.y)) >= 0:
			com_alvo += 1
		else:
			sem_alvo += 1
	var ok: bool = int(d["fonte"]) == 0 and int(d["dreno"]) == 0 and int(d["d_mundo"]) == 0 \
			and int(d["transfers"]) > 0 and int(d["molhadas"]) == 9 and com_alvo == 0 \
			and sem_alvo == 9 and bool(d["quiet"])
	return _check(ok, "fonte_e_sorvedouro", ("alvo_de>=0=%d alvo_de=-1=%d fonte_subs=%d "
		+ "dreno_subs=%d d_mundo=%d transfers=%d recusas=%d molhadas=%d | quiet=%s fila=%d "
		+ "esperado=%d perfil_qtd=%d") % [
		com_alvo, sem_alvo, int(d["fonte"]), int(d["dreno"]), int(d["d_mundo"]),
		int(d["transfers"]), int(d["recusas"]), int(d["molhadas"]),
		str(bool(d["quiet"])), int(d["fila"]), int(d["esperado"]), int(d["perfil_qtd"])])


## §5.1 item 18 — **campo e projeção**: o campo de nível tem de ser reconstruível a partir do grid
## sem mover o volume do mundo, e é exatamente aí que a perna 29 achou o defeito de produção que
## esta folha corrige. O `water_rebuild()` anterior convertia a célula de topo reservada de cada
## coluna em fluido toda vez que era chamado — ou seja, a cada `generate` e a cada `apply_edits`,
## que é o caminho do save/load — e o `volume_q` subia sem que ninguém tivesse derramado nada. A
## régua é o par: o `volume_q` **antes e depois** de um rebuild manual, na mesma árvore, mais a
## conta de campo×grid sobre as 16 384 colunas. Os demais números são o contrato de publicação:
## `cols_read` cresce exatamente o tamanho do mapa (a contagem é **cumulativa**, por isso a
## diferença e não o valor), `rebuild_us` dentro do teto de 200 ms do §3.6, e `ready` verdadeiro.
func _test_campo_e_projecao() -> bool:
	var h: Dictionary = _h_geo
	var w: VoxelWorld = h.get("world")
	if w == null or not _has_method_in(w, "water_rebuild"):
		return _check(false, "campo_e_projecao", _signature(
			"sem o portador reconstruivel nao ha o que medir: o campo e derivado do grid e o "
			+ "rebuild e a unica vez que a projecao se refaz inteira"))
	var sim = h.get("sim")
	if sim == null:
		return _check(false, "campo_e_projecao", _signature(
			"sem solver nao ha resto a contar: a conta do campo e grid x campo, e o `rem_at` e a "
			+ "metade do campo que so o escoamento escreve"))
	var d0: Dictionary = w.water_diagnostics()
	var faltam: int = FIELD_STATS.size() - _keys_in(d0, FIELD_STATS)
	var n_cols: int = VoxelConfig.world_size_x() * VoxelConfig.world_size_z()
	var lidos_antes := int(d0.get("cols_read", -1))
	var volume_antes := int(d0.get("volume_q", -1))
	var t0: int = Time.get_ticks_usec()
	w.water_rebuild()
	var us: int = Time.get_ticks_usec() - t0
	var d1: Dictionary = w.water_diagnostics()
	var qd: int = int(_unid("QUARTERS_PER_BLOCK"))
	var desf := 0
	var grid_sem_campo := 0
	var celulas_tortas := 0
	var fracs := 0
	var restos := 0
	var molh := 0
	var celulas_grid := 0
	for z in VoxelConfig.world_size_z():
		for x in VoxelConfig.world_size_x():
			var lvlq: int = int(w.water_lvlq(x, z))
			if lvlq >= 0:
				molh += 1
				var bot: int = int(w.water_bot_at(x, z))
				var q: int = int(w.water_q_at(x, z))
				var cells: int = int(w.water_cells_at(x, z))
				var grade: int = _celulas_de_agua(w, Vector2i(x, z), bot, cells)
				if lvlq != bot * qd + q:
					desf += 1
				if grade != cells:
					celulas_tortas += 1
				if qd > 0 and q % qd != 0:
					fracs += 1
				if int(w.water_q_at(x, z)) > 0 and int(sim.call("rem_at", x, z)) != 0:
					restos += 1
				celulas_grid += grade
			elif _water_top(w, x, z) >= 0:
				grid_sem_campo += 1
	var volume_depois := int(d1.get("volume_q", -1))
	var lidos_depois := int(d1.get("cols_read", -1))
	var ok: bool = faltam == 0 and bool(d1.get("ready", false)) and qd > 0 and n_cols > 0 \
			and lidos_antes >= 0 and (lidos_depois - lidos_antes) == n_cols \
			and volume_antes >= 0 and volume_depois == volume_antes \
			and int(d1.get("rebuild_us", 1 << 30)) <= 200000 and us <= 400000 \
			and molh > 0 and desf == 0 and grid_sem_campo == 0 and celulas_tortas == 0 \
			and fracs == 0 and restos == 0
	return _check(ok, "campo_e_projecao", ("chave_faltando=%d ready=%s wet_cols=%d "
		+ "campo=%d volume_antes=%d volume_depois=%d | cols_read=%d->%d delta_esperado=%d "
		+ "rebuild_us=%d medido_us=%d | desfazadas=%d grid_sem_campo=%d celulas_tortas=%d "
		+ "celulas_do_grid=%d fracionarias=%d com_resto=%d") % [
		faltam, str(bool(d1.get("ready", false))), int(d1.get("wet_cols", -1)), molh,
		volume_antes, volume_depois, lidos_antes, lidos_depois, n_cols,
		int(d1.get("rebuild_us", -1)), us, desf, grid_sem_campo, celulas_tortas,
		celulas_grid, fracs, restos])


## §5.1 item 19 — **a boca do rio é mais larga que a cabeça**, na unidade do pedido (colunas de
## canal na perpendicular à correnteza) e **nas duas pontas nomeadas**. A régua antiga medía a
## seção mais larga em qualquer ponto do traçado e chamava aquilo de "cabeça": com 249 células em
## cascata, a maior seção do mundo inteiro entrava na média da cabeça e a checagem passava verde
## sem que a boca existisse. Aqui as duas pontas são as duas pontas — `thalweg_columns()` devolve
## **nascente → boca** e a média de cabeça é dos primeiros 24 índices, a de boca dos últimos 24,
## com a faixa de índice impressa para a linha FALHA dizer onde olhou. Medido na sonda do campo
## (`.tools/_s29_campo_probe_071412.log`): `LARGURA n=249 media=9,69 min=1 max=33 mediana=8` e
## `LARGURA_PONTAS cabeca_media=1,96 cabeca_min=1 cabeca_max=20 fim_media=13,33 fim_min=2
## fim_max=30 ultimo=6` — a diferença é das pontas, não do máximo global.
func _test_boca_do_rio_mais_larga() -> bool:
	var h: Dictionary = _h_geo
	var g: Variant = _gen(h)
	var leito: Dictionary = _leito(h)
	if leito.is_empty():
		return _check(false, "boca_do_rio_mais_larga", _signature(
			"sem thalweg_columns() nao ha onde medir secao: a checagem mede colunas de canal na "
			+ "perpendicular ao fluxo, e sem fio ordenado nao existe 'cabeça' nem 'boca'"))
	var ordem: Array = _leito_lista(h)
	if ordem.is_empty():
		return _check(false, "boca_do_rio_mais_larga", _signature(
			"`thalweg_columns()` existe mas devolve vazio ou fora de ordem: a ordem nascente->boca "
			+ "e o que da sentido as duas pontas nomeadas"))
	var larguras: Array[int] = []
	for c: Vector2i in ordem:
		larguras.append(_secao_canal(g, c, 32))
	var n := larguras.size()
	var ni: int = mini(24, n)
	var nf: int = mini(24, n)
	var soma_ini := 0
	var min_ini := 1 << 30
	var max_ini := -1
	for k in ni:
		soma_ini += larguras[k]
		min_ini = mini(min_ini, larguras[k])
		max_ini = maxi(max_ini, larguras[k])
	var soma_fim := 0
	var min_fim := 1 << 30
	var max_fim := -1
	for k in range(n - nf, n):
		soma_fim += larguras[k]
		min_fim = mini(min_fim, larguras[k])
		max_fim = maxi(max_fim, larguras[k])
	var soma := 0
	var minimo := 1 << 30
	var maximo := -1
	for k in n:
		soma += larguras[k]
		minimo = mini(minimo, larguras[k])
		maximo = maxi(maximo, larguras[k])
	var cabeca := float(soma_ini) / float(maxi(ni, 1))
	var boca := float(soma_fim) / float(maxi(nf, 1))
	var ok: bool = n == leito.size() and n > 2 * ni and cabeca >= 1.0 and min_ini >= 1 \
			and boca > cabeca and boca >= 6.0 and float(soma) / float(maxi(n, 1)) >= 6.0
	return _check(ok, "boca_do_rio_mais_larga", ("secoes=%d conjunto_leito=%d media=%.2f "
		+ "min=%d max=%d | cabeca[0..%d] media=%.2f min=%d max=%d fim[%d..%d] media=%.2f "
		+ "min=%d max=%d | razao=%.2f") % [
		n, leito.size(), float(soma) / float(maxi(n, 1)), minimo, maximo,
		ni - 1, cabeca, min_ini, max_ini, n - nf, n - 1, boca, min_fim, max_fim,
		boca / maxf(cabeca, 0.001)])


# ------------------------------------------------------- censo da lâmina (itens 20→23)


## Um histograma legível na linha de testemunha. Existe porque as quatro checagens abaixo colhem
## distribuições (saltos de quarto, Δy por canto) e a régua que a casa cobra é o número que decide
## o veredito **e** a forma dele: `internas=0` sem o histograma do salto não diria se a parede sumiu
## porque o pano soldou ou porque a malha não existe.
func _hist_str(d: Dictionary) -> String:
	if d.is_empty():
		return "-"
	var ks: Array = d.keys()
	ks.sort()
	var s := ""
	for k in ks:
		s += "%s:%d " % [str(k), int(d[k])]
	return s.strip_edges()


## Níveis distintos, degraus e o maior salto de uma série de alturas lida **ao longo do fio**. A
## unidade do degrau é o índice consecutivo do talvegue porque só ali "degrau" quer dizer alguma
## coisa na correnteza: duas colunas fora do fio não são vizinhas de fluxo.
func _perfil_serie(vals: Array) -> Dictionary:
	var distinct: Dictionary = {}
	var degraus := 0
	var maior := 0.0
	for i in vals.size():
		distinct[snappedf(float(vals[i]), 0.001)] = true
		if i > 0:
			var d: float = absf(float(vals[i]) - float(vals[i - 1]))
			if d > 0.001:
				degraus += 1
			maior = maxf(maior, d)
	return {"n": vals.size(), "distintos": distinct.size(), "degraus": degraus, "maior": maior}


## O censo das quatro checagens, colhido uma vez sobre a malha do mundo inteiro do harness. Vazio =
## a peça de campo não existe nesta árvore, e quem chama traduz vazio em **ausência nomeada** com
## `_signature()`: "não há parede interna" saída de um mesh inexistente é a forma como uma checagem
## verde por ausência engana (a mesma classe do #38 e do #44 — testemunha que vira constante).
func _censo_da_lamina() -> Dictionary:
	if _lamina_pronto:
		return _lamina
	_lamina_pronto = true
	_lamina = {}
	var w: Variant = _h_geo.get("world")
	if w == null or not _has_method_in(w, "water_lvlq") \
			or not _has_method_in(w, "generate_meshes_all") \
			or not _has_method_in(w, "water_material"):
		return _lamina
	var ww: VoxelWorld = w as VoxelWorld
	# No harness nenhum chunk foi malhado antes daqui, então `VoxelChunk.dirty` (voxel_chunk.gd:11)
	# está em true nos 64 e `generate_meshes_all()` cobre o mundo inteiro. É o que a checagem 21
	# exige: um canto só é testemunha de partilha se os DOIS chunks que o tocam foram malhados, e
	# malhar só o chunk da célula amostrada deixaria a solda da borda invisível — que é justamente
	# onde um cache por célula pararia (dossie 29 §3.2).
	ww.generate_meshes_all()
	var mat: Material = ww.water_material()
	var verts := PackedVector3Array()
	var cols := PackedColorArray()
	var norms := PackedVector3Array()
	var chunks_lidos := 0
	var sem_malha := 0
	for key in ww.chunks:
		var c: VoxelChunk = ww.chunks[key]
		chunks_lidos += 1
		var m: Mesh = null
		if c.mesh_instance != null:
			m = c.mesh_instance.mesh
		if m == null:
			sem_malha += 1
			continue
		var wi: int = _water_surface(m, mat)
		if wi < 0:
			continue
		var arr: Array = m.surface_get_arrays(wi)
		# Os quatro vértices por face (`_emit_face`) valem também na concatenação: cada surface de
		# água tem um múltiplo de 4, então o agrupamento por `g * 4` continua sendo o grupo de face
		# mesmo com os 64 chunks emendados num array só. As posições são globais em XZ (sem offset
		# de chunk), e é por isso que a chave de canto do chunk A e a do chunk B coincidem.
		verts.append_array(arr[Mesh.ARRAY_VERTEX])
		cols.append_array(arr[Mesh.ARRAY_COLOR])
		norms.append_array(arr[Mesh.ARRAY_NORMAL])
	var laterais := 0
	var internas := 0
	var borda := 0
	var secas := 0
	var tortas := 0
	var topo_grupos := 0
	var norm_tortas := 0
	var inclinados := 0
	var salto_hist: Dictionary = {}
	var topo_por_cela: Dictionary = {}
	for g in int(verts.size()) / 4:
		var i0: int = g * 4
		if cols[i0].b > 0.5:
			# A saia lateral tem DOIS cantos de grade, não quatro: os vértices de cima e os de baixo
			# partilham a mesma aresta. As duas colunas do par saem do eixo da aresta — x constante
			# em X significa células X-1 e X, z constante em Z significa Z-1 e Z. Assumir isso sem
			# conferir é o que faria a checagem contar "dentro do rio" uma face que não é paralela a
			# nenhum eixo, daí o contador `tortas` asserrado em zero.
			var xs: Array = []
			var zs: Array = []
			for k in 4:
				var rx: int = int(round(verts[i0 + k].x))
				var rz: int = int(round(verts[i0 + k].z))
				if not xs.has(rx):
					xs.append(rx)
				if not zs.has(rz):
					zs.append(rz)
			var a := Vector2i(-1, -1)
			var b := Vector2i(-1, -1)
			if xs.size() == 1 and zs.size() == 2:
				a = Vector2i(int(xs[0]) - 1, mini(int(zs[0]), int(zs[1])))
				b = Vector2i(int(xs[0]), mini(int(zs[0]), int(zs[1])))
			elif zs.size() == 1 and xs.size() == 2:
				a = Vector2i(mini(int(xs[0]), int(xs[1])), int(zs[0]) - 1)
				b = Vector2i(mini(int(xs[0]), int(xs[1])), int(zs[0]))
			else:
				tortas += 1
				continue
			var la: int = ww.water_lvlq(a.x, a.y)
			var lb: int = ww.water_lvlq(b.x, b.y)
			laterais += 1
			if la >= 0 and lb >= 0:
				internas += 1
				var s: int = absi(la - lb)
				salto_hist[s] = int(salto_hist.get(s, 0)) + 1
			elif la >= 0 or lb >= 0:
				borda += 1
			else:
				secas += 1
			continue
		if cols[i0].r <= 0.0:
			continue
		topo_grupos += 1
		var soma_y := 0.0
		var minx := 1 << 30
		var minz := 1 << 30
		for k in 4:
			var v: Vector3 = verts[i0 + k]
			soma_y += v.y
			minx = mini(minx, int(round(v.x)))
			minz = mini(minz, int(round(v.z)))
		# A média dos quatro cantos é "o plano" desta coluna para a checagem 23: depois do corte o
		# quad de topo não é mais planar, e chamar de plano a média é o que permite comparar com a
		# leitura do voxel sem fingir que os quatro ainda são iguais.
		topo_por_cela[Vector2i(minx, minz)] = soma_y / 4.0
		var cr: Vector3 = (verts[i0 + 2] - verts[i0]).cross(verts[i0 + 3] - verts[i0 + 1])
		var an: Vector3 = Vector3.ZERO
		if cr.length_squared() > 1e-12:
			an = cr.normalized()
		if an.y < 0.0:
			an = -an
		for k in 4:
			if norms[i0 + k].distance_to(an) > 0.01:
				norm_tortas += 1
				break
		if norms[i0].y < 0.999:
			inclinados += 1
	var cantos: Dictionary = {}
	for i in verts.size():
		if cols[i].r <= 0.0:
			continue
		var ck := Vector2i(int(round(verts[i].x)), int(round(verts[i].z)))
		if not cantos.has(ck):
			cantos[ck] = [verts[i].y, verts[i].y, 1]
			continue
		var cc: Array = cantos[ck]
		cantos[ck] = [minf(float(cc[0]), verts[i].y), maxf(float(cc[1]), verts[i].y),
			int(cc[2]) + 1]
	var com_partilha := 0
	var max_dy := 0.0
	var dy_hist: Dictionary = {}
	for ck in cantos:
		var cc2: Array = cantos[ck]
		if int(cc2[2]) < 2:
			continue
		com_partilha += 1
		var dy: float = float(cc2[1]) - float(cc2[0])
		max_dy = maxf(max_dy, dy)
		var bit: int = int(round(dy * 100.0))
		dy_hist[bit] = int(dy_hist.get(bit, 0)) + 1
	# O lado do campo, na unidade **par coluna × direção horizontal**: é o denominador da checagem
	# 20, e a razão de ele ser lido aqui e não suposto é que os 970 do censo do dossiê (§3.3) são
	# desta unidade enquanto as 136 paredes são da unidade do mesh. As duas grandezas andam juntas
	# na mesma linha justamente para ninguém igualar o que tem unidades diferentes.
	var campo_molhadas := 0
	var campo_terra := 0
	var campo_pares := 0
	var campo_hist: Dictionary = {}
	for x in VoxelConfig.world_size_x():
		for z in VoxelConfig.world_size_z():
			var lq: int = ww.water_lvlq(x, z)
			if lq < 0:
				continue
			campo_molhadas += 1
			var topo: int = ww.water_bot_at(x, z) + ww.water_cells_at(x, z) - 1
			for d: Vector2i in VIZINHOS:
				var ln: int = ww.water_lvlq(x + d.x, z + d.y)
				if ln < 0:
					campo_terra += 1
				elif ln < (topo + 1) * VoxelWorld.QUARTERS_PER_BLOCK:
					campo_pares += 1
					var s2: int = absi(lq - ln)
					campo_hist[s2] = int(campo_hist.get(s2, 0)) + 1
	_lamina = {"chunks": chunks_lidos, "sem_malha": sem_malha, "vertices": verts.size(),
		"laterais": laterais, "internas": internas, "borda": borda, "secas": secas, "tortas": tortas,
		"salto_hist": salto_hist, "topo_grupos": topo_grupos, "norm_tortas": norm_tortas,
		"inclinados": inclinados, "topo_por_cela": topo_por_cela, "cantos": cantos.size(),
		"com_partilha": com_partilha, "max_dy": max_dy, "dy_hist": dy_hist,
		"campo_molhadas": campo_molhadas, "campo_terra": campo_terra,
		"campo_pares": campo_pares, "campo_hist": campo_hist}
	return _lamina


## §5.1 item 20 — **nenhuma face lateral entre duas colunas molhadas**. A premissa que a checagem
## paga é a do §3.3: o pano contínuo da lâmina sela a fronteira molhada, então a parede do degrau
## deixa de existir no mesh. Quem decide é `paredes_internas_no_mesh`, na unidade **grupo de face**
## (4 vértices com `COLOR.b > 0,5`), e `laterais > 0` é o controle positivo: sem ele o zero seria
## verdade porque não há malha nenhuma. `paredes_na_seca` é o inverso do mesmo par — aresta que o
## mesh desenhou sem água de nenhum lado — e a contagem **alinhadas_tortas** cobre o risco de a
## chave de célula ser recuperada torto, que é o que transformaria "zero internas" em artefato do
## censo e não do mesh. O `campo_pares` sai impresso ao lado como denominador e a `borda` sai
## impressa sem asserção — dos 970 pares do campo, quantos chegam ao mesh é outra grandeza (o ramo
## `nb != AIR` come os que têm sólido na altura da célula), e igualar as duas seria o #28 escrito
## por esta perna.
func _test_lamina_sem_parede_interna() -> bool:
	var cen: Dictionary = _censo_da_lamina()
	if cen.is_empty():
		return _check(false, "lamina_sem_parede_interna", _signature(
			"sem a malha do mundo inteiro nao ha o que censar: a checagem julga FACES DE AGUA no "
			+ "mesh, nao pares de coluna no campo"))
	var ok: bool = int(cen["tortas"]) == 0 and int(cen["laterais"]) > 0 \
			and int(cen["internas"]) == 0 and int(cen["secas"]) == 0
	return _check(ok, "lamina_sem_parede_interna", (
		"pares_degrau_no_campo=%d %s | no_mesh laterais=%d paredes_internas=%d "
		+ "salto_interno=%s paredes_na_borda=%d paredes_na_seca=%d alinhadas_tortas=%d | "
		+ "campo molhadas=%d terra=%d | chunks=%d sem_malha=%d vertices=%d") % [
		int(cen["campo_pares"]), _hist_str(cen["campo_hist"]), int(cen["laterais"]),
		int(cen["internas"]), _hist_str(cen["salto_hist"]), int(cen["borda"]),
		int(cen["secas"]), int(cen["tortas"]), int(cen["campo_molhadas"]), int(cen["campo_terra"]),
		int(cen["chunks"]), int(cen["sem_malha"]), int(cen["vertices"])])


## §5.1 item 21 — **um canto, uma altura**. A premissa é identidade de função, não esperança: as
## células que tocam o mesmo canto de grade leem o MESMO número do cache de canto (§3.2), então o
## Δy entre vértices que coincidem em XZ é zero porque vem da mesma leitura. É a cláusula que paga
## o medo registrado em `voxel_world.gd:893-894` — suprimir a parede do degrau abriria uma janela
## para dentro do oceano se os dois cantos compartilhados discordassem. Agrupa por **canto** e não
## por quad: contar por quad daria quatro cantos por topo e a partilha nunca apareceria (a
## grandeza `com_partilha >= 1` é o controle positivo exatamente por isso).
func _test_canto_com_partilha() -> bool:
	var cen: Dictionary = _censo_da_lamina()
	if cen.is_empty():
		return _check(false, "canto_com_partilha", _signature(
			"sem malha nao existe canto: a checagem agrupa vertices de topo por (round(x),round(z)) "
			+ "e mede o maximo de |dy| dentro de cada chave"))
	var ok: bool = int(cen["cantos"]) > 0 and int(cen["com_partilha"]) >= 1 \
			and float(cen["max_dy"]) <= 0.0001
	return _check(ok, "canto_com_partilha", (
		"cantos_no_mesh=%d com_partilha=%d max_diferenca_dy=%.3f dy_hist=%s | grupos_topo=%d "
		+ "laterais=%d vertices=%d") % [
		int(cen["cantos"]), int(cen["com_partilha"]), float(cen["max_dy"]),
		_hist_str(cen["dy_hist"]), int(cen["topo_grupos"]), int(cen["laterais"]),
		int(cen["vertices"])])


## §5.1 item 22 — **a normal gravada é a do quad**. A premissa: depois do corte o quad de topo não
## é planar, e uma normal de face (`Vector3(n)`, `voxel_world.gd:1484`) desenharia uma tampa plana
## sobre um lençol inclinado — o shader então perturbaria uma mentira. Quem decide é a combinação:
## `normais_tortas == 0` (a normal guardada bate com `cross(v2-v0, v3-v1)` do próprio quad) **e**
## `inclinados > 0` (existe pelo menos um quad realmente inclinado, senão o primeiro é verde sobre
## um conjunto vazio). Hoje os dois são `tortas=0` e `inclinados=0`: o veredito vem do segundo.
func _test_normal_segue_o_declive() -> bool:
	var cen: Dictionary = _censo_da_lamina()
	if cen.is_empty():
		return _check(false, "normal_segue_o_declive", _signature(
			"sem malha nao ha normal lida: a checagem recomputa cross(v2-v0,v3-v1) de cada grupo de "
			+ "topo e compara com ARRAY_NORMAL"))
	var ok: bool = int(cen["topo_grupos"]) > 0 and int(cen["norm_tortas"]) == 0 \
			and int(cen["inclinados"]) > 0
	return _check(ok, "normal_segue_o_declive", (
		"grupos_topo=%d normais_tortas=%d inclinados=%d | vertices=%d chunks=%d") % [
		int(cen["topo_grupos"]), int(cen["norm_tortas"]), int(cen["inclinados"]),
		int(cen["vertices"]), int(cen["chunks"])])


## §5.1 item 23 — **o perfil do canal tem mais níveis na lâmina do que no topo do voxel**. A
## premissa é a do pedido do dono ("quero água mesmo, não blocos de água"): se a superfície desenhada
## só sabe os níveis inteiros do grid, o mundo continua em degrau não importa quanto shader se escreva.
## As duas leituras são do MESMO conjunto de colunas do talvegue, cada uma na sua unidade: a do
## voxel é `topo + 1 - WATER_TOP_DROP` (o plano que a malharia desenhava antes do corte) e a da
## lâmina é a média dos quatro cantos **lida da malha**. Hoje as duas séries são a mesma grandeza e a
## asserção cai vermelha por igualdade, não por ausência; `maior_salto > 0` nas duas impede que o
## corte aplainie o rio para ficar verde.
func _test_perfil_do_canal() -> bool:
	var cen: Dictionary = _censo_da_lamina()
	var ordem: Array = _leito_lista(_h_geo)
	if cen.is_empty() or ordem.is_empty():
		return _check(false, "perfil_do_canal", _signature(
			"sem thalweg ordenado e sem malha nao ha perfil: a checagem anda nascente->boca e le a "
			+ "altura desenhada de cada coluna do fio"))
	var por_cela: Dictionary = cen["topo_por_cela"]
	var w: Variant = _h_geo.get("world")
	var lamina: Array = []
	var voxel: Array = []
	var sem_topo := 0
	var fora_do_grid := 0
	for e: Variant in ordem:
		var c: Vector2i = e as Vector2i
		var wy: int = _water_top(w as VoxelWorld, c.x, c.y)
		if wy < 0:
			fora_do_grid += 1
			continue
		if not por_cela.has(c):
			sem_topo += 1
			continue
		lamina.append(float(por_cela[c]))
		voxel.append(float(wy) + 1.0 - VoxelWorld.WATER_TOP_DROP)
	var pl: Dictionary = _perfil_serie(lamina)
	var pv: Dictionary = _perfil_serie(voxel)
	var ok: bool = int(pl["n"]) >= 8 and int(pl["distintos"]) > int(pv["distintos"]) \
			and float(pl["maior"]) > 0.0 and float(pv["maior"]) > 0.0
	return _check(ok, "perfil_do_canal", (
		"thalweg=%d colunas_lidas=%d sem_quadro_de_topo=%d cobertas_no_grid=%d | "
		+ "lamina niveis=%d degraus=%d/%d maior_salto=%.3f faixa=%.2f..%.2f | "
		+ "voxel niveis=%d degraus=%d/%d maior_salto=%.3f faixa=%.2f..%.2f") % [
		ordem.size(), int(pl["n"]), sem_topo, fora_do_grid,
		int(pl["distintos"]), int(pl["degraus"]), maxi(int(pl["n"]) - 1, 0), float(pl["maior"]),
		(lamina.min() if lamina.size() > 0 else -1.0),
		(lamina.max() if lamina.size() > 0 else -1.0),
		int(pv["distintos"]), int(pv["degraus"]), maxi(int(pv["n"]) - 1, 0), float(pv["maior"]),
		(voxel.min() if voxel.size() > 0 else -1.0),
		(voxel.max() if voxel.size() > 0 else -1.0)])


## Um braço do puxe: pe em `feet_y` na coluna `c`, `n` passos do corpo real de `_physics_process`,
## e a conta do que o corpo andou. A premissa e montada pela transicao do jogo (`respawn_at`, que
## zera a velocidade por `feet_to_spawn`), nunca por campo escrito a mao: e por isso que `rel` comeca
## em `-w` e nao em zero -- o corpo em repouso num rio que corre tem velocidade relativa nula? Nao:
## tem `-w`, e e dai que a serie do arrasto sai.
## Devolve `deriva` (m, plano XZ), `molhados` e `apoio` (passos com a flag no fim do passo),
## `plantou` (as duas no ultimo passo), `piso` (menor y do pe) e `rel_fim` (|v - w| no fim).
func _braco_do_puxe(p: Player, c: Vector2i, feet_y: float, n: int) -> Dictionary:
	p.respawn_at(Vector3(float(c.x) + 0.5, feet_y, float(c.y) + 0.5))
	var x0: float = p.body.feet_pos.x
	var z0: float = p.body.feet_pos.z
	var piso: float = p.body.feet_pos.y
	var molhados := 0
	var apoio := 0
	for i in n:
		_tick(1)
		if p.body.in_water:
			molhados += 1
		if p.body.on_ground:
			apoio += 1
		piso = minf(piso, p.body.feet_pos.y)
	var w: Vector2 = _world.water_cell_vel(c.x, c.y)
	var rel := Vector2(p.body.velocity.x - w.x, p.body.velocity.z - w.y)
	return {"deriva": Vector2(p.body.feet_pos.x - x0, p.body.feet_pos.z - z0).length(),
		"molhados": molhados, "apoio": apoio,
		"plantou": (p.body.in_water and p.body.on_ground), "piso": piso,
		"rel_fim": rel.length(), "flow": w.length()}


## A coluna do talvegue que o braco A aceita: laminas >= PUXE_LAMINA_MIN, solido proprio embaixo
## (senao a "lamina" e um fio pendurado no vazio e o pe plantado cai), correnteza > 0 e -- o criterio
## de escolha -- laminas MAXIMA, nao a primeira da tabela. E a licao do #84: o primeiro candidato de
## ordem satisfez uma assercao e negou a outra.
func _coluna_do_puxe(leito: Dictionary) -> Dictionary:
	var out: Dictionary = {"cand": Vector2i(-1, -1), "wy": -1, "lam": 0, "w": 0.0,
		"com_agua": 0, "rasas": 0, "sem_fundo": 0, "sem_fluxo": 0}
	for e: Variant in leito.keys():
		var c: Vector2i = e as Vector2i
		var wy: int = _water_top(_world, c.x, c.y)
		if wy < 0:
			continue
		out["com_agua"] = int(out["com_agua"]) + 1
		var lam: int = _lamina_em_coluna(_world, c.x, c.y, wy)
		if lam < PUXE_LAMINA_MIN:
			out["rasas"] = int(out["rasas"]) + 1
			continue
		if not _world.is_solid_xyz(c.x, wy - lam, c.y):
			out["sem_fundo"] = int(out["sem_fundo"]) + 1
			continue
		var vmag: float = _world.water_cell_vel(c.x, c.y).length()
		if vmag <= 0.0001:
			out["sem_fluxo"] = int(out["sem_fluxo"]) + 1
			continue
		if lam > int(out["lam"]) or (lam == int(out["lam"]) and vmag > float(out["w"])):
			out["cand"] = c
			out["wy"] = wy
			out["lam"] = lam
			out["w"] = vmag
	return out


## O controle de lago: coluna alagada FORA do canal com `water_cell_vel == 0`. Mesmos passos, mesma
## queda, mesmo corpo -- o que muda e so a ausencia de correnteza. Se o braco A andasse por ruído do
## integrador, por afogamento ou por `escape_embedded`, o C andaria tambem.
func _coluna_do_lago(fora: Array) -> Dictionary:
	var out: Dictionary = {"cand": Vector2i(-1, -1), "wy": -1, "lam": 0, "zero": 0}
	for e: Variant in fora:
		var c: Vector2i = e as Vector2i
		if _world.water_cell_vel(c.x, c.y).length() > 0.0001:
			continue
		var wy: int = _water_top(_world, c.x, c.y)
		if wy < 0:
			continue
		var lam: int = _lamina_em_coluna(_world, c.x, c.y, wy)
		if lam < PUXE_LAMINA_MIN or not _world.is_solid_xyz(c.x, wy - lam, c.y):
			continue
		out["zero"] = int(out["zero"]) + 1
		if lam > int(out["lam"]):
			out["cand"] = c
			out["wy"] = wy
			out["lam"] = lam
	return out


## §5.1 item 23 — **o fluxo de puxe**: a correnteza do rio tem de levar o corpo, e o pé no leito tem
## de segurar. A régua lê `WATER_DRAG` **por nome** em `src/entities/player.gd` (`_scr_const`), porque
## re-digitar o número contra ele mesmo não é checagem, e o cenário é o mundo real da sessão: os três
## braços rodam na MESMA coluna do talvegue, pelo MESMO `_tick`, um de cada vez.
##
## A aritmética que decide cada veredito vem do produto, não de gosto. No braço A o corpo nasce em
## repouso (`feet_to_spawn` zera a velocidade), então `rel = v − w = −w` e o arrasto o decai em
## `exp(−1,6·0,05) = 0,9231` por passo, enquanto `v = rel + w` sobe para `w`: a soma fechada dá
## **0,478 · |w| · t** de deriva — acima do piso de 0,25 e abaixo do teto de 0,90. Com
## `WATER_DRAG = 0.0` nada decai, `v` permanece `−w + w = 0` e a deriva sai **exatamente 0,000**: é a
## testemunha vermelha por ablação em `.tools/_puxe_abla_*.log`, e é o motivo de o verde não depender
## de folga apertada. O braço B é o `return` que NÃO existe: o ramo de água cai no chão e o atrito do
## leito, que atua na ABSOLUTA, derruba `FRICTION·dt` = 0,65 m/s contra os 0,077 m/s que uma correnteza
## de 1 m/s reconquista no mesmo passo — um corpo plantado não é varrido sem constante nova de
## "agarrar no fundo". O C é o controle do A.
##
## A coluna é escolhida por geometria satisfeita: `.tools/_puxe_probe.gd`, corrida nesta árvore, mede
## 249 colunas de leito com água e 182 delas em lâmina ≥ 4 (175 em 5), todas com `|w| = 1,0000` e face
## de topo exposta — e o critério é a lâmina máxima, porque suspensão é `lam − 1` e o corpo afunda
## 2,05 m no primeiro segundo.
func _test_puxe_da_correnteza() -> bool:
	if not _session_ok():
		return _check(false, "puxe_da_correnteza", _signature("sem sessao nao ha corpo a puxar"))
	var p: Player = _main.player
	var drag: float = _scr_const(PLAYER_PATH, "WATER_DRAG")
	if p == null or not _has_method_in(_world, "water_cell_vel") or drag < 0.0:
		return _check(false, "puxe_da_correnteza", _signature(
			("o puxe exige tres pecas: jogador na sessao=%s, o portador de velocidade no mundo=%s "
			+ "e WATER_DRAG por nome em player.gd (lido=%.1f) -- sem uma delas nao ha o que "
			+ "cobrar") % [str(p != null), str(_has_method_in(_world, "water_cell_vel")), drag]))
	var hw: Dictionary = {"world": _world}
	var se: Dictionary = _coluna_do_puxe(_leito(hw))
	var cand: Vector2i = se["cand"]
	var so: Dictionary = _coluna_do_lago(_colunas_alagadas(_world, _canal(hw), true))
	var cc: Vector2i = so["cand"]
	if cand.x < 0:
		var falta: String = ("nenhuma coluna do talvegue com lamina>=%d, solido embaixo e "
			+ "correnteza>0: sem fundo o braco A nao flutua e sem fluxo nao ha puxe") \
			% PUXE_LAMINA_MIN
		var censo: String = (" com_agua=%d rasas=%d sem_fundo=%d sem_fluxo=%d") % [
			int(se["com_agua"]), int(se["rasas"]), int(se["sem_fundo"]), int(se["sem_fluxo"])]
		return _check(false, "puxe_da_correnteza", _signature(falta + censo))
	var a: Dictionary = _braco_do_puxe(p, cand, float(se["wy"]), PUXE_STEPS)
	var b: Dictionary = _braco_do_puxe(p, cand, float(int(se["wy"]) - int(se["lam"]) + 1), PUXE_STEPS)
	var c: Dictionary = {}
	if cc.x >= 0:
		c = _braco_do_puxe(p, cc, float(so["wy"]), PUXE_STEPS)
	var w: float = float(a["flow"])
	var t: float = float(int(a["molhados"])) * SimClock.STEP
	var d_a: float = float(a["deriva"])
	var d_b: float = float(b["deriva"])
	var d_c: float = float(c.get("deriva", PUXE_TOL_LAGO + 1.0))
	var ok: bool = cc.x >= 0 and d_a >= PUXE_PISO * w * t and d_a <= PUXE_TETO * w * t \
			and d_b <= PUXE_TOL_PLANTADO * d_a and d_c <= PUXE_TOL_LAGO \
			and int(a["molhados"]) >= PUXE_STEPS - 1 and int(a["apoio"]) == 0 \
			and int(b["apoio"]) >= PUXE_STEPS - 1 and bool(b["plantou"])
	return _check(ok, "puxe_da_correnteza", (
		"drag_lido=%.1f | A col=%d,%d wy=%d lam=%d |w|=%.4f passos=%d/molhados=%d tempo=%.2f "
		+ "deriva=%.3f piso_de=%.2f teto=%.2f apoio=%d rel_fim=%.3f y_min=%.2f | "
		+ "B plantado=%s apoio=%d/%d deriva=%.3f tol=%.3f | "
		+ "C col=%d,%d lam=%d deriva=%.3f tol=%.2f | "
		+ "leito agua=%d rasas=%d sem_fundo=%d sem_fluxo=%d lago_ok=%d") % [
		drag, cand.x, cand.y, int(se["wy"]), int(se["lam"]), w, PUXE_STEPS, int(a["molhados"]),
		t, d_a, PUXE_PISO * w * t, PUXE_TETO * w * t, int(a["apoio"]), float(a["rel_fim"]),
		float(a["piso"]),
		str(bool(b["plantou"])), int(b["apoio"]), PUXE_STEPS, d_b, PUXE_TOL_PLANTADO * d_a,
		cc.x, cc.y, int(so["lam"]), d_c, PUXE_TOL_LAGO,
		int(se["com_agua"]), int(se["rasas"]), int(se["sem_fundo"]), int(se["sem_fluxo"]),
		int(so["zero"])])


## Tamanho de uma constante-`Array` lida **por nome** do mapa de constantes do script. A régua da
## aeração exige `1 + LATERAIS` células tocadas por jato, e um `4` re-digitado aqui passaria contra
## um solver que reduzisse o leque a três vizinhos — a cláusula do "sem termo quadrado" tem de ser
## lida de onde ela mora. `-1` é ausência, e ausência cai na assinatura de ausência.
func _scr_len(path: String, nome: String) -> int:
	if not ResourceLoader.exists(path, "GDScript"):
		return -1
	var scr: GDScript = load(path)
	if scr == null:
		return -1
	var cm: Dictionary = scr.get_script_constant_map()
	for k in cm:
		if String(k) == nome:
			var v = cm[k]
			return (v as Array).size() if v is Array else -1
	return -1


# ------------------------------------------------------------------ queda na sessão viva


## A cava na **sessão viva**: uma coluna do leito do mundo do gate, com lâmina de `QUEDA_SOLTURA`
## células e chão sólido embaixo, aberta pela API do mundo (`set_block` com `record = false` — o
## mesmo caminho da lavra do jogador) e deixada cair nos passos do relógio do produto, com o nó de
## FX pisado no mesmo compasso. É o cenário que as duas checagens do material reusam, e é memoizado
## porque os passos andam o `clock.tick` e mexem no rio que as checagens de geometria já leram: a
## segunda checagem cavando a mesma coluna mediria o que a primeira deixou.
##
## A escolha da coluna é varrida do leito e não sorteada: os três contadores do vermelho (`testadas`,
## `curtas`, `sem_piso`) dizem qual das três exigências o mundo não tem, que é a diferença entre
## "o gerador não fez poço" e "o escoamento não anda" — e as duas frases têm donos diferentes.
##
## O `record = false` é o caminho do jogador e não um atalho do andaime: a cava registrada entraria em
## `world.edits` e no save como lavra, e as checagens de geometria que rodam depois leriam um mundo que
## ninguém cavou. Registrar ou não não muda o que o escoamento vê — `set_block` emite `block_changed`
## **depois** do `_water_recolher_de` e fora do `if record` (`voxel_world.gd:1142-1158`), então a
## coluna descida pelo buraco entra na fila do passo do produto do mesmo jeito que entra na lavra real.
func _queda_na_sessao() -> Dictionary:
	if not _q_sessao.is_empty():
		return _q_sessao
	var out := {"ok": false, "motivo": "", "cand": Vector2i(-1, -1), "colunas": 0,
		"testadas": 0, "curtas": 0, "sem_piso": 0, "bot": -1, "q": 0, "lam": 0,
		"digs": 0, "ticks": 0, "falls_antes": -1, "falls_depois": -1, "d_falls": 0}
	# As guardas devolvem **sem** encher `_q_sessao`: sessão nula é estado do harness, não do mundo, e
	# congelar esse veredito faria a segunda checagem culpar o boot pelo que é ordem de execução.
	if not _session_ok():
		out["motivo"] = "sessao"
		return out
	var sim = _main.water_sim
	var fx = _main.water_fx
	if sim == null:
		out["motivo"] = "water_sim"
		return out
	if fx == null:
		out["motivo"] = "water_fx"
		return out
	if not _has_method_in(sim, "stats"):
		out["motivo"] = "sim.stats"
		return out
	var qtd: int = int(_unid("QUARTERS_PER_BLOCK"))
	if qtd <= 0:
		out["motivo"] = "QUARTERS_PER_BLOCK"
		return out
	var leito: Dictionary = _leito({"world": _world})
	out["colunas"] = leito.size()
	if leito.is_empty():
		out["motivo"] = "thalweg_columns"
		return out
	# A mais funda das que servem, e não a primeira que passa: uma lâmina grossa dá margem contra o
	# `MIN_DROP_SUB` do passo e contra um `_cai` que precise de mais de um tick para fechar.
	var melhor := Vector2i(-1, -1)
	var melhor_lam: int = 0
	var melhor_bot: int = -1
	var melhor_q: int = 0
	for c: Vector2i in leito.keys():
		out["testadas"] += 1
		var q: int = _world.water_q_at(c.x, c.y)
		var lam: int = (q + qtd - 1) / qtd
		if lam < QUEDA_SOLTURA:
			out["curtas"] += 1
			continue
		var bot: int = _world.water_bot_at(c.x, c.y)
		if bot - QUEDA_SOLTURA - 1 < 0:
			out["sem_piso"] += 1
			continue
		var fundo: bool = true
		for d: int in range(1, QUEDA_SOLTURA + 2):
			if not _world.is_solid_xyz(c.x, bot - d, c.y):
				fundo = false
				break
		if not fundo:
			out["sem_piso"] += 1
			continue
		if lam > melhor_lam:
			melhor_lam = lam
			melhor = c
			melhor_bot = bot
			melhor_q = q
	if melhor.x < 0:
		out["motivo"] = "sem_coluna_valida"
		return out
	out["cand"] = melhor
	out["bot"] = melhor_bot
	out["lam"] = melhor_lam
	out["q"] = melhor_q
	var hs := {"sim": sim}
	out["falls_antes"] = int(_hstats(hs).get("falls", -1))
	# Um quadro de FX **antes** da cava: `_corpo(-1, ...)` dispara na primeira vez que o corpo do
	# jogador entra na água, e o salpico dele não é o da queda — absorvê-lo aqui é o que faz o delta
	# da checagem falar só do evento do solver. Zera também `_quadro_quedas`, que só volta a zero no
	# `_physics_process` do FX (`water_fx.gd:232-258`) e, sem quadro entre os ticks, comeria as
	# vagas das quedas seguintes.
	_fx_step(1)
	for d: int in range(1, QUEDA_SOLTURA + 1):
		if _world.set_block(Vector3i(melhor.x, melhor_bot - d, melhor.y), AIR, false):
			out["digs"] += 1
	var f0: int = int(out["falls_antes"])
	while int(out["ticks"]) < QUEDA_PASSOS:
		_fx_step(1)
		_tick(1)
		out["ticks"] = int(out["ticks"]) + 1
		var f: int = int(_hstats(hs).get("falls", -1))
		if f >= 0 and f0 >= 0 and f >= f0 + 1:
			break
	_fx_step(1)
	out["falls_depois"] = int(_hstats(hs).get("falls", -1))
	out["d_falls"] = int(out["falls_depois"]) - f0
	out["ok"] = int(out["digs"]) == QUEDA_SOLTURA and int(out["d_falls"]) >= 1
	_q_sessao = out
	return out


# ------------------------------------------------------------------ relógio do produto


## Roda o corpo real de `_physics_process` com o passo do SimClock: é ele que o
## `begin_step`/`end_step` cronometra e o que `_sim_tick` — a linha onde o escoamento entra
## (§3.1) — realmente chama.
func _tick(n: int) -> int:
	var t0: int = _main.clock.tick
	var guard: int = 0
	while _main.clock.tick < t0 + n and guard <= n * 3 + 8:
		_main._physics_process(SimClock.STEP)
		guard += 1
	return _main.clock.tick - t0


## Pisa o `_physics_process` do nó de FX no mesmo compasso. O corpo inteiro do `_main` fica com
## `process_mode = PROCESS_MODE_DISABLED` desde o `_test_setup`, herdado pelo filho de render, então
## sem esta linha nada do lado do FX roda em headless: nem o `_aer_enviar()`, nem o decaimento de
## vida das partículas, nem o reset de `_quadro_quedas`. Chamar o método direto não reativa o nó — é
## o mesmo corpo que o engine chamaria, com o mesmo `delta`.
func _fx_step(n: int) -> void:
	if _main == null or not is_instance_valid(_main) or _main.water_fx == null:
		return
	for i: int in n:
		_main.water_fx._physics_process(SimClock.STEP)


# ------------------------------------------------------- queda, aeração e o material


## Checagem 25. A metade do pedido que não é shader: "ajustar melhor como a água cai". O que se exige
## aqui é a **cadeia inteira na sessão viva** — o `queda_sink` apontando para o nó de FX (lido antes
## do cenário, porque fiação solta é defeito do boot e não do escoamento), o evento do solver virando
## anel + salpico + névoa, e a conta fechando. Todo veredito é **delta** entre dois `diagnostics()`:
## as outras checagens deste runner já pisaram o mundo e os contadores do FX são acumulativos, então
## um número absoluto seria julgar o lote inteiro pela janela de uma checagem.
##
## As duas recusas (`quedas_sem_vaga`, `quedas_sem_plano`) entram de lados opostos: a primeira é
## **impressa e não cobrada**, porque `QUEDA_POR_QUADRO` são vagas do quadro e as cascatas legítimas da
## cheia consomem delas — cobrar zero seria culpar o orçamento por ter funcionado. A segunda é cobrada em
## delta zero, porque é geografia: o evento nasce de uma coluna que o `_cai`/`_iguala` acabou de
## pousar, e se não havia espelho no instante da emissão o evento é que está torto. O custo do FX
## (`us_pico`)
## é impresso e não cobrado pelo motivo do #31: pico de frame nesta máquina é parede, não trabalho.
func _test_queda_do_rio_mexe_o_fx() -> bool:
	if not _session_ok() or _main.water_sim == null or _main.water_fx == null:
		return _check(false, "queda_do_rio_mexe_o_fx", _signature("water_sim/water_fx"))
	var sim = _main.water_sim
	var fx = _main.water_fx
	if not _has_method_in(fx, "diagnostics"):
		return _check(false, "queda_do_rio_mexe_o_fx", _signature("fx.diagnostics"))
	var sink: Callable = sim.get("queda_sink")
	var ligado: bool = sink.is_valid() and sink.get_object() == fx \
			and sink.get_method() == &"queda_na_agua"
	_fx_step(1)
	var d0: Dictionary = fx.diagnostics()
	var s: Dictionary = _queda_na_sessao()
	var d1: Dictionary = fx.diagnostics()
	var d_quedas: int = int(d1.get("quedas", 0)) - int(d0.get("quedas", 0))
	var d_livre: int = int(d1.get("quedas_livre", 0)) - int(d0.get("quedas_livre", 0))
	var d_plano: int = int(d1.get("quedas_sem_plano", -1)) - int(d0.get("quedas_sem_plano", 0))
	var d_sal: int = int(d1.get("salpicos_disparados", 0)) \
			- int(d0.get("salpicos_disparados", 0))
	var soma: int = int(d1.get("quedas_livre", -1)) + int(d1.get("quedas_cascata", -1))
	var c: Vector2i = s.get("cand", Vector2i(-1, -1))
	var ok: bool = ligado and bool(s.get("ok", false)) and d_quedas >= 1 and d_livre >= 1 \
			and d_plano == 0 and d_sal >= 1 and soma == int(d1.get("quedas", -2)) \
			and int(d1.get("quedas_pico_coluna", 0)) >= QUEDA_SOLTURA \
			and int(d1.get("anis_vivos_queda", 0)) >= 1 \
			and int(d1.get("bolhas_vivas_nevoa", 0)) >= 1
	var t: String = ""
	t += "sink=%s valid=%s objeto=%s " % [str(ligado), str(sink.is_valid()),
			str(sink.get_object() == fx)]
	t += "col=%d,%d bot=%d lam=%d q=%d " % [c.x, c.y, int(s.get("bot", -1)),
			int(s.get("lam", 0)), int(s.get("q", 0))]
	t += "colunas=%d testadas=%d curtas=%d sem_piso=%d " % [int(s.get("colunas", 0)),
			int(s.get("testadas", 0)), int(s.get("curtas", 0)), int(s.get("sem_piso", 0))]
	t += "motivo=%s digs=%d/%d ticks=%d falls=%d->%d " % [str(s.get("motivo", "")),
			int(s.get("digs", 0)), QUEDA_SOLTURA, int(s.get("ticks", 0)),
			int(s.get("falls_antes", -1)), int(s.get("falls_depois", -1))]
	t += "delta quedas=%d livre=%d sem_plano=%d salpicos=%d | " % [d_quedas, d_livre, d_plano, d_sal]
	t += "quedas=%d=%d+%d pico_coluna=%d sem_vaga=%d col_ultima=%d,%d motivo_ultima=%d | " % [
			int(d1.get("quedas", -1)), int(d1.get("quedas_livre", -1)),
			int(d1.get("quedas_cascata", -1)), int(d1.get("quedas_pico_coluna", 0)),
			int(d1.get("quedas_sem_vaga", 0)),
			(d1.get("quedas_col_ultima", Vector2i(-1, -1)) as Vector2i).x,
			(d1.get("quedas_col_ultima", Vector2i(-1, -1)) as Vector2i).y,
			int(d1.get("quedas_motivo_ultima", -1))]
	t += "vivos salpico=%d anel=%d bolha=%d anis_queda=%d bolhas_nevoa=%d | " % [
			int(d1.get("salpicos", 0)), int(d1.get("anis", 0)), int(d1.get("bolhas", 0)),
			int(d1.get("anis_vivos_queda", 0)), int(d1.get("bolhas_vivas_nevoa", 0))]
	t += "quadros=%d us_pico=%d QUEDA_SOLTURA=%d" % [int(d1.get("quadros", 0)),
			int(d1.get("us_pico", 0)), QUEDA_SOLTURA]
	return _check(ok, "queda_do_rio_mexe_o_fx", t)


## Checagem 26. O outro motivo do evento: a **cascata**, que não tem impacto e tem lábio. A caixa do
## `_cachoeira` é montada com a soleira do lado errado para o `_pilares` de propósito — o doador
## termina pousado no topo do pilar, então `salto = bot_h - bot_r = CACH_ROWS - 1` é geometria e não
## escolha de roteiro. O que esta checagem exige é que o solver **confesse** o degrau: um evento por
## cascata, nenhum de queda livre, e o branco do lábio anunciado no valor cheio (`at >= AER_LEDGE ×
## blocos`, saturado em `AER_CEIL`) no mesmo instante em que foi escrito.
##
## A pré-cláusula é `cascatas >= 1 and livres == 0 and evt.size() == cascatas`, e é ela que impede o
## verde por vacuidade: sem ela, um cenário onde nada transborda passaria com a lista vazia e todos os
## laços de auditoria zerados. Os números do andaime (`pilares`, `aberta`) também saem lidos da
## contagem do próprio `_caixa`, e não de um 9 e um 36 re-digitados aqui.
func _test_cascata_publica_o_evento() -> bool:
	var c: Dictionary = _cachoeira()
	if c.is_empty():
		return _check(false, "cascata_publica_o_evento", _signature("cachoeira"))
	var ledge: float = _unid("AER_LEDGE")
	var ceil: float = _unid("AER_CEIL")
	var cs: float = _unid("CASCATA")
	var ql: float = _unid("QUEDA_LIVRE")
	var evt: Array = c.get("evt", [])
	var cascatas: int = int(c.get("cascatas", -1))
	var livres: int = int(c.get("livres", -1))
	var bons: int = 0
	var primeiro_ruim: String = ""
	for e: Variant in evt:
		var ev: Dictionary = e as Dictionary
		var blocos: int = int(ev.get("blocos", 0))
		var at: int = int(ev.get("at", -1))
		var piso: int = int(minf(ceil, ledge * float(blocos)))
		if int(ev.get("motivo", -1)) != int(cs) or blocos < 1 or at > ceil or at < piso:
			if primeiro_ruim == "":
				primeiro_ruim = "motivo=%d blocos=%d at=%d piso=%d teto=%d" % [
					int(ev.get("motivo", -1)), blocos, at, piso, int(ceil)]
		else:
			bons += 1
	var h: Dictionary = c.get("cx", {})
	var ok: bool = cascatas >= 1 and livres == 0 and evt.size() == cascatas \
			and bons == cascatas and primeiro_ruim == "" \
			and int(c.get("falls", -1)) == 0 \
			and int(c.get("pilares", -1)) == CACH_LADO * (CACH_ROWS - 1) \
			and int(c.get("aberta", -1)) == CACH_LADO * CACH_LADO * CACH_ROWS \
			and int(c.get("transfers", -1)) > 0 and bool(c.get("quiet", false)) \
			and int(c.get("passos", 0)) > 0 and int(c.get("vertida", -1)) == 1 \
			and int(c.get("receptor", -1)) == 1 \
			and ledge > 0.0 and ceil > 0.0 and cs != ql
	var t: String = ""
	t += "cascatas=%d livres=%d evt=%d bons=%d falls=%d transfers=%d " % [cascatas, livres,
			evt.size(), bons, int(c.get("falls", -1)), int(c.get("transfers", -1))]
	t += "passos=%d quiet=%s fila=%d retomas=%d recusas=%d " % [int(c.get("passos", -1)),
			str(bool(c.get("quiet", false))), int(c.get("fila", -1)),
			int(c.get("retomas", -1)), int(c.get("recusas", -1))]
	t += "andaime pilares=%d/%d aberta=%d/%d fundo=%d vertida=%d receptor=%d " % [
			int(c.get("pilares", -1)), CACH_LADO * (CACH_ROWS - 1),
			int(c.get("aberta", -1)), CACH_LADO * CACH_LADO * CACH_ROWS,
			int(c.get("fundo", -1)), int(c.get("vertida", -1)), int(c.get("receptor", -1))]
	t += "| CASCATA=%.0f QUEDA_LIVRE=%.0f AER_LEDGE=%.0f AER_CEIL=%.0f cx=%d " % [cs, ql, ledge,
			ceil, h.size()]
	t += "| primeiro_ruim=%s" % (primeiro_ruim if primeiro_ruim != "" else "nenhum")
	return _check(ok, "cascata_publica_o_evento", t)


## Checagem 27. O atalho do máximo. `aer_max_live()` percorre a **lista viva** e não os 16 384 bytes,
## e a justificativa do solver é uma invariável: fora de `_aer_live` o campo é zero, porque
## `_aer_poe` registra na lista antes de escrever e `_aer_decair` zera e compacta na mesma passada.
## Esta checagem é a única coisa que impede a invariável virar ficção — ela compara o máximo da lista
## com o máximo do buffer cru varrido célula a célula, no **mesmo instante**, e o `nz == live` faz o
## par pelo outro lado. Roda depois da 26 de propósito: o `_cachoeira()` memoizado devolve a mesma
## lista, e re-correr o cenário acrescentaria eventos e quebraria o `evt.size() == cascatas` dela.
func _test_aer_max_sem_fantasma() -> bool:
	var c: Dictionary = _cachoeira()
	if c.is_empty():
		return _check(false, "aer_max_sem_fantasma", _signature("cachoeira"))
	var evt: Array = c.get("evt", [])
	if evt.is_empty():
		return _check(false, "aer_max_sem_fantasma", _signature("evento de cascata"))
	var last: Dictionary = evt[evt.size() - 1] as Dictionary
	var st: Dictionary = c.get("st", {})
	var sz: Vector2i = st.get("aer_size", Vector2i(-1, -1))
	var nx: int = VoxelConfig.world_size_x()
	var nz: int = VoxelConfig.world_size_z()
	var laterais: int = _scr_len(SIM_PATH, "LATERAIS")
	var ceil: float = _unid("AER_CEIL")
	var ok: bool = sz == Vector2i(nx, nz) and int(last.get("nbytes", -1)) == nx * nz \
			and int(last.get("max_bytes", -1)) == int(last.get("max_live", -2)) \
			and int(last.get("nz", -1)) == int(last.get("live", -2)) \
			and int(last.get("live", 0)) >= 1 and int(last.get("at", 0)) > 0 \
			and int(last.get("at", 0)) <= int(ceil) \
			and int(st.get("aer_pico", -1)) >= int(last.get("max_bytes", -2)) \
			and int(st.get("aer_bumps", 0)) >= 1 \
			and laterais >= 1 and int(st.get("aer_pop_pico", 0)) >= 1 + laterais
	var t: String = ""
	t += "campo=%d,%d mundo=%d,%d nbytes=%d/%d " % [sz.x, sz.y, nx, nz,
			int(last.get("nbytes", -1)), nx * nz]
	t += "max_live=%d max_bytes=%d live=%d nz=%d at=%d " % [int(last.get("max_live", -1)),
			int(last.get("max_bytes", -1)), int(last.get("live", -1)), int(last.get("nz", -1)),
			int(last.get("at", -1))]
	t += "pico=%d/%d bumps=%d pop=%d pop_pico=%d laterais=%d/%d ceil=%.0f " % [
			int(st.get("aer_pico", -1)), int(last.get("max_bytes", -1)),
			int(st.get("aer_bumps", -1)), int(st.get("aer_pop", -1)),
			int(st.get("aer_pop_pico", -1)), laterais, 1 + laterais, ceil]
	t += "versao=%d evt=%d col=%d,%d blocos=%d" % [int(st.get("aer_version", -1)), evt.size(),
			int(last.get("x", -1)), int(last.get("z", -1)), int(last.get("blocos", -1))]
	return _check(ok, "aer_max_sem_fantasma", t)


## Checagem 28. A ponta do contrato com o render: o campo do solver vira **textura do material do
## mundo**, pela porta pública do dono (`voxel_world.gd:620`) e não por um campo exposto do FX. As
## três asserções que importam são a existência do objeto, o `aer_ligado` que o FX só escreve uma vez
## e a **identidade** entre o que o material carrega e o que o FX devolve — sem a identidade a checagem
## aceitaria um `blank_field()` plantado no material pela classe do shader.
##
## A cláusula "a textura existe" é a que o headless não pode provar sozinho: `ImageTexture` nasce do
## `RenderingDevice` e a cabeça muda `create_from_image`. O par com a sonda com janela (§5.2) é
## escrito aqui e não embolado: se esta linha ficar vermelha por textura nula, a culpa é do
## instrumento, e a testemunha é a sonda.
func _test_aeration_chega_ao_material() -> bool:
	if not _session_ok() or _main.water_fx == null:
		return _check(false, "aeration_chega_ao_material", _signature("water_fx"))
	var fx = _main.water_fx
	if not _has_method_in(fx, "aeration_texture") or not _has_method_in(_world, "water_material"):
		return _check(false, "aeration_chega_ao_material", _signature("aeration_texture/water_material"))
	var s: Dictionary = _queda_na_sessao()
	_fx_step(2)
	var d: Dictionary = fx.diagnostics()
	var tex: ImageTexture = fx.aeration_texture()
	var mat: ShaderMaterial = _world.water_material()
	var no_mat: Variant = mat.get_shader_parameter(&"aeration") if mat != null else null
	var mesma: bool = mat != null and no_mat != null and no_mat == tex
	var ok: bool = bool(s.get("ok", false)) and tex != null and mat != null and mesma \
			and bool(d.get("aer_tex", false)) and bool(d.get("aer_ligado", false)) \
			and int(d.get("aer_envios", 0)) >= 1 and int(d.get("aer_pico_enviado", 0)) > 0
	var t: String = ""
	t += "cena_ok=%s motivo=%s " % [str(bool(s.get("ok", false))), str(s.get("motivo", ""))]
	t += "tex=%s mat=%s no_material=%s identidade=%s " % [str(tex != null), str(mat != null),
			str(no_mat != null), str(mesma)]
	t += "aer_tex=%s aer_ligado=%s envios=%d lida=%d pico_enviado=%d " % [
			str(bool(d.get("aer_tex", false))), str(bool(d.get("aer_ligado", false))),
			int(d.get("aer_envios", 0)), int(d.get("aer_lida", 0)),
			int(d.get("aer_pico_enviado", 0))]
	t += "tamanho=%s quadros=%d" % [str(tex.get_size()) if tex != null else "nul",
			int(d.get("quadros", 0))]
	return _check(ok, "aeration_chega_ao_material", t)


## Checagem 29. A metade barata da cláusula de custo: o upload sobe **quando a versão sobe** e não sobe
## quando o mundo está quieto. O braço é três quadros de FX sem um único passo de simulação entre
## eles — se o FX reenviasse por frame, `aer_envios` andaria 3 e a régua pegaria. O chão exige contrato
## cumprido (`aer_ligado`, `aer_tex` e ao menos um envio anterior): sem ele a frase "não reenvia"
## seria verdade por
## vacuidade numa sessão onde nada foi ligado, que é exatamente a classe de verde que o furo dos
## portões por `-1` descreve. `aer_lida` e `aer_envios` saem **só** do `diagnostics()`, nunca de campo
## privado, e `quadros` é a não-vacuidade do lote: três frames têm de ter sido pisados de fato.
func _test_aer_nao_reenvia_sem_versao() -> bool:
	if not _session_ok() or _main.water_fx == null or _main.water_sim == null:
		return _check(false, "aer_nao_reenvia_sem_versao", _signature("water_fx/water_sim"))
	var fx = _main.water_fx
	var sim = _main.water_sim
	if not _has_method_in(sim, "stats"):
		return _check(false, "aer_nao_reenvia_sem_versao", _signature("sim.stats"))
	_fx_step(1)
	var d0: Dictionary = fx.diagnostics()
	var chao: bool = bool(d0.get("aer_ligado", false)) and int(d0.get("aer_envios", 0)) >= 1 \
			and bool(d0.get("aer_tex", false))
	_fx_step(3)
	var d1: Dictionary = fx.diagnostics()
	var versao: int = int(_hstats({"sim": sim}).get("aer_version", -2))
	var ok: bool = chao and int(d1.get("aer_envios", -1)) == int(d0.get("aer_envios", -2)) \
			and int(d1.get("aer_lida", -1)) == int(d0.get("aer_lida", -2)) \
			and int(d0.get("aer_lida", -3)) == versao \
			and int(d1.get("quadros", 0)) >= int(d0.get("quadros", 0)) + 3
	var t: String = ""
	t += "chao=%s (ligado=%s envios=%d) " % [str(chao), str(bool(d0.get("aer_ligado", false))),
			int(d0.get("aer_envios", 0))]
	t += "envios=%d->%d lida=%d->%d versao_do_sim=%d " % [int(d0.get("aer_envios", -1)),
			int(d1.get("aer_envios", -1)), int(d0.get("aer_lida", -1)),
			int(d1.get("aer_lida", -1)), versao]
	t += "quadros=%d->%d pico_enviado=%d live=%d" % [int(d0.get("quadros", -1)),
			int(d1.get("quadros", -1)), int(d1.get("aer_pico_enviado", 0)),
			int(_hstats({"sim": sim}).get("aer_live", -1))]
	return _check(ok, "aer_nao_reenvia_sem_versao", t)


# ------------------------------------------------------------- fechamento

func _cleanup() -> bool:
	# Lista fechada: este runner não escreve arquivo próprio além do slot do produto, e não
	# varre `user://` atrás de nada. `VoxelWorld`, `AetherField` e o escoamento são
	# `RefCounted`: soltos por referência, nunca por `free()` — `free` num RefCounted imprime
	# `SCRIPT ERROR` e aborta o passo, que é exatamente como uma checagem se perde em silêncio.
	var main_ok: bool = is_instance_valid(_main)
	if main_ok:
		_world.block_changed.disconnect(_on_block)
		_main.free()
	_main = null
	if is_instance_valid(_stage):
		_stage.free()
	_stage = null
	_world = null
	_h_geo = {}
	_h_flow = {}
	_h_cost = {}
	_lamina = {}
	_lamina_pronto = false
	# Os quatro caches novos seguram dicionários que apontam para o `VoxelWorld`, para o
	# `WaterSim` e para o palco: `_world = null` acima não libera nada enquanto um deles
	# estiver vivo, e o `RefCounted` solto por referência é justamente a regra do topo.
	_campos = {}
	_unidade = {}
	_probe = {}
	_queda_evt = []
	_q_sessao = {}
	Input.mouse_mode = _mouse_mode
	return main_ok and not is_instance_valid(_stage)


func _finish() -> void:
	_check(_cleanup(), "limpeza somente dos nós deste runner",
			"palco_livre=%s" % str(_stage == null))
	_check(_completed == TESTS.size(), "todos os testes devolveram true",
			"%d/%d" % [_completed, TESTS.size()])
	_check(_checks + 1 == EXPECTED_CHECKS, "censo de checagens",
			"%d/%d" % [_checks + 1, EXPECTED_CHECKS])
	print("%d checagens %d falhas %d/%d testes concluidos %.3f s" % [
		_checks, _failures, _completed, TESTS.size(),
		float(Time.get_ticks_usec() - _started_us) / 1000000.0])
	quit(1 if _failures > 0 else 0)
