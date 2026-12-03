extends SceneTree
## Sonda em janela da 33 — a última testemunha que o §10 da pauta cobrava e que o headless não pode dar.
##
## O readback da perna fecha o gate (`v33_gate36_verde.log`, `v33_gate39_verde.log`) e a linha dele é
## explícita: `shader_le_custom=true`, `shader_le_cor=true`, `vento_uniform=0.45` são a **string** do
## programa e os flags do `MultiMesh`, não um pixel. Headless não acorda o `RenderingDevice`, então
## nenhuma checagem da casa afirma que o shader **compila** nem que o vento **move um pixel**. Esta
## sonda existe só para isso, e é a mesma régua que o furo **#255** nomeia: um `SHADER ERROR` não faz o
## processo falhar (exit 0), logo "exit code + pixels não-zero" leria "não há shader" como "shader ok".
## O veredito de cada braço é o par (linhas de erro de shader no **stdout**, pixels que mudam entre dois
## instantes de `TIME`), colhido na **árvore do desenhador novo** — o `_SH_VENTO` real, commitado, e as
## malhas `.glb` **reais** já assadas por `_malha()` (com o `COLOR.a` de altura que a cláusula do vento
## curva). Não é o quad sintético do `_veg33_shader.gd`: aquele escolheu **qual** canal usar; este julga
## o canal que foi **adotado**.
##
## Quatro braços, **um só processo**, sobre os mesmos nós já montados pelo boot — troca-se só o
## `material_override` de cada `MultiMeshInstance3D`, que é exatamente onde o desenhador pôs o material
## (`vegetation_fx.gd:347`). Um braço não pode silenciar o outro porque cada um imprime a própria linha:
##   `real`        o `_mat` **adotado** — `vento * tom_inst.b * curv` no vértice, tom+`COLOR` no
##                 fragmento. Espera: `SHADER ERROR 0`, `frac_mudou > 0` (o vento mexe) **e** os dois baldes
##                 de tom cheios (verde da folha + quente da palha/pétala).
##   `vento_so`    vento no vértice, cinza chato no fragmento (sem `COLOR`, sem `INSTANCE_CUSTOM`). Prova
##                 de que a régua de `frac_mudou` se move **só** com o canal de posição: `frac_mudou > 0`
##                 com `quente` e `frio` **zerados**. Se o `real` mover por outro motivo que não o vento,
##                 este braço moveria também com tom zero.
##   `sem_shader`  `StandardMaterial3D` + `vertex_color_use_as_albedo`, **nenhum** `vertex()`. Espera
##                 `frac_mudou ≈ 0` (nada desloca o vértice) com os baldes de tom **cheios** — é a
##                 testemunha de que a cor tem portante independentemente do shader (braço D da 33) e de
##                 que o movimento que `real` mede vem do shader, não do resto da cena.
##   `api_ruim`    o braço B: `get_multimesh_color(INSTANCE_ID)`, **API que não existe no 4.7.2**, rodado
##                 **de propósito** como controle negativo do **#255**. Espera o `Shader compilation
##                 failed` no stdout **com exit code 0** — é a prova de que a casa não pode confiar só no
##                 exit code nem só em "tem pixel não-zero", e é por isso que o braço adotado não é este.
##
## O olho é o do **jogador** e há um passeio de guinadas antes dos braços porque eu não escolho onde a
## flora está: o quadro que julga o vento tem de ter **flora** nele, e o ângulo com mais verde é o ângulo
## que os braços julgam (método do `_pop30_view.gd`, com a régua de cor no lugar da média de rocha).
##
## A cena se monta **adiada**, não em `_initialize`: medido nesta bancada (`#258`), `root.add_child()`
## dentro de `_initialize` deixa os nós fora da árvore, a lente nunca fica atual e o frame sai inteiro na
## cor de fundo — `frac_mudou=0,0000` honesto para um quadro que nunca foi desenhado, que é exatamente o
## verde falso que esta sonda existe para não produzir.

const MAIN_SCENE: String = "res://src/main.tscn"
const LARGURA := 1280
const ALTURA := 720
## Stride 2 sobre 1280x720 = 640 x 360 = 230 400 leituras por quadro; `get_pixel` é laço GDScript e a
## sonda roda 8 quadros x 4 braços, então sem stride a régua custaria mais que a cena.
const PASSO := 2
## Rodapé e topo fora da régua: no `real` a HUD já foi escondida, mas o gradiente do `Environment` e a
## linha do horizonte entram nos baldes como se fossem folha. A régua só conta a faixa onde as plantas vivem.
const RODAPE := 96
const TOPO_PULO := 72
const GUINADAS := 8
## Quadros entre as duas capturas: a ~60 Hz são ~0,5 s de `TIME`, o período do `sin(TIME * 2.2)` é 2,9 s,
## então 0,5 s move a fase o bastante para a ponta da folha trocar de pixel e a base cravada não.
const VAZAO_QUADROS := 30
## Os braços, na ordem em que rodam. `real` primeiro porque é o adotado: se ele não compilar, os outros
## três não interessam e a sonda já disse o que tinha a dizer.
const BRAS: Array = ["real", "vento_so", "sem_shader", "api_ruim"]

## Braço `vento_so`: desloca o vértice como o `real`, mas pinta cinza chato. Fase por `VERTEX.z` (não por
## `INSTANCE_CUSTOM`), para que a ÚNICA diferença dele para o `real` seja "o tom não chega ao fragmento".
const _SH_VENTO_SO := """shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform float vento : hint_range(0.0, 0.6) = 0.45;
void vertex() {
	float f = clamp(COLOR.a, 0.0, 1.0);
	float curv = f * f;
	VERTEX.x += sin(TIME * 2.2 + VERTEX.z * 0.7) * vento * curv;
}
void fragment() {
	ALBEDO = vec3(0.5, 0.5, 0.5);
	ROUGHNESS = 0.85;
}
"""

## Braço `api_ruim` (**#255**): `get_multimesh_color()` não é built-in do 4.7.2 — o shader não compila e o
## `ALBEDO` nunca é escrito. Rodado de propósito; o veredito honesto dele é "erro no stdout, exit 0".
const _SH_API_RUIM := """shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform float vento : hint_range(0.0, 0.6) = 0.45;
varying vec4 cor_mm;
void vertex() {
	cor_mm = get_multimesh_color(INSTANCE_ID);
	float fase = float(INSTANCE_ID % 17) / 17.0 * 6.28318;
	float f = clamp(COLOR.a, 0.0, 1.0);
	VERTEX.x += sin(TIME * 2.2 + fase) * vento * f * f;
}
void fragment() {
	ALBEDO = cor_mm.rgb;
	ROUGHNESS = 0.85;
}
"""


var _tag: String = "v33j"
var _main: Node = null
var _cam: Camera3D = null
var _olho: Vector3 = Vector3.ZERO
var _pitch: float = 0.0
var _pior_yaw: float = 0.0
var _pior_frio: int = -1
## O material adotado, guardado para o braço `real` o devolver depois de `vento_so`/`sem_shader` o
## terem substituído no mesmo nó. Sem isto o último braço julgaria uma cena que nenhum `src/` desenha.
var _mat_real: Material = null


func _initialize() -> void:
	var u: PackedStringArray = OS.get_cmdline_user_args()
	if u.size() > 0:
		_tag = u[0]
	print("SONDA33 tag=%s bras=%s janela=%dx%d" % [
		_tag, ",".join(BRAS), LARGURA, ALTURA])
	DisplayServer.window_set_size(Vector2i(LARGURA, ALTURA))
	_corre.call_deferred()


func _corre() -> void:
	await process_frame
	var ps: PackedScene = load(MAIN_SCENE)
	_main = ps.instantiate()
	root.add_child(_main)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# A UI sai antes de qualquer foto: hotbar e barra de vida são retângulos de cor chata que entrariam
	# no balde de tom como se fossem folha, e nenhum dos quatro braços é UI.
	if _main.hud != null:
		(_main.hud as CanvasLayer).visible = false
	var espera: int = 0
	var st: Dictionary = {}
	while espera < 1800:
		await process_frame
		espera += 1
		# `pending == 0` no quadro 1 é a fila ainda vazia, não o mundo pronto. Exijo geometria no ar **e**
		# flora plantada: sem instâncias escritas não há folha para o vento mover, e um `frac_mudou=0` aí
		# seria "não havia nada", não "o shader não anima".
		if _main.world == null or _main.world.gen == null:
			continue
		st = _main.vegetation_fx.diagnostics()
		if _main.world.pending_meshes() == 0 \
				and _main.world.triangle_count() > 100000 \
				and int(st.get("instancias", 0)) > 0 \
				and not bool(st.get("resync_andamento", true)):
			break
	st = _main.vegetation_fx.diagnostics()
	print("SONDA33 tag=%s frames_ate_pronto=%d tri=%d pools=%d instancias=%d resync=%s" % [
		_tag, espera, _main.world.triangle_count(), int(st.get("nodes", -1)),
		int(st.get("instancias", -1)), str(st.get("resync_andamento", null))])
	# A lente do jogador, não uma que eu escolho: o vento do dono é o que ele vê em primeira pessoa.
	_olho = _main.player.camera.global_position
	_pitch = _main.player.camera.global_rotation.x
	_cam = Camera3D.new()
	_cam.name = "Mirante33"
	_cam.fov = _main.player.camera.fov
	_cam.near = 0.05
	_cam.far = 400.0
	_main.add_child(_cam)
	_cam.current = true
	# o view model é filho da lente: sem desligar o corpo, a mão do dono entra na foto que julga a folha.
	for filho in _main.player.camera.get_children():
		if filho is Node3D:
			(filho as Node3D).visible = false
	_main.player.visible = false
	_mat_real = (_main.vegetation_fx._mmi[0] as MultiMeshInstance3D).material_override
	await _passeio()
	for b: String in BRAS:
		await _braco(b)
	print("SONDA33 tag=%s FIM" % _tag)
	quit(0)


## Os oito giros do olho do jogador: escolhe o ângulo com mais verde de folha (balde dominante-em-verde),
## porque é lá que o vento tem o que mover. Sem o passeio eu poderia julgar um quadro de céu.
func _passeio() -> void:
	for g: int in GUINADAS:
		var yaw: float = TAU * float(g) / float(GUINADAS)
		_aponta(yaw)
		for i in 10:
			await process_frame
		_aponta(yaw)
		await RenderingServer.frame_post_draw
		var img: Image = _foto()
		if img == null:
			continue
		var c: Dictionary = _baldes(img)
		print("SONDA33 tag=%s PASSEIO#%d yaw=%.0f frio=%d quente=%d nao_ceu=%d" % [
			_tag, g, rad_to_deg(yaw), int(c["frio"]), int(c["quente"]), int(c["fora"])])
		if int(c["frio"]) > _pior_frio:
			_pior_frio = int(c["frio"])
			_pior_yaw = yaw
	print("SONDA33 tag=%s PIOR yaw=%.0f frio=%d" % [_tag, rad_to_deg(_pior_yaw), _pior_frio])


func _aponta(yaw: float) -> void:
	_cam.global_position = _olho
	_cam.rotation = Vector3(_pitch, yaw, 0.0)
	# `player._physics_process` pode re-fazer a própria lente atual a qualquer quadro; re-asserir antes de
	# CADA foto é o que garante que `a` e `b` de um braço julgam a MESMA cena.
	_cam.current = true


func _braco(b: String) -> void:
	_aplica(b)
	# alguns quadros para o engine recompilar o shader do braço e o campo continuar plantando;
	for i in 12:
		await process_frame
	_aponta(_pior_yaw)
	await RenderingServer.frame_post_draw
	# a linha de cena ANTES dos pixels (#258): sem ela, "o quadro está vazio" é adjetivo e a régua de
	# pixels não diz qual das três peças (lente, contagem, material) está errada.
	_estado(b)
	var a: Image = _foto()
	await create_timer(0.6).timeout
	_aponta(_pior_yaw)
	await RenderingServer.frame_post_draw
	var c: Image = _foto()
	if a == null or c == null:
		print("SONDA33 tag=%s braco=%s FALTA_IMAGEM a=%s b=%s" % [
			_tag, b, str(a != null), str(c != null)])
		return
	var ca: Dictionary = _baldes(a)
	var cb: Dictionary = _baldes(c)
	var mudou: int = _diff(a, c)
	a.save_png("res://.tools/_veg33_janela_%s_%s_a.png" % [_tag, b])
	c.save_png("res://.tools/_veg33_janela_%s_%s_b.png" % [_tag, b])
	var am: int = int(ca["amostras"])
	print("SONDA33 tag=%s BRACO=%s tam=%dx%d amostras=%d frio=%d quente=%d fora=%d frac_mudou=%.4f" % [
		_tag, b, a.get_width(), a.get_height(), am, int(cb["frio"]), int(cb["quente"]),
		int(cb["fora"]), float(mudou) / float(maxi(1, am))])


func _aplica(b: String) -> void:
	var fx: Node = _main.vegetation_fx
	for n: int in fx._mmi.size():
		var mi: MultiMeshInstance3D = fx._mmi[n]
		match b:
			"real":
				mi.material_override = _mat_real
			"vento_so":
				mi.material_override = _de_shader("S33VentoSo", _SH_VENTO_SO)
			"api_ruim":
				mi.material_override = _de_shader("S33ApiRuim", _SH_API_RUIM)
			_:
				mi.material_override = _sem_shader()


func _de_shader(nome: String, codigo: String) -> ShaderMaterial:
	var sh := Shader.new()
	sh.resource_name = nome
	sh.code = codigo
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("vento", 0.45)
	return sm


func _sem_shader() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	# o caminho do braço D da 33: a cor vem do `COLOR` assado na malha, sem `vertex()` — portante de tom
	# sem shader, e nenhum deslocamento, que é o par necessário para o `frac_mudou` do `real` querer dizer
	# "vento" e não "a cena mudou sozinha".
	m.vertex_color_use_as_albedo = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.85
	m.metallic = 0.0
	return m


func _estado(b: String) -> void:
	var vp: Viewport = root.get_viewport()
	var cam: Camera3D = vp.get_camera_3d()
	var fx: Node = _main.vegetation_fx
	var des: Array = fx.diagnostics().get("desenhadas", [])
	var vis: int = 0
	for v: int in des:
		vis += int(v)
	var mat: Material = (fx._mmi[0] as MultiMeshInstance3D).material_override
	var tipo: String = mat.get_class() if mat != null else "null"
	var nome: String = ""
	if mat is ShaderMaterial:
		nome = (mat as ShaderMaterial).shader.resource_name
	elif mat is StandardMaterial3D:
		nome = "StandardMaterial3D"
	print("SONDA33 tag=%s BRACO=%s ESTADO camera=%s current=%s pools=%d desenhadas=%d malha_tri=%d material=%s/%s" % [
		_tag, b, str(cam != null), str(_cam.current), fx._mmi.size(), vis,
		int(fx.diagnostics().get("tri_em_cena", -1)), tipo, nome])


## Baldes de tom pelo quadro `b`: `frio` = folha verde (g domina), `quente` = palha/pétala (r domina),
## `fora` = não-chão (o resto). Um braço com os dois cheios tem as duas famílias de cor de planta na
## tela — o "mato" do dono existe no pixel, não só no censo do headless.
func _baldes(img: Image) -> Dictionary:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var frio: int = 0
	var quente: int = 0
	var fora: int = 0
	var amostras: int = 0
	for y: int in range(TOPO_PULO, h - RODAPE, PASSO):
		for x: int in range(0, w, PASSO):
			var p: Color = img.get_pixel(x, y)
			var r: int = int(p.r * 255.0)
			var g: int = int(p.g * 255.0)
			var bch: int = int(p.b * 255.0)
			amostras += 1
			if g > r + 40 and g > bch + 40:
				frio += 1
			elif r > g + 40 and r > bch + 20:
				quente += 1
			else:
				fora += 1
	return {"frio": frio, "quente": quente, "fora": fora, "amostras": amostras}


## Pixels que mudam entre os dois instantes do MESMO ângulo. É a única grandeza da sonda que não é
## adjetivo: com o shader desligado (braço `sem_shader`) a cena está parada e isto vai a ~0; com o vento
## ligado vai acima de zero pelo mesmo motivo pelo qual a ponta da folha baila.
func _diff(a: Image, b: Image) -> int:
	if a.get_width() != b.get_width() or a.get_height() != b.get_height():
		return -1
	var w: int = a.get_width()
	var h: int = a.get_height()
	var mudou: int = 0
	for y: int in range(TOPO_PULO, h - RODAPE, PASSO):
		for x: int in range(0, w, PASSO):
			var pa: Color = a.get_pixel(x, y)
			var r: int = int(pa.r * 255.0)
			var g: int = int(pa.g * 255.0)
			var bch: int = int(pa.b * 255.0)
			var pb: Color = b.get_pixel(x, y)
			if absi(r - int(pb.r * 255.0)) + absi(g - int(pb.g * 255.0)) \
					+ absi(bch - int(pb.b * 255.0)) > 24:
				mudou += 1
	return mudou


func _foto() -> Image:
	if _cam == null or not _cam.is_inside_tree():
		return null
	return root.get_viewport().get_texture().get_image()
