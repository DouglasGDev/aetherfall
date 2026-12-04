extends SceneTree
## Sonda de mancha da 34 — as duas metades da queixa que o `_veg34_repro.gd` não alcança.
##
## O dono pediu duas coisas que são **geometria**, não tempo:
##
## · *"tem muita vitoria regia na agua, tem que ser menos"* — o censo do repro fecha
##   `nenufar=510` de `2321` vivas (22 %), mas isso não diz **onde**: se as 510 estão espalhadas uma por
##   corpo d'água ou dez lado a lado no mesmo espelho. A régua daqui é por **corpo conexo** de lâmina rasa
##   (a célula que o próprio nenufar exige), com cobertura, espaçamento e o motivo de recusa lido do campo.
## · *"os matos nao ser por blocos mas pro area, misturar... nao quero deixar a entende que é por
##   quadrado"* e *"ta repetindo m,uitoi"* — isso é **tamanho de mancha** e **mistura**. Um matagal de
##   verdade tem pé em grupo: a pergunta é quantas plantas vivem isoladas no próprio quadrado, qual o
##   diâmetro do maior pedaço contíguo de uma espécie, e se a espécie do vizinho é a mesma.
##
## Nada aqui reimplementa regra (#267, a mesma pena do #67): a aptidão do nenufar sai de
## `_ler_ambiente(x, z)` + `_recusa_motivo(i, V_NENUFAR)` do próprio estado, e o `_e_lamina` que a cláusula
## usa é `world.water_cells_at(x, z)` — a identidade que o comentário de `vegetation.gd:793-798` afirma,
## conferida e não assumida. A única geometria que a sonda escreve é a **dela** (rótulo de componente), e
## ela não toca no estado.
##
## A testemunha do "por quadrado" não pode ser um adjetivo, então o índice de agregação tem **modelo nulo**:
## as mesmas colunas ocupadas, as mesmas espécies com mesma contagem, os rótulos embaralhados entre si.
## Se a vizinhança da mesma espécie observada é igual à do nulo, a flora não está em manchas — está
## **sorteada**, e é isso que o olho lê como "repetindo". O RNG do embaralhamento é **da sonda** (semente
## própria, impressa) e não o `_rng` do mundo: ele não pode mover a determinismo da simulação, e dizer de
## onde vem o número é o mandato 1.
##
## Rodar assim, na branch:
## `.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://.tools/_veg34_manchas.gd`

const MAIN_SCENE: String = "res://src/main.tscn"
## Vigia do boot (#216 — corrida sem sentinela terminal é indistinguível de corrida travada).
const TETO_ESPERA: int = 2400
## Vizinhança de **área**, não de grade: os oito em torno. É a forma que "mancha" tem quando o olho do
## dono julga "um pedaço de mato" e não "um quadrado com planta".
const VIZ8: Array[Vector2i] = [
	Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
	Vector2i(-1, 0), Vector2i(1, 0),
	Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
]
## Os quatro que contam cada par **uma vez** (direita, e a linha de baixo inteira). Sem isso o índice de
## agregação sairia com o dobro do numerador e do denominador e a razão não mudaria, mas a linha impressa
## deixaria de ser par de vizinhos e viria "meia vez" em algum lugar da conta.
const VIZ4: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]
## Baldes de tamanho de mancha. O `1` é a queixa: planta sozinha no quadrado.
const BALDES: Array[int] = [1, 2, 4, 9, 24]
## Vizinhança de **corpo**, 4-) — a água não faz diagonal: duas lâminas que se tocam só pelo canto não são
## o mesmo espelho. Usada na inundação dos corpos d'água rasa.
const VIZ4A: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
## Baldes do histograma de ninfas por corpo, na ordem **crescente** e com o `0` explícito: a queixa é
## "tem muita", então o corpo sem nenhuma é informação, não sobra. Os rótulos impressos são
## `0 | 1 | 2-4 | 5-8 | 9-16 | 17+`, e um bucket a mais ou a menos no meio desloca todos os demais.
const BALDES_AGUA: Array[int] = [0, 1, 4, 8, 16]
## Semente e braços do modelo nulo. Cinco embaralhamentos bastam para a média e a dispersão saírem
## estáveis numa grade de 128 x 128 com ~2 300 rótulos; mais que isso é gasto, não régua.
const SEM_NULO: int = 20261203
const NULOS: int = 5

var _main: Node = null
var _veg: Vegetation = null
var _world: VoxelWorld = null
var _w: int = 0
var _h: int = 0
var _n: int = 0
## A população lida **uma vez**, no quadro em que a sonda acorda: as contas de geometria têm de ser de um
## mesmo instante, senão um nascimento entre duas varreduras entra numa e sai da outra.
var _sp: PackedInt32Array = PackedInt32Array()
## Sentinela de veredito: começa **no vermelho**, pelo motivo que o r2 desta perna provou (a testemunha que
## vira constante — #44/#244). `A FIM` só sai `OK` com as **quatro** seções marcadas e as **sete**
## identidades de construção batendo — e é a gradação em `_veredito()` que escreve aqui, nunca o repouso.
var _ok: bool = false
## Cada seção que **terminou** marca aqui. Faltou marca, faltou seção, e isso é defeito de instrumento,
## não resultado do mundo.
var _marcas: Array[String] = []
## As grandezas que a sentinela confere, cada uma escrita pela seção que a mede. Sem este dicionário o
## `_veredito` não teria como graduar sem reimplementar a conta — e a regra da folha é que a sentinela
## **confere**, não que ela repete o laço. Uma chave que falta é o mesmo caso de uma marca que falta.
var _contas: Dictionary = {}


func _initialize() -> void:
	BlockDefs.init_tables()
	print("SONDA34B vizinhos=8 baldes=%s nulos=%d sem=%d" % [str(BALDES), NULOS, SEM_NULO])
	_corre.call_deferred()


func _corre() -> void:
	await process_frame
	var ps: PackedScene = load(MAIN_SCENE)
	_main = ps.instantiate()
	root.add_child(_main)
	var espera: int = 0
	while espera < TETO_ESPERA:
		await process_frame
		espera += 1
		if _main.vegetation == null or _main.world == null or _main.world.gen == null:
			continue
		if _main.world.pending_meshes() == 0 and int(_main.vegetation.live_total()) > 0:
			break
	_veg = _main.vegetation
	_world = _main.world
	_w = _veg.grid_w()
	_h = _veg.grid_h()
	_n = _w * _h
	_sp = _veg._sp.duplicate()
	var vivas: int = int(_veg.live_total())
	print("A boot espera_quadros=%d tick=%d grade=%dx%d colunas=%d vivas=%d" % [
		espera, int(_main.clock.tick), _w, _h, _n, vivas])
	_pop(vivas)
	_manchas()
	_mistura()
	_corpos()
	_veredito(vivas)


func _ix(x: int, z: int) -> int:
	return z * _w + x


func _dentro(x: int, z: int) -> bool:
	return x >= 0 and z >= 0 and x < _w and z < _h


## A população por espécie, com a fatia que o dono vê repetir. `top2` é o número da queixa: duas espécies
## sobre dez segurando a maior parte do mundo é "tudo igual", não importa quão bonita seja cada malha.
func _pop(vivas: int) -> void:
	var cen := PackedInt32Array()
	cen.resize(Vegetation.SP_COUNT)
	for i: int in _n:
		cen[_sp[i]] += 1
	var partes: Array = []
	var soma: int = 0
	var maiores: Array = []
	for sp: int in range(Vegetation.V_CAPIM, Vegetation.SP_COUNT):
		soma += cen[sp]
		partes.append("%s=%d" % [Vegetation.SP_NOMES[sp], cen[sp]])
		maiores.append(cen[sp])
	maiores.sort()
	var top2: int = int(maiores[maiores.size() - 1]) + int(maiores[maiores.size() - 2])
	print("A POP vivas_lidas=%d soma_das_especies=%d topo2=%d (%.1f%%) %s" % [
		vivas, soma, top2, 100.0 * float(top2) / float(maxi(1, soma)), " ".join(partes)])
	# A conferência com o censo do próprio estado: se a minha varredura e o `census()` divergem, a
	# divergência é da sonda (dois instantes lidos), não do mundo.
	var cs: Array = _veg.census()
	var soma_cs: int = 0
	for sp: int in range(Vegetation.V_CAPIM, Vegetation.SP_COUNT):
		soma_cs += int(cs[sp])
	print("A POP_CONFERE sonda=%d census=%d live_total=%d bate=%s" % [
		soma, soma_cs, vivas, str(soma == vivas and soma == soma_cs)])
	_contas["vivas"] = vivas
	_contas["soma_especies"] = soma
	_contas["soma_census"] = soma_cs
	_contas["nenufar_censo"] = int(cs[Vegetation.V_NENUFAR])
	_marcas.append("pop")


## O tamanho das manchas por espécie. Componente conexo pela vizinhança de **oito**, porque a queixa é de
## área: duas plantas na diagonal são o mesmo pé de mato para o olho, e só não são para a grade.
func _manchas() -> void:
	var total_celulas: int = 0
	var total_solit: int = 0
	for sp: int in range(Vegetation.V_CAPIM, Vegetation.SP_COUNT):
		var rot := PackedInt32Array()
		rot.resize(_n)
		rot.fill(-1)
		var celulas: int = 0
		var comps: int = 0
		var maior: int = 0
		var solit: int = 0
		var em4: int = 0
		var hist: Array[int] = [0, 0, 0, 0, 0, 0]
		for i: int in _n:
			if _sp[i] != sp or rot[i] >= 0:
				continue
			# Inundação iterativa com rótulo marcado na **entrada** da pilha: marcar ao sair faria a mesma
			# coluna entrar duas vezes por dois vizinhos e o tamanho sair maior que a espécie.
			var pilha: Array[int] = [i]
			rot[i] = comps
			var tam: int = 0
			while pilha.size() > 0:
				var c: int = pilha.pop_back()
				tam += 1
				var cx: int = c % _w
				var cz: int = c / _w
				for v: Vector2i in VIZ8:
					var nx: int = cx + v.x
					var nz: int = cz + v.y
					if not _dentro(nx, nz):
						continue
					var ni: int = _ix(nx, nz)
					if _sp[ni] == sp and rot[ni] < 0:
						rot[ni] = comps
						pilha.append(ni)
			comps += 1
			celulas += tam
			maior = maxi(maior, tam)
			if tam == 1:
				solit += 1
			if tam >= 4:
				em4 += 1
			var b: int = BALDES.size()
			for k: int in BALDES.size():
				if tam <= BALDES[k]:
					b = k
					break
			hist[b] += 1
		var share: float = 100.0 * float(solit) / float(maxi(1, comps))
		print("A MANCHA sp=%s celulas=%d comps=%d media=%.2f maior=%d solitarias=%d (%.1f%%) \
em_mancha_ge4=%d hist_1_2_3a4_5a9_10a24_25+=%s" % [
			Vegetation.SP_NOMES[sp], celulas, comps,
			float(celulas) / float(maxi(1, comps)), maior, solit, share, em4, str(hist)])
		total_celulas += celulas
		total_solit += solit
	# O modelo nulo, uma só vez sobre a população inteira (não por espécie): mesmas colunas ocupadas,
	# mesmos rótulos embaralhados entre elas. A razão observado/esperado é o índice de agregação.
	var obs: int = _pares_iguais(_sp)
	var pares_viz: int = _pares_vizinhos(_sp)
	var esper: Array[int] = []
	for k: int in NULOS:
		esper.append(_pares_iguais(_nulo(k)))
	var soma_e: int = 0
	var e_min: int = 0
	var e_max: int = 0
	for k: int in esper.size():
		var e: int = int(esper[k])
		soma_e += e
		if k == 0 or e < e_min:
			e_min = e
		if k == 0 or e > e_max:
			e_max = e
	var med: float = float(soma_e) / float(maxi(1, esper.size()))
	print("A AGREGACAO pares_vizinhos=%d pares_iguais_obs=%d fracao_obs=%.3f nulo_medio=%.1f \
nulo_intervalo=[%d,%d] indice=%.3f" % [
		pares_viz, obs, float(obs) / float(maxi(1, pares_viz)), med, e_min, e_max,
		float(obs) / maxf(1.0, med)])
	_contas["celulas_manchas"] = total_celulas
	_contas["solitarias"] = total_solit
	_contas["pares_iguais_obs"] = obs
	_contas["pares_vizinhos"] = pares_viz
	_marcas.append("manchas")


## Todos os pares de vizinhos **vivos**, mesma espécie ou não — o denominador da fração de agregação.
## Conta cada par uma vez, pela mesma janela `VIZ4` do numerador: trocar as duas janelas juntas não muda a
## razão, então o que esta função garante é que a linha impressa é par de vizinhos e não meia vez.
func _pares_vizinhos(lab: PackedInt32Array) -> int:
	var p: int = 0
	for i: int in _n:
		if lab[i] <= 0:
			continue
		var cx: int = i % _w
		var cz: int = i / _w
		for v: Vector2i in VIZ4:
			var nx: int = cx + v.x
			var nz: int = cz + v.y
			if not _dentro(nx, nz):
				continue
			if lab[_ix(nx, nz)] > 0:
				p += 1
	return p


## Os pares de vizinhos da **mesma** espécie, contados uma vez cada.
func _pares_iguais(lab: PackedInt32Array) -> int:
	var p: int = 0
	for i: int in _n:
		if lab[i] <= 0:
			continue
		var cx: int = i % _w
		var cz: int = i / _w
		for v: Vector2i in VIZ4:
			var nx: int = cx + v.x
			var nz: int = cz + v.y
			if not _dentro(nx, nz):
				continue
			if lab[_ix(nx, nz)] == lab[i]:
				p += 1
	return p


## O nulo: os mesmos rótulos, permutados entre as **mesmas** colunas ocupadas. Fisher-Yates sobre a lista
## de posições, com RNG próprio e semente impressa — o `_rng` do mundo não é tocado.
func _nulo(k: int) -> PackedInt32Array:
	var pos: Array[int] = []
	var rot: PackedInt32Array = PackedInt32Array()
	rot.resize(_n)
	for i: int in _n:
		if _sp[i] > 0:
			pos.append(i)
			rot[i] = _sp[i]
	var rng := RandomNumberGenerator.new()
	rng.seed = int(SEM_NULO) + k * 7919
	for j: int in range(pos.size() - 1, 0, -1):
		var m: int = rng.randi_range(0, j)
		var a: int = pos[j]
		var b: int = pos[m]
		var t: int = rot[a]
		rot[a] = rot[b]
		rot[b] = t
	return rot


## A mistura, no par de vizinhos e na janela: quantas espécies diferentes chegam a um pé de mato. É o
## "misturar" do pedido em unidade, e o contrário do índice de agregação — um diz se a espécie se ajunta, o
## outro se o pedaço tem cara de canteiro monocromático.
func _mistura() -> void:
	var pares_tot: int = 0
	var pares_iguais: int = 0
	var pares_duas_vivas: int = 0
	var janela_de_uma: int = 0
	var janela_zero: int = 0
	var distintas_soma: int = 0
	var nn_hist: Array[int] = [0, 0, 0, 0, 0, 0]
	var outras := {}
	for i: int in _n:
		if _sp[i] <= 0:
			continue
		var cx: int = i % _w
		var cz: int = i / _w
		outras.clear()
		var vivas_na_janela: int = 0
		for v: Vector2i in VIZ8:
			var nx: int = cx + v.x
			var nz: int = cz + v.y
			if not _dentro(nx, nz):
				continue
			var ni: int = _ix(nx, nz)
			if _sp[ni] > 0:
				vivas_na_janela += 1
				if _sp[ni] == _sp[i]:
					pares_iguais += 1
				else:
					outras[_sp[ni]] = true
		pares_tot += vivas_na_janela
		pares_duas_vivas += 1
		if vivas_na_janela == 0:
			janela_zero += 1
		elif outras.size() == 0:
			janela_de_uma += 1
		distintas_soma += outras.size()
		nn_hist[_nn_dist(i)] += 1
	var sozinhas: int = janela_zero
	var total_vivas: int = pares_duas_vivas
	## `pares_iguais_viz8` **não** é o `pares_iguais_obs` da seção de cima: aqui cada par entra duas vezes
	## (a janela é de oito e percorrida dos dois lados), ali uma só. A identidade `viz8 == 2 x obs` é o que
	## faz das duas seções uma conferência cruzada em vez de dois números parecidos.
	print("A MISTURA vivas=%d vizinhos_vivos_por_pe=%.2f pares_iguais_viz8=%d pares_diversos=%d \
fracao_mista=%.3f especies_distintas_no_bairro=%.2f janela_so_repetida=%d janela_vazia=%d" % [
		total_vivas, float(pares_tot) / float(maxi(1, total_vivas)), pares_iguais,
		pares_tot - pares_iguais, float(pares_tot - pares_iguais) / float(maxi(1, pares_tot)),
		float(distintas_soma) / float(maxi(1, total_vivas)), janela_de_uma, sozinhas])
	print("A NN_hist distancia=[1,2,3,4,5,>=6] %s" % str(nn_hist))
	_contas["mistura_lidas"] = total_vivas
	_contas["pares_iguais_viz8"] = pares_iguais
	_marcas.append("mistura")


## Distância (em colunas, Chebyshev) até a planta viva mais próxima, até o teto `5`; `0` = nenhuma no
## raio procurado. É o número do "por quadrado": se a vizinha mais perto está quase sempre a 1, o mundo é
## um tabuleiro; se está a 4+, é um canteiro com vão.
func _nn_dist(i: int) -> int:
	var cx: int = i % _w
	var cz: int = i / _w
	for r: int in range(1, 6):
		for dz: int in range(-r, r + 1):
			for dx: int in range(-r, r + 1):
				if absi(dx) != r and absi(dz) != r:
					continue
				var nx: int = cx + dx
				var nz: int = cz + dz
				if not _dentro(nx, nz):
					continue
				if _sp[_ix(nx, nz)] > 0:
					return r
	return 0


## Os corpos d'água rasa e ainfestação de nenufar dentro de cada um.
##
## Corpo = componente conexo (4-) das colunas com `water_cells_at == 1`, que é **exatamente** o portador
## que a cláusula do nenufar exige (`_e_lamina != 1 => REC_NENUFAR_FORA`). A aptidão não é reimplementada:
## pergunta-se ao `_ler_ambiente` + `_recusa_motivo` do estado, e o motivo sai nomeado pela tabela
## `MOTIVOS`. O custo é uma leitura de ambiente por coluna rasa, e ele é impresso como delta de `leituras`
## para a conta fechar com o que a sonda mexeu no instrumento.
func _corpos() -> void:
	var leituras0: int = int(_veg.stats().get("leituras", 0))
	var rasa := PackedInt32Array()
	rasa.resize(_n)
	var total_rasa: int = 0
	for z: int in _h:
		for x: int in _w:
			if _world.water_cells_at(x, z) == 1:
				rasa[_ix(x, z)] = 1
				total_rasa += 1
	var rot := PackedInt32Array()
	rot.resize(_n)
	rot.fill(-1)
	var corpos: Array = []
	for i: int in _n:
		if rasa[i] != 1 or rot[i] >= 0:
			continue
		var comps: int = corpos.size()
		var pilha: Array[int] = [i]
		rot[i] = comps
		var celulas: Array[int] = []
		while pilha.size() > 0:
			var c: int = pilha.pop_back()
			celulas.append(c)
			var cx: int = c % _w
			var cz: int = c / _w
			for v: Vector2i in VIZ4A:
				var nx: int = cx + v.x
				var nz: int = cz + v.y
				if not _dentro(nx, nz):
					continue
				var ni: int = _ix(nx, nz)
				if rasa[ni] == 1 and rot[ni] < 0:
					rot[ni] = comps
					pilha.append(ni)
		corpos.append(celulas)
	## As três somas que a sentinela confere no fim, e o histograma de infestação por corpo — tudo colhido
	## **na mesma** passada que percorre os corpos, porque a versão anterior contava `com_nenufar` numa
	## segunda varredura dos mesmos dados e nada garantia que as duas liam o mesmo instante.
	var soma_celulas: int = 0
	var aptas_tot: int = 0
	var vivas_tot: int = 0
	var dens_hist: Array[int] = [0, 0, 0, 0, 0, 0]
	var motivos := {}
	for k: int in Vegetation.MOTIVOS.size():
		motivos[Vegetation.MOTIVOS[k]] = 0
	var maiores: Array = []
	var com_nenufar: int = 0
	for c: int in corpos.size():
		var celulas: Array = corpos[c]
		var aptas: int = 0
		var vivas: int = 0
		for cc: int in celulas:
			var x: int = cc % _w
			var z: int = cc / _w
			_veg._ler_ambiente(x, z)
			var r: int = _veg._recusa_motivo(cc, Vegetation.V_NENUFAR)
			if r == Vegetation.REC_OK:
				aptas += 1
			else:
				var nome: String = String(Vegetation.MOTIVOS[clampi(r, 0, Vegetation.MOTIVOS.size() - 1)])
				motivos[nome] = int(motivos.get(nome, 0)) + 1
			if _sp[cc] == Vegetation.V_NENUFAR:
				vivas += 1
		var n_cel: int = celulas.size()
		soma_celulas += n_cel
		aptas_tot += aptas
		vivas_tot += vivas
		if vivas > 0:
			com_nenufar += 1
		var b: int = BALDES_AGUA.size()
		for k: int in BALDES_AGUA.size():
			if vivas <= BALDES_AGUA[k]:
				b = k
				break
		dens_hist[b] += 1
		## O corpo inteiro entra na lista **sem peneira**: a versão anterior só guardava corpo com 8+
		## células ou 4+ ninfas, e isso podia deixar o `A CORPO` inteiro vazio num mundo de espelhos
		## pequenos — a régua sumiria sem que nada no mundo tivesse mudado. O espaçamento, que é O(n ao quadrado) nas
		## ninfas, é que fica restrito aos cinco corpos impressos.
		maiores.append([n_cel, aptas, vivas, celulas])
	# Os cinco corpos maiores por célula rasa, com o espaçamento entre as ninfas do corpo.
	maiores.sort_custom(func(a, b): return int(a[0]) > int(b[0]))
	for k: int in mini(5, maiores.size()):
		var m: Array = maiores[k]
		var nn: Array = _nn_nenufar(m[3])
		print("A CORPO #%d rasa=%d aptas=%d nenufar=%d cobertura=%.1f%% nn_min=%d nn_medio=%.2f \
nn_max=%.2f" % [
			k, int(m[0]), int(m[1]), int(m[2]), 100.0 * float(m[2]) / float(maxi(1, int(m[1]))),
			int(nn[0]), float(nn[1]), float(nn[2])])
	var partes: Array = []
	for k: String in motivos.keys():
		if int(motivos[k]) > 0:
			partes.append("%s=%d" % [k, int(motivos[k])])
	print("A AGUA rasa=%d corpos=%d com_nenufar=%d aptas_tot=%d nenufar_vivo=%d cobertura=%.1f%% \
nenufar_por_corpo_com=%.2f nenufar_por_celula_rasa=%.3f" % [
		total_rasa, corpos.size(), com_nenufar, aptas_tot, vivas_tot,
		100.0 * float(vivas_tot) / float(maxi(1, aptas_tot)),
		float(vivas_tot) / float(maxi(1, com_nenufar)),
		float(vivas_tot) / float(maxi(1, total_rasa))])
	print("A AGUA histograma_ninfas_por_corpo_0_1_2a4_5a8_9a16_17+=%s" % str(dens_hist))
	print("A AGUA_RECUSAS %s" % (" ".join(partes) if partes.size() > 0 else "(nenhuma)"))
	var leituras1: int = int(_veg.stats().get("leituras", 0))
	print("A AGUA_CUSTO colunas_rasas=%d leituras_gastas=%d (delta de stats.leituras)" % [
		total_rasa, leituras1 - leituras0])
	_contas["celulas_corpos"] = soma_celulas
	_contas["rasa_total"] = total_rasa
	_contas["nenufar_por_corpo"] = vivas_tot
	_marcas.append("corpos")


## Espaçamento entre ninfas dentro de **um** corpo: mínimo, médio e o maior dos mínimos, em colunas.
## Varredura de raio `Chebyshev` sobre as ninfas do próprio corpo — a sonda roda uma vez, não por quadro,
## e o chamador só entrega os cinco corpos impressos justamente para o O(n ao quadrado) ficar onde o olho olha.
func _nn_nenufar(celulas: Array) -> Array:
	var vivas: Array[int] = []
	for cc: int in celulas:
		if _sp[cc] == Vegetation.V_NENUFAR:
			vivas.append(cc)
	if vivas.size() <= 1:
		return [0, 0.0, 0.0]
	var mn: int = 9999
	var soma: int = 0
	var mx: int = 0
	for a: int in vivas.size():
		var ax: int = vivas[a] % _w
		var az: int = vivas[a] / _w
		var melhor: int = 9999
		for b: int in vivas.size():
			if a == b:
				continue
			var d: int = maxi(absi(ax - (vivas[b] % _w)), absi(az - (vivas[b] / _w)))
			melhor = mini(melhor, d)
		mn = mini(mn, melhor)
		mx = maxi(mx, melhor)
		soma += melhor
	return [mn, float(soma) / float(vivas.size()), float(mx)]


## A sentinela, com as contas que cada seção deixou. Ela **não refaz** nenhuma varredura: conferir aqui
## reimplementando a régua é o rosto do #267 dentro do próprio instrumento. As sete identidades abaixo são
## verdades **de construção** — as mesmas colunas contadas por dois caminhos têm de bater — e se uma delas
## falha o defeito é da sonda, não do mundo. O par ninfas-censo x ninfas-em-corpo **não** é identidade e
## sai como diagnóstico com nome de motivo, porque uma ninfa cuja coluna deixou de ser lâmina rasa está
## viva e fora de corpo ao mesmo tempo.
func _veredito(vivas: int) -> void:
	var c := _contas
	var solitarias := int(c.get("solitarias", -1))
	var i1: bool = int(c.get("soma_especies", -1)) == vivas
	var i2: bool = int(c.get("soma_census", -1)) == vivas
	var i3: bool = int(c.get("celulas_manchas", -1)) == vivas
	var i4: bool = int(c.get("celulas_corpos", -1)) == int(c.get("rasa_total", -2))
	var i5: bool = int(c.get("pares_iguais_viz8", -1)) == 2 * int(c.get("pares_iguais_obs", -2))
	var i6: bool = int(c.get("pares_iguais_obs", -1)) <= int(c.get("pares_vizinhos", -2))
	var i7: bool = int(c.get("mistura_lidas", -1)) == vivas
	var i8: bool = _marcas.size() == 4
	var fora := int(c.get("nenufar_censo", 0)) - int(c.get("nenufar_por_corpo", 0))
	print("A VERDADE pop_campo=%s pop_censo=%s manchas_cobrem=%s corpos_cobrem=%s viz8_igual_2xviz4=%s \
iguais_le_vizinhos=%s mistura_igual_vivas=%s secoes=%d/4" % [
		str(i1), str(i2), str(i3), str(i4), str(i5), str(i6), str(i7), _marcas.size()])
	print("A VERDADE detalhe vivas=%d soma_especies=%d soma_census=%d celulas_manchas=%d \
celulas_corpos=%d rasa=%d obs=%d viz8=%d vizinhos=%d" % [
		vivas, int(c.get("soma_especies", -1)), int(c.get("soma_census", -1)),
		int(c.get("celulas_manchas", -1)), int(c.get("celulas_corpos", -1)),
		int(c.get("rasa_total", -1)), int(c.get("pares_iguais_obs", -1)),
		int(c.get("pares_iguais_viz8", -1)), int(c.get("pares_vizinhos", -1))])
	print("A NENUFAR censo=%d em_corpo_raso=%d fora_de_corpo=%d (viva em coluna que nao e mais lamina rasa) \
solitarias=%d" % [
		int(c.get("nenufar_censo", -1)), int(c.get("nenufar_por_corpo", -1)), fora, solitarias])
	_ok = i1 and i2 and i3 and i4 and i5 and i6 and i7 and i8
	print("A FIM %s marcas=%s" % [
		"manchas=OK" if _ok else "manchas=INCOMPLETO", str(_marcas)])
	quit(0 if _ok else 1)
