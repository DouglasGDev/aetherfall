class_name VoxelWorld
## Dono dos chunks: queries globais, malharia com face-culling + AO por vertice,
## raycast DDA e colisao AABB-contra-voxel. Corpo voxel resolvido por aqui (sem
## trimesh), que e o que permite rodar igual em headless e em dedicado.

signal block_changed(pos: Vector3i, prev: int, now: int)

const FACE_NORMALS: Array = [
	Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1),
	Vector3i(0, 0, -1), Vector3i(0, 1, 0), Vector3i(0, -1, 0),
]
# Vertices por face em ordem CCW vista de fora (normal externa verificada);
# _emit_face os indexa em CW porque o Godot trata horario-visto-de-fora como frontal.
const FACE_CORNERS: Array = [
	[Vector3i(1, 0, 0), Vector3i(1, 1, 0), Vector3i(1, 1, 1), Vector3i(1, 0, 1)],   # +X
	[Vector3i(0, 0, 1), Vector3i(0, 1, 1), Vector3i(0, 1, 0), Vector3i(0, 0, 0)],   # -X
	[Vector3i(0, 0, 1), Vector3i(1, 0, 1), Vector3i(1, 1, 1), Vector3i(0, 1, 1)],   # +Z
	[Vector3i(1, 0, 0), Vector3i(0, 0, 0), Vector3i(0, 1, 0), Vector3i(1, 1, 0)],   # -Z
	[Vector3i(0, 1, 0), Vector3i(0, 1, 1), Vector3i(1, 1, 1), Vector3i(1, 1, 0)],   # +Y
	[Vector3i(0, 0, 0), Vector3i(1, 0, 0), Vector3i(1, 0, 1), Vector3i(0, 0, 1)],   # -Y
]
const FACE_UVS: Array = [
	[Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)],
	[Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)],
	[Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)],
	[Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)],
	[Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)],
	[Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)],
]
# tile_for() espera 0=topo 1=base 2..5=laterais: traduz da ordem das faces acima.
const FACE_TILE: Array = [2, 3, 4, 5, 0, 1]
const FACE_TINT: Array = [0.88, 0.88, 0.82, 0.82, 1.0, 0.60]
const AO_MIN_BRIGHT: float = 0.42
const WATER_TOP_DROP: float = 0.12
const MAX_DDA_STEPS: int = 512
# Quantos blocos de coluna separam o topo da ravina do beiral que ja conta como
# exposto (dossie 23 §3.10b): `expos = 1 - (topo - y) / EXPOSURE_FALL`. Com 4, a face
# do proprio topo chega 1,000, uma celula abaixo sai 0,750 e quatro abaixo sai zero --
# o gradiente que a sonda §5.4 mede em duas caixas. Menor que isso e degrau na parede,
# maior e morro inteiro escurecendo junto, que e o braco (c) rejeitado.
const EXPOSURE_FALL: int = 4

# Teto de tempo de UM frame de malharia, em microsegundos (dossie 24 §3.3, braco B).
# Derivado da medicao desta perna, nao chutado: um chunk sozinho custa 45,04-152,74 ms
# (128 amostras, §2.2.2) e o `process()` de antes li o relogio FORA do laco, entao um
# quadro pagava dois de uma vez e o periodo ia a 152-192 ms.
# Este teto manda nos NIVEIS: a varredura de topo de coluna e o comitimento sao atomicos,
# nao ha onde cortar no meio deles, e por isso o pior frame e budget + um nivel + esses
# dois — os quatro numeros saem de `mesh_frame_worst()`, impressos no gate 1 do §5.1.
# Contra a janela de travada de 33,3 ms (§5.2) a soma cabe, e o overshoot de cada piece
# e limitado a UMA unidade porque o relogio e perguntado antes de cada nivel e antes de
# abrir chunk novo.
# O nome tem sufixo de tempo e mora na classe do laco: `MESH_BUDGET` de `main.gd:28`
# continua sendo ITENS por frame (§3.4) e as duas grandezas nao se traduzem entre si.
const MESH_FRAME_BUDGET_US: int = 8000

const CHUNK_SIZE_X: int = VoxelChunk.SIZE_X
const CHUNK_SIZE_Y: int = VoxelChunk.SIZE_Y
const CHUNK_SIZE_Z: int = VoxelChunk.SIZE_Z

var chunks: Dictionary = {}          # Vector2i -> VoxelChunk
var edits: Dictionary = {}           # Vector3i -> int (edicoes persistentes)
var gen: WorldGen = WorldGen.new()
var nodes_root: Node3D = null

# Copia linear do mundo inteiro: (y * _sz + z) * _sx + x.
var _flat: PackedByteArray = PackedByteArray()
var _sx: int = 0
var _sz: int = 0
var _flat_ready: bool = false

var _atlas: Texture2D = null
var _mat_opaque: ShaderMaterial = null
var _mat_water: ShaderMaterial = null
var _mat_glass: StandardMaterial3D = null
# A direcao do sol e do `main.gd`, que cria o no, nao daqui; o material da agua
# precisa dela porque a caustica so liga com o sol alto (dossie 23 §2). O default
# e o zenith, que e o que o shader tambem declara -- ausencia de fiação muda o
# visual, nunca o comportamento do mundo.
var _water_sun: Vector3 = Vector3.UP
var _dirty: Array = []
# A fatia em voo (dossie 24 §3.3): o chunk da cabeca da fila que ja comecou a ser malhado,
# com o cursor de nivel `y` e os quinze arrays que ele ja encheu. So existe UMA por vez, do
# mesmo jeito que so existia um chunk em trabalho antes do corte -- o que mudou e que ele
# agora atravessa frames. `pending_meshes()` o conta porque a fila nao o descartou.
var _slice: _MeshSlice = null
var _last_mesh_ms: float = 0.0
var _meshes_built: int = 0
# Custo de edicao local (dossie 07 §4): `last_mesh_ms()` times o lote inteiro do
# frame, nao uma edicao ate o mesh pronto dela, entao o preco do re-mesh — que e
# exatamente onde um mesher novo ganharia ou perderia — nao tinha clock nenhum.
# O carimbo nasce em `_mark`, quando a edicao suja o chunk, e morre em
# `build_chunk_mesh`, que fecha a conta em microsegundos.
var _edit_stamp: Dictionary = {}    # Vector2i (coord) -> usec do carimbo aberto
var _edit_us_total: int = 0
var _edit_us_worst: int = 0
var _edit_us_count: int = 0
# Os MICROSEGUNDOS DE TRABALHO do mesher naquele chunk, somados entre o carimbo abrir e
# fechar (dossie 24 §5.1 gate 2). Moram separados do span porque com fatia as duas
# grandezas se separam: o span de um chunk cortado a 8 000 µs sao ~11 frames de relogio
# wall, e 10 deles nao tem malharia nenhuma — medido, span 95 351 -> 128 663 (+34,9 %)
# enquanto o trabalho caia 4,7 %. Sem este nome o gate 2 acusaria de "troca de vitima" o
# proprio desenho do braco B, que e a classe do furo #44: uma testemunha que passa a
# medir outra coisa sem dizer.
var _edit_build_us: Dictionary = {}  # Vector2i (coord) -> usec de malha ja gastos
var _edit_build_total: int = 0
var _edit_build_worst: int = 0
# Os tres custos que o teto NAO corta, além dos niveis que ele fatia: o nivel mais caro
# (o overshoot de um frame e exatamente um, e media de chunk nao serve — 2,39 ms = 152,74 ÷
# 64 e MEDIA e estourou o teto publicado), a varredura de topo de coluna
# (`_scan_col_tops`, uma por chunk) e o comitimento (o `ArrayMesh` + upload + no, um por
# chunk fechado). Nenhum dos tres e fatiavel, entao o pior frame e budget + esses tres.
# Quem publica um numero de frame publica a composicao (dossie 24 §5.1 gate 1), nao um
# adjetivo de folga.
var _mesh_worst_level_us: int = 0
var _mesh_worst_scan_us: int = 0
var _mesh_worst_commit_us: int = 0
var _mesh_worst_frame_us: int = 0
# Cache de topo de coluna do chunk sendo malhado agora (dossie 23 §3.10b): um `int` por
# coluna, e a unica fonte do `expos` que vai ao `COLOR.a` do grupo opaco. Varre **uma vez
# por rebuild**, nao por face nem por voxel — o braco (b) rejeitado custaria ate 6 faces
# × 64 leituras no lugar exato onde a casa ja teve de aprender a nao varrer o mundo por
# triangulo (furo #41). Os tres contadores abaixo sao a testemunha: a suíte asserta
# `col_lidas == chunks_lidos * CHUNK_SIZE_X * CHUNK_SIZE_Z`, que e aritmetica de uma
# leitura por coluna, e `faces_opacas` ao lado mostra o que o braco rejeitado custaria.
var _ct_top: PackedInt32Array = PackedInt32Array()
var _exposure_chunks: int = 0
var _exposure_cols: int = 0
var _exposure_faces: int = 0

# --------------------------------------------------------------------- agua viva
#
# O campo de nível (dossie 29 §3.1): duas tabelas por **coluna** e não por voxel.
# `water_bot` é o `y` da célula mais baixa do lençol contíguo que chega à superfície da
# coluna; `water_q` é o volume desse lençol em quartos de bloco. O campo existe porque um
# fluido precisa de uma grandeza contínua para igualar — enquanto a água fosse "um conjunto
# de voxels iguais" a única operação possível seria mover um cubo inteiro, e é exatamente
# isso que a medição devolve: `TANQUE ... superficie_chata=false desvio_medio_absoluto=6,44`
# depois de 202 passos de fila, porque um bloco de 1 m não forma lâmina de 20 cm.
#
# Quartos e não floats por dois motivos. A aritmética do solver tem de conservar volume
# **por construção** (`t = dl/2` sobre inteiros não cria nem destrói nada, e um float
# acumulado em 16 384 colunas criaria água do nada), e `q % 4 == 0` é a testemunha de que o
# mundo gerado — que preenche células inteiras — continua malhando byte a byte o que malhava
# antes. É isso que deixa o pin de triângulos e o SHA de corpo do bake-off como controle
# limpo desta perna: se o nível em repouso mover um triângulo, o movimento é do solver.
#
# Mora aqui, no `VoxelWorld`, e não numa classe ao lado, por duas razões lidas: `Packed*Array`
# é copy-on-write, então um campo fora do mundo custaria um `duplicate()` por tick a quem lê
# o grid; e duas tabelas descrevendo a mesma coluna em dois lugares é a segunda fonte de
# verdade. A água continua sendo **uma só** — um `Block.WATER`, um `_mat_water` — e rio, lago
# e mar são parâmetros e condições de contorno dela, não substâncias diferentes (a cláusula
# do dono, que a perna 26 já tinha começado a pagar pelo `COLOR.a`).

## Quantos pedaços de 25 cm cabem num bloco. 4 porque o `COLOR.g` do §3.3 da perna 23 já
## saturava a coluna em quartos e o recuo de topo é de 12 cm: os dois números se lêem na
## mesma unidade sem conversão nova.
const QUARTERS_PER_BLOCK: int = 4

var water_bot: PackedInt32Array = PackedInt32Array()
var water_q: PackedInt32Array = PackedInt32Array()
# O topo que a **última** projeção escreveu no grid. Ele limita a varredura de apagamento ao
# trecho que alguém realmente molhou da última vez, e nada mais: para decidir o toque ele é cego
# justamente ao caso que o comentário da época descrevia, porque `ceil(4/4) == ceil(2/4) == 1`
# e a coluna que perde meio bloco tem a mesma caixa de voxels e outra imagem.
var _water_prev_top: PackedInt32Array = PackedInt32Array()
# O nível em quartos que a **última** projeção desenhou. É este, e não o anterior, que decide o
# toque: o plano de topo que a malharia emite é `bot + q/4 - WATER_TOP_DROP`, função do nível,
# então um quarto de bloco que se vai sem trocar voxel muda a imagem sem mudar célula. Sem esta
# tabela a superfície ficava desenhada no nível velho até algum outro evento sujar o chunk — a
# água nivelava no campo e não se mexia na tela, que é o "movimento" do pedido no seu caso pior.
var _water_prev_lvl: PackedInt32Array = PackedInt32Array()
var water_ready: bool = false
# Trava da própria projeção: `water_project` escreve pelo `set_block`, que emite
# `block_changed`, que pede recolecção. Sem isto a projeção se chamaria a si mesma.
var _water_frozen: bool = false
# As quatro testemunhas do campo. `_water_rebuild_us` é o custo **medido** da varredura de
# boot — um campo novo no caminho do boot sem número de custo é a classe do furo #41.
var _water_rebuild_us: int = 0
var _water_cols_read: int = 0
var _water_touches: int = 0
var _water_cell_writes: int = 0

## A lâmina por **canto de grade** (dossie 29 §3.2): o recuo de topo deixa de ser número da célula e
## passa a ser número do canto, porque duas células vizinhas com níveis diferentes têm de desenhar o
## MESMO par de vértices ou a parede suprimida do §3.3 abre janela para dentro do oceano.
## Um chunk de 16×16 células tem 17×17 cantos, e o canto local `i` é o global `ox + i` — por isso a
## varredura percorre colunas de `ox-1` a `ox+16` (`LAMINA_SW`) e o canto `i = 16` do chunk A soma as
## mesmas quatro colunas do `i = 0` do chunk B: a solda atravessa a borda do chunk, que é exatamente
## onde um cache por célula como o `_ct_top` pararia.
const LAMINA_W: int = CHUNK_SIZE_X + 1
const LAMINA_SW: int = CHUNK_SIZE_X + 2
## Os quatro números que o emissor lê por índice, mais o riscado da varredura: uma entrada por
## coluna varrida e por grandeza (`nivel em quartos`, `piso`, `quartos`, `correnteza`), com `stride`
## fixo para não ter quatro arrays crescendo juntos.
const LAMINA_CORNERS: int = LAMINA_W * LAMINA_W
const LAMINA_COLS: int = LAMINA_SW * LAMINA_SW * 4

var _ws_y: PackedFloat32Array = PackedFloat32Array()
var _ws_n: PackedFloat32Array = PackedFloat32Array()
var _ws_q: PackedFloat32Array = PackedFloat32Array()
var _ws_f: PackedFloat32Array = PackedFloat32Array()
var _ws_col: PackedFloat32Array = PackedFloat32Array()
## As quatro alturas do quad em emissão, no MESMO riscado de membro: a normal analítica do §3.5 é
## função dos quatro vértices e `_emit_face` escreve um por vez. Array por face é o que o §3.2
## recusou (alocação no laço emissor, na janela que a perna 24 orçou em tempo).
var _face_y: PackedFloat32Array = PackedFloat32Array([0.0, 0.0, 0.0, 0.0])


## Índice da coluna no plano interno do `_flat`: `x + z * _sx` é exatamente o `i` de
## `_flat[y * n + i]`, então a mesma conta vale para a tabela de coluna e para a de voxel.
## O `not water_ready` é guarda de índice, não de semântica: as quatro tabelas são redimensionadas
## juntas no `water_rebuild`, e perguntar por uma coluna antes dessa passada é ler um array
## vazio — um erro de runtime que a suíte veria como SCRIPT ERROR e que derrubaria checagens em
## silêncio (mandato 1).
func _wcol(x: int, z: int) -> int:
	if x < 0 or z < 0 or x >= _sx or z >= _sz or not water_ready:
		return -1
	return x + z * _sx


## O nível em quartos (`bot * 4 + q`), a única forma de comparar duas colunas com inteiros.
## -1 é "não há fluido ali" — seco ou fora do mapa — e não "mais baixo": quem decide se uma
## coluna aceitainterface é o `_recv_y`, nunca esta comparação sozinha.
func water_lvlq(x: int, z: int) -> int:
	var i: int = _wcol(x, z)
	if i < 0 or water_q[i] <= 0:
		return -1
	return water_bot[i] * QUARTERS_PER_BLOCK + water_q[i]


## Altura da superfície da coluna em metros (`bot + q/4`), ou -1 se seca. É o mesmo número que
## a malharia empurra para baixo com o `WATER_TOP_DROP`, então `water_surface_y`, o shader e o
## solver nunca discordam sobre onde a água está.
func water_level_at(x: int, z: int) -> float:
	var i: int = _wcol(x, z)
	if i < 0 or water_q[i] <= 0:
		return -1.0
	return float(water_bot[i]) + float(water_q[i]) / float(QUARTERS_PER_BLOCK)


## Quantos blocos de coluna o lençol ocupa (`ceil(q/4)`) — derivado, nunca guardado, para que
## uma edição de `q` não possa esquecer de ajustar o `cells` junto.
func water_cells_at(x: int, z: int) -> int:
	var i: int = _wcol(x, z)
	if i < 0 or water_q[i] <= 0:
		return 0
	return (water_q[i] + QUARTERS_PER_BLOCK - 1) / QUARTERS_PER_BLOCK


func water_bot_at(x: int, z: int) -> int:
	var i: int = _wcol(x, z)
	return -1 if i < 0 else water_bot[i]


func water_q_at(x: int, z: int) -> int:
	var i: int = _wcol(x, z)
	return 0 if i < 0 else water_q[i]


## A regra do **topo reservado**, uma só para todo mundo que relê o grid (o `water_recolher` de um
## toque e o `water_rebuild` de um load): `q_lido` vem de células inteiras e por isso não sabe de
## resto nenhum, enquanto `q_velho` é o volume que o campo desenhava. Se a célula que era o topo
## continua dentro da corrida lida, ela continua valendo o resto que valia — o resto é espaço
## reservado, não fluido. Sem esta função os dois leitores teriam a regra escrita à mão e um deles
## esqueceria, que é exatamente o que estava acontecendo: o rebuild varria o grid, achava a célula
## de cima cheia e devolvia volume a mais.
func _devolver_reserva(q_lido: int, bot: int, q_velho: int, topo_velho: int) -> int:
	if q_lido <= 0 or q_velho <= 0:
		return q_lido
	var topo_lido: int = bot + q_lido / QUARTERS_PER_BLOCK - 1
	if bot <= topo_velho and topo_velho <= topo_lido:
		var reserva: int = q_velho % QUARTERS_PER_BLOCK
		if reserva > 0:
			return q_lido - (QUARTERS_PER_BLOCK - reserva)
	return q_lido


## Reconstrói o campo a partir do grid: **uma** passada linear no `_flat`, no mesmo índice que
## a malharia usa, então custa o que custa um `_scan_col_tops` do mundo inteiro em vez de
## 16 384 chamadas que gastam cada uma em quatro testes de limite. Roda no `generate` e no fim
## do `apply_edits` — os dois únicos lugares em que o grid muda por fora do `set_block` — e o
## que ele custa vai publicado no `water_diagnostics()`, porque "o campo é barato" sem clock é
## hipótese (mandato 3).
##
## Escreve **toda** coluna (molhada ou seca) dentro da varredura, e não antes dela, porque o
## snapshot do volume anterior é o que alimenta a `_devolver_reserva`: um `fill` na frente apagaria
## o resto que a coluna tinha e o load de um mundo assentado criaria fluido na célula de topo.
func water_rebuild() -> void:
	var t0 := Time.get_ticks_usec()
	var n := _sx * _sz
	# Só há o que devolver quando existia um campo **deste tamanho**: no boot os arrays recém
	# criados não descrevem coluna nenhuma, e `havia` é o que impende a correção ali.
	var havia: bool = water_ready and water_q.size() == n
	var q_antes: PackedInt32Array = water_q
	var topo_antes: PackedInt32Array = _water_prev_top
	water_bot.resize(n)
	water_q.resize(n)
	_water_prev_top.resize(n)
	_water_prev_lvl.resize(n)
	water_ready = false
	if not _flat_ready:
		water_bot.fill(-1)
		water_q.fill(0)
		_water_prev_top.fill(-1)
		_water_prev_lvl.fill(-1)
		_water_rebuild_us = Time.get_ticks_usec() - t0
		return
	var W: int = BlockDefs.Block.WATER
	for z in _sz:
		for x in _sx:
			var i: int = x + z * _sx
			# Desce do teto até a **primeira** célula de água; o que está acima dela não
			# importa. A busca não para no primeiro sólido porque copa de árvore (`LEAVES`) e
			# vidro são `is_solid` no `block_defs` — parar neles marcaria como seca uma coluna
			# molhada. Daí para baixo conta a corrida contígua; o volume que ficar sob um
			# bloco no meio da coluna continua no grid, e volta a ser visto quando a queda do
			# lençol de cima fechar o buraco.
			var idx: int = (CHUNK_SIZE_Y - 1) * n + i
			var y := CHUNK_SIZE_Y - 1
			while y >= 0 and _flat[idx] != W:
				idx -= n
				y -= 1
			var q := 0
			while y >= 0 and _flat[idx] == W:
				q += QUARTERS_PER_BLOCK
				idx -= n
				y -= 1
			var bot := y + 1 if q > 0 else -1
			if q > 0 and havia:
				q = _devolver_reserva(q, bot, q_antes[i], topo_antes[i])
			if q > 0:
				water_bot[i] = bot
				water_q[i] = q
				# O grid acabou de ser lido, então ele já está exatamente onde o campo diz: o
				# topo projetado é o próprio topo da corrida, e a partir daqui qualquer
				# diferença entre os dois é obra do solver. Vale com resto ou sem: `ceil(q/4)`
				# é a contagem de células que o grid tem, não a de quartos que o campo cobra.
				_water_prev_top[i] = bot + (q + QUARTERS_PER_BLOCK - 1) / QUARTERS_PER_BLOCK - 1
				_water_prev_lvl[i] = bot * QUARTERS_PER_BLOCK + q
			else:
				water_bot[i] = -1
				water_q[i] = 0
				_water_prev_top[i] = -1
				_water_prev_lvl[i] = -1
	_water_cols_read += n
	water_ready = true
	_water_rebuild_us = Time.get_ticks_usec() - t0


## A recolecção de **uma** coluna: relê o grid e escreve `bot`/`q`. Devolve true quando o campo
## mudou, que é o que impede o solver de re-enfileirar uma coluna que já estava certa. Existe
## porque o mundo tem mais de um escritor de voxel (a lavra do jogador, a areia que cai, o
## cavar do lobo, o `apply_edits` do load) e o campo tem de ser sempre a leitura do grid, nunca
## uma ordem que o grid esqueceu de obedecer.
func water_recolher(x: int, z: int) -> bool:
	var i: int = _wcol(x, z)
	if i < 0 or not _flat_ready:
		return false
	_water_cols_read += 1
	var n := _sx * _sz
	var idx: int = (CHUNK_SIZE_Y - 1) * n + i
	var y := CHUNK_SIZE_Y - 1
	var W: int = BlockDefs.Block.WATER
	while y >= 0 and _flat[idx] != W:
		idx -= n
		y -= 1
	var q := 0
	while y >= 0 and _flat[idx] == W:
		q += QUARTERS_PER_BLOCK
		idx -= n
		y -= 1
	var bot := y + 1 if q > 0 else -1
	# A célula do topo de uma coluna fracionária é **espaço reservado**, não volume: `q = 6` ocupa
	# duas células porque `ceil(6/4) = 2`, e a de cima vale 2 quartos. Reler o grid devolve células
	# inteiras, então sem esta correção qualquer escrita de fora (a lavra do jogador, a areia que
	# cai, o cavar do lobo) transformaria o reservado em fluido criado do nada — o leak de volume
	# medido na sonda do tanque. A regra é a mesma do `water_rebuild` e mora num lugar só: se a
	# célula que era o topo reservado continua dentro da corrida lida, ela continua valendo o
	# resto que valia.
	q = _devolver_reserva(q, bot, water_q[i], _water_prev_top[i])
	if bot == water_bot[i] and q == water_q[i]:
		return false
	water_bot[i] = bot
	water_q[i] = q
	# Quem mudou o grid já escreveu a célula que o campo agora conta, então o topo projetado é
	# o próprio topo da corrida lida: deixar o valor velho aqui faria o `water_project` seguinte
	# apagar (ou não apagar) uma faixa que ninguém molhou. O nível acompanha pela mesma razão —
	# ele é a testemunha do toque, e uma recolecção que achou outro nível sem outra célula tem de
	# poder dizer isso à projeção.
	_water_prev_top[i] = (bot + (q + QUARTERS_PER_BLOCK - 1) / QUARTERS_PER_BLOCK - 1) if q > 0 else -1
	_water_prev_lvl[i] = bot * QUARTERS_PER_BLOCK + q if q > 0 else -1
	return true


## Escreve o grid para que ele diga o nível do campo: preenche as AIR do lençol `[bot..top]` e
## descasca a água que ficou **acima** dele. Devolve quantas células trocaram, que é a grandeza
## que o teto de escrita do passo cobra: com o nível fracionário uma coluna pode subir um quarto
## de bloco sem escrever nada, e um budget que conta chamadas em vez de escritas não limitaria o
## que a malharia paga.
##
## Coluna seca (`q == 0`) **entra**: é assim que o solver esvazia uma coluna, e sem este caso a
## água do lençol antigo ficaria no grid sem que o campo soubesse de nada — volume fantasma
## desenhado e invisível à física, que é a classe do que o mandato 1 proíbe.
func water_project(x: int, z: int) -> int:
	var i: int = _wcol(x, z)
	if i < 0:
		return 0
	var q: int = water_q[i]
	var bot: int = water_bot[i]
	var top: int = (bot + (q + QUARTERS_PER_BLOCK - 1) / QUARTERS_PER_BLOCK - 1) if q > 0 else -1
	var prev: int = _water_prev_top[i]
	var lv: int = bot * QUARTERS_PER_BLOCK + q if q > 0 else -1
	var feitas := 0
	_water_frozen = true
	for y in range(maxi(bot, 0), top + 1):
		if get_block_xyz(x, y, z) == BlockDefs.Block.AIR:
			_escreve_celula_de_agua(Vector3i(x, y, z), true)
			feitas += 1
	# O apagamento **desce** do último topo projetado e para no primeiro não-água, em vez de
	# varrer `[top+1 .. CHUNK_SIZE_Y]`: é a mesma cláusula que o `water_rebuild` escreve sobre o
	# volume preso sob um bloco — varrer apagando descartaria a coluna d'água que existe embaixo
	# de uma ponte, e ela volta a ser vista quando o lençol de cima fechar o buraco.
	var y: int = prev
	while y > top and y >= 0:
		if get_block_xyz(x, y, z) != BlockDefs.Block.WATER:
			break
		_escreve_celula_de_agua(Vector3i(x, y, z), false)
		feitas += 1
		y -= 1
	_water_frozen = false
	# Sem mudança de célula não há por que sujar chunk? Há, e é justamente o ponto do campo
	# fracionário: o recuo de topo é função do volume, então perder um quarto de bloco muda a
	# imagem sem trocar bloco nenhum. A teste é o nível, não a caixa de voxels: `top != prev` é
	# cego a este caso porque `ceil(4/4) == ceil(2/4)`, e o que o jogador vê é o plano
	# `bot + q/4 - WATER_TOP_DROP`, não o índice da célula de topo.
	if feitas > 0 or lv != _water_prev_lvl[i]:
		water_touch(x, z)
	_water_prev_top[i] = top
	_water_prev_lvl[i] = lv
	return feitas


func _escreve_celula_de_agua(p: Vector3i, to_water: bool) -> void:
	_water_cell_writes += 1
	set_block(p, BlockDefs.Block.WATER if to_water else BlockDefs.Block.AIR)


## A porta pela qual o solver escreve o campo. Existe para que o `WaterSim` não precise conhecer
## o índice interno das colunas nem escrever em `water_q` por fora: quem muda o nível muda por
## aqui, e a coerência campo ↔ grid continua dependendo de uma única chamada (`water_project`).
func water_set_col(x: int, z: int, bot: int, q: int) -> void:
	var i: int = _wcol(x, z)
	if i < 0:
		return
	water_bot[i] = bot
	water_q[i] = q


## Suja os chunks da coluna **sem escrever célula nenhuma**: com nível fracionário a superfície
## sobe 5 cm sem que nenhum voxel troque de bloco, e sem esta linha o campo estaria certo e a
## imagem velha. Isso alcança os vizinhos cuja face lateral lê o nível desta coluna porque o
## `_touch_chunks_of` já marca o chunk do lado quando a célula cai na borda, e `_mark` deduplica:
## as 16 colunas de um tick sujam no máximo os chunks que elas realmente tocam.
func water_touch(x: int, z: int) -> void:
	_water_touches += 1
	_touch_chunks_of(Vector3i(x, 0, z), true)


## A célula onde um corpo externo **pode** receber água nesta coluna, descendo de `y_from` até o
## leito de quem cede (`piso`): a primeira `AIR` que tenha suporte (sólido, água ou borda do mapa
## embaixo). Uma regra só para quem estava molhado e quem estava seco — é o que faz o terreno virar
## parede, prateleira e teto sem nenhum caso de borda no solver, e o que faz a cláusula "a água não
## sobressalta uma soleira" sair do próprio critério em vez de uma lista de exceções.
##
## Duas medições, cada uma matando um extremo da varredura, e é por isso que a função tem os dois
## limites em vez de um.
##
## **Sem o teto** (`y_from`), a varredura atravessava rocha e devolvia o piso do vazio oco: leito do
## rio em `y=45`, `alvo=1472`, `_recv_y` prometendo `28` sob a rocha de `44`. Isso é teletransporte —
## a lâmina atravessaria a soleira e nasceria no bolso que já existe embaixo de uma ponte — e a regra
## 1 deste solver o proíbe por escrito.
##
## **Sem o piso**, a varredura parava na primeira célula não-`AIR` e o arco deixava de ter boca: a
## sonda do tanque (`.tools/_s29_tanque_probe_054315.log`) fechou o `vaso` em `passos=1 quiet=true
## transfers=0 recusas=8` com `perfil=64 64 64 -1 -1 -1 -1 -1 -1` — três colunas cheias, seis secas ao
## lado, água nenhuma passando **por baixo** do pilar, que é o "não entra onde deveria entrar" na sua
## forma mais pura. O doador tinha água na própria linha do piso (`fundo`) e a coluna do muro tinha
## `AIR` apoiado ali embaixo da pedra de `fundo+1`; o corte por sólido via o muro e desistia.
##
## Então: desce de `y_from`, devolve o primeiro bolso apoiado, e **para** em `piso` — abaixo do leito
## de quem cede não há água que empurre, então o bolso continua inacessível. Um arco tem boca; um
## túnel sob a própria laje não.
func _recv_y(x: int, z: int, y_from: int, piso: int) -> int:
	var y: int = mini(y_from, CHUNK_SIZE_Y - 1)
	while y >= piso:
		if get_block_xyz(x, y, z) == BlockDefs.Block.AIR \
				and get_block_xyz(x, y - 1, z) != BlockDefs.Block.AIR:
			return y
		y -= 1
	return -1


## Velocidade da correnteza **na célula**, em metros por segundo de mundo no plano XZ: a
## direção que o §3.4 da perna 26 media a magnitude (`COLOR.a`) e nunca entregou — é por isso
## que a água da mesa andava sem para lugar nenhum. `downstream_of` já devolve `(-1,-1)` fora
## do canal, então lago, barranca e mar aberto saem por aqui sem pagar o `log` de `flow_at`:
## zero neste vetor é o mesmo zero que o `COLOR.a` já carrega, e é o que faz o shader com UV2
## zero reproduzir exatamente a expressão da perna 26 (o controle de indiferença do gate).
## Multiplicado pela magnitude: uma cabeça de vale com `RIVER_FLOW_MIN` anda devagar e o tronco
## com 1,0 anda rápido, que é a única forma de "correnteza" sair do próprio gerador.
func water_cell_vel(x: int, z: int) -> Vector2:
	var d: Vector2i = gen.downstream_of(x, z)
	if d.x < 0:
		return Vector2.ZERO
	return Vector2(float(d.x - x), float(d.y - z)).normalized() * gen.flow_at(x, z)


## A mesma grandeza lida no **canto** `(cx, cz)` da grade: a média das quatro células que o
## cercam. Isso não é suavização por gosto, é o que faz o advectar do shader ser contínuo.
## Todo vértice de água cai num canto inteiro da grade (`FACE_CORNERS` só tem `x`/`z` em
## {0,1}), e por isso exatamente quatro células compartilham cada vértice -- duas faces vizinhas
## do mesmo chunk, e também os dois chunks de uma borda. Se o portador fosse o valor **da
## célula**, a mesma posição receberia números até 0,1905 diferentes e o deslocamento
## temporal (`-UV2 * flow_scroll * TIME`) abriria uma emenda por quads no meio do canal, que é
## a classe do furo #68 com prazo: parada, a diferença de 0,19 numa célula de 1 m não se vê;
## integrada em 10 s de fluxo, são ~1,4 larguras de tile de desencontro entre dois quads
## vizinhos -- mosaico do tamanho de uma célula.
##
## A média sai das tabelas do **gerador**, não do chunk, então o canto da borda de um chunk e o
## do vizinho respondem o mesmo número sem que um precise do trabalho do outro. Fora do mapa
## conta zero: o canto de borda do mundo tem 2 ou 3 células dentro e a média divide pelo que
## existe, senão a última coluna do mapa correria devagar só por falta de vizinho.
func water_corner_vel(cx: int, cz: int) -> Vector2:
	var soma := Vector2.ZERO
	var n := 0
	for dz in 2:
		for dx in 2:
			var x: int = cx - 1 + dx
			var z: int = cz - 1 + dz
			if VoxelConfig.in_world_bounds(Vector3i(x, 0, z)):
				soma += water_cell_vel(x, z)
				n += 1
	return soma / float(maxi(n, 1))


func water_diagnostics() -> Dictionary:
	return {
		"rebuild_us": _water_rebuild_us,
		"cols_read": _water_cols_read,
		"touches": _water_touches,
		"cell_writes": _water_cell_writes,
		"ready": water_ready,
		"wet_cols": _wet_cols(),
		"volume_q": _water_volume(),
	}


func _wet_cols() -> int:
	var n := 0
	for i in water_q.size():
		if water_q[i] > 0:
			n += 1
	return n


func _water_volume() -> int:
	var s := 0
	for i in water_q.size():
		s += water_q[i]
	return s


static var _ao_offsets: Array = []
static var _tables_ready: bool = false


func _init() -> void:
	_ensure_tables()
	_sx = VoxelConfig.world_size_x()
	_sz = VoxelConfig.world_size_z()


func setup_world(p_root: Node3D) -> void:
	nodes_root = p_root
	_build_materials()


func _build_materials() -> void:
	_atlas = VoxelAtlas.build_texture()
	# O opaco passou a `ShaderMaterial` porque o molhamento da Fase 2 e um numero por
	# vertice (o `COLOR.a` do §3.10b) e um `StandardMaterial3D` nao le canal nenhum: ele
	# multiplica o RGB pelo tint da face e descarta o alfa. O que o material velho fazia
	# esta reproduzido dentro da SOURCE do `OpaqueSurface`, e o braco `--weather=0` da
	# sonda §5.4 e que mede se a reproducao e fiel.
	_mat_opaque = OpaqueSurface.build_material(_atlas)
	_mat_water = WaterSurface.build_material(_atlas, _water_sun)
	# O vidro e amostrado como a agua mas sem o recuo de topo, e com o filtro
	# NEAREST da pedra: linear em cima de um tile que e quase todo alpha deixa a
	# chapa borrada em vez de limpa.
	_mat_glass = StandardMaterial3D.new()
	_mat_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_glass.albedo_texture = _atlas
	_mat_glass.vertex_color_use_as_albedo = true
	_mat_glass.roughness = 0.25
	_mat_glass.metallic = 0.0
	_mat_glass.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS


## O atlas do mundo, emprestado aos dois corpos: o bloco na mao do rig de 3a
## pessoa e o bloco na frente da lente amostram os mesmos tiles do bloco na
## parede, nao uma reamostragem a parte.
func atlas_texture() -> Texture2D:
	return _atlas


## O material da agua, emprestado a quem precisa olhá-lo: a suíte (§5.1) prova por
## aqui que o surface de água de um chunk real carrega um `ShaderMaterial`, e o
## `main.gd` grava nele a direção do sol.
func water_material() -> ShaderMaterial:
	return _mat_water


## O material opaco, pela mesma porta da agua (§5.3): a suíte prova por aqui que o surface
## opaco de um chunk real carrega um `ShaderMaterial` -- e o `main.gd` grava nele o
## `molhado` que o `Weather` integra, sem que o clima precise conhecer o mundo.
func opaque_material() -> ShaderMaterial:
	return _mat_opaque


func set_water_sun_direction(dir: Vector3) -> void:
	_water_sun = dir
	_mat_water.set_shader_parameter("sun_dir", dir)


func generate(p_seed: int) -> void:
	_release_mesh_nodes()
	_flat_ready = false
	gen.setup(p_seed)
	chunks.clear()
	for cz in VoxelConfig.WORLD_CHUNKS_Z:
		for cx in VoxelConfig.WORLD_CHUNKS_X:
			var key := Vector2i(cx, cz)
			var c := VoxelChunk.new(key)
			chunks[key] = c
			gen.generate_chunk(c)
	# Decoracao em passagem separada: arvores so escrevem dentro do proprio chunk
	# (inset de 3), o que mantem a geracao deterministica sem escrita entre vizinhos.
	for key in chunks:
		gen.decorate_chunk(chunks[key])
	_rebuild_flat()
	# O campo de nível nasce da mesma varredura que a malharia: gerar e depois não ter nível
	# seria o solver começar de zero e re-escrever o oceano inteiro no primeiro tick.
	water_rebuild()


## A recolecção que o `set_block` chama quando uma escrita de fora pode ter mudado um lençol:
## `p` está na coluna `(x,z)` e ou é água, ou caiu dentro/até abaixo do topo do lençol dela.
## Fora desses casos a coluna não tem o que reler, e o solver não é enfileirado à toa.
func _water_recolher_de(p: Vector3i) -> void:
	if _water_frozen or not water_ready:
		return
	var i: int = _wcol(p.x, p.z)
	if i < 0:
		return
	var cells: int = (water_q[i] + QUARTERS_PER_BLOCK - 1) / QUARTERS_PER_BLOCK
	var topo_do_lencol: int = (water_bot[i] + cells - 1) if water_q[i] > 0 else -1
	var mexeu_no_lencol: bool = p.y <= topo_do_lencol + 1
	if get_block(p) != BlockDefs.Block.WATER and not mexeu_no_lencol:
		return
	if water_recolher(p.x, p.z):
		water_touch(p.x, p.z)


## A malharia e o raycast perguntam pelo vizinho de cada voxel, o que da dezenas
## de milhares de perguntas por chunk. Respondê-las pelo dicionario de chunks
## (chave Vector2i) custava ~250 ms por chunk e congelava o boot por ~16 s; com a
## copia linear a resposta vira um indice de array.
func _rebuild_flat() -> void:
	_flat.resize(CHUNK_SIZE_Y * _sz * _sx)
	_flat.fill(BlockDefs.Block.AIR)
	for key in chunks:
		var c: VoxelChunk = chunks[key]
		var ox: int = c.coord.x * CHUNK_SIZE_X
		var oz: int = c.coord.y * CHUNK_SIZE_Z
		for y in CHUNK_SIZE_Y:
			for z in CHUNK_SIZE_Z:
				var src: int = (y * CHUNK_SIZE_Z + z) * CHUNK_SIZE_X
				var dst: int = (y * _sz + oz + z) * _sx + ox
				for x in CHUNK_SIZE_X:
					_flat[dst + x] = c.data[src + x]
	_flat_ready = true


## Regerar o mundo nao pode deixar as malhas antigas penduradas na arvore.
func _release_mesh_nodes() -> void:
	for key in chunks:
		var c: VoxelChunk = chunks[key]
		if c.mesh_instance != null:
			c.mesh_instance.queue_free()
		c.mesh_instance = null
		c.dirty = true
	_dirty.clear()
	# A fatia em voo morre com o mundo antigo: os arrays dela sao de chunks que acabaram
	# de ter o nó liberado, e comita-los depois penduraria uma malha no lugar errado.
	_slice = null
	# Carimbos abertos do mundo antigo morrem com ele: o chunk nao vai ser malhado
	# nunca mais. O AGGREGADO, nao -- azera-lo aqui faria o `worst` mentir depois de
	# um load e o `count` zerado na ultima linha do diagnostico seria lido como
	# instrumento morto, que e justamente o erro que o mandato 1 nao deixa passar.
	_edit_stamp.clear()
	_edit_build_us.clear()


func generate_meshes_all() -> void:
	# Malha o mundo inteiro de uma vez, entao nao pode haver fatia pela metade: o cache de
	# topo de coluna (`_ct_top`) e do chunk sendo malhado AGORA, e dois construtores
	# escrevendo nele ao mesmo tempo daria ao chunk em voo o relevo de outro.
	_slice = null
	for key in chunks:
		var c: VoxelChunk = chunks[key]
		if c.dirty:
			build_chunk_mesh(c)


func apply_edits(source: Dictionary) -> void:
	edits.clear()
	for k in source:
		var parts: PackedStringArray = String(k).split(",")
		if parts.size() != 3:
			continue
		var pos := Vector3i(int(parts[0]), int(parts[1]), int(parts[2]))
		var b: int = int(source[k])
		edits[pos] = b
		_write_raw(pos, b)
		_touch_chunks_of(pos, true)
	# O `apply_edits` escreve por `_write_raw` e não emite `block_changed` (é a cláusula que a
	# perna 26 registrou como rejeitada para o rio), então o recolector por evento nunca roda
	# aqui: o campo do load volta a ser lido do grid numa passada, que é o mesmo preço que o
	# próprio load já paga por varrer o mundo inteiro.
	water_rebuild()


## O estado de um chunk em voo (dossie 24 §3.3, braco B): o cursor do nivel `y` e os
## quinze arrays que o andador ja encheu, que sao exatamente os que `build_chunk_mesh`
## declarava como locais -- agora vivem o tempo de uma cascata de fatias em vez do tempo
## de uma chamada. So um existe por vez (§3.3.1.3): o pico de arrays nao cresce, o que
## cresce e o tempo que eles ficam vivos. `stale` e a edicao que caiu no meio das fatias.
class _MeshSlice:
	var c: VoxelChunk = null
	var y: int = 0
	var stale: bool = false
	# Microsegundos de mesher gastos NESTE chunk ate aqui, acumulados entre frames e entre
	# rodadas quando uma edicao o devolve para o fim da fila. E o par do span (§5.1 gate 2).
	var us: int = 0
	var v := PackedVector3Array()
	var nr := PackedVector3Array()
	var uv := PackedVector2Array()
	var cl := PackedColorArray()
	var ix := PackedInt32Array()
	var wv := PackedVector3Array()
	var wn := PackedVector3Array()
	var wuv := PackedVector2Array()
	## A segunda textura do grupo de água (`Mesh.ARRAY_TEX_UV2`): a velocidade da correnteza em
	## XZ, que é o grau de liberdade que o `COLOR.a` não carrega — a perna 26 media o quanto a
	## água corre e nunca dizia para onde. É o valor de **canto** (`water_corner_vel`), não o da
	## célula, e um vetor por **vértice de água, sempre**, inclusive no lago (zero), porque um
	## formato que existe às vezes é um formato que quebra o surface.
	var wuv2 := PackedVector2Array()
	var wc := PackedColorArray()
	var wi := PackedInt32Array()
	var gv := PackedVector3Array()
	var gn := PackedVector3Array()
	var guv := PackedVector2Array()
	var gc := PackedColorArray()
	var gi := PackedInt32Array()


## Chunks ainda nao malhados ganham mesh sob demanda; ja malhados so sujos.
## O corte tem DUAS unidades e e assim de proposito (dossie 24 §3.4): `p_frame_budget` e
## quantos chunks o frame pode **comecar**, `MESH_FRAME_BUDGET_US` e quanto tempo ele pode
## gastar. Quem manda numa cascata e o relogio -- um chunk fatiado nao cabe em 8 ms -- e o
## teto de itens so mordia antes, quando a unidade de trabalho era o chunk inteiro.
func process(p_frame_budget: int) -> void:
	if _dirty.is_empty():
		return
	var t0 := Time.get_ticks_usec()
	var iniciados: int = 0
	var antes := Time.get_ticks_usec()
	while iniciados < p_frame_budget and not _dirty.is_empty():
		if _slice == null:
			# O teto manda em QUEM entra, nao so em quanto se anda. Sem esta linha o
			# frame fechava um chunk (commit), abria o proximo (varredura de topo) e
			# andava mais niveis por cima do budget — medido 15,39 ms no dreno da propia
			# suite contra um teto de 8 000 us, que e o furo #41 em miniatura: um corte
			# que so corta no meio do chunk nao corta o quadro.
			if antes - t0 >= MESH_FRAME_BUDGET_US:
				break
			_slice = _MeshSlice.new()
			_slice.c = _dirty.front()
			_scan_col_tops(_slice.c)
			_scan_water_corners(_slice.c)
			var apos := Time.get_ticks_usec()
			_mesh_worst_scan_us = maxi(_mesh_worst_scan_us, apos - antes)
			_slice.us = apos - antes
			antes = apos
			iniciados += 1
		while _slice.y < CHUNK_SIZE_Y:
			# O relogio DENTRO do laco e a linha desta perna. Lido so no fim do frame, como
			# era antes, ele nao podia cortar nada: era assim que um quadro pagava dois
			# chunks de ~87 ms (furo #41; 144-198 ms medidos no MESMO frame desta suíte).
			if antes - t0 >= MESH_FRAME_BUDGET_US:
				break
			_mesh_level(_slice)
			_slice.y += 1
			# A mesma leitura serve as duas contas: ela e o "agora" do teto no proximo giro
			# e o fim do nivel que acabou de rodar. Por isso o custo de trabalho do chunk
			# nao custa um relogio a mais no caminho quente (§3.3.1.3 cobra as arrays vivas,
			# nao a colheita).
			var depois := Time.get_ticks_usec()
			var nivel_us := depois - antes
			_slice.us += nivel_us
			# O overshoot do frame e UM nivel, e o que vale e o nivel mais CARO, nao a media
			# do chunk (2,39 ms = 152,74 ÷ 64 e uma MEDIA, e foi ela que estourou o teto
			# publicado no dreno: medido 16,49 ms contra 15,63 ms). Medido aqui, no mesmo
			# relogio que ja existia, entao o custo de trabalho nao paga uma leitura extra.
			_mesh_worst_level_us = maxi(_mesh_worst_level_us, nivel_us)
			antes = depois
		if _slice.y < CHUNK_SIZE_Y:
			break
		_finish_slice()
		antes = Time.get_ticks_usec()
	var gasto := Time.get_ticks_usec() - t0
	_mesh_worst_frame_us = maxi(_mesh_worst_frame_us, gasto)
	_last_mesh_ms = float(gasto) / 1000.0


## Fecha a fatia completa: comita a malha, tira o chunk da fila e, se uma edicao caiu no
## meio das fatias, devolve o chunk para o fim da fila com o `dirty` que o comitimento
## acabou de apagar. Sem esta ultima linha o mundo desenhado pararia de ser o mundo que
## existe, que e a unica propriedade que o §3.3 usou para escolher o braco.
func _finish_slice() -> void:
	var c: VoxelChunk = _slice.c
	var caduca: bool = _slice.stale
	_commit_slice(_slice)
	_slice = null
	_dirty.pop_front()
	if caduca:
		# O carimbo FICA aberto: a segunda rodada vai somar trabalho nele, e fechar agora
		# contaria um chunk que o jogador ainda nao ve pronto — a mesma classe do erro que
		# o §3.3.1.2 temia ao fechar o carimbo numa fatia do meio.
		c.dirty = true
		_dirty.append(c)
	else:
		_record_edit_cost(c)


## O chunk inteiro, de uma vez, sem perguntar ao relogio: o caminho do boot e de
## `generate_meshes_all()`, onde nao ha quadro para proteger -- e por isso que a malha do
## boot nao muda de byte com esta perna, e o SHA do bake-off continua sendo a testemunha.
func build_chunk_mesh(c: VoxelChunk) -> void:
	var st := _MeshSlice.new()
	st.c = c
	var t0 := Time.get_ticks_usec()
	_scan_col_tops(c)
	_scan_water_corners(c)
	# Os dois custos atomicos vao para o MESMO instrumento do caminho fatiado: o pior frame
	# honesto e budget + nivel + varredura + commit, e se a varredura e o comitimento só
	# fossem medidos no boot, a composicao publicada viria de outro caminho que nao o do
	# jogador editando (mandato 3: o numero vem do que corre).
	var apos := Time.get_ticks_usec()
	_mesh_worst_scan_us = maxi(_mesh_worst_scan_us, apos - t0)
	while st.y < CHUNK_SIZE_Y:
		_mesh_level(st)
		st.y += 1
	st.us = Time.get_ticks_usec() - t0
	_commit_slice(st)
	_record_edit_cost(c)


## Um nivel `y` do chunk dentro do estado da fatia: o corpo exato do laco que era interno a
## `build_chunk_mesh`, com arrays, origem e nivel lidos do estado. Compartilhar o corpo com
## o caminho inteiro e o que faz a borda de fatia (dossie 24 §3.3.1.1) sair do mesmo mesher
## que o boot usa -- se a regra de emissao mudar, muda nos dois juntos.
func _mesh_level(st: _MeshSlice) -> void:
	var c: VoxelChunk = st.c
	var ox: int = c.coord.x * CHUNK_SIZE_X
	var oz: int = c.coord.y * CHUNK_SIZE_Z
	var y: int = st.y
	for z in CHUNK_SIZE_Z:
		var gz: int = oz + z
		for x in CHUNK_SIZE_X:
			var b: int = c.get_block(x, y, z)
			if b == BlockDefs.Block.AIR:
				continue
			var gx: int = ox + x
			var dr: int = BlockDefs.draw_of(b)
			# O que o shader precisa saber antes de existir pixel (§3.3, refeito pelo dossie
			# 29 §3.2): o nível da coluna é um número **dela**, lido do campo, e não mais uma
			# contagem de voxels vizinhos. Por isso o recuo de topo deixou de ser a constante
			# `WATER_TOP_DROP` em toda célula: ele virou `(células − volume) + 0,12`, que vale
			# exatamente `0,12` quando o lençol é inteiro (`q % 4 == 0`, o mundo gerado) e até
			# `0,87` quando falta um quarto de bloco — é assim que uma lâmina de 20 cm aparece
			# num mundo de cubos de 1 m, que é o que a medição do tanque pedia
			# (`superficie_chata=false`). O `lido` é o guarda explícito do "ainda não li": com o
			# recuo podendo ser zero, o `-1,0` velho deixaria de discriminar e releria a coluna
			# em cada uma das seis faces.
			var lido := false
			var flags := Vector3.ZERO
			var band: int = -1
			var drop: float = WATER_TOP_DROP
			# O canto local (0,0) da célula emissora no cache da lâmina, ou (-1,-1) = "não li o
			# campo desta coluna". É a sentinela que o `-1,0` do recuo era antes: com o recuo
			# podendo ser zero, só o par de coordenadas discrimina o caminho novo do velho, e o
			# velho tem de continuar desenhando exatamente o que desenhava (dossie 29 §3.2).
			var canto0 := Vector2i(-1, -1)
			for f in 6:
				var n: Vector3i = FACE_NORMALS[f]
				var nb: int = get_block_xyz(gx + n.x, y + n.y, gz + n.z)
				if dr == BlockDefs.Draw.LIQUID:
					# Parede só onde a água encontra a terra (dossie 29 §3.3): a face horizontal
					# decide pela **coluna** do vizinho, não pelo voxel dele na altura da célula.
					# Coluna molhada é fronteira selada pelo pano do §3.1 — as duas células dividem
					# o mesmo par de cantos, então a igualdade não é esperança, é identidade de
					# função, e `canto_com_partilha` mede o `max |Δy|`. Sem o muro do degrau o vão
					# que o comentário antigo temia só existiria se os dois cantos discordassem.
					# Contra sólido e contra o céu a regra é a de sempre: nenhum muro de água
					# dentro da terra, nenhuma tampa em coluna coberta.
					if n.y == 0:
						if water_lvlq(gx + n.x, gz + n.z) >= 0:
							continue
						if nb != BlockDefs.Block.AIR:
							continue
					elif nb != BlockDefs.Block.AIR:
						continue
				elif dr == BlockDefs.Draw.ALPHA:
					# panos contra panos nao tem face: a emenda de dois vidros
					# identicos e uma superficie so na janela do jogador
					if nb == b or BlockDefs.is_opaque(nb):
						continue
				elif BlockDefs.is_opaque(nb):
					continue
				if dr == BlockDefs.Draw.LIQUID:
					if not lido:
						lido = true
						var q_c: int = water_q_at(gx, gz)
						var bot_c: int = water_bot_at(gx, gz)
						# `coberto` e lido ANTES do fallback abaixo fabricar lençol inteiro: e ele
						# que diz se o numero que vai para o vertice veio do campo ou da hipotese
						# preservada. Sem esta variavel, o `q_c <= 0` deixaria de ser ausencia e
						# viraria altura, e a checagem `campo_cobre_a_agua_do_grid` perderia o
						# motivo de existir.
						var coberto: bool = q_c > 0
						if q_c <= 0:
							# O campo cobre toda célula de água depois do `water_rebuild`, e a
							# checagem `campo_cobre_a_agua_do_grid` do gate é quem garante: se
							# ele não souber da coluna, tratar a célula como lençol inteiro é o
							# que preserva a geometria anterior em vez de colapsá-la no plano do
							# chão.
							q_c = QUARTERS_PER_BLOCK
							bot_c = y
						var celulas: int = (q_c + QUARTERS_PER_BLOCK - 1) / QUARTERS_PER_BLOCK
						var eh_topo: bool = y == bot_c + celulas - 1
						# Celula do meio do lençol encosta exatamente em y+1: o recuo de
						# topo era 0,12 em TODA face, o que abria uma fresta horizontal de
						# 0,12 m entre cada par de quads laterais empilhados. Aqui so o topo
						# da coluna recua, e o recuo carrega o que falta do ultimo bloco.
						drop = 0.0 if not eh_topo else (
							float(celulas) - float(q_c) / float(QUARTERS_PER_BLOCK)
						) + WATER_TOP_DROP
						flags = Vector3(
							1.0 if eh_topo else 0.0,
							minf(float(q_c), 16.0) / 16.0,
							gen.flow_at(gx, gz))
						# O canto so e entregue no TOPO da coluna coberta: a celula do meio
						# encosta exatamente em y+1 e a altura do plano nao e dela -- e o que
						# mantém a pilha contra a margem indo do fundo ate a lamina sem emenda
						# (dossie 29 §3.2, o comentario de `drop` acima e a testemunha).
						if eh_topo and coberto:
							canto0 = Vector2i(x, z)
						# A banda de bacia entra aqui, nao no `tile_for(b, face)`, porque o tile
						# do rio e a unica parte visual desta perna que distingue o tronco da
						# cabeceira: o `COLOR.a` diz rio-ou-lago e os quatro tiles dizem onde
						# dentro do rio (dossie 26 §3.7).
						band = gen.river_band(gx, gz)
					var tile: int = BlockDefs.tile_for(b, FACE_TILE[f], band)
					_emit_face(st.wv, st.wn, st.wuv, st.wc, st.wi, gx, y, gz, f, tile,
						PackedFloat32Array([1.0, 1.0, 1.0, 1.0]), FACE_TINT[f],
						drop, flags, true, -1, canto0)
					# A correnteza entra no MESMO indice dos quatro vertices que o `_emit_face`
					# acabou de escrever, e por **canto**: `water_corner_vel` e funcao do canto da
					# grade, nao da celula, entao os dois quads que dividem um canto recebem o
					# mesmo numero -- e o que faz o advectar do shader nao abrir emenda entre eles
					# (ver `water_corner_vel`). Ler aqui e nao dentro de `_emit_face` continua
					# sendo o que garante o par de tamanhos: `wuv2` cresce com `wv` por construcao,
					# nao por assinatura.
					for k in 4:
						var canto: Vector3i = FACE_CORNERS[f][k]
						st.wuv2.append(water_corner_vel(gx + canto.x, gz + canto.z))
				else:
					var tile: int = BlockDefs.tile_for(b, FACE_TILE[f])
					if dr == BlockDefs.Draw.ALPHA:
						_emit_face(st.gv, st.gn, st.guv, st.gc, st.gi, gx, y, gz, f, tile,
							_corner_ao_array(gx, y, gz, f), FACE_TINT[f], 0.0)
					else:
						var ao := _corner_ao_array(gx, y, gz, f)
						var jitter: float = float(_hash3(gx, y, gz) % 5) * 0.012
						_exposure_faces += 1
						# O `false` e posicional e obrigatorio: `liquid` vem antes de `topo` na
						# assinatura, e omiti-lo fazia o inteiro do topo entrar como o booleano --
						# a face opaca sai pelo ramo da agua, com o alfa do `water_flags.z`
						# (zero) e o B=1 das laterais, que e exatamente a assinatura do vermelho
						# `opaco_preserva_rgb_da_face` (rgb_iguais 1 608 de 4 496, a_max 0,000).
						_emit_face(st.v, st.nr, st.uv, st.cl, st.ix, gx, y, gz, f, tile, ao,
							FACE_TINT[f] + jitter, 0.0, Vector3.ZERO, false,
							_ct_top[z * CHUNK_SIZE_X + x])


## O ponto de comitimento: so aqui o chunk ganha malha, `dirty` vira falso, o contador
## sobe e o carimbo de latencia fecha. Fechar o carimbo numa fatia do meio faria o
## `mean_us` do instrumento medir outra coisa sem dizer, que e a classe do furo #44/#56
## (a testemunha virar constante) e e o preco que o §3.3.1.2 do dossie 24 cobra do B.
func _commit_slice(st: _MeshSlice) -> void:
	var tc := Time.get_ticks_usec()
	var c: VoxelChunk = st.c
	var mesh := ArrayMesh.new()
	# O indice do surface e o que era antes de acrescentar: um chunk de vidro sem
	# agua tem dois surfaces e o hardcoded 2 caia fora deles, e o pano ficava sem
	# material nenhum (o erro do engine passavaquieto na suíte de triangulos).
	var s := 0
	if not st.v.is_empty():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _surface_arrays(st.v, st.nr, st.uv, st.cl, st.ix))
		mesh.surface_set_material(s, _mat_opaque)
		s += 1
	if not st.wv.is_empty():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,
			_surface_arrays(st.wv, st.wn, st.wuv, st.wc, st.wi, st.wuv2))
		mesh.surface_set_material(s, _mat_water)
		s += 1
	if not st.gv.is_empty():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _surface_arrays(st.gv, st.gn, st.guv, st.gc, st.gi))
		mesh.surface_set_material(s, _mat_glass)
		s += 1

	if c.mesh_instance == null:
		c.mesh_instance = MeshInstance3D.new()
		c.mesh_instance.name = "chunk_%d_%d" % [c.coord.x, c.coord.y]
		nodes_root.add_child(c.mesh_instance)
	c.mesh_instance.mesh = mesh
	c.dirty = false
	_meshes_built += 1
	# O commit (o `ArrayMesh`, o upload das superficies e o no que nasce) e trabalho DESTE
	# chunk, nao do proximo que herdar o relogio do frame: por isso ele entra em `st.us`
	# aqui. A conta nao fecha neste ponto — quem fecha e dono da decisao de reabrir ou nao
	# a fila (`_finish_slice`), e um chunk editado no meio das fatias soma a segunda rodada.
	var commit_us := Time.get_ticks_usec() - tc
	st.us += commit_us
	_mesh_worst_commit_us = maxi(_mesh_worst_commit_us, commit_us)
	if _edit_stamp.has(c.coord):
		_edit_build_us[c.coord] = int(_edit_build_us.get(c.coord, 0)) + st.us


func pending_meshes() -> int:
	return _dirty.size()


func last_mesh_ms() -> float:
	return _last_mesh_ms


## A composicao do pior frame de malharia, em usec, do caminho que o jogador usa
## (`process()`): o teto que corta niveis + o nivel mais caro que o frame pode herdade +
## a varredura de topo + o comitimento, cada um medido onde ele acontece. `frame_us` e o
## maximo do total de um `process()` e por isso nunca inclui o boot — la nao ha quadro para
## proteger (§3.3), e um numero do boot publicado como teto de frame seria a testemunha
## errada. Quem escreve um teto de frame publica esta linha, nao a soma dos adjetivos.
func mesh_frame_worst() -> Dictionary:
	return {
		"budget_us": MESH_FRAME_BUDGET_US,
		"level_us": _mesh_worst_level_us,
		"scan_us": _mesh_worst_scan_us,
		"commit_us": _mesh_worst_commit_us,
		"frame_us": _mesh_worst_frame_us,
	}


func meshes_built() -> int:
	return _meshes_built


func chunk_at(p: Vector3i) -> VoxelChunk:
	return chunks.get(Coords.chunk_of(p))


## Total de triangulos malhados agora: e a medida que prova que o face-culling
## cortou as faces internas (chunks cheios nao podem dar triangulo de volume).
func triangle_count() -> int:
	var n := 0
	for key in chunks:
		var c: VoxelChunk = chunks[key]
		if c.mesh_instance == null or c.mesh_instance.mesh == null:
			continue
		for s in c.mesh_instance.mesh.get_surface_count():
			var arr: Array = c.mesh_instance.mesh.surface_get_arrays(s)
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			n += int(idx.size() / 3)
	return n


func get_block(p: Vector3i) -> int:
	return get_block_xyz(p.x, p.y, p.z)


## Fora dos limites: x/z e y<0 sao solidos (parede invisivel e piso do mundo),
## y acima do topo e ar.
func get_block_xyz(x: int, y: int, z: int) -> int:
	if y < 0:
		return BlockDefs.Block.STONE
	if y >= CHUNK_SIZE_Y:
		return BlockDefs.Block.AIR
	if x < 0 or z < 0 or x >= _sx or z >= _sz:
		return BlockDefs.Block.STONE
	if _flat_ready:
		return _flat[(y * _sz + z) * _sx + x]
	var c = chunks.get(Coords.chunk_of(Vector3i(x, y, z)))
	if c == null:
		return BlockDefs.Block.STONE
	var l := Coords.local_of(Vector3i(x, y, z), c.coord)
	return c.get_block(l.x, l.y, l.z)


func _write_raw(p: Vector3i, b: int) -> void:
	var c := chunk_at(p)
	if c == null:
		return
	var l := Coords.local_of(p, c.coord)
	c.set_block(l.x, l.y, l.z, b)
	if _flat_ready:
		_flat[(p.y * _sz + p.z) * _sx + p.x] = b


func set_block(p: Vector3i, b: int, record: bool = true) -> bool:
	if not VoxelConfig.in_world_bounds(p):
		return false
	var prev: int = get_block(p)
	if prev == b:
		return false
	_write_raw(p, b)
	if record:
		edits[p] = b
	_touch_chunks_of(p, true)
	# A coluna escrita volta a ser lida do grid **antes** do sinal sair, para que quem escuta
	# (`WaterSim`, `BlockUpdateQueue`) veja o nível já coerente com o voxel que mudou. Sem isto
	# o campo fica velho em toda lavra, queda e cavar, e um solver velho é pior que nenhum: ele
	# iguala duas colunas que já não existem.
	_water_recolher_de(p)
	block_changed.emit(p, prev, b)
	return true


## A celula p tem chao? O suporte e sempre a celula de baixo lida por get_block_xyz,
## que ja devolve STONE fora do mapa (parede invisivel e piso do mundo, :274-282) -- por
## isso a queda nunca precisa de tratamento de borda, e nunca de varredura: quem pergunta
## e o evento que escreveu no grid, nao um laco sobre as 1.048.576 celulas.
func is_supported(p: Vector3i) -> bool:
	return BlockDefs.is_solid(get_block_xyz(p.x, p.y - 1, p.z))


## Pouso de bloco com gravidade: escreve a celula so onde ela e livre ou liquida, que e
## o unico caso em que o grao desloca o que ja estava la sem destruir construcao. Rocha,
## madeira e bancada devolvem false e quem caiu vira outra decisao (empilhar ao lado),
## nunca reescrita silenciosa de obra alheia.
func place_falling_block(cell: Vector3i, b: int) -> bool:
	var cur: int = get_block(cell)
	if cur != BlockDefs.Block.AIR and BlockDefs.draw_of(cur) != BlockDefs.Draw.LIQUID:
		return false
	return set_block(cell, b)


func _touch_chunks_of(p: Vector3i, force: bool) -> void:
	var key := Coords.chunk_of(p)
	_mark(key)
	var l := Coords.local_of(p, key)
	if l.x == 0:
		_mark(key + Vector2i(-1, 0))
	elif l.x == CHUNK_SIZE_X - 1:
		_mark(key + Vector2i(1, 0))
	if l.z == 0:
		_mark(key + Vector2i(0, -1))
	elif l.z == CHUNK_SIZE_Z - 1:
		_mark(key + Vector2i(0, 1))


func _mark(key: Vector2i) -> void:
	var c = chunks.get(key)
	if c == null:
		return
	c.dirty = true
	# A edicao caiu no chunk que esta em fatia agora? Entao os niveis ja andados dela nao a
	# viram, e o round que esta comitando vai devolver o chunk para o fim da fila
	# (`_finish_slice`). Sem esta linha o `not _dirty.has(c)` de baixo engoliria a segunda
	# passada e o mundo desenhado ficaria mais velho que o mundo que existe.
	if _slice != null and _slice.c == c:
		_slice.stale = true
	# So chunk ja malhado tem "custo de edicao": a primeira malharia do boot e o
	# lote inteiro, que ja tem coluna propria no `mesh_ms`. Varios edits no mesmo
	# chunk antes do mesh guardam o PRIMEIRO carimbo porque o que se quer medir e
	# o atraso ate o jogador ver o bloco trocado, nao a media das chamadas.
	if c.mesh_instance != null and not _edit_stamp.has(key):
		_edit_stamp[key] = Time.get_ticks_usec()
	if not _dirty.has(c):
		_dirty.append(c)


## Fecha a conta de um chunk carimbado com as DUAS grandezas que o dossie 24 §5.1 separa:
## o SPAN (`us`: usec entre a edicao que sujou o chunk e o mesh pronto, inclusive a espera
## pelo orcamento de frame) e o TRABALHO (`build_us`: os microsegundos que o mesher de fato
## gastou nele). Ate o braco B os dois eram o mesmo numero porque um chunk fechava num frame
## so; com fatia eles se separam por construcao — medido, span 95 351 -> 128 663 (+34,9 %)
## com trabalho 5 327 -> 5 078 (-4,7 %) — e uma regua que soma o span passaria a acusar o
## corte de trocar de victima pelo motivo errado, que e a classe do furo #44.
func _record_edit_cost(c: VoxelChunk) -> void:
	if not _edit_stamp.has(c.coord):
		return
	var us: int = int(Time.get_ticks_usec()) - int(_edit_stamp[c.coord])
	var build: int = int(_edit_build_us.get(c.coord, 0))
	_edit_stamp.erase(c.coord)
	_edit_build_us.erase(c.coord)
	_edit_us_total += us
	_edit_us_count += 1
	_edit_us_worst = maxi(_edit_us_worst, us)
	_edit_build_total += build
	_edit_build_worst = maxi(_edit_build_worst, build)


## Aggregate do custo de edicao local, no estilo das outras colunas de medida.
## `count` zero significa "ninguem editou ainda", nao "e barato"; `pending` sao os
## carimbos abertos cujo mesh ainda nao rodou -- sair com pending > 0 descarta
## latencia real e o readback precisa dizer isso com o numero na mesa.
## As duas medias sao grandezas diferentes e uma regua precisa dizer qual usa:
## `mean_us` e o span (edicao ate mesh pronto, com a espera do orcamento dentro)
## e `mean_build_us` e o trabalho (so os usec que o mesher gastou no chunk).
func edit_mesh_cost() -> Dictionary:
	return {
		"count": _edit_us_count,
		"worst_us": _edit_us_worst,
		"mean_us": (
			float(_edit_us_total) / float(_edit_us_count)
			if _edit_us_count > 0 else 0.0
		),
		"worst_build_us": _edit_build_worst,
		"mean_build_us": (
			float(_edit_build_total) / float(_edit_us_count)
			if _edit_us_count > 0 else 0.0
		),
		"pending": _edit_stamp.size(),
	}


func is_solid(p: Vector3i) -> bool:
	return BlockDefs.is_solid(get_block(p))


func is_solid_xyz(x: int, y: int, z: int) -> bool:
	return BlockDefs.is_solid(get_block_xyz(x, y, z))


func is_water_xyz(x: int, y: int, z: int) -> bool:
	return get_block_xyz(x, y, z) == BlockDefs.Block.WATER


## Consulta de corpo macio (plantas altas da vegetação, §3.5 da pauta 34): o campo se registra em
## `Vegetation.setup()`. Sem registro não há corpo macio nenhum — plantas não colidem, que é o
## estado de sempre desta classe de consulta no corpo.
var soft_ocupancia: Callable = Callable()


func soft_ocupa(box: AABB) -> bool:
	return soft_ocupancia.is_valid() and bool(soft_ocupancia.call(box))


func aabb_hits_solid(box: AABB) -> bool:
	var lo := Vector3i(
		floori(box.position.x), floori(box.position.y), floori(box.position.z))
	var hi := Vector3i(
		floori(box.end.x - 0.0001), floori(box.end.y - 0.0001), floori(box.end.z - 0.0001))
	for y in range(lo.y, hi.y + 1):
		for z in range(lo.z, hi.z + 1):
			for x in range(lo.x, hi.x + 1):
				if is_solid_xyz(x, y, z):
					return true
	return false


func box_in_water(box: AABB) -> bool:
	var lo := Vector3i(
		floori(box.position.x), floori(box.position.y), floori(box.position.z))
	var hi := Vector3i(floori(box.end.x), floori(box.end.y), floori(box.end.z))
	for y in range(lo.y, hi.y + 1):
		for z in range(lo.z, hi.z + 1):
			for x in range(lo.x, hi.x + 1):
				if is_water_xyz(x, y, z):
					return true
	return false


class VoxelRayHit:
	var valid: bool = false
	var voxel := Vector3i.ZERO
	var normal := Vector3i.ZERO
	var point := Vector3.ZERO
	var block: int = 0
	var distance: float = 0.0


## Sinal do eixo do raio. Nao e signi(): signi trunca o float para int antes de
## comparar, entao signi(-0.783) devolve 0 e todo raio inclinado ficava preso na
## celula de origem.
static func _axis_sign(v: float) -> int:
	if v > 1e-8:
		return 1
	if v < -1e-8:
		return -1
	return 0


## Amanatides & Woo: atravessia de grade exatamente na ordem de fronteira.
func ray_voxel(origin: Vector3, direction: Vector3, max_dist: float) -> VoxelRayHit:
	var res := VoxelRayHit.new()
	if direction.length_squared() < 1e-12:
		return res
	var d := direction.normalized()
	var cell := Coords.to_block(origin)
	var step := Vector3i(_axis_sign(d.x), _axis_sign(d.y), _axis_sign(d.z))
	var t_max := Vector3(INF, INF, INF)
	var t_delta := Vector3(INF, INF, INF)
	for axis in 3:
		var comp: float = d[axis]
		if absf(comp) > 1e-8:
			t_delta[axis] = absf(1.0 / comp)
			var bound: float = float(cell[axis]) + (1.0 if step[axis] > 0 else 0.0)
			t_max[axis] = (bound - origin[axis]) / comp
	var normal := Vector3i.ZERO
	var travelled := 0.0
	for _iter in MAX_DDA_STEPS:
		if is_solid_xyz(cell.x, cell.y, cell.z):
			res.valid = true
			res.voxel = cell
			res.normal = normal
			res.block = get_block(cell)
			res.distance = travelled
			res.point = origin + d * maxf(travelled, 0.0)
			return res
		if t_max.x <= t_max.y and t_max.x <= t_max.z:
			travelled = t_max.x
			t_max.x += t_delta.x
			cell.x += step.x
			normal = Vector3i(-step.x, 0, 0)
		elif t_max.y <= t_max.z:
			travelled = t_max.y
			t_max.y += t_delta.y
			cell.y += step.y
			normal = Vector3i(0, -step.y, 0)
		else:
			travelled = t_max.z
			t_max.z += t_delta.z
			cell.z += step.z
			normal = Vector3i(0, 0, -step.z)
		if travelled > max_dist:
			break
	return res


func line_of_sight(from: Vector3, to: Vector3) -> bool:
	var dir := to - from
	var dist := dir.length()
	if dist < 0.001:
		return true
	var hit := ray_voxel(from, dir, dist)
	return (not hit.valid) or hit.distance >= dist - 0.05


func surface_height(x: int, z: int) -> int:
	var y := CHUNK_SIZE_Y - 1
	while y > 0:
		if is_solid_xyz(x, y, z):
			return y
		y -= 1
	return 0


## O plano de agua da coluna (dossie 23 §3.7, refeito pelo dossie 29 §3.2): o `y` de mundo
## onde a superficie ondulada daquele ponto esta — o nivel do campo de altura menos o
## recuo de topo que a malharia aplica — ou `-1,0` quando a coluna nao tem agua nenhuma.
## Antes o numero vinha de descer do teto ate o primeiro voxel de agua, o que devolvia o
## TOPO do ultimo bloco inteiro: com uma lamina de 20 cm desenhada em 21,13 o anel de
## impacto pousava em 21,88. Com o campo pronto a leitura e O(1) e diz o plano real; sem
## campo (boot antes do `water_rebuild`) vale a descida velha, que nunca erra por muito.
func water_surface_y(x: int, z: int) -> float:
	if water_ready:
		var lvl: float = water_level_at(x, z)
		return -1.0 if lvl < 0.0 else lvl - WATER_TOP_DROP
	var y := CHUNK_SIZE_Y - 1
	while y >= 0:
		if is_water_xyz(x, y, z):
			return float(y) + 1.0 - WATER_TOP_DROP
		y -= 1
	return -1.0


# ------------------------------------------------------------------ malharia

static func _ensure_tables() -> void:
	if _tables_ready:
		return
	for f in FACE_NORMALS.size():
		var n: Vector3i = FACE_NORMALS[f]
		var axes: Array = []
		for a in 3:
			if n[a] == 0:
				axes.append(a)
		var per_corner: Array = []
		for k in 4:
			var corner: Vector3i = FACE_CORNERS[f][k]
			var u1 := Vector3i.ZERO
			var u2 := Vector3i.ZERO
			u1[axes[0]] = 1 if corner[axes[0]] == 1 else -1
			u2[axes[1]] = 1 if corner[axes[1]] == 1 else -1
			per_corner.append([n + u1, n + u2, n + u1 + u2])
		_ao_offsets.append(per_corner)
	_tables_ready = true


## Varre o topo de cada coluna do chunk, **uma vez por rebuild** (dossie 23 §3.10b).
## Desce do teto e para no primeiro solido, entao a coluna coberta custa uma leitura e a
## coluna de ar custa `CHUNK_SIZE_Y` -- a mesma conta do `surface_height`
## (`voxel_world.gd:463-469`), feita uma vez por coluna em vez de uma por face.
##
## A leitura e no `data` do proprio chunk, nao por `get_block_xyz`: aqui sao ate 16 384
## perguntas por rebuild e o `get_block_xyz` gasta cada uma em quatro testes de limite que,
## dentro do chunk sendo malhado, nunca sao verdadeiros (x e z vem do laco, y de
## `CHUNK_SIZE_Y`). O indice e o MESMO caminho linear que `c.get_block` usa, e o chunk tem
## altura cheia (`CHUNK_SIZE_Y` camadas), entao a coluna inteira cabe nos 16 KB do proprio
## `data` -- nem o `ox` nem o `oz` globais entram na conta.
func _scan_col_tops(c: VoxelChunk) -> void:
	var n := CHUNK_SIZE_X * CHUNK_SIZE_Z
	if _ct_top.size() != n:
		_ct_top.resize(n)
	var d: PackedByteArray = c.data
	for z in CHUNK_SIZE_Z:
		for x in CHUNK_SIZE_X:
			# O indice comeca no **topo** da coluna, porque e de la que a conta desce:
			# o local e `(y * CHUNK_SIZE_Z + z) * CHUNK_SIZE_X + x`, entao o passo e um
			# `n` por camada e o primeiro byte lido e o de `y = CHUNK_SIZE_Y - 1`.
			var i: int = (CHUNK_SIZE_Y - 1) * n + z * CHUNK_SIZE_X + x
			var top := -1
			var y := CHUNK_SIZE_Y - 1
			while y >= 0:
				if BlockDefs.is_solid(d[i]):
					top = y
					break
				i -= n
				y -= 1
			_ct_top[z * CHUNK_SIZE_X + x] = top
	_exposure_cols += n
	_exposure_chunks += 1


## Varre os 289 cantos do chunk **uma vez por rebuild** (dossie 29 §3.2), ao lado do
## `_scan_col_tops` e dentro da mesma janela de relógio que alimenta `_mesh_worst_scan_us` — o
## instrumento de custo que a perna 24 deixou é a única testemunha desta casa, e um scan fora dele
## sai invisível no gate de budget.
##
## A unidade é o canto da grade, não a célula: `piso` é o topo da coluna mais alta entre as que
## tocam o canto e a altura é `maxf(média, piso)` **com o `WATER_TOP_DROP` dentro do valor**, para
## o recuo de 12 cm ser aplicado uma vez por canto e não uma vez por célula emissora. É esse clamp
## que fecha a saia: com o canto nunca abaixo do piso de nenhuma das suas colunas, o vértice de
## cima da parede fica acima da base (`float(gy)`) e o quad não inverte — medido na sonda do §3.1
## como `soldavel=136 nao_soldavel=0`.
##
## Fora do mapa não conta: `water_lvlq` devolve -1 para seco **e** para fora, então uma coluna
## inexistente não abaixa a média nem o piso de um canto de borda. O divisor é o que contou
## (`_ws_n`), e a precedente da forma é `water_corner_vel`.
func _scan_water_corners(c: VoxelChunk) -> void:
	var ox: int = c.coord.x * CHUNK_SIZE_X
	var oz: int = c.coord.y * CHUNK_SIZE_Z
	if _ws_y.size() != LAMINA_CORNERS:
		_ws_y.resize(LAMINA_CORNERS)
		_ws_n.resize(LAMINA_CORNERS)
		_ws_q.resize(LAMINA_CORNERS)
		_ws_f.resize(LAMINA_CORNERS)
	if _ws_col.size() != LAMINA_COLS:
		_ws_col.resize(LAMINA_COLS)
	# Uma leitura por coluna no intervalo [ox-1, ox+16] × [oz-1, oz+16]. Os quatro números saem do
	# campo O(1) do próprio mundo, não do `data` do chunk: o canto da borda toca a coluna do chunk
	# vizinho, e é por isso que este riscado tem 18 e não 16 de lado.
	for j in LAMINA_SW:
		var gz: int = oz - 1 + j
		for i in LAMINA_SW:
			var gx: int = ox - 1 + i
			var o: int = (j * LAMINA_SW + i) * 4
			var lq: int = water_lvlq(gx, gz)
			if lq < 0:
				_ws_col[o] = -1.0
				_ws_col[o + 1] = -1.0
				_ws_col[o + 2] = 0.0
				_ws_col[o + 3] = 0.0
				continue
			var q: int = water_q_at(gx, gz)
			_ws_col[o] = float(lq)
			_ws_col[o + 1] = float(water_bot_at(gx, gz)
				+ (q + QUARTERS_PER_BLOCK - 1) / QUARTERS_PER_BLOCK - 1)
			_ws_col[o + 2] = float(q)
			_ws_col[o + 3] = gen.flow_at(gx, gz)
	for j in LAMINA_W:
		for i in LAMINA_W:
			var soma_y := 0.0
			var soma_q := 0.0
			var soma_f := 0.0
			var piso := -1.0
			var n := 0
			for dz in 2:
				for dx in 2:
					# O canto local (i, j) é o global (ox+i, oz+j) e toca as colunas
					# (ox+i-1, oz+j-1) .. (ox+i, oz+j): os quatro índices do riscado acima.
					var o: int = ((j + dz) * LAMINA_SW + (i + dx)) * 4
					var lq: float = _ws_col[o]
					if lq < 0.0:
						continue
					soma_y += lq / float(QUARTERS_PER_BLOCK) - WATER_TOP_DROP
					soma_q += _ws_col[o + 2]
					soma_f += _ws_col[o + 3]
					piso = maxf(piso, _ws_col[o + 1])
					n += 1
			var ci: int = j * LAMINA_W + i
			if n == 0:
				_ws_y[ci] = -1.0
				_ws_n[ci] = 0.0
				_ws_q[ci] = 0.0
				_ws_f[ci] = 0.0
				continue
			_ws_y[ci] = maxf(soma_y / float(n), piso)
			_ws_n[ci] = float(n)
			_ws_q[ci] = soma_q / float(n)
			_ws_f[ci] = soma_f / float(n)


## Os tres numeros do §3.10b: quantos chunks foram varridos, quantas colunas isso da e
## quantas faces essas colunas emitiram. E a linha que impede a varredura por face de
## voltar pela janela -- `col_lidas == chunks_lidos * 256` e aritmetica de uma leitura por
## coluna, e `faces_por_coluna` ao lado mostra o que o braco rejeitado custaria.
func exposure_diagnostics() -> Dictionary:
	return {
		"chunks_lidos": _exposure_chunks, "col_lidas": _exposure_cols,
		"faces_opacas": _exposure_faces, "fall": EXPOSURE_FALL,
	}


func _corner_ao_array(gx: int, gy: int, gz: int, f: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(4)
	var corners: Array = _ao_offsets[f]
	for k in 4:
		var offs: Array = corners[k]
		var s1: Vector3i = offs[0]
		var s2: Vector3i = offs[1]
		var cr: Vector3i = offs[2]
		var a: int = _opaque_at(gx + s1.x, gy + s1.y, gz + s1.z)
		var b: int = _opaque_at(gx + s2.x, gy + s2.y, gz + s2.z)
		var cc: int = _opaque_at(gx + cr.x, gy + cr.y, gz + cr.z)
		var ao: int = 3 - (a + b + cc)
		if a == 1 and b == 1:
			ao = 0
		out[k] = lerpf(AO_MIN_BRIGHT, 1.0, float(ao) / 3.0)
	return out


func _opaque_at(x: int, y: int, z: int) -> int:
	return 1 if BlockDefs.is_opaque(get_block_xyz(x, y, z)) else 0


## `uvs2` so a agua carrega: e o `Mesh.ARRAY_TEX_UV2` (=6) e o canal por onde a velocidade da
## correnteza (media das quatro celulas do canto, `water_corner_vel`) chega ao `vertex()` e ao
## `fragment()`. Os outros dois grupos passam null e o surface deles continua sem UV2 nenhum,
## que e o que era antes desta perna.
static func _surface_arrays(
	verts: PackedVector3Array, norms: PackedVector3Array, uvs: PackedVector2Array,
	cols: PackedColorArray, idx: PackedInt32Array, uvs2 = null) -> Array:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = verts
	a[Mesh.ARRAY_NORMAL] = norms
	a[Mesh.ARRAY_TEX_UV] = uvs
	a[Mesh.ARRAY_COLOR] = cols
	a[Mesh.ARRAY_INDEX] = idx
	if uvs2 != null:
		a[Mesh.ARRAY_TEX_UV2] = uvs2
	return a


func _emit_face(
	verts: PackedVector3Array, norms: PackedVector3Array, uvs: PackedVector2Array,
	cols: PackedColorArray, idx: PackedInt32Array,
	gx: int, gy: int, gz: int, f: int, tile: int,
	ao: PackedFloat32Array, tint: float, top_drop: float,
	water_flags: Vector3 = Vector3.ZERO, liquid: bool = false, topo: int = -1,
	canto0: Vector2i = Vector2i(-1, -1)) -> void:
	var base: int = verts.size()
	var corners: Array = FACE_CORNERS[f]
	var face_uvs: Array = FACE_UVS[f]
	var n: Vector3i = FACE_NORMALS[f]
	var tu: float = float(tile % VoxelAtlas.GRID) / VoxelAtlas.GRID
	var tv: float = float(int(tile / VoxelAtlas.GRID)) / VoxelAtlas.GRID
	var span: float = 1.0 / VoxelAtlas.GRID
	var inset: float = 0.35 / float(VoxelAtlas.GRID * VoxelAtlas.TILE)
	# As quatro alturas do quad antes do primeiro vertice (dossie 29 §3.5): a normal
	# analitica do topo e funcao das quatro, entao ela tem de existir antes do laco que
	# emite. O cache e de MEMBRO e nao de chamada pelo mesmo motivo do §3.2 -- um array
	# novo por face dentro do laco que a perna 24 orcou em tempo.
	var lam: bool = liquid and canto0.x >= 0
	for k in 4:
		var c: Vector3i = corners[k]
		_face_y[k] = float(gy) + float(c.y)
		if c.y == 1:
			# O canto do plano leva o recuo de 12 cm DENTRO do numero, aplicado uma vez por
			# canto (§3.2): duas celulas vizinhas que desenham o mesmo canto leriam dois
			# numeros se o recuo escalasse no laco. Sem canto lido, o `top_drop` velho faz
			# exatamente o que fazia -- e ele vale zero na celula do meio, que encosta em y+1.
			if lam:
				_face_y[k] = _ws_y[(canto0.y + c.z) * LAMINA_W + (canto0.x + c.x)]
			elif top_drop > 0.0:
				_face_y[k] -= top_drop
	var nrm := Vector3(n)
	if lam and f == 4:
		# A normal e do QUAD, nao da face do cubo: `cross(v2 - v0, v3 - v1)` sobre as alturas
		# que vao ser gravadas, na mesma ordem de `FACE_CORNERS` que o gate recomputa -- as
		# duas contas tem de ser a mesma conta ou `normal_segue_o_declive` julga o censo, nao
		# a malha. Numa lamina chata os quatro cantos sao iguais e o produto devolve (0,1,0)
		# exato, que e o que protege a banda de indiferenca das checagens que ja existiam. Um
		# muro (f 0..3) conserva a normal do muro: e a clausula do §3.5, nao um acidente do
		# produto cruzado dar zero.
		var d1 := Vector3(float(corners[2].x - corners[0].x), _face_y[2] - _face_y[0],
			float(corners[2].z - corners[0].z))
		var d2 := Vector3(float(corners[3].x - corners[1].x), _face_y[3] - _face_y[1],
			float(corners[3].z - corners[1].z))
		var cr: Vector3 = d1.cross(d2)
		if cr.length_squared() > 1e-12:
			nrm = cr.normalized()
			if nrm.y < 0.0:
				nrm = -nrm
	for k in 4:
		var corner: Vector3i = corners[k]
		var py: float = _face_y[k]
		verts.append(Vector3(float(gx) + float(corner.x), py, float(gz) + float(corner.z)))
		norms.append(nrm)
		uvs.append(Vector2(
			tu + inset + face_uvs[k].x * (span - 2.0 * inset),
			tv + inset + face_uvs[k].y * (span - 2.0 * inset)))
		var bright: float = clampf(tint * ao[k], 0.05, 1.2)
		if liquid:
			# Agua: aqui o COLOR nao e cor, e o atributo que o shader lee, e com isto
			# o furo #43 fecha (o canal era escrito com o tint da face e lido por
			# ninguem). R vale so no canto de topo de quem nao tem agua em cima, para
			# o quad de topo e as laterais do mesmo bloco se moverem pelo mesmo numero.
			# O alfa era o 1,0 do #67 — escrito em todo vertice e lido por ninguem.
			# Passa a ser a correnteza do §3.4: 0 no lago e no mar, `RIVER_FLOW_MIN`..1
			# no canal, e o comprador e o `fragment()` (a clausula do §3.4, medida com
			# os 442 pares de celulas no mesmo plano).
			#
			# O predicado era `top_drop > 0.0` e deixou de servir: com o campo de nivel
			# uma celula do meio da coluna tem `drop == 0` por construcao (ela encosta
			# exatamente em y+1), mas ainda e agua e ainda precisa dos quatro canais.
			var chan_r: float = water_flags.x
			var chan_g: float = water_flags.y
			var chan_a: float = water_flags.z
			if corner.y != 1:
				chan_r = 0.0
			elif lam:
				# Os tres canais do plano vem do MESMO canto que a altura veio (§3.4): r e
				# quanto do canto e agua (n de 4, e por isso a onda morre na margem em vez
				# de cortar seco), g e a media dos quartos e a a media da correnteza. Um
				# canal por celula sobre geometria por canto desenharia mosaico -- e e o
				# §2.3 na outra ponta do mesmo par de numeros.
				var ci: int = (canto0.y + corner.z) * LAMINA_W + (canto0.x + corner.x)
				chan_r = _ws_n[ci] / 4.0
				chan_g = minf(_ws_q[ci], 16.0) / 16.0
				chan_a = _ws_f[ci]
			cols.append(Color(
				chan_r,
				chan_g,
				0.0 if f == 4 or f == 5 else 1.0,
				chan_a))
		else:
			# O alfa do grupo opaco era o canal escrito e lido por ninguem (o espelho do
			# furo #43, do outro lado da mesa): o `StandardMaterial3D` multiplica o RGB no
			# albedo e nao tem transparencia ligada, entao o que ele carregava nao chegava
			# a lugar nenhum. Com o material em shader (§3.10c) o canal passou a ter
			# comprador: a exposicao de cielo da coluna, que o `molhado × COLOR.a` do
			# fragment usa para escurecer o beiral e deixar o leito da ravina intocado.
			# `topo < 0` e o "sem coluna" do vidro, que nao tem comprador de molhamento
			# nesta fase (§3.10f) e continua com o alfa 1,0 de sempre.
			var a := 1.0
			if topo >= 0:
				a = clampf(1.0 - float(topo - int(py)) / float(EXPOSURE_FALL), 0.0, 1.0)
			cols.append(Color(bright, bright, bright, a))
	# CW visto de fora = face frontal no Godot (Vulkan inverte o Y no framebuffer):
	# com (0,1,2)/(0,2,3) o rasterizador descartava todo topo e os blocos
	# apareciam transparentes.
	idx.append(base)
	idx.append(base + 2)
	idx.append(base + 1)
	idx.append(base)
	idx.append(base + 3)
	idx.append(base + 2)


static func _hash3(x: int, y: int, z: int) -> int:
	return absi((x * 73856093) ^ (y * 19349663) ^ (z * 83492791))


## Cubo de bloco fora do mundo: as MESMAS tabelas de face, tile e tint da
## malharia, entao o item na mao e o bloco que esta na parede, so que menor e
## centrado na propria origem. 24 vertices, um par de triangulos CW por face.
static func block_cube_mesh(b: int, size: float) -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	for f in 6:
		var tile: int = BlockDefs.tile_for(b, FACE_TILE[f])
		var n: Vector3i = FACE_NORMALS[f]
		var corners: Array = FACE_CORNERS[f]
		var face_uvs: Array = FACE_UVS[f]
		var tu: float = float(tile % VoxelAtlas.GRID) / VoxelAtlas.GRID
		var tv: float = float(int(tile / VoxelAtlas.GRID)) / VoxelAtlas.GRID
		var span: float = 1.0 / VoxelAtlas.GRID
		var inset: float = 0.35 / float(VoxelAtlas.GRID * VoxelAtlas.TILE)
		var base: int = verts.size()
		for k in 4:
			var corner: Vector3i = corners[k]
			verts.append((Vector3(corner) - Vector3(0.5, 0.5, 0.5)) * size)
			norms.append(Vector3(n))
			uvs.append(Vector2(
				tu + inset + face_uvs[k].x * (span - 2.0 * inset),
				tv + inset + face_uvs[k].y * (span - 2.0 * inset)))
			var bright: float = clampf(float(FACE_TINT[f]), 0.05, 1.2)
			cols.append(Color(bright, bright, bright, 1.0))
		idx.append(base)
		idx.append(base + 2)
		idx.append(base + 1)
		idx.append(base)
		idx.append(base + 3)
		idx.append(base + 2)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m
