extends SceneTree
## Sonda de instrumento (gitignored): **portadores por espécie proposta**, sobre as 16 384 colunas do
## banco na semente pinada da suíte. É o número que a pauta precisa antes de prometer quatro espécies
## novas: o dono pediu "se algum bloco de terra com grama tiver na agua nascer outros tipos de
## vegetacao, mas isso se for caracterizado rio, lagoa e assim vai" e "pequenos detalhes".
##
## A régua lê os **fatos do próprio estado** — `Vegetation._ler_ambiente()` — e não uma cópia da regra.
## É o motivo de ela existir: a primeira versão desta pergunta refiz o cálculo da umidade no script e
## devolveu um portador que o campo nunca produziria (mesma pena do #67, lida do lado do instrumento).
## O fato `copa` vem do pilar que desce de `LEAVES`/`WOOD` (`vegetation.gd:501-508`), e o `umid` da
## soma de base + vizinho + banda + copa menos altitude (`:513-526`); reimplementar isso aqui é o jeito
## de a pauta publicar um censo que o código desmente.
##
## Varredura completa é permitida **aqui**: bancada, uma passada, fora de frame e fora do tick. O veto
## da casa (`AMOSTRAS_POR_PASSO 96`, `vegetation.gd:50`) vale para o caminho quente, não para a régua.

const Main := preload("res://src/main.gd")


func _initialize() -> void:
	BlockDefs.init_tables()
	var stage := Node3D.new()
	stage.name = "VEG33CARRIER"
	root.add_child(stage)
	var w: VoxelWorld = VoxelWorld.new()
	w.setup_world(stage)
	w.generate(Main.SEED)
	var veg := Vegetation.new()
	veg.setup(w)
	var nx: int = VoxelConfig.world_size_x()
	var nz: int = VoxelConfig.world_size_z()

	# copa: o fato lido, com o bioma junto — é o portador do cogumelo e o "sem copa" da flor.
	var copa: int = 0
	var copa_bio := [0, 0, 0, 0]
	# TAIPA: margem seca do canal com solo de grama/terra (o portador literal do pedido).
	var taipa := [0, 0, 0]
	# FLOR: pradaria aberta — solo de grama, sem copa, bioma temperate/wetland, umidade na faixa.
	var flor := [0, 0, 0]
	# COGUMELO: exige copa, solo de grama/terra, umidade alta.
	var cogu := [0, 0, 0]
	# NENUFAR: coluna molhada com lamina de UMA celula (rasa) — 0 canal, 1 fora do canal.
	var nenu := [0, 0]
	# testemunha da faixa: quantas colunas ficam FORA da banda de umidade proposta e por qual lado
	var flor_seca := 0
	var flor_cheia := 0
	var cogu_seca := 0
	# O portador de cada espécie **que já existe**, perguntado ao próprio estado: `_recusa_motivo` é a
	# regra embarcada, então esta linha não é a minha releitura dela.
	var aptas := [0, 0, 0, 0, 0]
	# COGUMELO com sombra do vizinho: o pilar da própria coluna não vê a copa que faz sombra no chão do
	# lado, e é por isso que a linha de cima devolve 6 — a régua afirmativa da sombra é esta.
	var cogu_sombra_vizinha := 0
	for z: int in nz:
		for x: int in nx:
			veg._ler_ambiente(x, z)
			var i: int = z * nx + x
			for sp: int in range(1, 5):
				if veg._recusa_motivo(i, sp) == Vegetation.REC_OK:
					aptas[sp] += 1
			if (not veg._e_molhada) and Vegetation._solo_ok(veg._e_solo, 1) and _sombra_vizinha(w, x, z):
				cogu_sombra_vizinha += 1
			var solo: int = veg._e_solo
			var bio: int = veg._e_bioma
			var u: int = veg._e_umid
			var grama: bool = solo == BlockDefs.Block.GRASS or solo == BlockDefs.Block.DIRT
			if veg._e_copa:
				copa += 1
				copa_bio[clampi(bio, 0, 3)] += 1
			# --- TAIPA: o portador do "mato na beira do rio". Seca, no canal ou encostada nele, grama.
			if not veg._e_molhada and grama and (veg._e_banda >= 0 or _vizinha_canal(w, x, z)):
				taipa[banda_classe(w, x, z)] += 1
			# --- FLOR: pradaria. Grama, seca, sem copa, TEMPERATE(2)/WETLAND(3).
			if (not veg._e_molhada) and grama and (not veg._e_copa) and (bio == 2 or bio == 3):
				if u < 110:
					flor_seca += 1
				elif u > 235:
					flor_cheia += 1
				else:
					flor[0] += 1
			# --- COGUMELO: copa + umidade alta, qualquer bioma com copa.
			if (not veg._e_molhada) and grama and veg._e_copa:
				if u >= 150:
					cogu[bio_classe(bio)] += 1
				else:
					cogu_seca += 1
			# --- NENUFAR: lamina de uma celula. A pergunta e direta, nao subtracao de outra linha.
			if veg._e_molhada and w.water_cells_at(x, z) == 1:
				nenu[0 if veg._e_banda >= 0 else 1] += 1
	print("V33 semente=%d colunas=%d" % [w.gen.world_seed, nx * nz])
	print("COPA lida pelo estado colunas=%d  por bioma [frozen,arid,temperate,wetland]=%s" % [copa, str(copa_bio)])
	print("TAIPA (seca, grama, no canal ou encostada) dentro_band=%d encostada=%d  -> soma=%d" % [
		taipa[0], taipa[1], taipa[0] + taipa[1]])
	print("FLOR (seca, grama, sem copa, temperate/wetland) ok=%d  abaixo_da_faixa=%d  acima=%d" % [
		flor[0], flor_seca, flor_cheia])
	print("COGUMELO (seca, grama, com copa) umid>=150: frozen=%d temperate=%d wetland=%d  abaixo=%d" % [
		cogu[0], cogu[1], cogu[2], cogu_seca])
	print("NENUFAR (molhada, lamina==1 celula) no_canal=%d fora_do_canal=%d  -> soma=%d" % [
		nenu[0], nenu[1], nenu[0] + nenu[1]])
	print("APTAS pela regra embarcada (_recusa_motivo==REC_OK): capim=%d samambaia=%d junco=%d musso=%d" % [
		aptas[1], aptas[2], aptas[3], aptas[4]])
	print("SOMBRA_DO_VIZINHO (seca, solo do capim, coluna ao lado com LEAVES/WOOD no topo)=%d" % [
		cogu_sombra_vizinha])
	quit(0)


## Sombra lida como o chão a vê: o pilar da própria coluna só desce `LEAVES`/`WOOD` que estejam
## **em cima** dele (`vegetation.gd:501-508`). Uma coroa que faz sombra no trecho ao lado não entra
## nesse pilar, e é por isso que a pergunta do cogumelo tem de ser vizinho, não topo.
func _sombra_vizinha(w: VoxelWorld, x: int, z: int) -> bool:
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var a: int = x + d.x
		var b: int = z + d.y
		if a < 0 or b < 0 or a >= VoxelConfig.world_size_x() or b >= VoxelConfig.world_size_z():
			continue
		var h: int = w.surface_height(a, b)
		var t: int = w.get_block_xyz(a, h, b)
		if t == BlockDefs.Block.LEAVES or t == BlockDefs.Block.WOOD:
			return true
	return false


func _vizinha_canal(w: VoxelWorld, x: int, z: int) -> bool:
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if w.gen.river_band(x + d.x, z + d.y) >= 0:
			return true
	return false


## 0 = a coluna **é** canal; 1 = é a faixa **encostada** nele. As duas margens têm vegetação diferente e
## a pauta precisa delas separadas: o junco mora na célula molhada do canal, a taipa no seco da beira.
func banda_classe(w: VoxelWorld, x: int, z: int) -> int:
	return 0 if w.gen.river_band(x, z) >= 0 else 1


func bio_classe(bio: int) -> int:
	return 0 if bio == 0 else (1 if bio == 2 else 2)
