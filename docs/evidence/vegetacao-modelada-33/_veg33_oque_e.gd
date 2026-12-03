extends SceneTree
## Sonda de leitura: o que e grande, chato e verde-agua na cena?
##
## Pergunta duas coisas na mesma corrida, sem tocar em nenhum arquivo de src/:
##  1) a caixa assada (transform do no + vertices) e o albedo por surface de cada .glb do gaveteiro;
##  2) a mesma caixa e cor **pelo caminho do desenhador** (`_malha(sp)`), que e o que vira pool.
##
## O numero que decide a duvida do dono ("o que e isso?") e o par [dimensao x cor]: se uma malha
## chata de ~1 m sai verde-agua do gaveteiro, a folha e flora; se nenhuma sai, o portador e outro.
##
## Vigia de quadro herdada do #254: um SCRIPT ERROR dentro de _initialize aborta o corpo antes do
## quit(), o SceneTree segue rodando e a corrida stranda um processo sem nenhuma testemunha.

const DIR_ASSET := "res://assets/vegetation/"
const NOMES := [
	"grass_leafs", "crops_leafsStageA", "plant_flatTall", "plant_bushSmall",
	"flower_redA", "flower_yellowA", "flower_purpleA", "crops_bambooStageA",
	"mushroom_tan", "lily_small", "ground_grass",
]
const ESP_NOME := ["-", "capim", "samambaia", "junco", "musso", "flor_vermelha",
	"flor_amarela", "flor_roxa", "taipa", "cogumelo", "nenufar"]
const QUADROS_MAX := 240

var _frames: int = 0


func _srgb(c: float) -> int:
	return int(clampf(1.055 * pow(maxf(c, 0.0001), 1.0 / 2.4) - 0.055, 0.0, 1.0) * 255.0)


func _caixa(vs: PackedVector3Array, tr: Transform3D) -> String:
	var lo := Vector3(INF, INF, INF)
	var hi := Vector3(-INF, -INF, -INF)
	for v: Vector3 in vs:
		var p: Vector3 = tr * v
		lo = lo.min(p)
		hi = hi.max(p)
	var d: Vector3 = hi - lo
	return "dim=%.3f x %.3f x %.3f  y=%.3f..%.3f  verts=%d" % [d.x, d.y, d.z, lo.y, hi.y, vs.size()]


func _superficies(m: Mesh, tr: Transform3D, prefix: String) -> void:
	for sf: int in m.get_surface_count():
		var cor := Color(1, 1, 1, 1)
		var mat: Material = m.surface_get_material(sf)
		if mat is StandardMaterial3D:
			cor = (mat as StandardMaterial3D).albedo_color
		var arrs: Array = m.surface_get_arrays(sf)
		var vrt: Variant = arrs[Mesh.ARRAY_VERTEX]
		var ntri: int = 0
		if arrs[Mesh.ARRAY_INDEX] is PackedInt32Array:
			ntri = (arrs[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		var caixa: String = "sem vertices"
		if vrt is PackedVector3Array:
			caixa = _caixa(vrt as PackedVector3Array, tr)
		print(prefix, "surf", sf, " tri=", ntri,
			" albedo=(%.3f,%.3f,%.3f) sRGB=[%d %d %d]  %s" % [
			cor.r, cor.g, cor.b, _srgb(cor.r), _srgb(cor.g), _srgb(cor.b), caixa])


func _initialize() -> void:
	# Vigia de quadro, herança do #254: `quit()` chamado dentro de `_initialize()` é ignorado antes de o
	# `SceneTree` entrar no laço, um SCRIPT ERROR aborta o corpo e a corrida stranda um processo sem
	# testemunha. O vigia dá veredito e exit 1 em vez de silêncio.
	process_frame.connect(_vigia)
	BlockDefs.init_tables()
	print("=== 1) gaveteiro cru: caixa ASSADA (no transform + vertices) e albedo por surface ===")
	for nome: String in NOMES:
		var ps: PackedScene = load(DIR_ASSET + nome + ".glb")
		if ps == null:
			print("FALTA ", nome)
			continue
		var raiz: Node3D = ps.instantiate()
		var mi: MeshInstance3D = null
		for c: Node in raiz.get_children():
			if c is MeshInstance3D and (c as MeshInstance3D).mesh != null:
				mi = c as MeshInstance3D
		if mi == null:
			print(nome, " sem MeshInstance3D")
			raiz.free()
			continue
		var tr: Transform3D = mi.transform
		print("ASSET ", nome, " surfaces=", mi.mesh.get_surface_count(),
			" no_origin=(%.4f,%.4f,%.4f) no_scale=(%.3f,%.3f,%.3f)" % [
			tr.origin.x, tr.origin.y, tr.origin.z, mi.scale.x, mi.scale.y, mi.scale.z])
		_superficies(mi.mesh, tr, "  ")
		raiz.free()

	print("=== 2) pelo caminho do desenhador: _malha(sp), escala do estagio 2 = TINTA[2] = 1.00 ===")
	var fx := VegetationFx.new()
	for sp: int in range(1, 11):
		var m: Mesh = fx.call("_malha", sp)
		if m == null:
			print("sp", sp, " sem malha")
			continue
		var ab: AABB = m.get_aabb()
		var tri: int = 0
		for sf: int in m.get_surface_count():
			var idx: Variant = m.surface_get_arrays(sf)[Mesh.ARRAY_INDEX]
			if idx is PackedInt32Array:
				tri += (idx as PackedInt32Array).size() / 3
		print("POOL ", ESP_NOME[sp], " sp=", sp, " surfaces=", m.get_surface_count(), " tri=", tri,
			" caixa=(%.3f x %.3f x %.3f) y=%.3f..%.3f" % [
			ab.size.x, ab.size.y, ab.size.z, ab.position.y, ab.end.y])
		for sf: int in m.get_surface_count():
			var arrs: Array = m.surface_get_arrays(sf)
			var cores: Variant = arrs[Mesh.ARRAY_COLOR]
			var c0 := Color(1, 1, 1, 1)
			if cores is PackedColorArray and (cores as PackedColorArray).size() > 0:
				c0 = (cores as PackedColorArray)[0]
			print("   surf", sf, " cor_assada=(%.3f,%.3f,%.3f) sRGB=[%d %d %d]" % [
				c0.r, c0.g, c0.b, _srgb(c0.r), _srgb(c0.g), _srgb(c0.b)])
		# `Mesh` herda de `RefCounted`: `free()` nele e um SCRIPT ERROR ("Attempted to free a RefCounted
		# object") que aborta o corpo da sonda no primeiro pool — o #254 com o rosto da régua errada.
	fx.free()
	print("F33Q FIM sonda")
	quit(0)


func _vigia() -> void:
	_frames += 1
	if _frames >= QUADROS_MAX:
		print("F33Q VIGIA sem quit() apos %d quadros — o corpo da sonda abortou" % _frames)
		quit(1)
