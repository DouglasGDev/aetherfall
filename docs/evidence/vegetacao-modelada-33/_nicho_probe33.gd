extends SceneTree
## Sonda de instrumento (gitignored): o censo do gate devolve três espécies em **zero com recusa
## nomeada** (`taipa=0`, `flor_amarela=0`, `flor_roxa=0`) e o dossiê 33 §7 tinha medido **167** colunas de
## margem encostada para a taipa. A pergunta que a folha do dono não fecha com adjetivo — *"se algum bloco
## de terra com grama tiver na água nascer outros tipos de vegetação"* — é: o zero é **nicho comido** por
## uma espécie julgada antes, é **regra insatisfaçável**, ou é **sorteio que não chega**?
##
## A v1 desta sonda respondeu errado duas vezes e as duas foram lidas no próprio log, não em corrida:
## - o balde estava guardado em `m + 1` e impresso com o rótulo de índice `k`, então **todo motivo saía
##   com o nome do vizinho** (a linha da taipa dizia `bioma=3409` onde o número era `solo`);
## - `REC_OK = -1` caía no índice `motivos.size()`, que é **exatamente** o slot do `REC_NENUFAR_FORA = 9`
##   depois do `+1` — e a linha do nenufar saiu `passa=10584` sobre um mundo de 16 384 colunas.
## Agora: motivo `m` no índice `m`, `OK` no índice `motivos.size()`, e a soma das faixas é conferida
## contra `n` em cada linha, porque uma régua que não bate com o total do mapa não mede nada.
##
## O que a sonda acrescentou para decidir com número, e não com opinião: `_recusa_motivo(i, sp)` **não
## depende da ordem** (quem multiplica o bucket é `_aptidao_de`, e a sonda chama a pergunta crua), então
## três ordens candidatas são julgadas sobre **o mesmo mundo, na mesma corrida**. Zero com `OK` em outra
## ordem é nicho comido; zero sem `OK` nenhum é regra que não se satisfaz — e as duas saídas pedem
## consertos diferentes, uma na `ORDEM_APTIDAO`, outra na tabela de umidade.
##
## Custo declarado: a varredura chama `_ler_ambiente` por coluna por espécie, então **não** é o caminho
## quente — é leitura de bancada, uma vez, fora do gate.


const Main = preload("res://src/main.gd")

## As três ordens julgadas, em nomes (o índice é lido de `SP_NOMES`, não digitado à mão): a de hoje, a
## que só sobe a taipa, e a de especificidade cheia — lâmina rasa, beira seca, as duas faixas de flor
## que mora na erva úmida, e só então o junco, que aceita tudo acima de 150.
const ORDENS: Array[Array] = [
	["nenufar", "junco", "taipa", "cogumelo", "samambaia", "flor_roxa", "flor_amarela",
		"flor_vermelha", "capim", "musso"],
	["nenufar", "taipa", "junco", "cogumelo", "samambaia", "flor_roxa", "flor_amarela",
		"flor_vermelha", "capim", "musso"],
	["nenufar", "taipa", "flor_roxa", "flor_amarela", "junco", "cogumelo", "samambaia",
		"flor_vermelha", "capim", "musso"],
	# D — a mesma C com as duas faixas de flor **antes** da taipa, que é a ordem que a medição de C
	# pediu: os 60 + 8 colunas de flor não estavam no conjunto do junco, estavam no da taipa (120 a 255
	# é superconjunto de 151–195 e de 196–235), então C entregava os dois zeros de novo.
	["nenufar", "flor_roxa", "flor_amarela", "taipa", "junco", "cogumelo", "samambaia",
		"flor_vermelha", "capim", "musso"],
]
const ROTULOS: PackedStringArray = ["A(atual)", "B(so taipa)", "C(especificidade)", "D(flor antes da taipa)"]


func _initialize() -> void:
	var stage := Node3D.new()
	stage.name = "sonda"
	root.add_child(stage)
	# As tabelas de bloco são `static var` vazios até alguém chamar o inicializador: o runner as tem
	# porque `_test_setup` instancia `main.tscn` antes, e uma sonda que monta mundo por fora lê `_solid`
	# de tamanho zero — 188 560 erros de índice, todos silenciosos para a régua (v1 desqualificada).
	BlockDefs.init_tables()
	var w := VoxelWorld.new()
	w.setup_world(stage)
	w.generate(Main.SEED)
	var scr: GDScript = load("res://src/world/vegetation.gd")
	if scr == null:
		print("P0 script de vegetacao ausente")
		quit(1)
		return
	var C: Dictionary = scr.get_script_constant_map()
	var veg = scr.new()
	veg.call("setup", w)
	var boot: Dictionary = veg.call("plantar_boot", 0)
	print("P0 boot postas=", int(boot.get("postas", -1)), " varridas=", int(boot.get("varridas", -1)))

	var nomes: PackedStringArray = C["SP_NOMES"]
	var motivos: PackedStringArray = C["MOTIVOS"]
	var umid_min: Array = C["UMID_MIN"]
	var umid_max: Array = C["UMID_MAX"]
	var rec_ok: int = int(C["REC_OK"])
	var n: int = int(veg.call("grid_w")) * int(veg.call("grid_h"))
	var wgrid: int = int(veg.call("grid_w"))

	# (1) censo real do campo depois do boot, pela boca pública.
	var censo: Array = veg.call("census")
	var s: String = "P1 censo_apos_boot"
	for k: int in range(1, nomes.size()):
		s += " %s=%d" % [nomes[k], int(censo[k])]
	print(s)

	# (2) ambiente de TODAS as colunas lido uma vez e guardado: as três ordens julgam o mesmo mundo,
	# e reler `surface_height` por espécie seria medir um mundo que já não existe na linha seguinte.
	var aptas: Array = []
	for sp: int in range(1, int(C["SP_COUNT"])):
		var hist: Array[int] = []
		hist.resize(motivos.size() + 1)
		var a: Array[int] = []
		a.resize(n)
		for i: int in n:
			veg._ler_ambiente(i % wgrid, i / wgrid)
			var m: int = int(veg._recusa_motivo(i, sp))
			var balde: int = m if m >= 0 else motivos.size()
			hist[balde] = hist[balde] + 1
			a[i] = m
		aptas.append(a)
		var soma: int = 0
		for k: int in hist.size():
			soma += hist[k]
		var out: String = "P2 sp=%s(%d) passa=%d soma_baldes=%d/%d |" % [
			nomes[sp], sp, hist[motivos.size()], soma, n]
		for k: int in motivos.size():
			if hist[k] > 0:
				out += " %s=%d" % [motivos[k], hist[k]]
		print(out)

	# (3) quem leva cada coluna, em cada ordem candidata. O vencedores é a ordem, o elegiveis é a regra:
	# os dois lado a lado é o que responde "nicho comido" sem deixar a resposta dependente do adjetivo.
	var booted: int = int(boot.get("postas", 0))
	for o: int in ORDENS.size():
		var ordem: Array = ORDENS[o]
		var vencedores: Dictionary = {}
		for i: int in n:
			for k: int in ordem.size():
				var sp: int = nomes.find(String(ordem[k]))
				if sp > 0 and aptas[sp - 1][i] == rec_ok:
					vencedores[sp] = int(vencedores.get(sp, 0)) + 1
					break
		var vs: String = "P3 ordem=%s vencedores:" % ROTULOS[o]
		for k: int in range(1, nomes.size()):
			var wt: int = int(vencedores.get(k, 0))
			if wt > 0:
				vs += " %s=%d" % [nomes[k], wt]
		print(vs)
		# Derivado, não medido: quantas das `postas` o sorteio do boot deveria alcançar se a
		# elegibilidade fosse uniforme sobre as colunas. É a régua de grandeza, e o censo real só
		# existe depois de a ordem entrar em `src/` e o gate correr.
		var pd: String = "P4 ordem=%s previsao_boot(postas=%d):" % [ROTULOS[o], booted]
		for k: int in range(1, nomes.size()):
			var wt: int = int(vencedores.get(k, 0))
			if wt > 0:
				pd += " %s~%d" % [nomes[k], int(round(float(booted) * float(wt) / float(n)))]
		print(pd)

	# (5) a pergunta de portador isolada, sem a regra de umidade no meio: quantas colunas têm banda do
	# rio e solo seco, e quantas delas a umidade deixa passar para a taipa.
	var taipa: int = int(C["V_TAIPA"])
	var banda: int = 0
	var banda_solo: int = 0
	var banda_umid: int = 0
	for i: int in n:
		veg._ler_ambiente(i % wgrid, i / wgrid)
		if int(veg._e_banda) >= 0 or bool(veg._vizinha_canal(i)):
			banda += 1
			if bool(veg._solo_ok(int(veg._e_solo), taipa)) and not bool(veg._e_molhada):
				banda_solo += 1
				if int(veg._e_umid) >= int(umid_min[taipa]) and int(veg._e_umid) <= int(umid_max[taipa]):
					banda_umid += 1
	print("P5 portador_taipa band>=0_ou_encostada=%d solo_seco=%d umid_ok=%d piso=%d teto=%d" % [
		banda, banda_solo, banda_umid, int(umid_min[taipa]), int(umid_max[taipa])])
	quit(0)
