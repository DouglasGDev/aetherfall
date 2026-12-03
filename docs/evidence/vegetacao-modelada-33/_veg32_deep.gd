extends SceneTree
## Sonda de instrumento (gitignored): segunda metade da régua dos candidatos `.glb` da pauta 32. A primeira
## ([`_veg32_measure.gd`](_veg32_measure.gd)) mede **geometria** — triângulos, AABB, KiB. Esta mede o
## **portador da cor**, que é o que decide se a exigência do dono ("idade → tamanho, **cor**, ciclo de vida")
## tem onde cair: se o modelo traz cor em **atributo de vértice** e o material ligou
## `vertex_color_use_as_albedo`, então a cor por instância (`set_instance_color`) multiplica por cima dela e
## a régua de idade pode ser um `Color` só por planta. Se a cor mora **no albedo do material**, cor por
## instância pinta o modelo inteiro de uma vez — e aí o tint teria de entrar por outro canal.
##
## Não é adjetivo: o que sai é `vc=` (quantos vértices têm COLOR), `vcalb=` (o material lê vertex color?) e
## `alb=` (o `albedo_color` do material). Os três juntos decidem o §3 da pauta.


const DIR := "res://models/_veg32"


func _initialize() -> void:
	var dir := DirAccess.open(DIR)
	if dir == null:
		print("ERRO dir_ausente=", DIR)
		quit(1)
		return
	var nomes: Array[String] = []
	for f: String in dir.get_files():
		if f.ends_with(".glb"):
			nomes.append(f)
	nomes.sort()
	print("V32D candidatos=", nomes.size())
	for f: String in nomes:
		var p: String = DIR + "/" + f
		var cena: PackedScene = load(p) as PackedScene
		if cena == null:
			print("FALHA carga=", f)
			continue
		var root: Node3D = cena.instantiate() as Node3D
		if root == null:
			print("FALHA raiz=", f)
			continue
		var verts: int = 0
		var comcor: int = 0
		var idx: int = -1
		var vcalb: bool = false
		var alb := ""
		var cull: int = -1
		var bill: int = -1
		var tex: int = 0
		var fila: Array = [root]
		var cabecalho: int = 0
		while cabecalho < fila.size():
			var n: Node = fila[cabecalho]
			cabecalho += 1
			for c: Node in n.get_children():
				fila.append(c)
			if not (n is MeshInstance3D):
				continue
			var mi: MeshInstance3D = n
			if mi.mesh == null:
				continue
			for s: int in mi.mesh.get_surface_count():
				var a: Array = mi.mesh.surface_get_arrays(s)
				# Slot ausente vem **null**, não array vazio (a mesma família do #244: a forma lida
				# não é a assumida), então cada leitura passa por typeof antes de atribuir.
				var vr: Variant = a[Mesh.ARRAY_VERTEX]
				if typeof(vr) == TYPE_PACKED_VECTOR3_ARRAY:
					verts += (vr as PackedVector3Array).size()
				var cr: Variant = a[Mesh.ARRAY_COLOR]
				if typeof(cr) == TYPE_PACKED_COLOR_ARRAY:
					comcor += (cr as PackedColorArray).size()
				var ir: Variant = a[Mesh.ARRAY_INDEX]
				if typeof(ir) == TYPE_PACKED_INT32_ARRAY:
					idx = maxi(idx, (ir as PackedInt32Array).size())
				var mat: Material = mi.mesh.surface_get_material(s)
				if mat is StandardMaterial3D:
					var m: StandardMaterial3D = mat
					if m.vertex_color_use_as_albedo:
						vcalb = true
					var c: Color = m.albedo_color
					alb = "%.2f/%.2f/%.2f/%.2f" % [c.r, c.g, c.b, c.a]
					cull = m.cull_mode
					bill = m.billboard_mode
					if m.get_texture(BaseMaterial3D.TEXTURE_ALBEDO) != null:
						tex += 1
		print("D %s verts=%d comcor=%d vcalb=%s idx=%d alb=%s cull=%d bill=%d texslot=%d" % [
			f.trim_suffix(".glb"), verts, comcor, vcalb, idx, alb, cull, bill, tex,
		])
		root.free()
	quit()
