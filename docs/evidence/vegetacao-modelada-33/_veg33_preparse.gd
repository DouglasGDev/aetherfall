extends SceneTree

func _initialize() -> void:
	var q := QuadMesh.new()
	q.center_offset = Vector2(0.0, 0.5)
	quit(0)
