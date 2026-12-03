extends SceneTree
## Sonda de instrumento (gitignored): mede os candidatos `.glb` do pacote CC0 antes de qualquer linha de
## `src/`. O que a pauta 32 precisa publicar não é adjetivo ("leve", "bonito") e sim quatro grandezas por
## modelo — **triângulos**, **dimensão do AABB**, **materiais** e **tamanho da textura** — porque elas são
## o que decide o teto de instância: 4 096 instâncias de um modelo de 200 triângulos são 819 200 triângulos
## num único draw call, contra os 219 696 que a régua da casa mede para o mundo inteiro hoje.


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
	var t0: int = Time.get_ticks_usec()
	var soma_tri: int = 0
	var soma_kb: int = 0
	print("V32 candidatos=", nomes.size())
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
		var tri: int = 0
		var superf: int = 0
		var mats: int = 0
		var tex: int = 0
		var caixas: Array[MeshInstance3D] = []
		var vistos: Array = []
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
				superf += 1
				# Godot 4 não tem surface_get_primitive_count(): triângulo é o índice (ou o
				# vértice, quando a malha não é indexada) dividido por três.
				var il: int = mi.mesh.surface_get_array_index_len(s)
				var al2: int = mi.mesh.surface_get_array_len(s)
				tri += (il if il >= 0 else al2) / 3
				var mat: Material = mi.mesh.surface_get_material(s)
				if mat != null and not vistos.has(mat):
					vistos.append(mat)
					mats += 1
					if mat is StandardMaterial3D:
						var al: Texture2D = (mat as StandardMaterial3D).albedo_texture
						if al != null:
							tex = maxi(tex, maxi(al.get_width(), al.get_height()))
			caixas.append(mi)
		var cx := AABB()
		var tem: bool = false
		for mi2: MeshInstance3D in caixas:
			var x := mi2.transform
			var up: Node = mi2.get_parent()
			while up != null and up != root:
				x = (up as Node3D).transform * x
				up = up.get_parent()
			var la: AABB = x * mi2.get_aabb()
			if not tem:
				cx = la
				tem = true
			else:
				cx = cx.merge(la)
		var bytes: int = FileAccess.get_file_as_bytes(p).size()
		soma_tri += tri
		soma_kb += bytes / 1024
		print("M %s tri=%d surf=%d mats=%d tex=%d ax=%.2f ay=%.2f az=%.2f y=%.2f..%.2f kb=%d" % [
			f.trim_suffix(".glb"), tri, superf, mats, tex,
			cx.size.x, cx.size.y, cx.size.z, cx.position.y, cx.position.y + cx.size.y, bytes / 1024,
		])
		root.free()
	print("F32 tri_soma=%d kb_soma=%d us=%d" % [soma_tri, soma_kb, Time.get_ticks_usec() - t0])
	quit()
