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
const MAIN_PATH: String = "res://src/main.gd"
## A folha que a perna 33 escreveu para a origem dos `.glb`. O caminho é nomeado e não derivado de nada:
## é ele que a checagem 18 parseia, e um `-1` de documento ausente tem de ser vermelho, não indiferença.
const DOC_PATH: String = "res://docs/vegetation-provenance.md"
## Extensões de imagem que **não** podem morar em `assets/vegetation/`: o pacote entra como geometria pura
## (`texslot=0` em 11/11 medido em `docs/vegetation-provenance.md`), e a linha "nenhuma textura de terceiro
## existe" continua sendo asserção desta casa, não do catálogo do autor.
const EXT_TEX: Array[String] = ["png", "jpg", "jpeg", "tga", "webp", "ktx", "bmp"]
## O piso de triângulos que separa corpo modelado de cruzeta: a flora procedural da 30 desenhava
## `tri_malha=[6, 8, 4, 2]` por espécie (dossie 33 §9, linha `B sp=1 tri_malha=6` do `v33_base_boot.log`) e
## a **menor** das dez malhas `.glb` tem 16 (`plant_bushSmall`). Entre 8 e 16 não há caso conhecido, então a
## régua pega o quad cruzado pelo nome que o dono deu a ele: "caixa verde".
const TRI_MINIMO_ACIMA_DE_QUAD: int = 16
## O teto de triângulos do §9 da pauta 33: `Σ teto_por_especie × tri_da_malha` com os dez pools **cheios**.
## É orçamento digitado de propósito — a checagem 28 confere contra ele o número que o desenhador deriva do
## nó, e a divergência dos dois é o que avisa que alguém encheu um pool sem mexer na folha.
const TETO_TRI_PIOR_CASO: int = 500_000

## O contrato de nomes que este gate exige. A página grava a mesma lista no §7: quem implementar com
## outro nome recebe o vermelho **por nome**, não um `call` que aborta o passo.
const VEG_METHODS: Array[String] = [
	"setup", "clear", "plantar_boot", "step", "in_bounds", "colher", "grid_w", "grid_h",
	"species_at", "stage_at", "vigor_at", "age_at", "ground_at", "base_y", "umidade_at", "sonda",
	"live_total", "dirty_count", "dirty_at", "dirty_clear", "resync_needed", "resync_done",
	"census", "stats", "recusas", "recusa_lider",
	"planta_no_pe", "material_da_colheita", "quantia_da_colheita"]
const FX_METHODS: Array[String] = [
	"setup", "frame", "diagnostics", "species_of", "instances_of", "tetos", "teto_soma",
	"instancias_totais", "resync_em_andamento"]
## As dez consts que o §7 da 34 exige lidas **por nome**: a régua do gate é feita delas, e
## re-digitá-las aqui é o que faria o verde sobreviver a uma mudança de teto. `JANELA_SOMBRA` entrou com a
## 33 porque é dela que o teto de leituras por coluna agora depende (ver `VIZINHOS`); `NENUFAR_CORPO_PCT`
## e `REBROTE_PASSOS` entram com a 34 — a banda por corpo da ninfa (§3.1) e o prazo do rebrote (§3.3) são
## as duas regras novas cujo número o gate não pode re-digitar.
const VEG_CONSTS: Array[String] = [
	"AMOSTRAS_POR_PASSO", "MUDANCAS_POR_PASSO", "DISTURBIOS_MAX", "SUJO_MAX",
	"BOOT_VARRIDURAS", "BOOT_PLANTAS", "REC_COUNT", "JANELA_SOMBRA",
	"NENUFAR_CORPO_PCT", "REBROTE_PASSOS"]
## As chaves do `stats()` que o gate lê. `mortas_pastos` e `colhidas` só existem depois da porta do
## pastagem; `amostras_vazias` é a que fecha a conta do item 5. As seis espécies novas entram com o nome
## da tabela: é o que torna a checagem 10 capaz de apontar **qual** delas saiu zero. As sete da 34 são os
## contadores das duas regras novas — corpo da ninfa (`corpos`, `colunas_rasas`, `corpo_leituras`) e
## memória de rebrote (`regen_*`, `rebrotes*`) — lidos por nome pela mesma razão: `.get(key, -1)` sobre
## chave ausente é a testemunha-constante do **#44**, a régua que passa porque a leitura nunca aconteceu.
const VEG_STATS: Array[String] = [
	"vivas", "passos", "nascidas", "crescidas", "espalhadas", "mortas_idade", "mortas_seca",
	"mortas_disturbio", "mortas_pastos", "colhidas", "amostradas", "amostras_vazias", "leituras",
	"podadas", "transbordos", "capim", "samambaia", "junco", "musso",
	"flor_vermelha", "flor_amarela", "flor_roxa", "taipa", "cogumelo", "nenufar",
	"corpos", "colunas_rasas", "corpo_leituras", "regen_pendentes", "regen_guardadas",
	"rebrotes", "rebrotes_estagio0"]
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
	&"_test_assets_estao_no_git",
	&"_test_proveniencia_bate_por_arquivo",
	&"_test_malha_vem_de_glb_e_nao_de_quad",
	&"_test_chao_plantado",
	&"_test_instancias_tem_teto_por_especie",
	&"_test_canal_custom_paga_ram",
	&"_test_tom_vem_de_canal_unico",
	&"_test_idade_sobrevive_ao_load",
	&"_test_nasce_com_tamanho_da_idade",
	&"_test_riparia_exige_portador",
	&"_test_sombra_do_vizinho_tem_numero",
	&"_test_tri_de_flora_tem_testemunha",
	&"_test_cor_folha_troca_generica",
	&"_test_altura_no_mundo",
	&"_test_vento_proporcional",
	&"_test_nenufar_tem_corpo",
	&"_test_mancha_tem_forma",
	&"_test_mancha_mistura",
	&"_test_rebrote_nao_volta_pequeno",
	&"_test_quantia_sai_da_tabela",
	&"_test_planta_quebra_e_droppa",
	&"_test_planta_alta_colide",
	&"_test_planta_da_agua_nao_freia",
	&"_test_drops_nao_movem_a_malha_nem_o_mundo",
]
# 5 abertura + 40 checagens do gate + 3 fechamento. Toda checagem nova move este número.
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
#
# ————— as doze da pauta 33 (§10), cada uma com o número que a decide e com a mutação que a prova capaz
#
# A décima sétima (`assets estao no git`) e a décima oitava (`proveniencia bate por arquivo`) entram juntas
# porque são as duas metades do pedido do dono — "o mato essas copisas nao ta legal" só se resolve com
# modelo de verdade, e modelo de verdade só existe se **viajar** no repositório. A 17 julga o gaveteiro
# contra o git: arquivo sem sidecar `.import` ao lado é carga no disco que nunca chega ao jogo, e arquivo no
# disco sem linha no git nunca chega ao clone limpo de ninguém. A 18 julga o arquivo contra a folha de
# origem, byte a byte — é o contrato do som (`docs/audio-provenance.md`) copiado para a flora, e o motivo vale
# igual aqui: retopologizar o CC0 alheio mataria a conferência de proveniência. As duas na árvore antes da
# instalação: `glb=0` e `doc=NAO` (o braço que o §10 previa como "roda na árvore antes da instalação: 0/11").
#
# A décima nona (`malha vem de glb e nao de quad`) é o que impede o quad cruzado de voltar por dentro do
# código novo: compara a malha que o **nó** publica (`tri_malha`, `surf_malha`) com a que o runner carrega do
# `.glb` e conta sozinho. Com o procedural da 30 no lugar os dois lados divergem em contagem e em superfície
# — `tri_malha=[6, 8, 4, 2]` contra `[36, 76, 32, 16, ...]` — e o piso de 16 triângulos pega a lâmina que o
# dono chamou de "caixa verde".
#
# A vigésima (`chao plantado`) é o **#253** pago em vértice: o glTF chega como `Node3D` com um filho em
# `origin=(0,-0,05,0)` e o `MultiMesh` só aceita o `Mesh`, então o transform do nó tem de ser assado nos
# vértices. Duas pontas: o `Δ` entre o mínimo assado e o cru bate com o `origin.y` do nó, e o pé de **cada
# coluna viva** fica estritamente abaixo da face de topo do bloco — ou do plano da água, para a ninfa. Sem o
# assado a folha não some: anda 5 cm para o ar, e só a segunda ponta vê isso.
#
# A vigésima primeira (`instancias tem teto por especie`) refaz a régua do teto para o gaveteiro de dez. A
# checagem 9 confere a conta fechada (`instancias == Σ pools ≤ Σ tetos`, `alem_teto=0`) e não pode ver um teto
# herdado: a 30 tinha `TETO_POR_ESPECIE = 4096` para quatro pools, e dez pools com o mesmo número dariam
# 40 960 vagas e 2 560 KiB com o censo verde. As cláusulas são `com_4096=0`, `const_velha=ausente` e
# `soma < colunas`.
#
# A vigésima segunda (`canal custom paga RAM`) e a vigésima terceira (`tom vem de canal unico`) são as duas
# faces do §5: vento e tom custam 16 B por vaga **e** só podem morar em um canal. A 22 deriva o KiB do
# `instance_count` real do nó contra o par `BYTES_TRANSFORME`/`BYTES_CUSTOM` lido da const — é a régua que
# pega o **#248** (a folha da 30 publicava 786 KiB para o que são 768) e nomeia o preço do canal (359 com
# custom contra 269 sem, nas 5 744 vagas da tabela re-derivada desta revisão). A 23 lê
# `use_colors`/`use_custom_data` vaga a vaga **no `MultiMesh`**, pelo runner,
# e confere o material único: o braço D foi corrido e recusado com `frac_mudou=0,0000`, então os dois canais
# ligados juntos é o defeito que ela impede (**#252**).
#
# A vigésima quarta (`idade sobrevive ao load`) fecha a metade do **#250** que ainda não tinha testemunha: a
# checagem 14 julga o carimbo do boot, e o caminho do load — `vegetation.clear()` seguido de
# `vegetation.plantar_boot(int(d.get("tick", 0)))` — não era julgado. A forma é um **par** por motivo
# medido: `_idade_do_boot` limita pelo tick e nunca o levanta, então correr o load com `plantar_boot(0)` deu
# `36 checagens 0 falhas` na primeira passada do mutante — o `idade=[150..6995]` é o mesmo com ou sem o
# disco. Com `TICK_VELHO` de um lado e `TICK_CARIMBO` do outro, `idade_max` difere e o mutante morde. O braço
# com save de verdade continua débito **#247**.
#
# A vigésima quinta (`nasce com tamanho da idade`) é o "ele ja nascer com x tamnho" virado aritmética:
# `stage_at(i)` bate com `_estagio_da_idade(sp, age_at(i))` coluna a coluna, a tabela de escala do desenhador
# tem `ESTAGIOS` entradas crescentes terminando em 1,0, e o campo tem de conter plantas **adultas** — um
# mundo só de brotos satisfaz as duas primeiras sem o "x tamanho" existir.
#
# A vigésima sexta (`riparia exige portador`) e a vigésima sétima (`sombra do vizinho tem numero`) são as
# duas regras novas do estado julgadas pelo **portador**, não pela regra. A 26 pergunta ao mundo
# (`gen.river_band`, `water_cells_at`, `water_surface_y`) por cada coluna onde taipa, junco e ninfa nasceram,
# e publica a grade inteira: `banda=1540 lamina1=1471 (dentro=1325 fora=146)` — os 146 são a lagoa que o dono
# pediu e que este mundo já tem como mar raso, sem `GEN_VERSION` novo. A 27 é o **#251** com as três leituras
# separadas: `copa_propria=929`, `vizinho_pelo_instrumento_do_dossie=613` e
# `vizinho_pelo_estado_em_solo_de_capim=281` — o último é o que a cláusula `COPA_OK == 3` consulta, e a
# igualdade entre qualquer par deles é o defeito que a checagem pega.
#
# A vigésima oitava (`tri de flora tem testemunha`) é o **#204** pago para instância: `triangle_count()` do
# mundo percorre `chunks` e nada mais, então a flora modelada era o único corpo triangulado da cena sem
# número. A checagem confere a soma que o desenhador publica contra a que o runner refaz a partir do `.glb`,
# espécie a espécie, e contra o teto do §9, e imprime o `mundo=` do lado cego ao lado do `flora=`.
#
# A vigésima nona (`cor da folha troca a generica`), a trigésima (`altura e no metro do mundo`) e a
# trigésima primeira (`vento e proporcional a altura`) são os três furos do desenhador que a queixa do dono
# ("essas copias nao ta legal", "mato se debatendo") nomeou e que as checagens 19–28 não julgam. A 29 lê o
# censo de cor que `_colhe_geometria` publica no `diagnostics()`: `genericas_vivas == 0` é o **#268/#270** —
# todo vértice num dos três mentas foi trocado pelo verde da espécie — e `cores_distintas >= pools` é o
# "copiaço" virado número: a cena não pode carregar um albedo só. A 30 é o **#271**: confere `altura_mundo[k]`
# (vão assado, lido do mesh já transformado) contra `ALTURA[sp]` **metro a metro** e exige que **ao menos uma**
# espécie chegue do `.glb` (14–55 cm) com vão diferente do design, senão o reescalamento seria no-op e a régua
# passaria sem o corte existir (**#44** do lado geométrico). A régua é `> 0`, não `== pools`, porque uma erva
# mínima do pacote já vem a 4 cm do seu design (**#249**, medido `cru_fora=9/10`). A 31 é o **#272**: o `.b` do
# `_costume` tem de ser `ALTURA[sp]` (não a coordenada crua) — `canal_b_bate == pools` —, a taipa tem de
# balançar ao menos 3× o capim, e o programa tem de tortar por `tom_inst.b * curv` (altura viva × fração), não
# por `VERTEX.y`.
#
# ————— as quatro da pauta 34 (§7), cada uma nomeando o número que a decide
#
# A trigésima segunda (`nenufar tem corpo e nao rede`) é o §3.1: a ninfa que cobria o mar como tapete
# contínuo passa a ser julgada **por corpo de água** — um corpo é a mancha 4-conexa de lâmina rasa que
# `_mapear_corpos()` numera no boot — e a banda de lotação (`NENUFAR_CORPO_PCT`, lida por nome) substitui
# o envelope global: `pior_pct <= banda` pega o corpo que encheu mesmo com o total dentro do teto, e
# `sem_corpo == 0` impede a folha plantada fora de corpo numbered (a "rede" que o dono viu). A banda dos
# solitários (`SOLITARIOS_PCT`) é a mesma moeda: corpos com uma folha só são o tapete fracassado, e a
# base media 49 % deles.
#
# A trigésima terceira (`mancha tem forma`) e a trigésima quarta (`mancha mistura`) são as duas faces do
# §3.2, julgadas pelo **histograma** que a sonda mediu e não por adjetivo. A 33 refaz o NN da pauta
# (distância Chebyshev até o vizinho da mesma espécie, baldes 1/2/3 + isolado) e exige `pior_pct < 90`:
# a base media 95,1 % das folhas a exatamente 2 células — o reticulado do `_cobertura`, que é o que o
# dono chamou de "repetindo muito" — e a mancha com densidade decrescente espalha o balde. A 34 refaz a
# mistura: `fm >= 0,35` de colunas com as quatro vizinhas de **duas ou mais** espécies (base 0,174) e
# `jr <= 0,34` de janelas-8 sem nenhuma outra (base 0,675) — os dois números do §1(5) da pauta, que a
# mancha tem de mover na direção certa ao mesmo tempo.
#
# A trigésima trigésima quinta (`rebrote nao volta pequeno`) fecha o §3.3 e a queixa do dono — "vc ve a
# planta crescendo na frente e depois quando volta ela ta pequena ou sumiu". O braço colhe
# `COLHEITAS_REBROTE` plantas adultas pela porta que **já existe** (`colher(x, z, quem)`, fonte lida por
# nome), envelhece o campo até `REBROTE_PASSOS + folga` e exige: ao menos uma colhida renascendo da
# **mesma** espécie em estágio ≥ 1 (a memória guardou o estágio, não o zero), `rebrotes_estagio0 == 0`
# — o piso `maxi(1, st)` é a promessa do estado, e a régua cobra que ele exista — e o prazo cumprido
# (`passos >= alvo`, com o alvo derivado do mesmo período de amostragem da checagem 11).
#
# A trigésima sexta (`quantia sai da tabela`) é a primeira metade do §3.4: a lavra de **cada** id
# quebrável devolve a quantia que `quantia_de` lê da tabela — e não mais o `1` cravado. Duas cláusulas
# com provas diferentes: a lavra real (o `_mine_target` do jogador da sessão, bloco posto um a um numa
# coluna própria) devolve `got` dentro da faixa do bloco **quebrado**, e o literal do chamador antigo
# (`inv.add(drop, 1)`) sai do corpo de `player.gd` — a prosa que menciona o literal não conta, que é a
# régua do `_cor_do_script`.
#
# A trigésima sétima (`planta quebra e droppa`) é a porta da colheita: a leitura `planta_no_pe` âncora a
# planta no chão que ela pisa (a mira para no `ground_at` dela), as três espécies altas da pauta
# (junco/musso/taipa) devolvem FIBRA com quantia `estagio + 1` (a idade precifica a colheita, §4.4), e a
# porta do jogador (`_colher_alvo`) mata a planta e paga o inventário — o pé sai do campo e a fibra
# entra na pilha, na mesma chamada.
# A trigésima oitava é a **ocupância macia** (§3.5): espécies altas têm corpo, consultado pelo
# `voxel_body` no eixo horizontal. A régua compara a tabela física (`ALTURA_FISICA`) com a tabela que o
# desenhador pinta (`ALTURA`/`TINTA`) nas espécies que **freiam**, dirige um `VoxelBody` real contra uma
# coluna alta **terrestre** (taipa; o junco saiu da lista pela palavra do dono — ver a 39) com vizinha
# livre e espera bloqueio sem aproximação, colhe a planta pela porta já gateada e espera o mesmo corpo
# atravessar. O lote de µs é a medição que a pauta cobra para não reabrir o braço.
# Emenda 2026-12-04: a cláusula que igualava `ALTURA_FISICA` à `ALTURA` do desenhador **em toda espécie**
# é a que a checagem 39 descreve — ela valia para o junco, que passou a não frear enquanto continua a ser
# pintado em 1,10 m. O espelhamento agora é cobrado nos corpos que existem, e a 39 cobra o contrário para
# os que não podem existir.
#
# A trigésima nona (`planta da agua nao freia`) é a palavra do dono de 2026-12-04: **"planta aquatica, nem
# deixe com colisao, isso serve mais pra terrestre"**. Três dentes, porque cada um pega um modo diferente
# de a régua mentir: a **tabela** (`ALTURA_FISICA` zera junco e nenufar e mantém a taipa), a **consulta**
# (toda ripária viva **pisando água** atravessa livre, pelo corpo real e pela caixa no metro da coluna) e o
# **controle** (a mesma caixa numa taipa **seca** freia, com o corpo bloqueando de verdade). Sem o controle
# a checagem verdeceria por cegueira de instrumento — `soft_ocupancia` solto ou tabela zerada em tudo — que
# é a pena do #44; sem a contagem de amostras `> 0`, verde seria ausência.
const EXPECTED_CHECKS: int = 48

const AIR: int = BlockDefs.Block.AIR

## O teto de leituras **dentro de `_ler_ambiente`**, derivado do corpo: `10 + k + p` numa coluna seca e
## `7 + k + p` numa molhada, com `k` o comprimento do pilar de folha/tronco descido, `p` o bolso de ar
## **dentro** da coroa (`≤ PILAR_AR`, lido por nome abaixo) e o `+1` que a 33 acrescentou às duas — a
## pergunta "o pé da planta está dentro de um bloco?", lida uma vez por coluna e não por espécie.
##
## `k = 8` é a árvore gerada mais alta (tronco de 4 a 6 mais a coroa) e `p = PILAR_AR = 6` é o teto da
## descida; as duas somam **24** no pior caso derivado. O que a corrida do instrumento mede é menos:
## `pico_leituras P0=17 P1=19` sobre as 16 384 colunas do mapa, com `descida_extra_hist` fechando em
## `15503 38 106 180 211 156 190` (`.tools/_veg33_piso.log`) — ou seja, nenhuma coluna deste mundo junta
## os dois picos, porque a coluna que desce oito voxéis de folha termina em bloco sólido e não tem bolso
## de ar para descer. A régua é o **pior por coluna derivado**, não a média nem o pico: a média selada da
## shape velha é **9,34** leituras por coluna (`boot_leituras=46512` / `varridas=4980`, linha 92 e 94 de
## `docs/evidence/vegetacao-habitat-30/readback.md`), e uma régua na média deixaria o pilar de oito voxéis
## passar sem ninguém ter olhado.
const AMBIENTE_LEITURAS_FIXAS: int = 10
const PILAR_FOLHA_MAX: int = 8
## As quatro vizinhas que `_VIZ4` percorre, e o multiplicador das **três perguntas de vizinho** que ficam
## fora do `_ler_ambiente`: o junco pergunta água (`_tem_agua_vizinha`), a taipa pergunta faixa do rio
## (`_vizinha_canal`) e o cogumelo pergunta copa na janela acima do próprio chão (`_sombra_vizinha`, com
## `JANELA_SOMBRA` voxéis por vizinho). Uma coluna seca de terra em temperate **fora** da faixa passa pelas
## três na mesma varredura de `_aptidao`, porque são três espécies testadas em sequência — então o teto por
## coluna é a **soma** dos três braços, e não o maior deles. Os três carimbam `_leituras` dentro do laço:
## um laço que consulta o mundo sem carimbar deixa a régua surda exatamente no braço que ela julga (**#44**
## na forma de contador).
const VIZINHOS: int = 4
## Quantas vezes uma única amostra pode chamar `_ler_ambiente`, lido do corpo de `_amostrar`. O máximo é
## o caminho do adulto que espalha: a vida da coluna lê a própria (1) e a mancha da 34 faz **nove**
## tentativas — um lançamento externo (1) + 4 cardinais do anel 1 + 4 diagonais a 2 do anel 2 (8) — cada
## uma lendo a vizinha **só depois** do teste de ocupação, então 1 + 9 = 10. Os outros caminhos custam
## menos: coluna vazia 1 (a leitura do rebrote morre com `_limpar_regen` antes de ler no caminho de
## espera), morte 2 (a própria + a do carimbo), avanço de estágio 1 — e as leituras extras das mortes
## entram no teto pelo termo `mudancas`, não por aqui. Reimplementar este número solto é o que faria a
## checagem 3 assentir com uma varredura nova entrando no passo.
const LEITURAS_POR_AMOSTRA: int = 10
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
## Passos do campo "manchado" — o palco das checagens 32, 33 e 34. Seiscentos passos × 96 amostras são
## 57 600 olhares ≈ 3,5 por coluna do mapa: o bastante para o espalhamento das manchas formar **forma
## reconhecível** (a régua dos baldes precisa de vizinhança, não de um passo) sem custar os 1 880 passos
## da checagem 11.
const PASSOS_MANCHA: int = 600
## A banda dos solitários da checagem 32, em **por cento de corpos com folha**: um corpo com uma ninfa só
## é o tapete fracassado que o dono viu, e a base media 49 % deles — mais que o dobro desta banda. É a
## mesma moeda do §3.1 da pauta 34 (`NENUFAR_CORPO_PCT`): lida da const do estado, nunca re-digitada.
const SOLITARIOS_PCT: int = 20
## Quantas plantas a checagem 35 colhe pela porta `colher` antes de envelhecer o campo. Vinte e quatro
## colhidas sobre ~2 500 vivas dão re-nascimento esperado em ~6 amostragens por coluna (P(nenhuma) ≈ 0),
## e o teto de colheitas é o que impede o braço de varrer a flora inteira só para a régua passar.
const COLHEITAS_REBROTE: int = 24
## Semente e braços do modelo nulo das checagens 33–34: as mesmas colunas ocupadas, as mesmas espécies
## com mesma contagem, os rótulos embaralhados **entre si**. O RNG do embaralhamento é do runner (semente
## própria, impressa pelo `nulo_medio`) e não o do mundo: ele não pode mover o determinismo da simulação.
## É a mesma semente da sonda base `_veg34_manchas.gd`, para os números das duas corridas se compararem.
const SEM_NULO_MANCHA: int = 20261203
## Cinco embaralhamentos bastam para o nulo ser estável numa grade 128×128 com ~2 300 rótulos — a base
## deu intervalo [554, 594] em torno de 572,2. Mais que isso é gasto, não régua.
const NULOS_MANCHA: int = 5
## A metade dada dos quatro pares **contados uma vez**: direita, e a linha de baixo inteira (baixo,
## baixo-esquerda, baixo-direita). Sem isso o `fm` sairia com numerador e denominador dobrados e a razão
## não mudaria, mas a linha impressa deixaria de ser "pares de vizinhos" — é a moeda do §3.2 da pauta.
const MANCHA_VIZ4: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]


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
## Os portadores por coluna (checagens 15, 26 e 27), colhidos numa varredura só de `sonda()`. O nome é
## separado do da função pelo mesmo motivo do de cima: `var` e `func` com as mesmas letras não compilam.
var _port_colhido: Dictionary = {}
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
	# distúrbio lê no máximo `MUDANCAS_POR_PASSO`, e cada coluna custa as fixas de `_ler_ambiente` **mais**
	# os dois pilares que ela desce (folha/tronco e o bolso de ar dentro da coroa, `PILAR_AR` lido por nome)
	# **mais** as três perguntas de vizinho (duas de `VIZINHOS` consultas e uma de `VIZINHOS × JANELA_SOMBRA`,
	# lida por nome exatamente para o teto encolher junto se a janela de sombra for cortada). Os dois
	# números de pilar se leem por nomes diferentes de propósito: cortar `PILAR_AR` aperta a régua no mesmo
	# movimento em que aperta o custo, e uma régua escrita à mão assentiria com o teto velho depois do corte.
	# A grandeza é por **passo**, e a comparação é com a média do passo: conferir o total de duzentos passos
	# contra o budget de um é o verde pelo motivo errado — a régua passaria com o teto 200× maior.
	var janela: int = _int_do(VEG_PATH, "JANELA_SOMBRA")
	var pilar_ar: int = _int_do(VEG_PATH, "PILAR_AR")
	var pior_amb: int = AMBIENTE_LEITURAS_FIXAS + PILAR_FOLHA_MAX + maxi(pilar_ar, 0)
	var pior_col: int = pior_amb + VIZINHOS * (2 + maxi(janela, 0))
	var teto_leituras: int = (amostras * LEITURAS_POR_AMOSTRA + mudancas) * pior_col
	var leituras: int = int(h["leituras"])
	var por_passo: float = float(leituras) / float(PASSOS_VIDA)
	return _check(r.has("varridas") and r.has("postas") and r.has("teto")
			and varridas > 0 and varridas <= _int_do(VEG_PATH, "BOOT_VARRIDURAS")
			and postas > 0 and postas <= cota and int(r.get("teto", -1)) == cota
			and pilar_ar > 0
			and leituras > 0 and por_passo <= float(teto_leituras) and por_passo < float(colunas),
			"boot planta por cota e nao varre",
			"varridas=%d postas=%d teto=%d cota_lida=%d | passos=%d leituras=%d por_passo=%.1f " % [
				varridas, postas, int(r.get("teto", -1)), cota, PASSOS_VIDA, leituras, por_passo]
			+ "teto_leituras=%d colunas=%d amostras_por_passo=%d pior_col=%d (ambiente=%d = %d+%d+%d" % [
				teto_leituras, colunas, amostras, pior_col, pior_amb, AMBIENTE_LEITURAS_FIXAS,
				PILAR_FOLHA_MAX, pilar_ar]
			+ " + %d x (2+%d))" % [VIZINHOS, janela])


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
	# por isso a confereência é por `is` e o tamanho contra os pools **antes** de indexar. O `has_method`
	# diante do `call` não é cerimônia: no braço da árvore antes da 33 (`9680fea`, com o `teto_por_especie()`
	# escalar da 30) o `call` num nome ausente imprimiu `SCRIPT ERROR: Invalid call` e **abortou o passo** —
	# o censo saiu 33/36 com 27 falhas em 2 testes concluídos, que é exatamente como uma checagem se perde
	# em silêncio (mandato 1).
	var tv: Variant = fx.call("tetos") if _has_method_in(fx, "tetos") else null
	var tetos: PackedInt32Array = tv if tv is PackedInt32Array else PackedInt32Array()
	var soma_lida: int = int(fx.call("teto_soma")) if _has_method_in(fx, "teto_soma") else -1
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
	var tv: Variant = fx.call("tetos") if _has_method_in(fx, "tetos") else null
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
## sonda. A varredura em si mora em `_portadores()` desde que as checagens 26 e 27 passaram a julgar o mesmo
## mapa — o número impresso é o da colheita, não o de uma leitura de cache.
func _test_ordem_da_aptidao_da_coluna() -> bool:
	var p: Dictionary = _portadores()
	if p.is_empty():
		return _check(false, "ordem da aptidao da coluna propria", _signature("mapa de portadores ausente"))
	var sp_count: int = int(p["sp_count"])
	var w: int = int(p["gw"])
	var hh: int = int(p["gh"])
	var passa: Array = p["passa"]
	var vence: Array = p["vence"]
	var comido: Array = p["comido"]
	var colunas: int = int(p["colunas"])
	var sem_campo: int = int(p["sem_vence"])
	var ms: float = float(p["ms"])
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


# ------------------------------------------------------------ §10 da pauta 33: as doze checagens novas

## 17 — os onze `.glb` têm de estar **no repositório**, não nesta máquina. A queixa do dono (2026-12-02:
## "o mato essas copisas nao ta legal") só se resolve com modelo importado, e um arquivo que mora fora do git
## não chega nem ao clone limpo onde a casa pine número, nem ao `Rodar.bat` de quem clonar depois. A régua
## tem **quatro** dentes e cada um recusa um defeito diferente:
##
## - `no_disco > 0` e `usados == no_disco` — não-vacuidade (**#44**) e gaveteiro fechado: um pool apontando
##   para nome ausente é planta invisível com censo dizendo o contrário (é o `asset_ausente` da checagem 9);
## - `sem_import == 0` — o sidecar `.import` é o que o engine produz no `--import`, e `.glb` sem sidecar é
##   carga no disco que **nunca** vira recurso: foi exatamente o **#45** com os PNGs da 23;
## - `nao_rastreados == 0` — `git ls-files` bate com o disco nos dois tipos de arquivo, então um `.glb`
##   esquecido fora do commit aparece aqui e não no próximo pouso;
## - `imagens == 0` — o pacote entra como geometria pura (`texslot=0` em 11/11, medido na folha de
##   proveniência), e "nenhuma textura de terceiro" deixa de ser afirmação de catálogo para ser contagem.
##
## O `gaveteiro_fora=1` impresso ao lado é o `ground_grass`: instalado, medido em 2 tri e **recusado** pelo
## §5 da pauta porque `ay=0,00` não tem curvatura para o vento morder. Ele fica no disco porque a contagem da
## folha de proveniência é 11 e rejeitar arquivo sem rejeitar a linha do gate seria uma das duas mentiras.
func _test_assets_estao_no_git() -> bool:
	var dir: String = String(_mapa(FX_PATH).get("DIR_ASSET", ""))
	if dir.is_empty():
		return _check(false, "assets estao no git", _signature("DIR_ASSET ausente em vegetation_fx.gd"))
	var nomes := _nomes_do_gaveteiro()
	if nomes.is_empty():
		return _check(false, "assets estao no git", _signature("ASSET ausente ou de tipo inesperado"))
	var usados: int = 0
	var ausentes: String = ""
	for nome: String in nomes:
		if nome.is_empty():
			continue
		usados += 1
		if not FileAccess.file_exists(dir + nome + ".glb"):
			ausentes += nome + " "
	var d: DirAccess = DirAccess.open(dir)
	var no_disco: int = 0
	var sem_import: int = 0
	var imagens: int = 0
	if d != null:
		d.list_dir_begin()
		var f: String = d.get_next()
		while f != "":
			if f.ends_with(".glb"):
				no_disco += 1
				if not FileAccess.file_exists(dir + f + ".import"):
					sem_import += 1
			elif EXT_TEX.has(f.get_extension().to_lower()):
				imagens += 1
			f = d.get_next()
		d.list_dir_end()
	var saida: Array[String] = []
	var rc: int = _git(PackedStringArray(["ls-files", dir.trim_prefix("res://")]), saida)
	var rast_glb: int = 0
	var rast_import: int = 0
	for l: String in _linhas(saida):
		if l.ends_with(".glb"):
			rast_glb += 1
		elif l.ends_with(".glb.import"):
			rast_import += 1
	return _check(no_disco > 0 and usados > 0 and ausentes.is_empty() and sem_import == 0 and imagens == 0
			and rc == 0 and rast_glb == no_disco and rast_import == no_disco,
			"assets estao no git",
			"glb=%d usados=%d/%d sem_import=%d nao_rastreados=%d/%d imagens=%d git_rc=%d pasta=%s \
gaveteiro_fora=%d ausentes=%s" % [no_disco, usados, no_disco, sem_import, no_disco - rast_glb, no_disco,
				imagens, rc, "sim" if d != null else "NAO", no_disco - usados,
				ausentes if not ausentes.is_empty() else "-"])


## 18 — a licença só vale se o arquivo for **o arquivo do autor**. A folha
## [`docs/vegetation-provenance.md`](../docs/vegetation-provenance.md) publica, por `.glb`, os bytes e o
## SHA-256 do membro dentro do zip da Kenney, e a regra do §3 dela é "cópia byte a byte, sem reexport" —
## mexer no mesh depois de instalado mudaria o hash e a promessa deixaria de ser conferível. A checagem lê a
## tabela da folha, re-hashia o disco com o mesmo instrumento (`FileAccess.get_sha256`) e exige as quatro
## colunas batendo linha a linha, mais o **agregado** que a própria folha publica (`bytes_soma=74916`): o
## agregado é o dente que impede um arquivo trocado passar porque "a maioria bate".
##
## O que ela **não** faz, e está dito na linha em vez de no comentário: o `no_zip=11/11` conta a coluna
## "vs. membro do zip" da folha, não o zip. O zip de fonte (`C:/tmp/veg/kenney_nature-kit.zip`) é gitignored
## e é o `_veg33_instala.py` quem o re-hashia — o instrumento da igualdade com o membro existe, é do dono da
## máquina, e a casa não publica número de corrida que não rodou no clone limpo.
func _test_proveniencia_bate_por_arquivo() -> bool:
	var dir: String = String(_mapa(FX_PATH).get("DIR_ASSET", ""))
	if dir.is_empty():
		return _check(false, "proveniencia bate por arquivo", _signature("DIR_ASSET ausente"))
	if not FileAccess.file_exists(DOC_PATH):
		return _check(false, "proveniencia bate por arquivo", _signature("doc=NAO em %s" % DOC_PATH))
	var txt: String = FileAccess.get_file_as_string(DOC_PATH)
	var linhas: int = 0
	var sha_ok: int = 0
	var bytes_ok: int = 0
	var import_ok: int = 0
	var membro_ok: int = 0
	var sha_fora: int = 0
	var bytes_soma: int = 0
	for l0: String in txt.split("\n", false):
		var l: String = l0.strip_edges()
		if not l.begins_with("| `") or not l.contains(".glb`"):
			continue
		var cel: PackedStringArray = l.trim_prefix("|").trim_suffix("|").split("|")
		if cel.size() < 6:
			continue
		var arquivo: String = cel[0].strip_edges().trim_prefix("`").trim_suffix("`")
		if not arquivo.ends_with(".glb"):
			continue
		linhas += 1
		var bytes_doc: int = int(cel[2].strip_edges())
		var sha_doc: String = cel[3].strip_edges().trim_prefix("`").trim_suffix("`")
		var caminho: String = dir + arquivo
		var sha_disco: String = FileAccess.get_sha256(caminho)
		if not _eh_hex(sha_disco) or not _eh_hex(sha_doc):
			sha_fora += 1
		if not sha_disco.is_empty() and sha_disco == sha_doc:
			sha_ok += 1
		var f: FileAccess = FileAccess.open(caminho, FileAccess.READ)
		var bytes_disco: int = f.get_length() if f != null else -1
		if f != null:
			f.close()
		if bytes_disco == bytes_doc and bytes_doc > 0:
			bytes_ok += 1
			bytes_soma += bytes_disco
		if cel[4].strip_edges() == "sim" and FileAccess.file_exists(caminho + ".import"):
			import_ok += 1
		if cel[5].strip_edges() == "IGUAL":
			membro_ok += 1
	var soma_declara: int = _int_na_folha(txt, "bytes_soma=")
	return _check(linhas > 0 and sha_fora == 0 and sha_ok == linhas and bytes_ok == linhas
			and import_ok == linhas and membro_ok == linhas and soma_declara == bytes_soma,
			"proveniencia bate por arquivo",
			"linhas=%d sha_iguais=%d/%d bytes_iguais=%d/%d import=%d/%d no_zip=%d/%d sha_fora_do_formato=%d \
bytes_soma=%d/%d" % [linhas, sha_ok, linhas, bytes_ok, linhas, import_ok, linhas, membro_ok, linhas,
				sha_fora, soma_declara, bytes_soma])


## 19 — a malha é a do pacote, e não uma cruzeta montada em código. O desenhador publica `tri_malha` e
## `surf_malha` colhidos do recurso carregado; esta checagem **refaz a contagem pelo caminho inverso** — o
## runner carrega o `.glb`, acha o `MeshInstance3D`, conta os triângulos do array cru — e exige as três
## igualdades (cru == assado == publicado) espécie a espécie, com o piso do §9 ao lado. É o **#204** na
## forma de origem: um número de malha que ninguém refaz por fora é o número que a folha escreve.
##
## Os dois dentes que nenhuma das igualdades dá:
## - `tri_min >= 16` pega o quad cruzado pelo tamanho, não pelo nome: as quatro malhas procedurais da 30
##   tinham `[6, 8, 4, 2]` triângulos (linha `B sp=1 tri_malha=6` do `v33_base_boot.log`) e a **menor** das
##   dez importadas tem 16 (`plant_bushSmall`, o musso que substituiu o `ground_grass` de 2 tri);
## - `usados == pools` fecha o gaveteiro: espécie com nome no `ASSET` sem pool, ou pool sem nome, é planta
##   invisível — o `asset_ausente=0` ao lado é a testemunha de que nenhum dos dois aconteceu nesta corrida.
func _test_malha_vem_de_glb_e_nao_de_quad() -> bool:
	if not _session_ok():
		return _check(false, "malha vem de glb e nao de quad", _signature("sessao ausente"))
	var fx: Variant = _main.vegetation_fx
	var falta19: String = _faltam_em(fx, ["_malha", "_ache_mesh", "_tri_de", "diagnostics"])
	if not falta19.is_empty():
		return _check(false, "malha vem de glb e nao de quad",
				_signature("desenhador sem: " + falta19))
	var dir: String = String(_mapa(FX_PATH).get("DIR_ASSET", ""))
	var nomes := _nomes_do_gaveteiro()
	var decen := _vetor_int_do(FX_PATH, "ESP_DECEN")
	var d: Dictionary = fx.call("diagnostics")
	var pub_tri := _vetor_de(d.get("tri_malha", null))
	var pub_surf := _vetor_de(d.get("surf_malha", null))
	var pools: int = decen.size()
	var iguais_tri: int = 0
	var iguais_surf: int = 0
	var iguais_pub: int = 0
	var sem_malha: int = 0
	var tri_min: int = -1
	var tri_max: int = -1
	var tri: String = ""
	var surf: String = ""
	for k: int in pools:
		var sp: int = int(decen[k])
		var nome: String = nomes[sp] if sp < nomes.size() else ""
		var cru: Dictionary = _asset_cru(fx, dir, nome)
		var ass: Mesh = fx.call("_malha", sp)
		if not bool(cru["ok"]) or ass == null:
			sem_malha += 1
			continue
		var mc: Mesh = cru["mesh"]
		var t_cru: int = int(fx.call("_tri_de", mc))
		var t_ass: int = int(fx.call("_tri_de", ass))
		var s_cru: int = mc.get_surface_count()
		var s_ass: int = ass.get_surface_count()
		if t_cru == t_ass:
			iguais_tri += 1
		if s_cru == s_ass:
			iguais_surf += 1
		if k < pub_tri.size() and k < pub_surf.size() and pub_tri[k] == t_ass and pub_surf[k] == s_ass:
			iguais_pub += 1
		tri_min = t_ass if tri_min < 0 else mini(tri_min, t_ass)
		tri_max = t_ass if tri_max < 0 else maxi(tri_max, t_ass)
		tri += "%d " % t_ass
		surf += "%d " % s_ass
	var usados: int = 0
	for nome: String in nomes:
		if not nome.is_empty():
			usados += 1
	return _check(pools > 0 and usados == pools and sem_malha == 0 and iguais_tri == pools
			and iguais_surf == pools and iguais_pub == pools
			and tri_min >= TRI_MINIMO_ACIMA_DE_QUAD and int(d.get("asset_ausente", -1)) == 0
			and bool(d.get("cor_de_asset", false)),
			"malha vem de glb e nao de quad",
			"pools=%d gaveteiro=%d sem_malha=%d cru==assin(tri)=%d/%d (surf)=%d/%d publicado=%d/%d \
tri_min=%d tri_max=%d tri_malha=[%s] surf_malha=[%s] cor_de_asset=%s" % [
				pools, usados, sem_malha, iguais_tri, pools, iguais_surf, pools, iguais_pub, pools,
				tri_min, tri_max, tri.strip_edges(), surf.strip_edges(), str(bool(d.get("cor_de_asset", false)))])


## 20 — o pé da planta **crava** no chão e a folha tem altura do mundo. Cada pacote chega como `Node3D` raiz
## com um `MeshInstance3D` filho em `origin=(0,-0,05,0)` (**#253**, medido nó a nó em `.tools/_veg33_assets.log`:
## os dez têm `nos=2 meshes=1 trc origin=(0.0000,-0.0500,0.0000)`), o `MultiMesh` só aceita o `Mesh`, e o
## deslocamento do nó se perderia se o `_assar()` não existisse — a folha não desapareceria, andaria 5 cm para o
## ar. Desde o **#271** a assadura também **reescala** a malha crua (14–55 cm, some ao lado de um voxel de 1 m)
## para `ALTURA[sp]` metros do mundo e **crava** o pé `CRAVA` abaixo da origem. Daí os **quatro** dentes:
##
## - `bate_assado == pools`: o mínimo assado é **exatamente `-CRAVA`** para toda espécie — não mais o cru
##   `+ origin.y`. O pé fixo é a asserção de que as duas transformadas foram assadas juntas (o offset do nó
##   **e** a escala ao metro do mundo); um `.glb` mais alto ou mais baixo que o vizinho devolve o mesmo pé, e
##   é isso que nenhuma folha flutuante pode fazer. O `delta` impresso é `m_ass - m_cru`, que com o cru `= 0`
##   (dente `cru_na_face`) sai `-CRAVA`;
## - `cru_na_face == pools`: o cru tem o pé **na** origem do nó (`min >= 0`), e é justamente por isso que a
##   perda do offset flutua; um asset que já viesse cravado tornaria a cláusula anterior indiferente, e a
##   checagem diria isso em vez de passar muda;
## - `assin_cravado == pools`: depois do assado o mínimo é estritamente negativo;
## - `em_cima == 0` na coluna viva: o pé **instaciado** (`base_y + escala×min`) fica abaixo da face de topo
##   do bloco para as nove de solo e abaixo do plano para a ninfa — lido no `world.water_surface_y` que só o
##   runner tem, porque o desenhador não segura referência ao mundo (**#250**, cláusula "só visual").
##
## A **altura** assada (o `max == ALTURA[sp]-CRAVA` que fecha o #271 por cima) não é dente daqui: é a checagem
## `altura no mundo`, lida de `diagnostics().altura_mundo` na mesma corrida. Aqui fica o **pé**, que é o que
## decide se a planta está plantada ou flutuando.
func _test_chao_plantado() -> bool:
	if not _session_ok():
		return _check(false, "chao plantado", _signature("sessao ausente"))
	var fx: Variant = _main.vegetation_fx
	var falta20: String = _faltam_em(fx, ["_malha", "_ache_mesh", "_tr_de"])
	if not falta20.is_empty():
		return _check(false, "chao plantado", _signature("desenhador sem: " + falta20))
	var h: Dictionary = _campo("vida")
	if h.is_empty():
		return _check(false, "chao plantado", _signature("campo de prova ausente"))
	var veg: Variant = h["veg"]
	var w: VoxelWorld = h["world"]
	var dir: String = String(_mapa(FX_PATH).get("DIR_ASSET", ""))
	var nomes := _nomes_do_gaveteiro()
	var decen := _vetor_int_do(FX_PATH, "ESP_DECEN")
	var tinta := _vetor_float_do(FX_PATH, "TINTA")
	var crava: float = float(_mapa(FX_PATH).get("CRAVA", 0.0))
	var pools: int = decen.size()
	if pools <= 0 or tinta.is_empty():
		return _check(false, "chao plantado", _signature("pools=%d tinta=%d" % [pools, tinta.size()]))
	var mins: Array = []
	var bate_assado: int = 0
	var cru_na_face: int = 0
	var assin_cravado: int = 0
	var delta_min: float = 0.0
	var delta_max: float = 0.0
	var delta_feito := false
	for k: int in pools:
		var sp: int = int(decen[k])
		var cru: Dictionary = _asset_cru(fx, dir, nomes[sp] if sp < nomes.size() else "")
		var ass: Mesh = fx.call("_malha", sp)
		var m_cru: float = float(cru["min"]) if bool(cru["ok"]) else 9e9
		var m_ass: float = _chao_da_malha(ass)
		mins.append(m_ass)
		if absf(m_ass + crava) <= 0.0001:
			bate_assado += 1
		if m_cru >= -0.000001:
			cru_na_face += 1
		if m_ass < 0.0:
			assin_cravado += 1
		var dd: float = m_ass - m_cru
		if dd < 9e8:
			delta_min = dd if not delta_feito else minf(delta_min, dd)
			delta_max = dd if not delta_feito else maxf(delta_max, dd)
			delta_feito = true
	var n: int = int(veg.call("grid_w")) * int(veg.call("grid_h"))
	var nada: int = _nada()
	var gw: int = int(veg.call("grid_w"))
	var nenufar: int = _int_do(VEG_PATH, "V_NENUFAR")
	var vivas: int = 0
	var em_cima: int = 0
	var nulos: int = 0
	var fenda_min: float = 0.0
	var fenda_max: float = 0.0
	var fenda_feita := false
	for i: int in n:
		var sp: int = int(veg.call("species_at", i))
		if sp <= nada or sp - 1 >= mins.size():
			continue
		vivas += 1
		var m: float = float(mins[sp - 1])
		if m >= 9e8:
			nulos += 1
			continue
		var e: float = float(tinta[clampi(int(veg.call("stage_at", i)), 0, tinta.size() - 1)])
		var x: int = i % gw
		var z: int = i / gw
		var alvo: float = float(veg.call("ground_at", i)) + 1.0 if sp != nenufar \
				else float(w.water_surface_y(x, z))
		var pe: float = float(veg.call("base_y", i)) + e * m
		var fenda: float = alvo - pe
		if pe >= alvo - 0.0005:
			em_cima += 1
		fenda_min = fenda if not fenda_feita else minf(fenda_min, fenda)
		fenda_max = fenda if not fenda_feita else maxf(fenda_max, fenda)
		fenda_feita = true
	return _check(vivas > 0 and bate_assado == pools and cru_na_face == pools and assin_cravado == pools
			and em_cima == 0 and nulos == 0,
			"chao plantado",
			"bake_bate=%d/%d (pe em -CRAVA) cru_na_face=%d/%d assin_cravado=%d/%d delta=[%.4f..%.4f] \
em_cima=%d vivas=%d nulos=%d fenda=[%.4f..%.4f]" % [
				bate_assado, pools, cru_na_face, pools, assin_cravado, pools, delta_min, delta_max,
				em_cima, vivas, nulos, fenda_min, fenda_max])


## 21 — dez pools têm **dez tetos**, e a tabela deriva do portador medido pelo próprio estado, não do número
## velho. A checagem 9 já fecha a conta agregada (`instancias == Σ pools ≤ Σ tetos`, `alem_teto=0`) e é
## exatamente por isso que ela não vê a herança: copiar o `TETO_POR_ESPECIE = 4096` da 30 para os dez pools
## daria 40 960 vagas e 2 560 KiB com a 9 **verde** — ela só soma. Os dentes daqui são os que a 9 não tem:
##
## - `com_4096 == 0` e `const_velha == ausente` — o teto único da 30 sai do arquivo junto com a palavra, e a
##   checagem lê as duas formas (a const e o valor repetido no vetor);
## - `soma < colunas` — a soma das cotas (**5 744**) cabe abaixo das 16 384 colunas do mundo porque cada cota é
##   o censo do predicado que planta aquela espécie, com folga; se alguém encher o gaveteiro, a soma passa a
##   ser o teto do mundo e a cláusula cai;
## - `capacidade == teto` por pool e `instancias <= teto` por pool — a capacidade nasce no teto uma vez
##   (contrato da 30b) e a população cabe **dentro** dele, espécie a espécie;
## - `portador <= cota < 2 × portador` por pool (**#268**) — a cota tem de caber no predicado do estado e não
##   pode ser um gaveteiro disfarçado: o `com_4096 == 0` pega o valor literal da 30, o teto da régua pega
##   **qualquer** número inflado e o piso pega o apertado — que é o que aconteceu nesta revisão, com a
##   samambaia cotada em 32 contra um portador de 312. O `alem_teto` do desenhador continua na asserção porque
##   ele é a testemunha **em execução**; a cláusula nova nomeia a mesma verdade olhando só a tabela, sem
##   esperar a população encostar no teto. Os dois lados saem no log como o par `portador/cota` por pool.
##   As três cláusulas têm mutante corrido, cada um com a linha que mordeu:
##   `.tools/_veg33_mut_apertada.log` (capim 800 < portador 857 → `apertada=1` com `alem_teto=0` — a
##   testemunha em execução **não** vê), `.tools/_veg33_mut_solta.log` (capim 2000 ≥ 2 × 857 → `solta=1`
##   com `soma=6 844 < colunas=16 384` — a cláusula da soma também não vê), `.tools/_veg33_mut_sem_portador_v2.log`
##   (`SOLO_OK` do nenufar zerado → `nenufar=0/968 sem_portador=1`) e, como mutante de regra e não de tabela,
##   `.tools/_veg33_mut_caso3.log` (capim no caso 3 → o portador dele cai de 857 para 259 e a cota 900 passa a
##   ser solta: mexer no predicado do estado morde na cota pelo lado que ninguém digitou).
## - `distintos > 1` ao lado do vetor impresso, para o vermelho nomear o pool herdado sem re-correr a sonda.
func _test_instancias_tem_teto_por_especie() -> bool:
	if not _session_ok():
		return _check(false, "instancias tem teto por especie", _signature("sessao ausente"))
	var fx: Variant = _main.vegetation_fx
	var falta21: String = _faltam_em(fx, ["tetos", "teto_soma", "instances_of", "diagnostics"])
	if not falta21.is_empty():
		return _check(false, "instancias tem teto por especie",
				_signature("desenhador sem: " + falta21))
	var p: Dictionary = _portadores()
	if p.is_empty():
		return _check(false, "instancias tem teto por especie", _signature("mapa de portadores ausente"))
	var passa: Array = p["passa"]
	var h: Dictionary = _campo("vida")
	var decen := _vetor_int_do(FX_PATH, "ESP_DECEN")
	var const_tetos := _vetor_int_do(FX_PATH, "TETOS")
	var d: Dictionary = fx.call("diagnostics")
	var pub := _vetor_de(d.get("tetos", null))
	var cap := _vetor_de(d.get("capacidade", null))
	var pools: int = decen.size()
	if pools <= 0 or pub.size() != pools or const_tetos.size() != pools:
		return _check(false, "instancias tem teto por especie",
				_signature("pools=%d tetos_no=%d tetos_const=%d" % [pools, pub.size(), const_tetos.size()]))
	var com_4096: int = 0
	var soma_const: int = 0
	var soma_pub: int = 0
	var distintos: Array = []
	var prosa: String = ""
	var nao_cabe: int = 0
	var cap_fora: int = 0
	var prosa_teto: String = ""
	var apertada: int = 0
	var solta: int = 0
	var sem_portador: int = 0
	var prosa_port: String = ""
	for k: int in pools:
		var t: int = int(pub[k])
		com_4096 += 1 if t == 4096 else 0
		soma_const += int(const_tetos[k]) if k < const_tetos.size() else 0
		soma_pub += t
		if not distintos.has(t):
			distintos.append(t)
		if int(fx.call("instances_of", k)) > t:
			nao_cabe += 1
		if k >= cap.size() or int(cap[k]) != t:
			cap_fora += 1
		var sp: int = int(decen[k])
		var port: int = int(passa[sp]) if sp < passa.size() else -1
		if port <= 0:
			sem_portador += 1
		elif t < port:
			apertada += 1
		elif t >= port * 2:
			solta += 1
		prosa += "%s=%d/%d " % [_sp_nome(int(decen[k])), int(fx.call("instances_of", k)), t]
		prosa_teto += "%s=%d " % [_sp_nome(int(decen[k])), t]
		prosa_port += "%s=%d/%d " % [_sp_nome(sp), port, t]
	var soma_no: int = int(fx.call("teto_soma"))
	var colunas: int = int(h["veg"].call("grid_w")) * int(h["veg"].call("grid_h")) if not h.is_empty() else 0
	var velha: int = _const_count(FX_PATH, ["TETO_POR_ESPECIE"])
	var instancias: int = int(d.get("instancias", -1))
	return _check(soma_pub == soma_const and soma_pub == soma_no and soma_pub < colunas
			and com_4096 == 0 and velha == 0 and distintos.size() > 1 and nao_cabe == 0 and cap_fora == 0
			and apertada == 0 and solta == 0 and sem_portador == 0
			and int(d.get("alem_teto", -1)) == 0 and instancias > 0,
			"instancias tem teto por especie",
			"pools=%d tetos=[%s] distintos=%d com_4096=%d const_velha=%d soma=%d/%d/%d colunas=%d \
cabem=%d/%d capacidade_iguala_teto=%d/%d alem_teto=%d instancias=%d | portador/cota=%s \
apertada=%d solta=%d sem_portador=%d | populacao=%s" % [
				pools, prosa_teto.strip_edges(), distintos.size(), com_4096, velha, soma_pub, soma_const,
				soma_no, colunas, pools - nao_cabe, pools, pools - cap_fora, pools,
				int(d.get("alem_teto", -1)), instancias, prosa_port.strip_edges(), apertada, solta,
				sem_portador, prosa.strip_edges()])


## 22 — o canal custom **tem preço em RAM e o preço tem nome**. O §5 da pauta escolheu `INSTANCE_CUSTOM`
## porque o braço D (`set_instance_color`) foi corrido e devolveu `frac_mudou=0,0000` em janela; a escolha
## custa 16 B por vaga além dos 48 B do transform, e o **#248** é a prova de que um número de RAM digitado à
## mão envelhece torto (a folha da 30 publicava 786 KiB para `4 × 4096 × 48 B`, que são 768). A régua daqui é
## a **derivada**: o runner soma `Σ instance_count × (48 + 16)` lido do nó, e o que assere é a igualdade com
## o `ram_kib` publicado — não o valor de memória, que pertence à folha de orçamento.
##
## Os dois números ao lado fazem a frase "o custom paga" ser medida e não adjetivo: `sem_custom` é o mesmo
## cálculo com `BYTES_TRANSFORME` sozinho e `preco_custom` é a diferença. Na tabela desta revisão, com as
## 5 744 vagas do §9, a corrida dá `ram_kib=359 sem_custom=269 preco_custom=90`
## (`.tools/_veg33_gate_verde.log`) — 5 744 × 48 / 1 024 = 269,25 e 5 744 × 64 / 1 024 = 359 exatos. A
## primeira versão desta linha dizia 711/238, que era a tabela velha de 15 184 vagas: a régua que assere a
## igualdade **derivada** ficou verde o tempo todo enquanto a prosa envelhecia, que é o **#248** com o rosto
## desta folha. Por isso o que se assere aqui é a conta, nunca o literal desta frase.
func _test_canal_custom_paga_ram() -> bool:
	if not _session_ok():
		return _check(false, "canal custom paga RAM", _signature("sessao ausente"))
	var fx: Variant = _main.vegetation_fx
	if fx == null:
		return _check(false, "canal custom paga RAM", _signature("desenhador ausente"))
	var bt: int = _int_do(FX_PATH, "BYTES_TRANSFORME")
	var bc: int = _int_do(FX_PATH, "BYTES_CUSTOM")
	var d: Dictionary = fx.call("diagnostics")
	var cap := _vetor_de(d.get("capacidade", null))
	var vagas: int = 0
	for k: int in cap.size():
		vagas += int(cap[k])
	if bt <= 0 or bc <= 0 or vagas <= 0:
		return _check(false, "canal custom paga RAM",
				_signature("BYTES_TRANSFORME=%d BYTES_CUSTOM=%d vagas=%d" % [bt, bc, vagas]))
	var ram_no: int = int(d.get("ram_kib", -1))
	var ram_calc: int = int(float(vagas * (bt + bc)) / 1024.0)
	var sem_custom: int = int(float(vagas * bt) / 1024.0)
	var por_vaga: int = int(d.get("bytes_por_vaga", -1))
	return _check(por_vaga == bt + bc and absi(ram_no - ram_calc) <= 1 and bool(d.get("canal_custom", false))
			and ram_no > sem_custom,
			"canal custom paga RAM",
			"vagas=%d bytes_por_vaga=%d (%d+%d) ram_kib=%d derivado=%d delta=%d sem_custom=%d \
preco_custom=%d pools=%d" % [vagas, por_vaga, bt, bc, ram_no, ram_calc, ram_no - ram_calc,
				sem_custom, ram_no - sem_custom, cap.size()])


## 23 — **um** canal por instância (**#252**). O desenhador declara `use_colors = false` e
## `use_custom_data = true` nos dez pools, e o `fragment()` lê `COLOR.rgb` do **atributo da malha** (assado
## pelo `_assar()` a partir do `albedo_color` do material) e o tom de `INSTANCE_CUSTOM`. Ligados os dois, a
## cena desenharia uma cor que ninguém pediu sobre a cor do pacote; ligado só o de cor, o vento e o tom
## morreriam no meio-termo do braço D. A checagem lê os dois flags **vaga a vaga no `MultiMesh`**, pelo
## runner, e não do `diagnostics()` do nó: a testemunha é o recurso, e o `canal_custom`/`canal_cor_mm`
## publicado tem de bater com ela (aí sim o `mm_vs_no` fecha o par).
##
## Os outros dois dentes são a unidade do material e o programa: `materiais_distintos == 1` é o que impede a
## cor de voltar a morar em material por espécie, e `shader_le_custom`/`shader_le_cor` conferem que o
## `vertex()` lê `INSTANCE_CUSTOM` e o `fragment()` lê `COLOR.rgb` — a string do §8 da pauta 23, que é o
## único `.gdshader` do projeto (a régua de arquivos continua 0).
func _test_tom_vem_de_canal_unico() -> bool:
	if not _session_ok():
		return _check(false, "tom vem de canal unico", _signature("sessao ausente"))
	var fx: Variant = _main.vegetation_fx
	if fx == null:
		return _check(false, "tom vem de canal unico", _signature("desenhador ausente"))
	var mms: Variant = fx.get("_mm")
	var mmi: Variant = fx.get("_mmi")
	if not (mms is Array) or not (mmi is Array):
		return _check(false, "tom vem de canal unico",
				_signature("_mm/%s em_%s" % [str(mms is Array), str(mmi is Array)]))
	var pools: int = (mms as Array).size()
	if pools <= 0:
		return _check(false, "tom vem de canal unico", _signature("pools=0"))
	var custom_mm: int = 0
	var cor_mm: int = 0
	var shader_ok: int = 0
	var mats: Array = []
	for k: int in pools:
		var mm: Variant = (mms as Array)[k]
		if mm is MultiMesh:
			if (mm as MultiMesh).use_custom_data:
				custom_mm += 1
			if (mm as MultiMesh).use_colors:
				cor_mm += 1
		if k < (mmi as Array).size():
			var mi: Variant = (mmi as Array)[k]
			if mi is MultiMeshInstance3D and (mi as MultiMeshInstance3D).material_override is ShaderMaterial:
				shader_ok += 1
				var id: int = (mi as MultiMeshInstance3D).material_override.get_instance_id()
				if not mats.has(id):
					mats.append(id)
	var d: Dictionary = fx.call("diagnostics")
	var sh: Variant = _mapa(FX_PATH).get("_SH_VENTO", null)
	var txt: String = String(sh) if sh is String else ""
	var le_custom: bool = txt.contains("INSTANCE_CUSTOM")
	var le_cor: bool = txt.contains("COLOR.rgb")
	return _check(pools > 0 and custom_mm == pools and cor_mm == 0 and shader_ok == pools
			and mats.size() == 1 and bool(d.get("canal_custom", false))
			and not bool(d.get("canal_cor_mm", true)) and le_custom and le_cor
			and int(d.get("fases_vento", -1)) > 1 and float(d.get("vento_uniform", -1.0)) > 0.0,
			"tom vem de canal unico",
			"pools=%d custom_mm=%d/%d cor_mm=%d/%d materiais_distintos=%d shader_override=%d/%d \
canal_no=%s/%s shader_le_custom=%s shader_le_cor=%s vento_uniform=%.2f fases_vento=%d" % [
				pools, custom_mm, pools, cor_mm, pools, mats.size(), shader_ok, pools,
				str(bool(d.get("canal_custom", false))), str(bool(d.get("canal_cor_mm", true))),
				str(le_custom), str(le_cor), float(d.get("vento_uniform", -1.0)),
				int(d.get("fases_vento", -1))])


## 24 — a idade tem de sobreviver ao **load** **e** o tempo do disco tem de chegar nela. O carimbo do mundo
## novo é julgado pela checagem 14 (`carimbo: tick=300 … idade=[180..300]`), e o **#250** continua aberto no
## outro caminho: o `main.gd` restaura o mundo, `clear()` derruba o campo e **então**
## `plantar_boot(int(d.get("tick", 0)))` replanta.
##
## O par é a checagem, e ele existe por um motivo medido: `_idade_do_boot` **limita** pelo tick e nunca o
## levanta ([`vegetation.gd:1476-1480`](../../src/world/vegetation.gd#L1476)), e `max(VIDA_PASSOS) - 1` é
## **6999** — abaixo dos 10 568 passos de `TICK_VELHO`. Correr o load velho com `plantar_boot(0)` é, por
## aritmética, indistinguível de correr com o tick: o mutante saiu **verde** (`36 checagens 0 falhas`,
## `.tools/_gate33_mut_loadtick0_velho.log`) e isso é o **#266** com número na mesa. Quem morde o carimbo no
## load é o lado novo — `TICK_CARIMBO = 300`, teto que oito das dez espécies ultrapassam, devolvendo
## `idade=[180..300]` contra os `[150..6995]` do velho.
##
## Os dentes, então: `ordem=certa` (as duas linhas do `main.gd` lidas no arquivo **cru**, com o tab de código
## à frente da âncora — a prosa do mesmo arquivo cita os nomes, e buscar no corpo sem comentários daria
## número de linha errado: a pena do **#28**), `com_idade == vivas` nos dois palcos com `vivas > 0` ao lado
## (**#44**), `idade_max <= tick` em cada ponta e `par_diferente`. O braço com arquivo de save de verdade
## continua **#247**:
## instrumento nenhum desta casa escreve no `SLOT="alpha"` do dono, e dizer "load" sem o disco está escrito
## aqui em vez de no comentário.
func _test_idade_sobrevive_ao_load() -> bool:
	var velho: Dictionary = _campo("load")
	var jovem: Dictionary = _campo("load_jovem")
	if velho.is_empty() or jovem.is_empty():
		return _check(false, "idade sobrevive ao load", _signature("campos de load ausentes"))
	var va: Variant = velho["veg"]
	var vb: Variant = jovem["veg"]
	var falta24: String = _faltam_em(va, ["clear", "plantar_boot", "grid_w"])
	if not falta24.is_empty():
		return _check(false, "idade sobrevive ao load", _signature("estado sem: " + falta24))
	# Os dois dicionários são a forma do `main.gd:1242`, não um inteiro solto: `d.get("tick", 0)` é o que o
	# disco entrega, e a checagem passa o valor **lido do dicionário** para o replantio. A âncora do corpo é
	# lida no arquivo cru com o tab de código à frente (`\t\tvegetation.clear()`), porque a prosa do `main.gd`
	# cita os mesmos nomes — buscar no corpo sem comentários e imprimir a linha contada ali daria um ponteiro
	# para a linha errada, que é a pena do **#28** com cara de testemunha.
	var bruto: String = FileAccess.get_file_as_string(MAIN_PATH)
	var i_clear: int = bruto.find("\t\tvegetation.clear()")
	var busca: String = "\t\tvegetation.plantar_boot(int(d.get(\"tick\", 0)))"
	var i_boot: int = bruto.find(busca, i_clear) if i_clear >= 0 else -1
	var da_velho: Dictionary = {"tick": TICK_VELHO}
	var da_jovem: Dictionary = {"tick": TICK_CARIMBO}
	va.call("clear")
	var ba: Dictionary = va.call("plantar_boot", int(da_velho.get("tick", 0)))
	vb.call("clear")
	var bj: Dictionary = vb.call("plantar_boot", int(da_jovem.get("tick", 0)))
	var a: Dictionary = _idade_no_campo(va)
	var b: Dictionary = _idade_no_campo(vb)
	var tick_a: int = int(da_velho.get("tick", -1))
	var tick_b: int = int(da_jovem.get("tick", -1))
	return _check(i_clear >= 0 and i_boot > i_clear and tick_a > 0 and tick_b > 0
			and int(a["vivas"]) > 0 and int(a["com_idade"]) == int(a["vivas"])
			and int(b["com_idade"]) == int(b["vivas"])
			and int(a["min"]) >= 1 and int(a["max"]) <= tick_a and int(b["max"]) <= tick_b
			and int(a["max"]) != int(b["max"]),
			"idade sobrevive ao load",
			"load tick=%d: postas=%d vivas=%d com_idade=%d/%d idade=[%d..%d] | load tick=%d: vivas=%d \
com_idade=%d/%d idade=[%d..%d] par_diferente=%s | main: clear@linha_%d replanta@linha_%d ordem=%s" % [
				tick_a, int(ba.get("postas", -1)), int(a["vivas"]), int(a["com_idade"]), int(a["vivas"]),
				int(a["min"]), int(a["max"]), tick_b, int(b["vivas"]), int(b["com_idade"]), int(b["vivas"]),
				int(b["min"]), int(b["max"]), str(int(a["max"]) != int(b["max"])),
				_linha_do(bruto, i_clear), _linha_do(bruto, i_boot),
				str(i_boot > i_clear and i_clear >= 0)])


## 25 — "ele ja nascer com x tamnho pra estimar idade dele" (dono, 2026-12-02) tem de ser **aritmética do
## estado**, não escala chutada no desenhador. A peça é `_estagio_da_idade(sp, idade)`, que é a mesma
## desigualdade que `_amostrar` usa para subir estágio (`_age >= (st+1)·CRESCER_PASSOS`) resolvida de uma vez
## — e a metade geométrica é a `TINTA[stage]` do desenhador, que entra no `scaled()` do transform. Daí os
## **quatro** dentes:
##
## - `discrepantes == 0` coluna a coluna, com o estágio lido pela **função do estado** (não reimplementada
##   aqui: reimplementar é o que faria o verde sobreviver a uma mudança de regra — a pena do **#44**);
## - `tinta_bate_estagios` e `tinta_crescente_ate_1`: a tabela do desenhador tem `ESTAGIOS` entradas, sobe e
##   termina em 1,0 — uma escala maior que 1 seria o "exagerado" que ele vetou, e uma tabela de três entradas
##   para quatro estágios nasceria planta invisível;
## - `adultos > 0` é a não-vacuidade do "x tamanho": num campo só de brotos as duas cláusulas acima passam
##   sem que o mundo tenha nunca visto uma planta crescida;
## - `estagios_lidos` impresso, para o vermelho dizer se o campo inteiro está em 0 (carimbo morto) ou se a
##   discrepância é de um estágio só (regra divergente).
func _test_nasce_com_tamanho_da_idade() -> bool:
	var h: Dictionary = _campo("vida")
	if h.is_empty():
		return _check(false, "nasce com tamanho da idade", _signature("campo de prova ausente"))
	var veg: Variant = h["veg"]
	if not _has_method_in(veg, "_estagio_da_idade"):
		return _check(false, "nasce com tamanho da idade", _signature("_estagio_da_idade ausente no estado"))
	var n: int = int(veg.call("grid_w")) * int(veg.call("grid_h"))
	var nada: int = _nada()
	var estagios: int = _int_do(VEG_PATH, "ESTAGIOS")
	var tinta := _vetor_float_do(FX_PATH, "TINTA")
	var vivas: int = 0
	var discrepantes: int = 0
	var adultos: int = 0
	var vistos: Array = []
	for i: int in n:
		var sp: int = int(veg.call("species_at", i))
		if sp <= nada:
			continue
		vivas += 1
		var st: int = int(veg.call("stage_at", i))
		if int(veg.call("_estagio_da_idade", sp, int(veg.call("age_at", i)))) != st:
			discrepantes += 1
		if not vistos.has(st):
			vistos.append(st)
		if estagios > 0 and st == estagios - 1:
			adultos += 1
	var crescente: bool = tinta.size() == estagios and estagios > 0
	for k: int in range(1, tinta.size()):
		crescente = crescente and float(tinta[k]) > float(tinta[k - 1])
	var ate_um: bool = not tinta.is_empty() and absf(float(tinta[tinta.size() - 1]) - 1.0) <= 0.0001
	return _check(vivas > 0 and discrepantes == 0 and adultos > 0 and crescente and ate_um
			and vistos.size() >= 2,
			"nasce com tamanho da idade",
			"vivas=%d discrepantes=%d adultos=%d estagios_lidos=%d/%d | estado_ESTAGIOS=%d \
tinta=[%s] tinta_bate_estagios=%s cresce_ate_1=%s" % [
				vivas, discrepantes, adultos, vistos.size(), maxi(estagios, 0), estagios,
				_tinta_prosa(tinta), str(tinta.size() == estagios), str(crescente and ate_um)])


## 26 — as três espécies ripárias têm de estar **onde o portador diz**, e o portador é do mundo, não da
## regra. A checagem pergunta a `gen.river_band`, a `water_cells_at` e a `water_surface_y` por cada coluna em
## que taipa, junco ou ninfa foram plantadas — lidos do mapa de portadores colhido **uma vez** na mesma
## varredura da checagem 15 (**#206**: julgar uma coluna exige tê-la lido) — e fecha a grade inteira ao lado:
##
## - `banda=1540`: a faixa do rio como o gerador a define (§7 da pauta: `CANAL band>=0=1540`), com a taipa e
##   o junco morando nela ou **encostada** — `encostada` é a mesma pergunta que o estado faz aos quatro
##   vizinhos, refeita aqui pelo mapa;
## - `lamina1=1471 (dentro=1325 fora=146)`: os 146 fora da faixa são o mar raso e as poças de banco — a
##   metade do pedido do dono que **não** exige `GEN_VERSION` novo, e a identidade `1471 == 1325 + 146` é o
##   que impede a contagem de perder coluna;
## - `tampadas == 0`: nenhuma ninfa plantada tem o plano de água abaixo da face de topo (**#263**), que é a
##   cláusula "à vista" do estado conferida pelo lado do mundo;
## - `plantadas > 0` por espécie, senão as três igualdades são satisfazidas por campo vazio (**#44**).
func _test_riparia_exige_portador() -> bool:
	var p: Dictionary = _portadores()
	if p.is_empty():
		return _check(false, "riparia exige portador", _signature("mapa de portadores ausente"))
	var h: Dictionary = _campo("vida")
	var veg: Variant = h["veg"]
	var w: VoxelWorld = h["world"]
	var gw: int = int(veg.call("grid_w"))
	var n: int = gw * int(veg.call("grid_h"))
	var taipa: int = _int_do(VEG_PATH, "V_TAIPA")
	var junco: int = _int_do(VEG_PATH, "V_JUNCO")
	var nenufar: int = _int_do(VEG_PATH, "V_NENUFAR")
	var plantadas: Dictionary = {}
	var fora: Dictionary = {}
	for sp: int in [taipa, junco, nenufar]:
		if sp <= 0:
			return _check(false, "riparia exige portador", _signature("id de especie ausente"))
		plantadas[_sp_nome(sp)] = 0
		fora[_sp_nome(sp)] = 0
	var tampadas: int = 0
	for i: int in n:
		var sp: int = int(veg.call("species_at", i))
		if sp != taipa and sp != junco and sp != nenufar:
			continue
		var nome: String = _sp_nome(sp)
		plantadas[nome] = int(plantadas[nome]) + 1
		var x: int = i % gw
		var z: int = i / gw
		var dentro_banda: bool = int(p["banda"][i]) >= 0
		if sp == taipa:
			if not dentro_banda and not _vizinha_no_mapa(p, "banda", x, z, 0):
				fora[nome] = int(fora[nome]) + 1
		elif sp == junco:
			if not dentro_banda and not _vizinha_no_mapa(p, "lamina", x, z, 1):
				fora[nome] = int(fora[nome]) + 1
		else:
			if int(p["lamina"][i]) != 1:
				fora[nome] = int(fora[nome]) + 1
			elif float(w.water_surface_y(x, z)) <= float(int(p["chao"][i])) + 1.0:
				tampadas += 1
	var n_l1: int = int(p["n_lamina1"])
	var n_l1_dentro: int = int(p["n_lamina1_dentro"])
	var n_l1_fora: int = int(p["n_lamina1_fora"])
	return _check(int(plantadas[_sp_nome(taipa)]) > 0 and int(plantadas[_sp_nome(junco)]) > 0
			and int(plantadas[_sp_nome(nenufar)]) > 0 and int(p["n_banda"]) > 0 and n_l1 > 0
			and n_l1 == n_l1_dentro + n_l1_fora and int(fora[_sp_nome(taipa)]) == 0
			and int(fora[_sp_nome(junco)]) == 0 and int(fora[_sp_nome(nenufar)]) == 0 and tampadas == 0,
			"riparia exige portador",
			"plantadas: taipa=%d(junta=%d) junco=%d(junta=%d) nenufar=%d(junta=%d) tampadas=%d | grade: \
banda=%d lamina1=%d (dentro=%d fora=%d) colunas=%d" % [
				int(plantadas[_sp_nome(taipa)]), int(fora[_sp_nome(taipa)]),
				int(plantadas[_sp_nome(junco)]), int(fora[_sp_nome(junco)]),
				int(plantadas[_sp_nome(nenufar)]), int(fora[_sp_nome(nenufar)]), tampadas,
				int(p["n_banda"]), n_l1, n_l1_dentro, n_l1_fora, int(p["colunas"])])


## 27 — o **#251** tem de continuar sendo **duas perguntas**, e as três leituras de "vizinho" têm de sair
## separadas. O §7 mediu na **base** da perna `COPA=929` colunas com copa na própria coluna contra
## `SOMBRA_DO_VIZINHO=613` colunas secas de solo de capim com **LEAVES/WOOD no topo do vizinho**, e o
## `COPA_OK == 3` do cogumelo responde por uma terceira: `_sombra_vizinha` varre `JANELA_SOMBRA` voxéis acima
## do **próprio** chão e, no mesmo conjunto (seca ∧ `SOLO_OK[V_CAPIM]`), devolvia **281**. Na árvore desta
## perna os três números são outros — `929 / 1 361 / 1 014` na linha do log, com o pilar de ar (`PILAR_AR`)
## entrando na leitura de chão e o envelope de cobertura mudando quais colunas chegam secas — e é por isso
## que a régua assere **desigualdade**, não valor: quem fixasse 613 aqui teria escrito um ponteiro de outra
## árvore, que é o **#28** com número. Os três continuam no log porque a **igualdade** deles é exatamente o
## o defeito que se quer pegar: se a cláusula passar a ler o pilar próprio, 281 colapsa em 929 e a regra vira
## duplicata com censo verde — o mesmo formato de buraco que a checagem 15 fechou para a ordem. Os dentes:
##
## - `n_copa != n_do_estado` e `n_copa != n_do_instrumento`: as duas perguntas de vizinho ficam **ambas**
##   longe da pergunta da própria coluna, conferidas na grade inteira e não no censo de espécie (o cogumelo
##   planta **uma** coluna neste mundo, e uma coluna não julga um predicado);
## - `caso3` == o par **nomeado**: a tabela `COPA_OK` lida do estado tem exatamente duas espécies no caso 3 —
##   o cogumelo, que sempre esteve, e a samambaia, que entrou nesta perna (o caso 1 dela estava morto: a
##   cláusula só perguntava `_e_copa`, que o caso 2 já cobria, e **#206** mandou conferir isso com número).
##   Os dois ids são lidos **por nome** do estado, então um terceiro entrante sem checagem nova cai aqui;
## - `recusa_copa_com_sombra == 0`: nenhuma coluna em que uma espécie do caso 3 foi recusada por copa
##   **tendo** sombra no vizinho pelo predicado do estado. É o dente que morde a troca: se a cláusula voltar a
##   ler só `_e_copa`, as colunas de clareira sombreada caem aqui contadas;
## - `portador <= cota` por espécie do caso 3: o §9 dá cotas derivadas do portador, então a régua confere que
##   o número que a cláusula usa continua **dentro** da cota que ele justifica — crescer o portador sem
##   crescer a cota é o que o `alem_teto` do desenhador nomearia depois de tarde. A cláusula já foi o censo de
##   solo de capim (`n_sombra_capim <= 640`); com a samambaia no caso 3 ela passou a comparar a sombra de uma
##   espécie contra a cota de outra, que é a régua do **#28** com outro rosto — agora cada espécie do par é
##   conferida contra a própria cota, e os dois números saem impressos.
##
## Os mutantes corridos, cada um com a cláusula que mordeu: `.tools/_veg33_mut_cota_furada.log` (samambaia
## cotada em 300 contra portador 312 → `cota_furada=1 | samambaia portador=312 cota=300`, com o caso 3 e o
## `fora` intactos — só o piso da cota caiu) e `.tools/_veg33_mut_sem_portador.log` (cogumelo voltando a
## `COPA_OK == 2` → `caso3=1(samambaia)` contra `esperado=cogumelo/samambaia`, mais a checagem 15 da ordem
## imprimindo `cogumelo=0/166 esmagadas=cogumelo`: uma espécie sair do caso 3 sem checagem nova é visto nas
## duas pontas).
func _test_sombra_do_vizinho_tem_numero() -> bool:
	var p: Dictionary = _portadores()
	if p.is_empty():
		return _check(false, "sombra do vizinho tem numero", _signature("mapa de portadores ausente"))
	var copa_ok := _vetor_int_do(VEG_PATH, "COPA_OK")
	var caso3: Array = []
	for sp: int in copa_ok.size():
		if int(copa_ok[sp]) == 3:
			caso3.append(sp)
	var passa: Array = p["passa"]
	var n_copa: int = int(p["n_copa"])
	var n_sombra: int = int(p["n_sombra"])
	var n_sombra_seca: int = int(p["n_sombra_seca_grama"])
	var n_sombra_capim: int = int(p["n_sombra_solo_capim"])
	var n_do_estado: int = int(p["n_sombra_topo_do_vizinho"])
	var n_caso3: int = int(p["n_caso3_passa"])
	var recusa_com_sombra: int = int(p["n_caso3_recusa_copa_com_sombra"])
	var tetos := _vetor_int_do(FX_PATH, "TETOS")
	var decen := _vetor_int_do(FX_PATH, "ESP_DECEN")
	# O par esperado é lido **do estado**, não digitado: dois nomes de espécie viram dois ids, e a comparação
	# é com o conjunto que a tabela devolve. Se o nome sumir do arquivo, o `_int_do` entrega -1 e o conjunto
	# esperado fica torto — vermelho, não vazio.
	var esperado: Array = [_int_do(VEG_PATH, "V_COGUMELO"), _int_do(VEG_PATH, "V_SAMAMBAIA")]
	var fora: String = ""
	for sp3: int in caso3:
		if not esperado.has(sp3):
			fora += _sp_nome(sp3) + " "
	var prosa_cota: String = ""
	var cota_furada: int = 0
	for sp3: int in caso3:
		var port: int = int(passa[sp3]) if sp3 < passa.size() else -1
		var teto: int = -1
		for k: int in decen.size():
			if int(decen[k]) == sp3 and k < tetos.size():
				teto = int(tetos[k])
		if port <= 0 or teto < port:
			cota_furada += 1
		prosa_cota += "%s portador=%d cota=%d " % [_sp_nome(sp3), port, teto]
	return _check(n_copa > 0 and n_do_estado > 0 and n_copa != n_do_estado and n_sombra_capim > 0
			and n_copa != n_sombra_capim and caso3.size() == esperado.size() and fora.is_empty()
			and recusa_com_sombra == 0 and cota_furada == 0,
			"sombra do vizinho tem numero",
			"copa_propria=%d | vizinho_pelo_instrumento_do_dossie=%d (o 613 do §7) \
vizinho_pelo_estado_em_solo_de_capim=%d (o que a clausula usa) topo_grama=%d sombra_vizinha_toda=%d | \
caso3=%d(%s) esperado=%s fora=%s passa_pelo_caso3=%d recusa_copa_tendo_sombra=%d cota_furada=%d | %s" % [
				n_copa, n_do_estado, n_sombra_capim, n_sombra_seca, n_sombra, caso3.size(),
				_sp_nome(int(caso3[0])) if caso3.size() > 0 else "-",
				"%s/%s" % [_sp_nome(int(esperado[0])), _sp_nome(int(esperado[1]))],
				fora if not fora.is_empty() else "-", n_caso3, recusa_com_sombra, cota_furada,
				prosa_cota.strip_edges()])


## 28 — a flora modelada deixa de ser o único corpo triangulado da cena **sem número** (**#204**). O
## `triangle_count()` do mundo percorre `chunks` e nada mais, e `mesh_frame_worst()` nem isso: instância não
## aparece em lugar nenhum da régua de malha. O desenhador passou a publicar `tri_em_cena` (Σ `tri_malha ×
## vivos`), `tri_pior_caso` (Σ `tri_malha × teto`) e os dois vetores por pool, e esta checagem é a que confere
## a publicação **refazendo a conta por fora**: o runner carrega cada `.glb`, conta os triângulos do array e
## multiplica pela contagem do nó.
##
## As quatro cláusulas, e o que cada uma recusa:
## - `tri_do_asset == pools`: o número publicado é o do pacote, não o de um literal no arquivo — sem esta,
##   um `tri_malha=[12, 12, ...]` digitado passaria com o `.glb` trocado por outro;
## - `em_cena == soma_runner`: a agregação exposta bate com a multiplicação refeita, e `> 0` é a
##   não-vacuidade (**#44**) que a `pop_in` da 30b ensinou a exigir ao lado de todo `== 0`;
## - `pior_caso == soma_tetos` e `pior_caso <= TETO_TRI_PIOR_CASO`: a cota do §9 existe como orçamento **com
##   nome nesta folha**, e a igualdade dos dois lados é o que impede o teto de virar adjetivo;
## - `mundo=` impresso e **não asserido**: é a face medida do #204 — a régua do mundo continua cega a
##   instância, e o número ao lado é o que diz que a flora não está dentro dela.
func _test_tri_de_flora_tem_testemunha() -> bool:
	if not _session_ok():
		return _check(false, "tri de flora tem testemunha", _signature("sessao ausente"))
	var fx: Variant = _main.vegetation_fx
	var falta28: String = _faltam_em(fx, ["_malha", "_tri_de", "instances_of"])
	if not falta28.is_empty():
		return _check(false, "tri de flora tem testemunha",
				_signature("desenhador sem: " + falta28))
	var d: Dictionary = fx.call("diagnostics")
	var chaves: Array[String] = ["tri_malha", "surf_malha", "tri_em_cena", "tri_pior_caso"]
	var faltam: int = chaves.size() - _keys_in(d, chaves)
	var pub_tri := _vetor_de(d.get("tri_malha", null))
	var tetos := _vetor_int_do(FX_PATH, "TETOS")
	var decen := _vetor_int_do(FX_PATH, "ESP_DECEN")
	var nomes := _nomes_do_gaveteiro()
	var dir: String = String(_mapa(FX_PATH).get("DIR_ASSET", ""))
	var pools: int = decen.size()
	var iguais_asset: int = 0
	var soma_cena: int = 0
	var soma_pior: int = 0
	for k: int in pools:
		var sp: int = int(decen[k])
		var cru: Dictionary = _asset_cru(fx, dir, nomes[sp] if sp < nomes.size() else "")
		if bool(cru["ok"]) and k < pub_tri.size() \
				and int(fx.call("_tri_de", cru["mesh"])) == int(pub_tri[k]):
			iguais_asset += 1
		if k < pub_tri.size():
			soma_cena += int(pub_tri[k]) * int(fx.call("instances_of", k))
			if k < tetos.size():
				soma_pior += int(pub_tri[k]) * int(tetos[k])
	var em_cena: int = int(d.get("tri_em_cena", -1))
	var pior: int = int(d.get("tri_pior_caso", -1))
	var mundo: int = _world.triangle_count() if _has_method_in(_world, "triangle_count") else -1
	return _check(pools > 0 and faltam == 0 and iguais_asset == pools and em_cena == soma_cena
			and em_cena > 0 and pior == soma_pior and pior <= TETO_TRI_PIOR_CASO and em_cena < pior,
			"tri de flora tem testemunha",
			"pools=%d chaves_faltando=%d tri_do_asset=%d/%d em_cena=%d/%d pior_caso=%d/%d teto=%d \
tri_por_planta=%.1f vivas=%d mundo=%d (colhido, nao asserido: triangle_count e cego a instancia)" % [
				pools, faltam, iguais_asset, pools, em_cena, soma_cena, pior, soma_pior,
				TETO_TRI_PIOR_CASO, float(em_cena) / float(maxi(int(d.get("instancias", 1)), 1)),
				int(d.get("instancias", -1)), mundo])


## 29 — a cor **não pode** ser o ciano genérico do pacote em lugar nenhum do campo (**#268/#270**). A queixa
## do dono — "essas copias nao ta legal" — tinha causa medida: o `.glb` vem sem textura e as partes verdes
## compartilham um único albedo menta-água, então capim, junco e taipa saíam da mesma cor. O desenhador troca
## cada superfície genérica por `FOLHA[sp]` e publica dois contadores no `diagnostics()`. Os dentes:
##
## - `genericas_vivas == 0`: nenhum vértice **sobrou** num dos três `CANAIS_GENERICOS` depois da troca — é a
##   régua do #270, e a única que pega um `_canal_generico` que devolvesse falso por índice torto;
## - `cores_distintas >= pools`: a cena carrega ao menos uma cor por pool, não um albedo só. Sem esta, um
##   `FOLHA` todo igual passaria com `genericas_vivas` zerado por acaso — o copiaço voltaria pela porta do
##   verde-uniforme;
## - os dois números são **impressos**, e `pools > 0` é a não-vacuidade (**#44**): censo sobre zero pools é
##   verdade sem medir nada.
func _test_cor_folha_troca_generica() -> bool:
	if not _session_ok():
		return _check(false, "cor da folha troca a generica", _signature("sessao ausente"))
	var fx: Variant = _main.vegetation_fx
	if fx == null:
		return _check(false, "cor da folha troca a generica", _signature("desenhador ausente"))
	var d: Dictionary = fx.call("diagnostics")
	if _keys_in(d, ["cores_distintas", "genericas_vivas"]) < 2:
		return _check(false, "cor da folha troca a generica", _signature("censo de cor ausente no diagnostics"))
	var decen := _vetor_int_do(FX_PATH, "ESP_DECEN")
	var pools: int = decen.size()
	var gen_vivas: int = int(d.get("genericas_vivas", -1))
	var cores: int = int(d.get("cores_distintas", -1))
	return _check(pools > 0 and gen_vivas == 0 and cores >= pools,
			"cor da folha troca a generica",
			"pools=%d genericas_vivas=%d cores_distintas=%d (piso=%d)" % [pools, gen_vivas, cores, pools])


## 30 — a planta tem **altura do mundo**, não os 14–55 cm do `.glb` cru (**#271**). Um quad de folha de 30 cm
## some ao lado de um voxel de 1 m: é o "copiaço" raso que o dono viu. `_malha()` reescala o vão vertical cru
## para `ALTURA[sp]` metros e `_colhe_geometria()` publica o vão **assado** (lido do mesh já transformado, pelo
## predicado do #253/#256 — não `get_aabb()` do `MultiMesh`, que headless não lê). Os dentes:
##
## - `assado_bate == pools`: o vão colhido de cada pool é `ALTURA[sp]` metro a metro, dentro de 1 mm — é o
##   #271 em si, e o dente que a mutação `esc = 1.0` derruba (sem reescalar, o assado fica no cru de 0,04 a
##   0,55 m e nenhum deles bate com o design dentro de 1 mm);
## - `cru_fora_do_metro > 0`: ao menos **uma** espécie chega do `.glb` com vão diferente do design em mais de
##   5 cm — é a não-vacuidade (**#44** geométrico) que prova que o reescalamento move geometria de verdade e
##   não é no-op. A régua é `> 0`, **não** `== pools`, porque o pacote tem uma erva mínima cujo cru (~0,04 m)
##   já cai a 4 cm do seu design (0,08 m): exigir que *toda* espécie differs é afirmação sobre o pacote de
##   asset, não sobre o código, e morde o vazio pelo motivo errado (**#249**, medido: `cru_fora=9/10`);
## - `vao_cru_min > 0`: a leitura do cru aconteceu (malha ausente devolveria −1, e −1 não passa).
func _test_altura_no_mundo() -> bool:
	if not _session_ok():
		return _check(false, "altura e no metro do mundo", _signature("sessao ausente"))
	var fx: Variant = _main.vegetation_fx
	if fx == null:
		return _check(false, "altura e no metro do mundo", _signature("desenhador ausente"))
	var d: Dictionary = fx.call("diagnostics")
	if not d.has("altura_mundo"):
		return _check(false, "altura e no metro do mundo", _signature("altura_mundo ausente no diagnostics"))
	var decen := _vetor_int_do(FX_PATH, "ESP_DECEN")
	var altura := _vetor_float_do(FX_PATH, "ALTURA")
	var alt_mundo := _vetor_de_float(d.get("altura_mundo", null))
	var dir: String = String(_mapa(FX_PATH).get("DIR_ASSET", ""))
	var nomes := _nomes_do_gaveteiro()
	var pools: int = decen.size()
	var bate: int = 0
	var cru_fora: int = 0
	var vao_cru_min: float = 9e9
	for k: int in pools:
		var sp: int = int(decen[k])
		if k < alt_mundo.size() and sp < altura.size() \
				and absf(float(alt_mundo[k]) - float(altura[sp])) <= 0.001:
			bate += 1
		var cru: Dictionary = _asset_cru(fx, dir, nomes[sp] if sp < nomes.size() else "")
		var vao: float = _vao_da_malha(cru["mesh"]) if bool(cru["ok"]) else -1.0
		if vao >= 0.0:
			vao_cru_min = minf(vao_cru_min, vao)
			if sp < altura.size() and absf(vao - float(altura[sp])) > 0.05:
				cru_fora += 1
	return _check(pools > 0 and bate == pools and cru_fora > 0 and vao_cru_min > 0.0,
			"altura e no metro do mundo",
			"pools=%d assado_bate=%d/%d cru_fora_do_metro=%d/%d vao_cru_min=%.3f" % [
				pools, bate, pools, cru_fora, pools, vao_cru_min])


## 31 — o vento é **proporcional à altura viva**, não à coordenada crua do `.glb` (**#272**). Antes o
## `vertex()` tortava `max(VERTEX.y,0)²` sobre o centímetro do pacote, e como as alturas cruas variavam de
## 0,14 a 0,55 m a taipa varria ~15× o capim — o "mato se debatendo" da queixa. Agora o `.b` do canal custom
## carrega `ALTURA[sp]` (o `_costume`) e o programa multiplica `vento * tom_inst.b * curv`, com `curv = f²` e
## `f = clamp(COLOR.a)` a fração de altura assada. Os dentes:
##
## - `canal_b_bate == pools`: `_costume(·, sp).b == ALTURA[sp]` para todo pool — o `.b` é a altura do mundo,
##   não um escalado da coordenada; se alguém voltasse a pôr `.b = VERTEX.y` cru, a igualdade morde;
## - `taipa.b > capim.b * 3.0`: a espécie alta ganha amplitude **maior** pelo canal, lida no próprio
##   `_costume`, e não só da tabela — é a proporcionalidade em duas espécies concretas;
## - o programa lê `vento * tom_inst.b * curv` **e** `clamp(COLOR.a`: o deslocamento vem do canal de altura ×
##   a fração, não da coordenada crua. Trocar o `tom_inst.b` por `VERTEX.y` no shader deixa os dois falsos.
func _test_vento_proporcional() -> bool:
	if not _session_ok():
		return _check(false, "vento e proporcional a altura", _signature("sessao ausente"))
	var fx: Variant = _main.vegetation_fx
	if fx == null or not _has_method_in(fx, "_costume"):
		return _check(false, "vento e proporcional a altura", _signature("desenhador/_costume ausente"))
	var decen := _vetor_int_do(FX_PATH, "ESP_DECEN")
	var altura := _vetor_float_do(FX_PATH, "ALTURA")
	var pools: int = decen.size()
	var bate: int = 0
	for k: int in pools:
		var sp: int = int(decen[k])
		var c: Color = fx.call("_costume", 0, sp)
		if sp < altura.size() and absf(c.b - float(altura[sp])) <= 0.0001:
			bate += 1
	var taipa: Color = fx.call("_costume", 0, _int_do(VEG_PATH, "V_TAIPA"))
	var capim: Color = fx.call("_costume", 0, _int_do(VEG_PATH, "V_CAPIM"))
	var sh: Variant = _mapa(FX_PATH).get("_SH_VENTO", null)
	var txt: String = String(sh) if sh is String else ""
	var usa_altura: bool = txt.contains("vento * tom_inst.b * curv")
	var usa_fracao: bool = txt.contains("clamp(COLOR.a")
	return _check(pools > 0 and bate == pools and taipa.b > capim.b * 3.0 and usa_altura and usa_fracao,
			"vento e proporcional a altura",
			"pools=%d canal_b_bate=%d/%d taipa=%.2f capim=%.2f razao=%.1f shader_b=%.1s shader_cor=%.1s" % [
				pools, bate, pools, taipa.b, capim.b, taipa.b / maxf(capim.b, 0.001),
				str(usa_altura), str(usa_fracao)])


## 32 — o §3.1 da pauta 34: a ninfa que cobria o mar como tapete contínuo passa a ser julgada por
## **corpo de água** — a mancha 4-conexa de lâmina rasa que o estado numera no boot. Os três nomes novos
## (`corpo_at`, `corpo_tam_at`, chaves `corpos`/`corpo_leituras`) são cobrados **por nome**: na árvore
## sem a peça o vermelho sai listando o que falta, e nunca por `.get(key, -1)` — chave ausente é a
## testemunha-constante do **#44**, a régua que passa porque a leitura nunca aconteceu. As cláusulas são
## as duas do §3.1: lotação por corpo (`pior_pct <= NENUFAR_CORPO_PCT`, lida por nome) e a banda dos
## solitários (`SOLITARIOS_PCT`), porque corpo com uma folha só é o tapete fracassado que a sonda mediu
## em 49 % dos corpos.
func _test_nenufar_tem_corpo() -> bool:
	if not _session_ok():
		return _check(false, "nenufar tem corpo e nao rede", _signature("sessao ausente"))
	var h: Dictionary = _campo("manchado")
	if h.is_empty():
		return _check(false, "nenufar tem corpo e nao rede", _signature("campo manchado ausente"))
	var veg: Variant = h["veg"]
	var faltam: String = _faltam_em(veg, ["corpo_at", "corpo_tam_at"])
	var st: Dictionary = veg.call("stats")
	var tem_chaves: int = _keys_in(st, ["corpos", "corpo_leituras"])
	if faltam != "" or tem_chaves != 2:
		return _check(false, "nenufar tem corpo e nao rede",
				_signature("faltam=%s chaves_corpo=%d/2" % [faltam, tem_chaves]))
	var banda: int = _int_do(VEG_PATH, "NENUFAR_CORPO_PCT")
	var ninfa: int = _int_do(VEG_PATH, "V_NENUFAR")
	if banda <= 0 or ninfa <= 0:
		return _check(false, "nenufar tem corpo e nao rede",
				_signature("const banda=%d ninfa=%d ausente" % [banda, ninfa]))
	var corpos: int = int(st.get("corpos", -1))
	var w: int = int(veg.call("grid_w"))
	var n: int = w * int(veg.call("grid_h"))
	var vivas_b := PackedInt32Array()
	vivas_b.resize(maxi(corpos, 0))
	var ninfas: int = 0
	var sem_corpo: int = 0
	for i: int in n:
		if int(veg.call("species_at", i)) != ninfa:
			continue
		ninfas += 1
		var b: int = int(veg.call("corpo_at", i))
		if b < 0 or b >= corpos:
			sem_corpo += 1
		else:
			vivas_b[b] += 1
	var pior_pct: int = 0
	var com_padas: int = 0
	var solitarios: int = 0
	for b: int in corpos:
		var tam: int = int(veg.call("corpo_tam_at", b))
		if tam <= 0:
			continue
		var pct: int = int(vivas_b[b]) * 100 / tam
		if pct > pior_pct:
			pior_pct = pct
		if int(vivas_b[b]) == 1:
			solitarios += 1
		elif int(vivas_b[b]) > 1:
			com_padas += 1
	return _check(ninfas > 0 and corpos > 0 and sem_corpo == 0 and pior_pct <= banda
			and solitarios * 100 <= com_padas * banda,
			"nenufar tem corpo e nao rede",
			"ninfas=%d corpos=%d sem_corpo=%d pior_pct=%d%% banda=%d%% solitarios=%d com_padas=%d banda_sol=%d%% leituras_corpo=%d" % [
				ninfas, corpos, sem_corpo, pior_pct, banda, solitarios, com_padas, SOLITARIOS_PCT,
				int(st.get("corpo_leituras", -1))])


## 33 — o §3.2 pela **grandeza que a pauta nomeia** (`indice` de agregação), não pelo histograma de NN
## da primeira versão. A emenda da pauta registra o porquê: o balde d1 do histograma é `vivas −
## janela_vazia` **por construção** — a base deu `1544 = 1623 − 79`, e o rótulo impresso ("2 células")
## estava defasado em um: `_nn_dist` devolve o anel verdadeiro, 1..5. A mancha que espalha move d2/d3,
## mas nunca derruba d1 abaixo de 90 %, então aquela régua era estruturalmente imóvel e não decidia nada.
## O `indice` compara os pares da mesma espécie contra o **modelo nulo** (mesmas colunas ocupadas, mesmas
## contagens, rótulos embaralhados entre si): se a vizinhança da mesma espécie observada for igual à do
## nulo, a flora está sorteada, e é isso que o olho lê como "repetindo".
## As solitárias **saíram do veredito e ficam colhidas**: uma companheira dentro da mancha de outra
## espécie é, por desenho, um componente de um pé só da própria espécie — a mistura que o dono pediu
## ("misturar sacou?") **cria** solitárias, e medir a mistura por essa régua é cobrar o contrário do
## pedido. O palco pré-34 mediu share=0.361 (solitarias=84 comps=233) e o campo com co-planta dá 0.476 —
## o número se move **com** a mistura, logo é leitura, não régua; a régua da não-dissolução é o
## `indice`, com piso abaixo do palco porque a mistura troca pares da mesma espécie por pares cruzados.
func _test_mancha_tem_forma() -> bool:
	if not _session_ok():
		return _check(false, "mancha tem forma", _signature("sessao ausente"))
	var h: Dictionary = _campo("manchado")
	if h.is_empty():
		return _check(false, "mancha tem forma", _signature("campo manchado ausente"))
	var veg: Variant = h["veg"]
	var w: int = int(veg.call("grid_w"))
	var hh: int = int(veg.call("grid_h"))
	var nada: int = _nada()
	var sp_count: int = _int_do(VEG_PATH, "SP_COUNT")
	# A espécie vem para o runner **uma vez** e a vizinhança é julgada na cópia: `species_at` por célula
	# de anel multiplicaria a janela de leituras do campo por ~48 sem contar nada novo.
	var grade := PackedInt32Array()
	grade.resize(w * hh)
	for i: int in w * hh:
		grade[i] = int(veg.call("species_at", i))
	var pos: Array[int] = []
	for i: int in w * hh:
		if grade[i] != nada:
			pos.append(i)
	var vivas: int = pos.size()
	var par := _pares_de(grade, w, hh, nada)
	# O nulo embaralha os rótulos **entre as colunas ocupadas**: a ocupação e a mistura de espécies são
	# dadas, e só a vizinhança da mesma espécie é perguntada. A semente é do runner (`SEM_NULO_MANCHA`).
	var nulo_soma: float = 0.0
	var rng := RandomNumberGenerator.new()
	for k: int in NULOS_MANCHA:
		var rot := PackedInt32Array(grade)
		rng.seed = SEM_NULO_MANCHA + k * 7919
		for j: int in range(pos.size() - 1, 0, -1):
			var t: int = rng.randi_range(0, j)
			var tmp: int = rot[pos[j]]
			rot[pos[j]] = rot[pos[t]]
			rot[pos[t]] = tmp
		nulo_soma += float(_pares_de(rot, w, hh, nada).y)
	var nulo_medio: float = nulo_soma / float(NULOS_MANCHA)
	var indice: float = par.y / maxf(nulo_medio, 1.0)
	# Solitárias: componentes de um pé só, por espécie, com inundação de **8 vizinhos** — mato faz
	# diagonal (a água não faz, e é por isso que o corpo do nenufar usa 4 lá). Atalho de "contar raízes
	# pelos vizinhos de trás" não vale para 8-conectividade: {(0,0),(1,1),(2,0)} devolve 2 raízes para
	# 1 componente, então a inundação é a conta honesta.
	var solit: int = 0
	var comps: int = 0
	for sp: int in range(1, sp_count):
		var rot2 := PackedInt32Array()
		rot2.resize(w * hh)
		rot2.fill(-1)
		for i: int in w * hh:
			if grade[i] != sp or rot2[i] != -1:
				continue
			comps += 1
			var tam: int = 0
			var pilha: Array[int] = [i]
			rot2[i] = sp
			while not pilha.is_empty():
				var c: int = pilha.pop_back()
				tam += 1
				var cx: int = c % w
				var cz: int = c / w
				for dz: int in range(-1, 2):
					for dx: int in range(-1, 2):
						if dx == 0 and dz == 0:
							continue
						var nx: int = cx + dx
						var nz: int = cz + dz
						if nx < 0 or nz < 0 or nx >= w or nz >= hh:
							continue
						var ni: int = nz * w + nx
						if grade[ni] == sp and rot2[ni] == -1:
							rot2[ni] = sp
							pilha.append(ni)
			if tam == 1:
				solit += 1
	var share: float = float(solit) / maxf(float(comps), 1.0)
	# O piso do `indice` é 0,9 × o **palco** pré-34 (3.391, medido na árvore de abertura com o runner
	# transplantado), e não a base do boot (3.210): o comparador honesto do campo manchado é o palco que
	# a queixa descreve. A folga de 10 % paga a troca que a mistura faz — pares da mesma espécie saem,
	# pares cruzados entram — e o veredito cobre que a mancha **continue** legível, não que fique igual.
	return _check(vivas > 0 and indice >= 3.05,
			"mancha tem forma",
			"vivas=%d pares_viz=%d pares_iguais=%d nulo_medio=%.1f indice=%.3f piso=3.05 (palco 3.391) | solitarias=%d comps=%d share=%.3f colhido, nao asserido ms=%.0f" % [
				vivas, par.x, par.y, nulo_medio, indice, solit, comps, share,
				float(h.get("ms", -1.0))])


## Pares de vizinhos vivos **contados uma vez** (direita, e a linha de baixo inteira): o total e o da
## mesma espécie. É a moeda do §3.2 — a sonda base conta assim, e o `fracao_mista` da pauta é razão de
## pares, não de folhas.
func _pares_de(grade: PackedInt32Array, w: int, hh: int, nada: int) -> Vector2i:
	var viz: int = 0
	var iguais: int = 0
	for z: int in hh:
		for x: int in w:
			var sp: int = grade[z * w + x]
			if sp == nada:
				continue
			for pv: Vector2i in MANCHA_VIZ4:
				var nx: int = x + pv.x
				var nz: int = z + pv.y
				if nx < 0 or nz < 0 or nx >= w or nz >= hh:
					continue
				var vsp: int = grade[nz * w + nx]
				if vsp == nada:
					continue
				viz += 1
				if vsp == sp:
					iguais += 1
	return Vector2i(viz, iguais)


## 34 — a outra face do §3.2, pelos **pares** e não por folhas: `fm` é a fração de pares de vizinhos
## vivos de espécies **diferentes** e `jr` a fração de pés cuja janela-8 tem vizinhos e **nenhum** de
## outra espécie — a mistura que o dono pediu ("misturar sacou? nao quero deixar a entender que é por
## quadrado"). A primeira versão media folhas com duas outras na janela-4 e contava janelas **vazias**
## como repetidas: com o boot dominando o campo (~80 % das vivas, reticulado), ambas eram inalcançáveis
## por aritmética — a régua da sonda base (`_veg34_manchas.gd`) é a que os números da pauta descrevem.
## Os limiares saem do **palco** pré-34 (medido na árvore de abertura com o runner transplantado:
## fm=0.122, jr=0.729 em vivas=2332), e não do boot: o palco é o comparador honesto do campo manchado.
## A aspiração era o dobro do palco (fm ≥ 0.244, jr ≤ 0.365) e o teto do desenho **foi medido** depois
## (cláusula de reabertura do §3.2): no CO=100, o máximo de pressão de companheira que o mecanismo
## alcança, fm=0.229 e jr=0.548 — inalcançável, porque a companheira só entra pelo espalhamento do
## adulto (ESPALHA_PCT 6–28 %, cadência gateada da 30), célula ocupada nunca ganha companheira (a
## checagem de ocupação devolve antes do sorteio) e o interior dos blocos do boot fica puro. Piso
## re-ancorado com o teto na mesa: fm ≥ 0.20 (palco ×1.64) e jr ≤ 0.60 (palco ×0.82) — o campo tem de
## ficar ao menos ~64 % mais misturado e ~18 % menos repetido que o palco. A mancha co-plantável move
## os dois na direção certa **ao mesmo tempo**; mover só um é tapete novo com outro nome, e por isso
## a cláusula é conjuntiva. Mutantes medidos: CO=0 deruba os dois lados (fm/jr colapsam ao palco),
## CO=100 deixa os dois verdes e é o mutante da **forma** — mistura demais dissolve a mancha.
func _test_mancha_mistura() -> bool:
	if not _session_ok():
		return _check(false, "mancha mistura", _signature("sessao ausente"))
	var h: Dictionary = _campo("manchado")
	if h.is_empty():
		return _check(false, "mancha mistura", _signature("campo manchado ausente"))
	var veg: Variant = h["veg"]
	var w: int = int(veg.call("grid_w"))
	var hh: int = int(veg.call("grid_h"))
	var nada: int = _nada()
	var grade := PackedInt32Array()
	grade.resize(w * hh)
	for i: int in w * hh:
		grade[i] = int(veg.call("species_at", i))
	# Direto: cada pé conta os próprios vizinhos vivos (par direcionado, contado duas vezes na mesa —
	# a razão é igual, e é a mesma conta da sonda base). Janela vazia é informação separada: o pé sem
	# vizinho não é "repetido", é isolado, e a régua dele vive na checagem 33.
	var vivas: int = 0
	var pares_tot: int = 0
	var pares_iguais: int = 0
	var janela_vazia: int = 0
	var janela_de_uma: int = 0
	for z: int in hh:
		for x: int in w:
			var sp: int = grade[z * w + x]
			if sp == nada:
				continue
			vivas += 1
			var viz: int = 0
			var iguais: int = 0
			var outra: bool = false
			for dz: int in range(-1, 2):
				for dx: int in range(-1, 2):
					if dx == 0 and dz == 0:
						continue
					var nx: int = x + dx
					var nz: int = z + dz
					if nx < 0 or nz < 0 or nx >= w or nz >= hh:
						continue
					var vsp: int = grade[nz * w + nx]
					if vsp == nada:
						continue
					viz += 1
					if vsp == sp:
						iguais += 1
					else:
						outra = true
			pares_tot += viz
			pares_iguais += iguais
			if viz == 0:
				janela_vazia += 1
			elif not outra:
				janela_de_uma += 1
	var fm: float = float(pares_tot - pares_iguais) / maxf(float(pares_tot), 1.0)
	var jr: float = float(janela_de_uma) / maxf(float(vivas), 1.0)
	return _check(vivas > 0 and fm >= 0.20 and jr <= 0.60,
			"mancha mistura",
			"vivas=%d pares_tot=%d pares_iguais=%d fm=%.3f piso=0.20 (palco 0.122 x1.64, teto medido CO=100 0.229) janela_vazia=%d janela_de_uma=%d jr=%.3f teto=0.60 (palco 0.729 x0.82) ms=%.0f" % [
				vivas, pares_tot, pares_iguais, fm, janela_vazia, janela_de_uma, jr,
				float(h.get("ms", -1.0))])


## 35 — o §3.3 e a queixa do dono: "vc ve a planta crescendo na frente e depois quando volta ela ta
## pequena ou sumiu". O braço colhe `COLHEITAS_REBROTE` plantas **adultas** pela porta que já existe —
## `colher(x, z, quem)`, com a fonte lida por nome (`COLHER_SRC_SONDA`) e nunca re-digitada — envelhece
## o campo até `REBROTE_PASSOS + folga` de períodos e cobra a memória: ao menos uma colhida renascendo
## da **mesma** espécie em estágio ≥ 1 (o estado guardou o estágio, não o zero), `rebrotes_estagio0 == 0`
## — o piso `maxi(1, st)` é a promessa do estado, e a régua cobra que ela exista — e o prazo cumprido.
func _test_rebrote_nao_volta_pequeno() -> bool:
	if not _session_ok():
		return _check(false, "rebrote nao volta pequeno", _signature("sessao ausente"))
	var h: Dictionary = _campo("rebrote")
	if h.is_empty():
		return _check(false, "rebrote nao volta pequeno", _signature("campo rebrote ausente"))
	var veg: Variant = h["veg"]
	var chaves: Array[String] = ["rebrotes", "rebrotes_estagio0", "regen_pendentes", "regen_guardadas"]
	var st: Dictionary = veg.call("stats")
	if _keys_in(st, chaves) != 4 or not _has_method_in(veg, "colher"):
		return _check(false, "rebrote nao volta pequeno",
				_signature("chaves_regen=%d/4 colher=%s" % [
					_keys_in(st, chaves), str(_has_method_in(veg, "colher"))]))
	var nada: int = _nada()
	var src: int = _colher_src()
	var w: int = int(veg.call("grid_w"))
	var n: int = w * int(veg.call("grid_h"))
	var colhidas: int = 0
	var arr: Array = []
	# Duas passadas de propósito: primeiro as células em estágio 0 — o boot **nunca** planta estágio 0
	# (`_idade_do_boot` nasce no estágio ≥ 1), então colher uma de lá prova que o espalhamento colocou
	# plantas de verdade no campo, e é exatamente essa a população que o mutante do rebrote (sem o
	# `maxi(1, rst)`) devolveria em estágio 0 — sem elas, a checagem `rebrotes_estagio0 == 0` passaria
	# pelo motivo errado. Só depois a segunda passada completa a cota com estágio ≥ 1, a condição que o
	# runner da 33 usava.
	for i: int in n:
		if colhidas >= COLHEITAS_REBROTE:
			break
		var sp: int = int(veg.call("species_at", i))
		if sp == nada or int(veg.call("stage_at", i)) != 0:
			continue
		if int(veg.call("colher", i % w, i / w, src)) != nada:
			colhidas += 1
			arr.append([i, sp])
	for i: int in n:
		if colhidas >= COLHEITAS_REBROTE:
			break
		var sp: int = int(veg.call("species_at", i))
		if sp == nada or int(veg.call("stage_at", i)) < 1:
			continue
		if int(veg.call("colher", i % w, i / w, src)) != nada:
			colhidas += 1
			arr.append([i, sp])
	var alvo: int = int(h.get("alvo", 0))
	var passos: int = 0
	for k: int in alvo:
		veg.call("step", 0.05)
		passos += 1
	var rebrouted: int = 0
	for par: Variant in arr:
		var i2: int = int(par[0])
		if int(veg.call("species_at", i2)) == int(par[1]) and int(veg.call("stage_at", i2)) >= 1:
			rebrouted += 1
	var st2: Dictionary = veg.call("stats")
	return _check(colhidas > 0 and rebrouted >= 1
			and int(st2.get("rebrotes_estagio0", -1)) == 0 and passos >= alvo and alvo > 0,
			"rebrote nao volta pequeno",
			"colhidas=%d/%d rebrouted=%d rebrotes=%d estagio0=%d guardadas=%d pendentes=%d passos=%d alvo=%d espera=%d folga=%d ms=%.0f" % [
				colhidas, COLHEITAS_REBROTE, rebrouted, int(st2.get("rebrotes", -1)),
				int(st2.get("rebrotes_estagio0", -1)), int(st2.get("regen_guardadas", -1)),
				int(st2.get("regen_pendentes", -1)), passos, alvo,
				int(h.get("espera", -1)), int(h.get("folga", -1)), float(h.get("ms", -1.0))])


# ------------------------------------------------- 34 §3.4: quantia e colheita

## A lavra de **cada** id quebrável devolve a quantia que `quantia_de` lê da tabela, e o literal
## cravado do chamador antigo sai do corpo do jogador. O palco é o mundo real da sessão: um bloco de
## cada id posto numa coluna própria e lavrado pelo `_mine_target` do jogador — não por um atalho do
## gate. A faixa é a do bloco **quebrado** (grama solta terra na faixa dela, folha solta fibra na
## dela), e a quantia é sorteada, então a checagem confere o intervalo lido, nunca um número cravado.
## Uma checagem só: a guarda de sessão e a veredito final são a mesma linha de censo.
func _test_quantia_sai_da_tabela() -> bool:
	if not _session_ok() or _main.player == null or _main.player.inv == null:
		return _check(false, "quantia sai da tabela", "sessao ou inventario ausente")
	var p: Player = _main.player
	var ok_literal: bool = (not _cor_do_script("res://src/entities/player.gd")
			.contains("inv.add(drop, 1)"))
	var ok_sorteio: bool = true
	var total_ids: int = 0
	var ok_ids: int = 0
	var soma: int = 0
	var sem_drop: int = 0
	var detalhe: String = ""
	var item0: int = p.inv.item_count()
	for b: int in range(BlockDefs.COUNT):
		if not BlockDefs.is_solid(b) or BlockDefs.hardness(b) <= 0.0:
			continue
		if BlockDefs.drop_of(b) == AIR:
			sem_drop += 1
			continue
		total_ids += 1
		var faixa := BlockDefs.quantia_de(b)
		var sorteio := BlockDefs.sorteia_quantia(b)
		ok_sorteio = ok_sorteio and sorteio >= faixa.x and sorteio <= faixa.y
		var pos := Vector3i(
			8 + (b & 15) * 6,
			mini(_world.gen.surface_height(8 + (b & 15) * 6, 8 + (b >> 4) * 6) + 1,
				VoxelConfig.CHUNK_SIZE_Y - 2),
			8 + (b >> 4) * 6)
		var posto: bool = _world.set_block(pos, b)
		var drop: int = BlockDefs.drop_of(b)
		var antes: int = p.inv.count_of(drop)
		var itens0: int = p.inv.item_count()
		p.target_voxel = pos
		p._mine_target()
		var got: int = p.inv.count_of(drop) - antes
		var lavrou: bool = _world.get_block(pos) == AIR
		soma += got
		if posto and lavrou and got >= faixa.x and got <= faixa.y \
				and p.inv.item_count() == itens0 + got:
			ok_ids += 1
		else:
			detalhe += " %d:posto=%s lavrou=%s got=%d faixa=%s" % [
				b, str(posto), str(lavrou), got, str(faixa)]
	return _check(ok_ids == total_ids and total_ids > 0 and ok_literal and ok_sorteio
			and p.inv.item_count() == item0 + soma,
			"quantia sai da tabela",
			"ids=%d/%d literal_fora=%s sorteio=%s pilha=%d->%d soma=%d sem_drop=%d%s" % [
				ok_ids, total_ids, str(not ok_literal), str(ok_sorteio),
				item0, p.inv.item_count(), soma, sem_drop, detalhe])


## A porta da colheita: a leitura `planta_no_pe` âncora a planta no chão que ela pisa (a mira para no
## `ground_at` dela), e as três espécies altas da pauta (junco/musso/taipa) devolvem FIBRA com quantia
## `estagio + 1` — a idade precifica a colheita (§4.4). A porta do jogador mata a planta e paga o
## inventário na mesma chamada. A guarda de contrato vem **antes** de qualquer chamada dinâmica: o
## runner não aborta num teste falso (`_run` continua após um `false`), e um método ausente viraria
## SCRIPT ERROR em silêncio em vez de vermelho por nome.
func _test_planta_quebra_e_droppa() -> bool:
	var alvos: Dictionary = {
		_int_do(VEG_PATH, "V_JUNCO"): "junco",
		_int_do(VEG_PATH, "V_MUSSO"): "musso",
		_int_do(VEG_PATH, "V_TAIPA"): "taipa"}
	var novos: Array[String] = ["planta_no_pe", "material_da_colheita", "quantia_da_colheita"]
	var v: Variant = _main.vegetation if _session_ok() else null
	var p: Player = _main.player if _session_ok() else null
	if not (v != null and _names_in(v, novos) == novos.size()
			and p != null and p.inv != null and p.has_method("_colher_alvo")):
		return _check(false, "planta quebra e droppa",
				"peca ausente: contrato da colheita incompleto")
	var nada: int = _nada()
	var fibra: int = BlockDefs.Block.FIBRA
	var w: int = int(v.call("grid_w"))
	var achados: Dictionary = {}
	for z: int in range(int(v.call("grid_h"))):
		for x: int in range(w):
			var i: int = x + z * w
			var sp: int = int(v.call("species_at", i))
			if alvos.has(sp) and not achados.has(sp):
				achados[sp] = Vector2i(x, z)
	var ok_tudo: bool = achados.size() == alvos.size()
	var detalhe: String = ""
	for sp: int in achados:
		var px: int = (achados[sp] as Vector2i).x
		var pz: int = (achados[sp] as Vector2i).y
		var idx: int = px + pz * w
		var pe: Vector2i = v.call("planta_no_pe", px, pz)
		var g: int = int(v.call("ground_at", idx))
		var ancorada: Vector2i = v.call("planta_no_pe", px, pz, g)
		var errada: Vector2i = v.call("planta_no_pe", px, pz, g + 64)
		var mat: int = int(v.call("material_da_colheita", int(pe.x)))
		var q: int = int(v.call("quantia_da_colheita", int(pe.y)))
		p.target_voxel = Vector3i(px, g, pz)
		var fibra_antes: int = p.inv.count_of(fibra)
		var colheu: bool = p.call("_colher_alvo")
		var morreu: bool = int(v.call("species_at", idx)) == nada
		var pagou: bool = p.inv.count_of(fibra) == fibra_antes + q
		var ok_sp: bool = int(pe.x) == sp and int(pe.y) >= 0 and ancorada == pe \
				and int(errada.x) == nada and mat == fibra and q == int(pe.y) + 1 \
				and q <= BlockDefs.stack_max(mat) and colheu and morreu and pagou
		ok_tudo = ok_tudo and ok_sp
		if not ok_sp:
			detalhe += " %s:pe=%s anc=%s err=%s mat=%d q=%d colheu=%s morreu=%s pagou=%s" % [
				_sp_nome(sp), str(pe), str(ancorada), str(errada), mat, q,
				str(colheu), str(morreu), str(pagou)]
	return _check(ok_tudo, "planta quebra e droppa",
			"achados=%d/%d%s" % [achados.size(), alvos.size(), detalhe])


## §3.5 (com a emenda do dono de 2026-12-04): **planta terrestre** alta tem ocupância macia consultada
## pelo `voxel_body` no eixo horizontal. A régua compara a tabela física com a que o desenhador pinta —
## na taipa, a altura que o jogador vê é a que freia; no junco e no nenufar as duas grandezas **divergem
## de propósito** (`ALTURA_FISICA` 0,0 contra `ALTURA` desenhada 1,10), porque corpo ali é o que ele
## recusou, e quem confere essa metade é a checagem 39, não esta —, dirige um `VoxelBody` real contra uma
## coluna alta com vizinha livre e espera bloqueio sem aproximação, colhe pela porta já gateada e espera o
## mesmo corpo atravessar. O lote de µs é a medição que a pauta cobra para não reabrir o braço. Toda
## leitura de peça nova é dinâmica (`has_method`/`get`/`call`): o vermelho desta checagem tem de ser "peça
## ausente", nunca SCRIPT ERROR no meio do runner (#254).
func _test_planta_alta_colide() -> bool:
	var v: Variant = _main.vegetation if _session_ok() else null
	var mundo_ok: bool = _session_ok() \
			and _world.has_method("soft_ocupa") and _world.get("soft_ocupancia") is Callable
	if not (v != null and mundo_ok and _names_in(v, ["ocupa_a_caixa"]) == 1):
		return _check(false, "planta alta colide",
				"peca ausente: ocupancia macia incompleta")
	var alt_fis: Variant = _mapa(VEG_PATH).get("ALTURA_FISICA", null)
	var esc_fis: Variant = _mapa(VEG_PATH).get("ESCALA_POR_ESTAGIO", null)
	var alt_fx: Variant = _mapa(FX_PATH).get("ALTURA", null)
	var tinta: Variant = _mapa(FX_PATH).get("TINTA", null)
	var sp_count: int = _int_do(VEG_PATH, "SP_COUNT")
	var tabelas_ok: bool = alt_fis is Array and esc_fis is Array and alt_fx is Array \
			and tinta is Array and sp_count == (alt_fis as Array).size() \
			and (esc_fis as Array).size() == (tinta as Array).size() \
			and is_equal_approx(float((alt_fis as Array)[8]), 2.00)
	if tabelas_ok:
		for k: int in (esc_fis as Array).size():
			tabelas_ok = tabelas_ok and is_equal_approx(
					float((esc_fis as Array)[k]), float((tinta as Array)[k]))
		# O espelhamento `ALTURA_FISICA == ALTURA` é exigido **só** de quem tem corpo. O junco é o
		# caso que a emenda do dono abriu: desenhado a 1,10 m e físico a 0,0, e um espelhamento
		# universal aqui reafirmaria a regra que a checagem 39 existe para derrubar.
		tabelas_ok = tabelas_ok and is_equal_approx(
				float((alt_fis as Array)[8]), float((alt_fx as Array)[8]))
	var w: int = int(v.call("grid_w"))
	var hg: int = int(v.call("grid_h"))
	var taipa: int = _int_do(VEG_PATH, "V_TAIPA")
	var nada: int = _nada()
	var step_up: float = 0.62
	var achou: bool = false
	var p_col := Vector2i(-1, -1)
	var a_col := Vector2i(-1, -1)
	var g_p: int = -1
	var h_planta: float = 0.0
	for z: int in range(hg):
		if achou or not tabelas_ok:
			break
		for x: int in range(w):
			var i: int = x + z * w
			var sp: int = int(v.call("species_at", i))
			# Só a taipa tem corpo depois da emenda do dono, então a candidata é ela — buscar o junco
			# aqui seria perguntar a um zero se ele freia.
			if sp != taipa:
				continue
			var st: int = clampi(int(v.call("stage_at", i)), 0, (esc_fis as Array).size() - 1)
			var altura: float = float((alt_fis as Array)[sp]) * float((esc_fis as Array)[st])
			# A planta tem de passar do step_up (0,62 m): mais baixa que isso a caixa levantada
			# do passo automático já a limpa e o corpo passa por cima — não é este o caso.
			if altura <= step_up:
				continue
			var g: int = int(v.call("ground_at", i))
			# Sob copa o `_e_topo` desce abaixo do terreno (`62` colunas divergentes medidas na
			# pauta 33) — o corpo e a caixa macia têm de ler o mesmo piso nos dois lados, então
			# exigimos terreno aberto: o chão do campo é o do mundo.
			if g != _world.gen.surface_height(x, z):
				continue
			if _world.is_water_xyz(x, g + 1, z):
				continue
			for viz: Vector2i in [Vector2i(x + 1, z), Vector2i(x - 1, z),
					Vector2i(x, z + 1), Vector2i(x, z - 1)]:
				if not bool(v.call("in_bounds", viz.x, viz.y)):
					continue
				var j: int = viz.x + viz.y * w
				if int(v.call("species_at", j)) != nada:
					continue
				# O `_chao` do campo só é escrito no plantio (`_chao[i] = _e_topo`) e zera no
				# `_matar` — coluna sem planta vale 0 —, então o chão da vizinha tem de vir do
				# mundo (`surface_height`), que é o que também decide a água.
				var g_a: int = _world.gen.surface_height(viz.x, viz.y)
				if g_a != g or _world.is_water_xyz(viz.x, g_a + 1, viz.y):
					continue
				p_col = Vector2i(x, z)
				a_col = viz
				g_p = g
				h_planta = altura
				achou = true
				break
			if achou:
				break
	var ok_bloq: bool = false
	var ok_pass: bool = false
	var min_bloq: float = INF
	var min_pass: float = INF
	var colhida: int = -1
	var livre: bool = false
	var us_med: int = -1
	if achou:
		# O alvo é a altura do **centro** do corpo (pés + altura/2 = 0,9): medir contra os pés
		# fazia a distância vertical de 0,9 m dominar as duas réguas — o `min_pass=0.90` da
		# primeira corrida era o corpo parado em cima do alvo, não longe dele. A direção fica
		# horizontal: componente Y no `dir` zeraria o empurrão do eixo X/Z.
		var alvo := Vector3(float(p_col.x) + 0.5, float(g_p) + 1.9, float(p_col.y) + 0.5)
		var inicio := Vector3(float(a_col.x) + 0.5, float(g_p) + 1.0, float(a_col.y) + 0.5)
		var dir := Vector3(alvo.x - inicio.x, 0.0, alvo.z - inicio.z).normalized()
		var corpo := VoxelBody.new()
		corpo.setup(_world, inicio, Vector3(0.6, 1.8, 0.6))
		var bloqueou: bool = false
		for _k: int in 40:
			corpo.apply_gravity(0.05)
			corpo.velocity.x = dir.x * 2.0
			corpo.velocity.z = dir.z * 2.0
			corpo.move_and_collide(0.05)
			bloqueou = bloqueou or corpo.blocked_horizontal
			min_bloq = minf(min_bloq, (corpo.center() - alvo).length())
		ok_bloq = bloqueou and min_bloq > 0.35
		# O custo da consulta, medido com a planta viva e o corpo pressionado contra ela: é o
		# número que decide se a pauta reabre o braço da ocupância no corpo.
		var t0: int = Time.get_ticks_usec()
		for _k: int in 1000:
			_world.call("soft_ocupa", corpo.aabb())
		us_med = Time.get_ticks_usec() - t0
		colhida = int(v.call("colher", p_col.x, p_col.y, _int_do(VEG_PATH, "COLHER_SRC_JOGADOR")))
		livre = int(v.call("species_at", p_col.x + p_col.y * w)) == nada
		corpo.setup(_world, inicio, Vector3(0.6, 1.8, 0.6))
		corpo.velocity = Vector3.ZERO
		var travou: bool = false
		var chegou: bool = false
		for _k: int in 40:
			corpo.apply_gravity(0.05)
			corpo.velocity.x = dir.x * 2.0
			corpo.velocity.z = dir.z * 2.0
			corpo.move_and_collide(0.05)
			min_pass = minf(min_pass, (corpo.center() - alvo).length())
			# Atravessar a coluna é chegar ao centro dela; seguir adiante é outra pergunta
			# — o terreno além pode ter degrau ou outra planta alta, e `blocked_horizontal`
			# de lá não é defeito da ocupância macia desta coluna.
			if Vector2(corpo.center().x - alvo.x, corpo.center().z - alvo.z).length() < 0.10:
				chegou = true
				break
			travou = travou or corpo.blocked_horizontal
		ok_pass = livre and not travou and chegou and min_pass < 0.35
	var us_consulta: float = float(us_med) / 1000.0
	var ok_tudo: bool = tabelas_ok and achou and ok_bloq and ok_pass
	# O parêntese não é cosmético: `%` prende-se ao literal da direita antes do `+`, e o
	# desequilíbrio devolve a própria string de formato (a terceira corrida da 26 imprimiu
	# `%d` em vez de número pelo mesmo mecanismo).
	return _check(ok_tudo, "planta alta colide",
			("tabela=%s achou=%s altura=%.2f bloq=%s min_bloq=%.2f passou=%s min_pass=%.2f"
					+ " colhida=%d livre=%s us1000=%d us_consulta=%.3f")
					% [str(tabelas_ok), str(achou), h_planta, str(ok_bloq), min_bloq,
					str(ok_pass), min_pass, colhida, str(livre), us_med, us_consulta])


## A palavra do dono (2026-12-04): **"planta aquatica, nem deixe com colisao, isso serve mais pra
## terrestre"**. A perna 34 abriu a ocupância macia (§3.5) com duas espécies altas no corpo — o junco e a
## taipa — e o junco é um dos dois ripários da casa (`vegetation.gd:53-54`: beira *ou* água vizinha,
## umidade 150 a 255); plantá-lo em coluna alagada é a regra dele, então quem nada esbarra nele. A régua
## tem **três** dentes porque cada um falha por um motivo diferente:
##
## (a) **a tabela**: `ALTURA_FISICA` zera o junco **e** o nenufar e mantém a taipa em 2,00 m — o dente que
## fica vermelho antes do conserto, porque hoje o junco é `1.10`;
## (b) **a consulta**: toda coluna viva de ripária **pisan-do na água** tem de devolver falso na pergunta
## que o corpo faz — `world.soft_ocupa`, mesma caixa de 0,6 × 1,7 × 0,6 centrada no metro da coluna, com o
## `y` vindo de `base_y` para que o nenufar seja perguntado no plano d'água dele e não no `+1` do solo.
## É literalmente a chamada que o corpo usa (`voxel_body.gd:120-123`). Uma `VoxelBody` real caminha até o
## pé do primeiro ripário alagado e a travessia sai **impressa**, não asserida: o leito do rio é degrau,
## então um `blocked_horizontal` ali pode ser topografia e não planta — quem decide é a consulta.
##
## (c) **o controle**: a **mesma** caixa numa coluna de taipa **seca**, com a vizinha livre no mesmo
## piso exigido pela checagem 38, tem de freiar na consulta **e** manter o corpo a mais de 0,35 m do
## centro do pé. Sem este dente a checagem verdeceria por cegueira de instrumento — `soft_ocupancia`
## solto, `ALTURA_FISICA` zerada em tudo, ou os dois — que é exatamente a pena do #44 (`a testemunha
## vira constante`), e a distância é o que impede um degrau de terreno de ser lido como a planta.
##
## A amostra ripária tem de ser **> 0**: sem planta na água no mapa, não há o que ter atravessado, e o
## zero dos freios seria uma ausência contada como vitória. Toda leitura é dinâmica (#254).
func _test_planta_da_agua_nao_freia() -> bool:
	var v: Variant = _main.vegetation if _session_ok() else null
	var mundo_ok: bool = _session_ok() \
			and _world.has_method("soft_ocupa") and _world.get("soft_ocupancia") is Callable
	if not (v != null and mundo_ok and _names_in(v, ["ocupa_a_caixa"]) == 1):
		return _check(false, "planta da agua nao freia",
				"peca ausente: ocupancia macia incompleta")
	var alt_fis: Variant = _mapa(VEG_PATH).get("ALTURA_FISICA", null)
	var esc_fis: Variant = _mapa(VEG_PATH).get("ESCALA_POR_ESTAGIO", null)
	if not (alt_fis is Array and esc_fis is Array):
		return _check(false, "planta da agua nao freia",
				"peca ausente: ALTURA_FISICA/ESCALA_POR_ESTAGIO nao sao Array em vegetation.gd")
	var w: int = int(v.call("grid_w"))
	var hg: int = int(v.call("grid_h"))
	var riparias: Array[int] = [_int_do(VEG_PATH, "V_JUNCO"), _int_do(VEG_PATH, "V_NENUFAR")]
	var taipa: int = _int_do(VEG_PATH, "V_TAIPA")
	# (a) a tabela: as duas ripárias sem corpo, a terrestre com o metro dela.
	var ok_tab: bool = true
	for k: int in riparias:
		ok_tab = ok_tab and is_equal_approx(float((alt_fis as Array)[k]), 0.0)
	ok_tab = ok_tab and is_equal_approx(float((alt_fis as Array)[taipa]), 2.00)
	# (b) a consulta: caixa de corpo no metro da coluna, `y` pelo carimbo do campo.
	var amostras: int = 0
	var freios: int = 0
	var sp_lido: int = -1
	var alt_lida: float = 0.0
	var col_agua := Vector2i(-1, -1)
	var base_agua: float = 0.0
	for z: int in range(hg):
		for x: int in range(w):
			var i: int = x + z * w
			var sp: int = int(v.call("species_at", i))
			if not riparias.has(sp):
				continue
			var g: int = int(v.call("ground_at", i))
			if not _world.is_water_xyz(x, g + 1, z):
				continue
			amostras += 1
			var base: float = float(v.call("base_y", i))
			var box := AABB(Vector3(float(x) + 0.2, base + 0.05, float(z) + 0.2),
					Vector3(0.6, 1.7, 0.6))
			if bool(_world.call("soft_ocupa", box)):
				freios += 1
			# A testemunha da travessia precisa existir na corrida **verde** também: o primeiro
			# ripário alagado é carimbado na amostra, não no freio — freio zero sem carimbo não
			# teria corpo nenhum caminhando, e o dente (b) viraria ausência contada como vitória.
			if col_agua.x < 0:
				col_agua = Vector2i(x, z)
				base_agua = base
				sp_lido = sp
				alt_lida = float((alt_fis as Array)[sp])
	var ok_agua: bool = amostras > 0 and freios == 0
	# Impresso, não asserido: o leito do rio é degrau, então `blocked_horizontal` ali pode ser
	# topografia e não planta. Quem decide o dente é a consulta de cima.
	var travou_agua: bool = false
	var chegou_agua: bool = false
	if col_agua.x >= 0:
		var corpo_agua := VoxelBody.new()
		corpo_agua.setup(_world, Vector3(float(col_agua.x) + 0.5, base_agua + 1.0,
				float(col_agua.y) + 2.5), Vector3(0.6, 1.8, 0.6))
		var alvo_agua := Vector3(float(col_agua.x) + 0.5, base_agua + 0.9, float(col_agua.y) + 0.5)
		var min_agua: float = INF
		for _k: int in 60:
			corpo_agua.apply_gravity(0.05)
			corpo_agua.velocity.z = -2.0
			corpo_agua.move_and_collide(0.05)
			travou_agua = travou_agua or corpo_agua.blocked_horizontal
			min_agua = minf(min_agua, Vector2(corpo_agua.center().x - alvo_agua.x,
					corpo_agua.center().z - alvo_agua.z).length())
		chegou_agua = min_agua < 0.35
	# (c) o controle: taipa seca **com a vizinha livre da checagem 38**, mesma caixa, tem de freiar na
	# consulta e segurar o corpo a mais de 0,35 m do pé. Exigir o freio **antes** de escolher o palco é
	# o que impede o degrau de terreno de ser lido como a planta (#44).
	var controle: bool = false
	var freio_controle: bool = false
	var corpo_bloqueou: bool = false
	var min_bloq: float = INF
	var nada: int = _nada()
	for z: int in range(hg):
		if controle:
			break
		for x: int in range(w):
			var i: int = x + z * w
			if int(v.call("species_at", i)) != taipa:
				continue
			var g: int = int(v.call("ground_at", i))
			if g != _world.gen.surface_height(x, z):
				continue
			if _world.is_water_xyz(x, g + 1, z):
				continue
			var base: float = float(v.call("base_y", i))
			var box := AABB(Vector3(float(x) + 0.2, base + 0.05, float(z) + 0.2),
					Vector3(0.6, 1.7, 0.6))
			if not bool(_world.call("soft_ocupa", box)):
				continue
			freio_controle = true
			for viz: Vector2i in [Vector2i(x + 1, z), Vector2i(x - 1, z),
					Vector2i(x, z + 1), Vector2i(x, z - 1)]:
				if not bool(v.call("in_bounds", viz.x, viz.y)):
					continue
				var j: int = viz.x + viz.y * w
				if int(v.call("species_at", j)) != nada:
					continue
				var g_a: int = _world.gen.surface_height(viz.x, viz.y)
				if g_a != g or _world.is_water_xyz(viz.x, g_a + 1, viz.y):
					continue
				var corpo := VoxelBody.new()
				corpo.setup(_world, Vector3(float(viz.x) + 0.5, float(g) + 1.0, float(viz.y) + 0.5),
						Vector3(0.6, 1.8, 0.6))
				var alvo := Vector3(float(x) + 0.5, float(g) + 1.9, float(z) + 0.5)
				var dir := Vector3(alvo.x - corpo.center().x, 0.0, alvo.z - corpo.center().z).normalized()
				for _k: int in 40:
					corpo.apply_gravity(0.05)
					corpo.velocity.x = dir.x * 2.0
					corpo.velocity.z = dir.z * 2.0
					corpo.move_and_collide(0.05)
					corpo_bloqueou = corpo_bloqueou or corpo.blocked_horizontal
					min_bloq = minf(min_bloq, (corpo.center() - alvo).length())
				controle = true
				break
	var ok_corpo: bool = controle and corpo_bloqueou and min_bloq > 0.35
	return _check(ok_tab and ok_agua and ok_corpo, "planta da agua nao freia",
			("tabela=%s riparias=%d freios=%d sp_riparia=%d alt_riparia=%.2f travou_agua=%s"
					+ " chegou_agua=%s controle=%s freio_taipa=%s min_bloq=%.2f")
					% [str(ok_tab), amostras, freios, sp_lido, alt_lida, str(travou_agua),
							str(chegou_agua), str(controle), str(freio_controle), min_bloq])


## §7 item 8, no literal dele: `drops nao movem a malha nem o mundo` — `triangles` intacto na
## janela, `canais=3`; o `REF_BODY_SHA` do item é testemunha do **bake-off** (bateria), não do
## runner — aqui o equivalente runner-level é a janela de `world.edits`. Dois braços, cada um
## nomeando quem pode escrever: a **colheita** de plantas (o caminho inteiro do drop de flora,
## `_colher_alvo` → `colher` + `inv.add`) escreve **zero** edições, zero fila de malha e o
## triângulo do mundo não se move; a **lavra** de um bloco escreve **exatamente uma** edição —
## a do próprio mine (`_mine_target`) — porque o drop (a quantia do registro) entra no
## inventário e não no mundo. Uma segunda edição na janela da lavra seria o drop escrevendo
## terreno, que é exatamente o que o item recusa.
func _test_drops_nao_movem_a_malha_nem_o_mundo() -> bool:
	var v: Variant = _main.vegetation if _session_ok() else null
	var p: Player = _main.player if _session_ok() else null
	if not (v != null and p != null and p.inv != null and p.has_method("_colher_alvo")):
		return _check(false, "drops nao movem a malha nem o mundo",
				"peca ausente: jogador ou campo ausente na sessao")
	var fibra: int = BlockDefs.Block.FIBRA
	var nada: int = _nada()
	var w: int = int(v.call("grid_w"))

	# --- braço 1: colher plantas pelo caminho do jogador (o drop de flora inteiro) ---
	var e0: int = _world.edits.size()
	var m0: int = _world.pending_meshes()
	var t0: int = _world.triangle_count()
	var fibra0: int = p.inv.count_of(fibra)
	var colhidas: int = 0
	var mortas: int = 0
	for k: int in 2:
		var i: int = _coluna_viva(v, k)
		if i < 0:
			continue
		var px: int = i % w
		var pz: int = i / w
		var g: int = int(v.call("ground_at", i))
		p.target_voxel = Vector3i(px, g, pz)
		if bool(p.call("_colher_alvo")):
			colhidas += 1
			if int(v.call("species_at", i)) == nada:
				mortas += 1
	var e1: int = _world.edits.size()
	var m1: int = _world.pending_meshes()
	var t1: int = _world.triangle_count()
	var fibra1: int = p.inv.count_of(fibra)
	# `t0 > 0` é a guarda do instrumento: triângulo zero significaria mundo sem malha, e a
	# igualdade não provava nada. A fila de malha é lida junto porque um remesh no meio da
	# janela poderia mover o triângulo sem escrever edição nenhuma — a janela é das duas.
	var ok_colheita: bool = colhidas > 0 and mortas == colhidas and fibra1 > fibra0 \
			and e1 == e0 and m1 == m0 and t1 == t0 and t0 > 0

	# --- braço 2: lavrar UM bloco pelo caminho real (mira nos pés, segurar break) — a
	# janela passa a admitir a edição do mine, e só ela: o drop da quantia vai para o
	# inventário e não escreve o mundo. O bloco é o que a mira achar, lido do registro.
	var e2: int = _world.edits.size()
	var mine0: int = int(_main.stats["mined"])
	p.pitch = -0.9
	p.update_local(1.0 / 60.0)
	p.update_local(1.0 / 60.0)
	if not p.target_valid:
		return _check(false, "drops nao movem a malha nem o mundo",
				("colheita ok=%s (%d plantas, fibra %d->%d, edits %d->%d, fila %d->%d, tri %d->%d)"
						+ " mas a mira nos pes nao achou bloco")
						% [str(ok_colheita), colhidas, fibra0, fibra1, e0, e1, m0, m1, t0, t1])
	var tgt: Vector3i = p.target_voxel
	var was: int = _world.get_block(tgt)
	var drop: int = BlockDefs.drop_of(was)
	var drop0: int = p.inv.count_of(drop)
	var alvo0: Vector2i = v.call("planta_no_pe", tgt.x, tgt.z, tgt.y)
	if alvo0.x != nada:
		# a planta no pé da mira morre na lavra (ramo novo da §3.4 intercepta primeiro);
		# colher antes para a janela medir a lavra pura — planta morta não escreve edição.
		p.target_voxel = tgt
		p.call("_colher_alvo")
	Input.action_press("break_block")
	var passos: int = 0
	while int(_main.stats["mined"]) == mine0 and passos < 400:
		p.update_local(1.0 / 60.0)
		passos += 1
	Input.action_release("break_block")
	var minerou: bool = int(_main.stats["mined"]) == mine0 + 1
	var ar: bool = _world.get_block(tgt) == BlockDefs.Block.AIR
	var got: int = p.inv.count_of(drop) - drop0
	var faixa := BlockDefs.quantia_de(was)
	var delta: int = _world.edits.size() - e2
	# O drop do inventário ser 0 é o caso honesto do registro (folha pode soltar 0..1):
	# a cláusula de faixa lê `quantia_de` do bloco quebrado, e o que a janela recusa é a
	# SEGUNDA edição — a lavra escreve uma, o drop não escreve nenhuma.
	var ok_lavra: bool = minerou and ar and delta == 1 and got >= faixa.x and got <= faixa.y
	return _check(ok_colheita and ok_lavra and AetherField.Channel.COUNT == 3,
			"drops nao movem a malha nem o mundo",
			("colheita=%d/%d fibra=%d->%d edits=%d->%d fila=%d->%d tri=%d->%d"
					+ " | lavra bloco=%d drop=%d faixa=%s got=%d passos=%d edits_lavra=+%d ar=%s"
					+ " canais=%d")
					% [colhidas, mortas, fibra0, fibra1, e0, e1, m0, m1, t0, t1,
					was, drop, str(faixa), got, passos, delta, str(ar),
					AetherField.Channel.COUNT])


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
	elif nome == "load":
		# O palco da checagem 24 é um campo **novo** (tick 0) porque a checagem corre nele as duas linhas do
		# load do jogo — `clear()` e `plantar_boot(int(d.get("tick", 0)))` — e um palco já carimbado não
		# distingue "o carimbo sobreviveu" de "o carimbo nunca saiu do boot".
		out = _novo_campo("load", true, 0, 0)
	elif nome == "load_jovem":
		# A outra ponta do par: mesmo caminho, outro tempo de mundo. `_idade_do_boot` **limita** pelo tick e
		# nunca o levanta, então um mundo de `tick = 0` já nasce adulto (`idade=[150..6995]`, linha `novo
		# (tick 0)` da checagem 14) — sem o par não há como ver se o tick do disco chegou na planta.
		out = _novo_campo("load_jovem", true, 0, 0)
	elif nome == "manchado":
		# O palco das checagens 32–34: campo vivo envelhecido pelos passos de `PASSOS_MANCHA`, com boot de
		# mundo novo. A forma (baldes, mistura, corpos) é lida depois, e a folga de passos é do campo, não
		# da checagem — as três leem o mesmo, memoizado.
		out = _novo_campo("manchado", true, PASSOS_MANCHA)
		if not out.is_empty():
			out["alvo"] = PASSOS_MANCHA
	elif nome == "rebrote":
		# O palco da checagem 35: boot e **zero** passos, porque a colheita precisa de plantas adultas
		# (`tick 0` já carimba `idade=[150..6995]`, estágio ≥ 1) e o rebrote precisa de um contador de
		# passos que comece **depois** da colheita. O alvo é o mesmo período da checagem 11: o rebrote só
		# nasce quando o passo sorteia a coluna colhida, e idade parada não é prazo cumprido.
		var rebrote: int = _int_do(VEG_PATH, "REBROTE_PASSOS")
		if rebrote > 0:
			var colunas_r: int = VoxelConfig.world_size_x() * VoxelConfig.world_size_z()
			var periodo_r: int = maxi(1, colunas_r / maxi(1, _int_do(VEG_PATH, "AMOSTRAS_POR_PASSO")))
			var alvo_r: int = rebrote + periodo_r * FOLGA_PERIODOS
			out = _novo_campo("rebrote", true, 0)
			if not out.is_empty():
				out["alvo"] = alvo_r
				out["espera"] = rebrote
				out["folga"] = periodo_r * FOLGA_PERIODOS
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
	var com_idade: int = 0
	var mais_jovem: int = -1
	var mais_velha: int = -1
	for i: int in n:
		if int(veg.call("species_at", i)) > nada:
			var k: int = int(veg.call("age_at", i))
			vivas += 1
			if k > 0:
				com_idade += 1
			if mais_jovem < 0 or k < mais_jovem:
				mais_jovem = k
			if mais_velha < 0 or k > mais_velha:
				mais_velha = k
	return {"vivas": vivas, "com_idade": com_idade, "min": mais_jovem, "max": mais_velha}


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


## Os portadores por coluna, colhidos **uma vez** e servindo às checagens 15, 26 e 27. É a mesma varredura de
## `sonda()` que a checagem 15 já pagava sozinha — 16 384 leituras de ambiente, `ms=1431` medido no
## `_gate33_fx_verde.log` — e três checagens varrerem o banco separadamente seria cobrar o instrumento três
## vezes pelo mesmo mapa. O `ms` impresso na 15 continua sendo o da colheita real, não o de uma leitura de
## cache, justamente porque a colheita é memoizada antes da primeira asserção.
##
## O que sai por coluna é o que as duas checagens novas julgam **sem** chamar `sonda()` de novo: `banda`
## (`-2` = nunca sondada, para ausência não virar zero — a pena do **#44** em vetor), `lamina`, `chao`,
## `solo`, `copa`, `sombra`, `molhada` e as duas testemunhas do caso 3 de `COPA_OK` (passou / recusou por
## copa). A sonda **não** marca bucket de recusa (folio do estado), então o censo de recusas da checagem 5 não
## se move com esta colheita — que é o que permite rodá-la 16 384 vezes num passo de teste.
func _portadores() -> Dictionary:
	if _port_colhido.has("banda"):
		return _port_colhido
	var h: Dictionary = _campo("vida")
	if h.is_empty():
		return {}
	var veg: Variant = h["veg"]
	var w: VoxelWorld = h["world"]
	if not _has_method_in(veg, "sonda"):
		return {}
	var sp_count: int = _int_do(VEG_PATH, "SP_COUNT")
	var gw: int = int(veg.call("grid_w"))
	var gh: int = int(veg.call("grid_h"))
	if sp_count < 2 or gw <= 0 or gh <= 0:
		return {}
	var n: int = gw * gh
	var passa: Array = []
	var vence: Array = []
	var comido: Array = []
	for k: int in sp_count:
		passa.append(0)
		vence.append(0)
		comido.append({})
	var banda := PackedInt32Array()
	var lamina := PackedInt32Array()
	var chao := PackedInt32Array()
	var solo := PackedInt32Array()
	var copa := PackedByteArray()
	var sombra := PackedByteArray()
	var molhada := PackedByteArray()
	var caso3_passa := PackedByteArray()
	var caso3_copa := PackedByteArray()
	banda.resize(n)
	banda.fill(-2)
	lamina.resize(n)
	lamina.fill(-1)
	chao.resize(n)
	chao.fill(-1)
	solo.resize(n)
	solo.fill(-1)
	copa.resize(n)
	sombra.resize(n)
	molhada.resize(n)
	caso3_passa.resize(n)
	caso3_copa.resize(n)
	var caso3: Array = []
	var copa_ok := _vetor_int_do(VEG_PATH, "COPA_OK")
	for sp: int in copa_ok.size():
		if int(copa_ok[sp]) == 3:
			caso3.append(sp)
	# O "solo de capim" do §7 da pauta 33 é a **máscara** `SOLO_OK[V_CAPIM]`, não o bloco GRASS: é o
	# predicado que o estado usa para o capim, lido da tabela. As duas contagens saem no log porque a
	# diferença entre elas (grama no topo × solo que o capim aceita) é exatamente o que fez o #251 ter dois
	# números em vez de um.
	var capim: int = _int_do(VEG_PATH, "V_CAPIM")
	var solo_ok := _vetor_int_do(VEG_PATH, "SOLO_OK")
	var mascara_capim: int = int(solo_ok[capim]) if capim >= 0 and capim < solo_ok.size() else 0
	var rec_copa_nome: String = _motivo_nome(_int_do(VEG_PATH, "REC_COPA"))
	var colunas: int = 0
	var sem_campo: int = 0
	var t0: int = Time.get_ticks_usec()
	for z: int in gh:
		for x: int in gw:
			var i: int = x + z * gw
			var s: Dictionary = veg.call("sonda", x, z)
			if s.is_empty():
				continue
			colunas += 1
			banda[i] = int(s.get("banda", -2))
			lamina[i] = int(s.get("lamina", -1))
			chao[i] = int(s.get("chao", -1))
			solo[i] = int(s.get("solo", -1))
			copa[i] = 1 if bool(s.get("copa", false)) else 0
			sombra[i] = 1 if bool(s.get("sombra", false)) else 0
			molhada[i] = 1 if bool(s.get("molhada", false)) else 0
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
			for sp3: int in caso3:
				var r: String = String(recusas.get(_sp_nome(sp3), "?"))
				if r == "":
					caso3_passa[i] = 1
				elif r == rec_copa_nome:
					caso3_copa[i] = 1
	var ms: float = float(Time.get_ticks_usec() - t0) / 1000.0
	var n_banda: int = 0
	var n_l1: int = 0
	var n_l1_dentro: int = 0
	var n_l1_fora: int = 0
	var n_copa: int = 0
	var n_sombra: int = 0
	var n_sombra_seca: int = 0
	var n_sombra_solo_capim: int = 0
	var n_sombra_topo_vizinho: int = 0
	var n_caso3_passa: int = 0
	var n_caso3_recusa_com_sombra: int = 0
	for i: int in n:
		if banda[i] >= 0:
			n_banda += 1
		if lamina[i] == 1:
			n_l1 += 1
			if banda[i] >= 0:
				n_l1_dentro += 1
			else:
				n_l1_fora += 1
		if copa[i] == 1:
			n_copa += 1
		if sombra[i] == 1:
			n_sombra += 1
			if molhada[i] == 0 and solo[i] == BlockDefs.Block.GRASS:
				n_sombra_seca += 1
		# O par do §7 é contado **fora** do ramo `sombra`: a pergunta do instrumento é "o topo do vizinho é
		# folha?", e uma coluna pode ter o vizinho-folha sem ter nada na janela de cinco acima do próprio
		# chão. Contar dentro do ramo daria um subconjunto com a letra do número velho.
		if molhada[i] == 0 and mascara_capim != 0 and (mascara_capim & (1 << solo[i])) != 0:
			if sombra[i] == 1:
				n_sombra_solo_capim += 1
			var tx: int = i % gw
			var tz: int = i / gw
			if _sombra_no_topo_do_vizinho(w, tx, tz):
				n_sombra_topo_vizinho += 1
		if caso3_passa[i] == 1:
			n_caso3_passa += 1
		if caso3_copa[i] == 1 and sombra[i] == 1:
			n_caso3_recusa_com_sombra += 1
	_port_colhido = {
		"colunas": colunas, "sem_vence": sem_campo, "ms": ms,
		"passa": passa, "vence": vence, "comido": comido,
		"banda": banda, "lamina": lamina, "chao": chao, "solo": solo,
		"copa": copa, "sombra": sombra, "molhada": molhada,
		"caso3_passa": caso3_passa, "caso3_copa": caso3_copa,
		"n_banda": n_banda, "n_lamina1": n_l1, "n_lamina1_dentro": n_l1_dentro,
		"n_lamina1_fora": n_l1_fora, "n_copa": n_copa, "n_sombra": n_sombra,
		"n_sombra_seca_grama": n_sombra_seca, "n_sombra_solo_capim": n_sombra_solo_capim,
		"n_sombra_topo_do_vizinho": n_sombra_topo_vizinho,
		"n_caso3_passa": n_caso3_passa,
		"n_caso3_recusa_copa_com_sombra": n_caso3_recusa_com_sombra,
		"gw": gw, "gh": gh, "sp_count": sp_count,
	}
	return _port_colhido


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


## Os onze nomes do gaveteiro, lidos do `ASSET` do desenhador **por índice de espécie** — o mesmo índice
## que o nó usa em `_malha(sp)`. Os dois ramos (packed e `Array`) existem porque `(x as Array)` sobre um
## `PackedStringArray` devolve null em silêncio: é a testemunha-constante do **#44**, a régua que passa
## porque a leitura nunca aconteceu.
func _nomes_do_gaveteiro() -> PackedStringArray:
	var out := PackedStringArray()
	var v = _mapa(FX_PATH).get("ASSET", null)
	if v is PackedStringArray:
		return v as PackedStringArray
	if v is Array:
		for a: Variant in (v as Array):
			out.append(String(a))
	return out


## Uma constante-array lida como `Array` de int, com os dois ramos de cast pelas mesmas razões de cima. É
## por ela que o gate lê `TETOS`, `ESP_DECEN` e `COPA_OK` sem assumir o tipo que o arquivo usa hoje.
func _vetor_int_do(path: String, nome: String) -> Array:
	return _vetor_de(_mapa(path).get(nome, null))


func _vetor_float_do(path: String, nome: String) -> Array:
	return _vetor_de_float(_mapa(path).get(nome, null))


func _vetor_de(v: Variant) -> Array:
	var out: Array = []
	if v is Array:
		for a: Variant in (v as Array):
			out.append(int(a))
	elif v is PackedInt32Array:
		for a: int in (v as PackedInt32Array):
			out.append(a)
	return out


func _vetor_de_float(v: Variant) -> Array:
	var out: Array = []
	if v is Array:
		for a: Variant in (v as Array):
			out.append(float(a))
	elif v is PackedFloat64Array:
		for a: float in (v as PackedFloat64Array):
			out.append(a)
	elif v is PackedFloat32Array:
		for a: float in (v as PackedFloat32Array):
			out.append(a)
	return out


## O git dentro do processo, no formato da casa (`-C` na raiz do projeto, stdout capturado). Precedente:
## `tests/wolf_multiseed_census_test.gd:112` e `tests/hot_budget_test.gd:133`, ambos do elo P0/P1.
func _git(args: PackedStringArray, saida: Array[String]) -> int:
	var argv := PackedStringArray(["-C", ProjectSettings.globalize_path("res://")])
	argv.append_array(args)
	return OS.execute("git", argv, saida, true)


## `OS.execute` entrega o stdout inteiro em **um** elemento com as linhas separadas por `\n` (medido no HOT
## e repetido na sonda desta perna: `GIT rc=0 elementos=1 linhas=22`), então `saida.size()` não é o número
## de respostas do comando — é a armadilha que faria a checagem 17 contar 1 arquivo rastreado.
func _linhas(saida: Array[String]) -> PackedStringArray:
	var texto: String = ""
	for s: String in saida:
		texto += s
	return texto.split("\n", false)


## SHA-256 em formato: 64 hex minúsculas. A cláusula existe porque um arquivo ausente devolve **string
## vazia**, e uma célula vazia na folha de proveniência também — as duas bateriam entre si e a régua viraria
## verde por ausência (**#44**).
func _eh_hex(s: String) -> bool:
	if s.length() != 64:
		return false
	for k: int in s.length():
		var c: int = s.unicode_at(k)
		if not ((c >= 48 and c <= 57) or (c >= 97 and c <= 102) or (c >= 65 and c <= 70)):
			return false
	return true


## O inteiro que segue uma chave no texto da folha (`bytes_soma=74916`), lido em vez de re-digitado: a
## agregação publicada é conferida contra a soma dos arquivos do disco, e `-1` diz que a folha não publica
## mais aquele agregado.
func _int_na_folha(txt: String, chave: String) -> int:
	var i: int = txt.find(chave)
	if i < 0:
		return -1
	var resto: String = txt.substr(i + chave.length())
	var num: String = ""
	for k: int in resto.length():
		var c: String = resto[k]
		if c >= "0" and c <= "9":
			num += c
		else:
			break
	return int(num) if not num.is_empty() else -1


## O pacote cru como o import entrega: o `Mesh` do primeiro `MeshInstance3D`, o `origin.y` do nó que o
## carrega (o **#253**: `origin=(0,-0,05,0)` nos dez) e o vértice mais baixo do array **antes** de qualquer
## assado. A instância é liberada na saída; o `Mesh` pertence ao cache do `load()`, como no desenhador.
func _asset_cru(fx: Variant, dir: String, nome: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "mesh": null, "y": 0.0, "min": 9e9}
	if dir.is_empty() or nome.is_empty() or not _has_method_in(fx, "_ache_mesh") \
			or not _has_method_in(fx, "_tr_de"):
		return out
	var ps: PackedScene = load(dir + nome + ".glb")
	if ps == null:
		return out
	var no: Node = ps.instantiate()
	if no == null or not (no is Node3D):
		if no != null:
			no.free()
		return out
	var raiz: Node3D = no
	var mi: MeshInstance3D = fx.call("_ache_mesh", raiz)
	if mi == null or mi.mesh == null:
		raiz.free()
		return out
	var tr: Transform3D = fx.call("_tr_de", mi, raiz)
	out["ok"] = true
	out["mesh"] = mi.mesh
	out["y"] = tr.origin.y
	out["min"] = _chao_da_malha(mi.mesh)
	raiz.free()
	return out


## Y do vértice mais baixo de uma malha, somado sobre todas as superfícies. `9e9` = malha ausente, lido como
## ausência pela checagem 20 (`nulos`), nunca como "o pé está no chão".
func _chao_da_malha(m: Mesh) -> float:
	if m == null:
		return 9e9
	var melhor: float = 9e9
	for sf: int in m.get_surface_count():
		var v: Variant = m.surface_get_arrays(sf)[Mesh.ARRAY_VERTEX]
		if v is PackedVector3Array:
			for p: Vector3 in (v as PackedVector3Array):
				melhor = minf(melhor, p.y)
	return melhor


## O **vão vertical cru** de uma malha: `max(y) − min(y)` somado sobre todas as superfícies, lido do array
## de vértices antes de qualquer assado. É a grandeza que o #271 reescala para `ALTURA[sp]` metro. A sentinela
## `-1.0` = malha ausente, que a checagem 30 lê como "a leitura não aconteceu" (`vao_cru_min > 0`), nunca como
## "o vão faz zero com o design" — um `−1` passando por "diferente de 0,5 m" contaria o vazio como prova.
func _vao_da_malha(m: Mesh) -> float:
	if m == null:
		return -1.0
	var mn: float = 9e9
	var mx: float = -9e9
	for sf: int in m.get_surface_count():
		var v: Variant = m.surface_get_arrays(sf)[Mesh.ARRAY_VERTEX]
		if v is PackedVector3Array:
			for p: Vector3 in (v as PackedVector3Array):
				mn = minf(mn, p.y)
				mx = maxf(mx, p.y)
	return (mx - mn) if mn < 9e8 else -1.0


## A sombra como o **chão do vizinho** a vê: o bloco que está no topo da coluna ao lado é LEAVES/WOOD. É a
## definição do instrumento `_veg33_carriers.gd` (log `v33_carriers.log`, linha
## `SOMBRA_DO_VIZINHO (seca, solo do capim, coluna ao lado com LEAVES/WOOD no topo)=613`) e **não** é a
## pergunta que o estado faz: `_sombra_vizinha` varre `JANELA_SOMBRA` voxéis acima do **próprio** chão. Os
## dois números saem na checagem 27 porque o §10 promete "929 vs 613" e o que a cláusula `COPA_OK == 3` usa é
## o do estado — esconder a diferença entre as duas leituras é o **#28** com cara de régua.
func _sombra_no_topo_do_vizinho(w: VoxelWorld, x: int, z: int) -> bool:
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


## A linha de um índice de caracteres dentro de um texto — é assim que a checagem 24 imprime **linhas** do
## `main.gd` em vez de offsets, para o vermelho apontar para onde olhar no arquivo.
func _linha_do(txt: String, idx: int) -> int:
	if idx < 0:
		return -1
	var linha: int = 1
	for k: int in idx:
		if txt[k] == "\n":
			linha += 1
	return linha


func _tinta_prosa(tinta: Array) -> String:
	var out: String = ""
	for k: int in tinta.size():
		out += "%.2f" % float(tinta[k])
		if k < tinta.size() - 1:
			out += ", "
	return out


## Os quatro vetores do `_VIZ4` do estado, para a pergunta de vizinho refeita no mapa colhido. Copiados com
## nome próprio de propósito: quem mudar a vizinhança no estado muda a régua aqui **junto**, e a checagem 26
## imprime a contagem que o portador passou a ter.
func _vizinha_no_mapa(p: Dictionary, campo: String, x: int, z: int, minimo: int) -> bool:
	var v: Variant = p.get(campo, null)
	if not (v is PackedInt32Array):
		return false
	var arr: PackedInt32Array = v
	var gwx: int = int(p.get("gw", 0))
	var gwh: int = int(p.get("gh", 0))
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var nx: int = x + d.x
		var nz: int = z + d.y
		if nx < 0 or nz < 0 or nx >= gwx or nz >= gwh:
			continue
		if int(arr[nx + nz * gwx]) >= minimo:
			return true
	return false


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


## Os nomes que **faltam** numa peça, listados um a um. A checagem que exige três nomes não pode dizer
## "os três ausentes" quando a árvore tem um deles: na árvore antes da 33 o desenhador tinha `_malha` (era o
## quad procedural, [`9680fea:src/rendering/vegetation_fx.gd:399`](../../src/rendering/vegetation_fx.gd)) e
## não tinha `_ache_mesh` nem `_tri_de`. Uma mensagem conjuntiva afirmaria ausência de uma peça que estava
## lá — que é o mandato 1 morando dentro do instrumento.
func _faltam_em(obj: Object, nomes: Array[String]) -> String:
	var out: String = ""
	for nome: String in nomes:
		if obj == null or not obj.has_method(nome):
			out += nome + " "
	return out.strip_edges()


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
	_port_colhido = {}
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
