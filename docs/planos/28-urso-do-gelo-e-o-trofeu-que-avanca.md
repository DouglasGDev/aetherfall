# 28 — O urso do gelo: a caverna que já existe, a consequência de mexer com ele e a cabeça que conta

Dossiê de **leitura de código**, não de corrida: nenhuma engine rodou aqui e nenhum número
publicado foi re-medido por este arquivo. Entra na fila porque o dono pediu a pauta em
2026-11-26, na mesma conversa da fauna, e o registro vem **antes** de qualquer linha de `src/`
(mandato 4 de [`AGENTS.md`](../../AGENTS.md)). A frase dele que esta página responde, quase sem
parafrasear: "**na parte mais gelada, o bioma mais gelado, criar um urso, onde eles fazem a própria
caverna deles pra hibernar, mas se mexer com eles é um miniboss**", junto de "**a lógica é trabalhar
bem trabalhado como é feito com os lobos [...] os outros animais, pois eles podem ser mais
agressivos, mais fortes e assim vai, conforme a natureza deles**" e do "**todos os animais [...]
droppa um troféu da cabeça deles, que depois vou usar isso pra avançarmos no mundo**" — a última
metade já tem casa no dossiê [20](20-mente-autonoma-de-mobs-e-ecossistema.md) §3.13, e esta página é
a **quinta compradora**, não uma segunda máquina. Todas as citações `arquivo:linha` foram
re-derivadas contra a `main` de `7d44230` (o pouso da 24). Nada aqui é código: o diff desta folha em
`src/` e `tests/` é vazio, e o contrato do pouso da 24 — suíte **278 / 0**, runner de reações
**367 / 0** ([tests/aether_reactions_test.gd:162](../../tests/aether_reactions_test.gd#L162),
asserção em [`:3303`](../../tests/aether_reactions_test.gd#L3303)) — vale para a árvore resultante
**por identidade de árvore**, não por corrida nova.

**O que a leitura devolve, e é ela que corta o pedido.** Quatro achados, e nenhum é opinião.

1. **O gelo não é raro; a rocha nua é.** A grade de 32 × 32 que a suíte já pinça — amostra de 4 em 4
   blocos, `world.surface_height` + `get_block_xyz` por coluna
   ([tests/smoke_test.gd:1752-1757](../../tests/smoke_test.gd#L1752-L1757)) — tem a assinatura
   `BIOME_BASE_TOP_HIST = "1=476 3=6 4=161 5=313 7=68"`
   ([tests/smoke_test.gd:51](../../tests/smoke_test.gd#L51)): **313 de 1 024 colunas (30,6 %) têm
   neve como topo** e **6 (0,6 %) têm pedra nua**. A checagem está verde no contrato da 24, e a
   premissa dela é justamente "derivar bioma é leitura, não escrita"
   ([`:1734-1744`](../../tests/smoke_test.gd#L1734-L1744)), então o histograma descreve o mundo de
   hoje. Consequência: **há habitat sobrando para o urso e quase nenhum para uma caverna escavada em
   rocha** — o pedido "eles fazem a própria caverna" não pode virar "ele come pedra".
2. **A casa já vetou escavar pedra, com o motivo escrito dentro da própria lista.**
   `DIG_MATERIALS` é neve/areia/terra/grama ([wolf.gd:110-115](../../src/entities/wolf.gd#L110-L115))
   e o comentário acima explica por que a porta é **material** e não dureza: a dureza no produto é
   tempo (`player.gd:663-664` soma `_mining_accum += delta` contra a dureza sem teto de bloco), então
   "se a régua fosse a métrica, o `STONE 0,95` do jogador cairia também e **o lobo abriria túnel em
   penhasco**" ([wolf.gd:102-109](../../src/entities/wolf.gd#L102-L109)). É exatamente o penhasco onde
   o `surface_block` devolve STONE ([world_gen.gd:1018-1019](../../src/world/world_gen.gd#L1018-L1019)).
3. **A câmara já existe, e o diâmetro dela foi medido pelo próprio gerador.** O comentário de
   `TUNNEL_THRESHOLD` ([world_gen.gd:32-37](../../src/world/world_gen.gd#L32-L37)) publica a varredura
   do mundo inteiro: com espessura 0,110 o túnel duplo dá **6,0 % de ar** e **11,0 % das colunas com
   corredor ≥ 4** — "que é o diâmetro de uma caverna onde se anda" — com 1,8 % de câmaras grandes e
   **0 % de pilar flutuante**. O piso dela fica ≥ 12 blocos abaixo do topo (`CAVE_MIN_DEPTH`
   [`:47`](../../src/world/world_gen.gd#L47), aplicado em [`:1055-1057`](../../src/world/world_gen.gd#L1055-L1057),
   com crosta mínima `CARVE_CRUST = 5` [`:42`](../../src/world/world_gen.gd#L42)) e **nenhuma caverna
   existe no platô central** — `_near_spawn` exonera a caixa de ±10 em volta do centro
   ([`:1041`](../../src/world/world_gen.gd#L1041), [`:1049-1052`](../../src/world/world_gen.gd#L1049-L1052)),
   que é onde o jogador nasce.
4. **O sorteio de lar não pergunta bioma nenhum, e o anel é em torno do jogador.**
   `_spawn_home_point` ([main.gd:875-940](../../src/main.gd#L875-L940)) tem sete motivos de recusa
   (`perto`, `visivel`, `coluna`, `molhado`, `encaixado`, `vazia`, `perto_de_toca` — o dicionário em
   [`:885-886`](../../src/main.gd#L885-L886)) e **nenhum deles é habitat**; as três bandas são
   `SPAWN_BANDS = [[16,46],[46,70]]` mais a borda
   ([`:637`](../../src/main.gd#L637), montadas em [`:881-884`](../../src/main.gd#L881-L884)) em torno
   de `player.position3()`. E o jogador nasce achataido a h ≈ 27–33
   (`_spawn_flatten` [world_gen.gd:344-352](../../src/world/world_gen.gd#L344-L352), `h` médio 30 em
   [`:338`](../../src/world/world_gen.gd#L338)) — abaixo dos 52 que o ramo de altitude exige
   ([`:981-982`](../../src/world/world_gen.gd#L981-L982)). **Um urso posto pelo caminho do lobo nasce
   onde o gelo não está.**

O corte, em uma frase: **o urso adota a caverna que o gerador já escavou e limpa a boca com a
pergunta que a 12 já respondeu; ele é miniboss por restrição (doc
[05](../design/05-progression-and-bosses.md)), não por vida; e a cabeça dele é o mecanismo da 20 com
uma linha a mais, não um segundo mecanismo.** As três coisas novas desta perna são exatamente as que
a árvore não tem: um predicado de **habitat** no pouso, uma leitura de **acesso** à caverna, e um
**estado de repouso** lido do relógio de tick.

## 1. Premissas nomeadas

**A. O gelo deste mundo é frio, não alto — e isso é falsificável antes de escrever o urso.**
30,6 % das colunas amostradas têm neve no topo (achado 1), mas o ramo de altitude de `biome_of`
exige `n1·10 + mask·23 ≥ 25` ([world_gen.gd:338](../../src/world/world_gen.gd#L338),
[`:981-982`](../../src/world/world_gen.gd#L981-L982)), e como `n1·10` satura em 10, isso impõe
`mask ≥ 0,652`, ou seja a cauda do ruído de montanha (`m ≳ 0,77` na curva `t²(3−2t)` de
[` :329-330`](../../src/world/world_gen.gd#L329-L330)) **e** `cuba ≈ 0`. A conta não bate com 306 colunas:
a maior parte do FROZEN vem do ramo `_temp < −0,35`
([`:983-984`](../../src/world/world_gen.gd#L983-L984)), que é ruído e não relevo. Falsificável e com
instrumento: a colheita do §5 (checagem 1) imprime `gelado_por_altura` contra `gelado_por_ruido`.
Consequência de design se a conta se confirmar: **o urso mora em planície fria, não no pico** — e a
câmara rochosa do pico (6 colunas em 1 024) é um lugar de encontro, não de toca.

**B. O hibernáculo é uma caverna existente com a boca desimpedida, não um volume escavado.**
Falsificável em headless: para o lar aceito, `edits_do_urso ≤ BOCA_CAP` **e** cada célula da câmara
estava em `AIR` **antes** de qualquer pata (`_carved` devolvia true para ela — a pergunta é
reproduzível porque `_carved` é função pura do ruído,
[world_gen.gd:1055-1066](../../src/world/world_gen.gd#L1055-L1066)). O par anti-farsa: uma coluna FROZEN
**sem** caverna acessível não ganha câmara nenhuma — o urso não nasce ali e a recusa sai contada
(premissa D). Se um dia alguém acrescentar STONE à lista de cavar, esta checagem é a que grita.

**C. Dormir é função do relógio de simulação, não do relógio de parede.** A casa já decidiu isso para
a idade: `Phase` entra por limiar de **tick** porque `sim_step` é chamado uma vez por passo de 20 Hz,
e "usar `Time.get_ticks_*` aqui daria outro bicho conforme o ritmo do processador"
([wolf.gd:72-80](../../src/entities/wolf.gd#L72-L80), com 1 200 passos = 60 s e 4 800 = 240 s
publicados). O torpor do urso usa o **mesmo** relógio (`clock.tick` em
[main.gd:440](../../src/main.gd#L440), `HZ = 20` / `STEP` em
[sim_clock.gd:5-7](../../src/core/sim_clock.gd#L5-L7)) e o mesmo `age_ticks` que já é salvo
([wolf.gd:1388](../../src/entities/wolf.gd#L1388), lido com default explícito em
[` :1407`](../../src/entities/wolf.gd#L1407)). Falsificável: a mesma semente e o mesmo tick devolvem o
mesmo estado de torpor; a checagem grep-a classe por `Time.get_ticks` e exige zero.

**D. "Mexer com ele" é lido do Éter que já existe, e a recusa nunca é silenciosa.**
O campo tem três canais — `WORK`, `BLOOD`, `FEAR` ([aether_field.gd:9](../../src/world/aether_field.gd#L9))
— e a leitura de um ponto do mundo já é uma chamada: `sample(pos, ch)`
([`:92-93`](../../src/world/aether_field.gd#L92-L93)) sobre `sample_cell`
([`:96`](../../src/world/aether_field.gd#L96)). E o viés do bioma **já favorece esta premissa**: a
linha `frozen` de `IMPRINT_BIAS` é `[0.85, 1.00, 1.30]` ([world_gen.gd:227-232](../../src/world/world_gen.gd#L227-L232)),
ou seja "neve segura mais medo" — um susto no gelo dura mais que na planície. Falsificável: um golpe
sem imprint **não** acorda; um imprint de FEAR acima da soleira na célula do lar **acorda**, com os
dois números impressos. Nenhum canal novo, nenhum `Channel.COUNT` tocado
([AGENTS.md](../../AGENTS.md), mandato de versão).

**E. Miniboss por restrição, não por vida.** O doc 05 é `[DECIDED]` nisso: "um chefe pode ser
resolvido *sem* vitória em combate e *sem* repetição de tentativa"
([docs/design/05:71-73](../design/05-progression-and-bosses.md#L71-L73)) e "**Anti-HP-sponge**: a
dificuldade vem de *restrições que ele impõe* (rotas de fuga, invocação, terreno, refém de ecologia,
desinformação), não de um multiplicador de vida" ([`:75-78`](../design/05-progression-and-bosses.md#L75-L78));
a escalação coop fecha a porta do atalho bobo: "Nada de multiplicar HP por 4"
([`:104`](../design/05-progression-and-bosses.md#L104)). Falsificável: a vida do urso fica na banda
escolhida no §3.6, `acertos_ate_morrer` é impresso, e a checagem `urso_volve_e_dorme` exige que o
encontro termine **sem** morte do urso quando o jogador se desengaja — que é a forma jogável de
"ele fugir é um resultado válido" ([`:64`](../design/05-progression-and-bosses.md#L64)).

## 2. Estado real do código (lido, não medido)

| A pergunta | O que `7d44230` responde |
|---|---|
| Onde é o bioma gelado? | `enum Biome { FROZEN = 0, ARID, TEMPERATE, WETLAND }` ([world_gen.gd:214](../../src/world/world_gen.gd#L214)), `biome_of(x,z,h)` ([`:978-987`](../../src/world/world_gen.gd#L978-L987)) e **`biome_at(x,z)`** ([`:994-995`](../../src/world/world_gen.gd#L994-L995)) — a versão que lê a altura **gerada** e não paga a varredura de até 64 voxels do topo atual (o comentário [`:990-993`](../../src/world/world_gen.gd#L990-L993) diz as duas coisas) |
| O que tem no gelo? | `surface_block` devolve `SNOW` abaixo de 57 e `STONE` acima ([`:1018-1019`](../../src/world/world_gen.gd#L1018-L1019)); `sub` é DIRT ([`:1032`](../../src/world/world_gen.gd#L1032)), pedra nua de `h−4` para baixo ([`:1040`](../../src/world/world_gen.gd#L1040)); durezas SNOW 0,25 × STONE 0,95 ([block_defs.gd:133](../../src/world/block_defs.gd#L133), [`:139`](../../src/world/block_defs.gd#L139)) |
| Caverna existe? | Sim, e é **dupla folha de ruído**: `_carved` ([world_gen.gd:1055-1066](../../src/world/world_gen.gd#L1055-L1066)) com `TUNNEL_THRESHOLD = 0,110` ([`:37`](../../src/world/world_gen.gd#L37)) e `CAVE_THRESHOLD = 0,80` ([`:31`](../../src/world/world_gen.gd#L31)), isenta no platô ([`:1041`](../../src/world/world_gen.gd#L1041)) |
| Quem cava hoje? | Só o lobo, com `DIG_MATERIALS` ([wolf.gd:110-115](../../src/entities/wolf.gd#L110-L115)), `DIG_STEPS_BEFORE = 8` ([`:129`](../../src/entities/wolf.gd#L129)), `DIG_WORK = 0,42` igual ao do jogador ([`:138`](../../src/entities/wolf.gd#L138)), `DIG_NONE` sentinela ([`:142`](../../src/entities/wolf.gd#L142)), o alvo pelo nariz ([`:1039-1062`](../../src/entities/wolf.gd#L1039-L1062)), `_dig_ok` com proveniência ([`:1077-1078`](../../src/entities/wolf.gd#L1077-L1078)), `_dig_cell` ([`:1102`](../../src/entities/wolf.gd#L1102)), `_dig_arm`/`_dig_reset` ([`:1130-1148`](../../src/entities/wolf.gd#L1130-L1148)) e o passo com acumulo de dureza ([`:1159-1198`](../../src/entities/wolf.gd#L1159-L1198)); o terceiro ramo do desemperto está em [`:1251-1266`](../../src/entities/wolf.gd#L1251-L1266) |
| Onde uma boca cabe? | Ainda não existe em código: `grep -n "boca\|cav\|escav" src/main.gd` devolve **zero**. A boca é a pauta da [27](27-boca-da-toca.md) §3.2 com `DEN_MOUTH_CAP := 6` e a cláusula "morre dentro de um chunk" |
| O que já pesa o urso no bolso? | `CENSUS_CAP := 12` ([main.gd:18](../../src/main.gd#L18), com o comentário dizendo que é teto de censo e **não** orçamento liberado [`:10-17`](../../src/main.gd#L10-L17)), o `SubtreeGuard` de 400 µs por lobo ([wolf.gd:452-453](../../src/entities/wolf.gd#L452-L453)), o passo de 50 ms ([sim_clock.gd:5-7](../../src/core/sim_clock.gd#L5-L7)) e o teto de malha de **8 000 µs** em duas guardas ([voxel_world.gd:55](../../src/world/voxel_world.gd#L55), [`:797`](../../src/world/voxel_world.gd#L797), [`:812`](../../src/world/voxel_world.gd#L812)), com chunk único custando **45,04 – 152,74 ms** (pouso da 24) |
| O que já salva um bicho? | `state_dict()` grava `identity`, `home`, `feet`, `hp`, `alive`, `hunger`, `kills`, `phase`, `age_ticks`, `mate_cd`, `den`, `mind` ([wolf.gd:1376-1389](../../src/entities/wolf.gd#L1376-L1389)); o `load_state` **re-deriva** `home_biome` de `biome_at(home)` ([`:1392-1398`](../../src/entities/wolf.gd#L1392-L1398)) — cor pelo lar, derivada, nunca gravada |
| O que a espécie já tem de porta? | `Mind.kind` é **string de construtor** ([mind.gd:29](../../src/ai/mind.gd#L29), [`:61-62`](../../src/ai/mind.gd#L61-L62)), `personality` é base + banda sorteada ([`:31-35`](../../src/ai/mind.gd#L31-L35), [`:67-69`](../../src/ai/mind.gd#L67-L69): agressão 0,35–0,85, cautela 0,2–0,75, curiosidade 0,25–0,9) e `kind` **já vai para o disco** ([`:303`](../../src/ai/mind.gd#L303), lido em [`:314`](../../src/ai/mind.gd#L314)) |
| O que o urso **não** tem | Nenhum `.gd`, nenhum id, nenhum `kind`. `grep -rni "urso\|bear" docs README.md` devolve só esta página. A mordida do bicho entra no jogador por `_on_wolf_bit(w: Wolf, amount)` ([main.gd:1122-1125](../../src/main.gd#L1122-L1125)), sinal declarado com tipo de classe ([wolf.gd:13-15](../../src/entities/wolf.gd#L13-L15)); a reposição é uma fila **de lobos** ([`:110`](../../src/main.gd#L110), armada em [`:1058`](../../src/main.gd#L1058), drenada chamando `_spawn_wolves` em [`:431`](../../src/main.gd#L431)); a chave do disco é `"wolves"` ([`:1182`](../../src/main.gd#L1182)) e o loader instancia `_make_wolf` ([`:1301`](../../src/main.gd#L1301)) |
| O que o jogador já ouve no gelo | O leito de ambiência troca sozinho: `AMBIENCE_SNOW_BLOCKS := 6` ([audio_director.gd:41](../../src/audio/audio_director.gd#L41)), a contagem de neve na janela do chão em [`:558-566`](../../src/audio/audio_director.gd#L558-L566) e a escolha da cama em [`:546-552`](../../src/audio/audio_director.gd#L546-L552) → `amb_wind` (`AMBIENCE["snow"]`, [`:97-101`](../../src/audio/audio_director.gd#L97-L101)). **O aviso de "este é o lugar do urso" já existe e não é HUD**, que é a regra da 14 |

## 3. O que a peça exige

### 3.1 Degrau 5: uma linha na tabela de espécie, não uma classe nova

A tabela é a `SpeciesDef` do §3.5 da 20 — dados construídos uma vez, no estilo de
[block_defs.gd:132-146](../../src/world/block_defs.gd#L132-L146) e
[recipes.gd:31-43](../../src/items/recipes.gd#L31-L43), sem `.tres` novo (o único `.tres` do
repositório continua sendo `default_bus_layout.tres`). A linha do urso declara **base e banda**, que é
a forma que a 20 escolheu porque `Mind` já deriva por experiência (`_drift`,
[mind.gd:87-95](../../src/ai/mind.gd#L87-L95)):

| Campo | Urso | De onde sai (e o que **não** muda) |
|---|---|---|
| `habitat` | `Biome.FROZEN` ([world_gen.gd:214](../../src/world/world_gen.gd#L214)) | lido por `biome_at` ([`:994`](../../src/world/world_gen.gd#L994)), a porta barata; **não** `surface_height` (§8 **#80** explica por quê) |
| `dims` | caixa maior que a do lobo, com o corpo inteiro dentro da coluna | `DIMS` do lobo é `Vector3(0.75, 0.95, 1.35)` ([wolf.gd:96](../../src/entities/wolf.gd#L96)) e `_volume_clear` **já recebe `dims` por parâmetro** ([main.gd:948-950](../../src/main.gd#L948-L950)); o que está chumbado é o **chamador** ([`:911`](../../src/main.gd#L911)) e o peito do `line_of_sight` ([`:853`](../../src/main.gd#L853)) → §8 **#81** |
| `hp`, `dano` | banda do §3.6, **não** constante nova espalhada | o multiplicador de espécie é o mesmo de `PHASE_SCALE`: `max_hp()` = `MAX_HP · PHASE_SCALE[phase]` ([wolf.gd:334](../../src/entities/wolf.gd#L334)) e `bite_damage()` idem ([`:343`](../../src/entities/wolf.gd#L343)); `set_phase` re-escala o corpo **e** a vida ([`:397`](../../src/entities/wolf.gd#L397), [`:400`](../../src/entities/wolf.gd#L400)) |
| `agressao`, `cautela` | banda deslocada para cima/baixo contra a do lobo | exatamente as bandas de `Mind._init` ([mind.gd:67-69](../../src/ai/mind.gd#L67-L69)); "mais agressivos, mais fortes, conforme a natureza deles" **é** mudar a banda, não escrever um `if urso` na folha |
| `curva de medo` | `ResponseCurve` + `Option.add(id, getter, lo, hi, type, a, b)` ([utility_scorer.gd:24](../../src/ai/utility_scorer.gd#L24), oito tipos em [response_curve.gd:5](../../src/ai/response_curve.gd#L5)) | é o que a 20 §3.11 decidiu: **espécie entra como parâmetro de curva**, não como `lerp` novo dentro de folha |
| `aprendizado` | o mesmo UCB1, ligado pela mesma linha | `bandit_abrir` ([mind.gd:199](../../src/ai/mind.gd#L199)), `bandit_vitoria` ([`:216`](../../src/ai/mind.gd#L216)), `bandit_bonus` ([`:237`](../../src/ai/mind.gd#L237)); o lobo fecha a conta na morte alheia ([wolf.gd:1345](../../src/entities/wolf.gd#L1345)) |
| `nada`/`voa` | `nada`: o nado já tem números ([wolf.gd:145-149](../../src/entities/wolf.gd#L145-L149), corpo em [`:1224-1229`](../../src/entities/wolf.gd#L1224-L1229)); `voa`: não é deste bicho | reuso direto da escada da 20 §3.12 degrau 2 |
| `cabeca` | `HEAD_BEAR`, id **≥ 27** | depois dos quatro da 20 (`HEAD_WOLF`, `HEAD_CHICKEN`, `HEAD_DUCK`, `HEAD_BIRD`), nunca na reserva 9–18 ([block_defs.gd:5-8](../../src/world/block_defs.gd#L5-L8), [`:39`](../../src/world/block_defs.gd#L39)) |

**Urso filhote não entra.** O enum `Phase { CUB, JUVENILE, ADULT }` ([wolf.gd:78](../../src/entities/wolf.gd#L78))
com `PHASE_SCALE = [0.45, 0.72, 1.0]` ([`:89`](../../src/entities/wolf.gd#L89)) existe porque a perna 11
precisa de nascimento por causa interna; um único urso adulto com censo 1 criaria **fase sem comprador**
— que é a regra da casa (generalizar no segundo chamador, não no primeiro). O número que reabre: se a
28 alguma vez pedir dois ursos vivos ao mesmo tempo **e** o dono pedir ninhada, a linha da tabela ganha
fase e o `_breedable` ([main.gd:551-554](../../src/main.gd#L551-L554)) ganha uma irmã.

### 3.2 Onde ele nasce: o oitavo portão é `habitat`, e o predicado barato já existe

O sorteio do lobo continua **intocado** — a 27 é a dona das bandas e do reajuste, e esta página não
reabre um portão de outra perna (mandato 6). O urso entra por um caminho próprio, `_place_bear()`,
com três decisões nomeadas:

- **Filtro primeiro, caro depois.** A pergunta de bioma custa **duas amostras de ruído** quando é
  feita em `biome_at` ([world_gen.gd:990-995](../../src/world/world_gen.gd#L990-L995)); a pergunta de
  "tem chão?" custa até `CHUNK_SIZE_Y = 64` leituras em `VoxelWorld.surface_height`
  ([voxel_world.gd:1373-1379](../../src/world/voxel_world.gd#L1373-L1379)) e a de visada custa uma DDA
  ([`:1364-1370`](../../src/world/voxel_world.gd#L1364-L1370)). Ordem obrigatória: bioma → altura →
  volume → os portões de segurança da 14. Errar a ordem é pagar 64 leituras por tentativa em vez de 2.
- **Repisa, não funde.** O urso **não** entra em `_dens` ([main.gd:149](../../src/main.gd#L149)):
  a lista é o censo das tocas da matilha, com teto `DEN_COUNT := 3` ([`:653`](../../src/main.gd#L653),
  aplicado em [`:794`](../../src/main.gd#L794)) e separação `DEN_MIN_DIST := 48,0`
  ([`:661`](../../src/main.gd#L661), conferida em [`:724-736`](../../src/main.gd#L724-L736)) — que a 27
  usa para a boca. Um hibernáculo na lista de tocas consumiria a fundação do lobo e pediria uma boca de
  neve para um bicho que não ronda por lá. O urso tem **`home`** e `den = -1`, que é "impresso, não
  disfarçado" ([wolf.gd:178-186](../../src/entities/wolf.gd#L178-L186)).
- **Segurança da 14 intocada.** `_spawn_point_ok` ([main.gd:849-854](../../src/main.gd#L849-L854))
  continua exigindo ≥ `SAFE_SPAWN_DIST` (32 m) **e** visada bloqueada; a 28 só passa a pedir isso com o
  `dims` do bicho na mão (**#81**), sem mudar o número nem o predicado.
- **Recusa contada e urso ausente é um estado válido.** Se a colheita do §3.3 não achar caverna
  acessível no gelo, **não há urso nesta semente**: a checagem `nenhum_urso_sem_caverna` exige
  `ursos == 0` com o motivo impresso, e proíbe o fallback "põe o urso na neve mesmo assim". É o
  mandato 1 na forma do precedente do parto ([`:577-587`](../../src/main.gd#L577-L587): os dois
  caminhos de recusa custam cooldown **de propósito**, porque recusa silenciosa vira ficção).

`BEAR_CAP := 1` com o censo separado, que é a decisão da 20 §3.9 para as aves aplicada a outro bicho:
os 12 do `CENSUS_CAP` são a conta de **mentes do passo de simulação**, e um urso dentro dela tiraria
lobo do mapa por causa de outro bicho. O agregado continua sem medição (§8, débito).

### 3.3 O hibernáculo: adotar a caverna gerada, limpar a boca com a pergunta da 12

- **A candidata é uma consulta, não uma varredura.** `_carved(x, y, z, h)` é função pura dos mesmos
  três ruídos ([world_gen.gd:1055-1066](../../src/world/world_gen.gd#L1055-L1066)) — nenhuma leitura de
  grid, nenhuma alocação. A porta nova no gerador é uma **leitura nomeada** que devolve as colunas
  FROZEN com vazio reincidente na banda `h−12 … h−CARVE_CRUST` e uma face lateral livre na superfície.
  Custo da passada única de boot: a grade de 4 em 4 do §5 do dossiê 09 tem 1 024 colunas
  ([tests/smoke_test.gd:1752-1753](../../tests/smoke_test.gd#L1752-L1753)); a passada usa o **mesmo
  stride** e no máximo 8 profundidades por coluna ≈ 8 200 chamadas de ruído, uma vez, antes de qualquer
  tick. O número é impresso (`candidatos`, `tempo_ms`) e o teto de aceitação é o do boot publicado da
  malharia (4 225–4 977 ms com a janela congelada, [AGENTS.md](../../AGENTS.md) "O que doeu nas
  corridas históricas"): se a passada passar de 5 % disso, ela vira **braço C do §3.9** (lazyness por
  distância) em vez de mover o `GEN_VERSION`.
- **Boca, não câmara.** O desimpedimento usa a mesma pergunta da 27 com o mesmo teto
  (`DEN_MOUTH_CAP := 6` por boca, "morre dentro de um chunk" — [27 §3.2](27-boca-da-toca.md)) e os
  mesmos portões de proveniência: `_dig_ok` é `DIG_MATERIALS.has(...) and not world.edits.has(...)`
  ([wolf.gd:1077-1078](../../src/entities/wolf.gd#L1077-L1078)), ou seja o urso **não remove bloco que
  o jogador registrou** — o furo #22 pago pela 12 vale para ele sem custo. Materiais: só neve e terra,
  porque é o que a coluna FROZEN tem (`SNOW` no topo, `DIRT` de `h−4` para baixo, pedra embaixo —
  [world_gen.gd:1032-1040](../../src/world/world_gen.gd#L1032-L1040)).
- **O preço real é malha, não CPU de decisão.** Cada célula removida passa por
  `_touch_chunks_of` → `_mark` ([voxel_world.gd:1180-1212](../../src/world/voxel_world.gd#L1180-L1212)),
  **independentemente do `record`** ([`:1149-1157`](../../src/world/voxel_world.gd#L1149-L1157)), e entra
  na fila drenada sob `MESH_FRAME_BUDGET_US = 8000` ([`:55`](../../src/world/voxel_world.gd#L55),
  guardas [`:797`](../../src/world/voxel_world.gd#L797)/[`:812`](../../src/world/voxel_world.gd#L812)).
  Um chunk deste mundo custa 45,04 – 152,74 ms = **6 a 19 frames** de fila. Daí a cláusula dura: a
  passada de boca do urso escreve **≤ 1 voxel por comprometimento**, no mesmo relógio da 12
  (`DIG_STEPS_BEFORE = 8`, [wolf.gd:129](../../src/entities/wolf.gd#L129)), e o dreno é conferido por
  `pending_meshes()` ([`:1063`](../../src/world/voxel_world.gd#L1063)) com o par corrida↔janela.
- **`world.edits` é a conta multiplicada, e o dono do teto já está nomeado.** O **#75** da 27 diz que a
  boca soma até 18 chaves e o `state_hash` serializa **todas** por tick
  ([tick_journal.gd:17-20](../../src/persistence/tick_journal.gd#L17-L20)); a 28 é o segundo comprador
  e é a razão pela qual o **#75** precisa fechar **antes** de qualquer câmara. A checagem
  ` edits_do_urso_soma_pouco` imprime `edits_antes`/`edits_depois` e o `journal.worst_us` do lote
  ([main.gd:1482](../../src/main.gd#L1482)).

### 3.4 Torpor: uma célula de Éter, não um scanner

- **A pergunta do urso é "a minha casa está agitada?", não "onde está a presa?".** O lobo varre
  `7 × 7` células em `SCENT_PERIOD = 0,25 s` com `SCENT_RADIUS = 3` ([wolf.gd:27-34](../../src/entities/wolf.gd#L27-L34),
  corpo [`:960-1000`](../../src/entities/wolf.gd#L960-L1000)) porque **procura**; o urso já sabe onde
  mora. A leitura dele é **uma** célula: `sample(home, Channel.FEAR)`
  ([aether_field.gd:92-93](../../src/world/aether_field.gd#L92-L93)), no mesmo relógio de 0,25 s, com
  cadência maior (`TORPOR_CHECK_PERIOD := 1,0`) enquanto dorme — porque acordar um segundo depois do
  golpe não custa nada e custa 4× menos leituras. **Custo do faro do urso: 1 leitura por segundo,
  contra as 588 de um lobo farejando** — 147 `sample_cell` por varredura (49 × 3 canais,
  [wolf.gd:960-1000](../../src/entities/wolf.gd#L960-L1000)) a cada `SCENT_PERIOD = 0,25 s`, somadas às
  três amostras locais por tick ([`:935-937`](../../src/entities/wolf.gd#L935-L937), 60/s), que é o
  número que o registro do leitor de rastros já publicou. Braço rejeitado: **levar o leitor de rastros
  do lobo inteiro para o urso** —
  98–196 leituras por varredura, ~70 linhas duplicadas, e a 20 não pediu um segundo leitor.
- **A soleira é lida, não inventada ao lado das que já existem.** O campo imprime magnitude e o
  imprint do jogador ferido é 0,22 BLOOD ([main.gd:1110-1111](../../src/main.gd#L1110-L1111)), o da
  morte 1,3 BLOOD + 1,0 FEAR ([`:1114-1119`](../../src/main.gd#L1114-L1119)), o do `respawn` 0,4 FEAR
  ([`:466-472`](../../src/main.gd#L466-L472)); o do cavar é `DIG_WORK = 0,42`
  ([wolf.gd:138](../../src/entities/wolf.gd#L138)) **com o viés do bioma aplicado pelo chamador**
  ([main.gd:1067-1069](../../src/main.gd#L1067-L1069)). A banda de torpor é escrita como `[TARGET]` no
  §3.6 e o número que a decide é o par `acordado`/`dormindo` da checagem 5 do §5 — nunca um `1,0`
  devolvido em silêncio, que é a lição do `imprint_bias` ([world_gen.gd:149-158](../../src/world/world_gen.gd#L149-L158),
  registro `44c9d94`).
- **`intent` novo é consequência de versão assumida agora.** `intent` entra na projeção
  ([tick_journal.gd:35](../../src/persistence/tick_journal.gd#L35), a projeção inteira em
  [`:16-44`](../../src/persistence/tick_journal.gd#L16-L44)) e hoje vale `patrol`
  ([wolf.gd:174](../../src/entities/wolf.gd#L174)), `flee`/`hunt`/`investigate`
  ([`:810-866`](../../src/entities/wolf.gd#L810-L866)) e `morto` ([`:1328`](../../src/entities/wolf.gd#L1328)).
  O repouso do urso precisa de um valor próprio (`torpor`), e a 20 já escreveu a regra para o caso
  análogo das aves: **a projeção não muda; o estado muda**, e uma corrida com urso não reproduz os
  hashes publicados. `FORMAT_VERSION` ([tick_journal.gd:4](../../src/persistence/tick_journal.gd#L4)),
  `Channel.COUNT` ([aether_field.gd:9](../../src/world/aether_field.gd#L9)) e `GEN_VERSION`
  ([world_gen.gd:26](../../src/world/world_gen.gd#L26)) ficam intocados — o terceiro é o que proíbe o
  braço mais tentador de todos (§8, **#82**).

### 3.5 "Se mexer com eles": a árvore já tem memória de apanhar, e ela é o portão

O pedido dele não é "o urso agredir ao ver": é **consequência**. A casa já tem três peças para isso e a
28 as usa na ordem:

1. **`take_damage` escreve desconfiança.** O handler do lobo ([wolf.gd:1300-1311](../../src/entities/wolf.gd#L1300-L1311))
   aplica stagger (`STAGGER_TIME = 0,45`, `KNOCKBACK_SPEED = 5,0`, `KNOCKBACK_LIFT = 2,4` —
   [`:151-153`](../../src/entities/wolf.gd#L151-L153)) e o comentário das folhas diz a verdade do
   estado: **nada em `src/` escreve trust positivo — `take_damage` é o único chamador de
   `adjust_trust` e passa −0,35** ([`:67-69`](../../src/entities/wolf.gd#L67-L69)). O urso chega com o
   mesmo portão; o que muda nele é a **persistência**, porque a única soleira da casa é
   `PACK_TRUST_GATE = 0,35` ([`:70`](../../src/entities/wolf.gd#L70)).
2. **A crença nomeada existe e é salva.** `mind.remember` ([mind.gd:76-83](../../src/ai/mind.gd#L76-L83))
   → `_drift` ([`:87-95`](../../src/ai/mind.gd#L87-L95)), e a chave de perigo por ator já é usada
   ([wolf.gd:956](../../src/entities/wolf.gd#L956)); as crenças ordenadas por `key/confidence/source`
   vão para o disco e para o hash ([mind.gd:303](../../src/ai/mind.gd#L303),
   [tick_journal.gd:31-35](../../src/persistence/tick_journal.gd#L31-L35)).
3. **A tática que ferrou fecha.** `bandit_vitoria` fecha a curva de quem produziu o abate
   ([wolf.gd:1345](../../src/entities/wolf.gd#L1345)) e o bônus entra pelo escorredor
   ([utility_scorer.gd:84-87](../../src/ai/utility_scorer.gd#L84-L87)) — logo **o urso que apanhou e
   mordeu com sucesso vai repetir a tática sozinho**, sem linha de urso na árvore.

O que **não** entra: raiva cronometrada por segundo de parede, "aggro radius" novo, barra de raiva na
HUD, nem perseguição eterna entre chunks. E **novo `intent` para retaliação também não**: a retaliação
do urso é a curva de utilidade dele pesando `hunt` com a crença já escrita — o mesmo caminho do lobo
([wolf.gd:866](../../src/entities/wolf.gd#L866)).

### 3.6 O encontro: os números, a aritmética que os escolhe e o que fica de fora

Nada desta tabela é medição; é `[TARGET]` com a conta feita sobre constantes publicadas, e a checagem
que decide cada linha está no §5. O motivo de escrevê-las assim é o doc 05: se a dificuldade for vida,
a IA do bicho é decorativa ([docs/design/05:71-78](../design/05-progression-and-bosses.md#L71-L78)).

| Grandeza | Urso `[TARGET]` | Aritmética na mesa |
|---|---|---|
| `hp` | banda **72 – 96** | o lobo é 42 ([wolf.gd:19](../../src/entities/wolf.gd#L19)) e o jogador dá `ATTACK_DAMAGE = 14,0` por acerto ([player.gd:51](../../src/entities/player.gd#L51)) → 3 acertos derrubam um lobo, 6–7 derrubam o urso. Acima de 96 o mata-se mais por **paciência** do que por decisão, que é exatamente a esponja que o doc 05 veta |
| energia do caçador | 96 de vida = **7 acertos = 42 de 100** de energia | `ATTACK_ENERGY = 6,0` com barra de 100 ([player.gd:59](../../src/entities/player.gd#L59), [`:55`](../../src/entities/player.gd#L55)): o limite do duelo é **fôlego**, não vida — o número que o dono pode ler sem HUD |
| `dano da mordida` | banda **18 – 22**, cooldown ~1,4 s | o lobo é 8,5 com 1,15 s ([wolf.gd:24-25](../../src/entities/wolf.gd#L24-L25)) → 7,4 dps; o urso a 20/1,4 dá ~14,3 dps contra os 100 de vida do jogador ([player.gd:107](../../src/entities/player.gd#L107)) = **~7 s até o chão**, lidos pelo jogador como perigo real sem script |
| regeneração em luta | sem mudança | `REGEN_RATE = 1,2`/s só depois de `REGEN_DELAY = 8,0` s **sem apanhar** e com energia > 25 ([player.gd:89-91](../../src/entities/player.gd#L89-L91), condição em [`:655-656`](../../src/entities/player.gd#L655-L656)) — desengajar cura, e isso **é** a rota não-violenta do doc 05 |
| esquiva | sem mudança | o rolamento dá 0,45 s de invulnerabilidade ([player.gd:65](../../src/entities/player.gd#L65), aplicada em [`:619`](../../src/entities/player.gd#L619)) custando 14 de energia ([`:62`](../../src/entities/player.gd#L62)): **a casa já tem verbo de timing**, e um miniboss se responde por ele |
| knockback no jogador | **NÃO entra** | `Player.take_damage` ([`:328-336`](../../src/entities/player.gd#L328-L336)) não empurra ninguém — só subtrai, reseta `_since_damage`, dá `_punch` de câmera e emite `damaged`. O impulso existe no **lobo que apanha** ([wolf.gd:1310-1311](../../src/entities/wolf.gd#L1310-L1311)). Escrever o caminho inverso é a primeira mecânica nova de movimento do jogador por causa de um bicho: reabre com o dono pedindo **e** com o teste de `iframes` na mão |
| resolução sem morte | **voltar e dormir** | o `died`/`bit_player` do lobo são o molde ([wolf.gd:13-15](../../src/entities/wolf.gd#L13-L15)); o urso simplesmente **sai do alcance, entra na boca e volta ao torpor** pela regra do §3.4 — nenhum verbo novo, nenhuma flag de "luta encerrada" |

### 3.7 A cabeça do urso, o nono ponto que um id toca, e o que "avançar no mundo" quer dizer aqui

`HEAD_BEAR` é **mais uma linha no mesmo mecanismo** da 20 §3.13: id a partir de 27 (os quatro da 20
primeiro), **nunca** na reserva 9–18 ([block_defs.gd:5-8](../../src/world/block_defs.gd#L5-L8),
[` :39`](../../src/world/block_defs.gd#L39), com `COUNT = 23` em [`:37`](../../src/world/block_defs.gd#L37)
subindo por decisão de registro e não por conveniência), `stack_max` do padrão 64
([`:71`](../../src/world/block_defs.gd#L71)), **não** entra em `default_hotbar_blocks()`
([`:282-288`](../../src/world/block_defs.gd#L282-L288)), `has_gravity` falso e `is_solid` falso como a
20 decidiu no §3.7. Os pontos que um id novo toca, conferidos um a um nesta árvore:

1. `enum Block` ([block_defs.gd:10-24](../../src/world/block_defs.gd#L10-L24)) e `COUNT` ([`:37`](../../src/world/block_defs.gd#L37));
2. `init_tables()` — um `resize` por variável própria, porque `PackedByteArray` é copy-on-write e o
   laço sobre um array de arrays **morreria na cópia** ([`:89-102`](../../src/world/block_defs.gd#L89-L102));
3. `names`/`hardness`/`drop_of` ([`:122-161`](../../src/world/block_defs.gd#L122-L161), predicados em
   [`:168`](../../src/world/block_defs.gd#L168), [`:172`](../../src/world/block_defs.gd#L172),
   [`:178`](../../src/world/block_defs.gd#L178), [`:188`](../../src/world/block_defs.gd#L188),
   [`:193`](../../src/world/block_defs.gd#L193), [`:198`](../../src/world/block_defs.gd#L198));
4. **o tile no fim do atlas** — `TILE: 16`, `GRID: 8`, `ATLAS_SEED` intocado
   ([voxel_atlas.gd:5-7](../../src/world/voxel_atlas.gd#L5-L7)), `build_texture()` pintando hoje
   **14** tiles ([`:9-29`](../../src/world/voxel_atlas.gd#L9-L29)); tiles livres = 23…63, e a
   reserva 10–18 é do doc 10;
5. **as duas tabelas de áudio — e este é o ponto que a página 20 não listou.**
   `STEP_FAMILY` ([audio_director.gd:66-78](../../src/audio/audio_director.gd#L66-L78)) e
   `MATERIAL_FAMILY` ([`:82-94`](../../src/audio/audio_director.gd#L82-L94)) são conferidas por
   exaustão sobre o **enum** em [tests/audio_test.gd:126-135](../../tests/audio_test.gd#L126-L135),
   pulando só `AIR` e `WATER`: todo bloco novo que não ganhar linha nas duas **abre vermelho na
   suíte de áudio (censo 73)**. E a escolha é obrigada na outra ponta pela checagem de família
   órfã ([`:113-118`](../../tests/audio_test.gd#L113-L118)): apontar para `step_fur` sem arquivo
   também quebra. **Então a cabeça do urso entra como `soft` + `step_dirt`**, sem asset novo;
6. o writer do drop na morte, que hoje só soma contador
   (`_on_wolf_died` = `stats["wolves_felled"] += 1`, [main.gd:1128-1133](../../src/main.gd#L1128-L1133));
7. `count_of()` como ledger de avanço ([inventory.gd:114](../../src/items/inventory.gd#L114)) — o
   inventário é salvo ([main.gd:1176](../../src/main.gd#L1176)) e restaurado aditivo
   ([`:1251-1254`](../../src/main.gd#L1251-L1254)), ao contrário de `stats`, que é gravado
   ([`:1173`](../../src/main.gd#L1173)) e **nunca lido** no load;
8. o `display_name`/`swatch`/`tile_for` do HUD ([block_defs.gd:202](../../src/world/block_defs.gd#L202),
   [`:209-256`](../../src/world/block_defs.gd#L209-L256), [`:260-274`](../../src/world/block_defs.gd#L260-L274));
9. o re-rome dos gates de 17/18/24 na árvore resultante — porque um bloco novo passa a existir no
   mundo do jogador e o mesher não distingue amigo de intruso.

**"Depois vou usar isso pra avançarmos no mundo" fica escrito como contrato, não como código.** Os
cinco eixos do doc 05 (Soma, Vínculo, Gnose, **Domínio**, Ressonância
([`:11-15`](../design/05-progression-and-bosses.md#L11-L15))) **não têm uma linha em `src/`**: a
palavra "ledger" no repositório hoje pertence ao oráculo e quer dizer *roster de vivos* —
`ledger_provider` ([mind_oracle.gd:69](../../src/ai/mind_oracle.gd#L69)) e
`BeliefVerifier.aceitar_ledger` ([belief_verifier.gd:71-88](../../src/ai/belief_verifier.gd#L71-L88))
conferem **quem está vivo**, não o que você fez. Então a 28 entrega a peça consultável (uma cabeça
empilhável com `count_of()` lido, atravessando o load sem chave nova) e **proíbe** esta perna de
inventar o gate. O que ela pode fazer de graça e é honesto: a cabeça do urso entra na **linha de
diagnóstico** do censo (`diagnostics()` [main.gd:1440](../../src/main.gd#L1440)), porque observabilidade
é mandato 5 e um fato que ninguém imprime é um fato que ninguém confere.

### 3.8 Fauna e flora cirúrgicas (o "tem que ser cirúrgico com a fauna e flora")

O urso não come erva, não pisa grama para virar terra, não planta, não alaga, não seca. Especificado
pela porta, não pela intenção:

- **Nenhuma linha no crescimento da perna 18** (o id `PLANT` que ela vai pedir — hoje não existe em
  [`block_defs.gd:10-24`](../../src/world/block_defs.gd#L10-L24)) e nenhuma linha em `BlockDefs` além do
  id da cabeça;
- **`DIG_MATERIALS` não cresce**: a lista continua quatro materiais
  ([wolf.gd:110-115](../../src/entities/wolf.gd#L110-L115)) e a pedra continua vetada com o motivo
  escrito no comentário. Um urso que precisasse de STONE na lista teria de abrir decisão com o dono
  do doc 10, não um `append` na lista;
- **Nenhuma escrita em corpo d'água** e nenhuma mudança de `SEA_LEVEL`
  ([voxel_config.gd:13](../../src/world/voxel_config.gd#L13)); o nado do urso é o nado do lobo;
- **Nenhum imprint de canal novo** e nenhuma mudança de `AETHER_CELL`
  ([voxel_config.gd:16](../../src/world/voxel_config.gd#L16)) — a grade do Éter é a célula de 4×4×4 que
  a 12 usou para medir permeabilidade ([#23](20-mente-autonoma-de-mobs-e-ecossistema.md));
- **Nenhum asset de áudio novo**: os 51 arquivos de `assets/audio/` são CC0 com SHA em
  [docs/audio-provenance.md](../audio-provenance.md), e um rugido de urso sem proveniência é a mesma
  classe de erro que o veto GPL do Veloren cobre no áudio (mandato 8).

## 4. Custo — as quatro perguntas

- **Roda por frame, por tick ou às vezes?** Três ritmos diferentes e cada um no seu lugar: a passada
  de **candidatos** roda **uma vez** no boot (≈8 200 chamadas de ruído, §3.3); o **torpor** é uma
  leitura de uma célula por segundo (§3.4), portanto **fora** do laço de 20 Hz; a **árvore do urso**
  roda dentro do `sim_step`, no mesmo lugar do lobo ([main.gd:412-413](../../src/main.gd#L412-L413)),
  cronometrada pelo `begin_step`/`end_step` ([`:378-384`](../../src/main.gd#L378-L384),
  [sim_clock.gd:32-39](../../src/core/sim_clock.gd#L32-L39)) e guardada pelo `SubtreeGuard` de 400 µs
  ([wolf.gd:452-453](../../src/entities/wolf.gd#L452-L453)); a **boca** é evento, não laço. O que o
  dono precisa ouvir antes de qualquer "ótimo": **um urso acordado é 1/12 do censo de mentes e
  1/588 do farejo de um lobo** — o problema de custo dele não é CPU de decisão, é **malha** (a boca).
- **Quantas entidades são alcançadas?** Um (`BEAR_CAP := 1`), mais os 12 do censo de lobos
  ([main.gd:18](../../src/main.gd#L18)), 64 chunks, 1 jogador. A escala do pedido do dono — "mais
  animais" — é atendida pela escada da 20, não por multiplicar ursos; a 28 não abre um segundo censo.
- **Aloco no caminho quente?** A entrada nova que aloca é o blackboard do urso, e ele é o **mesmo**
  `Dictionary` literal inline do lobo ([wolf.gd:923](../../src/entities/wolf.gd#L923)) — contabilidade
  da casa: 1 × 20 = 20 dicionários/s a mais com o urso acordado, somados aos 100 dos lobos vivos, e
  **nenhum dos dois tem medição de alocação** (§8, débito; o `[MEASURED]` da 24 é `45,04 – 152,74 ms`
  de chunk e o `sim_step` do corredor estreito). A passada de candidatos aloca um `Array` pequeno uma
  vez. Nada novo por frame.
- **Como sei que ficou melhor — e o log existe em headless?** Não é "ficou melhor", é "custa o que foi
  declarado": `pending_meshes()` ([voxel_world.gd:1063](../../src/world/voxel_world.gd#L1063)),
  `edit_mesh_cost()` ([`:1243-1257`](../../src/world/voxel_world.gd#L1243-L1257)), `clock.worst_step_ms`
  via `diagnostics()` ([main.gd:1440](../../src/main.gd#L1440)) e `journal.worst_us`
  ([`:1482`](../../src/main.gd#L1482)). Quem publicar `worst_sim_ms` de urso publica **o par
  corrida↔janela** com o amostrador ligado ([tools/carga_por_janela.ps1](../../tools/carga_por_janela.ps1))
  — é o **#31** pago, com o **#56** consertado e o **#58** (relógio local × UTC) lembrado.

## 5. Gate em headless

```sh
godot --headless --path . --check-only --script src/entities/bear.gd
godot --headless --path . --script tests/aether_reactions_test.gd
godot --headless --path . tests/smoke_test.tscn
```

1. **`colheita_de_gelo`** — a passada de candidatos imprime `frozen`, `com_caverna`,
   `com_boca`, `gelado_por_altura`, `gelado_por_ruido`, `tempo_ms`. **Não é gate de acerto, é gate de
   premissa**: ela paga a **A** do §1 e decide se o urso mora em planície ou em pico. Nenhuma asserção
   de valor; o número entra no status e no log arquivado.
2. **`habitat_do_urso_e_frozen`** — para cada urso vivo, `biome_at(home) == Biome.FROZEN`
   ([world_gen.gd:994](../../src/world/world_gen.gd#L994)), impresso **depois** de um save/load, e o
   par anti-farsa: o `home_biome` re-derivado no `load_state` do lobo ([wolf.gd:1396](../../src/entities/wolf.gd#L1396))
   é a mesma classe de leitura — sem o reload a checagem não vale.
3. **`caverna_adotada_nao_cavada`** — `edits_do_urso <= BOCA_CAP` **e** cada célula da câmara estava
   `AIR` **antes**: a testemunha é `_carved` ([world_gen.gd:1055-1066](../../src/world/world_gen.gd#L1055-L1066))
   chamada na coluna do lar antes de qualquer pata. Paga a **B**.
4. **`urso_nao_cava_pedra`** — a porta do §3.8 ao contrário: um bloco `STONE` na janela da boca do urso
   **não cai** numa janela de empurrão idêntica à de `cavar_respeita_a_lista` (dossiê
   [12](12-bicho-cavando-voxel.md) §3.2); imprime `stone_antes == stone_depois`.
5. **`torpor_e_acordar_por_eter`** — o par pedido pela **D**: sem imprint (`dormindo=true`) e com
   `FEAR` acima da soleira na célula do lar (`acordado=true`), ambos com a magnitude lida impressa;
   `Channel.COUNT` continua **3** ([aether_field.gd:9](../../src/world/aether_field.gd#L9)) no mesmo
   rodapé.
6. **`torpor_e_relogio_de_tick`** — mesma semente, mesmo tick, mesmo estado; e a checagem grep-a
   definição nova por `Time.get_ticks` e exige **zero** (a regra de `Phase`,
   [wolf.gd:72-80](../../src/entities/wolf.gd#L72-L80)).
7. **`mexer_com_ele_deixa_rastro`** — após n golpes, `mind.trust(ACTOR_PLAYER)` caiu e a crença
   nomeada está no disco ([mind.gd:303](../../src/ai/mind.gd#L303)); o par anti-farsa é o **lobo**
   sofrendo o mesmo tratamento: nenhuma outra espécie herda a memória do urso, porque a memória é por
   identidade ([` :303`](../../src/ai/mind.gd#L303)).
8. **`urso_volve_e_dorme`** — a **E** jogável: o jogador desengaja (sai de `SAFE_SPAWN_DIST`/linha de
   visada) e o urso volta ao torpor sem morrer, com `intent` impresso nos dois lados. A rota
   não-violenta deixa de ser frase de design e passa a ser número
   ([docs/design/05:64](../design/05-progression-and-bosses.md#L64),
   [`:71-73`](../design/05-progression-and-bosses.md#L71-L73)).
9. **`encontro_na_banda`** — imprime `acertos_ate_morrer`, `dano_por_mordida`, `dps`,
   `energia_para_abater` e `sem_knockback_no_jogador=true` (o `take_damage` do jogador continua sem
   impulso, [player.gd:328-336](../../src/entities/player.gd#L328-L336)): a dificuldade medida é
   restrição, não esponja.
10. **`urso_entra_no_censo_de_quem_vive`** — o urso aparece no roster passado a `state_hash`
    ([main.gd:441-446](../../src/main.gd#L441-L446), [tick_journal.gd:22-26](../../src/persistence/tick_journal.gd#L22-L26))
    com `mind.kind` novo **e** `wolves.size()` inalterado: paga o `BEAR_CAP` separado do §3.2, e é a
    checagem que **confirma a decisão de versão** — o hash desta corrida **não** reproduz o publicado,
    pelo estado, não pela projeção.
11. **`nenhum_urso_sem_caverna`** — cenário FROZEN sem boca acessível: `ursos == 0`, `motivos` com a
    chave nova `fora_de_habitat` somando `buscas × SPAWN_ATTEMPTS` (a régua do furo #18, pouso da 16), e
    **zero lobos criados no lugar dele** (que é o **#82**: a fila de reposição é de lobos).
12. **`urso_nao_consome_rng_da_sessao`** — nem a passada de candidatos nem o acordar tocam
    `_population_rng` ([main.gd:104](../../src/main.gd#L104), semeada em [`:477`](../../src/main.gd#L477))
    nem o `_rng` do bicho; a sequência pinada em [tests/simulation_rng_test.gd](../../tests/simulation_rng_test.gd)
    (censo **27**) continua a mesma.
13. **`cabeca_de_urso_atravessa_o_load_e_o_audio`** — `count_of(HEAD_BEAR)` sobrevive ao save/load com
    **chave de disco inalterada** (`"wolves"`, `"inv"`, `"dens"` — [main.gd:1167-1184](../../src/main.gd#L1167-L1184))
    **e** as duas tabelas de áudio têm a linha do novo id, conferida pela exaustão de
    [tests/audio_test.gd:126-135](../../tests/audio_test.gd#L126-L135) com a checagem de família órfã
    ao lado ([`:113-118`](../../tests/audio_test.gd#L113-L118)).
14. **Censo.** `EXPECTED_CHECKS` ([tests/aether_reactions_test.gd:162](../../tests/aether_reactions_test.gd#L162),
    **367** nesta leitura; a asserção em [`:3303`](../../tests/aether_reactions_test.gd#L3303)) sobe com
    as checagens deste lote, o rodapé do `smoke_test.tscn` sobe junto (contrato da 24: **278 / 0**) e a
    régua é "nenhuma checagem a menos", não "o número que eu digitei".

## 6. O que NÃO fazer (a cláusula "não ficar exagerado" desta perna)

- **Nenhum STONE em `DIG_MATERIALS`** ([wolf.gd:110-115](../../src/entities/wolf.gd#L110-L115)) e
  nenhum "a caverna do urso é exceção". É a linha que o comentário do cavar já proíbe com nome.
- **Nenhum `GEN_VERSION` novo.** Tentação real: "basta o gerador criar a toca do urso". Mas
  `GEN_VERSION` ([world_gen.gd:26](../../src/world/world_gen.gd#L26)) entra na projeção
  ([tick_journal.gd:39-41](../../src/persistence/tick_journal.gd#L39-L41)) **e** é portão de load:
  `load_game()` recusa disco com gerador diferente com "recrie o mundo"
  ([main.gd:1198-1200](../../src/main.gd#L1198-L1200)). Mudá-lo **apaga todos os saves existentes**.
  Reabre com decisão escrita do dono, não com esta página.
- **Nenhuma nova chave de save para o hibernáculo**: o lugar é o `home` do bicho, que já é gravado
  ([wolf.gd:1378](../../src/entities/wolf.gd#L1378)); o que a 28 pode precisar é a **lista** dos ursos,
  e aí o precedente é aditivo e honesto (`"inv"` [`:1176`](../../src/main.gd#L1176)/[`:1251-1254`](../../src/main.gd#L1251-L1254),
  `"dens"` [`:1183`](../../src/main.gd#L1183)/[`:1265-1267`](../../src/main.gd#L1265-L1267)) — chave
  nova, `FORMAT_VERSION` intocado, default explícito.
- **Nenhum HP-sponge, nenhum "multiplicar vida por 4"**, nenhuma fase de chefe, nenhum script de
  arena: a definição de Chefe do doc 05 pede metas próprias, memória inter-encontro, preparação fora
  da luta e **uma solução sem combate** ([`:56-58`](../design/05-progression-and-bosses.md#L56-L58)),
  e o urso desta perna cumpre **duas** dessas (memória e sem-combate) por reuso — as outras duas ficam
  `[TARGET]` com o nome escrito no §9.
- **Nenhum `iframes` novo no jogador, nenhum knockback novo, nenhum QTE.** O verbo do jogador é
  rolamento + energia ([player.gd:62-67](../../src/entities/player.gd#L62-L67)).
- **Nenhum asset novo** (áudio, textura ou modelo) e nenhum `.tres`.
- **Nenhum letreiro de criatura na HUD**: a regra da 14 continua — o gelo já é anunciado pelo leito
  `amb_wind` ([audio_director.gd:41](../../src/audio/audio_director.gd#L41),
  [`:546-552`](../../src/audio/audio_director.gd#L546-L552)) e pela pegada, não por aviso.
- **Nenhuma mudança em `SPAWN_BANDS`/`DEN_COUNT`/`PACK_LEASH`** — são o terreno da 27 e da 14; a 28
  chega depois delas e **re-rome** o gate, não reescreve o número.
- **Nenhuma fauna reagindo ao clima nesta perna** — o **#79** da 20 continua aberto com dono lá, e o
  urso não é exceção: `--weather=` ([main.gd:1554-1562](../../src/main.gd#L1554-L1562)) não entra na
  condição de torpor.
- **Nenhum quarto grupo de surface no mesher** e nenhuma malha própria para a cabeça: ela é `ALPHA` no
  material do vidro, como a 20 §3.7 decidiu (`Draw` tem três valores, [block_defs.gd:31-35](../../src/world/block_defs.gd#L31-L35)).

## 7. Commits atômicos

(a) A **colheita** (checagem 1, com o par corrida↔janela do **#31**): nenhuma linha de gameplay;
(b) a **porta do gerador** — leitura de bioma/caverna no `WorldGen` + 2;
(c) o **portão de habitat** no pouso, com 11 e 12 e o **#81** pago (o `dims` vira parâmetro, o número
não muda);
(d) o **urso vivo** — a linha na tabela de espécie, o roster, o censo separado, com 10 e 13 no que diz
respeito ao `kind`, e **o #82 aberto com dono**: antes de qualquer boca, o urso tem de conseguir
morrer sem virar lobo;
(e) o **torpor** e o acordar pelo Éter, com 5 e 6;
(f) a **boca do hibernáculo** (segundo comprador da 27) com 3 e 4 e o teto de dreno com o `esper`
impresso;
(g) a **consequência de mexer** e o desengajar, com 7 e 8;
(h) o **encontro** calibrado na banda, com 9;
(i) a **cabeça**, os ids ≥ 27 e as duas tabelas de áudio, com 13;
(j) status, `README.md`, índice de `docs/planos/` e evidência em `docs/evidence/urso-do-gelo-28/` no
padrão das pernas pousadas — uma pasta por linha de história, logs arquivados e `artifacts.sha256`
conferido por `sha256sum -c`.

Branch `feat/urso-do-gelo-28`, base `main` no ponto atual, `merge --no-ff`, dono o agente
`urso-gelo-28`. A perna escreve `src/entities/`, `src/main.gd`, `src/world/world_gen.gd`,
`src/world/block_defs.gd`, `src/audio/audio_director.gd` e o runner de reações — os mesmos arquivos de
20, 22, 26, 27 e 18 — e a posição dela na fila serializada (**depois da 20, antes da 13**) está
registrada no [AGENTS.md](../../AGENTS.md) **antes** do código. Ela **re-rome o gate** na árvore
resultante da 20 (a base comum, o drop e a tabela) e da 27 (a boca e as bandas): os dois mudam as
linhas que esta página cita, e número publicado é número medido nesta revisão (mandato 3, item 6 do
ciclo de trabalho).

## 8. Furos e débitos que esta leitura abre, com dono

O índice desta folha começa em **#81**, com a varredura de refs rodando antes de escrever (a régua que a
27 acabou de aprender, e que já devolveu **#72** tomado pela `feat/oraculo-nativo-fase4b-22` — folga
real é **#73–#74**): **#78** fica como segunda folga para as pernas em voo, **#79** é da página 20
(fauna × clima) e **#80** foi acrescentado à página [27](27-boca-da-toca.md) §8 nesta mesma passada (o
portão de lar que aceita copa de árvore como chão, com `7=69` de 1 024 na assinatura pinada).

- **#81 — o pouso de uma criatura é Wolf-shaped: `dims` chumbado e **nenhum portão de habitat**.**
  `_spawn_point_ok` lê `Wolf.DIMS.y` para achar o peito do bicho
  ([main.gd:849-854](../../src/main.gd#L849-L854), a linha `:853`) e `_spawn_home_point` passa
  `Wolf.DIMS` na chamada ([`:911`](../../src/main.gd#L911)) — enquanto `_volume_clear` **já recebe
  `dims`** ([`:948-950`](../../src/main.gd#L948-L950)); a raiz é de tamanho, não de desenho. Somada a
  isso, a ausência do oitavo portão: os sete motivos de recusa ([`:885-886`](../../src/main.gd#L885-L886))
  não incluem bioma, então **nenhuma espécie com habitat pode nascer por este caminho**. Dono: perna
  28, com as checagens 2 e 11 do §5 pagando os dois números (`biome_at(home)` e o motivo novo
  `fora_de_habitat`). É o mesmo tronco do **#76** (a pergunta "quem é a criatura viva deste mundo?"),
  mas em outro portão: o #76 é roster e mira, este é corpo e pouso.
- **#82 — a fila de reposição é uma fila de lobos.** `_respawn_queue` guarda `[atraso, den]`
  ([main.gd:110](../../src/main.gd#L110), armada no boot em [`:492`](../../src/main.gd#L492) e na
  recolha de cadáver em [`:1058`](../../src/main.gd#L1058)) e o dreno chama `_spawn_wolves(1, den)`
  ([`:418-431`](../../src/main.gd#L418-L431)). Uma segunda espécie morre e **volta como lobo**: o censo
  fica certo e o mundo fica errado. Mitigação honesta que já existe: o load limpa a fila
  ([`:1314`](../../src/main.gd#L1314)), então o defeito é de sessão, não de disco. Dono: perna 28, com a
  checagem 11 exigindo `lobos_criados == 0` no lugar do urso morto. Uma linha de espécie na entrada da
  fila, nada de fila nova.
- **#83 — a mordida é tipada em `Wolf`, dos dois lados.** O sinal declara o parâmetro com o tipo
  ([wolf.gd:13-15](../../src/entities/wolf.gd#L13-L15): `bit_player(wolf: Wolf, ...)`,
  `died(wolf: Wolf, pos: Vector3)`) e o handler repete ([main.gd:1122-1125](../../src/main.gd#L1122-L1125),
  [`:1128`](../../src/main.gd#L1128)); o `wolves.sort_custom` do load é `func(a: Wolf, b: Wolf)`
  ([`:1310`](../../src/main.gd#L1310)) e `on_wolf_registered(w: Wolf)` no diretor de áudio
  ([audio_director.gd:158](../../src/audio/audio_director.gd#L158)) — que **já** aprendeu a ler a
  matilha por `Callable` ([main.gd:261](../../src/main.gd#L261), `wolves_provider`), então o molde do
  conserto existe na própria casa. Dono: **perna 20**, no mesmo commit da base comum mínima do §3.10
  — é o terceiro portão da mesma pergunta, e a checagem `duas_especies_no_jogo` passa a imprimir
  também `mordidas_recebidas`. A 28 é compradora, não autora: chega depois da 20 na fila e herda a
  porta aberta.
- **Débito — o agregado de mentes continua sem colheita.** `SubtreeGuard` é por lobo
  ([wolf.gd:452-453](../../src/entities/wolf.gd#L452-L453)) e o `sim_step` do corredor estreito é por
  cenário ([docs/melhorias-status.md](../melhorias-status.md), "Leitor de rastros"); com urso o
  agregado é 13 mentes e **nenhum log mostra a soma**. Dono: dossiê 04 (`budget HOT medido`), e a 28
  entrega no máximo o par (lobos, lobos+urso) da própria corrida, sem fechar o dossiê.
- **Débito — `world.edits` sem custo publicado por origem (**#75**, dono 27).** Esta perna é a
  segunda compradora: boca do lobo + boca do urso + o que a 18 colocar no caminho. Se o **#75** não
  fechar antes, o teto que a 27 escolher já nasce errado.
- **Débito — a fauna não reage ao clima (**#79**, dono 20).** A hipótese de que o torpor deveria
  depender de estação é **mais antiga** que esta página e continua sem comprador: não existe estação,
  não existe temperatura de mundo (o frio é ruído do gerador,
  [world_gen.gd:983-984](../../src/world/world_gen.gd#L983-L984)), e o `Weather` é dono visual do
  estado ([main.gd:64](../../src/main.gd#L64), [`:285-288`](../../src/main.gd#L285-L288)). Esta perna
  **recusa** o elo e escreve por quê.

## 9. O que esta página não fecha

Nenhum gate de fase (mandato 4). Não fecha: as duas outras metades da definição de Chefe do doc 05 —
**metas próprias com recursos** e **preparação fora da luta** (`CounterProfile`, contra-medidas,
emissário: [docs/design/05:59-63](../design/05-progression-and-bosses.md#L59-L63)), que pertencem a
facções e a P2; o **avanço** que a cabeça destrava (os cinco eixos são `[TARGET]` e não têm uma linha
em `src/`, §3.7); genealogia do urso (13, que continua última na fila exatamente pelo motivo
registrado desde 2026-11-20); `HotSet`/Véu (doc 04 — o urso de censo 1 não é o comprador dele); o
orçamento do oráculo (22 Fase 4, que pode chegar antes desta perna e engolir o teto de mentes junto com
o `BIRD_CAP` da 20); e qualquer vocalização de urso, que precisa de asset CC0 com SHA em
[docs/audio-provenance.md](../audio-provenance.md) e não foi pedido.

**Nenhuma linha de código desta perna foi escrita e a branch não abre agora.** A fila serializada viva
de hoje é **26 → 22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 28 → 13**, com dez pousados atrás
(09, 10, 15, 14, 11, 19, 16, 12, 17, 23, 24 — os códigos em `9b2c65a`, `fa94cb5`, `95d519a`,
`05e8917`, `7b8924f`). A 28 fica onde fica por três razões lidas na árvore, não por preferência: vem
**depois da 18** porque as duas escrevem [`block_defs.gd`](../../src/world/block_defs.gd) e o id da
cabeça do urso só existe depois de os quatro da 20 estarem registrados; vem **depois da 20** porque o
degrau 5 da escada do §3.12 daquela página pisa a tabela de espécie, a base comum que paga o **#76**
e o **#83**, e o mecanismo de drop/cabeça — sem eles a 28 escreveria uma segunda máquina de espécie,
que é justamente o que a regra do segundo chamador proíbe; vem **antes da 13** porque árvore
genealógica só tem o que escrever depois que existe uma segunda espécie **com nascimento ou censo
próprio**, e a 13 continua última pelo motivo de sempre: nenhuma mudança de `Channel.COUNT` no meio da
fila. **Duas branches abertas em `src/entities/` é o incidente do dossiê 03** — por isso a ordem está
escrita aqui, antes de qualquer linha.
