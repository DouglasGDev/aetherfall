extends SceneTree
## Sonda de instrumento (gitignored): o que custa **carregar** os dez `.glb` da pauta 33 dentro do
## processo, e o que cada malha traz de fato — triângulos, `aabb` natural, se há cor de vértice,
## textura ou material. Nada aqui é código de jogo: é a régua que decide se "buscar modelo da internet"
## cabe no boot, e o número que a pauta 33 §3.1 publica em vez da minha multiplicação de cabeça.
##
## As três grandezas que a pauta precisa e que só uma corrida dá:
##
## 1. **custo de `load()`**: o histórico da casa é o boot (936–962 ms de geração, 4,2–5,0 s de malharia),
##    então dez `load()` de `.glb` têm de entrar com soma medida, não com "é pequeno";
## 2. **tamanho natural por malha** (`aabb`): é o que normaliza a escala da instância — sem ele o
##    "1,5 m de junco" vira chute, e o capim de 0,14 m desenhado em 1,5 m é o "modelo atrevido" que o
##    dono recusou;
## 3. **o que a malha carrega**: `comcor` e `texslot` decidem se o único canal por planta é a
##    **cor de instância** do `MultiMesh` (pauta §3.3) — se algum `.glb` trouxesse `COLOR` ou textura, a
##    promessa de "idade na cor por instância" teria dois portadores e a régua errada.


## O caminho é **proposital** o do banco gitignored: esta sonda mede o arquivo, não a árvore do jogo.
## Quando o asset for instalado em `assets/vegetation/`, a checagem de gate do jogo passa a ler o
## caminho rastreado e esta folha vira testemunha do instrumento (regra: instrumento fora, número dentro).
const ARQ: Array[String] = [
	"res://models/_veg32/grass_leafs.glb",
	"res://models/_veg32/crops_leafsStageA.glb",
	"res://models/_veg32/plant_flatTall.glb",
	"res://models/_veg32/ground_grass.glb",
	"res://models/_veg32/flower_redA.glb",
	"res://models/_veg32/flower_yellowA.glb",
	"res://models/_veg32/flower_purpleA.glb",
	"res://models/_veg32/crops_bambooStageA.glb",
	"res://models/_veg32/mushroom_tan.glb",
	"res://models/_veg32/lily_small.glb",
	# Os dois braços do pool do musso, medidos na mesma corrida: `ground_grass` é o plão de 1 × 1 m e
	# altura **zero** (ay=0,00) — a forma que existe hoje em código, então trocá-la por ela mesma não é
	# "modelo"; `plant_bushSmall` é o tufo de 0,21 m que a pauta 33 escolhe. O rejeitado fica na mesa
	# com número, não fora dela.
	"res://models/_veg32/plant_bushSmall.glb",
]

## Nome curto que a pauta usa na tabela, na mesma ordem de `ARQ`.
const APELA: Array[String] = [
	"capim", "samambaia", "junco", "musso_plao", "flor_vermelha",
	"flor_amarela", "flor_roxa", "taipa", "cogumelo", "nenufar",
	"musso_bush",
]


func _initialize() -> void:
	# Vigia de quadro: um `SCRIPT ERROR` dentro de `_initialize` aborta a função antes do `quit()`,
	# e o `SceneTree` segue rodando para sempre — foi assim que duas corridas desta sonda
	# strandaram dois processos (2026-12-02). O vigia dá veredito e exit 1 em vez de silêncio.
	process_frame.connect(_vigia)
	var t_total: int = Time.get_ticks_usec()
	var soma_tri: int = 0
	var soma_kb: int = 0
	var soma_carga: int = 0
	var com_canal: int = 0
	for k: int in ARQ.size():
		var t0: int = Time.get_ticks_usec()
		var res: Resource = load(ARQ[k])
		var t1: int = Time.get_ticks_usec()
		if res == null:
			print("L33 %s load=NULO" % APELA[k])
			continue
		var m: Mesh = _primeira_malha(res)
		if m == null:
			print("L33 %s malha=NULA tipo=%s" % [APELA[k], res.get_class()])
			continue
		var tri: int = 0
		var vert: int = 0
		var comcor: int = 0
		var texslot: int = 0
		var mats: int = 0
		for s: int in m.get_surface_count():
			var arrays: Array = m.surface_get_arrays(s)
			if arrays.size() > Mesh.ARRAY_INDEX:
				var idx: Variant = arrays[Mesh.ARRAY_INDEX]
				if idx is PackedInt32Array:
					tri += (idx as PackedInt32Array).size() / 3
				var vtx: Variant = arrays[Mesh.ARRAY_VERTEX]
				if vtx is PackedVector3Array:
					vert += (vtx as PackedVector3Array).size()
				var col: Variant = arrays[Mesh.ARRAY_COLOR]
				if col is PackedColorArray:
					comcor += (col as PackedColorArray).size()
			# `texslot` é o que diz se o asset precisa de texture set junto: se passar de zero, a
			# promessa "leve, sem pack de textura" cai e o budget de `assets/` muda de grandeza.
			var mat: Material = m.surface_get_material(s)
			if mat != null:
				mats += 1
			if mat is StandardMaterial3D:
				var sm: StandardMaterial3D = mat as StandardMaterial3D
				for tx: int in range(StandardMaterial3D.TEXTURE_MAX):
					if sm.get_texture(tx) != null:
						texslot += 1
		var aabb: AABB = m.get_aabb()
		var f: FileAccess = FileAccess.open(ARQ[k], FileAccess.READ)
		var kb: int = 0
		if f != null:
			kb = f.get_length() / 1024
			f.close()
		soma_tri += tri
		soma_kb += kb
		soma_carga += (t1 - t0)
		if comcor > 0 or texslot > 0:
			com_canal += 1
		print("L33 %s tri=%d vert=%d comcor=%d texslot=%d mats=%d ax=%.2f ay=%.2f az=%.2f y=%.2f..%.2f kb=%d load_us=%d" % [
			APELA[k], tri, vert, comcor, texslot, mats,
			aabb.size.x, aabb.size.y, aabb.size.z, aabb.position.y, aabb.position.y + aabb.size.y,
			kb, t1 - t0])
	print("F33 malhas=%d tri_soma=%d kb_soma=%d carga_us=%d por_carga_us=%d com_canal_de_cor=%d wall_us=%d" % [
		ARQ.size(), soma_tri, soma_kb, soma_carga, soma_carga / maxi(1, ARQ.size()), com_canal,
		Time.get_ticks_usec() - t_total])
	quit(0)


## Quantos quadros ociosos a sonda tolera sem chamar `quit()` antes de se declarar morta.
var _frames: int = 0


func _vigia() -> void:
	_frames += 1
	if _frames >= 120:
		print("F33 VIGIA sem quit() apos %d quadros — o corpo da sonda abortou" % _frames)
		quit(1)


## O `.glb` importado chega como `PackedScene`: a malha mora dentro do primeiro `MeshInstance3D`.
## Percorre a árvore em vez de assumir um nome de nó, porque o nome que o importador escreve é do
## pacote, não nosso.
func _primeira_malha(res: Resource) -> Mesh:
	if res is Mesh:
		return res as Mesh
	if res is PackedScene:
		var node: Node = (res as PackedScene).instantiate()
		if node == null:
			return null
		var found: Mesh = null
		var stack: Array[Node] = [node]
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
				found = (n as MeshInstance3D).mesh
				break
			for c: Node in n.get_children():
				stack.append(c)
		node.free()
		return found
	return null
