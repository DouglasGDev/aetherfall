class_name WaterSim
## Escoamento de água por célula (dossie 26 §3.5, braço A): uma fila de **células a tentar**, com
## relógio interno, e três regras. Nenhum campo de nível, nenhum `PackedByteArray` de 1 048 576
## células, nenhum estado fora do grid — o volume mora no mundo e a fila só guarda onde ainda há
## o que decidir.
##
## A promessa não é "fluidos": é **a água entra onde deve e o nível assenta no nível da fonte**.
## As três regras do §3.5, cada uma com contador próprio no `stats()` para a suíte ler:
##
## 1. **cai** — célula de água com `AIR` logo abaixo ⇒ desce uma célula (`_falls`);
## 2. **esparrama** — sem `AIR` abaixo, mas com a própria célula sendo o topo da lâmina, vizinho
##    lateral `AIR` **e** lâmina maior que `WATER_MIN_DEPTH` ⇒ cede uma célula ao vizinho, no
##    próprio nível — nunca acima (`_spreads`);
## 3. **drena** — não é mecanismo nenhum: `WorldGen.river_water_top` (§3.3) é monotônica de
##    montante a foz, então a regra 2 aplicada a duas colunas de canal com topos diferentes é a
##    descida do rio. Nenhuma pilha de blocos é criada para a correnteza existir.
##
## A garantia é a mesma da fila da perna 17, em contagem de leitura e não de CPU: posição que
## ninguém colocou na fila nunca é lida. Ela entra por `block_changed`, o mesmo sinal que a
## `BlockUpdateQueue` ouve — com uma cláusula a mais, e é ela que o braço B do §3.5 queria
## comprar: **a água não volta pelo buraco que acabou de abrir.** Recusar o vizinho cujo chão é
## água (`_refusals`) é o que faz duas colunas vizinhas pararem em vez de trocarem a mesma
## célula para sempre; sem essa linha a fila nunca esvazia e `quiet` — exigido por três checagens
## do gate (§5.1 itens 5, 7 e 8) — seria inalcansável por construção, não por falta de água.
##
## Massa é conservada **por coluna**: cada movência é `set_block(alvo, WATER)` + `set_block(origem,
## AIR)` = duas escritas, e quem cede fica com lâmina menor. Daí o `FLOW_PER_TICK` contar
## escritas, não passos: é a grandeza que a malha paga, e a que a checagem 7 confere.

const FLOW_PER_TICK: int = 24       # teto de ESCRITAS por passo (1 movência = 2 escritas)
const FLOW_QUEUED: int = 2048       # teto de memória da fila
const WATER_MIN_DEPTH: int = 2      # lâmina que uma coluna mantém depois de ceder uma célula
const RECHECK_DELAY: int = 1        # tick; a frente avança uma célula por passo de 20 Hz
## Teto de células *examinadas* por passo. Sem ele o `FLOW_PER_TICK` não limitaria nada: uma fila
## cheia de células que recusam gastaria leitura sem escrever, e leitura é o que o §4 cobra.
## Cada exame custa no máximo 14 leituras de grid, então o pior passo conhecido é
## 16 × 14 = **224** — contra os 20 971 520/s que uma varredura de gravidade custaria (dossie 17).
const MAX_TRIES_PER_TICK: int = 16

const LATERAIS: Array[Vector3i] = [
	Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]

var world: VoxelWorld = null

var _pending: Dictionary = {}       # Vector3i -> passo interno em que testar
## Relógio interno, monotonico de verdade — o mesmo motivo do `BlockUpdateQueue._step`: o quiesce
## do save roda passos À FRENTE do `clock.tick` (dossie 17 §3.7), e agendar pelo tick do mundo
## deixaria grão marcado para o passado, ou seja, preso.
var _step: int = 0
var _events: int = 0
var _reads: int = 0
var _writes: int = 0
var _writes_last: int = 0
var _worst_writes: int = 0
var _falls: int = 0
var _spreads: int = 0
var _refusals: int = 0
var _overflow: int = 0


## Escuta o mundo. Como a fila de gravidade, é anexada DEPOIS da geração: `generate` escreve os
## voxels sem emitir sinal, e o primeiro `block_changed` de uma pilha gerada seria o boot movendo
## o rio (§3.1 do dossie 17, o mesmo argumento).
func setup(p_world: VoxelWorld) -> void:
	world = p_world
	p_world.block_changed.connect(_on_block)


## Estado volatório da sessão: o load restaura um mundo já em repouso, e um grão de água pendente
## do disco seria uma coluna que se move sozinha depois do load. Os contadores ficam cumulativos
## porque são a medida da sessão, não do último load.
func clear() -> void:
	_pending.clear()


## Um passo da fila. Devolve quantas **escritas** o passo custou — a unidade que o gate confere
## contra `FLOW_PER_TICK` e que a malha paga. O `dt` não entra: a cadência é o tick de 20 Hz, e
## escalar a regra pelo tempo de um passo faria a mesma fila decidir diferente num frame longo.
func step(_dt: float) -> int:
	_step += 1
	_writes_last = 0
	if not _pending.is_empty():
		var tries: int = 0
		for p: Vector3i in _due():
			if tries >= MAX_TRIES_PER_TICK or _writes_last + 2 > FLOW_PER_TICK:
				break
			tries += 1
			_pending.erase(p)
			_flow(p)
	_worst_writes = maxi(_worst_writes, _writes_last)
	return _writes_last


## Os números que a suíte e o F3 leem. `queued`, `writes_last_tick`, `writes_total`,
## `flow_per_tick` e `worst_writes` são o contrato do §5.1.1; `reads`, `falls`, `spreads`,
## `refusals` e `overflow` são as testemunhas de que a fila anda por evento e recusa por regra,
## não por varredura nem por acaso.
func stats() -> Dictionary:
	return {
		"queued": _pending.size(), "events": _events, "reads": _reads,
		"writes_total": _writes, "writes_last_tick": _writes_last,
		"worst_writes": _worst_writes, "flow_per_tick": FLOW_PER_TICK,
		"falls": _falls, "spreads": _spreads, "refusals": _refusals,
		"overflow": _overflow, "step": _step,
	}


# ------------------------------------------------------------------ entrada

## A regra do pedido, literal: uma célula que vira ar muda a conta de cinco vizinhas — a de cima,
## que pode cair nela, e as quatro laterais, que podem ceder a ela. Uma célula que vira água muda
## a conta dela própria. Bloco sólido não abre caminho nenhum para líquido, então não enqueue nada:
## é assim que o `reads == 0` de um mundo parado continua sendo verdade.
func _on_block(pos: Vector3i, _prev: int, now: int) -> void:
	_events += 1
	if now == BlockDefs.Block.WATER:
		_try(pos)
		return
	if now != BlockDefs.Block.AIR:
		return
	_try(Vector3i(pos.x, pos.y + 1, pos.z))
	for d: Vector3i in LATERAIS:
		_try(pos + d)


func _try(p: Vector3i) -> void:
	if _pending.has(p):
		return
	if world == null:
		return
	_reads += 1
	if world.get_block(p) != BlockDefs.Block.WATER:
		return
	if _pending.size() >= FLOW_QUEUED:
		# Expansão maior que a fila: a frente fica adiada, nunca perdida de vista.
		_overflow += 1
		return
	_pending[p] = _step + RECHECK_DELAY


# ------------------------------------------------------------------ decisão

## Ordem Y decrescente, depois X, depois Z — o `_due()` da perna 17 com a mesma razão: numa
## cascata, quem está em cima decide primeiro, e a ordem de dicionário dependeria da ordem de
## inserção, ou seja, do histórico da sessão.
func _due() -> Array:
	var out: Array = []
	for p: Vector3i in _pending:
		if int(_pending[p]) <= _step:
			out.append(p)
	out.sort_custom(_mais_acima)
	return out


static func _mais_acima(a: Vector3i, b: Vector3i) -> bool:
	if a.y != b.y:
		return a.y > b.y
	if a.x != b.x:
		return a.x < b.x
	return a.z < b.z


func _flow(p: Vector3i) -> void:
	if world == null:
		return
	_reads += 1
	if world.get_block(p) != BlockDefs.Block.WATER:
		return
	var below := Vector3i(p.x, p.y - 1, p.z)
	_reads += 1
	if world.get_block(below) == BlockDefs.Block.AIR:
		_move(p, below)
		_falls += 1
		return
	# Regra 2. O teste do `AIR` em cima é o que define "esta célula é o topo da lâmina": sem ele, a
	# célula do leito de um rio com três células de água em cima cederia a de baixo para a
	# barranca, e o rio perderia corpo exatamente onde o dono quer ver correnteza.
	_reads += 1
	if world.get_block(Vector3i(p.x, p.y + 1, p.z)) != BlockDefs.Block.AIR:
		return
	if _lamina(p) <= WATER_MIN_DEPTH:
		return
	for d: Vector3i in LATERAIS:
		var t := p + d
		_reads += 1
		if world.get_block(t) != BlockDefs.Block.AIR:
			continue
		_reads += 1
		if world.get_block(Vector3i(t.x, t.y - 1, t.z)) == BlockDefs.Block.WATER:
			_refusals += 1
			continue
		_move(p, t)
		_spreads += 1
		return


## Lâmina da coluna a partir de `p`, early-stop em `WATER_MIN_DEPTH + 1`: quem chama só precisa
## saber se há mais de `WATER_MIN_DEPTH` para ceder, e contar até o leito gastaria até 64 leituras
## por exame.
func _lamina(p: Vector3i) -> int:
	var n: int = 0
	var y: int = p.y
	while y >= 0 and n <= WATER_MIN_DEPTH:
		_reads += 1
		if world.get_block(Vector3i(p.x, y, p.z)) != BlockDefs.Block.WATER:
			break
		n += 1
		y -= 1
	return n


## Duas escritas, uma por coluna: o volume muda de lugar, não de mundo. `record = true` é o que põe
## a água no save — o quiesce do item 8 só tem o que conferir se o disco vê o mesmo grid que a
## sessão vê, e a malha do que mudou é a fila da perna 24 pagando (`_touch_chunks_of`).
func _move(from: Vector3i, to: Vector3i) -> void:
	world.set_block(to, BlockDefs.Block.WATER)
	world.set_block(from, BlockDefs.Block.AIR)
	_writes += 2
	_writes_last += 2
