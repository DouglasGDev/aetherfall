extends SceneTree
## Sonda de projeto das doze checagens novas do §10 da pauta 33. Não é gate: imprime as grandezas que o
## runner vai assere, para nenhuma cláusula sair escrita com número chutado (mandato 1). Rodar assim:
## `.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://.tools/_veg33_gate_probe.gd`

const DIR: String = "res://assets/vegetation/"
const DOC: String = "res://docs/vegetation-provenance.md"

var _stage: Node3D = null


func _initialize() -> void:
	# As tabelas de bloco são estáticas e nascem vazias: no jogo é `main.gd:154` quem as preenche, e o
	# runner de reações (`aether_reactions_test.gd:404`) chama direto pelo mesmo motivo.
	BlockDefs.init_tables()
	_stage = Node3D.new()
	root.add_child(_stage)
	_assets()
	_git()
	_doc()
	_campo()
	_encerrar()


## 1) O cru do import contra o assado: quantos nós, onde mora o `origin` do `MeshInstance3D` e onde cai o
##    vértice mais baixo **antes** e **depois** do `_assar()`. É o que decide a cláusula do `chao_plantado`.
func _assets() -> void:
	var fx := VegetationFx.new()
	for sp: int in range(1, fx.ASSET.size()):
		var caminho: String = DIR + String(fx.ASSET[sp]) + ".glb"
		var ps: PackedScene = load(caminho)
		if ps == null:
			print("ASSET sp=%d nome=%s carga=NAO" % [sp, fx.ASSET[sp]])
			continue
		var raiz: Node3D = ps.instantiate()
		var mi: MeshInstance3D = fx._ache_mesh(raiz)
		var tr: Transform3D = fx._tr_de(mi, raiz) if mi != null else Transform3D()
		var cru: Mesh = mi.mesh if mi != null else null
		var assada: Mesh = fx._malha(sp)
		print("ASSET sp=%d nome=%s nos=%d origin=(%.4f,%.4f,%.4f) cru_min=%.4f cru_max=%.4f \
assin_min=%.4f assin_max=%.4f surf_cru=%d surf_assin=%d tri=%d delta=%.4f cor=%s" % [
			sp, fx.ASSET[sp], raiz.get_child_count(), tr.origin.x, tr.origin.y, tr.origin.z,
			_min_y(cru), _max_y(cru), _min_y(assada), _max_y(assada),
			cru.get_surface_count() if cru != null else -1,
			assada.get_surface_count() if assada != null else -1,
			fx._tri_de(assada), _min_y(assada) - _min_y(cru), str(_tem_cor(assada))])
		raiz.free()
	print("ASSET asset_ausente=%d" % fx._asset_ausente)
	fx.free()


func _min_y(m: Mesh) -> float:
	if m == null:
		return 9e9
	var melhor: float = 9e9
	for sf: int in m.get_surface_count():
		var v: Variant = m.surface_get_arrays(sf)[Mesh.ARRAY_VERTEX]
		if v is PackedVector3Array:
			for p: Vector3 in (v as PackedVector3Array):
				melhor = minf(melhor, p.y)
	return melhor


func _max_y(m: Mesh) -> float:
	if m == null:
		return -9e9
	var pior: float = -9e9
	for sf: int in m.get_surface_count():
		var v: Variant = m.surface_get_arrays(sf)[Mesh.ARRAY_VERTEX]
		if v is PackedVector3Array:
			for p: Vector3 in (v as PackedVector3Array):
				pior = maxf(pior, p.y)
	return pior


func _tem_cor(m: Mesh) -> bool:
	if m == null:
		return false
	for sf: int in m.get_surface_count():
		var c: Variant = m.surface_get_arrays(sf)[Mesh.ARRAY_COLOR]
		if c is PackedColorArray and (c as PackedColorArray).size() > 0:
			return true
	return false


## 2) O git responde dentro do processo headless? A resposta é o que decide a forma da checagem 1.
func _git() -> void:
	var saida: Array[String] = []
	var argv := PackedStringArray(["-C", ProjectSettings.globalize_path("res://"),
			"ls-files", "assets/vegetation"])
	var rc: int = OS.execute("git", argv, saida, true)
	var texto: String = ""
	for s: String in saida:
		texto += s
	var linhas: PackedStringArray = texto.split("\n", false)
	var glb: int = 0
	var imp: int = 0
	for l: String in linhas:
		if l.ends_with(".glb"):
			glb += 1
		elif l.ends_with(".glb.import"):
			imp += 1
	print("GIT rc=%d elementos=%d linhas=%d glb=%d import=%d" % [rc, saida.size(), linhas.size(), glb, imp])
	if rc != 0:
		print("GIT texto=%s" % texto.substr(0, 200))
	var d: DirAccess = DirAccess.open(DIR)
	var no_glb: int = 0
	var no_imp: int = 0
	var imagens: int = 0
	if d != null:
		d.list_dir_begin()
		var f: String = d.get_next()
		while f != "":
			if f.ends_with(".glb"):
				no_glb += 1
			elif f.ends_with(".glb.import"):
				no_imp += 1
			elif f.get_extension().to_lower() in ["png", "jpg", "jpeg", "tga", "webp", "ktx"]:
				imagens += 1
			f = d.get_next()
		d.list_dir_end()
	print("DISCO glb=%d import=%d imagens=%d pasta=%s" % [no_glb, no_imp, imagens, "sim" if d != null else "NAO"])


## 3) O parser da tabela do dossiê de proveniência + o hash lido pelo engine.
func _doc() -> void:
	var txt: String = FileAccess.get_file_as_string(DOC)
	if txt.is_empty():
		print("DOC ausente")
		return
	var linhas: PackedStringArray = txt.split("\n", false)
	var contadas: int = 0
	var iguais_sha: int = 0
	var iguais_bytes: int = 0
	var import_bate: int = 0
	for l0: String in linhas:
		var l: String = l0.strip_edges()
		if not l.begins_with("| `") or not ".glb`" in l:
			continue
		var celulas: PackedStringArray = l.trim_prefix("|").trim_suffix("|").split("|")
		if celulas.size() < 6:
			continue
		var arquivo: String = celulas[0].strip_edges().trim_prefix("`").trim_suffix("`")
		if not arquivo.ends_with(".glb"):
			continue
		contadas += 1
		var bytes_doc: int = int(celulas[2].strip_edges())
		var sha_doc: String = celulas[3].strip_edges().trim_prefix("`").trim_suffix("`")
		var import_doc: String = celulas[4].strip_edges()
		var caminho: String = DIR + arquivo
		var sha_disco: String = FileAccess.get_sha256(caminho)
		var f: FileAccess = FileAccess.open(caminho, FileAccess.READ)
		var bytes_disco: int = f.get_length() if f != null else -1
		if f != null:
			f.close()
		var tem_import: bool = FileAccess.file_exists(caminho + ".import")
		if sha_disco == sha_doc:
			iguais_sha += 1
		if bytes_disco == bytes_doc and bytes_doc > 0:
			iguais_bytes += 1
		if tem_import and import_doc == "sim":
			import_bate += 1
		print("DOC arquivo=%s bytes_disco=%d bytes_doc=%d sha_igual=%s import=%s/%s sha_len=%d hex_ok=%s" % [
			arquivo, bytes_disco, bytes_doc, str(sha_disco == sha_doc), import_doc,
			"sim" if tem_import else "NAO", sha_disco.length(), str(_eh_hex(sha_disco))])
	print("DOC linhas=%d iguais_sha=%d iguais_bytes=%d import_bate=%d" % [
		contadas, iguais_sha, iguais_bytes, import_bate])


func _eh_hex(s: String) -> bool:
	if s.length() != 64:
		return false
	for k: int in s.length():
		var c: int = s.unicode_at(k)
		if not ((c >= 48 and c <= 57) or (c >= 97 and c <= 102) or (c >= 65 and c <= 70)):
			return false
	return true


## 4) O campo: pé de cada instância, estágio contra idade, portadores ripários e as duas perguntas de copa.
func _campo() -> void:
	var w := VoxelWorld.new()
	w.setup_world(_stage)
	w.generate(20261116)
	var veg := Vegetation.new()
	veg.setup(w)
	veg.plantar_boot(10568)
	for k: int in 200:
		veg.step(0.05)
	var fx := VegetationFx.new()
	fx.setup(veg)
	for k: int in 3:
		fx.frame()
	var mins: Array = []
	for sp: int in range(1, fx.ASSET.size()):
		mins.append(_min_y(fx._malha(sp)))
	var vivas: int = 0
	var flutuantes: int = 0
	var nulos: int = 0
	var discrepantes: int = 0
	var est_min: int = 99
	var est_max: int = -1
	var taipas: int = 0
	var taipas_fora: int = 0
	var ninfas: int = 0
	var ninfas_fora: int = 0
	var juncos: int = 0
	var junco_fora: int = 0
	var cogumelos: int = 0
	var cogumelos_fora: int = 0
	var copa_propria: int = 0
	var sombra_vizinha: int = 0
	var colunas: int = 0
	var pe_min: float = 9e9
	var pe_max: float = -9e9
	var pior_flut: float = 0.0
	for i: int in veg.grid_w() * veg.grid_h():
		var sp: int = veg.species_at(i)
		var x: int = i % veg.grid_w()
		var z: int = i / veg.grid_w()
		var s: Dictionary = veg.sonda(x, z)
		colunas += 1
		if int(s.get("copa", 0)) == 1:
			copa_propria += 1
		if bool(s.get("sombra", false)):
			sombra_vizinha += 1
		if sp <= 0:
			continue
		vivas += 1
		var k: int = sp - 1
		if float(mins[k]) >= 9e8:
			nulos += 1
		var b: float = veg.base_y(i)
		var e: float = fx.TINTA[clampi(veg.stage_at(i), 0, fx.TINTA.size() - 1)]
		var pe: float = b + e * float(mins[k])
		pe_min = minf(pe_min, pe)
		pe_max = maxf(pe_max, pe)
		var alvo: float = float(veg.ground_at(i)) + 1.0 if sp != Vegetation.V_NENUFAR \
				else w.water_surface_y(x, z)
		if pe > alvo + 0.001:
			flutuantes += 1
			pior_flut = maxf(pior_flut, pe - alvo)
		if veg.stage_at(i) != Vegetation._estagio_da_idade(sp, veg.age_at(i)):
			discrepantes += 1
		est_min = mini(est_min, veg.stage_at(i))
		est_max = maxi(est_max, veg.stage_at(i))
		if sp == Vegetation.V_TAIPA:
			taipas += 1
			if int(s.get("banda", -1)) < 0 and not _vizinha_canal(w, x, z):
				taipas_fora += 1
		elif sp == Vegetation.V_NENUFAR:
			ninfas += 1
			if int(s.get("lamina", -1)) != 1:
				ninfas_fora += 1
		elif sp == Vegetation.V_JUNCO:
			juncos += 1
			if int(s.get("banda", -1)) < 0 and not _tem_agua_vizinha(w, x, z):
				junco_fora += 1
		elif sp == Vegetation.V_COGUMELO:
			cogumelos += 1
			if not (bool(s.get("copa", false)) or bool(s.get("sombra", false))):
				cogumelos_fora += 1
	print("CAMPO vivas=%d flutuantes=%d nulos=%d pior_flut=%.4f pe=[%.4f..%.4f]" % [
		vivas, flutuantes, nulos, pior_flut, pe_min, pe_max])
	print("IDADE discrepantes=%d estagios=[%d..%d]" % [discrepantes, est_min, est_max])
	print("PORTADORES colunas=%d taipas=%d fora=%d ninfas=%d fora=%d juncos=%d fora=%d cogumelos=%d fora=%d" % [
		colunas, taipas, taipas_fora, ninfas, ninfas_fora, juncos, junco_fora, cogumelos, cogumelos_fora])
	print("COPA propria=%d sombra_vizinha=%d diferentes=%s" % [
		copa_propria, sombra_vizinha, str(copa_propria != sombra_vizinha)])
	var d: Dictionary = fx.diagnostics()
	var ram_bytes: int = 0
	var soma: int = 0
	for k: int in (d["capacidade"] as PackedInt32Array).size():
		ram_bytes += int((d["capacidade"] as PackedInt32Array)[k]) * (fx.BYTES_TRANSFORME + fx.BYTES_CUSTOM)
		soma += int((d["tetos"] as PackedInt32Array)[k])
	print("RAM ram_kib=%d derivado=%d delta=%d tetos_soma=%d bytes_por_vaga=%d" % [
		int(d["ram_kib"]), int(float(ram_bytes) / 1024.0),
		int(d["ram_kib"]) - int(float(ram_bytes) / 1024.0), soma, int(d["bytes_por_vaga"])])
	print("TRI tri_em_cena=%d tri_pior_caso=%d tri_malha=%s surf_malha=%s desenhadas=%s" % [
		int(d["tri_em_cena"]), int(d["tri_pior_caso"]), str(d["tri_malha"]), str(d["surf_malha"]),
		str(d["desenhadas"])])
	print("CANAIS custom=%s cor=%s malha_asset=%s cor_asset=%s ausente=%d instancias=%d" % [
		str(d["canal_custom"]), str(d["canal_cor_mm"]), str(d["malha_de_asset"]),
		str(d["cor_de_asset"]), int(d["asset_ausente"]), int(d["instancias"])])
	fx.free()
	veg.clear()


func _vizinha_canal(w: VoxelWorld, x: int, z: int) -> bool:
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if w.gen.river_band(x + d.x, z + d.y) >= 0:
			return true
	return false


func _tem_agua_vizinha(w: VoxelWorld, x: int, z: int) -> bool:
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if w.water_q_at(x + d.x, z + d.y) > 0:
			return true
	return false


func _encerrar() -> void:
	if is_instance_valid(_stage):
		_stage.free()
	_stage = null
	quit(0)
