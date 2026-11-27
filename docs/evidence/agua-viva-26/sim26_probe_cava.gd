extends SceneTree
## Sonda do item 5 (dossie 26 §3.5, §5.1 itens 5 e 6): a cava que o runner escolhe tem o fundo
## NO nivel da fonte? A checagem 5 exige `fundo == WATER` e a 6 exige `zero celulas acima da
## fonte` na mesma coluna — as duas so sao satisfeitas juntas quando o fundo cavado cai exatamente
## em `wy`, ou seja, quando o topo natural da barranca e `wy + 1`. Se o primeiro candidato da
## ordem de `river_columns()` tiver barranca mais alta, o par de checagens e insatisquivel por
## geometria e nao por falta de escoamento, e isso e medida, nao adjetivo.
##
## Headless, sem janela, sem escrever em disco. Rascunho de `.tools/` (gitignored).

const SEED: int = 20261116
const WATER: int = BlockDefs.Block.WATER
const CAVA_DEPTH: int = 2
const VIZINHOS: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]


func _initialize() -> void:
	# O registro de blocos e construido no `_ready` do `main` (src/main.gd:142). Uma sonda que
	# monta o mundo por fora precisa chama-lo antes: sem isso `is_solid` indexa um
	# PackedByteArray vazio e o `surface_height` devolve lixo em vez de altura.
	BlockDefs.init_tables()
	var stage := Node3D.new()
	stage.name = "PalcoCava"
	root.add_child(stage)
	var w := VoxelWorld.new()
	w.setup_world(stage)
	w.generate(SEED)
	var canal: Dictionary = {}
	for c: Vector2i in w.gen.river_columns():
		canal[c] = true
	var hist: Dictionary = {}
	var primeiro: Dictionary = {}
	var idx_delta1: int = -1
	var idx := 0
	var lamina_primeiro: int = 0
	for c: Vector2i in canal:
		var wy: int = _water_top(w, c.x, c.y)
		if wy < 1:
			continue
		for d: Vector2i in VIZINHOS:
			var nb := Vector2i(c.x + d.x, c.y + d.y)
			if canal.has(nb) or not VoxelConfig.in_world_bounds(Vector3i(nb.x, 1, nb.y)):
				continue
			var top: int = w.surface_height(nb.x, nb.y)
			if top <= wy or top > wy + CAVA_DEPTH + 1:
				continue
			var delta: int = top - wy
			hist[delta] = int(hist.get(delta, 0)) + 1
			if primeiro.is_empty():
				primeiro = {"rio": "%d,%d" % [c.x, c.y], "wy": wy, "borda": "%d,%d" % [nb.x, nb.y],
					"top": top, "delta": delta,
					"lamina": _lamina(w, c.x, c.y, wy),
					"alvo_na_fonte": w.get_block(Vector3i(nb.x, wy, nb.y)),
					"celulas_cavadas": "%d,%d,%d e %d,%d,%d" % [nb.x, top, nb.y, nb.x, top - 1, nb.y]}
				lamina_primeiro = _lamina(w, c.x, c.y, wy)
			if idx_delta1 < 0 and delta == 1:
				idx_delta1 = idx
			idx += 1
	var total_cavaveis: int = 0
	for k: int in hist:
		total_cavaveis += int(hist[k])
	print("CAVA celulas_de_canal=%d candidatos=%d hist_delta=%s" % [canal.size(), total_cavaveis, str(hist)])
	print("CAVA primeiro=%s" % str(primeiro))
	print("CAVA primeiro_delta1_na_ordem=%d de %d (idx zero-based; -1 = nenhum)" % [idx_delta1, idx])
	print("CAVA lamina_do_primeiro=%d WATER_MIN_DEPTH=2 deixa_ceder=%s" % [lamina_primeiro, str(lamina_primeiro > 2)])
	# A mesma conta para o primeiro candidato com delta==1: se ele existe, a checagem 5 pode ser
	# satisfeita por geometria, e a pergunta passa a ser "a selecao do runner o alcanca?". A lista
	# e varrida em vetor copiado porque mexer no dicionario durante a iteracao dele e o que
	# travou a primeira versao desta sonda.
	var achado: bool = false
	var d1: int = 0
	var d1_l3: int = 0
	var celulas: Array = canal.keys()
	for k: int in celulas.size():
		var c: Vector2i = celulas[k]
		var wy: int = _water_top(w, c.x, c.y)
		if wy < 1:
			continue
		for d: Vector2i in VIZINHOS:
			var nb := Vector2i(c.x + d.x, c.y + d.y)
			if canal.has(nb) or not VoxelConfig.in_world_bounds(Vector3i(nb.x, 1, nb.y)):
				continue
			var top: int = w.surface_height(nb.x, nb.y)
			if top - wy != 1:
				continue
			d1 += 1
			var lam: int = _lamina(w, c.x, c.y, wy)
			if lam < 3:
				continue
			d1_l3 += 1
			if not achado:
				print("CAVA primeira_satisfivel=%s wy=%d lamina=%d cavadas=%d,%d,%d e %d,%d,%d piso=%d" % [
					"%d,%d->%d,%d" % [c.x, c.y, nb.x, nb.y], wy, lam,
					nb.x, top, nb.y, nb.x, top - 1, nb.y,
					w.get_block(Vector3i(nb.x, wy - 1, nb.y))])
				achado = true
	print("CAVA delta1=%d delta1_com_lamina_ge3=%d" % [d1, d1_l3])
	stage.free()
	quit()


func _water_top(w: VoxelWorld, x: int, z: int) -> int:
	for y in range(VoxelConfig.CHUNK_SIZE_Y - 1, -1, -1):
		if w.get_block(Vector3i(x, y, z)) == WATER:
			return y
	return -1


## Lâmina da coluna: quantos WATER contíguos descendo de `wy`.
func _lamina(w: VoxelWorld, x: int, z: int, wy: int) -> int:
	var n: int = 0
	var y: int = wy
	while y >= 0 and w.get_block(Vector3i(x, y, z)) == WATER:
		n += 1
		y -= 1
	return n
