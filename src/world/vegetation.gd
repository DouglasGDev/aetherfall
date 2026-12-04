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
## banco de aeração do escoamento escolheu (`_aer` em water_sim.gd:193) por motivo igual: **um array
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
const V_FLOR_VERM: int = 5
const V_FLOR_AMAR: int = 6
const V_FLOR_ROXA: int = 7
const V_TAIPA: int = 8
const V_COGUMELO: int = 9
const V_NENUFAR: int = 10
const SP_COUNT: int = 11
const SP_NOMES: PackedStringArray = [
	"", "capim", "samambaia", "junco", "musso",
	"flor_vermelha", "flor_amarela", "flor_roxa", "taipa", "cogumelo", "nenufar",
]

## O que um herbívoro mastiga: **toda folha vascular que nasce em coluna seca** — capim, samambaia, as
## três flores e a taipa. A lista mora aqui e não no bicho porque a porta é desta classe: quem planta,
## quem recusa e quem tem o censo por espécie é o campo, e um predado em `herbivore.gd` envelheceria no
## segundo em que a pauta 18 acrescentasse folha. Cada exclusão tem o motivo da própria regra de plantio,
## lido em `ORDEM_APTIDAO` acima e nos portadores da pauta 33: **junco** e **nenufar** são os dois
## ripários (beira *ou* água vizinha, umidade 150 a 255, e o nenufar nasce **dentro** da lâmina), então o
## bicho não tem onde parar em cima deles; **musso** é tapete sem folha; **cogumelo** é fungo, e o
## predado do `e_comida` para ele é o mesmo que a casa cobra em toda checagem — um nome, não um palpite.
const COMIDA: Array[int] = [V_CAPIM, V_SAMAMBAIA, V_FLOR_VERM, V_FLOR_AMAR, V_FLOR_ROXA, V_TAIPA]


static func e_comida(kind: int) -> bool:
	return kind in COMIDA


## A **ordem** em que `_aptidao` julga, e não a lista das espécies (§7 da pauta 33). Ela não pode ser o
## `range(V_CAPIM, SP_COUNT)` que o HEAD tinha, por um motivo aritmético e não estético: o conjunto de
## colunas que o capim aceita — não-copa, solo de terra, bioma 2/3, umidade 70 a 235 — é **superconjunto**
## do das três flores (pisos 110/151/196 por tetos 150/195/235), então julgando capim primeiro ele fica
## com as 149 + 60 + 8 colunas delas e o censo sai **zero com gate verde**, que é a testemunha-constante
## (**#44**) na forma que nenhuma checagem de bucket vê. A taipa não cabe inteira nele: das 167 colunas que
## aceita, 68 estão no conjunto do capim e 99 fora dele, e essas caem no junco, que é superconjunto dela
## (3 307: beira *ou* água vizinha, umidade 150 a 255).
##
## Quem espalha **não** passa por aqui: `_espalhar` semeia a espécie do próprio pai (`_vizinho_adulto`),
## então esta tabela decide a **primeira** atribuição (boot e germinação de coluna vazia) e não reescreve
## uma planta já instalada.
##
## Duas testemunhas em arquivo, porque a primeira versão deste parágrafo tinha só uma e estava errada
## contra a outra. A sonda `_nicho_probe33.gd` julgou quatro ordens sobre o mesmo mundo, na mesma corrida
## (`docs/evidence/vegetacao-modelada-33/_nicho_probe33_v4.log`): **A**, a da árvore de leitura, zerava
## `taipa` com as 167 indo **todas** para o junco (`junco=2351`, e 2 351 − 2 184 é exatamente 167); **B** e
## **C**, com a taipa julgada antes das duas flores, devolvem `taipa=167` com os dois zeros de flor
## **continuando** — e 167 − 99 = 60 + 8, ou seja, as 68 que a taipa ainda perde em D são as faixas das
## duas flores, que vivem dentro do conjunto dela; **D**, flores antes da taipa, é a única em que toda
## espécie apta tem coluna própria. O gate percorre as 16 384 colunas por outro caminho, reproduz D item a
## item (`flor_vermelha=149/149 flor_amarela=60/60 flor_roxa=8/8 taipa=99/167 cogumelo=5/7
## nenufar=956/956`, no `_gate33_nenufar_restaurado.log` de 24 checagens) e é a linha que **nomeia quem
## come**: mutando a tabela de volta para o `range` do HEAD, o mapa sai `taipa(passa=167 vence=0
## comida_soma=167 comida_por:junco=99 capim=68)`, com as três flores indo todas para o capim, o cogumelo
## dividido `capim=1 junco=1 samambaia=5` e `nenufar=3/959` — a espécie mais exigente do campo com três
## colunas (`_gate33_mutante_ordemA_final.log`, árvore de 23). A regra é satisfazível; a
## ordem é que não deixa.
const ORDEM_APTIDAO: Array[int] = [
	V_NENUFAR, V_FLOR_ROXA, V_FLOR_AMAR, V_TAIPA, V_JUNCO,
	V_COGUMELO, V_SAMAMBAIA, V_FLOR_VERM, V_CAPIM, V_MUSSO,
]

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

## Teto de colunas marcadas por dente **no disco**. A cicatriz é um byte por coluna (16 KiB fixos, do
## tamanho dos outros arrays do grid), mas o que vai para o JSON é a **lista** das colunas marcadas, e uma
## lista sem teto é um save que cresce com o quanto o rebanho comeu. Cheia, a cicatriz nova não entra e
## `pasto_cheio` conta — a coluna volta a nascer no load, e isso é perda conhecida e publicada, não o
## silêncio do **#18** no spawn. `4 096` é a mesma ordem do `SUJO_MAX`: o teto de dentes de um campo com
## 16 384 colunas não pode ser maior que a fila do desenhador que o mostra.
const PASTO_MAX: int = 4096

## Colunas varridas no plantio do boot, e teto de plantas postas ali. O boot paga uma passada e o gate
## confere as duas grandezas (`varridas`, `postas`), porque "o mundo chega vivo" sem número é adjetivo.
const BOOT_VARRIDURAS: int = 8192
const BOOT_PLANTAS: int = 2500

## Probabilidade (em %) de um adulto semeiar uma coluna vizinha apta quando é sorteada.
##
## As seis cotas novas não são gosto: são a **densidade** que o §7 mediu por portador. A taipa (8 %) e o
## cogumelo (10 %) moram em faixas estreitas — 167 colunas de beira e 613 de sombra vizinha — e uma cota
## alta as espalharia pelo vale inteiro em minutos, que é o "exagerado" que o dono vetou. O nenufar (12 %)
## é o único que se espalha dentro do próprio portador (a lâmina), então ele pode ser o mais rápido sem
## sair da beira.
const ESPALHA_PCT: Array[int] = [0, 24, 16, 28, 10, 6, 6, 6, 8, 10, 12]
## A forma da mancha (§3.2 da pauta 34): o anel 1 (cardinais a 1, Chebyshev 1) planta com `MANCHA_R1_PCT`
## e o anel 2 (diagonais a 2, Chebyshev 2) com `MANCHA_R2_PCT` — densidade decrescente com a distância é
## o que faz o olho ler mancha em vez de pontilhado uniforme. `CO_PLANTA_PCT` mistura espécie dentro da
## mancha: campo real não é tapete monocultivo. Os três são julgados pelas checagens de forma e de
## mistura do gate (`indice` ≥ 3.05 do palco, `fm` ≥ 0.20, `jr` ≤ 0.60 — palco 3.391/0.122/0.729, teto
## do desenho medido no CO=100: 2.938/0.229/0.548) — mexer aqui é re-medir as duas. O CO=50 é o ponto
## de operação porque é o CO mais alto medido que ainda passa a forma; no CO=100 a mancha dissolve.
const MANCHA_R1_PCT: int = 70
const MANCHA_R2_PCT: int = 40
const CO_PLANTA_PCT: int = 50
## Passos de 20 Hz entre estágios, e vida total em passos, por espécie. A unidade é o **passo do
## mundo**, não a amostragem: quem converte é `_toca` (declaração acima), senão 200 passos viram ~17 s
## de relógio e ~340 passos de sorteio.
##
## As entradas existentes não se movem: o ciclo do capim/samambaia/junco/musso passou no gate da 30 e mexer
## nele é o "melhorar o que já passou" vetado. As seis novas entram pela mesma régua de grandeza — a taipa
## é a mais lenta (420 passos por estágio: bambu que se vê crescer) e o cogumelo o mais curto (140 e vida de
## 1 200: nasce, esporula e some numa tarde), que é o "depois de x tempo vai evoluindo" do dono com
## unidades que o relógio do mundo já fala.
const CRESCER_PASSOS: Array[int] = [0, 200, 320, 260, 240, 180, 180, 180, 420, 140, 220]
const VIDA_PASSOS: Array[int] = [0, 4000, 6000, 7000, 5000, 3000, 3000, 3000, 6000, 1200, 4800]
## Umidade (0..255) em que a espécie vive: abaixo de `MIN` ela seca, acima de `MAX` ela afoga. Os dois
## tetos por espécie é que fazem o vale ter faixas — junco na beira, capim no campo, nada no deserto.
##
## O piso do musso (`40`) é o que lhe dá um nicho próprio depois da ordem fixa de `_aptidao`: capim,
## samambaia e junco recusam o bioma gelado um a um, e o musso é o único que não recusa — mas com piso
## 140 ele morria na mesma por `umidade abaixo do piso`, e o censo saía musso=0 por duas regras que
## cobravam a mesma coisa. Com 40 ele pega a flanco da linha de neve (umidade ≥ 40 até ~h 46) e o pico
## pelado continua pelado, que é o que `surface_block` já desenha acima de 57.
##
## As **três** faixas de flor (110–150, 151–195, 196–235) são a divisão do mesmo portador em três espécies
## por razão medida, não por três cores bonitas: o §7 contou 217 colunas de clareira úmida aptas e a
## umidade é o que limita nelas (`abaixo_da_faixa=6882 acima=98`), então o degrau de umidade é o único
## discriminante que a casa já tem em código — sem hash de coluna, sem bucket novo e com a recusa de fora
## da banda nomeada pela dupla `REC_SECA`/`REC_EXCESSO` que já existe.
const UMID_MIN: Array[int] = [0, 70, 110, 150, 40, 110, 151, 196, 120, 150, 200]
const UMID_MAX: Array[int] = [0, 235, 245, 255, 220, 150, 195, 235, 255, 255, 255]
## Biomas em que a espécie existe, em máscara de `WorldGen.Biome` (0 frozen, 1 arid, 2 temperate,
## 3 wetland). O deserto fica de fora de todas por decisão, não por descuido: `surface_block` já não
## põe grama ali (world_gen.gd:1014-1022) e o gate quer o vermelho disso.
##
## O nenufar entra no gelo (bit 0) porque o portador dele é **lâmina rasa**, não clima: as 146 colunas
## fora do canal que o §7 contou são mar raso e poça de banco, e uma cuba congelada rasa é exatamente onde
## a folha de ninfa aparece. A cláusula da lagoa do dono mora aí — se a 26/29 um dia afundar uma cuba, o
## nenufar já tem onde nascer, sem bloco novo e sem `GEN_VERSION`.
const BIOMAS_OK: Array[int] = [
	0,
	(1 << 2) | (1 << 3),
	(1 << 2) | (1 << 3),
	(1 << 2) | (1 << 3),
	(1 << 0) | (1 << 2) | (1 << 3),
	(1 << 2) | (1 << 3),
	(1 << 2) | (1 << 3),
	(1 << 2) | (1 << 3),
	(1 << 2) | (1 << 3),
	(1 << 2) | (1 << 3),
	(1 << 0) | (1 << 2) | (1 << 3),
]
## Exigência de copa: 2 = exige céu aberto, 3 = exige sombra (própria **ou** do vizinho), 0 = não liga. É
## o que separa a samambaia do capim sem nenhuma regra nova de luz — a copa é um `LEAVES`/`WOOD` que a
## geração já põe.
##
## O `2` do capim é o que faz a ordem fixa de `_aptidao` ser uma **ecologia** e não um filtro: sem ele,
## toda coluna sombreada servia ao capim (110 < umidade < 235) e a samambaia — testada depois — nunca
## ganhava uma célula. Com ele os dois ocupam metades disjointas do mesmo chão, e o corte de copa pelo
## jogador (perna 12, `block_changed`) devolve a clareira ao capim no passo seguinte.
##
## O **1 morreu nesta perna**, e o motivo é um corpo no lugar errado: `COPA_OK == 1` julgava a samambaia
## pela copa da **própria** coluna, então o único chão onde ela nascia era embaixo de um `LEAVES`/`WOOD` —
## que é exatamente a árvore. A régua de corpo do §7 (`.tools/_veg33_chao2.log`) mediu o resultado: das 10
## plantas com corpo dentro de um bloco sólido, **4 de 4 samambaias estavam vivas** (`corpo_dentro_de_solido:
## samambaia=4 ... soma=10`) — o "em cima da água e no fundo" do dono tem o irmão "dentro do tronco". O `3`
## responde a mesma necessidade pela pergunta certa: sombra **própria ou do vizinho**, que é o chão da
## clareira sombreada e não o interior da árvore.
##
## O `3` do cogumelo precisava de um portador próprio porque o censo do §7 mediu que a copa da **própria**
## coluna não responde a pergunta dele: `COPA lida pelo estado colunas=929` contra `SOMBRA_DO_VIZINHO=613` —
## o cogumelo mora no chão aberto **debaixo da copa do vizinho**. Os dois números têm de continuar diferentes
## ou a regra virou duplicata; com o 1 fora da tabela, quem confere isso no gate é a checagem que compara a
## leitura própria (`_e_copa`) com a varredura de `_sombra_vizinha`.
const COPA_OK: Array[int] = [0, 2, 3, 0, 0, 2, 2, 2, 0, 3, 0]
## Máscara de solo aceito no topo da coluna, em `BlockDefs.Block`: capim e samambaia em terra, junco na
## areia/terra da margem, musso também em pedra e neve — é a única espécie que cresce no pedregulho, e
## é por isso que ele existe.
##
## A taipa aceita GRASS|DIRT e **não** SAND: o portador medido dela é a beira com grama (166 das 539
## colunas secas de margem), e areia de banco é onde o junco já mora. O nenufar leva GRASS|DIRT|STONE|SAND
## porque o que decide ele é a **lâmina**, não o leito — restringir o leito seria o junco de novo.
const SOLO_OK: Array[int] = [
	0,
	(1 << 1) | (1 << 2),
	(1 << 1) | (1 << 2),
	(1 << 1) | (1 << 2) | (1 << 4),
	(1 << 1) | (1 << 2) | (1 << 3) | (1 << 4) | (1 << 5),
	(1 << 1) | (1 << 2),
	(1 << 1) | (1 << 2),
	(1 << 1) | (1 << 2),
	(1 << 1) | (1 << 2),
	(1 << 1) | (1 << 2),
	(1 << 1) | (1 << 2) | (1 << 3) | (1 << 4),
]

## Profundidade (em células de água) em que o junco ainda é junco. `1` e não "qualquer": a régua do campo
## vivo achou **534 dos 576** juncos plantados em coluna de lâmina ≥ 2 (`.tools/_veg33_chao2.log`,
## `junco_vivo_por_lamina lam0=42 lam1=0 lam2=45 lam3=489`) — o "no fundo tbm?" do dono tem nome, e é este.
## A beira é o portador medido da espécie (a areia/terra do banco), e uma coluna de três células de água já
## não é banco: é canal. O teto corta 2 037 aptidões (junco `3 307 → 911` no braço P1 do §7, `.tools/_veg33_piso.log`).
const JUNCO_LAMINA_MAX: int = 1

## O envelope de cobertura: a clareira onde a espécie **abundante** pode formar mancha, e não o campo inteiro.
##
## Existe por uma queixa lida, não por estética: a flora da 30 nascia em qualquer coluna apta, e o dono viu
## "cada quadrado tem uma". O corte por umidade e por bioma já estava lá e não resolveu — medido em
## `.tools/_veg33_cand2.log`, `colunas_com_alguma` sai de **9 550** (58,29 % das 16 384 colunas) para
## **6 640** (40,53 %) com as regras de solo/água desta perna, e continuava campo raspado. O envelope foi o
## que mudou a face: o braço que escolheu o limiar (`.tools/_veg33_cob.log`) devolve **3 518** aptas com
## mancha (21,47 %), e no boot da revisão o censo do gate é `postas=1619` plantas sobre as mesmas
## 16 384 colunas (**9,88 %**) — um número de corrida, não de régua de aptidão, porque as três cláusulas de
## ciclo (adulto vizinho, cota do boot, idade) cortam depois. O que faltava não era mais uma
## condição de solo, era **espaço**: uma espécie pode ter habitat em todo o vale e ainda assim não dever
## cobri-lo inteiro.
##
## A forma é um ruído de valor bilinear **sem RNG** (`_cobertura`), porque a casa não aceita que o campo
## dependa de sorteio entre corridas e a malha do envelope precisa ser a mesma no boot, no passo e no load.
## `COBERTURA_LAD` é o lado da célula de ruído em blocos de mundo: 16 e não 4 porque a queixa é "mancha, não
## grão" — a varredura do §7 com lattice miúdo **reduziu** o agrupamento (o braço E4 da folha de envelope
## ficou arquivado como controle negativo).
##
## A cláusula recusa onde o campo **atinge** o limiar, então um número menor é uma mancha mais rarefeita.
## Três espécies de campo têm limiar (capim `45`, junco `55`, musso `40`); as outras sete já são raras pelo
## próprio portador (beira, sombra, lâmina, corpo) e ganhar um envelope por cima seria recusar duas vezes
## a mesma coluna por dois motivos, tirando do `REC_*` a resposta de qual regra mordeu. O nenufar **saiu**
## daqui (`60` → `0`): a queixa do dono nele é quantidade — "muita vitória-régia na água" — e a medida
## certa é a banda por **corpo** de água (`NENUFAR_CORPO_PCT`), não mais um campo por cima do mesmo
## portador que a cláusula de lâmina já cobre.
##
## `COBERTURA_GELO` aperta o limiar dentro do bioma 0, e o valor é corrida, não intuição: varrido de 40 a 22
## em `.tools/_veg33_gelo.log`, ele devolve `326 → 245 → 169 → 101 → 47` colunas geladas aptas, que são
## `163 → 123 → 85 → 51 → 24` plantas vivas estimadas no boot (contra os **243** do campo atual). O braço
## **G0** do mesmo log — tirar `SNOW` do `SOLO_OK` do musso, que era a minha primeira resposta — resolve a
## queixa com folga e abre o defeito contrário: o gelo é **30,29 %** do mapa (4 962 de 16 384, contado coluna
## a coluna na mesma corrida) e `BIOMAS_OK` só tem o bit 0 em musso e nenufar, então o braço devolve
## `no_gelo: soma=0` — um terço do mundo sem nenhuma planta. `30` é o meio da banda verde: mancha visível,
## sem tapete, bioma vivo.
const COBERTURA_LAD: int = 16
const COBERTURA_SAL: int = 21
const COBERTURA_LIMITE: Array[int] = [0, 45, 0, 55, 40, 0, 0, 0, 0, 0, 0]
const COBERTURA_GELO: int = 30

## A banda do nenufar é por **corpo**, não por campo: a queixa é "muita vitória-régia na água", e o corpo
## de água é a unidade que o jogador enxerga — dez folhas numa poça e a poça do lado vazia era sorteio,
## não natureza. `NENUFAR_CORPO_PCT` é o teto de folhas vivas do corpo (20 % das colunas de lâmina rasa),
## e `NENUFAR_CORPO_MIN` é o piso de corpo com direito à folha: poça de menos de dez colunas fica sem
## nenhuma, porque folha em corpo de duas colunas era meia poça coberta. A banda é julgada por
## `_recusa_motivo` (o motivo próprio de recusa diz a regra que mordeu) e semeada por corpo no boot.
const NENUFAR_CORPO_PCT: int = 20
const NENUFAR_CORPO_MIN: int = 10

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
const REC_TAIPA_FORA: int = 8
const REC_NENUFAR_FORA: int = 9
const REC_PE_SOLIDO: int = 10
const REC_FUNDO: int = 11
const REC_COBERTURA: int = 12
## A banda por corpo do nenufar. Motivo próprio de propósito: "fora da lâmina" e "corpo no teto" são
## regras diferentes, e o bucket que diz qual mordeu é o que faz o censo de recusa responder a queixa.
const REC_NENUFAR_CORPO: int = 13
const REC_COUNT: int = 14
const MOTIVOS: PackedStringArray = [
	"sem adulto vizinho",
	"solo",
	"bioma",
	"copa",
	"umidade abaixo do piso",
	"umidade acima do teto",
	"junco fora do canal",
	"coluna molhada e a especie nao aceita agua",
	"taipa fora da beira do canal",
	"nenufar fora da lamina rasa a vista",
	"pe da planta dentro de bloco solido",
	"agua mais funda do que a especie tolera",
	"fora do envelope de cobertura",
	"fora da banda do corpo do nenufar",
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
## Y **absoluto** onde o corpo da planta pisa, carimbado no mesmo sítio do `_chao`: `float(_e_topo) + 1`
## para as nove espécies de solo e `_e_agua` para o nenufar, que não tem bloco sob a folha — tem lâmina.
## Existe porque o desenhador **não segura referência ao mundo** — cláusula conferida em execução pela
## checagem `_test_desenhador_nao_escreve_o_mundo` — então ele não pode chamar `water_surface_y` por conta
## própria: quem conhece o plano é o estado, e a porta dele é esta. Custo: 4 B por coluna, 64 KiB no banco
## de 16 384 — a mesma ordem do `_chao` ao lado, e o preço é **uma vez**, não por quadro.
var _base := PackedFloat32Array()
var _vig := PackedInt32Array()
var _dry := PackedInt32Array()
## Corpo de água: `_corpo[i]` é o id da lâmina contígua (BFS de 4 lados sobre `water_cells_at == 1`)
## que a coluna molhada pertence, ou −1 se seca; `_corpo_tam`/`_corpo_vivas` são indexados **por corpo**.
## Nasce uma vez no boot (`_mapear_corpos`) e é imutável na sessão — o escoamento move nível dentro da
## mesma célula sem tocar o mapa de corpos, e o replantio do load re-deriva do zero. A banda do nenufar
## é julgada por esta tabela, e o `corpo_at()` do desenhador sai dela.
var _corpo := PackedInt32Array()
var _corpo_tam := PackedInt32Array()
var _corpo_vivas := PackedInt32Array()
var _corpos: int = 0
var _corpo_leituras: int = 0
var _colunas_rasas: int = 0
## Memória da coluna colhida (§3.3 da pauta 34 — "vc ve a planta crescendo na frente e depois quando
## volta ela ta pequena ou sumiu"): `_guardar_regen` carimba o que morreu e `_regen_fim` marca o passo
## de reabertura; a vida da coluna só consulta o carimbo. O rebrote volta no **estágio** guardado
## (`maxi(1, st)`), nunca no zero — a promessa do estado.
var _regen_fim := PackedInt32Array()
var _regen_sp := PackedInt32Array()
var _regen_st := PackedInt32Array()
var _regen_pro := PackedInt32Array()
var _regen_guardadas: int = 0
var _regen_pendentes: int = 0
var _rebrotes: int = 0
var _rebrotes_estagio0: int = 0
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
## Blocos de coluna que a lâmina ocupa (`world.water_cells_at`, ou seja `ceil(q/4)`). Entra no lugar da
## leitura de `water_q_at > 0` que `_e_molhada` já fazia e **não custa nada a mais**: é a mesma consulta ao
## mesmo array, e a grandeza inteira é o que a cláusula do nenufar precisa — "em cima da lâmina rasa"
## (§7 da pauta 33) não é "tem água", é **uma célula** de água. Uma coluna de três células é o junco do
## canal, não a folha de ninfa.
var _e_lamina: int = 0
## Plano de água da coluna, lido de `world.water_surface_y` — o **mesmo** número que a malharia desenha
## (`lvl − WATER_TOP_DROP`) e que o `RainFx` pousa o anel de impacto. Existe porque o nenufar não pisa um
## bloco: ele pisa a superfície, e `ground_at` dele devolve a lama **embaixo** da água. A consulta é
## condicionada a `_e_molhada` por um motivo de custo lido no mundo, não por gosto: `water_cells_at` só é
## > 0 quando `water_ready` (`voxel_world.gd:216-219` — o `not water_ready` é guarda de índice), e é
## exatamente o ramo `water_ready` de `water_surface_y` (`voxel_world.gd:1400-1402`) que devolve
## `lvl − 0,12` em O(1). Fora do pronto, o outro ramo desce até o primeiro voxel de água — e nele esta
## linha **nunca entra**, porque coluna sem tabela tem lâmina zero.
var _e_agua: float = -1.0
## Resposta da pergunta do vizinho: `-1` = ainda não lida nesta coluna, `0` = sem copa ao lado, `1` = com
## copa ao lado. Existe por causa do **cache** e não por causa da resposta: `_ler_ambiente` resetia para
## `-1`, então no máximo uma varredura de `JANELA_SOMBRA × 4` acontece por coluna lida, e não por espécie
## testada. É o que torna o terceiro valor de `COPA_OK` pagável no boot — o custo do braço sem cache foi o
## §2 da pauta 33 (medido lá: refazer a pergunta por espécie triplica o plantio).
var _e_sombra: int = -1
## O pé da planta tem espaço? `true` quando o voxel **acima** do chão da coluna não é sólido. Existe como
## **fato de coluna** e não como teste de espécie por uma razão de custo lida: a pergunta é a mesma para as
## dez espécies, então lê-la dentro de `_recusa_motivo` pagaria uma consulta ao mundo por espécie testada
## (a ordem de `ORDEM_APTIDAO` são dez chances por coluna, e o boot varre 8 192 colunas). Lida uma vez por
## `_ler_ambiente` custa **uma** leitura por coluna — que é o `+1` re-derivado no teto de leituras do gate.
##
## O portador dela é a queixa do dono com coordenada: das dez plantas com corpo dentro de um bloco sólido
## (`.tools/_veg33_chao2.log`), **4 samambaias e 1 cogumelo estavam vivas** — folha desenhada dentro de
## pedra ou de tronco. Uma delas (a coluna `40,9` do `_veg33_pocket.log`, `grama 30 / água 31 / ar 32 /
## pedra 33`) é o bolson de nascente que a cláusula do nenufar já recusava; esta pega as outras, que
## vinham pelo `COPA_OK == 1` e pela copa lida acima do topo e não do chão.
var _e_pe_livre: bool = true

var _due := PackedInt32Array()
var _due_head: int = 0
var _due_len: int = 0
var _sujo := PackedInt32Array()
var _sujo_len: int = 0
var _sujo_flag := PackedByteArray()
## Cicatriz de dente: `1` na coluna onde um animal comeu. Não é regra de crescimento — a coluna volta a ser
## apta no sorteio normal e `_pôr` sara a marca —, é a memória de **um fato que já aconteceu**, e ela existe
## por um motivo que o `clear()` deste arquivo confessava: o campo **não** é salvo, o load replanta por
## semente, e sem esta lista todo pasto comido renasce inteiro no instante em que o jogo abre o disco. A
## planta que o bicho comeu voltaria viva enquanto a fome dele continua gasta — duas grandezas do mesmo
## mundo discordando, que é o mandato 1 com rosto de save.
var _pasto := PackedByteArray()
var _pastos: int = 0
## Dentes que não entraram na cicatriz porque a lista estourou `PASTO_MAX`. Contado e publicado em
## `stats()` pela mesma razão que `_transbordos`: perder um distúrbio em silêncio é o **#18** do spawn,
## e aqui a perda tem nome — a coluna volta a nascer no load, o que é pior que sumir.
var _pasto_cheio: int = 0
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
## espécie veio o zero — na shape daquela época `REC_COPA` tinha **duas** branches simultaneamente vivas
## (`== 1` e `== 2`), então o bucket global era ambíguo por construção mesmo antes de as espécies crescerem.
## A dimensão continua pagando pelo mesmo motivo com `11` espécies e `13` baldes: `13 × 11 = 143` inteiros
## (re-derivada quando as três cláusulas da 33 entraram; o número antigo dizia `32`, que não batia nem com
## `REC_COUNT` nem com o vetor) e é o que permite ao gate dizer "espécie em zero **com a causa nomeada**".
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
## colheitas não diz **quem** o gastou. Três letras hoje: a suíte, que exerce a porta; a fauna herbívora que
## a perna 31b promete; e o jogador, que agora quebra planta pelo mesmo caminho do lavrar (§5 da pauta 34).
## A boca da toca **não** é cliente: o §3.5 da pauta 27 fecha a
## lista em `DIG_MATERIALS` ([`wolf.gd:110-115`](../../src/entities/wolf.gd#L110-L115)), que tem o GRASS como
## bloco de solo e nenhuma planta. Um `quem` fora da tabela é recusado e contado à parte, porque colheita
## registrada em bucket alheio é a testemunha-constante do **#44** com número.
const COLHER_SRC_SONDA: int = 0
const COLHER_SRC_FAUNA: int = 1
const COLHER_SRC_JOGADOR: int = 2
const COLHER_SRC_COUNT: int = 3
const COLHER_SRCOS: PackedStringArray = ["sonda", "fauna", "jogador"]

## Passos entre a colheita e a reabertura da memória da coluna (`_guardar_regen`/`_amostrar`). 400 é duas
## vezes o menor `CRESCER_PASSOS` da tabela (cogumelo 140): o rebrote custa o tempo de um ciclo de
## crescimento inteiro, e não um piscar — é o "com o tempo que passa" do pedido, não um respawn de jogo.
const REBROTE_PASSOS: int = 400

## Ocupância macia (§3.5 da pauta 34, com a emenda do dono de 2026-12-04): corpo só tem planta
## **terrestre** — hoje apenas a taipa (2,00 m). O junco saiu da tabela por palavra dele: "planta
## aquatica, nem deixe com colisao, isso serve mais pra terrestre". Medido antes do conserto, o corpo
## freava em 208 das 390 colunas ripárias alagadas (`planta da agua nao freia`), e um talvegue que
## empurra o jogador para fora dele não é margem viva, é parede.
## Zero aqui **é** o conserto completo: `ocupa_a_caixa` salta a espécie em `if alt <= 0.0`, então não
## sobra caminho por onde o junco volte a freiar. A altura **desenhada** continua 1,10 m
## ([vegetation_fx.gd:121]) de propósito — o pedido foi tirar a colisão, não a silhueta do junco —, e é
## por isso que o espelhamento com a `TINTA` do desenhador ([vegetation_fx.gd:108]) só é exigido para
## quem tem corpo: a gate confere `ALTURA_FISICA × ESCALA_POR_ESTAGIO` contra a régua desenhada na
## taipa, e não na planta que atravessa-se andando.
const ALTURA_FISICA: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.00, 0.0, 0.0]
const ESCALA_POR_ESTAGIO: Array[float] = [0.45, 0.75, 1.0]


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
	_base.resize(n)
	_vig.resize(n)
	_dry.resize(n)
	_corpo.resize(n)
	_regen_fim.resize(n)
	_regen_sp.resize(n)
	_regen_st.resize(n)
	_regen_pro.resize(n)
	_sujo_flag.resize(n)
	_pasto.resize(n)
	_due.resize(DISTURBIOS_MAX)
	_sujo.resize(SUJO_MAX)
	_recusas.resize(REC_COUNT * SP_COUNT)
	_colher.resize(COLHER_SRC_COUNT)
	_rng.seed = p_world.gen.world_seed
	p_world.block_changed.connect(_on_block)
	# A consulta macia do voxel_body aponta para ca pelo mesmo motivo do connect acima: quem tem o
	# estado e o registra, e o mundo so carrega o Callable — sem tipo Vegetation no VoxelWorld.
	p_world.soft_ocupancia = ocupa_a_caixa


## Estado volatório, pela mesma razão declarada pelo escoamento no `clear()` dele (water_sim.gd:240): o
## disco guarda **células de mundo**, e uma planta pendente vindo do save seria um organismo preso a uma
## coluna que o load acabou de reescrever. Limpar e replantar pela semente é a única leitura honesta.
func clear() -> void:
	_sp.fill(V_NADA)
	_st.fill(0)
	_age.fill(0)
	_toca.fill(0)
	_chao.fill(0)
	_base.fill(0.0)
	_vig.fill(0)
	_dry.fill(0)
	_corpo.fill(-1)
	_corpo_tam.clear()
	_corpo_vivas.clear()
	_corpos = 0
	_corpo_leituras = 0
	_colunas_rasas = 0
	_regen_fim.fill(0)
	_regen_sp.fill(V_NADA)
	_regen_st.fill(0)
	_regen_pro.fill(0)
	_regen_pendentes = 0
	_regen_guardadas = 0
	_rebrotes = 0
	_rebrotes_estagio0 = 0
	_sujo_flag.fill(0)
	# A cicatriz de dente vai junto com o resto do campo: `load_state()` a re-importa **depois** do
	# plantio do boot, e é por isso que a ordem do load existe (clear → plantar_boot → load_state) e não
	# é troca de linha. `_pasto_cheio` fica: é conta da sessao, como `_transbordos`, nao estado do campo.
	_pasto.fill(0)
	_pastos = 0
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
##
## `tick_de_mundo` é o carimbo de idade do dono (2026-12-02: *"dependendo do tempo de mapa ou que o jogo
## considerar ele ja nascer com x tamnho pra estimar idade dele"*): quantos **passos de 20 Hz** o mundo já
## viveu. Ele **limita** a idade, nunca a levanta — ver `_idade_do_boot` — e por isso o boot de um mundo
## novo (`setup_vegetacao`, chamando sem argumento = 0) continua plantando o mesmo campo jovem-adulto que a
## perna 30 selou, enquanto o load de um save de 10 568 passos planta gente com a idade do tempo em que a
## coluna poderia ter sido amostrada em vez de zero.
##
## O load passa o tick **do disco**, não o do relógio: `clock.tick` só é restaurado bem depois do
## replantio, dentro da mesma `load_game()`, e os dois lêem a mesma chave do mesmo dicionário
## (`d.get("tick", 0)`) — chamar com o relógio da sessão anterior é o defeito que a pauta nomeou como
## **#206 do tempo**, e é o motivo de o parâmetro ter default em vez de ler o mundo por conta própria: a
## peça não tem referência ao `SimClock` e não passa a ter por causa de uma idade.
func plantar_boot(tick_de_mundo: int = 0) -> Dictionary:
	var n: int = _w * _h
	var sorteadas: int = 0
	var postas: int = 0
	var mais_jovem: int = 0
	var corpos: Array[PackedInt32Array] = _mapear_corpos()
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
		var idade: int = _idade_do_boot(sp, tick_de_mundo)
		_pôr(i, sp, _estagio_da_idade(sp, idade), _e_umid, idade)
		if postas == 0 or idade < mais_jovem:
			mais_jovem = idade
		postas += 1
	# A banda do corpo entra **depois** do passe principal, e não antes: o passe sorteia colunas e
	# `REC_NENUFAR_CORPO` só morde quando `_corpos > 0`, então sem o mapa de corpos o boot plantaria
	# nenufar pelo passe normal e a banda nunca seria comprada. O post-passe percorre cada corpo com
	# passo determinístico (`tam / cap`) e planta até a cota do **corpo** — a cota global já gastou o
	# que gastou. Idade pela mesma `_idade_do_boot` do passe principal: mancha nova no boot não nasce
	# broto quando o mundo é velho.
	for corpo: PackedInt32Array in corpos:
		if postas >= BOOT_PLANTAS:
			break
		var tam: int = corpo.size()
		var cap: int = tam * NENUFAR_CORPO_PCT / 100
		if cap < 2:
			continue
		var b: int = _corpo[int(corpo[0])]
		if _corpo_vivas[b] >= cap:
			continue
		var passo_m: int = maxi(1, tam / cap)
		for m: int in cap:
			if postas >= BOOT_PLANTAS:
				break
			if _corpo_vivas[b] >= cap:
				break
			var i: int = int(corpo[(m * passo_m) % tam])
			if _sp[i] != V_NADA:
				continue
			_ler_ambiente(i % _w, i / _w)
			if _aptidao_de(i, V_NENUFAR) != V_NENUFAR:
				continue
			var idade: int = _idade_do_boot(V_NENUFAR, tick_de_mundo)
			_pôr(i, V_NENUFAR, _estagio_da_idade(V_NENUFAR, idade), _e_umid, idade)
			if postas == 0 or idade < mais_jovem:
				mais_jovem = idade
			postas += 1
	return {"varridas": sorteadas, "postas": postas, "teto": BOOT_PLANTAS,
		"tick_de_mundo": tick_de_mundo, "idade_minima": mais_jovem}


## O mapa de corpos de água: uma passada de BFS de 4 lados sobre as colunas com lâmina rasa
## (`world.water_cells_at == 1` — o mesmo predicado que `_e_lamina` deriva), sem RNG. Roda uma vez no
## boot, antes do passe de plantio, porque `_pôr` soma `_corpo_vivas` pelo mapa e um mapa vazio faria a
## banda do post-passe nunca morrer. Coluna seca não entra no BFS e não é marcada — um corpo não cresce
## por terra. Custo medido pelo contador próprio (`_corpo_leituras`): uma consulta O(1) por coluna do
## mundo, 16 384 no boot, contra o ~26 µs de uma `_ler_ambiente` — o preço do mapa é o de uma varredura
## linear, não o de dez mil leituras de ambiente.
func _mapear_corpos() -> Array[PackedInt32Array]:
	_corpo.fill(-1)
	_corpo_tam.clear()
	_corpo_vivas.clear()
	_corpos = 0
	_colunas_rasas = 0
	if world == null:
		return []
	var n: int = _w * _h
	var corpos: Array[PackedInt32Array] = []
	var fila := PackedInt32Array()
	fila.resize(n)
	for i: int in n:
		_corpo_leituras += 1
		if world.water_cells_at(i % _w, i / _w) != 1:
			continue
		_colunas_rasas += 1
		if _corpo[i] >= 0:
			continue
		var id: int = _corpos
		var membros := PackedInt32Array()
		var head: int = 0
		var len_f: int = 0
		fila[len_f] = i
		len_f += 1
		_corpo[i] = id
		while head < len_f:
			var m: int = fila[head]
			head += 1
			membros.append(m)
			var mx: int = m % _w
			var mz: int = m / _w
			for d: Vector2i in _VIZ4:
				var nx: int = mx + d.x
				var nz: int = mz + d.y
				if nx < 0 or nz < 0 or nx >= _w or nz >= _h:
					continue
				var mj: int = nx + nz * _w
				if _corpo[mj] >= 0:
					continue
				if world.water_cells_at(nx, nz) != 1:
					continue
				_corpo[mj] = id
				fila[len_f] = mj
				len_f += 1
		_corpo_tam.append(membros.size())
		_corpo_vivas.append(0)
		_corpos += 1
		corpos.append(membros)
	return corpos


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
		#
		# Quem aceita água são duas espécies e não uma: o junco, cujo portador é o canal, e o nenufar, cuja
		# casa é **uma célula** de água — então a lâmina que sobe para duas células por cheia do escoamento
		# afoga a ninfa do mesmo jeito que afogava o capim.
		#
		# O teto do junco era **qualquer** lâmina e virou `JUNCO_LAMINA_MAX` pela mesma régua que a cláusula
		# de aptidão: `.tools/_veg33_chao2.log` conta as plantas vivas por profundidade e devolve
		# `lam0=42 lam1=0 lam2=45 lam3=489` — 534 junco **dentro** de dois ou três blocos de água, que é o
		# "planta embaixo d'água" que o dono apontou. Sem esta linha, o boot novo planta raso e o escoamento
		# afunda a planta no mesmo passo, e a regra de nascimento fica decorativa: a planta que a cláusula
		# `_recusa_motivo` recusa continuaria viva por nunca ter sido re-julgada.
		var aceita_agua: bool = (_sp[i] == V_JUNCO and _e_lamina <= JUNCO_LAMINA_MAX) \
				or (_sp[i] == V_NENUFAR and _e_lamina == 1)
		if _e_molhada and not aceita_agua:
			_matar(i, MORTE_DISTURBIO)
		elif _chao[i] != _e_topo:
			# O chão desta coluna se moveu: lavra, bloco que cai, ou o escoamento levou o solo. A
			# planta fica onde estava, e o que ela pisa agora é outro y — a altura carimbada no
			# nascimento é a única testemunha disso sem varrer o pilar de novo no desenhador.
			_matar(i, MORTE_DISTURBIO)
		elif not _solo_ok(_e_solo, _sp[i]):
			_matar(i, MORTE_DISTURBIO)
		elif _copa_mudou(i, _sp[i]):
			_matar(i, MORTE_DISTURBIO)


## A copa é a única condição de habitat que pode **inverter** sem que a planta se mova: alguém colocou
## um `WOOD` sobre a samambaia, ou a árvore caiu e o musso ficou a céu aberto. `COPA_OK` vale 2 (exige céu
## aberto), 3 (exige sombra **própria ou do vizinho**); 0 não liga.
##
## O caso 3 entrou com a cláusula de aptidão e precisa de estar aqui também, senão o cogumelo ficaria
## vivo num chão que o corte de copa do jogador abriu ao sol — que é exatamente o evento que esta função
## existe para pegar. O índice é parâmetro porque `_sombra_vizinha` pergunta aos **vizinhos**, e a
## resposta não está nos campos de rascunho.
##
## O caso 1 saiu junto com a cláusula de `_recusa_motivo`: nenhuma espécie da tabela `COPA_OK` o usa desde
## que a samambaia passou a 3, e um ramo morto aqui mataria a planta de outra regra — é o **#206** com o
## rosto do passo, não do boot.
func _copa_mudou(i: int, sp: int) -> bool:
	if COPA_OK[sp] == 2:
		return _e_copa
	if COPA_OK[sp] == 3:
		return not (_e_copa or _sombra_vizinha(i))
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
		# Memória da coluna (§3.3): a coluna vazia com carimbo de rebrote **não** germina do vizinho —
		# ela é promessa da própria planta morta. Antes do prazo espera em silêncio (e não conta como
		# `REC_SEM_PAI`, que é a recusa de colonização, não de espera); no prazo, julga o carimbo
		# guardado: habitat mudou (a água secou, o bloco virou areia) e a memória morre pela porta do
		# colonizador. A leitura é própria porque o julgamento é da coluna, e `rsp/rst/rpro` saem
		# **antes** de `_limpar_regen` — o único decrementador de `_regen_pendentes`.
		if _regen_sp[i] != V_NADA:
			if _passos < _regen_fim[i]:
				return
			var rsp: int = _regen_sp[i]
			var rst: int = _regen_st[i]
			var rpro: int = _regen_pro[i]
			_limpar_regen(i)
			_ler_ambiente(i % _w, i / _w)
			if _aptidao_de(i, rsp) == rsp:
				var crescer_r: int = CRESCER_PASSOS[rsp]
				var rst_efetivo: int = maxi(1, rst)
				var idade_r: int = rst_efetivo * crescer_r + rpro * crescer_r / 100
				var st_novo: int = _estagio_da_idade(rsp, idade_r)
				_pôr(i, rsp, st_novo, _e_umid, idade_r)
				_rebrotes += 1
				if st_novo == 0:
					_rebrotes_estagio0 += 1
				return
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
		_pôr(i, seed_sp, 0, _e_umid, 0)
		_nascidas += 1
		return
	_ler_ambiente(i % _w, i / _w)
	# A ninfa é a única planta que **não** pisa um bloco, então é a única cujo chão se move sem que o
	# `block_changed` chegue: o escoamento muda o nível (`q`) dentro da mesma célula e o `set_block` não
	# acontece. `_chao != _e_topo` não morde nesse caso — o solo é o mesmo bloco — e o plano ficaria
	# no nível velho, flutuando ou submerso. Re-carimbar e sujar paga o plano sem dar ao desenhador uma
	# referência ao mundo: quem lê a água é o estado, que já a leu na linha acima.
	if sp == V_NENUFAR and _e_agua >= 0.0 and _base[i] != _e_agua:
		_base[i] = _e_agua
		_marcar_sujo(i)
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
	# A descida continua pelo **ar**, mas só dentro da coroa que o laço acima já viu, e só até `PILAR_AR`
	# blocos. Existe porque o laço de cima para no primeiro voxel que não é folha nem tronco, e a coroa de
	# uma árvore gerada não é cheia: tem bolso de ar entre dois andares de folha. Medido no braço P0 do §7
	# (`.tools/_veg33_piso.log`): **881 de 16 384** colunas terminavam o pilar em `AIR` com copa vista, e
	# `_e_solo` dessas colunas era ar — chão inexistente. As consequências eram duas, ambas com número:
	# a samambaia (única que *exigia* copa) ficava com 2 colunas aptas quando o portador tem 154, e o
	# cogumelo com 1 contra 7. Com a descida, o mesmo braço devolve `samambaia 2 → 154` e `cogumelo 1 → 7`
	# e o `pico_leituras` medido sobe de **17** para **19**, com 190 colunas encostando no teto de seis
	# (`descida_extra_hist (0..6) = 15503 38 106 180 211 156 190`, que somam as 16 384 do mapa). A régua da
	# casa não é o pico, é o teto **derivado**: `9 + 8` passava a `10 + 8 + PILAR_AR = 24` com o pé.
	#
	# Três coisas limitam o custo: entra **só** com copa vista (chão aberto não paga nada, que é a mesma
	# regra do laço de folha), para no primeiro bloco que não é ar, e **não re-carimba** o chão se o pilar
	# inteiro for ar até `PILAR_AR` — descer seis blocos de céu e chamar aquilo de chão é plantar no nada.
	# O braço recusado na mesma corrida: usar `world.surface_height` como chão custa **zero** leituras e
	# devolve o bloco **1 a 3 abaixo** do piso real em 62 colunas num mundo com `edits_globais=0`
	# (`.tools/_veg33_piso2.log`: `gen.surface_height == piso_real: 16322 de 16384, divergentes=62`) —
	# enterraria a planta, que é o defeito contrário com cara de economia.
	if copa and b == BlockDefs.Block.AIR:
		var y: int = h
		var des: int = 0
		while des < PILAR_AR and y > 1:
			y -= 1
			des += 1
			var bb: int = world.get_block_xyz(x, y, z)
			_leituras += 1
			if bb == BlockDefs.Block.AIR:
				continue
			h = y
			b = bb
			break
	_e_topo = h
	_e_solo = b
	_e_copa = copa
	# O pé lê **depois** da descida, porque a pergunta é sobre o chão da planta e não sobre o topo do
	# terreno: uma folha que pousa em `h` com um `LEAVES` em `h+1` está dentro da árvore. Uma leitura por
	# coluna, dez espécies consumindo a mesma resposta — o motivo de estar aqui e não em `_recusa_motivo`
	# está na declaração de `_e_pe_livre`.
	_e_pe_livre = not BlockDefs.is_solid(world.get_block_xyz(x, h + 1, z))
	_leituras += 1
	# A consulta era `water_q_at(x, z) > 0` e passa a ser `water_cells_at(x, z)`, que lê o **mesmo** array
	# pela mesma porta (`voxel_world.gd:244-248`): `cells = (q + 3) / 4` é zero exatamente quando q é zero,
	# então `molhada == (lamina > 0)` não é uma aproximação, é identidade, e nenhuma resposta que a 30
	# conferiu se move. O que a troca compra é a **profundidade em blocos**, que a cláusula do nenufar
	# exige: "em cima da lâmina rasa" não é "tem água", é uma célula de água.
	_e_lamina = world.water_cells_at(x, z)
	_e_molhada = _e_lamina > 0
	_e_bioma = world.gen.biome_at(x, z)
	_e_banda = world.gen.river_band(x, z)
	# A pergunta do vizinho é **por coluna**, não por espécie: o cache volta a `-1` aqui, então no máximo
	# uma varredura de `JANELA_SOMBRA × 4` acontece por leitura de ambiente — que é o que torna o terceiro
	# valor de `COPA_OK` pagável no boot. O braço sem cache está recusado com número no §2 da pauta 33.
	_e_sombra = -1
	_leituras += 3
	var u: int = UMID_BASE[_e_bioma] if _e_bioma >= 0 and _e_bioma < UMID_BASE.size() else 60
	if _e_molhada:
		# Uma consulta a mais **só** na coluna molhada, e é isso que deixa o teto de leituras por coluna
		# em `10 + k + p`: o `+= 4` do laço de vizinhança mora no ramo `else`, então seca paga 10+k+p e
		# molhada paga 7+k+p — o `+1` do `k` velho é a leitura do pé, que as duas pagam. O pilar de oito
		# voxéis que faz o `k = 8` do teto é coluna de árvore, que é seca, e `p` é o bolso de ar dentro
		# dela (`≤ PILAR_AR`), que só existe **dentro** de uma coroa: os dois crescem no mesmo ramo.
		_e_agua = world.water_surface_y(x, z)
		_leituras += 1
		u = 255
	else:
		# O reset não custa leitura e existe pela mesma razão dos outros campos de rascunho: uma coluna
		# seca julgada logo depois de uma molhada leria o plano da vizinha.
		_e_agua = -1.0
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

## Os oito lados do lançamento de anel externo da mancha e as quatro diagonais a 2 do anel 2: cardinal
## a 1 (anel 1) e diagonal a 2 (anel 2) são as duas distâncias que a checagem de forma mede
## (Chebyshev), e diagonais a 2 não passam por cima do anel 1 — a mancha tem anel interno e anel
## externo de fato.
const _OITO: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
	Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1),
]
const _DIAG2: Array[Vector2i] = [
	Vector2i(2, 2), Vector2i(-2, 2), Vector2i(2, -2), Vector2i(-2, -2),
]

## Voxéis acima do próprio chão que a pergunta do vizinho varre (§7, caso 3 de `COPA_OK`). Cinco e não o
## pilar inteiro porque a coroa de uma árvore gerada fica a 2–3 blocos acima do chão da coluna ao lado
## (tronco de 4 a 6 em `world_gen.gd:1124`), e o que se compra com a janela curta é o teto de leituras:
## `20` consultas no pior caso por coluna (`4 vizinhos × 5`), **uma vez** por leitura de ambiente e só
## para a espécie cujo `COPA_OK` é 3 — o cogumelo, que é a última cláusula **de habitat** de `_recusa_motivo`
## (as três de forma vêm depois e não consultam vizinho nenhum).
const JANELA_SOMBRA: int = 5

## Blocos de **ar** que a descida do pilar atravessa antes de desistir (§7 da pauta 33, braço P1 do
## `.tools/_veg33_piso.log`). Seis e não mais: o que a descida compra é o plantio embaixo da coroa — o
## chão de uma coluna de árvore é o `LOG`/`LEAVES`-debaixo, e não o topo da copa — e o que ela custa é
## `≤ PILAR_AR` leituras por coluna **coroada**. O teto maior não é folga, é o **#251** ao contrário: descer
## céu aberto e chamar o que se achou embaixo de chão planta no nada. O braço do teto maior no mesmo log
## ficou arquivado por isso, não por gosto.
const PILAR_AR: int = 6


## Valor do ruído de cobertura em `0..99` num canto de lattice: os `x`, `z` que ele recebe são **índices de
## célula**, não coordenadas de mundo. Hash de três inteiros sem RNG: `(x*73856093) ^ (z*19349663) ^ (sal*83492791)`
## com o `>> 13` de signed-shift, que é a forma que o instrumento do §7 correu e é a forma que embarca —
## trocar a função é re-derivar o campo inteiro, e o gate do envelope deixaria de descrever a mancha que
## foi medida.
static func _no(x: int, z: int, sal: int) -> int:
	var h: int = (x * 73856093) ^ (z * 19349663) ^ (sal * 83492791)
	h = (h ^ (h >> 13)) & 0x7fffffff
	return h % 100


## Cobertura do ponto de mundo `(x, z)` interpolando os quatro cantos da célula de lattice de lado `lad`.
## Bilinear, não por-célula: com o degrau por célula, o envelope corta em linha reta e a mancha ganha
## borda de grade visível — que é o defeito que a 29 acabou de tirar da água e a flora não pode reintroduzir.
static func _cobertura(x: int, z: int, lad: int, sal: int) -> int:
	var gx: int = int(floor(float(x) / float(lad)))
	var gz: int = int(floor(float(z) / float(lad)))
	var fx: int = x - gx * lad
	var fz: int = z - gz * lad
	var a: int = _no(gx, gz, sal)
	var b: int = _no(gx + 1, gz, sal)
	var c: int = _no(gx, gz + 1, sal)
	var d: int = _no(gx + 1, gz + 1, sal)
	var top: int = a + (b - a) * fx / lad
	var bot: int = c + (d - c) * fx / lad
	return top + (bot - top) * fz / lad


static func _solo_ok(bloco: int, sp: int) -> bool:
	if bloco < 0 or bloco >= 64:
		return false
	return (SOLO_OK[sp] & (1 << bloco)) != 0


## Espécie que a coluna aceita, na ordem fixa de `ORDEM_APTIDAO` (determinismo), ou `V_NADA`.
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
	for sp: int in ORDEM_APTIDAO:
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


## A regra, na ordem em que as cláusulas mordem — e a ordem **é** parte da regra, porque uma coluna pode
## falhar em duas delas e o bucket tem de dizer qual o portador recusou primeiro.
##
## As cláusulas de habitat que a pauta 33 acrescentou (§7), cada uma com o número do portador que a justifica:
## - `REC_MOLHADA` deixa passar o **nenufar** além do junco, porque o portador dele é água por definição
##   (`no_canal=1325 fora_do_canal=146`);
## - `REC_NENUFAR_FORA` é a diferença entre "tem água" e "lâmina **rasa à vista**": as 2 044 colunas de mar
##   do plano 29 têm três células de coluna e não são ninfa, e o §7 contou 1 471 com `water_cells_at == 1`.
##   Dessas 1 471, **1 453** têm o plano acima do topo do terreno e **18** têm o plano **tampado** por um
##   bloco (`.tools/_veg33_pocket.log`: `lamina1=1471 a_vista=1453 tampada=18 pior_folga=-10,120 em=9,6`) —
##   a coluna `40,9` é `grama 30 / água 31 / ar 32 / pedra 33`, um bolson de nascente sob uma laje, onde a
##   folha não boia: ela fica **dentro da pedra**. As duas metades cabem no mesmo balde porque o portador
##   recusado é o mesmo (`água`) e a espécie é uma só; o que a cláusula não pode é afirmar só a espessura,
##   que era o estado vermelho do gate da 33 (`na_lama=1` sobre 320 ninfas, a coluna `1192`).
## - `REC_TAIPA_FORA` é a beira, não o leito: `dentro_band=0` porque dentro do canal a coluna está molhada
##   e o predicado pede solo, e os **167** medidos são a margem encostada (quase os mesmos 166 de GRAMA no
##   topo das 539 colunas secas) — literalmente o pedido do dono, "se algum bloco de terra com grama tiver
##   na água nascer outros tipos de vegetação";
## - `COPA_OK == 3` responde a **outra** pergunta que o caso 1: o §7 mediu `COPA=929` colunas com copa na
##   própria coluna contra `SOMBRA_DO_VIZINHO=613` com copa ao lado, e os dois números têm de continuar
##   diferentes ou a regra virou duplicata.
##
## O **caso 1** de `COPA_OK` saiu da tabela e saiu daqui, com a cláusula junto: nenhuma espécie o usa
## (samambaia passou a 3) e a varredura das quatro mortes de corpo na folha de envelope não achou colunas
## que ele recusasse. Deixar um `if` morto é o **#206** na regra: o bucket `REC_COPA` passaria a ter uma
## origem que ninguém pode reproduzir.
##
## As três cláusulas do defeito que o dono viu na tela — `REC_PE_SOLIDO`, `REC_FUNDO`, `REC_COBERTURA` —
## vêm **depois** das de habitat, na ordem do instrumento, e por dois motivos lidos: as três custam
## pergunta ao mundo, e o censo de recusa tem de continuar dizendo qual regra de habitat mordeu antes de
## qualquer regra de forma. O `COBERTURA_GELO` só aperta o musso na prática (`.tools/_veg33_gelo.log`: no
## bioma 0 o nenufar dá `0` aptas e capim/junco caem em `REC_BIOMA` antes), mas a cláusula é por bioma e
## não por espécie justamente para não precisar de uma tabela segunda.
func _recusa_motivo(i: int, sp: int) -> int:
	if _e_bioma < 0 or _e_bioma >= BIOMAS_OK.size():
		return REC_BIOMA
	if (BIOMAS_OK[sp] & (1 << _e_bioma)) == 0:
		return REC_BIOMA
	if not _solo_ok(_e_solo, sp):
		return REC_SOLO
	if _e_molhada and sp != V_JUNCO and sp != V_NENUFAR:
		return REC_MOLHADA
	if sp == V_NENUFAR and (_e_lamina != 1 or _e_agua <= float(_e_topo) + 1.0):
		return REC_NENUFAR_FORA
	# A banda por corpo entra **depois** da porta de habitat (lâmina rasa à vista) e **antes** das
	# cláusulas que custam varredura: recusar pelo corpo só faz sentido para coluna que já é habitat, e
	# o motivo nomeado diz a regra que mordeu. `+1` porque a coluna julgada é a candidata: o corpo pode
	# estar no teto e esta é a folha que estouraria.
	if sp == V_NENUFAR and _corpos > 0:
		var b: int = _corpo[i]
		if b < 0 or _corpo_tam[b] < NENUFAR_CORPO_MIN:
			return REC_NENUFAR_CORPO
		if (_corpo_vivas[b] + 1) * 100 > _corpo_tam[b] * NENUFAR_CORPO_PCT:
			return REC_NENUFAR_CORPO
	if sp == V_TAIPA and _e_banda < 0 and not _vizinha_canal(i):
		return REC_TAIPA_FORA
	if sp == V_JUNCO and _e_banda < 0 and not _tem_agua_vizinha(i):
		return REC_JUNCO_LONGE
	if COPA_OK[sp] == 2 and _e_copa:
		return REC_COPA
	if _e_umid < UMID_MIN[sp]:
		return REC_SECA
	if _e_umid > UMID_MAX[sp]:
		return REC_EXCESSO
	# O caso 3 vem **depois** da umidade de propósito: é a última cláusula de habitat e por isso é a única
	# cuja varredura de vizinhos acontece em poucas colunas — o `umid >= 150` do cogumelo corta o campo antes
	# (medido pelo instrumento do §7: `umid>=150: frozen=0 temperate=6 wetland=0`).
	if COPA_OK[sp] == 3 and not (_e_copa or _sombra_vizinha(i)):
		return REC_COPA
	# Depois das cláusulas de habitat vêm as três do defeito que o dono apontou na tela, na ordem medida pelo
	# instrumento: pé, fundo, envelope. **Depois** e não antes, porque as três custam leitura de mundo e o
	# bucket do motivo tem de dizer qual regra de habitat mordeu primeiro quando a coluna nem é habitat.
	#
	# O pé é o `_e_pe_livre` da coluna, lido uma vez em `_ler_ambiente` — não a pergunta por espécie.
	if not _e_pe_livre:
		return REC_PE_SOLIDO
	# `REC_FUNDO` é o `JUNCO_LAMINA_MAX` como regra, e não só como filtro do boot: os 534 juncos de lâmina
	# ≥ 2 do campo vivo são o "no fundo tbm?" que o dono pediu, e a resposta medida é "até a lâmina 1".
	if sp == V_JUNCO and _e_lamina > JUNCO_LAMINA_MAX:
		return REC_FUNDO
	# O envelope só existe para quem tem limiar (`COBERTURA_LIMITE[sp] > 0`); as outras seis espécies já são
	# raras pelo portador e recusá-las duas vezes tiraria do `REC_*` a resposta de qual regra mordeu.
	var lim: int = COBERTURA_LIMITE[sp]
	if lim > 0:
		if _e_bioma == 0:
			lim = mini(lim, COBERTURA_GELO)
		if _cobertura(i % _w, i / _w, COBERTURA_LAD, COBERTURA_SAL + sp) >= lim:
			return REC_COBERTURA
	return REC_OK


## Tem copa **num dos quatro vizinhos**, procurada na janela `JANELA_SOMBRA` acima do chão desta coluna?
##
## Não é a mesma pergunta que `_e_copa`, que desce o pilar da **própria** coluna: uma árvore gerada tem
## tronco de 4 a 6 voxéis (`world_gen.gd:1124`) e coroa de três a quatro de raio, então quase toda coluna
## de clareira sombreada tem o LEAVES do vizinho acima do próprio chão e nenhum acima do próprio topo. É o
## **#251** com portador, e é a diferença entre os `929` e os `613` do §7.
##
## Três coisas a tornam pagável dentro do boot, que selou `us_por_varridura = 26,90` (§5 do readback da 33):
## - **cache por leitura**: `_ler_ambiente` zera `_e_sombra`, então no máximo uma varredura por coluna,
##   não uma por espécie testada;
## - **early-out**: devolve no primeiro vizinho com folha ou tronco na janela, e a janela é `JANELA_SOMBRA`,
##   não o pilar inteiro (`CHUNK_SIZE_Y`) — a copa de uma árvore de 6 blocos fica a 2 ou 3 acima do chão
##   do lado de fora dela, e cinco é o que a alcança sem varrer o céu vazio;
## - **só `get_block_xyz`**: não chama `surface_height` nenhum vizinho, porque o custo do `surface_height`
##   é um `while` sem teto e a régua de leituras por coluna do gate — o teto derivado de `_ler_ambiente`
##   mais as perguntas de vizinho de `VIZINHOS × (2 + JANELA_SOMBRA)` — é o que torna isso uma decisão e
##   não um detalhe.
func _sombra_vizinha(i: int) -> bool:
	if _e_sombra >= 0:
		return _e_sombra == 1
	_e_sombra = 0
	var x: int = i % _w
	var z: int = i / _w
	for d: Vector2i in _VIZ4:
		var nx: int = x + d.x
		var nz: int = z + d.y
		if nx < 0 or nz < 0 or nx >= _w or nz >= _h:
			continue
		for k: int in range(1, JANELA_SOMBRA + 1):
			_leituras += 1
			var b: int = world.get_block_xyz(nx, _e_topo + k, nz)
			if b == BlockDefs.Block.LEAVES or b == BlockDefs.Block.WOOD:
				_e_sombra = 1
				return true
	return false


## Uma das quatro vizinhas está **no canal** (`river_band >= 0`)? É a beira do rio como o gerador a
## define — a mesma grandeza que `_e_banda` lê para a própria coluna — e o portador dos 167 do §7.
## Quatro consultas ao array do gerador, com Bounds e contadas: a taipa é a única espécie que a pergunta,
## e ela só chega aqui fora da faixa (`_e_banda < 0`).
func _vizinha_canal(i: int) -> bool:
	var x: int = i % _w
	var z: int = i / _w
	for d: Vector2i in _VIZ4:
		var nx: int = x + d.x
		var nz: int = z + d.y
		if nx < 0 or nz < 0 or nx >= _w or nz >= _h:
			continue
		_leituras += 1
		if world.gen.river_band(nx, nz) >= 0:
			return true
	return false


## O junco pergunta aos quatro vizinhos se têm água — a semente cai na margem, não precisa estar ele
## dentro da lâmina. As leituras são **contadas**, como as das outras duas perguntas de vizinho: o teto
## de consultas por coluna da checagem 3 é a soma das três, e um laço que lê o mundo sem carimbar
## `_leituras` deixa a régua surda exatamente no braço que ela julga.
func _tem_agua_vizinha(i: int) -> bool:
	var x: int = i % _w
	var z: int = i / _w
	for d: Vector2i in _VIZ4:
		var nx: int = x + d.x
		var nz: int = z + d.y
		if nx < 0 or nz < 0 or nx >= _w or nz >= _h:
			continue
		_leituras += 1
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


## A mancha do espalhamento (§3.2 da pauta 34): o adulto semeia **por área**, não um vizinho por
## amostra. Um lançamento de anel 1 (cardinais) e um de anel 2 (diagonais a 2), cada um com o seu
## percentual — densidade decrescente com a distância é o que faz o olho ler mancha em vez de pontilhado
## uniforme — e uma rolagem de co-planta que mistura espécie dentro da mancha: campo real não é tapete
## monocultivo, e o pedido foi "por área, misturar". O `ESPALHA_PCT` da espécie continua sendo a porta —
## um `return` antes de qualquer leitura, porque a maioria dos sorteios não planta nada.
func _espalhar(i: int, sp: int) -> void:
	if _rng.randi_range(0, 99) >= ESPALHA_PCT[sp]:
		return
	var cx: int = i % _w
	var cz: int = i / _w
	var d8: Vector2i = _OITO[_rng.randi_range(0, 7)]
	var dist: int = 2 + _rng.randi_range(0, 1)
	_tenta_plantar(cx, cz, d8.x * dist, d8.y * dist, 100, sp)
	for k: int in 4:
		_tenta_plantar(cx, cz, _VIZ4[k].x, _VIZ4[k].y, MANCHA_R1_PCT, sp)
		_tenta_plantar(cx, cz, _DIAG2[k].x, _DIAG2[k].y, MANCHA_R2_PCT, sp)


## Uma tentativa da mancha: bounds, ocupação **antes** da leitura, rolagem de densidade do anel, e a
## leitura de habitat **antes** da rolagem de co-planta — porque a companheira é sorteada entre as
## espécies que passam a aptidão nesta coluna (`_companheira_valida`), e não entre todas. O sorteio
## cego que veio antes falhava habitat em terreno homogêneo e o fallback re-plantava a espécie-mãe:
## a mancha saía monocultivo (`d1=95% fm=0.036` no vermelho do gate) e as duas checagens do §7
## colhiam o contrário do pedido ("por área, misturar"). **A espécie-mãe é julgada como qualquer
## outra**: sem companheira válida, `sp` só planta se passa o mesmo `_recusa_motivo` da colonização —
## a versão que plantava sem julgar colocou ninfa em coluna seca (`sem_corpo=43`) e junco no fundo
## (`na_lama=8, folga=-36.000`) e o censo da ordem perdeu o nicho. Falha da companheira não recusa a
## tentativa **quando a coluna é habitat da mãe**; quando não é, ninguém nasce ali. O julgamento é o
## mesmo da colonização — habitat lido e julgado antes de plantar — e a tentativa segue custando
## **uma** leitura (`LEITURAS_POR_AMOSTRA`), porque `_companheira_valida` julga do estado já lido e
## nunca toca o mundo.
func _tenta_plantar(cx: int, cz: int, dx: int, dz: int, pct: int, sp: int) -> void:
	var nx: int = cx + dx
	var nz: int = cz + dz
	if nx < 0 or nz < 0 or nx >= _w or nz >= _h:
		return
	var j: int = nx + nz * _w
	if _sp[j] != V_NADA:
		return
	if _rng.randi_range(0, 99) >= pct:
		return
	_ler_ambiente(nx, nz)
	var escolha: int = sp
	if _rng.randi_range(0, 99) < CO_PLANTA_PCT:
		var cand: int = _companheira_valida(j, sp)
		if cand != V_NADA:
			escolha = cand
	if escolha == sp and _recusa_motivo(j, sp) != REC_OK:
		return
	_pôr(j, escolha, 0, _e_umid, 0)
	_espalhadas += 1


## Companheira de habitat: duas passadas sobre `ORDEM_APTIDAO` — conta as espécies ≠ `sp` cuja aptidão
## passa na coluna **acabada de ler** e sorteia uniforme entre elas; devolve `V_NADA` quando nenhuma
## outra serve, para o chamador plantar a espécie-mãe. Duas passadas e não uma lista porque a casa não
## aloca no caminho quente: são dez candidatos, e o Array descartado por tentativa seria outro débito
## sem medição. Julga por `_recusa_motivo` e não por `_aptidao_de` de propósito: candidata que não
## serve não é tentativa recusada, é candidato descartado, e o bucket motivo × espécie (`#205`) é de
## tentativas — o varredor de companheiras não pode inflá-lo. A **nínfa sai do sorteio**: a escassez
## dela é a banda por corpo (`REC_NENUFAR_CORPO`, teto de 20 %), e companheira que entra no corpo
## disputa o próprio nicho que a banda protege — com ela no sorteio, os corpos saturam durante os
## passos de vida e o censo da ordem colhe `nenufar=0/0`. Nínfa entra no mundo por boot e por mãe
## própria, sempre julgada pela banda; de companheira, nunca.
func _companheira_valida(j: int, sp: int) -> int:
	var quantas: int = 0
	for cand: int in ORDEM_APTIDAO:
		if cand != sp and cand != V_NENUFAR and _recusa_motivo(j, cand) == REC_OK:
			quantas += 1
	if quantas == 0:
		return V_NADA
	var alvo: int = _rng.randi_range(1, quantas)
	for cand: int in ORDEM_APTIDAO:
		if cand != sp and cand != V_NENUFAR and _recusa_motivo(j, cand) == REC_OK:
			alvo -= 1
			if alvo == 0:
				return cand
	return V_NADA


func _vigor_alvo(sp: int) -> int:
	var meio: float = float(UMID_MIN[sp] + UMID_MAX[sp]) * 0.5
	var faixa: float = maxf(1.0, meio)
	var d: float = absf(float(_e_umid) - meio) / faixa
	return clampi(int(255.0 * (1.0 - d)), 0, 255)


## Estágio que uma idade **compra**, lido pela mesma régua que `_amostrar` usa para subir (`_age >=
## (st+1) · CRESCER_PASSOS`), ao contrário. Não é uma regra paralela: é a mesma aritmética com o `st`
## resolvido de uma vez, o que faz o carimbo do boot e o crescimento do disco concordarem sem nenhum
## `if` novo — e é o que devolve ao dono o *"ele ja nascer com x tamanho"* sem mexer em `CRESCER_PASSOS`
## nem em `ESTAGIOS`, congelados pelo §6 da pauta.
static func _estagio_da_idade(sp: int, idade: int) -> int:
	var crescer: int = CRESCER_PASSOS[sp]
	if crescer <= 0:
		return 0
	return clampi(idade / crescer, 0, ESTAGIOS - 1)


## Idade que o boot carimba, com as duas contas que a gate lê separadas:
## - **teto** = `min(VIDA_PASSOS - 1, tick_de_mundo)`. Uma planta não pode ser mais velha que o mundo, e
##   o `VIDA - 1` é o que impede o boot de nascer já morto — a cláusula de morte em `_amostrar` é `>=`;
## - **piso** = `min(CRESCER_PASSOS, teto)`, ou seja: sorteio entre um passo de crescimento e o teto.
##   É o estágio 1–2 da perna 30 reescrito em **idade** em vez de estágio, e é o que segura o boot de um
##   mundo novo como campo vivo. Sem piso, `tick 0` daria idade 0 e estágio 0 para todo mundo — e como
##   quem espalha é **só** o adulto (`_espalhar` atrás de `_st[i] == ESTAGIOS - 1`), o vale nunca
##   colonizaria e a checagem `ciclo completo` da 30 voltaria vermelha por causa do carimbo novo.
## É a emenda do **#264**. A fórmula do §6 da pauta dividia o tick pela cadência de amostragem
## (`AMOSTRAS_DA_COLUNA ≈ 170` passos) e devolvia **62** para um tick de 10 568 — abaixo de
## `CRESCER_PASSOS` de todas as dez espécies, logo estágio 0 para sempre, que é o *"não evolui"* que o
## dono viu. O erro é de unidade: `clock.tick` **já é** passo de 20 Hz, a mesma grandeza das duas tabelas,
## e nenhuma conversão cabe entre elas — a cadência de amostragem diz com que frequência a coluna é
## **olhada**, não com que idade ela é posta no mundo.
func _idade_do_boot(sp: int, tick_de_mundo: int) -> int:
	var teto: int = VIDA_PASSOS[sp] - 1
	if tick_de_mundo > 0:
		teto = mini(teto, tick_de_mundo)
	return _rng.randi_range(mini(CRESCER_PASSOS[sp], teto), teto)


## Planta na coluna. `idade` é **paramétrica** e não zero por omissão: as duas germinações (`_amostrar`
## e `_espalhar`) nascem de um pai adulto e passam 0 explícito, e o boot passa a idade do mundo. É o
## carimbo que faltava — medido pelo §6 da pauta 33: **10 568** passos de simulação com toda planta em
## zero, porque `_pôr` zerava `_age` até no `set_block` que replanta.
func _pôr(i: int, sp: int, st: int, umid: int, idade: int) -> void:
	_sp[i] = sp
	_st[i] = st
	_age[i] = idade
	_toca[i] = _passos
	# `_e_topo` é o chão **depois** de descer o pilar da copa, e todo chamador de `_pôr` acabou de
	# chamar `_ler_ambiente` — é a única forma de a aptidão ter sido julgada. Carimbrar aqui, e não
	# reler `surface_height` no desenhador, é o que impede a samambaia de aparecer em cima da folha.
	_chao[i] = _e_topo
	# Duas bases, uma porta: o solo pisa o topo do bloco de chão (`+1`, o mesmo que o desenhador somava
	# sozinho), a ninfa pisa o **plano** que a água desenha. `_e_agua` nunca é −1 aqui, e não por sorte:
	# `_recusa_motivo` só aceita nenufar com `_e_lamina == 1`, e lâmina > 0 exige `water_ready`, que é o
	# ramo O(1) de `water_surface_y`. Carimbrar −1 seria plantar a folha no fundo do mapa.
	_base[i] = _e_agua if sp == V_NENUFAR else float(_e_topo) + 1.0
	_dry[i] = 0
	_vig[i] = clampi(umid, VIGOR_MINIMO, 255)
	_vivas += 1
	if sp == V_NENUFAR and _corpos > 0 and _corpo[i] >= 0:
		_corpo_vivas[_corpo[i]] += 1
	# Plantar **sobre** uma coluna com memória de rebrote limpa a memória: a promessa era da planta morta,
	# e a coluna acabou de ser ocupada por outra. `_limpar_regen` é o único decrementador de
	# `_regen_pendentes`, então a contagem não escorrega.
	_limpar_regen(i)
	_mut_last += 1
	# A cicatriz sara onde a planta volta a existir. Sem isto, uma coluna que o sorteio replantou **depois**
	# de ser comida entraria no próximo save marcada com planta viva, e o load seguinte mataria o que o
	# jogador está vendo — a marca é memória de "já foi comida", não regra de "não nasce aqui".
	if _pasto[i] != 0:
		_pasto[i] = 0
		_pastos = maxi(0, _pastos - 1)
	_marcar_sujo(i)


func _matar(i: int, porque: int) -> void:
	# O carimbo do que morre sai **antes** de apagar: `_guardar_regen` copia espécie/estágio/idade para a
	# memória da coluna, e capturar depois do zero guardaria o zero.
	var sp_m: int = _sp[i]
	var st_m: int = _st[i]
	var idade_m: int = _age[i]
	# A folha morta sai da conta do corpo **antes** da memória ser julgada: o rebrote volta a julgar
	# habitat com a banda por corpo, e a própria morta não pode ser contada viva no julgamento.
	if sp_m == V_NENUFAR and _corpos > 0 and _corpo[i] >= 0:
		var b: int = _corpo[i]
		_corpo_vivas[b] = maxi(0, _corpo_vivas[b] - 1)
	_sp[i] = V_NADA
	_st[i] = 0
	_age[i] = 0
	_toca[i] = 0
	_chao[i] = 0
	_base[i] = 0.0
	_vig[i] = 0
	_dry[i] = 0
	_vivas = maxi(0, _vivas - 1)
	_mortas[porque] += 1
	_guardar_regen(i, sp_m, st_m, idade_m)
	_mut_last += 1
	_marcar_sujo(i)


## Memória da coluna colhida ou morta (§3.3 da pauta 34). Guarda o **estágio que a planta tinha** — não
## um piso fingido: o rebrote é julgado com `maxi(1, st)` na vida da coluna, então o estágio zero é o
## único que o piso levanta, e é a checagem do rebrote que cobra a promessa. A leitura de ambiente é
## própria porque quem mata não pré-lê: `colher` e o dreno de distúrbio chegam aqui com os campos de
## rascunho descrevendo outra coluna — o **#205** com rosto de memória.
func _guardar_regen(i: int, sp: int, st: int, idade: int) -> void:
	_limpar_regen(i)
	if sp == V_NADA:
		return
	_ler_ambiente(i % _w, i / _w)
	if _aptidao_de(i, sp) != sp:
		return
	var crescer: int = CRESCER_PASSOS[sp]
	var pro: int = 0
	if crescer > 0:
		pro = clampi((idade - st * crescer) * 100 / crescer, 0, 99)
	_regen_sp[i] = sp
	_regen_st[i] = st
	_regen_pro[i] = pro
	_regen_fim[i] = _passos + REBROTE_PASSOS
	_regen_guardadas += 1
	_regen_pendentes += 1


## O único decrementador de `_regen_pendentes`. Toda saída da memória passa por aqui — plantio novo
## sobre a coluna (`_pôr`), reabertura julgada (`_amostrar`) ou guarda nova (`_guardar_regen`) — e por
## isso a contagem nunca escorrega para o lado de promessas fantasmas.
func _limpar_regen(i: int) -> void:
	if _regen_sp[i] == V_NADA:
		return
	_regen_sp[i] = V_NADA
	_regen_st[i] = 0
	_regen_pro[i] = 0
	_regen_fim[i] = 0
	_regen_pendentes = maxi(0, _regen_pendentes - 1)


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


## Marca a coluna como comida e **fica** marcada até a coluna voltar a ter planta (`_pôr` sara). Diferente
## do `_marcar_sujo`, que é fila de trabalho do desenhador e se esvazia, isto é estado do mundo: é a lista
## que `state_dict()` escreve no disco. Estourar o teto não descarta a colheita — a folha cai do mesmo
## jeito —, só perde a memória dela, e por isso sai contado (`_pasto_cheio`) em vez de mudo.
func _marcar_pasto(i: int) -> void:
	if _pasto[i] != 0:
		return
	if _pastos >= PASTO_MAX:
		_pasto_cheio += 1
		return
	_pasto[i] = 1
	_pastos += 1


func in_bounds(x: int, z: int) -> bool:
	return x >= 0 and z >= 0 and x < _w and z < _h


# ------------------------------------------------------------------ a porta de quem come

## A **única** porta de entrada de um ser vivo no campo: a colheita. Devolve a espécie colhida, ou
## `V_NADA` se a coluna não tem planta — o chamador precisa do "o quê" para baixar a fome certa, e é
## assim que o herbívoro come sem varrer o grid atrás da folha.
##
## O corpo é o caminho que já existe para a morte, e é por isso que a porta é barata: `_matar` decreta
## `_vivas`, carimba o motivo no contador e **chama `_marcar_sujo`**, então o desenhador vê a colheita no
## frame seguinte sem caminho visual novo. O campo não limita a cadência de quem colhe — uma escrita por
## chamada, e quem decide o ritmo é o tick do animal. O que ele limita é a **memória** da colheita: a
## cicatriz tem teto (`PASTO_MAX`), porque o que vai para o disco é a lista de colunas marcadas.
##
## **Quem compra hoje:** a fauna herbívora — `herbivore.gd:240` é o comprador da porta em `src/`, chamado
## pela rotina de pastagem do herbívoro com `COLHER_SRC_FAUNA`; e o jogador (dossiê 34 §4) colhe com
## `planta_no_pe()` + `material_da_colheita()`/`quantia_da_colheita()`, chamando a porta com
## `COLHER_SRC_JOGADOR`. A boca da toca (§3.5 da pauta 27) remove
## `DIG_MATERIALS`, que contém o GRASS bloco de solo e nenhuma planta, e a sonda do gate passa `COLHER_SRC_SONDA`.
## Três origens, e é por isso que `_colher` é um array por origem e não um contador: o censo precisa dizer
## **quem** comeu, e a 27 pede justamente "o que o mundo perde por causa do bicho".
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
	# A marca vem depois do `_matar` de propósito: `_matar` chama `_marcar_sujo` e é ele que manda o
	# desenhador apagar a folha no frame seguinte. `_marcar_pasto` é o que faz a morte **sobreviver** ao
	# load, que é a metade do pasto que o disco não tinha.
	_marcar_pasto(i)
	_colher[quem] += 1
	_colhidas += 1
	return sp


## A leitura que a colheita do jogador precisa: a espécie e o estágio da planta no pé da mira. O `y` é a
## âncora de mira — a planta só vale se a mira parou no chão dela (`ground_at`), porque o raio da câmera
## para no primeiro sólido: para as espécies de solo é o próprio chão, e para o nenufar (não-sólido) a
## mira atravessa a lâmina e para na lama embaixo, que é o `ground_at` dele. Sem âncora (`y = -1`) a
## leitura não confere altura — é a porta que a fauna 31b usa, que não mira nada. Ausência sai como
## `Vector2i(V_NADA, 0)`, lida como ausência, nunca como erro.
func planta_no_pe(x: int, z: int, y: int = -1) -> Vector2i:
	if not in_bounds(x, z):
		return Vector2i(V_NADA, 0)
	var i: int = x + z * _w
	var sp: int = _sp[i]
	if sp == V_NADA:
		return Vector2i(V_NADA, 0)
	if y >= 0 and y != _chao[i]:
		return Vector2i(V_NADA, 0)
	return Vector2i(sp, _st[i])


## O material que cada espécie solta ao ser colhida. Toda a flora vira FIBRA por decisão da pauta
## (§4.4): é o mesmo material que quebrar folha solta, e material por espécie teria que nascer como id
## de bloco novo — e os ids 9..18 seguem reservados pelo documento 10.
func material_da_colheita(sp: int) -> int:
	return BlockDefs.Block.FIBRA if sp != V_NADA else BlockDefs.Block.AIR


## A quantia que a colheita paga: é a idade que o dono pediu que precificasse a colheita
## ("dependendo do tempo ... ja nascer com x tamanho pra estimar idade"), então o estágio manda —
## estagio + 1 (1..3). Determinístico por decisão: idade é estado medido, não sorteio; o sorteio fica
## na lavra de bloco, onde a tabela do material manda.
func quantia_da_colheita(estagio: int) -> int:
	return clampi(estagio + 1, 1, ESTAGIOS)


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


## Progresso dentro do estágio atual em `0..1`, `−1` se a coluna está vazia e `1` se a espécie não tem
## aritmética de estágio (`CRESCER_PASSOS == 0`). É a leitura que o desenhador da brisa (perna 35) usa
## para escalar o vento pelo estágio sem reimplementar a régua de `_amostrar` em número solto.
func progresso_at(i: int) -> float:
	var sp: int = _sp[i]
	if sp == V_NADA:
		return -1.0
	var crescer: int = CRESCER_PASSOS[sp]
	if crescer <= 0:
		return 1.0
	return clampf(float(_age[i] - _st[i] * crescer) / float(crescer), 0.0, 1.0)


## Corpo de água da coluna (id do BFS do boot) ou −1. A banda do nenufar é por corpo, e o desenhador
## pergunta por ela sem varrer nada.
func corpo_at(i: int) -> int:
	return _corpo[i]


## Tamanho do corpo `b` (número de colunas de lâmina rasa) ou −1 fora do banco.
func corpo_tam_at(b: int) -> int:
	if b < 0 or b >= _corpos:
		return -1
	return _corpo_tam[b]


## Y do chão em que a planta foi posta. O desenhador **não** pode chamar `surface_height` no lugar: sob
## a copa de uma árvore gerada isso devolve a folha, 3 a 8 voxéis acima do solo, e a planta nasceria
## pendurada no ar.
func ground_at(i: int) -> int:
	return _chao[i]


## Y do mundo onde o corpo **pisa**: para as nove espécies de solo é `ground_at(i) + 1` (o mesmo número que
## o desenhador somava sozinho), para o nenufar é o plano de água carimbado no nascimento e re-carimbado
## quando o escoamento move a lâmina. Devolve o carimbo e não uma leitura: é por isso que o desenhador pode
## usar isto sem referência ao `VoxelWorld`.
func base_y(i: int) -> float:
	return _base[i]


## A caixa do corpo encontra uma planta que freia. O `voxel_body` chega por `VoxelWorld.soft_ocupa`
## (o `Callable` é preenchido aqui no `setup()`, junto do `block_changed` — o campo se registra
## sozinho, ninguém pendura ele em outro nó). Convenção de borda espelhada do `aabb_hits_solid`
## (voxel_world.gd): a face rente à divisória é livre, pelo mesmo epsilon do sólido. A base é o
## carimbo `base_y`, não `_chao + 1` — é a altura que o desenhador pinta e o jogador vê.
func ocupa_a_caixa(box: AABB) -> bool:
	var lo_x := floori(box.position.x)
	var hi_x := floori(box.end.x - 0.0001)
	var lo_z := floori(box.position.z)
	var hi_z := floori(box.end.z - 0.0001)
	for z in range(lo_z, hi_z + 1):
		for x in range(lo_x, hi_x + 1):
			if x < 0 or z < 0 or x >= _w or z >= _h:
				continue
			var i: int = x + z * _w
			var sp: int = _sp[i]
			var alt: float = ALTURA_FISICA[sp]
			if alt <= 0.0:
				continue
			var h: float = alt * ESCALA_POR_ESTAGIO[clampi(_st[i], 0, ESTAGIOS - 1)]
			var base: float = _base[i]
			if box.position.y < base + h and box.end.y > base:
				return true
	return false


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
## - ela **não** incrementa contador de recusa nenhum: quem conta recusa é `_aptidao_de`, e uma sonda que
##   marcasse bucket quebraria a conta da checagem 5. Ler sem participar é o que permite chamar isto 4 000
##   vezes num passo de teste e continuar medindo o campo.
## - ela devolve **quem vence** a coluna (`vence`, também por nome), e isso não é cortesias de leitura: a
##   checagem de censo testemunha a **recusa**, então uma espécie esmagada pela ordem sai verde com
##   `census=0` — foi exatamente assim que `taipa`, `flor_amarela` e `flor_roxa` passaram o gate em zero.
##   Sem `vence` o runner não distingue "nenhuma coluna passa" de "passa e a ordem não deixa", e a
##   segunda é a que o **#44** proíbe. O campo sai do mesmo laço que já julga as onze espécies — a
##   primeira com motivo `-1` em `ORDEM_APTIDAO` **é** o que `_aptidao` devolve, porque `_recusa_motivo`
##   é pura (só `_ler_ambiente` escreve em `_e_*`, e nenhuma das três perguntas de vizinho —
##   `_sombra_vizinha`, `_vizinha_canal`, `_tem_agua_vizinha` — chama `_ler_ambiente`), então a régua
##   não reimplementa a ordem nem paga uma leitura por campo.
##
## Emenda da pauta 33, para a frase não virar ficção: ela **não** é mais neutra em `leituras`. As três
## perguntas de vizinho de `_recusa_motivo` — `_tem_agua_vizinha`, `_vizinha_canal` e `_sombra_vizinha` —
## consultam o mundo e são contadas, porque a régua desta casa é toda consulta com nome (o teto do gate,
## hoje `(AMBIENTE_LEITURAS_FIXAS + PILAR_FOLHA_MAX + PILAR_AR) + VIZINHOS × (2 + JANELA_SOMBRA)`, com as
## quatro consts lidas **por nome** do estado). O que continua verdadeiro é que
## nenhuma delas escreve bucket, e por isso o censo de recusas da checagem 5 não se move com a sonda.
func sonda(x: int, z: int) -> Dictionary:
	if not in_bounds(x, z):
		return {}
	var i: int = x + z * _w
	_ler_ambiente(x, z)
	var por_que: Dictionary = {}
	var vence: int = V_NADA
	for sp: int in ORDEM_APTIDAO:
		var m: int = _recusa_motivo(i, sp)
		por_que[SP_NOMES[sp]] = MOTIVOS[m] if m >= 0 else ""
		if m < 0 and vence == V_NADA:
			vence = sp
	return {
		"chao": _e_topo, "solo": _e_solo, "copa": _e_copa, "umid": _e_umid,
		"bioma": _e_bioma, "banda": _e_banda, "molhada": _e_molhada, "recusas": por_que,
		# `lamina` é a grandeza em **blocos de coluna** (`water_cells_at`), e é por ela que o nenufar mora
		# na lâmina rasa e o junco no canal: `molhada` continua booleana porque é o que a checagem 12 da
		# pauta 30 lê (`bool(s.get("molhada", true))`), e trocar o tipo dela seria mover uma régua pousada
		# por conveniência de leitura. `sombra` é a resposta **por chamada**, nunca cache: o `-1` de
		# "ainda não lida" não tem interesse nenhum para quem sonda uma coluna.
		"lamina": _e_lamina, "sombra": _sombra_vizinha(i), "vence": SP_NOMES[vence],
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


## Censo por **id de espécie**, com `SP_COUNT` slots. O tamanho é derivado da tabela e não escrito à
## mão: um literal `[0, 0, 0, 0, 0]` aqui passa a ser um `IndexError` no instante em que entra a sexta
## espécie, e o erro cai dentro do `_test_campo_reprodutivel`, que é a checagem que compara os dois
## vetores — a régua contaria menos checagens com o mesmo "0 falhas" (mandato 1).
func census() -> Array[int]:
	var out: Array[int] = []
	out.resize(SP_COUNT)
	for i: int in _sp.size():
		out[_sp[i]] += 1
	return out


func stats() -> Dictionary:
	var censo: Array[int] = census()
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
		"corpos": _corpos, "colunas_rasas": _colunas_rasas, "corpo_leituras": _corpo_leituras,
		"regen_pendentes": _regen_pendentes, "regen_guardadas": _regen_guardadas,
		"rebrotes": _rebrotes, "rebrotes_estagio0": _rebrotes_estagio0,
		"pasto": _pastos, "pasto_max": PASTO_MAX, "pasto_cheio": _pasto_cheio,
	}
	# Uma varredura por `stats()`, não uma por espécie: as quatro chaves que o F3 já lia saem do mesmo
	# vetor e as seis novas entram com o nome da tabela, não escritos à mão. Contar espécie por espécie
	# seriam dez passadas de 16 384 colunas dentro de um `diagnostics()` que o F3 chama por quadro.
	for sp: int in range(V_CAPIM, SP_COUNT):
		out[SP_NOMES[sp]] = censo[sp]
	for k: int in COLHER_SRC_COUNT:
		out["colher_" + COLHER_SRCOS[k]] = _colher[k]
	# As dez chaves agregadas continuam aqui (**#205** mudou o vetor, não o contrato de leitura): a
	# suíte antiga e o F3 somam por motivo, e a dimensão de espécie é a `recusas()` de baixo.
	for k: int in REC_COUNT:
		var soma: int = 0
		for sp: int in SP_COUNT:
			soma += _recusas[k * SP_COUNT + sp]
		out["recusa_" + MOTIVOS[k]] = soma
	return out


## As recusas por **motivo × espécie** (`#205`), no índice `motivo * SP_COUNT + espécie`, com os nomes das
## regras em `MOTIVOS`. A soma das dez faixas agregadas de `stats()` é o censo de **quanto o campo foi
## olhado e recusado**; esta forma é a que responde **de qual espécie** veio o zero — pergunta que a sonda
## não conseguiu responder com o vetor antigo, de um slot por motivo.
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


# ------------------------------------------------------------------ a cicatriz no disco

## O que o disco guarda do campo é **uma lista de colunas onde um dente já aconteceu** — não o estado das
## plantas. A decisão da pauta 30 continua de pé: o `clear()` deste arquivo e o `plantar_boot()` do load
## são o caminho honesto de reconstrução, e gravar 16 384 colunas de espécie/estágio/idade seria trocar
## "não salvo" por "salvo caro". O que ela não resolvia era o **fato de ter sido comido**: o campo renascia
## inteiro enquanto a fome do bicho continuava gasta, que é o mandato 1 com rosto de save. Esta chave é o
## mínimo que fecha isso. Números planos (o disco é JSON, main.gd:1224-1226: objeto sem leitor volta null),
## e ela **não** encosta em `GEN_VERSION` nem em `FORMAT_VERSION` — disco sem a chave carrega cicatriz
## vazia, exatamente como carregava antes da perna.
func state_dict() -> Dictionary:
	var marcas: Array = []
	for i: int in _pasto.size():
		if _pasto[i] != 0:
			marcas.append(i)
	return {"version": 1, "pasto": marcas}


## Verificador **antes** de qualquer escrita, no padrão de `Fauna.valid_state` (fauna.gd:231) e pela mesma
## razão: um disco editado à mão não pode escrever índice fora do grid nem apagar a mesma planta duas vezes.
## O limite alto é `_pasto.size() - 1`, e não um número copiado do config: campo ainda não montado tem
## tamanho zero, e aí a faixa `0 … -1` é vazia por aritmética — nenhuma marca passa, sem cláusula extra.
## Vazio é sempre válido, porque todo save escrito antes desta perna não tem a chave.
func valid_state(d: Variant) -> bool:
	if not d is Dictionary:
		return false
	if d.is_empty():
		return true
	if not _plain_int(d.get("version"), 1, 1):
		return false
	var marcas: Variant = d.get("pasto")
	if not marcas is Array or marcas.size() > PASTO_MAX:
		return false
	var vistos := {}
	for v: Variant in marcas:
		if not _plain_int(v, 0, _pasto.size() - 1):
			return false
		if vistos.has(int(v)):
			return false
		vistos[int(v)] = true
	return true


## Repassa a cicatriz para o campo **depois** do plantio do boot (a ordem mora em main.gd no bloco do
## load, e é ela que impede o `_pôr` do boot de sarar as marcas que o disco acabou de trazer). Cada coluna
## marcada mata a planta que lá estiver: `_matar` já cuida de `_vivas`, do `_marcar_sujo` e do `_mut_last`,
## então o desenhador vê a folha sumir no frame seguinte sem caminho visual novo.
##
## Consequência aceita e escrita, não escondida: a morte replayed conta de novo em `mortas_pastos`, porque
## cada uma é uma instância real de planta removida pela regra do pasto. `_colhidas` e `_colher[fauna]`
## **não** contam de novo — a refeição foi do animal da sessão anterior, e o que o disco traz é o estado,
## não o apetite dele.
func load_state(d: Dictionary) -> void:
	if not valid_state(d):
		push_warning("Vegetacao: cicatriz invalida, campo preservado")
		return
	for v: Variant in d.get("pasto", []):
		var i: int = int(v)
		_marcar_pasto(i)
		if _sp[i] != V_NADA:
			_matar(i, MORTE_PASTO)


## Inteiro plano aceito **como float**, que é o que o JSON devolve para todo número (a mesma razão de
## `Fauna._integer`, fauna.gd:294). `NaN` e infinito ficam fora: a faixa já os recusa, e um índice assim
## viraria `int()` de coisa nenhuma.
static func _plain_int(value: Variant, low: int, high: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) \
		and float(value) >= float(low) and float(value) <= float(high) \
		and float(value) == floorf(float(value))
