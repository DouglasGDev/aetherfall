extends SceneTree
## Gate da vegetação viva (dossiê 30): o estado por coluna, o desenhador MultiMesh e a porta do
## pastagem.
##
## O runner nasce VERMELHO contra a árvore que não tem as peças, e é assim que ele prova que as
## vinte checagens têm dente: cada uma procura a peça pelo nome (`has_method`, o mapa de constantes do
## script, `ResourceLoader.exists`) e imprime a assinatura da ausência na própria linha FALHA. Nenhum
## `call` solto em função inexistente: medido na perna 17 que um `call` num nome ausente imprime
## `SCRIPT ERROR` e **aborta o passo** — e checagem perdida em silêncio é o mandato 1, não um teste que
## falhou.
##
## Runner próprio, e não mais doze linhas em `tests/aether_reactions_test.gd`: a 24 e a 22 Fase 4
## escreveram aquele arquivo em paralelo (item 6 de "Branches") e o censo dele se moveu
## `367 → 366 → 367` num único dia. É a razão que o §7 da página 30 registra, não preferência — e é o
## mesmo motivo pelo qual a 26 abriu `tests/water_world_test.gd`.
##
## Duas coisas herdadas do precedente da água de propósito: (a) `_run` não quebra no primeiro vermelho
## — as doze linhas substantivas precisam aparecer na corrida vermelha, uma por checagem — e (b) cada
## teste emite exatamente UMA `_check` em todo caminho possível, para o censo (`EXPECTED_CHECKS`) valer
## igual no vermelho e no verde.
##
## Os campos de prova são selados e memoizados: `generate()` custa ~1,3 s e cada mundo é uma pergunta
## diferente, não uma variante da mesma. Nenhuma checagem escreve voxel de cenário: o chão é o gerado,
## e as duas que cavam cavam **depois** de medir, com o y lido de `ground_at()` — que é o chão onde a
## planta pisa, e não o topo da copa que `surface_height()` devolve.

const Main = preload("res://src/main.gd")
const MAIN_SCENE: PackedScene = preload("res://src/main.tscn")

const VEG_PATH: String = "res://src/world/vegetation.gd"
const FX_PATH: String = "res://src/rendering/vegetation_fx.gd"
const WORLD_PATH: String = "res://src/world/voxel_world.gd"

## O contrato de nomes que este gate exige. A página grava a mesma lista no §7: quem implementar com
## outro nome recebe o vermelho **por nome**, não um `call` que aborta o passo.
const VEG_METHODS: Array[String] = [
	"setup", "clear", "plantar_boot", "step", "in_bounds", "colher", "grid_w", "grid_h",
	"species_at", "stage_at", "vigor_at", "age_at", "ground_at", "base_y", "umidade_at", "sonda",
	"live_total", "dirty_count", "dirty_at", "dirty_clear", "resync_needed", "resync_done",
	"census", "stats", "recusas", "recusa_lider"]
const FX_METHODS: Array[String] = [
	"setup", "frame", "diagnostics", "species_of", "instances_of", "tetos", "teto_soma",
	"instancias_totais", "resync_em_andamento"]
## As oito consts que o §7 item 1 exige lidas **por nome**: a régua do gate é feita delas, e
## re-digitá-las aqui é o que faria o verde sobreviver a uma mudança de teto. `JANELA_SOMBRA` entrou com a
## 33 porque é dela que o teto de leituras por coluna agora depende (ver `VIZINHOS`).
const VEG_CONSTS: Array[String] = [
	"AMOSTRAS_POR_PASSO", "MUDANCAS_POR_PASSO", "DISTURBIOS_MAX", "SUJO_MAX",
	"BOOT_VARRIDURAS", "BOOT_PLANTAS", "REC_COUNT", "JANELA_SOMBRA"]
## As chaves do `stats()` que o gate lê. `mortas_pastos` e `colhidas` só existem depois da porta do
## pastagem; `amostras_vazias` é a que fecha a conta do item 5. As seis espécies novas entram com o nome
## da tabela: é o que torna a checagem 10 capaz de apontar **qual** delas saiu zero.
const VEG_STATS: Array[String] = [
	"vivas", "passos", "nascidas", "crescidas", "espalhadas", "mortas_idade", "mortas_seca",
	"mortas_disturbio", "mortas_pastos", "colhidas", "amostradas", "amostras_vazias", "leituras",
	"podadas", "transbordos", "capim", "samambaia", "junco", "musso",
	"flor_vermelha", "flor_amarela", "flor_roxa", "taipa", "cogumelo", "nenufar"]
## O `diagnostics()` do desenhador: as três testemunhas de custo que o #204 manda **colher** e não
## asserir, e os três booleans da cláusula "só visual". Com os dez pools da pauta 33 a cota deixou de ser
## escalar — `tetos` é o vetor por pool e `teto_soma` a conta que o gate confere contra ele — e as duas
## testemunhas de origem da forma passaram a nomear o que a peça é: `malha_de_asset` (o corpo vem de um
## `.glb`, não de um quad cruzado) e `cor_de_asset` (o tom vem do atributo `COLOR` assado no surface, não
## do material de cada pool).
const FX_STATS: Array[String] = [
	"instancias", "tetos", "teto_soma", "alem_teto", "frames", "transform_escritos", "pior_us",
	"us_por_quadro", "malha_de_asset", "cor_de_asset", "tem_mundo", "tem_eter", "tem_jogador"]
## A chave do campo no `diagnostics()` da sessão — sem ela o teto é adjetivo.
const DIAG_KEY: String = "vegetation"

const TESTS: Array[StringName] = [
	&"_test_setup",
	&"_test_consts_tem_nome",
	&"_test_campo_reprodutivel",
	&"_test_boot_por_cota",
	&"_test_aptidao_le_o_ambiente",
	&"_test_recusa_nomeia_tudo",
	&"_test_semente_exige_adulto",
	&"_test_desenhador_nao_escreve_o_mundo",
	&"_test_vegetacao_nao_escreve_o_mundo",
	&"_test_instancias_tem_teto",
	&"_test_censo_por_especie",
	&"_test_morrer_tem_testemunha",
	&"_test_disturbio_mata_a_coluna",
	&"_test_quadro_de_realocacao_escreve_o_pool_inteiro",
	&"_test_idade_carimba_o_tempo_do_mundo",
	&"_test_ordem_da_aptidao_da_coluna",
	&"_test_nenufar_pisa_o_plano_da_agua",
]
# 5 abertura + 16 checagens do gate + 3 fechamento. Toda checagem nova move este número.
#
# A décima segunda não estava contada no §7 quando a página foi escrita: `disturbio_mata_a_coluna` é a
# checagem que o §5 do **mesmo** dossiê exige (braço: lavra do jogador no topo de coluna viva) e que a
# sonda de habitat deixou sem testemunha de efeito — `especie_antes=3 depois=3 mortas_disturbio=0`.
# O censo sobe de 19 para 20 por item que a própria folha cobra, não por gosto.
#
# A décima terceira é o pop-in do dono (2026-12-02: "ta com popins, bug visual depois que foi mexido
# nisso"). A causa foi medida em janela — escrever `MultiMesh.instance_count` descarta os transform já
# gravados — e headless não vê transform nenhum, então a checagem julga o casal que o desenhador
# publica (`capacidade` × `desenhadas`) e a conta de quantos corpos uma realocação reescreveu.
#
# A décima quarta é o carimbo de idade do dono (2026-12-02: "dependendo do tempo de mapa ou que o jogo
# considerar ele ja nascer com x tamnho pra estimar idade dele"): ela sobe porque o `plantar_boot` passou a
# receber o tick do mundo, e o número que a decide só existe com as duas pontas corridas na mesma árvore.
#
# A décima quinta é a **ordem** em que `_aptidao` julga. Ela entra porque a checagem 10 — a que existe
# justamente para nenhuma espécie sair zero em silêncio — ficou **verde** com `taipa=0 flor_amarela=0
# flor_roxa=0`: testemunhar a recusa líder não vê uma espécie que *passa* e perde a coluna para outra que
# também passa. Contra o `range(V_CAPIM, SP_COUNT)` do HEAD o mapa é `taipa(passa=167 vence=0
# comida_por:junco=99 capim=68)` — a sonda da pauta 33, julgando outra ordem, dava as 167 todas no junco.
# Esta checagem é o que impede a volta, sem depender de censo de boot.
#
# A décima sexta é o **chão** da folha de ninfa. O carimbo `base_y` entrou porque o desenhador não pode
# perguntar ao mundo (`_test_desenhador_nao_escreve_o_mundo` mede justamente a ausência da referência) e o
# `ground_at(i) + 1` que ele somava sozinho é o topo da **lama** — a ninfa nascia enterrada na célula de
# água. A checagem julga as duas pontas na mesma varredura: a folha pisa o plano (`water_surface_y`, lido
# do mundo **pelo runner**, que tem a referência), e o solo pisa o bloco — com `ninfas > 0` e `solos > 0`
# ao lado para nenhuma das duas passar por campo vazio.
const EXPECTED_CHECKS: int = 24

const AIR: int = BlockDefs.Block.AIR

## O teto de leituras **dentro de `_ler_ambiente`**, lido do §11 **#206**: `_ler_ambiente` custa `9 + k`
## consultas, com `k` o comprimento do pilar descido, e `k = 8` é a árvore gerada mais alta (tronco de 4 a
## 6 mais a coroa). É o **pior por coluna**, não a média: a média selada da shape velha é **9,34** leituras
## por coluna (`boot_leituras=46512` / `varridas=4980`, linha 92 e 94 de
## `docs/evidence/vegetacao-habitat-30/readback.md`), e uma régua na média deixaria o pilar de oito voxéis
## passar sem ninguém ter olhado.
const PIOR_LEITURAS_NO_AMBIENTE: int = 17
## As quatro vizinhas que `_VIZ4` percorre, e o multiplicador das **três perguntas de vizinho** que ficam
## fora do `_ler_ambiente`: o junco pergunta água (`_tem_agua_vizinha`), a taipa pergunta faixa do rio
## (`_vizinha_canal`) e o cogumelo pergunta copa na janela acima do próprio chão (`_sombra_vizinha`, com
## `JANELA_SOMBRA` voxéis por vizinho). Uma coluna seca de terra em temperate **fora** da faixa passa pelas
## três na mesma varredura de `_aptidao`, porque são três espécies testadas em sequência — então o teto por
## coluna é a **soma** dos três braços, e não o maior deles. Os três carimbam `_leituras` dentro do laço:
## um laço que consulta o mundo sem carimbar deixa a régua surda exatamente no braço que ela julga (**#44**
## na forma de contador).
const VIZINHOS: int = 4
## Quantas vezes uma única amostra pode chamar `_ler_ambiente`: a vida da coluna lê a própria (1) e o
## espalhamento lê a vizinha escolhida (2). É lido do corpo de `_amostrar`, e reimplementá-lo em número
## solto é o que faria a checagem 3 assentir com uma varredura nova entrando no passo.
const LEITURAS_POR_AMOSTRA: int = 2
## Frames de desenhador corridos na checagem 7: doze é o mínimo que faz a fatia de resync de 2 048
## colunas **começar** sem terminar, e é o que dá a `pior_us` uma amostra com corpo.
const FRAMES_FX: int = 12
## Frames da checagem 13. Quarenta é o mínimo que atravessa **vários** passos do estado (20 Hz, um
## `step` por frame) e portanto vários mudanças de população: o pop-in é um evento por quadro, e uma
## janela de dois frames poderia apanhar um quadro sem nada sujo e chamar isso de contrato.
const FRAMES_POP: int = 40
## Passos corridos no campo "vida" antes das checagens 4, 5, 10 e 12 lerem: abaixo do período de
## amostragem de uma coluna, para as recusas terem nome sem que a folha "morrer" entre na conta — ela
## é a checagem 11, com campo próprio.
const PASSOS_VIDA: int = 200
## Passos do campo "semente": 300 × 96 = 28 800 amostras, todas em coluna vazia.
const PASSOS_SEMENTE: int = 300
## Folga da checagem 11, em **períodos de amostragem**: a idade só avança quando a coluna é sorteada,
## então `VIDA_PASSOS` passos de relógio não são `VIDA_PASSOS` passos de idade para uma planta que
## ninguém olhou. Quatro períodos é ~98 % de probabilidade de ao menos um olhar por coluna viva.
const FOLGA_PERIODOS: int = 4
## O tick de um mundo **que já viveu**, tomado de número medido e não chutado: é o rodapé da perna 12
## (**10 568** passos com `sim_step` integral, registrado em `AGENTS.md` na seção do leitor de rastros) e a
## ordem de grandeza do "tempo de mapa" de que o dono falou em 2026-12-02. Serve de testemunha do carimbo
## porque a fórmula do §6 da pauta 33 — dividir o tick pela cadência de amostragem — devolve **62** aqui,
## e 62 está abaixo do piso da casa: é o *"não evolui"* que a emenda do **#259** nomeia.
const TICK_VELHO: int = 10568
## Um tick **entre** o piso (`min(CRESCER_PASSOS)` = 140, o cogumelo) e o maior `CRESCER_PASSOS` (420, a
## taipa): é o único regime em que o teto do carimbo morde **e** o `mini(CRESCER, teto)` do piso cai no
## tick para pelo menos uma espécie. Abaixo de `TICK_VELHO` para o braço ter dentes: se o estado ignoresse
## o tick, as idades chegariam a `VIDA_PASSOS - 1` (3 999 no capim) e estourariam os 300.
const TICK_CARIMBO: int = 300
## Colunas que a varredura de habitat examina antes de desistir de achar o caso: 4 096 sondas ≈ 70 000
## consultas ao mundo, e é o preço de a checagem **procurar** o habitat em vez de assumir que ele existe
## — assumir é o #44 da família (testemunha-constante).
const BUSCA_MAX: int = 4096
## A janela de travada da casa, a mesma do gate da água. O `pior_us` do desenhador é colher **contra
## ela** sem asserir nada (#204): sem a régua ao lado, um número de custo não tem com o que se comparar.
const HITCH_WINDOW_US: int = 33_300


var _checks: int = 0
var _failures: int = 0
var _completed: int = 0
var _started_us: int = 0
var _mouse_mode: int = Input.MOUSE_MODE_VISIBLE
var _main: Main = null
var _world: VoxelWorld = null
var _stage: Node3D = null
var _log: Array = []
## Os campos de prova, um por nome de cenário. Dicionário e não quatro variáveis porque a lista cresce
## com o gate, e o `_cleanup` larga tudo num corte só.
var _campos: Dictionary = {}
## O mapa de constantes de cada script lido, uma vez cada. Cinco checagens pedem o mesmo
## `AMOSTRAS_POR_PASSO` e cada leitura é um `load()` do script.
var _mapas: Dictionary = {}
## O par reprodutível vive numa chave própria: a pergunta é o **par**, e guardar só uma das pontas
## seria comparar um número contra a memória.
var _reprod: Dictionary = {}
## Os três habitats que a checagem 4 exige, colhidos numa passada só (uma sonda por coluna). O nome é
## diferente do da função que o preenche de propósito: `var` e `func` com a mesma letra não compilam.
var _habit_colhido: Dictionary = {}
## O corpo de cada script lido, sem as linhas de comentário, uma vez cada. A checagem 16 julga **chamada**
## no desenhador, e dois dos scripts que ela abre têm o nome velho escrito de propósito na prosa que explica
## o conserto — ler o arquivo cru faria a cláusula vermelha na árvore boa.
var _corpus: Dictionary = {}


func _initialize() -> void:
	_started_us = Time.get_ticks_usec()
	_mouse_mode = Input.mouse_mode
	# Sem await: o encerramento roda mesmo se um passo abortar por erro.
	_run.call_deferred()
	_finish.call_deferred()


func _run() -> void:
	for test_name: StringName in TESTS:
		if call(test_name) == true:
			_completed += 1
		else:
			print("VERMELHO %s nao devolveu true" % test_name)


func _check(ok: bool, label: String, detail: String = "") -> bool:
	_checks += 1
	print("%s %s %s" % ["OK" if ok else "FALHA", label, detail])
	if not ok:
		_failures += 1
	return ok


# --------------------------------------------------------------------- abertura

func _test_setup() -> bool:
	var safe_args: bool = true
	for arg: String in OS.get_cmdline_user_args():
		safe_args = safe_args and not arg.begins_with("--tick-journal=")
	if not _check(safe_args, "runner sem --tick-journal externo",
			"args=%s" % str(OS.get_cmdline_user_args())):
		return false
	_main = MAIN_SCENE.instantiate() as Main
	if not _check(_main != null, "instanciar unica main.tscn real"):
		return false
	# Desabilitar antes de entrar na árvore impede físicas e remalharia por quadro: o que este gate
	# corre é passo a passo, pelo corpo real de `step()`/`frame()`, nunca por sorte de frame do harness.
	_main.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(_main)
	_world = _main.world
	var v: Variant = _main.vegetation
	var f: Variant = _main.vegetation_fx
	if not _check(_main.is_node_ready() and _world != null and v != null and f != null,
			"boot real montou campo e desenhador",
			"veg=%s fx=%s tick=%d" % [str(v != null), str(f != null),
				_main.clock.tick if _main.clock != null else -1]):
		return false
	_stage = Node3D.new()
	_stage.name = "PalcoVegetacaoViva30"
	root.add_child(_stage)
	# O contrato de nomes conferido **no objeto que a sessão montou**, e não num script carregado à
	# parte: a peça que o jogo ergue é a que tem de expor as bocas, e um script órfão verde não
	# provaria nada do que chega ao jogador.
	var nv: int = _names_in(v, VEG_METHODS)
	var nf: int = _names_in(f, FX_METHODS)
	if not _check(ResourceLoader.exists(VEG_PATH, "GDScript")
			and ResourceLoader.exists(FX_PATH, "GDScript")
			and nv == VEG_METHODS.size() and nf == FX_METHODS.size(),
			"estado e desenhador expoe o contrato por nome",
			"estado=%d/%d desenhador=%d/%d" % [nv, VEG_METHODS.size(), nf, FX_METHODS.size()]):
		return false
	_world.block_changed.connect(_on_block)
	# A terceira leitora do sinal em `src/`: fila de gravidade (`block_update_queue.gd:35`),
	# escoamento (`water_sim.gd:232`) e este campo. Contar **quem está inscrito**, e não só o tamanho da
	# lista, é o que impede a checagem 12 de passar por uma conexão que nunca ouviu a lavra.
	var conns: Array = _world.get_signal_connection_list("block_changed")
	var na_veg: int = 0
	for c: Dictionary in conns:
		if c["callable"].get_object() == v:
			na_veg += 1
	return _check(_world.has_signal("block_changed") and na_veg == 1 and conns.size() >= 3,
		"block_changed tem o campo como terceira leitora",
		"conexoes=%d na_vegetacao=%d" % [conns.size(), na_veg])


func _on_block(pos: Vector3i, prev: int, now: int) -> void:
	_log.append([pos, prev, now])


# ------------------------------------------------------------------------- gate

## 1 — as consts do estado existem por nome e valem números plausíveis. A sétima é do mesher e não
## deste gate: entra como testemunha de que o orçamento de 8 000 µs mora na árvore onde o desenhador
## roda, porque o #204 é justamente a frase "esse teto não cobre instancing".
func _test_consts_tem_nome() -> bool:
	var cm: Dictionary = _mapa(VEG_PATH)
	var out: String = ""
	var positivos: int = 0
	for n: String in VEG_CONSTS:
		var v = cm.get(n, null)
		out += "%s=%s " % [n, str(v) if v != null else "AUSENTE"]
		if (v is int or v is float) and int(v) > 0:
			positivos += 1
	return _check(_const_count(VEG_PATH, VEG_CONSTS) == VEG_CONSTS.size()
			and positivos == VEG_CONSTS.size()
			and _mapa(WORLD_PATH).has("MESH_FRAME_BUDGET_US"),
			"consts do estado tem nome e valor",
			"%sMESH_FRAME_BUDGET_US=%d" % [out, _int_do(WORLD_PATH, "MESH_FRAME_BUDGET_US")])


## 2 — dois mundos da mesma semente, dois campos independentes, mesmo censo. É a promessa do
## `_rng.seed = world.gen.world_seed` lida como número: a semente decide **geração** e este item é o
## que responde se ela decide **vida** também.
func _test_campo_reprodutivel() -> bool:
	if _reprod.is_empty():
		var a: Dictionary = _novo_campo("reprod_a", true, 0)
		var b: Dictionary = _novo_campo("reprod_b", true, 0)
		_campos["reprod_a"] = a
		_campos["reprod_b"] = b
		if a.is_empty() or b.is_empty():
			_reprod = {"falha": true}
		else:
			var ca: Array = a["veg"].call("census")
			var cb: Array = b["veg"].call("census")
			var divergentes: int = 0
			var k: int = 0
			while k < ca.size() or k < cb.size():
				var va: int = int(ca[k]) if k < ca.size() else -1
				var vb: int = int(cb[k]) if k < cb.size() else -1
				if va != vb:
					divergentes += 1
				k += 1
			_reprod = {"falha": false, "semente": Main.SEED, "a": ca, "b": cb, "d": divergentes}
	if bool(_reprod.get("falha", true)):
		return _check(false, "campo reprodutivel pela semente", _signature("campo de prova ausente"))
	return _check(int(_reprod["d"]) == 0 and (_reprod["a"] as Array).size() > 0,
		"campo reprodutivel pela semente",
		"semente=%d censo_a=%s censo_b=%s divergentes=%d" % [
			int(_reprod["semente"]), str(_reprod["a"]), str(_reprod["b"]), int(_reprod["d"])])


## 3 — o boot planta por **cota**, não por varredura: as três chaves do retorno, os dois tetos, e a
## conta de leituras do passo provando que nenhuma passada de 16 384 colunas acontece dentro do `step`.
func _test_boot_por_cota() -> bool:
	var h: Dictionary = _campo("vida")
	if h.is_empty():
		return _check(false, "boot planta por cota e nao varre", _signature("campo de prova ausente"))
	var veg: Variant = h["veg"]
	var r: Dictionary = h["boot"]
	var varridas: int = int(r.get("varridas", -1))
	var postas: int = int(r.get("postas", -1))
	var cota: int = _int_do(VEG_PATH, "BOOT_PLANTAS")
	var amostras: int = _int_do(VEG_PATH, "AMOSTRAS_POR_PASSO")
	var mudancas: int = _int_do(VEG_PATH, "MUDANCAS_POR_PASSO")
	var colunas: int = int(veg.call("grid_w")) * int(veg.call("grid_h"))
	# O teto é **derivado** das consts lidas: cada amostra lê no máximo duas colunas, a fila de
	# distúrbio lê no máximo `MUDANCAS_POR_PASSO`, e cada coluna custa o pior do #206 **mais** as três
	# perguntas de vizinho (duas de `VIZINHOS` consultas e uma de `VIZINHOS × JANELA_SOMBRA`, lida por nome
	# exatamente para o teto encolher junto se a janela de sombra for cortada). A grandeza é por **passo**,
	# e a comparação é com a média do passo: conferir o total de duzentos passos contra o budget de um é o
	# verde pelo motivo errado — a régua passaria com o teto 200× maior.
	var janela: int = _int_do(VEG_PATH, "JANELA_SOMBRA")
	var pior_col: int = PIOR_LEITURAS_NO_AMBIENTE + VIZINHOS * (2 + maxi(janela, 0))
	var teto_leituras: int = (amostras * LEITURAS_POR_AMOSTRA + mudancas) * pior_col
	var leituras: int = int(h["leituras"])
	var por_passo: float = float(leituras) / float(PASSOS_VIDA)
	return _check(r.has("varridas") and r.has("postas") and r.has("teto")
			and varridas > 0 and varridas <= _int_do(VEG_PATH, "BOOT_VARRIDURAS")
			and postas > 0 and postas <= cota and int(r.get("teto", -1)) == cota
			and leituras > 0 and por_passo <= float(teto_leituras) and por_passo < float(colunas),
			"boot planta por cota e nao varre",
			"varridas=%d postas=%d teto=%d cota_lida=%d | passos=%d leituras=%d por_passo=%.1f " % [
				varridas, postas, int(r.get("teto", -1)), cota, PASSOS_VIDA, leituras, por_passo]
			+ "teto_leituras=%d colunas=%d amostras_por_passo=%d pior_col=%d (ambiente=%d + %d x (2+%d))" % [
				teto_leituras, colunas, amostras, pior_col, PIOR_LEITURAS_NO_AMBIENTE, VIZINHOS, janela])


## 4 — aptidão julga a coluna **lida**, não a última visitada. Dois fatos de habitat opostos — uma
## coluna molhada e uma seca abaixo do piso de umidade da espécie — têm de devolver recusas de motivos
## **diferentes**, e o terceiro braço é o pilar: a altura que manda é a do chão **descido**, que é a
## autoridade nomeada no #206.
func _test_aptidao_le_o_ambiente() -> bool:
	var hb: Dictionary = _habitats()
	if hb.is_empty():
		return _check(false, "aptidao le o ambiente da coluna", _signature("campos de prova ausentes"))
	var mot_a: String = String(hb.get("motivo_molhada", ""))
	var mot_b: String = String(hb.get("motivo_seca", ""))
	var delta: int = int(hb.get("altura_pilar", -1)) - int(hb.get("chao_pilar", -1))
	# Testemunha impressa, não asserção: quantos **motivos diferentes** os dois fatos de habitat
	# produziram. Duas linhas com a mesma letra é o que a checagem recusa, e o número diz isso sem
	# laço.
	var distintos: int = int(not mot_a.is_empty()) + int(not mot_b.is_empty() and mot_b != mot_a)
	return _check(not mot_a.is_empty() and not mot_b.is_empty() and mot_a != mot_b
			and int(hb.get("umid_molhada", -1)) != int(hb.get("umid_seca", -1))
			and delta > 0,
			"aptidao le o ambiente da coluna",
			"recusa_molhada=%s recusa_seca=%s motivos_unicos=%d umid=%d_vs_%d | " % [
				mot_a if not mot_a.is_empty() else "-",
				mot_b if not mot_b.is_empty() else "-", distintos,
				int(hb.get("umid_molhada", -1)), int(hb.get("umid_seca", -1))]
			+ "chao_descido=%d surface_height=%d delta=%d" % [
				int(hb.get("chao_pilar", -1)), int(hb.get("altura_pilar", -1)), delta])


## 5 — nenhuma recusa é anônima: os **dez** baldes têm testemunha depois do boot e de duzentos passos,
## a conta fecha com a dimensão do vetor e as amostras vazias cabem nas amostradas. Um balde em zero é
## o mesmo defeito da testemunha-constante (#44): a régua que passa porque não pode falhar.
func _test_recusa_nomeia_tudo() -> bool:
	var h: Dictionary = _campo("vida")
	if h.is_empty():
		return _check(false, "recusa nomeia toda amostra", _signature("campo de prova ausente"))
	var veg: Variant = h["veg"]
	var rec: Array = veg.call("recusas")
	var sp_count: int = _int_do(VEG_PATH, "SP_COUNT")
	var rec_count: int = _int_do(VEG_PATH, "REC_COUNT")
	var soma: int = 0
	var vivos: int = 0
	var out: String = ""
	for k: int in rec_count:
		var linha: int = 0
		for sp: int in sp_count:
			var idx: int = k * sp_count + sp
			if idx < rec.size():
				linha += int(rec[idx])
		soma += linha
		if linha > 0:
			vivos += 1
		out += "%s=%d " % [_motivo_nome(k), linha]
	var st: Dictionary = veg.call("stats")
	var amostradas: int = int(st.get("amostradas", -1))
	var vazias: int = int(st.get("amostras_vazias", -1))
	return _check(rec.size() == rec_count * sp_count and vivos == rec_count
			and soma > 0 and amostradas > 0 and vazias >= 0 and vazias <= amostradas,
			"recusa nomeia toda amostra",
			"buckets=%d/%d motivos_com_testemunha=%d/%d somatorio=%d amostradas=%d vazias=%d | %s" % [
				rec.size(), rec_count * sp_count, vivos, rec_count, soma, amostradas, vazias, out])


## 6 — nada nasce por decreto: um campo **sem nenhum adulto** não ganha uma planta em trezentos passos,
## e a recusa que segura isso é a de pai. O segundo braço sai na mesma linha porque a asserção sozinha
## não distingue "a semente exige pai" de "o campo está morto": no campo com boot nasceram milhares.
func _test_semente_exige_adulto() -> bool:
	var h: Dictionary = _campo("semente")
	var vid: Dictionary = _campo("vida")
	if h.is_empty() or vid.is_empty():
		return _check(false, "semente exige adulto vizinho", _signature("campo de prova ausente"))
	var veg: Variant = h["veg"]
	var rec: Array = veg.call("recusas")
	var sp_count: int = _int_do(VEG_PATH, "SP_COUNT")
	var sem_pai: int = _int_do(VEG_PATH, "REC_SEM_PAI")
	var linha: int = 0
	if sem_pai >= 0:
		for sp: int in sp_count:
			var idx: int = sem_pai * sp_count + sp
			if idx < rec.size():
				linha += int(rec[idx])
	var st: Dictionary = veg.call("stats")
	var st_v: Dictionary = vid["veg"].call("stats")
	return _check(int(st.get("nascidas", -1)) == 0 and int(st.get("vivas", -1)) == 0
			and linha > 0 and int(st_v.get("nascidas", -1)) > 0,
			"semente exige adulto vizinho",
			"passos=%d colunas_sem_pai=%d nascidas_sem_adulto=%d vivas=%d | nascidas_com_adulto=%d" % [
				PASSOS_SEMENTE, linha, int(st.get("nascidas", -1)), int(st.get("vivas", -1)),
				int(st_v.get("nascidas", -1))])


## 7 — o desenhador roda doze frames na sessão real e **nenhum voxel se move**: a cláusula "só visual"
## do dono, com a malharia como testemunha. O par `instancias` sai ao lado justamente porque o
## triângulo é a régua que **não** vê a instância — é o #204 com número impresso.
func _test_desenhador_nao_escreve_o_mundo() -> bool:
	if not _session_ok() or _main.vegetation == null or _main.vegetation_fx == null:
		return _check(false, "desenhador nao escreve o mundo", _signature("fx ausente na sessao"))
	var veg: Variant = _main.vegetation
	var fx: Variant = _main.vegetation_fx
	var e0: int = _world.edits.size()
	var p0: int = _world.pending_meshes()
	var t0: int = _world.triangle_count()
	var f0: int = int(fx.call("diagnostics").get("frames", -1))
	for k: int in FRAMES_FX:
		veg.call("step", 0.05)
		fx.call("frame")
	var d: Dictionary = fx.call("diagnostics")
	var e1: int = _world.edits.size()
	var p1: int = _world.pending_meshes()
	var t1: int = _world.triangle_count()
	return _check(e0 == e1 and p0 == p1 and t0 == t1 and t0 > 0
			and int(d.get("frames", -1)) == f0 + FRAMES_FX,
			"desenhador nao escreve o mundo",
			"edits=%d->%d pending_meshes=%d->%d triangles=%d->%d | instancias=%d frames=%d+%d" % [
				e0, e1, p0, p1, t0, t1, int(d.get("instancias", -1)), f0, FRAMES_FX])


## 8 — a cláusula de versão do §6, com o literal dele: o campo anda, a porta do pastagem é chamada, e o
## mundo não vê nada. `canais` é a testemunha de que o Éter não foi tocado; `mortas_pastos == pastos` é
## a de que a colheita mexeu **só** no estado da planta — e é o slot novo do `_mortas` deixando de ser
## IndexError em runtime.
func _test_vegetacao_nao_escreve_o_mundo() -> bool:
	if not _session_ok() or _main.vegetation == null:
		return _check(false, "vegetacao nao escreve o mundo", _signature("campo ausente na sessao"))
	var veg: Variant = _main.vegetation
	var e0: int = _world.edits.size()
	var em0: int = _log.size()
	var antes: int = int(veg.call("live_total"))
	var w: int = int(veg.call("grid_w"))
	var alvos: Array[int] = []
	for k: int in 4:
		var i: int = _coluna_viva(veg, k)
		if i >= 0:
			alvos.append(i)
	var pastos: int = 0
	for i: int in alvos:
		if int(veg.call("colher", i % w, i / w, _colher_src())) > _nada():
			pastos += 1
	for k: int in 40:
		veg.call("step", 0.05)
	var st: Dictionary = veg.call("stats")
	return _check(_world.edits.size() == e0 and _log.size() == em0
			and pastos == alvos.size() and pastos > 0
			and int(st.get("mortas_pastos", -1)) == pastos
			and int(st.get("colhidas", -1)) == pastos
			and int(st.get("colher_fora_de_faixa", -1)) == 0
			and AetherField.Channel.COUNT == 3,
			"vegetacao nao escreve o mundo",
			"edits_na_janela=%d emissoes=%d pastos=%d viva_antes=%d viva_depois=%d canais=%d" % [
				_world.edits.size() - e0, _log.size() - em0, pastos, antes,
				int(st.get("vivas", -1)), AetherField.Channel.COUNT])


## 9 — o teto de instâncias existe, é lido por nome e nenhuma espécie passa dele. O custo é **colhido**
## contra a janela de travada e não asserido: #204 é a frase de que o orçamento da malharia não cobre
## `set_instance_transform`, e a casa não fecha gate com régua emprestada.
func _test_instancias_tem_teto() -> bool:
	if not _session_ok() or _main.vegetation_fx == null:
		return _check(false, "instancias tem teto e numero", _signature("fx ausente na sessao"))
	var fx: Variant = _main.vegetation_fx
	var d: Dictionary = fx.call("diagnostics")
	# A cota é lida como **vetor** desde que os dez pools têm tamanhos diferentes (§9 da pauta 33): um
	# escalar não responde a pergunta que a checagem faz — *esta* espécie cabe? O cast único sobre
	# `PackedInt32Array` devolve null (#44 da casa, a régua que passa porque a leitura nunca aconteceu),
	# por isso a confereência é por `is` e o tamanho contra os pools **antes** de indexar.
	var tv: Variant = fx.call("tetos")
	var tetos: PackedInt32Array = tv if tv is PackedInt32Array else PackedInt32Array()
	var soma_lida: int = int(fx.call("teto_soma"))
	# O número de pools é a decisão **do desenhador** (`ESP_DECEN`), não `SP_COUNT - 1` re-derivado
	# daqui: se a perna decidir que uma espécie não tem corpo, a checagem tem de contar os pools que
	# existem e não os que eu supposei.
	var pools: int = _const_size(FX_PATH, "ESP_DECEN")
	var dentro: bool = pools > 0 and tetos.size() == pools
	var soma_tetos: int = 0
	var out: String = ""
	for k: int in pools:
		var n: int = int(fx.call("instances_of", k))
		var teto_k: int = tetos[k] if k < tetos.size() else -1
		if teto_k <= 0 or n > teto_k:
			dentro = false
		soma_tetos += teto_k
		out += "%s=%d/%d " % [_sp_nome(int(fx.call("species_of", k))), n, teto_k]
	var pior: int = int(d.get("pior_us", -1))
	# `instancias_totais` é **método** do desenhador (a soma dos pools), e chave nenhuma do
	# `diagnostics()` com esse nome existe — asserir a chave seria assar um -1 que nunca foi pedido.
	var totais: int = int(fx.call("instancias_totais"))
	var soma_pools: int = 0
	for k: int in pools:
		soma_pools += int(fx.call("instances_of", k))
	return _check(dentro and soma_tetos > 0 and soma_lida == soma_tetos
			and _keys_in(d, FX_STATS) == FX_STATS.size()
			and int(d.get("instancias", -1)) > 0 and int(d.get("transform_escritos", -1)) > 0
			and int(d.get("alem_teto", -1)) == 0 and totais > 0 and totais == soma_pools
			and totais == int(d.get("instancias", -1)),
			"instancias tem teto e numero",
			"pools=%d tetos=%s teto_soma_lido=%d teto_soma_publicado=%d instancias=%d/%d escritos=%d alem_teto=%d | %s" % [
				pools, str(tetos), soma_lida, int(d.get("teto_soma", -1)),
				int(d.get("instancias", -1)), totais,
				int(d.get("transform_escritos", -1)), int(d.get("alem_teto", -1)), out]
			+ "pior_us=%d us_por_quadro=%.1f janela_us=%d (colhido, nao asserido)" % [
				pior, float(d.get("us_por_quadro", -1.0)), HITCH_WINDOW_US])


## 10 — a espécie em zero tem de sair **com a causa nomeada**: a sonda achou `samambaia=0` no boot e
## depois de 60 s com `vivas=6220` e não conseguiu dizer por quê, porque o vetor agregava por motivo
## sobre as quatro espécies (#205). É a dimensão motivo × espécie que responde.
##
## A varredura é das **dez espécies**, não só da samambaia, desde que a tabela passou a onze. O motivo é
## o mesmo que exige a `ORDEM_APTIDAO` no estado: se a régua assentir apenas para uma planta, as outras
## nove voltam ao zero silencioso que a ordem combate, e o gate fica verde com seis espécies que nunca
## existiram (**#44** com o rosto de censo). Cada espécie precisa de censo **> 0** ou de recusa líder
## **nomeada > 0**, e o `-1` de chave ausente em `stats()` não conta como testemunha de nada.
func _test_censo_por_especie() -> bool:
	var h: Dictionary = _campo("vida")
	if h.is_empty():
		return _check(false, "censo por especie tem testemunha", _signature("campo de prova ausente"))
	var veg: Variant = h["veg"]
	var rec: Array = veg.call("recusas")
	var sp_count: int = _int_do(VEG_PATH, "SP_COUNT")
	var rec_count: int = _int_do(VEG_PATH, "REC_COUNT")
	var st: Dictionary = veg.call("stats")
	# O índice da espécie vem do **estado**, lido por nome: a sonda perguntou pelo zero da samambaia e o
	# `2` re-digitado aqui continuaria verde se a tabela de espécies fosse reordenada, respondendo então
	# pela recusa líder de outra planta.
	var sp_sam: int = _int_do(VEG_PATH, "V_SAMAMBAIA")
	var nomes_ok: bool = sp_count > 1 and _const_size(VEG_PATH, "SP_NOMES") == sp_count
	var com_testemunha: int = 0
	var sem_testemunha: String = ""
	var prosa: String = ""
	if nomes_ok:
		for sp: int in range(1, sp_count):
			var nome: String = _sp_nome(sp)
			var n: int = int(st.get(nome, -1))
			var lider: Array = veg.call("recusa_lider", sp)
			var motivo: String = String(lider[0]) if lider.size() == 2 else ""
			var qtd: int = int(lider[1]) if lider.size() == 2 else -1
			if n > 0 or (n == 0 and not motivo.is_empty() and qtd > 0):
				com_testemunha += 1
			else:
				sem_testemunha += "%s(n=%d,lider=%s=%d) " % [
					nome, n, motivo if not motivo.is_empty() else "-", qtd]
			prosa += "%s=%d%s " % [nome, n,
				("/" + motivo + "=" + str(qtd)) if n == 0 else ""]
	return _check(rec.size() == rec_count * sp_count and nomes_ok and sp_sam >= 0
			and int(st.get("samambaia", -1)) >= 0 and com_testemunha == sp_count - 1,
			"censo por especie tem testemunha",
			"buckets=%d/%d especies=%d com_testemunha=%d/%d | idx_samambaia=%d | %s| sem_testemunha=%s" % [
				rec.size(), rec_count * sp_count, sp_count, com_testemunha, sp_count - 1, sp_sam,
				prosa, sem_testemunha if not sem_testemunha.is_empty() else "-"])


## 11 — a folha "morrer" nunca correu: 1 200 passos de campo vivo deram as três causas em zero. Esta
## checagem envelhece o campo pelo **relógio dele** — `VIDA_PASSOS` lido por nome, mais a folga de
## quatro períodos de amostragem — e exige `mortas_idade >= 1` com a idade **lida** ao lado, porque o
## padrão da casa é não montar premissa escrevendo campo na mão.
func _test_morrer_tem_testemunha() -> bool:
	var h: Dictionary = _campo("velho")
	if h.is_empty():
		return _check(false, "morrer tem testemunha", _signature("campo velho ausente"))
	var veg: Variant = h["veg"]
	var st: Dictionary = veg.call("stats")
	var n: int = int(veg.call("grid_w")) * int(veg.call("grid_h"))
	var w: int = int(veg.call("grid_w"))
	var idade: int = 0
	for i: int in n:
		if int(veg.call("species_at", i)) > _nada():
			idade = maxi(idade, int(veg.call("age_at", i)))
	return _check(int(st.get("mortas_idade", -1)) >= 1
			and int(st.get("passos", -1)) >= int(h.get("alvo", 1 << 30)) and idade > 0,
			"morrer tem testemunha",
			"passos=%d alvo=%d vida_minima=%d folga=%d | mortas_idade=%d mortas_seca=%d " % [
				int(st.get("passos", -1)), int(h.get("alvo", -1)), int(h.get("vida", -1)),
				int(h.get("folga", -1)), int(st.get("mortas_idade", -1)),
				int(st.get("mortas_seca", -1))]
			+ "idade_lida=%d vivas=%d ms=%.0f" % [
				idade, int(st.get("vivas", -1)), float(h.get("ms", -1.0))])


## 12 — o distúrbio tem de **matar a coluna**, e a sonda deixou isso sem testemunha: `set_block(AIR)` no
## topo de uma coluna plantada deu `especie_antes=3 depois=3 mortas_disturbio=0`. O braço aqui é o da
## lavra do jogador — o voxel **onde a planta pisa**, lido de `ground_at()` e não de `surface_height()`
## — e a linha imprime a testemunha inteira (o y cavado, as duas alturas, a fila) para o vermelho se
## atribuir sozinho, que é o que a sonda não pôde fazer com `especie_antes=3 depois=3`.
func _test_disturbio_mata_a_coluna() -> bool:
	var h: Dictionary = _campo("vida")
	if h.is_empty():
		return _check(false, "disturbio mata a coluna", _signature("campo de prova ausente"))
	var veg: Variant = h["veg"]
	var w: VoxelWorld = h["world"]
	var grid_w: int = int(veg.call("grid_w"))
	var n: int = grid_w * int(veg.call("grid_h"))
	var achada: int = -1
	var i: int = 0
	while i < n and achada < 0:
		if int(veg.call("species_at", i)) > _nada():
			var cx: int = i % grid_w
			var cz: int = i / grid_w
			var s: Dictionary = veg.call("sonda", cx, cz)
			if not bool(s.get("molhada", true)):
				achada = i
		i += 1
	if achada < 0:
		return _check(false, "disturbio mata a coluna",
			_signature("nenhuma coluna viva em chao seco nos %d primeiros indices" % n))
	var x: int = achada % grid_w
	var z: int = achada / grid_w
	var y: int = int(veg.call("ground_at", achada))
	var antes: int = int(veg.call("species_at", achada))
	var st0: Dictionary = veg.call("stats")
	var altura_antes: int = w.surface_height(x, z)
	var cavou: bool = w.set_block(Vector3i(x, y, z), AIR)
	veg.call("step", 0.05)
	var st1: Dictionary = veg.call("stats")
	return _check(cavou and y > 0 and antes > _nada()
			and int(veg.call("species_at", achada)) == _nada()
			and int(st1.get("mortas_disturbio", -1)) > int(st0.get("mortas_disturbio", -1)),
			"disturbio mata a coluna",
			"cavou=%s col=%d,%d y=%d altura_antes=%d altura_depois=%d especie_antes=%d depois=%d " % [
				str(cavou), x, z, y, altura_antes, w.surface_height(x, z), antes,
				int(veg.call("species_at", achada))]
			+ "mortas_disturbio=%d->%d due=%d->%d" % [
				int(st0.get("mortas_disturbio", -1)), int(st1.get("mortas_disturbio", -1)),
				int(st0.get("due", -1)), int(st1.get("due", -1))])


## 13 — o pop-in do dono (2026-12-02: "ta com popins, bug visual depois que foi mexido nisso"). A causa é
## uma linha: escrever `MultiMesh.instance_count` **descarta** os transform já gravados, então um quadro
## que realoca o pool desenha corpo onde ninguém escreveu nada. Medido em janela com o `MultiMesh` real
## (`.tools/_pop30_view.gd`, braço `nada`, log `.tools/_pop30_run4.log`): `contagem=757 bons=1 nulos=756`
## — setecentos e cinquenta e seis vagas com transform riscado — e o mesmo braço com o `frame()` fora do
## ar (`congela`) devolve `frac_mudou=0.0117` contra os **1.0000** do `nada`: o quadro inteiro tremendo é
## a escrita, não o mundo.
##
## Headless **aplica e lê as duas contagens** do `MultiMesh` e **não lê transform nenhum**: medido em
## `.tools/_mm_headless_probe.gd`, `P3 escrito_10 lido=10`, `P5 visible_escrito_4 lido=4` e `P4
## transform_escrito_ogravado iguais=false origin=(0.0, 0.0, 0.0)`. (Esta folha dizia o contrário — que
## `instance_count` não valia sem janela — e a régua errada estava no meu próprio instrumento: a sonda
## tinha perdido a linha que escreve a capacidade. Corrigida aqui com o probe na mesa.) Por isso a
## checagem não pergunta "o transform é este?" — pergunta as testemunhas que o desenhador publica e o
## número que a casa nunca teve: quantos corpos vivos uma realocação deixou sem re-escrita **num quadro**.
##
## As cláusulas não são redundantes de propósito. `realocacoes == 0` é a promessa; `capacidade == teto`
## é o modo como ela é cumprida — o pool nasce no `TETOS[k]` da espécie e nunca é reescrito, o que também
## fecha a cláusula `alem_teto == 0` da checagem 9 sem comprá-la com memória; `reescritos >=
## vivos_na_realocacao` é o contrato de quem realocar **de fato** (paga com o pool inteiro); `desenhadas
## == viva` por pool é o que impede a cena ficar muda outra vez — o `visible_instance_count` é a única
## peça que decide o que o quadro mostra depois do congelamento da capacidade, e o `P6
## apos_encolher_2 cap=2 visible=4` do probe diz que o engine não corta essa contagem sozinho;
## `deficit_pior_quadro == 0` é a régua do instante, que a soma da janela esconde; e `quadros_com_escrita
## > 0` é a não-vacuidade — janela em que nada foi escrito não julga nada, que é o #44 da família.
##
## As cláusulas têm testemunha de mutação, cada uma com o log na mesa: o vermelho do `instance_count` no
## caminho quente é o do commit anterior (`_pop30_gate_red2.log`: `realocacoes=80`, `cap=[779, 5, 1024,
## 1043]`, `des=[-1, -1, -1, -1]`) e o da contagem desenhada nunca publicada é `_pop30_gate_mutanteB2.log`
## (`realocacoes=0`, `cap=[4096 × 4]`, `des=[0, 0, 0, 0]` contra `vivos=2553->2851`) — ou seja, `cap_ok`,
## `re == 0` e `dessinc == 0` mordem três coisas diferentes, e a cena muda tem testemunha.
func _test_quadro_de_realocacao_escreve_o_pool_inteiro() -> bool:
	if not _session_ok() or _main.vegetation == null or _main.vegetation_fx == null:
		return _check(false, "quadro de realocacao reescreve o pool",
			_signature("fx ausente na sessao"))
	var veg: Variant = _main.vegetation
	var fx: Variant = _main.vegetation_fx
	var pools: int = _const_size(FX_PATH, "ESP_DECEN")
	# A capacidade esperada é **por pool** desde os dez corpos da pauta 33: com cotas de 32 a 6 400, um
	# escalar diria "capacidade errada" em nove dos dez pools de propósito. O `-1` de índice fora do
	# vetor nunca casa com uma capacidade real, então a régua morde vermelha em vez de ler torto.
	var tv: Variant = fx.call("tetos")
	var tetos: PackedInt32Array = tv if tv is PackedInt32Array else PackedInt32Array()
	var d0: Dictionary = fx.call("diagnostics")
	var tem_chaves: bool = d0.has("capacidade") and d0.has("desenhadas") and d0.has("realocacoes") \
		and d0.has("reescritos_de_realocacao") and d0.has("vivos_na_realocacao") \
		and d0.has("deficit_pior_quadro")
	var re0: int = int(d0.get("realocacoes", -1))
	var rw0: int = int(d0.get("reescritos_de_realocacao", -1))
	var vv0: int = int(d0.get("vivos_na_realocacao", -1))
	var vivos0: int = int(fx.call("instancias_totais"))
	var cap_ok: bool = pools > 0
	var dessinc: int = 0
	var escritos: int = 0
	var quadros_escritos: int = 0
	var deficit_pior: int = 0
	var re: int = 0
	var rw: int = 0
	var vv: int = 0
	var deficit_lido: int = 0
	var cap_ult: Variant = null
	var des_ult: Variant = null
	var vv_p: int = vv0
	var rw_p: int = rw0
	for f: int in FRAMES_POP:
		veg.call("step", 0.05)
		var n_esc: int = int(fx.call("frame"))
		escritos += n_esc
		if n_esc > 0:
			quadros_escritos += 1
		var d: Dictionary = fx.call("diagnostics")
		cap_ult = d.get("capacidade", null)
		des_ult = d.get("desenhadas", null)
		if not (cap_ult is PackedInt32Array) or not (des_ult is PackedInt32Array) \
				or (cap_ult as PackedInt32Array).size() != pools:
			cap_ok = false
			continue
		re = int(d.get("realocacoes", -1)) - re0
		rw = int(d.get("reescritos_de_realocacao", -1)) - rw0
		vv = int(d.get("vivos_na_realocacao", -1)) - vv0
		deficit_lido = maxi(deficit_lido, int(d.get("deficit_pior_quadro", -1)))
		# O déficit do **quadro**, lido como diferença das duas somas: é o que a janela acumulada esconde.
		var v_v: int = int(d.get("vivos_na_realocacao", -1))
		var v_w: int = int(d.get("reescritos_de_realocacao", -1))
		deficit_pior = maxi(deficit_pior, (v_v - vv_p) - (v_w - rw_p))
		vv_p = v_v
		rw_p = v_w
		for k: int in pools:
			var c: int = (cap_ult as PackedInt32Array)[k]
			var s: int = (des_ult as PackedInt32Array)[k]
			var viva: int = int(fx.call("instances_of", k))
			# A capacidade nasce no teto **da espécie** e mora lá: um pool abaixo da sua cota é realocação
			# (o pop-in desta checagem) e acima dela seria a cláusula `alem_teto == 0` da checagem 9
			# comprada com memória nova. Os dois lados se fecham na mesma igualdade.
			if c != (tetos[k] if k < tetos.size() else -1):
				cap_ok = false
			# `-1` é "todas" no engine e **não** é o que o desenhador deve publicar: quem deixa o
			# `visible_instance_count` em -1 está dizendo que desenha tudo num quadro que riscou o pool.
			if s != viva:
				dessinc += 1
	return _check(tem_chaves and cap_ok and re == 0 and rw >= vv and dessinc == 0
			and deficit_lido == 0 and deficit_pior == deficit_lido
			and escritos > 0 and quadros_escritos > 0,
			"quadro de realocacao reescreve o pool",
			"pools=%d janela=%d | realocacoes=%d riscados=%d reescritos=%d deficit_pior_quadro=%d " % [
				pools, FRAMES_POP, re, vv, rw, deficit_lido]
			+ "deficit_da_janela=%d | escritos=%d quadros_com_escrita=%d vivos=%d->%d | " % [
				deficit_pior, escritos, quadros_escritos, vivos0, int(fx.call("instancias_totais"))]
			+ "cap=%s des=%s tetos=%s chaves=%s" % [
				str(cap_ult), str(des_ult), str(tetos), str(tem_chaves)])


## 14 — a idade do boot vem do **tempo do mundo**, no pedido do dono de 2026-12-02: *"dependendo do tempo
## de mapa ou que o jogo considerar ele ja nascer com x tamnho pra estimar idade dele"*. Três braços, cada
## um com o defeito que ele recusa:
##
## - **carimbo** (`TICK_CARIMBO` = 300 passos de mundo, zero `step`): nenhum pé pode ter idade acima do
##   tick — é o teto que a emenda do **#259** escreveu em prosa e nenhum número conferia;
## - **maduro** (`TICK_VELHO` = 10 568, também com zero passo): a idade **acompanha** o tick. Sem este
##   braço o teto de cima fica verde sob a fórmula do §6 da pauta 33, que dividia o tick pela cadência de
##   amostragem e dava **62** para 10 568 passos — e 62 cabe abaixo de 300. Verde pelo motivo errado é o
##   **#44**;
## - **novo** (o boot do campo `vida`, `tick 0`): o piso é `min(CRESCER_PASSOS[1..])` **lido por nome**, e é
##   ele que impede um mundo nunca vivido de nascer inteiro em broto — sem adulto não há `_espalhar`, e a
##   checagem 6 (`semente exige adulto`) voltaria vermelha por causa do carimbo.
##
## A conversão idade → estágio não é re-digitada aqui: quem a julga é o estado, e uma segunda implementação
## em número no runner é o que faria o verde sobreviver a uma mudança de regra. Esta checagem assere as
## **bordas** do carimbo, lidas coluna a coluna por `age_at()`, com a contagem de vivas ao lado — um campo
## vazio satisfaz `idade_max <= tick` sem nenhum pé plantado, que é a régua que passa por não poder falhar.
func _test_idade_carimba_o_tempo_do_mundo() -> bool:
	var novo: Dictionary = _campo("carimbo")
	var maduro: Dictionary = _campo("maduro")
	var vida: Dictionary = _campo("vida")
	if novo.is_empty() or maduro.is_empty() or vida.is_empty():
		return _check(false, "idade do boot segue o tempo do mundo",
			_signature("campo de prova ausente"))
	var piso: int = _piso_de_crescer()
	var teto_vida: int = _teto_de_vida()
	var a: Dictionary = _idade_no_campo(novo["veg"])
	var b: Dictionary = _idade_no_campo(maduro["veg"])
	var ba: Dictionary = novo["boot"]
	var bb: Dictionary = maduro["boot"]
	var bv: Dictionary = vida["boot"]
	var minima_nova: int = int(bv.get("idade_minima", -1))
	# O parâmetro **chegou** ao estado: a chave devolvida é a que foi passada. Sem esta cláusula, um
	# `_novo_campo` que chamasse `plantar_boot()` sem argumento deixaria os dois braços com tick zero e o
	# teto de 300 continuaria verde porque nenhuma planta passou dele — a testemunha-constante da régua.
	var passou: bool = int(ba.get("tick_de_mundo", -1)) == TICK_CARIMBO \
		and int(bb.get("tick_de_mundo", -1)) == TICK_VELHO
	var plantou: bool = int(ba.get("postas", -1)) > 0 and int(bb.get("postas", -1)) > 0
	return _check(piso > 0 and teto_vida > 0 and passou and plantou
			and int(a["vivas"]) > 0 and int(a["min"]) >= piso and int(a["max"]) <= TICK_CARIMBO
			and int(b["vivas"]) > 0 and int(b["max"]) >= piso and int(b["max"]) <= teto_vida
			and minima_nova >= piso,
		"idade do boot segue o tempo do mundo",
		"piso_crescer=%d teto_vida=%d | carimbo: tick=%d postas=%d vivas=%d idade=[%d..%d] " % [
			piso, teto_vida, TICK_CARIMBO, int(ba.get("postas", -1)), int(a["vivas"]),
			int(a["min"]), int(a["max"])]
		+ "maduro: tick=%d postas=%d vivas=%d idade=[%d..%d] | novo(tick 0): minima_lida=%d postas=%d" % [
			TICK_VELHO, int(bb.get("postas", -1)), int(b["vivas"]), int(b["min"]), int(b["max"]),
			minima_nova, int(bv.get("postas", -1))])


## 15 — a **ordem** da aptidão é parte da regra, e o gate não a media. Com a ordem que pousou com a 30 —
## o `range(V_CAPIM, SP_COUNT)` — o censo saiu `taipa=0 flor_amarela=0 flor_roxa=0` **verde**: a checagem
## 10 testemunha a recusa líder, e uma espécie esmagada por outra que *também passa* tem recusa líder
## **vazia** — ela passa. É o **#44** na forma de censo, e o par que o gate não via apareceu escrito nesta
## linha, correndo contra o `range` do HEAD: `taipa(passa=167 vence=0 comida_por:junco=99 capim=68)`, as
## três flores todas comidas pelo capim, o cogumelo dividido `capim=1 junco=1 samambaia=5` e
## `nenufar=3/959`. As 2 543 colunas aptas ao capim contêm inteiras as das três flores, e as 3 307 do
## junco cobrem os 99 em que a taipa escapa do capim. A sonda da pauta 33, julgando outra ordem, imputava
## as 167 inteiras ao junco — o mapa desta linha é que decide. A régua é a implicação que faltava, coluna
## a coluna no mapa inteiro: **quem passa em alguma coluna tem de vencer alguma**. As duas asserções
## separadas, porque são duas premissas diferentes e um vermelho tem de dizer qual caiu —
## `especies_com_nicho` é a regra *satisfazível* (o nicho não morreu da tabela), `esmagadas` é a *ordem*.
## O par `vence/passa` por espécie sai inteiro no log para o vermelho nomear o comedor sem re-correr a
## sonda.
func _test_ordem_da_aptidao_da_coluna() -> bool:
	var h: Dictionary = _campo("vida")
	if h.is_empty():
		return _check(false, "ordem da aptidao da coluna propria", _signature("campo de prova ausente"))
	var veg: Variant = h["veg"]
	var sp_count: int = _int_do(VEG_PATH, "SP_COUNT")
	var w: int = int(veg.call("grid_w"))
	var hh: int = int(veg.call("grid_h"))
	if sp_count < 2 or w <= 0 or hh <= 0:
		return _check(false, "ordem da aptidao da coluna propria",
				_signature("SP_COUNT=%d grid=%dx%d" % [sp_count, w, hh]))
	var passa: Array = []
	var vence: Array = []
	var comido: Array = []
	for k: int in sp_count:
		passa.append(0)
		vence.append(0)
		comido.append({})
	var colunas: int = 0
	var sem_campo: int = 0
	var t0: int = Time.get_ticks_usec()
	for z: int in hh:
		for x: int in w:
			var s: Dictionary = veg.call("sonda", x, z)
			if s.is_empty():
				continue
			colunas += 1
			if not s.has("vence"):
				sem_campo += 1
				continue
			var vencedor: String = String(s["vence"])
			var recusas: Dictionary = s.get("recusas", {})
			for sp: int in range(1, sp_count):
				var nome: String = _sp_nome(sp)
				# Chave ausente é `?`, nunca "": uma espécie fora do `recusas` significaria ordem sem a
				# espécie, e contá-la como "passa" daria vitória a ela no censo da régua.
				if String(recusas.get(nome, "?")) != "":
					continue
				passa[sp] += 1
				if vencedor == nome:
					vence[sp] += 1
				else:
					var balde: Dictionary = comido[sp]
					var quem: String = vencedor if not vencedor.is_empty() else "ninguem"
					balde[quem] = int(balde.get(quem, 0)) + 1
	var ms: float = float(Time.get_ticks_usec() - t0) / 1000.0
	var nicho: int = 0
	var esmagadas: String = ""
	var prosa: String = ""
	for sp: int in range(1, sp_count):
		if int(passa[sp]) > 0:
			nicho += 1
		prosa += "%s=%d/%d " % [_sp_nome(sp), int(vence[sp]), int(passa[sp])]
		if int(passa[sp]) > 0 and int(vence[sp]) == 0:
			var comida: String = ""
			var soma: int = 0
			for quem: String in comido[sp]:
				comida += "%s=%d " % [quem, int(comido[sp][quem])]
				soma += int(comido[sp][quem])
			# `soma` ao lado de `passa` é o que impede a linha de vermelho ser meia: se o laço de
			# contagem perdesse uma coluna apta, `comida_por` fecharia abaixo do total e o motivo nomeado
			# pareceria suficiente para um buraco que continua existindo.
			esmagadas += "%s(passa=%d vence=0 comida_soma=%d comida_por:%s) " % [
				_sp_nome(sp), int(passa[sp]), soma, comida.strip_edges()]
	return _check(colunas == w * hh and sem_campo == 0
			and nicho == sp_count - 1 and esmagadas.is_empty(),
			"ordem da aptidao da coluna propria",
			"colunas=%d/%d sem_vence=%d especies_com_nicho=%d/%d esmagadas=%s| ms=%.0f | vence/passa %s" % [
				colunas, w * hh, sem_campo, nicho, sp_count - 1,
				esmagadas if not esmagadas.is_empty() else "-", ms, prosa])


## 16 — a ninfa **não pisa um bloco**. As outras dez espécies têm chão; a folha do nenufar flutua sobre a
## lâmina, e o Y que o desenhador usava (`ground_at(i) + 1`) é o topo da **lama embaixo da água** — a folha
## nascia enterrada. O pedido do dono é o que trouxe a pergunta ("se algum bloco de terra com grama tiver
## na agua nascer outros tipos de vegitacao"), e a peça é o carimbo `base_y(i)`: o estado, que já lê o mundo
## em `_ler_ambiente`, carimba `world.water_surface_y(x, z)` para a ninfa e `topo + 1` para o solo.
##
## A checagem tem **quatro** dentes e cada um recusa um defeito diferente, porque o par inteiro é o que a
## casa chama de testemunha:
##
## - `ninfas > 0` é a não-vacuidade (**#44**): um campo sem folha satisfaz as três cláusulas seguintes sem
##   que ninguém tenha plantado ninfa nenhuma — é o mesmo buraco que a checagem 15 fechou para o censo;
## - `fora_do_plano == 0` confere o carimbo coluna a coluna contra `water_surface_y` lido **agora**, e é o
##   que pega o rascunho desalinhado: `_pôr` usa o `_e_agua` da última `_ler_ambiente`, então uma chamada
##   que lesse a vizinha antes de plantar deixaria a folha no plano de outra coluna (é exatamente a
##   premissa que o comentário de `_aptidao` nomeia para o `_e_bioma`);
## - `na_lama == 0` com a **folga** impressa ao lado é a cláusula que vermelho-ia se alguém devolver o
##   `ground_at + 1`: o plano mede `_topo + 1,13 … _topo + 1,88` numa célula de lâmina única, então a
##   folga é sempre positiva e nunca confundível com zero;
## - `solos_ok == solos` é o contrato dos outros dez pés, lido na mesma varredura: o carimbo não pode
##   mover o capim, e um campo com zero coluna de solo não julga nada (`solos > 0` ao lado).
##
## Headless **não lê transform de `MultiMesh` nenhum** (medido em `.tools/_mm_headless_probe.gd`, `P4
## iguais=false origin=(0,0,0)` — a mesma limitação que a checagem 13 contorna), então a quarta ponta —
## "o desenhador passou a usar o carimbo" — sai do **corpo** do script, não do pixels: `base_y` presente,
## `ground_at` ausente do código. Os comentários ficam fora da régua de propósito: a prosa do conserto
## nomeia o nome velho justamente para explicar por que ele sumiu. O efeito em pixels é da sonda em janela
## (§10 da pauta 33), e não desta checagem.
func _test_nenufar_pisa_o_plano_da_agua() -> bool:
	var h: Dictionary = _campo("vida")
	if h.is_empty():
		return _check(false, "nenufar pisa o plano da agua", _signature("campo de prova ausente"))
	var veg: Variant = h["veg"]
	var w: VoxelWorld = h["world"]
	var nenufar: int = _int_do(VEG_PATH, "V_NENUFAR")
	var nada: int = _nada()
	var grid_w: int = int(veg.call("grid_w"))
	var n: int = grid_w * int(veg.call("grid_h"))
	if nenufar < 0 or nada < 0 or grid_w <= 0 or n <= 0:
		return _check(false, "nenufar pisa o plano da agua",
				_signature("V_NENUFAR=%d V_NADA=%d grid=%d" % [nenufar, nada, grid_w]))
	var vivas: int = 0
	var ninfas: int = 0
	var fora_do_plano: int = 0
	var na_lama: int = 0
	var solos: int = 0
	var solos_ok: int = 0
	var folga_min: float = 0.0
	var folga_max: float = 0.0
	var pior := ""
	var censo_ninfas: int = int(veg.call("stats").get("nenufar", -1))
	for i: int in n:
		var sp: int = int(veg.call("species_at", i))
		if sp <= nada:
			continue
		vivas += 1
		var b: float = float(veg.call("base_y", i))
		var lama: float = float(veg.call("ground_at", i)) + 1.0
		if sp != nenufar:
			solos += 1
			if absf(b - lama) <= 0.001:
				solos_ok += 1
			elif pior.is_empty():
				pior = "solo i=%d b=%.3f lama=%.3f" % [i, b, lama]
			continue
		var x: int = i % grid_w
		var z: int = i / grid_w
		var plano: float = w.water_surface_y(x, z)
		ninfas += 1
		if absf(b - plano) > 0.001:
			fora_do_plano += 1
			if pior.is_empty():
				pior = "plano i=%d col=%d,%d b=%.3f mundo=%.3f" % [i, x, z, b, plano]
		if b <= lama + 0.001:
			na_lama += 1
			if pior.is_empty():
				pior = "lama i=%d col=%d,%d b=%.3f lama=%.3f" % [i, x, z, b, lama]
		var folga: float = b - lama
		if ninfas == 1 or folga < folga_min:
			folga_min = folga
		if ninfas == 1 or folga > folga_max:
			folga_max = folga
	var corpo_fx: String = _cor_do_script(FX_PATH)
	var usa_carimbo: bool = corpo_fx.contains("veg.base_y(")
	var ainda_pisa_lama: bool = corpo_fx.contains("veg.ground_at(")
	return _check(ninfas > 0 and fora_do_plano == 0 and na_lama == 0
			and solos > 0 and solos_ok == solos
			and usa_carimbo and not ainda_pisa_lama,
			"nenufar pisa o plano da agua",
			"ninfas=%d censo=%d fora_do_plano=%d na_lama=%d folga=%.3f..%.3f | solos=%d ok=%d | " % [
				ninfas, censo_ninfas, fora_do_plano, na_lama, folga_min, folga_max, solos, solos_ok]
			+ "fx_base_y=%s fx_ground_at=%s vivas=%d/%d | %s" % [
				str(usa_carimbo), str(ainda_pisa_lama), vivas, n,
				pior if not pior.is_empty() else "-"])


# ---------------------------------------------------------------------- harness

## Mundo de prova independente: grid + campo, sem HUD, sem malha de mundo inteiro e sem lobos. A peça
## entra por `load` para que a ausência do arquivo derrube apenas a checagem que a exige, nunca a
## compilação do runner inteiro.
##
## `tick_boot` é o tempo de mundo que o cenário finge ter vivido, passado **por argumento** e nunca escrito
## à mão no estado: o load do jogo faz a mesma coisa (`main.gd:1242` entrega `d.get("tick", 0)`), e um
## carimbo montado por atribuição direta de campo criaria estado que nenhum passo seguinte espera. Default
## **0** = o boot de um mundo novo, que é o que `vida`, `semente`, `velho` e o par reprodutível plantam.
func _novo_campo(rotulo: String, boot: bool, passos: int, tick_boot: int = 0) -> Dictionary:
	if _stage == null or not ResourceLoader.exists(VEG_PATH, "GDScript"):
		return {}
	var scr: GDScript = load(VEG_PATH)
	if scr == null:
		return {}
	var stage := Node3D.new()
	stage.name = rotulo
	_stage.add_child(stage)
	var w := VoxelWorld.new()
	w.setup_world(stage)
	w.generate(Main.SEED)
	var veg = scr.new()
	# O contrato conferido **antes** do primeiro `call`: um cenário montado sobre uma peça incompleta
	# daria `SCRIPT ERROR` no meio de outra checagem, e a régua da casa é contar checagens, não erros.
	if _names_in(veg, VEG_METHODS) != VEG_METHODS.size():
		stage.free()
		return {}
	veg.call("setup", w)
	var out: Dictionary = {"stage": stage, "world": w, "veg": veg, "log": [], "boot": {},
		"leituras": 0, "ms": 0.0}
	var blog: Array = out["log"]
	w.block_changed.connect(func(pos: Vector3i, prev: int, now: int) -> void:
		blog.append([pos, prev, now]))
	if boot:
		out["boot"] = veg.call("plantar_boot", tick_boot)
	var l0: int = int(veg.call("stats").get("leituras", 0))
	var t0: int = Time.get_ticks_usec()
	for k: int in passos:
		veg.call("step", 0.05)
	out["ms"] = float(Time.get_ticks_usec() - t0) / 1000.0
	# A janela de leituras é a **do passo**, medida em cima do `stats()` publicado: é ela que diz se o
	# passo varre o grid ou sorteia, e varrer 16 384 colunas passaria em qualquer asserção de censo.
	out["leituras"] = int(veg.call("stats").get("leituras", -1)) - l0
	return out


func _campo(nome: String) -> Dictionary:
	if _campos.has(nome):
		return _campos[nome]
	var out: Dictionary = {}
	if nome == "vida":
		out = _novo_campo("vida", true, PASSOS_VIDA)
	elif nome == "semente":
		out = _novo_campo("semente", false, PASSOS_SEMENTE)
	elif nome == "velho":
		# A folga é em **períodos de amostragem**, derivados das consts lidas: 96 colunas sorteadas por
		# passo sobre 16 384 dá ~170 passos entre olhares, e idade só anda quando alguém olha.
		var vida: int = _vida_minima()
		if vida > 0:
			var colunas: int = VoxelConfig.world_size_x() * VoxelConfig.world_size_z()
			var periodo: int = maxi(1, colunas / maxi(1, _int_do(VEG_PATH, "AMOSTRAS_POR_PASSO")))
			var alvo: int = vida + periodo * FOLGA_PERIODOS
			out = _novo_campo("velho", true, alvo)
			if not out.is_empty():
				out["alvo"] = alvo
				out["vida"] = vida
				out["folga"] = periodo * FOLGA_PERIODOS
	elif nome == "carimbo":
		# **Zero** passos, e é a premissa da checagem 14: a idade anda por amostra (`_age[i] += desde`
		# só dentro de `_amostrar`), então qualquer passo do relógio somaria ao carimbo do mundo e a
		# régua do teto passaria a julgar a cadência de sorteio em vez do tick.
		out = _novo_campo("carimbo", true, 0, TICK_CARIMBO)
	elif nome == "maduro":
		out = _novo_campo("maduro", true, 0, TICK_VELHO)
	_campos[nome] = out
	return out


## `min(VIDA_PASSOS[1..])`, lido do mapa de constantes e não re-digitado: a régua da casa é "todo teto
## publicado", e mover a vida de uma espécie sem mover a checagem é exatamente o que faria o verde
## sobreviver a uma mudança de escala.
func _vida_minima() -> int:
	return _extremo_do_mapa("VIDA_PASSOS", true)


## `min(CRESCER_PASSOS[1..])`, lido por nome: é o **piso** que `_idade_do_boot` garante a toda espécie (o
## `mini(CRESCER, teto)` da fórmula) e o número que a regra do §6 da pauta 33 violava — 62 abaixo de 140 é
## o estágio zero para sempre.
func _piso_de_crescer() -> int:
	return _extremo_do_mapa("CRESCER_PASSOS", true)


## `max(VIDA_PASSOS[1..]) - 1`: acima disto o boot nasceria **já morto**, porque a cláusula de morte em
## `_amostrar` é `>=` e o `-1` do teto existe justamente por causa dela.
func _teto_de_vida() -> int:
	var v: int = _extremo_do_mapa("VIDA_PASSOS", false)
	return v - 1 if v > 0 else -1


func _extremo_do_mapa(nome: String, menor: bool) -> int:
	var v = _mapa(VEG_PATH).get(nome, null)
	if not (v is Array) or (v as Array).size() < 2:
		return -1
	var melhor: int = -1
	for k: int in range(1, (v as Array).size()):
		var n: int = int((v as Array)[k])
		if n <= 0:
			continue
		if melhor < 0 or (n < melhor if menor else n > melhor):
			melhor = n
	return melhor


## As três testemunhas de idade de um campo: quantas colunas vivas, a mais jovem e a mais velha, lidas do
## array por `age_at()` e não de um agregado que o próprio estado inventa. `vivas` acompanha de propósito:
## um campo vazio satisfaz `idade_max <= tick` sem nenhum pé, e a casa chama isso de régua que passa por
## não poder falhar (**#44**).
func _idade_no_campo(veg: Variant) -> Dictionary:
	var n: int = int(veg.call("grid_w")) * int(veg.call("grid_h"))
	var nada: int = _nada()
	var vivas: int = 0
	var mais_jovem: int = -1
	var mais_velha: int = -1
	for i: int in n:
		if int(veg.call("species_at", i)) > nada:
			var k: int = int(veg.call("age_at", i))
			vivas += 1
			if mais_jovem < 0 or k < mais_jovem:
				mais_jovem = k
			if mais_velha < 0 or k > mais_velha:
				mais_velha = k
	return {"vivas": vivas, "min": mais_jovem, "max": mais_velha}


## Os três habitats da checagem 4, colhidos numa passada só e memoizados: cada sonda custa uma leitura
## de ambiente, e varrer duas vezes para achar três colunas seria pagar o instrumento duas vezes.
func _habitats() -> Dictionary:
	if not _habit_colhido.is_empty():
		return _habit_colhido
	var h: Dictionary = _campo("vida")
	if h.is_empty():
		return {}
	var veg: Variant = h["veg"]
	var w: VoxelWorld = h["world"]
	var grid_w: int = int(veg.call("grid_w"))
	var n: int = grid_w * int(veg.call("grid_h"))
	var passo: int = maxi(1, n / BUSCA_MAX)
	var umid_capim: int = _umid_min(1)
	var m_molhada := ""
	var m_seca := ""
	var u_molhada := -1
	var u_seca := -1
	var chao_p := -1
	var altura_p := -1
	var i: int = 0
	while i < n:
		var x: int = i % grid_w
		var z: int = i / grid_w
		var s: Dictionary = veg.call("sonda", x, z)
		var rec: Dictionary = s.get("recusas", {})
		var m_capim: String = String(rec.get("capim", ""))
		var molhada: bool = bool(s.get("molhada", false))
		var umid: int = int(s.get("umid", -1))
		if m_molhada.is_empty() and molhada and not m_capim.is_empty():
			m_molhada = m_capim
			u_molhada = umid
		if m_seca.is_empty() and not molhada and umid >= 0 and umid < umid_capim \
				and not m_capim.is_empty():
			m_seca = m_capim
			u_seca = umid
		if chao_p < 0 and int(s.get("chao", -1)) >= 0 \
				and w.get_block_xyz(x, w.surface_height(x, z), z) == BlockDefs.Block.LEAVES:
			chao_p = int(s.get("chao", -1))
			altura_p = w.surface_height(x, z)
		if not m_molhada.is_empty() and not m_seca.is_empty() and chao_p >= 0:
			break
		i += passo
	_habit_colhido = {"motivo_molhada": m_molhada, "motivo_seca": m_seca,
		"umid_molhada": u_molhada, "umid_seca": u_seca,
		"chao_pilar": chao_p, "altura_pilar": altura_p}
	return _habit_colhido


func _umid_min(sp: int) -> int:
	var v = _mapa(VEG_PATH).get("UMID_MIN", null)
	if v is Array and sp >= 0 and sp < (v as Array).size():
		return int((v as Array)[sp])
	return -1


## A primeira coluna viva contando `k` a partir do índice zero. Devolve -1 quando o campo não tem
## planta — ausência lida como ausência, nunca como zero.
func _coluna_viva(veg: Variant, k: int) -> int:
	var n: int = int(veg.call("grid_w")) * int(veg.call("grid_h"))
	var vistos: int = 0
	for i: int in n:
		if int(veg.call("species_at", i)) > _nada():
			if vistos == k:
				return i
			vistos += 1
	return -1


func _nada() -> int:
	return _int_do(VEG_PATH, "V_NADA")


func _colher_src() -> int:
	return _int_do(VEG_PATH, "COLHER_SRC_SONDA")


# --------------------------------------------------------------------- helpers

## Sessão viva, nunca assumida: um `_main` nulo abortaria as doze linhas.
func _session_ok() -> bool:
	return _main != null and is_instance_valid(_main) and _world != null


func _names_in(obj: Object, nomes: Array[String]) -> int:
	var n: int = 0
	if obj == null:
		return 0
	for nome: String in nomes:
		if obj.has_method(nome):
			n += 1
	return n


## O mapa de constantes de um script, lido uma vez. A sentinela é o **nome ausente**, e não zero: um
## `.get` com default esconderia a peça que ainda não existe, que é justamente o caso que este gate
## procura na árvore vermelha.
func _mapa(path: String) -> Dictionary:
	if _mapas.has(path):
		return _mapas[path]
	var out: Dictionary = {}
	if ResourceLoader.exists(path, "GDScript"):
		var scr: GDScript = load(path)
		if scr != null:
			out = scr.get_script_constant_map()
	_mapas[path] = out
	return out


## O corpo de um script, **sem as linhas de comentário**, lido e memoizado uma vez. A checagem 16 precisa
## distinguir "o desenhador chama `ground_at`" de "o desenhador explica por que deixou de chamá-lo": a
## prosa do conserto menciona o nome velho de propósito, e a sentinela da casa é o nome **no código**.
func _cor_do_script(path: String) -> String:
	if _corpus.has(path):
		return _corpus[path]
	var out: String = ""
	if ResourceLoader.exists(path, "GDScript"):
		var txt: String = FileAccess.get_file_as_string(path)
		for linha: String in txt.split("\n"):
			if not linha.lstrip(" \t").begins_with("#"):
				out += linha
				out += "\n"
	_corpus[path] = out
	return out


func _int_do(path: String, nome: String) -> int:
	var v = _mapa(path).get(nome, null)
	if v is int or v is float:
		return int(v)
	return -1


## Tamanho de uma constante-array lida do mapa de constantes. Os dois ramos pelas mesmas razões do
## `_nome_do`: o cast único devolve null sobre packed e a régua passaria contando zero pools.
func _const_size(path: String, nome: String) -> int:
	var v = _mapa(path).get(nome, null)
	if v is Array:
		return (v as Array).size()
	if v is PackedStringArray:
		return (v as PackedStringArray).size()
	if v is PackedInt32Array:
		return (v as PackedInt32Array).size()
	return -1


func _const_count(path: String, nomes: Array[String]) -> int:
	var cm: Dictionary = _mapa(path)
	var n: int = 0
	for nome: String in nomes:
		if cm.has(nome):
			n += 1
	return n


func _keys_in(d: Dictionary, nomes: Array[String]) -> int:
	var n: int = 0
	for k: String in nomes:
		if d.has(k):
			n += 1
	return n


## O nome de um motivo lido do `MOTIVOS` que o próprio estado publica. Re-digitar a string aqui seria a
## checagem 5 conferir uma tabela contra ela mesma. Os dois ramos (packed e Array) existem porque
## `(x as Array)` sobre um `PackedStringArray` devolve **null** em silêncio — é a testemunha-constante
## do #44: a régua que passa porque a leitura nunca aconteceu.
func _motivo_nome(k: int) -> String:
	return _nome_do("MOTIVOS", k, "motivo_%d")


## Nome de espécie lido do `SP_NOMES` do estado, pela mesma razão e com a mesma armadilha de cast. Sem
## isto o log imprime o capim como `1`, número que ninguém lê na hora de atribuir um vermelho.
func _sp_nome(k: int) -> String:
	var s: String = _nome_do("SP_NOMES", k, "sp%d")
	# `SP_NOMES[0]` é vazio de propósito — nada não tem nome de espécie. O log tem.
	return s if not s.is_empty() else "nada"


func _nome_do(const_name: String, k: int, sentinela_fmt: String) -> String:
	var v = _mapa(VEG_PATH).get(const_name, null)
	if v is PackedStringArray:
		var p: PackedStringArray = v
		if k >= 0 and k < p.size():
			return String(p[k])
	elif v is Array:
		var a: Array = v
		if k >= 0 and k < a.size():
			return String(a[k])
	return sentinela_fmt % k


## A assinatura da ausência: o que falta, e o estado lido de onde a peça deveria estar.
func _signature(extra: String) -> String:
	var veg: Variant = _main.vegetation if _session_ok() else null
	var fx: Variant = _main.vegetation_fx if _session_ok() else null
	var dg: Dictionary = _main.diagnostics() if _session_ok() else {}
	var vd: Dictionary = {}
	if veg != null and _has_method_in(veg, "stats"):
		vd = veg.call("stats")
	var fd: Dictionary = {}
	if fx != null and _has_method_in(fx, "diagnostics"):
		fd = fx.call("diagnostics")
	return ("ausencia: %s || veg.gd=%s fx.gd=%s estado=%d/%d desenhador=%d/%d consts=%d/%d "
		+ "diag[%s]=%s stats=%d/%d fx_keys=%d/%d passos=%d colunas=%d") % [
		extra,
		"sim" if ResourceLoader.exists(VEG_PATH, "GDScript") else "NAO",
		"sim" if ResourceLoader.exists(FX_PATH, "GDScript") else "NAO",
		_names_in(veg, VEG_METHODS), VEG_METHODS.size(),
		_names_in(fx, FX_METHODS), FX_METHODS.size(),
		_const_count(VEG_PATH, VEG_CONSTS), VEG_CONSTS.size(),
		DIAG_KEY, "sim" if dg.has(DIAG_KEY) else "NAO",
		_keys_in(vd, VEG_STATS), VEG_STATS.size(),
		_keys_in(fd, FX_STATS), FX_STATS.size(),
		int(vd.get("passos", -1)),
		VoxelConfig.world_size_x() * VoxelConfig.world_size_z()]


func _has_method_in(obj: Object, m: String) -> bool:
	return obj != null and obj.has_method(m)


# ------------------------------------------------------------------ fechamento

func _cleanup() -> bool:
	# Lista fechada: este runner não escreve arquivo próprio e não varre `user://` atrás de nada.
	# `VoxelWorld` e `Vegetation` são `RefCounted`: soltos por referência, nunca por `free()` — `free`
	# num RefCounted imprime `SCRIPT ERROR` e aborta o passo, que é exatamente como uma checagem se
	# perde em silêncio.
	var main_ok: bool = is_instance_valid(_main)
	if main_ok:
		_world.block_changed.disconnect(_on_block)
		_main.free()
	_main = null
	if is_instance_valid(_stage):
		_stage.free()
	_stage = null
	_world = null
	_campos = {}
	_reprod = {}
	_habit_colhido = {}
	_mapas = {}
	_log = []
	Input.mouse_mode = _mouse_mode
	return main_ok and not is_instance_valid(_stage)


func _finish() -> void:
	_check(_cleanup(), "limpeza somente dos nós deste runner",
			"palco_livre=%s" % str(_stage == null))
	_check(_completed == TESTS.size(), "todos os testes devolveram true",
			"%d/%d" % [_completed, TESTS.size()])
	_check(_checks + 1 == EXPECTED_CHECKS, "censo de checagens",
			"%d/%d" % [_checks + 1, EXPECTED_CHECKS])
	print("%d checagens %d falhas %d/%d testes concluidos %.3f s" % [
		_checks, _failures, _completed, TESTS.size(),
		float(Time.get_ticks_usec() - _started_us) / 1000000.0])
	quit(1 if _failures > 0 else 0)
