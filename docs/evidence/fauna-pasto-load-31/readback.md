# Fauna 31 — cadeia alimentar, carne no ledger e a cicatriz do pasto que sobrevive ao load

O pedido do dono, lido na folha: *"preciso de um mundo mais vivo, pássaros, patos, galinhas, isso tudo
com o habitat deles"*, com a IA *"trabalhada como é feito com os lobos, conforme o tipo de animal, pois
eles podem ser mais agressivos, mais fortes"*, e *"todos os animais ... droppa um troféu da cabeça deles,
que depois vou usar isso pra avançarmos no mundo"* — com o recado de método: *"tem que ser cirúrgico com a
fauna e flora"*.

Este arquivo é a testemunha das **24** corridas da ponta, das **13** do clone limpo e das duas sondas de
stderr/importação. **Nada aqui é número de cabeça**: cada valor foi lido do arquivo selado nesta pasta ou
de `git show` da revisão medida.

**Revisão medida.** Ponta de código **`ae9833f428952c36322d11f1d95c64922fd921bc`** (qui dez 3 21:39:32 2026
-0400), merge **`1bd3246c5d310f00b1fd116101de0b64cc9aa20f`** (qui dez 3 21:51:59 2026 -0400), pais
**`2cf1fbd`** e **`ae9833f`**. As árvores:

```
git rev-parse HEAD:src    = 26f50a8ecb726058c9fdd595cc7cf566a32420a6
git rev-parse HEAD:tests  = 3fde70d7560627174558edac0467b45872ce35e0
git rev-parse ae9833f:src = 26f50a8ecb726058c9fdd595cc7cf566a32420a6   (idêntica)
git rev-parse ae9833f:tests = 3fde70d7560627174558edac0467b45872ce35e0 (idêntica)
git diff --name-only ae9833f 1bd3246 -- src tests  →  vazio
```

É isso que autoriza dizer que a bateria da ponta descreve a `main` de hoje **por identidade de árvore**, e
não por re-corrida. O STAMP de cada braço carrega os dois `*_tree` e `porcelain_src_tests=0` dos dois lados.

---

## §1 O que a perna é, e o que ela não é

A perna 31 é **cadeia alimentar em código**: herbívoro que colhe o pasto, predador que come o herbívoro,
carcaça com porção finita, e o abate do jogador pagando **carne** e **cabeça** no ledger. Ela roda sobre a
flora modelada que a perna 33 acabou de pousar (`dd33348`) — a mesa de comida da fauna é lida das folhas que
o desenhador da 33 pôs no mundo, não de uma lista paralela.

Três coisas ficam fora, e ficam por decisão lida, não por esquecimento:

- **Nenhuma ave, urso ou espécie nova.** O pedido nomeia pássaros, patos, galinhas e urso; isso é a pauta
  20 (tabela de espécie, degrau da escada) e a 28 (urso do gelo). A 31 escreve a **máquina** que elas vão
  usar — `AnimalBase`, a porta de necessidade, o drop por espécie — e o **censo de quem come o quê**.
- **Nenhuma chave nova no `stats`.** O ledger que avança o mundo é `count_of()` do inventário
  ([src/items/inventory.gd:114](file:///C:/Aetherfall/src/items/inventory.gd#L114)); `stats` é gravado e
  nunca lido no load, então criar chave lá seria o mandato 1 com rosto de feature.
- **`Channel.COUNT`, `FORMAT_VERSION`, `GEN_VERSION` intocados.** Continua **3**
  ([src/world/aether_field.gd:9](file:///C:/Aetherfall/src/world/aether_field.gd#L9)), **1**
  ([src/persistence/tick_journal.gd:4](file:///C:/Aetherfall/src/persistence/tick_journal.gd#L4)) e **7**
  ([src/world/world_gen.gd:26](file:///C:/Aetherfall/src/world/world_gen.gd#L26)). O `TickJournal` mudou de
  **roster**, não de projeção — ver §9.

---

## §2 Os sete commits e o numstat do merge

Cadeia `2cf1fbd..1bd3246`, na ordem em que entraram:

| commit | assunto |
| --- | --- |
| `2bec80d` | três `.glb` com licença conferida por byte |
| `c815496` | carne e cabeça no ledger: ids 23–26, quatro tiles ao fim do atlas |
| `9365bbe` | cadeia alimentar em código |
| `cc12544` | documentos da 31 |
| `0a54712` | merge da `main` na 31 (re-rome, item 5 de "Branches") |
| `82e56cc` | mesa de comida: seis folhas, quatro dentes |
| `ae9833f` | cicatriz do pasto vira estado do mundo |

`git diff --numstat 2cf1fbd 1bd3246 -- src tests` devolve **22 arquivos** — **16** de código e teste mais
**6** `.uid`. A régua é `git diff --numstat 2cf1fbd 1bd3246 -- src tests | grep -vc '\.uid$'` = **16** e
`grep -c '\.uid$'` = **6**; a primeira versão desta folha publicava **23** e "+ 5", soma que nem a própria
tabela abaixo fecha (16 + 5 = 21), que é o **#274** com rosto de rodapé:

```
src/audio/audio_director.gd          +9      src/world/fauna.gd               +414
src/entities/animal_base.gd          +18     src/world/vegetation.gd          +148/−7
src/entities/herbivore.gd            +425    src/world/block_defs.gd          +63/−3
src/entities/player.gd               +38/−1  src/world/voxel_atlas.gd         +113/−1
src/entities/wolf.gd                 +106/−70 src/persistence/tick_journal.gd +4/−4
src/main.gd                          +131/−13 tests/fauna_items_test.gd       +613
src/rendering/animal_visual.gd       +96     tests/fauna_world_test.gd        +1177
tests/smoke_test.gd                  +86/−2  tests/tick_journal_test.gd       +1/−1
+ 6 arquivos `.uid` (+1 cada): animal_base, herbivore, animal_visual, fauna — os quatro `src/` novos —
  e fauna_items_test, fauna_world_test — os dois runners novos. `player.gd.uid` e `wolf.gd.uid` não
  entram: o arquivo já existia e o `.uid` não mudou.
```

O merge inteiro, com `docs/` e `assets/`, é `git diff --stat 2cf1fbd 1bd3246` = **32 arquivos,
+3 804/−124**: os 22 de `src`/`tests`, **6** de asset (`assets/animals/{deer,rabbit,wolf}.glb` e os três
`.import`) e **4** de documento (`README.md`, `THIRD_PARTY_LICENSES.md`, `docs/melhorias-status.md`,
`docs/planos/31-necessidades-do-lobo-e-fauna-que-fecha-a-cadeia.md`). A cadeia `2cf1fbd..1bd3246` tem
**8** commits: os **7** da tabela acima mais o merge.

Quatro arquivos de `src/` nascem desta perna (`animal_base.gd`, `herbivore.gd`, `animal_visual.gd`,
`fauna.gd`) e **oito** preexistentes de `src/` são editados (`audio_director`, `player`, `wolf`, `main`,
`tick_journal`, `block_defs`, `vegetation`, `voxel_atlas`); em `tests/` nascem **dois** runners
(`fauna_world_test.gd`, `fauna_items_test.gd`) e **dois** são editados (`smoke_test.gd`,
`tick_journal_test.gd`). 4 + 8 + 2 + 2 = **16**, a conta do numstat acima. `src/entities/wolf.gd` (+106/−70) é o **único com remoção relevante**: as
setenta linhas saem porque os campos (`identity`, `mind`, `alive`, `intent`, `body`) sobem para `AnimalBase`
([`src/entities/animal_base.gd:4-10`](file:///C:/Aetherfall/src/entities/animal_base.gd#L4-L10)) e o corpo
procedural com `StandardMaterial3D` de pelo, o trote e o nado saem para `AnimalVisual`
([`src/rendering/animal_visual.gd:22`](file:///C:/Aetherfall/src/rendering/animal_visual.gd#L22),
[`71`](file:///C:/Aetherfall/src/rendering/animal_visual.gd#L71)) — código movido, não apagado.
`src/world/block_defs.gd` ganha **quatro ids a partir de 23** — os `9…18` continuam reservados pela 18 e o
`PLANT` não é gasto aqui.

---

## §3 A carne e a cabeça: o mecanismo, lido no código

Não está na entidade. Está no dono do jogador, porque é ele quem tem o inventário:

- [src/main.gd:1002-1006](file:///C:/Aetherfall/src/main.gd#L1002-L1006) —
  `_on_fauna_died(animal, _pos)` concede loot **só** se `animal.last_attacker == Wolf.ACTOR_PLAYER` e depois
  chama `animal.consume_carcass(2.0)`.
- [src/main.gd:1008-1018](file:///C:/Aetherfall/src/main.gd#L1008-L1018) — `_grant_animal_loot()`:
  `var meat := 3 if animal.species == "deer" else (2 if animal.species == "wolf" else 1)`, e o laço sobre
  `[Vector2i(BlockDefs.Block.MEAT, meat), Vector2i(BlockDefs.head_for_species(animal.species), 1)]` passando
  por `player.inv.add`, somando `_loot_granted` ([`:89`](file:///C:/Aetherfall/src/main.gd#L89)) e
  `_loot_refused` ([`:90`](file:///C:/Aetherfall/src/main.gd#L90)).
- [src/main.gd:1189-1196](file:///C:/Aetherfall/src/main.gd#L1189-L1196) — `_on_wolf_died` soma
  `stats["wolves_felled"]` e **só** dá loot se foi o jogador quem matou; morte por causa própria não dropa.
- [src/world/block_defs.gd:205-211](file:///C:/Aetherfall/src/world/block_defs.gd#L205-L211) —
  `head_for_species()` com `_: return Block.AIR`, e o comentário que é a cláusula de segurança: *"Especie
  desconhecida nao pode virar trofeu de outra especie por fallback."*
- [src/world/block_defs.gd:167-171](file:///C:/Aetherfall/src/world/block_defs.gd#L167-L171) — os nomes que
  o jogador lê: `carne`, `cabeca de lobo`, `cabeca de coelho`, `cabeca de cervo`.

Publicado no F3 e no `diagnostics()` como `loot_granted`/`loot_refused`
([src/main.gd:1569](file:///C:/Aetherfall/src/main.gd#L1569)).

**As linhas literais do gate** (`ponta_fauna_runner.log`, checagens 104–127):

```
104 OK carne e uma unica cabeca correta  rabbit { "observado": [1,0,1,0], "esperado": [1,0,1,0] }
110 OK carne e uma unica cabeca correta  deer   { "observado": [4,0,1,1], "esperado": [4,0,1,1] }
116 OK carne e uma unica cabeca correta  wolf   { "observado": [6,1,1,1], "esperado": [6,1,1,1] }
106 OK morte paga uma vez e nao duplica carcaca | granted 2
112 OK morte paga uma vez e nao duplica carcaca | granted 6
118 OK morte paga uma vez e nao duplica carcaca | granted 9
121 OK Main conta toda recusa inclusive cabeca | antes/depois 0→2
124 OK Main conta toda recusa inclusive cabeca | antes/depois 2→6
127 OK Main conta toda recusa inclusive cabeca | antes/depois 6→9
```

O vetor tem quatro posições e é a régua que o dono pediu cirúrgica: `[carne_cumulada, carne_fora_do_ledger,
cabeça_cumulada, cabeça_fora_do_ledger]`. As 106/112/118 existem porque um `add` que recusasse parte da
pilha sem contar diria "dropou" num inventário cheio.

## §4 A porção finita: carcaça não é poço sem fundo

```
 96 OK sim_step consome porcao finita da carcaca | { "hunger": 0.7075, "eaten": 0.25, "remaining": 0.75 }
100 OK carcaca esgotada nao recompensa outro consumidor | { "hunger": 0.9503, "eaten": 0.0, "remaining": 0.0 }
139 OK save real inclui resto de carcaca e fila validos | { "version": 1, "corpse_remaining": 1.75, "queue": [{ "species": "rabbit", "ready_at": 60.05 }] }
193 OK 600 frames fisicos deixam corpo finito fora de solido | (43.49514, 57.00666, 36.34198)
```

A 100 é a que fecha o "farmar o mesmo cadáver": `eaten: 0.0` com o segundo consumidor **vivo e com fome**. A
139 é o disco — o resto da carcaça e a fila de respawn saem e voltam pelo save, não por re-derivação.

---

## §5 A mesa de comida é do campo, não da fauna

```
 52 OK mesa de comida tem seis folhas distintas dentro do censo | { "tamanho": 6, "distintas": 6, "duplicadas": 0, "fora_da_faixa": 0, "folhas": ["capim","samambaia","flor_vermelha","flor_amarela","flor_roxa","taipa"] }
 53 OK ripario, tapete e fungo ficam fora da mesa de comida | { "pelo_predicado": [...6...], "fora_da_mesa": [], "vazaram": [] }
 55 OK ao menos uma folha alargada tem coluna seca onde o bicho pisa | { "colunas": { "flor_vermelha": (95,38), "flor_amarela": (21,11), "flor_roxa": (-1,-1), "taipa": (16,8) }, "censo": { "":14765, "capim":277, ... } }
 56 OK folha alargada vira refeicao pela porta da fauna | { "especie": "flor_vermelha", "coluna": (95,38), "ground": true, "water": false, "antes": 0.35, "depois": 0.070125, "colher_fauna": 1 }
```

A 53 é a cláusula que impede a fauna de comer o ripário que a 33 acabou de plantar na água; a 56 é o dente
que **muta** — cortar o alargador devolve `colher_fauna: 0` e a checagem fica vermelha. O `(-1,-1)` da
flor_roxa é honesto: a coluna não existiu na grade amostrada, e o gate não finge que sim.

O boot real, com as recusas de spawn nomeadas por causa:

```
28 fauna boot real: us=11640 { "population": 8, "cap": 8, "alive": { "rabbit": 5, "deer": 3 },
   "refusals_since_load": { "biome": 22, "player_distance": 1, "water": 2, "solid": 4, "player_los": 1 },
   "decisions": 0, "grazed": 0 }
31 OK tetos por especie incluem as vagas pendentes | { "vivos": { "rabbit": 5, "deer": 3 }, "vagas": [] }
```

## §6 O predador, pelo caminho que o jogador vê

```
79 OK sim_step escolhe caca de herbivoro | lobo29 adulto hunt_prey hp 42/42 | fome de carne=0.88 | seguranca para cacar=1.00
```

Não é um ramo novo de `if`: é a utilidade lendo a carne do estômago. O lobo passa a ter motivo para ir onde
tem presa, e o herbívoro passa a ter motivo para fugir — os dois pelo mesmo `AnimalBase`.

---

## §7 A cicatriz do pasto: a promessa desta perna

O dono queixou (30b) que os bugs acontecem **"depois que o jogo abre e carrega algo"**. O pasto era o caso:
a fauna comia, o campo marcava, e o `load` **replantava tudo do zero** — a mesa comida voltava inteira. A
correção não é um campo decorativo: a cicatriz virou **estado do mundo**, versionado, validado e rejeitado
quando torto.

Código: `state_dict()` → `{"version": 1, "pasto": marcas}` em
[src/world/vegetation.gd](file:///C:/Aetherfall/src/world/vegetation.gd), com `valid_state()` recusando
não-Dictionary, versão errada, array fora do teto, índice fora do grid, fração e duplicata. Entrada inválida
faz `push_warning("Vegetacao: cicatriz invalida, campo preservado")` e **devolve o campo intacto** — nunca
limpa a flora do jogador por causa de um JSON ruim. Chave ausente = cicatriz vazia (save da era anterior
carrega).

As linhas literais (`ponta_fauna_runner.log:195-220`):

```
195 OK dente de fauna marca exatamente as colunas colhidas | { "colunas": [14, 20, 29, 31, 34, 43], "especies": [10, 4, 5, 5, 5, 5], "voltas": [10, 4, 5, 5, 5, 5], "marcas": 144, "pasto": [138, 144] }
196 OK colheita da fauna conta na origem, no total e na causa da morte | { "fauna": [4, 10], "colhidas": [138, 144], "mortas_pastos": [138, 144], "sonda": [134, 134] }
197 OK replantio por semente sozinho perde o fato de ter sido comido | { "cicatriz": 0, "vivas": 1502 }
198 OK cicatriz sobrevive ao replantio quando volta do disco | { "esperadas": 144, "lidas": 144 }
199 OK importacao sobre coluna viva mata a planta e marca a cicatriz | { "colunas": [44, 48, 49, 53, 54, 55], "mortas": [181, 187], "pasto": [144, 150], "vivas": [1465, 1459] }
200 OK cicatriz passa pelo JSON do disco vinda de numeros flutuantes | { "error": 0, "tipos": 3, "lidas": 6, "bruta": false, "valores": true, "aceita": true }
201 OK JSON do disco re marca a cicatriz inteira depois do replantio | { "esperadas": [59, 129, 130, 133, 135, 136], "lidas": [59, 129, 130, 133, 135, 136] }
202 OK cicatriz importa depois do plantio no load do jogo | { "clear": 59372, "plantar_boot": 59393, "load_state": 59442 }
203 OK disco antigo sem a chave e entrada valida | { "cicatriz": 6 }
204 OK disco antigo sem a chave nao toca o campo | { "antes": 6, "depois": 6 }
```

A 197 é o **negativo proposital**: ela afirma que *sem* a cicatriz o replantio perde o fato — se alguém
apagar a chave do save, o mundo esquece que foi comido, e a checagem fica verde justamente porque isso é
verdade. A 202 é a ordem que o bug da 30b cobrava: `clear` (59372) → `plantar_boot` (59393) → `load_state`
(59442). Importar **antes** do plantio seria o estado ser engolido pelo boot.

**Seis pares de recusa**, cada um seguido da mesma cláusula de não-derivação
(`ponta_fauna_runner.log:205-216`):

```
205/206 duplicada        {"marcas":6,"tamanho":2,"version":1}   → { "antes": 6, "depois": 6 }
207/208 fora_do_grid     {"tamanho":1}                          → { "antes": 6, "depois": 6 }
209/210 fracionaria      {"tamanho":1}                          → { "antes": 6, "depois": 6 }
211/212 maior_que_o_teto {"tamanho":4097}                       → { "antes": 6, "depois": 6 }
213/214 nao_array        {"tamanho":-1}                         → { "antes": 6, "depois": 6 }
215/216 versao           {"version":2}                          → { "antes": 6, "depois": 6 }
```

E o teto, que vem do campo e não de um número digitado:

```
217 OK teto de pasto vem do campo e aceita o proprio tamanho | { "teto": 4096 }
218 OK importacao na medida do teto preenche sem estourar     | { "teto": 4096, "pasto": 4096, "cheio": [0, 0] }
219 OK pasto acima do teto conta, nao silencia               | { "teto": 4096, "pasto": 4096, "cheio": [0, 1], "celula": (13, 32) }
```

Rodapé dos dois lados: `198 checagens 0 falhas 18/18 etapas concluidas`.

---

## §8 As duas mesas: ponta e clone limpo, braço a braço

Ponta = árvore de trabalho da primária em `ae9833f` (tag `ponta-ae9833f`), com a sujeira dos quatro arquivos
da **outra frente** no disco — `git status --porcelain -- src tests` devolve `src/entities/player.gd`,
`src/rendering/water_fx.gd`, `src/world/voxel_world.gd`, `tests/water_world_test.gd`, e **nenhum** arquivo
desta perna está nessa lista. Pin = `C:\tmp\aetherfall-pin-31m`, clone limpo de `1bd3246`, `--import` frio,
tag `pin31m-1bd3246`, `porcelain_src_tests=0`.

A terceira coluna de cada célula é o `STAMP` do braço, no formato **`com_pid / cegas / totais`** — quantas
amostras do amostrador traziam o `pid` de um processo Godot desta árvore, quantas não trouxeram, e a soma
(`amostras_com_pid=`, `amostras_cegas=`, `amostras_totais=`, linha 14 de cada `pin_*_runner.log` e
`ponta_*_runner.log`). Um braço curto sai `0/0/0`: isso é **ausência de amostra**, não janela limpa — é o
**#308**, e por isso o par aparece escrito e não subentendido.

| braço | ponta | clone limpo |
| --- | --- | --- |
| `--import` frio | — | 21:55:22–21:55:40 · 18,3 s · exit 0 · 6/0/6 amostras |
| suíte | 21:40:33–21:41:39 · 66,4 s · **exit 1** · 31/0/31 → `290 checagens 1 falhas 65.2 s` | 21:56:20–21:57:26 · 66,5 s · **exit 1** · 31/0/31 → `290 checagens 2 falhas 65.4 s` |
| reações | 21:41:41–21:42:46 · 65,1 s · exit 0 · 29/0/29 → `367 / 0 / 62,830 s` | 21:57:28–21:58:16 · 48,0 s · **exit 1** · 22/0/22 → `330 / 10 / 46,348 s` |
| fauna | 21:42:47–21:42:51 · 3,7 s · exit 0 · 0/0/0 → `198 / 0 / 18/18 etapas` | 21:55:42–21:55:46 · 4,0 s · exit 0 · 0/0/0 → idem |
| fauna-item | **não existe na ponta** | 21:55:47–21:55:49 · 2,1 s · exit 0 · 0/0/0 → `88 checagens 0 falhas` (**sem segundos** — #307) |
| vegetação | 21:49:29–21:49:54 · 24,9 s · exit 0 · 10/0/10 (tag `ponta-ae9833f-posimport`) → `39 / 0 / 32/32 / 23,741 s` | 21:55:52–21:56:18 · 26,4 s · exit 0 · 10/0/10 → `39 / 0 / 32/32 / 25,028 s` |
| água | 21:42:53–21:43:30 · 37,3 s · exit 0 · 16/0/16 → `36 / 0 / 29/29 / 36,156 s` | 21:58:17–21:58:55 · 38,2 s · exit 0 · 17/0/17 → `36 / 0 / 29/29 / 36,753 s` |
| blocos | 21:43:32–21:43:57 · 25,8 s · exit 0 · 11/0/11 → `16 / 0 / 9/9 / 24,557 s` | 21:58:57–21:59:24 · 26,9 s · exit 0 · 11/0/11 → `16 / 0 / 9/9 / 25,789 s` |
| bake-off A | 21:43:59–21:44:11 · 12,5 s · exit 0 · 4/0/4 → `12 / 0 / 11,159 s` | 21:59:25–21:59:38 · 13,1 s · exit 0 · 5/0/5 → `12 / 0 / 12,019 s` |
| bake-off C | 21:44:13–21:44:25 · 12,3 s · exit 0 · 4/0/4 → `12 / 0 / 11,160 s` | 21:59:40–21:59:53 · 13,1 s · exit 0 · 5/0/5 → `12 / 0 / 11,794 s` |
| RNG | 21:44:27–21:44:31 · 4,5 s · exit 0 · **0/1/1** → `27 / 0 / 3,279 s` | 21:59:54–21:59:59 · 4,8 s · exit 0 · 1/0/1 → `27 / 0 / 3,507 s` |
| journal | 21:44:33–21:44:41 · 8,4 s · exit 0 · 2/0/2 → `128 / 0 / 7/7 / 7,076 s` | 22:00:01–22:00:09 · 8,7 s · exit 0 · **2/1/3** → `128 / 0 / 7/7 / 7,429 s` |
| áudio | 21:44:42–21:44:51 · 8,4 s · exit 0 · 2/0/2 → `84 / 0 / 7,127 s` | 22:00:11–22:00:20 · 9,2 s · exit 0 · 3/0/3 → `84 / 0 / 7,918 s` |

Os números do **pin** são os pineados: as árvores do clone são as do HEAD e o `porcelain_src_tests=0` vale
nos dois lados.

## §9 Nenhum vermelho é desta perna, e cada um tem a linha lida

**Clone limpo — 12 vermelhos, três famílias:**

```
:317 [FAIL] portao aberto volta a pedir    pedidos=0  motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore
:320 [FAIL] recusa da fila nomeia o motivo motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore  status=-1
```
+ as **oito** linhas `FALHA` das reações (`pin_reacoes_runner.log:563-577`): `extensao_carrega_classe` ×4,
`extensao_pack_no_processo`, `contrato_igal_ao_http`, `af_cache_determina_replay`, `budget_do_oraculo` — todas
`motivo=extensao ausente` — mais:
```
:640 FALHA nenhum estouro de subtree no budget | trips_solo=3 trips_matilha=1
:641 FALHA censo de checagens | 330/367
```

São o **#38** de sempre (a `.dll` de `native/` coberta pelo `bin/` do `.gitignore`), o censo que é
consequência dele, e a família **#20** (o `trips` do `SubtreeGuard` de 400 µs). Nada disso é fauna: o
`grep -E "FALHA.*fauna|FALHA.*pasto|FALHA.*carcaca|FALHA.*cabeca"` nesses logs devolve **vazio**, e o gate
da fauna fechou **198/0** nos dois lados.

**Ponta — um vermelho, com causa nomeada em §10:**

```
:396 [FAIL] espalhamento_nao_estoura_o_passo  perdidos=0  pior passo=27.75 ms (regua 25)  dens=3 componentes=4 separacao=49.7 m  tick=450
```

A mesma checagem no clone dá `pior passo=16.55 ms [PASS]`. A régua de 25 ms **não** se moveu, nada foi
silenciado, e §10 nomeia por que os dois números não descrevem o mesmo runtime.

---

## §10 A divergência ponta↔pin na MESMA árvore: cache de importação, não código

Os STAMPs dos dois lados declaram `src_tree` e `tests_tree` **idênticos** e `porcelain_src_tests=0`. Ainda
assim o rodapé da suíte sai `1 falhas` na ponta e `2 falhas` no clone. A causa está no `diagnostics()` que o
próprio runner imprime na linha 398:

| chave | ponta | clone limpo |
| --- | --- | --- |
| `asset_ausente` | **10** | **0** |
| `cor_de_asset` | `false` | `true` |
| `malha_de_asset` | `false` | `true` |
| `tri_em_cena` | **0** | **69 324** |
| `tri_malha` | `[0,0,0,0,0,0,0,0,0,0]` | `[36,76,32,16,76,76,76,276,48,52]` |
| `cores_distintas` | 0 | 12 |
| `pior_us` | 5 831 | 5 164 |
| `worst_sim_ms` | **27,75** | **16,545** |

Ou seja: a suíte da ponta correu **21:40:33**, antes da re-importação fria da primária (a vegetação só roda
re-importada às **21:49:29**, tag `ponta-ae9833f-posimport`), e naquele instante os onze `.glb` da perna 33
**não** estavam no `.godot/imported/` da primária — o desenhador caiu no procedural e a flora não existia em
cena. O clone limpo, com `--import` às 21:55:22, correu com a malha real.

**Consequência publicada, não suavizada:** o `pior passo=27,75 ms` da ponta é testemunha de um estado que não
é o que foi pousado. O número que vale contra a régua de 25 ms é o do clone — **16,55 ms**, exit 1 por causa
do #38, com o passo dentro do teto. É o **#314**, com dono na casa.

A mesma pena derruba o vermelho do gate da vegetação na primeira passada da ponta
(`ponta_vegetacao_r1_import_faltando.log`, **5** checagens nomeadas + o tally):

```
:53 FALHA malha vem de glb e nao de quad pools=10 gaveteiro=10 sem_malha=10 cru==assin(tri)=0/10 ... cor_de_asset=false
:55 FALHA chao plantado bake_bate=0/10 (pe em -CRAVA) ... vivas=1962 nulos=1962
:64 FALHA tri de flora tem testemunha ... em_cena=0/0 pior_caso=0/0 ... mundo=219696
:66 FALHA cor da folha troca a generica pools=10 genericas_vivas=0 cores_distintas=0 (piso=10)
:68 FALHA altura e no metro do mundo pools=10 assado_bate=0/10 cru_fora_do_metro=0/10
:72 FALHA todos os testes devolveram true 27/32
:74 39 checagens 6 falhas 27/32 testes concluidos 24,093 s
```

Verde depois do `--import`: **39 / 0 / 32/32 / 23,741 s** na ponta e **25,028 s** no clone. O vermelho não
era defeito de código — era o instrumento corrido contra uma árvore sem cache, que é exatamente o que a
régua do clone limpo desta casa existe para impedir.

## §11 A malha do mundo não se moveu

Os quatro bake-offs, linha 39 e linha 43 de cada log:

```
ponta A  composta=8243.90 teto=11313.03 mesh_ms=5139.88 mean_build_us=59692.7 span_us=126394.0 esper_max_frames=23/64
ponta C  composta=8314.86 teto=11313.03 mesh_ms=5221.35 mean_build_us=59490.6 span_us=126170.2 esper_max_frames=22/64
pin   A  composta=8811.89 teto=11313.03 mesh_ms=5402.66 mean_build_us=65562.2 span_us=140689.2 esper_max_frames=24/64
pin   C  composta=8724.92 teto=11313.03 mesh_ms=5508.00 mean_build_us=61863.8 span_us=132673.3 esper_max_frames=23/64
```

`corpo_sha256=5d23b65ebea293e376d53e0f7b9710173568f36981e541a928aa8640cbe67034` — **idêntico nos quatro**, e
é o corpo do pouso da 29. A fauna não escreve voxel: `edits` não se moveu, `Channel.COUNT` continua 3.

A dispersão das quatro compostas é **567,99 ms** contra uma folga de critério de **2 501,14 ms** (teto menos
a maior composta). Ou seja: diferente das mesas da 30b, da 33 e do pouso da 24, **o #60/#62 não mordeu esta
perna** — nenhum veredito inverte entre as duas árvores, e todas as quatro ficam abaixo do teto. Isso é
leitura, não argumento para mover o teto: o **#62** continua aberto pelo mesmo motivo de sempre (a composta
do corte soma `52·mean_build_us` contra um teto herdado da definição de span).

## §12 O stderr da gate da fauna: 16 avisos, zero erros de script

`fauna_gate_stderr.log` — **5 973 B**, sha256 `9dd9d55bb37d5186…`, **103** linhas, **103** CR, com **BOM**.

- **16** `WARNING` = **10** × `Fauna: estado invalido, populacao preservada` + **6** ×
  `Vegetacao: cicatriz invalida, campo preservado`;
- **0** `SCRIPT ERROR`;
- backtrace lido: `[0] load_state (res://src/world/vegetation.gd:1553)` ← `[1] _scar_void
  (tests/fauna_world_test.gd:1017)` ← `[2] _test_pasto_sobrevive_ao_load (:969)` ← `[3] _run (:79)`.

Os dezesseis avisos **são a checagem funcionando**: cada um é a metade negativa de um dos pares de recusa do
§7, imprimida porque o campo foi preservado. Nenhum foi silenciado. Contar `^WARNING` em utf-8 puro devolve
**15**, não 16 — é o **#305**: a linha 1 tem BOM, então o `^` come o caractere invisível e a régua fica
muda no primeiro registro. A mesma armadilha esconde o `STAMP head=` de todo `*_runner.log` da casa.

## §13 O journal: o roster mudou de tipo, a projeção não

`tick_journal.gd:22` passou de `Array[Wolf]` para `Array[AnimalBase]`, alimentado por `animals_roster()`
(declarada [src/main.gd:969](file:///C:/Aetherfall/src/main.gd#L969), usada em
[`:449`](file:///C:/Aetherfall/src/main.gd#L449) e [`:1665`](file:///C:/Aetherfall/src/main.gd#L1665)). A
ordem continua por `identity`, com o mesmo contador `_next_identity`; o `tests/tick_journal_test.gd` foi
actualizado no mesmo commit (+1/−1).

Consequência honesta, escrita aqui e não no commit: **a projeção não mudou de forma, mas o mundo tem outras
criaturas dentro dela** — `mind.kind`, `intent` e as crenças de um cervo entram no hash porque a lista os
percorre. Então uma corrida com a fauna pousada **não reproduz** os hashes publicados das rodadas anteriores.
`FORMAT_VERSION` continua **1** e `Channel.COUNT` **3**: não é decisão de versão, é o estado. O AGENTS.md
passa a dizer *"animais vivos ordenados por `identity`"* no lugar de *"lobos vivos"*.

---

## §14 Declaração: o save real do dono foi substituído pelo pin

Isto é a face ruim da medição, e ela vai publicada com o resto.

A suíte **preservou e devolveu** o slot real do dono nas duas mesas, byte a byte:

```
ponta :356 [PASS] slot escrito  caminho=user://saves/world_alpha.json  dados=.../AetherfallTests/fauna31-17eaf375  guardados=13705 B
pin   :356 [PASS] slot escrito  caminho=user://saves/world_alpha.json  dados=.../Godot/app_userdata/Aetherfall       guardados=5347 B
ponta :445 [PASS] slot do dono devolvido byte a byte  guardado=13705 B devolvido=13705 B primeiro_diferente=-1
pin   :445 [PASS] slot do dono devolvido byte a byte  guardado=5347 B  devolvido=5347 B  primeiro_diferente=-1
```

A linha `:410 disco restaurado no formato atual: ok 36459 bytes` **não** é o tamanho do arquivo anterior do
dono — lido na fonte, [tests/smoke_test.gd:4032](file:///C:/Aetherfall/tests/smoke_test.gd#L4032) imprime
`restaurada["bytes"]`, que é a **reescrita**. Confundir os dois seria publicar uma falsa inocuidade.

Depois da suíte, o braço **blocos** do clone (`pin_blocos_runner.log`, `MED_RUN inicio=21:58:57 pid=45868
fim=21:59:24 decorrido_s=26.9 exit=0`) correu `_test_queda_pousa_antes_do_save`, que chama `_main.save_game()`
([tests/block_physics_test.gd:679](file:///C:/Aetherfall/tests/block_physics_test.gd#L679)) e escreve no slot
**do produto**:

```
OK queda_pousa_antes_do_save em_voo_no_gatilho=5 areias: durante=2 depois_do_quiesce=6 apos_load=6 no_disco=6 fantasma_no_disco=0 | ... slot_ok=true quiesce=sim tick=28->28 (no save: 28) at_rest=true
```

O resultado, conferido no disco: `Godot/app_userdata/Aetherfall/saves/world_alpha.json` tem hoje
**16 380 B**, mtime **2026-12-03T21:59:08.844585**, sha256 `90a57053b22977e7…` — **byte-idêntico** ao arquivo
de teste em `AetherfallTests/fauna31-17eaf375/saves/world_alpha.json`. As chaves são as de um mundo de
teste: `aether, dens, edits, elapsed, fauna, gen_version, inv, player, schema, seed, stats, tick, vegetacao,
wolves` com `schema=1, gen_version=7, seed=20261116, tick=28, wolves=5`.

Três fatos, cada um com nome:

1. **`SaveManager.write_slot` não mantém `.bak`**
   ([src/persistence/save_manager.gd:25-41](file:///C:/Aetherfall/src/persistence/save_manager.gd#L25-L41)):
   tmp → `store_string` → `flush` → `rename_absolute`. Um crash é seguro, uma sobrescrita não é
   reversível — é o **#311**, e viola o padrão da casa que a própria skill de save exige.
2. **O clone limpo não é isolado em `user://`.** O `override.cfg` com
   `config/custom_user_dir_name="AetherfallTests/fauna31-17eaf375"` mora **fora do git**, só nas worktrees
   `.qoder/worktrees/base-31-pasto/` e `.qoder/worktrees/fauna-31/`. O `C:/Aetherfall` e o clone não têm o
   arquivo, e 4.7.2-stable não tem `--user-data-dir` para `--script`. O diretório vem de
   `project.godot:7 config/name="Aetherfall"` — então **todo clone limpo deste repositório escreve no save
   real do dono**. É o **#310**.
3. **O comentário do runner diz o contrário do que o runner faz.**
   [tests/block_physics_test.gd:906](file:///C:/Aetherfall/tests/block_physics_test.gd#L906): *"este runner
   nao escreve arquivo proprio alem do slot do produto"* — a frase lê-se como inocuidade e é justamente a
   confissão de que o slot do produto é escrito. **#312**.

**Não sei se os 5 347 B substituídos eram progresso real do dono ou resíduo de uma corrida anterior**, e não
vou afirmar nenhuma das duas. O que é fato: o arquivo foi substituído às 21:59:08 por uma corrida de teste
desta perna, o conteúdo anterior não existe em `.bak` nenhum, e Windows não foi vasculhado (Volumes de
Sombra / Histórico de Arquivos) porque a regra da casa manda não caçar nos discos dele — se houver
restauração, é palavra e comando dele.

**O que a perna não fez:** o `ponta_*` inteiro correu na primária com o `override.cfg` presente, escrevendo
em `AetherfallTests/fauna31-17eaf375` — os 13 705 B do `:356` são de lá. O dano é do braço do clone.

---

## §15 Furos desta perna, com dono e régua

Índice re-varrido **por ref**, duas varreduras, **142** refs nesta hora. Pelo **verbo**
(`(furo|Furo) #NN\b`) o máximo comitado é **#262**; pelo **número nu** (`#NNN\b`, que é como as folhas 34–36
escrevem) o máximo é **#304** — as faixas **#275–#284** (`feat/flora-quebra-e-manchas-34`), **#285–#294**
(`feat/brisa-e-folha-visivel-35`) e **#295–#304** (`feat/agua-que-reage-ao-ambiente-36`) estão tomadas, e os
`#502`/`#582`/`#583` que a varredura alta devolve são linha de arquivo, não furo — o **#195** com o mesmo
rosto. **#305–#316 devolvem zero hits nas duas formas** — o índice foi re-varrido **depois** de escritas as
duas sondas de asset (§18–§20), que abrem **#315** e **#316**: os números abaixo estão livres nesta hora.

| furo | o que é | dono |
| --- | --- | --- |
| **#305** | linha 1 de todo log da casa tem BOM, então `grep "^WARNING"` conta 15 onde há 16, e `^STAMP` não vê o `head=` — contagens precisam de `utf-8-sig` | a casa, instrumento |
| **#306** | `.tools/w_pouso33.ps1:24-26` monta a linha de `med_run.ps1` com `-Exe -ArgStr -TimeoutSec -Out -WorkDir` e **sem** `-Err`, embora o wrapper tenha o parâmetro (`med_run.ps1:5`) — as **24** corridas das duas baterias nunca arquivam o stderr do engine (o da gate da fauna só existe porque foi captura à parte) | a casa, driver |
| **#307** | os rodapés da fauna não imprimem segundos: [tests/fauna_world_test.gd:1176](file:///C:/Aetherfall/tests/fauna_world_test.gd#L1176) e [tests/fauna_items_test.gd:612](file:///C:/Aetherfall/tests/fauna_items_test.gd#L612) — a última linha não é o contrato da casa | esta perna |
| **#308** | braço com `amostras_totais=0` (fauna 3,7 s, fauna-item 2,1 s, RNG da ponta) imprime `amostras_cegas=0`, que se lê "janela limpa" quando não houve amostra nenhuma | a casa, amostrador |
| **#309** | grepar `.godot/imported/` por nome de **pasta** não prova que o asset foi importado; tem de ser por **basename** do arquivo | a casa |
| **#310** | **clone limpo não isola `user://`** — o `override.cfg` mora fora do git, então o pin escreve no save real do dono (§14) | esta perna + a casa |
| **#311** | `SaveManager.write_slot` não mantém `.bak` — tmp+rename protege de crash, não de sobrescrita | perna de save |
| **#312** | o comentário de `block_physics_test.gd:906` soa a inocuidade e nomeia a escrita no slot do produto | esta perna |
| **#313** | o braço `--import` carrega `runner=tests\smoke_test.gd` no STAMP embora nenhum runner tenha corrido; `import_cold_ponta.log` não tem STAMP nenhum | a casa, driver |
| **#314** | **o STAMP não tem chave de estado do cache de importação**: `src_tree`/`tests_tree` idênticos descreveram dois runtimes diferentes (`tri_em_cena` 0 × 69 324), e o vermelho da régua de 25 ms mora na metade sem assets (§10) | a casa, instrumento |
| **#315** | **a espécie é lista de nome em três lugares e só um falha fechada**: `_kind_ok()` ([src/world/fauna.gd:191](file:///C:/Aetherfall/src/world/fauna.gd#L191), recusa em [:61-62](file:///C:/Aetherfall/src/world/fauna.gd#L61-L62)), `MODELS` ([src/rendering/animal_visual.gd:4-7](file:///C:/Aetherfall/src/rendering/animal_visual.gd#L4-L7), sem `has()`) e os dois `if kind != "rabbit"` ([:27](file:///C:/Aetherfall/src/rendering/animal_visual.gd#L27), [:59](file:///C:/Aetherfall/src/rendering/animal_visual.gd#L59)). Um tipo **novo e rigado** fica procedural para sempre em silêncio; um tipo que chegue ao `:60-61` sem `AnimationPlayer`/`Skeleton3D` no arquivo indexa `[0]` de array vazio; uma rig sem `FrontUpperLeg.L` devolve `_leg_bone = -1` e **nenhum** chamador de `limb_pose()` existe em `src/` (§19) | esta perna abre, a 20 paga |
| **#316** | **um par de logs stdout/stderr da mesma corrida não é antes/depois**: `fauna_assets_02.log` é subconjunto de `fauna_assets_01.log` (59 − 11 = 48 = 12 × 4 blocões de `ERROR:`), os dois mtimes têm **7,7 ms** de diferença e nenhum dos dois carrega STAMP — posição de um bloco `ERROR:` entre duas linhas de stdout **não** atribui a causa ao passo (§19) | a casa, instrumento |

## §16 Cláusula do dono: só visual, só cirúrgico, conferida contra o diff

`git diff --name-only 2cf1fbd 1bd3246 -- src/persistence src/world/aether_field.gd src/world/world_gen.gd
src/world/block_defs.gd src/ai native` devolve **dois** arquivos e nenhum deles é o que a cláusula proíbe:
`src/persistence/tick_journal.gd` (o roster do §13, sem mudança de projeção) e
`src/world/block_defs.gd` (os quatro ids de drop, a partir de 23 — os `9…18` seguem reservados e o `PLANT`
não é gasto). `native/`, `src/ai/`, `world_gen.gd` e `aether_field.gd` estão **vazios** no diff. O lobo mudou
porque precisou de corpo comum com a presa, não porque alguém pediu IA nova — o mandato 2 continua com o
verificador que a 22 escreveu.

## §17 Débito que esta folha deixa escrito

- **#310/#311/#312**: o instrumento de gate desta casa **escreve no save do dono**. Antes de qualquer
  próximo pin, ou o `override.cfg` entra rastreado com um template, ou o `save_game()` do runner de queda
  ganha slot próprio. Esta perna **não** consertou isso em `tests/` porque o conserto é de outra casa e o
  commit seria disfarçado de fauna.
- **#194** continua aproximando: dois `nivel` lidos na mesma árvore a meia hora seguem sendo a régua do
  dreno, e a **18** re-rome o gate contra o `teto_dreno_ms` desta árvore.
- **A porta `colher()`** é a 31 cumprindo o que a 30 deixou: a compradora existe agora, com `colher_fauna: 1`
  na checagem 56.
- **Ave, pato, galinha e urso** continuam não-existindo. O pedido do dono nomeia; a 31 entrega a máquina e o
  censo de mamífero. Fila: **22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 28 → 13**, e a 31 cumpriu a posição dela.

## §18 Licença conferida por byte, com o instrumento dentro da pasta (mandato 8)

`licao_31.sh` é arquivo rastreado desta pasta e **não digita nenhum hash**: o valor esperado é lido da
tabela *"De onde veio a arte"* de [THIRD_PARTY_LICENSES.md](file:///C:/Aetherfall/THIRD_PARTY_LICENSES.md)
(`grep '^| \`assets/animals/'`), e o instrumento compara três grandezas por asset — sha256 do **disco**,
sha256 do **blob do git** em `HEAD:` e o **número de bytes** dos dois lados. O agregado sai relendo as
próprias linhas porque o `while` de um pipe roda em subshell (contador de dentro não sobrevive).

```
LICAO31 head=1bd3246c5d310f00b1fd116101de0b64cc9aa20f
LICAO31 fonte_do_hash_esperado=THIRD_PARTY_LICENSES.md (tabela "De onde veio a arte")
LICAO31 wolf.glb licenca=CC0 esperado=16ac96339d06f7de disco=16ac96339d06f7de git=16ac96339d06f7de
LICAO31 deer.glb licenca=CC0 esperado=3c2df7c13a3d37c8 disco=3c2df7c13a3d37c8 git=3c2df7c13a3d37c8
LICAO31 rabbit.glb licenca=[CC BY 3.0](https://creativecommons.org/licenses/by/3.0/) esperado=f3f1efc3038cfbf9 disco=f3f1efc3038cfbf9 git=f3f1efc3038cfbf9
LICAO31 soma conferidas=3 igual_disco=3 igual_git=3 bytes_batem=3 FALTA=0
```

Os três hashes completos, para quem quiser conferir fora do instrumento:

| asset | licença | bytes | sha256 |
| --- | --- | --- | --- |
| `assets/animals/wolf.glb` | CC0 | 986 712 | `16ac96339d06f7def9af20d5d9b27622d61e53580dab43970c9edb1bffbe8f84` |
| `assets/animals/deer.glb` | CC0 | 1 044 172 | `3c2df7c13a3d37c8660684e46aa1e5a2bf7e91a9b279983921d48bd93d0b67ed` |
| `assets/animals/rabbit.glb` | **CC BY 3.0** | 31 180 | `f3f1efc3038cfbf9cfb703367a9991ad21d0819d4a9b7a83abe1691c316ae96b` |

Duas consequências que só a leitura do diff diz. (1) **O coelho não é CC0.** É o único asset deste
repositório que exige atribuição visível, e a linha da licença no `THIRD_PARTY_LICENSES.md` é o que a
carrega; como **não existe `export_presets.cfg`** em lugar nenhum do repo (`git ls-files | grep -c
export_presets` = 0), não há campo de export para pô-la — a atribuição mora no arquivo de licença rastreado
e no `README.md`, e é lá que a próxima perna que empacotar o jogo tem de levá-la. (2) **Nada do Veloren
entra aqui**: os três arquivos vêm do pacote nomeado na própria tabela, com o hash conferido contra o blob
comitado, e o veto de 2026-11-18 continua de pé.

## §19 A testemunha de asset dentro do engine — e o que 12 blocões de `ERROR:` não provam

`fauna_assets_probe.gd` (cópia rastreada **desta pasta**) monta um `AnimalVisual` por espécie, com o mesmo
`dims` que o jogo usa, e imprime as grandezas que nenhuma régua de `src/` expõe. O rodapé da corrida em
stdout puro:

```
USER_DATA=C:/Users/dougl/AppData/Roaming/AetherfallTests/fauna31-17eaf375
MODEL kind=wolf tris=1962 source=[P: (-0.5326, -0.010203, -2.561191), S: (1.0652, 2.681013, 5.553089)] fitted=[P: (-0.129479, 0.0, -0.675), S: (0.258959, 0.651776, 1.35)]
CLIPS kind=wolf bones=51 leg=18 clips=[...24 nomes, 12 prefixados "AnimalArmature|"]
ANIM kind=wolf limb_delta=0.005304 clip=Walk
MODEL kind=rabbit tris=1000 source=[P: (-161.716, -318.438, -285.608), S: (323.432, 587.621, 680.811)] fitted=[P: (-0.130644, 0.0, -0.275), S: (0.261288, 0.474715, 0.55)]
MODEL kind=deer tris=3667 source=[P: (-1.309842, 0.009703, -3.035868), S: (2.703926, 5.452991, 4.837487)] fitted=[P: (-0.321398, 0.0, -0.575), S: (0.642795, 1.296322, 1.15)]
CLIPS kind=deer bones=38 leg=10 clips=[...26 nomes, 13 prefixados...]
ANIM kind=deer limb_delta=0.004734 clip=Walk
ASSETS_COMPLETE
```

Quatro coisas isso fecha com número, e uma abre.

- **A escala existe e é lida.** O `source` do coelho tem `S: (323.4, 587.6, 680.8)` — **metros** de caixa
  crua, e o `fitted` devolve `S: (0.261, 0.475, 0.55)`: o `_ajustar()` do desenhador converteu um modelo
  de meia tonelada de aresta num bicho de 55 cm. É a mesma face do **#271** da perna 33, agora medida na
  fauna: sem o ajuste, o coelho taparia o vale.
- **A animação move osso.** `limb_delta` **0,005304** rad (lobo, `clip=Walk`) e **0,004734** (veado,
  `clip=Walk`), lidos de `limb_pose()` antes/depois de um `animate(1.0, 0,25, true)` — logo a rig toca o
  osso da perna e o `assigned_animation` é o clipe pedido.
- **O osso da perna é achado de verdade:** `leg=18` sobre `bones=51` no lobo e `leg=10` sobre `bones=38` no
  veado (`find_bone("FrontUpperLeg.L")`).
- **Não há CLIPS/ANIM do coelho porque não há o que ler** — o `if kind != "rabbit"` do próprio probe espelha
  o da produção (§20), e a ausência é fato do arquivo, não recusa do instrumento.
- **`SCRIPT ERROR` = 0 e `ASSETS_COMPLETE` presente nos dois logs**, então a guarda de `USER_DATA=` casou e
  o `quit(failed)` saiu **0**. A linha `USER_DATA=` é a mesma face do **#310** lida ao contrário: aqui ela
  **prova** o isolamento, porque o probe correu na primária com o `override.cfg` presente.

**Os 12 blocões.** `fauna_assets_01.log` é a mesma corrida com stderr mesclado e tem **59** linhas contra as
**11** do `02`: `59 − 11 = 48 = 12 × 4`, e os 48 são exatamente **12** blocos de

```
ERROR: Parameter "material" is null.
at: material_get_instance_shader_parameters (servers/rendering/dummy/storage/material_storage.cpp:264)
GDScript backtrace (most recent call first):
   [0] _run (res://.tools/fauna_assets_probe.gd:25)
```

**Doze `ERROR:`, zero `SCRIPT ERROR`.** As duas leituras que este bloco exige, e nenhuma delas é
adjetivo:

1. **A explicação fácil é falsa.** "O `.glb` vem sem material" morre no censo do arquivo:
   `materials=4 primitives=4 primit_sem_material=0` (lobo), `4/4/0` (coelho), `6/6/0` (veado). Todo
   primitivo aponta um material. Os blocões são o `material_storage` do **renderizador dummy** — a linha
   `servers/rendering/dummy/...` é a testemunha do modo, não do asset.
2. **A contagem não fecha com nada que eu possa nomear.** Caem **3** no lobo, **4** no coelho, **5** no
   veado; os materiais são **4/4/6**. Nenhuma das duas relações é 1:1 e eu **não** publico mecanismo. O que
   a posição das linhas *sugere* (3 antes do `MODEL kind=rabbit`, 4 antes do `MODEL kind=deer`) é lido de um
   arquivo com os dois fluxos mesclados, e fluxo não tem sincronia com stdout — é o **#316**, e por isso o
   único entalhamento que a folha aceita é o do `backtrace` (todos os doze citam a linha **25** do probe,
   que na cópia rastreada é `visual.free()`), não o da interlelação.
3. **O `.tools/` original não existe mais** — `md5sum .tools/fauna_assets_probe.gd` falha hoje. O log cita um
   caminho que não está no git; a única testemunha do código corrido é a cópia desta pasta, que é exatamente
   o que o **#243** manda fazer. Nenhum número muda por causa disso, e nenhum se publica sem ela.

## §20 O que o arquivo diz da rig — e o **#315** que a produção não lê

`glb_rig_31.py` abre o chunk JSON do `.glb` (header de 12 B + chunk header; o JSON é o chunk `0x4E4F534A`) e
lê `skins`, `animations`, `nodes`, `meshes`, `materials` **sem engine e sem cache de importação**. A corrida
desta passada está arquivada em `glb_rig_31.log`, na mesma pasta, e é ela que sustenta a linha do
[README.md](../../../README.md) sobre os três `.glb` de `assets/animals/`:

```
GLBRIG31 kind=wolf   nodes=70 meshes=1 skins=1 joints=51 animations=24 rigado=1
GLBRIG31 kind=wolf   materials=4 primitives=4 primit_sem_material=0
GLBRIG31 kind=wolf   clips_no_arquivo=24 clips_unicos_sem_armature=12
GLBRIG31 kind=rabbit nodes=1  meshes=1 skins=0 joints=0  animations=0  rigado=0
GLBRIG31 kind=rabbit materials=4 primitives=4 primit_sem_material=0
GLBRIG31 kind=rabbit clips=(nenhum)
GLBRIG31 kind=deer   nodes=56 meshes=2 skins=1 joints=38 animations=26 rigado=1
GLBRIG31 kind=deer   materials=6 primitives=6 primit_sem_material=0
GLBRIG31 kind=deer   clips_no_arquivo=26 clips_unicos_sem_armature=13
GLBRIG31 soma rigados=2 crus=1
```

O instrumento do arquivo e o do engine batem em três grandezas, e isso é o que dá valor à leitura cruzada:
`joints=51` ↔ `bones=51`, `joints=38` ↔ `bones=38`, `animations=24`/`26` ↔ os 24/26 nomes da lista `clips=`
do `get_animation_list()`. O par `clips_no_arquivo` / `clips_unicos_sem_armature` existe porque o arquivo tem
**24** animações e o engine mostra **24 nomes**, **12** deles prefixados por `AnimalArmature|`: são o mesmo
clipe com dois nomes, e uma folha que publicasse só um dos contadores estaria errada pela metade. Bytes e
prefixos de sha dos três arquivos são **idênticos** aos do `licao_31.log` (§18) — dois instrumentos, lidos na
hora desta passada, mesmos bytes.

**A premissa "o coelho é procedural" é verdadeira, e não é por causa do código.** `rabbit.glb` tem
`skins=0 joints=0 animations=0`: não há rig no arquivo, então o `if kind != "rabbit"` de
[src/rendering/animal_visual.gd:27](file:///C:/Aetherfall/src/rendering/animal_visual.gd#L27)
e [:59](file:///C:/Aetherfall/src/rendering/animal_visual.gd#L59) descreve um fato deste `.glb`. O defeito é
outro, e é o **#315**: **a decisão está em três listas de nome que precisam andar juntas, e só uma delas
falha fechada.**

| onde | o que faz | se a espécie nova chegar |
| --- | --- | --- |
| `_kind_ok()` ([src/world/fauna.gd:191](file:///C:/Aetherfall/src/world/fauna.gd#L191), recusa em [:61-62](file:///C:/Aetherfall/src/world/fauna.gd#L61-L62)) | whitelist de espécie no spawn | **recusa** — falha fechada, com `_refuse("species")` contado |
| `MODELS` ([src/rendering/animal_visual.gd:4-7](file:///C:/Aetherfall/src/rendering/animal_visual.gd#L4-L7)) | `preload` por chave, **sem** `has()` | `null` → `instantiate()` em null no `:25` — `SCRIPT ERROR` em produção |
| os dois `if kind != "rabbit"` ([:27](file:///C:/Aetherfall/src/rendering/animal_visual.gd#L27), [:59](file:///C:/Aetherfall/src/rendering/animal_visual.gd#L59)) | decide se o corpo gira e se a animação é pilotada | espécie **rigada** fica procedural **para sempre, em silêncio** |

Mais dois entalhes da mesma raiz, lidos no arquivo e não na intenção: um tipo que passe pelos dois guards e
não tenha `AnimationPlayer`/`Skeleton3D` no `.glb` indexa `[0]` de array vazio em
`:60-61`; e uma rig sem `FrontUpperLeg.L` devolve `_leg_bone = -1`
([:18](file:///C:/Aetherfall/src/rendering/animal_visual.gd#L18), procurado em
[:62](file:///C:/Aetherfall/src/rendering/animal_visual.gd#L62)) sem nenhuma reclamação. **Latente, não
vivo**: nenhum chamador de `limb_pose()` existe em `src/` — o único leitor do repositório é
[tests/smoke_test.gd:310](file:///C:/Aetherfall/tests/smoke_test.gd#L310), então o `-1` não derruba nada na
partida do dono e **nenhum número publicado muda** com este furo. Dono: a **20** o paga, porque ela é quem
vai pôr espécie nova no mundo; a 31 abre e escreve a régua — **a decisão tem de vir da estrutura do
`PackedScene` (existe `Skeleton3D`? existe `AnimationPlayer`? existe o osso?) e não do nome da espécie**, e o
`MODELS` precisa de `has()` com recusa contada.

