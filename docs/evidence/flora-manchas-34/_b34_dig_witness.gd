extends SceneTree
## Testemunha direta do cavar na janela real da suíte (attribution da perna 34).
##
## A suíte ficou 4 vermelhos determinísticos nesta árvore (2/2 corridas idênticas):
## `malha identica entre mundos espelho=219696 sessao=219700` e a mesma sessão em
## `agua nao muda a malha`. A cadeia lida no código é: a ocupação mole da C4 bloqueia
## um lobo no plano horizontal → `blocked_horizontal` → o ramo do desemperto rola o
## desvio (rolagens incondicionais por construção, wolf.gd:1251-1266) → os fluxos de
## RNG locais divergem → trajetórias mudam → um lobo chega a uma margem que não sobe
## (`can_step_over` consulta só o sólido) → `_dig_arm()` → voxel de terreno removido
## → malha +4. Esta sonda fecha a atribuição com o cavar **no ato**: ela monta a
## sessão exatamente como a suíte (boot → 150 quadros de física → caminhada forçada
## do steering), vigia `_dig_pos` de cada lobo quadro a quadro e imprime o tick, a
## célula e o material de cada armação, mais o par triângulos/edits antes e depois.
##
## O caminhado forçado entra aqui porque ele roda DENTRO de `_check_live`
## (smoke_test.gd:442), antes de `_check_meshing` (:230) — um cavar durante os 200
## passos dele invalida a premissa da malha tanto quanto um cavar na janela livre.
##
## Rodar assim, na branch:
## `.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://.tools/_b34_dig_witness.gd`

const MAIN_SCENE: String = "res://src/main.tscn"
## A mesma janela da suíte: "relogio real" espera 150 quadros de física.
const JANELA: int = 150
const TETO_ESPERA: int = 2400
const PASSOS_STEERING: int = 200

var _main: Node = null
var _armadas: int = 0
var _armou: Array = []


func _initialize() -> void:
	BlockDefs.init_tables()
	print("DIGW janela=%d steering=%d" % [JANELA, PASSOS_STEERING])
	_corre.call_deferred()


func _corre() -> void:
	await process_frame
	var ps: PackedScene = load(MAIN_SCENE)
	_main = ps.instantiate()
	root.add_child(_main)
	var espera: int = 0
	while espera < TETO_ESPERA:
		await process_frame
		espera += 1
		if _main.world == null:
			continue
		if _main.world.pending_meshes() == 0:
			break
	var tri0: int = _tri()
	var e0: int = int(_main.world.edits.size())
	print("DIGW boot espera_quadros=%d tick=%d tri=%d edits=%d" % [
		espera, int(_main.clock.tick), tri0, e0])
	for w in _main.wolves:
		print("DIGW lobo%d pos=%s" % [w.identity, str(w.body.feet_pos)])
	# ---- janela livre da suíte: 150 quadros de física, vigia quadro a quadro.
	var f: int = 0
	var edit_quadro: int = -1
	while f < JANELA:
		await physics_frame
		f += 1
		_vigia(f)
		if int(_main.world.edits.size()) > e0 and edit_quadro < 0:
			edit_quadro = f
			_imprime_edits("janela")
	print("DIGW janela_fim quadros=%d tri=%d->%d edits=%d->%d primeiro_edit_no_quadro=%d" % [
		f, tri0, _tri(), e0, int(_main.world.edits.size()), edit_quadro])
	# ---- caminhada forçada do steering, passo a passo, vigia entre passos.
	var wf: Wolf = null
	for w in _main.wolves:
		if (w as Wolf).alive:
			wf = w as Wolf
			break
	if wf != null:
		var spot := _spot_livre(wf)
		var was_feet: Vector3 = wf.body.feet_pos
		var was_vel: Vector3 = wf.body.velocity
		var was_target: Vector3 = wf._move_target
		var was_stagger: float = wf._stagger
		var was_unstick: float = wf._unstick
		wf.body.feet_pos = spot
		wf.body.velocity = Vector3.ZERO
		wf._stagger = 0.0
		wf._unstick = 0.0
		wf._speed = Wolf.SPEED_WALK
		wf._move_target = spot + Vector3(0.0, 0.0, 8.0)
		var reach: float = 0.0
		var tri_st: int = _tri()
		var e_st: int = int(_main.world.edits.size())
		for s: int in PASSOS_STEERING:
			wf._physics_process(0.05)
			reach = maxf(reach, spot.distance_to(wf.body.feet_pos))
			_vigia(-1, s)
			if int(_main.world.edits.size()) > e_st:
				_imprime_edits("steering")
		wf.body.feet_pos = was_feet
		wf.body.velocity = was_vel
		wf._move_target = was_target
		wf._stagger = was_stagger
		wf._unstick = was_unstick
		print("DIGW steering_fim lobo%d reach=%.2f tri=%d->%d edits=%d->%d" % [
			wf.identity, reach, tri_st, _tri(), e_st, int(_main.world.edits.size())])
	print("DIGW FIM armadas=%d edits_fim=%d tri_fim=%d" % [
		_armadas, int(_main.world.edits.size()), _tri()])
	for ev: String in _armou:
		print("DIGW arma %s" % ev)
	quit(0)


func _tri() -> int:
	var d: Dictionary = _main.diagnostics()
	return int(d["triangles"])


## Um quadro de vigia: toda armação nova (`DIG_NONE` → célula) entra na lista com
## tick, célula, material lido e a intenção do lobo — é a linha que fecha o "porquê".
func _vigia(f: int, s: int = -1) -> void:
	for w in _main.wolves:
		var wf := w as Wolf
		if wf._dig_pos != wf.DIG_NONE:
			var chave := "%d@%d" % [wf.identity, int(wf._dig_pos.x * 733 + wf._dig_pos.y * 31 + wf._dig_pos.z)]
			if not _armou.has(chave):
				_armadas += 1
				_armou.append(chave)
				print("DIGW arma lobo%d tick=%d f=%d s=%d celula=%s material=%d intent=%s \
blocked=%s pos=%s edits=%d" % [
					wf.identity, int(_main.clock.tick), f, s, str(wf._dig_pos),
					int(_main.world.get_block(wf._dig_pos)), wf.intent,
					str(wf.body.blocked_horizontal), str(wf.body.feet_pos),
					int(_main.world.edits.size())])


func _imprime_edits(fase: String) -> void:
	for k: Vector3i in _main.world.edits.keys():
		print("DIGW edit(%s) %s -> gravado=%d agora=%d" % [fase, str(k),
			int(_main.world.edits[k]), int(_main.world.get_block(k))])


## Cópia fiel do `_clear_stand_spot` da suíte — o ponto de partida da caminhada forçada.
func _spot_livre(wf: Wolf) -> Vector3:
	var c: Vector3 = _main.spawn_point()
	for ring: int in [0, 2, 4, 6, 8, 10, 12]:
		for dirv: Vector3 in [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]:
			var p: Vector3 = c + dirv * float(ring)
			var y: int = _main.world.surface_height(int(p.x), int(p.z)) + 1
			var teste := AABB(p + Vector3(0.5, float(y), 0.5), Vector3(0.6, 0.9, 0.6))
			if not _main.world.aabb_hits_solid(teste):
				return Vector3(p.x, float(y), p.z)
	return Vector3.INF
