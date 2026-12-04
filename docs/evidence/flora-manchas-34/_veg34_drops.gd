extends SceneTree
## SONDA34D — o censo dos drops, lido do registro real (`src/world/block_defs.gd`)
## e do chamador real (`src/entities/player.gd`, cabeça HEAD), para a cláusula do
## dono "trablhar os drops de blocos ... pra ter a quantia que sai de material que
## nem no minecraft". A reprodução de *ausência* é de forma, não de corrida: a
## tabela responde **qual** id cai e não responde **quantos** — não existe coluna
## de quantidade em `block_defs.gd` (a régua de fonte conta zero ocorrências) e a
## quantia nasce no chamador como literal (`inv.add(drop, 1)`). Nada aqui
## reimplementa regra (#267): todo valor sai de `BlockDefs.drop_of/stack_max/
## hardness/display_name`, e as identidades do fim conferem o que a tabela
## declara — se uma quebrar, o defeito é da sonda, não do mundo.
## A FIM só sai OK com as DUAS seções marcadas e as identidades batendo.

const SEM_NULO: int = 20261203

var _ok: bool = false
var _marcas: Array[String] = []

func _initialize() -> void:
	print("SONDA34D sem=%d" % SEM_NULO)
	BlockDefs.init_tables()
	_tabela()
	_reserva()
	_veredito()

func _tabela() -> void:
	var coletaveis: int = 0
	var com_drop: int = 0
	var remaps: int = 0
	for b: int in BlockDefs.COUNT:
		var drop: int = BlockDefs.drop_of(b)
		var pilha: int = BlockDefs.stack_max(b)
		if pilha > 0:
			coletaveis += 1
		if drop != BlockDefs.Block.AIR:
			com_drop += 1
		if drop != b and drop != BlockDefs.Block.AIR:
			remaps += 1
		print("A BLOCO id=%d nome=[%s] dureza=%.2f drop=%d drop_nome=[%s] pilha=%d" % [
			b, BlockDefs.display_name(b), BlockDefs.hardness(b), drop,
			BlockDefs.display_name(drop), pilha])
	print("A CENSO tabela ids=%d coletaveis=%d com_drop=%d remaps=%d" % [
		BlockDefs.COUNT, coletaveis, com_drop, remaps])
	_marcas.append("tabela")

func _reserva() -> void:
	var vazias: int = 0
	for b: int in range(9, 19):
		if BlockDefs.display_name(b) == "":
			vazias += 1
	print("A RESERVA banda=9..18 nomes_vazios=%d/10 count=%d" % [vazias, BlockDefs.COUNT])
	print("A CHAMADOR inv.add(drop, 1) em src/entities/player.gd:740 (HEAD %s) — a quantia e literal, nao de tabela" % "2cf1fbd")
	_marcas.append("reserva")

func _veredito() -> void:
	var i1: bool = BlockDefs.drop_of(BlockDefs.Block.STONE) == BlockDefs.Block.COBBLESTONE
	var i2: bool = BlockDefs.drop_of(BlockDefs.Block.GRASS) == BlockDefs.Block.DIRT
	var i3: bool = BlockDefs.drop_of(BlockDefs.Block.WATER) == BlockDefs.Block.AIR \
		and BlockDefs.stack_max(BlockDefs.Block.WATER) == 0
	var i4: bool = BlockDefs.drop_of(BlockDefs.Block.LEAVES) == BlockDefs.Block.AIR \
		and BlockDefs.stack_max(BlockDefs.Block.LEAVES) == BlockDefs.STACK_DEFAULT
	var i5: bool = BlockDefs.stack_max(BlockDefs.Block.AIR) == 0
	var i6: bool = BlockDefs.stack_max(BlockDefs.Block.BENCH) == BlockDefs.STACK_BENCH
	var i7: bool = BlockDefs.COUNT == 23
	var i8: bool = _marcas.size() == 2
	print("A VERDADE remap_pedra=%s remap_grama=%s agua=%s folha_nada=%s ar_nao_coletavel=%s bancada=%s count=%s secoes=%d/2" % [
		i1, i2, i3, i4, i5, i6, i7, _marcas.size()])
	_ok = i1 and i2 and i3 and i4 and i5 and i6 and i7 and i8
	print("A FIM %s marcas=%s" % ["drops=OK" if _ok else "drops=INCOMPLETO", str(_marcas)])
	quit(0 if _ok else 1)
