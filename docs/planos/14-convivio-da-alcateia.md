# 14 — Convivência da alcateia: terra seca, matilha legível e spawn fora dos olhos

Dossiê de **leitura de código**, não de corrida: nenhuma engine rodou aqui e nenhum número
publicado foi re-medido por este arquivo. Autorização do dono em 2026-11-20
([`AGENTS.md`](../../AGENTS.md), extensão (2); agente `convivio-14`, branch
`feat/alcateia-convivio-14`), nas palavras dele: rondar pelos blocos de terra com a água como
último recurso; "regras pra não parecer que tá desorganizado"; "nada de avisos na tela,
simplesmente o player tem que achar, ver"; "nunca spawnar na frente do player, sempre numa
distancia segura". Terceira da fila 09 → 10 → **14** → 11 → 12 → 13: depois da 10 porque mexe nas
mesmas folhas de movimento que a alcateia reorganizou; antes da 11 porque o predicado "longe dos
olhos do jogador" tem de existir antes de alguém precisar dele para pôr um filhote no mundo.
Citações contra a `main` em `eb6ec8d`; a árvore de trabalho já trazia a 10 em curso (§2).

## 1. Premissas nomeadas

1. **Seco é regra de escolha de alvo.** Havendo coluna seca a ≤ 8 m do alvo que a árvore elegeu, o
   alvo com que o tick termina é seco — nenhum lobo nada quando há saída em seco. Direção oposta
   obrigatória (ciclo 3): sem saída no anel, o lobo **tem** de nadar e ainda avançar.
2. **Organizado é número, não adjetivo.** Com 5 lobos e um rastro, ficam sob tetos impressos os
   ticks com **dois** lobos mirando a mesma célula de Éter e as trocas de `_move_target` por lobo por
   segundo. Vermelho por ausência: hoje cinco corpos podem parar no mesmo ponto.
3. **Presença de criatura não vira texto.** Em 900 ticks nenhuma string de presença ou destino de
   criatura chega ao toast, e o feedback da ação do próprio jogador continua chegando. **Nasce
   vermelha**: `main.gd:279` e `:511` daquela ponta — os dois letreiros — existem.
   *(Entregue: os dois saíram da tela. A fila de respawn é hoje só o comentário em
   [main.gd:380-388](../../src/main.gd#L380-L388) e a morte imprime apenas o contador em
   [`_on_wolf_died`](../../src/main.gd#L1128-L1135).)*
4. **Spawn não aparece na frente do jogador.** Criar lobo (boot [main.gd:269](../../src/main.gd#L269),
   fila [:388](../../src/main.gd#L388)) a menos de `SAFE_SPAWN_DIST` do jogador ou com LOS
   livre do olho até o ponto não o coloca ali, e a recusa é impressa — nunca revertida em silêncio ao
   centro. **Nasce vermelha por construção**: na ponta do dossiê, `_random_ground_point`
   (`main.gd:348-362` de `eb6ec8d`) não menciona o jogador em nenhuma linha.
   *(Entregue: quem sorteia é [`_spawn_home_point`](../../src/main.gd#L875-L940) sobre as
   [`SPAWN_BANDS`](../../src/main.gd#L637), e cada candidata passa antes por
   [`_spawn_point_ok`](../../src/main.gd#L849-L854) — distância e visada contra o olho do jogador;
   a recusa conta os motivos e imprime "spawn RECUSADO:" em
   [:906-908](../../src/main.gd#L906-L908), sem fallback para o centro.)*

## 2. Estado real do código (lido, não medido)

- **A água tem três peças e uma delas mente.**
  [`_leaf_wander`](../../src/entities/wolf.gd#L656-L674) sorteia até 8 pontos secos a 5–22 m
  (`continue` se `not _dry_ground`, [`:717-721`](../../src/entities/wolf.gd#L717-L721), que lê a
  superfície **atual**); [`_shore_point`](../../src/entities/wolf.gd#L729-L739) varre 5 raios
  (1,6→8 m) × 8 direções; [`sim_step`](../../src/entities/wolf.gd#L894-L905) acumula `_swim_time` em
  `dt` — já tick-based (`SHORE_AFTER` 2,0 s = 40 passos, [:149](../../src/entities/wolf.gd#L149)).
  **Achado:** o comentário `:454-455` jura que a margem manda "acima de qualquer outra intenção da
  árvore", mas a atribuição em [`:811`](../../src/entities/wolf.gd#L811) roda **antes** de
  `_sense`/`_think`/`_tree.tick` ([:919-923](../../src/entities/wolf.gd#L919-L923)) e é sobrescrita
  por qualquer folha com alvo — inclusive na 10 em curso, que só acrescentou `_read_pack()`.
- **Quatro folhas sem teste de solo:** [`_leaf_flee`](../../src/entities/wolf.gd#L484-L504),
  [`_leaf_chase`](../../src/entities/wolf.gd#L507-L520),
  [`_leaf_stalk`](../../src/entities/wolf.gd#L558-L568),
  [`_leaf_investigate`](../../src/entities/wolf.gd#L571-L609) → `_scent_pos` de
  [`_find_scent`](../../src/entities/wolf.gd#L972-L1012) com o chão de
  [`_scent_ground_y`](../../src/entities/wolf.gd#L1037-L1041). O corpo já nada: `SWIM_SPEED_FACTOR`
  [:1230](../../src/entities/wolf.gd#L1230), flutuabilidade `:760-766`, remo `:815-826`, e o
  `feet_pos.y < -6,0` → `home` [:1267-1268](../../src/entities/wolf.gd#L1267-L1268).
- **Spawn seco, desencaixado e indiferente ao jogador.** `spawn_point()` é a **coluna central**
  ([`:344-347`](../../src/main.gd#L344-L347)) — onde o próprio jogador é posto
  ([`:181`](../../src/main.gd#L181)) — e o anel 16–46 m gira em torno **dele**
  ([`:444`](../../src/main.gd#L444)), exigindo `y > SEA_LEVEL` (26,
  [voxel_config.gd:13](../../src/world/voxel_config.gd#L13)) e volume inteiro livre
  ([`_volume_clear`](../../src/main.gd#L948-L952): encaixado, o corpo congela — diz o comentário);
  após 24 tentativas cai **em silêncio** no centro ([`:502-503`](../../src/main.gd#L502-L503)), o
  pior ponto possível num 128×128 ([`:10-11`](../../src/world/voxel_config.gd#L10-L11)) com margem
  sobrando. O `load` põe o jogador onde estava ([`:1198`](../../src/main.gd#L1198)) e a matilha segue
  no centro fixo. [`line_of_sight`](../../src/world/voxel_world.gd#L1364-L1372) (DDA) só é lida pelo
  portão de 30 m da percepção ([wolf.gd:922](../../src/entities/wolf.gd#L922)) — nunca no spawn.
- **Dois tipos de aviso numa fila só**
  ([`show_message`](../../src/ui/hud.gd#L162-L165), fade `:220-222`): na abertura da perna a fila tinha
  tambem letreiro de criatura — `f2823a8:src/main.gd:258` ("uma nova matilha entrou no vale") e
  `f2823a8:src/main.gd:517` ("o lobo caiu o sangue fica no eter", disparando para **qualquer** morte,
  vista ou nao) — e foi esta pagina que os tirou; o que resta é feedback/diagnóstico: boot
  [`:240`](../../src/main.gd#L240), morte do jogador `:470` (no corpo de `respawn()`), `player.notice` →
  [`_on_notice`](../../src/main.gd#L1097-L1098) (emissores
  [player.gd:318](../../src/entities/player.gd#L318)/[:734](../../src/entities/player.gd#L734)/[:752](../../src/entities/player.gd#L752)),
  save/load `:1153`/`:1155`/`:1161`/`:1165`/`:1179`/`:1280`, craft
  [hud.gd:625](../../src/ui/hud.gd#L625)/`:627`.
- **O que substitui o texto, lido e não assumido:** passos posicionais
  ([`_wolves_stride`](../../src/audio/audio_director.gd#L574-L588)), latido ≤ 14 m em `hunt` e uivo
  com cooldown global de 18 s ([`_vocalize`](../../src/audio/audio_director.gd#L592-L612);
  `BARK_RANGE` `:41`/`HOWL_COOLDOWN` `:43`/`HOWL_RANGE` 70 m `:126`, em
  [:35-43](../../src/audio/audio_director.gd#L35-L43)),
  sfx espacializado de mordida/dano/morte (`:484-492`), BLOOD 1,1 + FEAR 0,55 do
  [`die()`](../../src/entities/wolf.gd#L1324-L1335) (lidos por qualquer nariz, vistos no F4) e o
  cadáver por 6 s ([wolf.gd:40](../../src/entities/wolf.gd#L40)) até a recolha de 1 s
  ([`_reap_corpses`](../../src/main.gd#L1046-L1066)). Roster e narrativa só com F3.
- **A 10 em curso é fronteira, não concorrente:** `pack_provider` no lobo,
  `PACK_COHESION_RADIUS` 24, `_rebuild_packs()` uma vez por passo e `pack` já no contexto do
  escorredor e do `_tree.tick`. Nenhum item do §3 reabre isso; o filtro de alvo entra **depois** do
  `_tree.tick`, que é onde a 10 escreve `_move_target`.
- **Sítios que tratam censo/spawn como fixos:**
  [smoke_test.gd:307-308](../../tests/smoke_test.gd#L307-L308), posições indexadas `:278-279` e
  `:204-208`, recolha/fila [`:3672-3701`](../../tests/smoke_test.gd#L3672-L3701), o lago do passo de
  nado [`:2913-2935`](../../tests/smoke_test.gd#L2913-L2935) com `patrulha so sorteia terra seca`
  `:1725` e `lobo preso busca a margem` `:1741`;
  [tick_journal_test.gd:77-79](../../tests/tick_journal_test.gd#L77-L79) (`== WOLF_COUNT`);
  [audio_test.gd:422-424](../../tests/audio_test.gd#L422-L424); e
  [simulation_rng_test.gd:87-102](../../tests/simulation_rng_test.gd#L87-L102), que chama
  `_spawn_wolves` **fora da árvore**, exige `valid == 5` e assinatura estável — é o primeiro a cair
  se a política de spawn consumir `_population_rng` de jeito diferente por braço ou deixar de criar
  os cinco.
- **Deriva de citação:** o contrato apontava o blackboard para `wolf.gd:622`, fim de
  `_build_scorer`; re-ancorado, hoje é **um** `Dictionary` por lobo por tick, na chamada da
  árvore ([`wolf.gd:923`](../../src/entities/wolf.gd#L923)) e no `_breakdown` do escorredor ([`utility_scorer.gd:88`](../../src/ai/utility_scorer.gd#L88)).
  `EXPECTED_CHECKS` é [`:162`](../../tests/aether_reactions_test.gd#L162) (150 na leitura deste dossiê) e os
  30 cenários vão de [`:8-29`](../../tests/aether_reactions_test.gd#L8-L29).

## 3. O que a peça exige

1. **Um filtro de validade de alvo, depois da árvore.** No fim de `sim_step`, após
   `_tree.tick(...)`: `_resolve_dry_target()` testa `_dry_ground(_move_target)`; se molhado,
   `_shore_point()` substitui; sem saída no anel o alvo molhado fica e o nado segue o caminho que já
   existe. Alternativas recusadas: nas folhas seriam cinco cópias (e a quinta já acerta); no
   escorredor é erro de camada — a histerese `min_lead`/`min_interval`
   ([:803-804](../../src/entities/wolf.gd#L803-L804)) decide **intenção**, não geometria, e "a caça
   está encharcada" não pode trocar `hunt` por `patrol`. Efeito colateral obrigatório: o filtro
   cumpre a supremacia que `:454-455` promete.
2. **Nado como último recurso, compromisso em tick.** `SHORE_AFTER` vira piso do estado ensopado,
   não porta de tudo: o filtro roda todo tick, mas o **rumo de travessia** só re-escolhe na cadência
   do nariz (`SCENT_PERIOD` 0,25 s = 5 passos) ou quando muda de folha — re-escolher a cada 50 ms é
   exatamente o "parece desorganizado" do pedido. Nada de `Time.get_ticks_*`.
3. **Ordem sem invadir a 10.** Da 10 são, e não se reabre: assentos angulares do anel de mordida,
   escalonamento por `_bite_cd`, `pack_provider`, território compartilhado, contágio. Sobram: (i)
   `_scent_pos` é o **centro da célula** ([`:1011-1012`](../../src/entities/wolf.gd#L1011-L1012)) — N
   lobos no mesmo rastro recebem o mesmo ponto; quem chega primeiro mantém, os demais param em offset
   determinístico por `identity` fora da célula (4 blocos,
   [voxel_config.gd:16](../../src/world/voxel_config.gd#L16)); (ii) **alvo estável** sob teto de
   trocas por segundo; (iii) **lares em colunas diferentes** enquanto a 10 não fundir o `home` em
   território.
4. **Higiene de spawn em uma função, dois compradores.** `_spawn_point_ok(p)` em `main.gd`:
   `p.distance_squared_to(player.position3()) >= SAFE_SPAWN_DIST²` **e** `not
   line_of_sight(player.eye_position(), p + Vector3(0, Wolf.DIMS.y * 0.5, 0))`
   ([eye_position, player.gd:212-213](../../src/entities/player.gd#L212-L213)). `SAFE_SPAWN_DIST`
   **proposto** 32 m, com o motivo impresso: acima do portão de 30 m em que o lobo já consulta LOS,
   acima dos 14 m de latido, dentro dos 46 m do anel para que um ponto conforme exista normalmente.
   Sem cone de câmera: "não visível" é estritamente mais forte que "não na frente" e custa uma DDA.
   A 11 é a segunda compradora — o filhote nasce por esta mesma função.
5. **Recusa que não mente.** O retorno silencioso ao centro é o fallback que o mandato 1 proíbe.
   Busca em **bandas** determinísticas (16–46, 46–70, até a borda), banda e motivo impressos; se
   todas falharem o lobo **não nasce agora** — volta à fila com o motivo no log, o censo passa a ser
   `wolves.size() <= WOLF_COUNT`, e os sítios do §2 viram invariante no mesmo commit, anunciados
   antes de escrever.
6. **Política de aviso como classificação.** Saem só as duas chamadas de anúncio de criatura; ficam
   notice de inventário/slot, craft, save/load, boot e respawn do jogador.
   `stats["wolves_felled"]` ([`:1107`](../../src/main.gd#L1107)) continua contando: sai o texto, não o
   fato.

## 4. Custo — as quatro perguntas

- **Frame, tick ou às vezes?** Filtro: **tick de 20 Hz**, uma pergunta por lobo vivo (100/s), dentro
  de `begin_step`/`end_step` ([main.gd:376-378](../../src/main.gd#L376-L378)) e **fora** dos 400 µs
  do `SubtreeGuard` ([`:452-453`](../../src/entities/wolf.gd#L452-L453)) — o custo novo sai no
  `sim_step` do runner, não no `last_us`. Re-escolha de travessia: 4×/s. Offset de célula: só na
  folha de investigação. Higiene de spawn: **rara** — 5 no boot, 1 por fila de 45 s
  ([main.gd:30](../../src/main.gd#L30)).
- **Barato × caro.** Barato para todo tick: `_dry_ground` (uma `surface_height` + uma leitura de
  água) e a distância ao quadrado. **Caro demais para todo tick:** `line_of_sight` (DDA de até 46
  blocos), que por isso vive só no caminho de spawn, e o anel de `_shore_point` (até 40
  `_dry_ground`), que só roda no ramo molhado. A ablação dos rastros mediu que trocar
  `surface_height` pela busca na camada move o total em −1,8 % (ruído): 1 chamada/tick não é o
  problema; 40 × 100/s seria.
- **Quantas entidades?** 5 lobos (até o censo da 11), 1 jogador, 64 chunks. Nenhuma varredura de
  mapa: o teste é sobre o alvo, um ponto.
- **Aloco no caminho quente?** Não: lê e reatribui um `Vector3` por valor, sobre o `_move_target` que
  a 10 já escreve. O débito continua sendo os dicionários `:430`/`:460` e o `PackedInt32Array` por
  canal por passada ([aether_field.gd:122](../../src/world/aether_field.gd#L122)); se este lote
  acrescentar alocação, a checagem 8 do §5 pega.

## 5. Gate em headless

```sh
godot --headless --path . --import
godot --headless --path . --check-only --script src/entities/wolf.gd
godot --headless --path . tests/smoke_test.tscn
```

Cenários novos no runner dedicado, sobre `_arm`/`_advance` já existentes
([`:344-368`](../../tests/aether_reactions_test.gd#L344-L368)):

1. **`lobo_escolhe_trilha_seca`** — alvo molhado com margem seca a < 8 m, 200 passos:
   `ticks_com_alvo_molhado_final == 0`, com a distância à margem. **Nasce vermelha.**
2. **`nadar_so_sem_saida_seca`** — o mesmo lobo no lago mais fundo da seed: nada e avança > 1,2 m.
   Segundo sentido da atribuição: o conserto tem de ser indiferente a esse estado.
3. **`resgate_de_margem_sobrevive_a_arvore`** — `hunt` com alvo visível e `_swim_time > SHORE_AFTER`:
   o alvo do último passo é seco; imprime `intent` e alvo.
4. **`dois_lobos_nao_farejam_a_mesma_celula`** — máximo de lobos com `_move_target` na mesma célula
   por tick, sob teto declarado; imprime o pior tick.
5. **`alvo_estavel_por_segundo`** — trocas de `_move_target` por lobo por segundo de lógica; imprime
   média e pior lobo.
6. **`spawn_fora_da_vista_do_jogador`** — pela transição real (matar lobo e esvaziar
   `_respawn_queue`, não escrever campo na mão): casa nova a ≥ `SAFE_SPAWN_DIST` e sem LOS do olho;
   imprime distância e LOS. **Nasce vermelha por construção.**
7. **`nenhum_aviso_de_matilha_no_hud`** — 900 ticks com boot, respawn e mortes: o toast nunca carrega
   string de criatura; imprime o conjunto visto.
8. **`feedback_do_jogador_continua_no_hud`** — par obrigatório do 7: inventário cheio, slot vazio,
   craft e save/load seguem chegando. Sem ela, o 7 é remoção silenciosa de feedback.
9. **`convivio_nao_estoura_orcamento`** — `trips == 0` **e** o rodapé de `sim_step`/`_bt_us`
   ([`:3208-3209`](../../tests/aether_reactions_test.gd#L3208-L3209)) na banda da revisão; nenhuma
   banda absoluta se publica aqui — µs não transferem de janela e a medição é serial.

`EXPECTED_CHECKS` (119), os censores irmãos (audio 73, simulation_rng 27, journal 128) e o rodapé da
suíte (237, [README.md:223](../../README.md#L223)) sobem com o lote e só viram número **publicado**
re-medidos em clone limpo do commit com `--import` frio, SHA pino no texto e `git ls-remote --heads
origin` conferido.

## 6. O que NÃO fazer

- Nenhum `PackState`, `Alcateia`, autoload ou `.tres`: a matilha é de `main.gd`; mover posse é 06.
- Nenhuma varredura de água do mapa por frame ou por tick: o teste é sobre **o alvo**.
- Nenhum `if` de geometria dentro do escorredor brigando com a histerese — ela decide intenção, o
  filtro decide ponto.
- Não remover toast que é a única resposta a uma ação do jogador (inventário, slot, craft, save/load).
- Higiene de spawn não é teleporte: mover um lobo que o jogador já viu para "cumprir" a distância é a
  mentira mais cara possível; o `y < -6,0` → `home` não é mecanismo de discrição.
- Nada de `Time.get_ticks_*` para tempo na água, cooldown de travessia ou cadência de re-escolha.
- Nenhum fallback silencioso que reporte sucesso — nem o do centro, nem um "finge que achou seco".
- Não aproximar o `home` do jogador "para a matilha aparecer": é o oposto exato do pedido.

## 7. Commits atômicos

Branch `feat/alcateia-convivio-14`, base `main`, merge `--no-ff`, suíte verde entre eles:
(a) `_resolve_dry_target()` pós-árvore com 1 e 3 — a 1 **vermelha** e o número do vermelho no commit;
(b) compromisso de travessia em tick com 2; (c) offset determinístico de célula de rastro e lares
separados com 4 e 5; (d) `SAFE_SPAWN_DIST`, predicado e bandas com recusa impressa com 6, convertendo
os sítios de censo a invariante no mesmo commit; (e) política de aviso: as duas remoções com 7 e 8;
(f) re-derivação das citações velhas (inclusive as do contrato), status e `README.md` com o número do
clone limpo.

## 8. O que este dossiê não fecha

Nenhum gate de fase (mandato 4): P0/P1 seguem abertos, `MindsInspector` não existe (08), o HOT
agregado dos cinco lobos segue sem medição (04) e a difusão segue síncrona (05). Devolve à **10**
toda coordenação de ataque (assentos, escalonamento de mordida, contágio, território) — se ela fundir
os `home` em território, a exigência 3.(iii) morre por obsolescência, não por falha. Entrega à **11**
o `_spawn_point_ok` com dois compradores e o censo como invariante. Para a **12**, o cavar é folha da
árvore montada e um túnel seco pode ser o ponto válido do filtro — nada aqui decide o custo de malhar
isso. Escada de nível e parentesco ficam na **13**.
