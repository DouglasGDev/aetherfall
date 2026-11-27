extends SceneTree
## Gate da perna 26 — água viva: leito de rio, escoamento com fila própria e cor por tipo
## (docs/planos/26-agua-viva-rio-e-escoamento.md §5.1).
##
## O runner nasce VERMELHO contra a árvore que não tem as peças, e é assim que ele prova que as
## oito checagens têm dente: cada uma procura a peça pelo nome (`has_method`, o mapa de
## constantes do script, `ResourceLoader.exists`) e imprime a assinatura da ausência na própria
## linha FALHA. Nenhum `call` solto em função inexistente: medido na perna 17 que um `call` num
## nome ausente imprime `SCRIPT ERROR` e ABORTA o passo em curso — e checagem perdida em
## silêncio é o mandato 1, não um teste que falhou.
##
## Runner próprio, e não mais oito linhas em `tests/aether_reactions_test.gd`: as pernas 24 e 22
## Fase 4 estão escrevendo aquele arquivo agora (item 6 de "Branches"), e o censo dele se moveu
## `367 → 366 → 367` num único dia. É o motivo que o §5.1 da página registra, não preferência.
##
## Duas coisas herdadas do precedente da perna 17 (`tests/block_physics_test.gd`) de propósito:
## (a) `_run` não quebra no primeiro vermelho — as oito linhas precisam aparecer na corrida
## vermelha, uma por checagem — e (b) cada teste emite exatamente UMA `_check` em todo caminho
## possível, para o censo (`EXPECTED_CHECKS`) valer igual no vermelho e no verde.
##
## O andaime é cavado com `record = false` nas checagens 5, 6 e 7: elas medem propagação, e
## carimbo de construção alheia não pode entrar na conta. A checagem 8 é a exceção escrita, não
## omissão: ela existe justamente para responder o que o disco vê, então a cava dela é gravada
## como a lavra do jogador é gravada.

const Main = preload("res://src/main.gd")
const MAIN_SCENE: PackedScene = preload("res://src/main.tscn")

const WORLD_PATH: String = "res://src/world/voxel_world.gd"
const GEN_PATH: String = "res://src/world/world_gen.gd"
const SIM_PATH: String = "res://src/world/water_sim.gd"

## O contrato de nomes que este gate exige. A página grava a mesma lista no §5.1.1: quem
## implementar com outro nome recebe o vermelho por nome, não um `call` que aborta o passo.
const GEN_METHODS: Array[String] = [
	"river_columns", "thalweg_columns", "is_river", "thalweg_at", "downstream_of", "flow_at"]
const SIM_METHODS: Array[String] = ["setup", "step", "stats"]
const SIM_CONSTS: Array[String] = ["FLOW_PER_TICK", "FLOW_QUEUED", "WATER_MIN_DEPTH"]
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
]
# 5 abertura + 8 checagens do gate + 3 fechamento. Toda checagem nova move este número.
const EXPECTED_CHECKS: int = 16

const WATER: int = BlockDefs.Block.WATER
const AIR: int = BlockDefs.Block.AIR

## Passos do dreno no harness. 900 × 0,05 s = 45 s de relógio simulado para uma cava de duas
## células: folga de sobra contra o `FLOW_PER_TICK`, e é o número que impede a checagem 5 de
## passar por "a fila esvaziou no passo 1 porque nada foi enqueueado".
const MAX_DRAIN_STEPS: int = 900
## Profundidade da cava aberta na barranca — duas células, o mínimo que distingue "molhou a
## borda" de "encheu o buraco".
const CAVA_DEPTH: int = 2
## Lâmina mínima da coluna-fonte para a cava valer como candidato: `WATER_MIN_DEPTH + 1`. É a
## cláusula de conservação do §3.5 (a fonte cede uma célula e continua com `WATER_MIN_DEPTH`),
## lida aqui como número porque a seleção precisa de um critério, não de adjetivo.
const CAVA_LAMINA_MIN: int = 3
## A janela de travada do §5.2 da página: nenhum teto composto de malharia pode ser publicado
## acima dela, senão o corte apenas trocou de vítima (furo #41).
const HITCH_WINDOW_MS: float = 33.30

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


## Mundo de prova independente: grid + campo + escoamento (se a peça existir), sem HUD, sem
## malha de mundo inteiro, sem lobos. O sim entra por `load`, nunca por `preload`: o arquivo
## não existe nesta revisão, e um `preload` de caminho inexistente derruba a compilação do
## runner inteiro — que é como uma checagem se perde em silêncio.
func _make_harness(label: String) -> Dictionary:
	if _stage == null:
		return {}
	var stage := Node3D.new()
	stage.name = label
	_stage.add_child(stage)
	var w := VoxelWorld.new()
	w.setup_world(stage)
	w.generate(Main.SEED)
	# Sem `AetherField` no harness: nenhuma das oito checagens pergunta ao Éter, e o campo é o
	# único estado que o escoamento NÃO toca (§3.5 — massa conservada por coluna, no grid).
	var h := {"stage": stage, "world": w, "log": [], "sim": null}
	if ResourceLoader.exists(SIM_PATH, "GDScript"):
		var ss: GDScript = load(SIM_PATH)
		var sim = ss.new()
		sim.call("setup", w)
		h["sim"] = sim
	# O log próprio do harness: sem ele a checagem 5 nao teria como dizer que a agua entrou
	# pelo caminho do evento, e `block_changed` e justamente a porta pela qual o escoamento fica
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
func _names_in(obj: Object, lista: Array[String]) -> int:
	var n: int = 0
	if obj == null:
		return 0
	for m: String in lista:
		if obj.has_method(m):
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


## A assinatura da ausência: o que falta, e o estado lido de onde a peça deveria estar.
func _signature(extra: String) -> String:
	var g: Variant = _gen(_h_geo)
	var w: Variant = _h_geo.get("world")
	var sim: Variant = _h_geo.get("sim")
	var dg: Dictionary = _main.diagnostics() if _session_ok() else {}
	return ("ausencia: %s || gen.river_columns=%s gen=%d/%d sim.gd=%s sim=%d/%d "
		+ "FLOW_PER_TICK=%.0f FLOW_QUEUED=%.0f WATER_MIN_DEPTH=%.0f "
		+ "MESH_FRAME_BUDGET_US=%.0f mesh_frame_worst=%s diagnostics[%s]=%s") % [
		extra,
		"sim" if _has_method_in(g, "river_columns") else "NAO",
		_names_in(g, GEN_METHODS), GEN_METHODS.size(),
		"sim" if ResourceLoader.exists(SIM_PATH, "GDScript") else "NAO",
		_names_in(sim, SIM_METHODS), SIM_METHODS.size(),
		_scr_const(SIM_PATH, "FLOW_PER_TICK"), _scr_const(SIM_PATH, "FLOW_QUEUED"),
		_scr_const(SIM_PATH, "WATER_MIN_DEPTH"),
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
## A lâmina mínima é o `WATER_MIN_DEPTH + 1` do §3.5: uma coluna rasa demais para ceder não é
## candidata, e aceitá-la faria a checagem 5 falhar pela cláusula de conservação em vez do
## caminho.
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
			if _lamina(w, c.x, c.y, wy) < CAVA_LAMINA_MIN:
				continue
			var cells: Array = []
			for k in CAVA_DEPTH:
				cells.append(Vector3i(nb.x, top - k, nb.y))
			var escolha := {"rio": c, "wy": wy, "cava": cells, "fonte": wy, "borda": top,
					"delta": top - wy, "lamina": _lamina(w, c.x, c.y, wy)}
			h["cava_escolhida"] = escolha
			return escolha
	h["cava_escolhida"] = {}
	return {}


## Quantos `WATER` contíguos a coluna tem descendo de `wy` — a lâmina que o §3.5 conserva.
func _lamina(w: VoxelWorld, x: int, z: int, wy: int) -> int:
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
	var out := {"n": 0, "min": 2.0, "max": -1.0, "todos": 0, "b0": 0, "grupos": 0,
		"ymin": 1e9, "ymax": -1e9}
	var arr: Array = mesh.surface_get_arrays(wi)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var topo := float(wy) + 1.0 - VoxelWorld.WATER_TOP_DROP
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
		# Um grupo é o topo desta célula quando os QUATRO cantos estão no plano de topo (a
		# lateral tem dois, e o fundo da célula está em `wy`, não em `topo`) e os quatro caem
		# no retângulo de `c`. Nenhum outro grupo satisfaz os dois: o topo do vizinho tem três
		# cantos fora.
		var dentro := true
		for k in 4:
			var v: Vector3 = verts[i0 + k]
			if absf(v.y - topo) > 0.001:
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


# §5.1 item 6 — a cláusula de massa do §3.5: nível assenta no nível da fonte, nunca acima.

func _test_agua_nao_sobe() -> bool:
	var h: Dictionary = _h_flow
	var sc: Dictionary = _cava(h)
	if sc.is_empty() or not _rodar_sim(h):
		return _check(false, "agua_nao_sobe", _signature(
			("sem escoamento nao ha coluna para censar, e a assercao de hoje e verdadeira por "
			+ "ausencia de movimento, nao por regra de nivel: nada empurra agua para cima | cava=%s")
			% str(sc.get("cava", []))))
	var w: VoxelWorld = h["world"]
	var acima := 0
	var molhadas := 0
	for cell: Vector3i in (sc["cava"] as Array):
		if w.get_block(cell) == WATER:
			molhadas += 1
	# Acima do nível da fonte, na MESMA coluna da cava: é onde uma água que "sobe" apareceria.
	for y in range(int(sc["fonte"]) + 1, VoxelConfig.CHUNK_SIZE_Y):
		if w.get_block(Vector3i((sc["cava"][0] as Vector3i).x, y, (sc["cava"][0] as Vector3i).z)) \
				== WATER:
			acima += 1
	return _check(acima == 0 and molhadas >= 1, "agua_nao_sobe",
		"acima_da_fonte=%d molhadas=%d fonte=%d cava=%s" % [
			acima, molhadas, int(sc["fonte"]), str(sc["cava"])])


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
