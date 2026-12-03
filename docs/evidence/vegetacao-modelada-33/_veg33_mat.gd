extends SceneTree
## Sonda da 33 (§5/§9 do dossiê, instrumento): o que a malha `.glb` importa trazendo consigo.
##
## A pergunta que o desenhador precisa respondida antes de escrever o shader: **há UV e há textura?**
## O braço A do §5 pinta o albedo com `mix(quente, frio, INSTANCE_CUSTOM.g)` chapado — isso serve para a
## régua de baldes de cor do spike, onde a cor era justamente o que se media. Num corpo real do jogo a
## paleta do Kenney é o que separa a folha da flor, e um shader que não carriesse a cor base devolveria
## dez poças de cor chapada igual, que é a queixa do dono com outro nome. Então a sonda colhe, por
## arquivo e por superfície:
##
## - **presença de atributo**, lida do **slot** do array (`arrays[Mesh.ARRAY_TEX_UV]`) porque o slot é o
##   valor, e a máscara `surface_get_format()` sai ao lado como testemunha com o `extra=` do que ela tem
##   fora das constantes nomeadas — ver o bloco `#266` abaixo do `const`, onde a versão anterior deste
##   instrumento errava;
## - `idx=` / `tri=`: se a malha é indexada e quantos triângulos tem, que é a base do `tri_de_flora` do
##   gate (**#204**) — o §9 da pauta corrigiu uma soma digitada à mão exatamente porque o número tem de
##   vir do arquivo;
## - `tex=`/`texpx=`: a `AlbedoTexture` que o material importado carrega, com a medida dela, porque o
##   shader precisa saber se amostra alguma coisa;
## - `alb=`: o `albedo_color` multiplicativo do material (Kenney usa paleta + tint), e `cull=`: o modo de
##   corte, que decide se lâmina de folha some de costas.
##
## Nada aqui assere: a sonda imprime e sai. O veredito é a linha `M33 fim`, e o watchdog é o **#254** da
## casa — uma sonda que trava tem de sair vermelha, não ficar viva na mesa. A forma dele é a do
## `_veg33_peso.gd`: `process_frame.connect(_vigia)` antes do corpo e `quit(0)` no fim.

const APELA: PackedStringArray = [
	"capim", "samambaia", "junco", "musso", "flor_vermelha",
	"flor_amarela", "flor_roxa", "taipa", "cogumelo", "nenufar",
]
const ARQ: PackedStringArray = [
	"res://assets/vegetation/grass_leafs.glb",
	"res://assets/vegetation/crops_leafsStageA.glb",
	"res://assets/vegetation/plant_flatTall.glb",
	"res://assets/vegetation/plant_bushSmall.glb",
	"res://assets/vegetation/flower_redA.glb",
	"res://assets/vegetation/flower_yellowA.glb",
	"res://assets/vegetation/flower_purpleA.glb",
	"res://assets/vegetation/crops_bambooStageA.glb",
	"res://assets/vegetation/mushroom_tan.glb",
	"res://assets/vegetation/lily_small.glb",
]
## Bits de `Mesh.ArrayFormat` que a sonda nomeia. A primeira versão desta folha tinha `BIT_NORM = 8` e
## `BIT_TAN = 32` — os valores do **Godot 3**, onde 8 é `ARRAY_NORMAL` e 32 é `ARRAY_TANGENT`. Em 4.x 8 é
## `COLOR` e 32 é `TEX_UV2`, então o log imprimia `norm=false tan=false` para malhas que **têm** normal e
## tangente (os bits 2 e 4 da máscara). É o #44/#56 ao contrário: a régua não estava muda, estava
## mentindo. Agora os testes usam as constantes da própria classe e a presença real é lida do **slot** do
## array; o que a máscara tiver fora dessas constantes sai impresso como `extra=`, para o log não afirmar
## que decodifica o que não decodifica (#266).


var _frames: int = 0


func _initialize() -> void:
	# Vigia do #254: conectado **antes** do corpo. A versão anterior esperava `root.frame_changed` dentro
	# de um `while`, o `root` de um `SceneTree` de `--script` é um `Window` e não tem esse sinal — o
	# SCRIPT ERROR derrubava o `quit(0)` e deixava o processo vivo com o log completo na mesa.
	process_frame.connect(_vigia)
	print("M33 godot=%s" % Engine.get_version_info().get("string", "?"))
	# A chave de leitura do `fmt=` deste log: os valores reais das constantes nesta engine, colhidos do
	# `ClassDB` pela sonda `_veg33_bits.gd` e conferidos aqui. O que a casa não sabia: em 4.7.2
	# `ARRAY_FORMAT_INDEX` vale **4096** (256 é `CUSTOM2`) e o bit 1<<29 é `ARRAY_FLAG_COMPRESS_ATTRIBUTES`
	# — as malhas do pacote importam com atributos comprimidos, e a primeira versão desta sonda chamou
	# aquilo de `COLOR` por ter digitado a tabela do Godot 3.
	print("M33 bits vertex=%d normal=%d tangent=%d color=%d tex_uv=%d tex_uv2=%d index=%d comprime=%d" % [
		Mesh.ARRAY_FORMAT_VERTEX, Mesh.ARRAY_FORMAT_NORMAL, Mesh.ARRAY_FORMAT_TANGENT,
		Mesh.ARRAY_FORMAT_COLOR, Mesh.ARRAY_FORMAT_TEX_UV, Mesh.ARRAY_FORMAT_TEX_UV2,
		Mesh.ARRAY_FORMAT_INDEX, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES])
	var conhecida: int = Mesh.ARRAY_FORMAT_VERTEX | Mesh.ARRAY_FORMAT_NORMAL | Mesh.ARRAY_FORMAT_TANGENT \
		| Mesh.ARRAY_FORMAT_COLOR | Mesh.ARRAY_FORMAT_TEX_UV | Mesh.ARRAY_FORMAT_TEX_UV2 \
		| Mesh.ARRAY_FORMAT_INDEX | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES
	for k: int in ARQ.size():
		var mi: PackedScene = load(ARQ[k]) as PackedScene
		if mi == null:
			print("M33 k=%d nome=%s CARGA_NULA %s" % [k, APELA[k], ARQ[k]])
			continue
		var raiz: Node = mi.instantiate()
		var inst: MeshInstance3D = _primeiro_mi(raiz)
		if inst == null:
			print("M33 k=%d nome=%s SEM_MESH" % [k, APELA[k]])
			raiz.free()
			continue
		var m: Mesh = inst.mesh
		var soma_tri: int = 0
		var com_uv: int = 0
		var com_tex: int = 0
		for s: int in m.get_surface_count():
			var arrays: Array = m.surface_get_arrays(s)
			var fmt: int = m.surface_get_format(s)
			# Presença lida do **slot**, que é o valor, e não da máscara, que é um código.
			var tem_vert: bool = arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array \
				and (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() > 0
			var tem_norm: bool = arrays[Mesh.ARRAY_NORMAL] is PackedVector3Array \
				and (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array).size() > 0
			var tem_tan: bool = arrays[Mesh.ARRAY_TANGENT] is PackedFloat32Array \
				and (arrays[Mesh.ARRAY_TANGENT] as PackedFloat32Array).size() > 0
			var tem_uv: bool = arrays[Mesh.ARRAY_TEX_UV] is PackedVector2Array \
				and (arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array).size() > 0
			var idx: Variant = arrays[Mesh.ARRAY_INDEX]
			var tri: int = 0
			if idx is PackedInt32Array:
				tri = (idx as PackedInt32Array).size() / 3
			elif tem_vert:
				tri = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
			soma_tri += tri
			if tem_uv:
				com_uv += 1
			var mat: Material = m.surface_get_material(s)
			var tex_txt: String = "sem_material"
			var texpx: String = "-"
			var alb: String = "-"
			var cull: String = "-"
			if mat is StandardMaterial3D:
				var sm: StandardMaterial3D = mat as StandardMaterial3D
				var t: Texture2D = sm.albedo_texture
				if t != null:
					com_tex += 1
					tex_txt = "%s" % t.resource_name
					texpx = "%dx%d" % [t.get_width(), t.get_height()]
				else:
					tex_txt = "nula"
					texpx = "0x0"
				alb = "%.2f,%.2f,%.2f,%.2f" % [sm.albedo_color.r, sm.albedo_color.g, sm.albedo_color.b, sm.albedo_color.a]
				cull = str(sm.cull_mode)
			print("M33 k=%d nome=%s surf=%d fmt=%d extra=%d vert=%s norm=%s tan=%s uv=%s color=%s idx=%s tri=%d tex=%s texpx=%s alb=%s cull=%s" % [
				k, APELA[k], s, fmt, fmt & ~conhecida,
				str(tem_vert), str(tem_norm), str(tem_tan), str(tem_uv),
				str(arrays[Mesh.ARRAY_COLOR] is PackedColorArray),
				str(idx != null), tri, tex_txt, texpx, alb, cull])
			# A máscara tem de bater com o slot nas três grandezas que o shader usa. Divergindo, a
			# divergência é o achado e o log imprime os dois lados em vez de escolher um.
			var bate: bool = (fmt & Mesh.ARRAY_FORMAT_TEX_UV != 0) == tem_uv \
				and (fmt & Mesh.ARRAY_FORMAT_NORMAL != 0) == tem_norm \
				and (fmt & Mesh.ARRAY_FORMAT_TANGENT != 0) == tem_tan
			print("M33 k=%d nome=%s surf=%d mascara_bate_com_slot=%s" % [k, APELA[k], s, str(bate)])
		var caixa: AABB = m.get_aabb()
		print("M33 k=%d nome=%s surf_total=%d tri=%d com_uv=%d com_tex=%d pe=%.4f top=%.4f" % [
			k, APELA[k], m.get_surface_count(), soma_tri, com_uv, com_tex, caixa.position.y,
			caixa.position.y + caixa.size.y])
		raiz.free()
	print("M33 fim")
	quit(0)


func _primeiro_mi(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n as MeshInstance3D
	for c: Node in n.get_children():
		var r: MeshInstance3D = _primeiro_mi(c)
		if r != null:
			return r
	return null


## 240 quadros de vida: o `quit(0)` do corpo chega antes, então este laço só dispara se o corpo abortar
## (**#254**) — e nesse caso a sonda sai **vermelha**, com a linha que nomeia o quadro em que parou.
func _vigia() -> void:
	_frames += 1
	if _frames >= 240:
		print("M33 VIGIA sem quit() apos %d quadros — o corpo da sonda abortou" % _frames)
		quit(1)
