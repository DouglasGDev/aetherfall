class_name Vegetation
extends RefCounted

## Vegetação viva por **coluna de mundo**: nasce, cresce, se espalha e morre, e não escreve bloco
## nenhum. A peça é de mundo (`RefCounted`, como `WaterSim`) e o que ela produz é *estado lido por um
## desenhador* — o `VegetationFx` — nunca grade. Isso é decisão, não detalhe: o `PLANT` voxel, com id,
## tile, dureza, drop e as duas tabelas de família do áudio, é a metade do dossiê 18 e mora em
## `block_defs.gd`, que é de outro escritor nesta fila. Aqui mora a outra metade, a que faz o vale
## parecer vivo antes de qualquer um colher nada, e ela custa **zero** em versão: `GEN_VERSION`
## (world_gen.gd:26) não se move, `world.edits` não ganha uma linha, e um save velho abre igual.
##
## Por que o estado é por coluna e não por planta-nó: dezesseis mil colunas existem no mapa
## (`VoxelConfig.world_size_x() · world_size_z()`) e um nó por planta seria exatamente o que a régua de
## malha desta casa não perdoa — o teto de 8 000 µs do `MESH_FRAME_BUDGET_US` (voxel_world.gd:55) já é
## gasto por 64 chunks. Um `PackedInt32Array` por campo, com índice `x + z · w`, é a mesma forma que o
## banco de aeração do escoamento escolheu (`_aer` em water_sim.gd:223) por motivo igual: **um array
## plano por coluna não aloca nada por planta e é o que o desenhador varre sem dicionário**.
##
## Por que o sorteio é com `RandomNumberGenerator` **semeado pela `world_seed`** e não com `randi()`: o
## modelo do Minecraft é um tick aleatório por bloco, e um `randi()` solto faria o censo da checagem
## depender da parede do relógio — o mandato 3 desta casa só publica número que se reproduz. Com a
## semente do mundo e a ordem de leitura fixa, duas sessões do mesmo seed dão o mesmo campo, e a
## checagem `campo_reprodutivel_pela_semente` existe justamente para isso não virar afirmação de fé.
##
## O que esta peça **não** é: crescimento por varredura do mapa. A cadência é sorteio com teto nomeado
## (`AMOSTRAS_POR_PASSO`) mais uma fila de distúrbio alimentada pelo `block_changed` — quem cava, quem
## coloca, quem derruba bloco (pernas 12, 16, 17) candidata a coluna no passo seguinte. O que nunca foi
## sorteado nem perturbado não é lido, que é a mesma promessa que o escoamento faz na fila dele.

# ------------------------------------------------------------------ espécies (id = índice das tabelas)

const V_NADA: int = 0
const V_CAPIM: int = 1
const V_SAMAMBAIA: int = 2
const V_JUNCO: int = 3
const V_MUSSO: int = 4
const SP_COUNT: int = 5
const SP_NOMES: PackedStringArray = ["", "capim", "samambaia", "junco", "musso"]

## Estágios: 0 = broto, 1 = jovem, 2 = adulta. Três e não mais porque cada estágio é uma escala
## diferente no `MultiMesh` e o dono visual precisa de um número pequeno para a checagem de lote
## fechar a conta (`instancias == vivas`).
const ESTAGIOS: int = 3

# ------------------------------------------------------------------ orçamento (a unidade é o passo de 20 Hz)

## Colunas sorteadas por passo. 96 × 20 Hz = 1 920 amostras por segundo sobre 16 384 colunas: cada
## coluna é olhada, em média, a cada 8,5 s de simulação, que é a cadência "de mundo" que o dossiê 18
## pede para o crescimento (`GROW_PERIOD` ≈ alguns segundos) sem varredura nenhuma.
const AMOSTRAS_POR_PASSO: int = 96

## Mudanças de estado permitidas por passo (nascimento, estágio, morte). Um passo que estoura o teto
## **para de mutar** e continua com o resto no próximo: o teto é o que impede um campo adulto inteiro
## decidindo no mesmo tick de 20 Hz dividir 50 ms com cinco lobos.
const MUDANCAS_POR_PASSO: int = 12

## Tamanho da fila circular de distúrbio (colunas marcadas por `block_changed`). Cheia, a entrada mais
## velha sai e `transbordos` conta — perder um distúrbio tem de aparecer em número, senão a fila vira
## a mesma "caixa que engole em silêncio" que o #18 cobrava no spawn.
const DISTURBIOS_MAX: int = 1024

## Teto de colunas sujas entregues ao desenhador por passo. Acima disso a lista é considerada vencida e
## `resync` assume: o FX reconstrói o campo em fatias, porque segurar uma lista estourada produziria um
## lote de plantas que nunca chega à tela.
const SUJO_MAX: int = 4096

## Colunas varridas no plantio do boot, e teto de plantas postas ali. O boot paga uma passada e o gate
## confere as duas grandezas (`varridas`, `postas`), porque "o mundo chega vivo" sem número é adjetivo.
const BOOT_VARRIDURAS: int = 8192
const BOOT_PLANTAS: int = 2500

## Probabilidade (em %) de um adulto semeiar uma coluna vizinha apta quando é sorteada.
const ESPALHA_PCT: Array[int] = [0, 24, 16, 28, 10]
## Passos de 20 Hz entre estágios, e vida total em passos, por espécie. A unidade é o **passo do
## mundo**, não a amostragem: quem converte é `_toca` (declaração acima), senão 200 passos viram ~17 s
## de relógio e ~340 passos de sorteio.
const CRESCER_PASSOS: Array[int] = [0, 200, 320, 260, 240]
const VIDA_PASSOS: Array[int] = [0, 4000, 6000, 7000, 5000]
## Umidade (0..255) em que a espécie vive: abaixo de `MIN` ela seca, acima de `MAX` ela afoga. Os dois
## tetos por espécie é que fazem o vale ter faixas — junco na beira, capim no campo, nada no deserto.
##
## O piso do musso (`40`) é o que lhe dá um nicho próprio depois da ordem fixa de `_aptidao`: capim,
## samambaia e junco recusam o bioma gelado um a um, e o musso é o único que não recusa — mas com piso
## 140 ele morria na mesma por `umidade abaixo do piso`, e o censo saía musso=0 por duas regras que
## cobravam a mesma coisa. Com 40 ele pega a flanco da linha de neve (umidade ≥ 40 até ~h 46) e o pico
## pelado continua pelado, que é o que `surface_block` já desenha acima de 57.
const UMID_MIN: Array[int] = [0, 70, 110, 150, 40]
const UMID_MAX: Array[int] = [0, 235, 245, 255, 220]
## Biomas em que a espécie existe, em máscara de `WorldGen.Biome` (0 frozen, 1 arid, 2 temperate,
## 3 wetland). O deserto fica de fora de todas por decisão, não por descuido: `surface_block` já não
## põe grama ali (world_gen.gd:1014-1022) e o gate quer o vermelho disso.
const BIOMAS_OK: Array[int] = [
	0,
	(1 << 2) | (1 << 3),
	(1 << 2) | (1 << 3),
	(1 << 2) | (1 << 3),
	(1 << 0) | (1 << 2) | (1 << 3),
]
## Exigência de copa: 0 = não liga, 1 = exige sombra acima, 2 = exige céu aberto. É o que separa a
## samambaia do capim sem nenhuma regra nova de luz — a copa é um `LEAVES`/`WOOD` que a geração já põe.
##
## O `2` do capim é o que faz a ordem fixa de `_aptidao` ser uma **ecologia** e não um filtro: sem ele,
## toda coluna sombreada servia ao capim (110 < umidade < 235) e a samambaia — testada depois — nunca
## ganhava uma célula. Com ele os dois ocupam metades disjointas do mesmo chão, e o corte de copa pelo
## jogador (perna 12, `block_changed`) devolve a clareira ao capim no passo seguinte.
const COPA_OK: Array[int] = [0, 2, 1, 0, 0]
## Máscara de solo aceito no topo da coluna, em `BlockDefs.Block`: capim e samambaia em terra, junco na
## areia/terra da margem, musso também em pedra e neve — é a única espécie que cresce no pedregulho, e
## é por isso que ele existe.
const SOLO_OK: Array[int] = [
	0,
	(1 << 1) | (1 << 2),
	(1 << 1) | (1 << 2),
	(1 << 1) | (1 << 2) | (1 << 4),
	(1 << 1) | (1 << 2) | (1 << 3) | (1 << 4) | (1 << 5),
]
## vigor (0..255) abaixo do qual a planta não avança de estágio e começa a contar seca, e o número de
## amostras secas seguidas que a matam.
const VIGOR_MINIMO: int = 70
const SECAS_MAX: int = 14

## Regras de recusa contadas, na ordem em que são testadas — o índice é o que a checagem lê para exigir
## "toda recusa tem motivo", que é a forma desta casa de não deixar número órfão. Um deserto sem capim
## tem de dizer **por qual regra** ele não tem capim, senão a asserção é foto de sorteio.
const REC_OK: int = -1
const REC_SEM_PAI: int = 0
const REC_SOLO: int = 1
const REC_BIOMA: int = 2
const REC_COPA: int = 3
const REC_SECA: int = 4
const REC_EXCESSO: int = 5
const REC_JUNCO_LONGE: int = 6
const REC_MOLHADA: int = 7
const REC_COUNT: int = 8
const MOTIVOS: PackedStringArray = [
	"sem adulto vizinho",
	"solo",
	"bioma",
	"copa",
	"umidade abaixo do piso",
	"umidade acima do teto",
	"junco fora do canal",
	"coluna molhada e a especie nao e junco",
]

# ------------------------------------------------------------------ umidade da coluna (fatos, não estado)

## Umidade de chão do bioma, indexada por `WorldGen.Biome`. `ARID 10` é o que faz o deserto recusar
## capim **por número** antes de qualquer sorteio, e é o vermelho que a checagem do habitat exige.
##
## O gelo é `120` e não `55` porque frio não é seco: neve é água presa, e a umidade de uma planície
## gelada é alta — o que mata vida no pico é a **altitude**, que o `UMID_ALTURA_POR_BLOCO` já cobra à
## parte. Com 55 o bioma inteiro ficava abaixo do piso de qualquer espécie e o censo devolvia musso=0
## não porque o musso não mora no gelo, mas porque duas regras de secagem cobravam a mesma coisa.
const UMID_BASE: PackedInt32Array = [120, 10, 120, 185]
## Sombra segura água (orvalho da copa), água vizinha molha a coluna, o canal do rio molha a faixa, e
## a altitude acima do mar seca. Os quatro são somas na mesma grandeza 0..255 do `UMID_MIN`/`MAX`.
const UMID_COPA: int = 45
const UMID_VIZINHA: int = 70
const UMID_BANDA: int = 60
## Penalidade por bloco acima de `VoxelConfig.SEA_LEVEL`. `4` e não `12` porque o planalto do spawn
## está ~4 blocos acima do mar: a 12 por bloco ele virar deserto aritmético e a checagem de censo
## mediria o bônus de altitude em vez de medir o habitat.
const UMID_ALTURA_POR_BLOCO: int = 4


# ------------------------------------------------------------------ estado da sessão

var world: VoxelWorld = null
## Ablação de runtime: o gate mede o custo do sistema **ligado e desligado** na mesma árvore sem editar
## `src/`, que é a regra da casa para atribuição de pico.
var ativo: bool = true
var _w: int = 0
var _h: int = 0
var _sp := PackedInt32Array()
var _st := PackedInt32Array()
var _age := PackedInt32Array()
## Passo de 20 Hz em que a coluna foi sorteada pela última vez. `_age` não avança um por amostra: a
## coluna é olhada, em média, a cada `n / AMOSTRAS_POR_PASSO` ≈ 170 passos, e contar a idade por
## amostragem multiplicava a vida de cada planta por 170 — 3 600 passos (três minutos de simulação)
## davam `crescidas=0 mortas_idade=0` porque nenhuma planta somava os 200 pontos de `CRESCER_PASSOS`
## com ~21 amostras. O tempo do mundo passa quer alguém esteja olhando, então a idade entra pelo vão
## entre visitas e `CRESCER_PASSOS`/`VIDA_PASSOS` significam **passos**, como a tabela promete.
var _toca := PackedInt32Array()
## Y do **chão** em que a planta foi posta, carimbado por `_pôr` a partir de `_e_topo`. Existe porque a
## leitura de copa agora desce o pilar da árvore: o chão de uma coluna sob folhagem é 3 a 8 voxéis
## abaixo do `surface_height` daquela coluna, e o desenhador que chamasse `surface_height` de novo
## plantaria a samambaia em cima da folha. Guardar no nascimento custa um inteiro por coluna e uma
## escrita rara; o `_drain_disturbios` compara e mata se o chão se moveu, então a planta nunca flutua.
var _chao := PackedInt32Array()
var _vig := PackedInt32Array()
var _dry := PackedInt32Array()
var _vivas: int = 0

## Campos de rascunho da leitura de ambiente: preenchidos por `_ler_ambiente` e consumidos na hora por
## `_aptidao`. Não são estado entre passos nem entre colunas — existem para não aloca um dicionário por
## amostra no caminho quente, que é o débito de alocação que o AGENTS.md registra no Éter e no blackboard.
var _e_solo: int = 0
var _e_topo: int = 0
var _e_copa: bool = false
var _e_umid: int = 0
var _e_bioma: int = 0
var _e_molhada: bool = false
var _e_banda: int = -1

var _due := PackedInt32Array()
var _due_head: int = 0
var _due_len: int = 0
var _sujo := PackedInt32Array()
var _sujo_len: int = 0
var _sujo_flag := PackedByteArray()
var _resync: bool = false

var _rng := RandomNumberGenerator.new()
var _passos: int = 0
var _amostradas: int = 0
## Amostras que caíram numa coluna **sem** planta. É o termo que fecha a conta da checagem 5 do gate: cada
## uma dessas amostras ou nasce ou sai recusada, e sem ele o total de recusas não tem com o que se comparar
## — a régua viraria "há muitas recusas", que é adjetivo. A outra metade (`_amostradas - _vazias`) é o teto
## das recusas que vêm do `espalhar`, porque só uma amostra com planta chama `_espalhar`.
var _vazias: int = 0
var _nascidas: int = 0
var _crescidas: int = 0
var _espalhadas: int = 0
var _mortas: Array[int] = [0, 0, 0, 0]
var _podadas: int = 0
var _transbordos: int = 0
var _leituras: int = 0
## **#205**: o vetor é `REC_COUNT × SP_COUNT`, não `REC_COUNT`. Na forma agregada a sonda achou
## `samambaia=0` no boot **e** depois de 60 s com `vivas=6 220` e a linha de recusas não respondeu de qual
## espécie veio o zero — duas das quatro espécies aceitam copa e as duas branches de `COPA_OK` ficam
## simultaneamente vivas na shape deste arquivo, então o bucket global é ambíguo por construção. A dimensão
## custa 32 inteiros e é o que permite ao gate dizer "espécie em zero **com a causa nomeada**".
var _recusas: Array[int] = []
## Colheitas por origem (`COLHER_SRC_*`), o total, e as recusas por origem fora da tabela. Os três saem em
## `stats()` porque a régua da casa é "todo teto publicado" — e é `stats()` o que o `diagnostics()` devolve.
var _colher: PackedInt32Array = []
var _colhidas: int = 0
var _colher_fora: int = 0
var _pior_mudancas: int = 0
var _pior_amostadas: int = 0
var _mut_last: int = 0
var _sort_last: int = 0
const MORTE_IDADE: int = 0
const MORTE_SECA: int = 1
const MORTE_DISTURBIO: int = 2
## Morte por dente, não por clima nem por lavra: é o quarto motivo porque o contador é um array indexado
## pelo `porque` (`_mortas[porque] += 1`), e esquecer o slot é um `IndexError` em runtime, não um erro de
## compilação.
const MORTE_PASTO: int = 3
## Origem da colheita, contada (§5 da pauta 30): o `quem` entra pelo mesmo motivo que `RING_SRC_*` entrou no
## anel da chuva ([`water_fx.gd:29-40`](../../src/rendering/water_fx.gd#L29-L40)) — sem origem, o número de
## colheitas não diz **quem** o gastou. As duas letras são as que existem hoje: a suíte, que exerce a porta,
## e a fauna herbívora que a perna 31b promete. A boca da toca **não** é cliente: o §3.5 da pauta 27 fecha a
## lista em `DIG_MATERIALS` ([`wolf.gd:110-115`](../../src/entities/wolf.gd#L110-L115)), que tem o GRASS como
## bloco de solo e nenhuma planta. Um `quem` fora da tabela é recusado e contado à parte, porque colheita
## registrada em bucket alheio é a testemunha-constante do **#44** com número.
const COLHER_SRC_SONDA: int = 0
const COLHER_SRC_FAUNA: int = 1
const COLHER_SRC_COUNT: int = 2
const COLHER_SRCOS: PackedStringArray = ["sonda", "fauna"]


## Monta os arrays do grid e assina o `block_changed`. Terceira leitora do sinal em `src/` — as outras
## duas são a fila de gravidade (block_update_queue.gd:35) e o escoamento (water_sim.gd:232) — e assina
## porque **perturbação** é o que faz o campo reagir ao que o jogador e os bichos fazem no mundo, sem
## que ninguém varra 16 384 colunas para descobrir.
func setup(p_world: VoxelWorld) -> void:
	world = p_world
	_w = VoxelConfig.world_size_x()
	_h = VoxelConfig.world_size_z()
	var n: int = _w * _h
	_sp.resize(n)
	_st.resize(n)
	_age.resize(n)
	_toca.resize(n)
	_chao.resize(n)
	_vig.resize(n)
	_dry.resize(n)
	_sujo_flag.resize(n)
	_due.resize(DISTURBIOS_MAX)
	_sujo.resize(SUJO_MAX)
	_recusas.resize(REC_COUNT * SP_COUNT)
	_colher.resize(COLHER_SRC_COUNT)
	_rng.seed = p_world.gen.world_seed
	p_world.block_changed.connect(_on_block)


## Estado volatório, pela mesma razão declarada pelo escoamento no `clear()` dele (water_sim.gd:243): o
## disco guarda **células de mundo**, e uma planta pendente vindo do save seria um organismo preso a uma
## coluna que o load acabou de reescrever. Limpar e replantar pela semente é a única leitura honesta.
func clear() -> void:
	_sp.fill(V_NADA)
	_st.fill(0)
	_age.fill(0)
	_toca.fill(0)
	_chao.fill(0)
	_vig.fill(0)
	_dry.fill(0)
	_sujo_flag.fill(0)
	_due_head = 0
	_due_len = 0
	_sujo_len = 0
	_vivas = 0
	_resync = true
	# A semente volta ao valor do mundo, e nao avanca de onde parou: é isto que torna verdade a frase do
	# docstring acima. Sem re-semear, o replantio depois de um load dependia de quantos passos o jogador
	# deu antes de gravar, e "limpar e replantar pela semente" seria um plantio diferente a cada sessao
	# com o mesmo disco -- o que a casa so aceita publicar como numero se for medido, nao adivinhado.
	if world != null:
		_rng.seed = world.gen.world_seed


## O plantio do boot: varre um subconjunto determinístico de colunas e planta adulta/jovem onde o
## habitat pede, para o jogador chegar num vale que **já** tem vegetação em vez de esperar dois minutos
## de sorteio. Custo de uma passada só, contado; o teto de plantas é o que limita o primeiro frame.
func plantar_boot() -> Dictionary:
	var n: int = _w * _h
	var sorteadas: int = 0
	var postas: int = 0
	for k: int in range(BOOT_VARRIDURAS):
		if postas >= BOOT_PLANTAS:
			break
		var i: int = _rng.randi_range(0, n - 1)
		sorteadas += 1
		if _sp[i] != V_NADA:
			continue
		var sp: int = _aptidao(i)
		if sp == V_NADA:
			continue
		_pôr(i, sp, _rng.randi_range(1, ESTAGIOS - 1), _e_umid)
		postas += 1
	return {"varridas": sorteadas, "postas": postas, "teto": BOOT_PLANTAS}


## Um passo do campo. Devolve quantas **mudanças** o passo produziu — a unidade que o gate confere contra
## `MUDANCAS_POR_PASSO`, e que a malharia paga depois (cada mudança é um `set_instance_transform`).
func step(_dt: float) -> int:
	_passos += 1
	_mut_last = 0
	_sort_last = 0
	if not ativo:
		return 0
	_drain_disturbios()
	var n: int = _w * _h
	for k: int in AMOSTRAS_POR_PASSO:
		if _mut_last >= MUDANCAS_POR_PASSO:
			_podadas += 1
			break
		_sort_last += 1
		var i: int = _rng.randi_range(0, n - 1)
		_amostradas += 1
		_amostrar(i)
	_pior_mudancas = maxi(_pior_mudancas, _mut_last)
	_pior_amostadas = maxi(_pior_amostadas, _sort_last)
	return _mut_last


## Fila do distúrbio: a coluna cujo bloco de topo mudou (ou foi tapada) perde a planta no passo
## seguinte. `block_changed` chega para **toda** célula, inclusive as de água e as de chunk vizinho,
## então o filtro é por coluna com planta.
func _drain_disturbios() -> void:
	var trabalhadas: int = 0
	while _due_len > 0 and trabalhadas < MUDANCAS_POR_PASSO:
		var i: int = _due[_due_head]
		_due_head = (_due_head + 1) % DISTURBIOS_MAX
		_due_len -= 1
		trabalhadas += 1
		if i < 0 or i >= _sp.size():
			continue
		if _sp[i] == V_NADA:
			continue
		var x: int = i % _w
		var z: int = i / _w
		_ler_ambiente(x, z)
		# As tres formas de perturbacao que o jogo produz hoje (lavra do jogador `player.gd:737`,
		# colocacao `:763`, bloco que cai `block_update_queue.gd:35`): o chao sumiu ou virou agua, a
		# especie nao aceita o novo topo, ou a condicao de copa inverteu.
		if _e_molhada and _sp[i] != V_JUNCO:
			_matar(i, MORTE_DISTURBIO)
		elif _chao[i] != _e_topo:
			# O chão desta coluna se moveu: lavra, bloco que cai, ou o escoamento levou o solo. A
			# planta fica onde estava, e o que ela pisa agora é outro y — a altura carimbada no
			# nascimento é a única testemunha disso sem varrer o pilar de novo no desenhador.
			_matar(i, MORTE_DISTURBIO)
		elif not _solo_ok(_e_solo, _sp[i]):
			_matar(i, MORTE_DISTURBIO)
		elif _copa_mudou(_sp[i]):
			_matar(i, MORTE_DISTURBIO)


## A copa é a única condição de habitat que pode **inverter** sem que a planta se mova: alguém colocou
## um `WOOD` sobre a samambaia, ou a árvore caiu e o musso ficou a céu aberto. `COPA_OK` vale 1 (exige
## sombra) ou 2 (exige céu aberto); 0 não liga.
func _copa_mudou(sp: int) -> bool:
	if COPA_OK[sp] == 1:
		return not _e_copa
	if COPA_OK[sp] == 2:
		return _e_copa
	return false


## Se o `block_changed` aconteceu numa coluna com planta, a coluna entra na fila. Sem `if _sp[i]` a fila
## encheria com cada grão de areia que cai, e o escoamento — que escreve muito — passaria o passo
## drenando coluna sem nada para matar.
func _on_block(pos: Vector3i, _prev: int, _now: int) -> void:
	if not in_bounds(pos.x, pos.z):
		return
	var i: int = pos.x + pos.z * _w
	if i < 0 or i >= _sp.size() or _sp[i] == V_NADA:
		return
	if _due_len >= DISTURBIOS_MAX:
		_due_head = (_due_head + 1) % DISTURBIOS_MAX
		_due_len -= 1
		_transbordos += 1
	_due[(_due_head + _due_len) % DISTURBIOS_MAX] = i
	_due_len += 1


## A vida de uma coluna sorteada. Na ordem: quem não tem planta tenta **germinar de um vizinho** (não de
## decreto: sem adulto da mesma espécie ao lado, nada nasce — é a premissa que a checagem vermelha
## exige); quem tem, envelhece, ajusta vigor, muda de estágio, espalha ou morre.
##
## A leitura do ambiente vem **depois** do teste do pai, e é escolha de custo: ~73 % das amostras acabam
## em `REC_SEM_PAI` (medido — `sem_pai=251928` de 345600 amostras), e essa recusa não consulta nenhum
## fato do mundo. Ler antes pagava dez consultas ao mundo para devolver "não tem pai".
func _amostrar(i: int) -> void:
	var sp: int = _sp[i]
	if sp == V_NADA:
		_vazias += 1
		var seed_sp: int = _vizinho_adulto(i)
		if seed_sp == V_NADA:
			# A recusa é "nenhum adulto de nenhuma espécie ao lado", então a espécie da coluna é `V_NADA`
			# de propósito: inventar aqui uma espécie seria atribuir a causa do zero de uma delas a um
			# motivo que não olhou para ela.
			_marca_recusa(REC_SEM_PAI, V_NADA)
			return
		_ler_ambiente(i % _w, i / _w)
		if _aptidao_de(i, seed_sp) != seed_sp:
			return
		if _rng.randi_range(0, 99) >= ESPALHA_PCT[seed_sp]:
			return
		_pôr(i, seed_sp, 0, _e_umid)
		_nascidas += 1
		return
	_ler_ambiente(i % _w, i / _w)
	# A idade anda em **passos do mundo**, não em amostras: a coluna é olhada ~1 vez a cada 170 passos,
	# então `+= 1` aqui faria `CRESCER_PASSOS 200` custar ~9 500 passos (8 minutos) em vez de 10 segundos.
	# `_toca` guarda o passo em que a planta foi posta ou vista pela última vez; a diferença é o tempo real.
	var desde: int = maxi(0, _passos - _toca[i])
	_toca[i] = _passos
	_age[i] += desde
	var alvo: int = _vigor_alvo(sp)
	if _vig[i] < alvo:
		_vig[i] = mini(alvo, _vig[i] + 12)
	elif _vig[i] > alvo:
		_vig[i] = maxi(alvo, _vig[i] - 9)
	# A seca conta **visitas com vigor abaixo do mínimo**, e não visitas ainda descendo até ele:
	# `maxi(alvo, …)` trava o vigor em `alvo`, então uma planta que assenta em alvo=40 pararia de contar
	# seca no quarto passo e `SECAS_MAX 14` seria inalcansável — a regra de morte declarada nunca
	# morderia (medido: `mortas_seca=0` com 9 005 plantas vivas).
	if _vig[i] < VIGOR_MINIMO:
		_dry[i] += 1
	else:
		_dry[i] = 0
	if _age[i] >= VIDA_PASSOS[sp]:
		_matar(i, MORTE_IDADE)
		return
	if _dry[i] > SECAS_MAX:
		_matar(i, MORTE_SECA)
		return
	if _st[i] < ESTAGIOS - 1 and _vig[i] >= VIGOR_MINIMO \
			and _age[i] >= (_st[i] + 1) * CRESCER_PASSOS[sp]:
		_st[i] += 1
		_crescidas += 1
		_marcar_sujo(i)
		return
	# Só o adulto tem semente: um broto que espalha faria a frente de colonização correr mais rápido que
	# o ciclo que a checagem `ciclo_completo` mede, e o campo inteiro viria ao estágio 2 em segundos.
	if _st[i] == ESTAGIOS - 1 and _vig[i] >= VIGOR_MINIMO:
		_espalhar(i, sp)


## Os fatos da coluna, lidos do que o mundo já sabe: o bloco de topo (`surface_height` + `get_block`),
## a copa acima dele, a umidade (bioma + água vizinha + altura sobre o mar), se a coluna está molhada e
## se está no canal. `leituras` é o número que a checagem de orçamento confere **aqui dentro**, porque
## sem a contagem por leitura "custa pouco" não tem unidade — e o teto de amostras por passo sozinho não
## diz quantas consultas ao mundo um passo faz.
func _ler_ambiente(x: int, z: int) -> void:
	var h: int = world.surface_height(x, z)
	_leituras += 1
	var b: int = world.get_block_xyz(x, h, z)
	_leituras += 1
	# `surface_height` devolve o **topo da copa**, não o chão: a árvore gerada põe tronco de 4 a 6
	# (`world_gen.gd:1124`) e folha de `top-1` a `top+2`, então 5,7 % das colunas (medido: 466 de 8 192
	# com topo `LEAVES`) terminam em folha. Procurar sombra em `h+1`/`h+2` nunca achava nada — a janela
	# estava *abaixo* da folha que já era o topo — e a samambaia, a única espécie que exige copa, nasceu
	# zero plantas em 9 005 (`samambaia=0`, veg_probe run 3). Descer o pilar é o que devolve o solo
	# debaixo da folha, e o chão aberto não paga nada: o laço não entra se o topo não é folha nem tronco.
	var copa: bool = false
	while h > 1 and (b == BlockDefs.Block.LEAVES or b == BlockDefs.Block.WOOD):
		copa = true
		h -= 1
		b = world.get_block_xyz(x, h, z)
		_leituras += 1
	_e_topo = h
	_e_solo = b
	_e_copa = copa
	_e_molhada = world.water_q_at(x, z) > 0
	_e_bioma = world.gen.biome_at(x, z)
	_e_banda = world.gen.river_band(x, z)
	_leituras += 3
	var u: int = UMID_BASE[_e_bioma] if _e_bioma >= 0 and _e_bioma < UMID_BASE.size() else 60
	if _e_molhada:
		u = 255
	else:
		for d: Vector2i in _VIZ4:
			if world.water_q_at(x + d.x, z + d.y) > 0:
				u += UMID_VIZINHA
		_leituras += 4
		if _e_banda >= 0:
			u += UMID_BANDA
	if _e_copa:
		u += UMID_COPA
	u -= UMID_ALTURA_POR_BLOCO * maxi(0, h - VoxelConfig.SEA_LEVEL)
	_e_umid = clampi(u, 0, 255)


const _VIZ4: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]


static func _solo_ok(bloco: int, sp: int) -> bool:
	if bloco < 0 or bloco >= 64:
		return false
	return (SOLO_OK[sp] & (1 << bloco)) != 0


## Espécie que a coluna aceita, na ordem fixa da tabela (determinismo), ou `V_NADA`.
##
## Quem chama passa **índice**, não campo de rascunho: `_e_solo`/`_e_bioma`/`_e_umid` descrevem a
## última coluna lida, e uma entrada que lesse aptidão sem ler ambiente julgaria a coluna nova com a
## resposta da anterior. Foi assim que o boot nasceu com zero plantas e o censo saiu verde-por-acaso:
## `_e_bioma` valia 0 (FROZEN) e `_e_solo` valia 0 (AIR) em **todas** as 8 192 colunas varridas, o que
## recusava capim/samambaia/junco por bioma e o musso pelo solo, sem que o relevo tivesse visto nada.
## A leitura mora aqui, então nenhum chamador pode esquecê-la.
func _aptidao(i: int) -> int:
	if not in_bounds(i % _w, i / _w):
		return V_NADA
	_ler_ambiente(i % _w, i / _w)
	for sp: int in range(V_CAPIM, SP_COUNT):
		if _aptidao_de(i, sp) == sp:
			return sp
	return V_NADA


## A regra de aptidão, com o **motivo** da recusa contado. `_aptidao_de` devolve a própria espécie quando
## a coluna serve e `V_NADA` quando não: é a forma que a checagem usa para exigir que um deserto sem
## capim o seja por `umidade abaixo do piso` e não por acaso do sorteio.
func _aptidao_de(i: int, sp: int) -> int:
	if sp == V_NADA:
		return V_NADA
	var motivo: int = _recusa_motivo(i, sp)
	if motivo != REC_OK:
		_marca_recusa(motivo, sp)
		return V_NADA
	return sp


## A recusa cai no bucket **motivo × espécie** (`#205`). A multiplicação mora aqui, e não nos dois chamadores,
## porque a segunda forma é o jeito de um deles esquecer o `sp` e voltar ao agregado que a sonda não soube
## ler.
func _marca_recusa(motivo: int, sp: int) -> void:
	_recusas[motivo * SP_COUNT + sp] += 1


func _recusa_motivo(i: int, sp: int) -> int:
	if _e_bioma < 0 or _e_bioma >= BIOMAS_OK.size():
		return REC_BIOMA
	if (BIOMAS_OK[sp] & (1 << _e_bioma)) == 0:
		return REC_BIOMA
	if not _solo_ok(_e_solo, sp):
		return REC_SOLO
	if _e_molhada and sp != V_JUNCO:
		return REC_MOLHADA
	if sp == V_JUNCO and _e_banda < 0 and not _tem_agua_vizinha(i):
		return REC_JUNCO_LONGE
	if COPA_OK[sp] == 1 and not _e_copa:
		return REC_COPA
	if COPA_OK[sp] == 2 and _e_copa:
		return REC_COPA
	if _e_umid < UMID_MIN[sp]:
		return REC_SECA
	if _e_umid > UMID_MAX[sp]:
		return REC_EXCESSO
	return REC_OK


func _tem_agua_vizinha(i: int) -> bool:
	var x: int = i % _w
	var z: int = i / _w
	for d: Vector2i in _VIZ4:
		var nx: int = x + d.x
		var nz: int = z + d.y
		if nx < 0 or nz < 0 or nx >= _w or nz >= _h:
			continue
		if world.water_q_at(nx, nz) > 0:
			return true
	return false


## O adulto mais próximo, em ordem fixa das quatro vizinhas — a semente vem de um pai real, então a
## frente de colonização anda coluna a coluna e o deserto continua deserto sem nenhum `if arido`.
func _vizinho_adulto(i: int) -> int:
	var x: int = i % _w
	var z: int = i / _w
	for d: Vector2i in _VIZ4:
		var nx: int = x + d.x
		var nz: int = z + d.y
		if nx < 0 or nz < 0 or nx >= _w or nz >= _h:
			continue
		var j: int = nx + nz * _w
		if _sp[j] != V_NADA and _st[j] == ESTAGIOS - 1:
			return _sp[j]
	return V_NADA


func _espalhar(i: int, sp: int) -> void:
	var d: Vector2i = _VIZ4[_rng.randi_range(0, 3)]
	var nx: int = (i % _w) + d.x
	var nz: int = (i / _w) + d.y
	if nx < 0 or nz < 0 or nx >= _w or nz >= _h:
		return
	var j: int = nx + nz * _w
	if _sp[j] != V_NADA:
		return
	if _rng.randi_range(0, 99) >= ESPALHA_PCT[sp]:
		return
	_ler_ambiente(nx, nz)
	if _aptidao_de(j, sp) != sp:
		return
	_pôr(j, sp, 0, _e_umid)
	_espalhadas += 1


func _vigor_alvo(sp: int) -> int:
	var meio: float = float(UMID_MIN[sp] + UMID_MAX[sp]) * 0.5
	var faixa: float = maxf(1.0, meio)
	var d: float = absf(float(_e_umid) - meio) / faixa
	return clampi(int(255.0 * (1.0 - d)), 0, 255)


func _pôr(i: int, sp: int, st: int, umid: int) -> void:
	_sp[i] = sp
	_st[i] = st
	_age[i] = 0
	_toca[i] = _passos
	# `_e_topo` é o chão **depois** de descer o pilar da copa, e todo chamador de `_pôr` acabou de
	# chamar `_ler_ambiente` — é a única forma de a aptidão ter sido julgada. Carimbrar aqui, e não
	# reler `surface_height` no desenhador, é o que impede a samambaia de aparecer em cima da folha.
	_chao[i] = _e_topo
	_dry[i] = 0
	_vig[i] = clampi(umid, VIGOR_MINIMO, 255)
	_vivas += 1
	_mut_last += 1
	_marcar_sujo(i)


func _matar(i: int, porque: int) -> void:
	_sp[i] = V_NADA
	_st[i] = 0
	_age[i] = 0
	_toca[i] = 0
	_chao[i] = 0
	_vig[i] = 0
	_dry[i] = 0
	_vivas = maxi(0, _vivas - 1)
	_mortas[porque] += 1
	_mut_last += 1
	_marcar_sujo(i)


## A coluna vai para a lista do desenhador uma única vez por passo: a flag é o que impede uma planta que
## nasceu e mudou de estágio no mesmo passo de ocupar dois slots.
func _marcar_sujo(i: int) -> void:
	if _sujo_flag[i] != 0:
		return
	if _sujo_len >= SUJO_MAX:
		_resync = true
		return
	_sujo_flag[i] = 1
	_sujo[_sujo_len] = i
	_sujo_len += 1


func in_bounds(x: int, z: int) -> bool:
	return x >= 0 and z >= 0 and x < _w and z < _h


# ------------------------------------------------------------------ a porta de quem come

## A **única** porta de entrada de um ser vivo no campo: a colheita. Devolve a espécie colhida, ou
## `V_NADA` se a coluna não tem planta — o chamador precisa do "o quê" para baixar a fome certa, e a 31b
## herbívora vai ler o valor em vez de varrer o grid atrás dele.
##
## O corpo é o caminho que já existe para a morte, e é por isso que a porta é barata: `_matar` decreta
## `_vivas`, carimba o motivo no contador e **chama `_marcar_sujo`**, então o desenhador vê a colheita no
## frame seguinte sem caminho visual novo. Não há teto aqui — a colheita é uma escrita por chamada de fora
## do sorteio, e quem limita a cadência é o tick de quem colhe, não o campo.
##
## **Quem compra hoje: ninguém.** A boca da toca (§3.5 da pauta 27) remove `DIG_MATERIALS`, que contém o
## GRASS bloco de solo e nenhuma planta, e a fauna herbívora é a perna 31b — o vendedor antes do comprador.
## A checagem que a perna assina nasce **vazia com dono**, não verde por omissão.
func colher(x: int, z: int, quem: int) -> int:
	if quem < 0 or quem >= COLHER_SRC_COUNT:
		_colher_fora += 1
		return V_NADA
	if not in_bounds(x, z):
		return V_NADA
	var i: int = x + z * _w
	var sp: int = _sp[i]
	if sp == V_NADA:
		return V_NADA
	_matar(i, MORTE_PASTO)
	_colher[quem] += 1
	_colhidas += 1
	return sp


# ------------------------------------------------------------------ leitura do desenhador e da suíte

func grid_w() -> int:
	return _w


func grid_h() -> int:
	return _h


func species_at(i: int) -> int:
	return _sp[i]


func stage_at(i: int) -> int:
	return _st[i]


func vigor_at(i: int) -> int:
	return _vig[i]


func age_at(i: int) -> int:
	return _age[i]


## Y do chão em que a planta foi posta. O desenhador **não** pode chamar `surface_height` no lugar: sob
## a copa de uma árvore gerada isso devolve a folha, 3 a 8 voxéis acima do solo, e a planta nasceria
## pendurada no ar.
func ground_at(i: int) -> int:
	return _chao[i]


func umidade_at(x: int, z: int) -> int:
	_ler_ambiente(x, z)
	return _e_umid


## A sonda de coluna que o gate lê (§7 checagem 4 da pauta 30). "Julgar uma coluna exige tê-la lido" só é
## falsificável se alguém puder perguntar **o que** foi lido e **por qual regra** cada espécie recusou — sem
## este leitor o runner chamaria `_recusa_motivo` por `call()`, que é a régua depender de um nome que o
## estado não promete. Fora do banco devolve `{}`, e o gate lê `{}` como ausência, nunca como zero.
##
## Três coisas são escolha, não acidente:
## - o chão devolvido é `_e_topo`, o **descido** do pilar de copa, porque é essa a autoridade nomeada no
##   **#206**: `surface_height` sozinho devolve a folha, e uma checagem verde contra ele deixaria a
##   samambaia plantada em cima do `LEAVES` — o defeito que `_ler_ambiente` descreve no próprio comentário;
## - o motivo sai **por nome** (`MOTIVOS`), porque re-implentar a tabela em número no runner é o que faria
##   o verde sobreviver a uma mudança de regra (a pena do **#44**);
## - ela **não** incrementa contador nenhum: quem conta é `_aptidao_de`, e uma sonda que mexesse na própria
##   régua quebraria a conta da checagem 5. Ler sem participar é o que permite chamar isto 4 000 vezes num
##   passo de teste e continuar medindo o campo.
func sonda(x: int, z: int) -> Dictionary:
	if not in_bounds(x, z):
		return {}
	var i: int = x + z * _w
	_ler_ambiente(x, z)
	var por_que: Dictionary = {}
	for sp: int in range(V_CAPIM, SP_COUNT):
		var m: int = _recusa_motivo(i, sp)
		por_que[SP_NOMES[sp]] = MOTIVOS[m] if m >= 0 else ""
	return {
		"chao": _e_topo, "solo": _e_solo, "copa": _e_copa, "umid": _e_umid,
		"bioma": _e_bioma, "banda": _e_banda, "molhada": _e_molhada, "recusas": por_que,
	}


func live_total() -> int:
	return _vivas


func dirty_count() -> int:
	return _sujo_len


func dirty_at(k: int) -> int:
	return _sujo[k]


## O desenhador chama no fim do quadro: limpa as flags e o contador. A lista é **do sim** — guardar uma
## referência a ela e ler depois do próximo passo é ler índice de outra planta.
func dirty_clear() -> void:
	for k: int in _sujo_len:
		_sujo_flag[_sujo[k]] = 0
	_sujo_len = 0


func resync_needed() -> bool:
	return _resync


func resync_done() -> void:
	_resync = false


func census() -> Array[int]:
	var out: Array[int] = [0, 0, 0, 0, 0]
	for i: int in _sp.size():
		out[_sp[i]] += 1
	return out


func stats() -> Dictionary:
	var out: Dictionary = {
		"ativo": ativo, "passos": _passos, "vivas": _vivas,
		"amostradas": _amostradas, "amostras_vazias": _vazias, "leituras": _leituras,
		"nascidas": _nascidas, "crescidas": _crescidas, "espalhadas": _espalhadas,
		"mortas_idade": _mortas[MORTE_IDADE], "mortas_seca": _mortas[MORTE_SECA],
		"mortas_disturbio": _mortas[MORTE_DISTURBIO], "mortas_pastos": _mortas[MORTE_PASTO],
		"colhidas": _colhidas, "colher_fora_de_faixa": _colher_fora,
		"podadas": _podadas, "transbordos": _transbordos,
		"amostras_por_passo": AMOSTRAS_POR_PASSO, "pior_amostras": _pior_amostadas,
		"mudancas_por_passo": MUDANCAS_POR_PASSO, "pior_mudancas": _pior_mudancas,
		"estagios": ESTAGIOS, "due": _due_len, "due_max": DISTURBIOS_MAX,
		"sujo": _sujo_len, "sujo_max": SUJO_MAX, "resync": _resync,
		"capim": _census_of(V_CAPIM), "samambaia": _census_of(V_SAMAMBAIA),
		"junco": _census_of(V_JUNCO), "musso": _census_of(V_MUSSO),
	}
	for k: int in COLHER_SRC_COUNT:
		out["colher_" + COLHER_SRCOS[k]] = _colher[k]
	# As oito chaves agregadas continuam aqui (**#205** mudou o vetor, não o contrato de leitura): a
	# suíte antiga e o F3 somam por motivo, e a dimensão de espécie é a `recusas()` de baixo.
	for k: int in REC_COUNT:
		var soma: int = 0
		for sp: int in SP_COUNT:
			soma += _recusas[k * SP_COUNT + sp]
		out["recusa_" + MOTIVOS[k]] = soma
	return out


## As recusas por **motivo × espécie** (`#205`), no índice `motivo * SP_COUNT + espécie`, com os nomes das
## regras em `MOTIVOS`. A soma das oitos faixas agregadas de `stats()` é o censo de **quanto o campo foi
## olhado e recusado**; esta forma é a que responde **de qual espécie** veio o zero — pergunta que a sonda
## não conseguiu responder com o vetor de oito slots.
func recusas() -> Array[int]:
	return _recusas.duplicate()


## A recusa líder de uma espécie, como `[motivo, contagem]`. É a leitura que o gate imprime ao lado do
## censo (`lider_samambaia=%s=%d`): espécie em zero **com a causa nomeada** é instrumento funcionando,
## espécie em zero sem causa legível é o vermelho que esta casa chama de testemunha-constante (**#44**).
## Espécie nunca recusada devolve motivo vazio e contagem zero — ausência lida como ausência.
func recusa_lider(sp: int) -> Array:
	var melhor: int = -1
	var valor: int = 0
	for k: int in REC_COUNT:
		var v: int = _recusas[k * SP_COUNT + sp]
		if v > valor:
			valor = v
			melhor = k
	return [MOTIVOS[melhor] if melhor >= 0 else "", valor]


func _census_of(sp: int) -> int:
	var c: int = 0
	for i: int in _sp.size():
		if _sp[i] == sp:
			c += 1
	return c
