class_name WorldGen
## Geracao deterministica de terreno: (world_seed, gen_version) => mesmo mundo.
## Nota de determinismo: features (arvores, blocos) so escrevem dentro do chunk de origem,
## com inset de 3, para que a ordem de geracao de vizinhos nao altere o resultado.

# 5: o relevo ganha o corte do rio (dossie 26 §3.2). Save v4 e recusa com mensagem
# (main.gd:1136) porque o leito mora em `surface_height`, nao em `edits`: o mundo
# recriado pela semente nao devolve a mesma grade de antes.
const GEN_VERSION: int = 5
const TREE_DENSITY: float = 0.018
const BOULDER_DENSITY: float = 0.004
const FEATURE_INSET: int = 3
const SPAWN_RADIUS_CLEAR: int = 4
const CAVE_THRESHOLD: float = 0.80
# Espessura de cada folha que, intersecada com a outra, forma o tubo. Medido na
# varredura (mundo inteiro, ruido amostrado 1 de 2 colunas): 0,035 dava 2,9% de
# ar e so 2,0% das colunas com corredor >= 4 -- tunel quase inexistente; 0,110
# da 6,0% de ar e 11,0% com corredor >= 4, que e o diametro de uma caverna onde
# se anda, com 1,8% de pocilgas grandes e 0% de pilar flutuante.
const TUNNEL_THRESHOLD: float = 0.110
# Blocos solidos minimos entre o topo da coluna e qualquer vazio. Com 1 (a regra
# antiga parava em y < h-1) 25% das colunas ficavam com crosta de 1-2 blocos e
# 42% com buraco a 2-4 blocos do chao: o terreno virava casca sobre queijo suico
# e o jogador via atraves do proprio chao.
const CARVE_CRUST: int = 5
# Profundidade minima de escavacao, medida do topo da coluna. Crosta de 5 so
# garante o piso imediato; com 5 a escavacao ainda comia 21,5% do volume abaixo
# do chao e 95,8% das colunas tinham buraco embaixo -- o horizonte inteiro
# virava grade, e e isso que a camera mostrava como "bloco transparente".
const CAVE_MIN_DEPTH: int = 12

# ------------------------------------------------------------------ rio (dossie 26)
#
# O rio e projecao, nao estado: as tabelas nascem de (world_seed) uma vez no `setup` e
# `surface_height` devolve o leito cortado na celula de canal. Gravado como `edits`
# depois do `generate()` haveria duas verdades de relevo no mesmo mundo, e quem pergunta
# a altura (o Etter em main.gd:1006, o lobo em wolf.gd:420, o spawn em main.gd:844)
# discordaria de quem pergunta ao bloco — a classe do furo #22.

# Ordem fixa dos quatro vizinhos: e ela que desempata duas colunas de mesma altura, entao
# o traco nao depende da ordem de varredura nem de dicionario de chunks.
const RIVER_NBR: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
# Bacia minima do canal principal e onde a correnteza vale 1 no `COLOR.a`. Os numeros abaixo
# saem da varredura da primeira corrida (mundo 128x128, semente do produto), nao de preferencia:
# documentados na pagina §3.2 com a testemunha impressa pelo runner.
const RIVER_MIN_ACCUM: int = 120
# Bacia minima para a celula entrar no traco do tronco. Abaixo disso e vala de chuva.
const RIVER_HEAD_ACCUM: int = 14
const RIVER_CUT_GAIN: float = 2.0
const RIVER_MAX_CUT: int = 6
# Piso do corte: a lamina de agua do §3.3 tem `corte - 1` blocos, entao corte 1 e vala seca.
# Medido na primeira corrida do tronco com o piso em 1: `celulas_de_canal_sem_agua=7 de 7` --
# o canal existia e nao tinha agua nenhuma. 2 e o minimo que faz o rio ter lamina.
const RIVER_MIN_CUT: int = 2
# Ganho do `COLOR.a` de agua (correnteza 0..1): ->1 no tronco principal, 0 fora do canal.
const RIVER_FLOW_GAIN: float = 1.2
# Piso da correnteza dentro do canal: medido no traco desta semente, **21** das 249 celulas tem
# bacia abaixo de `RIVER_MIN_ACCUM` (a cabeceira) e o log delas vale negativo — somadas as que tem
# bacia entre 120 e 137, onde o log existe mas vale menos de 0,18, sao **23** celulas no piso
# (`.tools/_s26_probe_floor.log`, arquivado em
# `docs/evidence/agua-viva-26/rerome26_probe_floor.log`: `celulas=249 bacia_abaixo_do_min=21
# flow_no_piso=23 flow_no_teto=217`).
# Sem piso o rio nascia com `COLOR.a` 0 -- indistinguivel do lago justamente na checagem 4 do
# gate, que pergunta "rio ou lago?". O rio nao para na cabeceira so porque a bacia ali e pequena.
# Fora do canal o valor continua exatamente 0.
const RIVER_FLOW_MIN: float = 0.18
# Degraus de bacia dos quatro tiles do rio (§3.7): 1x, 4x, 16x `RIVER_MIN_ACCUM`. Escolhidos
# contra a distribuicao real, nao contra gosto — `portador26_eixo.log` da semente do produto,
# 249 celulas de canal, da `x[1,2,4] -> [21,10,8,210]`, `x[1,3,9] -> [21,14,32,182]` e
# `x[1,4,16] -> [21,18,39,171]`. Os dois primeiros empurram 84 % e 73 % das celulas para o
# ultimo tile, o que e um tile com tres decoracoes; o x[1,4,16] e o menos desigual dos tres e
# nenhum dos quatro degraus sai vazio.
# Por que o eixo e a bacia e nao a correnteza: `flow_at` satura em `_accum >= 276` (217 das
# 249 celulas ficam no teto 1,0), entao quatro tiles indexados por `flow` seriam um tile e
# tres decoracao — o histograma esta no §3.7 da pagina, com o log da sonda.
const RIVER_BAND_STEPS: Array[int] = [RIVER_MIN_ACCUM, 4 * RIVER_MIN_ACCUM, 16 * RIVER_MIN_ACCUM]
# Anéis de banco que cada célula do tronco arrasta para os lados. O tronco é uma linha de
# células — 249 na semente do produto — e **uma linha de 1 m num mundo de 128 m não é um rio**:
# medido pela sonda de janela desta perna (`docs/evidence/agua-viva-26/sonda26_e_rio.log`,
# `canal_pouco: 249` de 249)
# que nenhuma célula do traçado tem 45 % de canal na vizinhança 7×7, e o máximo possível numa
# linha reta é 7/49 = 0,14. A largura não é enfeite: é a condição do "parece rio" que o dono
# pediu, e é o que faz a caixa projetada do canal conter água em vez de barranca.
# O anel 2 só entra onde a bacia passa do segundo degrau de tile (`4 × RIVER_MIN_ACCUM`), porque
# cabeçal de rio é vala e foz é largo — a mesma razão que deu os quatro tiles do §3.7.
const RIVER_BANK_RINGS: int = 2
const RIVER_BANK_WIDE_ACCUM: int = 4 * RIVER_MIN_ACCUM
# Raio de influencia de `_spawn_flatten`: dentro dele a altura e constante e "vizinho
# mais baixo" nao existe, entao o traco exclui o disco — o furo #69, decidido antes da
# descida e nao depois.
const SPAWN_DISC: float = 16.0

# Bioma = a regra que `surface_block` ja aplicava, agora nomeada e lida por quem
# precisa dela. Quatro, porque e o que a altura e os dois ruidos distinguem sem
# criar dado novo.
enum Biome { FROZEN = 0, ARID = 1, TEMPERATE = 2, WETLAND = 3 }

# So os testes nomeiam a coluna por extenso; o jogo escolhe pelo id.
const BIOME_NAMES: PackedStringArray = ["frozen", "arid", "temperate", "wetland"]

# vies de imprint por bioma: uma linha por bioma, uma coluna por canal na ordem
# de `AetherField.Channel` (0 trabalho, 1 sangue, 2 medo). O indice composto e o
# que liga as duas tabelas sem importar estado nenhum, e inverter a ordem de um
# dos dois lados troca os canais sem erro nenhum. temperate fica em 1,0 nos tres
# canais, a linha onde nenhuma fonte do jogo muda de numero. Neve segura mais
# medo, areia segura mais trabalho, banhado segura mais sangue. Array aninhado e
# nao de PackedFloat32Array porque construtor packed nao e expressao constante em
# GDScript 4 — o precedente da casa e o HALF_LIFE do campo (aether_field.gd:13).
const IMPRINT_BIAS: Array = [
	[0.85, 1.00, 1.30],    # frozen
	[1.30, 0.90, 0.85],    # arid
	[1.00, 1.00, 1.00],    # temperate
	[0.85, 1.15, 0.90],    # wetland
]


var world_seed: int = 0
var _height := FastNoiseLite.new()
var _mountain := FastNoiseLite.new()
var _moist := FastNoiseLite.new()
var _temp := FastNoiseLite.new()
var _basin := FastNoiseLite.new()
var _cave := FastNoiseLite.new()
var _tunnel := FastNoiseLite.new()
var _tunnel_b := FastNoiseLite.new()

# As tabelas do rio, uma entrada por coluna do mapa (16 384 no mundo de 128x128): cinco
# `PackedInt32Array` = 320 KiB mais o disco (16 KiB), por gerador. O nivel de preenchimento e a
# ordem de coleta do burn-in nao viram estado: vivem dentro de `_burn_in` e morrem la.
# Construidas uma vez no `setup`, lidas por indice em `surface_height`: o caminho quente nao
# refaz ruido nenhum.
var _w: int = 0
var _h: int = 0
var _base := PackedInt32Array()
var _down := PackedInt32Array()
var _accum := PackedInt32Array()
# -1 fora do canal; dentro dele, a altura do leito ja com a monotonicidade do §3.2.
var _thal := PackedInt32Array()
# O topo da lamina, -1 fora do canal. Grandeza propria porque o leito e a superficie tem
# monotonicidades diferentes: o relevo pode subir rio abaixo (soleira de lago) e ai `base - 1`
# subiria junto com ele — agua correndo ladeira acima. E a mesma clausula do §3.5 que a checagem
# 6 do gate cobra no escoamento, valendo ja na geracao.
var _wtop := PackedInt32Array()
# Os indices lineares do tronco, do mais montante ao mais jusante.
var _river := PackedInt32Array()
## Quantas células de `_river` são o **leito** (o traçado antes da largura): `thalweg_columns()`
## lê o prefixo, o resto são os bancos que `_widen_channel` reclamou.
var _thalweg_len: int = 0
# Disco do spawn (`_spawn_flatten` tem influencia ate d = 16): excluido do traco.
var _disc := PackedByteArray()


func setup(p_seed: int) -> void:
	world_seed = p_seed
	_noise(_height, p_seed + 1, 0.0075, FastNoiseLite.FRACTAL_FBM, 5)
	_noise(_mountain, p_seed + 2, 0.0035, FastNoiseLite.FRACTAL_FBM, 3)
	_noise(_moist, p_seed + 3, 0.0045, FastNoiseLite.FRACTAL_NONE, 1)
	_noise(_temp, p_seed + 4, 0.0030, FastNoiseLite.FRACTAL_NONE, 1)
	_noise(_basin, p_seed + 8, 0.0055, FastNoiseLite.FRACTAL_NONE, 1)
	_cave.seed = p_seed + 5
	_cave.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_cave.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	_cave.fractal_octaves = 3
	_cave.frequency = 0.045
	_tunnel.seed = p_seed + 6
	_tunnel.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_tunnel.fractal_type = FastNoiseLite.FRACTAL_NONE
	_tunnel.frequency = 0.021
	_tunnel_b.seed = p_seed + 7
	_tunnel_b.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_tunnel_b.fractal_type = FastNoiseLite.FRACTAL_NONE
	_tunnel_b.frequency = 0.021
	_build_river()


static func _noise(n: FastNoiseLite, s: int, freq: float, fractal: int, oct: int) -> void:
	n.seed = s
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX
	n.fractal_type = fractal
	n.fractal_octaves = oct
	n.frequency = freq


## Altura da coluna: o relevo natural, menos o corte do leito onde o tronco passa.
## Fora do canal e exatamente a linha de antes, e e isso que a checagem de indiferenca
## do dossie 26 §1 cobra coluna por coluna.
func surface_height(x: int, z: int) -> int:
	var i: int = _index(x, z)
	if i < 0:
		return _relief_height(x, z)
	var t: int = _thal[i]
	return _base[i] if t < 0 else t


## O relevo antes do corte: os tres termos de ruido e o recorte de spawn, na ordem de
## sempre. E a grandeza que o burn-in acumula -- o rio desce do que o mundo e, nao do que o
## rio ja escavou, que e como um traco calculado em duas etapas viraria cascata.
func _relief_height(x: int, z: int) -> int:
	var n1: float = (_height.get_noise_2d(float(x), float(z)) + 1.0) * 0.5
	var m: float = (_mountain.get_noise_2d(float(x), float(z)) + 1.0) * 0.5
	var mask: float = clampf((m - 0.42) / 0.58, 0.0, 1.0)
	mask = mask * mask * (3.0 - 2.0 * mask)
	# Cubas largas. Sem este termo o fundo do vale ficava sempre acima do mar:
	# medido no gen v3, altura minima 30 contra SEA_LEVEL 26, agua = 0 no mundo
	# inteiro, e nem lago nem praia de areia existiam apesar do codigo deles.
	# O canal tem amplitude medida de -0,91..0,91, entao so a cauda negativa vira
	# cuba: ate 22 blocos de fundo, o bastante para alagar a baixada de verdade.
	var bs: float = _basin.get_noise_2d(float(x), float(z))
	var cuba: float = clampf((-bs - 0.18) / 0.60, 0.0, 1.0)
	var h: float = 27.0 + n1 * 10.0 + mask * 23.0 - cuba * 22.0
	h = _spawn_flatten(x, z, h)
	return int(h)


## Plataforma ao redor do centro do mundo: spawn garantido e sem buraco.
func _spawn_flatten(x: int, z: int, h: float) -> float:
	var cx: float = float(VoxelConfig.world_size_x()) * 0.5
	var cz: float = float(VoxelConfig.world_size_z()) * 0.5
	var d: float = Vector2(float(x) - cx, float(z) - cz).length()
	if d > 16.0:
		return h
	var base: float = 30.0 + _height.get_noise_2d(cx, cz) * 3.0
	var w: float = clampf((d - 6.0) / 10.0, 0.0, 1.0)
	return lerpf(base, h, w * w * (3.0 - 2.0 * w))


# ------------------------------------------------------------------ o rio (dossie 26 §3.2)

func _index(x: int, z: int) -> int:
	if _base.is_empty() or x < 0 or z < 0 or x >= _w or z >= _h:
		return -1
	return z * _w + x


## As tabelas do rio: relevo natural -> `down` (burn-in) -> `accum` (ordem de coleta ao
## reves) -> o tronco escolhido -> o leito monotono. Uma varredura de 16 384 colunas por
## `setup`; depois disso `surface_height` nao pergunta ruido nenhum.
func _build_river() -> void:
	_w = VoxelConfig.world_size_x()
	_h = VoxelConfig.world_size_z()
	var n: int = _w * _h
	_base.resize(n)
	_down.resize(n)
	_accum.resize(n)
	_thal.resize(n)
	_thal.fill(-1)
	_wtop.resize(n)
	_wtop.fill(-1)
	_disc.resize(n)
	_river.resize(0)
	_thalweg_len = 0
	var cx: float = float(_w) * 0.5
	var cz: float = float(_h) * 0.5
	for z in _h:
		for x in _w:
			var i: int = z * _w + x
			_base[i] = _relief_height(x, z)
			var d: float = Vector2(float(x) - cx, float(z) - cz).length()
			_disc[i] = 1 if d <= SPAWN_DISC else 0
	var order: PackedInt32Array = _burn_in(n)
	_accumulate(order)
	_carve_trunk(n)


## A rota da agua, por preenchimento de soleira (*burn-in* / priority-flood), e nao pelo
## vizinho de menor `base` celula a celula. Medido na primeira corrida do traco: o ruido faz
## micro-fosso em cada vala, `_down` virava -1 no fundo de cada uma, e a maior bacia que a
## varredura achou foi de 20 colunas contra os `RIVER_MIN_ACCUM` de 120 -- `celulas=7` e
## `flow_max=0,000`, um rio sem agua e sem correnteza nenhuma. Aqui a agua sobe ate transpor a
## soleira mais baixa, entao a bacia depende do caminho minimo-maximo e nao de uma descida
## estritamente decrescente: e o que faz o §3.2 valer sem fosso artificial.
##
## A fila e de baldes por nivel (0..`CHUNK_SIZE_Y`), linear no numero de colunas: o relevo desta
## geracao vale no maximo 27+10+23 = 60, entao nenhum indice estoura. Cada celula e reivindicada
## uma vez, pelo vizinho alcancado de nivel mais baixo, e o empate fica com a ordem de coleta --
## nunca com `Dictionary`, dicionario de chunks nem ordem de varredura de chamador. Devolve a
## ordem de coleta, que e ordem topologica de `_down`: o pai sai antes do filho.
func _burn_in(n: int) -> PackedInt32Array:
	var top: int = VoxelConfig.CHUNK_SIZE_Y
	var buckets: Array = []
	buckets.resize(top + 1)
	for b in top + 1:
		buckets[b] = []
	_down.fill(-1)
	var level := PackedInt32Array()
	level.resize(n)
	level.fill(-1)
	var order := PackedInt32Array()
	for i in n:
		if _base[i] <= VoxelConfig.SEA_LEVEL:
			level[i] = _base[i]
			buckets[level[i]].append(i)
	for lv in top + 1:
		# Balde como Array comum de proposito: `PackedInt32Array` dentro de elemento de `Array`
		# e copiado na leitura, e o `append` do filho cairia no vazio.
		var q: Array = buckets[lv]
		var k: int = 0
		while k < q.size():
			var i: int = q[k]
			k += 1
			order.append(i)
			var x: int = i % _w
			var z: int = i / _w
			for d: Vector2i in RIVER_NBR:
				var px: int = x + d.x
				var pz: int = z + d.y
				if px < 0 or pz < 0 or px >= _w or pz >= _h:
					continue
				var j: int = pz * _w + px
				if level[j] >= 0:
					continue
				var nl: int = maxi(_base[j], lv)
				if nl > top:
					continue
				level[j] = nl
				_down[j] = i
				buckets[nl].append(j)
	return order


## Quantas colunas drenam por cada celula: o tamanho da subarvore dela em `_down`. Andando a
## ordem de coleta ao reves o filho sempre chega antes do pai, entao o numero esta fechado
## quando a celula e lida -- a mesma classe de ordem do `_due()` da perna 17. Celula que
## nenhuma soleira alcancou fica em 1 (ela mesma) e sem pai: nunca e elegivel.
func _accumulate(order: PackedInt32Array) -> void:
	var n: int = _base.size()
	for i in n:
		_accum[i] = 1
	for k in range(order.size() - 1, -1, -1):
		var cell: int = order[k]
		var d: int = _down[cell]
		if d >= 0:
			_accum[d] += _accum[cell]


## Celula que pode entrar no tronco: bacia acima da cabeca d'agua, terreno hoje seco
## (`base > SEA_LEVEL` — abaixo disso a coluna ja e lago, e o §3.3 nao pede corte ali) e
## fora do disco de spawn (#69).
func _eligible(i: int) -> bool:
	return _accum[i] >= RIVER_HEAD_ACCUM and _base[i] > VoxelConfig.SEA_LEVEL \
		and _disc[i] == 0


## O corte do §3.2: log da bacia acima do minimo, com teto e piso. Abaixo de `RIVER_MIN_ACCUM`
## o log e negativo e o piso segura a vala de dois blocos -- o minimo com lamina de agua, que e
## o que faz o rio ter cabeca em vez de comecar como canon.
func _cut_of(i: int) -> int:
	var f: float = log(float(_accum[i]) / float(RIVER_MIN_ACCUM)) * RIVER_CUT_GAIN
	return clampi(1 + int(floor(f)), RIVER_MIN_CUT, RIVER_MAX_CUT)


## O tronco que desagua em `m`: anda montante acima pelo filho de maior bacia (filho e a
## celula cujo `down` e a atual), desempate pela ordem fixa de `RIVER_NBR`. Subindo, a bacia e
## sempre estritamente menor -- a subarvore do filho cabe na do pai e o pai conta mais um --
## entao o caminho e finito e sem laco, e e por isso que a checagem 1 do gate pode exigir
## `alcancadas == celulas` **do leito** (`thalweg_columns()`), que e uma linha; do canal inteiro,
## que e uma faixa depois do `_widen_channel`, ela exige que cada celula chegue ao mar pelo
## canal. As duas grandezas tem nomes diferentes justamente para a assercao nao afrouxar sozinha.
func _upstream_trunk(m: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var cur: int = m
	out.append(cur)
	while true:
		var nxt: int = -1
		var x: int = cur % _w
		var z: int = cur / _w
		for d: Vector2i in RIVER_NBR:
			var px: int = x + d.x
			var pz: int = z + d.y
			if px < 0 or pz < 0 or px >= _w or pz >= _h:
				continue
			var j: int = pz * _w + px
			if _down[j] != cur or not _eligible(j):
				continue
			if nxt < 0 or _accum[j] > _accum[nxt]:
				nxt = j
		if nxt < 0:
			break
		out.append(nxt)
		cur = nxt
	out.reverse()
	return out


## Boca candidata e toda celula elegivel cujo jusante nao e. Ganha o tronco mais longo entre os
## que cumprem as duas clausulas do §3.2 lidas na boca: o leito encosta no nivel do mar (`<=
## SEA_LEVEL`) e a superficie da agua se junta ao mar com no maximo uma queda de dois blocos --
## sem isso o rio desaguaria num talude e a cena seria uma cachoeira de sete metros na foz.
## Empate fica com o primeiro da varredura (linha a linha), que e a mesma ordem fixa que decide
## tudo aqui. As duas passadas de `mini` sao a monotonicidade: onde o leito ou a lamina subiria
## rio abaixo, o corte cresce ate nao subir.
func _carve_trunk(n: int) -> void:
	var best := PackedInt32Array()
	var best_beds := PackedInt32Array()
	var best_tops := PackedInt32Array()
	for m in n:
		if not _eligible(m):
			continue
		if _down[m] >= 0 and _eligible(_down[m]):
			continue
		var t := _upstream_trunk(m)
		var beds := PackedInt32Array()
		beds.resize(t.size())
		var tops := PackedInt32Array()
		tops.resize(t.size())
		var prev: int = 1 << 30
		var top: int = 1 << 30
		for k in t.size():
			prev = mini(_base[t[k]] - _cut_of(t[k]), prev)
			beds[k] = prev
			top = mini(_base[t[k]] - 1, top)
			tops[k] = top
		if prev > VoxelConfig.SEA_LEVEL or top > VoxelConfig.SEA_LEVEL + 2 \
				or t.size() <= best.size():
			continue
		best = t
		best_beds = beds
		best_tops = tops
	if best.is_empty():
		return
	_river = best
	_thalweg_len = best.size()
	for k in best.size():
		_thal[best[k]] = best_beds[k]
		_wtop[best[k]] = maxi(best_tops[k], VoxelConfig.SEA_LEVEL)
	_widen_channel(best)


## O canal ganha largura: cada célula do tronco arrasta de um a dois anéis de banco para os
## lados, com leito **uma célula mais alto por anel** e o **mesmo espelho** do tronco. Isso é o
## que faz a água ter frente em vez de fio, e o `_wtop` igual dos dois lados é o que faz não
## haver cachoeira na borda do canal.
##
## Quem entra é decidido por altura, não por raio: o banco tem de estar a no máximo um bloco
## acima do espelho (`_base <= espelho + 1`) — terreno alto é encosta, e encosta alagada é
## transbordamento, que é a cláusula que a página §3.3 escreve como o que **não** fazer — e o
## leito novo tem de ficar pelo menos um bloco abaixo do chão natural (`cama + anel <= base - 1`),
## porque corte nunca eleva terreno. Um canal de corte fundo perto da foz tem os dois lados
## encaixados no talude e **não** alarga: largo onde o vale é largo.
##
## `_down` e `_accum` do banco passam a ser os do tronco que o reclamou. Isso é decisão, não
## vazamento: `_accumulate` já fechou e ninguém mais percorre a árvore de `_down` — `flow_at` e
## `river_band` leem `_accum` para pôr cor e tile, e as duas precisam responder "rio" na largura
## inteira, não só no fio d'água. A testemunha numérica é a checagem 1 do gate, que agora caminha
## o canal inteiro e exige que cada célula dele chegue ao mar pelo canal.
func _widen_channel(tronco: PackedInt32Array) -> void:
	var no_canal := PackedInt32Array()
	no_canal.resize(_base.size())
	for t in tronco:
		no_canal[t] = 1
	for k in tronco.size():
		var t: int = tronco[k]
		var cama: int = _thal[t]
		var espelho: int = _wtop[t]
		if espelho - cama < 2:
			continue
		var frente: Array[int] = [t]
		var ate := 1 if _accum[t] < RIVER_BANK_WIDE_ACCUM else RIVER_BANK_RINGS
		for r in range(1, ate + 1):
			var proxima: Array[int] = []
			for c in frente:
				for d: Vector2i in RIVER_NBR:
					var px: int = (c % _w) + d.x
					var pz: int = (c / _w) + d.y
					if px < 0 or pz < 0 or px >= _w or pz >= _h:
						continue
					var j: int = pz * _w + px
					if no_canal[j] > 0 or _disc[j] == 1 or _base[j] <= VoxelConfig.SEA_LEVEL:
						continue
					if cama + r > _base[j] - 1 or _base[j] > espelho + 1 or espelho - (cama + r) < 1:
						continue
					no_canal[j] = r + 1
					_thal[j] = cama + r
					_wtop[j] = espelho
					_down[j] = c
					_accum[j] = _accum[t]
					_river.append(j)
					proxima.append(j)
			frente = proxima
			if frente.is_empty():
				break


## As células do **leito**, na ordem do caminho da nascente à boca — o traçado antes da largura.
## Existe porque a asserção "o canal é um caminho, não uma nuvem" é sobre o leito: depois do
## `_widen_channel` o conjunto de `river_columns()` é uma faixa, e uma checagem que não sabe
## nomear o fio d'água não pode mais exigir que ele seja contínuo. Leitura pura de `_river`.
func thalweg_columns() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for i in _thalweg_len:
		out.append(Vector2i(_river[i] % _w, _river[i] / _w))
	return out


## As celulas do canal, da nascente ate a boca: o leito (prefixo de `_river`) mais os bancos que
## `_widen_channel` reclamou. Vazio quando a semente nao deu descida que chegasse ao mar — ou
## quando ninguem chamou `setup`. A ordem e fixa, entao `slice(0, _thalweg_len)` e o caminho e o
## resto e a largura, e nada aqui depende de `Dictionary`.
func river_columns() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for i in _river:
		out.append(Vector2i(i % _w, i / _w))
	return out


func is_river(x: int, z: int) -> bool:
	var i: int = _index(x, z)
	return i >= 0 and _thal[i] >= 0


## Altura do leito escavado. -1 fora do canal: fora dele nao ha corte nenhum, e a checagem
## 2 do gate compara pares de celula de canal, nunca um chao inventado.
func thalweg_at(x: int, z: int) -> int:
	var i: int = _index(x, z)
	return -1 if i < 0 else _thal[i]


## Para onde a agua da celula corre. `(-1,-1)` fora do canal e na celula sem vizinho mais
## baixo. O tronco e um caminho de `down`, entao a correnteza que o gate caminha e a mesma
## que o escoamento vai seguir (§3.5 regra 3).
func downstream_of(x: int, z: int) -> Vector2i:
	var i: int = _index(x, z)
	if i < 0 or _thal[i] < 0:
		return Vector2i(-1, -1)
	var d: int = _down[i]
	if d < 0:
		return Vector2i(-1, -1)
	return Vector2i(d % _w, d / _w)


## Correnteza 0..1 da celula: o portador que o §3.4 poe no `COLOR.a` da agua -- 0 fora do canal
## (lago, barranca, montanha) e `RIVER_FLOW_MIN`..1 dentro dele, crescente com a bacia. Leitura
## das tabelas, nenhum estado novo gravado no mundo.
func flow_at(x: int, z: int) -> float:
	var i: int = _index(x, z)
	if i < 0 or _thal[i] < 0:
		return 0.0
	var f: float = log(float(_accum[i]) / float(RIVER_MIN_ACCUM)) * RIVER_FLOW_GAIN
	return clampf(f, RIVER_FLOW_MIN, 1.0)


## Degrau de bacia da celula: o indice dos quatro tiles do rio (§3.7). -1 fora do canal — o
## mesmo predicado de `flow_at`, porque "sem tile" tem de ser a mesma resposta de "sem
## correnteza" e a malharia nao precisa conhecer `_accum` nem a tabela. Leitura pura.
func river_band(x: int, z: int) -> int:
	var i: int = _index(x, z)
	if i < 0 or _thal[i] < 0:
		return -1
	var b: int = 0
	for s: int in RIVER_BAND_STEPS:
		if _accum[i] >= s:
			b += 1
	return b


## O topo da lamina do rio (§3.3): a superficie monotona que `_carve_trunk` fechou, nunca abaixo
## do mar — na juncao os dois se encontram e a foz vira estuario do jeito que o `SEA_LEVEL` ja
## fazia. Fora do canal devolve o nivel de sempre, a linha que nao muda.
func river_water_top(x: int, z: int) -> int:
	var i: int = _index(x, z)
	if i < 0 or _wtop[i] < 0:
		return VoxelConfig.SEA_LEVEL
	return _wtop[i]


## Bioma da coluna: funcao pura dos mesmos dois ruidos e da mesma altura que o bloco
## de topo sempre consultou, e na mesma ordem (agua primeiro, altitude, depois frio e
## seca). Projecao lida — nada aqui e gravado no mundo, entao o save nao migra.
## O que muda frente as comparacoes soltas de antes e que os ruidos so sao amostrados
## quando a cadeia chega neles: praia e altitude nem olhavam umidade e temperatura,
## e as duas eram sorteadas em toda coluna.
func biome_of(x: int, z: int, h: int) -> int:
	if h <= VoxelConfig.SEA_LEVEL + 1:
		return Biome.WETLAND
	if h >= 52:
		return Biome.FROZEN
	if _temp.get_noise_2d(float(x), float(z)) < -0.35:
		return Biome.FROZEN
	if _moist.get_noise_2d(float(x), float(z)) < -0.30:
		return Biome.ARID
	return Biome.TEMPERATE


## Bioma da coluna pela altura GERADA do relevo, nao pela superficie atual do mundo:
## cavar ou encher nao troca o clima da coluna (que e regra de geracao, nao pauta de
## edicao) e o chamador nao paga a varredura de ate 64 voxels que
## `VoxelWorld.surface_height` faz.
func biome_at(x: int, z: int) -> int:
	return biome_of(x, z, surface_height(x, z))


## vies do imprint da coluna, por canal: leitura pura da tabela acima, custo de
## duas amostras de ruido no maximo, as mesmas que `biome_of` ja faz. Quem
## multiplica e o chamador do lado do evento: o campo nao pode conhecer voxel
## nenhum, e essa fronteira e o que mantem `diffuse_and_decay` barata (dossie
## 09). Quatro linhas e tres colunas e o que a suíte pino confere antes de
## qualquer chamador: sem casa, o indice estoura na consola, porque um 1,0
## devolvido em silencio disfarcaria de "nenhum vies" um erro de ligacao.
func imprint_bias(x: int, z: int, h: int, ch: int) -> float:
	var row: Array = IMPRINT_BIAS[biome_of(x, z, h)]
	return float(row[ch])


## O bloco de topo agora DECIDE a partir do bioma em vez de repetir as comparacoes: a
## regra fica uma vez so, e o que sobra aqui e detalhe de bloco (a rocha nua acima de
## 57), nao de clima. Nenhum byte de bloco muda — e o que a checagem
## `bioma_nao_altera_terreno` confere coluna por coluna.
func surface_block(x: int, z: int, h: int) -> int:
	var biome: int = biome_of(x, z, h)
	if biome == Biome.WETLAND or biome == Biome.ARID:
		return BlockDefs.Block.SAND
	if biome == Biome.FROZEN:
		return BlockDefs.Block.SNOW if h < 57 else BlockDefs.Block.STONE
	return BlockDefs.Block.GRASS


func generate_chunk(c: VoxelChunk) -> void:
	var ox: int = c.coord.x * VoxelChunk.SIZE_X
	var oz: int = c.coord.y * VoxelChunk.SIZE_Z
	for z in VoxelChunk.SIZE_Z:
		var gz: int = oz + z
		for x in VoxelChunk.SIZE_X:
			var gx: int = ox + x
			var h: int = surface_height(gx, gz)
			var top: int = surface_block(gx, gz, h)
			var sub: int = BlockDefs.Block.SAND if top == BlockDefs.Block.SAND else BlockDefs.Block.DIRT
			for y in h + 1:
				var b: int
				if y == h:
					b = top
				elif y > h - 4:
					b = sub
				else:
					b = BlockDefs.Block.STONE
				if y > 1 and y <= h - CARVE_CRUST and not _near_spawn(gx, gz) and _carved(gx, y, gz, h):
					b = BlockDefs.Block.AIR
				c.set_block(x, y, z, b)
			for y in range(h + 1, river_water_top(gx, gz) + 1):
				c.set_block(x, y, z, BlockDefs.Block.WATER)
	c.dirty = true


func _near_spawn(x: int, z: int) -> bool:
	var cx: int = VoxelConfig.world_size_x() / 2
	var cz: int = VoxelConfig.world_size_z() / 2
	return absi(x - cx) <= 10 and absi(z - cz) <= 10


func _carved(x: int, y: int, z: int, h: int) -> bool:
	if y > h - CAVE_MIN_DEPTH:
		return false
	# Tuneis vermes: a intersecao de duas folhas finas de ruido independente e uma
	# curva com secao de poucos blocos. Uma folha so (absf(n) < t) e uma superficie
	# 2D: ela atravessa o mundo inteiro e o fatia em lajes soltas.
	var a: float = _tunnel.get_noise_3d(float(x), float(y) * 1.5, float(z))
	if absf(a) < TUNNEL_THRESHOLD:
		var b: float = _tunnel_b.get_noise_3d(float(x), float(y) * 1.5, float(z))
		if absf(b) < TUNNEL_THRESHOLD:
			return true
	return _cave.get_noise_3d(float(x), float(y), float(z)) > CAVE_THRESHOLD


func decorate_chunk(c: VoxelChunk) -> void:
	var ox: int = c.coord.x * VoxelChunk.SIZE_X
	var oz: int = c.coord.y * VoxelChunk.SIZE_Z
	for z in range(FEATURE_INSET, VoxelChunk.SIZE_Z - FEATURE_INSET):
		var gz: int = oz + z
		for x in range(FEATURE_INSET, VoxelChunk.SIZE_X - FEATURE_INSET):
			var gx: int = ox + x
			if _near_spawn(gx, gz):
				continue
			var rng := RandomNumberGenerator.new()
			rng.seed = _mix(gx, gz)
			var r: float = rng.randf()
			var h: int = _column_top(c, x, z)
			if h <= 0:
				continue
			var surface: int = c.get_block(x, h, z)
			if surface == BlockDefs.Block.GRASS and r < TREE_DENSITY:
				_plant_tree(c, x, h, z, rng)
			elif r > 1.0 - BOULDER_DENSITY and h > VoxelConfig.SEA_LEVEL + 2:
				_place_boulder(c, x, h, z, rng)
	c.dirty = true


func _column_top(c: VoxelChunk, x: int, z: int) -> int:
	var y: int = VoxelChunk.SIZE_Y - 1
	while y > 0:
		var b: int = c.get_block(x, y, z)
		if b != BlockDefs.Block.AIR and b != BlockDefs.Block.WATER:
			return y
		y -= 1
	return 0


func _mix(x: int, z: int) -> int:
	var h: int = world_seed
	h = _hash_mix(h, x)
	h = _hash_mix(h, z)
	return h


static func _hash_mix(acc: int, v: int) -> int:
	var m: int = acc * 1103515245 + v * 12345 + 0x5DEECE66
	m = m ^ (m >> 27)
	m = m * 0x2545F491
	return m ^ (m >> 31)


func _plant_tree(c: VoxelChunk, x: int, h: int, z: int, rng: RandomNumberGenerator) -> void:
	var trunk: int = rng.randi_range(4, 6)
	var top: int = mini(h + trunk, VoxelChunk.SIZE_Y - 6)
	for t in range(1, trunk + 1):
		var y: int = h + t
		if y >= VoxelChunk.SIZE_Y:
			break
		if c.get_block(x, y, z) == BlockDefs.Block.AIR:
			c.set_block(x, y, z, BlockDefs.Block.WOOD)
	var r: int = 2
	for dy in range(-1, 3):
		var yy: int = top + dy
		if yy >= VoxelChunk.SIZE_Y:
			continue
		var rr: int = r - absi(dy - 1)
		if rr < 1:
			rr = 1
		for dz in range(-rr, rr + 1):
			for dx in range(-rr, rr + 1):
				if dx * dx + dz * dz > rr * rr + 1:
					continue
				var nx: int = x + dx
				var nz: int = z + dz
				if nx < 0 or nz < 0 or nx >= VoxelChunk.SIZE_X or nz >= VoxelChunk.SIZE_Z:
					continue
				if c.get_block(nx, yy, nz) == BlockDefs.Block.AIR:
					c.set_block(nx, yy, nz, BlockDefs.Block.LEAVES)


func _place_boulder(c: VoxelChunk, x: int, h: int, z: int, rng: RandomNumberGenerator) -> void:
	var size: int = rng.randi_range(1, 2)
	for dy in size:
		for dz in range(-size + 1, size):
			for dx in range(-size + 1, size):
				var nx: int = x + dx
				var nz: int = z + dz
				var ny: int = h + 1 + dy
				if nx < 0 or nz < 0 or nx >= VoxelChunk.SIZE_X or nz >= VoxelChunk.SIZE_Z:
					continue
				if ny >= VoxelChunk.SIZE_Y:
					continue
				if c.get_block(nx, ny, nz) == BlockDefs.Block.AIR:
					c.set_block(nx, ny, nz, BlockDefs.Block.STONE)
