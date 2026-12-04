extends SceneTree

var failed: int = 0

func _initialize() -> void:
	_run.call_deferred()
	_finish.call_deferred()

func _run() -> void:
	var directory := OS.get_user_data_dir().replace("\\", "/")
	print("USER_DATA=", directory)
	if not directory.ends_with("AetherfallTests/fauna31-17eaf375"):
		failed += 1
		return
	for kind: String in ["wolf", "rabbit", "deer"]:
		var visual := AnimalVisual.new()
		root.add_child(visual)
		visual.setup(kind, Vector3(0.75, 0.95, 1.35) if kind == "wolf" else (Vector3(0.85, 1.65, 1.15) if kind == "deer" else Vector3(0.55, 0.55, 0.55)))
		print("MODEL kind=%s tris=%d source=%s fitted=%s" % [kind, visual.triangles, visual.source_bounds, visual.fitted_bounds])
		if kind != "rabbit":
			print("CLIPS kind=%s bones=%d leg=%d clips=%s" % [kind, visual.skeleton.get_bone_count(), visual._leg_bone, visual.animation_player.get_animation_list()])
			var first := visual.limb_pose()
			visual.animate(1.0, 0.25, true)
			print("ANIM kind=%s limb_delta=%f clip=%s" % [kind, first.angle_to(visual.limb_pose()), visual.animation_player.assigned_animation])
		visual.free()
	print("ASSETS_COMPLETE")

func _finish() -> void:
	quit(failed)
