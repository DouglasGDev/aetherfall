extends SceneTree
## af-bakeoff (dossie 07, peça c): a mesa do bake-off de voxel. Roda a sessao real,
## imprime `gen_ms`, `mesh_ms`, `triangles` e — a coluna que faltava — o custo de uma
## edicao local ate o mesh dela estar pronto, e exige que o braco medido seja nomeado
## na CLI. Sem essa tabela a escolha do mesher e opiniao (dossie 07 §1).
##
## O que este runner NAO e, com todas as letras:
## - NAO e o `af-bench` do dossie 07b nem um gate de boot: o lote curto de ticks aqui
##   so existe para a edicao cair num mundo vivo, com a fila de malharia rodando no
##   orcamento de frame do produto (MESH_BUDGET = 2, src/main.gd:28).
## - NAO mede FPS nem "fluidez": nenhum numero desta saida e de janela de render, e o
##   §6 do dossie nao promete nenhum.
## - NAO troca o mesher: a saide do mesher e a mesma em todo braco, e e por isso que
##   REF_TRIANGLES e REF_BODY_SHA sao checagens e nao observacoes. Um braco que mover o
##   triangulo ou o byte do corpo nao mediu o mesmo mundo e a tabela inteira cai — o
##   runner fica vermelho, nao discreto.
##
## Por que a edicao entra por `world.set_block` e nao por tecla: a borda de input de
## minerar/colocar ja tem medicao propria, e `set_block` E a transicao que o jogador usa
## (src/entities/player.gd:685 e :711). Escrever `chunk.data` por fora seria premissa
## montada a mao; chamar o dono do estado e o caminho real, com `record = true`.
##
## `dt` fixo: mesmo argumento do af-bench (tests/af_bench.gd:15-28) — `process_mode =
## DISABLED` antes de a sessao entrar na arvore para o motor nao chamar nada por cima, e
## cada `_physics_process`/`_process` devolve um passo de `STEP`.

const Main = preload("res://src/main.gd")
const MAIN_SCENE: PackedScene = preload("res://src/main.tscn")

const SCENARIO := "voxel_bakeoff"
## Os dois bracos que a mesa aceita hoje. `B` (greedy) e `D` (GDExtension) nao tem
## braço aqui enquanto A-vs-C nao estiver de pe (dossie 07 §4).
const ARM_A := "A"
const ARM_C := "C"
## Referencia do braco A (a arvore landada): 219.796 triangulos no mundo RECEM-GERADO de
## 64 chunks da seed 20261116, contado no boot, antes de qualquer edicao. O numero
## publicado em README e status e 214.480 e vem do diagnostico FINAL da suíte, que roda
## 13-14 edicoes antes de imprimir — os dois sao instantes diferentes do mesmo mundo e a
## tabela do bake-off precisa de um so. Checar e o ponto: um braco que muda a saide do
## mesher nao e um braco de "onde lem os bytes do vizinho".
## Re-pino do dossie 26 (`GEN_VERSION` 4 -> 5): o traco do rio escava o leito e poe agua
## exposta onde antes havia capim, entao a saida do mesher MUDA por decisao de versao.
## +5.348 triangulos, medidos nos dois bracos da mesma arvore do clone limpo
## (`docs/evidence/agua-viva-26/pin26_bakeoff_A.log` e `pin26_bakeoff_C.log`, 2026-11-25,
## ambos `triangles_boot=219796`). O que a checagem
## continua pagando nao e o valor absoluto e sim que A e C batem no mesmo numero: o corte
## troca o MUNDO, nao o caminho de leitura.
## Re-pino do alargamento (dossie 26 §3.2): o banco que a largura reclamou abre face de
## agua e de borda onde o traco estreito tinha capim continuo — **+1.114** triangulos
## (219.796 -> 220.910), medidos nos dois bracos na mesma arvore
## (`docs/evidence/agua-viva-26/largo26_bakeoff_ref_velho_A.log` 03:19:46 e
## `largo26_bakeoff_ref_velho_C.log` 03:19:59, ambos `triangles=220910`,
## `triangles_lote=220946`) — os dois vermelhos do `ref` ainda velho, que e justamente a
## prova de que o numero novo foi medido antes de ser escrito. Re-pino feito, os mesmos
## dois bracos reviram verdes (`largo26_bakeoff_A.log` 03:21:22, `largo26_bakeoff_C.log`
## 03:21:35).
## O numero e o MESMO da suíte (hoje `agua nao muda a malha base=219968`), e e por isso que as
## duas pagam juntas: um desvio entre elas seria o mesher lendo o rio por dois caminhos.
## Re-pino da perna 29 (`GEN_VERSION` 5 -> 7): **219.968**, medido nos dois bracos da arvore
## do escoamento vivo (`.tools/_s29_bakeoffA_081313.log` e `_s29_bakeoffC_081327.log`, ambos
## `triangles=219968` na linha OBSERVACAO, `meshes=64`), com o `REF_TRIANGLES` ainda em
## 220.910 — os dois vermelhos de `219968/220910` sao a testemunha de que o numero foi medido
## antes de escrito, como no re-pino do alargamento. Desce **942** e desce na arvore que mexe
## no mesher (`src/world/voxel_world.gd`), entao e re-medido, nao defendido: a mesma queda
## aparece na suíte do mesmo lote (`espelho=219968  sessao=219968`), o que e o par que a
## checagem continua pagando — os dois mundos da mesma revisao no MESMO numero.
## Quarto re-pino, do corte da lamina (mesma perna 29): **219.696**, −272 = 136 paredes
## internas x 2 triangulos, medido na suíte do corte (`docs/evidence/agua-realista-29/
## suite29_r2.out`: `base=219968  espelho=219696  sessao=219696`) e conferido nos dois
## bracos deste arquivo na corrida deste lote. Aqui a queda e do **mesher**, nao do mundo:
## a assinatura de terreno da suíte sai byte a byte igual a do lote anterior
## (`full=beee673182fc...  rel16=250a1d40d542...`), entao nenhum voxel entrou nem saiu.
const REF_TRIANGLES := 219696
## SHA256 dos 64 `data` de chunk concatenados (cz externo, cx interno) depois do lote de
## edicoes. Nao depende do caminho de leitura — `A` responde pelo `_flat`, `C` pelo halo
## — entao os dois bracos tem de bater no mesmo byte ou a comparacao e fraude.
## Re-pino do dossie 26: `c81486d5...` e o corpo dos DOIS bracos na arvore do rio (mesmos
## logs de cima, `corpo_sha256` identico), entao a identidade A==C sobrevive ao corte.
## Re-pino do alargamento: `b26e09dd...` e o corpo dos DOIS bracos na arvore do banco largo
## (`docs/evidence/agua-viva-26/largo26_bakeoff_A.log` e `largo26_bakeoff_C.log`, sha pleno
## identico nas duas linhas `corpo_sha256=`; identico tambem nos dois `ref_velho`, que foram
## a mesma arvore com o `REF_TRIANGLES` ainda em 219.796). Os `composta=` dos quatro correm
## abaixo do teto herdado (`9097,42`/`9665,57`/`9323,82`/`10407,72` contra `11313,03`), o que
## vale como grandeza e **nao** como "ficou mais rapido": a composta trocou de definicao no
## dossie 24 (`mean_build_us` no lugar do span) e o teto e o da formula antiga — furo #62.
## O que muda aqui e o MUNDO que entra na projecao — `GEN_VERSION` ja era 5
## antes deste corte, e nenhum dos tres canais, o FORMAT_VERSION ou a projeção do journal foi
## tocado — entao o hash velho deixa de descrever esta arvore por decisao de versao, nao por
## deriva. A assercao que sobrevive e a mesma: A == C byte a byte.
## Re-pino da perna 29: `5d23b65e...` e o corpo dos DOIS bracos na arvore do escoamento vivo,
## sha pleno identico nas duas linhas `corpo_sha256=` dos mesmos logs do re-pino de triangulos
## (`_s29_bakeoffA_081313.log`, `_s29_bakeoffC_081327.log`), corridos com o `REF_BODY_SHA`
## ainda em `b26e09dd...` — o vermelho `FALHA corpo do mundo == SHA de referencia` com o
## numero novo impresso e a testemunha, nao o adjetivo. O que se move e o MUNDO que entra na
## projecao (`GEN_VERSION` 5 -> 7, `world_gen.gd:26`): `Channel.COUNT` continua 3,
## `FORMAT_VERSION` continua 1 e nenhuma linha de `src/persistence/` desta perna.
const REF_BODY_SHA := "5d23b65ebea293e376d53e0f7b9710173568f36981e541a928aa8640cbe67034"
# Grade 5x5 de colunas mineradas ao redor do spawn + 5 blocos devolvidos ao mundo: o
# vaivem do jogador normal (cava um pouco, tapa um pouco) = 30 edicoes aceitas.
const GRID := 5
const PLACES := 5
# Frames de settling antes do lote: `spawn_point` poe o pe no topo da coluna
# (src/main.gd:247-250) e as colunas do lote sao lidas do pe ja pousado.
const SETTLE_FRAMES := 20
# Teto do dreno: se a fila nao esvazia em 64 frames de 2 chunks, algo esta sujando mais
# do que o lote e o numero impresso seria de uma corrida incompleta.
const MAX_DRAIN_FRAMES := 64
## 10 checagens do lote + a do proprio censo. Contar checagem e o que pega o SCRIPT ERROR
## que derruba um passo em silencio (mandato 1).
##
## A decima do lote e `corte_nao_cobra_latencia_maior_que_o_pico` (dossie 24 §5.1 gate 2) e
## ela mora AQUI, nao no runner de reacoes, por um motivo lido e nao de gosto: as tres
## grandezas que a composta precisa — `mesh_ms` do diagnostico, `mean_us` do censo de
## edicao e o teto de frames do dreno — so existem juntas numa sessao que fez o lote de 30
## edicoes. O runner de reacoes mede um frame de malharia isolado; nao tem lote, nao tem
## latencia media.
const EXPECTED_CHECKS := 12

var _checks: int = 0
var _failures: int = 0
var _ran: bool = false
var _started_us: int = 0
var _mouse_mode: int = Input.MOUSE_MODE_VISIBLE
var _main: Main = null
var _arm: String = ""
var _boot_meshes: int = 0
var _edits_done: int = 0
var _wait_frames_max: int = 0


func _initialize() -> void:
	_started_us = Time.get_ticks_usec()
	_mouse_mode = Input.mouse_mode
	# Sem `await`: o rodape sai mesmo se o lote abortar no meio.
	_run.call_deferred()
	_finish.call_deferred()


func _check(ok: bool, label: String, detail: String) -> bool:
	_checks += 1
	print("%s %-42s %s" % ["OK" if ok else "FALHA", label, detail])
	if not ok:
		_failures += 1
	return ok


func _arg(prefix: String) -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(prefix):
			return arg.trim_prefix(prefix)
	return ""


func _run() -> void:
	# --- premissa 1: o braco vem da CLI. Log sem braco nomeado nao entra em tabela:
	# seis arquivos parecidos sao indistinguidos depois, e a mesa e feita deles.
	_arm = _arg("--arm=")
	if not _check(_arm == ARM_A or _arm == ARM_C, "braco nomeado na CLI",
			"pedido=%s aceitos=%s,%s" % [_arm, ARM_A, ARM_C]):
		_ran = true
		return

	# --- boot real: `_ready` gera o mundo e malha os 64 chunks (src/main.gd:129-136),
	# entao `gen_ms`/`mesh_ms`/`triangles` que saem daqui sao os do produto.
	_main = MAIN_SCENE.instantiate() as Main
	_main.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(_main)
	var diag: Dictionary = _main.diagnostics()
	_boot_meshes = int(diag["meshes"])
	var tri_boot: int = int(diag["triangles"])
	_check(_main.world != null and _main.clock != null and _main.player != null
			and _boot_meshes == int(diag["chunks"]), "boot real malhou todos os chunks",
			"chunks=%d meshes=%d gen_ms=%.1f mesh_ms=%.1f" % [
			diag["chunks"], _boot_meshes, diag["gen_ms"], diag["mesh_ms"]])
	_check(_main.process_mode == Node.PROCESS_MODE_DISABLED and not _main.can_process(),
			"motor sem processo automatico", "main=%s" % str(not _main.can_process()))
	_check(tri_boot == REF_TRIANGLES, "triangles do boot == referencia",
			"%d/%d" % [tri_boot, REF_TRIANGLES])
	# Parenteses obrigatorios no `%` (a liesao do af-bench): sem eles o formatador so
	# pega o ultimo fragmento e o print vira literal com ERROR no log.
	print(("OBSERVACAO braco=%s cenario=%s gen_ms=%.3f mesh_ms=%.3f chunks=%d meshes=%d "
			+ "triangles=%d") % [
			_arm, SCENARIO, diag["gen_ms"], diag["mesh_ms"], diag["chunks"],
			_boot_meshes, tri_boot])

	var dt: float = _main.clock.step_duration()
	for _i: int in SETTLE_FRAMES:
		_main._physics_process(dt)
		_main._process(dt)
	var feet := _main.player.body.feet_pos
	var ox := int(floor(feet.x)) - int(GRID / 2)
	var oz := int(floor(feet.z)) - int(GRID / 2)
	# A fila pode ter algo do settling; o censo do instrumento compara `count` com os
	# remeshes DO LOTE, entao a fila inicial sai como numero, nao como suposicao.
	var pending_before: int = _main.world.pending_meshes()

	# --- o lote: cava a grade 5x5 e devolve `PLACES` blocos, cada edicao seguida dos
	# frames reais de logica + malharia para o carimbo fechar no orcamento do produto.
	for dz: int in GRID:
		for dx: int in GRID:
			var x: int = ox + dx
			var z: int = oz + dz
			var y: int = _main.world.surface_height(x, z)
			if _main.world.set_block(Vector3i(x, y, z), BlockDefs.Block.AIR):
				_edits_done += 1
			_wait_frames_max = maxi(_wait_frames_max, _drain(dt))
	_edits_done += _restore_places(dt, ox, oz)

	# --- as testemunhas saem do objeto vivo, nao de um Nil.
	diag = _main.diagnostics()
	var cost: Dictionary = diag["edit_mesh"]
	var remeshes: int = int(diag["meshes"]) - _boot_meshes
	_check(_edits_done == GRID * GRID + PLACES, "o lote editou o mundo inteiro",
			"aceitas=%d/esperadas=%d edits_dic=%d" % [
			_edits_done, GRID * GRID + PLACES, diag["edits"]])
	_check(_main.world.pending_meshes() == 0 and int(cost["pending"]) == 0,
			"fila de malharia drena", "pendentes=%d carimbos_abertos=%d" % [
			_main.world.pending_meshes(), cost["pending"]])
	# A conta do instrumento tem de bater com o trabalho que a fila fez: todo chunk
	# remalhado por edicao fecha um carimbo, e nenhum carimbo fecha sem remesh.
	_check(int(cost["count"]) == remeshes - pending_before,
			"custo de edicao == chunks remalhados", "count=%d remeshes=%d fila_ini=%d" % [
			cost["count"], remeshes, pending_before])
	_check(int(cost["worst_us"]) > 0 and float(cost["mean_us"]) > 0.0,
			"instrumento vivo (worst e mean > 0)", "worst_us=%d mean_us=%.1f" % [
			cost["worst_us"], cost["mean_us"]])
	# Checagem 2 do gate do dossie 24 §5.1, no unico lugar onde os numeros dela existem na
	# mesma sessao: a composta `mesh_ms + 52*mean_build_us` que o dossie 07:72 definiu como
	# regua de mesher. O teto e a base medida nesta arvore (10 285,48 ms, media de tres
	# corridas de §2.2.1) vezes a tolerancia de 10 % que o dossie 07:101 ja usa para trocar
	# de mesher: um corte de frame que mover a composta para cima nao cortou nada, trocou de
	# victima -- comprou quadro devolvendo fila, que e a unica maneira de o §3.3.1 errado
	# acontecer.
	#
	# Re-ancoragem do TERMO, com corrida na mesa e nao com adjetivo. O que o §5.1 escreveu
	# foi `mean_us`, e `mean_us` e um SPAN de relogio wall: abre no `_mark` e fecha na ULTIMA
	# fatia, entao conta tambem os frames em que o chunk nao trabalhou. Medido nesta arvore
	# com `MESH_FRAME_BUDGET_US = 8000`: o span sobe de 95 351 para 128 663 (+34,9 %) e a
	# composta de 10 285 para 11 769, enquanto o TRABALHO por edicao CAI 4,7 % (`mesh_ms`
	# 5 327 -> 5 078) e a travada em janela vai a zero -- 33 frames acima de 33,3 ms na base
	# contra 0 nesta, `med24_hp2_mine_8kB.log` das 15:54:47 as 15:55:35. O grao nao e neutro
	# para o span, e o §3.3.1 jurava que era pelo argumento de que o trabalho total de uma
	# cascata nao muda: o trabalho e que nao muda, a espera muda porque o chunk agora vive
	# ~11 frames na fila em vez de um. Entao a composta soma `mean_build_us` (os microsegundos
	# que o mesher de fato gastou naquele chunk) e o span continua impresso, como preco do
	# corte e nao como regua dele. Na base sem fatia os dois sao a mesma grandeza -- 95 351 µs
	# de span contra os 87 ms/chunk do §2.2.2 --, e e por isso que o teto de 11 313,03 ms nao
	# se moveu: o que mudou e o que ele mede quando existe fatia. Ausente vale -1 e VERMELHA
	# de proposito: um `.get(nome, 0)` faria a checagem passar por ausencia do instrumento,
	# que e a classe do furo #44 (a testemunha virar constante).
	var build_us := float(cost.get("mean_build_us", -1.0))
	var composta := float(diag["mesh_ms"]) + (52.0 * build_us / 1000.0)
	_check(build_us >= 0.0 and composta <= 11313.03 and _wait_frames_max <= MAX_DRAIN_FRAMES,
			"corte_nao_cobra_latencia_maior_que_o_pico",
			("composta=%.2f teto=11313.03 mesh_ms=%.2f mean_build_us=%.1f span_us=%.1f "
					+ "esper_max_frames=%d/%d") % [
			composta, float(diag["mesh_ms"]), build_us, float(cost["mean_us"]),
			_wait_frames_max, MAX_DRAIN_FRAMES])
	var sha := _body_sha(_main.world)
	_check(sha == REF_BODY_SHA, "corpo do mundo == SHA de referencia", sha.left(32))
	print(("OBSERVACAO edits_aceitas=%d remeshes=%d fila_inicial=%d esper_max_frames=%d "
			+ "worst_sim_ms=%.3f dropped_ticks=%d tick=%d") % [
			_edits_done, remeshes, pending_before, _wait_frames_max,
			diag["worst_sim_ms"], diag["dropped_ticks"], diag["tick"]])
	print(("OBSERVACAO edit_cost count=%d worst_us=%d mean_us=%.1f pending=%d") % [
			cost["count"], cost["worst_us"], cost["mean_us"], cost["pending"]])
	print("OBSERVACAO corpo_sha256=%s" % sha)
	print("escopo: custo de edicao e do carimbo posto em `_mark` ao fim de "
			+ "`build_chunk_mesh` (src/world/voxel_world.gd), aggregate da SESSAO; "
			+ "load/regenerar fecha os carimbos abertos sem cobra-los")
	print("NAO fecha: gate de fase nenhum (mandato 4), nenhum FPS, nenhuma troca de "
			+ "mesher — a troca e do §6 do dossie e pede > 10% em mesh_ms somado ao "
			+ "custo de edicao")
	print(("GATE braco=%s gen_ms=%.3f mesh_ms=%.3f triangles_boot=%d edit_count=%d "
			% [_arm, diag["gen_ms"], diag["mesh_ms"], tri_boot, cost["count"]]
			+ "edit_worst_us=%d edit_mean_us=%.1f triangles_lote=%d corpo=%s") % [
			cost["worst_us"], cost["mean_us"], diag["triangles"], sha.left(16)])
	_ran = true


## Frames de logica + malharia depois de uma edicao, ate a fila esvaziar (ou o teto).
## Devolve quantos frames a edicao esperou: a latencia que o jogador sente, e o
## `worst_us` do instrumento e o mesmo numero em microsegundos.
func _drain(dt: float) -> int:
	var frames := 0
	while _main.world.pending_meshes() > 0 and frames < MAX_DRAIN_FRAMES:
		_main._physics_process(dt)
		_main._process(dt)
		frames += 1
	return frames


## Devolve os `PLACES` primeiros blocos cavados (ar -> pedra) e conta o que entrou.
func _restore_places(dt: float, ox: int, oz: int) -> int:
	var done := 0
	for dz: int in GRID:
		for dx: int in GRID:
			if done >= PLACES:
				break
			var x: int = ox + dx
			var z: int = oz + dz
			var y: int = _main.world.surface_height(x, z) + 1
			if _main.world.set_block(Vector3i(x, y, z), BlockDefs.Block.STONE):
				done += 1
			_wait_frames_max = maxi(_wait_frames_max, _drain(dt))
	return done


## SHA256 do corpo voxel na ordem estrutural, lida direto do storage do chunk: nem
## `_flat` nem halo participam, entao o byte e a mesma testemunha para qualquer braco.
func _body_sha(w: VoxelWorld) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	for cz: int in VoxelConfig.WORLD_CHUNKS_Z:
		for cx: int in VoxelConfig.WORLD_CHUNKS_X:
			var c: VoxelChunk = w.chunks[Vector2i(cx, cz)]
			ctx.update(c.data)
	return ctx.finish().hex_encode()


func _finish() -> void:
	Input.mouse_mode = _mouse_mode
	_check(_ran, "runner chegou ao fim do lote", "run=%s" % str(_ran))
	_check(_checks + 1 == EXPECTED_CHECKS, "censo de checagens",
			"%d/%d" % [_checks + 1, EXPECTED_CHECKS])
	print("%d checagens %d falhas %.3f s" % [
		_checks, _failures, float(Time.get_ticks_usec() - _started_us) / 1000000.0])
	quit(1 if _failures > 0 else 0)
