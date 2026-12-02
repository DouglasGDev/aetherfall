extends SceneTree
## Sonda de habitat (gitignored, pauta 30 §5): o que o vale desta semente **oferece** antes de qualquer
## linha de desenhador existir.
##
## O rascunho de `src/world/vegetation.gd` traz a regra de habitat inteira — bioma, solo, copa, umidade,
## pai adulto — e nenhuma testemunha numérica. Antes de dizer "o campo nasce verde" ou "o deserto é
## deserto porque a regra não deixa", a pergunta é de medição: quantas colunas o relevo desta semente
## entrega a cada espécie, com que umidade, recusando por quê, e quanto custa manter isso andando num
## passo de 20 Hz. As três réguas que o gate da pauta vai conferir (censo por espécie, recusa por
## motivo, leituras por passo) nascem aqui, não de cabeça.
##
## Não escreve em `src/` nem em `tests/`: lê o mundo pela API pública e o campo pela API pública do
## rascunho (`setup`/`plantar_boot`/`step`/`census`/`recusas`/`stats`/`umidade_at`). A instância é
## descartável; nada aqui vira código do jogo.

const Main = preload("res://src/main.gd")
const Veg = preload("res://src/world/vegetation.gd")

const NBR: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const ESP: Array[int] = [Veg.V_CAPIM, Veg.V_SAMAMBAIA, Veg.V_JUNCO, Veg.V_MUSSO]


func _initialize() -> void:
	await process_frame
	var stage := Node3D.new()
	root.add_child(stage)
	# A mesa de blocos e static e init_tables() e chamada por quem monta o mundo: o boot
	# (main.gd:147) e os tres runners de teste. Uma sonda --script nao passa por nenhum dos
	# dois, e sem esta linha todo is_solid cai em PackedByteArray vazio.
	BlockDefs.init_tables()
	var w: VoxelWorld = VoxelWorld.new()
	w.setup_world(stage)
	var t_gen: int = -Time.get_ticks_usec()
	w.generate(Main.SEED)
	t_gen += Time.get_ticks_usec()
	var W: int = VoxelConfig.world_size_x()
	var H: int = VoxelConfig.world_size_z()
	var n: int = W * H
	print("SONDA30 cab=ok seed=%d gen_version=%d grid=%dx%d colunas=%d sea=%d geracao_ms=%.1f" % [
		w.gen.world_seed, w.gen.GEN_VERSION, W, H, n, VoxelConfig.SEA_LEVEL, float(t_gen) / 1000.0])

	# ---------------------------------------------------------------- (1) o relevo: o que existe
	var bioma := [0, 0, 0, 0]
	var topo := {}
	var molhadas: int = 0
	var banda: int = 0
	var copas: int = 0
	var altura := {}
	var acima_do_mar: int = 0
	for z: int in H:
		for x: int in W:
			var h: int = w.surface_height(x, z)
			var b: int = w.gen.biome_at(x, z)
			if b >= 0 and b < 4:
				bioma[b] += 1
			var sb: int = w.get_block_xyz(x, h, z)
			topo[str(sb)] = int(topo.get(str(sb), 0)) + 1
			if w.water_q_at(x, z) > 0:
				molhadas += 1
			if w.gen.river_band(x, z) >= 0:
				banda += 1
			for dy: int in range(1, 3):
				var cb: int = w.get_block_xyz(x, h + dy, z)
				if cb == BlockDefs.Block.LEAVES or cb == BlockDefs.Block.WOOD:
					copas += 1
					break
			var d: int = h - VoxelConfig.SEA_LEVEL
			if d > 0:
				acima_do_mar += 1
			altura[_bucket(d)] = int(altura.get(_bucket(d), 0)) + 1
	print("SONDA30 relevo bioma=[gelo=%d arido=%d temperado=%d pantano=%d] molhadas=%d banda=%d copas=%d acima_do_mar=%d" % [
		bioma[0], bioma[1], bioma[2], bioma[3], molhadas, banda, copas, acima_do_mar])
	print("SONDA30 topo %s" % _fmt(topo))
	print("SONDA30 altura_sobre_o_mar %s" % _fmt(altura))

	# ---------------------------------------------------------------- (2) a umidade: o que a regra vê
	# `umidade_at` chama `_ler_ambiente` e devolve `_e_umid`: é a fórmula do rascunho, não uma cópia dela.
	var veg_u = Veg.new()
	veg_u.setup(w)
	var umid := {}
	var apta_umid := [0, 0, 0, 0, 0]
	var apta_umid_12 := [0, 0, 0, 0, 0]
	var vira_deserto: int = 0
	for z: int in H:
		for x: int in W:
			var u: int = veg_u.umidade_at(x, z)
			umid[_ubucket(u)] = int(umid.get(_ubucket(u), 0)) + 1
			var h: int = w.surface_height(x, z)
			var u12: int = clampi(u - 8 * maxi(0, h - VoxelConfig.SEA_LEVEL), 0, 255)
			var sim: int = 0
			var menos: int = 0
			for k: int in ESP.size():
				var sp: int = ESP[k]
				if u >= Veg.UMID_MIN[sp] and u <= Veg.UMID_MAX[sp]:
					apta_umid[sp] += 1
					sim += 1
				if u12 >= Veg.UMID_MIN[sp] and u12 <= Veg.UMID_MAX[sp]:
					apta_umid_12[sp] += 1
					menos += 1
			if sim > 0 and menos == 0:
				vira_deserto += 1
	print("SONDA30 umidade_hist %s" % _fmt(umid))
	print("SONDA30 aptidao_so_umidade capim=%d samambaia=%d junco=%d musso=%d | com_penalidade_12 capim=%d samambaia=%d junco=%d musso=%d | colunas_que_perdem_tudo=%d" % [
		apta_umid[1], apta_umid[2], apta_umid[3], apta_umid[4],
		apta_umid_12[1], apta_umid_12[2], apta_umid_12[3], apta_umid_12[4], vira_deserto])

	# ---------------------------------------------------------------- (3) o boot: o que o campo planta
	var veg = Veg.new()
	veg.setup(w)
	var t0: int = -Time.get_ticks_usec()
	var boot: Dictionary = veg.plantar_boot()
	t0 += Time.get_ticks_usec()
	var censo0: Array[int] = veg.census()
	print("SONDA30 boot varridas=%d postas=%d teto=%d custo_ms=%.1f | censo nada=%d capim=%d samambaia=%d junco=%d musso=%d vivas=%d" % [
		int(boot["varridas"]), int(boot["postas"]), int(boot["teto"]), float(t0) / 1000.0,
		censo0[0], censo0[1], censo0[2], censo0[3], censo0[4], veg.live_total()])
	print("SONDA30 boot_recusas %s" % _recusas(veg))
	var st0: Dictionary = veg.stats()
	print("SONDA30 boot_leituras=%d amostradas=%d" % [int(st0["leituras"]), int(st0["amostradas"])])

	# ---------------------------------------------------------------- (4) o passo: o que o campo cobra
	# 1 200 passos = 60 s de simulação. O desenhador ainda não existe, então a lista suja é drenada aqui
	# do jeito que um chamador real faria: ler `dirty_count`/`dirty_at`, depois `dirty_clear`.
	var t1: int = -Time.get_ticks_usec()
	var pior_mut: int = 0
	var pior_passo_us: int = 0
	var soma_passo_us: int = 0
	var sujo_max: int = 0
	var resyncs: int = 0
	for k: int in 1200:
		var tp: int = -Time.get_ticks_usec()
		var mut: int = veg.step(0.05)
		tp += Time.get_ticks_usec()
		pior_passo_us = maxi(pior_passo_us, tp)
		soma_passo_us += tp
		pior_mut = maxi(pior_mut, mut)
		sujo_max = maxi(sujo_max, veg.dirty_count())
		for j: int in veg.dirty_count():
			veg.dirty_at(j)
		veg.dirty_clear()
		if veg.resync_needed():
			resyncs += 1
			veg.resync_done()
	t1 += Time.get_ticks_usec()
	var censo1: Array[int] = veg.census()
	var st1: Dictionary = veg.stats()
	print("SONDA30 passo1200 total_ms=%.1f media_us=%.1f pior_us=%d mudancas_teto=%d pior_mudancas=%d podadas=%d sujo_max=%d/%d resyncs=%d" % [
		float(t1) / 1000.0, float(soma_passo_us) / 1200.0, pior_passo_us,
		int(st1["mudancas_por_passo"]), int(st1["pior_mudancas"]), int(st1["podadas"]),
		sujo_max, int(st1["sujo_max"]), resyncs])
	print("SONDA30 censo_apos_60s nada=%d capim=%d samambaia=%d junco=%d musso=%d vivas=%d (antes capim=%d samambaia=%d junco=%d musso=%d)" % [
		censo1[0], censo1[1], censo1[2], censo1[3], censo1[4], veg.live_total(),
		censo0[1], censo0[2], censo0[3], censo0[4]])
	print("SONDA30 fluxo nascidas=%d crescidas=%d espalhadas=%d mortas_idade=%d mortas_seca=%d mortas_disturbio=%d transbordos=%d leituras=%d" % [
		int(st1["nascidas"]), int(st1["crescidas"]), int(st1["espalhadas"]),
		int(st1["mortas_idade"]), int(st1["mortas_seca"]), int(st1["mortas_disturbio"]),
		int(st1["transbordos"]), int(st1["leituras"])])
	print("SONDA30 recusas_apos_60s %s" % _recusas(veg))
	var por_passo: float = float(int(st1["leituras"]) - int(st0["leituras"])) / 1200.0
	print("SONDA30 leituras_por_passo=%.1f consultas_por_amostra=%.2f teto_amostras=%d" % [
		por_passo, float(por_passo) / float(Veg.AMOSTRAS_POR_PASSO), Veg.AMOSTRAS_POR_PASSO])

	# ---------------------------------------------------------------- (5) a semente: o mesmo campo duas vezes
	var a = Veg.new()
	a.setup(w)
	a.plantar_boot()
	for k: int in 400:
		a.step(0.05)
		a.dirty_clear()
	var b = Veg.new()
	b.setup(w)
	b.plantar_boot()
	for k: int in 400:
		b.step(0.05)
		b.dirty_clear()
	print("SONDA30 reprodutivel iguais=%d/%d assin_a=%s assin_b=%s" % [
		_iguais(a, b), a.grid_w() * a.grid_h(), _assin(a), _assin(b)])

	# ---------------------------------------------------------------- (6) a perturbação: lavra numa coluna com planta
	var achada: int = -1
	for i: int in a.grid_w() * a.grid_h():
		if a.species_at(i) != Veg.V_NADA:
			achada = i
			break
	if achada >= 0:
		var px: int = achada % a.grid_w()
		var pz: int = achada / a.grid_w()
		var antes: int = a.species_at(achada)
		w.set_block(Vector3i(px, w.surface_height(px, pz), pz), BlockDefs.Block.AIR)
		a.step(0.05)
		a.dirty_clear()
		print("SONDA30 disturbio col=%d,%d especie_antes=%d depois=%d mortas_disturbio=%d" % [
			px, pz, antes, a.species_at(achada), int(a.stats()["mortas_disturbio"])])
	else:
		print("SONDA30 disturbio col=-1 especie_antes=0 depois=0 motivo=nenhuma planta no campo")

	quit(0)


func _iguais(a, b) -> int:
	var iguais: int = 0
	for i: int in a.grid_w() * a.grid_h():
		if a.species_at(i) == b.species_at(i) and a.stage_at(i) == b.stage_at(i):
			iguais += 1
	return iguais


func _assin(a) -> String:
	var h: int = 0
	for i: int in a.grid_w() * a.grid_h():
		h = (h * 31 + a.species_at(i) * 7 + a.stage_at(i)) & 0x7fffffff
	return str(h)


func _bucket(d: int) -> String:
	if d <= 0:
		return "<=0"
	if d <= 2:
		return "1-2"
	if d <= 4:
		return "3-4"
	if d <= 8:
		return "5-8"
	if d <= 16:
		return "9-16"
	return ">16"


func _ubucket(u: int) -> String:
	if u < 50:
		return "0-49"
	if u < 100:
		return "50-99"
	if u < 150:
		return "100-149"
	if u < 200:
		return "150-199"
	if u < 255:
		return "200-254"
	return "255"


func _recusas(veg) -> String:
	var r: Array[int] = veg.recusas()
	var out := ""
	for k: int in r.size():
		out += "%s=%d " % [Veg.MOTIVOS[k], r[k]]
	return out if out != "" else "vazio"


func _fmt(h: Dictionary) -> String:
	var keys: Array = h.keys()
	keys.sort()
	var s := ""
	for kk: Variant in keys:
		s += "%s=%d " % [str(kk), int(h[kk])]
	return s if s != "" else "vazio"
