extends SceneTree


func _initialize() -> void:
	var veg := Vegetation.new()
	print("ESTatico has_method=%s" % str(veg.has_method("_estagio_da_idade")))
	print("ESTatico call=%s" % str(veg.call("_estagio_da_idade", 1, 500)))
	print("ESTatico direto=%s" % str(Vegetation._estagio_da_idade(1, 500)))
	var fx := VegetationFx.new()
	var mms: Variant = fx.get("_mm")
	print("FX _mm e Array=%s" % str(mms is Array))
	var mm := MultiMesh.new()
	mm.use_custom_data = true
	print("MM custom=%s cor=%s" % [str(mm.use_custom_data), str(mm.use_colors)])
	print("SHA vazio=%s len=%d" % [str(FileAccess.get_sha256("res://nao/existe.glb").is_empty()),
			FileAccess.get_sha256("res://nao/existe.glb").length()])
	fx.free()
	quit(0)
