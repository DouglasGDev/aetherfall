extends SceneTree
## Sonda de reprodução da 34 — a queixa do dono tem duas metades, e nenhuma é adjetivo: "vc ve a paltna
## crecendo an frente e deposi uqando volta ela ta pequena ou sumiu, na ofaz muito sentido tem que ser algo
## como com o tempo que passa pra nao dar na cara". Esta folha é o item 3 do ciclo de trabalho da casa
## (reproduzir antes de corrigir) aplicado à flora: ela **não** propõe conserto, ela devolve o número de
## cada uma das três afirmações — crescendo na frente, voltou pequena, sumiu — com a causa lida do estado.
##
## Headless chega até aqui porque o que a frase nomeia é **estado** (`_sp`, `_st`, `_age`) e **índice de
## pool** (`_slot_de`), não pixel; a testemunha de shader continua sendo a `_veg33_janela.gd` da perna
## anterior e nada nesta perna mexe no material. A sessão, porém, é a **real** (`res://src/main.tscn`
## montado adiado — #258, medido na 33: `root.add_child()` dentro de `_initialize()` deixa os nós fora da
## árvore) por um motivo de caminho e não de comodidade: a morte por disturbio chega pelo `block_changed`
## do escoamento e da queda de bloco, e um `Vegetation.new()` solto nunca viu essa porta.
##
## A régua percorre os **arrays do próprio estado** e não reimplementa regra nenhuma (#267 — a mesma pena
## do #67, lida do lado do instrumento). Contar evento por **diferença de quadro** é a única forma de ver
## um estágio que **desce**: nenhuma das grandezas agregadas que o `stats()` publica (`crescidas`,
## `mortas_idade`, `nascidas`) distingue "morreu e renasceu broto no mesmo lugar" de "morreu e ficou
## vazio", e é exatamente essa distinção que a queixa cobra.
##
## **Emenda da primeira corrida, e ela é número:** o parágrafo abaixo estava falso e a sonda o provou
## sozinha. Guardar referência não dá snapshot — `sp_v` e o array vivo do campo são o **mesmo** buffer, e
## a varredura inteira devolveu `mortes=0 nascimentos=0 trocas=0` contra um `stats()` de `nascidas=624
## mortas_idade=174 mortas_disturbio=12` no mesmo trecho (`.tools/_veg34_repro_r1.log`). Snapshot aqui é
## `duplicate()`, e a linha `A CONFERENCIA` publicada no fim é a que não deixa um zero de instrumento
## voltar a ser lido como veredito do mundo.
##
## ~~O vão do COW dos `Packed*Array` é o que torna o laço barato: guardar a referência do quadro anterior
## custa zero, e a primeira escrita dentro de `vegetation.gd` duplica o buffer **do escritor**, deixando a
## minha referência nos valores velhos — snapshot por quadro sem `duplicate()`.~~
##
## Rodar assim, na branch:
## `.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://.tools/_veg34_repro.gd`

const MAIN_SCENE: String = "res://src/main.tscn"
## A janela tem de ser contada em **passos de simulação**, não em quadros: em headless não há vsync,
## então o `process_frame` dispara muito acima de 60 Hz e um laço fechado só por quadro veria uma
## fração dos passos que a régua pede. **600 passos = 30 s de relógio do mundo**, o suficiente para o
## capim (`CRESCER_PASSOS 200`) trocar de estágio duas vezes e para o cogumelo mais velho do boot
## (`VIDA_PASSOS 1 200`, com a idade que o `_idade_do_boot` já lhe deu) morrer de idade.
const PASSOS_ALVO: int = 600
## Guarda do laço (#216 — corrida sem sentinela terminal é indistinguível de corrida travada) e teto
## do boot abaixo.
const QUADROS: int = 6000
## Vigia do boot (#216 — corrida sem sentinela terminal é indistinguível de corrida travada).
const TETO_ESPERA: int = 2400
## Balde de distância do pé da planta até o jogador, em metros: "na frente" é o que ele vê, e a régua
## precisa dizer se o evento é perto ou longe dele, porque a queixa é de **visão**, não de censo.
const FAIXAS: Array[int] = [8, 16, 32]

var _main: Node = null
var _veg: Vegetation = null
var _fx: VegetationFx = null
var _n: int = 0
var _w: int = 0
## Veredito da conferência: a sonda sai com código **1** se ela mesma não viu o que o estado viu, para um
## zero de instrumento nunca sair da corrida como atestado.
##
## O default é **falso** e não verdadeiro, e a razão é uma corrida: a primeira versão desta sonda nasceu
## `true`, e o r2 (.tools/_veg34_repro_r2.log) quebrou dentro do `_atribui` com
## `SCRIPT ERROR: Invalid access to property or key '_slot_de' on a base object of type 'RefCounted
## (Vegetation)'.` — `_slot_de` é do **desenhador**, não do campo. O erro abortou a função antes de
## qualquer `print` dela, então `A DELTA stats`, `A CONFERENCIA`, `A FILA` e `A CENSO fim` não saíram e o
## rodapé mesmo assim publicou `A FIM conferencia=OK` com **exit 0**. Um veredito cujo estado de repouso é
## "aprovado" atesta exatamente o caso em que não foi medido — é o furo #44/#244 com o rosto desta folha
## (a testemunha que vira constante) e a regra que fica: **sentinela de veredito começa no vermelho**.
var _ok: bool = false
## Distingue "a conferência rodou e não bateu" de "a conferência nunca rodou": as duas saem com exit 1,
## mas só a segunda é defeito de instrumento, e é ela que o `A FIM` precisa nomear. É sentinela de
## **função**, não de conta: entra no último traço do `_atribui`, porque o r2 provou que um `SCRIPT ERROR`
## no meio dela leva embora o `A DELTA stats`, o `A CONFERENCIA`, o `A FILA` e o `A CENSO fim` de uma vez.
var _conferida: bool = false


func _initialize() -> void:
	# As tabelas de bloco são estáticas e nascem vazias: no jogo é o `_ready` do `main.gd` que as preenche.
	BlockDefs.init_tables()
	print("SONDA34A passos_alvo=%d teto_quadros=%d faixa=%s" % [PASSOS_ALVO, QUADROS, str(FAIXAS)])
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
		# `pending == 0` no quadro 1 é a fila ainda vazia, não o mundo pronto (a régua da 33).
		if _main.world.pending_meshes() == 0 and _veg_live() > 0:
			break
	_veg = _main.vegetation
	_fx = _main.vegetation_fx
	_w = _veg.grid_w()
	_n = _w * _veg.grid_h()
	var st0: Dictionary = _veg.stats()
	var dx0: Dictionary = _fx.diagnostics()
	print("A boot espera_quadros=%d tick=%d vivas=%d pools=%d instancias=%d tetos=%d resyncs=%d" % [
		espera, int(_main.clock.tick), _veg_live(), int(dx0.get("nodes", -1)),
		int(dx0.get("instancias", -1)), int(dx0.get("teto_soma", -1)), int(dx0.get("resyncs", -1))])
	print("A TINTA %s ALTURA=%d ESTAGIOS=%d crescer=%s vida=%s" % [
		str(VegetationFx.TINTA), VegetationFx.ALTURA.size(), Vegetation.ESTAGIOS,
		str(Vegetation.CRESCER_PASSOS), str(Vegetation.VIDA_PASSOS)])
	_corre_janela(int(st0.get("passos", 0)), st0, dx0)


func _veg_live() -> int:
	if _main.vegetation == null:
		return 0
	return int(_main.vegetation.live_total())


## A varredura quadro a quadro. Cada linha impressa é uma metade da queixa com unidade.
func _corre_janela(passos0: int, st0: Dictionary, dx0: Dictionary) -> void:
	# O vão do COW dos `Packed*Array` **não** existe por aqui, e a primeira corrida desta sonda é a prova
	# dela mesma: guardando só a referência, o laço inteiro devolveu `mortes=0 nascimentos=0 trocas=0`
	# enquanto o `stats()` do estado publicava `mortas_idade=174 nascidas=624` no mesmo trecho
	# (`.tools/_veg34_repro_r1.log`) — a referência "antiga" e o array vivo são o **mesmo** buffer, então
	# nunca há diferença a ver. Snapshot tem de ser cópia, e a régua de conferência abaixo é o que impede
	# um zero assim de voltar a passar por veredito.
	var sp: PackedInt32Array = _veg._sp.duplicate()
	var st: PackedInt32Array = _veg._st.duplicate()
	var age: PackedInt32Array = _veg._age.duplicate()
	var sp_v: PackedInt32Array = sp.duplicate()
	var st_v: PackedInt32Array = st.duplicate()
	var age_v: PackedInt32Array = age.duplicate()
	# Morte registrada por coluna: a **reposta** é o que responde "voltou pequena", e só existe sabendo o
	# estágio e a espécie que se perderam ali.
	var morte_sp := PackedInt32Array()
	morte_sp.resize(_n)
	morte_sp.fill(-1)
	var morte_f := PackedInt32Array()
	morte_f.resize(_n)
	var q: int = 0
	# A janela fecha contra o **contador do próprio estado** (`passos0`, lido do `stats()` antes do laço) e
	# não contra o quadro: em headless não há vsync, então quadro não é unidade de tempo.
	var passos_lidos: int = 0
	# Contadores da janela.
	var mortes: int = 0
	var nascimentos: int = 0
	var trocas: int = 0
	var saltos_cima: int = 0
	var saltos_baixo: int = 0
	var idade_reiniciada: int = 0
	var maior_salto: int = 0
	var saltos_perto: int = 0
	var mortes_perto: int = 0
	var repostas := [0, 0, 0]
	var reposta_imediata: int = 0
	var reposta_soma_quadros: int = 0
	var viva_sem_slot_pico: int = 0
	var quadros_com_resync: int = 0
	var bases_moveram: int = 0
	var base_prev: PackedFloat32Array = _veg._base.duplicate()
	var perto := [0, 0, 0, 0]
	while q < QUADROS:
		await process_frame
		q += 1
		passos_lidos = int(_veg._passos) - passos0
		if passos_lidos >= PASSOS_ALVO:
			break
		sp = _veg._sp.duplicate()
		st = _veg._st.duplicate()
		age = _veg._age.duplicate()
		var sem: int = 0
		for i: int in _n:
			var a: int = sp_v[i]
			var b: int = sp[i]
			if a != b:
				if a > 0 and b == 0:
					mortes += 1
					morte_sp[i] = a
					morte_f[i] = q
					if _perto(i):
						mortes_perto += 1
				elif a == 0 and b > 0:
					nascimentos += 1
					if morte_sp[i] > 0:
						repostas[clampi(st[i], 0, 2)] += 1
						if q - morte_f[i] <= 1:
							reposta_imediata += 1
						reposta_soma_quadros += q - morte_f[i]
						if _perto(i):
							perto[3] += 1
				elif a > 0 and b > 0:
					trocas += 1
			elif a > 0:
				var da: int = st[i] - st_v[i]
				if da > 0:
					saltos_cima += 1
					maior_salto = maxi(maior_salto, da)
					if _perto(i):
						saltos_perto += 1
				elif da < 0:
					saltos_baixo += 1
				# A espécie voltou a mesma e a **idade caiu**: `_pôr` só escreve `_age` e o único caminho
				# de cair é `_matar` + `_pôr` na mesma coluna entre duas leituras. É a morte que o par
				# `sp` sozinho não vê, e é ela que fecha a conta da `A CONFERENCIA`.
				if age[i] < age_v[i]:
					idade_reiniciada += 1
			if b > 0 and _fx._slot_de[i] < 0:
				sem += 1
		viva_sem_slot_pico = maxi(viva_sem_slot_pico, sem)
		if _fx._resync_ate >= 0:
			quadros_com_resync += 1
		var bb: PackedFloat32Array = _veg._base.duplicate()
		if bb != base_prev:
			for i: int in _n:
				if bb[i] != base_prev[i]:
					bases_moveram += 1
			base_prev = bb
		sp_v = sp
		st_v = st
		age_v = age
	var st1: Dictionary = _veg.stats()
	var dx1: Dictionary = _fx.diagnostics()
	print("A JANELA quadros=%d passos_de_sim=%d tempo_s=%.2f quadros_por_passo=%.2f vivas=%d->%d" % [
		q, passos_lidos, float(passos_lidos) / 20.0,
		(float(q) / float(maxi(1, passos_lidos))),
		int(st0.get("vivas", 0)), int(st1.get("vivas", 0))])
	print("A EVENTOS mortes=%d nascimentos=%d trocas=%d saltos_cima=%d saltos_baixo=%d maior_salto=%d \
idade_reiniciada=%d bases_recarimbadas=%d" % [mortes, nascimentos, trocas, saltos_cima, saltos_baixo,
		maior_salto, idade_reiniciada, bases_moveram])
	var rep: int = repostas[0] + repostas[1] + repostas[2]
	print("A REPOSTA total=%d por_estagio=%s imediata=%d atraso_medio_quadros=%s \
voltou_pequena=%d (%.1f%% das mortes)" % [
		rep, str(repostas), reposta_imediata,
		("%.1f" % (float(reposta_soma_quadros) / float(rep))) if rep > 0 else "n/a",
		repostas[0], (100.0 * float(repostas[0]) / float(mortes)) if mortes > 0 else 0.0])
	print("A PERTO do jogador faixas=%s mortes_perto=%d saltos_perto=%d reposta_perto=%d vivas_lidas=%d" % [
		str(FAIXAS), mortes_perto, saltos_perto, perto[3], int(st1.get("vivas", 0))])
	print("A CORPO viva_sem_slot_pico=%d quadros_com_resync=%d/%d resyncs=%d->%d realocacoes=%d \
alem_teto=%d reescritos=%d deficit=%d" % [
		viva_sem_slot_pico, quadros_com_resync, q, int(dx0.get("resyncs", 0)),
		int(dx1.get("resyncs", 0)), int(dx1.get("realocacoes", 0)), int(dx1.get("alem_teto", 0)),
		int(dx1.get("reescritos_de_realocacao", 0)), int(dx1.get("deficit_pior_quadro", 0))])
	_atribui(st0, st1, morte_sp, morte_f, q, {
		"mortes": mortes, "nascimentos": nascimentos, "trocas": trocas,
		"idade_reiniciada": idade_reiniciada})
	_tabela_ciclo()
	print("A FIM %s" % ("conferencia=OK" if _ok else
			("conferencia=NAO_CORREU" if not _conferida else "conferencia=MUDA")))
	quit(0 if (_ok and _conferida) else 1)


## O jogador está a menos de `FAIXAS[0]` metros do pé da coluna? "na frente" é isto, e a régua não pode
## confundir um evento a 60 m com um que ele viu.
func _perto(i: int) -> bool:
	if _main.player == null:
		return false
	var p: Vector3 = _main.player.global_position
	var dx: float = float(i % _w) + 0.5 - p.x
	var dz: float = float(i / _w) + 0.5 - p.z
	return dx * dx + dz * dz < float(FAIXAS[0] * FAIXAS[0])


## A atribuição sai de três leituras, nenhuma delas reimplementada: os **contadores de morte** do estado
## (que já nomeiam idade/seca/disturbio/pasto), a **recusa** da coluna morta perguntada ao próprio código
## embarcado, e o censo por espécie. Uma coluna morta que hoje passa em `_recusa_motivo` é "sumiu e o
## campo diz que ela ainda deveria estar ali"; uma que falha tem a causa nomeada pela tabela `MOTIVOS`.
##
## As 186 mortes do r3 saem classificadas em quatro baldes que são, cada um, uma cara diferente da queixa
## do dono: `repostas_mesma` é o "**voltou pequena**" (a mesma espécie volta no lugar, com idade zero),
## `reocupadas_outra` é troca legítima de espécie, `seguem_vazias` é o "**sumiu**" e, dentro dele,
## `corpo_sem_planta` é o caso mais grave — a coluna está vazia no estado e o desenhador ainda tem um slot
## carimbado nela, que é corpo no ar. O `ainda_aptas` corta os três baldes pela regra do próprio campo.
func _atribui(st0: Dictionary, st1: Dictionary, morte_sp: PackedInt32Array,
		morte_f: PackedInt32Array, q: int, ev: Dictionary) -> void:
	var motivos := {}
	for k: int in Vegetation.MOTIVOS.size():
		motivos[Vegetation.MOTIVOS[k]] = 0
	var ainda_aptas: int = 0
	var sem_corpo: int = 0
	var reocupadas: int = 0
	var repostas_mesma: int = 0
	var seguem_vazias: int = 0
	var mortas_lidas: int = 0
	for i: int in _n:
		if morte_sp[i] <= 0:
			continue
		mortas_lidas += 1
		if morte_sp[i] == _veg._sp[i] and _veg._sp[i] > 0:
			repostas_mesma += 1
		elif _veg._sp[i] > 0:
			reocupadas += 1
		else:
			seguem_vazias += 1
			if _fx._slot_de[i] >= 0:
				sem_corpo += 1
		# A pergunta vai a **toda** coluna morta, e não só à que foi re-posta — que era o formato do r3 e o
		# motivo de `A CAUSA POR RECUSA` ter somado 6 contra 186 mortes lidas: o `continue` do ramo
		# "espécie mudou" também engolia o ramo "coluna segue vazia", e o ramo vazio é justamente a
		# queixa do dono ("volta e ela **sumiu**"). Perguntar a uma coluna vazia é válido: a pergunta é
		# "o portador da espécie X ainda mora aqui?", e não "o que há aqui agora?".
		# `_ler_ambiente` antes da pergunta, e não de brinde: `_recusa_motivo` lê os campos de rascunho
		# `_e_bioma`/`_e_solo`/`_e_umid` da **última** coluna varrida, que é exatamente a armadilha que o
		# comentário de `_aptidao` (vegetation.gd:884-889) nomeia — sem esta linha o `A CAUSA POR RECUSA`
		# julgaria duzentas colunas mortas com o ambiente de uma só, e o bucket sairia com um motivo
		# verossímilo e falso. O custo é uma leitura por coluna morta, num caminho de fim de corrida que
		# roda **depois** de `st1` ter sido lido, então os contadores que ela mexe não são publicados.
		_veg._ler_ambiente(i % _w, i / _w)
		var r: int = _veg._recusa_motivo(i, morte_sp[i])
		if r == Vegetation.REC_OK:
			ainda_aptas += 1
		else:
			var nome: String = String(Vegetation.MOTIVOS[clampi(r, 0, Vegetation.MOTIVOS.size() - 1)])
			motivos[nome] = int(motivos.get(nome, 0)) + 1
	print("A MORTES_LIDAS colunas=%d repostas_mesma=%d reocupadas_outra=%d seguem_vazias=%d \
ainda_aptas=%d corpo_sem_planta=%d" % [
		mortas_lidas, repostas_mesma, reocupadas, seguem_vazias, ainda_aptas, sem_corpo])
	var pares: Array = []
	for k: String in motivos.keys():
		if int(motivos[k]) > 0:
			pares.append("%s=%d" % [k, int(motivos[k])])
	print("A CAUSA POR RECUSA %s" % (" ".join(pares) if pares.size() > 0 else "(nenhuma)"))
	var d := {}
	var chaves: Array[String] = ["nascidas", "crescidas", "espalhadas", "mortas_idade", "mortas_seca",
			"mortas_disturbio", "mortas_pastos", "podadas", "transbordos", "colhidas",
			"amostradas", "amostras_vazias", "leituras"]
	for k: String in chaves:
		d[k] = int(st1.get(k, 0)) - int(st0.get(k, 0))
	var diff: Array = []
	for k: String in chaves:
		diff.append("%s=%d" % [k, int(d[k])])
	print("A DELTA stats %s" % " ".join(diff))
	# A conferência, e ela é a razão de esta sonda existir depois do r1. Três contas, cada uma de um lado
	# diferente do mesmo fato:
	#   · `vivas` **telescopa** — a soma das diferenças por quadro é exatamente a variação da população,
	#     qualquer que seja a cadência, porque cada coluna só entra e sai do array por uma transição;
	#   · toda morte do campo aparece na varredura como **vazio**, **troca de espécie** ou **idade
	#     reiniciada**, e uma morte com as três caras ausentes é a sonda cega, não o mundo quieto;
	#   · as nascidas somam do mesmo jeito, pelo lado inverso.
	var vivas_campo: int = int(st1.get("vivas", 0)) - int(st0.get("vivas", 0))
	var vivas_sonda: int = int(ev.get("nascimentos", 0)) - int(ev.get("mortes", 0))
	var mortas_campo: int = int(d["mortas_idade"]) + int(d["mortas_seca"]) \
			+ int(d["mortas_disturbio"]) + int(d["mortas_pastos"])
	var mortas_sonda: int = int(ev.get("mortes", 0)) + int(ev.get("trocas", 0)) \
			+ int(ev.get("idade_reiniciada", 0))
	var nascas_campo: int = int(d["nascidas"]) + int(d["espalhadas"])
	var nascas_sonda: int = int(ev.get("nascimentos", 0)) + int(ev.get("trocas", 0)) \
			+ int(ev.get("idade_reiniciada", 0))
	var viu_algo: bool = mortas_sonda > 0 or nascas_sonda > 0
	# `campo_moveu` é a quarta perna do veredito e não sobra: uma janela em que nada se move satisfaz as
	# três contas por vacuidade, e "o mundo não andou" é defeito da corrida, não atestado de flora quieta.
	var campo_moveu: bool = mortas_campo > 0 or nascas_campo > 0 or int(d["crescidas"]) > 0
	_ok = (vivas_campo == vivas_sonda) and (mortas_sonda >= mortas_campo) \
			and (nascas_sonda >= nascas_campo) and campo_moveu
	print("A CONFERENCIA vivas(campo=%d sonda=%d) mortas(campo=%d sonda=%d) nascas(campo=%d sonda=%d) \
sonda_viu=%s campo_morreu=%d %s" % [vivas_campo, vivas_sonda, mortas_campo, mortas_sonda,
		nascas_campo, nascas_sonda, str(viu_algo), mortas_campo,
		"CONFERENCIA_OK" if _ok else "CONFERENCIA_MUDA"])
	print("A FILA due=%d/%d sujo=%d/%d resync_flag=%s podadas=%d transbordos=%d" % [
		int(st1.get("due", -1)), int(st1.get("due_max", -1)), int(st1.get("sujo", -1)),
		int(st1.get("sujo_max", -1)), str(st1.get("resync", null)),
		int(st1.get("podadas", 0)), int(st1.get("transbordos", 0))])
	var censo: Array = []
	for sp: int in range(Vegetation.V_CAPIM, Vegetation.SP_COUNT):
		censo.append("%s=%d" % [Vegetation.SP_NOMES[sp], int(st1.get(String(Vegetation.SP_NOMES[sp]), 0))])
	print("A CENSO fim %s" % " ".join(censo))
	_conferida = true


## A régua do "não dar na cara": quanto tempo tem cada estágio e de quanto é o salto de escala entre
## eles. É o número contra o qual a perna troca o degrau por rampa — publicado antes do conserto para o
## verde não ser adjetivo.
func _tabela_ciclo() -> void:
	var t: PackedFloat32Array = VegetationFx.TINTA
	for sp: int in range(Vegetation.V_CAPIM, Vegetation.SP_COUNT):
		var cr: int = int(Vegetation.CRESCER_PASSOS[sp])
		var vida: int = int(Vegetation.VIDA_PASSOS[sp])
		var h: float = float(VegetationFx.ALTURA[sp])
		var salto: float = 0.0
		if t.size() > 1:
			salto = 100.0 * (float(t[1]) / float(t[0]) - 1.0)
		print("A CICLO sp=%s crescer_s=%.1f vida_s=%.1f estagios_na_vida=%d altura_m=%.2f \
salto_de_escala_0→1=%.1f%%" % [
			Vegetation.SP_NOMES[sp], float(cr) / 20.0, float(vida) / 20.0,
			(int(vida) / maxi(1, cr)) + 1, h, salto])
	var vazio: int = _n - int(_veg.live_total())
	print("A AMOSTRAGEM colunas=%d vazias=%d amostras_por_seg=%d leituras_por_coluna_por_seg=%.3f \
mudancas_por_seg=%d" % [
		_n, vazio, Vegetation.AMOSTRAS_POR_PASSO * 20,
		float(Vegetation.AMOSTRAS_POR_PASSO * 20) / float(_n),
		Vegetation.MUDANCAS_POR_PASSO * 20])
