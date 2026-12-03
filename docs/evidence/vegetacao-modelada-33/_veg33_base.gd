extends SceneTree
## Sonda de instrumento (gitignored): a **base** que a pauta troca. Conta, na árvore de hoje, quanto
## custa o mato procedural — triângulos por malha, triângulos em cena depois do boot — para que o
## número da troca (malha `.glb` por espécie) tenha com que se comparar. Sem esta linha a pauta publicaria
## "fica mais leve" sem base medida, que é o mandato 1 violado por omissão.

const Main := preload("res://src/main.gd")


func _initialize() -> void:
	BlockDefs.init_tables()
	var stage := Node3D.new()
	stage.name = "VEG33BASE"
	root.add_child(stage)
	var w: VoxelWorld = VoxelWorld.new()
	w.setup_world(stage)
	w.generate(Main.SEED)
	var veg := Vegetation.new()
	veg.setup(w)
	veg.plantar_boot()
	var fx := VegetationFx.new()
	stage.add_child(fx)
	# `setup()` primeiro, `mesh` depois: `_malha` lê `_k_de`, que só existe depois do setup, e chamar o
	# método numa instância crua dá `Out of bounds` — verificado nesta bancada, onde o erro derrubou o
	# `quit()` e o SceneTree seguiu vivo (a casa chama isso de instrumento que não mede nada).
	fx.setup(veg)
	# A população por espécie vem do estado depois do plantio, não do retorno de `plantar_boot` (que
	# publica `postas`, um total). Contar no array é a mesma leitura que o desenhador faz.
	var n: int = VoxelConfig.world_size_x() * VoxelConfig.world_size_z()
	var pop := [0, 0, 0, 0, 0]
	for i: int in n:
		pop[veg.species_at(i)] += 1
	var soma_tri := 0
	var soma_pop := 0
	for k: int in VegetationFx.ESP_DECEN.size():
		var sp: int = VegetationFx.ESP_DECEN[k]
		var m: Mesh = fx._mm[k].mesh
		var tri: int = 0
		for s: int in m.get_surface_count():
			var a: Array = m.surface_get_arrays(s)
			var idx: Variant = a[Mesh.ARRAY_INDEX]
			var vc: Variant = a[Mesh.ARRAY_VERTEX]
			tri += (idx.size() / 3) if idx != null else (vc.size() / 3)
		soma_tri += tri * pop[sp]
		soma_pop += pop[sp]
		print("B sp=%d tri_malha=%d pop_boot=%d tri_em_cena=%d" % [sp, tri, pop[sp], tri * pop[sp]])
	print("B32 soma_pop=%d soma_tri=%d teto_publicado=%d" % [soma_pop, soma_tri, VegetationFx.TETO_POR_ESPECIE])

	# O custo do plantio, que nunca teve número: a pauta propõe mudar a cota do boot e precisa saber o que
	# cada varridura custa antes de prometer mais plantas.
	var veg2 := Vegetation.new()
	veg2.setup(w)
	var t0: int = Time.get_ticks_usec()
	var rr: Dictionary = veg2.plantar_boot()
	var t1: int = Time.get_ticks_usec()
	print("B32 boot varridas=%d postas=%d us=%d us_por_varridura=%.2f" % [
		rr["varridas"], rr["postas"], t1 - t0, float(t1 - t0) / float(maxi(1, rr["varridas"]))])

	# A proposta somada pela máquina, não por mim: (espécie, teto, triângulos da malha `.glb` medida em
	# `_veg32_measure.gd` / `/tmp/v32m2.log`). Os tetos vêm dos portadores contados em `_veg33_carriers.gd`.
	var prop := [
		[1, 2600, 36], [2, 32, 76], [3, 3400, 32], [4, 6400, 16],
		[5, 128, 76], [6, 128, 76], [7, 128, 76], [8, 192, 276],
		[9, 640, 48], [10, 1536, 52],
	]
	var inst := 0
	var tri := 0
	for row: Array in prop:
		inst += int(row[1])
		tri += int(row[1]) * int(row[2])
	print("B33 proposta pools=%d instancias=%d tri_pior_caso=%d ram_kib=%d" % [
		prop.size(), inst, tri, int(inst * (48 + 16) / 1024)])
	# O triângulo que a troca desenha **com a população de hoje**, não com o teto preenchido: trocar só a
	# malha, com o campo parado, já multiplica a cena por um fator que ninguém mediu — e é o fator que
	# decide se a perna precisa de teto novo antes de precisar de LOD.
	var tri_nova := {1: 36, 2: 76, 3: 32, 4: 16}
	var tri_mix: int = 0
	for sp2: int in tri_nova:
		tri_mix += pop[sp2] * int(tri_nova[sp2])
	print("B33 mix_boot_pop=%d mix_boot_tri=%d razao_vs_hoje=%.2f" % [
		soma_pop, tri_mix, float(tri_mix) / float(maxi(1, soma_tri))])
	print("B32 hoje pools=4 instancias=%d tri_em_cena=%d ram_kib=%d" % [
		4 * VegetationFx.TETO_POR_ESPECIE, soma_tri,
		int(4 * VegetationFx.TETO_POR_ESPECIE * 48 / 1024)])
	quit(0)
