class_name VegetationFx
extends Node3D
## O desenhador do campo (dossie 30 §2, §3): **um** nó novo, com **quatro** `MultiMeshInstance3D` — um por
## espécie desenhável, porque `V_NADA` não tem forma. O estado é do `Vegetation` (`RefCounted`, sem corpo
## visual); este nó só lê o campo e escreve transform de instância.
##
## O que ele **não** faz, e é o contrato que a perna assina: não chama `set_block`, não suja chunk, não
## entra em `_dirty`, não toca em `AetherField`, `Player` nem em RNG da simulação — e não segura referência a
## nenhum dos três. Por isso o teto dele não é o da malharia: `MESH_FRAME_BUDGET_US`
## ([`voxel_world.gd:55`](../world/voxel_world.gd#L55)) é perguntado dentro de `build_chunk_mesh` e nada aqui
## passa por lá. É o **#204** nomeado: `triangle_count()` e `mesh_frame_worst()` seguem cegos a instância, e a
## régua desta peça é a colheita abaixo (`pior_us`, `transform_escritos`), escrita **antes** de qualquer teto
## de tempo seu. O precedente de colheita é o `RainFx`, que já publica `us_total`, `us_por_quadro` e
## `us_pico` ([`rain_fx.gd:95-141`](rain_fx.gd#L95-L141)).
##
## Nenhum `new()` dentro de frame: pool, malhas e materiais nascem no `setup()`, pelo mesmo motivo declarado
## pelo `WaterFx` no topo do arquivo dele (§2 da pauta 23) — a casa não tem colheita de alocação no caminho
## quente, então não se abre fonte nova dela sem instrumento.

## As quatro espécies que têm corpo. `V_NADA` fica fora de propósito: desenhar coluna vazia seria pagar
## 16 384 transform por quadro para não mostrar nada. Os ids são lidos do **estado**, não copiados para cá:
## espécie desenhada com id diferente do campo é planta invisível com o censo dizendo o contrário.
const ESP_DECEN: Array[int] = [
	Vegetation.V_CAPIM, Vegetation.V_SAMAMBAIA, Vegetation.V_JUNCO, Vegetation.V_MUSSO,
]
## A cota por espécie tem aritmética, não gosto: o banco é 128 × 128 = 16 384 colunas e são quatro
## espécies, então **4 × 4 096 = o número de colunas** — uma espécie não come a vaga da outra, e a
## palavra sobre a cota é o contador `alem_teto`, não o silêncio. O `SUJO_MAX` do estado é o mesmo
## número por acaso de potência; o que decide aqui é a divisão do banco.
const TETO_POR_ESPECIE: int = 4096
## Colunas re-sincronizadas por quadro no caminho do load. Varrer 16 384 colunas num quadro só é o custo que
## o `SUJO_MAX` do estado existe para impedir numa cascata de `block_changed` (§4 da pauta), e o load faz
## exatamente isso com a porta de trás.
const RESYNC_FATIA: int = 2048
## Escala por estágio (`Vegetation.ESTAGIOS = 3` no estado): o broto nasce visível e pequeno, não ausente.
const TINTA: Array[float] = [0.45, 0.75, 1.0]
## Geometria por espécie desenhável, alinhada com `ESP_DECEN`. As malhas nascem de código — sem asset e
## sem `.tres`, pela mesma razão de [`falling_block.gd:92`](../entities/falling_block.gd#L92): uma malha com
## o atlas precisaria de UV por face, e aqui não há face que queira textura.
const ABAS: Array[int] = [3, 4, 2, 1]
const ALTURA: Array[float] = [0.55, 0.9, 1.5, 0.1]
const LARGURA: Array[float] = [0.16, 0.36, 0.11, 0.92]
## Musso é o **plano deitado** sobre o solo — a única forma que não some quando vista de cima — e os 2 cm do
## plano são o que separa o quad da face de topo do bloco sem virar z-fighting.
const DEITADA: Array[bool] = [false, false, false, true]
const ALTURA_PLANO: float = 0.02
## Cor por espécie, vindo do **material** e não da instância. O `set_instance_color` está fora de propósito
## (§3 da pauta): `aether_viz.gd:3-5` recusou MultiMesh por "semântica de cor instanciada duvidosa" e o
## número que reabre aquela recusa é esta perna precisar de tint por instância — ela não precisa, porque
## estágio entra por **escala** e espécie por **material**.
const COR: Array[Color] = [
	Color(0.34, 0.62, 0.24),
	Color(0.21, 0.5, 0.28),
	Color(0.46, 0.66, 0.4),
	Color(0.28, 0.56, 0.42),
]
const NOMES: PackedStringArray = ["nada", "capim", "samambaia", "junco", "musso"]


var veg: Vegetation = null

var _mm: Array[MultiMesh] = []
var _mmi: Array[MultiMeshInstance3D] = []
## Espécie desenhável de cada coluna do estado (`-1` para `V_NADA` e para espécie sem corpo).
var _k_de := PackedInt32Array()
## Coluna → vaga no pool, e coluna → **qual** pool. Os dois juntos porque a vaga sozinha não diz de onde
## sair: se o campo troca a espécie de uma coluna entre dois quadros, a vaga antiga é do pool velho, e
## devolvê-la no pool novo furaria o pool.
var _slot_de := PackedInt32Array()
var _pk_de := PackedInt32Array()
## Pool → coluna, plano em `k * TETO_POR_ESPECIE + vaga`. Plano, e não `Array[PackedInt32Array]`, de
## propósito: `Packed*Array` guardado dentro de `Array` é copia-quando-modifica, então `arr[k][s] = i` não
## escreve no elemento guardado. Nenhum vetor mutável deste nó vive dentro de Array de packed.
var _col_de := PackedInt32Array()
var _vivo := PackedInt32Array()
## Pool → a última contagem desenhada que este nó escreveu no `MultiMesh`. Serve para não re-escrever a
## mesma contagem todo quadro: escrever é notificar mudança no recurso, e o preço de uma notificação é pago
## no render — que é justamente o que o headless não exercita e a sonda em janela mede.
var _vis_publicada := PackedInt32Array()
## Coluna → 1 quando o transform dela vence neste quadro, mais a fila por pool das colunas marcadas. A fila
## é o que evita varrer as 16 384 colunas por quadro: varredura de banco é o caminho do load, não o quente.
var _pende := PackedByteArray()
var _pend_list: Array[Array] = []

## `-1` = nenhuma reconstrução em andamento; senão, a coluna onde termina a última fatia corrida.
var _resync_ate: int = -1

## Contadores da colheita (§3, último parágrafo) — nenhum deles é asserção de teto na primeira passada.
var _frames: int = 0
var _transform_escritos: int = 0
var _relocalizadas: int = 0
var _alem_teto: int = 0
var _resyncs: int = 0
var _us_pico: int = 0
var _us_total: int = 0
## A colheita do pop-in (queixa do dono, 2026-12-02: "ta com popins, bug visual depois que foi mexido
## nisso"). Medido em janela com o `MultiMesh` real: escrever `instance_count` **descarta** os transform
## já gravados — a folha que sobrevive é só a que o quadro re-escreve. O conserto tira a escrita do
## caminho quente (`setup` dá a capacidade uma vez), então estes três contadores deixam de medir o caminho
## normal e passam a medir a **deriva**: `realocacoes` é quanto alguém voltou a mudar a capacidade,
## `vivos_na_realocacao` quantos corpos essa mudança riscou e `reescritos_de_realocacao` quantos o mesmo
## quadro devolveu. Existem porque o headless não lê transform: `.tools/_mm_headless_probe.gd` confere que
## ele **aplica e lê** as contagens (`P3 escrito_10 lido=10`, `P5 visible_escrito_4 lido=4`) e **não** lê o
## par `set`/`get_instance_transform` (`P4 transform_escrito_ogravado iguais=false origin=(0.0, 0.0, 0.0)`),
## então o casal de contagens é a única testemunha que a suíte tem contra a régua do quadro.
var _realocacoes: int = 0
var _reescritos_de_realocacao: int = 0
var _vivos_na_realocacao: int = 0
## Maior déficit **de um quadro** entre corpos riscados e corpos re-escritos: a régua do pop-in no
## instante em que ele acontece. A soma acumulada não serve — ela diz o total da janela e esconde se um
## único quadro riscou mil corpos e re-escreveu dois.
var _deficit_pior_quadro: int = 0


## Monta os quatro corpos e os índices do pool. Não recebe `world`: tudo que o desenhador precisa saber de
## geometria (`ground_at`, `stage_at`, `species_at`) o estado já leu do mundo para si, e a ausência de
## referência a `VoxelWorld` é o que torna a cláusula "o desenhador não escreve o mundo" verificável em vez
## de declarada.
func setup(p_veg: Vegetation) -> void:
	veg = p_veg
	var n: int = p_veg.grid_w() * p_veg.grid_h()
	var np: int = ESP_DECEN.size()
	_k_de.resize(Vegetation.SP_COUNT)
	_k_de.fill(-1)
	for k: int in np:
		_k_de[ESP_DECEN[k]] = k
	_slot_de.resize(n)
	_slot_de.fill(-1)
	_pk_de.resize(n)
	_pk_de.fill(-1)
	_pende.resize(n)
	_pende.fill(0)
	_col_de.resize(np * TETO_POR_ESPECIE)
	_col_de.fill(-1)
	_vivo.resize(np)
	_vivo.fill(0)
	_vis_publicada.resize(np)
	_vis_publicada.fill(0)
	_pend_list.clear()
	_mm.clear()
	_mmi.clear()
	for k: int in np:
		var sp: int = ESP_DECEN[k]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = false
		mm.use_custom_data = false
		mm.mesh = _malha(sp)
		# A capacidade nasce **aqui** e nunca mais é escrita: medir em janela (`.tools/_pop30_run4.log`,
		# braço `nada`) mostrou que escrever `instance_count` descarta os transform já gravados, então todo
		# quadro que realoca desenha corpo onde ninguém escreveu nada — o pop-in que o dono viu. O preço é
		# fixo e conhecido: 4 pools × 4 096 × 48 B = 786 KiB de CPU-side, uma vez.
		mm.instance_count = TETO_POR_ESPECIE
		# Encolher a capacidade **não** corta a contagem desenhada (`.tools/_mm_headless_probe.gd`, `P6
		# apos_encolher_2 cap=2 visible=4`), então as duas grandezas são da responsabilidade deste nó e
		# `visible` começa em zero: pool cheio sem nada desenhado é o estado do boot, não um número solto.
		mm.visible_instance_count = 0
		var mi := MultiMeshInstance3D.new()
		mi.name = "vegetacao_%d" % sp
		mi.multimesh = mm
		mi.material_override = _material(sp)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_mm.append(mm)
		_mmi.append(mi)
		_pend_list.append([])
	# O caminho do boot e do load é o mesmo: nenhuma coluna tem vaga ainda. Quem decide o que aparece é a
	# fatia de reconstrução, não o `dirty_clear` — o `clear()` do estado derruba a lista de sujo dele.
	_resync_ate = -1
	_limpar_pool()


## O nó se dirige sozinho, no mesmo padrão de `WaterFx` e `RainFx`: quem tem corpo de render não espera
## chamada do `Main`. `frame()` continua público porque é por ele que o gate entra.
func _physics_process(_delta: float) -> void:
	if veg != null:
		frame()


## Um quadro de desenho. Devolve quantos transform foram escritos — a unidade que o gate confere contra o
## `MUDANCAS_POR_PASSO` do estado e contra o `SUJO_MAX`, e que nenhuma outra régua da casa vê.
func frame() -> int:
	if veg == null:
		return 0
	# Ablação de runtime pela porta do estado: com o campo desligado o nó some e não escreve nada, que é o
	# braço "desligado" do par ligado/desligado declarado no `ativo` do `Vegetation`.
	if not veg.ativo:
		visible = false
		return 0
	visible = true
	var t0: int = Time.get_ticks_usec()
	var escritos: int
	if _resync_ate < 0 and veg.resync_needed():
		_limpar_pool()
		_resync_ate = 0
		_resyncs += 1
	if _resync_ate >= 0:
		escritos = _fatia_resync()
	else:
		escritos = _passo_sujo()
	var gasto: int = Time.get_ticks_usec() - t0
	_frames += 1
	_us_total += gasto
	_us_pico = maxi(_us_pico, gasto)
	return escritos


## Reconstrução a partir do zero, em fatias de `RESYNC_FATIA` colunas por quadro. Vem primeiro porque depois
## de um load ninguém tem vaga, e varrer o banco inteiro num quadro é o custo que o teto de sujo existe para
## não pagar. A lista de sujo **não** é limpa aqui: o que o sim mudou durante a reconstrução continua na
## fila e é drenado no primeiro quadro normal — perder mudança é o defeito que a casa chama de mudo.
func _fatia_resync() -> int:
	var n: int = _slot_de.size()
	var ate: int = mini(n, _resync_ate + RESYNC_FATIA)
	for i: int in range(_resync_ate, ate):
		var k: int = _k_de[veg.species_at(i)]
		if k >= 0:
			_põe(i, k)
	_resync_ate = ate
	if ate >= n:
		_resync_ate = -1
		veg.resync_done()
	return _grava()


## O caminho normal: a lista de sujo do estado, que é o contrato entre as duas peças (§3 da pauta — "cada
## mudança é um `set_instance_transform`"). A coluna sai do pool e re-entra só quando a **espécie** mudou;
## quando é a mesma, o que vence é o transform. Devolver a vaga a cada muda de folha empurraria
## `relocalizadas` junto com cada crescimento, e o contador deixaria de dizer o que é troca de corpo.
func _passo_sujo() -> int:
	for d: int in veg.dirty_count():
		var i: int = veg.dirty_at(d)
		if i < 0 or i >= _slot_de.size():
			continue
		var k: int = _k_de[veg.species_at(i)]
		var pk: int = _pk_de[i]
		if pk != k:
			if pk >= 0:
				_retira(i)
			if k >= 0:
				_põe(i, k)
		elif k >= 0:
			_marcar(i, k)
	veg.dirty_clear()
	return _grava()


## Escreve o que vence e publica a contagem desenhada do pool. A capacidade **não** é tocada aqui — ela
## nasce em `setup`, e escrevê-la a cada quadro é exatamente o que criava o pop-in. A ordem das duas
## últimas linhas é o contrato: `visible_instance_count` vai **depois** das transform, porque o engine não
## corta o número desenhado quando o pool encolhe (probe `P6`) e desenhada acima de escrita é corpo sem
## transform no ar.
func _grava() -> int:
	var escritos: int = 0
	var risc_q: int = 0
	var reesc_q: int = 0
	for k: int in ESP_DECEN.size():
		var mm: MultiMesh = _mm[k]
		var n_k: int = 0
		var sp: int = ESP_DECEN[k]
		var lista: Array = _pend_list[k]
		for e: int in lista:
			var i: int = e
			# As duas guardas são o preço de a fila ser por **coluna**: entre marcar e escrever a planta pode
			# ter morrido, trocado de espécie ou sido relocalizada pelo swap, e escrever no pool errado
			# desenharia a samambaia com o transform do capim.
			if _pk_de[i] != k:
				continue
			var s: int = _slot_de[i]
			if s < 0 or _col_de[k * TETO_POR_ESPECIE + s] != i:
				continue
			mm.set_instance_transform(s, _transforme(i, sp))
			_pende[i] = 0
			escritos += 1
			n_k += 1
		lista.clear()
		if _vis_publicada[k] != _vivo[k]:
			# Depois das transform, nunca antes: o engine não corta a contagem desenhada quando o pool
			# encolhe (probe `P6 apos_encolher_2 cap=2 visible=4`), então desenhada maior que escrita é
			# corpo sem transform no ar — que é o pop-in com outro nome. Provado por mutação: sem esta
			# linha o gate devolve `des=[0, 0, 0, 0]` contra `vivos=2553->2851` e cai vermelho
			# (`.tools/_pop30_gate_mutanteB2.log`), que é a cena muda que a cláusula `dessinc == 0` existe
			# para pegar.
			mm.visible_instance_count = _vivo[k]
			_vis_publicada[k] = _vivo[k]
		if mm.instance_count != TETO_POR_ESPECIE:
			# Alguém voltou a mudar a capacidade do pool. A promessa do gate é `realocacoes == 0`; se ela for
			# paga, o par riscados/re-escritos é o contrato de quem realoca **de fato** — a realocação risca
			# o corpo inteiro e só o quadro que re-escreve o pool inteiro pode fechar vermelhos.
			_realocacoes += 1
			_vivos_na_realocacao += _vivo[k]
			risc_q += _vivo[k]
			_reescritos_de_realocacao += n_k
			reesc_q += n_k
	if risc_q > 0:
		_deficit_pior_quadro = maxi(_deficit_pior_quadro, risc_q - reesc_q)
	if escritos > 0:
		_transform_escritos += escritos
	return escritos


func _põe(i: int, k: int) -> void:
	if _vivo[k] >= TETO_POR_ESPECIE:
		# Cota batida, contada: a planta existe no campo e não tem corpo. Sem este contador a cena ficaria
		# muda exatamente no caso em que ela mais importa (o campo cresceu além do previsto).
		_alem_teto += 1
		return
	var s: int = _vivo[k]
	_vivo[k] = s + 1
	_col_de[k * TETO_POR_ESPECIE + s] = i
	_slot_de[i] = s
	_pk_de[i] = k
	_marcar(i, k)


## Devolve a vaga da coluna ao pool fechando o buraco com a **última** vaga (swap-last). Vaga vazia no meio
## do `instance_count` desenharia transform velho, e é por isso que a coluna movida entra na fila de escrita.
func _retira(i: int) -> void:
	var k: int = _pk_de[i]
	if k < 0:
		return
	var s: int = _slot_de[i]
	var base: int = k * TETO_POR_ESPECIE
	var ultimo: int = _vivo[k] - 1
	_slot_de[i] = -1
	_pk_de[i] = -1
	_pende[i] = 0
	_col_de[base + s] = -1
	if ultimo != s:
		var movido: int = _col_de[base + ultimo]
		_col_de[base + ultimo] = -1
		_col_de[base + s] = movido
		_slot_de[movido] = s
		_marcar(movido, k)
		_relocalizadas += 1
	_vivo[k] = ultimo


func _marcar(i: int, k: int) -> void:
	if _pende[i] == 0:
		_pende[i] = 1
		_pend_list[k].append(i)


## Limpa o **índice**, não a capacidade: o pool fica com o teto gravado em `setup` e quem diz o que aparece
## é a contagem desenhada, que `_grava()` publica logo depois no mesmo quadro. Encolher aqui é o defeito de
## volta — escrever `instance_count` risca os transform.
func _limpar_pool() -> void:
	_slot_de.fill(-1)
	_pk_de.fill(-1)
	_pende.fill(0)
	_col_de.fill(-1)
	_vivo.fill(0)
	for k: int in _pend_list.size():
		_pend_list[k].clear()


## O transform de uma coluna: centro da célula, base no **carimbo do estado** (`base_y`), e escala pelo
## estágio. O giro vem do índice, não de RNG: duas corridas do mesmo mundo têm de desenhar o mesmo capim,
## e o `i % 7` com `TAU/7` faz isso sem estado.
##
## A base vem do estado e não de `ground_at(i) + 1` somado aqui por dois motivos, um deles de contrato.
## O contrato: este nó não segura referência ao `VoxelWorld` — é o que a cláusula "só visual" verifica em
## execução — então chamar `water_surface_y` por conta própria furaria a cláusula. O motivo: a ninfa não
## pisa um bloco, pisa a **superfície**, e `ground_at` dela devolve a lama embaixo da água; reler
## `surface_height` aqui é o defeito que o comentário de `Vegetation.ground_at` nomeia, com outro nome.
func _transforme(i: int, sp: int) -> Transform3D:
	var x: int = i % veg.grid_w()
	var z: int = i / veg.grid_w()
	var e: float = TINTA[clampi(veg.stage_at(i), 0, TINTA.size() - 1)]
	var base := Vector3(float(x) + 0.5, veg.base_y(i), float(z) + 0.5)
	var yaw: float = float(i % 7) * (TAU / 7.0)
	return Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(e, e, e)), base)


func species_of(k: int) -> int:
	return ESP_DECEN[k]


func instances_of(k: int) -> int:
	return _vivo[k]


func teto_por_especie() -> int:
	return TETO_POR_ESPECIE


func instancias_totais() -> int:
	var t: int = 0
	for k: int in _vivo.size():
		t += _vivo[k]
	return t


func resync_em_andamento() -> bool:
	return _resync_ate >= 0


## Malha da espécie: `ABAS` lâminas verticais cruzadas em torno de Y, ou um plão deitado para o musso. O
## normal é o do **plano da lâmina**, não o do céu: sem textura e sem tint por instância, a luz direcional da
## cena é a única coisa que separa uma aba da outra, e normal vertical pintaria as quatro espécies com a
## mesma claridade.
func _malha(sp: int) -> ArrayMesh:
	var k: int = _k_de[sp]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if DEITADA[k]:
		var w: float = LARGURA[k] * 0.5
		st.set_normal(Vector3.UP)
		_quad(st,
			Vector3(-w, ALTURA_PLANO, -w),
			Vector3(w, ALTURA_PLANO, -w),
			Vector3(w, ALTURA_PLANO, w),
			Vector3(-w, ALTURA_PLANO, w))
	else:
		var n_abas: int = maxi(ABAS[k], 1)
		var alt: float = ALTURA[k]
		var lar: float = LARGURA[k] * 0.5
		for a: int in n_abas:
			var ang: float = PI * float(a) / float(n_abas)
			var dx: float = cos(ang) * lar
			var dz: float = sin(ang) * lar
			st.set_normal(Vector3(-sin(ang), 0.0, cos(ang)))
			_quad(st,
				Vector3(-dx, 0.0, -dz),
				Vector3(dx, 0.0, dz),
				Vector3(dx, alt, dz),
				Vector3(-dx, alt, -dz))
	var mesh: ArrayMesh = st.commit()
	return mesh


## Os quatro vértices de um quad com UV próprio. `SurfaceTool` em `TRIANGLES` sem índice: 6 vértices por
## quad, dois triângulos, sem `add_index` — o que a malharia do voxel também não precisa para o grupo opaco.
func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	st.set_uv(Vector2(0, 0)); st.add_vertex(a)
	st.set_uv(Vector2(1, 0)); st.add_vertex(b)
	st.set_uv(Vector2(1, 1)); st.add_vertex(c)
	st.set_uv(Vector2(0, 0)); st.add_vertex(a)
	st.set_uv(Vector2(1, 1)); st.add_vertex(c)
	st.set_uv(Vector2(0, 1)); st.add_vertex(d)


## Material por espécie: cor no albedo, **dupla-face** (lâmina sem `CULL_DISABLED` desaparece de costas) e
## sem textura — o atlas exige UV por face de bloco, e a tuifa não é bloco.
func _material(sp: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = COR[_k_de[sp]]
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = false
	m.roughness = 0.85
	m.metallic = 0.0
	return m


## As três chaves `tem_*` são a **afirmação** que o gate confere, não uma pergunta feita ao nó: este arquivo
## não declara `VoxelWorld`, `AetherField` nem `Player` em lugar nenhum. O que decide a cláusula em execução
## é `desenhador_nao_escreve_o_mundo`, que escreve e remove blocos sob as plantas e confere `world.edits`,
## `pending_meshes()` e `triangle_count()` do outro lado.
func diagnostics() -> Dictionary:
	var out: Dictionary = {
		"nodes": _mmi.size(),
		"instancias": instancias_totais(),
		"teto_por_especie": TETO_POR_ESPECIE,
		"alem_teto": _alem_teto,
		"frames": _frames,
		"transform_escritos": _transform_escritos,
		"relocalizadas": _relocalizadas,
		"resyncs": _resyncs,
		"resync_fatia": RESYNC_FATIA,
		"resync_andamento": resync_em_andamento(),
		"pior_us": _us_pico,
		"us_total": _us_total,
		"us_por_quadro": float(_us_total) / float(maxi(_frames, 1)),
		"realocacoes": _realocacoes,
		"reescritos_de_realocacao": _reescritos_de_realocacao,
		"vivos_na_realocacao": _vivos_na_realocacao,
		"deficit_pior_quadro": _deficit_pior_quadro,
		"capacidade": _capacidade(),
		"desenhadas": _desenhadas(),
		"malha_de_codigo": true,
		"cor_no_material": true,
		"tem_mundo": false,
		"tem_eter": false,
		"tem_jogador": false,
	}
	for k: int in ESP_DECEN.size():
		out["instancias_" + _nome(ESP_DECEN[k])] = _vivo[k]
	return out


## Os dois vetores que o gate do pop-in julga. `capacidade` é o que o pool **tem** (`instance_count`) e
## `desenhadas` é o que ele **mostra** (`visible_instance_count`, com `-1` = todas): um quadro que realoca
## sem reescrever o corpo inteiro tem capacidade publicada e transform nenhum por trás dela. Headless
## aplica e lê as duas contagens (`.tools/_mm_headless_probe.gd`: `P3 escrito_10 lido=10`, `P5
## visible_escrito_4 lido=4`), mas **não lê transform** — o mesmo probe devolve base zerada no par
## `set`/`get_instance_transform` (`P4 transform_escrito_ogravado iguais=false origin=(0.0, 0.0, 0.0)`) —
## então o casal é a única testemunha que a suíte pode conferir. O `P6 apos_encolher_2 cap=2 visible=4`
## do mesmo probe é por que quem escreve `visible_instance_count` tem de fazer isso **depois** da
## capacidade: o engine não corta o número desenhado quando o pool encolhe.
func _capacidade() -> PackedInt32Array:
	var out := PackedInt32Array()
	for k: int in _mm.size():
		out.append(_mm[k].instance_count)
	return out


func _desenhadas() -> PackedInt32Array:
	var out := PackedInt32Array()
	for k: int in _mm.size():
		out.append(_mm[k].visible_instance_count)
	return out


func _nome(sp: int) -> String:
	if sp >= 0 and sp < NOMES.size():
		return NOMES[sp]
	return "sp%d" % sp
