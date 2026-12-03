extends SceneTree
## Sonda headless da perna 33: colhe o `diagnostics()` do desenhador **novo** na sessão real para
## responder a pergunta que o gate ainda não responde nesta passada — a malha veio do `.glb` ou é
## `null`? `asset_ausente`, `tri_malha` e `tri_em_cena` são as três testemunhas: um pool com malha
## ausente desenharia nada e o censo de instâncias continuaria verde, que é a cena muda da família #44.
## O corpo é o do runner (`_initialize` + chamada diferida), não `_init`: no `_init` o `add_child` ainda
## não rodou o `_ready` da main, e a sonda leria `null` nos dois campos e culparia o desenhador.

const MAIN_SCENE: PackedScene = preload("res://src/main.tscn")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var main: Node = MAIN_SCENE.instantiate()
	main.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(main)
	var fx: Variant = main.get("vegetation_fx")
	var veg: Variant = main.get("vegetation")
	print("V33 boot fx=%s(%s) veg=%s(%s)" % [str(fx != null), fx.get_class() if fx != null else "-",
		str(veg != null), veg.get_class() if veg != null else "-"])
	if fx == null or veg == null:
		quit(1)
		return
	for _f: int in 16:
		veg.call("step", 0.05)
		fx.call("frame")
	var d: Dictionary = fx.call("diagnostics")
	var chaves: Array[String] = [
		"nodes", "instancias", "tetos", "teto_soma", "alem_teto", "frames", "transform_escritos",
		"pior_us", "us_por_quadro", "realocacoes", "capacidade", "desenhadas", "tri_malha",
		"surf_malha", "tri_em_cena", "tri_pior_caso", "ram_kib", "bytes_por_vaga", "canal_custom",
		"canal_cor_mm", "asset_ausente", "malha_de_asset", "cor_de_asset", "vento_uniform",
		"fases_vento", "tem_mundo", "tem_eter", "tem_jogador",
	]
	for k: String in chaves:
		print("V33 %s = %s" % [k, str(d.get(k, "<AUSENTE>"))])
	print("V33 resync_andamento = %s" % str(d.get("resync_andamento")))
	for s: String in ["capim", "samambaia", "junco", "musso", "flor_vermelha", "flor_amarela",
			"flor_roxa", "taipa", "cogumelo", "nenufar"]:
		print("V33 instancias_%s = %s" % [s, str(d.get("instancias_" + s, "<AUSENTE>"))])
	print("V33 DONE")
	quit(0)
