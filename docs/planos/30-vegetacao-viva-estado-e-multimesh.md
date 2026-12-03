# 30 — Vegetação viva: o estado mora num arquivo que não é desta árvore, e o desenhador não existe

Pauta escrita **antes** de qualquer linha de `src/` ou `tests/` (mandato 4). Branch `docs/pauta-vegetacao-30`,
base `main` em **`ce29250`**, worktree `.qoder/worktrees/pauta-30`. Nenhum gate de fase se fecha aqui.

**Como ler os ponteiros desta página.** Todo `arquivo:linha` abaixo foi aberto na árvore desta branch
(`ce29250`), e é isso que as três réguas conferem. O arquivo que é o centro do assunto — o rascunho
`vegetation.gd` — **não está em nenhum ref**: ele vive só na árvore primária, como `??`, e foi escrito por
outra mão. Por isso ele é citado **por símbolo e por instantâneo**, nunca por número de linha: a régua de
âncoras não o vê (o arquivo não existe aqui, e um ponteiro no formato conferível sairia como `FALTA`), e o
número envelhece mais rápido do que esta página é escrita. Medido nesta sessão, três leituras do mesmo
caminho: **670** linhas / md5 `b8418446cd06890af565a8079f12b59c`, depois **717** / `641a82e1ee477ab92a4d50a2dab34ae1`
(mtime 20:28 local), depois **755** / `18b1280dfa0906d8f43cf4b68befd4c5` (mtime 20:36 local). É o **#28** com
o prazo mais curto que esta casa já mediu: quatro minutos entre duas leituras.

## 1. O pedido × a árvore, re-linha a re-linha

1. **Não há classe `Vegetation` nesta árvore.** `git status --porcelain src/world/vegetation.gd` devolve
   **vazio** aqui, e na primária devolve `?? src/world/vegetation.gd`. `git ls-files src/world` não o lista.
   A peça de estado existe, mas existe **fora do histórico**: nenhuma branch, nenhum ref, nenhum pin.
2. **A perna não é um sistema de ciclo de vida novo — é o desenho + a porta + a ligação.** O rascunho já
   é o ciclo de vida inteiro, com a forma da casa: `class_name Vegetation` sobre `RefCounted`, `setup` que
   assina o sinal, `clear`, `step` com teto de amostras, `plantar_boot` com teto de plantas, `stats()`,
   `census()`, `recusas()`, e o par de mão para o desenhador (`in_bounds`, `dirty_count`, `dirty_clear`,
   `resync_needed`). O que **não** existe em lugar nenhum é quem desenha isso, quem chama `step`, e quem
   come. As três metades ausentes são o `VegetationFx`, os pontos em `src/main.gd` e a porta do herbívoro.
3. **Isto não é o dossiê 18.** A perna 18 é o `PLANT` **voxel** — id 17 e tile 18 prometidos em
   [`docs/planos/18-mundo-vivo-grama-e-mato.md:66-73`](18-mundo-vivo-grama-e-mato.md#L66-L73), com dureza,
   drop, e as duas tabelas de família do áudio conferidas por exaustão em
   [`tests/audio_test.gd:126-135`](../../tests/audio_test.gd#L126-L135). Aqui não entra id nenhum: os
   `9…18` continuam reservados ([`block_defs.gd:5`](../../src/world/block_defs.gd#L5)) e
   [`COUNT: int = 23`](../../src/world/block_defs.gd#L37) não se move. A régua que a 18 gasta
   (`grama_precisa_de_vizinha`, `crescimento_nao_varre_nada`, `mato_e_nao_solidez_nem_pedra`, mais cinco —
   [`18:181-221`](18-mundo-vivo-grama-e-mato.md#L181-L221)) continua sendo dela, com o censo
   **183** dela já velho ([`18:219`](18-mundo-vivo-grama-e-mato.md#L219)) — nesta árvore o censo de reações é
   [`EXPECTED_CHECKS: int = 367`](../../tests/aether_reactions_test.gd#L162).
4. **O rascunho não depende de trabalho não commitado.** Toda API de mundo que ele chama mora em `ce29250`:
   [`get_block_xyz`](../../src/world/voxel_world.gd#L1116),
   [`surface_height`](../../src/world/voxel_world.gd#L1373),
   [`water_q_at`](../../src/world/voxel_world.gd#L256),
   [`river_band`](../../src/world/world_gen.gd#L951),
   [`biome_at`](../../src/world/world_gen.gd#L994),
   [`world_seed`](../../src/world/world_gen.gd#L235),
   [`world_size_x`](../../src/world/voxel_config.gd#L18)/[`world_size_z`](../../src/world/voxel_config.gd#L22)
   (`WORLD_CHUNKS_X = 8` ([`:10`](../../src/world/voxel_config.gd#L10)) × `CHUNK_SIZE_X = 16`
   ([`:5`](../../src/world/voxel_config.gd#L5)) = **128**, logo 16 384 colunas) e
   [`SEA_LEVEL = 26`](../../src/world/voxel_config.gd#L13). A sujeira da primária
   (`player.gd`, `water_fx.gd`, `voxel_world.gd`, `water_world_test.gd`) **não** é pré-condição desta perna.
5. **`block_changed` tem exatamente duas leitoras em `src/`**: a fila de gravidade
   ([`block_update_queue.gd:35`](../../src/world/block_update_queue.gd#L35)) e o escoamento
   ([`water_sim.gd:232`](../../src/world/water_sim.gd#L232)), como os próprios comentários de
   [`main.gd:70`](../../src/main.gd#L70) ("a fila **era** o UNICO leitor") e
   [`:75`](../../src/main.gd#L75) ("a segunda leitora") dizem. A frase do rascunho — "terceira leitora do
   sinal em `src/`" — é **verdade nesta árvore**. E a consequência que a pauta esperava é falsa: as duas
   asserções de contagem são **de piso**, não de exatidão —
   [`block_physics_test.gd:152`](../../tests/block_physics_test.gd#L152) e
   [`water_world_test.gd:266`](../../tests/water_world_test.gd#L266) asertestam `conns >= 1`. Uma terceira
   conexão **não** acende vermelho em nenhum gate pousado; o que envelhece é o comentário da água, que
   diz "o primeiro é a fila da perna 17" e passa a estar incompleto.
6. **Não há malha de planta em lugar nenhum, porque não há malha de arquivo nenhum.** `git ls-files` com
   `*.glb|*.gltf|*.obj|*.fbx|*.dae|*.tres` devolve **um** arquivo: `default_bus_layout.tres` — o mesmo
   fato que o furo **#24** já registrou ([`AGENTS.md:631`](../../AGENTS.md#L631)). Toda geometria do jogo é
   montada em código: o cubo do bloco em queda
   ([`falling_block.gd:94`](../../src/entities/falling_block.gd#L94) `_make_mesh(b: int) -> MeshInstance3D`,
   `BoxMesh` em `:96`), o cabo do [`player.gd:170`](../../src/entities/player.gd#L170) `_wire_cube(h: float)`,
   o [`fp_viewmodel.gd:244`](../../src/entities/fp_viewmodel.gd#L244) `BoxMesh`. Logo: a malha do capim é
   **novo trabalho desta perna**, não um asset a importar.
7. **A palavra `MultiMesh` hoje só existe como recusa.** Duas ocorrências no repositório, nenhuma delas um
   nó: [`aether_viz.gd:5`](../../src/rendering/aether_viz.gd#L5) — "um quad por celula ativa, cor por canal,
   malha unica com vertex color = 1 draw call e nada de MultiMesh com semantica de cor instanciada duvidosa"
   — e [`docs/planos/23-elevacao-visual-agua.md:35`](../planos/23-elevacao-visual-agua.md#L35), que repete a
   recusa. O [`AetherViz`](../../src/rendering/aether_viz.gd#L1) é `MeshInstance3D`
   ([`:2`](../../src/rendering/aether_viz.gd#L2)) com `ArrayMesh.new()`
   ([`:28`](../../src/rendering/aether_viz.gd#L28)) e `vertex_color_use_as_albedo`
   ([`:36`](../../src/rendering/aether_viz.gd#L36) é o `material_override = mat`; a bandeira está no bloco
   `:28-36`). Esta perna é a **primeira** usuário do tipo no projeto.

**Seis fatos da pauta desta perna a árvore devolve diferentes, e nenhum é cosmético.** (a) O rascunho tem
**755** linhas nesta leitura, não 632 — e a contagem mudou três vezes durante a própria leitura. (b) Não
existe `REC_NADA` no arquivo: a enumeração de recusa começa em `REC_OK: int = -1` e termina em
`REC_COUNT = 8`, oito nomes (`SEM_PAI, SOLO, BIOMA, COPA, SECA, EXCESSO, JUNCO_LONGE, MOLHADA`), e
`grep -n "REC_NADA"` devolve **zero** ocorrências — o erro de compilação que a pauta atribuía ao arquivo
**não existe**. (c) `_recusas` tem **oito** slots, casando com `REC_COUNT`; não há descasamento de índice.
(d) A sonda `godot --headless --path . --check-only --script src/world/vegetation.gd` corre na árvore
primária e devolve **exit=0** com **só** a linha `Godot Engine v4.7.2.stable.official.ed1daf0bf` no log —
que é o veredito **correto** para um arquivo limpo, não um furo de instrumento; a pauta chamava de furo o
que era ausência de defeito. (O binário não está no `PATH` desta shell: a corrida real usou
`.tools/Godot_v4.7.2-stable_win64_console.exe`, que é o mesmo motor que o `README` chama de `godot`.) O
ponto cego real é **semântico**, e nem o §8 da página 24 — a folha do orçamento — o veria: item (g) abaixo.
(e) A mão de distúrbio `_matar(i, MORTE_DISTURBIO)` não está "na linha 513": ela está nas **quatro** ramas
de `_drain_disturbios` (coluna molhada, chão que se moveu, solo que não aceita a espécie, copa que
inverteu), e a API de entrega ao desenhador é o bloco `in_bounds`/`dirty_count`/`dirty_at`/`dirty_clear`, não o `:577-590` que a pauta
nomeou. (f) `consume_` **não**
é zero hits no repositório: existe [`inventory.gd:221`](../../src/items/inventory.gd#L221)
`consume_selected(n: int) -> bool` e um leitor em `player.gd`. O que não existe é porta de **comer planta**,
que é outra frase. (g) A única coisa que a pauta acertou por engano: o rascunho **teve** um caminho morto na
revisão de `b8418446` — `plantar_boot` chamava a regra de aptidão sem chamar a leitura de ambiente, e a
regra lia campos-rascunho zerizados (`_e_bioma = 0` = FROZEN, `_e_solo = 0` = AIR), o que obrigaria o censo
do boot a ser **constante zero**: a família #44/#56 ("a testemunha vira constante"). A revisão atual fecha
isso dentro do próprio arquivo — `_aptidao(i)` chama `_ler_ambiente(i % _w, i / _w)` antes de julgar, e o
comentário da função conta a história com os números (`sem_pai=251928` de 345600 amostras,
`mortas_seca=0` com 9 005 plantas vivas). **Não abro número de furo para isso**: o achado está registrado na
folha do próprio autor, em arquivo que não está em ref nenhum, e um número aqui seria reivindicar algo que a
casa ainda não pode ver — ver §10.

## 2. O corte: estado `RefCounted` + **um** nó, e o `VegetationManager.gd` recusado

O precedente não é inventado, é a perna 26 escrita no código:
[`class_name WaterSim`](../../src/world/water_sim.gd#L1) sobre `RefCounted`, com fila
([`_pending`-análogo, `FLOW_QUEUED = 2048`](../../src/world/water_sim.gd#L84)), teto próprio
([`FLOW_PER_TICK = 24`](../../src/world/water_sim.gd#L83),
[`MAX_COLS_PER_TICK = 16`](../../src/world/water_sim.gd#L87)) e `setup(p_world: VoxelWorld)`
([`:222`](../../src/world/water_sim.gd#L222)) que termina conectando o sinal
([`:232`](../../src/world/water_sim.gd#L232)); `clear()` em [`:240`](../../src/world/water_sim.gd#L240). O
método que monta a peça em `main.gd` declara por que não há nó:
[`setup_water_flow`](../../src/main.gd#L1370) com a docstring
[`"nao poe node no ar"`](../../src/main.gd#L1369), porque o escoamento escreve pelo `set_block` do mundo e
não tem corpo visual. A vegetação é o caso **espelhado com uma diferença**: ela não escreve no mundo e tem,
sim, corpo visual. Daí o corte em duas peças.

| peça | o que é | precedente na árvore | o que custa em `main.gd` |
| --- | --- | --- | --- |
| `Vegetation` (`RefCounted`) | o campo por coluna: espécie, estágio, idade, vigor, umidade lida, fila de distúrbio, lista de sujo | [`WaterSim`](../../src/world/water_sim.gd#L1), com o banco plano por coluna `_aer` montado no `setup` (`:229-231`) | **quatro** pontos: `var vegetation: Vegetation = null`, a chamada `setup_vegetacao()` no boot, o passo dentro do cronômetro, a chave no `diagnostics()` |
| `VegetationFx` (`extends Node3D`) | **o único nó novo**: um `MultiMeshInstance3D` por espécie, pool criado no boot, transform reescrito só para coluna suja | [`WaterFx`](../../src/rendering/water_fx.gd#L2) (`Node3D`, pool no boot, docstring `:3-7` "Nenhum `new()` dentro de frame ou tick"), [`RainFx`](../../src/rendering/rain_fx.gd#L2), [`AetherViz`](../../src/rendering/aether_viz.gd#L2) | **um** ponto: instantiate no bloco de render [`main.gd:265-296`](../../src/main.gd#L265-L296) |

Os cinco pontos de `main.gd` são os cinco que a 26 abriu, na mesma ordem da casa: a `var` no bloco de donos
([`:79`](../../src/main.gd#L79) para o sim), o `setup` no `_ready`
([`main.gd:190`](../../src/main.gd#L190), a chamada de `setup_water_flow()` no `_ready`), o passo **dentro** de
[`_sim_tick`](../../src/main.gd#L381) logo depois do [`block_updates.flush(clock.tick)`](../../src/main.gd#L388)
e antes do [`block_spawner.step(dt)`](../../src/main.gd#L406), o `clear()` no load
([`:1228-1229`](../../src/main.gd#L1228-L1229)) e a chave no
[`diagnostics()`](../../src/main.gd#L1479). Nada de nó no meio do tick, nada de `new()` por frame.

**Recusado: `VegetationManager.gd` como dono.** A pauta oferecia esse nome. Ele custaria duas coisas que a
casa cobra caro: (1) `main.gd` é o objeto deus **registrado como débito**, não licença para crescer
([`AGENTS.md:247-252`](../../AGENTS.md#L247-L252) — "mudança que precisa de estado novo pergunta primeiro
**quem é o dono** daquele estado"), e um gerente terceiro seria o **segundo** dono do mesmo campo que o
rascunho já é dono; (2) o débito real da fila não é falta de um arquivo — é que `main.gd` tem 1 515 linhas
e cinco pernas querendo escrever nele (§9). Um nó-gerente não reduz isso, aumenta o grafo. O padrão da casa
é o oposto: estado em classe `RefCounted` com teto próprio, desenho em **um** nó, ligação em método.

**Nome é contrato, e o nome está tomado.** `class_name Vegetation` é global na ClassDB: se esta perna
nascesse com a própria classe homônima, o projeto teria duas declarações do mesmo nome e o motor recusa.
Portanto a perna **não pode** ser implementada sem decidir o destino do rascunho — ver §10. Isso é a regra
"um escritor por arquivo por branch" ([`AGENTS.md:1923`](../../AGENTS.md#L1923), o incidente do dossiê 03)
aplicada a um arquivo que ainda não está no histórico.

## 3. MultiMesh: quantas instâncias, de onde vem a malha, e o que o teto de 8 000 µs **não** vê

**A resposta curta à pergunta "quanto custa contra `MESH_FRAME_BUDGET_US`?" é: zero, e é exatamente por isso
que a perna precisa de régua própria.** O teto de
[`MESH_FRAME_BUDGET_US: int = 8000`](../../src/world/voxel_world.gd#L55) é perguntado em **dois** lugares do
laço de malharia — antes de um chunk entrar ([`:797`](../../src/world/voxel_world.gd#L797)) e antes de cada
nível `y` ([`:812`](../../src/world/voxel_world.gd#L812)), corpo do `process()` em
[`784-835`](../../src/world/voxel_world.gd#L784-L835) — e `grep -rn MESH_FRAME_BUDGET_US src` devolve
**seis** linhas: a constante, o comentário que explica o corte ([`:781`](../../src/world/voxel_world.gd#L781)),
as **duas guardas**, a publicação de chave
([`"budget_us"` em `:1079`](../../src/world/voxel_world.gd#L1079)) e uma menção de prosa em
[`world_gen.gd:821`](../../src/world/world_gen.gd#L821) — **nenhuma** linha em `main.gd`, **nenhuma**
em `src/rendering/`. Um desenho que atualiza transform de instância não chama `set_block`, não suja chunk,
não entra em `_dirty` e não passa por `build_chunk_mesh`: o orçamento dele **não é o orçamento da malharia**.

O que a perna carrega, em números da árvore × números do rascunho:

- **colunas no mapa**: 128 × 128 = **16 384** (lido acima, §1 item 4);
- **teto de plantas no boot** `BOOT_PLANTAS = 2500` e **teto de varredura** `BOOT_VARRIDURAS = 8192`
  (rascunho, nas consts da função `plantar_boot`) — `[MEDIDO EM OUTRA ÁRVORE]` no sentido estrito: é
  declaração de código não versionado, não corrida;
- **mudanças por passo** `MUDANCAS_POR_PASSO = 12`: a docstring de `step` do rascunho já diz que a unidade
  é esta **porque** "cada mudança é um `set_instance_transform`" — o contrato do desenhador já está escrito
  do lado do estado, e esta página o adota em vez de inventar outro;
- **desenho sujo** com teto próprio `SUJO_MAX = 4096`, consumido por `dirty_count`/`dirty_at`/`dirty_clear`
  e o `resync_needed` para o caso "o mundo mudou todo (load)".

**O que não existe, e é o custo real da perna:** nenhuma das réguas de geometria e de tempo da casa enxerga
um `MultiMeshInstance3D`. [`triangle_count()`](../../src/world/voxel_world.gd#L1097) percorre `chunks` e
some índices dos `mesh_instance` do **voxel**; é essa função que
[`diagnostics()["triangles"]`](../../src/main.gd#L1459) publica, e é esse número que
[`REF_TRIANGLES := 219696`](../../tests/af_bakeoff.gd#L73) pineia e que
[`"agua nao muda a malha"`](../../tests/smoke_test.gd#L649) compara `tri_a == 219696 and tri_b == 219696`.
Uma tuifa de três quads × 2 500 instâncias ≈ 15 000 triângulos que **as duas réguas continuam vendo
219 696**. Do lado do tempo: [`mesh_frame_worst()`](../../src/world/voxel_world.gd#L1077) decompõe **só** o
laço de mesher, e os três nós de render existentes publicam **contagens, nunca µs** —
[`water_fx.diagnostics()`](../../src/rendering/water_fx.gd#L166) (pool, vivos, picos),
[`rain_fx.diagnostics()`](../../src/rendering/rain_fx.gd#L89) (emissores, lotes, quadros) e o
[`AetherViz`](../../src/rendering/aether_viz.gd#L1), que não tem `diagnostics()` **nenhum**. Isso é **#204**.

**A malha vem de onde? De código.** Sem asset (§1 item 6) e sem `.tres`, a tuifa nasce como `BoxMesh`/
`QuadMesh`/`SurfaceTool` montado no boot, uma malha por espécie, com a mesma recusa de textura que o bloco
em queda já fez por número: [`falling_block.gd:92`](../../src/entities/falling_block.gd#L92) explica que uma
`BoxMesh` com o atlas precisaria de UV por face. **Quantas instâncias por espécie tinha `[TARGET]` e agora
tem medida**: `instancias=2553/2553` com `capim=669 samambaia=5 junco=884 musso=995` contra um teto de
`TETO_POR_ESPECIE = 4096` lido por nome, `alem_teto=0` — ou seja, a cota do boot é o que limita, não a do
pool. O `set_instance_transform`, que nenhum log desta árvore tinha medido, custa
`pior_us=5877` no pior `frame` e `us_por_quadro=511.2` de média, contra os 33 300 µs da janela de travada
(**1,5 %** dela). O contador que a regra da casa pedia — "se a resposta da última for 'não existe', o
trabalho do bloco é a colheita" ([`AGENTS.md:263-270`](../../AGENTS.md#L263-L270)) — é o que o item 9 do §7
imprime, e ele está **antes** de qualquer teto escrito: a asserção do gate é o teto de instâncias, não o de
tempo, e a linha fecha com `(colhido, nao asserido)` para que a folha não venda como régua o que foi só
medida.

**A recusa do Éter não manda aqui, e a diferença é nomeada.** [`aether_viz.gd:3-5`](../../src/rendering/aether_viz.gd#L3-L5)
recusou MultiMesh por **"semantica de cor instanciada duvidosa"** — o problema dele era *cor por instância*
num motor onde o caminho de cor já existia no vertex color de uma malha única. A vegetação precisa de
**transform e escala por instância**, com a cor vindo do material — que é o uso nativo do tipo. O número que
reabre a recusa é explícito: se a perna precisar de **tint por instância** (`set_instance_color`) para
diferenciar idade/espécie, a dúvida do vizinho volta a ser a nossa dúvida, e aí a conversa é com o §3.3 da
perna 23 (o `COLOR` do grupo opaco já está cheio desde a Fase 2) — não com esta página.

## 4. Teto por peça: o que já é código com número, e o que a perna acrescenta

| Peça | Teto hoje | Onde mora | Decisão desta perna |
| --- | --- | --- | --- |
| Passo de simulação | 50 ms (20 Hz), ≤ 5 passos/frame | [`sim_clock.gd:5-7`](../../src/core/sim_clock.gd#L5-L7) | não se move; o `step` da vegetação entra **dentro** da janela medida por `begin_step`/`end_step` ([`main.gd:376-378`](../../src/main.gd#L376-L378)) |
| Malharia (tempo) | **8 000 µs**, duas guardas | [`voxel_world.gd:55`](../../src/world/voxel_world.gd#L55), [`:797`](../../src/world/voxel_world.gd#L797), [`:812`](../../src/world/voxel_world.gd#L812) | não se move e **não cobre** a perna (§3): nenhuma escrita, nenhum remalha |
| Malharia (itens) | `MESH_BUDGET := 2` chunks/frame | [`main.gd:28`](../../src/main.gd#L28) | **intocável** — quatro dossiês já o proíbem; o de 18 está em [`docs/planos/18-mundo-vivo-grama-e-mato.md`](18-mundo-vivo-grama-e-mato.md) §6 |
| Decisão do lobo | 400 µs no `SubtreeGuard` | [`bt_tree.gd:117-137`](../../src/ai/behavior/bt_tree.gd#L117-L137) | não se move: a porta do pastagem é chamada pela mente pelo mesmo caminho que o `feed`, fora da árvore nova |
| Escoamento | 24 escritas, 16 colunas, fila 2 048, 32 subníveis | [`water_sim.gd:83`](../../src/world/water_sim.gd#L83)/[`:87`](../../src/world/water_sim.gd#L87)/[`:84`](../../src/world/water_sim.gd#L84)/[`:112`](../../src/world/water_sim.gd#L112) | não se move; a fila de **distúrbio** da vegetação é vizinha de forma, não compartilhada — ver abaixo |
| Amostra do campo | `AMOSTRAS_POR_PASSO = 96`, `MUDANCAS_POR_PASSO = 12` | rascunho (consts de topo, antes de `setup`) | **mantido**: é a unidade que o gate lê, e é o que limita o `set_instance_transform` do frame seguinte |
| Fila de distúrbio | `DISTURBIOS_MAX = 1 024` com transbordo contado | rascunho (`_due`, `clear`, `stats()["transbordos"]`) | **mantido**, e **não** fundido com `FLOW_QUEUED`: a água e o capito ouvem o mesmo sinal por motivos opostos (ordem de Y descendente na fila de sólidos, [`block_update_queue.gd:103-117`](../../src/world/block_update_queue.gd#L103-L117) — o argumento que a 26 usou para não dividir a fila vale ao contrário aqui) |
| Sujo do desenhador | `SUJO_MAX = 4 096` | rascunho (`_sujo`, `dirty_clear`) | **mantido** como teto do desenho: é o que impede uma cascata de `block_changed` virar varredura de 16 384 transform por frame |
| Boot do campo | `BOOT_VARRIDURAS = 8 192`, `BOOT_PLANTAS = 2 500` | rascunho (`plantar_boot`) | **mantido**, e publicado no `diagnostics()` com o retorno `{varridas, postas, teto}`. **Medido, não analogizado**: `varridas=4980 postas=2500 teto=2500 custo_ms=162.1` — o custo é **3,5×** a projeção do rio (43,7 – 46,8 ms da 26), ~2,2 % do boot de ~7,5 s, e quem morde é `BOOT_PLANTAS`: 61 % das varreduras nunca são usadas. [`readback`](../evidence/vegetacao-habitat-30/readback.md) |
| Recusas contadas | `REC_COUNT = 8`, `_recusas` de 8 slots, `MOTIVOS` pareado | rascunho | **mantido**, e a checagem do gate exige que `sum(_recusas) == amostradas` por passo — um motivo que não casa é o **#44** de novo (a testemunha que vira constante) |
| Instâncias por frame | `TETO_POR_ESPECIE = 4 096` no nó novo | rascunho → [`src/rendering/vegetation_fx.gd`](../../src/rendering/vegetation_fx.gd) | **colhido, não asserido**: `instancias=2553/2553 escritos=2553 alem_teto=0`, `pior_us=5877`, `us_por_quadro=511.2` contra a janela de 33 300 µs — o número que reabre o braço B do §8 é este `pior_us` estourar a janela, e ele está 5,7× abaixo (§7 item 9) |
| Espécies | `SP_COUNT = 5` (`V_NADA`, capim, samambaia, junco, musso), `ESTAGIOS = 3` | rascunho | **mantido**: é o tamanho do conjunto de `MultiMeshInstance3D` do nó novo — **4 nós-filho, não 5** (`V_NADA` não desenha) |

Nenhuma linha desta tabela é número inventado: as quatro primeiras são lidas de código desta árvore e
**seis das sete seguintes têm agora testemunha de corrida** — boot, amostra, mudança, sujo e as recusas
saíram medidos na sonda de habitat ([`readback`](../evidence/vegetacao-habitat-30/readback.md), instantâneo
de 717 linhas), e o que ainda é só declaração de código não versionado é a `SP_COUNT`/`ESTAGIOS` do fim. A
linha do meio (`INSTENCIAS`) está marcada como ausente de propósito, porque a régua que a decidiria ainda
não foi escrita — e a sonda é `--headless`, então ela **não** toca em pixels.

## 5. A porta do herbívoro: o vendedor existe na mão de outra pessoa, o comprador não existe

**A colheita não é um `block_changed`, e essa é a razão da porta existir.** As três fontes de distúrbio que
o rascunho nomeia são todas escritas de voxel: a lavra do jogador
([`player.gd:737`](../../src/entities/player.gd#L737)), a colocação
([`:763`](../../src/entities/player.gd#L763)) e o bloco que cai
([`block_update_queue.gd:35`](../../src/world/block_update_queue.gd#L35)). Uma mordida em capim **não muda
voxel nenhum** — não há `set_block`, não há emissão de sinal, não há nada para a fila de distúrbio enxergar.
Logo o pastagem tem de ser **chamada explícita no estado**, e não um caso do sinal que já existe.

**A premissa ficou mais larga do que esta folha escrevia, e a sonda mostrou por quê.** Foi corrido um
distúrbio real — `set_block(AIR)` no topo de uma coluna plantada, pelo `set_block` do mundo, que **é** o
caminho que emite `block_changed`: **`especie_antes=3 depois=3 mortas_disturbio=0`**. Derrubar o chão da
coluna não a matou em um passo. Duas leituras cabem aí e esta página não escolhe entre elas às cegas: ou o
handler exige outra condição que a sonda não deu, ou a conexão declarada no `setup()` não produz o efeito do
comentário. O que muda aqui é a **cobrança**: o item 5 do §1 dizia que uma terceira conexão não acende
vermelho em gate pousado — verdadeiro — e a sonda acrescenta que ela também **não tem testemunha de
efeito**. A perna de código nasce com `disturbio_mata_a_coluna` como checagem obrigatória (braço: lavra do
jogador no topo de coluna viva) e o vermelho dela é o vermelho da pauta, não do rascunho.

A assinatura que a página propõe, casada com o que o arquivo já tem:

```
func colher(x: int, z: int, quem: int) -> int   # devolve a espécie colhida, ou V_NADA se a coluna não tem
```

O `quem` entra como origem contada, pelo mesmo motivo que o anel da chuva entrou com `RING_SRC_*` no
[`water_fx.gd:22-30`](../../src/rendering/water_fx.gd#L22-L30) ("sem origem o teto de 12 vagas não diz quem o
está gastando"). O corpo é três linhas do que já existe: `in_bounds` → índice → `_matar(i, MORTE_PASTO)` →
`_marcar_sujo(i)`, e o `_marcar_sujo` é o que faz o desenhador ver a colheita no frame seguinte — a colheita
**não** precisa de caminho visual novo, e é por isso que a porta é barata.

O que a porta custa no estado, com o motivo:

1. `MORTE_PASTO = 3` e **um slot a mais** em `_mortas: Array[int] = [0, 0, 0]` — o contador é um array de
   tamanho fixo indexado pelo `porque` (`_mortas[porque] += 1`), então esquecer o resize é um
   `IndexError` em runtime, não um erro de compilação: é a mesma classe do `_recusas` de oito slots que a
   pauta leu errado, e é a razão de o gate contar motivos e não só plantas;
2. uma chave nova em `stats()` (`mortas_pastos`), porque a régua da casa é "todo teto publicado" — e é
   `stats()` que o `diagnostics()` devolve;
3. **nada** em `block_defs.gd`, `Channel`, `FORMAT_VERSION` ou `GEN_VERSION`.

**Quem compra a porta hoje: ninguém, e a casa já tem o dispositivo para dizer isso.**
[`docs/planos/27-boca-da-toca.md`](27-boca-da-toca.md) §3.5 ("Flora: a boca não toca planta nenhuma") fecha
a fauna atual: a lista que a boca remove é `DIG_MATERIALS`
([`wolf.gd:110-115`](../../src/entities/wolf.gd#L110-L115)), que contém o GRASS **bloco de solo** e não
contém planta nenhuma. O comprador prometido é a **perna 31 (fauna)**: a branch `docs/pauta-fauna-31` estava
em `ce29250` com **zero commits** acima da `main` e **sem página** quando esta folha foi escrita, e **passou
a existir** durante a redação dela — `f0f7263`, 20:50:04, `docs/planos/31-necessidades-do-lobo-e-fauna-que-
fecha-a-cadeia.md`, lida com `git show` porque o arquivo não está nesta árvore. A folha da 31 declara o
contrário do que esta precisaria temer: no §5.3 dela, "**a perna 30 é a dona do gancho de colheita/adubo, e
o contrato é cross-referenciar, não escrever**", e é por isso que a 31b vem depois da 30 — o vendedor antes
do comprador, não por preferência. O contrato do comprador já existe no corpo do lobo:
[`Wolf.feed(p_pos: Vector3)`](../../src/entities/wolf.gd#L1348) baixa `hunger` em 0,45 e grava a crença
`"fed"`; a folha de utilidade lê `hunger` como "fome"
([`wolf.gd:823`](../../src/entities/wolf.gd#L823)). Uma folha herbívora que chamasse `Main.colher` e depois
`feed` não exigiria nenhuma classe nova — e é por isso que a porta vale ser aberta agora, com o comprador
atrás. A checagem que a perna assina nasce **vazia e declarada vazia**, não verde por omissão: a cláusula é
do dossiê 27, escrita para exatamente este caso.

**O que a porta não resolve, e fica `[OPEN]`**: colher **para o inventário** não tem caminho. O registro do
inventário é por id de bloco — [`inventory.gd:169`](../../src/items/inventory.gd#L169)
`add(b: int, n: int)` e [`:114`](../../src/items/inventory.gd#L114) `count_of(b: int)` — e uma espécie de
capim **não tem id**. O que verificaria isso é uma corrida que chame `add` com um id fora de
`BlockDefs.COUNT` e leia o recusa-do-take; ela não foi corrida, e a página não alega o resultado. Portanto:
`colher` entrega **biomassa para o bicho**, não item para o jogador; o item de fibra (corda, cesto) pertence
à discussão do `PLANT` da 18 e ao ledger da 28, não a esta perna.

## 6. Consequências de versão, declaradas agora e não no commit

- **`GEN_VERSION` não se move**: continua [`7`](../../src/world/world_gen.gd#L26). O campo nasce da
  `world_seed` ([`:235`](../../src/world/world_gen.gd#L235)) no boot, exatamente como o rio é projeção e não
  estado ([`:51`](../../src/world/world_gen.gd#L51)), então save velho abre igual — e a recusa de save velho
  ([`main.gd:1198`](../../src/main.gd#L1198)) não é tocada. **Corrido, não deduzido**: dois campos novos
  sobre o mesmo mundo, mesmo `plantar_boot()` e 400 passos cada, devolvem **`iguais=16384/16384`** com a
  mesma assinatura `224975818` — §12 e o [`readback`](../evidence/vegetacao-habitat-30/readback.md).
- **`Channel.COUNT` continua 3** ([`aether_field.gd:9`](../../src/world/aether_field.gd#L9)) e
  **`FORMAT_VERSION` continua 1** ([`tick_journal.gd:4`](../../src/persistence/tick_journal.gd#L4)).
- **Nenhum id, tile ou tabela de família** em `block_defs.gd`: `COUNT` 23
  ([`:37`](../../src/world/block_defs.gd#L37)), reserva `9…18`
  ([`:5`](../../src/world/block_defs.gd#L5)), tiles reservados `10…18`
  ([`:39`](../../src/world/block_defs.gd#L39)). A regra do áudio que a perna 28 descobriu — todo id novo
  precisa de linha em `STEP_FAMILY` e `MATERIAL_FAMILY`, conferidas por exaustão em
  [`tests/audio_test.gd:126-135`](../../tests/audio_test.gd#L126-L135) — simplesmente não é chamada aqui,
  porque não há id.
- **A projeção do `TickJournal` não conhece a vegetação, e é isso que torna a cláusula de versão
  falsificável.** `record(clock.tick, world, aether, wolves)`
  ([`main.gd:441-446`](../../src/main.gd#L441-L446)) recebe três objetos; um campo novo do campo de capim não
  entra no hash **por construção**, não por omissão. Consequência operacional escrita agora: a checagem
  `vegetacao_nao_escreve_o_mundo` é a que prova que nada vazou — ela asserciona `world.edits` inalterado ao
  longo de N passos com pastagem e boot rodando, `block_changed` **sem emissão nova** desta perna, e
  `Channel.COUNT == 3`. A forma é a das duas irmãs:
  [`fx_nao_escreve_o_mundo`](../../tests/smoke_test.gd#L1050) (literal
  `edits_globais=%d->%d … canais=%d fx_sem_eter=%s`) e
  [`chuva_nao_escreve_o_mundo`](../../tests/smoke_test.gd#L1713) (literal com
  `edits_na_janela=%d … fx_sem_eter=%s rain_sem_eter=%s weather_sem_eter=%s`). A desta perna imprime
  `edits_na_janela=%d  emissoes=%d  pastos=%d  viva_antes=%d  viva_depois=%d  canais=%d`.
- **O que NÃO fazer no hash, com o motivo medido**: esta página **não** promete "hash igual com e sem
  vegetação". A emenda de 2026-11-25 do registro da 23 está na `main`: a simulação ao vivo não é
  determinística, então não existe par que valide hash, e nenhum foi corrido
  ([`AGENTS.md:1869`](../../AGENTS.md#L1869) é a regra de re-medição; o `SEED := 20261116`
  ([`smoke_test.gd:10`](../../tests/smoke_test.gd#L10)) decide **geração**, não **vida**). O que se afirma é
  o antecedente estrutural, que é o que ela consegue falsificar: edits, emissões e canais.
- **Quiesce: a fila da vegetação NÃO entra em `_settled()`.** A função
  ([`main.gd:1438-1443`](../../src/main.gd#L1438-L1443)) pergunta as três filas cujo conteúdo **chega ao
  disco** — areia, grãos em voo e `water_sim.stats()["queued"]` — e a promessa é "o disco não vê estado em
  movimento" (`no_disco=6 fantasma_no_disco=0`, da 17; `agua_no_disco`, da 26). Nada do campo de capim vai
  ao disco: `clear()` + `plantar_boot()` o reconstituem pela semente no load, que é exatamente a razão
  declarada pelo rascunho no `clear()` dele, espelhando [`water_sim.gd:240`](../../src/world/water_sim.gd#L240).
  Acrescentar uma quarta condição a `_settled()` seria **mudar `quiet` sem nada a esperar dela** — e
  `_settled()` é lida pelo `settle_block_updates` ([`main.gd:1423`](../../src/main.gd#L1423)) que decide o
  save. Fica declarado como não-fazer, não como pendência.

## 7. O gate: runner próprio, **doze** checagens de gate, censo **20 medido**

Runner **`tests/vegetation_world_test.gd`**, no precedente da própria 26 — que nasceu runner próprio
"[e]xatamente porque a 24 e a 22 Fase 4 estão ambas escrevendo `tests/aether_reactions_test.gd`"
([`AGENTS.md:1372`](../../AGENTS.md#L1372)), razão que continua de pé: a 22 Fase 4b/5 está viva nesse arquivo
e na frente da fila (§9). Cada checagem nomeia a premissa e imprime o número que a decide (ciclo de
trabalho item 4, [`AGENTS.md:1865`](../../AGENTS.md#L1865) na régua da casa):

**Abertura — 5 checagens**, o bloco de contrato de nomes que a água usa desde
[`tests/water_world_test.gd:93`](../../tests/water_world_test.gd#L93), com as literais da corrida
arquivada (`.tools/w30_vegetacao.log`, 36 linhas, ponta `3bf62c3`):

```
OK runner sem --tick-journal externo args=[]
OK instanciar unica main.tscn real
OK boot real montou campo e desenhador veg=true fx=true tick=0
OK estado e desenhador expoe o contrato por nome estado=25/25 desenhador=8/8
OK block_changed tem o campo como terceira leitora conexoes=4 na_vegetacao=1
```

A quarta é o contrato lido **por nome** nos dois lados (`estado=25/25 desenhador=8/8`: 25 métodos do campo
e 8 do desenhador, cada um perguntado por `has_method`, nenhum por índice); a quinta é a testemunha de que
o `block_changed` passou de **duas** leitoras para **três** — a água da 26 é a segunda
([`src/world/water_sim.gd:232`](../../src/world/water_sim.gd#L232)), o campo de capim é a terceira, e
`na_veg=1` diz que foi **esta** perna que conectou, não um eco do próprio nó.

**Gate — 12 checagens**, cada uma com o nome que imprime e a linha que devolve:

1. `consts do estado tem nome e valor` — `AMOSTRAS_POR_PASSO=96 MUDANCAS_POR_PASSO=12 DISTURBIOS_MAX=1024
   SUJO_MAX=4096 BOOT_VARRIDURAS=8192 BOOT_PLANTAS=2500 REC_COUNT=8 MESH_FRAME_BUDGET_US=8000`. Sete
   números desta perna, lidos de `get_script_constant_map()`; o oitavo **não é** desta perna e entra como a
   testemunha de que o teto da 24 mora nesta árvore — o mesmo gesto do `MESH_FRAME_BUDGET_US=-1` do gate da
   água antes do re-rome, que virou `8000` sem nenhuma linha de regra alterada.
2. `campo reprodutivel pela semente` — `semente=20261116 censo_a=[13884, 645, 5, 864, 986] censo_b=[13884,
   645, 5, 864, 986] divergentes=0`. Dois mundos da mesma semente, vetor de cinco componentes (quatro
   espécies + `vivas`), e o `5` da samambaia é o **#205** pago: a sonda em janela media
   `samambaia=0` porque o agregado escondia o motivo, e o campo por coluna agora devolve a espécie com a
   causa ao lado.
3. `boot planta por cota e nao varre` — `varridas=4969 postas=2500 teto=2500 cota_lida=2500 | passos=200
   leituras=51777 por_passo=258.9 teto_leituras=3468 colunas=16384 amostras_por_passo=96`. A cota **morde**
   (`postas == BOOT_PLANTAS == cota_lida`), e a régua de leituras é `(96 × 2 + 12) × 17 = 3 468` por passo
   — amostra (`LEITURAS_POR_AMOSTRA = 2`, corpo de `_amostrar`) mais mudança, todas no **pior por coluna**
   do **#206**, não na média. O `por_passo=258.9` é 7,5 % do teto e 1,6 % das 16 384 colunas: é esta
   segunda asserção (`por_passo < colunas`) que proíbe a varredura inteira de entrar no passo, que é o
   defeito que a 26 nomeou como o preço de um campo vivo mal cortado.
4. `aptidao le o ambiente da coluna` — `recusa_molhada=solo recusa_seca=umidade abaixo do piso
   motivos_unicos=2 umid=255_vs_68 | chao_descido=38 surface_height=39 delta=1`. O par de colunas de
   habitat oposto devolve **motivos diferentes**, o que a versão zerizada da checagem não podia
   (verde-por-constante, a família do **#44**); o `delta=1` é a cláusula do **#206** em número — o chão
   lido pelo pilar **descido** é um voxel abaixo do `surface_height()` do voxel, e é essa altura, não a do
   `get_block`, que o gate nomeia como autoridade do plantio.
5. `recusa nomeia toda amostra` — `buckets=40/40 motivos_com_testemunha=8/8 somatorio=25982
   amostradas=19200 vazias=15810 | sem adulto vizinho=12702 solo=2536 bioma=4545 copa=1268 umidade abaixo
   do piso=2954 umidade acima do teto=52 junco fora do canal=1301 coluna molhada e a especie nao e junco=624`.
   Os **40** buckets (8 motivos × 5 estados de espécie, a aritmética do **#205`), a soma batendo com as
   amostras, e **nenhum** bucket mudo: `vazias=15810` são as *colunas* sem amostra, não os motivos.
6. `semente exige adulto vizinho` — `passos=300 colunas_sem_pai=28800 nascidas_sem_adulto=0 vivas=0 |
   nascidas_com_adulto=540`. Nada nasce por decreto: 28 800 colunas (96 × 300) sem adulto ao lado
   produziram **zero** plantas, e as 540 do braço com vizinho provam que o campo sabia nascer — o par é o
   que impede a checagem de ser verde porque o passo não faz nada.
7. `desenhador nao escreve o mundo` — `edits=0->0 pending_meshes=0->0 triangles=219696->219696 |
   instancias=2553 frames=0+12`. As **12** cadências de `frame()` (`FRAMES_FX`, o nó se dirige sozinho pelo
   `_physics_process`) com o campo sujo, e o mesher não viu nada: o `triangles` é a régua que **não** vê
   instância, e por isso o par `instancias=2553` sai ao lado — é o **#204** com testemunha, escrito antes
   de correr e confirmado por ele.
8. `vegetacao nao escreve o mundo` — `edits_na_janela=0 emissoes=0 pastos=4 viva_antes=2553
   viva_depois=2711 canais=3`. A cláusula de versão do §6: zero escritas, **zero emissões** de
   `block_changed` (o campo não tem o que emitir), as quatro portas de pastagem abertas, `Channel.COUNT`
   continuando 3, e a população viva crescendo 158 plantas **sem** mover um voxel.
9. `instancias tem teto e numero` — `pools=4 teto_lido=4096 teto_publicado=4096 instancias=2553/2553
   escritos=2553 alem_teto=0 | capim=669 samambaia=5 junco=884 musso=995 pior_us=5877 us_por_quadro=511.2
   janela_us=33300 (colhido, nao asserido)`. O teto é lido **por nome** (`TETO_POR_ESPECIE` no nó == o
   publicado em `stats()`), `escritos == instancias` é a asserção que este item é desde o vermelho do
   `r1` (§7.1), e o custo sai marcado como colheita: `pior_us=5877` e `us_por_quadro=511.2` contra os
   **33 300 µs** da janela, ou seja **1,5 %** dela — o número que reabre o braço B do §8 continua sendo o
   `pior_us` passar a janela, e ele está 5,7× abaixo.
10. `censo por especie tem testemunha` — `buckets=40/40 | capim=881 samambaia=5 junco=1194 musso=1125 |
    idx_samambaia=2 lider=bioma=1514`. A espécie mais rara do mapa sai com **5** indivíduos e a recusa
    líder nomeada por índice, o que a sonda não conseguia dizer (§12, **#205**): zero com causa legível é
    verde, zero sem causa é testemunha-constante.
11. `morrer tem testemunha` — `passos=4680 alvo=4680 vida_minima=4000 folga=680 | mortas_idade=1142
    mortas_seca=0 idade_lida=4680 vivas=8682 ms=10281`. A folha "morrer" que a sonda nunca correu
    (`mortas_idade=0` em 1 200 passos, §12) agora tem **1 142** mortes por idade, envelhecidas pela própria
    transição do campo — `idade_lida=4680` é lido do estado, não escrito à mão — com `VIDA_PASSOS=4000` e
    folga de 680 passos para o `mortas >= 1` não depender de sorte.
12. `disturbio mata a coluna` — `cavou=true col=19,0 y=31 altura_antes=31 altura_depois=30
    especie_antes=3 depois=0 mortas_disturbio=0->1 due=0->0`. O item entra porque o §5 da folha o exigia
    com nome (linha **247** acima: a sonda percorreu o caminho que emite `block_changed` e devolveu
    `especie_antes=3 depois=3 mortas_disturbio=0`), e ele é a **terceira** folha do ciclo de vida com
    corrida: o voxel removido derruba a planta **pelo sinal do mundo**, não por um decremento chamado à
    mão — `due=0->0` prova que a fila de disturbio consumiu a coluna naquele mesmo passo.

Fechamento: `censo de checagens`, `todos os testes devolveram true`, `limpeza somente dos nós deste runner`
— os três do padrão (`_check(_checks + 1 == EXPECTED_CHECKS, …)` é a forma em
[`aether_reactions_test.gd:3303`](../../tests/aether_reactions_test.gd#L3303)), com as literais `palco_livre=true`,
`13/13` e `20/20`.

**Censo: 20 medido.** A aritmética da casa é abertura + gate + fechamento: **5 + 12 + 3 = 20**, com
`EXPECTED_CHECKS = 20` em `7df37d5:tests/vegetation_world_test.gd:84` (a perna 30b leva o censo a **21**,
agora na linha **90**) e `TESTS.size() == 13` (o bloco de abertura é **uma** função, cinco checagens — a forma em
[`water_world_test.gd:63-91`](../../tests/water_world_test.gd#L63-L91)). A página propunha **19** — **5 +
11 + 3** — e o um a mais não é remanejamento: é o item 12, que o §5 já obrigava por nome e a lista do gate
não tinha contado. O `13/13` da linha de fechamento é a testemunha de que as 13 funções correram, e o
`20/20` de que cada uma emitiu exatamente uma checagem no caminho executado (a cláusula do comentário de
linha 19 do runner). A régua de comparação é o vizinho: [`tests/water_world_test.gd:94`](../../tests/water_world_test.gd#L94)
continua em **36**, e nenhum dos três censo existentes
([`aether_reactions_test.gd:162`](../../tests/aether_reactions_test.gd#L162) = **367**,
[`af_bakeoff.gd:117`](../../tests/af_bakeoff.gd#L117) = **12**,
[`audio_test.gd:25`](../../tests/audio_test.gd#L25) = **84**) se move com esta perna — os quatro rodapés
da bateria estão em §13, e o `REF_BODY_SHA` ([`af_bakeoff.gd:97`](../../tests/af_bakeoff.gd#L97)) continua
o mesmo `5d23b65e…`, **idêntico nos dois braços** do bake-off corrido nesta ponta, porque nenhum voxel
mudou.

### 7.1. O vermelho que antecedeu o verde, com a causa na mesma linha

`.tools/veg30_gate_r1.log` — **23 113** linhas, mtime **02:55:27**, rodapé
`20 checagens 2 falhas 12/13 testes concluidos 32.997 s`, exit 1. As duas falhas:

```
FALHA instancias tem teto e numero pools=4 teto_lido=4096 teto_publicado=4096 instancias=2553/2553 escritos=0 alem_teto=0 | capim=669 samambaia=5 junco=884 musso=995 pior_us=4673337 us_por_quadro=399006.2 janela_us=33300 (colhido, nao asserido)
FALHA todos os testes devolveram true 12/13
```

**`escritos=0` contra `instancias=2553`** é o vermelho com a forma exata do defeito: o pool conta vagas e
nenhum transform chega à tela. A causa tem **uma** linha no arquivo
(`grep -c "Invalid assignment of property or key 'instances'"` = **1**):

```
SCRIPT ERROR: Invalid assignment of property or key 'instances' with value of type 'int' on a base object of type 'MultiMesh'.
   at: VegetationFx.setup (res://src/rendering/vegetation_fx.gd:126)
```

`MultiMesh.instances` é nome de Godot 3; em 4 é `instance_count` — e o `setup()` morreu na primeira
iteração do laço de pools, antes dos três `append`, deixando `_mm`, `_mmi` e `_pend_list` **vazios**. O nó
continua em `_physics_process` (à época `9fee893:src/rendering/vegetation_fx.gd:144`) marcando coluna, e cada
marca estoura o array vazio. As **2 565** linhas de `Out of bounds` seguintes são consequência, com o
histograma lido do arquivo e não da memória: **2 553** em `_marcar`
(`9fee893:src/rendering/vegetation_fx.gd:287`, `_pend_list[k]`, base `Array[Array]`) e **12** em `_grava`
(`9fee893:src/rendering/vegetation_fx.gd:222`, `_mm[0]`, base `Array[MultiMesh]` —
`FRAMES_FX` vezes um, o que fecha a conta em 2 565 e, com a linha de causa, nas **2 566** de
`SCRIPT ERROR`). O histograma do índice é a própria população: **`0` 669**, **`1` 5**, **`2` 884**,
**`3` 995** — os quatro números que a corrida verde imprime como `capim=669 samambaia=5 junco=884
musso=995`, somando **2 553** uma vez e os **2 553** do `instancias=` da mesma linha. A base dentro do
padrão é o que discrimina o sítio sem parear linha a linha — `grep -c "get index '0' (on base:
'Array\[Array\]')"` devolve **669** e a mesma consulta com `Array\[MultiMesh\]` devolve **12**; os sete
comandos, um por número, estão no §6 da folha de evidência. Contar `index '0'` nu no arquivo devolve
**681**, porque as doze de `_grava` também são índice `0`, de outra base — é a face do **#214** dentro da
própria folha, e a primeira versão deste parágrafo contava assim.

A correção é uma linha por sítio, em `6605f82` (`mm.instances = 0` → `mm.instance_count = 0` na linha
`126` daquela revisão — `6605f82:src/rendering/vegetation_fx.gd:126` — e o par
`if mm.instance_count != _vivo[k]` / `mm.instance_count = _vivo[k]` em `_grava`), com os dois comentários
que chamavam a grandeza de `instances` reescritos na mesma passagem. **Aquela forma durou três dias e
morreu de medida, não de gosto:** a sonda em janela da perna 30b mostrou que escrever `instance_count` é
um `resize()` que risca os transform já gravados, então o par saiu — a capacidade nasce no teto uma vez em
`4f11241:src/rendering/vegetation_fx.gd:153` e o que muda por quadro é
`visible_instance_count`, escrito **depois** das transform em
`4f11241:src/rendering/vegetation_fx.gd:284` (na árvore do pouso da 33 os dois portadores são
[`vegetation_fx.gd:339`](../../src/rendering/vegetation_fx.gd#L339) e
[`:473`](../../src/rendering/vegetation_fx.gd#L473), com a capacidade vindo da tabela `TETOS`
[`:96`](../../src/rendering/vegetation_fx.gd#L96) em vez de uma constante única)). O par vermelho↔verde é o que a
checagem 9 compra: a coluna movida entra na fila de escrita porque a **contagem desenhada** tem de mudar
na janela em que os transform mudam, e um `instances` mudo desenharia transform velho sem que nenhum outro
número da casa visse o problema — `triangles` não vê instância (**#204**), e `alem_teto=0` era verdade nos dois
braços. Não se silenciou nada: as 2 565 linhas ficaram no log, o log está arquivado, e o `pior_us` do
vermelho (**4 673 337 µs** — **140× a janela de travada** de 33 300 µs e **603× o `pior_us` do verde** da
mesma casca, `7750`) é o preço de o engine imprimir o próprio erro — número
colhido, não asserido, que é por que a cláusula de custo continua `colhido, nao asserido` e não virou
vermelho por causa dele.


## 8. O fork: como o campo chega à tela, decidido por número e registrado antes da linha

| braço | o que é | o que resolve | **o número desta `main` que o aceita, e o que reabre o rejeitado** |
| --- | --- | --- | --- |
| **A** (escolhido) | um `MultiMeshInstance3D` por espécie (4 nós-filho), malha montada no boot, transform reescrito **só** para coluna suja, com teto `SUJO_MAX` | campo inteiro desenhado com **4 draw calls**, sem tocar no mesher, sem escrever voxel, sem estado por planta | **aceito pela forma do estado que já existe**: o campo é por coluna (`PackedInt32Array` por atributo, índice `x + z·w`), com lista de sujo exposta por `dirty_count`/`dirty_at`/`dirty_clear` — ou seja, o A é o único braço que o vendedor já entrega de graça. Reabre o B se `pior_us` da colheita do item 9 passar **a janela de 33,30 ms** ([`24:697-699`](24-malha-orcamento-de-tempo.md#L697-L699), o par absoluto do §5.2) com o lote de `MUDANCAS_POR_PASSO` no teto |
| **B** | malha de plantas por chunk, reconstruída junto com a malharia do voxel (folha no `build_chunk_mesh`) | ordenação/frustum por chunk, zero transform por frame | **rejeitado com número lido**: um chunk deste mundo custa **45,04 – 152,74 ms** medidos ([`24:138`](24-malha-orcamento-de-tempo.md#L138), as 128 amostras do §2.2.2; o mesmo par reusado no fork do §3.3, [`24:383`](24-malha-orcamento-de-tempo.md#L383)), e o teto de [`:55`](../../src/world/voxel_world.gd#L55) é 8 000 µs com o laço já fatiado em níveis — pôr capim dentro é fazer a vegetação **entrar na fila de remalha que a perna 24 acabou de cortar**, e cada mordida em capim viria pedir remalha de 16×64×16. Reabre quando o A mostrar overdraw medido (sonda com janela, não headless) |
| **C** | vento/deslocamento de vértice na malha da planta (shader com atributo custom por instância) | o pedido do dono de "parecer vivo", com balanço | **não é desta perna, e o motivo é de fila**: a **Fase 3 do dossiê 23** já se declara dona de "vegetação viva" com vento ([`23-elevacao-visual-agua.md:295-300`](23-elevacao-visual-agua.md#L295-L300)), escolheu o portador — o `COLOR` opaco está cheio desde a Fase 2, sobra o **atributo custom `ARRAY_DATA`** ([`:370-375`](23-elevacao-visual-agua.md#L370-L375), e `ARRAY_DATA` não existe em `src/`: está na própria lista AUSENTES do log da régua, `docs/evidence/agua-realista-29/p29_regua_ids.log:79`) — e o §6 da 23 ([`:755`](23-elevacao-visual-agua.md#L755)) proíbe adiantá-la. Esta perna entrega o **nó** que ela vai usar; a colisão de arquivo é real e está no §9 |

A ordem não é preferência: A é a única folha que existe sem mexer em orçamento alheio; B mexe no orçamento da
24; C mexe na casa da 23. A regra da casa — a solução mais simples que preserva as propriedades — decide A,
e a propriedade a preservar aqui é **"o mundo desenhado é o mundo que existe"** (dossiê 24 §3.3) junto com
**"a vegetação não escreve no mundo"** (§6).

## 9. Fila: a posição proposta, o write-set real e o preço aceito

A fila viva declarada hoje ([`docs/planos/README.md:144-145`](README.md#L144-L145)) é
**22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 28 → 13**. A proposta desta folha é **um elo novo, sem mover os
existentes**:

**22 (4b → 5) → 27 → 30 → 18 → 20 → 28 → 13**

Lida junto com a folha 31 na mesma árvore (união `842c607`), a proposta das duas se compõe sem atrito:
**22 (4b → 5) → 27 → 30 → 18 → 20 → 31a → 28 → 31b → 13**, porque 31a pede lugar entre a 20 e a 28 e 31b
já tinha a 30 como predecessora. Nada aqui é decisão de fila — mandato 4.

O write-set lido em arquivo, não em preferência — é isso que decide o lugar:

| elo | escreve | choca com 30 em |
| --- | --- | --- |
| 22 Fase 4b/5 | `src/ai/`, `native/`, `tests/` e **três linhas de injeção** em `src/main.gd` ([`README.md:127`](README.md#L127), a linha da 22) | `src/main.gd` — choque de **merge** (ela não toca o bloco de render nem o `_sim_tick` que esta perna usa) |
| 27 | `src/main.gd` **e** `src/entities/wolf.gd` ([`README.md:131`](README.md#L131) — "depois da 26 e da 22 Fase 4b/5 e antes da 18"; §3.4 dela mexe nas bandas de spawn) | `src/main.gd`; **e é a folha que declara que a boca não come planta** (§5) — vem antes porque ela **fecha** a premissa da porta, não a abre |
| **30 (esta)** | `src/main.gd` (4 + 1 pontos), `src/rendering/vegetation_fx.gd` (novo), `src/world/vegetation.gd` (o rascunho, **se** o dono decidir que esta perna o leva), `tests/vegetation_world_test.gd` (novo) | — |
| 18 | `src/world/block_defs.gd` (id 17, tile 18), `src/world/voxel_world.gd`, o `PLANT`-voxel | **nenhum arquivo** com 30; choca em `main.gd` e no mesmo `block_changed` |
| 20 | `src/entities/wolf.gd`, `src/main.gd`, `src/items/inventory.gd`, `src/ui/hud.gd`, talvez `src/audio/audio_director.gd` | `src/main.gd`; **e é o primeiro comprador plausível da porta** (tabela de espécie) — por isso vem **depois** |
| 28 | `src/entities/`, `src/main.gd`, `src/world/world_gen.gd`, `src/world/block_defs.gd`, `src/audio/audio_director.gd` | `src/main.gd`, `world_gen.gd` (só se a 30 encostar em geração — não encosta) |
| 13 | a última pelo motivo de sempre: nenhuma mudança de `Channel.COUNT` cai no meio da fila | nenhum arquivo |

Por que 30 **depois** da 27: a 27 é a folha que fecha a pergunta "quem come o quê" com a lista real de
`DIG_MATERIALS`, e a porta do pastagem é a resposta à parte dela que diz que **flora não é tocada por
ninguém** ([`27-boca-da-toca.md:242`](27-boca-da-toca.md#L242)). Por que **antes** da 18: a 18 é dona do
`block_defs.gd` e do caminho do `PLANT`-voxel, e a 30 **não** pede nada disso — mas pede que a discussão do
id 17 não esteja no meio dela, e o `add(b, n)` do inventário (§5, `[OPEN]`) só tem comprador depois que a 18
decidir se existe item de fibra. Por que **antes** da 20: a 20 é a tabela de espécie que compraria `colher`,
e o vendedor tem de existir antes do comprador — a mesma razão pela qual a 26 pousou com o escoamento antes
de a fauna morder.

**Preço aceito, escrito antes do código (item 5 de "Branches", [`AGENTS.md:1920`](../../AGENTS.md#L1920)):**

1. **re-rome do gate** na árvore resultante de **cada** um dos cinco choques de `main.gd` acima, com o censo
   do runner novo re-medido lá, não aqui — o número de §7 hoje é **20 medido** nesta ponta (`3bf62c3`,
   bateria em §13) e volta a ser hipótese na árvore de cada merge, exatamente por esta cláusula;
2. a **18 re-rome** por causa desta, e **esta re-rome** por causa da 18: as duas drenam contra o mesmo teto
   de malha, e o `MESH_FRAME_BUDGET_US` é a régua onde as duas se medem (a 26 já escreveu essa dívida para a
   18 — [`README.md:130`](README.md#L130), "a 18 passa a drenar contra o teto de escoamento desta perna");
3. **a 23 Fase 3 escreve o nó desta perna** — é o único choque **de conteúdo** do lote, e não tem merge que
   o resolva: se o dono quiser vento, a folha `src/rendering/vegetation_fx.gd` é a mesma dos dois lados. A
   casa tem uma régua exata para este caso, e ela não é "ver depois": [`AGENTS.md:1923`](../../AGENTS.md#L1923)
   exige ordem decidida **antes** de abrir a segunda. A ordem que esta página propõe é **30 pousa, 23 Fase 3
   escreve por cima com gate próprio**, e fica registrado que a 23 **não** deve abrir o nó antes disso.

**Duas colisões que a pauta não tinha — e as duas têm hoje testemunha lida, não prevista.**

- **O número do dossiê é um namespace sem régua.** Esta página foi pedida como "30". Medido nesta árvore:
  `git branch --list "*-3*"` devolve **quatro** ramos — `docs/medicao-habitat-30` e `docs/medicao-habitat-30b`
  (as duas em `ce29250`, `git rev-list --count main..HEAD` lido por ramo = **0**, cada uma com worktree
  próprio, contra as **36** linhas de `git worktree list`), `docs/pauta-vegetacao-30` (esta folha, também a
  zero) e `docs/pauta-fauna-31`, que **deixou de estar a zero** no meio desta passada: comitou `f0f7263` às
  20:50:04 e abriu a própria folha. O índice da `main` (`ce29250`) ia até a linha da 29, declarava "Vinte e
  sete arquivos" na linha 3 e a fila viva na 133 — **nesta árvore isso mudou por esta mão**: o dossiê 30 e o
  31 estão em [`README.md:96-97`](README.md#L96-L97), as duas branches em
  [`:134-135`](README.md#L134-L135) e a fila viva desceu para [`:144-145`](README.md#L144-L145) — desceu
  mais uma linha quando a folha da irmã entrou e o parágrafo da fila virou dois. É o remédio
  do **#203** aplicado, e não a régua dele: continua sem existir varredura de **número de dossiê** nas três
  ferramentas da casa, e o sufixo `-30b` é a cicatriz de que outra mão já tropeçou no mesmo degrau.
- **A perna 31 era o comprador desta porta e não existia como documento; ela existe, e desde a união
  mora neste mesmo ref.**
  A §5 depende dela, então a dependência está declarada aqui em vez de embutida na frase. Lida em
  `git show f0f7263:docs/planos/31-necessidades-do-lobo-e-fauna-que-fecha-a-cadeia.md` enquanto ela só
  existia ali — branch `docs/pauta-fauna-31`, worktree `.qoder/worktrees/pauta-31`, **prosa e não link**
  porque nenhuma régua desta casa confere ponteiro entre refs; o merge `842c607` e a captura `33b1ad6` da
  ponta suja dela trouxeram a folha para esta árvore, e o link é `31-necessidades-do-lobo-e-fauna-que-fecha-a-cadeia.md`. O que ela devolve sobre esta porta: a 31 nomeia a
  **perna 30** como dona do gancho de colheita/adubo e declara que "o contrato é cross-referenciar, não
  escrever", e corta o comprador em **31b** — depois da 28 e **depois do pouso da 30**. Ou seja: a porta
  nasce com vendedor nesta perna e comprador declarado duas pernas atrás, que é o motivo pelo qual a §5
  mantém a checagem do consumo escrita como **vazia com dono**, e não como verde.

## 10. O rascunho: o que fazer com uma folha que não é desta mão

**【leição de quando a seção foi escrita, hoje superada — ver a Emenda abaixo】** O arquivo **não foi
editado, não foi comitado, não foi deletado e não foi copiado para esta branch**
(`git status --porcelain` nesta worktree: vazio; `src/world/vegetation.gd` não existe aqui). Esta página o
tratou como tratou a `main`: **leitura**. As consts citadas no §4 são dele, as três fontes de distúrbio do
§5 são o comentário dele, e o `_aptidao` que chama `_ler_ambiente` é a resposta que o autor deu a si mesmo.

Três destinos, e a casa só aceita um sem decisão nova do dono:

- **(a) a 30 leva o rascunho para dentro** — o `feat/…-30` comita `src/world/vegetation.gd` como commit 1,
  com a autoria do desenho registrada na mensagem e no status. **Custo honesto**: a linha comitada é de
  outra mão, então o gate dela (§7 itens 2–6) nasce **vermelho na árvore do rascunho**, não na desta
  pauta — e isso é exatamente a promessa da 26 ("as oito checagens nascem vermelhas"; aqui o vermelho
  inclui o comportamento de um arquivo que **ainda não tem** teste, nem censo, nem pin, nem `--import`).
- **(b) o autor do rascunho pousa o estado como perna própria, e a 30 vem depois só com o nó + a porta.**
  É o que o comentário do rascunho pede (ele declara que a metade do `block_defs.gd` é de outro escritor e
  a dele é o campo). **Custo**: dois elos na fila em vez de um, e a janela entre eles é o período em que a
  classe existe sem ninguém desenhando — estado vivo, zero pixels.
- **(c) a pauta da 30 espera decisão do dono.** O nome `Vegetation` está tomado pela ClassDB (§2, último
  parágrafo), então **não existe** a quarta opção "esta perna escreve a própria classe": duas declarações
  homônimas não coexistem, e renomear uma delas seria reescrever o arquivo de outra mão sem permissão.

**Emenda (2026-12-02), com o destino (a) exercido.** A frase acima é a leitura do dia em que a seção foi
escrita e **deixou de ser verdade** com a palavra do dono — *"co tinue o que faltou e deixe o game com
arquivos novos pois vou testar amanha pra ver se foi aplciado o uqe eu pedi"*. Não é decisão desta folha:
é o (a) que a lista acima já descrevia, e o custo que ela cobrava está pago com log. O que houve, com as
letras:

- **O commit.** `314e89d` (*"Adocao do rascunho de Vegetation: o estado vivo entra com a autoria do
  desenho nomeada"*, `Wed Dec 2 01:47:39 2026 -0400`) entra **`src/world/vegetation.gd` 755 linhas** e o
  `.uid` dele — `2 files changed, 756 insertions(+)`, zero remoção. A autoria do desenho é nomeada na
  mensagem, como o (a) pedia.
- **A identidade de bytes, conferida por dois caminhos.** O rascunho vivo da primária está em **755**
  linhas / **29 981** bytes / md5 **`18b1280dfa0906d8f43cf4b68befd4c5`** (mtime `2026-12-01 20:36:36`);
  `git show 314e89d:src/world/vegetation.gd | md5sum` devolve **o mesmo** `18b1280d…` e
  `diff <(git show 314e89d:…) /c/Aetherfall/src/world/vegetation.gd` devolve **vazio**. Ou seja: a adoção
  não reescreveu uma linha do que outra mão escreveu — o que está no commit **é** o arquivo da primária,
  e o que a primária tem hoje (ainda `??`, ainda 755) é o que a branch tinha no instante do commit.
- **O que o (a) previu e o que a corrida devolveu.** A bala dizia que o gate "nasce **vermelho na árvore
  do rascunho**". Nascendo vermelho, ele nasceu **em outro lugar**: o `gate_r1.log`
  (§7.1, arquivado em [`../evidence/vegetacao-viva-30/gate_r1.log`](../evidence/vegetacao-viva-30/gate_r1.log))
  fecha `20 checagens 2 falhas 12/13 testes concluidos 32.997 s` com **uma** linha de causa
  — `Invalid assignment of property or key 'instances' … at: VegetationFx.setup
  (res://src/rendering/vegetation_fx.gd:126)` — que é **API de Godot 3 no desenhador que esta mão
  escreveu**, não comportamento herdado do estado. O rascunho passou pelo gate sem vermelho próprio:
  `grep -cE "^[[:space:]]*OK"` no arquivo devolve **18** contra **2** `FALHA`, e as duas vermelhas são
  `instancias tem teto e numero` (o pool do desenhador, com `escritos=0` sobre `instancias=2553`) e o eco
  `todos os testes devolveram true 12/13` — nenhuma checagem de estado, de semente, de aptidão, de censo,
  de morte ou de distúrbio precisou de linha no arquivo adotado para ficar verde. Isso muda o diagnóstico,
  não a cláusula: o (a) continua sendo o caminho pelo qual uma linha de outra mão entra com teste, censo e
  pin próprios.
- **O preço que o (a) cobrava e que esta perna não pagou inteiro.** A folha prometia que o arquivo entrava
  "sem teste, nem censo, nem pin, nem `--import`". O teste e o censo existem agora (§7, **20** checagens no
  runner novo, `tests/vegetation_world_test.gd` 926 linhas); o **pin** em clone limpo **não** — ele é
  débito escrito na seção do pouso, e a bateria desta folha (§13) correu em worktree, com os vermelhos do
  **#38** que todo worktree tem.
- **A face do #214 que esta passada achou em si mesma.** A linha do §12 que publicava o rascunho como
  **755** / `e74686d4…` estava **certa** e mesmo assim ficou errada nesta folha: o `sha256sum` do arquivo
  vivo da primária devolve `e74686d45d21b12057b48a9e23859fb61257b3cbaa819fe3158cf3d8b60ce3c3`, e o
  `md5sum` devolve `18b1280dfa0906d8f43cf4b68befd4c5` — **dois números verdadeiros para a mesma
  linha de bytes**. Esta mão conferiu por `md5sum` (o caminho que o `git show | md5sum` da adoção usa),
  não casou com o valor publicado e **reescreveu a linha para o md5**, trocando um número correto por
  outro correto e deixando a **família do digesto** nomeada em nenhum dos dois lugares — que é o **#28**
  aplicado a hash, não a linha: um sufixo de 8 hex sem algoritmo não é conferível por comando nenhum, e
  foi lido como md5 porque o comparador era md5. As duas ocorrências ficam agora com o algoritmo escrito
  (sha256 para o instantâneo de **717** e para o rascunho de **755**, md5 onde a comparação é com o
  carimbo da bateria). O que **não** muda: `94bd4793…` do instantâneo de 717 confere
  (`sha256sum .qoder/worktrees/med-habitat-30/src/world/vegetation.gd`, **717** linhas, **27 457** bytes,
  mtime `2026-12-01 20:29`) e o §12 continua reproduzível.

**O que esta página declara que não tira do rascunho**: nenhum código **de dentro da página**, nenhum
número de corrida, nenhuma asserção de comportamento. Os números do comentário dele (`sem_pai=251928`,
`mortas_seca=0` com 9 005 vivas) são citados **como declaração de código não versionado** — `[MEDIDO EM
OUTRA ÁRVORE]` na etiqueta desta casa — e nenhuma checagem desta pauta foi desenhada para passar com eles.
A adoção levou o **arquivo** para a branch; não converteu nenhuma daquelas frases em número medido: as
quatro grandezas continuam sem corrida nesta árvore, e o §12 traz o que a sonda de habitat devolveu no
instantâneo de **717**, que é outra revisão do mesmo arquivo.

## 11. Índice de furo aberto por esta folha

A varredura que a casa manda correr ([`AGENTS.md:1465-1471`](../../AGENTS.md#L1465-L1471), regra 1: índice é
namespace móvel, conferir em **todas** as refs e pelo **verbo**) foi corrida **quatro vezes** nesta folha, e a
diferença entre as corridas é justamente o preço que a regra existe para pagar. **Foto 1, ~20:45
local**: o scan pelo verbo para em **#147**, o nu vai a **#195**, e `#196`–`#199` devolvem
`refs-com-hit=0` — foi aí que esta folha escreveu os seus números. **Foto 2, ~20:53**: o mesmo corpus, agora
com **131** refs, devolve **#196–#201 ocupados** — a `refs/heads/docs/pauta-fauna-31` comitou
`f0f7263` às **20:50:04** levando os seis. Esta folha **sobe** para **#202–#206**, no precedente que a
própria regra conta (**#88–#91** colidiram e subiram para **#95–#98**). O **#201** fica de folga porque a
folha da 31 o declarou (`#201` fica de folga, no costume da casa, linhas 614–640 do arquivo dela, lidas com
`git show` — o arquivo estava **fora desta árvore** até o merge `842c607`, que o trouxe), e folga alheia não se reusa. **Foto 3, depois do
re-rome desta folha**: a irmã corre o scan **por ref** e recebe `refs-com-hit=0` para **#202–#206**; é a
varredura **por arquivo** — `grep -rl "#[0-9]" --include=*.md C:/Aetherfall/.qoder/worktrees C:/Aetherfall/docs`
— que devolve `arquivos-com-hit=3` e lhe mostra os cinco já tomados por esta folha (a 30, o índice
`docs/planos/README.md` desta árvore, e a própria 31). O ref não vê porque esta
página é `??` em `git status --porcelain docs/planos` e `git rev-list --count
main..docs/pauta-vegetacao-30` continua **0**: **a varredura por ref só enxerga quem comitou**. Ela cede e
sobe para **#207–#213**, declarando **#212** como folga nova e deixando o **#201** onde ficou. A colisão de
correção é o **#213** da irmã, e ele é a mesma família deste **#202**: a régua é foto, e a foto de uma branch
é cega à folha não rastreada da outra. Re-corrida **agora**, com o sexto escrito: o scan por ref ainda para em
**#201** sobre os **131** refs vivos, o por arquivo vai a **#214** — e `grep -rl "#214" --include=*.md` devolve
**3** arquivos, os três desta perna (a folha, o readback e o índice). A simetria é o achado, não o número: os
sete números da irmã (`#207`–`#213`, seis furos e a folga que ela declarou) e o sexto desta (`#214`) estão
**todos** em árvore de trabalho e em **nenhum** ref, porque
a renumeração da 31 é posterior ao commit `f0f7263` e esta página continua `??`. **Foto 4, depois do commit
que fecha esta folha**: **132** refs vivos, `git rev-list --count main..docs/pauta-vegetacao-30` = **1**,
`git status --porcelain -- docs/planos docs/evidence` **vazio**, e o scan por ref devolve `refs-com-hit=1`
para **#202–#206** e **#214**, todos em `refs/heads/docs/pauta-vegetacao-30`. A face publicada continua
verdadeira para a irmã — **#209–#211** seguem em **nenhum** ref, só na árvore dela — e deixa de ser
verdadeira para esta mão: **comitar cura a cegueira do ref sobre a própria folha**. O **#215**, aberto
nesta mesma passada depois do `0488422`, é a foto repetindo: ele está na folha, no readback e no índice da
árvore de trabalho e em **nenhum** ref até o commit que fecha esta folha, que é exatamente a assimetria que
o **#202** existe para punir. O commit fechou, e a cura tem número: re-corrido nele, o `git grep` por ref
devolve **3** arquivos carregando o índice e a contagem de commits da branch sobre a `main` passa de **1**
para **2** — a face publicada do parágrafo acima vale para o `0488422`, e esta linha é a testemunha de que
ela envelheceu na hora, que é o que o **#202** diz que acontece com foto de índice. A foto acrescenta ainda
uma face para o **#202**, e ela é nova: `#207`, `#208`, `#212` e `#213` aparecem no scan por ref **porque esta
página os cita** no parágrafo acima, não porque a dona os comitou — o hit não distingue quem **abre** o
número de quem o **menciona**, então a varredura por ref vê como ocupado um índice que não existe em
nenhum arquivo de origem, e vê como ausente o índice da própria folha enquanto ela não comita. Dono: o mesmo
do **#202** (arrumação da régua), com a conduta escrita antes do próximo uso: **quem declara um índice livre
filtra pelo arquivo que o abre** (`**#NN — ` em prosa), não por qualquer ocorrência do número. Os temas não se tocam: os cinco furos da 31
são cadência do lobo, taxa de desvio, dono de carcaça, regex de crença, gate de uivo, mais a cegueira da
varredura; os sete daqui são régua de índice, número de dossiê, réguas de malha que não veem instância,
recusa sem espécie, predicado de copa lido na altura errada, testemunha recortada e bucket congelado.
**Foto 5, a da união** (*"faz a união das duas árvores de pauta"*, 2026-12-02): as duas folhas passam a
morar no mesmo ref, o total vai a **132** refs (**41** locais), o scan por ref vai a **#215** e o por
arquivo também, e **#216** devolve hit **0** nos dois — os números desta folha deixam de ser foto de uma
só mão: `#202`=**2**, `#203`=**2**, `#204`=**3**, `#205`=**2**, `#206`=**4**, `#214`=**3**, `#215`=**4**
refs, com `arquivos-com-hit` **3** para `#202`/`#214` e **4** para `#206`/`#215`. O oitavo número desta
folha é a ficha no fim do §11, e ele nasce dessa janela que a união consultou.

**Uma divergência de índice medida entre as duas árvores, e ela não é defeito de nenhuma:** o
`docs/planos/README.md` desta árvore tem as linhas **30** e **31** (e a frase da linha 3 contando **28**
arquivos e **29** linhas), enquanto o da irmã — HEAD `f0f7263`, `git status --porcelain --
docs/planos/README.md` **vazio**, `grep -E '^\| (30|31) \|'` com **zero** ocorrências — não tem nenhuma das
duas. O índice, portanto, tem **duas** versões vivas e nenhuma régua que o diga: quem pousar
primeiro leva o seu, e o outro **re-derive a linha do índice no re-rome** (item 5 de "Branches"). É o
**#203** no objeto, não no índice: o número do dossiê já foi resolvido, o *arquivo* do índice não tem dono
declarado. Dono desta folha, e o remédio é de fila, não de texto: as duas pautas escrevem no mesmo
`docs/planos/README.md` e isso é item 6 de "Branches" — um escritor por arquivo por branch — com a ordem
decidida **antes** do pouso de qualquer uma. **Depois da união a divergência medida acima não existe mais
nesta árvore**, e por um caminho que nenhuma das duas folhas previa: `842c607` trouxe o `f0f7263` para
dentro, `33b1ad6` trouxe a ponta suja e `a8a8402` reconciliou o arquivo — a linha 3 hoje conta **29**
arquivos e **30** linhas, a 31 tem linha própria (`README.md:97`), e o ref da irmã continua em `f0f7263`
carregando a numeração velha, dito isso na própria linha. O que continua aberto é a **falta de régua**:
nada no corpus confere que o índice tem uma versão só — face do **#213** da irmã, que é a varredura cega à
folha não rastreada.

| | |
| --- | --- |
| **(a)** a régua do próprio AGENTS, literal: `git grep -h -oE "furo #[0-9]+" $(git for-each-ref --format='%(refname)' refs/heads refs/remotes) -- '*.md' \| grep -oE "[0-9]+" \| sort -n \| tail -3` → **`97 98 147`** (com `tail -5`: **`97 97 97 98 147`**) |
| **(b)** varredura ampla `#[0-9]{2,3}\b` no mesmo corpus — **130** refs na foto 1, **131** na foto 2 → `… 193 194 195 502 582 583` (foto 1) contra `… 195 196 197 198 199 200 201 502 582 583` (foto 2) |
| **(c)** foto 1: `#196`→`0`, `#197`→`0`, `#198`→`0`, `#199`→`0`. Foto 2: `#196`…`#201`→hit **só** em `refs/heads/docs/pauta-fauna-31`, e `#202`→**0**, `#203`→**0**, `#204`→**0**, `#205`→**0**, `#206`→**0** |
| **(d)** a guarda de artefato que a regra 1 manda fazer (descartar pelo **verbo**, não pelo `#NN`): `git grep -E "svchost#19[0-9]"` no mesmo corpus devolve **vazio** — nada nesta faixa é linha de serviço do Windows |
| **(e)** 502/582/583 **não** são furos: são índices de corrida do bake-off; e `#193`/`#195` vivem em `docs/melhorias-status.md` escritas como `**#192**`/`**#195**`, **sem** a palavra "furo" antes — por isso o item (a) não as vê |

**#202 — a régua que a casa publicou para "o índice é namespace" enxerga 48 números a menos do que os que
existem.** Medido nesta árvore: o scan **pelo verbo** para em **#147**; o scan **nu** vai a **#195**. A
regra de 2026-11-26 foi escrita exatamente porque **#88/#89/#90/#91** colidiram e subiram para
**#95–#98**, e ela manda conferir "pelo verbo que acompanha o número" — mas o verbo **não está presente** na
maioria das folhas novas, que escrevem `**#192**` dentro de uma célula de tabela. Uma perna que cumpra a
regra à letra recebe licença para reclamar **#148–#195**, todos ocupados. Dono: a arrumação da régua (a
mesma classe do **#190**, **#191** e **#195**, todos "furo da régua"); esta folha **não** toca `tools/`.
Regra de conduta que sai daqui, com o custo medido nesta própria folha: **o scan que declara furo livre é o
nu, conferido contra o do verbo, e ele é foto — a foto vence em minutos.** Esta página escreveu em
`#196`–`#200` com `refs-com-hit=0` às 20:45 e encontrou os seis tomados às 20:53. A varredura tem de ser
**re-corrida no minuto do commit**, não no minuto da redação. A **foto 4** do topo desta seção acrescenta a
segunda face do mesmo defeito: o scan conta **menção**, não **abertura** — quatro ids citados por esta folha
aparecem como hit de ref sem que a dona deles tenha comitado nada.

**#203 — o número de dossiê é um namespace sem nenhuma régua, e ele já colidiu duas vezes na mesma hora.**
Medido às 20:45: `git branch --list "*30*" "*31*"` devolve `docs/medicao-habitat-30`,
`docs/medicao-habitat-30b`, `docs/pauta-fauna-31` e `docs/pauta-vegetacao-30` — **quatro** ramos, três mãos,
todos em `ce29250` com `git rev-list --count main..` = **0**, e **nenhuma** `.md` em qualquer ref nomeando
`habitat-30`, `fauna-31` ou `vegetacao-30`. Medido às 20:53: a `docs/pauta-fauna-31` **não está mais a zero**
— comitou `f0f7263` e abriu `docs/planos/31-necessidades-do-lobo-e-fauna-que-fecha-a-cadeia.md`, que no §10
declara que "não há `docs/planos/30-*.md`" e que "o número 30 está **reservado no ar**", nomeando os dois
ramos de pauta desta região. Lida agora, a folha da irmã tem as duas coisas: o commit `f0f7263` ainda escreve
"**Não há `docs/planos/30-*.md`**" e "o número 30 está **reservado no ar**" (linha 656 e 658, `git show`), e
a árvore de trabalho dela — **não comitada**, lida em `.qoder/worktrees/pauta-31` — já trocou a bullet para
"A folha 30 existe, e não está nesta árvore". Ou seja: **a 31 escreveu a existência da 30 antes de a 30
existir no índice**, e a 30 existia como folha desta branch sem que o índice a conhecesse. Isso mudou por
esta mão: o índice da `main` ia até a linha da 29 ("Vinte e sete arquivos" na linha 3, fila viva na 133) e
**nesta árvore** traz as duas linhas de dossiê em [`README.md:96-97`](README.md#L96-L97), as duas branches em
[`:134-135`](README.md#L134-L135) e a contagem corrigida na linha 3 — o que **fecha a colisão e não fecha a
falta de régua**: as três varreduras conferem ponteiro, âncora e identificador, e **nenhuma** verifica se o
número do dossiê já foi dado. Dono: o dono do índice, com o registro já feito nesta passada; a régua em si
fica aberta, na mesma família do **#202**. Reabre, com número medido agora: `git branch --list "*-3*"`
devolve **quatro** ramos — **três** deles do dossiê 30 — e o glob que esta folha publicava antes,
`git branch --list "docs/*-3[0-9]"`, devolve **três** e **perde** `docs/medicao-habitat-30b` justamente por
causa do sufixo que é a assinatura da colisão: um `*` a mais no padrão é a diferença entre ver o conflito e
não vê-lo.

**#204 — as réguas de geometria e de frame da casa são do mesher, não da cena: um `MultiMesh` é invisível a
todas elas.** Medido nesta árvore: [`triangle_count()`](../../src/world/voxel_world.gd#L1097) percorre
`chunks` e nada mais; [`diagnostics()["triangles"]`](../../src/main.gd#L1459) é essa função;
[`REF_TRIANGLES = 219696`](../../tests/af_bakeoff.gd#L73) e
[`"agua nao muda a malha"`](../../tests/smoke_test.gd#L649) a comparam consigo mesma;
[`MESH_FRAME_BUDGET_US`](../../src/world/voxel_world.gd#L55) tem **duas** guardas, ambas dentro de
[`process()`](../../src/world/voxel_world.gd#L784) ([`:797`](../../src/world/voxel_world.gd#L797), [`:812`](../../src/world/voxel_world.gd#L812)), mais a
constante, um comentário e uma menção de prosa em
[`world_gen.gd:821`](../../src/world/world_gen.gd#L821), e
`grep -rn MESH_FRAME_BUDGET_US src/rendering` devolve
**vazio**; dos três nós de render, dois publicam contagens
([`water_fx.diagnostics()`](../../src/rendering/water_fx.gd#L166),
[`rain_fx.diagnostics()`](../../src/rendering/rain_fx.gd#L89)) e um não publica nada
([`AetherViz`](../../src/rendering/aether_viz.gd#L1) — nenhum `diagnostics()`). Consequência: toda frase
desta casa que diz "a malha tem teto" é **do mesher**, e uma perna de geometria instanciada passa por cima
delas sem mover um número. Dono: esta perna, com a colheita do §7 item 9 pagando o número. Reabre a
discussão geral se `instancias` ou `pior_us` do `diagnostics()` mostrar custo de cena acima da janela de
**33,30 ms** — o que é um número do §5.2 da 24, medido lá, e não desta folha.

**#205 — os contadores de recusa agregam por motivo sobre todas as espécies, então uma espécie que nasce
zero é indecodável pelo instrumento publicado.** Medido na sonda (§12): `samambaia=0` no boot **e**
`samambaia=0` depois de 60 s com `vivas=6220` e `nascidas=2776`, enquanto a linha de recusas do mesmo passo
é global — `_recusas` são 8 slots indexados pelo **motivo**, sem dimensão de espécie. O autor do rascunho já
pagou este preço e escreveu a cicatriz **em duas versões do mesmo arquivo**, e a casa exige dizer em qual:
na **selada de 717 linhas** o docstring do `COPA_OK` conta que "toda coluna sombreada servia ao capim (110 <
umidade < 235) e a samambaia — testada depois — nunca ganhava uma célula" (linhas **99-105** daquela
árvore); no rascunho de **755** linhas, hoje na primária, o comentário de `_ler_ambiente` diz que a
samambaia "nasceu zero plantas em 9 005 (`samambaia=0`, veg_probe run 3)" e descreve o pilar descido
(linhas **452-457**, lidas com `sed`, não com `git show`: **nenhuma das duas versões está em ref**). As duas
falam do mesmo zero, e **o zero continua nesta semente**. A causa só pôde ser deduzida (**#206**) porque
esta sonda **também** varreu o relevo e publicou `copas=0` na linha anterior — duas leituras que o runner
não terá: quem corre só o campo vê `copa=%d` e não pode dizer de qual espécie nem de qual branch veio. A
dedução, além disso, vale **só para a shape de 717**: nela `_e_copa` é falso em todo voxel do mapa, então a
branch `COPA_OK==2` nunca dispara e o bucket é unívoco por azar de geometria. Na shape do rascunho de **755**
as duas branches ficam simultaneamente vivas e o agregado passa a ser ambíguo de verdade. Dono: esta perna,
com o §7 item 10 pagando o número. Custo de quem chega depois: zero — a régua é uma linha em `stats()`.

**#206 — a divergência que esta folha publicou era do seu próprio predicado: `surface_height` devolve o
topo da copa, e a autoridade do gate é o chão descido.** A versão anterior deste bloco afirmava que as
**`copa=1261`** recusas do rascunho "só incrementam onde o `_e_copa` dele é verdadeiro". **Falso por leitura
do arquivo selado**, e a correção cabe na mesma linha que o desmentiu: `REC_COPA` tem **duas** branches
excludentes — `COPA_OK[sp] == 1 and not _e_copa` e `COPA_OK[sp] == 2 and _e_copa`, linhas **512-515** da
versão de 717, forma idêntica às **538-541** do rascunho de 755 (as duas lidas com `sed`: nenhuma das duas
versões está em ref) — e `COPA_OK = [0, 2, 1, 0, 0]` dá `1` **só** à samambaia e `2` **só** ao capim. Como a
minha varredura devolve **`copas=0`** sobre as **16 384** colunas, `_e_copa` era falso em todas as **4 980**
varridas, a branch `==2` jamais disparou, e os **1 261 são todos samambaia recusando por falta de copa**. E o
que desfaz a "divergência" está **uma linha acima** da que eu li no mesmo log: `topo 1=7960 3=60 4=2522
5=4913 7=929` — **929 colunas (5,67 %) têm `LEAVES` como próprio topo**, nenhuma tem `WOOD`. Não há dois
leitores do mesmo voxel discordando: a janela `+1..+2` está fadada a devolver zero num mundo onde a folha **é**
o retorno da função. O rascunho de **755** mede a mesma grandeza por conta própria — "466 de 8 192 com topo
`LEAVES`", **5,69 %**, no comentário de `_ler_ambiente` — e
[`world_gen.gd:1124`](../../src/world/world_gen.gd#L1124) é quem gera o tronco de 4 a 6 que
faz o pilar. Duas árvores, duas amostras, mesma razão, **nenhuma cópia da outra** — o que transforma o achado
de "contradição entre estado e pauta" em "a pauta mediu a janela errada e o log tinha a resposta".

**O que o gate nomeia**, e é o que o §7 item 4 passa a exigir: a autoridade é o **chão descido** — `_e_topo`
depois do laço do pilar — porque é a altura em que a planta tem solo debaixo de si, e o rascunho já carimbou
a consequência para o desenhador no comentário das linhas **185-188**: "o chão de uma coluna sob folhagem é
**3 a 8 voxéis** abaixo do `surface_height` daquela coluna, e o desenhador que chamasse `surface_height` de
novo plantaria a samambaia **em cima da folha**". `surface_height` continua a autoridade do **topo** para
locomoção, rastro e spawn — o papel que a 27 e a 28 lhe dão — e as duas alturas passam a ter nomes
diferentes no estado (`_e_topo` descido × `surface_height` do mundo), que é a asserção que a checagem tem de
fazer, não uma escolha de gosto. **Custo, com a régua que muda**: a shape de 717 custa 11 consultas à coluna
seca e 7 à molhada (`boot_leituras=46512` / `varridas=4980` = **9,34** de média, linhas 17 e 15 do log); a
shape de 755 custa `9 + k` à seca e `5 + k` à molhada, `k` = profundidade do pilar (`0` em 94,33 % das
colunas, `3…8` nas de copa). Ou seja: **a média cai** (menos duas consultas cegas por coluna) e **o pior por
coluna sobe a 17** — e o que o §7 item 3 tem de carregar em `leituras_por_passo` é o **pior**, não a média que
a sonda já publicou. Reabre, com número: a corrida do rascunho de 755 nesta semente tem de devolver
**`samambaia > 0`** nas duas janelas; enquanto ela não rodar, o zero continua o fato publicado (§12) e a
causa continua deduzida, não medida. A corrida está bloqueada pela janela ocupada, e a consulta foi refeita
**às 22:1x**: os mesmos `pid=50384` / `pid=51528` de **20:31:11** seguem vivos, o primeiro com **1 366 s**
de CPU acumulados contra **75** bytes de log — só a linha do banner, nenhum `SONDA30` — e a regra de medição
serial da casa vale antes do desejo de fechar a asserção. Não se fechou a régua com um par que não existe, e
não se encerrou o processo alheio para liberar a mesa: a janela é do dono.

**#215 — um bucket de recusa que para de se mover é testemunha-constante dentro do contador**, e a casa só
tem régua para a testemunha no arquivo. Medido nas duas linhas do mesmo log: `copa=1261` no boot e
**`copa=1261`** depois de 60 s, enquanto os outros **seis** buckets andam — `sem adulto vizinho` 0 →
**66 527**, `solo` 2 448 → 3 426, `bioma` 4 548 → 4 581, `umidade abaixo do piso` 2 868 → 3 853, `umidade
acima do teto` 31 → 299, `junco fora do canal` 1 270 → 1 481, `coluna molhada e a especie nao e junco` 601 →
1 019. Aqui o congelamento tem causa (a branch `==2` nunca dispara e a `==1` esvazia: samambaia não planta —
**#206**), mas **número que não muda é indistinguível de número que nunca é escrito**, e é o **#44** com outra
pele: lá a chave errada virava constante no `diagnostics()` de outro processo; aqui um bucket do `stats()`
congela por um motivo que só a leitura de duas linhas vizinhas do mesmo arquivo desfaz. Dono: §7 item 5
(`recusa_nomeia_toda_amostra`), que passa a exigir que **todo bucket que pode disparar se mova** entre dois
instantes em que a espécie que o dispara também se move — asserção que só fica expressável dentro do runner
com a dimensão motivo × espécie do item 10, e não com o agregado de hoje. Reabre, com número: a shape de 755
tem as duas branches de `REC_COPA` simultaneamente vivas (929 colunas de copa existem), então `copa` parado
entre dois snapshots naquela árvore **não** tem explicação geométrica.

**#214 — a testemunha de uma corrida pode ser **encolhida** no arquivo, e a prosa continua publicando o
número do arquivo grande.** Medido ao selar a pasta: o `sonda_vermelho_instrucao.log` que entra no
`artifacts.sha256` tem **17** linhas, **1 032** bytes, **1** bloco `SCRIPT ERROR` e uma sentinela final
**`240333`** cuja grandeza ninguém registrou; o log completo daquela corrida media **93 MB**, e a frase que o
readback publicava afirmava "**222 954** `SCRIPT ERROR`". Nenhum dos dois números tem arquivo selado que os
re-produza — o que o excerpto sustenta é a **causa** (o backtrace `is_solid ← surface_height ← _initialize`
nomeia o caminho do `--script` que não inicializa a mesa de blocos), e causa é o que o gate precisa. É o
**#97** por outro lado: lá o instrumento **pisava** a testemunha pelo nome fixo; aqui a cópia **recortou** a
testemunha e o número da prosa ficou órfão. Dono: esta folha, e o remédio é de escrita, não de código — **o
número publicado ou cabe no arquivo selado, ou a frase diz que não cabe** (esta passada fez as duas coisas:
recortou a frase e selou o recorte com o tamanho dele). Reabre, com número: um readback que publique contagem
de erro, bytes ou tempo sem que o arquivo do selo imprima a mesma linha.

**Duas faces saíram da conferência feita ao selar, e a segunda é um débito desta própria folha.** (a) A linha
`GODOT_EXIT=0` que o §12 e o readback publicavam **não existe** no log selado: `grep -c GODOT_EXIT
sonda_ce29250_717.log` devolve **0** nas **24** linhas do arquivo, e o que o log decide é `SCRIPT ERROR` **0**
com **16** linhas `SONDA30`. O exit foi lido do console no momento da corrida — e console não é artefato. A
re-corrida que põe a linha dentro do arquivo (`echo "GODOT_EXIT=$?" >>` no próprio log) não foi corrida
agora: `Get-CimInstance Win32_Process -Filter "Name like '%Godot%'"` dava **dois** processos vivos às 21:1x
desta passada, e uma janela concorrente contaminaria as medidas de tempo que o arquivo já carrega — a regra
de medição serial desta casa vale antes do desejo de fechar a asserção. (b) O maior log desta máquina é de
**outro** instrumento e não testemunha nada daqui: `.tools/veg_probe2.log` da primária tem **1 403 007**
linhas, **82 356 437** bytes e **140 301** linhas com `SCRIPT ERROR` (`grep -c`, que é contagem de **linhas**,
não de ocorrências), mtime **20:19:17** — a família `veg_probe`, anterior à sonda de habitat (20:39–20:40). Ele não é o arquivo dos **222 954** nem o dos
**93 MB**, e a diferença entre os dois conjuntos é a prova de que a frase saiu de memória e não do selo. O que
o selo sustenta, conferido linha a linha nesta passada: as **16** linhas `SONDA30` do readback são **idênticas**
às do arquivo (`diff` vazio desconsiderando o espaço final que o log escreve), e a importação a frio ganhou o
próprio artefato (`_veg_import.log`, **336** linhas, `SCRIPT ERROR` **0**, `ERROR` **4**, terminando em
`[ DONE ] loading_editor_layout`) — testemunha de arquivo no lugar da asserção de console.

**#216 — uma corrida que não imprime não tem testemunha de que correu, e um `pid` vivo não é essa
testemunha.** Medido às **01:20** de 2026-12-02, sobre a janela que a união consultou: `51528` (console)
criado em 2026-12-01 **20:31:11**, filho `50384` (engine) no mesmo instante, ambos
`res://.tools/_veg_habitat_probe.gd`, pai `bash` **42296** ainda vivo, **3 940 s** de CPU no filho e **0**
no pai de console. Nenhum `.log` em `.tools/` da primária tem mtime depois de **20:42**, e os dois arquivos
abertos às **20:31** (`_cg1.log`, `_cg2.log`) têm **75** bytes cada — só a linha do banner. São **4 h 49
min** sem uma linha de saída, sem `SONDA30` e sem veredito, e nada na casa distingue "ainda rodando" de
"travou": o `pid` diz que existe, o mtime diz que parou, o exit do pai não diz nada. É a mesma família do
**#44** e do **#215** — testemunha que vira constante — com a diferença de que aqui a constante é a
**ausência**. A consequência é de conduta, não de curiosidade: é esta janela que prende as duas passadas que
faltam na máquina do dono, a re-corrida da forma **755** (condição de reabertura do **#206**, item (a)
acima) e a sonda **em janela** do **#204**. Dono: perna 30, instrumento; a régua que falta é uma sonda que
escreva a sentinela **no começo** e um leitor de mtime de log, não de `pid`. **Nenhum processo foi morto**:
derrubar uma corrida de 4 h 49 min é irreversível do lado do dono e a palavra é dele — a folha registra o
estado e adia com número.

A corrida **fechou sozinha** às **01:32:44** de 2026-12-02, **5 h 01 min 33 s** depois de aberta, e o que
ela devolveu é a testemunha de que não devolveu nada: o terminal da tarefa imprime exit **0** e os dois
arquivos abertos às **20:31** seguem em **75** bytes com o mtime de **20:31:00** e **20:31:01** — o banner
do engine é a última coisa escrita, e o mais novo `.log` de `.tools/` na primária continua sendo um deles.
O exit é do invólucro, não da sonda, e é exatamente a distinção que o **#216** cobra: sem sentinela no
início da corrida, um arquivo de 75 bytes com exit 0 e um `pid` vivo têm a mesma cara. A janela está livre
(zeram as instâncias do engine na máquina), e as duas passadas adiadas — a re-corrida da forma **755** e a
sonda **em janela** do **#204** — continuam adiadas por decisão, não por bloqueio: nenhuma das duas foi
re-corrida nesta rodada.

**#217 — uma amostra com dois `pid=` e nenhum rótulo de quem é o worker.** Medido em **duas** janelas da
mesma suíte, com o par que o amostrador do **#31** produziu: `.tools/w30_bateria_7454200/w30_carga_suite.log`
(amostra de **07:04:59** UTC, bateria 1) e `.tools/w30_carga_suite.log` (amostra de **07:13:28** UTC,
bateria 2 — o arquivo foi re-escrito pelo re-run, e é por isso que a primeira testemunha mora no arquivo
arquivado):

```
AMOSTRA t=07:04:59 … pid=55452 cpu=0% ram=7MB pid=11296 cpu=103% ram=119MB alheias= [CrossDeviceService:10872=113%] [QuantumEngine:14228=97%]
AMOSTRA t=07:13:28 … pid=56284 cpu=0% ram=7MB pid=57092 cpu=100% ram=118MB alheias= [Qoder#1:39580=100%] [QuantumEngine:14228=94%]
```

O primeiro PID de cada linha é o que o `MED_RUN` imprimiu (`pid=49332` na corrida 1 e `pid=56284` na 2 — o
invólucro `Godot_v4.7.2-stable_win64_console.exe`, que neste motor é um lançador): **19 das 20** amostras da
janela 1 saem com `cpu=0%` e a RAM parada em **7 MB**, enquanto o filho `11296` — o
`Godot_v4.7.2-stable_win64.exe` de verdade, mesmo `ExecutablePath` dentro do projeto — percorre **26 → 107 %**
de um núcleo (quatro amostras em 103 %) e a RAM sobe **119 → 181 MB** ao longo da corrida. Quem lê a linha
sem saber disso vê a própria corrida consumindo zero e publica "a suíte não usa CPU"; a testemunha está lá,
mas não diz qual dos dois é o processo medido. É a família **#56**/**#44** com a face invertida: lá o join
errando devolvia `cpu=-1`, aqui o join acerta **nos dois** processos e a linha fica ambígua. Dono:
`tools/carga_por_janela.ps1`, arrumação de instrumento — a régua que falta é um rótulo por PID
(`launcher=` / `worker=`, ou o filho escolhido por `ParentProcessId` do PID que o `MED_RUN` nomeou), não um
filtro a menos: cortar o invólucro também serve, desde que a linha diga que cortou. Nada nesta folha muda
número publicado por causa dele: as grandezas de custo que o §7 item 9 colhe vêm do `pior_us` do próprio
desenhador, medido dentro do processo, e o amostrador entra aqui como testemunha de **janela** — e ela não
estava ociosa: `CrossDeviceService` a **113 %**, `QuantumEngine` a **94–109 %** e `Qoder` a **67–190 %** na
mesma faixa de amostras, que é o uso que a regra de 2026-11-25 (2) faz dele.

**#218 — um rodapé colhido com `Select-Object -Last 1` sobre log que termina em linha branca não é
testemunha de nada, e o piloto automático imprimiu dez deles vazios.** Medido na bateria 1: o journal
`.tools/w30_serie_journal.log` arquiva **10** linhas `RODAPE <passo>: ` **sem nada depois do dois-pontos**,
enquanto os **10** arquivos `w30_<passo>.log` da mesma pasta carregam o rodapé na penúltima linha — os três
do gate, por exemplo, são `20 checagens 0 falhas 13/13 testes concluidos 28.208 s`. A corrida existiu, o
número existe, e o vínculo de revisão (`VALIDO` **10**, `VOID` **0**, `script_error=0` em todos os passos)
foi feito sobre arquivo certo; o que falhou foi só a **linha do diário**, que é o que a perna seguinte lê.
É o **#216** pelo avesso: lá um `pid` vivo parecia testemunha de corrida; aqui uma corrida com rodapé
parecia não ter rodapé. O conserto é do instrumento, não da árvore: o driver da bateria passou a colher a
**última linha não-branca** e a contar as linhas `FALHA` na mesma passada
(`.tools/w30_serie.ps1`, gitignored por natureza — é casca de medição, não peça do jogo), e a correção tem
testemunha no re-run: `RODAPE vegetacao: 20 checagens 0 falhas 13/13 testes concluidos 27.448 s` e
`ERROS vegetacao: script_error=0 falha_linhas=0` na bateria 2, com os **10** passos trazendo número e os
**32** de reações contados. Dono: a mesma folha que escreve o driver; a régua que falta na casa é um
`RODAPE` **vazio** ser tratado como passo **não-medido**, não como passo verde.

**#219 — o `MED_RUN head=` de uma corrida é foto do **ref**, não dos bytes: duas corridas com carimbo de
árvore **idêntico** e vereditos opostos, separadas por um conserto que ainda não era commit.** Medido nas
três corridas do gate desta folha, com o carimbo dentro de cada arquivo:

```
veg30_gate_r1.log  MED_RUN head=9fee893 src_tree=36a45b83 tests_tree=9b771c91 utc=06:54:53  -> 20 checagens 2 falhas 12/13 32.997 s  exit 1
veg30_gate_r2.log  MED_RUN head=9fee893 src_tree=36a45b83 tests_tree=9b771c91 utc=06:58:28 modo=worktree-pauta-30 -> 20 checagens 0 falhas 13/13 28.044 s
veg30_gate_r3_pin.log MED_RUN head=7454200 src_tree=c5e01466 tests_tree=ead8f1cb utc=07:02:34 modo=worktree-pauta-30 porcelain_src_tests=0 -> 20 / 0 / 13/13 27.990 s
```

As duas primeiras carregam **os três mesmos identificadores de árvore** e devolvem vereditos diferentes. O
que muda entre elas não está em nenhuma das duas árvores: é a linha `mm.instances = 0` →
`mm.instance_count = 0` no arquivo de trabalho, que só vira commit (`6605f82`) às **03:01:48** locais —
**três minutos depois** da corrida verde. E o runner cujo rodapé as duas imprimem (`20 checagens`) só entra
no ref em `7454200` (**03:02:24**): o `tests_tree` de r1 e r2 é `9b771c91…`, que é a árvore de `tests` da
`main` **sem** o arquivo da vegetação. Logo, em r1 e r2 o `head=`, o `src_tree=` e o `tests_tree=` do
`MED_RUN` descrevem uma revisão que **não contém a coisa corrida**. Consequência para a casa: o item 6 do
ciclo ("número publicado = número medido nesta revisão") não é conferido por um carimbo que lê
`git rev-parse HEAD` enquanto o trabalho está na árvore de trabalho; ele é conferido pelo **par**
(`head`, `porcelain_src_tests=0`), e o segundo campo não existia em r1. A terceira corrida é a primeira
desta folha em que o rodapé verde mora no commit que o carimbo nomeia — e é ela que vale como número de
gate na tabela do §4. Não é o **#56** (lá o amostrador era mudo por um caminho com barra), não é o
**#28** (lá o ponteiro envelheceu), não é o **#216** (lá um `pid` vivo fingia corrida): aqui um **ref
velho** finge a árvore da corrida. Dono: o driver da bateria, que já imprime `porcelain_src_tests` na
janela seguinte; a régua que falta é o `MED_RUN` carimbar os **md5 dos arquivos de trabalho** — como fazem
os carimbos `w30_stamp_*` desta pasta, **13** por passo — e não só as árvores do ref. Os três arquivos
acima estão selados na pasta de evidência (`gate_r1.log`, `gate_r2_green.log`, `gate_r3_green_pin.log`),
e não só o vermelho: a face do **#97** que esta folha paga é arquivar o verde **junto** do vermelho, porque
é o par que sustenta o #219.

## 12. A medição: o que a sonda de habitat devolveu e o que ela mudou nesta folha

A pauta foi escrita **sem** estes números e os pedia. Eles existem agora, em corrida real, com log
arquivado: [`docs/evidence/vegetacao-habitat-30/readback.md`](../evidence/vegetacao-habitat-30/readback.md)
(sonda `--headless` sobre o instantâneo de **717 linhas** / **sha256** `94bd4793…` do rascunho; `SCRIPT ERROR`
**0** nas **24** linhas do log selado — o exit code **não** tem linha no arquivo, face (a) do **#214**).
Três árvores do **mesmo arquivo** aparecem nesta folha e nenhuma é a outra: o instantâneo corrido pelo
habitat (**717**, sha256 `94bd4793…`, vivo em
`C:/Aetherfall/.qoder/worktrees/med-habitat-30/src/world/vegetation.gd`), o rascunho da primária quando o
§12 foi escrito (**755**, sha256 `e74686d4…` / md5 `18b1280d…`, **ainda 755 e ainda `e74686d4…` nesta
hora**, não rastreado), e o estado que o gate do §7 mediu — os **755** adotados em `314e89d` mais os
**+142/−10** desta branch, **887 linhas / md5 `b4f505b21784552109813cdaa72a8193`** no `3bf62c3`. Os números
desta seção são da **primeira**; os de §7 e §13 são da **terceira**; a segunda não tem número nenhum
publicado aqui além da própria existência do arquivo.

Seis coisas desta página mudaram de status por causa da corrida, e uma mudou de valor:

1. **A cláusula de versão do §6 passou de argumento a medida** — `iguais=16384/16384`, mesma assinatura
   `224975818`. O fork persistência (chave no disco × `SCHEMA 1 → 2`) tem agora o número que a dispensa.
2. **O §9 ficou mais barato do que a pauta temia no boot e mais caro no ciclo**: o passo custa
   **`media_us=1515.9`** (3,0 % dos 50 ms do `SimClock`) com `pior_us=4231`, mas **`custo_ms=162.1`** no
   boot — 3,5× a projeção do rio com que a tabela do §4 o comparava, número corrigido na própria tabela.
3. **Duas folhas do ciclo de vida nunca correram**: `mortas_idade=0 mortas_seca=0 mortas_disturbio=0` em
   1 200 passos. Isso virou checagem (§7 item 11), não adjetivo.
4. **Não existe teto de população depois do boot**: `vivas` foi de **2 500** (o teto, que morde) a
   **6 220** em 60 s, `espalhadas=944`, `transbordos=0`, `sujo_max=2502/4096`. `BOOT_PLANTAS` é cota do
   nascimento inicial, não do campo — e é a primeira linha concreta do anti-bloat desta perna, no §4.
5. **A escolha `UMID_ALTURA_POR_BLOCO = 4` deixou de ser prosa do autor**: re-derivada a fórmula com 12 por
   bloco sobre a umidade **lida** do `_ler_ambiente`, as colunas aptas caem `capim 3779→2128`,
   `musso 7147→2578` (−64 %) e **5 572** colunas (34 % do mapa) perdem todas as espécies. O planalto está
   `>16` blocos acima do mar em **8 078** de 16 384 — a penalidade de altura é o filtro dominante.
6. **Uma afirmação desta folha estava errada, e a resposta estava no mesmo log uma linha acima da que foi
   lida**: o **#206** publicava `copas=0` contra `copa=1261` como divergência entre dois leitores do voxel,
   com a inferência de que o bucket só cresce onde `_e_copa` é verdadeiro. A linha de histograma do topo
   (`7=929`) e as duas branches de `REC_COPA` na versão selada (**512-515**) desfazem as duas coisas — a
   folha **é** o topo devolvido, e os 1 261 são todos a branch da **falta** de copa. A folha passa a nomear o
   **chão descido** como autoridade do gate (§7 item 4) e o **pior por coluna (17)** como a grandeza do teto
   (§7 item 3), e o **#215** (bucket congelado) sai do mesmo par de linhas. Corrigido **aqui**, não no commit
   histórico — o `0488422` continua dizendo o que dizia, e é a razão do terceiro corte do selo.

Duas concordâncias de instrumento, que valem como testemunha de que a sonda não está sozinha:
**`banda=1540`** casa exatamente com `celulas=1540` do `rio_e_canal_continuo` pousado da perna 29, lido por
caminho independente; e o histograma de topo (`1=7960 3=60 4=2522 5=4913 7=929`) traz a assinatura pinada
`1=484 3=6 4=163 5=313 7=58` (1 024 colunas) para 16 384 na mesma proporção.

O que a medição **não** compra: nenhum pixel — o `VegetationFx` não existe e a sonda é `--headless`, então o
**#204** continua aberto e o `pior_us` acima é custo de **estado**, não de desenho.

**As três réguas, cada uma corrida na árvore da própria folha.** Em `docs/pauta-vegetacao-30` (corpus explícito
de **46** arquivos: `git ls-files '*.md'` menos `docs/evidence/` e `THIRD_PARTY`, mais as não rastreadas):
`check_doc_anchors.py` **46** arquivos · **5 385** ponteiros · **234** rótulos · **6 062** links com **6**
casos objetivos, e os **6** são `../.tools/_chk_labels.py`, `../.tools/_p12_load_sampler.ps1` ×2,
`../.tools/_carga_por_janela.py` ×2 e `../../.tools/_s29_view.gd` — gitignored, todos anteriores a esta folha,
**nenhum** dela; `verify_plan_cites.py` **4 981** citações conferidas, **156** arquivos citados inexistentes,
**0** números fora do arquivo, e a 30 responde por **6** dos 156 — `.tools/veg_probe2.log` (o instrumento
alheio da face (b) do **#214**), `.tools/_s29_view.gd` (o visor da 29: mora na primária — **34 658** bytes,
mtime 2026-11-30 18:48 — e é coberto por `.gitignore:5`, então falta nas duas árvores de worktree),
`docs/planos/31-*.md` (mora em `f0f7263`), `src/rendering/vegetation_fx.gd`, `src/world/vegetation.gd` e
`tests/vegetation_world_test.gd` (as três peças que a página declara comprar). As duas primeiras são a
face de instrumento que a régua de âncoras não devolve: dos **6** casos dela, **cinco** são `.py` e `.ps1`,
extensões que o padrão desta segunda régua não varre — `../*.py` é invisível para ela e `../*.gd` não, o
que faz o `_s29_view.gd` aparecer como ausente **aqui** e como link quebrado **lá**, sendo a mesma linha.
`verify_plan_ids.py` fecha **155** identificadores com **67** ausentes, cada um da mesma classe — nome de
checagem proposta, constante proposta, SHA, md5, sentinela de log (`SONDA30`, `veg_probe`, e o `FAILED`
da linha do `sha256sum -c`) e o `INSTENCIAS` da linha 227 desta folha, escrito ausente de propósito porque a
régua que o decidiria ainda não existe. Os três que esta passada acrescentou são do mesmo motivo:
`REC_COPA` e `_e_topo` moram no rascunho de **755** da primária — arquivo **não rastreado** e fora desta
árvore, lido aqui só para a correção do **#206** — e o `FAILED` é a sentinela do veredito do selo, que
nenhum código escreve. Em
`docs/pauta-fauna-31` as mesmas três dão **46** · **5 549** · **218** · **6 178** com os **mesmos 6** casos
(nenhuma das duas folhas acrescenta caso), cites **5 091 / 150 / 0** e ids da 31 com **123** identificadores
e **42** ausentes — os mesmos motivos: `AnimalBase`, `SpeciesDef`, `DropItem`, `Timer`, `NavigationAgent3D`,
os nomes de checagem proposta e os dois SHAs. **A união das duas árvores é a palavra do dono que faltava**
(*"faz a união das duas árvores de pauta"*), e ela re-corre as três réguas num corpus só: o merge
`842c607` (a 31 em `f0f7263` dentro da branch da 30, `1 file changed, 681 insertions(+)`) mais a captura
`33b1ad6` da ponta suja dela (md5 `1f4e9c58a6df1cad7dcd70da40628b50`, **723** linhas, CR **0**, nenhuma
linha minha). Dão **47** arquivos · **5 694** ponteiros · **235** rótulos · **6 353** links com os **mesmos
6** casos objetivos; cites **5 242 / 157 / 0**, em que o `docs/planos/31-*.md` saiu da lista de ausentes
porque passou a existir e o par de ponteiros novos do índice (`README.md:144-145`, a fila unificada) entrou
com a linha que desceu; e ids **155/67** nesta folha contra **123/42** na dela, com `src/entities/bear.gd`
como o único nome que a 31 cita e a 30 não. A face do **#203** que media "duas versões vivas do índice"
fecha aqui; o que continua aberto é a **régua** — **#202** e **#213**, que pedem varredura por sistema de
arquivos, e nenhuma das duas ferramentas da casa faz isso hoje.

**Com o nome da árvore em cada par**, porque um número de régua só vale para uma revisão (mandato 3, item 6
do ciclo): o quarteto **47 · 5 694 · 235 · 6 353**, os cites **5 242 / 157 / 0** e os ids **155/67** e
**123/42** são do `f96401a` — a união com o índice reconciliado e as duas folhas fechadas, **sem** o
registro desta passada. O par da **árvore final**, medido com o registro do pouso já escrito em
`AGENTS.md`, é **47** arquivos · **5 696** ponteiros · **235** rótulos · **6 355** links com os **mesmos 6**
casos objetivos (as duas linhas a mais em ponteiro e link são ponteiros que o registro usa; nenhum caso é
novo), cites **5 246 / 160 / 0**, ids **159/70** nesta folha e **123/42** na dela. Os **3** ausentes a mais
na contagem de arquivos citados são `AGENTS.md → .tools/_veg_habitat_probe.gd` e `AGENTS.md →
src/world/vegetation.gd` — o instrumento, que mora selado nesta pasta e não na raiz, e o rascunho **não
rastreado** da primária, que esta folha declara intocado — e o par desta folha com o primeiro dos dois, que
foi escrito **por esta frase**. Os **3** a mais nos ids dela são `a8a8402`, `f96401a` e `bash`: dois SHAs de
commit da união e a casca que segurava o processo do **#216**. Sete nomes, nenhum de código, e a régua de
números fora do arquivo continua em **0** nas duas árvores. É também o motivo declarado do **#202**: uma
folha que publica a régua da própria árvore move o número da régua ao publicá-la, e o que converte é a
segunda corrida — re-correr depois de escrito, com os dígitos trocados no lugar, e conferir que a terceira
corrida devolve os mesmos **5 246 / 160 / 0** e os mesmos **159/70**.

**O selo.** `docs/evidence/vegetacao-habitat-30/artifacts.sha256` tem **6** linhas — `.gdignore` contado
(o **#162**), o instrumento `_veg_habitat_probe.gd`, a importação a frio `_veg_import.log`, os dois logs da
sonda (`sonda_ce29250_717.log`, `sonda_vermelho_instrucao.log`) e a folha da evidência `readback.md` —
cortado `ls -1A` menos ele próprio, **por último e de fora da pasta**, com a lista capturada antes do `rm`,
e `sha256sum -c` devolve **6** `: OK` e **0** `: FAILED` com exit **0**. O CR **0** é o do manifesto: os
logs selados são stdout do console de Windows e carregam **24** `\r` nas **24** linhas de
`sonda_ce29250_717.log` — o selo confere bytes, não codificação de linha. O corte é o **terceiro**, e os
dois anteriores têm testemunha com número: o primeiro selava o `readback.md` `5de33ea9…` e o segundo
`d3ee486f…`, e **cada um** dos dois fechou com **5** `: OK` e **1** `: FAILED` no próprio `readback.md` —
a folha reescrita depois de selada, duas vezes, a segunda dela pela correção do **#206** escrita nesta
passada. A regra de cortar por último existe precisamente para esse `FAILED` não virar número publicado, e
ela falhou duas vezes porque a **leitura** do arquivo veio depois do selo: a casa corta por último, mas o
que decide o corte é o conteúdo, e conteúdo muda. Ficam fora do selo, por decisão e não por esquecimento: o
instantâneo de entrada da sonda (`src/world/vegetation.gd` de **717** linhas, **sha256** `94bd4793…`, vivo
em `C:/Aetherfall/.qoder/worktrees/med-habitat-30/`) e o rascunho vivo da primária (**755**, **sha256**
`e74686d4…` / md5 `18b1280d…`). A frase que esta folha publicava em §10 — "copiar qualquer um dos dois para
cá **é** exercer a opção (a), palavra do dono, não desta folha" — **era** a regra e **foi** cumprida: o
dono deu a palavra (*"deixe o game com arquivos novos pois vou testar amanha"*) e a cópia aconteceu em
`314e89d`, byte a byte contra o arquivo da primária, com `diff` **vazio** e os dois md5 **iguais**. O que
continua fora do selo é outra coisa: os dois arquivos **não moram nesta worktree**, então não há bytes aqui
para selar — o que se selou foi a **testemunha** (logs, instrumento, folha), e a procedência do estado
adotado se confere pelo caminho publicado no §10, não por cópia dentro da pasta.

## 13. A bateria: duas janelas de dez passos, o par que atribui cada vermelho, e o que ela não compra

**O instrumento.** Dez runners em série — `vegetacao`, `suite`, `reacoes`, `agua`, `blocos`, `bakeoff_A`,
`bakeoff_C`, `rng`, `journal`, `audio` — um processo por passo, com carimbo `antes`/`depois` (HEAD,
`src_tree`, `tests_tree`, `porcelain_src_tests` e os **13** md5 de `src`+`tests`), amostrador de carga na
janela de cada passo (a regra do **#31**: filtrar por `ExecutablePath` dentro do projeto, não por nome de
processo), `MED_RUN` dentro de cada log e diário da série. A casca é `w30_serie.ps1`, que mora na
**primária** (`C:/Aetherfall/.tools/`, gitignored por natureza — é instrumento de medição e não peça do
jogo): os caminhos `.tools/...` desta folha inteira se referem àquela pasta, **não** a um `.tools/` desta
worktree, que não existe. **Duas janelas porque uma corrida não atribui vermelho** (ciclo, item 3).
A testemunha é arquivo: **147** entradas em
[`../evidence/vegetacao-viva-30/`](../evidence/vegetacao-viva-30/) (`71`+`71` dos dois lotes, os **três**
logs do gate — `gate_r1.log`, `gate_r2_green.log`, `gate_r3_green_pin.log` — `readback.md`, `.gdignore`),
seladas por `artifacts.sha256` com **147** linhas — cortado `ls -1A` menos ele próprio, **por último e de
fora da pasta**, com a lista capturada antes do `rm`, e `sha256sum -c` devolvendo **147** `: OK`, **0**
`: FAILED`, exit **0**, CR **0** no manifesto. A pasta fica com **148** nomes em disco: os **147** selados
mais o manifesto, que não se auto-sela (o **#162** continua pago — o `.gdignore` **está** contado, é a
primeira linha). Os dois logs verdes entram **renomeados** (`veg30_gate_r2.log` → `gate_r2_green.log`,
`veg30_gate_r3_pin.log` → `gate_r3_green_pin.log`): a casca da primária escreve com nome fixo, e a cópia
para dentro da pasta é a regra do **#97** — a testemunha não é pisada pela corrida seguinte.

### 13.1 As duas árvores medidas

| | bateria 1 | bateria 2 |
| --- | --- | --- |
| HEAD | `7454200a49e9c95f284e1da0dfba870ed895bde2` | `3bf62c3ad127234e16a8eafa1a20fd1714e2ee91` |
| `src_tree` | `c5e01466472d4e2dff6660a389ec9f1476983744` | **idêntica** |
| `tests_tree` | `ead8f1cb70e56e9c446e0e80cb910b76d045f8af` | `61d990a11e5cda17287663c7181f7f741a65d98e` |
| `porcelain_src_tests` nos **20** carimbos | 0 | 0 |
| janela (local) | 03:04:28 → 03:10:37 | 03:12:58 → 03:19:10 |

`git diff --name-only 7454200 3bf62c3` devolve **dois** nomes: esta folha (`1/1`) e
[`tests/vegetation_world_test.gd`](../../tests/vegetation_world_test.gd) (`7/5`, o corpo de
`_test_disturbio_mata_a_coluna` e a média do comentário do teto). Prova por arquivo: `diff` das listas de
`md5=` dos dois carimbos `w30_stamp_vegetacao_antes.log` troca **exatamente uma** linha
(`ad1a06fd43fa05f9966a593448d280c1` / 42 735 B → `08cbdd99686d50fc3452353bd5b03922` / 42 881 B) e os outros
**12** md5 — `src/main.gd`, `src/ui/hud.gd`, `src/world/vegetation.gd`, `src/rendering/vegetation_fx.gd`,
`src/world/voxel_world.gd`, `src/world/water_sim.gd`, `src/world/world_gen.gd`, `tests/smoke_test.gd`,
`tests/aether_reactions_test.gd`, `tests/af_bakeoff.gd`, `tests/water_world_test.gd`,
`tests/block_physics_test.gd` — **byte a byte os mesmos** nas duas janelas. É isto, e não adjetivo, que
autoriza a frase "os vermelhos de §13.3 são de janela".

### 13.2 Os dez rodapés, em cada janela

Bateria 1 (rodapé lido do log do passo — o diário desta corrida tinha o rodapé **vazio**, face do **#218**):

| passo | rodapé medido | exit | `SCRIPT ERROR` | stderr |
| --- | --- | --- | --- | --- |
| vegetacao | `20 checagens 0 falhas 13/13 testes concluidos 28.208 s` | 0 | 0 | 5 B |
| suite | `== 279 checagens  0 falhas  75.8 s de teste ==` | 0 | 0 | 255 B |
| reacoes | `367 checagens 31 falhas 118.609 s` | **1** | 0 | 5 B |
| agua | `36 checagens 0 falhas 29/29 testes concluidos 46.709 s` | 0 | 0 | 5 B |
| blocos | `16 checagens 0 falhas 9/9 testes concluidos 33.921 s` | 0 | 0 | 5 B |
| bakeoff_A | `12 checagens 0 falhas 14.873 s` | 0 | 0 | 5 B |
| bakeoff_C | `12 checagens 0 falhas 14.996 s` | 0 | 0 | 5 B |
| rng | `27 checagens 0 falhas 3.224 s` | 0 | 0 | 5 B |
| journal | `128 checagens 0 falhas 7/7 testes concluidos 8.582 s` | 0 | 0 | 5 B |
| audio | `84 checagens  0 falhas  8.385 s` | 0 | 0 | 255 B |

Bateria 2 (com o driver do **#218** já consertado — o rodapé e a contagem de `FALHA` saem no diário):

| passo | rodapé medido | exit | `SCRIPT ERROR` | `falha_linhas` | stderr |
| --- | --- | --- | --- | --- | --- |
| vegetacao | `20 checagens 0 falhas 13/13 testes concluidos 27.448 s` | 0 | 0 | 0 | 5 B |
| suite | `== 279 checagens  0 falhas  75.2 s de teste ==` | 0 | 0 | 0 | 255 B |
| reacoes | `367 checagens 32 falhas 119.378 s` | **1** | 0 | 32 | 5 B |
| agua | `36 checagens 0 falhas 29/29 testes concluidos 46.336 s` | 0 | 0 | 0 | 5 B |
| blocos | `16 checagens 0 falhas 9/9 testes concluidos 33.689 s` | 0 | 0 | 0 | 5 B |
| bakeoff_A | `12 checagens 0 falhas 14.774 s` | 0 | 0 | 0 | 5 B |
| bakeoff_C | `12 checagens 0 falhas 14.912 s` | 0 | 0 | 0 | 5 B |
| rng | `27 checagens 0 falhas 3.430 s` | 0 | 0 | 0 | 5 B |
| journal | `128 checagens 0 falhas 7/7 testes concluidos 8.675 s` | 0 | 0 | 0 | 5 B |
| audio | `84 checagens  0 falhas  8.450 s` | 0 | 0 | 0 | 254 B |

**Os quatro censo vizinhos do §7 não se moveram**, que é o que a linha 455 daquela seção prometia: **367**
reações, **12** bake-off (nos dois braços), **84** áudio, **36** água — mais **279** suíte, **16** blocos,
**27** RNG, **128** journal. O décimo censo é o novo: **20** do runner da vegetação, com
`OK censo de checagens 20/20` e **20** linhas `OK` no log. `SCRIPT ERROR` é **0** em **vinte** passos; o
único exit **1** é `reacoes`, e a lista dele é a de §13.3.

### 13.3 Os vermelhos de `reacoes`, com nome, com família e com par

| família | bateria 1 | bateria 2 | dono |
| --- | --- | --- | --- |
| `contrato` | 14 | 14 | **#38** |
| `extensao_pack_no_processo` | 8 | 8 | **#38** |
| `af_cache_determina_replay` | 5 | 5 | **#38** |
| `budget_do_oraculo` | 2 | 2 | **#38** |
| `budget_do_oraculo_nao_estoura_a_arvore` | 1 | 1 | **#38** |
| `dreno_nao_passa_do_teto_com_as_pecas_atomicas` | **0** (verde) | **1** | **#194** |
| `nenhum estouro de subtree no budget` | 1 | 1 | família **#20** |
| **soma** | **31** | **32** | |

Trinta nomes são o **#38** — a `.dll` de `native/af_mind/bin/` é coberta pelo `bin/` do `.gitignore`, então
em worktree e em clone limpo a extensão não existe, e a linha impressa é
`motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore`. **Nenhum** deles é deste código:
a prova é a identidade de `src_tree` (§13.1), não o nome da checagem. Os outros dois têm par na mesa:

```
bateria 1  OK   dreno_nao_passa_do_teto_com_as_pecas_atomicas | worst_frame_ms=14.53 teto_dreno_ms=30.38 budget=8.00 nivel=15.86 scan=5.41 commit=1.12 frames=35/256 janela_hitch=33.30
bateria 2  FALHA dreno_nao_passa_do_teto_com_as_pecas_atomicas | worst_frame_ms=17.49 teto_dreno_ms=35.37 budget=8.00 nivel=20.69 scan=5.46 commit=1.22 frames=40/256 janela_hitch=33.30
```

O frame do lote (**17,49 ms**) cabe no teto (**35,37**); o que estoura é a segunda cláusula — o teto passa
da janela de travada de **33,30 ms** — e o teto é montado com o `nivel` lido **naquela janela**: **20,69**
contra **15,86** (+4,83 ms). Na mesma bateria 2, o runner da água — dez minutos depois, mesma máquina, mesma
malha — mede o nível do próprio palco e fica verde com folga de **11,69 ms**:

```
OK escoamento_paga_o_orcamento worst_frame_ms=15.83 teto_dreno_ms=21.61 budget=8.00 nivel=9.86 scan=2.78 commit=0.97 janela_hitch=33.30
```

Dois `nivel` (**9,86** e **20,69**) na mesma árvore, na mesma meia hora, é a régua do **#194** medida por
dentro: quem decide o veredito não é o frame, é a flutuação do nível entre estágios. O trips, idem, não
repete braço entre janelas:

```
bateria 1  FALHA nenhum estouro de subtree no budget | trips_solo=0 trips_matilha=1
bateria 2  FALHA nenhum estouro de subtree no budget | trips_solo=2 trips_matilha=1
```

É a face que o pouso da 29 publicou (`solo=1` no pin, `matilha=1` no re-pino r1, `0/0` no r2), com o guard
de **400 µs** e o `pid` do worker da janela a **26–107 %** de um núcleo. Nenhuma das duas árvores toca
`src/entities/wolf.gd` (`git diff --name-only ce29250 HEAD -- src/entities` devolve **vazio**). Esta perna
**não** move teto, **não** toca `tests/aether_reactions_test.gd` e **não** silencia linha vermelha
nenhuma: os **31** e os **32** estão arquivados, contados, e atribuídos a peça que os imprime.

### 13.4 A cláusula "só visual", com três grandezas independentes

```
bat1/bat2  w30_suite.log      [PASS] agua nao muda a malha  base=219696  espelho=219696  sessao=219696
bat1/bat2  w30_vegetacao.log  OK desenhador nao escreve o mundo edits=0->0 pending_meshes=0->0 triangles=219696->219696 | instancias=2553 frames=0+12
bat1/bat2  w30_bakeoff_*.log  OBSERVACAO corpo_sha256=5d23b65ebea293e376d53e0f7b9710173568f36981e541a928aa8640cbe67034
```

O `corpo_sha256` é a **mesma string** nos **quatro** braços das **duas** baterias e é o `REF_BODY_SHA`
pineado pela perna 29 — a flora não adiciona, não remove nem move um voxel; `edits=0->0`,
`pending_meshes=0->0` e `emissoes=0` fecham o `block_changed` como não-emitido. Os triângulos
(**219 696**) estão escritos em três lugares da suíte e batem com a era 7 da água.

| braço | bateria 1 | bateria 2 |
| --- | --- | --- |
| A | `composta=11052.84 teto=11313.03` | `composta=10972.14 teto=11313.03` |
| C | `composta=11043.41 teto=11313.03` | `composta=11054.02 teto=11313.03` |
| A / C `esper_max_frames` | 32/64 · 31/64 | 30/64 · 32/64 |
| A / C `worst_sim_ms` | 16,113 · 16,534 | 16,249 · 16,608 |

Quatro compostas abaixo do teto, com a folga mais fina de **259,01 ms (2,29 %)** — e o teto continua sendo o
`10 285,48 × 1,1` da **definição antiga** (span), razão pela qual isto **não** re-valida o corte da 24: o
**#62** segue aberto. `dropped_ticks=0` nos quatro braços, `remeshes=52` e `edits_aceitas=30` idênticos nos
dois braços e nas duas janelas. Passo de simulação, na suíte:

```
bateria 1  [PASS] nenhum tick perdido no teste inteiro  perdidos=0  pior passo=19.00 ms  tick=450
bateria 2  [PASS] nenhum tick perdido no teste inteiro  perdidos=0  pior passo=18.58 ms  tick=450
```

Ambos abaixo da régua de **25 ms** da casa, com `espalhamento_nao_estoura_o_passo` verde nas duas
(`dens=3 componentes=4 separacao=49.7 m`). Pela regra de 2026-11-25 (2), o número vem com a janela: as duas
linhas acima são das janelas 03:04–03:10 e 03:12–03:19 locais de 2026-12-02, máquina serializada.

### 13.5 O custo do desenhador, lido nas duas janelas

```
bateria 1  OK instancias tem teto e numero ... instancias=2553/2553 escritos=2553 alem_teto=0 | capim=669 samambaia=5 junco=884 musso=995 pior_us=10137 us_por_quadro=874.4 janela_us=33300
bateria 2  OK instancias tem teto e numero ... instancias=2553/2553 escritos=2553 alem_teto=0 | capim=669 samambaia=5 junco=884 musso=995 pior_us=5877  us_por_quadro=511.2 janela_us=33300
```

A **população é idêntica** (mesmos quatro buckets, mesma soma **2 553**, `alem_teto=0`, `escritos=2553`) e o
**custo não é**: **+72,5 %** no pico e **+71 %** na média de uma janela para a outra, na mesma árvore de
`src`. As duas estão **3,3× e 5,7×** abaixo da janela de travada de **33 300 µs**. Consequência escrita na
folha, não só aqui: o número que o §4 e o §7 publicam (`5877` / `511,2`) é o da **bateria 2**, e o critério
que reabre o braço B do §8 — "este `pior_us` estourar a janela" — tem de ser lido **por janela**, com a
maior das duas testemunhas como pior caso. A cláusula continua `colhido, nao asserido`: nenhum teto desta
perna decide por esse número.

### 13.6 O gate em três corridas, e o **#219** que a diferença entre elas abre

`gate_r1.log` (**23 113** linhas, arquivado nesta pasta) fecha
`20 checagens 2 falhas 12/13 testes concluidos 32.997 s` com exit **1** e **uma** linha de causa (§7.1);
`gate_r2_green.log` (cópia de `.tools/veg30_gate_r2.log`) fecha `20 / 0 / 13/13 / 28.044 s` e
`gate_r3_green_pin.log` (cópia de `.tools/veg30_gate_r3_pin.log`) fecha `20 / 0 / 13/13 / 27.990 s` — os
três estão **nesta pasta**, com os carimbos `MED_RUN` de cada um no §11. As duas primeiras **carregam o
mesmo `head=`, o mesmo `src_tree=` e o mesmo `tests_tree=`** e devolvem vereditos opostos — o conserto que
decide o par ainda era árvore de trabalho, e o runner corrido ainda não estava no ref. Está escrito como
**#219** no §11, com os três carimbos literais, e é o motivo pelo qual o número de gate desta folha é o da
**terceira** corrida (`porcelain_src_tests=0`).

### 13.7 A testemunha de janela, e o `.err` que não é desta perna

`bat*_w30_carga_<passo>.log`: **89** amostras na bateria 1, **92** na 2, e **todas** trazem o par de `pid=`
da família do projeto (o lançador de 7 MB e o worker de ~118 MB). Zero `sem-godot-no-projeto` — o **#56**
pago, e a face que a 29 publicou como 70/81:

```
bat1  AMOSTRA t=07:04:59 load=25% ram_livre=11449/32687 MB pid=55452 cpu=0% ram=7MB pid=11296 cpu=103% ram=119MB alheias= [CrossDeviceService:10872=113%] [QuantumEngine:14228=97%]
bat2  AMOSTRA t=07:13:28 load=26% ram_livre=11356/32687 MB pid=56284 cpu=0% ram=7MB pid=57092 cpu=100% ram=118MB alheias= [Qoder#1:39580=100%] [QuantumEngine:14228=94%]
```

O `t=` do amostrador é UTC e o dos logs é local (**#58**), então o vínculo destas corridas é o `MED_RUN pid=`
mais o `VALIDO` do diário (**10** por bateria, **20** nas duas, `VOID` **0**), nunca o relógio. O stderr de **oito** dos
dez passos tem **5 bytes** — só o BOM. Os dois que carregam o par de ruído de quit são `suite` e `audio`
(`12 ObjectDB instances were leaked at exit` / `6 resources still in use`), e o número não é desta perna: a
base selada da 29 tem o **mesmo par no mesmo passo**
([`docs/evidence/agua-realista-29/p29_suite.err`](../evidence/agua-realista-29/p29_suite.err)), a suíte das duas baterias dá
**12 / 6** com a branch inteira montada, e o runner da vegetação — que também instancia a `main.tscn` real,
com o estado e os quatro `MultiMeshInstance3D` vivos — fecha com **5 bytes**. O par já está registrado no
status da casa como achado **medido e não atribuído**. O que **oscilou** entre janelas foi o `audio`:
**12/6** na bateria 1, **8/4** na 2, com o script sendo o mesmo arquivo — `git diff --name-only 7454200
3bf62c3` devolve **dois** nomes e nenhum é `tests/audio_test.gd`, e
`git show <ponta>:tests/audio_test.gd | md5sum` dá `3ce87c86cbaace51aa951827b0664d28` nas duas pontas. É
intermitência da própria contagem de leak, não efeito da flora.

### 13.8 O que a bateria não compra, dito com o nome da peça

Nada abaixo é defeito do que correu; é a fronteira do que estas duas janelas provam:

1. **Pin em clone limpo.** As duas baterias correram em **worktree** com a `.dll` ausente. O número do
   pouso, pelo item 6 do ciclo, é o do **clone limpo do merge** com `--import` frio — e ele ainda não foi
   corrido. Fica como débito nomeado na seção do pouso, com os **30** nomes do **#38** que lá também caem.
2. **Pixels.** O **#204** continua aberto: as réguas de geometria e de frame da casa são do **mesher**, e
   `MultiMesh` é invisível a elas. `instancias=2553` prova que a contagem subiu no `MultiMesh` do processo;
   nenhuma linha desta folha prova que a grama apareceu numa janela. A sonda com janela (§5.2 da pauta da 23
   é o modelo) é o que falta.
3. **Censo multi-semente.** A checagem 7 (`campo reprodutivel pela semente semente=20261116`) corre **uma**
   semente. O censo por várias sementes continua débito da fila P0/P1, como está em AGENTS.md desde a 16.
4. **Consumido por bicho.** O §5 deixou a porta `consume_plant_at()` com a recusa por motivo e a **checagem
   de consumo escrita como vazia com dono**: nenhum herbívoro existe na árvore. Verde aqui não quer dizer
   cadeia fechada — quer dizer que o vendedor está na mão e que a recusa tem testemunha.
5. **Custo de estado em janela.** `media_us=1515.9` e `custo_ms=162.1` (§12) são da sonda de habitat sobre o
   instantâneo de **717**, não desta árvore. Na árvore de **887** o que existe são os rodapés acima.
6. **Gate de fase.** Nenhum se fecha aqui (mandato 4). A perna entrega código com teste, censo e duas
   janelas; o gate do slice continua do dono.
