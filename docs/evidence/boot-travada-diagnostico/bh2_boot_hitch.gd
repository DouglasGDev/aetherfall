extends Node
## Sonda da TRAVADA DE BOOT — a queixa do dono, em numero: "ao carregar o game, da umas travadas".
##
## Por que existe mais uma sonda em vez de rodar a `.tools/hitch_probe_v2.gd`: as tres janelas que
## ela abre para amostrar sao exatamente as tres coisas que escondem o carregamento.
## 1. `if not _flags["llm"]: _main.llm_host.set_process(false)` — com o braco `llm=false` (e com
##    `all`, que tambem liga o hospedeiro) nada do pack roda;
## 2. `_process_gate()` so abre a amostragem depois que `host.state` sai de `ocioso`/`carregando`,
##    ou seja, os tres frames caros do `load_pack`/`ctx_probe` ficam FORA da serie por construcao;
## 3. `WARMUP_FRAMES = 20` descarta os vinte primeiros quadros, que sao o boot, o dreno da fila de
##    malha e a compilacao de pipeline do shader de agua e do da flora.
## Nao e defeito da v2 — ela foi escrita para medir o regime estacionario ("caminhando e lavrando,
## o que trava?"), e o `>=33,3ms=0` que ela publica nunca afirmou nada sobre o load. E a cobrancia
## do mandato 1 com rosto de instrumento: um verde so vale pela janela que amostrou.
##
## O que esta sonda faz de diferente: NENHUM filtro. Amostra todo frame desde o primeiro, marca o
## vao de `_ready` (que nao e frame — e um bloqueio dentro de `add_child`, com a janela ainda sem
## pintar) e atribui cada frame por testemunha causal, nao por horario:
## - `llm` = o delta de `AfMindRuntime.requests_issued`, o contador que a propria runtime incrementa
##   dentro de `_passo_do_pack()` (`load_pack` base, `load_pack` gguf, `ctx_probe`). Nenhum outro
##   caminho no `src/` mexe nesse contador, entao delta > 0 significa "a extensao rodou sincrona
##   neste frame" — que e o mecanismo da queixa, lido na fonte;
## - `malha` = `last_mesh_ms()` com a clausula `fila_aberta` da v2 (a fila abre no frame anterior
##   a esta amostra, porque a sonda e PAI do `main` e o `_process` dela roda antes);
## - `compila` = a soma dos cinco monitores `PIPELINE_COMPILATIONS_*`;
## - `flora` = o delta de `_us_total` do desenhador, que e o `gasto` do proprio quadro
##   (`vegetation_fx.gd:389`), lido como inteiro cru: `diagnostics()` do desenhador e do `main`
##   NAO sao chamados por quadro de proposito — `Vegetation.stats()` faz `census()` sobre 16 384
##   colunas, entao a testemunha mediria a si mesma (a mesma pena do #44/#56);
## - `tick` = delta de `clock.tick`;
## - `sem_origem` = o resto, com o indice do quadro impresso para a passada seguinte caçar a causa.
##
## `--llm=off` e o braco de ablacao: o host e criado dentro de `main._ready()` e o primeiro
## `_process()` dele so acontece no quadro SEGUINTE ao `add_child`, entao desligar o processo do
## no logo apos o `add_child` voltar impede o `_begin()` inteiro sem escrever em `src/`. E assim
## que a sonda separa "carregar o modelo de 2,74 GB" de "gerar o mundo" com a mesma semente e o
## mesmo mundo, que e o que a regra 3 do ciclo de trabalho pede antes de propor corte.
##
## O que ela NAO faz, declarado: nao toca `user://` (nenhum save, nenhum load, nenhum slot — o
## incidente do `alpha` e o #310), nao sintetiza input (nada de `Input.action_press`: o alvo e o
## load, nao o passeio), nao sai da janela sem `quit()` e nao roda em paralelo com outra carga
## (a guarda do concorrente e impressa no cabecalho; o numero de timing e do concorrente).

const Main = preload("res://src/main.gd")
const MAIN_SCENE: PackedScene = preload("res://src/main.tscn")

## A mesma janela de travada da casa: um frame de 60 Hz sao 16,67 ms, e 33,33 ms sao dois frames.
const HITCH_US := 33333
## Chao do bucket `flora`: abaixo disto o desenhador e ruído dentro de um frame caro de outra coisa.
const VEG_US := 2000

var _secs := 40.0
var _llm := true
var _main: Main = null
var _done := false
var _start_ms := 0
var _last_us := 0
var _halt_ms := 0
var _n := 0

## O vao de `_ready`: nenhum frame nasce dentro dele, entao nao e amostra — e bloqueio.
var _ready_us := 0
var _first_after_ready_us := 0

var _period := PackedInt64Array()
var _proc := PackedInt64Array()
var _phys := PackedInt64Array()
var _mesh := PackedInt64Array()
var _built := PackedInt64Array()
var _pend := PackedInt64Array()
var _req := PackedInt64Array()
var _passo := PackedInt64Array()
var _pipe := PackedInt64Array()
var _veg := PackedInt64Array()
var _ticks := PackedInt64Array()
var _calls := PackedInt64Array()
var _vram := PackedInt64Array()
var _estado := PackedStringArray()
var _origem := PackedStringArray()
var _ms_boot := PackedInt64Array()

var _prev_req := 0
var _prev_pipe := 0
var _prev_veg := 0
var _prev_tick := 0
var _prev_built := 0
var _prev_ms := 0
var _estado_visto := ""
var _passo_visto := -1
var _llm_frames := 0
var _ponte_colhida := false
var _multi := 0
var _per_max := 0
var _idx_max := -1


func _ready() -> void:
	var s := _arg("--seconds=")
	if not s.is_empty():
		_secs = float(s)
	_secs = clampf(_secs, 5.0, 180.0)
	_llm = _arg("--llm=") != "off"
	_start_ms = Time.get_ticks_msec()
	_halt_ms = _start_ms + int((_secs + 90.0) * 1000.0)
	print("== boot_hitch segundos=%.0f llm=%s user_args=%s ==" % [_secs, str(_llm),
			str(OS.get_cmdline_user_args())])
	print("relogio local=%s  utc=%s  (#58: o amostrador grava UTC, esta folha grava os dois)" % [
		Time.get_datetime_string_from_system(),
		Time.get_datetime_string_from_system(true)])
	print("engine pela linha 1 do stdout (banner)  display=%s  gpu=%s  hz_fisica=%d" % [
		DisplayServer.get_name(), RenderingServer.get_video_adapter_name(),
		Engine.get_physics_ticks_per_second()])
	print_disco()
	var tree: SceneTree = get_tree()
	if not tree.has_signal(&"process_frame"):
		print("FALHA SceneTree sem process_frame: nada medido")
		_finish(5)
		return
	tree.process_frame.connect(_on_frame)
	# O relogio de frames comeca ANTES do `add_child`: o primeiro `period` medido e o vao entre
	# o fim do `_ready` do `main` e o primeiro frame pintado — que e onde o dono ve a janela parada.
	_last_us = Time.get_ticks_usec()
	var t0 := Time.get_ticks_usec()
	_main = MAIN_SCENE.instantiate() as Main
	add_child(_main)
	if not _llm and _main.llm_host != null:
		_main.llm_host.set_process(false)
	_ready_us = Time.get_ticks_usec() - t0
	_prev_ms = Time.get_ticks_msec()
	var d: Dictionary = _main.diagnostics()
	# Duas grandezas, um rotulo cada: o `llm_host` EXISTE mesmo no braco off (o no nasce no `main`,
	# a sonda so `set_process(false)` nele), e o que a bandeira da CLI diz e se ele esta LIGADO.
	# A linha imprimia so a primeira sob o nome `llm=` — no braco B ela said `true` com o modelo
	# parado e os pedidos em zero, que e o rosto de instrumento do "rotulo e corpo divergem".
	print(("BOOT_BLOQUEIO  main_ready_ms=%.0f  gen_ms=%s  mesh_ms=%s  resto_ms=%.0f  "
			+ "host_existe=%s  llm_ligado=%s") % [
		float(_ready_us) / 1000.0, _num(d.get("gen_ms", -1.0)), _num(d.get("mesh_ms", -1.0)),
		float(_ready_us) / 1000.0 - float(d.get("gen_ms", 0.0))
			- float(d.get("mesh_ms", 0.0)),
		str(_main.llm_host != null), str(_llm)])
	print("user:// intocado: a sonda nao salva nem carrega slot nenhum (o #310 fica fora do escopo)")


func _num(v: Variant) -> String:
	return "%.1f" % float(v)


## Os tres fatos de disco que decidem se o bucket `llm` pode existir nesta arvore (mandato 1: o
## numero ausente e NOMEADO, nao um zero que parece leitura). `#38`: a `.dll` de `native/` e
## gitignored, entao clone limpo nao tem pack — a linha diz "ausente" em vez de mentir 0 ms.
func print_disco() -> void:
	var root: String = ProjectSettings.globalize_path("res://")
	print("disco  runtime=%s  modelo=%s  extensao=%s" % [
		_tam(root + ".tools/llama/runtime/llama.dll"),
		_tam(root + "models/qwen3.5-4b-q4_k_m.gguf"),
		_tam(root + "native/af_mind/bin/af_mind.dll")])


func _tam(caminho: String) -> String:
	if not FileAccess.file_exists(caminho):
		return "ausente"
	var f := FileAccess.open(caminho, FileAccess.READ)
	if f == null:
		return "ausente (abertura falhou)"
	var n: int = f.get_length()
	f.close()
	return "%d B" % n


func _arg(prefix: String) -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with(prefix):
			return a.trim_prefix(prefix)
	for a: String in OS.get_cmdline_args():
		if a.begins_with(prefix):
			return a.trim_prefix(prefix)
	return ""


func _process(_delta: float) -> void:
	if _done:
		return
	if Time.get_ticks_msec() > _halt_ms:
		print("FALHA prazo global estourou  amostras=%d  llm_frames=%d" % [_n, _llm_frames])
		_finish(3)


func _on_frame() -> void:
	if _done:
		return
	var now := Time.get_ticks_usec()
	var period: int = now - _last_us
	_last_us = now
	if _n == 0:
		_first_after_ready_us = period
		print("PRIMEIRO_FRAME  periodo_ms=%.2f  ms_do_boot=%d" % [
			float(period) / 1000.0, Time.get_ticks_msec() - _start_ms])
	if period <= 0:
		return
	_record(period)
	if _n >= 2 and Time.get_ticks_msec() - _prev_ms >= int(_secs * 1000.0):
		_finish(0)


func _record(period: int) -> void:
	var i := _n
	_n += 1
	_period.append(period)
	_ms_boot.append(Time.get_ticks_msec() - _start_ms)
	_proc.append(int(Performance.get_monitor(Performance.TIME_PROCESS) * 1000000.0))
	_phys.append(int(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000000.0))
	_calls.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	_vram.append(int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576))
	var pipe := 0
	for m: int in [Performance.PIPELINE_COMPILATIONS_DRAW, Performance.PIPELINE_COMPILATIONS_MESH,
			Performance.PIPELINE_COMPILATIONS_SURFACE,
			Performance.PIPELINE_COMPILATIONS_SPECIALIZATION,
			Performance.PIPELINE_COMPILATIONS_CANVAS]:
		pipe += int(Performance.get_monitor(m))
	_pipe.append(pipe - _prev_pipe)
	_prev_pipe = pipe
	_mesh.append(0)
	_built.append(0)
	_pend.append(0)
	_req.append(0)
	_veg.append(0)
	_ticks.append(0)
	_estado.append("")
	_passo.append(0)
	_origem.append("")
	if _main == null:
		_origem[i] = "sem cena"
		_estado[i] = "-"
		return
	var world = _main.world
	if world != null:
		var built := world.meshes_built()
		_built[i] = built - _prev_built
		_prev_built = built
		_pend[i] = world.pending_meshes()
		# A clausula da v2, herdada com o motivo: com fatia o quadro gasta os 8 ms do teto e nao
		# fecha chunk nenhum, entao `built > 0` sozinho passaria a somar so a ULTIMA fatia.
		var fila_aberta: bool = _pend[i] > 0 or (i > 0 and int(_pend[i - 1]) > 0)
		_mesh[i] = int(world.last_mesh_ms() * 1000.0) if (fila_aberta or _built[i] > 0) else 0
	var host = _main.llm_host
	if host != null:
		var q: int = host.requests_issued
		_req[i] = q - _prev_req
		_prev_req = q
		_estado[i] = host.state
		_passo[i] = int(host._passo)
		if host.state != _estado_visto or int(host._passo) != _passo_visto:
			print("LLM_QUADRO #%d  t=%d ms  periodo_ms=%.2f  %s  passo %d->%d  load_ms=%s  %s" % [
				i, _ms_boot[i], float(period) / 1000.0, host.state, _passo_visto,
				int(host._passo), "%.0f" % host.af_load_ms, host.detail])
			# O numero que a casa publica como "load" e `ext.open_ms()`
			# (src/ai/af_mind_runtime.gd:171), e `open_ms` na ponte mede a ABERTURA do runtime
			# (native/af_mind/src/mind_pack.cpp:474, depois de carregar os backends e ler a VRAM),
			# nao o `llama_model_load_from_file` de :566. O tempo do gguf mora no getter `load_ms`
			# (mind_pack.cpp:574, exposto em register_types.cpp:247) e NENHUM chamador em src/ o le.
			# Esta linha e a testemunha das duas grandezas na mesma corrida, com o RSS do SO ao lado.
			if int(host._passo) == 2 and not _ponte_colhida:
				_ponte_colhida = true
				_colhe_ponte(host)
			_estado_visto = host.state
			_passo_visto = int(host._passo)
	var clock = _main.clock
	if clock != null:
		_ticks[i] = clock.tick - _prev_tick
		_prev_tick = clock.tick
	var fx = _main.vegetation_fx
	if fx != null:
		var u: int = int(fx._us_total)
		_veg[i] = u - _prev_veg
		_prev_veg = u
	_origem[i] = _classifica(i)
	if period >= HITCH_US:
		# Os parenteses nao sao cosmeticos: `%` liga mais forte que `+`, entao `"a" + "b" % [x]`
		# formata so o segundo fragmento e imprime o `%d` cru — a linha que imprime `%d` nao mediu
		# nada, regra que a casa ja pagou nas pernas 26 e 33.
		print(("TRAVADA #%d  t=%d ms  periodo_ms=%.2f  origem=%s  llm=%d  mesh=%.2f  veg=%.2f  "
				+ "compila=%d  tick=%d  pend=%d  build=%d  draw=%d  vram=%d MB  estado=%s") % [
			i, _ms_boot[i], float(period) / 1000.0, _origem[i], _req[i], _mesh[i] / 1000.0,
			_veg[i] / 1000.0, _pipe[i], _ticks[i], _pend[i], _built[i], _calls[i], _vram[i],
			_estado[i]])


## As seis grandezas da ponte que `src/` nunca le, colhidas uma vez no frame em que o gguf entra.
## `-999` e ausencia de ponte, nao leitura: um zero aqui seria mandato 1 violado.
func _colhe_ponte(host) -> void:
	var ext = host._ponte()
	if ext == null:
		print("LLM_PONTE  sem ponte no frame do load (-999 em tudo)")
		return
	var load_ms: int = int(ext.load_ms())
	var open_ms: int = int(ext.open_ms())
	var rss_a: int = int(ext.rss_antes_bytes())
	var rss_b: int = int(ext.rss_apos_bytes())
	var vram_usada: int = int(ext.vram_used_bytes())
	var vram_base: int = int(ext.vram_base_bytes())
	var model: int = int(ext.model_bytes())
	var delta := -999.0
	if rss_a >= 0 and rss_b >= 0:
		delta = float(rss_b - rss_a) / 1048576.0
	var vram_d := -999.0
	if vram_usada >= 0 and vram_base >= 0:
		vram_d = float(vram_usada - vram_base) / 1048576.0
	print("LLM_PONTE  load_ms=%d  open_ms=%d  (o F3 publica open_ms como load)" % [load_ms, open_ms])
	print("LLM_PONTE  rss=%d->%d MB delta=%.0f  vram=%d->%d MB delta=%.0f  gguf=%d MB  gpu_offload=%d  hybrid=%d" % [
		int(float(rss_a) / 1048576.0), int(float(rss_b) / 1048576.0), delta,
		int(float(vram_base) / 1048576.0), int(float(vram_usada) / 1048576.0), vram_d,
		int(float(model) / 1048576.0), int(ext.gpu_offload()), int(ext.hybrid())])


## A categoria de um frame, por testemunha e nao por horario. Retorna a primeira que morde (para o
## balde nao somar o mesmo milissegundo duas vezes) e conta quantos frames tem mais de uma.
func _classifica(i: int) -> String:
	var mordem: Array[String] = []
	if _req[i] > 0:
		mordem.append("llm")
		_llm_frames += 1
	if _mesh[i] > 0 or _built[i] > 0:
		mordem.append("malha")
	if _pipe[i] > 0:
		mordem.append("compila")
	if _veg[i] >= VEG_US:
		mordem.append("flora")
	if _ticks[i] > 0:
		mordem.append("tick")
	if mordem.size() > 1:
		_multi += 1
	return "+".join(mordem) if not mordem.is_empty() else "sem_origem"


func _p(a: PackedInt64Array, q: float) -> int:
	if a.is_empty():
		return 0
	var c: PackedInt64Array = a.duplicate()
	c.sort()
	return int(c[clampi(int(float(c.size() - 1) * q), 0, c.size() - 1)])


func _finish(code: int) -> void:
	if _done:
		return
	_done = true
	var n := _period.size()
	if n < 2:
		print("FALHA amostra curta: %d frames" % n)
		_quit(code == 0)
		return
	var sum := 0
	var per_max := 0
	var idx_max := 0
	var over_abs := 0
	var over_rel := 0
	var congelado := 0
	var baldes := {}
	for i in n:
		var v: int = _period[i]
		sum += v
		if v > per_max:
			per_max = v
			idx_max = i
		if v >= HITCH_US:
			over_abs += 1
			congelado += v - HITCH_US
			var k: String = _origem[i]
			var b: Array = baldes.get(k, [0, 0])
			b[0] += 1
			b[1] += v
			baldes[k] = b
	var p50 := _p(_period, 0.50)
	for i in n:
		if p50 > 0 and _period[i] >= 2 * p50:
			over_rel += 1
	print("CONFIG boot_hitch  amostras=%d  hz_efetivo=%.1f  llm=%s" % [
		n, 1000000.0 / float(sum) * float(n), str(_llm)])
	print("PERIODO_MS p50=%.2f p90=%.2f p99=%.2f max=%.2f (quadro #%d) media=%.2f" % [
		p50 / 1000.0, _p(_period, 0.90) / 1000.0, _p(_period, 0.99) / 1000.0,
		per_max / 1000.0, idx_max, float(sum) / float(n) / 1000.0])
	print(("TRAVADAS >=33,3ms=%d (%.2f%%)  >=2xp50=%d  ms_congelados_acima_da_janela=%d  "
			+ "frames_com_mais_de_uma_origem=%d") % [
		over_abs, 100.0 * float(over_abs) / float(n), over_rel, congelado / 1000, _multi])
	var chaves: Array = baldes.keys()
	chaves.sort()
	for k: String in chaves:
		var b: Array = baldes[k]
		print("ORIGEM %-18s travadas=%3d  ms_somados=%7.1f" % [k, int(b[0]),
				float(b[1]) / 1000.0])
	print(("VAO  main_ready=%.0f ms  primeiro_frame=%.2f ms  vao_total=%.0f ms  (nenhum frame nasce "
			+ "aqui: e bloqueio dentro de add_child)") % [
		float(_ready_us) / 1000.0, float(_first_after_ready_us) / 1000.0,
		(float(_ready_us) + _first_after_ready_us) / 1000.0])
	if _main != null and _main.llm_host != null:
		var h = _main.llm_host
		print("LLM  frames_de_chamada=%d  requests=%d  estado=%s  af_load_ms=%.0f  ctx=%d  vram=%d MB" % [
			_llm_frames, h.requests_issued, h.state, h.af_load_ms, h.ctx_size, _vram[n - 1]])
	if _main != null and _main.world != null:
		print("MUNDO  pend_final=%d  built_soma=%d  dropped_ticks=%d  worst_step_ms=%.2f" % [
			_main.world.pending_meshes(), _main.world.meshes_built(), _main.clock.dropped_ticks,
			_main.clock.worst_step_ms])
	_per_max = per_max
	_idx_max = idx_max
	_piores()
	print("FORA: a sonda nao separa o custo do composer do Windows nem de outro app; roda em janela "
			+ "1280x720 com o vsync do motor; nao mede alocacoes; `p50` aqui inclue o boot, entao o "
			+ ">=2xp50 da v2 nao e comparavel com o desta folha; o par com o amostrador de CPU e "
			+ "obrigatorio para dizer PC x codigo.")
	_quit(code == 0)


func _piores() -> void:
	var n := _period.size()
	var idx := PackedInt64Array()
	for i in n:
		idx.append((_period[i] << 32) | i)
	idx.sort()
	print("PIORES_QUADROS idx t_ms periodo process physics resto llm mesh veg compila tick pend draw")
	for k in mini(12, n):
		var i := int(idx[n - 1 - k]) & 0x7FFFFFFF
		print("  #%5d %6d %8.2f %8.2f %8.2f %8.2f %3d %8.2f %8.2f %3d %3d %4d %6d  %s" % [
			i, _ms_boot[i], _period[i] / 1000.0, _proc[i] / 1000.0, _phys[i] / 1000.0,
			(_period[i] - _proc[i] - _phys[i]) / 1000.0, _req[i], _mesh[i] / 1000.0,
			_veg[i] / 1000.0, _pipe[i], _ticks[i], _pend[i], _calls[i], _origem[i]])


func _quit(limpo: bool) -> void:
	print(("VEREDITO %s  travadas=%d  maior_quadro=%.2f ms no quadro #%d  llm=%s  (a resposta PC x "
			+ "codigo e o par com tools/carga_por_janela.ps1, nao esta linha)") % [
		"ok" if limpo else "com_falha", _count_travadas(),
		float(_per_max) / 1000.0, _idx_max, str(_llm)])
	print("BOOT_HITCH fim codigo=%d" % (0 if limpo else 1))
	get_tree().quit(0 if limpo else 1)


func _count_travadas() -> int:
	var c := 0
	for v in _period:
		if int(v) >= HITCH_US:
			c += 1
	return c
