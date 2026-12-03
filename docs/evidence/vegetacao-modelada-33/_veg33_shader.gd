extends SceneTree
## Sonda de instrumento (gitignored): a pauta 33 precisa de **duas** coisas que hoje nenhum canal do
## projeto entrega — um tom **por instância** (idade na cor) e um deslocamento de vértice **por
## instância** (vento). O #252 mediu que nenhum `.glb` do banco traz cor de vértice, então o canal tem
## de ser do `MultiMesh`; e o vento não pode ser CPU-side, porque reescrever 2 500 transform por quadro
## é o mecanismo exato que o pop-in da 30b acabou de proibir no caminho quente.
##
## Headless não exercita o `RenderingDevice` (registrado no pouso da 23), então nada na suíte pode
## dizer se um `.gdshader` compila. Esta sonda roda **em janela** e é a única testemunha possível: o
## veredito de cada braço é o par (linhas de `SHADER ERROR` no stdout, pixels que mudam entre dois
## instantes de `TIME`). Quatro braços, um processo cada — um erro de shader num braço não pode
## silenciar a leitura dos outros.
##
##   A  `ShaderMaterial` lendo `INSTANCE_CUSTOM` no vértice e levando o tom ao fragmento por `varying`
##   B  `ShaderMaterial` lendo a **cor do MultiMesh** pela função de built-in (`get_multimesh_color`)
##   C  controle: só vento com cor de `uniform` — prova que a régua de pixels se move com shader válido
##   D  `StandardMaterial3D` + `mm.use_colors` + `vertex_color_use_as_albedo` — o caminho **sem shader**
##      para o tom; se A e B caírem, é por aqui que a idade entra e o vento fica adiado.
##
## O `quad` tem a base em `y=0` (`center_offset`) de propósito: o pivô do vento é o pé da planta, e um
## deslocamento proporcional a `y²` é o que faz a ponta bailar e a base ficar cravada no bloco.

const LARGURA := 960
const ALTURA := 540
const FILEIRAS := 20
const COLUNAS := 20
## Frames entre as duas capturas: a 60 Hz são ~0,5 s de `TIME`, tempo suficiente para a fase do seno
## mudar visivelmente e curto o bastante para o braço D (sem shader) servir de controle de movimento.
const VAZAO := 30
## Rodapé e topo excluídos: a UI do projeto não está nesta cena, mas o gradiente do `Environment` não
## pedido pintaria faixas — a régua só conta pixels da faixa onde os quads vivem.
const TOPO_PULO := 60

var _tag: String = "A"
var _quadros: int = 0
var _a: Image = null
var _b: Image = null
var _camera: Camera3D = null
var _mi: MultiMeshInstance3D = null


func _initialize() -> void:
	# Vigia de quadro (**#254**): um `SCRIPT ERROR` dentro de `_initialize` aborta antes do `quit()` e o
	# `SceneTree` segue rodando para sempre — foi assim que quatro processos strandaram nesta bancada.
	process_frame.connect(_vigia)
	var u: PackedStringArray = OS.get_cmdline_user_args()
	for k: int in u.size():
		if u[k].begins_with("bras="):
			_tag = u[k].get_slice("=", 1)
	# A cena nasce **adiada**, não aqui: medida nesta bancada, `root.add_child()` dentro de `_initialize`
	# deixa os nós fora da árvore (`Node not inside tree. Use look_at_from_position() instead.`), a câmera
	# não vira atual e o frame sai inteiro na cor de fundo — que é exatamente como um braço "verde" com
	# `vermelho=0 verde=0` se produz. O adiamento é o que faz a régua medir a cena em vez do vazio.
	_montar.call_deferred()


func _montar() -> void:
	var scen := Node3D.new()
	scen.name = "S33"
	root.add_child(scen)
	# A janela tem tamanho fixo: a régua de pixels compara `vermelho`/`verde` entre braços, e um braço
	# corrido numa janela de outro tamanho não é comparável — é o #60 na régua de pixels.
	root.size = Vector2i(LARGURA, ALTURA)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.02, 0.03, 0.02)
	var we := WorldEnvironment.new()
	we.environment = env
	scen.add_child(we)

	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-42.0, 55.0, 0.0)
	sol.light_energy = 1.2
	scen.add_child(sol)

	_camera = Camera3D.new()
	_camera.position = Vector3(0.0, 1.1, -7.0)
	_camera.fov = 60.0
	scen.add_child(_camera)
	_camera.look_at(Vector3(0.0, 0.6, 0.0), Vector3.UP)
	_camera.make_current()

	var mi := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true
	mm.mesh = _lamina()
	var n: int = FILEIRAS * COLUNAS
	mm.instance_count = n
	for i: int in n:
		var fx: int = i % FILEIRAS
		var fz: int = i / FILEIRAS
		var x: float = (float(fx) - float(FILEIRAS) * 0.5 + 0.5) * 0.62
		var z: float = float(fz) * 0.55
		var yaw: float = float(i % 7) * (TAU / 7.0)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yaw), Vector3(x, 0.0, z)))
		# `r` = fase do vento, `g` = seletor de tom (metade vermelha, metade verde). Os dois canais são
		# o que a régua lê: se o tom por instância não chegar ao fragmento, um dos baldes fica zero.
		mm.set_instance_custom_data(i, Color(float(fx) / float(FILEIRAS - 1), float(i % 2), 0.0, 1.0))
		mm.set_instance_color(i, Color(1.0, 0.12, 0.12) if (i % 2) == 0 else Color(0.12, 1.0, 0.16))
	# A capacidade nasce no teto e nunca é reescrita (**#252** da 30b): aqui ela nasce uma vez, no `setup`
	# sintético, e o que varia é `visible_instance_count`.
	mm.visible_instance_count = n
	mi.multimesh = mm
	mi.material_override = _material(_tag)
	scen.add_child(mi)
	_mi = mi
	print("S33SH arm=%s instancias=%d custom=1 cores=1" % [_tag, n])


## Um quad vertical de 0,44 × 1,00 m com a base em `y=0` e UV em `y` = altura.
func _lamina() -> Mesh:
	var q := QuadMesh.new()
	q.size = Vector2(0.44, 1.0)
	q.center_offset = Vector3(0.0, 0.5, 0.0)
	return q


const _SH_A := """shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform float vento : hint_range(0.0, 1.0) = 0.45;
varying vec4 tom_inst;
void vertex() {
	tom_inst = INSTANCE_CUSTOM;
	float fase = INSTANCE_CUSTOM.r * 6.28318;
	float curvatura = max(VERTEX.y, 0.0);
	curvatura = curvatura * curvatura;
	VERTEX.x += sin(TIME * 2.5 + fase) * vento * curvatura;
}
void fragment() {
	vec3 quente = vec3(0.85, 0.12, 0.10);
	vec3 frio = vec3(0.10, 0.75, 0.18);
	ALBEDO = mix(quente, frio, tom_inst.g);
	ROUGHNESS = 0.85;
}
"""

const _SH_B := """shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform float vento : hint_range(0.0, 1.0) = 0.45;
varying vec4 cor_mm;
void vertex() {
	cor_mm = get_multimesh_color(INSTANCE_ID);
	float fase = float(INSTANCE_ID % 17) / 17.0 * 6.28318;
	float curvatura = max(VERTEX.y, 0.0);
	VERTEX.x += sin(TIME * 2.5 + fase) * vento * curvatura * curvatura;
}
void fragment() {
	ALBEDO = cor_mm.rgb;
	ROUGHNESS = 0.85;
}
"""

const _SH_C := """shader_type spatial;
render_mode cull_disabled, shadows_disabled;
void vertex() {
	float curvatura = max(VERTEX.y, 0.0);
	VERTEX.x += sin(TIME * 2.5 + VERTEX.z * 0.7) * 0.45 * curvatura * curvatura;
}
void fragment() {
	ALBEDO = vec3(0.5, 0.5, 0.5);
	ROUGHNESS = 0.85;
}
"""


func _material(arm: String) -> Material:
	if arm == "D":
		# O caminho **sem** shader: a cor vem do `MultiMesh` e o `StandardMaterial3D` a multiplica quando
		# `vertex_color_use_as_albedo` esta ligado. Sem vento: este braco existe para dizer se a idade na
		# cor tem portante independentemente do shader.
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 0.85
		m.metallic = 0.0
		return m
	var sh := Shader.new()
	sh.resource_name = "S33SH_" + arm
	match arm:
		"B":
			sh.code = _SH_B
		"C":
			sh.code = _SH_C
		_:
			sh.code = _SH_A
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("vento", 0.45)
	return sm


func _vigia() -> void:
	_quadros += 1
	if _quadros == 12:
		_estado()
		_a = _foto()
	elif _quadros == 12 + VAZAO:
		_b = _foto()
	if _quadros >= 12 + VAZAO + 4:
		_veredito()
		quit(0)


## Testemunha de cena, impressa antes da primeira captura: sem estas linhas o "nada no frame" fica como
## adjetivo, e a régua de pixels não diz **qual** das três peças (câmera, contagem, caixa) está errada.
func _estado() -> void:
	var vp: Viewport = root.get_viewport()
	var cam: Camera3D = vp.get_camera_3d()
	var mm: MultiMesh = null
	var gb: Variant = null
	var vis := false
	if _mi != null and _mi.is_inside_tree():
		mm = _mi.multimesh
		gb = _mi.get("global_aabb")             # **#244**: por propriedade não é acessível nesta classe
		vis = _mi.is_visible_in_tree()
	print("S33SH arm=%s camera=%s vis=%s count=%s desenhadas=%s aabb=%s" % [
		_tag, str(cam), str(vis), str(mm.instance_count if mm else -1),
		str(mm.visible_instance_count if mm else -1), str(gb)])


func _foto() -> Image:
	if _camera == null or not _camera.is_inside_tree():
		return null
	return root.get_viewport().get_texture().get_image()


func _veredito() -> void:
	if _a == null or _b == null:
		print("S33SH arm=%s FALTA_IMAGEM a=%s b=%s" % [_tag, str(_a != null), str(_b != null)])
		return
	var w: int = _a.get_width()
	var h: int = _a.get_height()
	var vermelho: int = 0
	var verde: int = 0
	var amostras: int = 0
	var mudou: int = 0
	for y: int in range(TOPO_PULO, h, 2):
		for x: int in range(0, w, 2):
			var pa: Color = _a.get_pixel(x, y)
			var r: int = int(pa.r * 255.0)
			var g: int = int(pa.g * 255.0)
			var bch: int = int(pa.b * 255.0)
			amostras += 1
			if r > g + 40 and r > bch + 40:
				vermelho += 1
			elif g > r + 40 and g > bch + 40:
				verde += 1
			var pb: Color = _b.get_pixel(x, y)
			if absi(r - int(pb.r * 255.0)) + absi(g - int(pb.g * 255.0)) + absi(bch - int(pb.b * 255.0)) > 12:
				mudou += 1
	_a.save_png("res://.tools/_veg33_sh_%s_a.png" % _tag)
	_b.save_png("res://.tools/_veg33_sh_%s_b.png" % _tag)
	print("S33SH arm=%s tam=%dx%d amostras=%d vermelho=%d verde=%d frac_mudou=%.4f" % [
		_tag, w, h, amostras, vermelho, verde, float(mudou) / float(maxi(1, amostras))])
