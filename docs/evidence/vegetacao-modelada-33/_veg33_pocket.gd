extends SceneTree
## Sonda de instrumento (gitignored): a coluna que o gate da ninfa devolveu vermelha.
##
## A checagem 16 assereu `plano > lama` sobre as 320 ninfas do campo `vida` e uma coluna
## (`i=1192`, `col=40,9`) devolveu `b=31,880 lama=34,000`. Antes de escolher entre consertar o
## estado e consertar a cláusula, falta a leitura: **o que o mundo tem nessa coluna**, e quantas
## colunas assim existem no mundo inteiro. Se for um caso, é premissa mal escrita; se forem
## centenas, é uma classe de habitat que a cláusula do nenufar nunca perguntou.

const Main := preload("res://src/main.gd")


func _initialize() -> void:
	BlockDefs.init_tables()
	var stage := Node3D.new()
	stage.name = "VEG33POCKET"
	root.add_child(stage)
	var w: VoxelWorld = VoxelWorld.new()
	w.setup_world(stage)
	w.generate(Main.SEED)
	print("P4 HEAD=coluna 40,9 water_ready=%s" % str(w.water_ready))
	_dump(w, 40, 9)
	# A classe inteira, não o caso: lâmina de **uma** célula é a cláusula do nenufar. Perguntada
	# coluna a coluna, `lamina == 1` tem de dizer quantas dessas estão **à vista** e quantas estão
	# **tampadas** por um bloco — `plano <= topo + 1` é a definição operacional de tampada, a mesma
	# desigualdade que a checagem assere.
	var sx: int = VoxelConfig.world_size_x()
	var sz: int = VoxelConfig.world_size_z()
	var lamina1: int = 0
	var vista: int = 0
	var tampada: int = 0
	var pior: float = 0.0
	var pior_col := ""
	var molhadas: int = 0
	for z: int in sz:
		for x: int in sx:
			if w.water_cells_at(x, z) == 0:
				continue
			molhadas += 1
			if w.water_cells_at(x, z) != 1:
				continue
			lamina1 += 1
			var topo: int = w.surface_height(x, z)
			var folga: float = w.water_surface_y(x, z) - float(topo + 1)
			if folga > 0.001:
				vista += 1
			else:
				tampada += 1
				if folga < pior or pior_col.is_empty():
					pior = folga
					pior_col = "%d,%d" % [x, z]
	print("P4 MUNDO molhadas=%d lamina1=%d a_vista=%d tampada=%d pior_folga=%.3f em=%s" % [
		molhadas, lamina1, vista, tampada, pior, pior_col])
	# A ninfa do caso: plantada no boot ou nascida por espalhamento? A cláusula só decide a
	# recusa no sorteio; se o pé veio do `plantar_boot`, a mesma cláusula o recusou lá também.
	var veg := Vegetation.new()
	veg.setup(w)
	var b0: Dictionary = veg.plantar_boot()
	var i: int = 40 + 9 * sx
	print("P4 BOOT postas=%d varridas=%d no_caso_sp=%d" % [
		int(b0.get("postas", -1)), int(b0.get("varridas", -1)), int(veg.species_at(i))])
	var tampadas_vivas: int = 0
	var ninfa: int = Vegetation.V_NENUFAR
	for k: int in sx * sz:
		if int(veg.species_at(k)) != ninfa:
			continue
		var cx: int = k % sx
		var cz: int = k / sx
		if veg.base_y(k) <= float(veg.ground_at(k)) + 1.0 + 0.001:
			tampadas_vivas += 1
			print("P4 NINFA_TAMPADA i=%d col=%d,%d base=%.3f lama=%d" % [
				k, cx, cz, veg.base_y(k), veg.ground_at(k)])
	print("P4 APOS_BOOT ninfas=%d tampadas=%d" % [
		int(veg.stats().get("nenufar", -1)), tampadas_vivas])
	for passo: int in 400:
		veg.step(0.05)
	var apos: int = 0
	for k: int in sx * sz:
		if int(veg.species_at(k)) != ninfa:
			continue
		if veg.base_y(k) <= float(veg.ground_at(k)) + 1.0 + 0.001:
			apos += 1
	print("P4 APOS_400 ninfas=%d tampadas=%d" % [int(veg.stats().get("nenufar", -1)), apos])
	stage.free()
	print("P4 FIM")
	quit()


func _dump(w: VoxelWorld, x: int, z: int) -> void:
	var topo: int = w.surface_height(x, z)
	print("P4 COL %d,%d surface_height=%d bot=%d q=%d cells=%d level=%.3f plano=%.3f" % [
		x, z, topo, w.water_bot_at(x, z), w.water_q_at(x, z), w.water_cells_at(x, z),
		w.water_level_at(x, z), w.water_surface_y(x, z)])
	for y: int in range(topo + 3, maxi(1, topo - 8), -1):
		var b: int = w.get_block_xyz(x, y, z)
		print("P4  y=%2d id=%2d %-8s solid=%s" % [y, b, BlockDefs.display_name(b), str(BlockDefs.is_solid(b))])
