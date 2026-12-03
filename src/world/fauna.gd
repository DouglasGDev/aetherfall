class_name Fauna
extends RefCounted

signal animal_died(animal: Herbivore, pos: Vector3)
signal animal_created(animal: Herbivore)

const POPULATION_CAP: int = 8
const RABBIT_CAP: int = 5
const DEER_CAP: int = 3
const SPAWN_SAMPLES: int = 24
const RETRY_SECONDS: float = 10.0
const RESPAWN_SECONDS: float = 60.0
const PLAYER_DISTANCE: float = 32.0
const MAX_COUNTER: int = 2147483647
const MAX_TIME: float = 1000000000000.0

var animals: Array[Herbivore] = []

var _world: VoxelWorld = null
var _field: AetherField = null
var _player: Player = null
var _vegetation: Vegetation = null
var _clock: SimClock = null
var _parent: Node3D = null
var _allocate_identity: Callable
var _wolves_provider: Callable
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _pending: Array[Dictionary] = []
var _started: bool = false
var _time: float = 0.0
var _sample_index: int = 0
var _refusals: Dictionary = {}
var _spawned: int = 0
var _retired: int = 0


func setup(world: VoxelWorld, field: AetherField, player: Player, vegetation: Vegetation,
		clock: SimClock, parent: Node3D, allocate_identity: Callable, wolves_provider: Callable) -> void:
	_world = world
	_field = field
	_player = player
	_vegetation = vegetation
	_clock = clock
	_parent = parent
	_allocate_identity = allocate_identity
	_wolves_provider = wolves_provider


func boot() -> void:
	if _started:
		return
	_started = true
	for kind: String in ["rabbit", "deer"]:
		var missing: int = _cap_for(kind) - _population_for(kind)
		for _slot: int in range(missing):
			_pending.append({"species": kind, "ready_at": _time})
	_process_queue(POPULATION_CAP)


func spawn_at(kind: String, feet: Vector3, id: int) -> Herbivore:
	if not _kind_ok(kind):
		_refuse("species")
		return null
	if id < 0 or id > MAX_COUNTER or _has_identity(id):
		_refuse("identity")
		return null
	if animals.size() + _pending.size() >= POPULATION_CAP or _population_for(kind) >= _cap_for(kind):
		_refuse("capacity")
		return null
	var reason: String = _spawn_reason(kind, feet)
	if not reason.is_empty():
		_refuse(reason)
		return null
	_spawned += 1
	return _create(kind, feet, id)


func _create(kind: String, feet: Vector3, id: int, saved: Dictionary = {}) -> Herbivore:
	var animal: Herbivore = Herbivore.new()
	animal.setup(_world, _field, _player, _vegetation, _clock, feet, id, kind, _wolves_provider)
	animal.died.connect(_on_animal_died)
	_parent.add_child(animal)
	animal.global_position = feet
	if not saved.is_empty():
		animal.load_state(saved)
	animals.append(animal)
	animal_created.emit(animal)
	return animal


func _on_animal_died(animal: Herbivore, pos: Vector3) -> void:
	animal_died.emit(animal, pos)


func sim_step(dt: float, elapsed: float) -> void:
	if not is_finite(dt) or dt <= 0.0:
		return
	_time += dt
	for i: int in range(animals.size() - 1, -1, -1):
		var animal: Herbivore = animals[i]
		animal.sim_step(dt, elapsed)
		if animal.finished():
			_pending.append({"species": animal.species, "ready_at": _time + RESPAWN_SECONDS})
			animals.remove_at(i)
			animal.set_physics_process(false)
			animal.queue_free()
			_retired += 1
	_process_queue(1)


func _process_queue(budget: int) -> void:
	var tried: int = 0
	var index: int = 0
	while index < _pending.size() and tried < budget:
		var request: Dictionary = _pending[index]
		if float(request["ready_at"]) > _time:
			index += 1
			continue
		_pending.remove_at(index)
		tried += 1
		if not _sample_spawn(String(request["species"])):
			request["ready_at"] = _time + RETRY_SECONDS
			_pending.append(request)


func _sample_spawn(kind: String) -> bool:
	if _world == null or _player == null or _parent == null or _clock == null or not _allocate_identity.is_valid():
		_refuse("setup")
		return false
	for _sample: int in range(SPAWN_SAMPLES):
		_rng.seed = ("fauna:%d:%s:%d" % [_world.gen.world_seed, kind, _sample_index]).hash()
		_sample_index += 1
		var x: int = _rng.randi_range(2, VoxelConfig.world_size_x() - 3)
		var z: int = _rng.randi_range(2, VoxelConfig.world_size_z() - 3)
		if _world.gen.biome_at(x, z) != WorldGen.Biome.TEMPERATE:
			_refuse("biome")
			continue
		var feet: Vector3 = Herbivore.ground_feet(_world, _vegetation, x, z)
		var reason: String = _spawn_reason(kind, feet)
		if not reason.is_empty():
			_refuse(reason)
			continue
		var allocated: Variant = _allocate_identity.call()
		if not allocated is int:
			_refuse("identity")
			return false
		return spawn_at(kind, feet, int(allocated)) != null
	return false


func _spawn_reason(kind: String, feet: Vector3) -> String:
	if _world == null or _parent == null or _player == null or _clock == null:
		return "setup"
	var dims: Vector3 = Herbivore.dimensions_for(kind)
	if not feet.is_finite() or feet.x < dims.x * 0.5 or feet.z < dims.z * 0.5 \
			or feet.x > VoxelConfig.world_size_x() - dims.x * 0.5 \
			or feet.z > VoxelConfig.world_size_z() - dims.z * 0.5 \
			or feet.y < 1.0 or feet.y + dims.y > VoxelConfig.CHUNK_SIZE_Y:
		return "bounds"
	var x: int = floori(feet.x)
	var z: int = floori(feet.z)
	if _world.gen.biome_at(x, z) != WorldGen.Biome.TEMPERATE:
		return "biome"
	var ground: Vector3 = Herbivore.ground_feet(_world, _vegetation, x, z)
	if not ground.is_finite() or absf(feet.y - ground.y) > 0.05:
		return "ground"
	var box: AABB = AABB(feet - Vector3(dims.x * 0.5, 0.0, dims.z * 0.5), dims)
	if _world.aabb_hits_solid(box):
		return "solid"
	if _world.water_q_at(x, z) > 0 or _world.box_in_water(box):
		return "water"
	if feet.distance_squared_to(_player.position3()) < PLAYER_DISTANCE * PLAYER_DISTANCE:
		return "player_distance"
	if _world.line_of_sight(_player.eye_position(), feet + Vector3.UP * dims.y * 0.5) \
			or _world.line_of_sight(_player.eye_position(), feet + Vector3.UP * (dims.y - 0.1)):
		return "player_los"
	for animal: Herbivore in animals:
		if animal.body_aabb().intersects(box):
			return "occupied"
	if _wolves_provider.is_valid():
		var roster: Variant = _wolves_provider.call()
		if roster is Array:
			for entry: Variant in roster:
				if entry is AnimalBase and is_instance_valid(entry):
					var wolf: AnimalBase = entry
					if wolf.body_aabb().intersects(box):
						return "occupied"
	return ""


static func _kind_ok(kind: String) -> bool:
	return kind == "rabbit" or kind == "deer"


static func _cap_for(kind: String) -> int:
	return DEER_CAP if kind == "deer" else RABBIT_CAP


func _population_for(kind: String) -> int:
	var count: int = 0
	for animal: Herbivore in animals:
		if animal.species == kind:
			count += 1
	for request: Dictionary in _pending:
		if request["species"] == kind:
			count += 1
	return count


func _has_identity(id: int) -> bool:
	for animal: Herbivore in animals:
		if animal.identity == id:
			return true
	return false


func _refuse(reason: String) -> void:
	_refusals[reason] = int(_refusals.get(reason, 0)) + 1


func state_dict() -> Dictionary:
	var saved: Array[Dictionary] = []
	for animal: Herbivore in animals:
		saved.append(animal.state_dict())
	return {
		"version": 1, "started": _started, "time": _time, "sample_index": _sample_index,
		"animals": saved, "queue": _pending.duplicate(true),
	}


func valid_state(d: Dictionary) -> bool:
	if d.is_empty():
		return true
	if not _integer(d.get("version"), 1, 1) or not d.get("started") is bool:
		return false
	if not _number(d.get("time"), 0.0, MAX_TIME) or not _integer(d.get("sample_index"), 0, MAX_COUNTER):
		return false
	var saved: Variant = d.get("animals")
	var pending: Variant = d.get("queue")
	if not saved is Array or not pending is Array or saved.size() + pending.size() > POPULATION_CAP:
		return false
	var counts: Dictionary = {"rabbit": 0, "deer": 0}
	var identities: Dictionary = {}
	for value: Variant in saved:
		if not value is Dictionary or not _valid_animal(value):
			return false
		var id: int = int(value["identity"])
		if identities.has(id):
			return false
		identities[id] = true
		counts[value["species"]] += 1
	for value: Variant in pending:
		if not value is Dictionary or not value.get("species") is String:
			return false
		var kind: String = value["species"]
		if not _kind_ok(kind) or not _number(value.get("ready_at"), 0.0, float(d["time"]) + RESPAWN_SECONDS):
			return false
		counts[kind] += 1
	return int(counts["rabbit"]) <= RABBIT_CAP and int(counts["deer"]) <= DEER_CAP


func _valid_animal(d: Dictionary) -> bool:
	if not d.get("species") is String or not _kind_ok(d["species"]):
		return false
	var kind: String = d["species"]
	if not _integer(d.get("identity"), 0, MAX_COUNTER) or not _integer(d.get("last_attacker"), -1, MAX_COUNTER):
		return false
	if not _position(d.get("home"), kind, false) or not _position(d.get("feet"), kind, true):
		return false
	if not _vector(d.get("velocity"), -64.0, 64.0) or not _number(d.get("heading"), -PI, PI):
		return false
	if not d.get("alive") is bool or not _number(d.get("hp"), 0.0, Herbivore.health_for(kind)):
		return false
	if not _number(d.get("hunger"), 0.0, 1.0) or not _number(d.get("corpse_timer"), 0.0, Herbivore.CORPSE_SECONDS) \
			or not _number(d.get("corpse_remaining"), 0.0, Herbivore.carcass_for(kind)):
		return false
	if not d.get("intent") is String or not d["intent"] in ["rest", "wander", "forage", "graze", "flee", "dead"]:
		return false
	if bool(d["alive"]):
		if float(d["hp"]) <= 0.0 or float(d["corpse_timer"]) != 0.0 or float(d["corpse_remaining"]) != 0.0 or d["intent"] == "dead":
			return false
	elif float(d["hp"]) != 0.0 or d["intent"] != "dead" \
			or (float(d["corpse_timer"]) == 0.0) != (float(d["corpse_remaining"]) == 0.0):
		return false
	if not _integer(d.get("decisions"), 0, MAX_COUNTER) or not _integer(d.get("grazed"), 0, MAX_COUNTER):
		return false
	return d.get("mind") is Dictionary and _valid_mind(d["mind"], kind, int(d["identity"]))


static func _number(value: Variant, low: float, high: float) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) >= low and float(value) <= high


static func _integer(value: Variant, low: int, high: int) -> bool:
	return _number(value, float(low), float(high)) and float(value) == floorf(float(value))


static func _vector(value: Variant, low: float, high: float) -> bool:
	if not value is Array or value.size() != 3:
		return false
	for component: Variant in value:
		if not _number(component, low, high):
			return false
	return true


static func _position(value: Variant, kind: String, airborne: bool) -> bool:
	if not _vector(value, 0.0, float(maxi(VoxelConfig.world_size_x(), VoxelConfig.world_size_z()))):
		return false
	var dims: Vector3 = Herbivore.dimensions_for(kind)
	return float(value[0]) >= dims.x * 0.5 and float(value[0]) <= VoxelConfig.world_size_x() - dims.x * 0.5 \
		and float(value[2]) >= dims.z * 0.5 and float(value[2]) <= VoxelConfig.world_size_z() - dims.z * 0.5 \
		and float(value[1]) <= VoxelConfig.CHUNK_SIZE_Y + (8.0 if airborne else 0.0)


static func _text(value: Variant, limit: int = 128) -> bool:
	return value is String and not value.is_empty() and value.length() <= limit


func _valid_mind(d: Dictionary, kind: String, id: int) -> bool:
	if d.get("kind") != kind or not _integer(d.get("identity"), id, id):
		return false
	if not _integer(d.get("consolidated"), 0, MAX_COUNTER) or not d.get("bandit_ligado") is bool:
		return false
	for field: String in ["personality", "relations", "beliefs", "bandit", "estilo"]:
		if not d.get(field) is Dictionary or d[field].size() > 128:
			return false
	var personality: Dictionary = d["personality"]
	for trait_name: String in ["aggression", "caution", "curiosity"]:
		if not _number(personality.get(trait_name), 0.0, 1.0):
			return false
	for key: Variant in personality:
		if not _text(key) or not _number(personality[key], 0.0, 1.0):
			return false
	var episodes: Variant = d.get("episodic")
	if not episodes is Array or episodes.size() > Mind.EPISODIC_CAP:
		return false
	for event: Variant in episodes:
		if not event is Dictionary or not _integer(event.get("tick"), 0, MAX_COUNTER) \
				or not _text(event.get("kind")) or not _integer(event.get("actor"), -1, MAX_COUNTER) \
				or not _number(event.get("mag"), -1.0, 1.0) or not _vector(event.get("pos"), -1000000.0, 1000000.0):
			return false
	var relations: Dictionary = d["relations"]
	for key: Variant in relations:
		if not _text(key, 11) or not key.is_valid_int() or not _integer(int(key), -1, MAX_COUNTER) \
				or not _number(relations[key], -1.0, 1.0):
			return false
	var beliefs: Dictionary = d["beliefs"]
	for key: Variant in beliefs:
		if not _text(key):
			return false
		var belief: Variant = beliefs[key]
		if not belief is Dictionary or not _number(belief.get("confidence"), 0.0, 1.0) \
				or not _text(belief.get("source")) or not _integer(belief.get("visto_em"), -1, MAX_COUNTER) \
				or not _integer(belief.get("vezes"), 0, MAX_COUNTER):
			return false
	var bandit: Dictionary = d["bandit"]
	for key: Variant in bandit:
		if not _text(key) or not bandit[key] is Dictionary:
			return false
		var entry: Dictionary = bandit[key]
		if not _integer(entry.get("n"), 0, MAX_COUNTER) or not _integer(entry.get("wins"), 0, MAX_COUNTER) \
				or not _integer(entry.get("vencida"), 0, 1):
			return false
		if not _number(entry.get("soma"), 0.0, float(entry["n"])) or not _number(entry.get("soma2"), 0.0, float(entry["n"])):
			return false
	var style: Dictionary = d["estilo"]
	for key: Variant in style:
		if not _text(key) or not _number(style[key], 0.0, 1.0):
			return false
	return true


func load_state(d: Dictionary) -> void:
	if not valid_state(d):
		push_warning("Fauna: estado invalido, populacao preservada")
		return
	for animal: Herbivore in animals:
		animal.set_physics_process(false)
		animal.hide()
		animal.queue_free()
	animals.clear()
	_pending.clear()
	_refusals.clear()
	_spawned = 0
	_retired = 0
	_started = bool(d.get("started", true))
	_time = float(d.get("time", 0.0))
	_sample_index = int(d.get("sample_index", 0))
	for request: Dictionary in d.get("queue", []):
		_pending.append(request.duplicate(true))
	for saved: Dictionary in d.get("animals", []):
		var p: Array = saved["feet"]
		_create(String(saved["species"]), Vector3(float(p[0]), float(p[1]), float(p[2])), int(saved["identity"]), saved)


func diagnostics() -> Dictionary:
	var living: Dictionary = {"rabbit": 0, "deer": 0}
	var dead: int = 0
	var decision_count: int = 0
	var harvest_count: int = 0
	for animal: Herbivore in animals:
		if animal.alive:
			living[animal.species] += 1
		else:
			dead += 1
		decision_count += animal.decisions
		harvest_count += animal.grazed
	return {
		"population": animals.size(), "cap": POPULATION_CAP, "alive": living, "corpses": dead,
		"pending": _pending.duplicate(true), "time": _time, "samples": _sample_index,
		"spawned_since_load": _spawned, "retired_since_load": _retired,
		"refusals_since_load": _refusals.duplicate(true), "decisions": decision_count, "grazed": harvest_count,
	}
