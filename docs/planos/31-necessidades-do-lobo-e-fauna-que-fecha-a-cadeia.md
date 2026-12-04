# 31 — Necessidades do lobo e a fauna que fecha a cadeia

## Recorte implementado em 2026-12-03

A autorização posterior do dono pediu fauna jogável em branch separada, com cadeia
alimentar, modelos, alimento e cabeças. O recorte em `feat/fauna-cadeia-alimentar-31`
é capim/samambaia → coelho/cervo → lobo, com estoque finito de carcaça, carne consumível
e uma cabeça por abate do jogador. A exceção de ordem foi registrada antes do código
no [status](../melhorias-status.md), sem incorporar as frentes de água, céu ou vegetação modelada.

As peças reais são [AnimalBase](../../src/entities/animal_base.gd),
[Herbivore](../../src/entities/herbivore.gd), [Fauna](../../src/world/fauna.gd) e
[AnimalVisual](../../src/rendering/animal_visual.gd). O lobo preserva suas rotinas
anteriores e ganha a escolha de presa; o controlador novo tem teto de oito herbívoros,
decisão a cada 0,5 s e persistência aditiva. A procedência dos modelos está em
[THIRD_PARTY_LICENSES.md](../../THIRD_PARTY_LICENSES.md). Os contratos executáveis são
[fauna_world_test](../../tests/fauna_world_test.gd),
[fauna_items_test](../../tests/fauna_items_test.gd) e o save/load da
[suíte](../../tests/smoke_test.gd); os resultados e limites ficam no status.

Energia/social/sono do lobo, fertilização, necrófago, aves, urso, reprodução dos
herbívoros e escavação de câmaras continuam alvos, não entregas deste recorte.
Os §§1–10 abaixo são a análise histórica da base `ce29250`, não descrição da árvore
atual; seus números de linha e afirmações de ausência pertencem àquela revisão.

## Leitura histórica da pauta

Dossiê de **leitura de código**, não de corrida: nenhuma engine rodou naquela leitura, nenhum número publicado
foi re-medido por ela, e **nenhuma linha de `src/` ou `tests/` foi escrita** (mandato 4 de
[`AGENTS.md`](../../AGENTS.md)). A folha está na branch `docs/pauta-fauna-31`, aberta da `main` no
ponto atual — `ce29250`, o fecho do pouso da 29 — e todas as citações `arquivo:linha` foram
re-derivadas contra **essa** árvore, não contra as folhas que descrevem as pernas antigas.

O pedido do dono chega como um bloco só: *"um `AnimalBase extends CharacterBody3D` universal, com
necessidades biológicas de 0 a 1 (fome, energia, medo, social), decidindo em Timer de 0,5–1,0 s em
vez de `_process`; o lobo caçando em fases gated em fome > 0,6, com espreita lenta até 8 m;
coesão e separação do bando em 15 m com alvo compartilhado; vida de ócio — patrulha, descansar/
dormir com energia < 0,2, farejar, uivo periódico; uma carcaça que restaura a fome e depois aduba o
solo; e coelho, cervo e necrófago"*. A instrução dele sobre o método é a cláusula desta página:
**melhorar as mecânicas do lobo sem tirar nenhuma**, respeitar as regras de desenvolvimento do
repositório e ficar com as opções importantes.

**O que a leitura devolve, e é ela que corta o pedido.** A maior parte do bloco **já existe**, com
regras melhores que as pedidas: o censo varia por acasalamento com cooldown
([main.gd:551-554](../../src/main.gd#L551-L554), [MATE_COOLDOWN `:654`](../../src/main.gd#L688)), o
bando coeso tem raio de **24 m** e não 15 ([main.gd:39](../../src/main.gd#L39)), assento angular com
separação por `TAU/n` ([wolf.gd:552-555](../../src/entities/wolf.gd#L552-L555)), alvo compartilhado
([wolf.gd:698-705](../../src/entities/wolf.gd#L698-705)), decisão **fora** do `_process` por relógio
autoritativo de 20 Hz ([sim_clock.gd:5-7](../../src/core/sim_clock.gd#L5-L7)) com histerese de
0,6 s ([wolf.gd:808](../../src/entities/wolf.gd#L808)), faro com cadência própria
([wolf.gd:30](../../src/entities/wolf.gd#L30)) e uivo com cooldown
([audio_director.gd:43](../../src/audio/audio_director.gd#L43)). O que é **genuinamente novo** —
energia, vida social, repouso, carcaça, segunda e terceira espécie — cai todo em arquivo de
escritor único. Por isso esta página é **corte**, não lista de desejos: cada § nomeia a decisão, o
braço rejeitado e o número que reabre o braço.

**Premissas nomeadas** (falsificáveis, na forma da casa):

**A. A cadência de decisão é do relógio, não do nó.** Duas fontes de tick para a mesma mente
produz dois `intent` por frame ou nenhum, e o journal grava um. Falsificável: `dropped_ticks > 0`
numa janela com `Timer` no caminho e `== 0` sem ela.

**B. Corpo é voxel, não cápsula.** Quem anda neste mundo anda contra a grade:
`VoxelBody` existe exatamente para substituir `CharacterBody3D`
([voxel_body.gd:1-4](../../src/entities/voxel_body.gd#L1-L4)), e o desemperto do lobo lê a flag
deste integrador ([wolf.gd:1251-1266](../../src/entities/wolf.gd#L1251-L1266)). Falsificável: a
checagem de desvio do §2.3.

**C. Estado novo pergunta primeiro quem é o dono.** `main.gd` já é o objeto deus declarado; o
primitivo que a casa tem para "o bicho está deitado" é o `intent`, e o `intent` é hashiado
([tick_journal.gd:35](../../src/persistence/tick_journal.gd#L35)). Falsificável: a checagem de
projeção do §3.

**D. Nada entra no Éter por decoração.** Canal novo é decisão de versão
([aether_field.gd:9](../../src/world/aether_field.gd#L9) está em `COUNT = 3`, e `Channel.COUNT` vai
no metadado do hash [tick_journal.gd:38](../../src/persistence/tick_journal.gd#L38)), não detalhe
de implementação.

**E. Espécie nova não precede a base comum.** O roster é tipado em **39** lugares fora de
`wolf.gd` (contagem de `is Wolf` / `: Wolf` / `Array[Wolf]` / `as Wolf` em `src/`: `main.gd` 24,
`audio/audio_director.gd` 10, `persistence/tick_journal.gd` 4, `rendering/water_fx.gd` 1), e a base
é a 20 quem compra.

## 1. O pedido re-linha contra o que roda

| Cláusula do pedido | O que roda hoje, lido arquivo a arquivo | Veredito |
|---|---|---|
| `AnimalBase extends CharacterBody3D` universal | `CharacterBody3D` não aparece em **nenhum** `extends` de `src/`: a única ocorrência no diretório é o docstring que diz que ele **foi substituído** ([voxel_body.gd:2](../../src/entities/voxel_body.gd#L2) — `grep -rn CharacterBody3D src tests` devolve **1** linha, em `src/`, e **0** em `tests/`); o corpo do mundo é `VoxelBody`, declarado substituto deliberado ([voxel_body.gd:1-4](../../src/entities/voxel_body.gd#L1-L4)), e o lobo é `extends Node3D` com `body: VoxelBody` ([wolf.gd:2](../../src/entities/wolf.gd#L2), [`:170`](../../src/entities/wolf.gd#L170)) | **recusado** — §2.2 |
| necessidades 0..1: fome | `var hunger: float = 0.35` ([wolf.gd:175](../../src/entities/wolf.gd#L175)), cresce `+ dt * 0.006` por passo ([`:898`](../../src/entities/wolf.gd#L898)), cai `0.45` ao comer ([`:1349`](../../src/entities/wolf.gd#L1349)), vira gate de acasalamento ([main.gd:553](../../src/main.gd#L553)) | **melhorar sem tirar** |
| necessidades: energia, social | não existem — `grep -rniE "energia|energy|social" src/entities src/ai` devolve zero hits de campo (a palavra "social" não aparece; `energy` só no jogador, que é stamina de golpe) | **entra novo** — §3 |
| necessidades: medo | hoje é **derivado**, não armazenado: `_fear_level = clampf(_fear_here*0.85 + _threat*0.9 + _blood_here*0.35 + _pack_panic*PACK_PANIC_FEAR, 0.0, 1.5)` ([wolf.gd:952-953](../../src/entities/wolf.gd#L952-L953)), com `_threat` decaindo `dt*0.05` ([`:897`](../../src/entities/wolf.gd#L897)) e o contágio lido do bando ([`:944-951`](../../src/entities/wolf.gd#L944-L951)) | **recusado como campo** — §3.3 |
| "decidir em Timer de 0,5–1,0 s, não em `_process`" | a intenção já está paga, por outra peça: `SimClock.HZ = 20` ([sim_clock.gd:5](../../src/core/sim_clock.gd#L5)), `clock.advance` no frame ([main.gd:374](../../src/main.gd#L374)), `w.sim_step(elapsed, dt)` um vez por passo ([`:412-413`](../../src/main.gd#L412-L413)) e `min_interval = 0.6` no escore ([wolf.gd:808](../../src/entities/wolf.gd#L808)) — o intervalo pedido é exatamente o que a histerese já aplica | **Timer: recusado** — §2.1 |
| caça em fases, gated em fome > 0,6 | as **fases existem** e são quatro folhas da `Selector` ([wolf.gd:426-454](../../src/entities/wolf.gd#L426-L454)): farejar ([`:571`](../../src/entities/wolf.gd#L571)), espreita ao último avistamento ([`:558`](../../src/entities/wolf.gd#L558)), cerco por assento ([`:507`](../../src/entities/wolf.gd#L507)), mordida escalonada ([`:775`](../../src/entities/wolf.gd#L775)). O **gate existe**, em 0,25: `"fome"` com `lo = 0.25` ([`:823-824`](../../src/entities/wolf.gd#L823-L824)) | **melhorar sem tirar** |
| espreita lenta até 8 m | o apuro hoje para a **1,5 m** do último avistamento (`offset.length_squared() <= 2.25`, [wolf.gd:563](../../src/entities/wolf.gd#L563)) e o anel do cerco é `ENCIRCLE_RING = BITE_RANGE - 0.45 = 1,5 m` ([`:39`](../../src/entities/wolf.gd#L39)); 8 m é a distância em que a perseguição ainda corre (`SPEED_RUN if _dist_player > 6.0`, [`:519`](../../src/entities/wolf.gd#L519)) | **melhorar sem tirar** — o 1,5 m é contrato da 10, não descuido |
| coesão e separação do bando em 15 m | coesão é **24 m**, recomputada todo passo ([main.gd:39](../../src/main.gd#L39), [`:411`](../../src/main.gd#L411), grafo em [`:997-1019`](../../src/main.gd#L997-L1019)) com mordaca de 18 m sobre a toca ([`:646`](../../src/main.gd#L646)); separação é o assento angular `TAU/n` ([wolf.gd:552-555](../../src/entities/wolf.gd#L552-L555)) e o setor de ronda ([`:698-705`](../../src/entities/wolf.gd#L698-L705), [`:712-717`](../../src/entities/wolf.gd#L712-L717)) | **já entregue** (15 m seria *reduzir*) |
| "alvo compartilhado" | `_territory_center(n)` é a média das posições lidas da matilha ([wolf.gd:698-705](../../src/entities/wolf.gd#L698-L705)), e a leitura é mútua — todos caem no mesmo número | **já entregue** |
| patrulhar | `_leaf_wander` ([wolf.gd:656-674](../../src/entities/wolf.gd#L656-L674)) é o chão de fundo do escore ([`:860-862`](../../src/entities/wolf.gd#L860-L862)) | **já entregue** |
| farejar | `_find_scent` varre 7×7 na camada e abre camadas vizinhas se nada passa de `SCENT_MIN` ([wolf.gd:972-1012](../../src/entities/wolf.gd#L972-L1012)), com memória de 30 s e teto de 32 células ([`:32-33`](../../src/entities/wolf.gd#L32-L33), [`:639-653`](../../src/entities/wolf.gd#L639-L653)) | **já entregue** |
| descansar / dormir com energia < 0,2 | nenhuma folha, nenhum campo, nenhum literal: `grep -rniE "\bsleep\b\|dormir\|descansar\|repouso\|torpor" src` não devolve comportamento nenhum (só `const IDLE := "ocioso"` do runtime do oráculo) | **entra novo** — §4 |
| uivo periódico | existe como **som** com cooldown global e raio próprios ([audio_director.gd:43](../../src/audio/audio_director.gd#L43), [HOWL_RANGE `:126`](../../src/audio/audio_director.gd#L126), disparo em [`:592-609`](../../src/audio/audio_director.gd#L592-L609)); existe como **sinal de convocação** não — a 20 recusou e o motivo está escrito | **melhorar sem tirar** / sinal: **recusado** — §4.2 |
| carcaça que restaura a fome | o cadáver é **visual tombado por 6 s** ([wolf.gd:40](../../src/entities/wolf.gd#L40), [`:1216-1221`](../../src/entities/wolf.gd#L1216-L1221)), colhido a cada 1 s ([main.gd:31](../../src/main.gd#L31), [`:414-417`](../../src/main.gd#L414-L417), corpo [`:1046-1058`](../../src/main.gd#L1046-L1058)); `feed()` só roda quando **o jogador** mata ([main.gd:1125](../../src/main.gd#L1125) → [wolf.gd:1340](../../src/entities/wolf.gd#L1340)) | **entra novo** — §5 |
| adubar o solo depois | não existe como fertilidade; existe o **canal BLOOD** com meia-vida 55 s difundindo a 0,16 ([aether_field.gd:13](../../src/world/aether_field.gd#L13), [`:15`](../../src/world/aether_field.gd#L15)), escrito na morte ([wolf.gd:1331](../../src/entities/wolf.gd#L1331)) e lido pelo faro ([`:991-993`](../../src/entities/wolf.gd#L991-L993)) | **entra novo, lido no canal existente** — §5.3 |
| coelho, cervo, necrófago | nenhuma segunda espécie no repositório; a escada da 20 é galinha/pato/passarada/lobo/urso | **entra novo, depois da 20** — §6 |
| (o pedido não pede) cruzar com cooldown e filhote crescendo | já pousado: `_breedable` exige adulto + `mate_cd <= 0` + `hunger <= 0,55` + `hp >= 0,60·máx` ([main.gd:551-554](../../src/main.gd#L551-L554)), roda no passo ([`:436-439`](../../src/main.gd#L436-L439)), `_born_from` herda toca e lar ([`:588-590`](../../src/main.gd#L588-L590)), fase escala corpo e força ([wolf.gd:89-90](../../src/entities/wolf.gd#L89-L90)) | **o pedido está atrás do código** |

## 2. As três recusas, cada uma com o número que a reabre

### 2.1 `Timer` por animal — recusado; a intenção fica, o mecanismo não

**Decisão:** nenhuma cadência de mente sai do passo de simulação. O relógio autoritativo é um só —
`SimClock` declara nos comentários que "toda decisão de IA, todo imprint de Éter e todo tick de rede
vivem aqui" ([sim_clock.gd:1-7](../../src/core/sim_clock.gd#L1-L7)) — e o corpo dele é
`_sim_tick()` ([main.gd:381-446](../../src/main.gd#L381-L446)): fila de gravidade, escoamento,
difusão do Éter, matilha, **uma** chamada `w.sim_step(elapsed, dt)` por lobo, recolha de cadáver,
fila de respawn, roda de acasalamento, `clock.tick += 1` ([`:440`](../../src/main.gd#L440)) e o
`tick_journal.record` dentro do cronômetro do passo ([`:441-446`](../../src/main.gd#L441-L446)).

**O que um `Timer` quebra, com nome e linha.** (1) A cadência do journal: `record()` recusa tick
duplicado, em regressão ou com salto — exige `last_tick + 1`
([tick_journal.gd:69-87](../../src/persistence/tick_journal.gd#L69-L87)) — e um sinal de `Timer`
chega por relógio de engine, não por passo: dois disparos no mesmo frame chamam `record` com o mesmo
`clock.tick` e o journal **fecha a corrida com `quit(1)`** ([main.gd:443-446](../../src/main.gd#L443-L446)).
(2) O orçamento: `advance()` corta em `MAX_STEPS_PER_FRAME = 5` e conta o que sobrou como
`dropped_ticks` à vista ([sim_clock.gd:19-29](../../src/core/sim_clock.gd#L19-L29)); `Timer` não
pergunta ao relógio se o passo dele existiu — numa travada ele decide **mais** vezes que a mente, e
o `worst_step_ms` passa a incluir trabalho que nenhum número descreve. (3) A cadência nomeada da
casa, que hoje é toda derivada do passo: `AETHER_PERIOD 0,25` ([main.gd:27](../../src/main.gd#L27)),
`VIZ_PERIOD` ([`:29`](../../src/main.gd#L29)), `CORPSE_CHECK_PERIOD 1,0` ([`:31`](../../src/main.gd#L31)),
`RESPAWN_DELAY 45,0` ([`:30`](../../src/main.gd#L30)), `MATE_PERIOD 1,0` ([`:672`](../../src/main.gd#L672)),
`SCENT_PERIOD 0,25` ([wolf.gd:30](../../src/entities/wolf.gd#L30)) — nenhum `Timer` no caminho.

**Como o pedido fica atendido sem o nó.** A janela de 0,5–1,0 s que o dono pediu **já é o número da
histerese**: `_scorer.min_interval = 0.6` ([wolf.gd:808](../../src/entities/wolf.gd#L808)), sobre os
padrões da classe `0,06`/`0,45` ([utility_scorer.gd:41-42](../../src/ai/utility_scorer.gd#L41-L42)),
com `min_lead = 0.05` exigindo vantagem real para trocar de intenção
([`wolf.gd:807`](../../src/entities/wolf.gd#L807)). A decisão continua no `sim_step`
([`:887-925`](../../src/entities/wolf.gd#L887-L925)) e o `intent` continua sendo a única saída
visível — que é o que o journal hashiza.

**O furo real que a leitura expõe.** Duas cadências do lobo são **literais anônimos**, e é isso que
impede a casa de dizer "a cadência é nomeada": `_saw_cd = 2.0` no registro de avistamento
([wolf.gd:963](../../src/entities/wolf.gd#L963)) e `_wander_cd = _rng.randf_range(4.0, 9.0)` na
ronda ([`:664`](../../src/entities/wolf.gd#L664)) — mais o raio de chegada `> 2.0` da mesma folha
([`:662`](../../src/entities/wolf.gd#L662)) e os dois sorteios do desemperto `0.35..0.8` /
`0.7..1.3` ([`:1252-1253`](../../src/entities/wolf.gd#L1252-L1253)). Nomear é um commit de
`src/entities/wolf.gd` com zero mudança de comportamento, e é o **furo #207**. **Braço rejeitado:**
migrar essas cadências para `Timer` — reabre **somente** se alguém medir `dropped_ticks > 0`
atribuído à mente, o que nenhuma corrida desta árvore mostrou (a suíte fecha `perdidos=0`; AGENTS,
pouso da 29).

### 2.2 `AnimalBase extends CharacterBody3D` — recusado; a base é a da 20, sem corpo novo

**Decisão:** nenhuma classe base nova com corpo físico. A base comum **já tem forma escrita pela
perna que a compra**, e a 20 é ela:

> "A resposta cirúrgica é **uma base comum mínima** (`identity`, `alive`, `intent`, `mind`,
> `center()`, `take_damage()`) — **não** um `Entity` genérico com componentes, que é reescrever a
> casa." — [`20:630-632`](20-mente-autonoma-de-mobs-e-ecossistema.md)

**Custo de um corpo `CharacterBody3D` num mundo de voxels**, lido no que existe: o `VoxelBody` é o
integrador AABB-contra-voxel que a casa adotou com motivo no comentário — mesmo código no cliente e
no dedicado headless, barato o bastante para dezenas de corpos
([voxel_body.gd:1-4](../../src/entities/voxel_body.gd#L1-L4)) — e dele dependem as cinco leituras
que a árvore do lobo consulta: `SUBSTEP 0,35` ([`:7`](../../src/entities/voxel_body.gd#L7)),
gravidade `24,0` ([`:17`](../../src/entities/voxel_body.gd#L17)), `step_up 0,62`
([`:19`](../../src/entities/voxel_body.gd#L19)) e, sobretudo, `blocked_horizontal`
([`:24`](../../src/entities/voxel_body.gd#L24)), que é o **único** gatilho da escada
pulou-cavou-destravou ([wolf.gd:1251-1266](../../src/entities/wolf.gd#L1251-L1266)) e da boia do
nado ([`:906-915`](../../src/entities/wolf.gd#L906-L915), [`:1224-1229`](../../src/entities/wolf.gd#L1224-L1229)).
Trocar o corpo é reescrever `in_water`, `on_ground`, `feet_pos` e o `can_step_over` que decide quem
cava (dossiê 20 relendo a 12), e o `move_and_collide` ([`voxel_body.gd:47`](../../src/entities/voxel_body.gd#L47))
não tem equivalente no `CharacterBody3D` para uma grade de 1 m sem `NavigationMesh`.

**Braço aceito, e é o da 20:** a segunda espécie entra **pela base mínima**, não por herança física.
O fork tipado que obriga a base a existir está na 20 — `state_hash()` declara `var living:
Array[Wolf]` e itera `for wolf: Wolf in roster` ([tick_journal.gd:22-26](../../src/persistence/tick_journal.gd#L22-L26)),
e o mesmo tipo se repete em `audio_director.gd:579`, `water_fx.gd:248` e nas 24 linhas de `main.gd`
que a contagem do §E lista. **Número que reabre o braço do `AnimalBase` com corpo próprio:** a
checagem `duas_especies_no_jogo` da 20 ([`20:898-906`](20-mente-autonoma-de-mobs-e-ecossistema.md)),
cujo critério a própria 20 escreve: *"se só `is Wolf` e `Array[Wolf]` quebram, a base é essa lista;
se quebrar mais, a lista estava errada"* ([`:632-633`](20-mente-autonoma-de-mobs-e-ecossistema.md)).

### 2.3 `NavigationAgent3D` — recusado; a pergunta primeiro é "com que frequência o lobo erra o caminho?"

**Decisão:** nenhuma agente de navegação nesta perna. Os voxels são mutáveis em execução por quatro
escritores, e um `NavigationAgent3D` exige `NavigationMesh` re-assado a cada escrita: o jogador
lava ([player.gd:737](../../src/entities/player.gd#L737)) e coloca ([`:763`](../../src/entities/player.gd#L763)),
o lobo cava ([wolf.gd:1204](../../src/entities/wolf.gd#L1204)), o grão em voo escreve ao pousar
([falling_block_spawner.gd:32](../../src/entities/falling_block_spawner.gd#L32)) e a água escoa
pela porta `_escreve_celula_de_agua` ([voxel_world.gd:444-446](../../src/world/voxel_world.gd#L444-L466)),
chamada pelo solver dentro do passo ([main.gd:396-397](../../src/main.gd#L396-L397)). Os dois
únicos leitores de `world.block_changed` hoje são a fila de gravidade
([block_update_queue.gd:35](../../src/world/block_update_queue.gd#L35)) e o escoamento
([water_sim.gd:232](../../src/world/water_sim.gd#L232)); um terceiro leitor que re-assa geometria
paga do mesmo teto de **8 000 µs/frame** que a malharia já consome
([voxel_world.gd:55](../../src/world/voxel_world.gd#L55), as duas guardas
[` :797`](../../src/world/voxel_world.gd#L797)/[`:812`](../../src/world/voxel_world.gd#L812)).

**O que ele teria de substituir, item por item** — os cinco apensos de folha escrevem
`_move_target`/`_speed` e nenhum deles escreve "um caminho": fuga ([wolf.gd:498-499](../../src/entities/wolf.gd#L498-L499)),
perseguição com assento ([`:514`](../../src/entities/wolf.gd#L514), [`:518-519`](../../src/entities/wolf.gd#L518-L519)),
apuro ao último avistamento ([`:560`](../../src/entities/wolf.gd#L560), [`:567-568`](../../src/entities/wolf.gd#L567-L568)),
rastro ([`:578`](../../src/entities/wolf.gd#L578), com o poleiro em [`:623-636`](../../src/entities/wolf.gd#L623-L636)),
ronda por setor ([`:661`](../../src/entities/wolf.gd#L661), [`:666`](../../src/entities/wolf.gd#L666),
[`:670-673`](../../src/entities/wolf.gd#L670-L673)). A isso somam-se três peças que o agente **não**
repõe: `_resolve_dry_target()` — o filtro pós-tick que recusa alvo em água, chamado
[`:924`](../../src/entities/wolf.gd#L924) **fora** dos 400 µs do `SubtreeGuard`
([`:452-453`](../../src/entities/wolf.gd#L452-L453)) —, `_shore_point` ([`:729-739`](../../src/entities/wolf.gd#L729-L739))
e o compromisso de travessia `_demand_shore` ([`:747-758`](../../src/entities/wolf.gd#L747-L758)).
Um agente dá rota; não dá **rota seca**, nem margem, nem a promessa cumprida no fim do passo.

**Número que reabre o braço — e é a primeira tarefa desta perna:** a **taxa de desvio nunca foi
medida**. Ninguém conta com que frequência a escada do desemperto falha; o `trips` do `SubtreeGuard`
mede tempo de árvore ([wolf.gd:1372-1373](../../src/entities/wolf.gd#L1372-L1373)), não progresso do
corpo. A colheita proposta é um contador por lobo — `passos_sem_avanco` (velocidade pedida > 0 e
deslocamento planar < ε por N passos consecutivos) publicado no `diagnostics()` com o resto — e o
critério de reabertura fica `[TARGET]` até a primeira corrida; o comando que decide é o runner de
reações — `godot --headless --path . --script tests/aether_reactions_test.gd` (pin
[README.md:434](../../README.md#L434)), cuja última linha é o contrato — com o cenário da matilha.
Isso é o **furo #208**.

## 3. O que é necessidade nova mesmo: energia e vida social

### 3.1 `energy` — campo, constante nomeada e três consumidores

**Decisão:** `var energy: float = 1.0` ao lado de `hunger` ([wolf.gd:175](../../src/entities/wolf.gd#L175)),
andando no **mesmo** bloco de decaimento do `sim_step` onde a fome já anda
([`:890-898`](../../src/entities/wolf.gd#L890-L898)), com duas constantes nomeadas —
`ENERGY_DRAIN` e `ENERGY_RECOVER` (descansando) — e um limiar `ENERGY_REST_AT`, que é onde o número
do pedido (0,2) entra: como **nome**, não como literal na folha. Os consumidores, cada um com a
linha que lê:

1. a nova folha `descansar` (§4.1), condição `_cond_intent("rest")` no mesmo padrão de
   [`:457-458`](../../src/entities/wolf.gd#L457-L458);
2. a opção `hunt` do escore, que hoje tem `fome`, `agressao`, `alvo a vista`, `proximidade percebida`,
   `presa percebida`, `coragem` e `filhote nao caa` ([`:822-846`](../../src/entities/wolf.gd#L822-L846))
   — `cansado` entra como mais uma consideração **invertida**, no estilo da `"ferido"` do `flee`
   ([`:815-816`](../../src/entities/wolf.gd#L815-L816));
3. `feed()` ([`:1348-1350`](../../src/entities/wolf.gd#L1348-L1350)), que hoje só devolve fome e
   passaria a devolver energia também — é o elo que faz a carcaça do §5 ter consequência.

`state_dict()` ([`:1376-1389`](../../src/entities/wolf.gd#L1376-L1389)) e `load_state()`
([`:1411`](../../src/entities/wolf.gd#L1411) para a fome) ganham a chave, no mesmo regime do
`phase`/`age_ticks`/`mate_cd` que a 11 registrou: **vão para o disco com o bicho, não para o hash**.
As taxas ficam `[TARGET]` até a corrida, com a regra de derivação escrita antes: uma energia que
esvazia em `T` passos precisa deixar o censo inteiro (até `CENSUS_CAP 12`,
[main.gd:18](../../src/main.gd#L18)) acordado por mais que `RESPAWN_DELAY 45,0`
([`:30`](../../src/main.gd#L30)), senão a alcateia dorme em bloco e o rastro do §5 morre de
inanição — falsificável pela checagem `_test_censo_respeita_teto` do runner, já listada em
[tests/aether_reactions_test.gd:34-35](../../tests/aether_reactions_test.gd#L34-L35).

**Braço rejeitado:** `energy` no gate de acasalamento (`_breedable`,
[main.gd:551-554](../../src/main.gd#L551-L554)). Custo: mexe na dinâmica reprodutiva que a 11
gateou e é o `MATE_*` de outra perna; reabre com a curva de censo multi-semente pedindo.

### 3.2 `social` — déficit de isolamento, lido da mesma volta que o bando já dá

**Decisão:** `var social: float = 1.0`, **sem percepção nova**: o `sim_step` já chama
`_read_pack()` ([wolf.gd:881-882](../../src/entities/wolf.gd#L881-L882), chamado em
[`:918`](../../src/entities/wolf.gd#L918)) e `_sense()` já itera `_pack` contando pânico e confiança
([`:944-951`](../../src/entities/wolf.gd#L944-L951)). O déficit cresce quando o `_pack` volta
vazio/curto e cai quando a volta devolve vizinhos — duas constantes (`SOCIAL_DEFICIT`,
`SOCIAL_GAIN`) e um limiar. Consumidor único na entrada: a opção `patrol`, hoje com um piso plano de
`0.22` ([`:860-862`](../../src/entities/wolf.gd#L860-L862)), passa a ter o isolamento como peso —
o lobo sozinho rondar pior, que é a forma numérica do que a 10 chama de matilha.

**Braço rejeitado:** `social` como fator do `hunt`. Razão: o cerco **já** distribui assentos por
contagem de vizinhos com `intent == "hunt"` ([`:529-545`](../../src/entities/wolf.gd#L529-L545));
um segundo número social no mesmo ramo daria duas autoridades para a mesma pergunta, e o comentário
da `:837-843` nomeia exatamente esse perigo (o portão do filhote mora no escore, não na árvore).
Reabre com o número de caçadas em bando vs. solo medido no censo.

### 3.3 `medo` continua derivado — e por quê

**Decisão: não armazenar.** `_fear_level` é soma de quatro leituras do mundo ([wolf.gd:952-953](../../src/entities/wolf.gd#L952-L953)):
o canal FEAR do Éter ([`:935`](../../src/entities/wolf.gd#L935), meia-vida 120 s e difusão 0,10 em
[aether_field.gd:13-15](../../src/world/aether_field.gd#L13-L15)), a ameaça própria com decaimento
([`wolf.gd:897`](../../src/entities/wolf.gd#L897)), o sangue no ar ([`:936`](../../src/entities/wolf.gd#L936))
e o contágio do bando com `PACK_PANIC_FEAR = 0,55` ([`:53`](../../src/entities/wolf.gd#L53)). Um
campo `fear: float` **duplicaria** `_threat` + o contágio, congelaria o que o campo difunde e — o
pior — criaria duas respostas para o `flee` (`"terror no ar"` lê `_fear_level`,
[`:811-812`](../../src/entities/wolf.gd#L811-L812)). **Número que reabre:** se a difusão sair do
passo (dossiê 05, débito declarado em AGENTS) ou se o canal FEAR deixar de ser lido por corpo, a
mente precisa de memória própria de susto.

### 3.4 Consequência de versão — veredito lido, não presumido

A pergunta que abre esta seção é: `hunger` entra no hash hoje? **Não.** Ela é **persistida** —
`"hunger": hunger` em `state_dict()` ([wolf.gd:1380](../../src/entities/wolf.gd#L1380), lida em
[`:1411`](../../src/entities/wolf.gd#L1411)) — mas **não é projetada**: a projeção do
`TickJournal.state_hash()` é exatamente `[identity, mind.identity, mind.kind, intent, beliefs]`
([tick_journal.gd:35](../../src/persistence/tick_journal.gd#L35)), e o comentário do lobo diz isso
por escrito ([wolf.gd:1381-1387](../../src/entities/wolf.gd#L1381-L1387): "`state_hash` … nao le
`state_dict()` … `FORMAT_VERSION` continua 1"). Logo:

- `energy` e `social` como campos armazenados **não** mudam a projeção → **não** é decisão de
  versão → os hashes publicados **não** se re-derivam por causa deles;
- eles movem hash **por estado**, do mesmo jeito que a 17/18/20/28 registraram: comportamento
  diferente produz `intent` e crenças diferentes
  ([`20:615-619`](20-mente-autonoma-de-mobs-e-ecossistema.md));
- `intent = "rest"` (§4.1), esse sim, **entra** no hash — porque `intent` está na projeção e o
  valor novo muda a sequência gravada. É o mesmo preço que a casa aceitou ao admitir `torpor` para o
  urso (registro de 2026-11-26 do AGENTS), e é por isso que ele entra **declarado**, não de carona.

A checagem que paga o veredito está no §7: `projecao_do_journal_nao_ganhou_campo`, no runner
[`tests/tick_journal_test.gd`](../../tests/tick_journal_test.gd).

## 4. Ócio: descansar, dormir, e o uivo que já existe como som

### 4.1 Onde a folha entra na árvore, e por que depois de farejar

A árvore é uma `Selector` de quatro filhos dentro de um `SubtreeGuard("mente.lobo", …, 400)`
([wolf.gd:452-453](../../src/entities/wolf.gd#L452-L453)): `[flee, hunt, sniff, patrol]`
([`:426-454`](../../src/entities/wolf.gd#L426-L454)). A folha nova entra **quarta**, entre `sniff`
e `patrol`:

`Selector[flee, hunt, sniff, **rest**, patrol]`

O argumento é o que cada uma das outras quatro significa: **fugir** ganha de tudo (o corpo que para
para dormir é o corpo que morre); **caçar** ganha do repouso porque a faminta é a necessidade que a
casa já gateou em `lo = 0,25` ([`:823-824`](../../src/entities/wolf.gd#L823-L824)) e o pedido do
dono não pede inverter isso; **farejar** ganha porque rastro é oportunidade que expira — a memória
é de 30 s ([`:32`](../../src/entities/wolf.gd#L32)) e a inspeção tem `INSPECT_SECONDS 2,0`
([`:31`](../../src/entities/wolf.gd#L31)); e o repouso **ganha da patrulha** porque a patrulha é o
piso deliberado do escore ([`:858-862`](../../src/entities/wolf.gd#L858-L862)) — "nada melhor a
fazer" é exatamente o que descansar quer dizer.

Na prática isso significa **duas** mudanças e nenhuma remoção: uma `Sequence` nova na `Selector` e
uma opção `"rest"` no `_build_scorer()` ([`:806-862`](../../src/entities/wolf.gd#L806-L862)). A
folha não escreve trajetória: deixa `_speed = 0.0`, e o ramo de já-chegado da locomoção
([`:1247-1249`](../../src/entities/wolf.gd#L1247-L1249)) faz o corpo parar sozinho — sem folha de
"andar devagar", sem `Timer`, sem nós novos.

**Custo de estado, respondido com as quatro perguntas:** roda por tick (o `sim_step` já roda), uma
condição por lobo (o `_cond_intent` é um closure, [`:457-458`](../../src/entities/wolf.gd#L457-L458)),
nenhuma alocação nova no caminho quente além do `Dictionary` do blackboard que já existe
([`:923`](../../src/entities/wolf.gd#L923)), e a testemunha é o `tree_stats()` do F3
([`:1372-1373`](../../src/entities/wolf.gd#L1372-L1373)) — a quinta folha entra no **mesmo** teto de
400 µs, o que obriga a non-regression do §7.

### 4.2 O uivo: o som fica onde está, o sinal continua recusado

**O que já funciona e não pode ser duplicado:** o diretor de áudio decide sozinho, por leitura.
`_vocalize(wolf, st, delta)` ([audio_director.gd:592-609](../../src/audio/audio_director.gd#L592-L609))
toca latido quando `intent == "hunt"` e perto do jogador ([`:597-601`](../../src/audio/audio_director.gd#L597-L601)),
e para tudo que não seja `patrol`/`investigate` ([`:609-610`](../../src/audio/audio_director.gd#L609-L610));
o uivo sai com cooldown global anti-coros `_howl_cd` ([`:188`](../../src/audio/audio_director.gd#L188),
decrementado em [`:250`](../../src/audio/audio_director.gd#L250) no `_physics_process`
[`:230-231`](../../src/audio/audio_director.gd#L230-L231)) contra `HOWL_COOLDOWN 18,0`
([`:43`](../../src/audio/audio_director.gd#L43)) e raio `HOWL_RANGE 70,0`
([`:126`](../../src/audio/audio_director.gd#L126), convertido em unidade de audibilidade em
[`:159`](../../src/audio/audio_director.gd#L159)). O "uivo periódico" do pedido **já está pago
aqui**, com cooldown próprio e com a matriz global que evita o coro.

**A recusa, na letra da 20** — [`20:419-421`](20-mente-autonoma-de-mobs-e-ecossistema.md):

> "- **B (não escolhido agora): o uivo como convocação** — custo: sinal novo entre lobos, um `intent`
> novo (o convocado tem o que responder) e `intent` entra no hash. Só reabre com o A verde e o dono
> pedindo alcateia auditiva."

**Então o uivo desta perna entra com o número daquela recusa, não por cima dela:** o braço A da 20
(reeleição de alvo pela utilidade, [`:412-418`](20-mente-autonoma-de-mobs-e-ecossistema.md)) é o
gate que a própria recusa exige ("só reabre com o A verde"), e o A **não tem corrida verde** — a 20
está escrita na `main` (1 109 linhas, re-derivada em `4d1d731`) mas **não implementada**: a fila viva
do índice ainda a lista como andamento. Consequência: o uivo-que-chama **não entra** na 31; entra, no
máximo, a cadência dele nomeada. E há um detalhe lido que o pedido ignorou: o `acted` do lobo
([wolf.gd:16](../../src/entities/wolf.gd#L16)), emitido em [`:1319`](../../src/entities/wolf.gd#L1319)
e [`:1335`](../../src/entities/wolf.gd#L1335), **não tem nenhum consumidor em `src/`** — `main.gd`
conecta apenas o do jogador ([`:214`](../../src/main.gd#L214)) e o handler ([`:1072-1077`](../../src/main.gd#L1072-L1077))
só conhece `"break"`/`"place"`. Rotear uivo por ali seria escrever duas linhas em `audio_director.gd`
e uma em `main.gd` — arquivos que esta perna não reclama. **Fica como débito nomeado, furo #211.**

**A consequência que o repouso tem sobre o uivo, e é um efeito colateral real:** o portão
[`audio_director.gd:609-610`](../../src/audio/audio_director.gd#L609-L610) é uma **lista enumerada de
intents**. Um lobo com `intent == "rest"` cai fora dela e para de uivar — silencioso, sem erro, sem
checagem vermelha. A decisão escrita antes do código é uma de duas: **ou** o `rest` entra na lista
do diretor (duas linhas em `audio_director.gd`, com a checagem do §7 contando uivos por intent),
**ou** a casa aceita que quem dorme não uiva — que é a leitura biológica, e é a escolhida desta
página. O número que reabre: taxa de uivos por minuto na janela com alcateia descansando, medida na
sonda com janela do dossiê 23 §5.4, hoje `[OPEN]`.

## 5. A carcaça: o corpo que fica, quem come, o que aduba

**O estado de hoje, lido na ordem do dia.** `die()` imprime BLOOD 1,1 e FEAR 0,55 no corpo
([wolf.gd:1331-1332](../../src/entities/wolf.gd#L1331-L1332)), arma `_corpse_timer = CORPSE_SECONDS`
([`:1333`](../../src/entities/wolf.gd#L1333)) com `CORPSE_SECONDS = 6,0`
([`:40`](../../src/entities/wolf.gd#L40)), emite `died` ([`:1334`](../../src/entities/wolf.gd#L1334));
o `_physics_process` tomba o visual ([`:1216-1221`](../../src/entities/wolf.gd#L1216-L1221)) e
`finished()` ([`:1354-1355`](../../src/entities/wolf.gd#L1354-L1355)) entrega o corpo à recolha, que
roda a cada 1 s ([main.gd:414-417](../../src/main.gd#L414-L417)) e no `:1012-1024` tira o lobo da
lista, apaga os buffers de matilha, `queue_free()` e empurra a vaga com a toca do morto
([`:1058`](../../src/main.gd#L1058)). Comer é consequência de **morte do jogador**:
`_on_wolf_bit` → `w.on_kill(ACTOR_PLAYER)` ([`:1122-1125`](../../src/main.gd#L1122-L1125)) →
`feed(_player.position3())` ([wolf.gd:1340](../../src/entities/wolf.gd#L1340),
[`:1348-1350`](../../src/entities/wolf.gd#L1348-L1350)). **Nenhum ser vivo deste mundo come nada do
mundo**, e cadáver nenhum dura mais que 6 s: é o **furo #209**.

### 5.1 Entidade no chão — a recusa da 20 cobre, e o comprador é o que muda a conta

**A letra da 20** — [`20:561-563`](20-mente-autonoma-de-mobs-e-ecossistema.md):

> "- **Braço B: `DropItem` no mundo** (entidade física, coleta por proximidade, persistência no
> save). Rejeitado porque nada no pedido depende dele, e porque introduz estado de mundo novo sem
> gate — e o mundo que muda sozinho é a pauta das pernas 17/18/26, que já têm fila própria."

**O que reabre o braço é a própria cláusula da recusa**: *"nada no pedido depende dele"* deixa de
ser verdade no instante em que existe um **consumidor** — o necrófago do §6 e o `feed()` de quem
achar a carcaça são exatamente os dois compradores que a 20 previu e não tinha. Não é preferência
desta perna: é a condição escrita lá, cumprida aqui, e por isso o nome da checagem da 20
(`lobo_morto_dropa_carne`, [`20:862-866`](20-mente-autonoma-de-mobs-e-ecossistema.md)) é
referenciado, não reescrito.

**Pré-requisitos que não são desta perna.** Um drop/carcaça física esbarra nos dois forks que a 20
dona: o **#76** — `_on_attacked` é `if target is Wolf:` **sem `else`**
([main.gd:1105-1107](../../src/main.gd#L1105-L1107)), então alvo não-lobo não sofre dano e não
imprime nada — e o **#83** — a mordida é tipada em `Wolf` nos dois lados (`signal bit_player(wolf:
Wolf, amount: float)`, [wolf.gd:13](../../src/entities/wolf.gd#L13), `ACTOR_PLAYER`
([`:18`](../../src/entities/wolf.gd#L18) e os `mind.remember(..., ACTOR_PLAYER, ...)`
([`:786`](../../src/entities/wolf.gd#L786), [`:964`](../../src/entities/wolf.gd#L964)). Ambos têm
dono nomeado na 20; **a 31 não os paga, e não finge que paga**: a forma mínima abaixo existe
justamente para não depender deles.

**Decisão (braço aceito): a carcaça é estado do lobo morto, não entidade nova.** O corpo fica na
lista com `alive == false` até ser consumido ou expirar (`CARCASE_SECONDS [TARGET]`), e a recolha
([main.gd:1046-1058](../../src/main.gd#L1046-L1058)) só tira o que passou do limiar. Duas
propriedades saem disso **de graça**, e são elas que decidem o braço:

- **a projeção do journal não se move**: `state_hash()` só aceita `if wolf.alive`
  ([tick_journal.gd:22-26](../../src/persistence/tick_journal.gd#L22-L26)) — um morto presente não
  entra no hash, então **zero decisão de versão**, sem tocar `FORMAT_VERSION`
  ([`:4`](../../src/persistence/tick_journal.gd#L4));
- **o faro já sabe onde é**: o BLOOD da morte ([wolf.gd:1331](../../src/entities/wolf.gd#L1331)) é
  lido pelo `_find_scent` com peso `BLOOD + 0,35·WORK` ([`:991-993`](../../src/entities/wolf.gd#L991-L993)),
  então o carniceiro encontra a carcaça pelo mecanismo que a 10 pousou, sem sinal novo.

**Custo assumido, com linha:** segurar o corpo segura a vaga. O censo usa `wolves.size()` contra
`CENSUS_CAP 12` ([main.gd:18](../../src/main.gd#L18)) e a fila de reposição nasce na recolha
([`:1058`](../../src/main.gd#L1058), consumida em [`:418-431`](../../src/main.gd#L418-L431) com
`RESPAWN_DELAY 45,0`) — logo uma carcaça longa **reduz** o censo vivo. É por isso que o limiar tem
de ser corrido antes de nomeado, e é por isso que a checagem do §7 imprime os dois números juntos.
**Braço rejeitado:** a carcaça como bloco/itens no inventário — esbarra na reserva de ids
([block_defs.gd:5-8](../../src/world/block_defs.gd#L5-L8), `9…18` prometidos ao doc 10,
`COUNT = 23` em [`:37`](../../src/world/block_defs.gd#L37)) e nos ids que a 20 (≥ 23) e a 28 (≥ 27)
já reclamam para carne e cabeças; e o inventário hoje **conta blocos** — `count_of(b: int)`
([inventory.gd:114](../../src/items/inventory.gd#L114)) não tem enum de item nenhum.

### 5.2 Quem come: a ordem é carcaça → necrófago, nunca o contrário

`feed(p_pos)` ([wolf.gd:1348-1350](../../src/entities/wolf.gd#L1348-L1350)) hoje é chamado de um só
lugar e com uma só origem. A mudança mínima é **um chamado novo no ramo de achar a carcaça** — o
lobo que chega onde o faro mandou (`_leaf_investigate`, [`:571-609`](../../src/entities/wolf.gd#L571-L609))
e encontra corpo come, com o mesmo `hunger -= 0,45` e o mesmo `mind.remember("fed", …)`
([`:1350`](../../src/entities/wolf.gd#L1350)) — sem tocar no caminho do jogador que mata
([main.gd:1125](../../src/main.gd#L1125)). O necrófago do §6 é o **segundo** comprador do mesmo
estado, e é por isso que ele vem depois: a ordem é fato de dependência, não de gosto.

### 5.3 Adubo: ler o BLOOD que já existe, não abrir canal novo

**Decisão:** a fertilidade do solo é **leitura do `Channel.BLOOD`**, não grandeza nova. Os números
do canal estão na tabela do registro da 29: meia-vida **55 s** e difusão **0,16**
([aether_field.gd:13-15](../../src/world/aether_field.gd#L13-L15)), com teto `MAX_VALUE 4,0`
([`:17`](../../src/world/aether_field.gd#L17)); escrito na morte por [`wolf.gd:1331`](../../src/entities/wolf.gd#L1331)
(1,1) e pela mordida ([`:785`](../../src/entities/wolf.gd#L785), 0,18), e já é lido por duas
mentes: o faro ([`:991-993`](../../src/entities/wolf.gd#L991-L993)) e o medo ([`:952-953`](../../src/entities/wolf.gd#L952-L953)).

**A contrapartida de versão, e é o argumento decisivo:** nenhum canal novo → `Channel.COUNT` continua **3**
([`aether_field.gd:9`](../../src/world/aether_field.gd#L9)) → o metadado que entra no SHA
([tick_journal.gd:36-39](../../src/persistence/tick_journal.gd#L36-L39), com `Channel.COUNT` na
linha [`:38`](../../src/persistence/tick_journal.gd#L38)) **não se move** → `FORMAT_VERSION`
continua 1 → os hashes das rodadas publicadas **não são re-derivados**. **Braço rejeitado:** um
quarto canal `NUTRIENT` — custo: `COUNT` e os arrays por célula mudam, o hash publicado muda **por
causa errada**, e o enum pertence ao dossiê 03 (canais morte/som/fogo), que é dono declarado dele em
AGENTS. Reabre se a corrida mostrar que BLOOD difunde rápido demais para ser sinal de solo
(comparar `HALF_LIFE[1] = 55,0` com o período de crescimento da vegetação, hoje `[OPEN]`).

**O gancho, e quem o escreve.** A regra que consome fertilidade é a da vegetação — o vigor alvo da
árvore, hoje chaveado **só em umidade**, mora em `src/world/vegetation.gd` nas funções
`_aptidao`/`_aptidao_de`/`_vigor_alvo`/`umidade_at` **[FORA DA MAIN: arquivo não rastreado]**. Esta
folha **não** escreve nesse arquivo, por dois motivos lidos: (1) o arquivo não está na `main` — `git
ls-files --error-unmatch src/world/vegetation.gd` erro —, e seus números de linha **se moveram
durante esta leitura**, então a casa exige prosa, não `arquivo:NNN`; (2) a **perna 30** é a dona do
gancho de colheita/adubo, e o contrato é cross-referenciar, não escrever. Onde a 30 pousar, a
assinatura do gancho é uma leitura a mais dentro do `_vigor_alvo` — o que **não** é escrita de
mundo, e por isso não gasta o orçamento de malha ([voxel_world.gd:55](../../src/world/voxel_world.gd#L55)).

## 6. Coelho, cervo e necrófago: onde caem na escada da 20

A escada está escrita na 20 — galinha (degrau 1), pato (2), passarada (3), lobo (4, "já pago, é o
degrau de referência"), urso (5, dossiê 28) — com o habitat lido do `enum Biome` e do
`surface_block` ([`20:654-673`](20-mente-autonoma-de-mobs-e-ecossistema.md)). O corte
dela é explícito: *"a 20 entrega os degraus 1–3 e o mecanismo; o degrau 5 é a 28"*.

**Colocação honesta: as três peças novas **estendem** a escada, não deslocam degrau nenhum.**

- **coelho** — terrestre, não-voador, foge antes de tudo. Precisa do que o degrau 4 já provou
  (`VoxelBody`, fuga com raio, `PACK`-none) e não precisa do que o degrau 1 compra (pastejo em
  superfície plana, pena). Entra como **1-b**: mesmo habitat TEMPERATE da galinha, corpo igual ao do
  lobo em miniatura, sem cavar (`DIG_MATERIALS` [wolf.gd:110-115](../../src/entities/wolf.gd#L110-L115)
  é lista de material do lobo, não do mundo).
- **cervo** — terrestre, foge a distância, não interage com toca. Entra como **3-b**: o que o
  distingue é o **horizonte de fuga**, a mesma pergunta que `_los_player` faz a 30 m
  ([`:934`](../../src/entities/wolf.gd#L934)) com outro número.
- **necrófago** — é **ave**, e a 20 já escreveu que o voo não existe e não é física nova
  ("*corpo no chão existe; nada voa*", [`20:473-474`](20-mente-autonoma-de-mobs-e-ecossistema.md),
  repetido na escada [`20:667`](20-mente-autonoma-de-mobs-e-ecossistema.md)). Depende **e** do voo do
  degrau 3 da 20 **e** do estado do §5: duplamente gated, não pode vir antes da carcaça existir. O
  `passaro_pousa_em_copa` da 20 ([`20:849`](20-mente-autonoma-de-mobs-e-ecossistema.md)) é a checagem
  que ele herda — com o `#80` no caminho (spawn aceita copa como chão: **69 de 1 024** colunas da
  grade amostrada têm copa como topo, registro AGENTS da 28).

**As checagens da 20 que a 31 não pode violar**, nomeadas onde elas estão
([`20:858-929`](20-mente-autonoma-de-mobs-e-ecossistema.md)): `duas_especies_no_jogo`
(:898) — a que decide o tamanho da base e, com ela, o §2.2; `bando_tem_teto_e_o_passo_caibo` (:858)
— teto de aves com `dropped_ticks == 0`; `passaro_nao_anda_no_chao`/`passaro_pousa_em_copa` (:849);
`cabeca_de_toda_especie` (:907); `chuva_nao_move_fauna` (:919), que é o **furo #79** da 20 e esta
perna **não** paga; `fauna_nao_infla_o_edits` (:924) — fauna viva, nenhum cavar, `world.edits`
intocado, o que vale também para a carcaça do §5 (ela não escreve voxel nenhum).

**Consequências duras, lidas no que corre hoje:**

1. **Roster tipado.** `for wolf: Wolf in roster` ([tick_journal.gd:23](../../src/persistence/tick_journal.gd#L23))
   com `Array[Wolf]` ([`:22`](../../src/persistence/tick_journal.gd#L22)): classe estrangeira no
   roster **quebra** — e a 20 já escreveu a consequência de versão por extensa
   ([`20:621-625`](20-mente-autonoma-de-mobs-e-ecossistema.md)). Não é detalhe de
   implementação: é gate do guard-rail do AGENTS (2026-11-20 (2), item 2).
2. **Reposição é de lobo.** A fila guarda `[RESPAWN_DELAY, w.den]`
   ([main.gd:1058](../../src/main.gd#L1058)) e `_spawn_wolves(1, int(vaga[1]))`
   ([`:431`](../../src/main.gd#L431)) — é o **#82**, dono 28.
3. **Spawn não pergunta habitat.** Os sete motivos de recusa do `_spawn_home_point` são distância,
   visada, coluna, molhado, encaixe, vaga e proximidade de toca — nenhum é bioma; é o **#80**.
4. **O verificador de crenças só conhece a palavra "lobo".** A regex de ids citados é
   `"(?i)lobo\\s+(\\d+)"` ([belief_verifier.gd:37](../../src/ai/belief_verifier.gd#L37)), dentro de
   `ids_citados()` ([`:35`](../../src/ai/belief_verifier.gd#L35)): citação de "coelho 7" é lida como
   **não-citação**, e a crença cai em quarentena. É o **furo #210** — aberto por esta leitura, não
   pela pauta.
5. **Fauna × clima continua fora.** Braço A da 20 ([`20:691`](20-mente-autonoma-de-mobs-e-ecossistema.md)):
   nenhuma fauna reage ao clima nesta perna (**#79**).

## 7. Gate: as checagens que esta perna deve, cada uma com a premissa

Formato da casa — nome, premissa falsificável, número impresso. Nenhuma delas nasce verde sem
corrida, e **o censo se re-deriva quando as checagens rodam**, nunca antes: `EXPECTED_CHECKS` é
**367** hoje ([tests/aether_reactions_test.gd:162](../../tests/aether_reactions_test.gd#L162)),
publicado pela linha `_check(_checks + 1 == EXPECTED_CHECKS, "censo de checagens", …)`
([`:3303`](../../tests/aether_reactions_test.gd#L3303)).

1. **`mecanicas_do_lobo_intactas`** — premissa: "não tirar as mecânicas" é contrato, e contrato tem
   checagem. A folha afirma, linha por linha, que a `Selector` continua com as quatro intenções de
   sempre ([wolf.gd:426-454](../../src/entities/wolf.gd#L426-L454)), que `_cond_intent` resolve
   `flee`/`hunt`/`investigate`/`patrol` ([`:457-458`](../../src/entities/wolf.gd#L457-L458)), que os
   gates nomeados continuam resolvendo (`lo` de `"fome"` = 0,25 em
   [`:823-824`](../../src/entities/wolf.gd#L823-L824); `PACK_PANIC_FEAR` = 0,55 em
   [`:53`](../../src/entities/wolf.gd#L53); `hunger` cresce 0,006/passos em
   [`:898`](../../src/entities/wolf.gd#L898)). Imprime `folhas=5 gate_fome=0.25 panic=0.55
   fome_por_passo=0.006` — **quatro** folhas antes, **cinco** depois, os números iguais.
2. **`descanso_existe_na_arvore`** — premissa: um lobo com `energy < ENERGY_REST_AT` e nenhum
   estímulo **publica** `intent == "rest"` (não é decoração se `intent` muda, porque `intent` é
   hashiado, [tick_journal.gd:35](../../src/persistence/tick_journal.gd#L35)). Imprime
   `passos_resto=N intent_observado=rest`.
3. **`descanso_nao_leva_ao_mundo`** — premissa do ócio honesto: dormindo, o lobo **não** escreve
   voxel, **não** imprinta FEAR e não anda. Imprime `edits_novos=0 imprint_novos=0 metros_andados=0.00`.
   É a irmã da `dreno` da 26: se o repouso mexer no mundo, o gate da fauna infla `world.edits`.
4. **`energia_anda_no_relogio_da_sessao`** — premissa: o decaimento é por **passo**, não por frame.
   Dois braços com `MAX_STEPS_PER_FRAME` estourado de propósito ([sim_clock.gd:19-29](../../src/core/sim_clock.gd#L19-L29))
   têm de dar a mesma `energy` por tick; imprime `energia_a=0.612 energia_b=0.612 dropped=N`.
   Falha com qualquer `Timer` no caminho — que é a premissa A desta folha, com número.
5. **`projecao_do_journal_nao_ganhou_campo`** — premissa do §3.4: dois lobos com `energy`/`social`
   diferentes e `identity`/`mind.identity`/`mind.kind`/`intent`/crenças **iguais** hasham **igual**.
   No runner [`tests/tick_journal_test.gd`](../../tests/tick_journal_test.gd); imprime
   `hash_igual=true campos_na_projecao=5`. É a falsificação direta de alguém mexer em
   [tick_journal.gd:35](../../src/persistence/tick_journal.gd#L35).
6. **`carcaca_tem_dono_e_expira`** — premissa do §5.1: morto continua na lista enquanto carcaça,
   **não** entra no hash (`alive == false` filtrado em [tick_journal.gd:24](../../src/persistence/tick_journal.gd#L24))
   e sai dela no limiar. Imprime `vivos=4 carcacas=1 no_hash=0 recolha_apos=T censo_piso=K`.
7. **`quem_chega_na_carcaca_comeria`** — premissa do §5.2: um lobo faminto solto a X m do corpo, com
   o BLOOD da morte no ar, chega e `hunger` cai. Imprime `hunger_antes=0.92 fome_depois=0.47
   passos=T achou_pelo_rastro=true` — a última cláusula é a que impede a checagem de verdear por
   linha reta, já que o faro lê `BLOOD + 0,35·WORK` ([wolf.gd:991-993](../../src/entities/wolf.gd#L991-L993)).
8. **`devio_contado`** — premissa do §2.3: o contador de passos sem avanço existe, imprime e nunca
   é lido por regra. Linha: `passos_sem_avanco=N de M passos (pico_lobo=identidade)`. Este número é
   o `[OPEN]` que a folha inteira precisa — sem ele a discussão `NavigationAgent3D` é adjetivo.
9. **`cadencia_sem_literal_anonimo`** — premissa do furo #207: o arquivo de cadências não contém
   literal de tempo fora de `const`. Saída: `constantes_de_cadencia=K` com a lista dos nomes.
10. **`necrofago_vem_depois_da_carcaca`** — ordem do §5/§6 como asserção: a checagem da ave exige
    carcaça; se a carcaça não existir na árvore, a da ave **nasce vermelha por ausência**, que é o
    jeito da casa ([`20:862`](20-mente-autonoma-de-mobs-e-ecossistema.md)).
11. **`adubo_nao_e_canal_novo`** — premissa do §5.3: `Channel.COUNT == 3` e nenhum dos três canais
    foi renomeado ([aether_field.gd:9-11](../../src/world/aether_field.gd#L9-L11)). Imprime
    `canais=3 nomes=work,blood,fear`. É a cláusula `fx_nao_escreve_o_mundo` da 23 na forma fauna.

**Non-regression que a folha herda e tem de conferir, sem reescrever.** (a) O teto do `SubtreeGuard`
continua **400 µs por lobo** ([wolf.gd:452-453](../../src/entities/wolf.gd#L452-L453)) com a quinta
folha dentro — a régua é a colheita que já existe (`soma`/`pico`/`trips` no runner; no pouso da 29 a
árvore estreita deu `soma=152823 pico=374`, a matilha `soma=82754 pico=234`, ambas `trips=0`) e a
família **#20** do trips intermitente está viva (uma vez por quatro janelas no pin da 29), então o
número se publica **com a janela**, regra de 2026-11-25 (2) do AGENTS. (b) O teto de malha
`MESH_FRAME_BUDGET_US = 8000` ([voxel_world.gd:55](../../src/world/voxel_world.gd#L55)) não é
tocado: nenhuma peça desta perna escreve voxel — e a checagem 3 é exatamente a que garante isso.
(c) A alocação do blackboard ([wolf.gd:923](../../src/entities/wolf.gd#L923)) continua com o mesmo
número de chamadas por segundo; o `rest` não adiciona `Dictionary` nenhum.

## 8. Fila: posição proposta, colisões lidas e o preço aceito

**A fila viva, lida no índice** ([`docs/planos/README.md:144-145`](README.md#L144-L145) e AGENTS,
registro do pouso da 29): **22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 28 → 13**.

**O que a 31 escreve, arquivo por arquivo:** `src/entities/wolf.gd` (§3, §4, §5.2), `src/main.gd`
(§5.1 — a recolha e o censo), arquivos novos em `src/entities/` (só §6), `src/ai/` (nada — o escore
mora no `wolf.gd`), o runner `tests/aether_reactions_test.gd` e `tests/tick_journal_test.gd` (§7);
**não** toca `block_defs.gd` (nenhum id — §5.1), `aether_field.gd` (nenhum canal — §5.3),
`native/`, `src/world/voxel_world.gd` nem as Fases da 23.

**Proposta (dividir em duas entregas, e a ordem é dependência, não preferência):**

- **31a — necessidades, ócio e carcaça-estado**, entre a **20** e a **28**: não precisa de espécie
  nenhuma, precisa do `SpeciesDef` só para o dia em que o necrófago chegar, e escreve nos dois
  arquivos de escritor único por onde a 20 já passou — `wolf.gd` e `main.gd`. Duas branches abertas
  em `src/entities/wolf.gd` **é** o incidente do dossiê 03, registrado como regra no AGENTS ("a
  palavra serializada aqui é regra, não descrição"), e por isso a 31a não entra antes da 20.
- **31b — coelho, cervo, necrófago e o gancho de adubo**, depois da **28** e depois do pouso da
  **30**: consome a base comum e a tabela de espécie da 20, a carcaça da 31a, o voo do degrau 3 da
  20 e o `_vigor_alvo` que a 30 é dona de escrever.

**Fila resultante proposta:** **22 (F4b→F5) → 27 → 18 → 20 → 31a → 28 → 31b → 13.** Lida ao lado da
folha 30 — o que a união das duas árvores permitiu fazer na mesma página —, o elo **30** entra entre a
27 e a 18 e a cadeia unificada fica **22 (F4b→F5) → 27 → 30 → 18 → 20 → 31a → 28 → 31b → 13**: nenhuma
dependência desta folha se move com ele, porque 31a pede posição **em torno da 20 e da 28**, não em
torno da 18, e 31b já declarava a 30 como predecessora.

**Preço aceito, escrito antes de qualquer linha:** cada elo atrás de 31a **re-rome o gate** na
árvore resultante (item 5 de "Branches") — a 28 e a 13 em particular, porque a 28 escreve
`src/entities/`, `main.gd`, `block_defs.gd` e `audio_director.gd` (linha 130 do índice). O censo de
`EXPECTED_CHECKS` **367** se re-derive na árvore do pouso, com a linha literal arquivada, e nada
desta folha o pre-asser. **Isto é proposta: a ordem é do dono** (mandato 4), e a reordenação se
registra em AGENTS/status por ele, não por esta página.

## 9. Furos e débitos que esta leitura abre, com dono

A varredura de índice é global e é **foto**, não estado (regra 1 do registro de 2026-11-26 do
AGENTS): `git grep -h -oE "furo #[0-9]+" $(git for-each-ref --format='%(refname)' refs/heads
refs/remotes) -- '*.md'` — quando esta folha foi escrita o maior número em prosa de furo nas refs era
**#195** (os hits `#502`/`#582`/`#583` são índices de corrida do bake-off, não furos; filtrar pelo
verbo, como manda a casa), e **#196–#201** foram conferidos como livres **nelas**. Eram livres nelas.
Não eram livres.

**Colisão, com as duas fotos na mesa.** A pauta irmã — `docs/planos/30-vegetacao-viva-estado-e-multi-`
`sh.md`, escrita no mesmo lote em `.qoder/worktrees/pauta-30`, **sem commit** e por isso fora de
qualquer ref — tinha escrito os seus cinco furos como **#196–#200** às ~20:45 locais. Esta folha
comitou **#196–#201** às **20:50:04** (`f0f7263`). Às ~20:53 a irmã re-correu o scan, viu este commit,
**cedeu** e subiu para **#202–#206** — deixando **#201 de folga**. Re-corrido na árvore onde esta folha
foi escrita, o scan por ref ia exatamente a **#201**, que é o commit **desta** folha: a varredura só enxerga quem
comitou, e foi por isso que as duas abriram o mesmo intervalo sem que nenhuma das duas acusasse.
É o **#213**, com dono na régua.

Consequência de conduta que sai daqui, e vale para as próximas pautas: **a varredura que declara furo
livre corre por ref *e* por sistema de arquivos** — `grep -rl "#[0-9]" --include=*.md
C:/Aetherfall/.qoder/worktrees C:/Aetherfall/docs` — e a diferença entre as duas leituras é o tamanho do
risco. Medido na árvore dela contra **#202–#206**: `refs-com-hit=0` para os cinco, `arquivos-com-hit=2`
para todos (a irmã que os escreveu e esta folha que os cita). Ref não é o território; o território são
as árvores de trabalho, e `git worktree list` desta repo dá **36** delas. **Re-medido na árvore da união**
(`842c607` + `33b1ad6`, que é onde esta frase mora hoje): os cinco sobem para `refs-com-hit ≥ 1` e para
`arquivos-com-hit=3` — o índice entrou como terceiro portador — e o scan por ref desta árvore vai a
**#215**, não a **#201**: a varredura passou a enxergar as duas folhas porque alguém as comitou juntas.

**Quem cede o número é esta folha, de novo, e o critério é o mesmo nas duas vezes.** A irmã escreveu
**#202–#206 antes** desta renumeração e dois deles — a recusa agregada sem espécie e o predicado de copa
divergente — saíram de uma **corrida** cujo log está arquivado na branch dela
(`docs/evidence/vegetacao-habitat-30/readback.md`, em `.qoder/worktrees/pauta-30`): número com testemunha
não se desloca por conveniência de quem chegou depois. O deslocamento tem um teto, e ele é estrutural:
**quem pousar primeiro na `main` fixa o intervalo, e o outro re-derive no pouso** (item 5 de
"Branches"); até lá, a ordem das duas folhas é a que está escrita aqui, não a que cada uma prefere. Os
cinco furos desta leitura, renumerados sobre **#206**, o folga e o furo aberto pela própria colisão:

- **#207** — duas cadências do lobo são literais anônimos no caminho quente
  ([wolf.gd:963](../../src/entities/wolf.gd#L963), [`:664`](../../src/entities/wolf.gd#L664)), mais o
  raio de chegada `2.0` ([`:662`](../../src/entities/wolf.gd#L662)) e os sorteios do desemperto
  ([`:1252-1253`](../../src/entities/wolf.gd#L1252-L1253)). Dono: 31a.
- **#208** — a taxa de desvio do lobo nunca foi medida; sem ela, `NavigationAgent3D` não tem
  argumento nem a favor nem contra. Dono: 31a (a colheita é a primeira tarefa da perna).
- **#209** — a carcaça não tem dono de estado depois dos 6 s de
  [wolf.gd:40](../../src/entities/wolf.gd#L40): [`_reap_corpses()`](../../src/main.gd#L1046) colhe e a
  vaga vai para a fila ([`:1058`](../../src/main.gd#L1058)); nada no mundo come nada do mundo.
  Dono: 31a.
- **#210** — [belief_verifier.gd:37](../../src/ai/belief_verifier.gd#L37) fixa a palavra `lobo` na
  regex de citação; espécie nova tem suas citações lidas como forjadas. Dono: 20 (é a dona da base
  e do `mind.kind`), **oferecido** à 31b se a 20 pousar sem ele.
- **#211** — o gate de uivo é uma lista enumerada de intents
  ([audio_director.gd:609-610](../../src/audio/audio_director.gd#L609-L610)), e o `acted` do lobo
  ([wolf.gd:16](../../src/entities/wolf.gd#L16)) não tem **nenhum** consumidor em `src/` — só o do
  jogador é conectado ([main.gd:214](../../src/main.gd#L214)). Intent novo silencia criatura sem
  erro nem checagem. Dono: 31a, pago por decisão escrita, não por código alheio.
- **#212** fica de folga, no costume da casa (`#78` ficou, `#201` ficou na irmã).
- **#213** — a régua que a casa mandou correr para "índice é namespace" varre **refs**, e uma folha
  `??` de outro worktree não está em ref nenhum: duas pautas abertas na mesma hora, no mesmo assunto,
  reclamaram **#196–#200** uma para a outra sem que nenhuma das duas varreduras acusasse, e a correção
  dessa colisão **colidiu de novo** (esta folha cedeu para **#207–#213** porque a irmã já tinha cedido
  para **#202–#206**). Medido: `git for-each-ref refs/heads refs/remotes | wc -l` = **131** refs vivas
  hoje contra as **129** da varredura que esta folha correu ao escrever, e mesmo com 131 o scan por ref
  devolve **zero** para **#202–#206** enquanto o scan por arquivo devolve **2** para cada um. Dono: a
  arrumação da régua, na mesma família do **#202** (30), **#190**, **#191** e **#195**; esta folha
  **não** toca `tools/`. Reabre a discussão geral se uma terceira perna reclamar um número já escrito
  em folha não rastreada.


**Débitos que esta leitura não paga e nomeia:** as duas recusas da 20 (uivo-como-sinal, `DropItem`)
continuam de pé até a 20 pousar; o **#76** e o **#83** são pré-requisitos da 31b e são da 20; o
**#79** (fauna × clima) é da 20 e a 28 declara não pagar — a 31 também não; o **#80** (copa como
chão no spawn) morde o cervo e o necrófago; e o dossiê 03 continua dono dos canais
morte/som/fogo.

## 10. O que esta página não fecha

- **Não fecha a obrigação de merge com a 20.** A página da 20 **está na `main`** — 1 109 linhas em
  [`20-mente-autonoma-de-mobs-e-ecossistema.md`](20-mente-autonoma-de-mobs-e-ecossistema.md),
  re-derivada em `4d1d731` e tocada de novo no fecho da 29 (`ce29250`) — e o que não está na `main` é
  o **código** da perna, não o dossiê. Esta folha não a edita porque o mandato dela é um arquivo só
  (mandato 4 de [`AGENTS.md`](../../AGENTS.md)): a branch `docs/pauta-mente-eco-20` existe, mas é
  `2a4b296` de 2026-11-23 com 596 linhas da folha, **merge-base** da `main` de hoje — 253 commits
  atrás dela e **zero** à frente, e `git log main..docs/pauta-mente-eco-20 -- docs/planos/20-*.md`
  devolve vazio. A obrigação nomeada é outra: quando a 20 **pousar em código**, a 31 re-derive os três
  ponteiros desta folha que caem no texto dela
  ([`:419-421`](20-mente-autonoma-de-mobs-e-ecossistema.md), [`:561-563`](20-mente-autonoma-de-mobs-e-ecossistema.md),
  [`:630-633`](20-mente-autonoma-de-mobs-e-ecossistema.md)) contra a árvore nova — régua de âncoras
  rodando na árvore resultante, nunca de memória.
- **A folha 30 existia fora desta árvore, e a união a pôs dentro.** Na árvore em que esta bullet foi
  escrita, `docs/planos/` tinha **29** `.md` e nenhum `30-*.md` (`ls docs/planos/*.md | wc -l` = 29):
  a página irmã morava em `.qoder/worktrees/pauta-30` e o número 30 estava, ali, **reservado no ar** —
  é o **#203** da própria irmã, com a varredura que o mede. O §5.3 depende dela e por isso 31b vem
  depois. Na árvore da união o mesmo comando devolve **30** arquivos com `30-vegetacao-viva-estado-e-multimesh.md`
  dentro, e o registro das duas linhas no índice foi ato do merge `842c607` + da captura `33b1ad6`, não
  desta folha e não da dela: **quem une escreve o índice**.
- **Não tocava o índice — e o índice mudou com a união.** `docs/planos/README.md` **daquela** árvore
  declarava "Vinte e sete arquivos" ([`docs/planos/README.md:3`](README.md)) com a fila viva em
  [`:133-134`](README.md#L133-L134), e os dois números eram verdadeiros só ali. Nesta árvore a linha 3
  declara **vinte e nove arquivos e trinta linhas**, as duas tabelas têm as linhas 30 e 31
  ([`:96-97`](README.md#L96-L97) e [`:134-135`](README.md#L134-L135)) e a fila viva desceu para
  [`:144-145`](README.md#L144-L145). Re-derivado pelo ato da união (item 7 do ciclo), e não por esta
  leitura solitária: a folha continua sem pre-asser censo nenhum de corrida.
- **As três réguas rodaram, e o censo é deste worktree.** [`check_doc_anchors.py`](../../tools/check_doc_anchors.py)
  nesta folha: **308 ponteiros, 279 links relativos, 0 casos objetivos**. No corpus inteiro (29
  arquivos): 3 844 ponteiros, 161 rótulos, 3 474 links e **um** caso — o
  [`29:609`](29-lamina-de-agua-continua.md) que aponta `../../.tools/_s29_view.gd`: a sonda existe na
  mesa do dono, mas `git ls-files .tools` devolve **zero** arquivos rastreados, então em árvore limpa
  o link não resolve. É da 29, não desta folha, e aqui só nomeado. `verify_plan_cites.py` desta folha:
  **259 citações com linha conferidas, 0 números fora do arquivo, um arquivo que não existe** —
  `src/world/vegetation.gd`, declarado `[FORA DA MAIN]` porque `git ls-files --error-unmatch` dele
  erro; no corpus a lista de ausentes é 58, porque a régua tolera o arquivo que a página declara
  comprar (a 28 faz o mesmo com `src/entities/bear.gd`). `verify_plan_ids.py`: **exit 0, mudo**.
  **Os números do corpus mudaram com a união** (a folha 30 e o índice reescrito entraram no lote): o censo
  unificado das três réguas está em §12 da [`30-vegetacao-viva-estado-e-multimesh.md`](30-vegetacao-viva-estado-e-multimesh.md)
  e no registro da união em [`AGENTS.md`](../../AGENTS.md) — esta folha não publica número que não correu.
- **E a régua nada vale na árvore suja.** As mesmas três rodadas na árvore primária — que está com o
  conserto de água de outra mão em `src/world/voxel_world.gd` e `src/entities/player.gd` — devolvem
  **37 casos objetivos**, todos de rótulo fora do corpo ou linha em branco nesses dois arquivos,
  espalhados por **onze** dossiês (12, 14, 17, 18, 19, 20, 23, 24, 27, 28, 29). Nenhum número desta
  folha vem daquela árvore: tudo aqui é contra `ce29250` limpo, no costume da casa de correr régua em
  worktree ou clone.
- **Não fecha gate de fase** (mandato 4), não autoriza escopo novo, e nenhuma linha de `src/` ou
  `tests/` foi escrita para produzi-la: `git diff --name-only main...HEAD -- src tests` desta branch
  devolve vazio.
