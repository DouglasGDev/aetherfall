extends SceneTree

const Main = preload("res://src/main.gd")
const TESTS: Array[StringName] = [
	&"_test_setup", &"_test_boot", &"_test_spawn_gates", &"_test_food_set", &"_test_grazing",
	&"_test_nonfood", &"_test_flee", &"_test_arena", &"_test_predator",
	&"_test_cub", &"_test_carcass", &"_test_loot", &"_test_hash",
	&"_test_state", &"_test_invalid_state", &"_test_respawn_legacy", &"_test_budget",
	&"_test_pasto_sobrevive_ao_load",
]
const EXPECTED_CHECKS: int = 198
const DT: float = SimClock.STEP
const PHYSICS_DT: float = 1.0 / 60.0
const ARENA_Y: int = VoxelConfig.CHUNK_SIZE_Y - 8
const LOOT_IDS: Array[int] = [
	BlockDefs.Block.MEAT, BlockDefs.Block.WOLF_HEAD,
	BlockDefs.Block.RABBIT_HEAD, BlockDefs.Block.DEER_HEAD,
]
const CORRUPTIONS: Array[String] = [
	"duplicate", "nan", "infinity", "corpse", "mind", "belief",
	"queue_species", "queue_time", "version", "velocity",
]
const PASTO_CORRUPTOES: Array[String] = [
	"duplicada", "fora_do_grid", "fracionaria", "maior_que_o_teto", "nao_array", "versao",
]

class RuntimeErrors extends Logger:
	var _errors: PackedStringArray = PackedStringArray()
	var _mutex := Mutex.new()

	func _log_error(_function: String, file: String, line: int, code: String,
			rationale: String, _editor_notify: bool, error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == Logger.ERROR_TYPE_WARNING:
			return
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
var _main: Main
var _stage: Node3D
var _world: VoxelWorld
var _field: AetherField
var _vegetation: Vegetation
var _clock: SimClock
var _player: Player
var _probe: Fauna
var _anchors: Dictionary = {}
var _test_wolves: Array[AnimalBase] = []
var _test_prey: Array[Herbivore] = []
var _elapsed: float = 0.0


func _initialize() -> void:
	_mouse_mode = Input.mouse_mode
	OS.add_logger(_logger)
	# Agendar cada etapa separadamente garante saida mesmo se uma chamada abortar.
	_run.call_deferred()
	_cleanup.call_deferred()
	_finish.call_deferred()


func _run() -> void:
	BlockDefs.init_tables()
	for test_name: StringName in TESTS:
		if call(test_name) != true:
			_failures += 1
			printerr("ABORTOU %s: nao devolveu true" % test_name)
			break
		_completed += 1
		if not _logger.errors().is_empty():
			break
	_ran = true


func _check(ok: bool, label: String, observed: Variant) -> bool:
	_checks += 1
	print("%s %s | %s" % ["OK" if ok else "FALHA", label, str(observed)])
	if not ok:
		_failures += 1
	return ok


func _test_setup() -> bool:
	_stage = Node3D.new()
	_stage.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(_stage)
	_world = VoxelWorld.new()
	_world.setup_world(_stage)
	_world.generate(Main.SEED)
	_check(_world.chunks.size() == 64 and _world.gen.world_seed == Main.SEED
		and _world.water_ready, "mundo gerado real", {
		"chunks": _world.chunks.size(), "seed": _world.gen.world_seed, "water": _world.water_ready})
	_field = AetherField.new()
	_field.setup(_world)
	_clock = SimClock.new()
	_vegetation = Vegetation.new()
	_vegetation.setup(_world)
	var planted: Dictionary = _vegetation.plantar_boot()
	_check(int(planted["postas"]) > 0 and _vegetation.live_total() == int(planted["postas"]),
		"vegetacao nasce pela porta de boot", planted)
	# Main fora da arvore liga os handlers reais sem abrir alpha, CLI, HTTP ou input.
	_main = Main.new()
	_main.process_mode = Node.PROCESS_MODE_DISABLED
	_main.world = _world
	_main.aether = _field
	_main.clock = _clock
	_main.vegetation = _vegetation
	_main._entities = _stage
	_player = Player.new()
	_stage.add_child(_player)
	_player.setup(_world, _main.spawn_point())
	_player.inv.from_dict({})
	_main.player = _player
	_player.attacked.connect(_main._on_attacked)
	_main.setup_fauna()
	_check(not _main.is_inside_tree() and not _player.can_process(),
		"fixture sem _ready de Main nem processos automaticos", {
		"main_in_tree": _main.is_inside_tree(), "player_process": _player.can_process()})
	_check(_main.fauna.animal_died.is_connected(_main._on_fauna_died)
		and _player.attacked.is_connected(_main._on_attacked),
		"sinais ligados aos handlers de producao", _main.fauna.animal_died.get_connections())
	_check(_player.alive and _player.inv.item_count() == 0, "jogador real com bolsa isolada", {
		"alive": _player.alive, "items": _player.inv.item_count(), "feet": _player.position3()})
	_check(_clock.tick == 0 and not _main.tick_journal.active(),
		"relogio inicial e nenhum journal aberto", _main.tick_journal.diagnostics())
	return true


func _test_boot() -> bool:
	var started: int = Time.get_ticks_usec()
	_main.fauna.boot()
	var boot_us: int = Time.get_ticks_usec() - started
	var first: Dictionary = _main.fauna.diagnostics()
	print("fauna boot real: us=%d %s" % [boot_us, first])
	_check(int(first["population"]) + first["pending"].size() == Fauna.POPULATION_CAP,
		"boot contabiliza aceitos e recusados pendentes", first)
	_check(int(first["samples"]) <= Fauna.POPULATION_CAP * Fauna.SPAWN_SAMPLES,
		"amostragem de boot limitada", first["samples"])
	var bounded: bool = true
	# Corpos ficam no ponto de nascimento para conferir a geometria aceita pelo portao.
	for step: int in 60:
		if _main.fauna.animals.size() == Fauna.POPULATION_CAP:
			break
		var samples: int = int(_main.fauna.diagnostics()["samples"])
		_main.fauna.sim_step(0.5, float(step + 1) * 0.5)
		bounded = bounded and int(_main.fauna.diagnostics()["samples"]) - samples <= Fauna.SPAWN_SAMPLES
	var d: Dictionary = _main.fauna.diagnostics()
	var counts: Dictionary = {"rabbit": 0, "deer": 0}
	var safe: bool = true
	var unique: Dictionary = {}
	var min_distance: float = INF
	for animal: Herbivore in _main.fauna.animals:
		counts[animal.species] += 1
		_anchors[animal.species] = animal.body.feet_pos
		safe = safe and _safe_birth(animal) and not unique.has(animal.identity)
		unique[animal.identity] = true
		min_distance = minf(min_distance, animal.body.feet_pos.distance_to(_player.position3()))
	var quota: Dictionary = counts.duplicate()
	for request: Dictionary in d["pending"]:
		quota[request["species"]] += 1
	_check(quota["rabbit"] == Fauna.RABBIT_CAP and quota["deer"] == Fauna.DEER_CAP,
		"tetos por especie incluem as vagas pendentes", {"vivos": counts, "vagas": d["pending"]})
	if not _check(counts["rabbit"] > 0 and counts["deer"] > 0,
		"boot e retries limitados produziram ambas especies", d):
		return false
	_check(safe and unique.size() == _main.fauna.animals.size(),
		"nascimentos secos temperados apoiados ocultos sem sobreposicao", {
		"aceitos": unique.size(), "distancia_min": min_distance, "safe": safe})
	_check(bounded and int(d["population"]) + d["pending"].size() == Fauna.POPULATION_CAP,
		"cada retry usa ate 24 amostras e conserva vagas", d)
	var before: Dictionary = _main.fauna.state_dict()
	_main.fauna.boot()
	_check(_main.fauna.state_dict() == before, "boot idempotente", _main.fauna.diagnostics())
	var refused_before: int = int(d["refusals_since_load"].get("capacity", 0))
	var excess: Herbivore = _main.fauna.spawn_at("rabbit", _anchors["rabbit"], _main._allocate_animal_identity())
	var refused_after: int = int(_main.fauna.diagnostics()["refusals_since_load"].get("capacity", 0))
	_check(excess == null and refused_after == refused_before + 1,
		"cap inclui vagas mesmo quando o boot recusa", {"antes": refused_before, "depois": refused_after})
	return true


func _safe_birth(animal: Herbivore) -> bool:
	var feet: Vector3 = animal.body.feet_pos
	var x: int = floori(feet.x)
	var z: int = floori(feet.z)
	var dims: Vector3 = animal.body.dims
	var okay: bool = animal.alive and _world.gen.biome_at(x, z) == WorldGen.Biome.TEMPERATE \
		and animal.body.can_stand_at(feet) and not _world.box_in_water(animal.body_aabb()) \
		and _world.water_q_at(x, z) == 0 \
		and feet.distance_to(_player.position3()) >= Fauna.PLAYER_DISTANCE \
		and not _world.line_of_sight(_player.eye_position(), animal.center()) \
		and not _world.line_of_sight(_player.eye_position(), feet + Vector3.UP * (dims.y - 0.1))
	for other: Herbivore in _main.fauna.animals:
		if other != animal and other.body_aabb().intersects(animal.body_aabb()):
			okay = false
	return okay


func _test_spawn_gates() -> bool:
	_probe = Fauna.new()
	_probe.setup(_world, _field, _player, _vegetation, _clock, _stage,
		_main._allocate_animal_identity, _wolf_roster)
	_probe.animal_died.connect(_main._on_fauna_died)
	_probe.animal_created.connect(_main._on_fauna_created)
	var feet: Vector3 = _anchors["rabbit"]
	_reject_spawn("wolf", feet, "species")
	_reject_spawn("rabbit", Vector3.INF, "bounds")
	_reject_spawn("rabbit", feet + Vector3.UP * 0.2, "ground")
	var foreign_biome: Vector2i = _non_temperate_column()
	if not _check(foreign_biome.x >= 0, "gerador oferece coluna fora do bioma permitido", foreign_biome):
		return false
	_reject_spawn("rabbit", Vector3(foreign_biome.x + 0.5, 1.02, foreign_biome.y + 0.5), "biome")
	var original_player: Vector3 = _player.position3()
	_player.feet_to_spawn(feet + Vector3(0.0, 0.0, 4.0))
	_reject_spawn("rabbit", feet, "player_distance")
	var column: Dictionary = {}
	for y: int in range(floori(feet.y), VoxelConfig.CHUNK_SIZE_Y):
		var cell := Vector3i(floori(feet.x), y, floori(feet.z))
		column[cell] = _world.get_block(cell)
		_world.set_block(cell, BlockDefs.Block.AIR)
	_player.feet_to_spawn(feet + Vector3.UP * 34.0)
	_check(_world.line_of_sight(_player.eye_position(), feet + Vector3.UP * 0.275)
		and _player.position3().distance_to(feet) >= Fauna.PLAYER_DISTANCE,
		"premissa LOS visivel fora do raio proibido", _player.position3().distance_to(feet))
	_reject_spawn("rabbit", feet, "player_los")
	for cell: Vector3i in column:
		_world.set_block(cell, int(column[cell]))
	_player.feet_to_spawn(original_player)
	var obstacle := Vector3i(floori(feet.x), floori(feet.y), floori(feet.z))
	var original: int = _world.get_block(obstacle)
	_world.set_block(obstacle, BlockDefs.Block.WOOD)
	_reject_spawn("rabbit", feet, "solid")
	_world.set_block(obstacle, BlockDefs.Block.WATER)
	_reject_spawn("rabbit", feet, "water")
	_world.set_block(obstacle, original)
	var wolf: Wolf = _new_wolf(feet)
	wolf.body.setup(_world, feet, wolf.body.dims)
	_test_wolves.assign([wolf])
	_reject_spawn("rabbit", feet, "occupied")
	_test_wolves.clear()
	wolf.free()
	var rabbit: Herbivore = _probe.spawn_at("rabbit", feet, _main._allocate_animal_identity())
	var deer: Herbivore = _probe.spawn_at("deer", _anchors["deer"], _main._allocate_animal_identity())
	if not _check(rabbit != null and deer != null, "spawn_at aceita pontos gerados validos", _probe.diagnostics()):
		return false
	var prior: int = int(_probe.diagnostics()["refusals_since_load"].get("identity", 0))
	var duplicate: Herbivore = _probe.spawn_at("deer", _anchors["deer"], rabbit.identity)
	_check(duplicate == null and int(_probe.diagnostics()["refusals_since_load"].get("identity", 0)) == prior + 1,
		"identidade repetida recusada", _probe.diagnostics())
	_reject_spawn("rabbit", feet, "occupied")
	_check(_probe.animals.size() == 2 and _probe.animal_died.is_connected(_main._on_fauna_died),
		"fixture de persistencia conserva handlers Main reais", _probe.diagnostics())
	return true


func _reject_spawn(kind: String, feet: Vector3, reason: String) -> void:
	var before: int = int(_probe.diagnostics()["refusals_since_load"].get(reason, 0))
	var result: Herbivore = _probe.spawn_at(kind, feet, _main._allocate_animal_identity())
	var after: int = int(_probe.diagnostics()["refusals_since_load"].get(reason, 0))
	_check(result == null and after == before + 1, "spawn_at recusa " + reason,
		{"antes": before, "depois": after, "recusas": _probe.diagnostics()["refusals_since_load"]})


## A mesa do que é mastigável mora em `Vegetation.COMIDA` desde que a 33 alargou a flora, e sem esta
## checagem a largura dela é **hipótese**: o predado já foi `Herbivore._edible` lendo cinco espécies
## quando o campo tinha dez, e nada no código obriga a lista a acompanhar o censo. As quatro dentes
## abaixo são cada uma uma pergunta diferente — a forma da tabela, o que fica **fora** dela, se a
## folha alargada tem onde o bicho pisar, e se ela vira refeição **pela porta da fauna**.
##
## A terceira dente exige **ao menos uma** das quatro alargadas e não as quatro, por número lido e não
## por comodidade: a pauta 33 mede `flor_roxa` com **8** colunas aptas e a taipa com **12** vagas no
## portador, então "as quatro nascem no boot" fecharia verde numa árvore em que a espécie existe e
## murcha antes de ser amostrada — é a régua errada do **#44**, a que passa quando nada foi medido.
## O censo por nome vai junto para o leitor ver **qual** caiu sem re-correr nada.
func _test_food_set() -> bool:
	var nomes: PackedStringArray = Vegetation.SP_NOMES
	var marcadas: Dictionary = {}
	var duplicadas: int = 0
	var fora_da_faixa: int = 0
	var rotulos: Array[String] = []
	for id: int in Vegetation.COMIDA:
		if id < Vegetation.V_CAPIM or id >= Vegetation.SP_COUNT:
			fora_da_faixa += 1
			continue
		if marcadas.has(id):
			duplicadas += 1
		marcadas[id] = true
		rotulos.append(nomes[id])
	_check(Vegetation.COMIDA.size() == 6 and duplicadas == 0 and fora_da_faixa == 0
		and Vegetation.e_comida(Vegetation.V_CAPIM) and Vegetation.e_comida(Vegetation.V_SAMAMBAIA),
		"mesa de comida tem seis folhas distintas dentro do censo",
		{"tamanho": Vegetation.COMIDA.size(), "distintas": marcadas.size(),
			"duplicadas": duplicadas, "fora_da_faixa": fora_da_faixa, "folhas": rotulos})

	var ditas: Array[String] = []
	var estranhas: Array[String] = []
	for id: int in range(Vegetation.SP_COUNT):
		if not Vegetation.e_comida(id):
			continue
		ditas.append(nomes[id])
		if not (id in Vegetation.COMIDA):
			estranhas.append(nomes[id])
	var vazaram: Array[String] = []
	for id: int in [Vegetation.V_NADA, Vegetation.V_JUNCO, Vegetation.V_MUSSO,
			Vegetation.V_COGUMELO, Vegetation.V_NENUFAR]:
		if Vegetation.e_comida(id):
			vazaram.append(nomes[id])
	_check(ditas.size() == Vegetation.COMIDA.size() and estranhas.is_empty() and vazaram.is_empty(),
		"ripario, tapete e fungo ficam fora da mesa de comida",
		{"pelo_predicado": ditas, "fora_da_mesa": estranhas, "vazaram": vazaram})

	var eleita: Vector2i = Vector2i(-1, -1)
	var eleita_nome: String = ""
	var colunas: Dictionary = {}
	for sp: int in [Vegetation.V_FLOR_VERM, Vegetation.V_FLOR_AMAR,
			Vegetation.V_FLOR_ROXA, Vegetation.V_TAIPA]:
		var cell: Vector2i = _find_plant(sp, "rabbit")
		colunas[nomes[sp]] = cell
		if eleita.x < 0 and cell.x >= 0:
			eleita = cell
			eleita_nome = nomes[sp]
	if not _check(eleita.x >= 0,
			"ao menos uma folha alargada tem coluna seca onde o bicho pisa",
			{"colunas": colunas, "censo": _censo_por_nome()}):
		return false

	var feet: Vector3 = Herbivore.ground_feet(_world, _vegetation, eleita.x, eleita.y)
	_park_player(feet)
	var rabbit: Herbivore = _new_herbivore("rabbit", feet)
	rabbit.body.move_and_collide(0.0)
	var antes_fome: float = rabbit.hunger
	var antes_colheita: int = int(_vegetation.stats()["colher_fauna"])
	_herb_tick(rabbit)
	_check(rabbit.intent == "graze" and rabbit.grazed == 1
		and int(_vegetation.stats()["colher_fauna"]) == antes_colheita + 1
		and is_equal_approx(rabbit.hunger, antes_fome + 0.0025 * DT - 0.28)
		and _vegetation.species_at(eleita.x + eleita.y * _vegetation.grid_w()) == Vegetation.V_NADA,
		"folha alargada vira refeicao pela porta da fauna",
		{"especie": eleita_nome, "coluna": eleita, "ground": rabbit.body.on_ground,
			"water": rabbit.body.in_water, "antes": antes_fome, "depois": rabbit.hunger,
			"colher_fauna": int(_vegetation.stats()["colher_fauna"]), "censo": _censo_por_nome()})
	return true


func _censo_por_nome() -> Dictionary:
	var vivos: Array[int] = _vegetation.census()
	var out: Dictionary = {}
	for sp: int in range(Vegetation.SP_COUNT):
		out[Vegetation.SP_NOMES[sp]] = vivos[sp]
	return out


func _test_grazing() -> bool:
	for kind: String in ["rabbit", "deer"]:
		var cell: Vector2i = _find_plant(Vegetation.V_CAPIM, kind)
		if not _check(cell.x >= 0, "capim gerado acessivel para " + kind, cell):
			return false
		var feet: Vector3 = Herbivore.ground_feet(_world, _vegetation, cell.x, cell.y)
		_park_player(feet)
		var animal: Herbivore = _new_herbivore(kind, feet)
		animal.body.move_and_collide(0.0)
		var before_hunger: float = animal.hunger
		var before_live: int = _vegetation.live_total()
		var before_harvest: int = int(_vegetation.stats()["colher_fauna"])
		var rate: float = 0.0018 if kind == "deer" else 0.0025
		var meal: float = 0.2 if kind == "deer" else 0.28
		_check(animal.body.on_ground and not animal.body.in_water,
			"premissa fisica de pasto " + kind, {"ground": animal.body.on_ground, "water": animal.body.in_water})
		_herb_tick(animal)
		_check(animal.intent == "graze" and animal.decisions == 1 and animal.grazed == 1,
			"sim_step decide e pasta " + kind, animal.debug_line())
		_check(_vegetation.species_at(cell.x + cell.y * _vegetation.grid_w()) == Vegetation.V_NADA
			and _vegetation.live_total() == before_live - 1
			and int(_vegetation.stats()["colher_fauna"]) == before_harvest + 1,
			"colher de fauna remove exatamente uma planta " + kind, _vegetation.stats())
		_check(is_equal_approx(animal.hunger, before_hunger + rate * DT - meal),
			"pasto reduz fome na quantidade da especie " + kind, {"antes": before_hunger, "depois": animal.hunger})
		for step: int in 10:
			_herb_tick(animal)
		_check(animal.grazed == 1 and int(_vegetation.stats()["colher_fauna"]) == before_harvest + 1
			and not _world.aabb_hits_solid(animal.body_aabb()),
			"mesma planta nao alimenta duas vezes " + kind, animal.debug_line())
	return true


func _test_nonfood() -> bool:
	var cell: Vector2i = _find_plant(Vegetation.V_MUSSO, "rabbit")
	if not _check(cell.x >= 0, "musso gerado seco e acessivel nao e comida", cell):
		return false
	for z: int in range(cell.y - Herbivore.FORAGE_RADIUS, cell.y + Herbivore.FORAGE_RADIUS + 1):
		for x: int in range(cell.x - Herbivore.FORAGE_RADIUS, cell.x + Herbivore.FORAGE_RADIUS + 1):
			if not _vegetation.in_bounds(x, z):
				continue
			var species: int = _vegetation.species_at(x + z * _vegetation.grid_w())
			if Vegetation.e_comida(species):
				_vegetation.colher(x, z, Vegetation.COLHER_SRC_SONDA)
	var feet: Vector3 = Herbivore.ground_feet(_world, _vegetation, cell.x, cell.y)
	_park_player(feet)
	var rabbit: Herbivore = _new_herbivore("rabbit", feet)
	var hunger: float = rabbit.hunger
	var harvested: int = int(_vegetation.stats()["colher_fauna"])
	for step: int in 20:
		_herb_tick(rabbit)
	_check(rabbit.grazed == 0 and is_equal_approx(rabbit.hunger, hunger + 20.0 * DT * 0.0025),
		"nao comida nao sacia por sim_step", rabbit.debug_line())
	_check(_vegetation.species_at(cell.x + cell.y * _vegetation.grid_w()) == Vegetation.V_MUSSO
		and int(_vegetation.stats()["colher_fauna"]) == harvested,
		"musso preservado sem colheita de fauna", _vegetation.stats()["colher_fauna"])
	return true


func _test_flee() -> bool:
	var cell: Vector2i = _find_plant(Vegetation.V_CAPIM, "rabbit", true)
	if not _check(cell.x >= 0, "pasto gerado com caminho de fuga apoiado", cell):
		return false
	var feet: Vector3 = Herbivore.ground_feet(_world, _vegetation, cell.x, cell.y)
	_park_player(feet)
	var wolf: Wolf = _new_wolf(feet - Vector3(2.0, 0.0, 0.0))
	_test_wolves.assign([wolf])
	var rabbit: Herbivore = _new_herbivore("rabbit", feet)
	var initial: Dictionary = rabbit.state_dict()
	var before_distance: float = rabbit.center().distance_to(wolf.center())
	_herb_tick(rabbit)
	_check(wolf.alive and rabbit.intent == "flee" and rabbit.grazed == 0,
		"lobo vivo tem prioridade sobre pasto", rabbit.debug_line())
	_check(_vegetation.species_at(cell.x + cell.y * _vegetation.grid_w()) == Vegetation.V_CAPIM
		and rabbit.hunger > float(initial["hunger"]), "fuga conserva comida e nao sacia", rabbit.hunger)
	_check(rabbit.center().distance_to(wolf.center()) > before_distance
		and rabbit.body.feet_pos.distance_to(feet) > 0.0,
		"fisica executa deslocamento para longe", {"antes": before_distance, "depois": rabbit.center().distance_to(wolf.center())})
	wolf.take_damage(wolf.max_hp(), 99, wolf.center())
	rabbit.load_state(initial)
	_herb_tick(rabbit)
	_check(not wolf.alive and rabbit.intent == "graze" and rabbit.grazed == 1,
		"mesmo provedor ignora lobo morto e permite pasto", rabbit.debug_line())
	_test_wolves.clear()
	return true


func _test_arena() -> bool:
	# Arena explicita isola combate; estes animais nao sao apresentados como spawn seguro.
	for z: int in range(24, 48):
		for x: int in range(24, 56):
			_vegetation.colher(x, z, Vegetation.COLHER_SRC_SONDA)
			_world.set_block(Vector3i(x, ARENA_Y, z), BlockDefs.Block.GRASS)
			for y: int in range(ARENA_Y + 1, VoxelConfig.CHUNK_SIZE_Y):
				_world.set_block(Vector3i(x, y, z), BlockDefs.Block.AIR)
	_park_player(_arena_feet(35.5))
	var body := VoxelBody.new()
	body.setup(_world, _arena_feet(35.5), Herbivore.dimensions_for("deer"))
	body.move_and_collide(0.0)
	_check(body.on_ground and not body.in_water and not _world.aabb_hits_solid(body.aabb()),
		"arena por set_block tem apoio seco livre", {"feet": body.feet_pos, "ground": body.on_ground, "water": body.in_water})
	_check(_player.position3().distance_to(body.center()) > 30.0,
		"jogador fora da percepcao do combate", _player.position3().distance_to(body.center()))
	return true


func _test_predator() -> bool:
	var prey: Herbivore = _new_herbivore("deer", _arena_feet(36.44))
	var wolf: Wolf = _new_wolf(_arena_feet(31.5))
	_test_prey.assign([prey])
	var original_hp: float = prey.hp
	var original_feet: Vector3 = wolf.body.feet_pos
	var distance: float = wolf.center().distance_to(prey.center())
	_check(wolf.is_adult() and wolf.hunger > 0.6 and distance > Wolf.BITE_RANGE and distance < 24.0,
		"premissa adulto faminto e presa fora de alcance", {"hunger": wolf.hunger, "distance": distance, "phase": wolf.phase})
	_wolf_tick(wolf)
	_check(wolf.intent == "hunt_prey", "sim_step escolhe caca de herbivoro", wolf.debug_line())
	_check(prey.hp == original_hp and wolf.prey_bites == 0,
		"fora do alcance nao causa dano", {"hp": prey.hp, "bites": wolf.prey_bites})
	_check(wolf.body.feet_pos.x > original_feet.x,
		"fisica do cacador aproxima corpo real", {"antes": original_feet, "depois": wolf.body.feet_pos})
	wolf.body.setup(_world, _arena_feet(34.60), wolf.body.dims)
	wolf.body.velocity = Vector3.ZERO
	for y: int in range(ARENA_Y + 1, ARENA_Y + 4):
		_world.set_block(Vector3i(35, y, 35), BlockDefs.Block.STONE)
	distance = wolf.center().distance_to(prey.center())
	_check(distance < Wolf.BITE_RANGE and not _world.line_of_sight(wolf.center(), prey.center())
		and not _world.aabb_hits_solid(wolf.body_aabb()) and not _world.aabb_hits_solid(prey.body_aabb()),
		"parede separa corpos ao alcance sem embuti-los", distance)
	_wolf_tick(wolf)
	_check(wolf.intent == "hunt_prey" and prey.hp == original_hp and wolf.prey_bites == 0,
		"alvo ja percebido nao e mordido atraves da parede", {"intent": wolf.intent, "hp": prey.hp, "bites": wolf.prey_bites})
	for y: int in range(ARENA_Y + 1, ARENA_Y + 4):
		_world.set_block(Vector3i(35, y, 35), BlockDefs.Block.AIR)
	_wolf_tick(wolf)
	var bite_time: float = _elapsed
	_check(wolf.prey_bites == 1 and is_equal_approx(prey.hp, original_hp - wolf.bite_damage()),
		"retirar parede libera dano real", {"hp": prey.hp, "bites": wolf.prey_bites})
	# Alvo estacionario separa cooldown de knockback; o cacador integra fisica em todo tick.
	for step: int in 21:
		_wolf_tick(wolf)
	_check(wolf.center().distance_to(prey.center()) < Wolf.BITE_RANGE and wolf.prey_bites == 1,
		"cooldown impede repeticao com alvo ainda ao alcance", {"dt": _elapsed - bite_time, "bites": wolf.prey_bites})
	for step: int in 3:
		_wolf_tick(wolf)
	_check(wolf.prey_bites == 2 and is_equal_approx(prey.hp, original_hp - 2.0 * wolf.bite_damage())
		and _elapsed - bite_time >= Wolf.BITE_COOLDOWN,
		"cooldown vencido libera segunda mordida", {"dt": _elapsed - bite_time, "hp": prey.hp, "bites": wolf.prey_bites})
	var before_physics: Vector3 = prey.body.feet_pos
	prey._physics_process(PHYSICS_DT)
	_check(prey.body.feet_pos != before_physics, "knockback da presa integra fisica real", {
		"antes": before_physics, "depois": prey.body.feet_pos})
	_test_prey.clear()
	return true


func _test_cub() -> bool:
	var prey: Herbivore = _new_herbivore("rabbit", _arena_feet(35.5))
	var cub: Wolf = _new_wolf(_arena_feet(34.2), true)
	_test_prey.assign([prey])
	_check(cub.phase == Wolf.Phase.CUB and cub.hunger > 0.6
		and cub.center().distance_to(prey.center()) < Wolf.BITE_RANGE,
		"filhote faminto inicia junto da presa visivel", {"phase": cub.phase, "distance": cub.center().distance_to(prey.center())})
	var never_hunts: bool = true
	for step: int in 20:
		_wolf_tick(cub)
		prey._physics_process(DT)
		never_hunts = never_hunts and cub.intent != "hunt_prey" and cub.intent != "hunt"
	_check(never_hunts and cub.prey_bites == 0 and prey.hp == prey.max_hp(),
		"filhote nao seleciona caca nem morde em sim_step", {"never_hunts": never_hunts, "hp": prey.hp, "bites": cub.prey_bites})
	_check(cub.phase == Wolf.Phase.CUB and cub.age_ticks == 20,
		"premissa filhote permanece durante toda janela", {"phase": cub.phase, "age": cub.age_ticks})
	_test_prey.clear()
	return true


func _test_carcass() -> bool:
	var prey: Herbivore = _new_herbivore("rabbit", _arena_feet(35.5))
	var wolf: Wolf = _new_wolf(_arena_feet(34.2))
	_test_prey.assign([prey])
	var inventory_before: Array[int] = _loot_vector()
	var previous_hunger: float = wolf.hunger
	var steps: int = 0
	for step: int in 50:
		previous_hunger = wolf.hunger
		_wolf_tick(wolf)
		steps += 1
		if not prey.alive:
			break
	if not _check(not prey.alive and wolf.kills == 1 and wolf.prey_bites == 2,
		"caca real mata coelho dentro de janela limitada", {"steps": steps, "kills": wolf.kills, "hp": prey.hp, "bites": wolf.prey_bites}):
		return false
	_check(wolf.hunger >= previous_hunger and wolf.carcass_eaten == 0.0 and prey.corpse_remaining == 1.0,
		"matar por si so nao alimenta", {"antes": previous_hunger, "depois": wolf.hunger, "remaining": prey.corpse_remaining})
	_check(_loot_vector() == inventory_before and prey.last_attacker == wolf.identity + 2,
		"morte por predador nao concede loot ao jogador", {"loot": _loot_vector(), "attacker": prey.last_attacker})
	var before_meal: float = wolf.hunger
	_wolf_tick(wolf)
	_check(is_equal_approx(wolf.hunger, before_meal + DT * 0.006 - 0.25)
		and wolf.carcass_eaten == 0.25 and prey.corpse_remaining == 0.75,
		"sim_step consome porcao finita da carcaca", {"hunger": wolf.hunger, "eaten": wolf.carcass_eaten, "remaining": prey.corpse_remaining})
	for step: int in 5:
		_wolf_tick(wolf)
	_check(wolf.carcass_eaten == 0.25 and prey.corpse_remaining == 0.75,
		"intervalo de refeicao impede consumo a cada tick", {"ticks": 5, "eaten": wolf.carcass_eaten})
	for step: int in 16:
		_wolf_tick(wolf)
	_check(wolf.carcass_eaten == 0.5 and prey.corpse_remaining == 0.5 and wolf.hunger < 0.6
		and wolf.intent != "hunt_prey", "apos um segundo outra porcao sacia e interrompe caca", {
		"ticks_desde_refeicao": 21, "eaten": wolf.carcass_eaten, "hunger": wolf.hunger,
		"remaining": prey.corpse_remaining, "intent": wolf.intent})
	var total_eaten: float = wolf.carcass_eaten
	for diner: int in 2:
		var other: Wolf = _new_wolf(_arena_feet(34.2))
		_wolf_tick(other)
		total_eaten += other.carcass_eaten
	_check(total_eaten == Herbivore.carcass_for("rabbit") and prey.corpse_remaining == 0.0
		and prey.finished(), "varios cacadores nao multiplicam o recurso", {"total_eaten": total_eaten, "remaining": prey.corpse_remaining})
	var late: Wolf = _new_wolf(_arena_feet(34.2))
	var late_hunger: float = late.hunger
	_wolf_tick(late)
	_check(late.carcass_eaten == 0.0 and late.hunger >= late_hunger and prey.consume_carcass(1.0) == 0.0,
		"carcaca esgotada nao recompensa outro consumidor", {"hunger": late.hunger, "eaten": late.carcass_eaten, "remaining": prey.corpse_remaining})
	_test_prey.clear()
	return true


func _test_loot() -> bool:
	_player.inv.from_dict({})
	for kind: String in ["rabbit", "deer", "wolf"]:
		var foreign: AnimalBase = _loot_animal(kind)
		var before: Array[int] = _loot_vector()
		var granted: int = _main._loot_granted
		foreign.call("take_damage", 100.0, 99, foreign.center())
		_check(not foreign.alive and _loot_vector() == before and _main._loot_granted == granted,
			"Main nao paga morte de outro ator " + kind, {"loot": _loot_vector(), "attacker": foreign.last_attacker})
		_player.attacked.emit(foreign, 100.0)
		_check(_loot_vector() == before and foreign.last_attacker == 99,
			"golpe tardio nao rouba credito " + kind, {"loot": _loot_vector(), "attacker": foreign.last_attacker})
		var animal: AnimalBase = _loot_animal(kind)
		var refused: int = _main._loot_refused
		var expected: Array[int] = before.duplicate()
		var meat: int = 3 if kind == "deer" else (2 if kind == "wolf" else 1)
		expected[0] += meat
		var head_index: int = 1 if kind == "wolf" else (2 if kind == "rabbit" else 3)
		expected[head_index] += 1
		_player.attacked.emit(animal, 100.0)
		_check(not animal.alive and animal.last_attacker == Wolf.ACTOR_PLAYER,
			"ataque real passa pelo Main e mata " + kind, {"alive": animal.alive, "attacker": animal.last_attacker})
		_check(_loot_vector() == expected, "carne e uma unica cabeca correta " + kind,
			{"observado": _loot_vector(), "esperado": expected})
		_check(_main._loot_granted == granted + meat + 1 and _main._loot_refused == refused,
			"contadores de loot aceito " + kind, {"granted": _main._loot_granted, "refused": _main._loot_refused})
		_player.attacked.emit(animal, 100.0)
		_player.attacked.emit(animal, 100.0)
		_check(_loot_vector() == expected and _main._loot_granted == granted + meat + 1
			and (not animal is Herbivore or (animal as Herbivore).corpse_remaining == 0.0),
			"morte paga uma vez e nao duplica carcaca " + kind, {"loot": _loot_vector(), "granted": _main._loot_granted})
	_player.inv.from_dict({})
	var capacity: int = Inventory.SLOTS * BlockDefs.stack_max(BlockDefs.Block.STONE)
	var remainder: int = _player.inv.add(BlockDefs.Block.STONE, capacity)
	_check(remainder == 0 and _player.inv.item_count() == capacity
		and _player.inv.space_for(BlockDefs.Block.MEAT, 1) == 0,
		"premissa bolsa cheia pela API real", {"items": _player.inv.item_count(), "capacity": capacity, "remainder": remainder})
	for kind: String in ["rabbit", "deer", "wolf"]:
		var animal: AnimalBase = _loot_animal(kind)
		var granted: int = _main._loot_granted
		var refused: int = _main._loot_refused
		var drops: int = 4 if kind == "deer" else (3 if kind == "wolf" else 2)
		_player.attacked.emit(animal, 100.0)
		_check(_player.inv.item_count() == capacity and _loot_vector() == [0, 0, 0, 0],
			"bolsa cheia nao inventa itens " + kind, {"items": _player.inv.item_count(), "loot": _loot_vector()})
		_check(_main._loot_granted == granted and _main._loot_refused == refused + drops,
			"Main conta toda recusa inclusive cabeca " + kind, {"antes": refused, "depois": _main._loot_refused, "drops": drops})
		_player.attacked.emit(animal, 100.0)
		_check(_main._loot_refused == refused + drops, "recusa nao repete no cadaver " + kind, _main._loot_refused)
	_player.inv.from_dict({})
	return true


func _test_hash() -> bool:
	var herbivore: Herbivore = _main.fauna.animals[0]
	var wolf: Wolf = _new_wolf(_arena_feet(34.2))
	_main.wolves.append(wolf)
	var base: String = _main.state_hash()
	_check(base == TickJournal.state_hash(_clock.tick, _world, _field, _main.animals_roster())
		and base != TickJournal.state_hash(_clock.tick, _world, _field, _main.wolves),
		"Main usa roster misto incluindo herbivoros vivos", {"hash": base, "roster": _main.animals_roster().size()})
	herbivore.mind.reinforce("food_near_home", 0.5, "perception", _clock.tick)
	var believed: String = _main.state_hash()
	_check(believed != base, "crenca de herbivoro vivo participa do hash", {
		"antes": base, "depois": believed, "belief": herbivore.mind.belief("food_near_home")})
	# Perturbar so a projecao separa intencao de tick, posicao, crenca e Eter.
	var intent_before: String = herbivore.intent
	herbivore.intent = "rest" if intent_before == "flee" else "flee"
	var intended: String = _main.state_hash()
	_check(intended != believed, "intencao viva participa sem outra mutacao", {
		"antes": believed, "depois": intended, "intent": herbivore.intent})
	herbivore.intent = intent_before
	_check(_main.state_hash() == believed, "restaurar intencao restaura hash", _main.state_hash())
	herbivore.take_damage(herbivore.max_hp(), 99, herbivore.center())
	var living: Array[AnimalBase] = []
	for animal: AnimalBase in _main.animals_roster():
		if animal.alive:
			living.append(animal)
	var dead: String = _main.state_hash()
	_check(not herbivore.alive and dead == TickJournal.state_hash(_clock.tick, _world, _field, living),
		"herbivoro morto equivale a ausencia com mesmo Eter", {"hash": dead, "living": living.size()})
	herbivore.mind.reinforce("food_near_home", 0.2, "perception", _clock.tick)
	_check(_main.state_hash() == dead, "crenca morta nao participa", _main.state_hash())
	wolf.take_damage(wolf.max_hp(), 99, wolf.center())
	living.erase(wolf)
	_check(_main.state_hash() == TickJournal.state_hash(_clock.tick, _world, _field, living),
		"lobo morto tambem excluido do roster misto", {"alive": wolf.alive, "hash": _main.state_hash()})
	return true


func _test_state() -> bool:
	var rabbit: Herbivore = _probe.animals[0]
	var deer: Herbivore = _probe.animals[1]
	_check(rabbit.species == "rabbit" and deer.species == "deer" and rabbit.alive and deer.alive,
		"estado parte de dois spawns aceitos", _probe.diagnostics())
	rabbit.take_damage(rabbit.max_hp(), 99, rabbit.center())
	var consumed: float = rabbit.consume_carcass(1.0)
	_probe.sim_step(DT, _elapsed)
	var retired: Dictionary = _probe.diagnostics()
	_check(consumed == 1.0 and _probe.animals.size() == 1 and rabbit.is_queued_for_deletion()
		and retired["pending"].size() == 1 and int(retired["retired_since_load"]) == 1,
		"esgotamento real apos morte cria fila de reposicao", retired)
	_check(is_equal_approx(float(retired["pending"][0]["ready_at"]) - float(retired["time"]), Fauna.RESPAWN_SECONDS),
		"reposicao marcada para 60 segundos depois", retired["pending"])
	deer.take_damage(deer.max_hp(), 99, deer.center())
	var portion: float = deer.consume_carcass(0.25)
	var saved: Dictionary = _probe.state_dict()
	_check(portion == 0.25 and deer.corpse_remaining == 1.75 and _probe.valid_state(saved),
		"save real inclui resto de carcaca e fila validos", saved)
	var parser := JSON.new()
	var text: String = JSON.stringify(saved)
	var error: Error = parser.parse(text)
	if not _check(error == OK and parser.data is Dictionary, "JSON roundtrip em memoria sem slot alpha", {
		"error": error, "bytes": text.to_utf8_buffer().size()}):
		return false
	var decoded: Dictionary = parser.data
	_check(_probe.valid_state(decoded), "validador aceita numeros vindos de JSON", decoded)
	var old_id: int = deer.get_instance_id()
	_probe.load_state(decoded)
	if not _check(_probe.animals.size() == 1 and _probe.animals[0].get_instance_id() != old_id
		and deer.is_queued_for_deletion(), "load valido substitui nos somente apos validacao", _probe.diagnostics()):
		return false
	var loaded: Herbivore = _probe.animals[0]
	_check(loaded.corpse_remaining == 1.75 and loaded.corpse_timer == Herbivore.CORPSE_SECONDS
		and loaded.identity == deer.identity and not loaded.alive,
		"recurso restante nao regenera no load", loaded.state_dict())
	var expected: Dictionary = decoded.duplicate(true)
	for entry: Dictionary in expected["animals"]:
		for belief: Dictionary in entry["mind"]["beliefs"].values():
			belief["source"] = "loaded"
	_check(JSON.parse_string(JSON.stringify(_probe.state_dict())) == expected
		and decoded["animals"][0]["mind"]["beliefs"]["danger_from_actor_99"]["source"] == "perception",
		"JSON preserva estado e restaura proveniencia loaded da mente", _probe.state_dict())
	_check(_probe.animal_died.is_connected(_main._on_fauna_died)
		and loaded.died.is_connected(_probe._on_animal_died),
		"estado recarregado mantem encadeamento de morte para Main", loaded.died.get_connections())
	return true


func _test_invalid_state() -> bool:
	var pristine: Dictionary = _probe.state_dict()
	var original: Herbivore = _probe.animals[0]
	var granted: int = _main._loot_granted
	var refused: int = _main._loot_refused
	for corruption: String in CORRUPTIONS:
		var bad: Dictionary = pristine.duplicate(true)
		match corruption:
			"duplicate":
				bad["queue"].clear()
				bad["animals"].append(bad["animals"][0].duplicate(true))
			"nan":
				bad["animals"][0]["hunger"] = NAN
			"infinity":
				bad["animals"][0]["feet"][0] = INF
			"corpse":
				bad["animals"][0]["corpse_remaining"] = -0.1
			"mind":
				bad["animals"][0]["mind"]["identity"] = original.identity + 1
			"belief":
				bad["animals"][0]["mind"]["beliefs"]["invalid"] = {
					"confidence": 2.0, "source": "perception", "visto_em": 0, "vezes": 1}
			"queue_species":
				bad["queue"][0]["species"] = "wolf"
			"queue_time":
				bad["queue"][0]["ready_at"] = float(pristine["time"]) + Fauna.RESPAWN_SECONDS + 1.0
			"version":
				bad["version"] = 999
			"velocity":
				bad["animals"][0]["velocity"] = [0.0, 0.0]
		_check(not _probe.valid_state(bad), "estado corrupto recusado: " + corruption, bad)
		_probe.load_state(bad)
		_check(_probe.state_dict() == pristine, "recusa conserva estado e fila: " + corruption, _probe.state_dict())
		_check(_probe.animals.size() == 1 and _probe.animals[0] == original
			and not original.is_queued_for_deletion() and original.visible,
			"recusa antes de destruir ou esconder nos: " + corruption, {
			"instance": original.get_instance_id(), "queued": original.is_queued_for_deletion(), "visible": original.visible})
		_check(_main._loot_granted == granted and _main._loot_refused == refused,
			"load rejeitado nao dispara loot: " + corruption, {"granted": _main._loot_granted, "refused": _main._loot_refused})
	return true


func _test_respawn_legacy() -> bool:
	var loaded: Herbivore = _probe.animals[0]
	var portion: float = loaded.consume_carcass(0.25)
	_check(portion == 0.25 and loaded.corpse_remaining == 1.5,
		"consumo continua do resto serializado", loaded.corpse_remaining)
	var before: Dictionary = _probe.diagnostics()
	_probe.sim_step(Fauna.RESPAWN_SECONDS - 0.01, _elapsed)
	var waiting: Dictionary = _probe.diagnostics()
	_check(_probe.animals.is_empty() and waiting["pending"].size() == 2
		and int(waiting["samples"]) == int(before["samples"]),
		"cadaver expira mas primeira reposicao nao ocorre antes do prazo", waiting)
	_probe.sim_step(0.02, _elapsed)
	var due: Dictionary = _probe.diagnostics()
	var sampled: int = int(due["samples"]) - int(waiting["samples"])
	_check(sampled > 0 and sampled <= Fauna.SPAWN_SAMPLES
		and int(due["population"]) + due["pending"].size() == 2,
		"vencimento tenta uma reposicao e preserva eventual retry", due)
	_check(_probe.valid_state({}), "save antigo sem fauna e entrada valida", {})
	_probe.load_state({})
	_probe.boot()
	_probe.sim_step(DT, _elapsed)
	var empty: Dictionary = _probe.diagnostics()
	_check(_probe.animals.is_empty() and empty["pending"].is_empty() and int(empty["samples"]) == 0
		and bool(_probe.state_dict()["started"]), "save antigo vazio continua vazio apos boot e tick", empty)
	return true


func _test_budget() -> bool:
	_test_wolves.clear()
	_test_prey.clear()
	var rabbit: Herbivore = _new_herbivore("rabbit", _arena_feet(42.5))
	_park_player(rabbit.body.feet_pos)
	var pristine: Dictionary = rabbit.state_dict()
	for invalid_dt: float in [0.0, -1.0, INF, NAN]:
		rabbit.sim_step(invalid_dt, _elapsed)
	_check(rabbit.state_dict() == pristine, "dt invalido nao muda estado nem decisoes", rabbit.state_dict())
	var simulation_us: int = 0
	var physics_us: int = 0
	var worst_us: int = 0
	var max_delta: int = 0
	for step: int in 200:
		_clock.tick += 1
		_elapsed += DT
		var before: int = rabbit.decisions
		var started: int = Time.get_ticks_usec()
		rabbit.sim_step(DT, _elapsed)
		var measured: int = Time.get_ticks_usec() - started
		simulation_us += measured
		worst_us = maxi(worst_us, measured)
		max_delta = maxi(max_delta, rabbit.decisions - before)
		started = Time.get_ticks_usec()
		for frame: int in 3:
			rabbit._physics_process(PHYSICS_DT)
		physics_us += Time.get_ticks_usec() - started
	_check(rabbit.decisions == 20 and max_delta <= 1,
		"200 ticks produzem 20 decisoes e nunca catch-up ilimitado", {"decisions": rabbit.decisions, "max_delta": max_delta})
	_check(rabbit.body.feet_pos.is_finite() and not _world.aabb_hits_solid(rabbit.body_aabb()),
		"600 frames fisicos deixam corpo finito fora de solido", rabbit.body.feet_pos)
	print("fauna custo MEDIDO sem teto de maquina: ticks=200 physics_frames=600 sim_us=%d worst_sim_us=%d physics_us=%d decisions=%d" % [
		simulation_us, worst_us, physics_us, rabbit.decisions])
	return true


## A 30 decidiu que o campo renasce por semente e nao grava planta nenhuma, e essa decisao continua
## de pe. O que ela deixava fora era o FATO de ter sido comido: o bicho voltava com a fome gasta num
## campo inteiro de novo, que e o mandato 1 com rosto de save. Esta etapa cobra as tres pontas da
## cicatriz -- sai do colher, atravessa o JSON, sobrevive ao replantio na ordem certa.
func _test_pasto_sobrevive_ao_load() -> bool:
	var w: int = _vegetation.grid_w()
	var antes: Dictionary = _vegetation.stats()
	var cels: Array[Vector2i] = _cels_vivas(6)
	var indices: Array = []          # Array nao tipado: state_dict devolve Array liso
	var especie_antes: Array = []
	var voltas: Array = []
	var virou_nada: bool = true
	for cel: Vector2i in cels:
		var i: int = cel.x + cel.y * w
		especie_antes.append(_vegetation.species_at(i))
		voltas.append(_vegetation.colher(cel.x, cel.y, Vegetation.COLHER_SRC_FAUNA))
		indices.append(i)
		virou_nada = virou_nada and _vegetation.species_at(i) == Vegetation.V_NADA
	var marcas_1: Array = _scar_marcas(_scar_dict("state_dict"))
	var cobertas: bool = true        # igualdade nao vale: testes anteriores ja marcaram colunas
	for i: int in indices:
		cobertas = cobertas and marcas_1.has(i)
	var depois: Dictionary = _vegetation.stats()
	_check(cels.size() == 6 and voltas == especie_antes and virou_nada and cobertas
		and int(depois.get("pasto", -1)) == int(antes.get("pasto", -1)) + 6,
		"dente de fauna marca exatamente as colunas colhidas", {
		"colunas": indices, "especies": especie_antes, "voltas": voltas,
		"marcas": marcas_1.size(), "pasto": [antes.get("pasto", -1), depois.get("pasto", -1)]})
	_check(int(depois.get("colher_fauna", -1)) == int(antes.get("colher_fauna", -1)) + 6
		and int(depois.get("colhidas", -1)) == int(antes.get("colhidas", -1)) + 6
		and int(depois.get("mortas_pastos", -1)) == int(antes.get("mortas_pastos", -1)) + 6
		and int(depois.get("colher_sonda", -1)) == int(antes.get("colher_sonda", -1)),
		"colheita da fauna conta na origem, no total e na causa da morte", {
		"fauna": [antes.get("colher_fauna", -1), depois.get("colher_fauna", -1)],
		"colhidas": [antes.get("colhidas", -1), depois.get("colhidas", -1)],
		"mortas_pastos": [antes.get("mortas_pastos", -1), depois.get("mortas_pastos", -1)],
		"sonda": [antes.get("colher_sonda", -1), depois.get("colher_sonda", -1)]})
	var cicatriz: Dictionary = _scar_dict("state_dict")
	var esperadas: Array = _scar_marcas(cicatriz)
	_vegetation.clear()
	_vegetation.plantar_boot(_clock.tick)
	_check(_scar_marcas(_scar_dict("state_dict")).is_empty() and _cels_vivas(1).size() == 1,
		"replantio por semente sozinho perde o fato de ter sido comido", {
		"cicatriz": _scar_marcas(_scar_dict("state_dict")).size(), "vivas": _vegetation.live_total()})
	_scar_void("load_state", cicatriz)
	var marcas_4: Array = _scar_marcas(_scar_dict("state_dict"))
	_check(marcas_4 == esperadas and marcas_4.size() >= 6,
		"cicatriz sobrevive ao replantio quando volta do disco", {
		"esperadas": esperadas.size(), "lidas": marcas_4.size()})
	var alvos: Array[Vector2i] = _cels_vivas(6)
	var indices_vivos: Array = []
	for cel: Vector2i in alvos:
		indices_vivos.append(cel.x + cel.y * w)
	var vivas_antes: int = _vegetation.live_total()
	var mortas_antes: int = int(_vegetation.stats().get("mortas_pastos", -1))
	var pasto_antes: int = int(_vegetation.stats().get("pasto", -1))
	_scar_void("load_state", {"version": 1, "pasto": indices_vivos})
	var matou: bool = true
	for cel: Vector2i in alvos:
		matou = matou and _vegetation.species_at(cel.x + cel.y * w) == Vegetation.V_NADA
	var st5: Dictionary = _vegetation.stats()
	_check(alvos.size() == 6 and matou
		and int(st5.get("mortas_pastos", -1)) == mortas_antes + 6
		and int(st5.get("pasto", -1)) == pasto_antes + 6
		and _vegetation.live_total() == vivas_antes - 6,
		"importacao sobre coluna viva mata a planta e marca a cicatriz", {
		"colunas": indices_vivos, "mortas": [mortas_antes, st5.get("mortas_pastos", -1)],
		"pasto": [pasto_antes, st5.get("pasto", -1)], "vivas": [vivas_antes, _vegetation.live_total()]})
	var alvos2: Array[Vector2i] = _cels_vivas(6)
	var indices_json: Array = []
	for cel: Vector2i in alvos2:
		indices_json.append(cel.x + cel.y * w)
	var parser := JSON.new()
	var erro: Error = parser.parse(JSON.stringify({"version": 1, "pasto": indices_json}))
	var decoded: Variant = parser.data
	var dec: Array = decoded.get("pasto", []) if decoded is Dictionary else []
	# `Array ==` no 4.7 e rigido pelo tipo do elemento: o disco devolve float e a igualdade profunda
	# contra o array de int sai falsa, embora cada elemento comparado solto seja igual. Medido em
	# docs/evidence/fauna-pasto-load-31/_p31_json_eq2.gd (int_vs_float=false, float_vs_float=true, el_direto=true). O que o save
	# carrega e o numero da coluna, nao a etiqueta do numero, entao a checagem compara valores.
	var dec_int: Array = []
	for v: Variant in dec:
		dec_int.append(int(v))
	_check(erro == OK and decoded is Dictionary and dec_int == indices_json and dec.size() == 6
		and (dec[0] is float) and _scar_bool("valid_state", decoded),
		"cicatriz passa pelo JSON do disco vinda de numeros flutuantes", {
		"error": erro, "tipos": typeof(dec[0]) if dec.size() > 0 else -1,
		"lidas": dec.size(), "bruta": dec == indices_json, "valores": dec_int == indices_json,
		"aceita": _scar_bool("valid_state", decoded)})
	_vegetation.clear()
	_vegetation.plantar_boot(_clock.tick)
	_scar_void("load_state", decoded)
	var marcas_7: Array = _scar_marcas(_scar_dict("state_dict"))
	_check(marcas_7 == indices_json and marcas_7.size() == 6,
		"JSON do disco re marca a cicatriz inteira depois do replantio", {
		"esperadas": indices_json, "lidas": marcas_7})
	var bruto: String = FileAccess.get_file_as_string("res://src/main.gd")
	var i_clear: int = bruto.find("\t\tvegetation.clear()")
	var i_boot: int = bruto.find("\t\tvegetation.plantar_boot(", maxi(i_clear, 0))
	var i_load: int = bruto.find("\t\tvegetation.load_state(", maxi(i_boot, 0))
	_check(i_clear >= 0 and i_boot > i_clear and i_load > i_boot,
		"cicatriz importa depois do plantio no load do jogo", {
		"clear": i_clear, "plantar_boot": i_boot, "load_state": i_load})
	var marcas_9: Array = _scar_marcas(_scar_dict("state_dict"))
	var vivas_9: int = _vegetation.live_total()
	_check(marcas_9.size() == 6 and _scar_bool("valid_state", {}),
		"disco antigo sem a chave e entrada valida", {"cicatriz": marcas_9.size()})
	_scar_void("load_state", {})
	var marcas_10: Array = _scar_marcas(_scar_dict("state_dict"))
	_check(marcas_10.size() == 6 and marcas_10 == marcas_9 and _vegetation.live_total() == vivas_9,
		"disco antigo sem a chave nao toca o campo", {"antes": marcas_9.size(), "depois": marcas_10.size()})
	var base_marcas: Array = _scar_marcas(_scar_dict("state_dict"))
	for tipo: String in PASTO_CORRUPTOES:
		var primeira: Variant = base_marcas[0] if base_marcas.size() > 0 else 3
		var ruim: Dictionary = {"version": 1, "pasto": base_marcas.duplicate()}
		match tipo:
			"duplicada":
				ruim["pasto"] = [primeira, primeira]
			"fora_do_grid":
				ruim["pasto"] = [w * _vegetation.grid_h()]
			"fracionaria":
				ruim["pasto"] = [3.5]
			"maior_que_o_teto":
				ruim["pasto"] = range(int(_vegetation.stats().get("pasto_max", 8)) + 1)
			"nao_array":
				ruim["pasto"] = "campo"
			"versao":
				ruim["version"] = 2
		_check(base_marcas.size() == 6 and not _scar_bool("valid_state", ruim),
			"cicatriz corrupta recusada: " + tipo, {
			"marcas": base_marcas.size(), "tamanho": _tam_pasto(ruim), "version": ruim["version"]})
		_scar_void("load_state", ruim)
		var depois_ruim: Array = _scar_marcas(_scar_dict("state_dict"))
		_check(base_marcas.size() == 6 and depois_ruim.size() == 6 and depois_ruim == base_marcas,
			"recusa nao toca o campo: " + tipo, {"antes": base_marcas.size(), "depois": depois_ruim.size()})
	var teto: int = int(_vegetation.stats().get("pasto_max", -1))
	_check(teto > 0 and _scar_bool("valid_state", {"version": 1, "pasto": range(teto)}),
		"teto de pasto vem do campo e aceita o proprio tamanho", {"teto": teto})
	_vegetation.clear()
	_vegetation.plantar_boot(_clock.tick)
	var cheio_antes: int = int(_vegetation.stats().get("pasto_cheio", -1))
	_scar_void("load_state", {"version": 1, "pasto": range(teto)})
	var st24: Dictionary = _vegetation.stats()
	_check(teto > 0 and int(st24.get("pasto", -1)) == teto
		and _scar_marcas(_scar_dict("state_dict")).size() == teto
		and int(st24.get("pasto_cheio", -1)) == cheio_antes,
		"importacao na medida do teto preenche sem estourar", {
		"teto": teto, "pasto": st24.get("pasto", -1), "cheio": [cheio_antes, st24.get("pasto_cheio", -1)]})
	var sobra: Array[Vector2i] = _cels_vivas(1, teto)
	if not sobra.is_empty():
		_vegetation.colher(sobra[0].x, sobra[0].y, Vegetation.COLHER_SRC_FAUNA)
	var st25: Dictionary = _vegetation.stats()
	_check(teto > 0 and sobra.size() == 1 and int(st25.get("pasto", -1)) == teto
		and int(st25.get("pasto_cheio", -1)) == cheio_antes + 1,
		"pasto acima do teto conta, nao silencia", {
		"teto": teto, "pasto": st25.get("pasto", -1),
		"cheio": [cheio_antes, st25.get("pasto_cheio", -1)],
		"celula": sobra[0] if sobra.size() > 0 else Vector2i(-1, -1)})
	return true


# As portas da cicatriz vao por has_method + call: na arvore antes da perna o chamada direta de um
# metodo inexistente e erro de PARSE num tipo conhecido, e o runner inteiro morria antes de imprimir
# o vermelho -- o mandato 1 exige que a falha seja lida, nao que ela apague a suite.
func _scar_dict(metodo: String) -> Dictionary:
	if not _vegetation.has_method(metodo):
		return {}
	var lido: Variant = _vegetation.call(metodo)
	return lido if lido is Dictionary else {}


func _scar_bool(metodo: String, argumento: Variant) -> bool:
	if not _vegetation.has_method(metodo):
		return false
	return bool(_vegetation.call(metodo, argumento))


func _scar_void(metodo: String, argumento: Variant) -> void:
	if _vegetation.has_method(metodo):
		_vegetation.call(metodo, argumento)


func _scar_marcas(estado: Variant) -> Array:
	var marcas: Variant = estado.get("pasto") if estado is Dictionary else null
	return marcas if marcas is Array else []


## Devolve a dupla (x, z) e nao o indice plano: a porta `colher` pede coordenada, e `i / w` para
## voltar atras seria divisao inteira silenciosa dentro do gate.
func _cels_vivas(quantas: int, piso_de_indice: int = 0) -> Array[Vector2i]:
	var w: int = _vegetation.grid_w()
	var out: Array[Vector2i] = []
	for z: int in _vegetation.grid_h():
		for x: int in w:
			var i: int = x + z * w
			if i < piso_de_indice:
				continue
			if _vegetation.species_at(i) != Vegetation.V_NADA:
				out.append(Vector2i(x, z))
				if out.size() >= quantas:
					return out
	return out


func _tam_pasto(ruim: Dictionary) -> int:
	var p: Variant = ruim.get("pasto")
	return p.size() if p is Array else -1


func _non_temperate_column() -> Vector2i:
	for z: int in range(2, VoxelConfig.world_size_z() - 2):
		for x: int in range(2, VoxelConfig.world_size_x() - 2):
			if _world.gen.biome_at(x, z) != WorldGen.Biome.TEMPERATE:
				return Vector2i(x, z)
	return Vector2i(-1, -1)


func _find_plant(species: int, kind: String, flee_lane: bool = false) -> Vector2i:
	var body := VoxelBody.new()
	for z: int in range(8, _vegetation.grid_h() - 8):
		for x: int in range(8, _vegetation.grid_w() - 8):
			if _vegetation.species_at(x + z * _vegetation.grid_w()) != species:
				continue
			var feet: Vector3 = Herbivore.ground_feet(_world, _vegetation, x, z)
			if not feet.is_finite():
				continue
			body.setup(_world, feet, Herbivore.dimensions_for(kind))
			if not body.can_stand_at(feet) or _world.box_in_water(body.aabb()):
				continue
			var lane_ok: bool = true
			if flee_lane:
				for offset: int in range(-2, 4):
					var target: Vector3 = Herbivore.ground_feet(_world, _vegetation, x + offset, z)
					lane_ok = lane_ok and target.is_finite() and absf(target.y - feet.y) < 0.05
					if not lane_ok:
						break
					body.setup(_world, target, Wolf.DIMS if offset == -2 else Herbivore.dimensions_for(kind))
					lane_ok = lane_ok and body.can_stand_at(target) and not _world.box_in_water(body.aabb())
			if lane_ok:
				return Vector2i(x, z)
	return Vector2i(-1, -1)


func _new_herbivore(kind: String, feet: Vector3) -> Herbivore:
	var animal := Herbivore.new()
	animal.setup(_world, _field, _player, _vegetation, _clock, feet,
		_main._allocate_animal_identity(), kind, _wolf_roster)
	animal.died.connect(_main._on_fauna_died)
	_stage.add_child(animal)
	_main._on_fauna_created(animal)
	return animal


func _new_wolf(feet: Vector3, cub: bool = false) -> Wolf:
	# Campo sensorial proprio isola os guardas de combate do medo deixado por outros casos.
	var sense_field := AetherField.new()
	sense_field.setup(_world)
	var wolf := Wolf.new()
	_stage.add_child(wolf)
	wolf.setup(_world, sense_field, _player, feet, _main._allocate_animal_identity(), _clock)
	wolf.hunger = 0.95
	if cub:
		wolf.age_ticks = 0
		wolf.set_phase(Wolf.Phase.CUB)
	wolf.prey_provider = _prey_roster
	wolf.died.connect(_main._on_wolf_died)
	wolf.body.move_and_collide(0.0)
	return wolf


func _wolf_roster() -> Array[AnimalBase]:
	return _test_wolves


func _prey_roster() -> Array[Herbivore]:
	return _test_prey


func _herb_tick(animal: Herbivore) -> void:
	_clock.tick += 1
	_elapsed += DT
	animal.sim_step(DT, _elapsed)
	for frame: int in 3:
		animal._physics_process(PHYSICS_DT)


func _wolf_tick(wolf: Wolf) -> void:
	_clock.tick += 1
	_elapsed += DT
	wolf.sim_step(_elapsed, DT)
	for frame: int in 3:
		wolf._physics_process(PHYSICS_DT)


func _park_player(away_from: Vector3) -> void:
	var x: int = 120 if away_from.x < 64.0 else 8
	var z: int = 120 if away_from.z < 64.0 else 8
	_player.feet_to_spawn(Vector3(x + 0.5, _world.surface_height(x, z) + 1.02, z + 0.5))


func _arena_feet(x: float) -> Vector3:
	return Vector3(x, ARENA_Y + 1.02, 35.5)


func _loot_animal(kind: String) -> AnimalBase:
	return _new_wolf(_arena_feet(35.5)) if kind == "wolf" else _new_herbivore(kind, _arena_feet(35.5))


func _loot_vector() -> Array[int]:
	var counts: Array[int] = []
	for id: int in LOOT_IDS:
		counts.append(_player.inv.count_of(id))
	return counts


func _cleanup() -> void:
	_test_wolves.clear()
	_test_prey.clear()
	if is_instance_valid(_main):
		_main.tick_journal.close()
		_main.free()
		_main = null
	if is_instance_valid(_stage):
		_stage.free()
		_stage = null
	_probe = null
	Input.mouse_mode = _mouse_mode
	_cleaned = true


func _finish() -> void:
	_check(_ran and _cleaned, "runner e limpeza retornaram", {"ran": _ran, "cleaned": _cleaned})
	_check(_completed == TESTS.size(), "censo fixo de etapas", "%d/%d" % [_completed, TESTS.size()])
	var errors: PackedStringArray = _logger.errors()
	_check(errors.is_empty(), "sem erros de runtime inclusive chamadas internas e limpeza", errors.size())
	for message: String in errors:
		print("RUNTIME: " + message)
	_check(_checks + 1 == EXPECTED_CHECKS, "censo fixo de assertions", "%d/%d" % [_checks + 1, EXPECTED_CHECKS])
	print("%d checagens %d falhas %d/%d etapas concluidas" % [_checks, _failures, _completed, TESTS.size()])
	quit(1 if _failures > 0 else 0)
