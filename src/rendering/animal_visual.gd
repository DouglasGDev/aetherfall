class_name AnimalVisual
extends Node3D

const MODELS: Dictionary = {
	"wolf": preload("res://assets/animals/wolf.glb"),
	"rabbit": preload("res://assets/animals/rabbit.glb"),
	"deer": preload("res://assets/animals/deer.glb"),
}

var fur_material: StandardMaterial3D = null
var animation_player: AnimationPlayer = null
var skeleton: Skeleton3D = null
var source_bounds := AABB()
var fitted_bounds := AABB()
var triangles: int = 0
var _carrier: Node3D = null
var _phase: float = 0.0
var _leg_bone: int = -1
var _base_position := Vector3.ZERO


func setup(kind: String, dims: Vector3) -> void:
	_carrier = Node3D.new()
	add_child(_carrier)
	var model: Node3D = (MODELS[kind] as PackedScene).instantiate() as Node3D
	_carrier.add_child(model)
	if kind != "rabbit":
		model.rotation.y = PI
	var meshes: Array[Node] = model.find_children("*", "MeshInstance3D", true, false)
	if model is MeshInstance3D:
		meshes.append(model)
	var first := true
	for node: MeshInstance3D in meshes:
		var transform := Transform3D.IDENTITY
		var cursor: Node3D = node
		while cursor != _carrier:
			transform = cursor.transform * transform
			cursor = cursor.get_parent() as Node3D
		var box: AABB = transform * node.get_aabb()
		source_bounds = box if first else source_bounds.merge(box)
		first = false
		node.mesh = node.mesh.duplicate() as ArrayMesh
		for surface: int in node.mesh.get_surface_count():
			var arrays: Array = node.mesh.surface_get_arrays(surface)
			triangles += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			var material := node.get_active_material(surface).duplicate() as StandardMaterial3D
			material.metallic = 0.0
			material.roughness = 0.95
			node.mesh.surface_set_material(surface, material)
			if kind == "wolf" and surface == 0:
				fur_material = material
	var factor := minf(dims.x / source_bounds.size.x,
		minf(dims.y / source_bounds.size.y, dims.z / source_bounds.size.z))
	_carrier.scale = Vector3.ONE * factor
	_base_position = -Vector3(source_bounds.get_center().x,
		source_bounds.position.y, source_bounds.get_center().z) * factor
	_carrier.position = _base_position
	fitted_bounds = _carrier.transform * source_bounds
	if kind != "rabbit":
		animation_player = model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		skeleton = model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		_leg_bone = skeleton.find_bone("FrontUpperLeg.L")
		animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		for clip: StringName in animation_player.get_animation_list():
			if String(clip) in ["Idle", "Walk", "Gallop", "Eating"]:
				animation_player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
		animation_player.play("Idle")
		animation_player.advance(0.0)


func animate(speed: float, delta: float, alive: bool, action: String = "") -> void:
	if animation_player != null:
		var clip := "Idle"
		if not alive:
			clip = "Death"
		elif action == "graze" or action == "eat":
			clip = "Eating"
		elif speed > 2.8:
			clip = "Gallop"
		elif speed > 0.15:
			clip = "Walk"
		if animation_player.assigned_animation != clip:
			animation_player.play(clip, 0.15)
		animation_player.advance(delta)
		return
	if not alive:
		_carrier.position = _base_position
		_carrier.rotation.z = lerpf(_carrier.rotation.z, PI * 0.5, minf(1.0, delta * 8.0))
		return
	_phase += delta * (5.0 + speed * 2.0)
	_carrier.position = _base_position + Vector3.UP * (absf(sin(_phase)) * 0.09 if speed > 0.15 else 0.0)
	_carrier.rotation.x = sin(_phase) * 0.10 if speed > 0.15 else 0.0


func limb_pose() -> Quaternion:
	return skeleton.get_bone_pose_rotation(_leg_bone)
