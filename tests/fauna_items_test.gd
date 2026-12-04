extends SceneTree
## Runner isolado: mundo, inventario e Player reais, sem Main, loot ou save alpha.
## Sem await: passos locais e loops finitos sao dirigidos pelo teste. A finalizacao
## e agendada separadamente para tambem rodar se um SCRIPT ERROR interromper _run.

const WORLD_SEED: int = 20261116
const SPAWN := Vector3(64.5, 51.001, 65.5)
const WALL := Vector3i(64, 52, 62)
const FRONT := Vector3i(64, 52, 63)
const HEADS: Array[int] = [BlockDefs.Block.WOLF_HEAD, BlockDefs.Block.RABBIT_HEAD,
	BlockDefs.Block.DEER_HEAD]
const TESTS: Array[StringName] = [
	&"_test_defs", &"_test_inventory", &"_test_fixture", &"_test_atlas",
	&"_test_consume_sky", &"_test_caps", &"_test_guards", &"_test_heads", &"_test_placement",
]
# 14 registro + 13 inventario + 4 fixture + 7 atlas + 11 consumo + 6 caps
# + 8 guardas + 3 * 4 cabecas + 9 colocacao + 4 encerramento. Censo de contrato,
# nao resultado de uma execucao: esta rodada nao executa o motor.
const EXPECTED_CHECKS: int = 88

class RuntimeErrors extends Logger:
	var _errors: PackedStringArray = PackedStringArray()
	var _mutex := Mutex.new()

	func _log_error(_function: String, file: String, line: int, code: String,
			rationale: String, _editor_notify: bool, error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == Logger.ERROR_TYPE_WARNING:
			return
		# Logger pode receber mensagens de outras threads; nunca imprimir daqui,
		# pois isso chamaria o proprio logger de novo.
		_mutex.lock()
		_errors.append("%s:%d %s %s" % [file, line, code, rationale])
		_mutex.unlock()

	func errors() -> PackedStringArray:
		_mutex.lock()
		var out := _errors.duplicate()
		_mutex.unlock()
		return out

var _logger := RuntimeErrors.new()
var _checks: int = 0
var _failures: int = 0
var _completed: int = 0
var _ran: bool = false
var _cleaned: bool = false
var _mouse_mode: int = Input.MOUSE_MODE_VISIBLE
var _stage: Node3D
var _world: VoxelWorld
var _player: Player
var _placed: Array = []
var _broken: Array = []
var _notices: Array[String] = []


func _initialize() -> void:
	_mouse_mode = Input.mouse_mode
	OS.add_logger(_logger)
	_run.call_deferred()
	_cleanup.call_deferred()
	_finish.call_deferred()


func _run() -> void:
	BlockDefs.init_tables()
	InputActions.install()
	for test_name: StringName in TESTS:
		if call(test_name) != true:
			_failures += 1
			printerr("ABORTOU %s: nao devolveu true" % test_name)
			break
		_completed += 1
		if not _logger.errors().is_empty():
			break
	_ran = true


func _check(ok: bool, label: String) -> bool:
	_checks += 1
	print("%s %s" % ["OK" if ok else "FALHA", label])
	if not ok:
		_failures += 1
	return ok


func _test_defs() -> bool:
	var legacy := {"AIR": 0, "GRASS": 1, "DIRT": 2, "STONE": 3, "SAND": 4,
		"SNOW": 5, "WOOD": 6, "LEAVES": 7, "WATER": 8, "COBBLESTONE": 19,
		"PLANK": 20, "GLASS": 21, "BENCH": 22}
	var stable := true
	for key in legacy:
		stable = stable and BlockDefs.Block.get(key, -1) == legacy[key]
	_check(stable, "ids anteriores preservados")
	# O re-rome da 34 moveu FIBRA para 27: a fauna continua dona de 23..26 e o
	# teto do enum subiu de 27 para 28 — a checagem segue o enum de verdade,
	# nao o teto que valia no pouso da 31.
	_check(BlockDefs.Block.MEAT == 23 and HEADS == [24, 25, 26]
			and BlockDefs.Block.FIBRA == 27 and BlockDefs.COUNT == 28,
			"fauna ocupa ids 23..26, FIBRA entra em 27, COUNT 28")
	var reserved := true
	for b in range(9, 19):
		reserved = reserved and not BlockDefs.Block.values().has(b) and not BlockDefs.is_placeable(b)
	_check(reserved, "9..18 continuam reservados e nao colocaveis")
	var food_ok := true
	var place_ok := true
	var zero_food := true
	for b in range(-1, BlockDefs.COUNT + 1):
		food_ok = food_ok and BlockDefs.is_food(b) == (b == BlockDefs.Block.MEAT)
		var place_expected: bool = BlockDefs.Block.values().has(b) \
				and b not in [BlockDefs.Block.AIR, BlockDefs.Block.WATER, BlockDefs.Block.MEAT]
		place_ok = place_ok and BlockDefs.is_placeable(b) == place_expected
		if b != BlockDefs.Block.MEAT:
			zero_food = zero_food and BlockDefs.food_health(b) == 0.0 and BlockDefs.food_energy(b) == 0.0
	_check(food_ok, "somente carne e alimento, inclusive nas bordas invalidas")
	_check(place_ok, "placeable cobre blocos/cabecas e recusa itens/ids invalidos")
	_check(BlockDefs.food_health(23) == 12.0 and BlockDefs.food_energy(23) == 20.0,
			"carne restaura explicitamente 12 hp e 20 vigor")
	_check(zero_food, "nao alimentos nao restauram atributos")
	_check(BlockDefs.display_name(23) == "carne" and BlockDefs.display_name(24) == "cabeca de lobo"
			and BlockDefs.display_name(25) == "cabeca de coelho" and BlockDefs.display_name(26) == "cabeca de cervo",
			"nomes identificam alimento e especie")
	_check(BlockDefs.stack_max(23) == 64 and not BlockDefs.is_solid(23) and not BlockDefs.is_opaque(23),
			"carne empilha sem virar obstaculo opaco")
	var heads_ok := true
	var species: Array[String] = ["wolf", "rabbit", "deer"]
	for i in HEADS.size():
		var b := HEADS[i]
		heads_ok = heads_ok and BlockDefs.head_for_species(species[i]) == b \
				and BlockDefs.drop_of(b) == b and BlockDefs.is_solid(b) \
				and BlockDefs.stack_max(b) == 64 and BlockDefs.hardness(b) > 0.0
	_check(heads_ok, "especie mapeia cabeca solida, empilhavel e recuperavel")
	_check(BlockDefs.head_for_species("") == 0 and BlockDefs.head_for_species("boar") == 0,
			"especie desconhecida retorna AIR")
	var tiles_ok := BlockDefs.TILE_MEAT == 27 and BlockDefs.TILE_WOLF_HEAD == 28 \
			and BlockDefs.TILE_RABBIT_HEAD == 29 and BlockDefs.TILE_DEER_HEAD == 30
	for band in 4:
		tiles_ok = tiles_ok and BlockDefs.tile_for(BlockDefs.Block.WATER, 0, band) == 23 + band
	_check(tiles_ok and BlockDefs.tile_for(BlockDefs.Block.WATER, 0) == 9,
			"tiles novos 27..30 nao substituem os quatro tiles do rio")
	_check(BlockDefs.tile_for(1, 0) == 0 and BlockDefs.tile_for(1, 1) == 2
			and BlockDefs.tile_for(1, 2) == 1 and BlockDefs.tile_for(6, 0) == 7
			and BlockDefs.tile_for(6, 2) == 6 and BlockDefs.tile_for(22, 0) == 22
			and BlockDefs.tile_for(22, 2) == 6, "faces antigas conservam seu mapeamento")
	var audio_ok := true
	for b in BlockDefs.Block.values():
		if b == BlockDefs.Block.AIR or b == BlockDefs.Block.WATER:
			continue
		audio_ok = audio_ok and AudioDirector.STEP_FAMILY.has(b) and AudioDirector.MATERIAL_FAMILY.has(b)
	_check(audio_ok, "tabelas de audio cobrem todo enum nao AIR/WATER")
	return true


func _test_inventory() -> bool:
	var bag := Inventory.new()
	bag.from_dict({})
	_check(bag.add(23, 130) == 0 and bag.slot_count(0) == 64 and bag.slot_count(1) == 64
			and bag.slot_count(2) == 2, "carne enche pilhas antes de criar outra")
	var refused := 0
	for b in HEADS:
		refused += bag.add(b, 1)
	_check(refused == 0 and bag.count_of(24) == 1 and bag.count_of(25) == 1
			and bag.count_of(26) == 1, "tres cabecas entram sem saldo recusado")
	var pinned := bag.pin(9, 2)
	bag.select(9)
	_check(pinned and bag.selected_slot() == 2 and bag.selected_count() == 2,
			"hotbar aponta o slot real da mochila")
	_check(bag.consume_selected(1) and bag.slot_count(2) == 1 and bag.slot_count(0) == 64,
			"consumo nao rouba unidade de outra pilha")
	_check(bag.consume_selected(1) and bag.selected_block() == 0 and bag.slot_block(2) == 0
			and bag.pin_of(9) == 2, "ultima unidade esvazia slot sem perder pino")
	_check(bag.split(0) and bag.held_id == 23 and bag.held_count == 32 and bag.slot_count(0) == 32,
			"carne divide pela porta real do painel")
	_check(bag.pick_drop(2) and bag.held_count == 0 and bag.selected_count() == 32,
			"soltar na mochila atualiza hotbar compartilhada")
	_check(bag.pick_drop(4) and bag.held_id == 25 and bag.held_count == 1,
			"cabeca tambem pode ficar na mao do painel")
	var encoded := JSON.stringify(bag.to_dict())
	var restored := Inventory.new()
	var decoded: Dictionary = JSON.parse_string(encoded)
	restored.from_dict(decoded)
	_check(JSON.stringify(restored.to_dict()) == encoded and restored.pin_of(9) == 2
			and restored.selected_count() == 32 and restored.held_id == 25,
			"roundtrip do inventario preserva ids, quantidades, pinos, selecao e mao")
	_check(restored.stash_hand() and restored.count_of(25) == 1 and restored.held_count == 0,
			"mao restaurada volta ao inventario sem perda")
	var full := Inventory.new()
	full.from_dict({})
	_check(full.add(23, Inventory.SLOTS * 64 + 7) == 7
			and full.item_count() == Inventory.SLOTS * 64, "add devolve saldo explicitamente recusado")
	_check(full.space_for(24, 1) == 0 and full.add(24, 1) == 1,
			"cabeca sem espaco e recusada, nao sumida")
	var taken := full.take(23, 1)
	_check(taken == 1 and full.add(23, 2) == 1 and full.item_count() == Inventory.SLOTS * 64,
			"pilha parcial recebe apenas a unidade que cabe")
	return true


func _test_fixture() -> bool:
	_stage = Node3D.new()
	_stage.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(_stage)
	_world = VoxelWorld.new()
	_world.setup_world(_stage)
	_world.generate(WORLD_SEED)
	_check(_world.gen.world_seed == WORLD_SEED and _world.chunks.size() == 64 and _world.water_ready,
			"mundo gerado real, inclusive campo de agua")
	# A arena e construida pela mesma edicao de voxel do jogo, nao por arrays privados.
	for x in range(60, 69):
		for z in range(60, 69):
			_world.set_block(Vector3i(x, 50, z), BlockDefs.Block.STONE)
			for y in range(51, VoxelChunk.SIZE_Y):
				_world.set_block(Vector3i(x, y, z), BlockDefs.Block.AIR)
	_world.set_block(WALL, BlockDefs.Block.STONE)
	_player = Player.new()
	_stage.add_child(_player)
	_player.setup(_world, SPAWN)
	_player.block_placed.connect(func(pos: Vector3i, block: int) -> void: _placed.append([pos, block]))
	_player.block_broken.connect(func(pos: Vector3i, block: int) -> void: _broken.append([pos, block]))
	_player.notice.connect(func(text: String) -> void: _notices.append(text))
	_check(_player.is_node_ready() and _player.avatar.is_node_ready() and _player.viewmodel.is_node_ready()
			and not _player.can_process() and _world.meshes_built() == 0,
			"Player pronto, sem tick automatico ou malharia de mundo")
	_player.respawn_at(SPAWN)
	_player.body.move_and_collide(0.0)
	_check(_player.body.on_ground and not _player.body.in_water and _player.hp == _player.max_hp,
			"respawn e integrador estabelecem jogador vivo no piso")
	_aim(0.0)
	_check(_player.target_valid and _player.target_voxel == WALL and _player.place_voxel == FRONT,
			"raycast real escolhe parede e celula adjacente")
	return true


func _test_atlas() -> bool:
	var image := _world.atlas_texture().get_image()
	if not _check(image != null and image.get_width() == 128 and image.get_height() == 128
			and image.has_mipmaps(), "atlas real 8x8 de 16 px, com mipmaps"):
		return false
	var old := _legacy_atlas()
	var unchanged := true
	for tile in 27:
		unchanged = unchanged and _tile_bytes(image, tile) == _tile_bytes(old, tile)
	_check(unchanged, "tiles 0..26 preservam bytes da sequencia anterior de RNG")
	var again := VoxelAtlas.build_texture().get_image()
	_check(image.get_data() == again.get_data(), "atlas completo e deterministico")
	var distinct := {}
	var painted := true
	for tile in range(27, 31):
		distinct[_tile_bytes(image, tile).hex_encode()] = true
		var colors := {}
		for y in 16:
			for x in 16:
				var color := _pixel(image, tile, x, y)
				painted = painted and color.a == 1.0
				colors[color.to_rgba32()] = true
		painted = painted and colors.size() > 4
	_check(distinct.size() == 4, "cada novo item tem tile proprio, nao uma copia")
	_check(painted, "quatro tiles inteiros, opacos e com padrao nao uniforme")
	var faces_ok := true
	var caps: Array[int] = [BlockDefs.TILE_STONE, BlockDefs.TILE_SNOW, BlockDefs.TILE_WOOD_SIDE]
	for i in HEADS.size():
		for face in 6:
			faces_ok = faces_ok and BlockDefs.tile_for(HEADS[i], face) == (caps[i] if face < 2 else 28 + i)
			faces_ok = faces_ok and BlockDefs.tile_for(BlockDefs.Block.MEAT, face) == 27
	_check(faces_ok, "rostos nas laterais, planos de pelo no topo/base e carne no proprio tile")
	_check(_pixel(image, 28, 7, 9).r < _pixel(image, 28, 7, 8).r
			and _pixel(image, 29, 4, 1).r > _pixel(image, 29, 4, 1).b
			and _pixel(image, 30, 2, 0).r > _pixel(image, 30, 0, 0).r
			and _pixel(image, 27, 8, 7).g > _pixel(image, 27, 3, 5).g,
			"marcos de focinho, orelha rosa, galhada clara e osso da carne")
	return true


func _test_consume_sky() -> bool:
	_reset_player()
	var left := _player.inv.add(BlockDefs.Block.MEAT, 65)
	_player.inv.pin(9, 1)
	_player.select_slot(9)
	_check(left == 0 and _player.selected_block() == 23 and _player.inv.selected_count() == 1,
			"refeicao seleciona a pilha curta pelo pino 9")
	_player.take_damage(30.0, SPAWN)
	_drain_energy(30.0)
	_aim(1.4)
	_check(not _player.target_valid and _player.hp == 70.0 and _player.energy == 70.0,
			"faltam vida e vigor olhando para o ceu")
	var edits := _world.edits.duplicate()
	var placements := _placed.size()
	_player._try_place()
	_check(_player.hp == 82.0 and _player.energy == 90.0, "_try_place restaura 12/20 sem alvo voxel")
	_check(_player.inv.selected_count() == 0 and _player.inv.slot_count(0) == 64
			and _player.inv.pin_of(9) == 1, "refeicao debita exatamente a ultima unidade selecionada")
	_check(_world.edits == edits and _placed.size() == placements, "comer nao edita mundo nem emite place")
	_player.inv.pin(9, 0)
	_player._try_place()
	_check(_player.inv.selected_count() == 64 and _player.hp == 82.0 and _player.energy == 90.0,
			"novo clique e troca de slot nao burlam cooldown")
	_player.update_local(0.25)
	_aim(1.4)
	_player._try_place()
	_check(_player.inv.selected_count() == 64 and _player.hp == 82.0,
			"0,25 s ainda nao libera refeicao")
	_player.update_local(0.249)
	_aim(1.4)
	_player._try_place()
	_check(_player.inv.selected_count() == 64 and _player.hp == 82.0,
			"0,499 s ainda nao libera refeicao")
	_player.update_local(0.0011)
	_aim(1.4)
	_player._try_place()
	_check(_player.inv.selected_count() == 63 and _player.hp == 94.0 and _player.energy == _player.max_energy,
			"passar 0,5 s pelo update_local libera uma unidade e limita vigor")
	_player.update_local(0.5)
	_aim(1.4)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_RIGHT
	click.pressed = true
	_player._input(click)
	_player._apply_actions(0.0)
	_check(_player.inv.selected_count() == 62 and _player.hp == _player.max_hp
			and _player._place_buffer == 0.0, "clique direito real atravessa buffer e consome olhando ceu")
	_player.update_local(0.5)
	_player._try_place()
	_check(_player.inv.selected_count() == 62 and _world.edits == edits,
			"vida e vigor cheios recusam consumo sem colocar carne")
	return true


func _test_caps() -> bool:
	_food_fixture()
	_player.take_damage(2.0, SPAWN)
	_player._try_place()
	_check(_player.hp == 100.0 and _player.energy == 100.0 and _player.inv.selected_count() == 1,
			"somente hp faltando permite comer e respeita maximo")
	_food_fixture()
	_drain_energy(2.0)
	_player._try_place()
	_check(_player.hp == 100.0 and _player.energy == 100.0 and _player.inv.selected_count() == 1,
			"somente vigor faltando permite comer e respeita maximo")
	_food_fixture()
	_drain_energy(35.0)
	_player._try_place()
	_check(_player.energy == 85.0 and _player.hp == 100.0 and _player.inv.selected_count() == 1,
			"vigor restaura exatamente 20 quando ha espaco")
	_food_fixture()
	_player.take_damage(35.0, SPAWN)
	_aim(0.0)
	_player._try_place()
	_check(_player.hp == 77.0 and _player.energy == 100.0 and _player.inv.selected_count() == 1
			and _player.target_valid and _world.get_block(FRONT) == BlockDefs.Block.AIR,
			"vida restaura exatamente 12 mirando parede, sem colocar carne como voxel")
	_food_fixture()
	_player._try_place()
	_check(_player.inv.selected_count() == 2 and _player._food_cd == 0.0,
			"recusa por atributos cheios nao gasta unidade nem cooldown")
	# Maximos sao configuracao do personagem; a transicao que enche e respawn_at.
	_player.max_hp = 80.0
	_player.max_energy = 40.0
	_food_fixture()
	_player.take_damage(1.0, SPAWN)
	_drain_energy(1.0)
	_player._try_place()
	_check(_player.hp == 80.0 and _player.energy == 40.0 and _player.inv.selected_count() == 1,
			"caps usam max_hp/max_energy da instancia, nao o numero 100")
	_player.max_hp = 100.0
	_player.max_energy = 100.0
	_player.respawn_at(SPAWN)
	return true


func _test_guards() -> bool:
	_food_fixture()
	_player.take_damage(35.0, SPAWN)
	var toggle := InputEventAction.new()
	toggle.action = &"toggle_inventory"
	toggle.pressed = true
	_player._unhandled_input(toggle)
	_player._try_place()
	_check(_player.panel_open and _player.hp == 65.0 and _player.inv.selected_count() == 2,
			"painel aberto impede consumo mesmo chamando _try_place diretamente")
	_player.close_panel()
	_player._set_captured(false)
	_player._try_place()
	_check(not _player.panel_open and _player.hp == 65.0 and _player.inv.selected_count() == 2,
			"cursor liberado impede consumo")
	_player._set_captured(true)
	_player.take_damage(1000.0, SPAWN)
	_player._try_place()
	_check(not _player.alive and _player.hp == 0.0 and _player.inv.selected_count() == 2,
			"morto nao come nem ressuscita por alimento")
	_food_fixture()
	_player.take_damage(35.0, SPAWN)
	_player.world = null
	_player._try_place()
	_check(_player.hp == 65.0 and _player.inv.selected_count() == 2,
			"sem mundo configurado nao consome")
	_player.world = _world
	var bag := _player.inv
	_player.inv = null
	_player._try_place()
	_check(_player.hp == 65.0 and bag.selected_count() == 2, "inventario ausente nao causa consumo ou erro")
	_player.inv = bag
	# Corrupcao deliberada, nao premissa de gameplay: nao existe transicao normal
	# que produza NaN, vigor negativo ou vivo com hp zero. Cada caso volta por respawn.
	var invalid_ok := true
	for entry in [["hp", NAN], ["hp", 0.0], ["energy", -1.0], ["max_energy", 0.0]]:
		_food_fixture()
		_player.take_damage(35.0, SPAWN)
		_player.set(entry[0], entry[1])
		_player._try_place()
		invalid_ok = invalid_ok and _player.inv.selected_count() == 2
		_player.max_energy = 100.0
		_player.respawn_at(SPAWN)
	_check(invalid_ok, "atributos invalidos recusam debito")
	_food_fixture()
	_player.take_damage(35.0, SPAWN)
	_player.inv.pin(9, 35)
	_player.select_slot(9)
	_aim(0.0)
	_player._try_place()
	_check(_player.inv.count_of(23) == 2 and _player.hp == 65.0 and _player.inv.selected_count() == 0,
			"slot vazio nao come carne guardada em outro slot")
	_food_fixture()
	_player.take_damage(35.0, SPAWN)
	_player.inv.add(24, 1)
	_player.select_slot(1)
	_player._try_place()
	_check(_player.hp == 65.0 and _player.inv.count_of(24) == 1 and _player.inv.count_of(23) == 2,
			"cabeca nao e comestivel e nao e colocada no ceu")
	return true


func _test_heads() -> bool:
	for b in HEADS:
		_reset_player()
		var left := _player.inv.add(b, 2)
		_player.inv.pin(9, 0)
		_player.select_slot(9)
		_aim(0.0)
		_check(left == 0 and _player.target_voxel == WALL and _player.place_voxel == FRONT,
				"premissa de colocacao da cabeca %d" % b)
		var placed_before := _placed.size()
		_player._try_place()
		_check(_world.get_block(FRONT) == b and _player.inv.selected_count() == 1
				and _placed.size() == placed_before + 1 and _placed.back() == [FRONT, b],
				"cabeca %d e colocada e debita uma unidade" % b)
		_aim(0.0)
		var broken_before := _broken.size()
		_mine_aimed()
		_check(_world.get_block(FRONT) == 0 and _player.inv.count_of(b) == 2
				and _broken.size() == broken_before + 1 and _broken.back() == [FRONT, b],
				"lavra real recupera a cabeca %d pelo proprio drop" % b)
		var restored := Inventory.new()
		var data: Dictionary = JSON.parse_string(JSON.stringify(_player.inv.to_dict()))
		restored.from_dict(data)
		_check(restored.selected_block() == b and restored.selected_count() == 2
				and restored.pin_of(9) == 0, "cabeca %d minerada persiste no inventario" % b)
	return true


func _test_placement() -> bool:
	_reset_player()
	_player.inv.reset_default()
	_player.select_slot(2)
	_aim(0.0)
	_player._try_place()
	_check(_world.get_block(FRONT) == BlockDefs.Block.STONE and _player.inv.selected_count() == 15,
			"bloco antigo continua colocavel")
	_aim(0.0)
	_mine_aimed()
	_check(_world.get_block(FRONT) == 0 and _player.inv.count_of(BlockDefs.Block.COBBLESTONE) == 1
			and _player.inv.selected_count() == 15, "lavra de pedra conserva drop de pedra bruta")
	_world.set_block(FRONT, BlockDefs.Block.WATER)
	_aim(0.0)
	_player._try_place()
	_check(_world.get_block(FRONT) == BlockDefs.Block.STONE and _player.inv.selected_count() == 14,
			"colocacao ainda substitui agua")
	_aim(0.0)
	_mine_aimed()
	_player.inv.pin(9, 35)
	_player.select_slot(9)
	_aim(0.0)
	var notices_before := _notices.size()
	_player._try_place()
	_check(_world.get_block(FRONT) == 0 and _notices.size() == notices_before + 1
			and _notices.back().begins_with("slot vazio"), "slot vazio conserva aviso e nao coloca AIR")
	_player.select_slot(2)
	_aim(0.0)
	# Outro escritor ocupou a celula depois do raycast: _try_place precisa revalidar.
	_world.set_block(FRONT, BlockDefs.Block.DIRT)
	_player._try_place()
	_check(_world.get_block(FRONT) == BlockDefs.Block.DIRT and _player.inv.selected_count() == 14,
			"celula ocupada recusa colocacao sem debitar")
	_world.set_block(FRONT, BlockDefs.Block.AIR)
	_aim(0.0)
	_player.feet_to_spawn(Vector3(FRONT) + Vector3(0.5, 0.0, 0.5))
	_player._try_place()
	_check(_world.get_block(FRONT) == 0 and _player.inv.selected_count() == 14,
			"corpo intersectando recusa colocacao sem debitar")
	_reset_player()
	_player.inv.add(23, Inventory.SLOTS * 64)
	_world.set_block(FRONT, BlockDefs.Block.DEER_HEAD)
	_aim(0.0)
	_mine_aimed()
	_check(_world.get_block(FRONT) == BlockDefs.Block.DEER_HEAD and _player.inv.count_of(26) == 0
			and _player.inv.count_of(23) == Inventory.SLOTS * 64,
			"inventario cheio deixa cabeca no mundo em vez de perder drop")
	_player.inv.take(23, 64)
	_mine_aimed()
	_check(_world.get_block(FRONT) == 0 and _player.inv.count_of(26) == 1,
			"liberar slot permite minerar a mesma cabeca antes recusada")
	_player.inv.from_dict({"slots": [[0, 9, 1]]})
	_aim(0.0)
	_player._try_place()
	_check(_world.get_block(FRONT) == 0 and _player.inv.selected_count() == 1,
			"id reservado vindo do inventario nao vira voxel")
	return true


func _reset_player() -> void:
	_player.close_panel()
	_player.respawn_at(SPAWN)
	_player.body.move_and_collide(0.0)
	_player.inv.from_dict({})
	_aim(0.0)


func _food_fixture() -> void:
	_reset_player()
	_player.inv.add(BlockDefs.Block.MEAT, 2)
	_aim(1.4)


func _aim(look_pitch: float) -> void:
	_player.yaw = 0.0
	_player.pitch = look_pitch
	_player._update_camera(0.0)
	_player._update_target()


func _drain_energy(amount: float) -> void:
	# Input calcula sprinting; o mesmo integrador de vigor do update_local debita.
	# Nao escrevemos energy, on_ground ou _sprint_locked para fabricar a premissa.
	Input.action_press("move_forward")
	Input.action_press("sprint")
	var wish := _player._wish_direction()
	_player._apply_energy(amount / Player.SPRINT_DRAIN, wish)
	Input.action_release("sprint")
	Input.action_release("move_forward")
	_player._wish_direction()


func _mine_aimed() -> void:
	Input.action_press("break_block")
	_player._apply_actions(_player.target_hardness + 0.01)
	Input.action_release("break_block")


func _pixel(image: Image, tile: int, x: int, y: int) -> Color:
	return image.get_pixel((tile % 8) * 16 + x, int(tile / 8) * 16 + y)


func _tile_bytes(image: Image, tile: int) -> PackedByteArray:
	var region := image.get_region(Rect2i((tile % 8) * 16, int(tile / 8) * 16, 16, 16))
	region.clear_mipmaps()
	return region.get_data()


func _legacy_atlas() -> Image:
	# Controle da ordem anterior: mesmos pintores reais, sem os quatro novos.
	# Compara pixels base, nao mipmaps que misturam tiles vizinhos no atlas.
	var image := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = VoxelAtlas.ATLAS_SEED
	VoxelAtlas._grass_top(image, 0, rng)
	VoxelAtlas._grass_side(image, 1, rng)
	VoxelAtlas._dirt(image, 2, rng)
	VoxelAtlas._stone(image, 3, rng)
	VoxelAtlas._sand(image, 4, rng)
	VoxelAtlas._snow(image, 5, rng)
	VoxelAtlas._wood_side(image, 6, rng)
	VoxelAtlas._wood_top(image, 7, rng)
	VoxelAtlas._leaves(image, 8, rng)
	VoxelAtlas._water(image, 9, rng)
	VoxelAtlas._cobble(image, 19, rng)
	VoxelAtlas._plank(image, 20, rng)
	VoxelAtlas._glass(image, 21, rng)
	VoxelAtlas._bench(image, 22, rng)
	VoxelAtlas._river(image, 23, rng, Color(0.20, 0.42, 0.52), 8, 0.05, 0.015)
	VoxelAtlas._river(image, 24, rng, Color(0.16, 0.40, 0.50), 6, 0.07, 0.030)
	VoxelAtlas._river(image, 25, rng, Color(0.12, 0.36, 0.47), 4, 0.09, 0.050)
	VoxelAtlas._river(image, 26, rng, Color(0.09, 0.31, 0.44), 3, 0.11, 0.035)
	image.srgb_to_linear()
	return image


func _cleanup() -> void:
	Input.action_release("move_forward")
	Input.action_release("sprint")
	Input.action_release("break_block")
	Input.action_release("place_block")
	if is_instance_valid(_stage):
		_stage.free()
	Input.mouse_mode = _mouse_mode
	_cleaned = true


func _finish() -> void:
	_check(_ran and _cleaned, "runner e limpeza retornaram")
	_check(_completed == TESTS.size(), "censo de etapas %d/%d" % [_completed, TESTS.size()])
	var errors := _logger.errors()
	_check(errors.is_empty(), "nenhum erro de runtime, inclusive em chamados internos e limpeza")
	for message in errors:
		print("RUNTIME: " + message)
	_check(_checks + 1 == EXPECTED_CHECKS, "censo fixo %d/%d" % [_checks + 1, EXPECTED_CHECKS])
	print("%d checagens %d falhas" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)
