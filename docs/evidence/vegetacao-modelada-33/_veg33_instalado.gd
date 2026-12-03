extends SceneTree
## Sonda de instrumento (a irmã de `_veg33_load.gd`, com o alvo trocado): esta carrega os onze `.glb`
## do caminho **rastreado** — `res://assets/vegetation/` — e não do banco gitignored `models/_veg32/`.
## A troca é o que a folha anterior previa no próprio cabeçalho (`_veg33_load.gd:19-21`): "quando o
## asset for instalado em `assets/vegetation/`, a checagem de gate do jogo passa a ler o caminho
## rastreado e esta folha vira testemunha do instrumento". Ela virou; esta é a régua.
##
## Duas coisas só esta corrida pode afirmar, e nenhuma é o número de triângulos:
##
## 1. **o sidecar gerado pelo `--import` é carregável**: `load()` no `.glb` rastreado devolve um
##    `PackedScene` com um `MeshInstance3D` dentro. Se algum `.import` estivesse torto, o veredito sai
##    `malha=NULA`/`load=NULO` — e o jogo do `Rodar.bat` do dono mostraria planta nenhuma;
## 2. **a malha instalada é a malha medida**: os `tri`/`kb`/`aabb` têm de bater com os do banco, porque
##    a instalação foi cópia byte a byte (`_veg33_instala.py`, exit 1 se divergir do membro do zip).
##    Bater é a confirmação de que o `--import` não retopologizou nem reescalou nada; não bater é o
##    contrário, e o número publicado na proviência estaria errado.
##
## O par de corrida (banco → instalado) está na tabela de origem dos números de
## [`docs/vegetation-provenance.md`](../../vegetation-provenance.md).


## Os onze nomes da pauta 33 §9, na mesma ordem de `APELA` e do `ESCOLHIDAS` do instrumento de
## instalação. Só o prefixo muda em relação a `_veg33_load.gd`, e é ele que esta folha mede.
const BASE: String = "res://assets/vegetation/"
const ARQ: Array[String] = [
	"grass_leafs.glb",
	"crops_leafsStageA.glb",
	"plant_flatTall.glb",
	"ground_grass.glb",
	"flower_redA.glb",
	"flower_yellowA.glb",
	"flower_purpleA.glb",
	"crops_bambooStageA.glb",
	"mushroom_tan.glb",
	"lily_small.glb",
	"plant_bushSmall.glb",
]

## Nome curto que a pauta usa na tabela, na mesma ordem de `ARQ`.
const APELA: Array[String] = [
	"capim", "samambaia", "junco", "musso_plao", "flor_vermelha",
	"flor_amarela", "flor_roxa", "taipa", "cogumelo", "nenufar",
	"musso_bush",
]

## O que a irmã do banco mediu, copiado de `v33_load_assets.log` (a linha `L33` de cada espécie).
## Está aqui como **expectativa declarada**, não como verdade: a sonda compara e imprime o par, então
## um `DIFere` nesta corrida é a testemunha de que a instalação mudou a malha — e não há motivo para
## mudar, porque o `_veg33_instala.py` conferiu o hash contra o membro do zip.
const TRI_DO_BANCO: Array[int] = [36, 76, 32, 2, 76, 76, 76, 276, 48, 52, 16]
const KB_DO_BANCO: Array[int] = [4, 6, 3, 1, 6, 6, 6, 21, 5, 5, 3]


func _initialize() -> void:
	# Vigia de quadro, herança do #254: um `SCRIPT ERROR` dentro de `_initialize` aborta a função antes
	# do `quit()`, o `SceneTree` segue rodando para sempre e a corrida strandeda um processo — foi assim
	# duas vezes em 2026-12-02. O vigia dá veredito e exit 1 em vez de silêncio.
	process_frame.connect(_vigia)
	var t_total: int = Time.get_ticks_usec()
	var soma_tri: int = 0
	var soma_kb: int = 0
	var soma_carga: int = 0
	var com_canal: int = 0
	var iguais: int = 0
	for k: int in ARQ.size():
		var caminho: String = BASE + ARQ[k]
		var t0: int = Time.get_ticks_usec()
		var res: Resource = load(caminho)
		var t1: int = Time.get_ticks_usec()
		if res == null:
			print("L33I %s load=NULO" % APELA[k])
			continue
		var m: Mesh = _primeira_malha(res)
		if m == null:
			print("L33I %s malha=NULA tipo=%s" % [APELA[k], res.get_class()])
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
			# `texslot` é o que decide se a promessa "leve, sem pack de textura" continua de pé depois
			# da instalação: se passar de zero, o budget de `assets/` muda de grandeza.
			var mat: Material = m.surface_get_material(s)
			if mat != null:
				mats += 1
			if mat is StandardMaterial3D:
				var sm: StandardMaterial3D = mat as StandardMaterial3D
				for tx: int in range(StandardMaterial3D.TEXTURE_MAX):
					if sm.get_texture(tx) != null:
						texslot += 1
		var aabb: AABB = m.get_aabb()
		var f: FileAccess = FileAccess.open(caminho, FileAccess.READ)
		var kb: int = 0
		if f != null:
			kb = f.get_length() / 1024
			f.close()
		soma_tri += tri
		soma_kb += kb
		soma_carga += (t1 - t0)
		if comcor > 0 or texslot > 0:
			com_canal += 1
		var bate: bool = (tri == TRI_DO_BANCO[k] and kb == KB_DO_BANCO[k])
		if bate:
			iguais += 1
		print("L33I %s tri=%d vert=%d comcor=%d texslot=%d mats=%d ax=%.2f ay=%.2f az=%.2f y=%.2f..%.2f kb=%d load_us=%d banco=%d/%d %s" % [
			APELA[k], tri, vert, comcor, texslot, mats,
			aabb.size.x, aabb.size.y, aabb.size.z, aabb.position.y, aabb.position.y + aabb.size.y,
			kb, t1 - t0, TRI_DO_BANCO[k], KB_DO_BANCO[k], "IGUAL" if bate else "DIFere"])
	print("F33I malhas=%d iguais_ao_banco=%d tri_soma=%d kb_soma=%d carga_us=%d por_carga_us=%d com_canal_de_cor=%d wall_us=%d" % [
		ARQ.size(), iguais, soma_tri, soma_kb, soma_carga, soma_carga / maxi(1, ARQ.size()), com_canal,
		Time.get_ticks_usec() - t_total])
	quit(0)


## Quantos quadros ociosos a sonda tolera sem chamar `quit()` antes de se declarar morta.
var _frames: int = 0


func _vigia() -> void:
	_frames += 1
	if _frames >= 120:
		print("F33I VIGIA sem quit() apos %d quadros — o corpo da sonda abortou" % _frames)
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
