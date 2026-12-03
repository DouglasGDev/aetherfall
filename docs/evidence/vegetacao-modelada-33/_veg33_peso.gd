extends SceneTree
## Sonda de instrumento (gitignored): **o que a instância carrega** — pauta 33 §3, o achado do **#253**.
##
## A pauta mediu duas vezes a mesma malha e as duas sondas divergem: o banco (`_veg32_measure.gd`) leu a
## caixa do **nó** e achou o pé em `y=-0,05`; a carga (`_veg33_load.gd`) leu `mesh.get_aabb()` e achou
## `-0,00`. Os dois estão certos e a diferença é o transform do nó. Isso importa porque um `MultiMesh`
## **substitui** a cadeia de nós pelo transform da instância: se o desenhador só copiar a malha crua e
## plantá-la em `base_y`, o pente de 5 cm que o autor do pacote esculpiu desaparece e a relva fica
## flutuando meia palma acima do bloco — que é exatamente o "não fica crescendo do nada / encostado no
## chão" que o dono pediu.
##
## Então esta sonda responde três perguntas antes de qualquer linha em `src/`:
##
## 1. **Qual é o transform relativo à raiz da cena**, para cada um dos dez arquivos adotados? Se for só
##    translação, o desenhador pode somar a translação na origem da instância. Se houver rotação ou
##    escala, somar **não** é o mesmo que compor, e o valor tem de entrar na geometria.
## 2. **Onde fica o pé da caixa composta** (os oito cantos do `aabb` transformados pela cadeia), em cada
##    arquivo? É o número que vira `ASSADO[k]` no desenhador — colhido, não digitado.
## 3. **A API de cocção existe** em 4.7.2? `SurfaceTool.xform`, `append_arrays_from`, `commit_to_arrays`
##    e `ArrayMesh.add_surface_from_arrays` são conferidos por `ClassDB` **antes** de chamar, porque o
##    `SCRIPT ERROR` de um nome errado dentro de `_initialize` derruba a sonda e deixa o processo vivo
##    (o **#254**, pago duas vezes nesta perna).
##
## Nada aqui escreve no jogo: é régua de leitura. O `--check-only` não substitui esta corrida, porque a
## pergunta é de **valor**, não de sintaxe.

const PASTA: String = "res://assets/vegetation/"

## Os dez adotados, na ordem das espécies do estado (`Vegetation.SP_NOMES[1..10]`). O `ground_grass`
## instalado **não** entra: é o braço rejeitado com número no §2/§4 da pauta (`ay=0,00`).
const ARQ: Array[String] = [
	"grass_leafs", "crops_leafsStageA", "plant_flatTall", "plant_bushSmall", "flower_redA",
	"flower_yellowA", "flower_purpleA", "crops_bambooStageA", "mushroom_tan", "lily_small",
]
const APELA: Array[String] = [
	"capim", "samambaia", "junco", "musso", "flor_vermelha",
	"flor_amarela", "flor_roxa", "taipa", "cogumelo", "nenufar",
]


var _frames: int = 0


func _initialize() -> void:
	# Vigia do #254: sem esta linha a sonda que aborta no meio deixa processo vivo e log truncado.
	process_frame.connect(_vigia)
	print("P33 api xform=%s append=%s commit_to_arrays=%s add_surface=%s" % [
		str(ClassDB.class_has_method("SurfaceTool", "xform")),
		str(ClassDB.class_has_method("SurfaceTool", "append_arrays_from")),
		str(ClassDB.class_has_method("SurfaceTool", "commit_to_arrays")),
		str(ClassDB.class_has_method("ArrayMesh", "add_surface_from_arrays"))])
	for k: int in ARQ.size():
		var res: Resource = load(PASTA + ARQ[k] + ".glb")
		if res == null or not (res is PackedScene):
			print("P33 k=%d nome=%s carga=NULA" % [k, APELA[k]])
			continue
		var raiz: Node = (res as PackedScene).instantiate()
		if raiz == null:
			print("P33 k=%d nome=%s instancia=NULA" % [k, APELA[k]])
			continue
		var mi: MeshInstance3D = _primeiro_mi(raiz)
		if mi == null:
			print("P33 k=%d nome=%s sem_mesh" % [k, APELA[k]])
			raiz.free()
			continue
		var t: Transform3D = _ate(raiz, mi)
		var m: Mesh = mi.mesh
		var bruto: AABB = m.get_aabb()
		var composto: AABB = _caixa(t, bruto)
		var b: Basis = t.basis
		var e: Vector3 = b.get_euler()
		# `trivial` = a base é identidade: aí somar a translação na origem da instância **é** o mesmo que
		# cozinhar o transform na geometria. Com rotação ou escala, não é, e o desenhador tem de cozinhar.
		print("P33 k=%d nome=%s nos=%d surf=%d" % [k, APELA[k], _profundidade(raiz, mi), m.get_surface_count()])
		print("P33 k=%d cadeia_y=%.4f escala=(%.4f,%.4f,%.4f) euler=(%.1f,%.1f,%.1f) trivial=%s det=%.4f" % [
			k, t.origin.y, b.get_scale().x, b.get_scale().y, b.get_scale().z,
			rad_to_deg(e.x), rad_to_deg(e.y), rad_to_deg(e.z),
			str(b.is_equal_approx(Basis.IDENTITY)), b.determinant()])
		print("P33 k=%d bruto_pe=%.4f bruto_top=%.4f composto_pe=%.4f composto_top=%.4f" % [
			k, bruto.position.y, bruto.position.y + bruto.size.y,
			composto.position.y, composto.position.y + composto.size.y])
		# A equivalência de que o desenhador depende: com base identidade, `origem + malha crua` tem de dar
		# a mesma caixa que `cadeia ∘ malha crua`. Os quatro números acima são a hipótese; esta linha é a
		# asserção, porque "trivial=true" é uma propriedade da base e não uma prova sobre o pé da planta.
		var bate: bool = (absf((bruto.position.y + t.origin.y) - composto.position.y) < 0.0005) \
				and (absf((bruto.position.y + bruto.size.y + t.origin.y) - (composto.position.y + composto.size.y)) < 0.0005)
		print("P33 k=%d nome=%s soma_bate=%s delta_pe=%.5f" % [
			k, APELA[k], str(bate), absf((bruto.position.y + t.origin.y) - composto.position.y)])
		_cozinha(k, m, t)
		raiz.free()
	quit(0)


## Testa a **cocção**: transformar os vértices (e normais/tangentes) de cada superfície pelo transform da
## cadeia e recriar a malha. Imprime `cozinha=SEM_API` ou `cozinha=COMMIT_NULO` quando o caminho não existe
## ou falha; `cozinha=sim` com a superfície, os triângulos e o pé da caixa recriada quando existe.
func _cozinha(k: int, m: Mesh, t: Transform3D) -> void:
	if not ClassDB.class_has_method("SurfaceTool", "xform") \
			or not ClassDB.class_has_method("SurfaceTool", "append_arrays_from") \
			or not ClassDB.class_has_method("ArrayMesh", "add_surface_from_arrays"):
		print("P33 k=%d cozinha=SEM_API" % k)
		return
	var nova := ArrayMesh.new()
	var soma_tri: int = 0
	var indexadas: int = 0
	for s: int in m.get_surface_count():
		var arrays: Array = m.surface_get_arrays(s)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.append_arrays_from(arrays)
		st.xform(t)
		var destino: Array = []
		if ClassDB.class_has_method("SurfaceTool", "commit_to_arrays"):
			# Assinatura medida em 4.7.2: `commit_to_arrays()` **sem argumentos**, devolvendo o Array.
			# A forma com dois parâmetros que a primeira versão desta sonda usou é do Godot 3 e o
			# `--check-only` não a vê — só a corrida, que falhou em parse com três SCRIPT ERROR.
			destino = st.commit_to_arrays()
		else:
			# Sem o método, o caminho é o `commit()` por superfície: a malha sairia com uma superfície por
			# `ArrayMesh`, então a checagem 3 do gate (`surf` igual ao asset) continuaria conferível.
			var mm: ArrayMesh = st.commit()
			if mm == null:
				print("P33 k=%d cozinha=COMMIT_NULO" % k)
				return
			destino = mm.surface_get_arrays(0)
		nova.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, destino)
		var idx: Variant = destino[Mesh.ARRAY_INDEX]
		if idx is PackedInt32Array:
			indexadas += 1
			soma_tri += (idx as PackedInt32Array).size() / 3
		elif idx == null:
			var vx: Variant = destino[Mesh.ARRAY_VERTEX]
			if vx is PackedVector3Array:
				soma_tri += (vx as PackedVector3Array).size() / 3
	var caixa: AABB = nova.get_aabb()
	var v: PackedVector3Array = nova.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	print("P33 k=%d cozinha=sim surf=%d tri=%d indexadas=%d/%d pe=%.4f top=%.4f vert0=(%.3f,%.3f,%.3f)" % [
		k, nova.get_surface_count(), soma_tri, indexadas, m.get_surface_count(), caixa.position.y,
		caixa.position.y + caixa.size.y, v[0].x, v[0].y, v[0].z])


func _vigia() -> void:
	_frames += 1
	if _frames >= 240:
		print("P33 VIGIA sem quit() apos %d quadros — o corpo da sonda abortou" % _frames)
		quit(1)


## O transform de `n` **relativo à raiz da cena instanciada**, compondo a cadeia inteira inclusive a
## translação que o importador escreveu na própria raiz. `global_transform` não serve: fora da árvore a
## função devolve o transform local e a cadeia some — é o mecanismo do **#253**.
func _ate(raiz: Node, n: Node) -> Transform3D:
	var cadeia: Array[Node3D] = []
	var cur: Node = n
	while cur != null and cur != raiz:
		if cur is Node3D:
			cadeia.push_front(cur as Node3D)
		cur = cur.get_parent()
	if cur == null:
		return Transform3D()
	if raiz is Node3D:
		cadeia.push_front(raiz as Node3D)
	var out := Transform3D()
	for p: Node3D in cadeia:
		out = out * p.transform
	return out


## A caixa do `aabb` bruto transportada pelo transform: os oito cantos, mínimo e máximo de Y. É a
## grandeza que decide onde a planta **pisa**, não a caixa da malha crua.
func _caixa(t: Transform3D, a: AABB) -> AABB:
	var min := Vector3(INF, INF, INF)
	var max := Vector3(-INF, -INF, -INF)
	var cantos: Array[Vector3] = [
		Vector3(a.position.x, a.position.y, a.position.z),
		Vector3(a.position.x + a.size.x, a.position.y, a.position.z),
		Vector3(a.position.x, a.position.y + a.size.y, a.position.z),
		Vector3(a.position.x + a.size.x, a.position.y + a.size.y, a.position.z),
		Vector3(a.position.x, a.position.y, a.position.z + a.size.z),
		Vector3(a.position.x + a.size.x, a.position.y, a.position.z + a.size.z),
		Vector3(a.position.x, a.position.y + a.size.y, a.position.z + a.size.z),
		Vector3(a.position.x + a.size.x, a.position.y + a.size.y, a.position.z + a.size.z),
	]
	for c: Vector3 in cantos:
		var p: Vector3 = (t.basis * c) + t.origin
		min = min.min(p)
		max = max.max(p)
	return AABB(min, max - min)


func _primeiro_mi(raiz: Node) -> MeshInstance3D:
	var stack: Array[Node] = [raiz]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			return n as MeshInstance3D
		for c: Node in n.get_children():
			stack.append(c)
	return null


## Quantos nós há da raiz até o portador da malha (inclusive os dois) — a testemunha de que a cadeia é de
## um nível e não de três, que é o que decide se o transform do meio precisa de atenção.
func _profundidade(raiz: Node, n: Node) -> int:
	var d: int = 0
	var cur: Node = n
	while cur != null:
		d += 1
		if cur == raiz:
			return d
		cur = cur.get_parent()
	return -1
