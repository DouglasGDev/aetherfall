class_name WaterFx
extends Node3D
## O FX da agua (dossie 23 §3.6 a §3.8): salpico, anel no plano da coluna e bolhas
## de fundo, tudo em **pool fixo** criado no boot. Nenhum `new()` dentro de frame ou
## tick, porque a casa ainda nao tem colheita de alocao no caminho quente (AGENTS.md,
## "Alocacao no caminho quente existe e nao e medida") — criar uma fonte nova dela sem
## instrumento e o contrario do mandato 5.
##
## O FX e LEITURA, nao escrita (§3.8): nao toca `set_block`, nem `AetherField`, nem as
## RNG da simulacao, e `fx_nao_escreve_o_mundo` e a checagem que paga essa frase, nao
## este comentario. A entrada na agua e lida por transicao do estado do corpo, no mesmo
## padrao do audio (`audio_director.gd:439`), e nao por sinal novo no `VoxelBody` — o
## braco rejeitado do §3.7 e o registro de que o segundo comprador ainda nao existe.

## Teto do FX: aritmética dos `amount` declarados aqui, lida pela checagem
## `orcamento_de_particulas` em vez de depender da minha memoria.
const SPLASH_POOL := 8
const SPLASH_AMOUNT := 24
const SPLASH_LIFE := 0.55
const RING_POOL := 12
const RING_LIFE := 1.1
const RING_DIAM := 3.2
## Dono de cada vaga do pool de anéis (§3.10d): a partir da Fase 2 existe um segundo
## comprador, e sem origem o teto de 12 vagas não diz quem o está gastando.
const RING_SRC_CORPO := 0
const RING_SRC_CHUVA := 1
## Terceiro comprador: a coluna do rio que acabou de pousar (`queda_na_agua`). Sem letra
## própria ela seria contada como gota de chuva no `anis_vivos_chuva`, e a cota de ~9 de 12
## deixaria de dizer quem está comendo o pool.
const RING_SRC_QUEDA := 2
const BUBBLE_POOL := 4
const BUBBLE_AMOUNT := 40
const BUBBLE_LIFE := 1.4
## Os dois compradores do MESMO pool de 4 emissores: bolha de fundo (corpo que mergulha) e
## névoa no pé da queda. Um pool novo para a névoa dobraria o teto aritmético de
## `teto_particulas()` sem comprar nada — é o §3.10d repetido, com a cota no lugar.
const BOLHA_SRC_CORPO := 0
const BOLHA_SRC_NEVOA := 1
## A névoa vive menos que a bolha de propósito: ela é o vapor que se desfaz no ar, e a
## bolha é o grão que sobe a coluna inteira até o plano.
const NEVOA_LIFE := 0.9
## Um corpo que entra devagar (andar para dentro do lago) faz anel; salpico e so para
## quem chega caindo. 3 m/s e o que a gravidade de 24 m/s² do corpo junta em ~0,13 s
## de queda livre, ou seja: um degrau ja basta e um nado nao.
const SPLASH_MIN_VY := -3.0
## Bolhas pedem coluna funda o bastante para ter o que subir.
const BUBBLE_MIN_BLOCKS := 2
## Névoa pede queda com ar suficiente para levantar grão: um bloco de degrau molha a
## borda, três blocos fazem pluma. É a mesma rampa que satura a aeração (`AER_FALL × 4`).
const NEVOA_MIN_BLOCOS := 3
## Quantas quedas o FX aceita por frame de física. O escoamento roda a 20 Hz com
## `MAX_COLS_PER_TICK = 16` colunas por passo (`water_sim.gd:87`), então um único passo pode
## entregar mais impactos do que o frame tem vagos; o teto é o tamanho do pool de névoa
## (4 nós), não uma opinião sobre quanta água cai — e o que passa daqui é **recusado com
## contador** (`_quedas_sem_vaga`), que é o número que diz se a régua está apertada.
const QUEDA_POR_QUADRO := 4
## A gravidade do corpo, o mesmo `24.0` de `voxel_body.gd:17` que já fundamenta o
## `SPLASH_MIN_VY` acima: é com ela que a altura de queda que o escoamento publica vira
## velocidade de impacto, sem inventar um número novo para a partícula.
const GRADE_CORPO := 24.0
## A chave do corpo-fantasma da queda no `_state`. `-1` é o jogador e `identity >= 0` é lobo;
## a queda do rio não é corpo nenhum, e reusar o `-1` faria a cascata apagar a testemunha da
## entrada do jogador (`jogador_vy`, `jogador_blocos`) que a checagem `queda_na_agua_dispara
## _salpico` re-deriva do mundo. Um inteiro só aqui, e o `_salpico` continua somando em
## `_salpicos_disparados` sem somar em `_salpicos_jogador`.
const QUEDA_CHAVE := -2

const SOURCE_RING: String = """shader_type spatial;
// unshaded + blend_add: o anel e luz sobre a agua, nao geometria com sombra propria.
// depth_draw_never porque ele e do passe transparente e nao deve tapar a si mesmo.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 cor : source_color = vec4(0.82, 0.92, 0.98, 1.0);
uniform float largura = 0.16;
uniform float vida = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	// O raio do anel e a propria vida, e o quad esta escalado com ela: aqui so se
	// desenha a faixa, sem depender do tamanho do mesh.
	float d = abs(length(p) - 0.86);
	float intens = (1.0 - smoothstep(0.0, largura, d)) * (1.0 - vida);
	ALBEDO = cor.rgb * intens * 2.4;
	ALPHA = clamp(intens, 0.0, 1.0);
}
"""

var world: VoxelWorld = null
var player: Player = null
var wolves_provider: Callable = Callable()

var _splash: Array = []
var _splash_life := PackedFloat32Array()
var _rings: Array = []
var _ring_life := PackedFloat32Array()
## Quem pôs cada anel vivo (`RING_SRC_CORPO` ou `RING_SRC_CHUVA`), escrito no `_anel` e
## lido no `diagnostics()`. Sem isto a cota de ~9 de 12 do §3.10d não teria testemunha:
## `anis` sozinho soma os dois compradores e não mostra se a chuva está comendo o pool.
var _ring_src := PackedInt32Array()
var _bubbles: Array = []
var _bubble_life := PackedFloat32Array()
## Estado por corpo, chave = `identity` do lobo e `-1` do jogador — o mesmo dicionario
## do audio, nunca um campo escrito no corpo (§3.7).
var _state: Dictionary = {}
var _next_splash := 0
var _next_ring := 0
var _next_bubble := 0
var _salpicos_disparados := 0
## A mesma contagem, mas so dos salpicos cujo corpo e o jogador (chave `-1`). O pool e
## compartilhado com a matilha, entao sem esta separacao a checagem de indiferenca do
## §5.1 -- "o corpo seco nao dispara" -- dependeria de nenhum lobo ter entrado na agua
## durante a janela, que e geografia, nao defeito do FX.
var _salpicos_jogador := 0
var _picos := 0
## Os três numeros do segundo comprador do anel (§3.10d): quantos anéis nasceram de gota,
## quantas gotas foram **recusadas** por coluna sem agua, e quantas pousaram em `y = 0`
## -- que e o jeito como um default silencioso apareceria em numero em vez de aparecer na
## tela. `col_ultima`/`plano_ultima` sao o ultimo ANEL DE CHUVA aceito, e e contra eles que
## a checagem re-deriva o plano com `world.water_surface_y`, nao contra este par.
var _anis_chuva := 0
var _anis_recusados := 0
var _anis_no_zero := 0
var _col_ultima := Vector2i(-9, -9)
var _plano_ultima := -99.0
## A leitura do escoamento: `WaterSim` é `RefCounted` e mora em `main.gd`, então o FX recebe
## a referência e **só lê** (`aer_version`, `aer_bytes`, `aer_size`) — nenhuma linha daqui
## escreve no fluido, que é a cláusula do §3.8 lida por quem confere o diff, não por frase.
var flow: WaterSim = null
## Os contadores da porta nova. `sem_plano` e `sem_vaga` são números **diferentes** porque
## as perguntas são diferentes: a primeira é geografia (a coluna tem espelho onde a queda
## pousou?), a segunda é orçamento (o frame já gastou as QUEDA_POR_QUADRO vagas?).
var _quedas := 0
var _quedas_livre := 0
var _quedas_cascata := 0
var _quedas_sem_plano := 0
var _quedas_sem_vaga := 0
var _quadro_quedas := 0
var _quedas_pico_coluna := 0
var _quedas_col_ultima := Vector2i(-9, -9)
var _quedas_motivo_ultima := -1
## Quem pôs cada bolha viva (`BOLHA_SRC_CORPO` ou `BOLHA_SRC_NEVOA`), no mesmo desenho do
## `_ring_src`: o pool é compartilhado e a vida não diz o dono.
var _bubble_src := PackedInt32Array()
## A textura de aeração: L8, um texel por coluna do mundo, reconstruída **só** quando o
## WaterSim bumpa a versão. `_aer_envios` é o número que prova a cláusula "textura de mundo
## sem custo por frame" — sem ele a frase seria adjetivo, e é também o que um `aer_version()`
## escrito à toa em cada passo acusaria na hora.
var _aer_img: Image = null
var _aer_tex: ImageTexture = null
var _aer_lida := -1
var _aer_envios := 0
var _aer_pico_enviado := 0
var _aer_ligado := false
## Colheita de custo (§4, pergunta 4): frames tratados, soma e pico em microsegundos.
var _quadros := 0
var _us_total := 0
var _us_pico := 0


func setup(p_world: VoxelWorld, p_player: Player) -> void:
	world = p_world
	player = p_player
	_build_pool()


func diagnostics() -> Dictionary:
	# A entrada do jogador e lida do estado por corpo, nao de um campo global: um lobo
	# que entra na agua dois quadros depois nao pode apagar a testemunha da queda que a
	# checagem `queda_na_agua_dispara_salpico` cobra.
	var j: Dictionary = _state.get(-1, {})
	return {
		"pool": SPLASH_POOL + RING_POOL + BUBBLE_POOL,
		"salpicos": _vivos(_splash_life, SPLASH_POOL),
		"anis": _vivos(_ring_life, RING_POOL),
		"bolhas": _vivos(_bubble_life, BUBBLE_POOL),
		"teto_particulas": teto_particulas(),
		"salpicos_disparados": _salpicos_disparados,
		"salpicos_jogador": _salpicos_jogador,
		"picos": _picos,
		"jogador_vy": float(j.get("vy", 0.0)),
		# O par coluna/plano vem do mesmo evento de entrada: a checagem re-deriva o
		# plano contra `world.water_surface_y`, nao contra este numero.
		"jogador_col": j.get("col", Vector2i(-1, -1)),
		"jogador_plano": float(j.get("plano", -1.0)),
		"jogador_blocos": int(j.get("blocos", 0)),
		# Os tres numeros do comprador novo (§3.10d). `anis` e a soma dos dois doadores do
		# pool; sem o par abaixo nao ha como saber se a chuva esta dentro da cota ou comendo
		# as vagas do corpo -- que e justamente a pergunta que a checagem faz.
		"anis_chuva": _anis_chuva,
		"anis_recusados": _anis_recusados,
		"anis_no_zero": _anis_no_zero,
		"anis_vivos_chuva": _vivos_src(_ring_life, _ring_src, RING_SRC_CHUVA),
		"anis_vivos_corpo": _vivos_src(_ring_life, _ring_src, RING_SRC_CORPO),
		"col_ultima": _col_ultima,
		"plano_ultima": _plano_ultima,
		# A queda do rio (dossie 29): as duas origens separadas, as duas recusas separadas e
		# o pico da coluna que caiu. `quedas` é a soma dos dois motivos, então a checagem que
		# quer "houve impacto" e a que quer "houve cascata" não olham o mesmo número.
		"quedas": _quedas,
		"quedas_livre": _quedas_livre,
		"quedas_cascata": _quedas_cascata,
		"quedas_sem_plano": _quedas_sem_plano,
		"quedas_sem_vaga": _quedas_sem_vaga,
		"quedas_pico_coluna": _quedas_pico_coluna,
		"quedas_col_ultima": _quedas_col_ultima,
		"quedas_motivo_ultima": _quedas_motivo_ultima,
		"anis_vivos_queda": _vivos_src(_ring_life, _ring_src, RING_SRC_QUEDA),
		"bolhas_vivas_corpo": _vivos_src(_bubble_life, _bubble_src, BOLHA_SRC_CORPO),
		"bolhas_vivas_nevoa": _vivos_src(_bubble_life, _bubble_src, BOLHA_SRC_NEVOA),
		# A testemunha do upload: `envios` conta reconstruções e `_aer_lida` é a última
		# versão consumida. Com o vale quieto os dois param de se mover.
		"aer_tex": _aer_tex != null,
		"aer_ligado": _aer_ligado,
		"aer_envios": _aer_envios,
		"aer_lida": _aer_lida,
		"aer_pico_enviado": _aer_pico_enviado,
		# O custo lido, nao o custo lembrado: media e pico do frame de fisica tratado
		# pelo FX, na arvore que esta rodando agora.
		"quadros": _quadros,
		"us_total": _us_total,
		"us_por_quadro": float(_us_total) / float(maxi(_quadros, 1)),
		"us_pico": _us_pico,
	}


## O teto que a checagem compara com a aritmética dos `amount`: nenhuma particula
## viva pode passar daqui, porque nao existe emissor fora do pool.
static func teto_particulas() -> int:
	return SPLASH_POOL * SPLASH_AMOUNT + RING_POOL + BUBBLE_POOL * BUBBLE_AMOUNT


func _physics_process(delta: float) -> void:
	# Colheita antes de otimizacao (mandato 5): o FX roda por frame de fisica, e o unico
	# instrumento que existe para ele e esta soma -- sem `us_por_quadro` na diagnostica,
	# o custo do §4 seria adjetivo. Headless nao tem vsync, entao o numero e custo de
	# CPU por frame de fisica, nao tempo de tela.
	var t0 := Time.get_ticks_usec()
	_decair(delta)
	# A cota de quedas é **por frame**, não por sessão: o escoamento entrega o lote no passo
	# de 20 Hz e o frame de física é onde as vagas do pool se reabrem.
	_quadro_quedas = 0
	_aer_enviar()
	if world != null and player != null:
		var viu := {}
		_corpo(-1, player.body, viu)
		if wolves_provider.is_valid():
			for w in wolves_provider.call():
				var wolf: Wolf = w
				_corpo(wolf.identity, wolf.body, viu)
		# Corpos que sairam da matilha (morte, cadaver) perdem a vaga de estado, senao o
		# dicionario cresce com a historia e a transicao de um lobo novo herda o "dentro".
		for key in _state.keys():
			if int(key) != -1 and not viu.has(key):
				_state.erase(key)
	_quadros += 1
	var gasto := Time.get_ticks_usec() - t0
	_us_total += gasto
	_us_pico = maxi(_us_pico, gasto)


# ------------------------------------------------------------------ transicao

## A unica porta de disparo: `fora → dentro` lido do corpo, com o `vy` da entrada
## impresso depois. Andar para dentro faz anel; cair faz salpico + anel + bolhas.
func _corpo(key: int, body: VoxelBody, viu: Dictionary) -> void:
	viu[key] = true
	var st: Dictionary
	if not _state.has(key):
		_state[key] = {"in_water": false}
	st = _state[key]
	var dentro: bool = body.in_water
	if dentro == bool(st["in_water"]):
		return
	st["in_water"] = dentro
	if not dentro:
		return
	var x := floori(body.feet_pos.x)
	var z := floori(body.feet_pos.z)
	var plano := world.water_surface_y(x, z)
	if plano < 0.0:
		# `in_water` e volume sobrepostos; pode ser agua de uma coluna vizinha. Sem
		# plano proprio nao ha onde pousar o anel, e a recusa e silenciosa de
		# proposito: nao e evento do mundo, é leitura que nao achou alvo.
		return
	_anel(x, z, plano)
	var vy: float = body.velocity.y
	var blocos := _blocos_na_coluna(x, z)
	# O registro da entrada e por corpo, no mesmo dicionario que ja guarda o "dentro":
	# nada aqui e campo escrito no `VoxelBody` (§3.7).
	st["vy"] = vy
	st["col"] = Vector2i(x, z)
	st["plano"] = plano
	st["blocos"] = blocos
	if vy < SPLASH_MIN_VY:
		_salpico(x, z, plano, vy, key)
	if blocos >= BUBBLE_MIN_BLOCKS:
		_borbulha(x, z, plano, blocos, BOLHA_SRC_CORPO)


## A porta publica do anel para quem NAO e um corpo (§3.10d): a gota da chuva. O plano vem
## de quem chamou -- lido de `world.water_surface_y` -- e aqui se decide apenas se ele e
## pousavel: sem plano a gota **recusa com contador**, nunca pousa em `y = 0`. Essa e a
## clausula que o braço rejeitado do §3.10d cobrava, e `anis_no_zero` e o numero que prova
## que ela nao virou enfeite: um default esquecido no chamador aparece aqui, nao na tela.
func ring_at(x: int, z: int, plano: float) -> bool:
	if plano <= 0.0:
		_anis_recusados += 1
		if plano == 0.0:
			_anis_no_zero += 1
		return false
	_anel(x, z, plano, RING_SRC_CHUVA)
	_anis_chuva += 1
	_col_ultima = Vector2i(x, z)
	_plano_ultima = plano
	return true


## A porta do escoamento (dossie 29, frente "ajustar melhor como a água cai"): o `WaterSim`
## anuncia que uma coluna pousou em cima de outra e **só aqui** se decide o que disso é
## visível. O sim continua sem saber o que é partícula — o vínculo é um `Callable` de três
## inteiros, no mesmo desenho do `rain_fx.ring_sink` (`main.gd:266-270`), e nada em
## `water_sim.gd` chama `WaterFx`: a dependência aponta para cá.
##
## O plano vem de `world.water_surface_y`, como na gota: o sim sabe que houve salto, não onde
## é a superfície. As duas recusas são contadas **separadamente** porque as perguntas são
## diferentes — sem plano é geografia (a coluna perdeu o espelho entre o evento e o frame),
## sem vaga é orçamento (o frame já gastou as `QUEDA_POR_QUADRO` vagas do pool de névoa).
##
## A altura de queda vira velocidade com a gravidade do corpo, não com um número de roteiro:
## `v = sqrt(2 · 24 · blocos)` é o que um corpo partido do repouso traz ao cair `blocos` metros
## (`GRADE_CORPO`, o mesmo `24.0` de `voxel_body.gd:17`). Uma cascata de **um** bloco chega a
## 6,93 m/s e passa do `SPLASH_MIN_VY` de 3,0 m/s com folga de 2,3× — então o branco do rio não
## depende de um gate inventado pelo FX, depende da altura que o escoamento mediu.
func queda_na_agua(x: int, z: int, blocos: int, motivo: int) -> bool:
	if world == null:
		return false
	var plano := world.water_surface_y(x, z)
	if plano <= 0.0:
		_quedas_sem_plano += 1
		return false
	if _quadro_quedas >= QUEDA_POR_QUADRO:
		_quedas_sem_vaga += 1
		return false
	_quadro_quedas += 1
	_quedas += 1
	_quedas_pico_coluna = maxi(_quedas_pico_coluna, blocos)
	_quedas_col_ultima = Vector2i(x, z)
	_quedas_motivo_ultima = motivo
	if motivo == WaterSim.CASCATA:
		_quedas_cascata += 1
	else:
		_quedas_livre += 1
	# A cascata não tem impacto, tem lábio: o anel descreve o lençol que dobrou a borda, e é
	# ele — não o salpico — que existe numa queda de um bloco sobre uma lâmina em cima dela.
	_anel(x, z, plano, RING_SRC_QUEDA)
	var v := sqrt(2.0 * GRADE_CORPO * float(maxi(blocos, 1)))
	if v >= absf(SPLASH_MIN_VY):
		_salpico(x, z, plano, -v, QUEDA_CHAVE)
	if blocos >= NEVOA_MIN_BLOCOS:
		_borbulha(x, z, plano, blocos, BOLHA_SRC_NEVOA)
	return true


## Quantos voxels de agua ha na coluna, do plano para baixo. Custo de COLUNA e por
## evento (§4), e saturado em 6 porque acima de 6 a resposta de bolhas nao muda.
func _blocos_na_coluna(x: int, z: int) -> int:
	var y := VoxelConfig.CHUNK_SIZE_Y - 1
	while y >= 0:
		if world.is_water_xyz(x, y, z):
			break
		y -= 1
	if y < 0:
		return 0
	var n := 0
	while n < 6 and y - n >= 0 and world.is_water_xyz(x, y - n, z):
		n += 1
	return n


# ------------------------------------------------------------------ aeração

## A textura de aeração do mundo: L8, um texel por coluna, reconstruída **só** quando o
## `WaterSim` bumpa a versão. `aer_envios` na diagnostics é a testemunha dessa cláusula — num
## vale em repouso o contador para de se mover, e se ele subir 20× por segundo é porque algum
## passo bumpou `aer_version()` sem escrever em célula nenhuma.
##
## O custo do upload é um `Image.set_data` de 16 KB sobre armazenamento existente (o buffer é o
## do próprio solver, entregue sem cópia por `aer_bytes()`) mais um `ImageTexture.update`. Só a
## primeira passada aloca, e aloca uma vez por dimensão de mundo.
func _aer_enviar() -> void:
	if flow == null:
		return
	var v := flow.aer_version()
	if v == _aer_lida:
		return
	var n := flow.aer_size()
	var bytes := flow.aer_bytes()
	if n.x <= 0 or n.y <= 0 or bytes.size() != n.x * n.y:
		# Sai sem marcar a versão lida: um `set_data` com tamanho torto derruba o script com
		# SCRIPT ERROR e o FX perde o frame inteiro — e erro silencioso aqui é exatamente o que
		# a casa já mediu derrubando checagens em corrida verde.
		return
	if _aer_img == null or _aer_img.get_width() != n.x or _aer_img.get_height() != n.y:
		_aer_img = Image.create_from_data(n.x, n.y, false, Image.FORMAT_L8, bytes)
		_aer_tex = null
	else:
		_aer_img.set_data(n.x, n.y, false, Image.FORMAT_L8, bytes)
	if _aer_tex == null:
		_aer_tex = ImageTexture.create_from_image(_aer_img)
	else:
		_aer_tex.update(_aer_img)
	_aer_lida = v
	_aer_envios += 1
	_aer_pico_enviado = maxi(_aer_pico_enviado, flow.aer_max_live())
	if not _aer_ligado and world != null:
		# Uma vez só, e o motivo é de contrato: escrever o uniforme todo frame de física carregaria
		# a MESMA referência de textura no material do mundo inteiro. O que muda é o conteúdo, e isso
		# o `update` acima já contou para o RenderingServer. O material é lido pela porta pública do
		# dono (`voxel_world.gd:620`), não por um campo exposto.
		var mat: ShaderMaterial = world.water_material()
		if mat != null:
			mat.set_shader_parameter(&"aeration", _aer_tex)
			_aer_ligado = true


## A porta de leitura, para o gate e para a sonda com janela: conferir que o material do mundo
## carrega a textura sem descer no material.
func aeration_texture() -> ImageTexture:
	return _aer_tex


# ------------------------------------------------------------------ pool

func _build_pool() -> void:
	_splash_life.resize(SPLASH_POOL)
	_ring_life.resize(RING_POOL)
	_ring_src.resize(RING_POOL)
	_bubble_life.resize(BUBBLE_POOL)
	_bubble_src.resize(BUBBLE_POOL)
	for i in SPLASH_POOL:
		var p := _emissor(0.05, SPLASH_AMOUNT, SPLASH_LIFE, 1.0, Vector3(0.0, 6.5, 0.0),
			2.6, 5.2, Color(0.78, 0.88, 0.96))
		p.one_shot = true
		p.emitting = false
		_splash.append(p)
		add_child(p)
	for i in RING_POOL:
		var r := MeshInstance3D.new()
		var quad := PlaneMesh.new()
		quad.size = Vector2(1.0, 1.0)
		r.mesh = quad
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r.material_override = _ring_material()
		_rings.append(r)
		add_child(r)
	for i in BUBBLE_POOL:
		var b := _emissor(0.09, BUBBLE_AMOUNT, BUBBLE_LIFE, 0.0, Vector3(0.0, 1.6, 0.0),
			0.3, 0.9, Color(0.86, 0.95, 1.0))
		b.one_shot = true
		b.emitting = false
		_bubbles.append(b)
		add_child(b)


static func _ring_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = SOURCE_RING
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


## Um emissor do pool: `one_shot` com `explosiveness` 1 para o salpico (tudo de uma
## vez) e 0 para as bolhas (a mesma contagem espalhada pela vida). Os tres nomes de
## cadencia -- `lifetime`, `one_shot`, `explosiveness` -- moram no NO, nao no
## `ParticleProcessMaterial` (medido em `.tools/particle_props_probe.gd`: `pm.lifetime`
## devolve false na lista do engine); escrever neles no material derrubava o `_emissor`
## inteiro e o pool nascia vazio, com a checagem de orcamento acusando zero emissores.
## A particula desenha uma esfera minima sem textura -- nada de atlas novo, e
## `local_coords` para o FX mover o no em vez de re-simular o mundo.
func _emissor(r: float, amt: int, life: float, explosive: float, grav: Vector3,
	vmin: float, vmax: float, cor: Color) -> GPUParticles3D:
	var node := GPUParticles3D.new()
	node.amount = amt
	node.lifetime = life
	node.one_shot = true
	node.explosiveness = explosive
	node.preprocess = 0.0
	node.local_coords = true
	node.visibility_aabb = AABB(Vector3(-2.0, -2.0, -2.0), Vector3(4.0, 5.0, 4.0))
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 58.0
	pm.initial_velocity_min = vmin
	pm.initial_velocity_max = vmax
	pm.gravity = grav
	pm.scale_min = 0.6
	pm.scale_max = 1.0
	node.process_material = pm
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = r * 2.0
	mesh.radial_segments = 6
	mesh.rings = 3
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = cor
	mesh.material = mat
	node.draw_pass_1 = mesh
	return node


func _salpico(x: int, z: int, plano: float, vy: float, key: int) -> void:
	var i := _next_splash
	_next_splash = (_next_splash + 1) % SPLASH_POOL
	var node: GPUParticles3D = _splash[i]
	node.position = Vector3(float(x) + 0.5, plano, float(z) + 0.5)
	var pm := node.process_material as ParticleProcessMaterial
	# A escala do chuto vem do `vy` da entrada, lida — nao de um numero de roteiro.
	pm.initial_velocity_min = clampf(absf(vy) * 0.22, 1.2, 7.0)
	pm.initial_velocity_max = clampf(absf(vy) * 0.42, 2.2, 11.0)
	node.restart()
	_splash_life[i] = SPLASH_LIFE
	_salpicos_disparados += 1
	if key == -1:
		_salpicos_jogador += 1
	_picos = maxi(_picos, _vivos(_splash_life, SPLASH_POOL))


## As três origens passam por aqui: o corpo em transicao (`_corpo`), a gota (`ring_at`) e a
## coluna que pousou (`queda_na_agua`). O slot e o mesmo pool de 12 -- um pool proprio do `RainFx`
## dobraria o teto aritmetico do §3.6 sem comprar nada, que e o braço rejeitado do §3.10d, e com a
## queda vale a mesma regra: o que ela ganha e uma **origem**, nao uma vaga nova.
func _anel(x: int, z: int, plano: float, src: int = RING_SRC_CORPO) -> void:
	var i := _next_ring
	_next_ring = (_next_ring + 1) % RING_POOL
	var node: MeshInstance3D = _rings[i]
	node.position = Vector3(float(x) + 0.5, plano, float(z) + 0.5)
	node.scale = Vector3(0.6, 1.0, 0.6)
	node.visible = true
	# Recomeca o fade: sem isto o anel reaproveitado do pool nasceria com o `vida` do
	# ultimo uso e apareceria ja desbotado.
	(node.material_override as ShaderMaterial).set_shader_parameter(&"vida", 0.0)
	_ring_life[i] = RING_LIFE
	_ring_src[i] = src


## Os dois compradores do mesmo pool de 4 emissores passam por aqui, e a diferença entre eles
## é toda de **cadência**, não de nó: o `amount` continua `BUBBLE_AMOUNT`, então
## `teto_particulas()` sai da mesma aritmética de 4 × 40 com a névoa ligada ou desligada. Os
## dois braços re-escrevem os parâmetros inteiros de propósito — um nó do pool que serviu de
## névoa no frame passado tem de voltar a ser bolha, senão a origem nova vaza no velho.
##
## * bolha: nasce no leito e sobe a coluna (`blocos` metros em `BUBBLE_LIFE` s), empuxo de
##   1,6 m/s² e chuto de 0,3–0,9 lidos do `_emissor` que a Fase 1 já montava;
## * névoa: nasce **no plano** e paira. A pluma sobe ~1,4 m na vida dela (0,9 s entre o chuto
##   de 0,6–1,8 m/s e o empuxo de 0,35 m/s², um quarto do da bolha) porque vapor no pé da
##   queda não tem coluna para subir — o que ele tem é ar. O `spread` abre de 58° para 74°
##   porque o impacto de um lençol d'água espirra para os lados, enquanto a bolha do corpo que
##   mergulha sai em linha reta do ponto de entrada.
func _borbulha(x: int, z: int, plano: float, blocos: int, src: int) -> void:
	var i := _next_bubble
	_next_bubble = (_next_bubble + 1) % BUBBLE_POOL
	var node: GPUParticles3D = _bubbles[i]
	var pm := node.process_material as ParticleProcessMaterial
	if src == BOLHA_SRC_NEVOA:
		node.position = Vector3(float(x) + 0.5, plano + 0.05, float(z) + 0.5)
		node.lifetime = NEVOA_LIFE
		pm.gravity = Vector3(0.0, 0.35, 0.0)
		pm.spread = 74.0
		pm.initial_velocity_min = 0.6
		pm.initial_velocity_max = 1.8
	else:
		node.position = Vector3(float(x) + 0.5, plano - float(blocos) + 0.25, float(z) + 0.5)
		node.lifetime = BUBBLE_LIFE
		pm.gravity = Vector3(0.0, 1.6, 0.0)
		pm.spread = 58.0
		pm.initial_velocity_min = 0.3
		pm.initial_velocity_max = 0.9
	node.restart()
	# A vida registrada é a do emissor, não uma constante: `_decair` e `_vivos` têm de cortar o
	# slot na mesma hora em que o último grão morre, ou a névoa contaria como viva 0,5 s depois.
	_bubble_life[i] = node.lifetime
	_bubble_src[i] = src


func _decair(delta: float) -> void:
	for i in _splash_life.size():
		if _splash_life[i] > 0.0:
			_splash_life[i] -= delta
	for i in _ring_life.size():
		if _ring_life[i] > 0.0:
			_ring_life[i] -= delta
			if _ring_life[i] <= 0.0:
				(_rings[i] as MeshInstance3D).visible = false
			else:
				var vida := 1.0 - _ring_life[i] / RING_LIFE
				var node: MeshInstance3D = _rings[i]
				var d := lerpf(0.6, RING_DIAM, vida)
				node.scale = Vector3(d, 1.0, d)
				# O uniforme mora no material do node, nao no node: `MeshInstance3D` nao tem
				# `set_shader_parameter` (medido em `.tools/shader_param_probe.gd`, onde a
				# busca devolve `mat=true mi=false`; com a chamada errada a corrida headless
				# imprimia um SCRIPT ERROR por frame de anel vivo). Cada anel do pool tem o
				# proprio `ShaderMaterial`, entao escrever ali e escrever naquele anel.
				(node.material_override as ShaderMaterial).set_shader_parameter(&"vida", vida)
	for i in _bubble_life.size():
		if _bubble_life[i] > 0.0:
			_bubble_life[i] -= delta


static func _vivos(arr: PackedFloat32Array, n: int) -> int:
	var k := 0
	for i in n:
		if arr[i] > 0.0:
			k += 1
	return k


## Quantos anéis vivos são de um doador. A vida não diz a origem e a origem não diz a
## vida — as duas arrays se cruzam aqui, no mesmo endereço de custo do `_vivos`.
static func _vivos_src(arr: PackedFloat32Array, src: PackedInt32Array, dono: int) -> int:
	var k := 0
	for i in arr.size():
		if arr[i] > 0.0 and src[i] == dono:
			k += 1
	return k
