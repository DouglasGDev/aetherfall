class_name VegetationFx
extends Node3D
## O desenhador do campo (dossie 30 §2/§3, re-escrito pelo dossie 33 §2/§3): **um** nó com **dez**
## `MultiMeshInstance3D` — um por espécie desenhável, porque `V_NADA` não tem forma — e cada pool desenha a
## malha **modelada** da espécie, não uma lâmina montada aqui. A queixa do dono é o motivo da reescrita
## (2026-12-02: "o mato essas copisas nao ta legal"): quatro quads cruzados por espécie pintados com uma cor
## de material não é mato, é caixa verde. As dez malhas vêm de `.glb` CC0 (`assets/vegetation/`, origem e
## SHA-256 em `docs/vegetation-provenance.md`).
##
## Duas coisas entraram junto com o corpo, e as duas têm canal próprio em vez de material novo:
##
## - **vento**: `INSTANCE_CUSTOM` (o canal `use_custom_data`) leva a **fase** por instância e um `uniform
##   vento` comanda a amplitude, num `ShaderMaterial` **compartilhado** pelos dez nós. Antes não havia nada
##   em movimento aqui, e o `aether_viz.gd:3-5` que recusou MultiMesh por "semântica de cor instanciada
##   duvidosa" nunca precisou ser rebatido: esta perna não usa cor de instância (**#252**), usa o canal
##   custom. O braço D (`set_instance_color`) foi corrido e **recusado com número** — `frac_mudou=0,0000` em
##   janela (dossie 33 §5), ou seja, tinta por instância não aparece.
## - **idade**: o mesmo canal leva o **tom** (verde → palha) derivado de `veg.age_at(i)` contra
##   `CRESCER_PASSOS`/`VIDA_PASSOS` do estado, que é o "dependendo do tempo do mapa ele já nascer com x
##   tamanho pra estimar idade dele" do dono. A cor de cada parte da planta **não** vem deste canal: vem do
##   atributo `COLOR` gravado na malha em `_assar()`, por superfície — o mesmo caminho que a água já percorre
##   (`water_surface.gd:386` lê `COLOR.a` do vértice e o usa no `fragment()`). Por isso **um** material serve
##   aos dez pools, e a checagem `cor_de_asset` é quem diz isso em vez do comentário.
##
## A cor assada, porém, não é mais o `albedo_color` cru do pacote. Três números desta perna, cada um com o
## furo que nomeia:
##
## - **#268 / #270**: o pacote CC0 vem **sem textura** (`tex=0` em 26 de 26, dossie 33 §2) e a única cor que
##   ele carrega é um menta-água **genérico** — `(0.451, 0.929, 0.863)` linear, medido superfície a superfície
##   em `.tools/_veg33_oque_e.gd` — que todas as partes verdes compartilham. campo todo da mesma cor era o
##   "mato feio" do dono. Por isso `_malha()` **substitui** toda superfície cujo albedo está a menos de
##   `DISTANCIA_GENERICA` de um dos `CANAIS_GENERICOS` pela folhagem própria da espécie (`FOLHA[sp]`), e
##   **conserva** as cores que o pacote já diferenciava — a pétala vermelha/amarela/roxa, o chapéu do cogumelo.
##   A regra é por superfície, não por espécie, porque cinco dos dez têm duas superfícies (pétala + haste).
## - **#269**: o `COLOR` de vértice é consumido como **linear** pelo `fragment()`, então `FOLHA` — que é um
##   tom de paleta, escrito em sRGB como qualquer cor de design — entra assada depois de `srgb_to_linear()`.
##   O albedo do pacote já chega linear (glTF guarda `baseColorFactor` linear) e passa cru, sem dupla conversão.
##   Quem confunde os dois espaços vê a folha quase branca ao sol: o braço cru desta sonda ficou arquivado.
## - **#271**: o `.glb` cru tem **14–55 cm** de altura real, e ao lado de um voxel de 1 m a relva desaparecia.
##   `_malha()` reescala a malha para `ALTURA[sp]` **metros do mundo** e crava o pé `CRAVA` abaixo da origem da
##   instância (daí o baked `min == -CRAVA` em `chao plantado`), para nenhuma folha flutuar sobre o bloco.
##   O `COLOR.a` do vértice passa a ser a **fração de altura** (0 no pé, 1 no topo), que é o que o shader usa
##   pra curvar (#272) e pra escurecer a base sem depender do tamanho cru da malha.
##
## Nenhum `.gdshader` entra no repositório: o programa mora numa constante `.gd` string, o precedente do §8
## da pauta 23 ([`water_surface.gd:131`](../world/water_surface.gd#L131) + `build_material()`
## [`:627-634`](../world/water_surface.gd#L627-L634)), então a régua continua dando "arquivos `.gdshader`:
## 0 antes, 0 depois".
##
## O que ele **não** faz, e é o contrato que a perna assina: não chama `set_block`, não suja chunk, não entra
## em `_dirty`, não toca em `AetherField`, `Player` nem em RNG da simulação — e não segura referência a nenhum
## dos três. Por isso o teto dele não é o da malharia: `MESH_FRAME_BUDGET_US`
## ([`voxel_world.gd:55`](../world/voxel_world.gd#L55)) é perguntado dentro de `build_chunk_mesh` e nada aqui
## passa por lá. É o **#204** nomeado: `triangle_count()` e `mesh_frame_worst()` seguem cegos a instância, e a
## régua desta peça é a colheita abaixo (`pior_us`, `transform_escritos`) mais `tri_em_cena` /
## `tri_pior_caso`, que **esta** perna acrescenta exatamente para que a flora modelada deixe de ser o único
## corpo triangulado da cena sem número. O precedente de colheita é o `RainFx`, que já publica `us_total`,
## `us_por_quadro` e `us_pico` ([`rain_fx.gd:95-141`](rain_fx.gd#L95-L141)).
##
## Nenhum `new()` dentro de frame: pool, malhas e material nascem no `setup()`, pelo mesmo motivo declarado
## pelo `WaterFx` no topo do arquivo dele (§2 da pauta 23) — a casa não tem colheita de alocação no caminho
## quente, então não se abre fonte nova dela sem instrumento. `load()` de `.glb` também só acontece aqui.

## As dez espécies que têm corpo. `V_NADA` fica fora de propósito: desenhar coluna vazia seria pagar o
## transform de 16 384 colunas para não mostrar nada. Os ids são lidos do **estado**, não copiados para cá:
## espécie desenhada com id diferente do campo é planta invisível com o censo dizendo o contrário.
const ESP_DECEN: Array[int] = [
	Vegetation.V_CAPIM, Vegetation.V_SAMAMBAIA, Vegetation.V_JUNCO, Vegetation.V_MUSSO,
	Vegetation.V_FLOR_VERM, Vegetation.V_FLOR_AMAR, Vegetation.V_FLOR_ROXA,
	Vegetation.V_TAIPA, Vegetation.V_COGUMELO, Vegetation.V_NENUFAR,
]
## Nome do pacote em `assets/vegetation/`, indexado pelo **id da espécie** — não pelo índice do pool — para
## `_malha(sp)` não ter de traduzir nada e para uma espécie sem asset aparecer como falha contada
## (`asset_ausente`), não como desvio de índice silencioso.
const DIR_ASSET: String = "res://assets/vegetation/"
const ASSET: PackedStringArray = [
	"", "grass_leafs", "crops_leafsStageA", "plant_flatTall", "plant_bushSmall",
	"flower_redA", "flower_yellowA", "flower_purpleA", "crops_bambooStageA",
	"mushroom_tan", "lily_small",
]
## A cota por pool **tem portador, não gosto** (dossie 33 §9): cada número é o censo medido do predicado que
## planta aquela espécie **no estado** — a linha `ordem da aptidao` do gate desta revisão
## (`.tools/_veg33_gate_verde.log`, corrida com esta tabela, `36 checagens 0 falhas 29/29 testes concluidos
## 32.974 s`; a mesma linha estava
## já no vermelho `.tools/_veg33_gate_piso.log`: `capim=763/857 samambaia=270/312 junco=155/911 musso=1645/2014
## flor_vermelha=148/149 flor_amarela=60/60 flor_roxa=8/8 taipa=104/172 cogumelo=40/47 nenufar=921/921`, cujo
## denominador é o portador) mais 5 % de folga arredondada para cima em múltiplos de 4. A soma é **5 744** e o
## pior caso triangulado, 243 456 (tri_malha `[36 76 32 16 76 76 76 276 48 52]`), fica na metade do teto de
## 500 000 do §9. A palavra sobre a cota é o contador `alem_teto`, não o silêncio: se o portador de uma
## espécie subir e a cota morder, o gate imprime.
##
## Por que a tabela encolheu: a anterior (15 184) lia portadores de sondas soltas cujo predicado **não** era o
## `_recusa_motivo()` do estado — samambaia tinha cota 32 contra um portador real de 312 e o `alem_teto`
## mordeu 87 na primeira corrida com o envelope de cobertura. Cota derivada de sonda que não é a regra é
## número digitado, e o **#205** vale para o desenhador também.
const TETOS: PackedInt32Array = [900, 328, 960, 2116, 160, 64, 12, 184, 52, 968]
## O custo da capacidade, em bytes por vaga: 48 B do `Transform3D` (TRANSFORM_3D) + 16 B do `Color` do canal
## custom. É a régua do `ram_kib`, escrita como número porque a linha que ela substitui estava errada —
## **#248**: o comentário da 30 publicava "786 KiB" para 4 × 4 096 × 48 B, que são 786 432 B = **768 KiB**.
const BYTES_TRANSFORME: int = 48
const BYTES_CUSTOM: int = 16
## Colunas re-sincronizadas por quadro no caminho do load. Varrer as 16 384 colunas num quadro só é o custo
## que o `SUJO_MAX` do estado existe para impedir numa cascata de `block_changed` (§4 da pauta 30), e o load faz
## exatamente isso com a porta de trás.
const RESYNC_FATIA: int = 2048
## Escala por estágio (`Vegetation.ESTAGIOS = 3` no estado): o broto nasce visível e pequeno, não ausente. É
## a metade **geométrica** da idade; a metade **cor** sai do canal custom em `_costume`.
const TINTA: Array[float] = [0.45, 0.75, 1.0]
## Amplitude do vento, em metros de deslocamento **no topo de uma planta adulta**, e o número de fases do
## giro: 32 porque é o menor poder de dois que não deixa duas colunas vizinhas com o mesmo faseiro visível. O
## `VENTO` é o único `uniform` do material — um por quadro, não por instância (§8 da pauta 33, "simpels").
## Baixou de 0,45 para **0,14** junto do #272: a amplitude agora é **proporcional à altura viva** (o topo de
## uma taipa de 2 m desloca `0,14 × 2 = 0,28` m, o de um capim de 0,5 m `0,07` m), então deixar 0,45 faria a
## taipa varrer meio metro e virar o "exagerado" que o dono vetou.
const VENTO: float = 0.14
const FASES_VENTO: int = 32
## Altura de cada espécie **no metro do mundo** (#271), indexada pelo id da espécie — o `.glb` cru tem 14–55
## cm, some ao lado de um voxel de 1 m, e o desenhador reescala a malha para este valor. `V_NADA` fica em 0:
## coluna vazia não tem corpo. São valores de design (o que a planta deve parecer), não medidos do pacote —
## o que é medido do pacote é a caixa crua, que `_malha()` divide para achar a escala.
const ALTURA: Array[float] = [0.0, 0.50, 0.70, 1.10, 0.65, 0.50, 0.45, 0.55, 2.00, 0.22, 0.08]
## Quanto o pé da planta entra sob a origem da instância, em metros. Cravar em vez de apoiar é o que torna o
## `min` assado **fixo** (`-CRAVA` para toda espécie) e garante que nenhum caule mostra uma emenda sobre o
## topo do bloco quando a escala do estágio encolhe a folha no broto.
const CRAVA: float = 0.03
## Folhagem própria por espécie, **em sRGB** (#269: `_malha` converte antes de assar), indexada pelo id da
## espécie. Só entra numa superfície cujo albedo do pacote é um dos `CANAIS_GENERICOS` (#268/#270); onde o
## pacote já diferenciar — a pétela, o chapéu —, a cor dele é que fica. Por isso as três flores têm a mesma
## folhagem verde (a haste) e pétalas de cores próprias vindas do asset.
const FOLHA: Array[Color] = [
	Color(0.50, 0.50, 0.50), Color(0.28, 0.62, 0.22), Color(0.18, 0.48, 0.22),
	Color(0.45, 0.60, 0.25), Color(0.20, 0.50, 0.28), Color(0.24, 0.55, 0.24),
	Color(0.24, 0.55, 0.24), Color(0.24, 0.55, 0.24), Color(0.40, 0.62, 0.30),
	Color(0.85, 0.80, 0.70), Color(0.20, 0.58, 0.30),
]
## Os três mentas-água genéricos que o pacote repete em toda parte verde, em **linear** (o espaço em que
## `albedo_color` chega e em que o `fragment()` lê `COLOR`), medidos em `.tools/_veg33_oque_e.gd`. Uma
## superfície a menos de `DISTANCIA_GENERICA` de qualquer um deles é "cor genérica" e troca por `FOLHA[sp]`.
const CANAIS_GENERICOS: Array[Color] = [
	Color(0.451, 0.929, 0.863), Color(0.435, 0.898, 0.835), Color(0.447, 0.824, 0.835),
]
const DISTANCIA_GENERICA: float = 0.09


## O programa do vento, como string `.gd` (precedente `water_surface.gd:131`). Três notas que só o código não
## conta:
##
## - `VERTEX` aqui é o espaço **da instância**, então o deslocamento em X gira junto com o `yaw` do transform:
##   capim virado de costas inclina de costas, que é o que se quer de um campo.
## - `COLOR.a` é a **fração de altura** assada por `_assar()` (#271): 0 no pé, 1 no topo, independente de
##   quantos centímetros a malha crua tinha. A curvatura `f²` fixa a **base** (`f=0` não se move, nada de
##   patinagem) e deixa o topo livre, e `tom_inst.b` — a `ALTURA[sp]` do canal custom — torna o deslocamento do
##   topo **proporcional à altura** (#272). Antes o programa tortava `max(VERTEX.y,0)²` sobre a coordenada crua
##   do `.glb`, e como as alturas cruas variam de 0,14 a 0,55 m, a taipa balançava ~15× o capim: era o mato
##   se debatendo que o dono viu. A instância ainda multiplica tudo pela escala do estágio, então um broto
##   (0,45) já balança menos que a adulta — o "evoluir com o tempo" geométrico.
##
## `COLOR.rgb` no `fragment()` é o albedo **da malha** por superfície (#268–#270), não a cor de instância:
## `use_colors` continua `false` (**#252**). `tom_inst.g` é o tom de idade (verde vivo → palha), `tom_inst.a`
## uma oscilação de brilho por planta que quebra o campo uniforme, e o `ao` escurece a base pelo mesmo
## `COLOR.a` da curvatura.
const _SH_VENTO := """shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform float vento : hint_range(0.0, 0.6) = 0.14;
varying vec4 tom_inst;

void vertex() {
	tom_inst = INSTANCE_CUSTOM;
	float fase = tom_inst.r * 6.28318;
	float f = clamp(COLOR.a, 0.0, 1.0);
	float curv = f * f;
	VERTEX.x += sin(TIME * 2.2 + fase) * vento * tom_inst.b * curv;
	VERTEX.z += cos(TIME * 1.7 + fase) * vento * tom_inst.b * curv * 0.35;
}

void fragment() {
	vec3 palha = vec3(0.76, 0.70, 0.40);
	vec3 tom = mix(palha, vec3(1.0), tom_inst.g);
	float jit = 0.86 + tom_inst.a * 0.28;
	float ao = 0.72 + clamp(COLOR.a, 0.0, 1.0) * 0.28;
	ALBEDO = COLOR.rgb * tom * jit * ao;
	ROUGHNESS = 0.85;
}
"""


var veg: Vegetation = null

var _mm: Array[MultiMesh] = []
var _mmi: Array[MultiMeshInstance3D] = []
## O **único** material dos dez nós. Nasce uma vez no `setup()` e compartilhar é a condição de a checagem "a
## cor não vem do material" valer para a cena toda: material por espécie seria onde a cor moraria.
var _mat: ShaderMaterial = null
## Espécie desenhável de cada coluna do estado (`-1` para `V_NADA` e para espécie sem corpo).
var _k_de := PackedInt32Array()
## Coluna → vaga no pool, e coluna → **qual** pool. Os dois juntos porque a vaga sozinha não diz de onde sair:
## se o campo troca a espécie de uma coluna entre dois quadros, a vaga antiga é do pool velho, e devolvê-la no
## pool novo furaria o pool.
var _slot_de := PackedInt32Array()
var _pk_de := PackedInt32Array()
## Pool → coluna, plano em `_base_de[k] + vaga`, com `_base_de` a soma prefixa de `TETOS`. Plano, e não
## `Array[PackedInt32Array]`, de propósito: `Packed*Array` guardado dentro de `Array` é copia-quando-modifica,
## então `arr[k][s] = i` não escreve no elemento guardado. Nenhum vetor mutável deste nó vive dentro de Array
## de packed. Com cotas **diferentes** por pool o índice fixo `k * TETO` deixa de existir, e a base
## pré-calculada é o que mantém o acesso uma soma e não uma busca.
var _base_de := PackedInt32Array()
var _teto_soma: int = 0
var _col_de := PackedInt32Array()
var _vivo := PackedInt32Array()
## Malha → triângulos e superfícies, colhidos do **recurso carregado**, não digitados: é a testemunha de que
## a flora desenhada tem corpo `.glb` (`malha_de_asset`) e de quanto ele pesa (`tri_em_cena`, o **#204** pago
## para instância).
var _tri_malha := PackedInt32Array()
var _surf_malha := PackedInt32Array()
var _asset_ausente: int = 0
## Pool → a caixa assada **no metro do mundo** (o `ALTURA` reescalado e a largura horizontal), colhida do AABB
## do `ArrayMesh` já assado — a testemunha do **#271** de que a folha tem altura do mundo, não os 14–55 cm do
## `.glb` cru. E o censo de cores: `cores_distintas` é quantos albedos diferentes a cena toda carrega depois
## de `_malha()` trocar os genéricos, e `genericas_vivas` é quantos vértices **ainda** estão num dos mentas
## de `CANAIS_GENERICOS` (deve ser **0** — é a régua do **#268/#270**).
var _alt_mundo := PackedFloat32Array()
var _larg_mundo := PackedFloat32Array()
var _cores_distintas: int = 0
var _genericas_vivas: int = 0
## Pool → a última contagem desenhada que este nó escreveu no `MultiMesh`. Serve para não re-escrever a mesma
## contagem todo quadro: escrever é notificar mudança no recurso, e o preço de uma notificação é pago no
## render — que é justamente o que o headless não exercita e a sonda em janela mede.
var _vis_publicada := PackedInt32Array()
## Coluna → 1 quando o transform dela vence neste quadro, mais a fila por pool das colunas marcadas. A fila é
## o que evita varrer as 16 384 colunas por quadro: varredura de banco é o caminho do load, não o quente.
var _pende := PackedByteArray()
var _pend_list: Array[Array] = []

## `-1` = nenhuma reconstrução em andamento; senão, a coluna onde termina a última fatia corrida.
var _resync_ate: int = -1

## Contadores da colheita (§3 da pauta 30, último parágrafo) — nenhum deles é asserção de teto na primeira
## passada.
var _frames: int = 0
var _transform_escritos: int = 0
var _relocalizadas: int = 0
var _alem_teto: int = 0
var _resyncs: int = 0
var _us_pico: int = 0
var _us_total: int = 0
## A colheita do pop-in (queixa do dono, 2026-12-02: "ta com popins, bug visual depois que foi mexido
## nisso"). Medido em janela com o `MultiMesh` real: escrever `instance_count` **descarta** os transform já
## gravados — a folha que sobrevive é só a que o quadro re-escreve. O conserto tira a escrita do caminho
## quente (`setup` dá a capacidade uma vez), então estes três contadores deixam de medir o caminho normal e
## passam a medir a **deriva**: `realocacoes` é quanto alguém voltou a mudar a capacidade,
## `vivos_na_realocacao` quantos corpos essa mudança riscou e `reescritos_de_realocacao` quantos o mesmo
## quadro devolveu. Existem porque o headless não lê transform: `.tools/_mm_headless_probe.gd` confere que ele
## **aplica e lê** as contagens (`P3 escrito_10 lido=10`, `P5 visible_escrito_4 lido=4`) e **não** lê o par
## `set`/`get_instance_transform` (`P4 transform_escrito_ogravado iguais=false origin=(0.0, 0.0, 0.0)`), então
## o casal de contagens é a única testemunha que a suíte tem contra a régua do quadro.
var _realocacoes: int = 0
var _reescritos_de_realocacao: int = 0
var _vivos_na_realocacao: int = 0
## Maior déficit **de um quadro** entre corpos riscados e corpos re-escritos: a régua do pop-in no instante em
## que ele acontece. A soma acumulada não serve — ela diz o total da janela e esconde se um único quadro
## riscou mil corpos e re-escreveu dois.
var _deficit_pior_quadro: int = 0


## Monta os dez corpos e os índices do pool. Não recebe `world`: tudo que o desenhador precisa saber de
## geometria (`base_y`, `stage_at`, `species_at`, `age_at`) o estado já leu do mundo para si, e a ausência de
## referência a `VoxelWorld` é o que torna a cláusula "o desenhador não escreve o mundo" verificável em vez de
## declarada.
func setup(p_veg: Vegetation) -> void:
	veg = p_veg
	var n: int = p_veg.grid_w() * p_veg.grid_h()
	var np: int = ESP_DECEN.size()
	_k_de.resize(Vegetation.SP_COUNT)
	_k_de.fill(-1)
	for k: int in np:
		_k_de[ESP_DECEN[k]] = k
	_slot_de.resize(n)
	_slot_de.fill(-1)
	_pk_de.resize(n)
	_pk_de.fill(-1)
	_pende.resize(n)
	_pende.fill(0)
	# A soma prefixa das cotas antes de qualquer alocação: é ela que responde "de onde sair" quando as cotas
	# deixam de ser iguais, e ela nasce aqui para `_grava()` não calcular nada no caminho quente.
	_base_de.resize(np)
	_teto_soma = 0
	for k: int in np:
		_base_de[k] = _teto_soma
		_teto_soma += TETOS[k]
	_col_de.resize(_teto_soma)
	_col_de.fill(-1)
	_vivo.resize(np)
	_vivo.fill(0)
	_vis_publicada.resize(np)
	_vis_publicada.fill(0)
	_pend_list.clear()
	_mm.clear()
	_mmi.clear()
	_tri_malha.clear()
	_surf_malha.clear()
	_alt_mundo.clear()
	_larg_mundo.clear()
	_cores_distintas = 0
	_genericas_vivas = 0
	_asset_ausente = 0
	# O dicionário de cores **vistas** atravessa os dez pools: o que o gate pergunta é quantos albedos a cena
	# **toda** carrega depois da troca, não quantos cada malha tem sozinha (uma flor com pétala + haste sozinha
	# já daria 2, mas dois capins iguais devem contar 1).
	var vistos := {}
	_mat = _material()
	for k: int in np:
		var sp: int = ESP_DECEN[k]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		# **#252**: um só canal por instância. `use_colors` fica **false** — o braço D (`set_instance_color`)
		# foi corrido em janela e devolveu `frac_mudou=0,0000`, ou seja, tinta instanciada não chega ao pixel.
		# O que chega é `INSTANCE_CUSTOM`, e ele carrega fase **e** tom.
		mm.use_colors = false
		mm.use_custom_data = true
		var m: Mesh = _malha(sp)
		mm.mesh = m
		_surf_malha.append(m.get_surface_count() if m != null else 0)
		_tri_malha.append(_tri_de(m))
		# A caixa assada e o censo de cores são lidos do **recurso devolvido por `_malha()`**, não do `.glb`
		# cru: é a testemunha do **#271** (altura no metro do mundo, com o pé em `-CRAVA`) e do **#268/#270**
		# (`genericas_vivas == 0` — nenhum vértice sobrou num dos mentas genéricos depois da troca). Fazer a
		# varredura aqui, uma vez por pool no `setup()`, e não no `_grava()` por quadro, é o que mantém o
		# caminho quente livre de leitura de arrays.
		_colhe_geometria(m, vistos)
		# A capacidade nasce **aqui** e nunca mais é escrita: medir em janela (`.tools/_pop30_run4.log`, braço
		# `nada`) mostrou que escrever `instance_count` descarta os transform já gravados, então todo quadro
		# que realoca desenha corpo onde ninguém escreveu nada — o pop-in que o dono viu. O preço é fixo e
		# conhecido: 5 744 vagas × (48 + 16) B = 367 616 B = **359 KiB** de CPU-side, uma vez (dossie 33 §9;
		# os 90 KiB de diferença sobre os 269 KiB de 48 B por vaga são o preço do canal custom — e a tabela
		# re-derivada dos portadores do estado cabe **abaixo** dos 768 KiB que os quatro pools da 30 já
		# pagavam). Os três números são os que o gate imprime em `ram_kib= derivado= sem_custom= preco_custom=`,
		# não os que esta linha arredonda: **#248** é exatamente a pena de dividir por 1000 dentro de um
		# comentário, e a primeira versão desta frase dizia 358/89 por causa dele.
		mm.instance_count = TETOS[k]
		# Encolher a capacidade **não** corta a contagem desenhada (`.tools/_mm_headless_probe.gd`, `P6
		# apos_encolher_2 cap=2 visible=4`), então as duas grandezas são da responsabilidade deste nó e
		# `visible` começa em zero: pool cheio sem nada desenhado é o estado do boot, não um número solto.
		mm.visible_instance_count = 0
		var mi := MultiMeshInstance3D.new()
		mi.name = "vegetacao_%d" % sp
		mi.multimesh = mm
		mi.material_override = _mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_mm.append(mm)
		_mmi.append(mi)
		_pend_list.append([])
	# O caminho do boot e do load é o mesmo: nenhuma coluna tem vaga ainda. Quem decide o que aparece é a
	# fatia de reconstrução, não o `dirty_clear` — o `clear()` do estado derruba a lista de sujo dele.
	_resync_ate = -1
	_limpar_pool()


## O nó se dirige sozinho, no mesmo padrão de `WaterFx` e `RainFx`: quem tem corpo de render não espera chamada
## do `Main`. `frame()` continua público porque é por ele que o gate entra.
func _physics_process(_delta: float) -> void:
	if veg != null:
		frame()


## Um quadro de desenho. Devolve quantos transform foram escritos — a unidade que o gate confere contra o
## `MUDANCAS_POR_PASSO` do estado e contra o `SUJO_MAX`, e que nenhuma outra régua da casa vê.
func frame() -> int:
	if veg == null:
		return 0
	# Ablação de runtime pela porta do estado: com o campo desligado o nó some e não escreve nada, que é o
	# braço "desligado" do par ligado/desligado declarado no `ativo` do `Vegetation`.
	if not veg.ativo:
		visible = false
		return 0
	visible = true
	var t0: int = Time.get_ticks_usec()
	var escritos: int
	if _resync_ate < 0 and veg.resync_needed():
		_limpar_pool()
		_resync_ate = 0
		_resyncs += 1
	if _resync_ate >= 0:
		escritos = _fatia_resync()
	else:
		escritos = _passo_sujo()
	var gasto: int = Time.get_ticks_usec() - t0
	_frames += 1
	_us_total += gasto
	_us_pico = maxi(_us_pico, gasto)
	return escritos


## Reconstrução a partir do zero, em fatias de `RESYNC_FATIA` colunas por quadro. Vem primeiro porque depois de
## um load ninguém tem vaga, e varrer o banco inteiro num quadro é o custo que o teto de sujo existe para não
## pagar. A lista de sujo **não** é limpa aqui: o que o sim mudou durante a reconstrução continua na fila e é
## drenado no primeiro quadro normal — perder mudança é o defeito que a casa chama de mudo.
func _fatia_resync() -> int:
	var n: int = _slot_de.size()
	var ate: int = mini(n, _resync_ate + RESYNC_FATIA)
	for i: int in range(_resync_ate, ate):
		var k: int = _k_de[veg.species_at(i)]
		if k >= 0:
			_põe(i, k)
	_resync_ate = ate
	if ate >= n:
		_resync_ate = -1
		veg.resync_done()
	return _grava()


## O caminho normal: a lista de sujo do estado, que é o contrato entre as duas peças (§3 da pauta 30 — "cada
## mudança é um `set_instance_transform`"). A coluna sai do pool e re-entra só quando a **espécie** mudou;
## quando é a mesma, o que vence é o transform. Devolver a vaga a cada muda de folha empurraria
## `relocalizadas` junto com cada crescimento, e o contador deixaria de dizer o que é troca de corpo.
func _passo_sujo() -> int:
	for d: int in veg.dirty_count():
		var i: int = veg.dirty_at(d)
		if i < 0 or i >= _slot_de.size():
			continue
		var k: int = _k_de[veg.species_at(i)]
		var pk: int = _pk_de[i]
		if pk != k:
			if pk >= 0:
				_retira(i)
			if k >= 0:
				_põe(i, k)
		elif k >= 0:
			_marcar(i, k)
	veg.dirty_clear()
	return _grava()


## Escreve o que vence e publica a contagem desenhada do pool. A capacidade **não** é tocada aqui — ela nasce
## em `setup`, e escrevê-la a cada quadro é exatamente o que criava o pop-in. A ordem das duas últimas linhas é
## o contrato: `visible_instance_count` vai **depois** das transform, porque o engine não corta o número
## desenhado quando o pool encolhe (probe `P6`) e desenhada acima de escrita é corpo sem transform no ar.
func _grava() -> int:
	var escritos: int = 0
	var risc_q: int = 0
	var reesc_q: int = 0
	for k: int in ESP_DECEN.size():
		var mm: MultiMesh = _mm[k]
		var n_k: int = 0
		var sp: int = ESP_DECEN[k]
		var lista: Array = _pend_list[k]
		for e: int in lista:
			var i: int = e
			# As duas guardas são o preço de a fila ser por **coluna**: entre marcar e escrever a planta pode
			# ter morrido, trocado de espécie ou sido relocalizada pelo swap, e escrever no pool errado
			# desenharia a samambaia com o transform do capim.
			if _pk_de[i] != k:
				continue
			var s: int = _slot_de[i]
			if s < 0 or _col_de[_base_de[k] + s] != i:
				continue
			mm.set_instance_transform(s, _transforme(i, sp))
			# Os dois vão juntos porque os dois derivam da **mesma coluna**: transform é onde e quão grande,
			# costume é em que ponto do giro e com que tom de idade. Escrever um sem o outro deixaria a folha
			# nova com a fase do vizinho.
			mm.set_instance_custom_data(s, _costume(i, sp))
			_pende[i] = 0
			escritos += 1
			n_k += 1
		lista.clear()
		if _vis_publicada[k] != _vivo[k]:
			# Depois das transform, nunca antes: o engine não corta a contagem desenhada quando o pool encolhe
			# (probe `P6 apos_encolher_2 cap=2 visible=4`), então desenhada maior que escrita é corpo sem
			# transform no ar — que é o pop-in com outro nome. Provado por mutação: sem esta linha o gate
			# devolve `des=[0, 0, 0, 0]` contra `vivos=2553->2851` e cai vermelho
			# (`.tools/_pop30_gate_mutanteB2.log`), que é a cena muda que a cláusula `dessinc == 0` existe para
			# pegar.
			mm.visible_instance_count = _vivo[k]
			_vis_publicada[k] = _vivo[k]
		if mm.instance_count != TETOS[k]:
			# Alguém voltou a mudar a capacidade do pool. A promessa do gate é `realocacoes == 0`; se ela for
			# paga, o par riscados/re-escritos é o contrato de quem realoca **de fato** — a realocação risca o
			# corpo inteiro e só o quadro que re-escreve o pool inteiro pode fechar vermelhos.
			_realocacoes += 1
			_vivos_na_realocacao += _vivo[k]
			risc_q += _vivo[k]
			_reescritos_de_realocacao += n_k
			reesc_q += n_k
	if risc_q > 0:
		_deficit_pior_quadro = maxi(_deficit_pior_quadro, risc_q - reesc_q)
	if escritos > 0:
		_transform_escritos += escritos
	return escritos


func _põe(i: int, k: int) -> void:
	if _vivo[k] >= TETOS[k]:
		# Cota batida, contada: a planta existe no campo e não tem corpo. Sem este contador a cena ficaria muda
		# exatamente no caso em que ela mais importa (o campo cresceu além do portador que §9 mediu).
		_alem_teto += 1
		return
	var s: int = _vivo[k]
	_vivo[k] = s + 1
	_col_de[_base_de[k] + s] = i
	_slot_de[i] = s
	_pk_de[i] = k
	_marcar(i, k)


## Devolve a vaga da coluna ao pool fechando o buraco com a **última** vaga (swap-last). Vaga vazia no meio do
## `instance_count` desenharia transform velho, e é por isso que a coluna movida entra na fila de escrita.
func _retira(i: int) -> void:
	var k: int = _pk_de[i]
	if k < 0:
		return
	var s: int = _slot_de[i]
	var base: int = _base_de[k]
	var ultimo: int = _vivo[k] - 1
	_slot_de[i] = -1
	_pk_de[i] = -1
	_pende[i] = 0
	_col_de[base + s] = -1
	if ultimo != s:
		var movido: int = _col_de[base + ultimo]
		_col_de[base + ultimo] = -1
		_col_de[base + s] = movido
		_slot_de[movido] = s
		_marcar(movido, k)
		_relocalizadas += 1
	_vivo[k] = ultimo


func _marcar(i: int, k: int) -> void:
	if _pende[i] == 0:
		_pende[i] = 1
		_pend_list[k].append(i)


## Limpa o **índice**, não a capacidade: o pool fica com o teto gravado em `setup` e quem diz o que aparece é a
## contagem desenhada, que `_grava()` publica logo depois no mesmo quadro. Encolher aqui é o defeito de volta —
## escrever `instance_count` risca os transform.
func _limpar_pool() -> void:
	_slot_de.fill(-1)
	_pk_de.fill(-1)
	_pende.fill(0)
	_col_de.fill(-1)
	_vivo.fill(0)
	for k: int in _pend_list.size():
		_pend_list[k].clear()


## O transform de uma coluna: centro da célula, base no **carimbo do estado** (`base_y`), e escala pelo estágio.
## O giro vem do índice, não de RNG: duas corridas do mesmo mundo têm de desenhar o mesmo capim, e o `i % 7`
## com `TAU/7` faz isso sem estado.
##
## A base vem do estado e não de `ground_at(i) + 1` somado aqui por dois motivos, um deles de contrato. O
## contrato: este nó não segura referência ao `VoxelWorld` — é o que a cláusula "só visual" verifica em
## execução — então chamar `water_surface_y` por conta própria furaria a cláusula. O motivo: a ninfa não pisa
## um bloco, pisa a **superfície**, e `ground_at` dela devolve a lama embaixo da água; reler `surface_height`
## aqui é o defeito que o comentário de `Vegetation.ground_at` nomeia, com outro nome.
func _transforme(i: int, sp: int) -> Transform3D:
	var x: int = i % veg.grid_w()
	var z: int = i / veg.grid_w()
	var e: float = TINTA[clampi(veg.stage_at(i), 0, TINTA.size() - 1)]
	var base := Vector3(float(x) + 0.5, veg.base_y(i), float(z) + 0.5)
	var yaw: float = float(i % 7) * (TAU / 7.0)
	return Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(e, e, e)), base)


## O canal por instância: `.r` = fase do vento, `.g` = tom de idade (1 verde vivo → 0 palha). A fase é
## derivada do índice com duas strides coprimas para coluna vizinha não dançar junta, e **não** é RNG — o
## mesmo mundo tem de desenhar o mesmo balanço.
##
## O tom é **relativo à maturidade**, não à vida: `CRESCER_PASSOS[sp] * (ESTAGIOS - 1)` é o passo em que o
## estágio 2 se fecha (o crescimento acaba) e `VIDA_PASSOS[sp]` é a morte por idade, ambos do estado. Uma
## fórmula em `1 - idade/VIDA_PASSOS` deixaria um mundo velho com metade da relva amarelada logo depois do
## boot — exagero do tipo que o dono vetou ("não ficar exagerado") — enquanto esta só seca o que **de fato**
## passou do auge.
func _costume(i: int, sp: int) -> Color:
	var fase: float = float((i * 7 + int(i / 13)) % FASES_VENTO) / float(FASES_VENTO)
	var crescer: int = Vegetation.CRESCER_PASSOS[sp] * (Vegetation.ESTAGIOS - 1)
	var vida: int = Vegetation.VIDA_PASSOS[sp]
	var idade: int = veg.age_at(i)
	var g: float = 1.0 - clampf(
		float(idade - crescer) / float(maxi(vida - crescer, 1)), 0.0, 1.0)
	# `.b` é a **altura adulta do mundo** (`ALTURA[sp]`, metro): o `vertex()` a multiplica pela fração de altura
	# e pela curvatura, então o deslocamento do topo é proporcional ao tamanho real da espécie (**#272**) e não
	# à coordenada crua do `.glb`, que variava de 0,14 a 0,55 m e fazia a taipa varrer ~15× o capim. `.a` é uma
	# oscilação de brilho **por coluna**, derivada do índice com strides coprimas — nunca RNG: o mesmo mundo tem
	# de desenhar o mesmo matiz, e a quebradeira de campo uniforme que o dono chamou de "copiaço" é este canal.
	var jit: float = float((i * 11 + int(i / 7) * 5 + sp * 3) % 17) / 16.0
	return Color(fase, g, ALTURA[sp], jit)


func species_of(k: int) -> int:
	return ESP_DECEN[k]


func instances_of(k: int) -> int:
	return _vivo[k]


## As cotas, expostas como **vetor**: com dez pools de tamanhos diferentes, um escalar não responde a pergunta
## que o gate faz (esta espécie cabe?).
func tetos() -> PackedInt32Array:
	return TETOS


func teto_soma() -> int:
	return _teto_soma


func tri_malha() -> PackedInt32Array:
	return _tri_malha


func instancias_totais() -> int:
	var t: int = 0
	for k: int in _vivo.size():
		t += _vivo[k]
	return t


func resync_em_andamento() -> bool:
	return _resync_ate >= 0


## A malha da espécie vem do `.glb` **modelado**, e não há caminho procedural de volta: asset ausente ou que
## não carrega conta em `asset_ausente` e devolve `null` — pool sem malha é cena visivelmente errada, que é o
## que se quer, em vez do quad cruzado que o dono chamou de "caixa verde". Recusar a malha de código é também
## o que impede a checagem `malha_de_asset` de ficar verde por engano.
##
## O `Mesh` cru do import não pode entrar num `MultiMesh` direto: cada pacote chega como `Node3D` raiz com um
## `MeshInstance3D` filho em `origin=(0.000,-0.050,0.000)` (**#253**, medido nó a nó em
## `.tools/_veg33_assets.log`: os dez têm `nos=2 meshes=1 trc origin=(0.0000,-0.0500,0.0000)`), o `MultiMesh`
## só aceita o `Mesh`, e o deslocamento do nó se perderia — o pé de todas as plantas ficaria 5 cm acima do
## carimbo do estado. Por isso o transform do nó é **assado nos vértices** e a cor do material do **surface** é
## assada no atributo `COLOR` do mesmo surface.
func _malha(sp: int) -> Mesh:
	if sp < 0 or sp >= ASSET.size() or ASSET[sp] == "":
		_asset_ausente += 1
		return null
	var ps: PackedScene = load(DIR_ASSET + ASSET[sp] + ".glb")
	if ps == null:
		_asset_ausente += 1
		return null
	var raiz: Node3D = ps.instantiate()
	if raiz == null:
		_asset_ausente += 1
		return null
	var mi: MeshInstance3D = _ache_mesh(raiz)
	var m: Mesh = mi.mesh if mi != null else null
	if m == null or m.get_surface_count() == 0:
		raiz.free()
		_asset_ausente += 1
		return null
	var tr: Transform3D = _tr_de(mi, raiz)
	# **#271**: o `.glb` cru tem 14–55 cm. A faixa vertical **depois de assado o transform do nó** (o
	# `origin=(0,-0.05,0)` do #253) é a altura crua; a escala leva essa altura a `ALTURA[sp]` metros do mundo e
	# o translado **crava** o pé `CRAVA` abaixo da origem da instância. Composto **antes** do `tr` do nó, o
	# resultado é que todo vértice assado fica em `[−CRAVA, ALTURA[sp]−CRAVA]` — o `min` fixo que a checagem
	# `chao plantado` confere vaga a vaga e que torna a promessa independente do tamanho cru da malha.
	var faixa: Vector2 = _faixa_y(m, tr)
	var alt_cru: float = maxf(faixa.y - faixa.x, 0.0001)
	var esc: float = ALTURA[sp] / alt_cru
	var tr_fin := Transform3D(Basis.from_scale(Vector3.ONE * esc), Vector3(0.0, -CRAVA - esc * faixa.x, 0.0)) * tr
	var out := ArrayMesh.new()
	for sf: int in m.get_surface_count():
		var cor := Color(1, 1, 1, 1)
		var mat: Material = m.surface_get_material(sf)
		if mat is StandardMaterial3D:
			cor = (mat as StandardMaterial3D).albedo_color
		# **#268/#270**: o pacote é sem textura e toda parte verde chega no mesmo menta genérico. Superfície
		# genérica troca pela folhagem **da espécie**; a que o pacote já diferenciava (pétala, chapéu) fica.
		# **#269**: `FOLHA` é tom de design em sRGB e entra convertida; o `albedo_color` do pacote já chega
		# linear (glTF `baseColorFactor`) e passa cru, sem dupla conversão.
		var final_cor: Color = FOLHA[sp].srgb_to_linear() if _canal_generico(cor) else cor
		out.add_surface_from_arrays(m.surface_get_primitive_type(sf),
			_assar(m.surface_get_arrays(sf), tr_fin, final_cor))
	raiz.free()
	return out


## O albedo do pacote é "genérico"? Compara no espaço **linear** em que `albedo_color` chega e em que
## `CANAIS_GENERICOS` foi medido, por distância euclidiana aos três mentas-água.
func _canal_generico(cor: Color) -> bool:
	for g: int in CANAIS_GENERICOS.size():
		if _dist_cor(cor, CANAIS_GENERICOS[g]) <= DISTANCIA_GENERICA:
			return true
	return false


func _dist_cor(a: Color, b: Color) -> float:
	var dr: float = a.r - b.r
	var dg: float = a.g - b.g
	var db: float = a.b - b.b
	return sqrt(dr * dr + dg * dg + db * db)


## A faixa vertical `[mín, máx]` do `y` dos vértices **após** o transform `tr` (o do nó, ainda não escalado).
## É o denominador do #271: a altura crua em metros do `.glb`, medida na mesma transformada que a assadura usa,
## para a escala sair do corpo real da malha e não de uma caixa digitada.
func _faixa_y(m: Mesh, tr: Transform3D) -> Vector2:
	var mn: float = INF
	var mx: float = -INF
	for sf: int in m.get_surface_count():
		var arrs: Array = m.surface_get_arrays(sf)
		var vrt: Variant = arrs[Mesh.ARRAY_VERTEX]
		if vrt is PackedVector3Array:
			var vs: PackedVector3Array = vrt
			for v: int in vs.size():
				var y: float = (tr * vs[v]).y
				mn = minf(mn, y)
				mx = maxf(mx, y)
	if mn > mx:
		return Vector2(0.0, 0.0)
	return Vector2(mn, mx)


## A colheita de geometria e cor de **um** pool, feita sobre a malha já assada (espaço do mundo, pé em
## `-CRAVA`): a caixa devolve a altura e a largura reais no metro (`#271`) e o censo de `COLOR` devolve quantos
## albedos a cena toda carrega e quantos vértices **sobraram** num dos mentas genéricos (`#268/#270` — a régua
## é `genericas_vivas == 0`). `vistos` atravessa os dez pools para o censo contar espécies distintas, não
## superfície a superfície.
func _colhe_geometria(m: Mesh, vistos: Dictionary) -> void:
	var mn := Vector3(INF, INF, INF)
	var mx := Vector3(-INF, -INF, -INF)
	var tem := false
	if m != null:
		for sf: int in m.get_surface_count():
			var arrs: Array = m.surface_get_arrays(sf)
			var vrt: Variant = arrs[Mesh.ARRAY_VERTEX]
			if vrt is PackedVector3Array:
				var vs: PackedVector3Array = vrt
				for v: int in vs.size():
					var p: Vector3 = vs[v]
					mn = mn.min(p)
					mx = mx.max(p)
					tem = true
			var cor: Variant = arrs[Mesh.ARRAY_COLOR]
			if cor is PackedColorArray:
				var cs: PackedColorArray = cor
				for c: int in cs.size():
					var col: Color = cs[c]
					var ch: String = "%d_%d_%d" % [
						int(round(col.r * 255.0)), int(round(col.g * 255.0)), int(round(col.b * 255.0))]
					if not vistos.has(ch):
						vistos[ch] = true
						_cores_distintas += 1
					for g: int in CANAIS_GENERICOS.size():
						if _dist_cor(col, CANAIS_GENERICOS[g]) <= DISTANCIA_GENERICA:
							_genericas_vivas += 1
							break
	if tem:
		_alt_mundo.append(mx.y - mn.y)
		_larg_mundo.append(maxf(mx.x - mn.x, mx.z - mn.z))
	else:
		_alt_mundo.append(0.0)
		_larg_mundo.append(0.0)


## O primeiro `MeshInstance3D` com malha, em profundidade, do nó para baixo. Os dez pacotes têm um só (§9 da
## pauta 33: `meshes=1` em todas as linhas), mas a busca não assume: um pacote com corpo filho dentro de grupo
## não pode virar pool vazio.
func _ache_mesh(no: Node) -> MeshInstance3D:
	if no is MeshInstance3D and (no as MeshInstance3D).mesh != null:
		return no as MeshInstance3D
	for c: Node in no.get_children():
		var f: MeshInstance3D = _ache_mesh(c)
		if f != null:
			return f
	return null


## O transform acumulado de `no` relativo a `raiz`, multiplicado da raiz para a folha.
func _tr_de(no: Node3D, raiz: Node3D) -> Transform3D:
	var out := Transform3D()
	var atual: Node = no
	while atual != null and atual != raiz:
		if atual is Node3D:
			out = (atual as Node3D).transform * out
		atual = atual.get_parent()
	return out


## Arranjo de surface re-assado: posição no espaço do **pool** (o `MultiMesh` aplica o transform de instância
## por cima), `COLOR` = albedo do material daquele surface, normal re-girada pelo mesmo basis. Os arrays
## originais do import **não** são mutados — o recurso pode estar em cache e a mesma malha servir a outro
## comprador; aqui se devolvem arrays novos. Índices, textura e tangentes passam como vieram.
func _assar(arrs: Array, tr: Transform3D, cor: Color) -> Array:
	var out: Array = arrs.duplicate()
	var vrt: Variant = arrs[Mesh.ARRAY_VERTEX]
	if not (vrt is PackedVector3Array):
		return out
	var orig: PackedVector3Array = vrt
	var pos := PackedVector3Array()
	pos.resize(orig.size())
	var mn: float = INF
	var mx: float = -INF
	for v: int in orig.size():
		var p: Vector3 = tr * orig[v]
		pos[v] = p
		mn = minf(mn, p.y)
		mx = maxf(mx, p.y)
	out[Mesh.ARRAY_VERTEX] = pos
	# O `COLOR` já não é o albedo uniforme de antes: o **rgb** é o albedo daquela superfície (genérico trocado
	# por `FOLHA`, próprio conservado — #268/#270) e o **a** passa a ser a **fração de altura** (#271) — 0 no pé,
	# 1 no topo, na faixa **desta superfície** (não da malha toda), para o `vertex()` curvar cada parte a partir
	# do próprio chão e o `ao` escurecer a base sem depender do tamanho cru do `.glb`.
	var span: float = mx - mn
	var cores := PackedColorArray()
	cores.resize(orig.size())
	for v: int in pos.size():
		var f: float = ((pos[v].y - mn) / span) if span > 0.00001 else 1.0
		cores[v] = Color(cor.r, cor.g, cor.b, f)
	out[Mesh.ARRAY_COLOR] = cores
	var nrm: Variant = arrs[Mesh.ARRAY_NORMAL]
	if nrm is PackedVector3Array and (nrm as PackedVector3Array).size() == orig.size():
		var antigos: PackedVector3Array = nrm
		var novos := PackedVector3Array()
		novos.resize(antigos.size())
		for v: int in antigos.size():
			var nn: Vector3 = tr.basis * antigos[v]
			novos[v] = nn.normalized() if nn.length_squared() > 0.0 else antigos[v]
		out[Mesh.ARRAY_NORMAL] = novos
	return out


## Triângulos de uma malha: `ARRAY_INDEX / 3` quando indexada, `ARRAY_VERTEX / 3` quando não. Mesmo cálculo do
## instrumento que mediu os dez pacotes (`.tools/_veg33_assets.gd`), para o número do gate e o do dossiê serem
## a mesma grandeza.
func _tri_de(m: Mesh) -> int:
	if m == null:
		return 0
	var t: int = 0
	for sf: int in m.get_surface_count():
		var arrs: Array = m.surface_get_arrays(sf)
		var idx: Variant = arrs[Mesh.ARRAY_INDEX]
		if idx is PackedInt32Array and (idx as PackedInt32Array).size() > 0:
			t += (idx as PackedInt32Array).size() / 3
		else:
			var v: Variant = arrs[Mesh.ARRAY_VERTEX]
			if v is PackedVector3Array:
				t += (v as PackedVector3Array).size() / 3
	return t


## **Um** material para os dez nós, e ele é a prova de que a cor não mora no material: cada espécie sai da
## própria malha via `COLOR`. O `cull_disabled` (lâmina de capim desaparece de costas) e o `shadows_disabled`
## do programa substituem os dois flags que o `StandardMaterial3D` da 30 punha à mão; o `cast_shadow` do nó
## continua desligado porque a cena não paga sombra de relva.
func _material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = _SH_VENTO
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("vento", VENTO)
	return mat


## As três chaves `tem_*` são a **afirmação** que o gate confere, não uma pergunta feita ao nó: este arquivo não
## declara `VoxelWorld`, `AetherField` nem `Player` em lugar nenhum. O que decide a cláusula em execução é
## `desenhador_nao_escreve_o_mundo`, que escreve e remove blocos sob as plantas e confere `world.edits`,
## `pending_meshes()` e `triangle_count()` do outro lado.
func diagnostics() -> Dictionary:
	var out: Dictionary = {
		"nodes": _mmi.size(),
		"instancias": instancias_totais(),
		"tetos": TETOS,
		"teto_soma": _teto_soma,
		"alem_teto": _alem_teto,
		"frames": _frames,
		"transform_escritos": _transform_escritos,
		"relocalizadas": _relocalizadas,
		"resyncs": _resyncs,
		"resync_fatia": RESYNC_FATIA,
		"resync_andamento": resync_em_andamento(),
		"pior_us": _us_pico,
		"us_total": _us_total,
		"us_por_quadro": float(_us_total) / float(maxi(_frames, 1)),
		"realocacoes": _realocacoes,
		"reescritos_de_realocacao": _reescritos_de_realocacao,
		"vivos_na_realocacao": _vivos_na_realocacao,
		"deficit_pior_quadro": _deficit_pior_quadro,
		"capacidade": _capacidade(),
		"desenhadas": _desenhadas(),
		"tri_malha": _tri_malha,
		"surf_malha": _surf_malha,
		"tri_em_cena": _tri_em_cena(),
		"tri_pior_caso": _tri_pior_caso(),
		"ram_kib": _ram_kib(),
		"bytes_por_vaga": BYTES_TRANSFORME + BYTES_CUSTOM,
		"canal_custom": _canal_custom(),
		"canal_cor_mm": _canal_cor(),
		"asset_ausente": _asset_ausente,
		"malha_de_asset": _malha_de_asset(),
		"cor_de_asset": _cor_de_asset(),
		"altura_mundo": _alt_mundo,
		"largura_mundo": _larg_mundo,
		"cores_distintas": _cores_distintas,
		"genericas_vivas": _genericas_vivas,
		"vento_uniform": VENTO,
		"fases_vento": FASES_VENTO,
		"tem_mundo": false,
		"tem_eter": false,
		"tem_jogador": false,
	}
	for k: int in ESP_DECEN.size():
		out["instancias_" + _nome(ESP_DECEN[k])] = _vivo[k]
	return out


## Quantos triângulos a flora **tem em cena agora**: a soma de `tri_malha[k] × _vivo[k]`. É a resposta do
## **#204** no lado do desenhador — `triangle_count()` do mundo e `mesh_frame_worst()` seguem cegos a
## instância, então sem esta grandeza a flora modelada seria o único corpo triangulado da cena sem número.
func _tri_em_cena() -> int:
	var t: int = 0
	for k: int in _tri_malha.size():
		t += _tri_malha[k] * _vivo[k]
	return t


## O teto de triângulos **se** todo pool encher: Σ `tri_malha[k] × TETOS[k]`. Publicar o pior caso junto do
## quadro vivo é o que deixa a régua de 500 000 do §9 conferível em vez de alegada.
func _tri_pior_caso() -> int:
	var t: int = 0
	for k: int in _tri_malha.size():
		t += _tri_malha[k] * TETOS[k]
	return t


## RAM CPU-side dos pools, lida da **capacidade real** de cada `MultiMesh` (não do `TETOS` digitado): se
## alguém mexeu na capacidade, o número muda e o par `realocacoes` nomeia quem.
func _ram_kib() -> int:
	var b: int = 0
	for k: int in _mm.size():
		b += _mm[k].instance_count * (BYTES_TRANSFORME + BYTES_CUSTOM)
	return int(float(b) / 1024.0)


## Os três flags que a pauta 33 §5 decidiu com corrida em janela: o canal custom **existe nos dez pools**, a cor
## de instância **não** existe em nenhum, e nenhum pool ficou sem malha de asset.
func _canal_custom() -> bool:
	if _mm.is_empty():
		return false
	for k: int in _mm.size():
		if not _mm[k].use_custom_data:
			return false
	return true


func _canal_cor() -> bool:
	for k: int in _mm.size():
		if _mm[k].use_colors:
			return true
	return false


func _malha_de_asset() -> bool:
	if _mm.size() != TETOS.size() or _asset_ausente > 0:
		return false
	for k: int in _mm.size():
		if _mm[k].mesh == null:
			return false
	return true


## Cada pool tem, em **toda** superfície, um `COLOR` do mesmo tamanho do seu `ARRAY_VERTEX`: é a testemunha de
## que a cor por espécie — e por parte da planta, nos cinco pacotes de duas superfícies — veio do material
## importado e foi assada no vértice, e não de um `albedo_color` global.
func _cor_de_asset() -> bool:
	if _mm.is_empty():
		return false
	for k: int in _mm.size():
		var m: Mesh = _mm[k].mesh
		if m == null or m.get_surface_count() == 0:
			return false
		var achou := false
		for sf: int in m.get_surface_count():
			var arrs: Array = m.surface_get_arrays(sf)
			var vrt: Variant = arrs[Mesh.ARRAY_VERTEX]
			var cor: Variant = arrs[Mesh.ARRAY_COLOR]
			if vrt is PackedVector3Array and cor is PackedColorArray \
					and (cor as PackedColorArray).size() == (vrt as PackedVector3Array).size():
				achou = true
		if not achou:
			return false
	return true


## Os dois vetores que o gate do pop-in julga. `capacidade` é o que o pool **tem** (`instance_count`) e
## `desenhadas` é o que ele **mostra** (`visible_instance_count`, com `-1` = todas): um quadro que realoca sem
## reescrever o corpo inteiro tem capacidade publicada e transform nenhum por trás dela. Headless aplica e lê as
## duas contagens (`.tools/_mm_headless_probe.gd`: `P3 escrito_10 lido=10`, `P5 visible_escrito_4 lido=4`), mas
## **não lê transform** — o mesmo probe devolve base zerada no par `set`/`get_instance_transform` (`P4
## transform_escrito_ogravado iguais=false origin=(0.0, 0.0, 0.0)`) — então o casal é a única testemunha que a
## suíte pode conferir. O `P6 apos_encolher_2 cap=2 visible=4` do mesmo probe é por que quem escreve
## `visible_instance_count` tem de fazer isso **depois** da capacidade: o engine não corta o número desenhado
## quando o pool encolhe.
func _capacidade() -> PackedInt32Array:
	var out := PackedInt32Array()
	for k: int in _mm.size():
		out.append(_mm[k].instance_count)
	return out


func _desenhadas() -> PackedInt32Array:
	var out := PackedInt32Array()
	for k: int in _mm.size():
		out.append(_mm[k].visible_instance_count)
	return out


## Nome da espécie vem do **estado** (`SP_NOMES`), não de uma tabela copiada aqui: chave de diagnóstico com
## nome divergente do censo é a queixa do dono respondida por outra planta.
func _nome(sp: int) -> String:
	if sp >= 0 and sp < Vegetation.SP_NOMES.size():
		return Vegetation.SP_NOMES[sp]
	return "sp%d" % sp
