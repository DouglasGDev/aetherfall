class_name WorldGen
## Geracao deterministica de terreno: (world_seed, gen_version) => mesmo mundo.
## Nota de determinismo: features (arvores, blocos) so escrevem dentro do chunk de origem,
## com inset de 3, para que a ordem de geracao de vizinhos nao altere o resultado.

# 5: o relevo ganha o corte do rio (dossie 26 §3.2). Save v4 e recusa com mensagem
# (main.gd:1154-1155) porque o leito mora em `surface_height`, nao em `edits`: o mundo
# recriado pela semente nao devolve a mesma grade de antes.
# 6: o banco do rio alarga (dossie 29). A troca e dupla: o teto de altura vira **teto de talho**
# (`RIVER_BANK_MAX_CUT`) e a boca ganha aneis proprios (`RIVER_MOUTH_RINGS`), com
# `RIVER_BANK_RINGS` 2 -> 7. E a mesma razao de 5: quem muda e `surface_height`, entao o numero de
# triangulos, o corpo do mundo e as assinaturas de terreno publicados na era 5 deixam de valer e
# sao re-derivados por corrida na arvore nova, nao de cabeca.
# 7: a borda do canal, em tres pecas que entram juntas porque sao a mesma parede que cada uma mexe:
# a encosta em rampa (`RIVER_BANK_RAMP`, `_grade_banks`), o franco que poe o primeiro degrau da rampa
# ACIMA da lamina (`RIVER_BANK_FREEBOARD`) e a poda do degrau lateral dentro do canal
# (`RIVER_MAX_LATERAL_STEP`, `_cut_lateral_steps`). De novo e `surface_height` que muda — a rampa mora
# num array proprio, `_encosta`, lido so pela altura da coluna —, entao os numeros da era 6
# (triangulos, `REF_BODY_SHA`, as quatro assinaturas de terreno) volta a ser hipotese ate corrida na
# arvore nova, e a corrida que pineia a era 7 e a da arvore com as tres pecas, nao de cada uma. O que
# NAO muda e o predicado: `is_river`, `thalweg_at`, `downstream_of`, `flow_at` e `river_band`
# continuam testando `_thal >= 0`, e e por isso que a rampa nao entra em `_thal` — celula seca que
# respondesse "rio" viraria fonte do escoamento (§3.4 regra 4 mira so `is_river`). A poda e a unica das
# tres que mexe o CONJUNTO de canal (celula de banco volta a ser chao), entao a testemunha dela tem
# duas pontas no mesmo run: o degrau lateral zero e a coluna por faixa que o dono pediu larga.
const GEN_VERSION: int = 7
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
# 2 era o número da era 5 e **7** o da varredura que embarcou com o banco em degrau (canal **689**).
# Com a regra de hoje o anel deixou de ser degrau de altura e passou a ser **alcance da frente**: `ate`
# é o quanto o leque cresce para os lados e não o quanto o piso sobe, então o número compra outra
# grandeza e foi re-medido na mesma mesa dos dois braços
# (`.tools/_s29_largura_banco2.log`, `aneis=7 talho<=6 boca=32+4 portao=0 regra=banco-l1`): canal
# **1 643** células, `viol_leito=0`, `sem_mar=0`, `passos=1 642` (as 1 643 têm pai, contando o fio),
# `[0,8)=14,13` / `[8,24)=19,13` / `[24,64)=11,43` / `[64,249)=7,24` colunas por seção com o sol dessas
# faixas em **0,97 / 0,95 / 0,74 / 0,63**. Foi re-medido porque a promessa antiga dele — abrir boca e
# planície **sem** abrir a garganta — caiu: no degrau a garganta recusava por talho e o `aneis` nem era
# percorrido; no banco ela abre, e por isso `aneis=16` existe na varredura e não embarca (**23,00**
# colunas na faixa média, um lago de 1 983 células cortadas), e `aneis=3` não pega sol no meio do rio
# (**7,08** com **0,59**, e a coluna do print do dono em `largura=6 sol_est=0,24`).
const RIVER_BANK_RINGS: int = 7
# Degrau de bacia a partir do qual os anéis além do primeiro entram — cabeçal de rio é vala, foz é
# largo, a mesma razão que deu os quatro tiles de cor. Medido aberto e fechado no talho que embarca:
# `portao=1` com `talho<=4` dá **405** células e `portao=0` dá **405**, então nesse ponto ele não
# decide nada, porque o que recusava era o talho e não a bacia. Fica pela intenção declarada, com o
# número da inércia escrito; o portão aberto com `talho<=6` não foi corrido, então a frase vale para
# o braço medido, não para o embarcado.
const RIVER_BANK_WIDE_ACCUM: int = 4 * RIVER_MIN_ACCUM
# Teto de corte em blocos abaixo do chão natural (`base - leito <= RIVER_BANK_MAX_CUT`). É a peça que
# permite o banco inteiro sem escavar cânion, e o substituto da cláusula de encosta, que media altura
# acima do espelho e fechava a boca toda quando o talude passava de espelho + 2. Com o banco talhado por
# lâmina ele continua em **6** — e é ele, e não o alcance dos anéis, quem decide a garganta: o mesmo
# `aneis=7` com `talho<=5` fecha a coluna do print do dono em `largura=4 sol_est=0,00` e a faixa média
# de 11,43 para **7,20**, porque talho 5 não alcança a parede de 36. O preço do teto aberto está na
# mesa e não embarcou: `talho<=7` no banco de lâmina 2 reabre a garganta com talho pior **7** e
# **5 772** blocos de terra (contra os 4 382 da lâmina 1). Na conta embarcada: **1 336** células
# cortadas somando **4 382** blocos de terra para **1 394** células de banco com lâmina de um bloco.
const RIVER_BANK_MAX_CUT: int = 6
# A faixa da boca, contada em células do tronco **a partir do mar**: o pedido do dono é "o espaço por
# onde ela sai ser maior em largura", e a régua dele é a coluna de canal atravessando o fio
# (`.tools/_s29_foz.gd`).
#
# Ela é **suporte**, não alavanca, e a prova é uma linha: com o banco talhado por lâmina,
# `boca=0+0` e `boca=32+0` saíram **idênticos célula a célula** — canal 1 555, as quatro faixas
# `9,13 / 14,63 / 10,43 / 7,24` e o `PERFIL k=207` em `largura=14 sol_est=0,68` nos dois braços
# (`.tools/_s29_largura_faixa.log`, linhas `boca=0+0` e `boca=32+0`). A faixa não corta nada nem abre
# nada sozinha: ela só decide **onde** os `RIVER_MOUTH_RINGS` extras valem.
#
# Isso é o contrário do que a cláusula de encosta dizia — `mouth_cols` 32 e 64 devolvem as mesmas
# faixas, logo "knob inerte não entra no arquivo" — e a varredura re-corrida com o banco devolve
# diferença de verdade: `boca=64+4` leva `[24,64)` de **11,43** a **13,85** e o canal de 1 643 a
# **1 756**, a preço de **+110** células cortadas e **+493** blocos de terra sobre o embarcado.
# Trinta e dois continua: a faixa se chama boca, é uma distância ao mar, e o meio do rio foi alargado
# pela **regra** (o banco talhado), não por este knob — estender a boca a 64 de 249 células seria
# alargar o rio inteiro pela alavanca errada, que é ajuste de região. O número que reabre a discussão
# está escrito acima, corrido.
const RIVER_MOUTH_COLS: int = 32
# Anéis **extras** somados ao teto do banco dentro da faixa da boca. É o knob que a frase antiga
# negava — ele era inerte **com a cláusula de encosta**, que decidia a entrada por altura acima do
# espelho, e a prova de que era inerte nem era inerte: os dois braços chamados de idênticos deram 498
# e 495. Com o teto de altura trocado por teto de talho, e re-medido com o banco **por lâmina**
# (`.tools/_s29_largura_faixa.log`, todos `aneis=7 talho<=6 portao=0 regra=banco-l1`), a escada é
# 9,13 → **11,88** → **14,13** colunas na faixa `[0,8)`: `boca=32+0` dá 9,13 com sol **0,98**,
# `boca=32+2` dá 11,88, `boca=32+4` dá **14,13** com sol **0,97**. Os quatro anéis são, portanto,
# **toda** a boca — **+5,00** colunas de seção, +88 células de canal, +69 cortadas, +247 blocos sobre
# a faixa sem anéis — e quatro é o maior valor que ainda cabe no teto: `talho_pior=6`, `viol_leito=0`,
# `sem_mar=0`.
#
# Substitui `RIVER_MOUTH_RISE`, que era o anel 1 da boca aceitando terreno até dois blocos acima do
# espelho — subida de banco, que é como a boca virava represa do lado errado. O banco não sobe mais:
# ele desce até caber a lâmina de um bloco e para quando o talho acaba, e é por isso que a boca e a
# planície são hoje o mesmo mecanismo com dois tetos diferentes.
const RIVER_MOUTH_RINGS: int = 4
# Quantos anéis de **encosta seca** a rampa do banco tem, do plano de cheia até o terreno intacto.
# Existe porque o banco talhado por lâmina resolveu a largura e deixou a borda: a régua independente
# mediu a seção da boca em `base=35` contra `novo=30` na célula k=216 (`.tools/_s29_foz_banco.log`,
# `aceita(base=35 novo=30 esp=31)`) — a cheia desce do chão natural por **5 blocos de parede
# vertical**, e é isso que o print do dono mostra como caixa em vez de rio: água não tem borda, tem
# margem. A rampa interpola essa parede em degraus de um bloco (31, 32, 33, 34 a partir do plano de
# cheia em 30 contra uma planície em 35), então o último degrau é 1 e a seção deixa de ter face.
#
# Quatro e o alcance, não a altura: o teto de talho continua `RIVER_BANK_MAX_CUT` = 6 e a rampa
# recusa célula cujo alvo não fica abaixo do chão natural, então em relevo já raso ela morre antes
# do quarto anel sem que ninguém precise saber o relevo ali. O critério que a paga é `passo_borda`
# da mesma régua caindo de 5 para ≤ 2 com a largura de água segura — número ainda por correr, e ele
# é do run, não desta folha.
const RIVER_BANK_RAMP: int = 4
# Folga do primeiro degrau da rampa, em blocos **acima** do espelho. Existe porque a rampa aterrissava
# o degrau rente a lamina: medido sobre o mundo real desta semente, das **515** celulas de borda do
# gerado, **487** tem topo == espelho e **507** estao no espelho ou abaixo (`.tools/_s29_braco4.log`,
# linha `BORDA gerada  ... franco=-2:11 -1:9 0:487 ... abaixo=507`) — chao azul com quina reta, que e o
# que o print do dono le como caixa. Agua sem borda mais alta que ela nao e rio: e lago com recorte.
# Com franco 1 a distribuicao inverte (`franco=1:588`, `abaixo=148`) e a quina vira margem. O teto de
# talho nao se move e nenhuma clausula de secagem cai: `alvo >= _base[j]` continua recusando, entao o
# franco so aumenta recusas por relevo (**699** com a borda do gerado, **740** com a do podado) e
# nunca eleva terreno — os degraus que nao cabem no relevo ficam como estao, que e o sentido de a
# planicie baixa continuar alagando pelo `WaterSim` e nao pelo gerador.
const RIVER_BANK_FREEBOARD: int = 1
# Degrau lateral maximo entre duas celulas de canal vizinhas. Acima disso o canal tem duas laminas em
# alturas diferentes lado a lado — cachoeira de lado no meio do rio, lida como degrau de caixa e nenhuma
# correnteza esconde. Medido no gerado desta semente (`LATERAL gerado=pares=2972 ge2=103 pior=3`):
# **103** pares assim, e o histograma por classe diz que nenhum e fio contra fio — `tt=0`, `tb=29`,
# `bb=74` — entao sempre existe um banco para podar no par ruim.
const RIVER_MAX_LATERAL_STEP: int = 2
# Passos da poda de degrau: cada passada refaz os aneis e percorre os pares, entao convergir e
# conferido e nao presumido. Duas chegam — a segunda do lote medido podou zero
# (`R2 podadas_primeira=77 podadas_conferencia=0`) — e o teto de quatro existe so para uma semente que
# dessem um par leito contra leito nunca virar laco infinito. Essa semente nao da (`tt=0`).
const RIVER_STEP_PASSES: int = 4
# Anel de uma celula de canal que nenhum caminho de agua liga ao leito. Vale mais que qualquer anel
# real, entao a poda escolhe ela primeiro; medido no lote, `orfaos=0`, entao o valor nunca e lido aqui.
const RIVER_RING_ORFAO: int = 1 << 20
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

# As tabelas do rio, uma entrada por coluna do mapa (16 384 no mundo de 128x128): seis
# `PackedInt32Array` = 384 KiB mais o disco (16 KiB), por gerador. O nivel de preenchimento e a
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
# A encosta seca do banco: -1 onde nao ha rampa, a altura cortada onde ha. Array separado de `_thal`
# por decisao, nao por descuido: `is_river`, `thalweg_at`, `downstream_of`, `flow_at` e `river_band`
# perguntam todos por `_thal[i] >= 0`, e uma celula SECA respondendo "rio" faria o §3.4 regra 4 encher
# de agua um chao que esta acima do espelho. Quem le `_encosta` e so `surface_height`.
var _encosta := PackedInt32Array()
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


## Altura da coluna: o relevo natural, menos o corte do leito onde o tronco passa e menos a
## rampa da encosta onde ela existe. Fora do canal **e** da encosta e exatamente a linha de
## antes, e e isso que a checagem de indiferenca do dossie 26 §1 cobra coluna por coluna — a
## encosta e corte tambem, entao as colunas que ela alcancou deixam de ser indiferentes e a
## testemunha de localidade volta a ser numero de corrida, nao de prosa.
func surface_height(x: int, z: int) -> int:
	var i: int = _index(x, z)
	if i < 0:
		return _relief_height(x, z)
	var t: int = _thal[i]
	if t >= 0:
		return t
	var e: int = _encosta[i]
	return _base[i] if e < 0 else e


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
	_encosta.resize(n)
	_encosta.fill(-1)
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
	_cut_lateral_steps()
	_grade_banks()


## A borda do canal vira encosta. O banco talhado por lamina poe o plano de cheia em `espelho - 1`
## e para ali — o que resolve a largura e deixa, no limite externo da faixa, a parede entre a cheia
## e o chao natural: **5 blocos de talude vertical** medidos na boca (`base=35` contra `novo=30` em
## k=216, `.tools/_s29_foz_banco.log`), e e a parede que o print do dono le como caixa. A rampa
## interpola cada passo de borda em degraus de um bloco para fora, `piso + 1` a partir do plano de
## cheia, e o chao natural faz o ultimo degrau de 1 quando a planicie esta a quatro ou menos.
##
## O degrau sai do `maxi(piso + 1, espelho + RIVER_BANK_FREEBOARD)`, e nao de `piso + 1` sozinho,
## porque o plano de cheia ja e `espelho - 1` por construcao do banco: `piso + 1` vale espelho em
## toda celula de lamina de um bloco — **487 das 515** bordas do gerado — e a rampa vem aterrissando o
## primeiro degrau **rente** a agua, que e o chao azul do print. Com o franco o degrau fica um bloco
## acima da lamina e a margem passa a ter borda.
##
## Tres clausulas fazem disso secagem e nao de terraplanagem. (i) **Nenhum corte eleva terreno**:
## `alvo >= _base[j]` recusa, entao onde o relevo ja e raso a frente morre sozinha e o quarto anel
## nunca vira muro novo. E a clausula que o franco respeita: alvo mais alto so **aumenta** recusas
## (**699** no canal gerado, **740** no podado) e nunca levanta chao. (ii) O teto de talho e o mesmo
## `RIVER_BANK_MAX_CUT` do banco, intocado em **6** — a rampa nao compra borda abrindo cânion. (iii)
## Celula de canal (`_wtop >= 0`), disco do spawn e coluna ao nivel do mar estao fora: a encosta e o
## que existe **em volta** do canal, e o conjunto devolvido por `river_columns()` nao ganha uma
## celula aqui — ele perde parede.
##
## Multiplos pontos de partida, nao um fio: a frente comeca em **todas** as celulas de canal e cada
## uma alcancada fica com o degrau mais fundo ja reclamado (`piso[j] <= alvo` descarta o raso), o
## desempate sendo a ordem fixa de `RIVER_NBR`. Um BFS por tronco deixaria os bancos do meio — que
## sao os mais largos — sem vizinho de dentro para escalar.
func _grade_banks() -> void:
	if _river.is_empty():
		return
	var piso := PackedInt32Array()
	piso.resize(_base.size())
	piso.fill(-1)
	var frente := PackedInt32Array()
	for i in _river:
		piso[i] = maxi(_thal[i], _wtop[i] - 1)
		frente.append(i)
	for _s in RIVER_BANK_RAMP:
		var proxima := PackedInt32Array()
		for c in frente:
			for d: Vector2i in RIVER_NBR:
				var px: int = (c % _w) + d.x
				var pz: int = (c / _w) + d.y
				if px < 0 or pz < 0 or px >= _w or pz >= _h:
					continue
				var j: int = pz * _w + px
				if _wtop[j] >= 0 or _disc[j] == 1 or _base[j] <= VoxelConfig.SEA_LEVEL:
					continue
				var alvo: int = maxi(piso[c] + 1, _wtop[c] + RIVER_BANK_FREEBOARD)
				if alvo >= _base[j] or _base[j] - alvo > RIVER_BANK_MAX_CUT:
					continue
				if piso[j] >= 0 and piso[j] <= alvo:
					continue
				_encosta[j] = alvo
				piso[j] = alvo
				proxima.append(j)
		frente = proxima
		if frente.is_empty():
			break


## Dois vizinhos de canal com planos de cheia separados por **dois blocos ou mais** não são rio: são
## duas lâminas de alturas diferentes lado a lado, e o que se vê delas é a quina da de cima — o
## degrau de caixa no **meio** do rio, nenhuma correnteza esconde. Medido sobre o gerado desta
## semente: **103** pares assim num total de 2 972, com pior degrau de **3** blocos
## (`.tools/_s29_braco4.log`, `LATERAL gerado=pares=2972 ge2=103 pior=3`). O histograma por classe é
## o que autoriza a poda em vez do redesenho: `tt=0` — nenhum par é fio contra fio — `tb=29`, `bb=74`,
## então em **todo** par ruim existe um banco a podar. A regra devolve `ge2=0`, `pior=1`, com
## **77** células de 1 643 voltando a ser chão (`R2 podadas_primeira=77 podadas_conferencia=0
## tronco_saindo=0`, `LATERAL pos-r2=pares=2738 ge2=0 pior=1`).
##
## Roda **depois** de `_widen_channel` e **antes** de `_grade_banks` por um motivo de dependência, não
## de gosto: a rampa semeia `piso` no leito e no espelho de cada célula de canal e não entra em célula
## com `_wtop >= 0`. Podar primeiro faz a célula podada virar chao **e** candidato a encosta no mesmo
## run — podar depois deixaria ali um degrau seco sem rampa, que é a parede de novo.
##
## Os dois braços que ficaram de fora, cada um com o número que os recusou. (a) **Nivelar o espelho**,
## subindo o da célula rasa até o da fundo: preserva as duas células e é terraplanagem dentro do canal
## — `surface_height` sobe por decisão do gerador, a cláusula (i) da rampa é exatamente "nenhum corte
## eleva terreno" — e a sonda de folga mediu **0** células onde o relevo natural comportasse a subida
## (`.tools/_s29_geometria.log`, `LATERAL_GE2=103 com livre=0`), então ela não nivelaria nada: só
## compraria cânion do outro lado. (b) **Transbordar a borda mínima**, levando o anel externo para a
## altura do interno: o lote que fez isso reclamou **41** células e, no mesmo print, a coluna de água
## da borda subiu de `parede_de_agua=1:9 2:11` para `1:49 2:54` — o gerador estaria enchendo de água
## o que o `WaterSim` enche ou não em tempo de jogo, e o escoamento é o dono dessa decisão.
##
## A convergência é conferida, não presumida: cada passada refaz os anéis a partir do leito (nada de
## anel herdado do `_widen_channel`, que a poda desatualizaria), e `RIVER_STEP_PASSES` é teto de
## segurança contra laço — o lote medido podou zero na segunda passada.
func _cut_lateral_steps() -> void:
	if _thalweg_len == 0:
		return
	var tronco := PackedByteArray()
	tronco.resize(_base.size())
	for k in _thalweg_len:
		tronco[_river[k]] = 1
	for _p in RIVER_STEP_PASSES:
		var alvos := _passos_laterais(tronco, _canal_rings(tronco))
		if alvos.is_empty():
			return
		_podar_bancos(alvos, tronco)
		# `_river` É o buffer que `best` em `_carve_trunk` ainda aponta; trocar a referência aqui é
		# seguro justamente porque ninguém lê `best` depois do `_widen_channel`, e `_grade_banks`
		# percorre `_river` — que precisa ser o conjunto vivo, não o que existia antes da poda.
		_river = _canal_vivo()


## Anel de cada célula de canal = quantos passos de banco ela fica do fio d'água, em BFS sobre as
## células ainda de canal (`_thal >= 0`) a partir do prefixo de leito. Existe porque a escolha de quem
## cede tem de ser **estável** e não pode depender de quem foi reclamado primeiro: o anel externo é o
## degrau comprado pela largura, o interno é o que segura a frente. Celula que nenhum caminho liga ao
## leito sai com `RIVER_RING_ORFAO` e é a primeira a ser podada; medido no lote, `orfaos=0`.
func _canal_rings(tronco: PackedByteArray) -> PackedInt32Array:
	var anel := PackedInt32Array()
	anel.resize(_base.size())
	anel.fill(RIVER_RING_ORFAO)
	var fila := PackedInt32Array()
	for k in _thalweg_len:
		anel[_river[k]] = 0
		fila.append(_river[k])
	var head: int = 0
	while head < fila.size():
		var c: int = fila[head]
		head += 1
		for d: Vector2i in RIVER_NBR:
			var j: int = _index((c % _w) + d.x, (c / _w) + d.y)
			if j < 0 or anel[j] != RIVER_RING_ORFAO or _thal[j] < 0:
				continue
			anel[j] = anel[c] + 1
			fila.append(j)
	return anel


## Os podos desta passada, com o par já resolvido em quem cede. Cada par de vizinhos de canal é
## percorrido **uma vez**: `_index` é `z * _w + x`, então o vizinho em (-x) ou (-z) tem índice menor
## e `j <= i` corta a metade espelhada sem precisar de conjunto visto — é a mesma ordem fixa que faz o
## traçado inteiro ser reproduzível da semente.
func _passos_laterais(tronco: PackedByteArray, anel: PackedInt32Array) -> PackedInt32Array:
	var alvos := PackedInt32Array()
	for i in _river:
		for d: Vector2i in RIVER_NBR:
			var j: int = _index((i % _w) + d.x, (i / _w) + d.y)
			if j <= i or _thal[j] < 0:
				continue
			if absi(_wtop[i] - _wtop[j]) < RIVER_MAX_LATERAL_STEP:
				continue
			alvos.append(_membro_poda(i, j, tronco, anel))
	return alvos


## Quem cede o degrau, na ordem: o **leito nunca cede** (aí o par fica como está e a correnteza do
## tronco continua monótona); cede o anel mais externo; empatados os anéis, cede o plano de cheia mais
## alto — o que está acima do vizinho é o que aparece como quina; e permanecendo o empate, o índice
## menor, que é a ordem fixa da varredura. Um par leito-contra-leito cairia no último ramo e não
## tem o que fazer com ele sem mexer no traçado — e nesta semente não acontece, é o `tt=0` da medição.
func _membro_poda(i: int, j: int, tronco: PackedByteArray, anel: PackedInt32Array) -> int:
	if tronco[i] == 1:
		return j
	if tronco[j] == 1:
		return i
	if anel[i] != anel[j]:
		return i if anel[i] > anel[j] else j
	if _wtop[i] != _wtop[j]:
		return i if _wtop[i] > _wtop[j] else j
	return mini(i, j)


## Podar um banco sem podar quem ele segurava deixaria célula de canal com `_down` apontando para
## chão: o canal pararia de ser caminho e a checagem 1 do gate — que caminha o canal inteiro e exige
## que cada célula chegue ao mar **pelo canal** — morreria ali. Então a poda desce a árvore: cada
## filho do que saiu (`_down[j] == c`) sai também, em BFS, e o leito fica de fora por cláusula.
func _podar_bancos(alvos: PackedInt32Array, tronco: PackedByteArray) -> void:
	var fila := PackedInt32Array()
	for i in alvos:
		if _desocupa(i, tronco):
			fila.append(i)
	var head: int = 0
	while head < fila.size():
		var c: int = fila[head]
		head += 1
		for d: Vector2i in RIVER_NBR:
			var j: int = _index((c % _w) + d.x, (c / _w) + d.y)
			if j < 0 or _thal[j] < 0:
				continue
			if _down[j] == c and _desocupa(j, tronco):
				fila.append(j)


## A célula volta a ser chao natural: `surface_height` lê `_thal` primeiro, depois `_encosta` e só
## então `_base`, então zerar os três faz dela terreno de novo **e** candidata livre da rampa que roda
## em seguida — o `_wtop[j] >= 0` que a excluía deixa de valer. `_accum` fica: ninguém o lê em célula
## fora do canal, `flow_at` e `river_band` fecham em `_thal >= 0`.
func _desocupa(i: int, tronco: PackedByteArray) -> bool:
	if tronco[i] == 1 or _thal[i] < 0:
		return false
	_thal[i] = -1
	_wtop[i] = -1
	_down[i] = -1
	return true


## O conjunto de canal reconstruído a partir das tabelas vivas, e não subtraído da lista de podados: a
## mesma célula pode ser alvo duas vezes no mesmo lote (dois pares ruins) e o que importa é o estado
## dela, não quantas vezes foi apontada. O prefixo de leito entra na ordem antiga porque
## `_thalweg_len` é a costura entre "fio" e "banco" para `thalweg_columns()` e para o podar.
func _canal_vivo() -> PackedInt32Array:
	var out := PackedInt32Array()
	for k in _thalweg_len:
		out.append(_river[k])
	for k in range(_thalweg_len, _river.size()):
		if _thal[_river[k]] >= 0:
			out.append(_river[k])
	return out


## O canal ganha largura: cada célula do tronco arrasta anéis de banco para os lados **talhados até
## caber lâmina** — o piso do banco vai a `espelho - 1`, nunca abaixo do leito do pai — e o **mesmo
## espelho** do tronco. Isso é o que faz a água ter frente em vez de fio, e o `_wtop` igual dos dois
## lados é o que faz não haver cachoeira na borda do canal. O leito do anel não depende mais do número
## do anel: o plano de cheia sai raso (um bloco) em volta do canal fundo (cinco), e é esse degrau de 4
## blocos entre fio e cheia que faz a seção ter frente em vez de vala de chuva. O degrau **interno**
## fica; o que este laço entrega a `_grade_banks` é a borda — cheia plana até o limite da faixa e parede
## de 5 blocos contra a planície depois dele é exatamente a caixa que o dono apontou no print.
##
## Quem entra é decidido por **corte**, não por altura acima do espelho: `novo = max(_thal[pai],
## min(base, espelho - 1))` — o banco desce até a lâmina, o talho decide se ele desce até ali, e corte
## nenhum eleva terreno — e a célula é recusada quando o corte passa de `RIVER_BANK_MAX_CUT`. A cláusula
## anterior a esta (*um degrau de altura por anel*, `novo = min(base, cama + r)`) foi embarcada na era 6
## e **não abriu a garganta**: o anel 1 dela valia `cama + 1 = 27` contra um talude de 35/36, isto é,
## talho 8-9 com o teto em 6, então a frente morria no anel 1 e os anéis que caberiam nunca eram
## percorridos. A régua de motivo mediu isso (`Rtalho (base=35-novo=27=8>6)` em k=176..,
## `.tools/_s29_foz_embarcado24.log`) e o histograma do talho necessário diz a mesma coisa em outra
## unidade (`.tools/_s29_largura_banco2.log`): **90** das 249 células do tronco pedem talho ≥ 7 para o
## anel 1 em degrau, **55** pedem ≥ 8 — o teto de 6 estruturalmente não abre a garganta naquele braço.
## No banco, a mesma célula pede 5-6 e entra, com o teto **intocado**.
##
## Os dois braços foram corridos na mesma mesa para a escolha ser de número, não de adjetivo
## (`.tools/_s29_largura_banco2.log`, 24 candidatos, todos com `viol_leito=0` e `sem_mar=0`). Embarcado
## — `aneis=7 talho<=6 boca=32+4 portao=0 regra=banco-l1`: canal **1 643** células (`+1 394` de banco),
## **1 336** cortadas, talho pior **6**, **4 382** blocos de terra, lâmina de 1 bloco nas 1 394 células
## de banco, e as faixas de seção `[0,8)=14,13`, `[8,24)=19,13`, `[24,64)=11,43`, `[64,249)=7,24` colunas
## com o sol medido nelas em **0,97 / 0,95 / 0,74 / 0,63** — contra os **1,90 / 0,12** e a coluna do print
## do dono em `largura=1 sol_est=0,00` que o braço embarcado devolvia. Os braços em volta dele, com
## nome: `aneis=5` fecha o meio em **9,35** e a coluna em `largura=13 sol_est=0,65` (canal 1 357, 1 090
## cortadas, 3 540 blocos) — é o corte menor que ainda pega sol; `aneis=3` já não pega (`6 / 0,24`,
## `[24,64)=7,08` com **0,59**); `aneis=16` compra **16,65** no meio a preço de lago (canal **2 562**,
## 1 983 cortadas, 6 997 blocos, `[8,24)=23,00`). E a régua de que o teto de 6 é a peça que segura o
## cânion, e não um detalhe: `talho<=5` no mesmo `aneis=7` fecha a garganta de novo — `largura=4
## sol_est=0,00`, `[24,64)` caindo de 11,43 para **7,20** — porque talho 5 não alcança a parede de 36.
##
## Escrito no gerador, o número foi conferido por régua independente e não pela própria varredura:
## `.tools/_s29_foz_banco.log` corre `.tools/_s29_foz.gd` contra o mundo gerado de verdade e devolve
## `tronco=249 canal=1643 largura_media=6.60`, as quatro faixas **14,13 / 19,13 / 11,43 / 7,24** e
## `contradicoes=0`. A inversão da palavra do motivo aparece na mesma célula dos dois logs: k=216
## (`desde_boca=32`, col 56,27) era `talho(base=35-novo=27=8>6)` e hoje é
## `aceita(base=35 novo=30 esp=31)` — com o teto impresso igual (`talho<=6`) dos dois lados, que é o
## sentido de a garganta ter aberto por regra e não por afrouxamento de teto.
##
## O que esta troca **não** paga: o talho de 4 382 blocos mexe `surface_height()` em **1 336** colunas
## das 16 384, então triângulos, `REF_BODY_SHA`, as quatro assinaturas de terreno e o custo de malha são
## da árvore nova e voltam por corrida, não por cabeça — e o teto de malha que decide se o alargamento
## coube no frame é o `MESH_FRAME_BUDGET_US` da perna 24, lido pelo gate da água.
##
## `_down` e `_accum` do banco passam a ser os do tronco que o reclamou. Isso é decisão, não
## vazamento: `_accumulate` já fechou e ninguém mais percorre a árvore de `_down` — `flow_at` e
## `river_band` leem `_accum` para pôr cor e tile, e as duas precisam responder "rio" na largura
## inteira, não só no fio d'água. A testemunha numérica é a checagem 1 do gate, que agora caminha
## o canal inteiro e exige que cada célula dele chegue ao mar pelo canal.
func _widen_channel(tronco: PackedInt32Array) -> void:
	var no_canal := PackedInt32Array()
	no_canal.resize(_base.size())
	# `tronco` É o `_river`: em Godot 4.7 um PackedInt32Array atribuído ou passado por parâmetro
	# compartilha o buffer (medido em `.tools/_s29_alias.gd` — `a=[1,2,3]`, `b=a`, `b.append(9)`
	# devolve `size_a=4`). Cada `_river.append(j)` daqui cresce o array que este laço percorre, e
	# ler `tronco.size()` dentro dele movia a janela da boca mais rápido do que `k` avançava: com
	# tronco 249 e boca 64, a partir das primeiras reclamações o limiar passou de 185 para 422 e
	# `boca` voltou a ser falso exatamente nas células que deságuam — a régua célula-a-célula da
	# sonda imprimia 14 vizinhos que passam em toda cláusula e não viraram canal. O tamanho entra
	# congelado antes do laço, e é dele que as duas leituras dependem.
	var nt: int = tronco.size()
	for t in tronco:
		no_canal[t] = 1
	for k in nt:
		var t: int = tronco[k]
		var cama: int = _thal[t]
		var espelho: int = _wtop[t]
		if espelho - cama < 2:
			continue
		var frente: Array[int] = [t]
		var boca := k >= nt - RIVER_MOUTH_COLS
		# Quantos anéis esta célula tenta: o teto da bacia, mais os da boca. Não entra aqui teto de
		# lâmina — a lâmina é cláusula de aceitação por célula, e escrevê-la como conta de anéis era
		# o que fazia `ate` mentir sobre quantos anéis o talho ainda comportava.
		var ate: int = (RIVER_BANK_RINGS if _accum[t] >= RIVER_BANK_WIDE_ACCUM else 1) \
			+ (RIVER_MOUTH_RINGS if boca else 0)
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
					# O banco não sobe escada nenhuma: ele desce até caber a lâmina pedida (um bloco
					# abaixo do espelho) e para no leito do pai, o que mantém `novo >= _thal[c]` por
					# construção. O `cama + r` antigo é o que matava a garganta — o anel 1 dela valia
					# 27 contra um talude de 35/36, ou seja, talho 8-9 contra um teto de 6, e a frente
					# morria antes dos anéis que caberiam. Aqui o mesmo talude pede 5-6 e entra.
					var novo: int = maxi(_thal[c], mini(_base[j], espelho - 1))
					# A monotonia cobrada pelo gate é entre a célula e o SEU pai, e o pai do anel 2 já
					# foi talhado: comparar com o leito do tronco deixaria um anel externo abaixo do
					# interno — que é `leito_nunca_sobe` quebrado com o fio intacto.
					if novo < _thal[c] or espelho - novo < 1 \
						or _base[j] - novo > RIVER_BANK_MAX_CUT:
						continue
					no_canal[j] = r + 1
					_thal[j] = novo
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
			# `_column_top` pula `WATER`, entao o `h` lido aqui e o **leito** quando a coluna e rio.
			# Sem esta guarda o gerado tinha solido no plano d'agua ou acima dele em **136** das
			# 1 540 colunas de canal, com pior pilar de 10 blocos e topo em `LEAVES`
			# (`.tools/_s29_banco2.log`, `PILAR fura_plano=136 ... pior=10 em (9,6) bloco=7`):
			# arvore plantada dentro do leito, e o que a tela le e a superficie perder a face.
			if h < VoxelChunk.SIZE_Y - 1 and c.get_block(x, h + 1, z) == BlockDefs.Block.WATER:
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
				# A copa se espalha para a coluna do vizinho, e uma folha no primeiro vão acima do
				# plano d'agua dela tapa a superficie: a malharia nao emite a face de topo de uma
				# coluna coberta, entao o rio abriria um buraco exatamente onde deveria brilhar.
				if c.get_block(nx, yy, nz) == BlockDefs.Block.AIR \
						and c.get_block(nx, yy - 1, nz) != BlockDefs.Block.WATER:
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
				# Mesma clausula da copa: o macico se espalha para a coluna do lado, e pedra pousada
				# no primeiro vao acima da lamina de um vizinho e agua sem face de topo.
				if c.get_block(nx, ny, nz) == BlockDefs.Block.AIR \
						and c.get_block(nx, ny - 1, nz) != BlockDefs.Block.WATER:
					c.set_block(nx, ny, nz, BlockDefs.Block.STONE)
