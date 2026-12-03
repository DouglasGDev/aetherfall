class_name Herbivore
extends AnimalBase

signal died(animal: Herbivore, pos: Vector3)

const DECISION_INTERVAL: float = 0.5
const CORPSE_SECONDS: float = 30.0
const FORAGE_SAMPLES: int = 24
const FORAGE_RADIUS: int = 6
const STEP_JUMP: float = 7.6
const FLEE_ANGLES: Array[float] = [0.0, 0.45, -0.45, 0.9, -0.9, 1.3, -1.3]

var world: VoxelWorld = null
var aether: AetherField = null
var visual: Node3D = null
var home: Vector3 = Vector3.ZERO
var hp: float = 0.0
var hunger: float = 0.35
var corpse_timer: float = 0.0
var corpse_remaining: float = 0.0
var decisions: int = 0
var grazed: int = 0

var _player: Player = null
var _vegetation: Vegetation = null
var _clock: SimClock = null
var _wolves_provider: Callable
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _decision_left: float = 0.0
var _activity_left: float = 0.0
var _panic_left: float = 0.0
var _panic_from: Vector3 = Vector3.ZERO
var _move_target: Vector3 = Vector3.ZERO
var _food_cell: Vector2i = Vector2i(-1, -1)
var _speed: float = 0.0
var _heading: float = 0.0
var _jump_left: float = 0.0
var _stagger: float = 0.0
var _detour_left: float = 0.0
var _detour: float = 0.0
var _blocked: bool = false


static func dimensions_for(kind: String) -> Vector3:
	return Vector3(0.85, 1.65, 1.15) if kind == "deer" else Vector3(0.55, 0.55, 0.55)


static func health_for(kind: String) -> float:
	return 48.0 if kind == "deer" else 12.0


static func carcass_for(kind: String) -> float:
	return 2.0 if kind == "deer" else 1.0


static func ground_feet(p_world: VoxelWorld, vegetation: Vegetation, x: int, z: int) -> Vector3:
	if x < 1 or z < 1 or x >= VoxelConfig.world_size_x() - 1 or z >= VoxelConfig.world_size_z() - 1:
		return Vector3.INF
	if vegetation != null and vegetation.in_bounds(x, z):
		var i: int = x + z * vegetation.grid_w()
		if vegetation.species_at(i) != Vegetation.V_NADA:
			var plant_ground: int = vegetation.ground_at(i)
			if _natural_ground(p_world.get_block_xyz(x, plant_ground, z)):
				return Vector3(x + 0.5, plant_ground + 1.02, z + 0.5)
	var top: int = p_world.surface_height(x, z)
	for y: int in range(top, -1, -1):
		if _natural_ground(p_world.get_block_xyz(x, y, z)):
			return Vector3(x + 0.5, y + 1.02, z + 0.5)
	return Vector3.INF


static func _natural_ground(block: int) -> bool:
	return block >= BlockDefs.Block.GRASS and block <= BlockDefs.Block.SNOW


func setup(p_world: VoxelWorld, p_aether: AetherField, p_player: Player,
		vegetation: Vegetation, clock: SimClock, feet: Vector3, id: int, kind: String,
		wolves_provider: Callable) -> void:
	assert(kind == "rabbit" or kind == "deer")
	world = p_world
	aether = p_aether
	_player = p_player
	_vegetation = vegetation
	_clock = clock
	_wolves_provider = wolves_provider
	identity = id
	species = kind
	home = feet
	hp = max_hp()
	intent = "rest"
	mind = Mind.new(kind, id, ("herbivore:%d:%d" % [world.gen.world_seed, id]).hash())
	body.setup(world, feet, dimensions_for(kind))
	body.on_ground = body.can_stand_at(feet)
	body.in_water = world.box_in_water(body.aabb())
	_move_target = feet
	position = feet
	name = "%s%d" % [kind.capitalize(), id]


func max_hp() -> float:
	return health_for(species)


func sim_step(dt: float, _elapsed: float) -> void:
	if not is_finite(dt) or dt <= 0.0:
		return
	if not alive:
		corpse_timer = maxf(0.0, corpse_timer - dt)
		if finished():
			corpse_remaining = 0.0
			visible = false
		return
	hunger = minf(1.0, hunger + dt * (0.0018 if species == "deer" else 0.0025))
	mind.decay(dt / 60.0)
	_activity_left = maxf(0.0, _activity_left - dt)
	_panic_left = maxf(0.0, _panic_left - dt)
	_decision_left = maxf(0.0, _decision_left - dt)
	if _decision_left <= 0.00001:
		_decision_left = DECISION_INTERVAL
		_decide()
		_blocked = false


func _decide() -> void:
	decisions += 1
	_rng.seed = ("herbivore:%d:%d:%d" % [world.gen.world_seed, identity, decisions]).hash()
	var threat: Vector3 = _nearest_threat()
	if threat.is_finite():
		_food_cell = Vector2i(-1, -1)
		_flee(threat)
		return
	if hunger >= 0.2 and _forage():
		return
	if _activity_left > 0.0 and not _blocked:
		if intent == "rest" or (intent == "wander" and body.feet_pos.distance_squared_to(_move_target) > 0.4):
			return
	_move_target = body.feet_pos
	_speed = 0.0
	intent = "rest"
	_activity_left = _rng.randf_range(2.0, 4.0)
	if _rng.randf() < 0.4:
		return
	for _attempt: int in range(6):
		var direction: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, _rng.randf() * TAU)
		if body.feet_pos.distance_squared_to(home) > 144.0:
			direction = (home - body.feet_pos).normalized().rotated(Vector3.UP, _rng.randf_range(-0.6, 0.6))
		var sample: Vector3 = body.feet_pos + direction * _rng.randf_range(2.0, 4.0)
		var target: Vector3 = ground_feet(world, _vegetation, floori(sample.x), floori(sample.z))
		if _target_ok(target):
			_move_target = target
			_speed = _walk_speed()
			intent = "wander"
			_activity_left = 5.0
			return


func _nearest_threat() -> Vector3:
	var radius: float = 16.0 if species == "deer" else 10.0
	var best: float = radius * radius
	var threat: Vector3 = Vector3.INF
	if _player != null and _player.alive:
		var distance: float = center().distance_squared_to(_player.position3())
		if distance < best:
			best = distance
			threat = _player.position3()
	if _wolves_provider.is_valid():
		var roster: Variant = _wolves_provider.call()
		if roster is Array:
			for entry: Variant in roster:
				if not entry is AnimalBase or not is_instance_valid(entry):
					continue
				var wolf: AnimalBase = entry
				if not wolf.alive:
					continue
				var distance: float = center().distance_squared_to(wolf.center())
				if distance < best:
					best = distance
					threat = wolf.body.feet_pos
	if not threat.is_finite() and _panic_left > 0.0:
		threat = _panic_from
	return threat


func _flee(threat: Vector3) -> void:
	intent = "flee"
	_activity_left = 0.0
	_speed = 0.0
	_move_target = body.feet_pos
	var away: Vector3 = body.feet_pos - threat
	away.y = 0.0
	if away.length_squared() < 0.001:
		away = Vector3.FORWARD.rotated(Vector3.UP, _rng.randf() * TAU)
	away = away.normalized()
	var best: float = body.feet_pos.distance_squared_to(threat)
	for angle: float in FLEE_ANGLES:
		var sample: Vector3 = body.feet_pos + away.rotated(Vector3.UP, angle) * (4.0 if species == "deer" else 3.0)
		var target: Vector3 = ground_feet(world, _vegetation, floori(sample.x), floori(sample.z))
		if not _target_ok(target):
			continue
		var distance: float = target.distance_squared_to(threat)
		if distance > best:
			best = distance
			_move_target = target
			_speed = 6.4 if species == "deer" else 4.8


func _forage() -> bool:
	if _vegetation == null:
		return false
	var target: Vector3 = _food_position(_food_cell)
	if not _target_ok(target) or _blocked:
		_food_cell = Vector2i(-1, -1)
		target = Vector3.INF
		var best: float = float(FORAGE_RADIUS * FORAGE_RADIUS)
		var origin: Vector2i = Vector2i(floori(body.feet_pos.x), floori(body.feet_pos.z))
		for sample: int in range(FORAGE_SAMPLES):
			var cell: Vector2i = origin
			if sample > 0:
				cell += Vector2i(_rng.randi_range(-FORAGE_RADIUS, FORAGE_RADIUS), _rng.randi_range(-FORAGE_RADIUS, FORAGE_RADIUS))
			var candidate: Vector3 = _food_position(cell)
			if not candidate.is_finite():
				continue
			var distance: float = body.feet_pos.distance_squared_to(candidate)
			if distance < best and _target_ok(candidate):
				best = distance
				target = candidate
				_food_cell = cell
	if not target.is_finite():
		return false
	_move_target = target
	_speed = _walk_speed()
	intent = "forage"
	var flat: Vector3 = target - body.feet_pos
	flat.y = 0.0
	if flat.length_squared() <= 0.64 and absf(target.y - body.feet_pos.y) <= 0.45 \
			and body.on_ground and not body.in_water \
			and world.line_of_sight(center(), target + Vector3.UP * 0.15):
		_speed = 0.0
		intent = "graze"
		var eaten: int = _vegetation.colher(_food_cell.x, _food_cell.y, Vegetation.COLHER_SRC_FAUNA)
		if _edible(eaten):
			hunger = maxf(0.0, hunger - (0.2 if species == "deer" else 0.28))
			grazed += 1
			mind.remember(_clock.tick, "fed", target, -1, 0.2)
		_food_cell = Vector2i(-1, -1)
	return true


func _food_position(cell: Vector2i) -> Vector3:
	if not _vegetation.in_bounds(cell.x, cell.y):
		return Vector3.INF
	var i: int = cell.x + cell.y * _vegetation.grid_w()
	if not _edible(_vegetation.species_at(i)):
		return Vector3.INF
	return Vector3(cell.x + 0.5, _vegetation.ground_at(i) + 1.02, cell.y + 0.5)


static func _edible(kind: int) -> bool:
	return kind == Vegetation.V_CAPIM or kind == Vegetation.V_SAMAMBAIA


func _target_ok(target: Vector3) -> bool:
	if not target.is_finite() or target.y - body.feet_pos.y > 1.1 or body.feet_pos.y - target.y > 2.1:
		return false
	var box: AABB = AABB(target - Vector3(body.dims.x * 0.5, 0.0, body.dims.z * 0.5), body.dims)
	if box.position.x < 0.0 or box.position.z < 0.0 or box.end.x > VoxelConfig.world_size_x() or box.end.z > VoxelConfig.world_size_z():
		return false
	return body.can_stand_at(target) and not world.box_in_water(box)


func _walk_speed() -> float:
	return 1.9 if species == "deer" else 1.4


func _physics_process(dt: float) -> void:
	if world == null or finished() or dt <= 0.0:
		return
	_jump_left = maxf(0.0, _jump_left - dt)
	_stagger = maxf(0.0, _stagger - dt)
	_detour_left = maxf(0.0, _detour_left - dt)
	body.apply_gravity(dt, 0.15 if body.in_water else 1.0)
	if body.in_water:
		var head: Vector3i = Coords.to_block(body.feet_pos + Vector3(0.0, body.dims.y - 0.15, 0.0))
		if world.is_water_xyz(head.x, head.y, head.z):
			body.velocity.y = lerpf(body.velocity.y, 1.6, minf(1.0, dt * 12.0))
		body.velocity.y = maxf(body.velocity.y, -1.6)
	var want: Vector3 = _move_target - body.feet_pos
	want.y = 0.0
	var desired: Vector3 = Vector3.ZERO
	if alive and want.length_squared() > 0.04:
		desired = want.normalized()
		if _detour_left > 0.0:
			desired = desired.rotated(Vector3.UP, _detour)
		desired *= minf(_speed, want.length() / dt) * (0.55 if body.in_water else 1.0)
	if _stagger <= 0.0 or not alive:
		body.velocity.x = lerpf(body.velocity.x, desired.x, minf(1.0, dt * 9.0))
		body.velocity.z = lerpf(body.velocity.z, desired.z, minf(1.0, dt * 9.0))
	var before: Vector3 = body.feet_pos
	body.move_and_collide(dt)
	if alive and body.blocked_horizontal:
		_blocked = true
		if body.on_ground and _jump_left <= 0.0 and body.can_step_over(want):
			body.velocity.y = STEP_JUMP
			_jump_left = 0.7
		elif _detour_left <= 0.0:
			_detour = 0.8 if (identity + decisions) % 2 == 0 else -0.8
			_detour_left = 0.6
	var displacement: Vector3 = body.feet_pos - before
	displacement.y = 0.0
	if alive and displacement.length_squared() > 0.000001:
		_heading = atan2(-displacement.x, -displacement.z)
	global_position = body.feet_pos
	if is_instance_valid(visual):
		visual.rotation.y = _heading
		visual.call("animate", displacement.length() / dt, dt, alive, intent)


func take_damage(amount: float, from_actor: int, hit_from: Vector3) -> void:
	if not alive or not is_finite(amount) or amount <= 0.0 or not hit_from.is_finite():
		return
	last_attacker = from_actor
	hp = maxf(0.0, hp - amount)
	_panic_from = hit_from
	_panic_left = 3.0
	_stagger = 0.2
	var away: Vector3 = body.feet_pos - hit_from
	away.y = 0.0
	away = away.normalized() * 3.0
	body.velocity.x = away.x
	body.velocity.z = away.z
	body.velocity.y = maxf(body.velocity.y, 3.0)
	mind.remember(_clock.tick, "hurt", hit_from, from_actor, minf(1.0, amount / max_hp()))
	mind.adjust_trust(from_actor, -0.35)
	mind.reinforce("danger_from_actor_%d" % from_actor, 0.3, "perception", _clock.tick)
	_imprint(AetherField.Channel.BLOOD, minf(1.0, amount * 0.05))
	_imprint(AetherField.Channel.FEAR, 0.3)
	if hp <= 0.0:
		alive = false
		intent = "dead"
		_speed = 0.0
		corpse_timer = CORPSE_SECONDS
		corpse_remaining = carcass_for(species)
		died.emit(self, center())


func _imprint(channel: int, amount: float) -> void:
	if aether == null:
		return
	var p: Vector3 = center()
	var height: int = world.gen.surface_height(int(p.x), int(p.z))
	aether.imprint(p, channel, amount * world.gen.imprint_bias(int(p.x), int(p.z), height, channel))


func finished() -> bool:
	return not alive and (corpse_timer <= 0.0 or corpse_remaining <= 0.0)


func consume_carcass(amount: float) -> float:
	if alive or finished() or not is_finite(amount) or amount <= 0.0:
		return 0.0
	var eaten: float = minf(amount, corpse_remaining)
	corpse_remaining = maxf(0.0, corpse_remaining - eaten)
	if corpse_remaining <= 0.0:
		corpse_timer = 0.0
		visible = false
	return eaten


func state_dict() -> Dictionary:
	return {
		"identity": identity, "species": species, "home": [home.x, home.y, home.z],
		"feet": [body.feet_pos.x, body.feet_pos.y, body.feet_pos.z],
		"velocity": [body.velocity.x, body.velocity.y, body.velocity.z],
		"hp": hp, "alive": alive, "hunger": hunger, "intent": intent,
		"heading": _heading, "last_attacker": last_attacker,
		"corpse_timer": corpse_timer, "corpse_remaining": corpse_remaining,
		"decisions": decisions, "grazed": grazed, "mind": mind.to_dict().duplicate(true),
	}


func load_state(d: Dictionary) -> void:
	identity = int(d["identity"])
	species = String(d["species"])
	home = _vector(d["home"])
	body.setup(world, _vector(d["feet"]), dimensions_for(species))
	body.velocity = _vector(d["velocity"])
	body.on_ground = body.can_stand_at(body.feet_pos)
	body.in_water = world.box_in_water(body.aabb())
	hp = float(d["hp"])
	alive = bool(d["alive"])
	hunger = float(d["hunger"])
	last_attacker = int(d["last_attacker"])
	corpse_timer = float(d["corpse_timer"])
	corpse_remaining = float(d["corpse_remaining"])
	decisions = int(d["decisions"])
	grazed = int(d["grazed"])
	_heading = float(d["heading"])
	mind.from_dict(d["mind"].duplicate(true))
	intent = "rest" if alive else "dead"
	_move_target = body.feet_pos
	_food_cell = Vector2i(-1, -1)
	_speed = 0.0
	_decision_left = 0.0
	_activity_left = 0.0
	_panic_left = 0.0
	_jump_left = 0.0
	_stagger = 0.0
	_detour_left = 0.0
	_blocked = false
	visible = not finished()
	if is_inside_tree():
		global_position = body.feet_pos
	else:
		position = body.feet_pos
	name = "%s%d" % [species.capitalize(), identity]


static func _vector(value: Array) -> Vector3:
	return Vector3(float(value[0]), float(value[1]), float(value[2]))


func debug_line() -> String:
	return "%s #%d %s hp=%.1f/%.1f fome=%.2f decisoes=%d pastos=%d carcaca=%.2f/%.1fs" % [
		species, identity, intent, hp, max_hp(), hunger, decisions, grazed, corpse_remaining, corpse_timer]


func target_name() -> String:
	var label: String = "cervo" if species == "deer" else "coelho"
	return "%s (%s)" % [label, intent] if alive else "%s morto" % label
