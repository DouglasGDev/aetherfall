class_name AnimalBase
extends Node3D

var identity: int = 0
var mind: Mind = null
var alive: bool = true
var intent: String = "patrol"
var body: VoxelBody = VoxelBody.new()
var species: String = ""
var last_attacker: int = -1


func center() -> Vector3:
	return body.center()


func body_aabb() -> AABB:
	return body.aabb()
