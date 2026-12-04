# Aetherfall — instruções de trabalho (obrigatórias)

Contrato de colaboração deste repositório: **como** se muda o código daqui. O **que** falta
mudar — furos, gates, débitos e o que foi medido — está em
[`docs/melhorias-status.md`](docs/melhorias-status.md). São duas metades da mesma cobrança:
o arquivo de status audita cada promessa contra o código e contra o log e devolve um veredito;
este documento pega o veredito e o trata como regra de comportamento. Nada aqui manda fazer
o que o status marca como peça inexistente.

Motor Godot 4.7.2-stable com Vulkan Forward+ (`config/features` em
[project.godot:10](project.godot#L10)), GDScript tipado, sem C# e sem addons. Código MIT
([LICENSE](LICENSE)); modelos e packs em [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).
Repositório: <https://github.com/DouglasGDev/aetherfall>.

## Os três mandatos, e o que cada um responde

| Você quer saber | Onde está |
| --- | --- |
| O que o projeto promete × o que `src/` faz hoje | [`docs/melhorias-status.md`](docs/melhorias-status.md), "Os prompts × o código" |
| Feito nesta rodada, em andamento, fila, backlog e débitos | idem, seções seguintes |
| Que corrida sustenta cada número publicado | idem, "Notas de medição" |
| Como conduzir a mudança: escopo, atomicidade, branches, medição, comentário | este arquivo |
| Custo de uma mudança: budget, alocação, LOD, o que cresce sem justificativa | este arquivo, "Disciplina de otimização", e a terceira tabela do status |
| O que é cada fase e qual é o gate dela | [docs/design/08](docs/design/08-roadmap-risks-licensing.md) |
| O que é meta de design e o que é código que existe | [docs/design/README.md](docs/design/README.md), legenda `[TARGET]`/`[MEASURED]`/`[DECIDED]`/`[OPEN]` |

## Princípios invioláveis e onde cada um já está seguro

1. **Nada simulado.** Nenhum resultado inventado, placeholder bonito ou fallback que finja
   sucesso. *Seguro por:* cada número publicado aponta um `.log` de uma corrida real, inclusive
   as que não sustentam a tese, na tabela de medição do status. *Cobrança operacional:* um
   `SCRIPT ERROR` dentro de um passo de teste derruba checagens em silêncio — medido, quatro
   corridas que deram 215 checagens em vez de 219 sem nenhum vermelho. A contagem se confere
   antes de qualquer lote, não depois.
2. **A mente propõe, as regras dispõem.** LLM/oráculo nunca decide movimento, dano, posição ou
   estado de mundo. *Seguro por construção hoje:* a única saída de `MindOracle` que chega a quem
   age é o dicionário `_narrations` ([mind_oracle.gd:86](src/ai/mind_oracle.gd#L86), gravado em
   [:196](src/ai/mind_oracle.gd#L196)), lido por `narration_of()`
   ([:164-165](src/ai/mind_oracle.gd#L164-L165)) e entregue só ao HUD
   ([main.gd:252](src/main.gd#L252) → [hud.gd:298-299](src/ui/hud.gd#L298-L299)). O dono do pack
   lê um campo do oráculo — `last_reason` na linha de status do F3
   ([af_mind_runtime.gd:85-86](src/ai/af_mind_runtime.gd#L85-L86), entregue por
   `llm_status_provider` em [main.gd:355](src/main.gd#L355)) — leitura, nenhuma escrita. Não
   existe caminho do oráculo para `Mind`, `Wolf` ou `VoxelWorld`; a decisão
   vem de BT + utilidade
   ([wolf.gd:422-450](src/entities/wolf.gd#L422-L450), [:824-826](src/entities/wolf.gd#L824-L826),
   `src/ai/utility_scorer.gd`).
   *Fica faltando:* é verdade por ausência de ligação, não por verifier. Quando o oráculo
   começar a sugerir algo, a sugestão entra como crença em quarentena (§04), nunca como
   intenção já escrita no corpo.
3. **Determinismo e medição primeiro.** Todo número citado vem de execução real, de preferência
   headless. *Estado honesto:* a geração é determinística (seed única
   [`SEED := 20261116`](tests/smoke_test.gd#L10), o mesmo mundo construído duas vezes devolve as
   mesmas 16 colunas de relevo) e a **simulação ao vivo não é** — `hp` final, Éter e pior passo
   mudaram nas corridas históricas da mesma árvore. O item 1 agora tem o primitivo
   `TickJournal`: SHA256 de uma **projeção mínima**, não hash completo nem replay
   ([tick_journal.gd:16-44](src/persistence/tick_journal.gd#L16-L44)). Inclui
   `FORMAT_VERSION = 1`, seed real (`world.gen.world_seed`), `GEN_VERSION`, tick, dimensões do
   mundo e do Éter (com tamanho de célula e canais), edições ordenadas XYZ com id de bloco,
   animais vivos ordenados por `identity` (o roster é `Array[AnimalBase]`, lido por
   `animals_roster()`) com `mind.identity`, `mind.kind`, `intent` e
   crenças ordenadas por chave (`key/confidence/source`). O SHA256 recebe esses metadados
   via `var_to_bytes` seguidos de todos os bytes Float32 de `_cur`
   ([aether_field.gd:232-234](src/world/aether_field.gd#L232-L234)), sem o corte do save.
   **Não inclui** jogador, corpos, RNG, episódios, relações, timers ou comandos; não torna a
   simulação determinística. `main.state_hash()` expõe a consulta
   ([main.gd:1452-1453](src/main.gd#L1452-L1453)); o acesso ao estado autoritativo permanece aberto.
   O contrato foi exercitado em headless antes do refinamento dos rastros; resultados
   históricos locais e fontes medidas estão nas [notas do status](docs/melhorias-status.md#notas-de-medição).
   O candidato final com o lobo refinado também foi importado sem cache e validado;
   fontes e corridas estão nas [notas de rastros](docs/melhorias-status.md#rastros-e-reações--publicado-em-a8967e0).
   Essa árvore de alterações é o commit `a8967e0`, publicado e conferido por
   `git ls-remote --heads origin` em `42799fa`. O clone limpo dele foi reimportado sem cache e
   re-medido: 232 checagens / 0 falhas / 33,7 s, exit 0. Nenhum gate de fase se fecha com isso.
4. **Gates são sagrados.** Nenhuma fase termina por calendário; termina por comando headless +
   critério numérico + documento derivado do código. *Estado medido:* **nenhum gate fechado**, o
   slice jogável está **antes** de P1 ([docs/design/08](docs/design/08-roadmap-risks-licensing.md)).
   "Estamos em P0/P1" descreve o que existe, não uma fase encerrada. Gate travado = a próxima não
   começa; a exceção se registra **antes** de escrever o código, nunca na justificativa do commit.
5. **Observabilidade é requisito, não luxo.** *Seguro por:* o overlay de debug (F3 em
   [input_actions.gd:33](src/input/input_actions.gd#L33), corpo em
   [hud.gd:253-303](src/ui/hud.gd#L253-L303)) mostra tick, `worst_step_ms`, ticks perdidos,
   total por canal do Éter e uma linha por lobo com a narrativa do oráculo. *Falta para P1:*
   `MindsInspector` não existe. O custo de BT sai no F3 (`tree_stats()`,
   [wolf.gd:1372-1373](src/entities/wolf.gd#L1372-L1373)); agora há também colheita headless
   estreita de `sim_step` integral e `_guard.last_us`/`trips`, um lobo por cenário
   ([aether_reactions_test.gd:452-462](tests/aether_reactions_test.gd#L452-L462),
   [:2009-2019](tests/aether_reactions_test.gd#L2009-L2019)). O guard mede só BT, sem
   percepção/utilidade ([wolf.gd:919-923](src/entities/wolf.gd#L919-L923)); isso não mede
   o HOT agregado dos cinco lobos nem fecha P1.
6. **Mudanças pequenas e atômicas.** Um assunto por commit e suíte verde entre eles, com a
   medição de cada um no próprio commit. O corte da revisão do golpe é o exemplo: o conserto do passo
   de golpe e a publicação do número do clone limpo são dois commits porque cada um tem uma
   corrida que lhe responde.
7. **Comentário explica o porquê, em português.** Nunca narrar o óbvio do código. Modelos
   reais: [smoke_test.gd:527-537](tests/smoke_test.gd#L527-L537) (por que o teste dá o `dt` e os
   passos ele mesmo) e o `GEN_VERSION` [world_gen.gd:26](src/world/world_gen.gd#L26), que faz o
   save velho ser recusado com mensagem em vez de lido torto
   ([main.gd:1198-1200](src/main.gd#L1198-L1200)).
8. **Zero derivação GPL do Veloren.** Inspiração de idéias e sistemas é permitida; código e
   asset, não. *Verificado por ausência:* nenhum `.rs` e nenhum `.ron` no repositório;
   [docs/design/09](docs/design/09-veloren-mechanics-adaptation.md) separa o que veio de lá como
   idéia, o que existe em código e o que foi rejeitado. *O veto cobre áudio, e isso foi chegado
   em 2026-11-18:* o Veloren tem `assets/voxygen/audio/{sfx,ambience,soundtrack}` — **645 arquivos
   de áudio, 312,35 MB** na árvore recursiva da API de objetos do Git, mais os manifests `sfx.ron`,
   `ambience.ron`, `soundtrack.ron`. O repositório deles tem **um único `LICENSE` na raiz, GPL-3.0**
   (a FAQ do README: "we decided to license it under the GNU General Public License v3.0"), e nesses
   651 blobs de áudio não há nenhum arquivo de licença ou atribuição por pasta — os únicos 6 blobs
   não-áudio são os `.ron`. O `CONTRIBUTING.md` deles reforça: conteúdo de terceiro só entra se for
   distribuível **sob a licença deles**. Então nenhum `.ogg` do Veloren vem para cá, e "pegar o som
   do Veloren" continua sendo derivação GPL. O que se aproveita é a estrutura: categorias de sfx,
   passos por material, ambiência por bioma, trilha com transição. Som do jogo vem de domínio
   público (CC0) já dentro do repositório: 51 arquivos em `assets/audio/`, com origem e
   SHA-256 por arquivo em [docs/audio-provenance.md](docs/audio-provenance.md) e
   [docs/audio-sha256.txt](docs/audio-sha256.txt), e o ganho medido em `assets/audio/levels.json`.

## Disciplina de otimização e controle de crescimento

O terceiro mandato não pede otimização nova: pede que nenhuma mudança entre sem responder
o custo dela. Ele é aplicável porque o projeto **já** tem instrumento — e tem, com nomes:

**As duas cadências.** O jogador local roda por *frame de física*
([main.gd:372-378](src/main.gd#L372-L378) → `update_local`): lavra e colocação escrevem
voxels fora do tick ([player.gd:737](src/entities/player.gd#L737),
[:763](src/entities/player.gd#L763)) e seus sinais também imprimem no Éter
([main.gd:1072-1077](src/main.gd#L1072-L1077)). O lobo não é só 20 Hz:
`wolf._physics_process` locomove o corpo e reduz timers de cadáver, atordoamento e desvio
por frame ([wolf.gd:1203-1259](src/entities/wolf.gd#L1203-L1259)). Decisão de IA, difusão,
recolha de cadáveres e respawns são agendados pelo tick de 20 Hz, com cadências próprias
([main.gd:381-446](src/main.gd#L381-L446), [sim_clock.gd:5-7](src/core/sim_clock.gd#L5-L7)).
`begin_step`/`end_step` cronometra esse passo em microsegundos
([main.gd:376-378](src/main.gd#L376-L378), [sim_clock.gd:32-39](src/core/sim_clock.gd#L32-L39)),
incluindo o journal ativo. Regra de bolso: o que você coloca em `_sim_tick` divide 50 ms
com 5 lobos; o que coloca em `_physics_process` divide o frame com a renderização.

**Journal sob demanda, não gravação automática.** A CLI lê, após `--`,
`--tick-journal=path` ([main.gd:1550-1556](src/main.gd#L1550-L1556)). `start()` recusa caminho
existente: cada corrida exige arquivo novo explícito, sem reabrir histórico nem criar
arquivos automaticamente entre sessões ([tick_journal.gd:47-62](src/persistence/tick_journal.gd#L47-L62)).
`record()` acrescenta JSONL `[tick,hash]` com `flush` por linha; recusa tick negativo e,
após o primeiro registro, duplicata, regressão ou salto (exige `last_tick + 1`)
([tick_journal.gd:69-87](src/persistence/tick_journal.gd#L69-L87)). A chamada ocorre após
`clock.tick += 1`, **dentro** do cronômetro da simulação
([main.gd:440-446](src/main.gd#L440-L446)); sem o modo, o tick só consulta `active()`.
O load válido encerra o arquivo antes de restaurar o mundo
([main.gd:1201-1203](src/main.gd#L1201-L1203)); sair da cena também o fecha
([main.gd:1599-1600](src/main.gd#L1599-L1600)). O arquivo cresce apenas enquanto a gravação
explícita estiver ativa; não é journal de comandos nem mecanismo de replay.

**Orçamentos que já são código**, não intenção (regra 7):

| Orçamento | Valor hoje | Onde |
| --- | --- | --- |
| Passo de simulação | 50 ms (20 Hz), teto de 5 passos por frame; o que estourar vira `dropped_ticks` à vista | [sim_clock.gd:5-7](src/core/sim_clock.gd#L5-L7), [:19-29](src/core/sim_clock.gd#L19-L29) |
| Árvore de decisão, por lobo | 400 µs no `SubtreeGuard` (a default da classe é 250 µs); só BT, não percepção/utilidade | [bt_tree.gd:117-137](src/ai/behavior/bt_tree.gd#L117-L137), [wolf.gd:452-453](src/entities/wolf.gd#L452-L453) |
| Malha | **contagem e tempo, desde o pouso da perna 24** (merge `7b8924f`): o teto de 2 chunks por frame continua em `main.gd:28`, e o de **8 000 µs** é perguntado em **duas unidades** do laço — antes de um chunk entrar **e** antes de cada nível — com o chunk fatiado e devolvido à fila. O `192,20 ms` de pior quadro e o `52–78 ms` por chunk eram `[MEASURED]` de `8a53b56`; re-medido em `95d519a`, um chunk único com fila vazia custa **45,04 – 152,74 ms** (128 de 128 acima da janela de 33,3 ms) contra o piso de instrumento de **6,06 ms**. Medido na árvore do pouso: `frame_ms` do lote **10,00** (clone limpo **8,05**) contra os **144,35 ms** do vermelho `c86f1a0`, `worst_frame_ms` do dreno **15,76 / 15,70** com a janela de travada de **33,30 ms** intacta, e o preço em fila — `esper_max_frames` **24–27/64** contra **2/64** na base, `mesh_ms` +8 %, span +28 %, com corpo do mundo e triângulos idênticos nos três braços. O **#41** fecha com o pouso; o **#62** (a composta mudou de grandeza, o teto herdado não) fica aberto | [main.gd:28](src/main.gd#L28), usado em [:450](src/main.gd#L450); o teto de tempo em [voxel_world.gd:55](src/world/voxel_world.gd#L55) e as duas guardas em [:797](src/world/voxel_world.gd#L797) e [:812](src/world/voxel_world.gd#L812), corpo do `process()` em [:784-835](src/world/voxel_world.gd#L784-L835) |
| Escoamento e nivelamento da água | **desde o pouso da perna 29** (merge `a9d6c62`): **24 escritas** de célula e **16 colunas** por passo de 20 Hz, fila de **2 048 colunas**, nível em **32 subníveis** por célula (`QUARTERS 4 × SUB 8`) — o subnível é o que paga a lâmina contínua sem a malharia pagar nada novo. Medido no gate da água, nas duas árvores: `orcamento_do_nivelamento worst_writes=12 teto_escritas=24 worst_cols=16 teto_colunas=16` é a **mesma linha** na mergida e no clone limpo, e `escoamento_paga_o_orcamento` sai `worst_frame_ms=17,14 teto_dreno_ms=21,39 nivel=9,55` na mergida contra `17,20 / 21,21 / 9,48` no pin — os dois com `janela_hitch=33.30` intacta. Na suíte, `nenhum tick perdido no teste inteiro perdidos=0  pior passo=17.01 ms` | [water_sim.gd:83](src/world/water_sim.gd#L83) (`FLOW_PER_TICK`), [:87](src/world/water_sim.gd#L87) (`MAX_COLS_PER_TICK`), [:94](src/world/water_sim.gd#L94)/[:112](src/world/water_sim.gd#L112) (`SUB`, `LEVEL_SUBS`), pisado em [main.gd:397](src/main.gd#L397) e [:1430](src/main.gd#L1430), publicado em [main.gd:1479](src/main.gd#L1479) |
| Aeração da cascata | teto **255** por coluna, **+64** por bloco descido, **+48** por degrau de leito, **−8** por passo de 20 Hz ⇒ **1,6 s** para uma coluna saturada esvair. Reenvio do campo só com versão nova do sim | [water_sim.gd:143-146](src/world/water_sim.gd#L143-L146), lido na suíte de água por `aer_max_sem_fantasma` (`max_live=144`) e `aer_nao_reenvia_sem_versao` (`envios=2->2`) |
| Vegetação viva | **desde o pouso da perna 30** (merge `7df37d5`): **96 colunas** amostradas e **12 mudanças** escritas por passo de 20 Hz, fila de **1 024** distúrbios, lista de suja de **4 096**, boot de **2 500** plantas sobre **8 192** varridas, re-sincronização em fatias de **2 048** colunas por quadro. **A população deixou de ser um número herdado e passou a ser dez tetos, um por espécie, derivados da regra que planta**: `TETOS = [900, 328, 960, 2116, 160, 64, 12, 184, 52, 968]` = **5 744** vagas, cada teto sendo o censo do `_recusa_motivo()` da própria espécie × 1,05 arredondado em múltiplos de 4 — o **4 096** da 30 era teto único e a checagem o media como excesso (`alem_teto=87`, o **#268 (a)**). Medido na checagem `instancias tem teto por especie`, **a mesma linha** na ponta `bcf406b` e no clone limpo de `dd33348`: `pools=10 tetos=[capim=900 … nenufar=968] distintos=10 com_4096=0 const_velha=0 soma=5744/5744/5744 colunas=16384 cabem=10/10 capacidade_iguala_teto=10/10 alem_teto=0`, com o portador conferido espécie a espécie (`musso=2014/2116`, `nenufar=921/968`, `apertada=0 solta=0 sem_portador=0`) e a contagem em cena (`instancias tem teto e numero … instancias=1645/1645 escritos=1669 alem_teto=0`). O preço do passo sai **re-medido** pelo gate das 39 em `pior_us=7290 / 7661` com `us_por_quadro=645,6 / 675,1` (ponta / clone) contra a janela de **33 300 µs** — `janela_us` colhido e **não** asserido, porque o **#20** da casa ainda não tem o piso do harness nesta árvore; os `5 806 – 10 137 µs` das três janelas da 30/30b ficam como histórico daquela árvore. **Desde o pouso da 30b** (merge `4f11241`) a capacidade **nasce** no teto uma vez e **nunca é reescrita**: escrever `instance_count` é um `resize()` que zero-preenche e descarta os transform já gravados (medido em `.tools/_mm_headless_probe.gd`), então o que varia por quadro é `visible_instance_count`, escrito **depois** dos transform. Os ponteiros daquela perna (`:153`, `:284`, `:286`, `:157`) envelheceram com os **+689/−190** da 33 e foram re-derivados contra `dd33348`: a capacidade nasce em [:339](src/rendering/vegetation_fx.gd#L339) (= `TETOS[k]`, a constante em [:96](src/rendering/vegetation_fx.gd#L96)), o estado de boot é `0` em [:343](src/rendering/vegetation_fx.gd#L343), o `visible` sai em [:473](src/rendering/vegetation_fx.gd#L473) e a guarda de derivação em [:475](src/rendering/vegetation_fx.gd#L475). Preço fixo e **medido**, não declarado: 5 744 × (48 + 16) B = **359 KiB** CPU-side, uma vez — `canal custom paga RAM vagas=5744 bytes_por_vaga=64 (48+16) ram_kib=359 derivado=359 delta=0 sem_custom=269 preco_custom=90 pools=10`, a mesma linha nas duas mesas. Os **786 KiB** que a 30 publicavam eram aritmética errada (4 × 4 096 × 48 B = **768 KiB**), o **#248**, e o número desta linha é o da sonda. O gate passou de 20 para **21** checagens com `quadro de realocacao reescreve o pool`, que no vermelho do `15017ab` imprime `realocacoes=160 riscados=111319` e no verde das duas baterias `realocacoes=0 riscados=0 reescritos=0`; a cadeia do censo é **21 → 22 → 23 → 24 → 36 → 39 → 47 → 48** ([tests/vegetation_world_test.gd:305](tests/vegetation_world_test.gd#L305)), o **47** sendo as oito do §10 da pauta 34 e o **48** a checagem da 38; verde na árvore da 38 com `48 checagens 0 falhas 41/41 testes concluidos 39,235 s`, com os dois mutantes fechando `48 checagens 3 falhas 39/41`. A régua que atende "cada quadrado tem uma" é **limiar de ruído com banda por bioma**, não contagem: `COBERTURA_LAD=16` / `COBERTURA_SAL=21` com o limiar por espécie `[0,45,0,55,40,0,0,0,0,0,0]` derrubaram `colunas_com_alguma` de **9 550 (58,29 %)** para **3 518 (21,47 %)**, o boot plantando **1 619 (9,88 %)**, e `COBERTURA_GELO=30` apertou o bioma 0 (varrido 40→22, a curva `326-245-169-101-47`). O **60** que a 33 punha na última casa do limiar saiu na 34: a queixa "tem muita vitória-régia na água" passou a ter régua **por corpo de água** (`NENUFAR_CORPO_PCT=20` / `NENUFAR_CORPO_MIN=10`, recusa `REC_NENUFAR_CORPO`), porque dez folhas numa poça e a poça do lado vazia é sorteio, não natureza — e **corpo macio** (`ALTURA_FISICA`) só existe em planta **terrestre**: hoje apenas a taipa, 2,00 m, porque o dono mandou tirar o junco ("planta aquatica, nem deixe com colisao, isso serve mais pra terrestre") e a checagem `planta da agua nao freia` segura os dois lados com a taipa seca como controle | [vegetation.gd:107](src/world/vegetation.gd#L107) (`AMOSTRAS_POR_PASSO`), [:112](src/world/vegetation.gd#L112) (`MUDANCAS_POR_PASSO`), [:117](src/world/vegetation.gd#L117) (`DISTURBIOS_MAX`), [:122](src/world/vegetation.gd#L122) (`SUJO_MAX`), [:134-135](src/world/vegetation.gd#L134-L135) (`BOOT_VARRIDURAS`, `BOOT_PLANTAS`), [:252](src/world/vegetation.gd#L252) (`JUNCO_LAMINA_MAX`), [:289-292](src/world/vegetation.gd#L289-L292) (`COBERTURA_LAD`, `COBERTURA_SAL`, `COBERTURA_GELO`), [:300-301](src/world/vegetation.gd#L300-L301) (`NENUFAR_CORPO_PCT`, `NENUFAR_CORPO_MIN`), [:558](src/world/vegetation.gd#L558) (`ALTURA_FISICA`) com a consulta em [:1758](src/world/vegetation.gd#L1758) (`ocupa_a_caixa`), pisado em [main.gd:410](src/main.gd#L410), publicado em [main.gd:1522-1529](src/main.gd#L1522-L1529) e [:1604](src/main.gd#L1604); [vegetation_fx.gd:96](src/rendering/vegetation_fx.gd#L96) (`TETOS`), [:100-101](src/rendering/vegetation_fx.gd#L100-L101) (`BYTES_TRANSFORME`, `BYTES_CUSTOM`), [:105](src/rendering/vegetation_fx.gd#L105) (`RESYNC_FATIA`), [:115-116](src/rendering/vegetation_fx.gd#L115-L116) (`VENTO`, `FASES_VENTO`) |
| Difusão do Éter | 4 passadas por segundo, não 20 | [main.gd:27](src/main.gd#L27), [:409](src/main.gd#L409) |
| Recolha de cadáver, visão do Éter | 1 s e 0,25 s | [main.gd:31](src/main.gd#L31), [:29](src/main.gd#L29) |

**O que doeu nas corridas históricas, antes do journal** (regra 2): o boot, não o tick.
Geração de 936 a 962 ms e
malharia de 4.640 a 4.886 ms com a janela congelada (`.tools/suite_fix1.log` …
`suite_fix4.log`; no clone limpo, 941 ms e 4.668 ms). O passo mais caro das cinco corridas
ficou entre 7,56 e 11,21 ms dos 50 ms disponíveis, com `dropped_ticks = 0` em todas. Quem
propuser otimizar o hot path de simulação começa a conversa por esse número — e a
conversa sobre boot já aconteceu uma vez com número na mesa: os ~16 s originais caíram para
~7,5 s quando o mesher passou a ler uma cópia linear do mundo em vez do dicionário de
chunks (README, seção "Limites conhecidos (medidos nesta máquina)").

**Alocação no caminho quente existe e não é medida** — é débito, não tarefa de otimização
ainda (regras 5 e 1, nesta ordem):

- o blackboard do BT é um `Dictionary` novo por lobo por tick
  ([wolf.gd:911](src/entities/wolf.gd#L911)): com a matilha inteira viva, 5 × 20 = 100
  dicionários por segundo (o `sim_step` retorna cedo em cadáver, então o número é teto
  derivado do código, não medição de alocação);
- a difusão aloca um `PackedInt32Array` por canal por passada
  ([aether_field.gd:122](src/world/aether_field.gd#L122)): 3 a cada 0,25 s;
- a conta das árvores (5 × 400 µs = 2 ms) cabe no teto de 2,5 ms que o gate de P1 ainda
  escreve como `[TARGET]` — e nenhum log mostra a soma real.

Essas alocações ainda não têm medição própria: os monitores do engine lidos são
`TIME_PROCESS` e `TIME_PHYSICS_PROCESS`, só no overlay F3
([hud.gd:258-259](src/ui/hud.gd#L258-L259)). Em headless, a suíte colhe o pior passo
(`worst_sim_ms`, vindo de `clock.worst_step_ms`) e `dropped_ticks` pelo `diagnostics()`
([main.gd:1446-1503](src/main.gd#L1446-L1503)). A colheita estreita de reações já separa
`sim_step` integral de BT, mas não mede alocações nem o HOT agregado dos cinco lobos.
Então o primeiro passo de qualquer otimização é a colheita, não o corte.

**Leitor de rastros: custo do scan medido por ablação; alocação continua sem medição.** Cada
scan percorre `7 × 7` células na camada Y do lobo: **49 × 3 leituras** `sample_cell`
(BLOOD/WORK/FEAR) por lobo, com seleção por `BLOOD + 0,35 × WORK`
([wolf.gd:960-1000](src/entities/wolf.gd#L960-L1000)). Se nenhuma célula da camada própria passa
de `SCENT_MIN`, o mesmo quadrado se repete na camada de cima e na de baixo — **98 leituras por
camada vizinha aberta** (dois canais, sem FEAR), 196 por scan quando as duas abrem. A cadência
é `0,25 s`, com rescan no tick seguinte à inspeção concluída
([:582-590](src/entities/wolf.gd#L582-L590),
[:927-928](src/entities/wolf.gd#L927-L928), [:960-961](src/entities/wolf.gd#L960-L961)); cinco lobos podem fazer o scan no mesmo tick.
O `sim_step` integral de 2 768 passos no cenário estreito mede **324 159 µs** com a camada
própria, **427 537 µs** com as três camadas incondicionais e **363 680 µs** com o gate pelo
nível próprio: o escalonamento corta 64 190 das 111 132 leituras extras (567 scans, 479
entradas de camada vizinha contra o máximo de 1 134). O chão do rastro não mede nada: trocar
`surface_height()` pela busca pelo sólido na mesma camada move o total em −1,8 % (324 159 →
318 171 µs) e nas três camadas em −1,5 % (434 052 → 427 537 µs), ambos dentro do ruído das
corridas repetidas do mesmo braço
([:1021-1029](src/entities/wolf.gd#L1021-L1029); [matriz de ablação, seis braços](docs/evidence/rastro-duas-camadas/readback.log)).
Os **2 768 passos** são os do cenário estreito na árvore daquela matriz, e só por isso os três números de
cima se comparam entre si: o lote da perna 12 pôs no mesmo instrumento duas checagens que avançam passos,
e na ponta dele o rodapé imprime **10 568** passos com `sim_step` total de **2 169 480 µs** — comparar o
rodapé de hoje com a matriz de 2026-11-22 seria comparar árvores diferentes.
Isso não conta todo o `sim_step`: há ainda três amostras locais por tick e LOS quando
pode importar ([:919-925](src/entities/wolf.gd#L919-L925)). Ao concluir os `2 s` de
inspeção, a vizinhança `3 × 3` acrescenta até duas leituras por célula válida para
registrar a força ponderada no cache, limitado a **32 células por lobo**, com expiração
em `30 s` e renovação por aumento de pelo menos `0,06` ponderado
([:27-34](src/entities/wolf.gd#L27-L34), [:635-649](src/entities/wolf.gd#L635-L649),
[:987-988](src/entities/wolf.gd#L987-L988)). `keys()` aloca um Array por scan para
recolher expirados e também nas evicções ao atingir o teto
([:962-964](src/entities/wolf.gd#L962-L964), [:647-648](src/entities/wolf.gd#L647-L648)).
O cache transitório pertence ao lobo e é limpo no load
([:1408](src/entities/wolf.gd#L1408)). Esses limites de cache e de alocação são
derivados do código: a ablação mede o scan, não a alocação total, e nada aqui fecha P1.

**Cópia de estado e custo observado:** com journal ativo, `state_bytes()` copia
32 × 16 × 32 × 3 × 4 = **196 608 bytes/tick** de Float32 (tamanho conferido pelo teste),
além dos arrays de edições, animais vivos (o roster é `Array[AnimalBase]`: até 5 lobos e
até 8 herbívoros — `POPULATION_CAP` em `fauna.gd`) e crenças ordenados,
serialização, SHA256 e escrita com `flush`. Não é custo total de alocação medido.
O journal expõe `records`, `last_us`, `worst_us` e `total_us` (hash + escrita + flush
concluídos) em `diagnostics()["journal"]`
([tick_journal.gd:74-98](src/persistence/tick_journal.gd#L74-L98),
[main.gd:1488](src/main.gd#L1488)). No candidato histórico local recém-importado, anterior
ao refinamento dos rastros, 205 registros custaram 160 000 µs ao todo, com pico de
1 646 µs; o load encerrou a gravação. Os dois smokes, sem/com journal, terminaram sem
ticks perdidos, mas não são replay pareado, prova de otimização ou medição do lobo
refinado: [fontes e logs](docs/melhorias-status.md#notas-de-medição).

**LOD (regra 6) é parcial, e se diz assim:** existe *throttle temporal* por subsistema —
difusão e visualização do Éter 4×/s, cadáveres 1×/s; o leitor de rastros tem cadência de
`0,25 s` (com rescan após inspeção) e o registro de avistamentos, `2 s`
([wolf.gd:582-590](src/entities/wolf.gd#L582-L590), [:950-952](src/entities/wolf.gd#L950-L952)).
Isso não limita a LOS a 4×/s: ela é consultada a cada tick se o jogador está vivo e a
menos de 30 m. Não existe *LOD por distância*: os lobos vivos avaliam o BT a cada tick,
perto ou longe ([wolf.gd:906-911](src/entities/wolf.gd#L906-L911)). A peça do design é o
`HotSet`/Véu (§04, §06) e pertence a P2; antes de o custo aparecer em log, ela é backlog.

**Anti-bloat, com o estado real:**

- `main.gd` é o "objeto deus" conhecido — 1505 linhas nesta revisão (`wc -l`), 510 na `main` de `eb6ec8d`, donas de mundo, relógio, matilha, HUD,
  oráculo, visualização, instância do journal, o nó de áudio e o hospedeiro do modelo — mais os donos de FX, queda e escoamento que as pernas 17, 23 e 26 penduraram no mesmo bloco ([main.gd:43-87](src/main.gd#L43-L87)), com as tocas da perna 16 dentro do bloco da matilha (`var _dens` em [:149](src/main.gd#L149)). Isso está registrado como
  débito, não como licença: mudança que precisa de estado novo pergunta primeiro **quem é o
  dono** daquele estado.
- Generalize no segundo chamador, não no primeiro. O padrão da casa é dado no código até
  haver motivo para dado em arquivo: nomes e propriedades em
  [block_defs.gd:132-146](src/world/block_defs.gd#L132-L146), receitas em
  [recipes.gd:31-43](src/items/recipes.gd#L31-L43), ambos construídos uma vez.
- Caminho nunca exercitado se isola com nome, não se comenta: a sonda de oráculo vivo é
  cena própria ([tests/live_oracle_probe.tscn](tests/live_oracle_probe.tscn)) justamente para
  não virar fallback silencioso dentro de `MindOracle`.
- Complexidade se paga com teste: checagem nova que não pode falhar é remoção de código
  adiada. A suíte é o lugar de justificar a abstração.

**As quatro perguntas antes de escrever** (responda com número, não com adjetivo): roda por
frame, por tick ou às vezes? quantas entidades são alcançadas (hoje: 5 lobos, 64 chunks, 1
jogador)? aloco no caminho quente? como sei que ficou melhor — e o log existe em headless?
Se a resposta da última for "não existe", o trabalho do bloco é a colheita. Se uma mudança
puder degradar o budget de forma relevante, avise antes de implementar e proponha a versão
mais enxuta que mantém a correção e a mensurabilidade; pedido grande quebra em partes e diz
o que pode esperar.

## Escopo autorizado agora

Dentro, na ordem da fila do status: primitivo de hash por tick + journal apêndice-only; cenário
do lobo multi-semente em cima dele; canais morte/som/fogo no `AetherField` (são 3 hoje —
[aether_field.gd:9-15](src/world/aether_field.gd#L9-L15)); observabilidade de mente (inspector e
colheita headless do budget de BT); redução de acoplamento **quando** ela serve a uma dessas;
robustez do oráculo **nativo** — desde o Passo 4 do dossiê 22 o transporte HTTP saiu de `src/`
(`grep -rn HTTPRequest src` vazio) e [src/ai/mind_oracle.gd](src/ai/mind_oracle.gd) é wrapper da
ponte `AfMindOracle`, com [src/ai/af_mind_runtime.gd](src/ai/af_mind_runtime.gd) dono do ciclo do pack.

Fora, sem autorização explícita do dono do repositório: P2 (facções / `SlowSim`), co-op, progressão
e chefes, e qualquer "melhoria" de sistema que já passou no gate dele. Idéia boa de fase futura vira
linha de backlog no status, não código agora.

**Extensão de 2026-11-20, autorizada pelo dono na própria conversa.** Quatro linhas entram no
"dentro", na ordem dos dossiês ([`docs/planos/README.md`](docs/planos/README.md)): **bioma como
código + cor do pelo por bioma** (09), **rotinas de alcateia** — rondar, farejar, procurar, cercar
e atacar em grupo (10), **acasalamento com filhote que cresce e censo variável** (11), **bicho
cavando voxel** (12). O Éter continua o foco: a definição dele fecha pelo dossiê 03 (canais
morte/som/fogo) e pelo 05 (difusão fora do tick), e a parte nova dele é o background por bioma.
Duas recortes que a autorização **não** cobre, porque o código já os entrega e o gate deles já
existe: a lavra contínua do jogador (`player.gd:654-665`, segura `break_block`, o progresso soma
por frame e o bloco cai quando `hardness` estoura) e a coleta automática no inventário
(`:677-690`, o drop do registro entra direto) — ambas checadas em
[`tests/smoke_test.gd:2668-2676`](tests/smoke_test.gd#L2668-L2676) ("segurar break minerou", "tempo de
mineracao == dureza", "lavra entrou no inventario como drop"). Melhorar o que já passou no gate
continua vetado; o buraco real **à data daquela autorização** era nenhum bicho escrever no mundo — os
dois únicos `world.set_block` de gameplay eram os do jogador (`src/entities/player.gd:737`, `:763`); a 12 escreveu o terceiro.

A exceção de ordem registrada **antes** do código: as quatro linhas mexem todas em
`src/entities/wolf.gd` e em `src/main.gd`, que são de escritor único. Elas rodam **serializadas**
— uma branch fecha (merge + gate na `main` mergeda + publicação) antes da seguinte abrir — e a
ordem é 09 → 10 → 15 → 14 → 11 → 12 → 13 (a ordem completa, com o motivo de cada elo, está na
extensão abaixo), porque cor depende de bioma, cercar depende de quem mais existe na matilha,
convivência depende das folhas que a matilha reorganiza, acasalamento depende de dois adultos
próximos, cavar é folha da árvore já montada, e genealogia depende de existir nascimento.

**Extensão de 2026-11-20 (2), autorizada pelo dono na própria conversa — duas linhas novas, cada
uma com um agente responsável.** Elas entram no "dentro"; a posição de cada uma na fila serializada
é a que está no fim desta seção, e não é preferência.

1. **Convivência da alcateia** (dossiê
   [`docs/planos/14-convivio-da-alcateia.md`](docs/planos/14-convivio-da-alcateia.md), branch
   `feat/alcateia-convivio-14`, dono o agente `convivio-14`). O pedido do dono, em quatro regras:
   rondar pelos **blocos de terra**, com a **água como último recurso** para nadar; **regras para a
   matilha não parecer desorganizada**; **nenhum aviso na tela** sobre presença de criatura — "o
   player tem que achar, ver"; e **nunca spawnar na frente do jogador**, sempre a distância segura.
   O estado lido antes de prometer qualquer coisa — **leitura da revisão de abertura da
   perna (`f2823a8`)**: os números deste parágrafo são os daquela árvore, não os dos
   arquivos de hoje. `f2823a8:src/main.gd:258` ("uma nova matilha entrou no vale") e
   `f2823a8:src/main.gd:517` ("o lobo caiu o sangue fica no eter") eram os **únicos** avisos de
   criatura; os demais `hud.show_message` (`f2823a8:src/main.gd:142`, `:308`, `:502-503` recebendo
   `player.notice` de `f2823a8:src/entities/player.gd:309`, `:664`, `:682`, conectado em
   `f2823a8:src/main.gd:128` e em `f2823a8:src/main.gd:558`, `:578`, `:584`, `:588`, `:624`, mais
   `f2823a8:src/ui/hud.gd:616`/`:618`) eram
   feedback de ação do próprio jogador ou diagnóstico de save, e **ficam**. Na água, já havia
   teste de solo seco em `_leaf_wander`
   (`f2823a8:src/entities/wolf.gd:417-435`, via `_pick_wander` `f2823a8:src/entities/wolf.gd:440-452`
   e `_dry_ground` `f2823a8:src/entities/wolf.gd:482-486`) e resgate por tempo de nado
   (`SHORE_AFTER` `:79`, aplicado em `sim_step` `:608-614` com `_shore_point` `:490-500`); as outras
   **quatro** folhas escolhiam alvo sem nenhum teste de solo (`_leaf_flee` `:299`, `_leaf_chase`
   `:315`/`:319`, `_leaf_stalk` `:358`, `_leaf_investigate` `:376`). No spawn, `_random_ground_point`
   (`f2823a8:src/main.gd:326-340`) sorteava o anel de 16–46 m **em torno de `spawn_point()`** — que é o
   centro fixo do mundo (`:206-209`), não onde o jogador está — exigia coluna seca
   (`y > VoxelConfig.SEA_LEVEL`) e volume livre (`_volume_clear` `:322-324`), caía em silêncio no
   centro depois de 24 tentativas, e **nenhum caminho de spawn consultava a posição atual do jogador
   nem `world.line_of_sight`** (`f2823a8:src/world/voxel_world.gd:393`).
   O que a perna entregou, com os números de hoje: **nenhum letreiro de criatura** — as duas
   frases saíram, o contador de abate fica ([`src/main.gd:1128-1133`](src/main.gd#L1128-L1133)) e a
   vaga devolvida à fila de respawn não anuncia um ponto que pode ter sido recusado
   ([`src/main.gd:418-431`](src/main.gd#L418-L431)); **ronda por chão seco sem copiar o teste
   para dentro das folhas** — o alvo escrito pela árvore é filtrado depois do tick por
   `_resolve_dry_target()` ([`src/entities/wolf.gd:768-772`](src/entities/wolf.gd#L768-L772),
   chamado em [`:924`](src/entities/wolf.gd#L924), fora dos 400 µs do `SubtreeGuard`), e a água é
   último recurso com travessia comprometida por `SCENT_PERIOD` (`_demand_shore()`
   [`:747-758`](src/entities/wolf.gd#L747-L758)) mais o resgate por tempo de nado
   (`SHORE_AFTER` [`:149`](src/entities/wolf.gd#L149), aplicado em [`:913`](src/entities/wolf.gd#L913));
   **spawn a distância segura e fora da visada** — o predicado único `_spawn_point_ok()` exige
   ≥ `SAFE_SPAWN_DIST` (32 m) **e** que a linha do olho do jogador ao peito do lobo esteja bloqueada
   ([`src/main.gd:849-854`](src/main.gd#L849-L854)), dentro das bandas em torno da posição **atual**
   do jogador (`SPAWN_BANDS` [`:637`](src/main.gd#L637), busca em [`:875-940`](src/main.gd#L875-L940)),
   sem fallback mudo no centro e com a recusa impressa por motivo contado; colunas de lar distintas
   por lobo (`_home_columns()` [`:626-630`](src/main.gd#L626-L630)) e mordaca de 18 m sobre o lar de
   um irmao vivo (`PACK_LEASH` [`:646`](src/main.gd#L646), centro lido à época em `99d1167:src/main.gd:535-545`,
   hoje o centro da própria toca — `_entrada()` [`:828-832`](src/main.gd#L828-L832)),
   que é o conserto do furo #16 — sem ela a alcateia nunca se formou na sessao real da suíte.
   Sustenteam isso **33 checagens em oito cenários** nomeados no runner
   ([`tests/aether_reactions_test.gd:28-32`](tests/aether_reactions_test.gd#L28-L32); o censo
   [`:162`](tests/aether_reactions_test.gd#L162) — `const EXPECTED_CHECKS: int = 367` — que a 14
   subiu de 150 para 183 é **367** hoje: a 16 deixou 240, a 12 283, a Fase 3 da 22 364 e o gate da
   24 os 367 atuais, e a 26 não moveu a soma porque reescreveu uma checagem já contada
   (`_test_filhote_cresce_por_tick`, bloco reescrito em
   [`:3601-3620`](tests/aether_reactions_test.gd#L3601-L3620))
   em vez de acrescentar. O ponteiro antigo (`:60` com link `#L64`) caía no comentário que soma o
   censo ([`:60-84`](tests/aether_reactions_test.gd#L60-L84), parado em **320** desde a 22 Passo 4
   — rótulo e alvo divergem, e o número da prosa estava velho em três pernas: a face do furo #28
   que esta passada instrumenta); as checagens da água têm runner próprio, com censo
   [`tests/water_world_test.gd:94`](tests/water_world_test.gd#L94) = **36**) e a checagem da sessão
   real ([`tests/smoke_test.gd:518-519`](tests/smoke_test.gd#L518-L519) — `alcateia existe na sessao
   real`, que é onde mora o `maior_componente >= 2`; o `:418-423` desta folha apontava para a checagem
   vizinha `ao menos um lobo se moveu`, em faixa válida e bloco errado), hoje com a conjunção
   `maior_componente >= 2 and grupos_lidos >= 2` — a perna 29 trocou o `biggest` lido do `_pack`
   pela componente do grafo de coesão, que é o que o **#21** cobrava.
2. **Árvore genealógica de todo ser vivo, com o Éter trabalhando isso** (dossiê
   [`docs/planos/13-arvore-genealogica-e-ether.md`](docs/planos/13-arvore-genealogica-e-ether.md),
   branch `feat/arvore-genealogica-13`, dono o agente `genealogia-13`). Recorte lido antes de
   prometer nível: `src/entities/` tem `player`, `player_avatar`, `fp_viewmodel`, `voxel_body` e
   `wolf` — **nenhum NPC** e **uma única espécie animal**. Então entra o primitivo (ascendência por
   entidade viva: identidade, pais, geração) e a **escada de complexidade** — animal simples ×
   humano/NPC mais complexo — fica documentada como `[TARGET]`, sem estrutura nova antes do segundo
   comprador (regra da casa: generalize no segundo chamador, não no primeiro). Hoje a personalidade
   é sorteada da semente do próprio lobo (`Mind._init` `src/ai/mind.gd:30-38`, chamado em
   `src/entities/wolf.gd:313` com `1000 + identity`) e **nenhum pai contribui com nada**; o pelo vem
   do bioma do lar (`FUR_COLORS` `src/entities/wolf.gd:160-165`, `home_biome` `:177`), não de
   herança. Guard-rail registrado **antes** do código: canal novo ou proveniência por célula no
   `AetherField` não é detalhe de implementação — `Channel.COUNT` (`src/world/aether_field.gd:9`) e
   `FORMAT_VERSION` (`src/persistence/tick_journal.gd:4`) entram no hash do journal
   (`src/persistence/tick_journal.gd:16-44`), então mexer aí muda os hashes registrados das rodadas
   publicadas e é decisão de versão explícita, escrita no status.

A ordem serializada **nova**, com o motivo de dependência de cada elo (registrada antes do código,
porque as duas linhas também escrevem em `src/entities/wolf.gd` e `src/main.gd`): **09 → 10 → 15 → 14 →
11 → 12 → 13**. 14 vem depois de 10 porque mexe nas mesmas folhas de movimento e nos mesmos
ajudantes de spawn que a alcateia acaba de reorganizar, e porque o predicado "ponto longe dos olhos
do jogador" tem de existir **antes** de 11 precisar dele para colocar o filhote no mundo; 11 vem
depois de 14 porque acasalar exige dois adultos próximos e agora exige também onde pôr o recém-nato;
12 fecha a sequência das quatro originais porque `dig` é folha da árvore já montada e o teto de
censo decide quantos lobos cavam; 13 é a última porque árvore genealógica só tem o que escrever
quando existe nascimento por causa interna (11), lê parentesco pela lista de vizinhos que a matilha
abriu (10), e — se o Éter ganhar canal ou proveniência nova — reimportar e re-mediar as cinco
pernas anteriores é mais barato do que deixar a mudança de `Channel.COUNT` no meio da fila.

**Extensão de 2026-11-20 (3), autorizada pelo dono na própria conversa — oráculo embutido no boot**
(dossiê [`docs/planos/15-oraculo-embutido-no-boot.md`](docs/planos/15-oraculo-embutido-no-boot.md),
branch `feat/oraculo-embutido-no-boot-15`, dono o agente `oraculo-15`). O pedido, nas palavras dele:
"ao startar o game, tem que carregar o modelo de i.a na maquina [...] sem eu ter que abrir depois...
tem que ser algo embutido", e "depois vemos como fica pra quem nao tem palca de video" — essa segunda
metade fica `[OPEN]`, não é tarefa desta perna. A fila passa a **09 → 10 → 15 → 14 → 11 → 12 → 13**,
com a 15 no meio porque não depende de nenhuma linha do código da matilha: é o caminho do `Rodar.bat`
e em `src/main.gd` só pendura um nó novo no boot, enquanto a 14 depende da ronda por setor que a perna
10 já escreveu e pousou. Registrada **antes** de qualquer código, como exige o mandato 4; nada deste
lote encosta em `src/entities/wolf.gd`, e o processo do oráculo continua fora do caminho de simulação.

**Extensão de 2026-11-21, autorizada pelo dono na própria conversa — dois prompts, dois dossiês e
uma vaga.** Ele mandou pôr em pauta o conteúdo de dois prompts seus ("Resolver Pontos Críticos do
Aetherfall — Física de Blocos + Mundo Reativo" e "Prompt Master — Física de Blocos + Mundo Vivo"),
itens A (queda de blocos), B (grama que cresce) e C (mato decorativo). Eles entram no "dentro" como
[`docs/planos/17-fisica-de-blocos-que-caem.md`](docs/planos/17-fisica-de-blocos-que-caem.md) e
[`docs/planos/18-mundo-vivo-grama-e-mato.md`](docs/planos/18-mundo-vivo-grama-e-mato.md), e o número
**16 fica reservado** ao pedido dele de espalhar a matilha em 2–3 tocas — sem página naquele dia, e
quem a escrevesse usaria o 16 e a posição que ele escolheu (logo depois da 11). Nada aqui é código: a
pauta registrada **antes** de qualquer linha escrita (mandato 4). **A reserva foi levantada em
2026-11-22** — ver o registro abaixo.

Três recortes que a autorização **não** cobre, lidos no código antes de dizer isso: o **rebase das
camadas verticais** (o prompt fala em `Y_MIN = -64`, `Y_BUILD_LIMIT = 320`, `SEA_LEVEL = 64`; o
registro tem `CHUNK_SIZE_Y = 64` e `SEA_LEVEL = 26`) porque quebra formato de save e ninguém o pediu;
**fluidos, luz/`TORCH`, biomas e cavernas novos**, que o doc 10 já mantém `[OPEN]`; e a **lavra
contínua do jogador**, que tem gate próprio verde. Consequência de versão declarada agora, não depois:
`Channel.COUNT` e `FORMAT_VERSION` não são tocados por nenhuma das duas pernas, e uma corrida com areia
caindo ou grama crescendo **não** reproduz os hashes das rodadas publicadas — não porque a projeção do
journal mudou, mas porque o mundo mudou. A fila serializada passa a **09 → 10 → 15 → 14 → 11 → 16 → 12
→ 17 → 18 → 13**: 16 logo depois de 11 porque é o censo variável da 11 que decide quantas tocas
alimentam; 12 continua depois de 16 porque `dig` é folha da árvore já montada; 17 depois de 12 porque
as duas escrevem pelo mesmo `set_block` e pelo mesmo `block_changed`, e anexar a fila de gravidade antes
obrigaria a 12 a re-rodar o gate dela; 18 depois de 17 porque o crescimento é o **segundo** comprador do
`BlockUpdateQueue` que a 17 escreve (generalizar no segundo chamador, não no primeiro); e 13 fecha por
ser a última justamente para nenhuma mudança de `Channel.COUNT` cair no meio da fila.

**Extensão de 2026-11-21 (2), autorizada pelo dono na própria conversa — o pedido urgente dele: lobos
presos diante de bloco e jogador parado na frente de um degrau.** Entra no "dentro" como
[`docs/planos/19-auto-pulo-de-bloco.md`](docs/planos/19-auto-pulo-de-bloco.md). É uma página diferente das
duas de cima por um motivo lido no código, não por gosto: **não é mecânica nova, é defeito do jogo em
execução**. O *step-up* do corpo (`step_up` em `src/entities/voxel_body.gd`) sobe 0,62 m e uma célula é 1 m;
o impulso de escape do lobo (`velocity.y = 5.2` em `src/entities/wolf.gd`, ápice 0,563 m com a gravidade de
24 m/s² do mesmo corpo) também não sobe; e `blocked_horizontal` tem **um** leitor em `src/` — o lobo, na
própria linha de locomovência. O corpo do jogador escreve a flag e ninguém a lê: por isso ele tem salto
manual suficiente e mesmo assim para na frente do degrau. Nada desta perna toca `Channel.COUNT`,
`FORMAT_VERSION` nem a projeção do `TickJournal`; o que muda é o mundo que entra nela, então uma corrida com
lobos subindo degrau **não** reproduz os hashes das rodadas publicadas — pelo mesmo motivo declarado agora
para a 17 e a 18, e não porque a projeção mudou.

A exceção de ordem, registrada **antes** do código (mandato 4) porque a perna encosta em
`src/entities/wolf.gd` e em `tests/aether_reactions_test.gd`, os dois arquivos que a 11 — ponta de código
`0762b43` — também escreve: a fila passa a **09 → 10 → 15 → 14 → 11 → 19 → 16 → 12 → 17 → 18 → 13**. A 19
entra logo depois de 11 porque um defeito em execução custa a cada sessão do dono, enquanto as pernas
restantes são mecânicas novas que ainda não existem. Consequência assumida e escrita no §7 do dossiê: quando
a 19 pousar na `main`, a 11 **re-rome o gate** — traz a `main` para dentro de si e roda a suíte de novo,
porque a árvore resultante é outra revisão (item 5 de "Branches"), e as linhas de `wolf.gd` e do runner que
a 11 cita passam a valer as depois do merge dela. **A consequência já foi cumprida:** a 19 pousou (merge
`--no-ff` `ab9ffa1`) e a 11 trouxe a `main` para dentro de si pelo merge `010ab25`, re-rodando o gate na
árvore resultante; a 11 pousou na `main` pelo merge `--no-ff` `4b858c2` e o fecho pelo `5b519f8`, o pin publicado.

**Registro de 2026-11-22 — a vaga 16 tem página. Nenhuma autorização nova: é o levantamento da reserva
que o dono fez em 2026-11-21.** Entra no "dentro" como
[`docs/planos/16-tocas-da-alcateia.md`](docs/planos/16-tocas-da-alcateia.md), branch
`feat/tocas-da-alcateia-16` (o índice trazia `feat/tocas-espalhadas-16` como nome provisório; a página
fixa o nome), e na fila serializada fica exatamente onde ele escolheu: **depois da 19 e antes da 12** — a
ordem **09 → 10 → 15 → 14 → 11 → 19 → 16 → 12 → 17 → 18 → 13** não muda. A premissa nomeada na página,
lida do código e não de corrida: os cinco lares do boot cabem num círculo de **18 m**, porque
`PACK_LEASH = 18.0` ([src/main.gd:646](src/main.gd#L646)) é a primeira tentativa
([:881](src/main.gd#L881)) e `_pack_leash()` devolvia o lar do **primeiro** lobo vivo
(`99d1167:src/main.gd:535-539`; a perna 16 apagou a função e hoje o centro lido é a própria
toca, `_entrada()` [`:828-832`](src/main.gd#L828-L832)), enquanto a caixa útil é 116 × 116 m — o clamp de `6 … W-6` em
[:900-901](src/main.gd#L900-L901) sobre um mundo de 128 × 128. É por isso que ele percorreu o vale
inteiro e viu um lobo só. A página decide o gate por **componentes conexos do grafo de coesão** lido em
`pack_of()`, não por adjetivo, e abre o par de braços (§3.4) antes do código: **A** (só colocação) é a
escolhida primeiro e só se aceita com a checagem de derivação verde; **B** (dar âncora ao centro de
ronda) custa re-derivar uma checagem gateada pela perna 10 e por isso só entra com o vermelho do A na
mesa. Duas consequências de documentação, registradas **antes** de qualquer linha: o **furo #18** (as
recusas de spawn nunca tiveram testemunha numérica — `motivos` só era interpolado na string impressa,
`99d1167:src/main.gd:579`) passa a ter dono fixo, a perna 16, e deixa de estar oferecido à 16
**ou** à 11; e esta leitura abre o **furo #21** — `pack_pairs` incrementa em
[:1011](src/main.gd#L1011) **antes** do teste de raio em [:1012](src/main.gd#L1012), então a asserção
`pack_pairs == n(n-1)/2` da suíte é verdade aritmética e só `maior_componente >= 2` decide coesão. Nada desta
página encosta em `Channel.COUNT`, `FORMAT_VERSION` nem `GEN_VERSION`, e nenhuma linha de código dela
foi escrita: a branch abre da `main` no ponto atual, com o gate nascendo vermelho.

**Registro de 2026-11-22 (2) — a pauta da 12 re-escrita contra a árvore de hoje. Nenhuma autorização
nova e nenhuma exceção de ordem: a fila continua 09 → 10 → 15 → 14 → 11 → 19 → 16 → 12 → 17 → 18 → 13.**
[`docs/planos/12-bicho-cavando-voxel.md`](docs/planos/12-bicho-cavando-voxel.md) tinha sido escrita em
2026-11-20 sobre uma árvore cinco pernas menor, e a regra da casa é que citação velha é hipótese: a
página foi re-linha a re-linha contra o código em que as pernas 09, 10, 14, 15, 11 e 19 já pousaram.
Quatro afirmações dela a leitura de hoje devolve diferente, e nenhuma é cosmética. (1) **Dureza é tempo,
não permissão**: o jogador soma `_mining_accum += delta` contra `target_hardness` sem teto de bloco
([src/entities/player.gd:715-716](src/entities/player.gd#L715-L716)) e escreve `AIR` em qualquer alvo
([:737](src/entities/player.gd#L737)), então `STONE 0,95` **cai** — o que limita a pata é lista de
material, não a régua. (2) **`block_changed` não tem um único consumidor** no repositório: existem só a
declaração ([src/world/voxel_world.gd:6](src/world/voxel_world.gd#L6)) e o emit
(`voxel_world.gd:336` naquela árvore; no HEAD da branch é [:1157](src/world/voxel_world.gd#L1157)), então o
gate desta perna observa estado de mundo lido
(`get_block` + [`world.edits`](src/world/voxel_world.gd#L62)) e quem assina o sinal continua sendo a 17 —
que é exatamente o motivo pelo qual a checagem `queda_move_a_celula` daquela página nasce vermelha.
**Aquela frase é a leitura de 2026-11-22 e hoje está superada duas vezes:** a 17 pousou (`95d519a`) e o
sinal passou a ter **um** consumidor — [`block_update_queue.gd:35`](src/world/block_update_queue.gd#L35),
inscrito no bloco da fila de [`main.gd:70`](src/main.gd#L70) — e a 26 pousou e passou a ter **dois**: a
segunda leitora é [`water_sim.gd:232`](src/world/water_sim.gd#L232), nascida em `setup_water_flow()`
([`main.gd:1370-1372`](src/main.gd#L1370-L1372), chamada no boot de [`:190`](src/main.gd#L190)) e
escoando dentro do cronômetro do passo em [`:396-397`](src/main.gd#L396-L397). A testemunha de que a
frase mudou de tempo está no próprio código: o comentário da fila diz agora "a fila **era** o UNICO
leitor" ([`:70`](src/main.gd#L70)) e o da perna 26 chama a água de "a segunda leitora de
`world.block_changed` em `src/`" ([`:75`](src/main.gd#L75)).
(3) **O desemperto já tem dois ramos**, e o segundo é da 19 ([src/entities/wolf.gd:1239-1254](src/entities/wolf.gd#L1239-L1254)),
então cavar entra como **terceiro** ramo do mesmo `if` (fork A), e a alternativa de folha nova na
`Selector` (fork B) só se abre com o A vermelho porque `intent` é hashiado pelo journal. (4) **Quem cava
é decidido pelo alcance do corpo**, não por fase: `PHASE_SCALE` dá 0,45 ao filhote
([src/entities/wolf.gd:89](src/entities/wolf.gd#L89)) e o `reach` do degrau vem de `dims`
([src/entities/voxel_body.gd:181](src/entities/voxel_body.gd#L181)). Disso saem dois furos novos, ambos
com dono escrito antes de qualquer linha: **#22**, a lista de bancadas é alimentada só pelos sinais do
`Player`, então um bicho que removesse uma `BENCH` deixaria `bench_positions()` apontando para o ar até o
próximo load — fechado **por construção** pela cláusula `not world.edits.has(pos)` do §3.2, com a
checagem `cavar_nao_toca_construcao_alheia` pagando o número; e **#23**, a permeabilidade do Éter decide
o peso do vizinho por **um** voxel no canto da célula de 4×4×4
([src/world/aether_field.gd:174-176](src/world/aether_field.gd#L174-L176),
[src/world/voxel_config.gd:16](src/world/voxel_config.gd#L16)), então a frase antiga "difundem com menos
barreira" não é falsificável e o item (b) foi re-baseado no `y` que `_scent_ground_y` devolve
([src/entities/wolf.gd:1025-1029](src/entities/wolf.gd#L1025-L1029)) — dono perna 05. Uma consequência nova de
palco de teste, e é a que deixaria uma checagem verde pelo motivo errado: `_wall` e `_cave_carve` do
runner chamam `set_block` com `record` default, ou seja, parede de teste **é construção registrada**; o
scaffolding do cavar tem de escrever com `record = false`. Nada deste registro encosta em
`Channel.COUNT`, `FORMAT_VERSION`, `GEN_VERSION` nem na projeção do journal, nenhum número publicado foi
re-medido por ele, e nenhuma linha de código da perna 12 foi escrita **por esta leitura**:
`feat/bicho-cavando-12` não abria antes de a 16 pousar — pousou em `9b2c65a`, registro abaixo — e **abriu
depois, da `main` de `dcbcbe8`**; os itens (a)→(h) estão na Rodada Cavar 12 de
[`docs/melhorias-status.md`](docs/melhorias-status.md).

**Registro de 2026-11-23 — o código da perna 16 pousa na `main`, e a fila perde o elo da frente.** Nada
aqui é exceção de ordem nem gate de fase: a autorização usada é a nomeada desta rodada — `merge --no-ff`
na `main` e `push` do pouso, com gate de fase continuando do dono (mandato 4). A perna era a da vez, foi
aberta da `main` no ponto atual (`99d1167`) e pousou nele: `git merge --no-ff feat/tocas-da-alcateia-16`
→ **`9b2c65a30b74a6398fbf4f9c45560be38974fb12`**, pais `99d1167` e `edab9c8`, **41 arquivos, +5 026/−1 033**,
com o código em `src/main.gd` (+267/−29), `src/entities/wolf.gd` (+16/−1), `tests/aether_reactions_test.gd`
(+670/−1) e `tests/smoke_test.gd` (+109/−5). O número pineado é o do **clone limpo** de `9b2c65a` com
`--import` frio: **255 checagens / 0 falhas / 48,6 s**, exit 0, zero `[FAIL]` e zero `SCRIPT ERROR`, e o
runner de reações **240 / 0 / 24,138 s** com `OK censo de checagens | 240/240`; a árvore mergida re-rodada
deu **255 / 0 / 47,7 s** e **240 / 0 / 24,201 s**, e os três runners `--script` de `tests/` existem e
ficaram verdes — RNG **27 / 0 / 2,651 s** (`27/27`) e journal **128 / 0 / 5,610 s** (`7/7 testes
concluidos`). As árvores do pin são `64f137bcb1f8…` (`src`) e `88a1541c2f9f…` (`tests`), **diferentes** das
do `5b519f8` (`30873d66…` / `975eac5a…`): a perna escreve código, então o pin é o merge medido, não um
documento em cima dele. Os dois furos que a perna devia estão pagos com a checagem que paga cada um e a
linha literal arquivada — **#18** por `esgotamento_de_lares_forcado` (`soma(motivos)=576 == buscas(24) x
SPAWN_ATTEMPTS(24)`, `colunas_marcadas=13689`) e **#21** por `den_components()` lido em
`diagnostico_publica_a_mesma_leitura_das_tocas` e `nenhum_lobo_le_de_outra_toca`. As três réguas rodaram na
árvore mergida: `verify_plan_cites.py` **1 352** conferidas, **13** arquivos citados inexistentes, **0**
números fora do arquivo (a base `99d1167` dava **1 296** com as mesmas **13** — o merge acrescentou
ponteiro, não quebrou), `verify_plan_ids.py` com as **8** ausências da página 16 conferidas uma a uma como
peças que o próprio dossiê declara inexistentes, e `python tools/check_doc_anchors.py` **36 arquivos ·
2 370 ponteiros · 179 rótulos · 2 348 links** com o único caso tolerado (o ponteiro `../.tools/...`,
gitignored). A fila serializada passa a **12 → 17 → 18 → 20 → 13**: a 16 sai da frente, o elo seguinte é
`feat/bicho-cavando-12` — que **abriu depois, da `main` de `dcbcbe8`**, e pousou em `fa94cb5` no registro
abaixo — e depois dele 17, 18, 20 e 13. O motivo que esta frase dava para o vermelho estava errado, e a própria página 12 o
tinha corrigido dois registros antes: o gate do cavar observa `get_block` +
[`world.edits`](src/world/voxel_world.gd#L62), não o sinal, então a branch nasce vermelha porque nenhuma
linha do cavar existia ainda, não porque `block_changed` continua sem consumidor nenhum — esse continua
sendo débito da 17 assinar. **A fila P0/P1 continua aberta**: budget HOT sem medição, censo multi-semente
sem corrida e bake-off de AF sem número são exatamente os elos que a 16 não toca, e nada desta rodada
fecha gate. Ficam escritos como débito, não como feito, a atribuição do par de vazamento do quit e a
alocação de `_dens`/`den_components` sem colheita; `Channel.COUNT`, `FORMAT_VERSION`, `GEN_VERSION` e a
projeção do journal não foram tocados por nenhuma das duas pernas.

**Registro de 2026-11-22 (3) — a pauta 20, aberta por autorização nova do dono. A autorização é para a
pauta, não para o código: nenhuma linha de `src/` foi escrita por esta leitura.** Ele mandou pôr em pauta
o prompt que ele mesmo chamou de "Prompt Master — Inteligência Autônoma de Mobs + Ecossistema Vivo", e
ele entra no "dentro" como
[`docs/planos/20-mente-autonoma-de-mobs-e-ecossistema.md`](docs/planos/20-mente-autonoma-de-mobs-e-ecossistema.md),
branch `feat/mobs-autonomos-e-ecossistema-20`, dono o agente `mente-eco-20`. É, de longe, o pedido mais
largo já registrado — sete entregas (avaliação de alcance, memória de falha, tabela de espécie, três
grupos de criaturas, drops, troféu colocável e os testes) sobre seis arquivos que a fila já escreve — e
é por isso que a página entrega o **corte**, não a lista: cada §3 nomeia a decisão, o braço rejeitado e
o número que reabre o braço. Os números de `arquivo:linha` foram **re-derivados contra a `main` de
`bb13752`**, o pouso da 16: a pauta foi escrita contra `99d1167`, cujo `src/` e `tests/` eram byte a byte
os do pin `5b519f8`, e isso **deixou de ser verdade** quando a 16 escreveu código — as árvores de
`9b2c65a` são `git rev-parse 9b2c65a:src` = `64f137bcb1f8e95bd9a64fe7843e4e7b72f7326e` e `:tests` =
`88a1541c2f9f6fc3dd0e1d237b3e5656d9eea3c9`, diferentes das do `5b519f8` (`30873d66…` / `975eac5a…`).
O contrato de referência desta pauta é portanto o do pin `9b2c65a`: **255 checagens / 0 falhas** na suíte
e **240 / 0** no runner de reações — não o **252 / 0 / 42,4 s** que a página carregava. Esta branch é
documento puro (`git diff --name-only bb13752..HEAD -- src tests` devolve vazio), então o número do pin
vale para a árvore resultante **por identidade de árvore**, não por medição nova, e não se pede re-corrida.

A posição na fila serializada é exceção de ordem registrada **antes** de qualquer linha (mandato 4): a
fila ficou **09 → 10 → 15 → 14 → 11 → 19 → 16 ✅ → 12 ✅ → 17 → 18 → 20 → 13**, e a 16 já cumpriu a sua
posição (`9b2c65a` código, `bb13752` registro) e a 12 o mesmo (ponta de código `d80ac20`, pouso `fa94cb5`),
então a **fila viva de hoje** é **17 → 18 → 20 → 13**. A 20 vem **depois** da 18
porque as duas escrevem [`src/world/block_defs.gd`](src/world/block_defs.gd): a 17 gasta o id 18 (`SLAB`),
a 18 gasta o 17 (`PLANT`), os ids 9–18 continuam reservados por documento
([src/world/block_defs.gd:10-24](src/world/block_defs.gd#L10-L24) com `COUNT = 23` em [`:37`](src/world/block_defs.gd#L37))
e drop de criatura **não pode** encostar nessa reserva — entra a partir de 23, na mesma tabela que as
duas anteriores acabam de renumberar. Vem **antes** da 13 porque árvore genealógica sobre **uma** única
espécie escreveria o que já existe; a 13 continua última pelo motivo já registrado — nenhuma mudança de
`Channel.COUNT` no meio da fila — e a 20 não toca canal nenhum: o canal de morte continua sendo débito
do dossiê 03. Consequência de versão declarada agora, não depois: nada deste registro encosta em
`Channel.COUNT` ([src/world/aether_field.gd:9](src/world/aether_field.gd#L9)), `FORMAT_VERSION`
([src/persistence/tick_journal.gd:4](src/persistence/tick_journal.gd#L4)) nem `GEN_VERSION`, e uma
corrida com espécies novas **não** reproduz os hashes publicados — porque `mind.kind`, `intent` e as
crenças ordenadas entram na projeção ([src/persistence/tick_journal.gd:35](src/persistence/tick_journal.gd#L35))
e o **estado** mudou, não a projeção.

Quatro afirmações do prompt a leitura devolve diferente, e duas metades dele a árvore já pagou. (1)
"Drops são fracos" não: **não existem**. O `die()` do lobo escreve BLOOD e FEAR
([src/entities/wolf.gd:1331-1332](src/entities/wolf.gd#L1331-L1332)), arma o timer de cadáver
([:1333](src/entities/wolf.gd#L1333)) e só então emite `died` ([:1334](src/entities/wolf.gd#L1334)).
(2) O sinal **não** é órfão — tem **dois** consumidores em `src/`, e nenhum deles é um item:
`_on_wolf_died` ([src/main.gd:528](src/main.gd#L528) conecta, corpo em [`:1128-1133`](src/main.gd#L1128-L1133)) só
soma `stats["wolves_felled"]`, e o diretor de áudio toca `wolf_died`
([src/audio/audio_director.gd:219](src/audio/audio_director.gd#L219) conecta, corpo em [`:491-492`](src/audio/audio_director.gd#L491-L492));
a conclusão do prompt fica de pé, o motivo dela não. (3) "Lobos presos diante de bloco" era a pauta da
**19**, que pousou: hoje o impulso sai em [src/entities/wolf.gd:1247](src/entities/wolf.gd#L1247). (4) O
leito `amb_birds` tocando sem nenhuma ave no mundo **não** é defeito do tipo da 19 — é cama de ambiência
de campo aberto, correta como ambiência; o que ela prova é que o mundo já promete céu vivo. O que a
re-derivação acrescentou e a pauta não citava quando foi escrita: **a 16 deu toca à matilha** — `var _dens`
([src/main.gd:149](src/main.gd#L149)), `den_components()` ([:759](src/main.gd#L759)) publicado no
`diagnostics()` ([:1446](src/main.gd#L1446)), `Wolf.den`
([src/entities/wolf.gd:186](src/entities/wolf.gd#L186)) com a chave `den` já no disco
([`:1388`](src/entities/wolf.gd#L1388), lida em [`:1421`](src/entities/wolf.gd#L1421)) — território que
mexe no §3.9 da página e em nenhuma das quatro afirmações acima.

Disso saem dois furos novos, ambos com dono escrito antes de qualquer linha. **#24**: o
[docs/design/04-local-ai-architecture.md:44](docs/design/04-local-ai-architecture.md#L44) declara
`[DECIDED]` que "nós são instanciados por espécie/archetype, não por entidade", com uma BT `.tres`
compartilhada por 1000 lobos e o estado no `Blackboard` — e na árvore não há **nenhum** `.tres` em `src/`
(o único do repositório é `default_bus_layout.tres` na raiz, layout de barramento de áudio), não existe
classe `Blackboard` — a palavra só aparece num comentário de `src/`,
[src/ai/behavior/bt_tree.gd:3](src/ai/behavior/bt_tree.gd#L3), que é justamente a promessa, não o
mecanismo; o estado chega como `Dictionary` literal inline no tick,
[src/entities/wolf.gd:923](src/entities/wolf.gd#L923) — e cada `Wolf` constrói a própria árvore: `setup()`
([:303](src/entities/wolf.gd#L303)) chama `_build_tree()` ([:322](src/entities/wolf.gd#L322)), corpo em
([:426](src/entities/wolf.gd#L426)) — e o comentário de [src/ai/behavior/bt_tree.gd:2](src/ai/behavior/bt_tree.gd#L2)
repete a promessa. Dono: perna 20 §3.5, com a checagem `arvore_por_arquetype` pagando o número. **#25**:
`tests/audio_test.gd.uid` e `tests/audio_live_probe.gd.uid` estão fora do git enquanto todos os outros
scripts estão (`src` 30/30, `tests` 7 de 9), então todo clone limpo mostra duas linhas `??` depois do
`--import`; nenhuma cena os referencia por `uid://` — [tests/audio_live_probe.tscn:3](tests/audio_live_probe.tscn#L3)
usa `path=` — então é sujeira de instrumento, não defeito de execução. Dono: arrumação do dono do repo;
esta branch **não** os comita. Nenhuma linha de código da perna 20 foi escrita:
`feat/mobs-autonomos-e-ecossistema-20` não abre antes de a 18 pousar.

**Registro de 2026-11-23 (2) — o código da perna 12 pousa na `main`, e a fila perde o elo da frente.** Nada
aqui é exceção de ordem nem gate de fase: a autorização usada é a nomeada das pernas anteriores — `merge
--no-ff` na `main` e `push`, com gate de fase continuando do dono (mandato 4). A perna era a da vez, foi
aberta da `main` no ponto atual (`dcbcbe8`) e pousou nele: `git merge --no-ff feat/bicho-cavando-12` →
**`fa94cb5`**, pais `dcbcbe8` e `d62c066`, **46 arquivos, +6 013/−793**, com o código em
`src/entities/wolf.gd` (+277/−8), `src/entities/voxel_body.gd` (+12/−4) e
`tests/aether_reactions_test.gd` (+1 119/−1). O número pineado é o do **clone limpo** de `fa94cb5` com
`--import` frio: suíte **255 checagens / 0 falhas / 61,7 s** e runner de reações **283 / 0 / 34,218 s**
(com `283/283`, `65/65` e `trips_solo=0 trips_matilha=0`); a árvore mergida re-rodada dá **255 / 0** duas
vezes, runner **283 / 0**, RNG **27 / 0** e journal **128 / 0**. As árvores do pin são `f77c1961…` (`src`)
e `4855f0e8…` (`tests`) — **diferentes** das do pouso da 16 (`64f137bc…` / `88a1541c…`), porque a 12 escreve
código, e o merge não acrescenta nada sobre a ponta medida: `git diff --name-only d62c066 fa94cb5` devolve
vazio. O que a perna entrega, lido no que corre: um voxel **gerado** some por ação do lobo sem input do
jogador, fica em `world.edits`, e a malharia disso está medida no runner antes de qualquer festa; as
**nove** checagens do cavar estão no runner (censo 240 → **283**); o **furo #22** (bancada apontando para o
ar) fica pago pela cláusula de proveniência `not world.edits.has(pos)`, com a checagem
`cavar_nao_toca_construcao_alheia` pagando o número. Duas coisas esta passada abre e não fecha. (1) O
**vermelho intermitente** do espalhamento voltou a não ter dono: a atribuição de carga que a rodada da
ponta escreveu dependia de um amostrador gitignored que filtrava `QuantumEngine` — o app de áudio da JBL —
em vez do processo Godot, e nenhuma porcentagem impressa sustenta a frase; isso é o **furo #31**, e a regra
de casa que ele violou é "filtrar por `ExecutablePath` dentro do projeto, não por nome de processo". O
critério da régua (25 ms) não se moveu e nada foi silenciado. (2) `block_changed` continua **sem consumidor
nenhum** em `src/` — a árvore do pouso tem exatamente a declaração e o emit — e quem assina o sinal é a 17.
A fila serializada passa a **17 → 18 → 20 → 13**: o elo seguinte é `feat/fisica-de-blocos-que-caem-17`, e o
gate dele nasce vermelho em `queda_move_a_celula` pelo motivo já registrado — nenhuma linha de queda existe
ainda. **A fila P0/P1 continua aberta**: budget HOT sem medição, alocação do caminho quente sem colheita e
censo multi-semente sem corrida seguem sendo exatamente os elos que a 12 não toca. `Channel.COUNT`,
`FORMAT_VERSION`, `GEN_VERSION` e a projeção do `TickJournal` não foram tocados por esta perna. A seção
`O pouso da 12` de [docs/melhorias-status.md](docs/melhorias-status.md) traz as dez corridas, o par de
testemunhas do vermelho e as três réguas com as linhas literais.

**Extensão de 2026-11-23, autorizada pelo dono na própria conversa — oráculo nativo em GDExtension.**
O pedido chega como um prompt de cinco fases ("Aetherfall: Elevação da IA Local para Outro Nível") e
entra no "dentro" como
[`docs/planos/22-oraculo-nativo-gdextension.md`](docs/planos/22-oraculo-nativo-gdextension.md), branch
`feat/oraculo-nativo-gdextension-22`, dono o agente `oraculo-nativo-22`. A regra de ouro dele, escrita
no topo da página como cláusula verificável: nenhuma camada de linguagem move pé, aplica dano ou
escreve diretamente no ledger — a mente propõe, as regras determinísticas dispõem. O escopo autorizado
é a **Fase 1** (o transporte do oráculo sai do HTTP e passa a ser uma extensão C++ com llama.cpp
embutido no processo, em `native/af_mind/`); as Fases 2–5 — memória de qualidade, adaptação por
bandit, LOD e orçamento, ferramentas e observabilidade — ficam autorizadas **como pauta dentro dessa
mesma perna**, cada uma com gate próprio e nenhuma linha escrita antes de a anterior fechar o dela.
O que o prompt nomeia e este registro **não** autoriza: P2, facções, co-op, progressão, chefes e o
"Sistema Operacional (Obragem)", que o próprio dono adiou. `Channel.COUNT`
([aether_field.gd:9](src/world/aether_field.gd#L9)), `FORMAT_VERSION`
([tick_journal.gd:4](src/persistence/tick_journal.gd#L4)) e `GEN_VERSION` continuam intocados.

A posição na fila serializada era exceção de ordem registrada **antes** de qualquer linha (mandato 4)
e **foi movida pelo dono em 2026-11-23**, com a palavra dele — "pode continuar", depois de eu explicar
que o esqueleto não vinha porque a perna não abria antes da 18. A fila passa a **22 → 17 → 18 → 20 → 13**.
A razão que punha a 22 atrás da 18 — obrigar a 18 a re-rodar o gate com um `HTTPRequest` a menos na
árvore — não sumiu; passa a **aceita**, e o preço é que 17 e 18 rebaseiam numa árvore onde o transporte
do oráculo já mudou (item 5 de "Branches": re-rome o gate). Antes da 20 porque as duas escrevem a mesma
frase de contrato sobre o oráculo; a 13 continua última: nenhuma mudança de `Channel.COUNT` na fila.

O que a Fase 0 desta perna mediu, e o que isso mudou no plano (§1 e §8 da página): o MSVC **existe** e a
leitura anterior — "nenhum VS instalado" — estava errada
porque o `.bat` da sonda fazia `call vcvars64.bat >nul` e media `%ERRORLEVEL%` **depois** do redirect;
o instrumento imprimiu o código da própria casca. Isso é o **furo #32**, e a régua dele é "um redirect
entre o `call` e o `echo %ERRORLEVEL%` lê o redirect, não o compilador". Medido também: as DLLs do
runtime carregam dentro de um processo comum e veem a GPU (`reg_count` 3 — RPC, Vulkan, CPU; `dev[0]`
Vulkan0 = RX 9060 XT), o cabeçalho de interface do GDExtension 4.7.2 é **gerado** pelo SCons do próprio
Godot (143 170 B, não baixável como arquivo) e o export-set pinado não contém
`ggml_backend_buffer_type_get_base_buffer` nem `llama_params_get_fit_params` — os dois nomes com que o
prompt descrevia a memória fina (`model_oversave`) e o ajuste automático de parâmetros. Consequência
escrita antes do código: nenhuma linha de `native/` compila contra documentação; o gate de **link** da
Fase 1 (§1.3, §5.1) é quem decide a escolha de símbolo.

O **Passo 1 (a)** da mesma perna (branch `feat/oraculo-nativo-gdextension-22`, §12 da página) reescreveu
três frases dessa medição com número na mesa, e nenhuma delas é cosmética. "VS 2022 Community,
`cl.exe` 19.44.35207" somava duas grandezas e escolhia uma entre três instalações: `14.44.35207` é o nome
da **pasta** do toolset, a versão do `cl` é `19.44.35228`, e a máquina tem **três** instalações com as três
consultas `-latest` do vswhere **divergindo** entre si — é o **furo #34**, e a regra do `build.bat` é nomear
caminho e toolset, não perguntar qual é o mais novo. Fora da casca do `vcvars64.bat` o `link` que resolve no
PATH é o `link.exe` do Git (GNU coreutils 8.32, que cria hard link de arquivo): **furo #35**. E a testemunha
de 4.7.2 que o §1.4 da página usava (`GDExtensionInitializationFunction`, `GDEXTENSION_VARIANT_TYPE_*`) existe
idêntica no cabeçalho do godot-cpp 4.4.1 — o que discrimina é `GDExtensionClassCreationInfo6`,
`GDExtensionClassCreateInstance3` e `GDExtensionInterfaceClassdbRegisterExtensionClass6`, e não há
`api_version` em lugar nenhum. O gerador do cabeçalho não tem CLI (`run(target, source, env)`, emissor do
SCons): a reprodução foi **executada** com um shim de 11 linhas e o `cmp` saiu com exit 0 contra o arquivo
arquivado, e o `_copyright` de 27 linhas do JSON **não** chega ao fruto — vendorizar o cabeçalho é
distribuí-lo sem licença dentro, então a atribuição passa a ser linha nossa em
`THIRD_PARTY_LICENSES.md`. Nada disto é código da Fase 1 — a branch desta passada é documento puro.

**Extensão de 2026-11-24, autorizada pelo dono na própria conversa — elevação visual, cinco fases, e a
regra dele: só visual.** O pedido chega como o prompt "Aetherfall: Elevação Visual (Texturas + Água +
Atmosfera)" e entra no "dentro" como
[`docs/planos/23-elevacao-visual-agua.md`](docs/planos/23-elevacao-visual-agua.md), branch
`feat/elevacao-visual-agua-23`, dono o agente `visual-agua-23`. A cláusula verificável dele, escrita no
topo da página como cláusula e não como intenção: **"Não tocar na IA ou na lógica de gameplay neste
prompt — só visual"**, e ela é a mesma forma da regra de ouro da perna 22 — nenhuma camada nova move pé,
aplica dano ou escreve no ledger. Aqui isso virou checagem com número (§5.1 `fx_nao_escreve_o_mundo`:
`world.edits` inalterado na janela com salpico, `Channel.COUNT` == 3), não declaração. O escopo
autorizado é a **Fase 1** (água: shader de superfície com ondulação procedural, refração e reflexão de
tela, cor por profundidade, Fresnel, caústicas; partículas de margem, salpico de entrada e bolhas); as
**Fases 2→5** — chuva e superfícies molhadas, vegetação viva com vento, atmosfera, materiais dos blocos —
ficam autorizadas **como pauta dentro dessa mesma perna**, cada uma com gate próprio e nenhuma linha
escrita antes de a anterior fechar o dela, exatamente como a 22 recebeu as cinco fases dela. O que o
prompt nomeia e este registro **não** autoriza: texturas 4K ou PBR completo, água hiper-complexa que
estoure o frame, mistura de estilo e abandonar a linguagem voxel — os quatro "não" do prompt, lidos como
§6 da página. `Channel.COUNT` ([aether_field.gd:9](src/world/aether_field.gd#L9)), `FORMAT_VERSION`
([tick_journal.gd:4](src/persistence/tick_journal.gd#L4)) e `GEN_VERSION` continuam intocados, e nenhuma
linha de `src/ai/`, `native/`, `src/entities/wolf.gd` ou `block_defs.gd` é escrita por esta perna.

A posição na fila serializada é exceção de ordem registrada **antes** de qualquer linha (mandato 4). A
fila viva era **22 → 17 → 18 → 20 → 13**; passa a **23 → 22 → 17 → 18 → 20 → 13**, com a **22 parada
onde está e em voo** — `feat/oraculo-nativo-passo2b-22` tem trabalho **não commitado** em
`native/af_mind/` nesta árvore, e é por isso que a 23 abre **em worktree separado**, da `main` no ponto
atual (`b0ed929`), sem tocar a árvore primária nem o trabalho da 22. O motivo de a 23 vir na frente da 17
não é preferência: o dono pediu esta perna agora e mandou aplicar. O preço é o mesmo que a 22 aceitou —
17 e 18 rebaseiam numa árvore onde o material da água e o `COLOR` dos vértices de água já mudaram, e cada
uma **re-rome o gate** na árvore resultante (item 5 de "Branches"). O choque lido antes de abrir:
`src/main.gd` é de escritor único e a 22 também o toca (o hospedeiro do modelo,
[main.gd:332-367](src/main.gd#L332-L367)); esta perna escreve **três linhas** nele — instantiate do nó de
FX e a linha de diagnóstico.

Quatro afirmações do prompt a leitura da base (`b0ed929`) devolveu diferente, e nenhuma é cosmética. É
a leitura daquele ponto, com o número daquele ponto — as três primeiras já não descrevem a árvore de
hoje, e onde cada uma caiu está no registro do pouso em [`docs/melhorias-status.md`](docs/melhorias-status.md).
(1) "A água é um bloco transparente simples" era **menos** do que a árvore fazia: `_mat_water` era um
`StandardMaterial3D` com `TRANSPARENCY_ALPHA`, sem tempo, sem normal e sem leitura de cena
(`b0ed929:src/world/voxel_world.gd:92-97`), e o único "movimento" do tile era a faixa fixa por linha
(`y % 4 == 0` clareia, `y % 4 == 2` escurece) com **alfa 0,72 escrito no pixel** do atlas
(`b0ed929:src/world/voxel_atlas.gd:162-171`). (2) Não havia **um shader nenhum** no repositório:
`grep -rn "ShaderMaterial\|Shader.new\|gdshader" src tests` devolvia **vazio** na base — e não havia
**uma partícula nenhuma**: o mesmo grep de `GPUParticles3D\|CPUParticles3D\|ParticleProcessMaterial`
devolvia **vazio**. A página 23 é a primeira vez que o projeto tem um e outra, e o gate nasceu vermelho
por isso, não por descrever peça inexistente. (3) "Refração" já tinha onde cair sem mexer no mesher: o
`COLOR` dos vértices do surface de água era **escrito e nunca lido** — a malharia o preenchia com o
`FACE_TINT` da face (`b0ed929:src/world/voxel_world.gd:528-530`, `:635-636`) e `_mat_water` não ligava
`vertex_color_use_as_albedo` (ligavam o opaco `b0ed929:...:88` e o vidro `:104`); isso era o **furo #43** —
a face lateral da água com o tint descartado — e a página escolheu esse canal como portador da máscara
(§3.3). Hoje o shader lê esse canal — [`water_surface.gd:468`](src/world/water_surface.gd#L468) e
[`:510-512`](src/world/water_surface.gd#L510-L512) — e o material que o carrega nasce em
[`voxel_world.gd:597`](src/world/voxel_world.gd#L597) (o acessor público `water_material()` é
[:620-621](src/world/voxel_world.gd#L620-L621); o ponteiro antigo dizia `:131`, linha que nunca foi
nenhuma das duas na árvore do pouso da 23 — classe do #28), com a asserção
de que ele é lido na própria
suíte (§5.1). (4) "Caústicas quando o sol está alto" não tem variável: `_build_environment` escreve um sol
**parado** em `rotation_degrees (-42, 55, 0)` com elevação fixa de ~48° e uma `fog_density` de `0,006`
([main.gd:1508-1543](src/main.gd#L1508-L1543)); não existe clima no projeto, e isso é o que segura a
Fase 2 como pauta e não como código desta perna (§3.9). O que a perna fez com essa afirmação foi
**expor** o sol à água — `_sun_dir` lido do `basis` da luz ([main.gd:1519](src/main.gd#L1519), entregue em
[:174](src/main.gd#L174)) — sem tocar no `Environment`, que é da Fase 4.

Uma consequência de instrumento, escrita antes do código porque é ela que divide o gate: **headless não
exercita o `RenderingDevice`, então nenhuma corrida da suíte pode afirmar que o shader compila.** O
mandato 1 não permite publicar "shader ok" com o número de uma corrida que não compila nada, e por isso a
página separa as duas provas — **nove** checagens estruturais em `tests/smoke_test.gd` (§5.1) e uma **sonda
com janela** em `.tools/` (§5.2) que é a única que grepa `SHADER ERROR` do stdout e compara dois PNGs do
mesmo enquadramento em instantes diferentes de `TIME`. A sonda rodou, nos dois braços, e o que ela devolve
é o par que dá sentido ao número: `SHADER ERROR` **0** com a GPU real ligada, e `fracao_ge3` **0,8471** dos
9 216 pixels da caixa nesta árvore contra **0,0000** no controle em `b0ed929`, onde os dois PNGs têm o
mesmo SHA-256. `Channel.COUNT`, `FORMAT_VERSION`, `GEN_VERSION` e a projeção do `TickJournal` não mudam com
esta perna; o que a cláusula `fx_nao_escreve_o_mundo` paga é o estado, porque a não-determinismo da
simulação ao vivo já está registrado no mandato 3.

**Registro de 2026-11-24 — o código da perna 23 pousa na `main`, e a fila perde o elo da frente.** Nada
aqui é exceção de ordem nem gate de fase: a autorização usada é a nomeada das pernas anteriores — `merge
--no-ff` na `main` e `push`, com gate de fase continuando do dono (mandato 4). A perna era a da vez, foi
aberta da `main` no ponto atual (`b0ed929`) e pousou sobre o que a `main` tinha entretanto — o pouso do
Passo 2 (b) da 22: `git merge --no-ff feat/elevacao-visual-agua-23` → **`05e8917`**, pais `c05f1df` e
`3c7aae9`, **57 arquivos, +4 422/−655**, com o código em dois arquivos novos
([`src/world/water_surface.gd`](src/world/water_surface.gd), 237 linhas, e
[`src/rendering/water_fx.gd`](src/rendering/water_fx.gd), 352), em `src/world/voxel_world.gd` (+71/−10),
`src/main.gd` (+22) e `tests/smoke_test.gd` (+372).

A cláusula do dono — **"só visual"** — foi conferida contra o diff, não contra a frase: os sete arquivos
que o merge escreve em `src` e `tests` são os cinco acima mais os dois `.uid`, e `git diff --name-only
c05f1df 05e8917 -- src/ai src/items native` devolve **vazio**. É a primeira vez que o repositório tem
**um** shader e **uma** partícula, e as duas coisas estavam medidas como ausentes antes de abrir branch
(§2 da página, os dois greps vazios em `b0ed929`). O que decide a cláusula em execução é
`fx_nao_escreve_o_mundo`, com a linha literal da corrida (`edits_globais=0->0  eter_seco=0.000000
eter_salpico=0.000000  canais=3`), e o que decide o furo **#43** — fechado por este pouso, com dono que
era esta perna — são `material_da_agua_e_shader` (`shader=true  surface=1  declarados=16  gravados=14
sem_fonte=0`) e `mascara_de_onda_do_bloco_isolado` (`verts=24  tri=12  mascarados=12  fora_do_plano=0`):
o `COLOR` que a malharia já escrevia passou a ser lido pelo vértice. `agua_nao_muda_a_malha` existe
justamente para o re-rome de 17 e 18 não achar o número de triângulos deslocado por causa alheia, e ela
devolve `base=214448  espelho=214448  sessao=214448`. As nove checagens, cada uma com a linha literal,
estão na seção `O pouso da perna 23 na main` de
[`docs/melhorias-status.md`](docs/melhorias-status.md).

O número pineado é o do **clone limpo** de `05e8917` com `--import` frio: suíte **264 checagens / 0
falhas / 53,6 s** (amostrado) e **53,8 s** (silencioso), runner de reações **289 / 6 / 34,988 s** com
`FALHA censo de checagens | 289/296`, RNG **27 / 0 / 2,675 s** e journal **128 / 0 / 5,983 s**. As
árvores do pin são `3c436fb6d6f3…` (`src`) e `8decf7d42e3c…` (`tests`), **iguais** às da ponta `3c7aae9`
— `git diff --name-only 3c7aae9 05e8917 -- src tests docs` devolve vazio, o merge não acrescenta nada
sobre o que foi medido. Os **seis** vermelhos do runner não são desta perna e têm controle, não adjetivo:
a corrida da base `c05f1df` num clone limpo devolve o **mesmo** rodapé com as **mesmas** cinco linhas
(`extensao_carrega_classe` ×4 e `extensao_pack_no_processo`), que são checagens da 22 falhando onde
`native/` não existe — é o **furo #38**, decisão do dono, e a suíte de lá dá **255 / 0**. A prova com
janela, que é a única que pode dizer que o shader compila, deu `SHADER ERROR` **0** dos dois lados e
`fracao_ge3` **0,8471** contra **0,0000**, com os dois PNGs da base no **mesmo** SHA-256.

Duas coisas este pouso abre e não fecha. (1) **A régua de 25 ms deu um vermelho** —
`pior passo=25,76 ms` uma vez em dez corridas da árvore mergida, com `264 checagens 1 falhas 57,8 s`. Nada
foi silenciado e nenhum teto se moveu; **a atribuição continua aberta, escrita assim**, porque nenhuma
porcentagem medida nesta passada cai sobre a janela daquela corrida — ela não foi amostrada. O
instrumento que o **furo #31** cobrava foi escrito agora, obedece a regra dele (filtrar por
`ExecutablePath` dentro do projeto) e achou um furo próprio no caminho: **#44**, a chave da tabela de
desempenho é `IDProcess`, não `ProcessId`, e o join comparava `$null` — 143 linhas de `cpu=-1` que
pareciam testemunha e eram constante. Fica como débito com dono: a próxima perna que rodar a suíte nesta
árvore roda com o amostrador ligado e arquiva o par. (2) As **Fases 2→5** do prompt continuam autorizadas
como pauta, com **nenhuma** linha escrita, e o §3.9 da página diz o que cada uma exige que hoje não existe
(`Weather` como dono de estado, `Environment` versionado, o canal livre no `COLOR` opaco, normal/roughness
por bloco). Nada encosta em `Channel.COUNT`, `FORMAT_VERSION`, `GEN_VERSION` nem na projeção do
`TickJournal`, e `block_changed` segue sem consumidor em `src/` — débito da 17.

As três réguas rodaram na árvore dos documentos deste pouso e o ponto fixo é log arquivado:
`python tools/check_doc_anchors.py` dá **40 arquivos · 3 163 ponteiros · 209 rótulos · 3 534 links** com
**5** casos objetivos — os mesmos cinco `../.tools/...` gitignored da base, que dava **39 · 3 079 · 209 ·
3 417** com os mesmos **5**. Antes do conserto eram **22**, e os 17 novos são a **nova face do furo #28**
contada por régua: um rótulo cujo corpo se moveu 16 linhas para frente e um número de linha que hoje é
branco são invisíveis para a varredura numérica da casa, que mexe em ponteiro e não em frase.
`verify_plan_cites.py` no corpus de **51** arquivos dá **3 012 / 76 / 0** contra **2 930 / 75 / 0** da
base, e o septuagésimo sexto é a própria frase que lista as ausências contando a si mesma.
`verify_plan_ids.py` na página 23 dá **97** identificadores com **10** ausentes, conferidos um a um e
todos da classe "peça que a página declara comprar". A fila serializada passa a **22 → 17 → 18 → 20 →
13**: a 23 sai da frente, o elo seguinte é `feat/oraculo-nativo-gdextension-22`, que continua em voo na
árvore primária com trabalho não commitado em `native/af_mind/`.

**Registro de 2026-11-25 — a Fase 2 do dossiê 23 abre como código. Nenhuma autorização nova e nenhuma
posição de fila muda.** A autorização usada é a do registro de 2026-11-24, que pôs as Fases 2→5 "como
pauta dentro dessa mesma perna, cada uma com gate próprio e nenhuma linha escrita antes de a anterior
fechar o dela": a Fase 1 fechou o gate dela e pousou (`05e8917`), então a Fase 2 é a da vez. O corte está
escrito em [`docs/planos/23-elevacao-visual-agua.md`](docs/planos/23-elevacao-visual-agua.md) §3.10, o
gate em §5.3 e a sonda em §5.4, e este registro é **anterior** a qualquer linha de `src/` (mandato 4).
A fila serializada continua **22 → 17 → 18 → 20 → 13** — Fase dentro de perna não é elo novo.

Quatro coisas a leitura da árvore de abertura (`eb218fe`) devolve diferente do que a pauta dizia, e
nenhuma é cosmética. (1) A pauta (§3.9) afirmava que a Fase 2 "reabre a discussão do §3.1"; a cláusula do
§3.1 é *"quando existir mais de **um** `.gdshader` no projeto"*, e o segundo material desta fase, como o
primeiro, nasce de uma constante `.gd`. Arquivos `.gdshader`: **0 antes, 0 depois** — a discussão não
reabre, e a página corrige a si mesma com o número impresso (§5.3, primeira linha). (2) O que a Fase 2 reabre
é outra cláusula, a do §3.3 braço (a): na árvore de abertura o `COLOR` do grupo opaco escreve
`Color(bright, bright, bright, 1.0)` (`eb218fe:src/world/voxel_world.gd:689`) e o consumidor é um
`StandardMaterial3D` com `vertex_color_use_as_albedo` (`eb218fe:src/world/voxel_world.gd:93`), que
multiplica **RGB** e não tem transparência ligada — o alfa é canal escrito como constante e lido por
ninguém, do mesmo achado do furo #43, mas desta vez **usado** como portador da exposição de céu. Com o A
gasto, o vento da Fase 3 perde o canal livre que a pauta lhe oferecia e passa a ter comprador real para o
atributo custom (`ARRAY_DATA`) do §3.3. (3) O pool de anéis do §3.6 ganha o **segundo comprador** que o braço rejeitado do §3.7
registrava como inexistente: a porta é `WaterFx.ring_at()`, com origem e recusa
contadas, e não um segundo pool. (4) O choque em `src/main.gd` deixou de ser previsto e passou a ser
lido: a 22 escreveu **14 linhas** ali desde a base desta fase (`git diff --stat eb218fe..1b5ff5f --
src/main.gd` = 14 inserções, `git worktree list` dando a árvore primária em `feat/oraculo-nativo-passo5-22`),
e os dois lugares que ela tocou são os dois que esta fase usa — uma linha no bloco de nós de render em
`_ready` (~:213) e o fim de `_start_journal_from_args()` (:1270), onde o `--weather=` entra. Worktree
separado (`.qoder/worktrees/elevacao-chuva-23f2`), escritor único por arquivo por branch, e **re-rome do
gate na árvore resultante** (item 5 de "Branches") continuam sendo o preço aceito, não uma preferência.

Disso sai um furo novo, com dono escrito antes da linha: **#47** — a sonda com janela da Fase 2 produz
recortes PNG dentro do projeto, e foi exatamente assim que o **#45** nasceu (os quatro
`caixa-*.png` de `docs/evidence/elevacao-visual-agua-23` commitados sem `.png.import`, todo clone limpo
imprimindo `??` depois do `--import`). Esta fase **não repete o passo**: a pasta nova de evidência leva
um `.gdignore`, que demonstra o conserto local em uma pasta e **não** fecha o #45. A régua foi relida
nesta árvore e o escopo do #45 é **menor** do que a pauta do pouso da 22 fazia crer: dos **29** PNGs e
**1** SVG rastreados, **quatro** arquivos estão sem sidecar e os quatro estão em
`docs/evidence/elevacao-visual-agua-23`; `docs/evidence/fp-hand` tem **14** `.import` versionados,
`docs/media` **11**, `assets/` **51** e o `icon.svg` da raiz tem o dele — ou seja, o débito é de quatro
arquivos, não de três pastas, e a arrumação neles continua sendo do dono do repositório.
Consequência de versão declarada agora, não depois: `Channel.COUNT`,
`FORMAT_VERSION`, `GEN_VERSION` e a projeção do `TickJournal` não são tocados, e a expectativa explícita
desta fase é que uma corrida com chuva **reproduza** os hashes publicados — chuva visual não move
`intent`, crenças, edições nem canais; se o hash se mover, o defeito é desta perna e a testemunha é a
assinatura por coluna da checagem `chuva_nao_escreve_o_mundo`. Nenhum gate de fase se fecha aqui, e a
fila P0/P1 (budget HOT, censo multi-semente, bake-off de AF) continua aberta.

**Emenda do mesmo dia, escrita com a corrida na mesa (dossiê 23 §5.4 e a rodada "Rodada 2026-11-25 (2)"
de [`docs/melhorias-status.md`](docs/melhorias-status.md)).** A frase acima sobre reproduzir hashes estava
mais forte que o instrumento e é corrigida aqui, não no commit histórico: o mandato 3 desta casa já mediu
que **a simulação ao vivo não é determinística** — dois runs da mesma árvore, sem chuva nenhuma, dão `hp`,
Éter e pior passo diferentes — então não existe par que valide "hash igual com e sem chuva", e nenhum foi
corrido. O que existe, e foi medido, é o antecedente estrutural: os três nós novos não seguram referência
a `AetherField`, `VoxelWorld` ou `Player` (`fx_sem_eter=true rain_sem_eter=true weather_sem_eter=true`,
`world_refs=0 eter_refs=0 player_refs=0`), `Channel.COUNT` continua **3** e nenhuma linha de
`src/persistence/` foi tocada (`git diff --name-only eb218fe..78742d6 -- src/ai src/items native
src/entities/wolf.gd src/world/block_defs.gd src/persistence` devolve vazio). A corrida pareada com
`--tick-journal=` nos dois braços fica registrada como **débito**, não como feito. Duas coisas mais saem
da rodada: o **#46** desta perna virou **#50** e o **#47** escrito no `_steps` virou **#49** — colisão de
índice, o primeiro com o `load_pack` síncrono da 22 já publicado na `main`, o segundo com o próprio #47 do
parágrafo acima — e a banda de indiferença do material opaco **não** coube na banda pequena: 0,9803 contra
um chão de instrumento de 0,0000, com causa nomeada em dois instrumentos (a segunda decodificação sRGB que
o `StandardMaterial3D` fazia) e o **furo #48** aberto para o `_mat_glass`, que ficou na outra matemática.

Uma terceira coisa sai da mesma rodada e é regra de conduta, não número: **as réguas de timing desta
máquina não são comparáveis entre janelas**. A régua de 25 ms do `espalhamento_nao_estoura_o_passo` deu
12,94–15,48 ms nas sete corridas da manhã e **31,33–32,41 ms** cinco horas depois na mesma árvore — e a
base `eb218fe`, sem nenhuma linha desta fase, deu **30,80–31,26 ms** na mesma janela, com o rodapé da
corrida quase parado (+1,4% a +4,1%) e o pico do passo em ×2,1. O amostrador do **#31**, ligado agora
como o débito do pouso da Fase 1 mandava, mostra um só PID do projeto na janela vermelha e
`CrossDeviceService` a 215–291% de um núcleo. Consequência operacional: **quem publicar um número de
`worst_sim_ms` publica a janela com ele**, e um gate de timing se corre com o amostrador ligado — o
vermelho de hoje não é defeito de nenhuma das duas árvores, e o **#31** continua aberto exatamente
porque falta o par vermelha↔verde da *mesma* árvore com o CPU do Godot nos dois lados.

**Registro de 2026-11-25 — o código da perna 17 pousa na `main`, e o `block_changed` ganha a sua única
leitora.** Nada aqui é exceção de ordem nem gate de fase: a autorização usada é a nomeada das pernas
anteriores — `merge --no-ff` na `main`, com o gate de fase continuando do dono (mandato 4). A perna era
a da vez, foi aberta da `main` no ponto atual (`8bddcab`) e pousou sobre o que a `main` tinha
entretanto: `git merge --no-ff feat/fisica-de-blocos-que-caem-17` → **`95d519a`**, pais `114bcd2` e
`60150ce`, **41 arquivos, +16 758/−19**, com o código em três arquivos novos
([`src/world/block_update_queue.gd`](src/world/block_update_queue.gd) 129,
[`src/entities/falling_block.gd`](src/entities/falling_block.gd) 109,
[`src/entities/falling_block_spawner.gd`](src/entities/falling_block_spawner.gd) 77), `src/main.gd`
+82, [`src/world/voxel_world.gd`](src/world/voxel_world.gd) +19,
[`src/world/block_defs.gd`](src/world/block_defs.gd) +18, [`src/ui/hud.gd`](src/ui/hud.gd) +9, o gate
[`tests/block_physics_test.gd`](tests/block_physics_test.gd) 936 e +8 no runner de reações.

O que ela fecha, lido no que corre: o débito que a perna 12 abriu — `block_changed` **sem consumidor**
em `src/` — passou a ter exatamente uma conexão **na árvore daquele pouso** ([`block_update_queue.gd:35`](src/world/block_update_queue.gd#L35),
entre as **7** linhas do `grep -rn block_changed src` em `95d519a`, das quais **4** são comentário — a
`main` deste pouso devolve **12** com **8** comentários e **duas** conexões, porque a perna 26 assinou
o sinal em [`water_sim.gd:232`](src/world/water_sim.gd#L232)), e a checagem imprime
`consumidores_antes_da_perna=1` contra `=0` no vermelho `f338c91`; "a fila não varre" vira número
(`ticks=1000 leituras=0` contra os **20 971 520**/s que a varredura das 1 048 576 células custaria); e
o disco nunca vê bloco em voo é quiesce com `no_disco=6 fantasma_no_disco=0 at_rest=true`. O número
pineado é o do **clone limpo** de `95d519a` com `--import` frio: gate **16 / 0 / 9/9 testes / 25,487 s**,
suíte **278 / 0 / 67,5 s**, reações **364 / 0 / 68,303 s**, RNG **27 / 0 / 2,955 s**, journal
**128 / 0 / 7/7 / 7,002 s**, zero `SCRIPT ERROR` nos 13 logs; as árvores `src`/`tests` do clone são as
da `main` (`2e3e3622…` / `0dc61649…`), iguais às da ponta medida.

Duas leituras desta passada, com a mesa na frente, e nenhuma é cosmética. (1) **O censo não é desta
perna**: 277 → 278 é da 25 e 355 → 364 é da Fase 3 da 22 — a 17 não escreve `tests/smoke_test.gd`
(`git diff --numstat 114bcd2 95d519a -- tests/smoke_test.gd` devolve vazio) e o gate dela vive num
runner próprio, fora dos quatro contratos. (2) **Os 29 vermelhos do runner sem provisionamento são o
furo #38, com os nomes lidos**: `contrato` ×14, `extensao_pack_no_processo` ×7,
`af_cache_determina_replay` ×5, `budget_do_oraculo` ×2 e `budget_do_oraculo_nao_estoura_a_arvore` ×1,
com `grep -c "FALHA.*queda\|FALHA.*bloco"` = **0** no mesmo log.

Dois furos esta passada abre e não fecha, ambos com dono escrito antes da linha. **#56** — o
amostrador de carga que o **#31** cobrava ficava **mudo** quando o `-proj` chegava com barra de
frente: o `ExecutablePath` do `Win32_Process` é invertido, o `StartsWith` nunca casava, e os **11**
logs deste pouso imprimiram `sem-godot-no-projeto` em **100 %** das linhas (90/140/140/60/60/150 na
primária, 45/95/85/15/20 no clone) enquanto havia **quatro** processos do projeto vivos na mesa. Mesma
classe do **#44**: a testemunha vira constante. O conserto está em
[`tools/carga_por_janela.ps1`](tools/carga_por_janela.ps1) e a consequência sai publicada com o número
— **nenhum `worst_sim_ms` deste pouso tem testemunha de janela**, então ele vale como grandeza contra o
teto de 25 ms (14,24–15,62 ms, `perdidos=0` em todas as corridas) e **não** como comparação entre
árvores; o par vermelha↔verde da *mesma* árvore com o CPU do Godot nos dois lados segue sendo débito do
próximo elo que rodar este gate. **#57** — o README manda correr `tests/llm_server_boot_probe.tscn`
([README.md:652](README.md#L652), ficha em [`:768`](README.md#L768)) e a cena foi aposentada no Passo 4
da perna 22 (`5138549`, que levou o `.gd` junto): `ls tests/*.tscn` devolve **3** arquivos e nenhum com
esse nome. Dono: perna 22, que tem o substituto em voo (`tests/load_pack_fase4_test.gd`, ainda solto na
worktree da Fase 4). Esta perna não toca nessas duas linhas: quem aposenta a peça limpa a ficha dela.

Consequência de versão, reafirmada com o diff na mão: `Channel.COUNT`, `FORMAT_VERSION`, `GEN_VERSION`
e a projeção do `TickJournal` não foram tocados (`git diff --name-only 114bcd2 95d519a --
src/persistence src/world/aether_field.gd` devolve vazio) e o que se move é o **mundo** que entra na
projeção — uma corrida com areia caindo não reproduz os hashes publicados, pelo motivo registrado em
2026-11-21. A régua de âncoras rodou na árvore de trabalho: **41** arquivos (o 41º é
`docs/planos/24-malha-orcamento-de-tempo.md`, a pauta nova do dono — **sem commit** naquela medição,
pousada no merge `7435159` —, que sozinha responde por **52** ponteiros, **3** rótulos, **62** links e
**0** casos), **3 420** ponteiros,
**215** rótulos, **4 081** links e **93** casos objetivos, **zero** na página 17 — os 93 são a face
medida do furo **#28** (24 no status, 10 no dossiê 12, 10 no 10-alcateia, 9 no 14, e o resto dividido
entre 13, 16, 19, 09, 20, 18, 23, 15, 11, 07, 06, 01, `docs/engine/simclock` e AGENTS),
aberta por três pousos antes deste: só `8a53b56 → 95d519a` move **+182/−18** em `voxel_world.gd` e
**+232/−25** em `main.gd`. A re-derivação desse corpo é a passada seguinte, com dono por grupo. A fila
serializada passa a **22 → 18 → 20 → 13** (a 22 em voo nas Fases 4–5); a pauta **24**, pedida pelo dono
nesta mesma conversa, entra na frente dela em `docs/pauta-malha-orcamento-de-tempo-24`, com o dossiê
escrito antes de qualquer linha de `src/`. O fecho em documentos fecha a passada:
`docs/pouso-blocos-17` com `456dad9` (o amostrador do **#56**), `ac3a76c` (as 25 evidências e a seção 7
do readback) e `9e35854` (a prosa) pousa no merge **`659173c`**, e a pauta 24 (`eca32ed`) pousa no merge
seguinte **`7435159`**. Entre `95d519a` e `7435159` os arquivos de `src` e `tests` tocados são **zero**
(`git diff --name-only 95d519a 7435159 -- src tests` devolve vazio), então os números do pin valem na
`main` de hoje **por identidade de árvore**, não por corrida nova — nenhuma corrida foi re-rodada nesta
passada, e nada aqui autoriza ler isso como re-medição. Nenhum gate de fase se fecha aqui (mandato 4), o `push` é palavra do dono, e a prova dele
é `git ls-remote --heads origin`.

**Registro de 2026-11-25 (2), autorizada pelo dono na própria conversa — o corte das microtravadas entra
na frente da fila viva.** Ele pediu assim: *"orquestrar o agente responsavel o pq das travadas qeu esta
dando, so falta isso por favor, otimizacao... microtravadas."* A causa já tinha nome e número (Rodada
2026-11-24 (6), o **furo #41**); o que nunca existiu foi o corte, e é ele que esta perna escreve. Entra no
"dentro" como [`docs/planos/24-malha-orcamento-de-tempo.md`](docs/planos/24-malha-orcamento-de-tempo.md),
branch `docs/pauta-malha-orcamento-de-tempo-24` (pauta) → `perf/malha-orcamento-de-tempo-24` (código), dono
o agente `perf-malha-24`. Nenhuma linha de `src/` foi escrita por esta leitura, e a exceção de ordem vem
**antes** dela, como exige o mandato 4.

A fila passa a **24 → 22 → 18 → 20 → 13**, e o elo que saiu dela é fato do dia: a **17 pousou** (`95d519a`,
merge `--no-ff` da `feat/fisica-de-blocos-que-caem-17`). Isso **dissolve** o choque que a pauta deste
registro previa — quando o pedido chegou, a colisão era `src/world/voxel_world.gd`, que a 17 escrevia em
branch viva e obrigava ordem decidida antes da segunda abrir (item 6 de "Branches", o incidente do dossiê
03). Co-escritor do mesher não há. O que a leitura de hoje acrescenta ao preço, e é escrito antes da
primeira linha: a **18** é a segunda consumidora de `set_block` em massa (grama que cresce) e **re-rome o
gate** na árvore resultante do pouso da 24 (item 5), e o teto de tempo dela passa a ser a régua contra a
qual o crescimento é drenado; e a **22 Fase 4** está em worktree próprio
(`feat/oraculo-nativo-fase4-22`) com **+389/−28 não commitados em sete arquivos de código** na ponta
`114bcd2` — conferido por `git diff --numstat HEAD` às 19:15 UTC desta rodada (às 14:42 eram
**+388/−28**), e o número se move porque a perna está em voo; os outros 31 arquivos do diff são
documentos da própria perna —, das quais **+173 em
[`tests/aether_reactions_test.gd`](tests/aether_reactions_test.gd)** — o mesmo runner cujo palco o §5.1 da
página quer reusar — além de `src/tools/` e `tests/load_pack_fase4_test.gd` ainda soltos. Choque de **merge**, não de árvore de trabalho: nenhuma das duas escreve
`voxel_world.gd`, o teto novo mora na classe do loop e não em [`src/main.gd`](src/main.gd), e se a 22 Fase
4 pousar primeiro o censo soma-se re-medido na árvore resultante (página §7.5).

Duas leituras desta passada mudam a forma do gate, e nenhuma é cosmética. (1) **A medição publicada é de
outra árvore.** `8a53b56` → `95d519a` são **+182/−18** em `src/world/voxel_world.gd` e **+232/−25** em
`src/main.gd` (`git diff --numstat`), e boa parte do mesher é a água da perna 23 pôr leitura de coluna por voxel dentro do mesher
(`95d519a:src/world/voxel_world.gd:591` na base medida — no HEAD da branch a mesma leitura
declarada está em [:909](src/world/voxel_world.gd#L909) e consumida em
[`971-974`](src/world/voxel_world.gd#L971-L974); o local hoje se chama `flags` — `water_flags` é o
nome do **parâmetro** que o recebe em `_emit_face` ([:1591](src/world/voxel_world.gd#L1591))). O `52–78 ms` por chunk e o
`192,20 ms` de pior quadro eram `[MEASURED]` de `8a53b56` e **deixaram de ser hipótese**: a re-medição
existiu, rodou em `95d519a` às 14:46–15:05 desta passada e está arquivada em `.tools/med51_*` com vínculo
de revisão antes/depois — chunk único **45,04 – 152,74 ms** (128 amostras, e o *mínimo* já é 7,4 quadros
de piso), piso do quadro 6,06 ms com **0** travadas, composta da mesa **10 285,48 ms** contra os
`8 333,32 ms` de `8a53b56`. Item 6 do ciclo de trabalho cumprido, e a régua nova do §4 do dossiê 07 passa a
comparar contra 10 285,48, não contra o número velho. (2) **Um teto de tempo compra quadro às custas de
fila, e a casa já tem instrumento para cobrar isso.** `_mark()` carimba o chunk na primeira edição
(`95d519a:src/world/voxel_world.gd:349-361`, hoje em
[:1194-1212](src/world/voxel_world.gd#L1194-L1212), com o comentário "o atraso ate o jogador ver o bloco
trocado"), `_record_edit_cost()` fecha a conta no fim de `build_chunk_mesh`
(`95d519a:...:367-374`, hoje em [:1222-1233](src/world/voxel_world.gd#L1222-L1233)) e `edit_mesh_cost()`
publica `count`/`worst_us`/`mean_us`/
`pending` (`95d519a:...:381-390`, hoje em [`:1243-1257`](src/world/voxel_world.gd#L1243-L1257), e desde
`99bbbde` também `mean_build_us`, o trabalho, além do span; no `diagnostics()` em
[main.gd:1463](src/main.gd#L1463)). Somado à métrica composta do dossiê 07 — `mesh_ms + 52·mean_us`, com a
referência A da mesa em **8 333,32 ms** — isso significa que o corte **não pode** ser aceito por um número
só: baixar o pior quadro movendo a composta para cima é trocar de vítima, não otimizar. A página escreve o
gate com três checagens (`malha_orca_tempo_e_nao_itens`, `corte_nao_cobra_latencia_maior_que_o_pico`,
`orcamento_de_malha_tem_nome_e_origem`) e diz que a **saída idêntica do mesher não ganha checagem nova**
porque o bake-off já confere `corpo do mundo == SHA de referencia` e os triângulos
(`95d519a:tests/af_bakeoff.gd:169` na base; no HEAD da branch é
[:260](tests/af_bakeoff.gd#L260)) — checagem que não pode falhar é remoção de código
adiada.

O fork estava registrado com o número que reabre cada braço, não com adjetivo — e a medição de hoje
**exercitou** a cláusula, o que é o ponto desta regra: **A** = teto de tempo no `process()` de
`95d519a:src/world/voxel_world.gd:228-236` (o `process()` do HEAD com o corte é
[:784-835](src/world/voxel_world.gd#L784-L835)), **rejeitado sozinho** pela corrida — o
`break` sem fatia apenas impede pagar duas vezes, e nenhum chunk deste mundo cabe em 10,4 ms quando o
**mais barato** das 128 amostras custa 45,04 ms; **B** = A mais fatia reatável de um chunk, **o braço que a
cláusula escolheu**, porque ela pedia "chunk único ≥ 33,3 ms" e a medição devolveu 128 de 128 acima disso.
Custa um artefato visual novo (o chunk incompleto entre frames) e é por isso que a página recusa dar-lhe
checagem de geometria nova: o bake-off já confere o corpo e os triângulos. **C** = geração fora da thread
main, continua último **e a medição de hoje o enfraqueceu**: `sobra_laco` é 95 – 99 % de uma chamada de
44 – 109 ms, `upload_arrays` 0,1 – 0,3 ms e `scan_col_tops` 0,5 – 3,2 ms, então thread **relocaliza** o
custo em vez de reduzi-lo; as 15 linhas de `Packed*Array` por chunk que o §4 da página contabiliza por
código seguem sem medição própria. O valor decidido do teto é `MESH_FRAME_BUDGET_US := 8000` **µs**
(dossiê 24 §3.2: piso de 6,06 ms + 8 ms de trabalho = 14,06 ms, folga de 2,4× contra os 33,3 ms da janela
de travada), com nome de tempo morando na classe do laço — `MESH_BUDGET := 2` de
[main.gd:28](src/main.gd#L28) continua em itens e as duas grandezas não se traduzem. O que esta perna
**não** autoriza, escrito antes do código: a **causa 2** da rodada de ontem (passo
de 9,2–11,4 ms caindo num quadro de piso 6,0 ms a ~165 Hz, com `dropped_ticks = 0` — cadência de tela, que
a própria rodada diz não ser defeito novo nem conserto pedido), o **boot** (4 225–4 977 ms de malharia com
a janela congelada; o `WARMUP_FRAMES := 20` da sonda existe para não culpar o tick pelo boot), subir
`MESH_BUDGET` ([main.gd:28](src/main.gd#L28) — quatro dossiês já o proíbem), tocar `Channel.COUNT`,
`FORMAT_VERSION`, `GEN_VERSION` ou a projeção do journal, e P2/`HotSet`. Consequência de versão assumida
agora: mudar **quando** a geometria aparece não muda **o que** o mundo contém, então a projeção do
`TickJournal` não se move com este corte — e um hash que se mover com ele é defeito da perna, não
consequência de versão. O **#41** deixa de estar oferecido a quem chega e passa a ter dono nomeado.

O que mudou **depois** daquele registro, lido às 15:41 desta mesma rodada, escrito aqui porque um registro
de ordem que envelhece sem testemunha vira ficção: a pauta foi mergeada (`7435159`), a branch
`perf/malha-orcamento-de-tempo-24` foi **criada e checkoutada na árvore primária** (`git reflog` dá
`Created from HEAD` sobre `36e842c`, sem commit ainda), o gate das três checagens do §5.1 **já correu
vermelho com log arquivado** — `.tools/med24_red.log` fecha `367 checagens 3 falhas 57,874 s` às 15:28 com
`teto_us=0  frame_ms=144.35  chunks_no_frame=2` e `MESH_FRAME_BUDGET_US=0 em_VoxelWorld=false`, e
`.tools/med24_red_bakeoff.log` dá `12 checagens 0 falhas 9,397 s` às 15:35 com a composta em **9 942,32**
abaixo do teto **11 314,03** (10 285,48 × 1,1; o código commitado carrega `11 313,03` por escorregão de
transcrição — 1,00 ms, nenhum veredito muda, e só o dono do arquivo reescreve o literal), a guarda, que é
verde na base por construção — e o corte, que às 15:41 estava **sendo escrito**, **é commit às 16:11:57**:
`a537117` (*"Codigo do dossie 24 braco B..."*) carrega `src/world/voxel_world.gd` **+258/−108** — o número
que esta passada tinha lido como "sem commit" às 16:06:46 é exatamente o que entrou, com
`MESH_FRAME_BUDGET_US: int = 8000` na classe (`a537117:src/world/voxel_world.gd:52`), a classe
`_MeshSlice` (`a537117:src/world/voxel_world.gd:266-287`) e o `if antes - t0 >= MESH_FRAME_BUDGET_US`
**dentro** do laço de nível (`a537117:src/world/voxel_world.gd:314`, corpo `:295-329`) — mais
`tests/af_bakeoff.gd` **+30/−10**. A `main` era `36e842c` naquela leitura — depois `26c7f33`, e **hoje é
`7b8924f`, que é o merge da 24**: o teto mora na `main` e a tabela de orçamentos lá em cima já a descreve.
Às 15:52 o **vermelho do gate foi commitado pela outra mão**
(`c86f1a0`, e só `tests`: runner +155, bake-off +23/−10); entre as duas pontas o mesher voltou a mover
**durante** a régua de âncoras desta passada — +198/−105 com mtime `15:51:12`, **+208/−105** às 16:02:47,
**+258/−108** às 16:06:46 (esses três são o commit) — e **depois** do commit voltou a mover outra vez:
`+50/−6` às 16:17:29 (o teto agora em **duas unidades** na árvore de trabalho: `:319` antes de deixar um
chunk entrar, `:333` no laço de nível — no commit que isso virou, `99bbbde`, as duas são
[voxel_world.gd:797](src/world/voxel_world.gd#L797) e [:812](src/world/voxel_world.gd#L812))
e `tests/aether_reactions_test.gd` `+36/−11` às 16:18:09, com `EXPECTED_CHECKS` de novo
em **367** contra os **366** de `a537117` — 367 → 366 → 367 no mesmo dia. O vínculo das corridas é de
**mtime**, não de `MED_RUN`, e ele agora tem duas metades. As réguas da árvore do primeiro corte são logs
escritos entre 16:07 e 16:11:28, **antes** do commit `a537117` (16:11:57); as cinco corridas com as **duas**
guardas (`B5` 16:22:38, `B6` 16:24:28, `B7` 16:25:47, `B8` 16:26:46, suíte 16:28:34) **antecedem** o commit
`99bbbde` (16:28:51) — e valem porque a árvore de trabalho bate com esse HEAD: `git status --porcelain -- src
tests` devolve vazio e o md5 do mesher no clone limpo (`d985624f…`, 1 055 linhas) é o mesmo do arquivo de
trabalho. O **pin em SHA existe**: clone limpo de `99bbbde` (`C:/tmp/aetherfall-pin-24`, `git rev-parse HEAD`
= `99bbbde71911194d7a74574bc0435db62f04318b`, `--import` frio 16:30:16) devolve runner **330 / 9 / 41,987 s**,
suíte **278 / 2 / 65,1 s** e bake-off **12 / 0 / 10,813 s**. As **nove** falhas do runner e as **duas** da
suíte são todas a mesma causa — o **furo #38**: `extensao_carrega_classe` ×4, `extensao_pack_no_processo`,
`contrato_igal_ao_http`, `af_cache_determina_replay`, `budget_do_oraculo` e `FALHA censo de checagens |
330/367`, com `motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore` — porque o `.dll`
mora em `native/af_mind/bin/`, coberto pelo `bin/` do `.gitignore:13`; `native/af_mind` em si entra (14
arquivos rastreados, descritor incluso), e descritor sem biblioteca é exatamente a linha
`GDExtension dynamic library not found` do import. As **três** checagens deste gate estão **verdes dentro do clone limpo**, com as linhas
literais `worst_frame_ms=12.57 teto_dreno_ms=22.95 budget=8.00 nivel=9.99 scan=4.01 commit=0.95
frames=27/256`, `frame_ms=8.87 chunks_no_frame=0` e `MESH_FRAME_BUDGET_US=8000 em_VoxelWorld=true`. Ou seja:
o corte está pineado **e a branch está publicada** — `git ls-remote --heads origin` deu, àquela hora, `refs/heads/perf/malha-orcamento-de-tempo-24`
= `99bbbde71911194d7a74574bc0435db62f04318b` — e **pousou depois**, no merge `7b8924f` da `main`, com o vermelho do pin sendo o de sempre (o **furo
#38**), não desta perna. O **#61** caiu depois do pin: `94a4a12` (20:08:26, uma linha de `tests/`, o teto do
dreno montado com as três peças lidas **depois** do `_mesh_frames()`) deu runner **367 / 0 / 57,651 s** com
`worst_frame_ms=16.42 teto_dreno_ms=25.67 nivel=12.40` e **367 / 0 / 57,966 s** com `10.66 / 21.90 / 8.75`,
mais suíte **278 / 0 / 63,9 s** — e o pin de `99bbbde` continua a descrever o mesher julgado por essas duas
corridas porque o commit não toca `src/`. A `main` era `26c7f33` naquela leitura — andava por outra perna (o
`Rodar.bat`); o elo da 24 chegou depois, no merge **`7b8924f`**, com sete corridas e clone limpo próprios. O verde da sonda em janela (§5.2, o "parou de travar")
tem os dois lados nomeados: a base com o remalha-dentro-do-frame é `.tools/med51_hp2_mine.log` (15:04:27,
`>=33,3ms=33`, `com_remalha=33`, `sem_origem=0`, `MED_RUN` impresso) e o controle deste portador é o
`.tools/med24_hp2_mine_base_fixattr.log` da mesma config (16:01:45, `>=33,3ms=21`); o corte dá
`>=33,3ms=0` em `med24_hp2_mine_8kB.log` (15:55:34, árvore de **uma** guarda) **e** em
`.tools/med24_hp3_mine_guard.log` (16:29:53, `99bbbde`, `travadas=147`) — a sonda foi re-corrida na árvore
das duas guardas, o que faltava antes. O que sobe dela é o **#59**: `sem_origem=4` contra o critério
`≤ 1`, com a causa do quadro ainda sem nome. E houve **dois escritores na árvore primária durante esta
perna**: o `EXPECTED_CHECKS` do runner mudou
de 367 para 366 **entre** duas leituras `git diff` desta conversa (15:30:5x e 15:31:12), `tests/af_bakeoff.gd`
mudou às 15:32:52 e `voxel_world.gd` às 15:39:58 e de novo às 15:40:54. O item 6 de "Branches" está violado
por observação, não por decisão; **reaberto às 20:2x desta passada**: a árvore primária está hoje em
`perf/malha-orcamento-de-tempo-24` / `5467c33` (o merge de `main` `26c7f33`, 20:23:48), os **23** arquivos de
documento entraram no commit `0fdd811` (20:21:22) e `git status --porcelain -- src tests` continua vazio, mas
as quatro folhas deste bloco foram escritas por duas mãos na mesma janela — mtimes 20:17:40 (esta folha),
20:19:14 e 20:19:44, com o status ainda tocado às 20:23:23 e o merge fechando em cima —, e o item 6 segue
sem ordem decidida; e o trabalho da 22 Fase 4
vive em worktree próprio (`feat/oraculo-nativo-fase4-22`, +389/−28 em sete arquivos, +173/−1 no mesmo
runner), então o choque entre as duas é de **merge**, não de árvore de trabalho. o dossiê 24 §9 guarda a testemunha, e as âncoras de `voxel_world.gd` da página foram
re-derivadas **contra `git show a537117:`** (dezesseis ponteiros: `process()` `:228-236`→`:295-329`,
`_mark` `:349-361`→`:578-596`, `_record_edit_cost` `:367-374`→`:606-617`, `edit_mesh_cost`
`:381-390`→`:627-641`, `build_chunk_mesh` `:552`→`:355` com o laço em `_mesh_level` `:372-430`, arrays
`:557-574`→`:273-287`, `generate_meshes_all` `:207`→`:237`, `pending_meshes()` `:239`→`:468`,
`last_mesh_ms()` `:243`→`:472`, `_dirty` `:67`→`:78`, `CHUNK_SIZE_X/Y/Z` `:43-45`→`:54-56`, `set_block`
`:328`→`:531`, `_touch_chunks_of` `:335`→`:564`, `place_falling_block` → `:557-561`, carimbo
`:359`→`:594`, relógio `:370`→`:609`), porque o alvo deixou de estar em escrita no momento do commit — e
o §2.1 da página declara que estes números são os do commit, não os da árvore, que já é outra. Eles
**voltaram a envelhecer** com o terceiro commit: contra o HEAD `99bbbde`, `process()` está em
[:784-835](src/world/voxel_world.gd#L784-L835), o teto em [:55](src/world/voxel_world.gd#L55),
`_mark` em [:1194-1212](src/world/voxel_world.gd#L1194-L1212), `_record_edit_cost` em
[:1222-1233](src/world/voxel_world.gd#L1222-L1233) e `edit_mesh_cost` em
[:1243-1257](src/world/voxel_world.gd#L1243-L1257), e o mapa dos dezesseis ponteiros re-derivados outra vez
está no §9 da página. Foi contra esse HEAD — não contra a árvore em escrita — que esta passada re-derivou
os ponteiros vivos de `voxel_world.gd` em **todos** os documentos do corpus — as páginas 12, 14, 17, 18, 19,
23 e 24, `docs/design/10` e `docs/design/11`, o `README.md`, o status, o índice de planos e esta folha:
**158** links vivos dentro de `docs/` (a varredura `.tools/_audit_vw.py`, que imprime o conteúdo do alvo em
HEAD para cada um) mais **25** desta folha e do `README.md`, todos conferidos alvo a alvo contra esse HEAD.
Cinco furos de instrumento abrem desta passada: **#58** — `.tools/med_run.ps1` grava hora local e `tools/carga_por_janela.ps1:19` grava UTC,
então a mesma corrida aparece `inicio=15:01:15` no log e `t=19:01:15` no amostrador, quatro horas
defasados, e nenhum número desta perna é vinculado por horário de amostra, só por `pid` e arquivo;
**#59** — um frame em **24 902 amostrados nas quatro armas** (e **1 dos 98 frames ≥33,3 ms**) escapa
das três testemunhas do cruzamento (`sem_origem=1` na base,
`com_remalha=24 com_compilacao=0 com_tick=120 sem_origem=1 | travadas=145`), então o critério honesto é
`sem_origem ≤ 1` por janela **enquanto** a causa não tiver nome, e exigir 0 seria fechar gate com a régua
errada; e **#60** — a checagem 2 do gate compara a composta a um teto de **11 314,03 ms** (a base
**10 285,48** × 1,1) que tem **1,00 ms** de folga contra o literal escrito no código (`11 313,03`), mas as
três corridas da **mesma base** sem vínculo de revisão dão `10 829,70`, `11 319,49` e `12 040,11 ms` — duas
acima do teto — com o amostrador dessas janelas imprimindo `sem-godot-no-projeto` contra
`pid=5788 cpu=103%` nas três vinculadas. A dispersão entre janelas é maior que a folga do critério, então a
checagem não decide sozinha: vale o par (corrida, janela amostrada) medido dos dois lados, e esta passada
**não** moveu o teto por causa disso — a mesma pena do **#31**; e **#61** — a segunda checagem do gate monta
o teto do dreno com o `level_us` lido **antes** do dreno (`tests/aether_reactions_test.gd:5656`) e compara
contra o `worst_frame_ms` medido **depois** dele (`:5634-5637`): quando o nível amostrado sai barato o teto
encolhe e um frame do próprio lote o passa. Medido: `worst_frame_ms=16.49 teto_dreno_ms=15.63 nivel=2.39`
vermelho às 16:19:36, e as cinco corridas com `nivel` entre **8,87** e **13,38** verde com folga de 8 a 15 ms
— inclusive dentro do clone limpo do pin. O `scan`/`commit` já vêm da leitura de depois, então a régua é
assimétrica por construção, não por ruído. Dono: perna 24, e o conserto é uma linha no runner (reler
`mesh_frame_worst()` depois do dreno para as três peças) — um commit de `tests/`, que esta passada **não**
faz; e **#62** — a régua composta mudou de grandeza e o teto herdado não: a base somava `mesh_ms + 52·span`
(`composta=9942,32`, `mean_us=95351,5`) e o corte soma `52·mean_build_us` (`composta=8613,10`,
`span_us=122145,3`), enquanto o teto `11 313,03` continua sendo o `10 285,48 × 1,1` da definição **antiga**
— os dois números não são comparáveis, e o que se sustenta é que o corte fica 25 % abaixo do teto herdado,
**não** que ficou abaixo da base sob a definição nova. Fecha com o braço base do bake-off correndo contra a
árvore que tem `_record_edit_cost` separado; o **#60** fica ao lado porque é a mesma régua lida em janela
diferente. Dono: perna 24.

**Registro de 2026-11-25 (3) — o código da perna 24 pousa na `main`, e a malharia passa a ter teto de tempo
além do de contagem.** Nada aqui é exceção de ordem nem gate de fase: a autorização usada é a nomeada dos
pousos anteriores — `merge --no-ff` na `main` e `push`, com o gate de fase continuando do dono (mandato 4).
A perna era a da vez: aberta da `main` no ponto atual (`36e842c`), com o gate das três checagens nascendo
vermelho em `c86f1a0` (`teto_us=0  frame_ms=144.35  chunks_no_frame=2`), o braço B do fork entrado em
`a537117` + `99bbbde`, o **#61** pago em `94a4a12` e o re-rome da `main` feito em `5467c33` antes de
qualquer número. `git merge --no-ff perf/malha-orcamento-de-tempo-24` → **`7b8924f`**, pais `26c7f33` e
`01faed6`, **85 arquivos, +52 975/−473**, com o código em três arquivos: `src/world/voxel_world.gd`
**+313/−109** (o teto em [:55](src/world/voxel_world.gd#L55), as duas guardas em [:797](src/world/voxel_world.gd#L797)
e [:812](src/world/voxel_world.gd#L812), corpo em [:784-835](src/world/voxel_world.gd#L784-L835)),
`tests/aether_reactions_test.gd` **+186/−8** e `tests/af_bakeoff.gd` **+41/−2**. `src/main.gd` **não** é
tocado pela perna — o `MESH_BUDGET := 2` de itens continua em [main.gd:28](src/main.gd#L28), usado em
[:450](src/main.gd#L450) —, e é por isso que a linha "Malha" da tabela de orçamentos acima passou a
descrever as duas grandezas **na `main`**, não na branch.

O que a perna entrega, lido no que corre, está na seção "O pouso da perna 24 na `main`" de
[`docs/melhorias-status.md`](docs/melhorias-status.md): sete corridas na árvore mergida (suíte **278 / 0 /
66,3 s** exit 0 com `pior passo=14.36 ms` e `perdidos=0`; runner **367 / 0 / 60,192 s** com
`OK censo de checagens | 367/367`; bake-off **A 12 / 0** com `composta=9019.05` e **C 12 / 0** com
`composta=8863.46`; RNG **27 / 0**, journal **128 / 0**, queda **16 / 0**), e o **clone limpo do merge**
re-importado frio (`--import` **15,5 s / exit 0**) com as três checagens do gate verdes —
`frame_ms=8.05`, `worst_frame_ms=15.70 teto_dreno_ms=23.12` — contra os onze vermelhos do **#38**, todos
`motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore` e nenhum deles desta perna. A prova
de que os números são da árvore do merge é o par de `STAMP` (20:44:04 / 20:48:11 com `HEAD`, `src_tree`
`c0716d48bed2…`, `tests_tree` `3c85830feaf3…` e `porcelain=0` dos dois lados) mais o
`git diff --name-only 01faed6 7b8924f -- src tests docs` **vazio**. É também o primeiro pouso desta perna
com **testemunha de janela**: 70 das 81 amostras da suíte e 57 das 76 do runner trazem o `pid` do projeto,
o que o **#56** impedia antes de `456dad9`.

O que fecha: o **#41** (o orçamento era contagem e não tempo) em unidades dele — `frame_ms` de `144,35` para
`10,00` na mergida e `8,05` no clone, `chunks_no_frame=0`, `worst_frame_ms` do dreno `15,76 / 15,70` contra a
janela de travada de `33,30 ms` —, o **#60** (a régua composta passa a ter o par corrida↔janela e o vínculo
de revisão dos dois lados) e o **#61**, pago antes do merge. O que fica, com dono: o **#62** (a composta do
corte soma `52·mean_build_us` contra um teto `11 313,03` herdado da definição antiga, que somava span — falta
o braço base corrido no instrumento novo), a **sonda em janela** do §5.2, cujo verde continua sendo da
árvore de um só corte e sem pin na das duas guardas, e os limites **#58** (relógio local contra UTC) e
**#59** (`sem_origem ≤ 1`). O preço do corte é fila, não quadro: `esper_max_frames` sai de **2/64** para
**24–27/64**, com `mesh_ms` +8 % e span +28 % e o corpo do mundo e os triângulos idênticos nos três braços.

As quatro réguas, rodadas na árvore final dos documentos do pouso e arquivadas com os logs
(**81** entradas no `artifacts.sha256` da pasta, `sha256sum -c` com **81** `OK`):
`tools/check_doc_anchors.py` dá **41** arquivos · **3 548** ponteiros · **215** rótulos · **4 240** links e
**74** casos objetivos — **79** no clone limpo de `7b8924f`, e os cinco a mais são `LINK QUEBRADO` de
`../.tools/...`, que existem nesta árvore e estão no `.gitignore`; o diff das duas listas não mostra **nenhum**
caso novo das quatro folhas que esta passada escreveu. `verify_plan_cites.py` (corpus de **40** documentos) dá
**3 402 / 45 / 0**; `.tools/verify_cite_content.py` colhe **2 509** citações em faixa (**1 387** com alegação
lida) e **814** suspeitas, **46** sobre [`src/world/voxel_world.gd`](src/world/voxel_world.gd) — atrás de
`main.gd` (**209**), `wolf.gd` (**177**) e do runner (**60**) — que é o **#28** com nome depois de um mesher
que moveu **+313/−109**; `tools/verify_plan_ids.py` na página 24 fecha **107** identificadores com **19**
ausentes, todos declarados inexistentes pela própria página.

Consequência de versão reafirmada com o diff na mão: `Channel.COUNT`, `FORMAT_VERSION`, `GEN_VERSION` e a
projeção do `TickJournal` não foram tocados (`git diff --name-only 26c7f33 7b8924f -- src/persistence
src/world/aether_field.gd` devolve **vazio**) — o corte muda **quando** a geometria aparece, não **o que** o
mundo contém, e as duas checagens do bake-off que conferem `corpo do mundo == SHA de referencia
619e891c95dc5b44e2ebafabdf069bff` são a testemunha disso. A fila serializada passa a **22 → 18 → 20 → 13**: a
24 sai da frente e o elo seguinte é a Fase 4 da 22, em voo. Fica escrito como débito, não como feito: a
**18** é a segunda consumidora de `set_block` em massa e **re-rome o gate** nesta árvore (item 5 de
"Branches"), e o teto de 8 000 µs passa a ser a régua contra a qual o crescimento dela é drenado; o braço
base do bake-off contra a árvore que tem `_record_edit_cost` separado é uma linha de `tests/`, e é o que
quita o **#62**.

**Extensão de 2026-11-25 (4), autorizada pelo dono na própria conversa — a água viva: leito de rio,
escoamento e cor por tipo.** O pedido, nas palavras dele: *"certo, a agua tem que melhorar, ter cor de
rio quando for rio, trabalahr fsica dos fluidos, pois ela nao tem comportamento de fluido, nao entra onde
deveria entrar e aswsim vai, melhorar isso pro favor e outras cosias que faltavam, textura, cresciemnto de
mato, arvore, plantas e assim vai, tudo relacioado ao ambiente pra ser vivo"*. Entra no "dentro" como
[`docs/planos/26-agua-viva-rio-e-escoamento.md`](docs/planos/26-agua-viva-rio-e-escoamento.md), branch
`feat/agua-viva-rio-e-escoamento-26`, dono o agente `agua-viva-26`. A perna roda **em worktree separado**
(`.qoder/worktrees/agua-viva-26`, da `main` local `36e842c`), e não na árvore primária, por um motivo lido
antes de abrir: a primária estava checkoutada em `perf/malha-orcamento-de-tempo-24` e o worktree da 22 Fase 4
está em voo — item 6 de "Branches", um escritor por arquivo por branch. Nenhuma linha de `src/` foi escrita
por esta leitura, e a exceção de ordem vem **antes** dela, como exige o mandato 4. *Essa frase é a leitura de
`a8429aa`, e deixou de descrever a ponta:* o traçado do rio entrou em `53d55e1` (`src/world/world_gen.gd`,
com `GEN_VERSION` 4→5), e a metade que continua sem linha é a (b) — `src/world/water_sim.gd`. *Leitura de hoje, para a
frase não virar ficção:* `git worktree list` dá a primária em `main` / `7d44230` (a 24 pousou e a primária
voltou para ela) e **16** worktrees registrados fora dela, incluindo os dois da 22 Fase 4
(`feat/oraculo-nativo-fase4-22`, `feat/oraculo-nativo-fase4b-22`) — esta folha continua em worktree próprio
por outro motivo, que agora é mais forte: o `src/world/voxel_world.gd` desta perna é o da 24 mergido, não o
da primária.

As três metades do pedido têm casas diferentes, e isso foi decidido relendo o código, não dividindo a
frase. **Rio com cor** e **água que entra onde deve** são esta perna. **"Textura, crescimento de mato,
árvore, plantas"** não é escopo novo: é a pauta **18** ([`docs/planos/18-mundo-vivo-grama-e-mato.md`](docs/planos/18-mundo-vivo-grama-e-mato.md),
`PLANT` = id 17) e a **Fase 5 da 23** (materiais dos blocos), que já existem como página e já têm posição
na fila — esta perna **não** escreve nelas, e o §8 do dossiê 26 fixa a posição de cada uma depois dela para
a fila não se fragmentar em duas frentes sobre o mesmo `block_defs.gd`.

Quatro leituras da base (`36e842c`) devolvem o estado real, e nenhuma é adjetivo. (1) **Não há rio: há
cubas.** A água do mundo tem **um único writer** em toda a geração — `for y in range(h + 1, SEA_LEVEL + 1)`
em `36e842c:src/world/world_gen.gd:195-196` — hoje em
[world_gen.gd:1044-1045](src/world/world_gen.gd#L1044-L1045), com o teto vindo de `river_water_top` — e o que
o dono chama de rio é a cuba que `_basin` afunda (`36e842c:src/world/world_gen.gd:104-106`, hoje em
[world_gen.gd:336-338](src/world/world_gen.gd#L336-L338), ruído de frequência `0,0055` e
**1 oitava** em [:282](src/world/world_gen.gd#L282)) até abaixo do mar, com a margem virando `WETLAND → SAND`
([:979-980](src/world/world_gen.gd#L979-L980), [:1016-1019](src/world/world_gen.gd#L1016-L1019)). Uma cuba não
tem jusante: cheia, nada a move. E como o preenchimento é um nível, abrir um buraco abaixo dele não
enche nada. (2) **A fila que existe recusa água por
construção:** [`block_update_queue.gd:89`](src/world/block_update_queue.gd#L89) filtra por `has_gravity`,
`_gravity` é verdade **só** para `SAND` ([block_defs.gd:165](src/world/block_defs.gd#L165)), a célula guarda
**um** valor ([block_update_queue.gd:20](src/world/block_update_queue.gd#L20),
[:95](src/world/block_update_queue.gd#L95)) e `_due()` ordena por **Y descendo**
([:103-117](src/world/block_update_queue.gd#L103-L117)) — gravidade de sólido, não fluido. Por isso a água
"não entra onde deveria": ela nunca foi escrita em célula nenhuma fora do nível do `SEA_LEVEL` no boot.
(3) **A cor do rio não tinha portador, e o portador existia escrito à mão:** na base desta perna o `COLOR` do
grupo de água fechava com alfa **constante** `1.0` (`36e842c:src/world/voxel_world.gd:775-779`) enquanto a cor
do shader vinha de dois `uniform` **globais** ([water_surface.gd:147-148](src/world/water_surface.gd#L147-L148))
misturados por profundidade ([`:443-453`](src/world/water_surface.gd#L443-L453), [`:457`](src/world/water_surface.gd#L457)). Era o espelho do **#43** do lado da água — canal escrito,
lido por ninguém — e é o **furo #67**, que este pouso fecha: o mesmo `Color(` de
[voxel_world.gd:1678-1682](src/world/voxel_world.gd#L1678-L1682) leva `chan_a` na posição do alfa — que
na parede é o `water_flags.z` do gerador ([:1665](src/world/voxel_world.gd#L1665)) e no plano de topo é o
campo de correnteza do fluido, `_ws_f` ([:1677](src/world/voxel_world.gd#L1677)) — e
[`water_surface.gd:386`](src/world/water_surface.gd#L386) o colhe em `rio`, com os três compradores dentro do
`fragment()` — [`:458`](src/world/water_surface.gd#L458) (paleta), [`:506`](src/world/water_surface.gd#L506)/[`:509`](src/world/water_surface.gd#L509)
(tremeluzir) e [`:534`](src/world/water_surface.gd#L534) (espuma). (4) **O atlas tem
ordem, não índice livre:** os 14 pintores da base consomem **um único** `RandomNumberGenerator` em sequência
([voxel_atlas.gd:13-14](src/world/voxel_atlas.gd#L13-L14), chamadas
[:16-29](src/world/voxel_atlas.gd#L16-L29)), então inserir um pintor no meio **re-deriva os tiles de todos
os blocos depois dele** — é por isso que os quatro do rio entram ao fim da fila
([:33-36](src/world/voxel_atlas.gd#L33-L36)) e não no meio —, e `generate_mipmaps(false)`
([:43](src/world/voxel_atlas.gd#L43)) sem tratamento de borda faz o tile vizinho
sangrar no mip da água. Dos 64 tiles do atlas, os `10…18` estão reservados pelo documento 10
([block_defs.gd:39](src/world/block_defs.gd#L39)) e esta perna gastou `23…26`
([:59-62](src/world/block_defs.gd#L59-L62)) — livres, `27…63`. Furos **#68** (ordem do RNG e mip sem borda) e **#69**
(a plataforma de spawn é um disco de altura constante — `36e842c:src/world/world_gen.gd:112-120`, hoje em
[world_gen.gd:344-352](src/world/world_gen.gd#L344-L352)
—, onde "vizinho mais baixo" não existe e um traçado ingênuo morre ali ou atravessa o spawn por dentro).

O desenho que a página escolhe, com a alternativa rejeitada nomeada: o **corte do leito entra dentro de
`surface_height`**, calculado por acumulação **D8** sobre o relevo com uma segunda passada que torna o
thalweg **monótono** ("água nunca sobe" vira verdade **por construção**, não por checagem). Rejeitado o braço
"rio como `edits`": `apply_edits` escreve por `_write_raw` e **não** emite `block_changed`
([voxel_world.gd:735](src/world/voxel_world.gd#L735), dentro de [:726-736](src/world/voxel_world.gd#L726-L736);
o emit só existe em `set_block` [:1157](src/world/voxel_world.gd#L1157)) e deixaria o relevo com **duas** fontes — enquanto
locomoção do lobo, o `y` do rastro, o spawn seguro e a malharia leem todos `surface_height`, que é onde o
corte entra. O braço rejeitado tem número que o reabre: se a passada custar mais de **+120 ms** dos
`936–962 ms` de geração medidos, ele volta para a mesa. A correnteza entra como **`COLOR.a` da água** (não
bloco novo: os ids `9…18` continuam reservados) e o escoamento como **`src/world/water_sim.gd`**, com fila,
relógio e teto próprios — rejeitada a reutilização do `BlockUpdateQueue`, que é a peça da leitura (2). A
ordem no tick é depois de `block_updates.flush(clock.tick)` ([main.gd:388](src/main.gd#L388)) e a
malha que o escoamento provoca é paga **dentro** do orçamento que a perna 24 acabou de criar, com o trio de
peças lido **depois** do dreno — o conserto do **#61** aplicado no gate desta perna, não adiado. O que esta
perna escreve em `main.gd` são **quatro** pontos, e nenhum deles é um nó: `WaterSim` é `class_name` de
[`water_sim.gd:1`](src/world/water_sim.gd#L1) sobre `RefCounted`, nasce em `setup_water_flow()`
([`main.gd:1370-1372`](src/main.gd#L1370-L1372), chamada no `_ready` em [`:190`](src/main.gd#L190)), é pisado
em [`:396-397`](src/main.gd#L396-L397) logo depois do `flush` de [`:388`](src/main.gd#L388), e sai no
`diagnostics()` como a chave `"water_flow"` de [`:1479`](src/main.gd#L1479) — a docstring do próprio método
([`:1364-1369`](src/main.gd#L1364-L1369)) diz que ele "nao poe node no ar", porque o escoamento escreve pelo
`set_block` do mundo e não tem corpo visual pendurado. A pauta desta perna escrevia "três linhas no bloco dos
nós de render, `main.gd:267-286`", e a leitura do pouso devolve **falso** nas duas pontas: o bloco de render
existe ([`main.gd:265-296`](src/main.gd#L265-L296)) mas é `water_fx` [`:267`](src/main.gd#L267), `weather`
[`:285`](src/main.gd#L285) e `rain_fx` [`:292`](src/main.gd#L292) — os `:258` e `:273` que a pauta citava são
valores da base `36e842c`, não desta árvore —, e o `water_sim` não entra nele.

A fila passa a **24 → 26 → 22 → 18 → 20 → 13** (com a 23 Fase 5 atrás da 18), exceção registrada **antes**
do código. A 26 vem **depois da 24** porque as duas escrevem `voxel_world.gd` e o §3.4/§3.6 desta perna
**consomem** o orçamento que a 24 criou — e que pousou depois (`7b8924f`, o teto lido por nome no re-rome de
`4168a99`) — co-escrita sem ordem decidida é o incidente do
dossiê 03. Vem **antes da 22** porque o choque entre as duas é de **merge**, não de arquivo: esta perna usa
runner próprio (`tests/water_world_test.gd`) exatamente porque a 24 e a 22 Fase 4 estão ambas escrevendo
`tests/aether_reactions_test.gd`. E vem **antes da 18** porque o teto de malha do escoamento é a régua
contra a qual o crescimento da 18 drena — a 18 **re-rome o gate** na árvore resultante (item 5).

Consequência de versão declarada **agora**, não no commit: `GEN_VERSION: 4 → 5`
([world_gen.gd:26](src/world/world_gen.gd#L26)), então save velho é recusado com mensagem
([main.gd:1198](src/main.gd#L1198)) — o precedente que esta casa já usa. Com isso, seis números
publicados deixam de valer — e nenhum foi reescrito de cabeça: cada um voltou por **corrida real na
árvore do rio**, com o log na pasta
[`docs/evidence/agua-viva-26/`](docs/evidence/agua-viva-26/readback.md). As quatro assinaturas de
terreno ([smoke_test.gd:49-56](tests/smoke_test.gd#L49-L56), comparadas em `bioma_nao_altera_terreno`
[:1776-1784](tests/smoke_test.gd#L1776-L1784)) saem de `75fb058ed409…` / `2b630c0085cc…` /
`1=491 3=6 4=145 5=313 7=69` da base `7d44230` (`base26_7d44230_suite.log`: `divergentes=0/4`) para
`21bc96792b73…` / `46e8dbd528cb…` / `1=476 3=6 4=161 5=313 7=68` do banco largo, e o meio do caminho
tem testemunha: o leito estreito deu `dc13e4f6203d…` / `f15ff667ca32…` / `1=478 3=6 4=159 5=313 7=68`
(`pin26_suite.log`) e o alargamento abriu vermelho antes do re-pino (`largo26_suite_red.log`:
`divergentes=3/4`, `base=219796 espelho=220910`). `rel16` é a testemunha de **localidade** —
`f1fca48dc6d1…` é o MESMO hash nas três árvores, porque nenhuma das 16 colunas fora do traçado do rio
viu nada. Os triângulos vão de `214.448` para `219.796` (+5.348 do leito) e `220.910` (+1.114 da
faixa de banco, `RIVER_BANK_RINGS = 2` em [world_gen.gd:114](src/world/world_gen.gd#L114)), publicados
em `agua nao muda a malha` ([smoke_test.gd:649-650](tests/smoke_test.gd#L649-L650)) e no
`REF_TRIANGLES` ([af_bakeoff.gd:73](tests/af_bakeoff.gd#L73)) da mesa; o `REF_BODY_SHA`
([af_bakeoff.gd:97](tests/af_bakeoff.gd#L97)) passa de `619e891c95dc…` a `b26e09dd5434…`, **idêntico
nos dois braços** (`largo26_bakeoff_A.log` e `largo26_bakeoff_C.log`, mesma linha `corpo_sha256=`),
que é o sentido de a asserção A==C sobreviver ao corte; e os hashes do journal se movem porque a
versão entra neles ([tick_journal.gd:36](src/persistence/tick_journal.gd#L36)). **`Channel.COUNT`
([aether_field.gd:9](src/world/aether_field.gd#L9) continua 3) e `FORMAT_VERSION`
([tick_journal.gd:4](src/persistence/tick_journal.gd#L4) continuam 1) não são tocados**: a projeção se move
por decisão de versão explícita, escrita aqui, e não por vazamento de código de render. O que esta perna **não**
autoriza, escrito antes do código: bloco novo em `9…18`, subir `MESH_BUDGET`
([main.gd:28](src/main.gd#L28)), tocar `native/`, `src/ai/`, `src/entities/wolf.gd` ou as Fases 2→5 da 23,
e P2/`HotSet`. Nada aqui fecha gate de fase (mandato 4). A testemunha de publicação que a leitura
acrescentou **envelheceu na mesma ponta em que foi escrita**, e é re-derivada com os comandos que a
decidem: `git ls-remote --heads origin main` devolve `26c7f3395d6d78a7e5431b153fda6ed9c89060f0` e
`git rev-parse refs/heads/main` devolve o **mesmo** SHA — gap **zero**, o que a abertura desta perna
media como "a `main` local está 17 commits à frente (`36e842c` contra `114bcd2`)" foi publicado pelo
pouso do launcher (`28daa0e`, rodada 16 do status). O pin desta perna continua contra a `main` local,
e o `push` continua palavra do dono.

**O gate desta perna nasceu vermelho e está commitado** — `7693eb1` em `d087a96` (base `26c7f33`,
`git diff --name-only main...HEAD -- src` = **0** arquivos): `tests/water_world_test.gd` com
`EXPECTED_CHECKS = 16` (5 de abertura + **8** do §5.1 + 3 de fechamento), rodapé
`16 checagens 9 falhas 1/9 testes concluidos 11,218 s`, exit 1, `SCRIPT ERROR` **0**, evidência em
[`docs/evidence/agua-viva-26/`](docs/evidence/agua-viva-26/readback.md). Duas coisas valem como regra
de conduta, não como número: a **terceira** das quatro corridas imprimiu a própria string de formato
(11 especificadores contra 10 argumentos) e ficou arquivada como testemunha do instrumento — linha que
imprime `%d` não mediu nada; e a checagem 4 saiu vermelha com a **medida** do #67
(`valores_unicos_no_grupo=1` sobre **420** vértices de água) depois de as duas primeiras imprimirem a
sentinela `a_lago=-1.000`, porque coluna de água coberta não tem quad de topo emitido e não há vértice
de onde ler canal. `MESH_FRAME_BUDGET_US=-1` na mesma linha era a ausência da perna 24 naquela base, lida
**por nome** de propósito: o verde dela viria no re-rome do pouso da 24, sem reescrever o gate.

**O re-rome do pouso da 24 rodou, e a predição acima cumpriu-se por leitura, não por edição.** O merge
`4168a99` trouxe a `main` `7d44230` para dentro da branch e a mesma linha do gate passou a imprimir
`MESH_FRAME_BUDGET_US=8000 mesh_frame_worst=sim` — o contrato de nomes leu a peça nova sem nenhuma linha de
regra alterada, que é o que "lido **por nome**" comprava. O que teve de mudar foi a **frase do motivo** da
checagem 7 (dizia "o teto da perna 24 ainda não mora nesta árvore", e a partir do merge isso é falso), e
isso é `fa2ccb4`, um commit de `tests/` com o veredito de peças ausentes intacto: `16 checagens 6 falhas
4/9 testes concluidos 10,092 s`, exit 1, `SCRIPT ERROR` **0** — os mesmos **6** de antes do merge, o que
mudou foi só a letra do motivo. As oito corridas da mesa completa
(gate, suíte, bake-off A e C, reações, física de blocos, RNG, journal) rodam **serialmente** na janela
22:17–22:26 com o piso conferido antes — `Get-CimInstance Win32_Process -Filter "Name like '%Godot%'"`
devolveu vazio — e cada log carrega o próprio `MED_RUN` dentro, que é a regra que o **#58** deixou. A
mesma mesa rodou num **clone limpo novo da `main`** (`7d44230`, `--import` frio 15,8 s): o clone que a
página usava como controle estava em `24462e4` e deixou de ser o comparador no momento em que a 24 pousou.
O censo de controle é **330 / 9** nos dois lados, com os mesmos nove nomes do **#38**, e os pinos de
geometria não se moveram com o merge — a base dá `tri=214 448` / `corpo=619e891c…` **igual** à base anterior
à 24, e a branch dá `219 796` / `c81486d5…` antes e depois dele, que é a segunda leitura medida da promessa
da própria perna 24 ("mudar **quando** a geometria aparece não muda **o que** o mundo contém") vinda de
outra perna. A composta do dossiê 07, porém, **trocou de definição no meio** (#62): o par publicado em
`mean_us` (base 10 643,4 → rio 10 310,3 / 10 457,0) já não é o da árvore mergida, onde os dois lados somam
`52·mean_build_us` e o par é **8 349,93 → 8 517,78 (A)** e **8 467,87 → 8 283,36 (C)** — um braço acima da
base, o outro abaixo, ambos a ≥ 24 % do teto herdado `11 313,03` e com `dropped_ticks=0` nos quatro
arquivos. A mesa inteira está em §7.2 da página 26.

O rótulo **(4)** não é escolha estética: esta folha foi registrada como `Extensão de 2026-11-25 (3)`
às 20:08, e o `Registro de 2026-11-25 (3)` do pouso da 24 (`7b8924f`, 20:43) tomou o mesmo sufixo na
`main` enquanto ela estava em voo. É a mesma classe de colisão do #46/#47 (índice duplicado entre
pernas em paralelo), e aqui **quem cede o número é a folha que não tem pouso publicado** — o
registro da 24 já está citado com (3) em `docs/melhorias-status.md` e nos logs da perna. A
colisão se fecha por referência, não por reescrita da outra perna.

**Registro de 2026-11-26 — a 26 está em voo com código pousado na branch, e dois costumes de folha
entram no contrato.** O estado, com as letras: rio `53d55e1`, cor `56b8015`, escoamento `e7e48e6`, banco
largo `d8f9af9`, ponta `a7a06d0`, com o gate da água em **16/16** e o pin medido no clone limpo de
`0d162fd`; **nada empurrado** — o `push` e o `merge --no-ff` na `main` continuam palavra do dono, e a prova
de publicação é `git ls-remote --heads origin`. A fila serializada é a registrada na abertura, **26 → 22 →
18 → 20 → 13**, e nada nela se moveu por esta rodada: a 24 cumpriu a posição dela (`7b8924f`, registro em
`7d44230`), a 26 cumpre a
dela quando pousar, e a 18 **re-rome o gate** na árvore resultante porque o teto de malha do escoamento é a
régua contra a qual o crescimento drena. Duas regras de conduta saem desta passada, ambas de folha e ambas
já pagas com número na rodada (20) do status:

1. **Índice de furo é namespace móvel, e a varredura que o declara livre é foto.** Os furos desta perna
   nasceram **#88/#89/#90/#91**, colidiram com `feat/oraculo-nativo-fase4b-22` e subiram para
   **#95–#98** (`c2c0663`). *Motivo medido:* a varredura que publicou **#84/#85** rodou três horas e meia
   antes de os índices alheios entrarem na outra branch. *Como se cumpre:* conferir o índice com `git grep`
   em **todas as branches**, não só nas árvores de trabalho, e pelo **verbo** que acompanha o número
   (`furo #NN` em prosa) — `#87` e `#91` aparecem em `origin/main` dentro de linhas `AMOSTRA …
   [svchost#87:…]`, que é serviço do Windows, não furo.
2. **A testemunha de uma corrida é arquivo, e o instrumento pisa a dela quando o nome é fixo.** O
   vermelho do bake-off da era estreita foi **substituído** pela corrida verde no mesmo caminho
   (**#97**), e o `MED_RUN stderr_bytes=…` que o watchdog anuncia no stdout **nunca** chega ao `-Out`
   (**#98**), porque o arquivo é escrito duas linhas antes. *Como se cumpre:* `-Out` com sufixo de veredito,
   ou cópia para `docs/evidence/` **antes** de correr o que substitui a testemunha — foi o que este lote
   passou a fazer, e é por isso que os `_red` e `_testemunha` do banco largo existem.

**Extensão de 2026-11-26, autorizada pelo dono na própria conversa — três folhas de pauta, e nenhuma
linha de código.** Ele pediu de uma vez: "**veja o plano dos lobos, cavar buraco pra toca, reajuste pra
não ficar exagerado**"; "**preciso de um mundo mais vivo, pássaros, patos, galinhas, isso tudo com o
habitat deles**", com a IA "**trabalhada como é feito com os lobos, conforme o tipo de animal, pois eles
podem ser mais agressivos, mais fortes**"; "**no bioma mais gelado, criar um urso, onde eles fazem a
própria caverna pra hibernar, mas se mexer com eles é um miniboss**"; "**todos os animais ... droppa um
troféu da cabeça deles, que depois vou usar isso pra avançarmos no mundo**"; "**deixar mais vivo e
ajustar o spawn de lobos e tocas também**"; e o recado de método: "**tem que ser cirúrgico com a fauna e
flora**". A autorização é de **pauta**, como em 2026-11-21 e 2026-11-22: o registro vem antes de
qualquer linha de `src/` (mandato 4), e três páginas respondem — a
[`docs/planos/27-boca-da-toca.md`](docs/planos/27-boca-da-toca.md) (nova), a
[`docs/planos/20-mente-autonoma-de-mobs-e-ecossistema.md`](docs/planos/20-mente-autonoma-de-mobs-e-ecossistema.md)
(re-derivada contra a `main` de `7d44230`, com §4 a §9 reescritos) e a
[`docs/planos/28-urso-do-gelo-e-o-trofeu-que-avanca.md`](docs/planos/28-urso-do-gelo-e-o-trofeu-que-avanca.md)
(nova, o degrau 5 da escada que a 20 nomeou e não entregou).

A fila serializada passa a **26 → 22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 28 → 13**, exceção de ordem
registrada **antes** do código, com o motivo de cada elo novo lido na árvore: a **26** está em voo na
frente (código, dossiê e os furos **#67–#69** dentro dela, nada disso nesta árvore) e a **22 Fase 4b**
também (`feat/oraculo-nativo-fase4b-22` toma a `main` para si e abre **#71–#72**); a **27** vem antes de
18, 20 e 28 porque escreve `src/main.gd` e `src/entities/wolf.gd` — os dois arquivos de escritor único — e
mexe nas bandas de spawn que as três herdam; a **20** vem antes da **28** porque o urso é o degrau 5 de
uma escada que ela constrói (tabela de espécie, base comum que paga **#76**/**#83**, drop e cabeça), e
escrever a 28 primeiro seria construir duas máquinas de espécie; a **13** continua última pelo motivo
escrito desde 2026-11-20 — nenhuma mudança de `Channel.COUNT` cai no meio da fila. **Duas branches
abertas em `src/entities/wolf.gd` é o incidente do dossiê 03**, e é por isso que a palavra "serializada"
aqui é regra, não descrição.

**O que a leitura devolveu diferente do pedido, com o número na mesa — e nada disso é adjetivo.**
(1) "**cavar buraco pra toca**": entre a toca e o cavar **não existe nada** (`grep -n "boca\|cav\|escav"
src/main.gd` devolve zero ocorrências), e as duas peças já pousaram separadamente — a 12 remove um voxel
gerado ([`wolf.gd:1204`](src/entities/wolf.gd#L1204)) e a 16 funda tocas ([`main.gd:794`](src/main.gd#L794)).
O pedido é **ligar** as duas. E "não ficar exagerado" virou aritmética contra o teto que pousou na véspera:
um chunk remalhado deste mundo custa **45,04 – 152,74 ms** = **6 a 19 frames** da fila drenada sob
`MESH_FRAME_BUDGET_US = 8000` ([`voxel_world.gd:55`](src/world/voxel_world.gd#L55), guardas
[` :797`](src/world/voxel_world.gd#L797)/[`:812`](src/world/voxel_world.gd#L812)) — daí `DEN_MOUTH_CAP := 6`,
≤ 1 voxel por comprometimento e a boca morrendo dentro de **um** chunk. (2) A **metade do que a página 20
pedia a árvore já entregou**: a curva de desistência é UCB1 por tática ([`mind.gd:199`](src/ai/mind.gd#L199),
[` :216`](src/ai/mind.gd#L216), [`:237`](src/ai/mind.gd#L237)), a personalidade tem base, banda sorteada e
deriva ([`:67-69`](src/ai/mind.gd#L67-L69), [`:87-95`](src/ai/mind.gd#L87-L95)), espécie tem onde entrar
(`ResponseCurve` com oito tipos, `Option.add(...)` com `lo/hi/type/a/b`), força tem multiplicador
(`PHASE_SCALE` lido por `max_hp()`/`bite_damage()`), o nado existe, o mandato 2 ganhou verificador com
código, e bioma é código desde a 09 (`enum Biome`, `biome_of`, `biome_at`, `surface_block`). A re-derivação
trocou dezoito checagens por **23** e redirecionou a perna para as portas de reuso; o que genuinely novo
são **três** peças: `clearance()` no corpo, a crença por célula e a base comum. (3) O **urso não cava a
própria caverna, e a leitura mostra por quê**: neve no topo de **313 de 1 024** colunas amostradas
(**30,6 %**) e pedra nua em **6** (**0,6 %**) — assinatura pinada em
[`tests/smoke_test.gd:51`](tests/smoke_test.gd#L51), conferida coluna a coluna em
[` :1752-1757`](tests/smoke_test.gd#L1752-L1757) e verde no contrato da 24; a casa já vetou escavar pedra
com o motivo escrito dentro da lista ([`wolf.gd:102-115`](src/entities/wolf.gd#L102-L115): "o lobo abriria
túnel em penhasco"); e a câmara **já existe por geração**, com diâmetro medido pelo próprio gerador
(**11,0 %** das colunas com corredor ≥ 4 — [`world_gen.gd:32-37`](src/world/world_gen.gd#L32-L37)) e
**nenhuma** no platô central ([`:1049-1052`](src/world/world_gen.gd#L1049-L1052)). Então o hibernáculo é
**adotar** uma caverna gerada e limpar a boca com a pergunta da 12. O braço tentador — "o gerador cria a
toca do urso" — foi recusado com a razão dura: `GEN_VERSION` é portão de load
([`main.gd:1198-1200`](src/main.gd#L1198-L1200): "recrie o mundo"), então mexê-lo **recusa todos os saves
existentes**. E o spawn de hoje não pergunta bioma nenhum: `_spawn_home_point` tem sete motivos de recusa
([`:885-886`](src/main.gd#L885-L886)), nenhum é habitat, e o jogador nasce num platô achataido a h ≈ 30,
que nunca é FROZEN ([`world_gen.gd:344-352`](src/world/world_gen.gd#L344-L352)). (4) "**Miniboss**" tem
regra da casa escrita antes deste pedido: o doc 05 é `[DECIDED]` — "anti-HP-sponge: a dificuldade vem de
restrições que ele impõe, não de um multiplicador de vida" e "um chefe pode ser resolvido *sem* vitória em
combate" ([`docs/design/05:71-78`](docs/design/05-progression-and-bosses.md#L71-L78)), "nada de
multiplicar HP por 4" ([`:104`](docs/design/05-progression-and-bosses.md#L104)). Os verbos de uma luta por
restrição já estão no jogador: 14 de dano por acerto custando 6 de 100 de energia
([`player.gd:51`](src/entities/player.gd#L51), [`:59`](src/entities/player.gd#L59)), rolamento com 0,45 s de
invulnerabilidade ([`:65`](src/entities/player.gd#L65)), regeneração de 1,2/s só depois de 8 s sem apanhar
([`:89-91`](src/entities/player.gd#L89-L91)) — e `take_damage` do jogador **não empurra ninguém**
([`:328-L327`](src/entities/player.gd#L328-L336)), então knockback no jogador ficou de fora por decisão, não
por esquecimento. (5) O **troféu que avança** tem ledger sem chave nova — `count_of()`
([`inventory.gd:114`](src/items/inventory.gd#L114)) é o registro, porque `stats` é gravado
([`main.gd:1173`](src/main.gd#L1173)) e **nunca lido** no load — e a leitura desta rodada achou a porta que
a página 20 não listava: **todo id de bloco novo precisa de linha em `STEP_FAMILY` e em `MATERIAL_FAMILY`**,
porque [`tests/audio_test.gd:126-135`](tests/audio_test.gd#L126-L135) confere as duas tabelas por exaustão
sobre o enum; a cabeça é `soft` + `step_dirt`, **sem asset novo**, porque a checagem de família órfã
([`:113-118`](tests/audio_test.gd#L113-L118)) morde o contrário. O "**avançarmos no mundo**" dele fica
escrito como contrato com a perna futura de progressão, não como código: os cinco eixos do doc 05 não têm
**uma** linha em `src/` — a palavra "ledger" hoje pertence ao oráculo e quer dizer *roster de vivos*
([`belief_verifier.gd:71-88`](src/ai/belief_verifier.gd#L71-L88)).

**Índice de furos, com a régua que a casa passou a rodar.** A 27 abriu **#75–#77**, acrescentou **#80**
nesta mesma passada, a 20 abriu **#79**, a 28 abre **#81–#83**; **#78** fica de folga. O motivo de o índice
começar em 75 é a varredura `git grep -E '#6[0-9]\b|#7[0-9]\b' $(git for-each-ref ...) -- '*.md'`, que a 27
registrou como débito e que foi corrida antes de publicar: a `main` para em **#64**, a 26 em voo abre
**#67–#69** (e diz no próprio status que **#65** e **#66** não existem) e a `feat/oraculo-nativo-fase4b-22`
já tomou **#71** e **#72** — **#72** estava contada como folga quando a 27 fechou, e a folha foi corrigida.
Aprendizado novo, e ele vira regra de escrita: **nenhuma régua desta casa confere ponteiro entre refs**
(`check_doc_anchors.py` tem dois padrões — link e `arquivo:NNN` nu — e os dois leem só a árvore de
trabalho), então um número de linha de *outra* árvore escrito na forma conferível aparece como caso falso.
Os quatro números de branch da 27 §8 saem escritos como prosa por causa disso.

**As três réguas, rodadas na árvore escrita desta rodada** (corpus explícito: `git ls-files '*.md'` menos
`docs/evidence/` e `THIRD_PARTY`, mais as duas folhas novas ainda não rastreadas — **43** arquivos):
`tools/check_doc_anchors.py` dá **43 arquivos · 4 440 ponteiros · 216 rótulos · 5 050 links** e **71** casos
objetivos — contra **41 · 3 548 · 215 · 4 240 · 74** no pouso da 24, com os **−3** casos sendo exatamente os
três ponteiros da página 20 que apontavam para a linha branca de `_on_wolf_died`, agora reescrita contra
[`main.gd:1128-1133`](src/main.gd#L1128-L1133); `tools/verify_plan_cites.py` dá **4 170 / 50 / 0** (os cinco
acima dos 45 são `src/entities/bear.gd` — citado pela 28, por esta folha ao contar os ausentes e pelo índice
— e a página da 26, que mora na branch dela; todos da classe "peça que a página declara inexistente"); `tools/verify_plan_ids.py` fecha **230/60** na 20,
**76/16** na 27 e **197/45** na 28, cada ausente conferido como checagem proposta, peça proposta, chave de
saída proposta, SHA ou termo `[TARGET]` de outro documento. Uma emenda saiu da conferência de ids e é do
tipo que a gateira não vê: a 20 escrevia que o dossiê 18 "**já escreveu**" o `PLANT` — o id não está em
[`block_defs.gd:10-24`](src/world/block_defs.gd#L10-L24) porque a 18 não pousou; a frase agora diz qual
dossiê escreveu e onde o id ainda não existe.

**Consequência de versão declarada agora, não depois.** `Channel.COUNT`
([`aether_field.gd:9`](src/world/aether_field.gd#L9)), `FORMAT_VERSION`
([`tick_journal.gd:4`](src/persistence/tick_journal.gd#L4)), `GEN_VERSION`
([`world_gen.gd:26`](src/world/world_gen.gd#L26)) e a projeção do `TickJournal`
([`:16-44`](src/persistence/tick_journal.gd#L16-L44)) não são tocados por nenhuma das três folhas. O que se
move é o **estado**: `mind.kind`, `intent` e as crenças ordenadas já entram no hash
([`:35`](src/persistence/tick_journal.gd#L35)), então uma corrida com ave, urso ou cabeça **não reproduz** os
hashes publicados — porque o mundo tem outras criaturas, não porque a projeção mudou. Duas escolhas dessa
família estão escritas antes do código: o urso **entra no roster** passado a `state_hash` (mesmo contador
`_next_identity`, mesma ordem por identidade — o `Array[Wolf]` de [`:22-26`](src/persistence/tick_journal.gd#L22-L26)
é o **#76** que a 20 paga) e o repouso do urso precisa de um valor de `intent` próprio (`torpor`), aceito com
a consequência de hash anexa em vez de reusar `"patrol"` por conveniência — mentir no `intent` seria o
mandato 1 violado dentro do journal.

**Fica escrito como débito, não como feito.** O censo de bioma do mundo nunca foi corrido — a checagem 1 do
gate da 28 é exatamente essa passada, e sem ela a premissa "o urso mora em planície fria, não no pico" fica
como aritmética da fórmula, não como medida; o **agregado** das mentes continua sem colheita (dossiê 04); o
**#75** (`world.edits` sem custo por origem) tem de fechar antes das câmaras; o **#79** (fauna × clima) fica
aberto com dono na 20 e a 28 declara que **não** o paga; e o **#80** não é hipótese — **69 de 1 024** colunas
da grade amostrada têm copa como topo, e `_spawn_home_point` aceita aquele ponto hoje. Nada disto fecha gate
de fase (mandato 4), nenhuma branch foi aberta, nenhuma linha de `src/` ou `tests/` foi escrita nesta
rodada (`git diff --name-only 7d44230 -- src tests` devolve **vazio** na árvore de trabalho), e `push` é
palavra do dono — publicada, ela se confere com `git ls-remote --heads origin`.

**Registro de 2026-11-27 — o código da perna 26 pousa na `main`, e o rio ganha número na árvore mergida
e pin no próprio merge.** Nada aqui é exceção de ordem nem gate de fase: a autorização usada é a
nomeada dos pousos anteriores — `merge --no-ff` na `main` e `push`, com o gate de fase continuando do
dono (mandato 4). A perna era a da vez: aberta da `main` no ponto atual (`36e842c`), vermelha
(`4168a99`, `16 / 6 / 4/9 / 10,092 s`), fechada em `e7e48e6` (os furos **#84**/**#85**, escritos na
época como #75/#77 e renumerados em `3dc1d55` por colisão com a perna 27), banco alargado em
`d8f9af9` (`RIVER_BANK_RINGS=2`, canal **443** = 249 + 194), re-rome `bf50876` **antes** de qualquer
número, e o pin antigo `0d162fd` **não cobre o merge** — a frase que dizia o contrário é corrigida
aqui, não no commit histórico. `git merge --no-ff feat/agua-viva-rio-e-escoamento-26` → **`6f63a18`**,
pais `4d1d731` e `bf50876`, árvores `src` = `2adb0fe0…` e `tests` = `bfd5044b…`,
`git diff --name-only bf50876 6f63a18 -- src tests` devolve **vazio**; evidência em `d18f851`
(**35** arquivos, **+3 719**; manifesto com **232** entradas e `sha256sum -c` **232** `OK`). A
bateria na árvore mergida (tag `mergetree-6f63a18`, oito gates em série com amostrador, dll
`8a45ca3a…`, portador md5 `c3c6e3eed41e7fa0dda1f620797498e6`): suíte **278 / 0 / 73,8 s**, reações
**367 / 0 / 70,449 s** com `OK censo de checagens | 367/367` (BT estreito `soma=161962 pico=327
trips=0`; matilha `soma=78745 pico=136 trips=0`), bake-off A **12 / 0 / 12,577 s** `composta=9862.51`
e C **12 / 0 / 12,691 s** `composta=10011.77` (teto 11 313,03; `esper_max_frames` 30/64 e 26/64),
queda **16 / 0 / 9/9 / 27,686 s**, RNG **27 / 0 / 3,067 s**, journal **128 / 0 / 7/7 / 7,588 s**, água
**16 / 0 / 9/9 / 21,787 s** com as oito checagens linha a linha no
[`docs/melhorias-status.md`](docs/melhorias-status.md) — `rio_e_canal_continuo` agora com
`celulas=443 leito=249 … mar=true sem_fim=false celulas_sem_mar=0 lacos=0 saltos_banco=0`,
`cor_tem_portador` com `a_rio=0.176 flow_at=0.180 distintos_rio=1` pagando o **#67**, e
`escoamento_paga_o_orcamento` com `worst_frame_ms=10.39 teto_dreno_ms=13.84 budget=8.00`. O pin no
clone limpo do merge (`C:/tmp/aetherfall-pin-26m`, `--import` frio, tag `pin26m-6f63a18`): água
**16 / 0 / 21,809 s**, blocos **16 / 0 / 28,779 s**, journal **128 / 0**, RNG **27 / 0** (testemunha
de janela honestamente vazia nesse braço, com os pids do clone impressos), bake-offs A/C **12 / 0**;
suíte **278 / 2 / 72,8 s** e reações **330 / 10** com censo `330/367` — as doze falhas são o **#38**
de sempre (`motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore`, a `.dll` coberta
pelo `bin/` do `.gitignore`) mais o trips intermitente `trips_solo=1` (`pico=438` contra o guard de
400 µs; matilha `pico=166 trips=0`; mesma revisão na mergida `pico=136 trips=0` — janelas não se
comparam, regra de 2026-11-25 (2)); testemunha de CPU da janela: godot `pid=33132 cpu=71-104%` em 24
amostras com `[Qoder#5:14584=154%]` no mesmo trecho; STAMP por braço `39/24/11/0`, `amostras_cegas=0`.
O que fecha: o **#67** (o portador por coluna era constante `1.0` gravada e não lida — a quarta
componente do `COLOR` da água passou a `water_flags.z` e o `fragment()` a compra), o **#69** (o
desvio do spawn ganhou byte próprio na geração), **#84/#85** (pagos em `e7e48e6`) e o **#87** (par
vermelho↔verde da régua de chuva no lote largo, com o débito da contagem de renúncias aberto); o
**#68** fechou só o conserto local — **nenhum id de bloco muda**, mip geral aberto — e
**#86/#95/#96/#97/#98** ficam abertos com dono na perna; **#65/#66 não existem**, **#88/#90** são da
Fase 4b-22, **#75–#83** intocados. `GEN_VERSION` sobe **4 → 5**
([`src/world/world_gen.gd:26`](src/world/world_gen.gd#L26))) com recusa de save antigo
([`src/main.gd:1198-1201`](src/main.gd#L1198-L1201)); assinaturas re-derivadas de corrida
(`BIOME_BASE_TOP_HIST` → `1=476 3=6 4=161 5=313 7=68`, `REF_BODY_SHA` → `b26e09dd…`, tri `== 214448`
→ **219 796** → **220 910**; `BIOME_BASE_REL16_SHA` `f1fca48d…` **não se move**);
[`Channel.COUNT`](src/world/aether_field.gd#L9) continua **3** e a projeção do `TickJournal` intocada
— o mundo mudou, não a projeção; `world.block_changed` passa a ter **duas** leitoras
([`src/world/water_sim.gd:232`](src/world/water_sim.gd#L232); gate imprime `conexoes=3
consumidores_na_arvore=2`). A fila serializada passa a **22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 28 →
13**. Débito escrito, não feito: o comentário de [`src/main.gd:1223`](src/main.gd#L1223) aponta o
corpo de `apply_edits` no lugar errado — ele está em
[`src/world/voxel_world.gd:726-736`](src/world/voxel_world.gd#L726-L736) — e nada nesta árvore conta
corridas com renúncia (débito aberto do **#87**). `push` continua palavra do dono.

**Registro de 2026-12-01 — o código da perna 29 pousa na `main`, e a água deixa de ser degrau de grade.**
Nada aqui é exceção de ordem nem gate de fase: a autorização usada é a nomeada dos pousos anteriores —
`merge --no-ff` na `main` e `push`, com o gate de fase continuando do dono (mandato 4) — e o pedido que
abriu a perna é o do dono, lido na folha: *"não quero que seja nesse estilo de bloco [...] quero realista,
uma mistura de bloco vai ser outras coisas, a água não quero que seja blocos de água, seja água mesmo"*.
A perna era a da vez: aberta da `main` no ponto atual (`3faeb30`, o pouso da 26), código em **`9dc6a28`**,
dossiê e testemunhas em **`3465d40`**, `git merge --no-ff fix/agua-fluido-realista-29` → **`a9d6c62`**,
pais `3faeb30` e `3465d40`, **13 arquivos de `src` e `tests`, +5 459/−355** (`git diff --numstat 3faeb30
a9d6c62 -- src tests`; nenhum arquivo novo — os treze são `M`), com `git diff --name-only 9dc6a28 a9d6c62
-- src tests` **vazio**: o merge não acrescenta nada sobre o que foi medido na branch.

O que a perna entrega, lido no que corre: a altura da lâmina passa a ser função do **canto da grade** —
compartilhado por quatro células —, a parede interna é **podada** (só onde água encontra terra), os flags
são interpolados e a normal vem do gradiente; o nível do fluido ganha **32 subníveis por célula**
(`QUARTERS 4 × SUB 8`, [water_sim.gd:94](src/world/water_sim.gd#L94)/[:112](src/world/water_sim.gd#L112)),
que é o que compra a continuidade **sem a malharia pagar nada novo**; a aeração vira **campo de mundo**
([:143-146](src/world/water_sim.gd#L143-L146)) e o escoamento passa a ter teto escrito
([:83](src/world/water_sim.gd#L83) escritas, [:87](src/world/water_sim.gd#L87) colunas). O custo disso é
de versão, não de frame, e foi declarado: **`GEN_VERSION` sobe 5 → 7**
([world_gen.gd:26](src/world/world_gen.gd#L26)) — era 6 o banco alargado da 26, era 7 a borda do canal em
três peças — com o save velho recusado com mensagem. As assinaturas voltaram por corrida, não por cabeça:
tri `220 910` → **219 696** (`agua nao muda a malha base=219696 espelho=219696 sessao=219696`),
`REF_BODY_SHA` `b26e09dd…` → **`5d23b65ebea293e376d53e0f7b9710173568f36981e541a928aa8640cbe67034`**,
**idêntico nos dois braços** do bake-off (A e C, mesma linha `corpo_sha256=`), que é o sentido de a
asserção A==C sobreviver; `bioma_nao_altera_terreno divergentes=0/4` com `full=beee673182fc…`
`rel16=250a1d40d542…` `top=7225bb3a8d74…` `hist=1=484 3=6 4=163 5=313 7=58` contra o
`1=476 3=6 4=161 5=313 7=68` da 26; e o rio, que é o que o corte mudou de verdade, passa de
`celulas=443` para **`celulas=1540 leito=249 saltos=0 alcancadas=249 componentes=1 lacos=0
celulas_sem_mar=0`** na mesma checagem. [`Channel.COUNT`](src/world/aether_field.gd#L9) continua **3**
e [`FORMAT_VERSION`](src/persistence/tick_journal.gd#L4) **1** — a projeção não se move por código de
render; o que se move é o mundo que entra nela.

As duas mesas, cada uma com a sua letra. **Árvore mergida** (tag `w29`, nove gates em série com
amostrador, guarda de janela imprimindo `JANELA_LIVRE` e `godot_no_projeto=0` antes de cada braço,
`p29_serie_journal.log` fechando **18 VALIDO / 0 INVALIDO** — as nove corridas pré-merge na árvore suja da
primária com `HEAD=3faeb30…` e as nove pós-merge com `HEAD=a9d6c629023b…`, o vínculo sendo o `MED_RUN` +
a linha `VALIDO`, não o relógio, que é local contra UTC do **#58**): suíte **279 / 0 / 70,8 s** exit 0,
`nenhum tick perdido no teste inteiro perdidos=0 pior passo=17.01 ms`; reações **367 / 0 / 71,442 s** com
`OK censo de checagens | 367/367`; água **36 / 0 / 29/29 / 40,458 s** (o censo do runner passou de
16 para **36**, [`tests/water_world_test.gd:94`](tests/water_world_test.gd#L94)); blocos **16 / 0 / 9/9 /
25,639 s**; bake-off **A 12 / 0** `composta=9562.56 esper_max_frames=32/64` e **C 12 / 0**
`composta=9576.34 esper_max_frames=27/64` contra o teto **11 313,03**, `dropped_ticks=0` nos dois;
RNG **27 / 0**, journal **128 / 0 / 7/7**, áudio **84 / 0**. **Clone limpo do merge**
(`C:/tmp/aetherfall-pin-29m`, tag `pin29m-a9d6c62`, `--import` frio **18,4 s exit 0**, STAMP por braço com
`src_tree=e1b771f49a8c…`, `tests_tree=9b771c91e3cb…`, `porcelain_src_tests=0`, `dll=ausente (furo #38)`):
água **36 / 0 / 41,532 s**, blocos **16 / 0 / 9/9**, os dois bake-off **12 / 0**, RNG **27 / 0**, journal
**128 / 0 / 7/7**, áudio **84 / 0** — e suíte **279 / 2** com as duas falhas do **#38** de sempre
(`motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore`), e reações **330 / 11 /
46,647 s** com `FALHA censo de checagens | 330/367`: **nove** nomes do **#38**, o censo que é consequência
deles, e **mais dois** que não são de extensão ausente — os dois intermitentes abaixo.

Os dois intermitentes, cada um com o par na mesa e nenhum teto movido por causa deles. (1) **O teto do
dreno não tem folga contra a janela desde que o nível da era 7 subiu**: quatro janelas dão
`teto_dreno_ms` **29,81** (`nivel=14,92`) / **31,52** (`17,39`) / **32,20** (`17,39`) / **33,88**
(`19,55`) — a última **vermelha** com `worst_frame_ms=14,67` folgadíssimo dentro do teto: o que estourou
foi a segunda cláusula, `teto <= janela_hitch=33,30`, e não o frame. A base era-6, no pin da 26, dava
`nivel=12,89 teto_dreno_ms=26,07`, folga de **7,23 ms**. Dono: **#194**, arrumação da régua, e esta
passada **não** toca `tests/` nem o teto. (2) **O trips do BT volta a aparecer uma vez por quatro janelas,
nunca no mesmo braço duas vezes**: mergida `trips_solo=0 trips_matilha=0` (pico BT **374**/**234**), pin
`solo=1 matilha=0` (pico **431**/164), re-pino r1 `solo=0 matilha=1` (pico **544**), re-pino r2 `0/0`
(341/154) — o guard é 400 µs e todos os picos citados passam dele **ou** chegam perto, com o amostrador
da janela mostrando o `pid` do projeto a **95–108 %** de um núcleo e `CrossDeviceService` a 114–163 % na
janela do `solo=1`. É a família **#20** dobrada, não um defeito novo da água: a régua continua sem o piso
do próprio harness na árvore de hoje. Nada aqui silencia, e nada aqui renumera o teto.

O que fica, com dono escrito antes da linha: **#192** — o registro deste pouso chega **depois** do merge,
quando o mandato 4 pede a folha antes do código; **#193** — um comentário de
[`src/world/water_sim.gd:128`](src/world/water_sim.gd#L128) continua publicando `tri=220 910`, número que
esta perna aposentou (**219 696**), e não foi editado depois do merge para não descolar o `src_tree` do
pin; **#194** — o teto do dreno acima. Dos débitos da sonda com janela (§13.11 do readback) continuam:
a **aeração nunca foi vista em janela** (o par com o escoamento andando na tela ainda não existe), o
**#188** fica como régua, e a sonda correu na primária com um instrumento que **não** está no worktree nem
no hash. A fila serializada **não** ganha elo: a 29 é perna de **defeito** sobre peça já pousada, como a 19
foi, e continua **22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 28 → 13** — com a 18 e a 20 **re-romeando o gate**
na árvore deste merge, porque o teto de 8 000 µs agora drena uma malha que tem 32 subníveis por célula e o
`teto_dreno_ms` acima é a régua contra a qual o crescimento delas se mede. `push` continua palavra do dono
e a prova dele é `git ls-remote --heads origin`.

**Registro de 2026-12-02 — a união das duas árvores de pauta. Nenhuma linha de `src/` ou `tests/`, e a
fila unificada é proposta, não decisão.** A autorização é a palavra do dono nesta conversa — *"faz a união
das duas árvores de pauta"* — e ela é o segundo tempo do que ele mesmo marcou em 2026-12-01: *"so faz o que
nao for probleam mexer..., depois mexemos e unimos pra melhorar"*. O que a palavra cobre é **juntar as duas
folhas num índice só**, não escrever `src/`: mandato 4, a pauta vem antes do código, e o código continua
parado. As duas árvores eram `docs/pauta-vegetacao-30` (a desta mão, ponta `d565e7b`, worktree
`.qoder/worktrees/pauta-30`) e `docs/pauta-fauna-31` (a da outra mão, `f0f7263` sobre `ce29250`, worktree
`.qoder/worktrees/pauta-31`, folha suja). A união mora na primeira, em quatro commits:

- **`842c607`** — `git merge --no-ff docs/pauta-fauna-31`, pais `d565e7b` e `f0f7263`, **1 arquivo, +681**:
  a folha dela entra no índice ao lado da minha. `--no-ff` porque o merge é o registro (item 4 de
  "Branches"), não o transporte.
- **`33b1ad6`** — a **captura** da ponta de trabalho dela: **723** linhas, md5
  `1f4e9c58a6df1cad7dcd70da40628b50`, CR **0**, **+68/−26** sobre `f0f7263`, nenhuma linha minha. Um motivo
  só, e ele é de número: a renumeração dela (`#196–#201` → `#207–#213`) **nunca foi comitada**, então o
  merge do `f0f7263` sozinho pousaria um índice citando `#207–#213` ao lado de uma folha que escreve
  `#196–#201`. Ler a worktree dela foi **só leitura**: nada ali foi editado, comitado ou apagado, e o ref
  `docs/pauta-fauna-31` continua em `f0f7263` com a numeração velha — o índice diz isso na linha da folha.
- **`a8a8402`** — `docs/planos/README.md` **+11/−10**: a linha 3 passa de "vinte e oito arquivos e vinte e
  nove linhas" para **vinte e nove arquivos e trinta linhas**, com a 31 virando link; a linha 97 ganha a
  folha com o ref de origem e a ressalva da numeração; as linhas 134–135 dizem qual branch é a árvore da
  união e onde o ref velho mora; a cláusula que afirmava que o elo novo era "isso que o **#203** nomeia"
  **saiu antes do commit**, porque lida a ficha o #203 é o namespace do número de **dossiê**, não o do
  índice; e a fila viva desce para [`docs/planos/README.md:144-145`](docs/planos/README.md#L144-L145).
- **`f96401a`** — as duas folhas re-derivam os ponteiros que a própria união moveu (30: **+25/−10**, 31:
  **+30/−18**): a 31 passa a ver o índice na linha nova, o bloco de colisão dela ganha o par medido na
  árvore da união, e o §10 dela deixa de dizer que a folha 30 "não está nesta árvore".

Prova de que nada disto é código: `git diff --name-only ce29250...HEAD -- src tests` devolve **0** arquivos,
`git status --porcelain -- src tests` devolve vazio, e os **onze** arquivos tocados desde a `main` são sete
em `docs/evidence/vegetacao-habitat-30/`, três em `docs/planos/` e esta folha. Sobre os commits, a folha
conta só o que é medido numa árvore fixa: `git rev-list --count main..HEAD` = **9** em `f96401a`, e depois
dele vêm os commits deste registro — o pouso da união com as réguas, o fecho do **#216** com o fim da sonda
na mesa e esta prova —, porque um total que inclui o commit que o escreve não converge (face do **#202**).
Nenhuma engine foi rodada nesta passada e nenhum número publicado foi re-medido por ela
(item 6 do ciclo);
o `src/world/vegetation.gd` e o `.uid` que outra mão tem soltos na primária **não** entraram nem foram
tocados, e o §10 da página 30 continua com os três destinos (a)/(b)/(c) **sem decisão**.

A fila unificada, **proposta** — mover fila é palavra do dono: **22 (Fase 4b → Fase 5) → 27 → 30 → 18 → 20 →
31a → 28 → 31b → 13**. As duas propostas cabeiam juntas sem mover elo nenhum, e isso foi lido antes de
escrever: a 30 pede lugar **entre a 27 e a 18** (§9 dela), a 31a **entre a 20 e a 28** e a 31b **depois da
28 e da 30** (§8 dela) — nenhuma das três posições depende da folha do meio. Os vizinhos ficam onde ficam
pelo write-set lido: a 27 fecha o "quem come o quê" antes de a porta do pastagem ter resposta; a 18 é dona
do `block_defs.gd` e do `PLANT`-voxel e a 30 não pede id nenhum; a 20 é a primeira compradora da tabela de
espécie, e vendedor antes de comprador; 31a mora em torno da 20 porque são as necessidades novas do lobo;
a 13 continua última porque nenhuma mudança de `Channel.COUNT` cai no meio da fila. O elo **30** é o único
novo na fila declarada hoje, e o preço dele é o de sempre: quem encosta em `src/main.gd` **re-rome o gate**
na árvore resultante (item 5 de "Branches").

O índice de furo da união, com a varredura re-corrida nesta árvore (**41** refs locais, **132** no total, o
scan por ref parando exatamente em **#215**): **#202–#206**, **#214** e **#215** são da folha 30 (sete),
**#207–#211** e **#213** são da folha 31 (seis), **#212** e **#201** ficam de folga. Treze furos, dois
números de folga, **nenhum duplicado** — conferido número a número nas duas folhas, no costume da casa.
O que a união **fecha** é a face do **#203** que media "duas versões vivas do índice": com as duas folhas no
mesmo ref, os cinco da 30 e os dois novos (`#214`, `#215`) passam a `refs-com-hit ≥ 1` — medido `#202`=2,
`#203`=2, `#204`=3, `#205`=2, `#206`=4, `#214`=3, `#215`=4 — e o parágrafo da 31 que contava a colisão ganha
a re-medição da árvore onde ele mora. O que a união **abre** é o **#216**, ficha na página 30 §11: **a
testemunha de que uma sonda corre é o log dela, e um `pid` vivo não é testemunha**. Os dois processos de
2026-12-01 **20:31:11** — `51528` (console) → `50384` (engine), ambos `res://.tools/_veg_habitat_probe.gd`,
pai `bash` **42296** vivo — somam **3 940 s** de CPU às 01:20 de 2026-12-02 e os dois stdout pararam no
banner de **75 B** às **20:31**: **4 h 49 min** sem uma linha, sem um veredito e sem `SONDA30`, e nada na
casa distingue "ainda rodando" de "travou". Dono: perna 30, instrumento. As duas passadas que essa janela
prende ficam adiadas com o estado medido, não com adjetivo: a re-corrida da forma **755** (condição de
reabertura do **#206**) e a sonda **em janela** do **#204**. **Nenhum processo foi morto**: derrubar uma
corrida de 4 h 49 min é irreversível do lado do dono, e a palavra é dele.

As três réguas, com esta folha dentro do corpus, estão publicadas em §12 da
[`docs/planos/30-vegetacao-viva-estado-e-multimesh.md`](docs/planos/30-vegetacao-viva-estado-e-multimesh.md)
— esta página não publica número de régua que não foi corrida na árvore que ela descreve (face do **#202**).
O selo de evidência da 30 **não** foi re-cortado: `sha256sum -c` roda na árvore da união e devolve **6**
`: OK` e **0** `: FAILED` com exit **0**, com `readback.md` intocado — quarto corte só quando houver linha
nova de instrumento. O alias `docs/uniao-pautas-30-31` aponta para a ponta desta sequência de commits — não
para o `f96401a` —, que é a árvore com as duas pautas, um índice e uma fila proposta. Consequência de
versão: `Channel.COUNT`, `FORMAT_VERSION`,
`GEN_VERSION` e a projeção do `TickJournal` não são tocados — não porque nada os ameaçaria, mas porque
nenhuma linha de `src/` foi escrita. Nada aqui fecha gate de fase (mandato 4), nada pouso na `main` está
autorizado por esta folha, e `push` continua palavra do dono com `git ls-remote --heads origin` como única
prova.

**Registro de 2026-12-02 (2) — a perna de código da 30 abre, e a exceção de ordem vem antes da linha.** O
pedido do dono é a palavra que autoriza o código e o pouso local, e ele está registrado aqui antes de
qualquer arquivo de `src/` (mandato 4): *"co tinue o que faltou e deixe o game com arquivos novos pois vou
testar amanha pra ver se foi aplciado o uqe eu pedi... pq precisamos evoluir, conseguir avancar no game, no
projeto..."*. Duas coisas essa frase decide e uma não: resolve o §10 da pauta 30 para o destino **(a)** — o
rascunho de `src/world/vegetation.gd` entra com esta perna, com a autoria do desenho registrada na mensagem do
commit e no status — e exige que o fruto **chegue ao jogo que ele roda**, porque `Rodar.bat`
([README.md:70](README.md#L70)) abre a árvore da raiz do repositório: código que morar só em worktree é
invisível na partida dele. O que a frase **não** decide é `push`, que continua palavra dele.

`feat/vegetacao-viva-30` abre de `e331883` — a ponta da sequência da união, não da `main` — e por isso a
fila **proposta** no §9 da pauta (22 → 27 → 30 → 18 → 20 → 31a → 28 → 31b → 13) ganha uma exceção escrita
aqui: **o código da 30 roda antes do código da 27**. O motivo não é preferência: a 27 é documento pousado em
branch e sem linha escrita, e a palavra do dono é por um fruto visível hoje. O preço é o mesmo que a folha
já cobrava (§9 item 1), com a direção invertida — **a 27, a 18, a 20 e a 22 re-romam o gate na árvore deste
pouso**, e a 27 herda a porta `colher()` já existente em vez de abri-la.

O write-set lido em arquivo, não em intenção: `src/world/vegetation.gd` (o rascunho de **755** linhas,
sha256 `e74686d45d21b12057b48a9e23859fb61257b3cbaa819fe3158cf3d8b60ce3c3`, mais a porta do herbívoro do §5 e a
dimensão de espécie das recusas do **#205**), `src/rendering/vegetation_fx.gd` (novo — o primeiro
`MultiMeshInstance3D` real do projeto, porque [aether_viz.gd:4-5](src/rendering/aether_viz.gd#L4-L5) recusou
o tipo por cor instanciada), **seis** pontos em `src/main.gd` sobre as **1 515** linhas medidas
([`main.gd:79`](src/main.gd#L79) para a `var`, [`:183`](src/main.gd#L183) para o `setup`,
[`:251-280`](src/main.gd#L251-L280) para o nó, [`:362-372`](src/main.gd#L362-L372) para o passo,
[`:1194`](src/main.gd#L1194) para o `clear()`, [`:1407`](src/main.gd#L1407) para a chave) e
`tests/vegetation_world_test.gd` (runner próprio, `EXPECTED_CHECKS` **19** `[TARGET]` = 5 + 11 + 3, no
precedente da 26). **Não** encosta em `block_defs.gd` (`PLANT` continua inexistente em `src/` — a casa é da
18), em `Channel.COUNT`, `FORMAT_VERSION`, `GEN_VERSION`, na projeção do `TickJournal` nem em `_settled()`
([`main.gd:1366-1371`](src/main.gd#L1366-L1371), §6 da pauta).

Uma colisão de árvore é nomeada aqui, não descoberta depois: a primária está com **quatro** arquivos
modificados e não commitados do traçado de água em voo (`src/entities/player.gd`,
`src/rendering/water_fx.gd`, `src/world/voxel_world.gd`, `tests/water_world_test.gd` — mtimes
16:30–17:34 de 2026-12-01, nenhum processo Godot vivo na mesa) e **dois** não rastreados (o rascunho e o
`.uid`). Esta perna não escreve nenhum dos quatro, e a prova é `git diff --name-only ce29250...HEAD -- src
tests`, que não devolve nenhum deles; o merge na `main` local toca só `src/main.gd` e os três arquivos novos.

**Registro de 2026-12-02 — o código da perna 30 pousa na `main` local, e o mundo ganha campo vivo por
coluna.** Nada aqui é exceção de ordem nem gate de fase: a ordem foi registrada **antes** da linha
(`671aae2`), o merge é o `--no-ff` das rodadas anteriores, e **não houve `push`** — o pedido do dono nesta
passada foi *"deixe o game com arquivos novos pois vou testar amanhã pra ver se foi aplicado o que eu pedi"*,
que é pouso local; publicação continua palavra dele, com prova em `git ls-remote --heads origin`.
`git merge --no-ff feat/vegetacao-viva-30` → **`7df37d5f6b383f688a8d8152ca6ee6ac7f010a6a`**, pais `ce29250` e
`6b9d541`, **167 arquivos, +33 511/−1**, dos quais **8** são código: `src/world/vegetation.gd` **887** linhas
novas, `src/rendering/vegetation_fx.gd` **429**, `tests/vegetation_world_test.gd` **926**, `src/main.gd`
**+79/−0**, `src/ui/hud.gd` **+13/−0**, mais três `.uid` — **2 337 inserções e zero remoções**, que é o
sentido literal de *"não tirar as mecânicas que tem"*. A cadeia `ce29250..7df37d5` tem **26** commits (13 da
união das duas folhas de pauta, 13 da perna), **9** deles tocando `src`/`tests`. As árvores do pouso são
`git rev-parse HEAD:src` = **`c5e01466…`** e `:tests` = **`61d990a1…`**, com
`git diff --name-only 6b9d541 7df37d5 -- src tests` **vazio**: o merge não acrescenta nada sobre o que foi
medido. A pauta previa `EXPECTED_CHECKS` **19**; o gate fechou em **20** (5 + 12 + 3), e a diferença é a
checagem do teto de instância, que o §5 da própria página pediu com número depois de escrita.

O que a perna entrega, lido no que corre. O estado é um `RefCounted` de arrays por coluna — os mesmos
`CX × CZ` do mundo, indexados por coluna, com `AMOSTRAS_POR_PASSO = 96`
([vegetation.gd:107](src/world/vegetation.gd#L107)) e `MUDANCAS_POR_PASSO = 12`
([:112](src/world/vegetation.gd#L112)) — e o ciclo do prompt dele (broto → crescer → espalhar → morrer) virou
checagem com testemunha: `morrer tem testemunha passos=4680 alvo=4680 vida_minima=4000 folga=680 |
mortas_idade=1142` e `semente exige adulto vizinho passos=300 colunas_sem_pai=28800 nascidas_sem_adulto=0`.
O corpo visual é **um** nó com quatro `MultiMeshInstance3D` densos
([vegetation_fx.gd:96](src/rendering/vegetation_fx.gd#L96) — o `TETO_POR_ESPECIE = 4096` desta revisão é
hoje a tabela `TETOS`, uma cota por espécie, e dez espécies — e [:105](src/rendering/vegetation_fx.gd#L105)
`RESYNC_FATIA = 2048`) e `instancias=2553/2553 escritos=2553
alem_teto=0`. O campo assina `world.block_changed` — a terceira leitora do sinal em `src/`, atrás da fila de
gravidade e do escoamento, e o gate diz `conexoes=4 na_vegetacao=1`. O F3 ganhou a linha da flora
([hud.gd:278-283](src/ui/hud.gd#L278-L283)) com **−1** onde a chave falta, não zero. O load replanta por
semente ([main.gd:1230-1237](src/main.gd#L1230-L1237)) porque o disco guarda células de mundo e não guarda
planta — decisão de versão, escrita na pauta, não esquecimento.

O número pineado é o do **clone limpo** de `7df37d5` (`C:/tmp/aetherfall-pin-30m`, tag `pin30m-7df37d5`,
`--import` frio, STAMP nos onze braços com `porcelain_src_tests=0`): gate da vegetação **20 / 0 / 13/13 /
27,395 s**, suíte **279 / 2**, reações **330 / 11**, água **36 / 0 / 29/29**, blocos **16 / 0 / 9/9**, bake-off
A **12 / 0** e C **12 / 1**, RNG **27 / 0**, journal **128 / 0 / 7/7**, áudio **84 / 0** — com **133**
amostras do amostrador trazendo o par de `pid=` do projeto e `amostras_cegas=0` em todos os braços (o `rng`
honestamente vazio, 0/0). Os **catorze** vermelhos do pin são de três famílias e nenhuma é desta perna: **11**
do **#38** (`.dll` de `native/` coberta pelo `bin/` do `.gitignore`, com o censo `330/367` por consequência),
o **#194** (`dreno_nao_passa_do_teto...` com `teto_dreno_ms=34,35` estourando a janela de `33,30` enquanto o
frame do lote é `14,26`) e a família **#20** (`trips_solo=9 trips_matilha=0`), mais o braço C do bake-off
(`composta=11 660,94` contra o teto `11 313,03`) — publicado, não cortado, porque a dispersão entre as **seis**
compostas desta árvore (**688,80 ms**) é maior que a folga do critério (**1,00 ms**), que é o **#60**/**#62**
em pé. A cláusula dele — *"só visual"* — tem quatro testemunhas independentes e bate nas três janelas:
`triangles=219696->219696`, `edits=0->0 pending_meshes=0->0`, `emissoes=0 ... canais=3` e o
`corpo_sha256=5d23b65e…` **idêntico nos seis bake-offs**. O gate correu **vermelho antes do conserto**, com
aritmética: **2 566** `SCRIPT ERROR` em `gate_r1.log` = 2 553 (a população, `escritos=0`) + 12 + 1, porque o
campo se chamava `instances` (Godot 3) e não `instance_count` — o mesmo nome de um arquivo que ninguém leu,
pago com a régua do desenhador (`pior_us=4 673 337` contra os `5 877 – 10 137 µs` das cinco janelas verdes).

Duas coisas esta passada abre e não fecha, ambas com dono. **#221** — o comentário de
[main.gd:82](src/main.gd#L82) publica `(vegetation.gd:281)` como o lugar do `connect`, que está em
`7df37d5:src/world/vegetation.gd:286` (`p_world.block_changed.connect(_on_block)`): linha in-range e
não-branca, invisível para a régua de
âncoras, e a mesma pena do **#193** — esta passada **não** editou `src/` depois do pin para não descolar o
`src_tree` das árvores que mediram. **O furo não fechou e a 33 trocou o desvio sem cerrar ele**: na árvore
do pouso da 33 a mesma linha do comentário diz `(vegetation.gd:389)` e o `connect` estava em
`dd33348:src/world/vegetation.gd:480` — o `connect` foi empurrado 194 linhas pelo próprio
crescimento do estado (+593), e a linha do comentário foi reescrita por outra mão para um número que já
não era o dela. **O #221 e o #273 cerram com a perna 38**: o comentário de
[main.gd:82](src/main.gd#L82) diz hoje "(o connect esta em vegetation.gd:591; o setup comeca em :566)" e as duas linhas
são exatamente o `connect` ([`vegetation.gd:591`](src/world/vegetation.gd#L591)) e o
[`setup()`](src/world/vegetation.gd#L566) — um comentário é texto, não byte de código, mas o contrato da
casa é número, então o gate foi **re-corrido depois** da emenda do comentário: **`48 checagens 0 falhas
41/41 testes concluidos 39,130 s`** com `exit_engine=0`, `SCRIPT ERROR` **0** e `SHADER ERROR` **0** no
carimbo `gate38_c39_green_pos` de
[`docs/evidence/flora-aquatica-sem-colisao-38/`](docs/evidence/flora-aquatica-sem-colisao-38/stamp_green_pos.txt).
Os dois verdes da pasta são o **#219** com sinais opostos, e a régua que decide é o md5 do **blob** contra
o do **arquivo de trabalho**: o `stamp_green.txt` carimba `head=44607cee…` — o **pai** — mas roda os bytes
de `8448289`, porque `runner_md5=03da5297…` e `veg_md5=3dbaab8f…` são exatamente os dois blobs da ponta,
então o **`39,235 s` dele é o número da ponta da branch**; o `stamp_green_pos.txt` carimba
`head=8448289…` — a ponta — mas roda a árvore de trabalho, onde as três emendas de comentário ainda estão
soltas: `runner_md5` **`a757d254…`**, `veg_md5` **`68f7e616…`**, `main_md5` **`d15eecb0…`**, nenhum dos
três igual a blob de commit nenhum, então o **`39,130 s` dele é o número do commit que esta passada
escreve** — e a promessa foi cumprida e sai com o resultado: depois do commit **`41ab79a`**, os três blobs de
`git show HEAD:` fecham **byte a byte** com o carimbo — `a757d254afc8f9943a6463986b247456` no runner da
flora, `68f7e616ffb957e01a2503f08e5e32ca` em `vegetation.gd`, `d15eecb0ca5ed27aa8c74144b093434b` em
`main.gd`. É a primeira vez nesta casa que um verde de comentário chega ao commit com o par de md5 conferido
**depois** dele, e não anunciado antes dele. O `porcelain_src_tests` sai de **`6`** para **`7`** pela mesma razão: o sétimo é
[main.gd](src/main.gd), que nunca tinha entrado na lista. Os três md5 por braço é o **#222** pago no
instrumento desta perna, e `imported_arquivos=242` entra como estado de cache, que é o **#314** pedido.
A régua de custo do desenhador se move com a árvore e continua **colhida, não asserida**: `pior_us=6 701`
e `us_por_quadro=600,0` contra os `8 081 / 705,9` do carimbo velho, ambos dentro da janela de `33 300 µs`.
Das quatro linhas de comentário re-derivadas nesta emenda, **três** caem em arquivos limpos e uma não —
e é por isso que o par de números dela vai escrito, não o ponteiro sozinho: `water_sim.gd` está intacto na
árvore de trabalho (`git status --porcelain` vazio para ele), então `_aer` em
[`water_sim.gd:193`](src/world/water_sim.gd#L193) e o [`clear()`](src/world/water_sim.gd#L240) em `:240` são
verdade nos dois lados; o [`water_surface_y`](src/world/voxel_world.gd#L1400) é **`voxel_world.gd:1400-1402`**
no blob de HEAD **e** no da `main` — o arquivo tem **1 764** linhas nos dois e `func water_surface_y` abre na
**1399**, conferido com `git show` — mas **1433/1434-1436** na árvore de trabalho, onde o arquivo sujo da
outra frente tem **1 798** linhas (**+34**). É o **#223** na forma mais traiçoeira: o ponteiro é verdadeiro,
conferível e está fora da data só para quem o abre no disco. O quinto (o `connect` de `main.gd:82` →
[`vegetation.gd:591`](src/world/vegetation.gd#L591)) e o do gate
([`tests/vegetation_world_test.gd:1775`](tests/vegetation_world_test.gd#L1775) →
[`vegetation.gd:1476-1480`](src/world/vegetation.gd#L1476), o corpo de `_idade_do_boot` no blob de HEAD) ficam
em arquivos que esta perna escreve, e por isso valem contra o commit que esta passada cria.
**#222** — o `STAMP runner_md5=` é o md5 de um caminho fixo no driver
([`.tools/w_pouso26.ps1:74`](.tools/w_pouso26.ps1#L74)), então os onze braços carimbam
`b6170f67…` (o runner de reações) e o md5 real do runner da vegetação (`08cbdd99…`) nunca entra no carimbo.
Fica aberto também, com dono: a `colher(x, z, quem)` (`vegetation.gd:1219` na árvore deste pouso; hoje
[`vegetation.gd:1633`](src/world/vegetation.gd#L1633)) era
porta **sem comprador em `src/`** — `COLHER_SRC_FAUNA = 1` estava reservado e vazio, e a única chamada era o gate
(uma só, `tests/vegetation_world_test.gd:639` naquela árvore; hoje são **quatro** — `:745`, `:2529`, `:2538`
e `:2799`, as três primeiras passando `COLHER_SRC_SONDA` pelo `_colher_src()` em `:3489` e a última
nomeando `COLHER_SRC_JOGADOR`) — o comprador veio depois, e veio de duas pernas: a 34 pôs o jogador na
porta `_colher_alvo` com `COLHER_SRC_JOGADOR` (linha **776** na árvore comitada, escrita como prosa porque
o `player.gd` da primária está sujo da outra frente), e a 31 pôs o herbívoro
([`herbivore.gd:240`](src/entities/herbivore.gd#L240)) com `COLHER_SRC_FAUNA`, com a tabela hoje em
[`vegetation.gd:536-540`](src/world/vegetation.gd#L536-L540) e `COLHER_SRC_COUNT = 3` — o **#281** fecha com esse
pouso — e o **#194** continua
aproximado, porque dois `nivel` (**9,86** e **20,69**) na mesma árvore e meia hora são a régua medida por
dentro. O **#205** (colheita sem origem) foi pago por `da2a965`, com o motivo × espécie nomeado
(`recusa nomeia toda amostra buckets=40/40 motivos_com_testemunha=8/8`). `Channel.COUNT` continua **3**,
`FORMAT_VERSION` **1**, `GEN_VERSION` intocado, e os quatro arquivos sujos da água na primária
(`src/entities/player.gd`, `src/rendering/water_fx.gd`, `src/world/voxel_world.gd`,
`tests/water_world_test.gd`) não aparecem em nenhum dos nove numstat da perna. A fila serializada passa a
**22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 31 → 28 → 13**: a 30 saiu da frente e a **31 (fauna) é a
compradora da `colher`**, o que a põe antes da 28 pelo mesmo motivo de sempre — duas mãos no mesmo
`src/entities/wolf.gd` é o incidente do dossiê 03.

**As três réguas, rodadas na árvore final dos documentos deste pouso**, com o corpus nomeado (`git ls-files
'*.md'` menos `docs/evidence/` e a licença de terceiro = **47** folhas): âncoras **47** arquivos · **5 788**
ponteiros · **237** rótulos · **6 442** links com **61** casos objetivos, dos quais **0** sobrevivem contra o
conteúdo de HEAD — **57** caem em `src/world/voxel_world.gd` e **4** em `src/entities/player.gd`, os arquivos
sujos da outra frente, e isso é o **#223** com número; cites **5 364** conferidas · **56** arquivos
inexistentes · **0** números fora; ids **5 393** · **1 252** ausências em **44** folhas · **733** tokens. A
deriva que o merge abriu em `src/main.gd` (+79) e `src/ui/hud.gd` (+13) foi re-derivada por identidade de
conteúdo: **1 080** números movidos sobre **1 492** ponteiros emparelhados, em **37** folhas, e as duas
páginas novas — que a máquina da casa descarta por nascerem depois da base, o **#224** — fecharam **41**
linhas com **0** rejeições. O selo de evidência saiu por último, de fora do corte: **170** entradas com
**170** `OK`. A folha de números está na seção "O pouso da perna 30 na `main`" do status.

**Registro de 2026-12-02 (3) — o pop-in da flora fecha como perna de defeito sobre peça pousada, e o
`MultiMesh` passa a ter capacidade fixa.** Nada aqui é exceção de ordem nem gate de fase, e **não houve
`push`**: a autorização é o pedido do dono — *"ta com popins, bug visual depois que foi mexido nisso , tem que
arrumar e reaplciar na main..."*, com uma lâmina verde-clara do tamanho de um prédio cortando o céu — e a
segunda palavra dele depois da primeira tentativa, *"ainda nao resolveu"*, com lâminas de relva enormes e uma
folha escura de arestas retas, é o que obrigou o **mecanismo**, não o adjetivo. **Emenda do mesmo registro,
com a mesa na mão:** aquele "não houve `push`" é a leitura do pouso local e foi superada pela palavra seguinte
dele — *"terminando e testando, pode colocar na main por favor"* — que publicou: `git ls-remote --heads origin
main` devolve **`9e60ff894b45de4209e3cf5ea020ed1f1e37835d`**, `git rev-parse refs/heads/main` devolve o
**mesmo** SHA (gap **zero**), e as árvores `:src` / `:tests` de `9e60ff8` são as do pin `4f11241`, então os
números desta folha descrevem a `main` publicada **por identidade de árvore**, não por corrida nova.
A perna é de defeito sobre
peça já pousada, como a 19 e a 29: **nenhuma posição de fila se move**. A cadeia é `15017ab` (14:46, o gate
nascendo vermelho com o instrumento consertado) → `d8cdf7b` (14:53, o conserto: **47/−18** em
`src/rendering/vegetation_fx.gd`, **+6** no runner) → `9865675` (15:48, as testemunhas) → `git merge --no-ff
fix/flora-pop-in-multimesh-30b` = **`4f11241d525a49e7fedbff7a3085351ad7dba601`**, pais **`1f8d8a2`** e
**`9865675`**, **28 arquivos, +6 608/−9**, dos quais **2** de código e o resto `docs/evidence/flora-popin-30b`;
`git diff --name-only d8cdf7b 4f11241 -- src tests` devolve **vazio** e as árvores do pouso são `:src` =
**`5b622c04dab4…`** e `:tests` = **`46be2bcfc028…`**.

**O mecanismo, lido no código e confirmado em pixels.** A régua que separa "a escrita nunca chegou ao buffer"
de "chegou e o buffer perdeu" é `cheios` — vagas cujo transform lido de volta tem escala **ou** posição. Na
árvore com o defeito, de **737** vagas vivas **2** têm transform lido (`cheios=[2 5 3 1]`); na consertada,
**743** no primeiro pool (`count=[4096 4096 4096 4096] cheios=[743 5 993 1029]`) com o **mesmo** volume
escrito (`escritos_acum` 2 758 contra 2 770). A causa é uma linha: o `_grava()` que pousou com a 30
(`7df37d5:src/rendering/vegetation_fx.gd:224-226`) escrevia `mm.instance_count = _vivo[k]` **antes** do laço
de transform, e escrever `instance_count` é um `resize()` que re-aloca e zero-preenche — todo quadro em que a
população mudou descartava o que os anteriores escreveram (**160 realocações, 111 319 transform riscados**
na janela de 40 quadros do vermelho). As lâminas do segundo quadro são a outra metade da mesma semântica,
medida antes de escrita: **encolher a capacidade não clampa** um `visible_instance_count` escrito à mão
(`.tools/_mm_headless_probe.gd`, `P6 apos_encolher_2 cap=2 visible=4`) e o default dele é **−1** = todos. O
conserto troca a **grandeza variável**, não o volume de escrita: capacidade nascendo uma vez no teto
(`4f11241:src/rendering/vegetation_fx.gd:153`, `TETO_POR_ESPECIE = 4096` em `:30`) e
`visible_instance_count` escrito **depois** dos transform em `:284`, com a guarda de derivação
re-sincronizando em fatias de `:34` quando alguém voltar a mexer na capacidade (`:286`). Preço fixo e
declarado na época: **786 KiB** CPU-side, uma vez. **Os cinco números acima são da árvore do pouso da 30b**
— conferidos contra `git show 4f11241:`, cada um cai exatamente na linha que a folha publicava — **e não
valem na de hoje**: os **+689/−190** que a 33 escreveu no desenhador moveram todos. Contra `dd33348` a
capacidade nasce em [vegetation_fx.gd:339](src/rendering/vegetation_fx.gd#L339), a constante única virou a
tabela [`TETOS` `:96`](src/rendering/vegetation_fx.gd#L96) (dez cotas por espécie, não um `4096` para tudo),
o `visible` sai em [:473](src/rendering/vegetation_fx.gd#L473), a guarda em
[:475](src/rendering/vegetation_fx.gd#L475) e o `RESYNC_FATIA = 2048` em
[:105](src/rendering/vegetation_fx.gd#L105). E o preço declarado estava errado por aritmética — 4 × 4 096 ×
48 B são **768 KiB**, não 786 — e hoje é **medido**, não declarado: 5 744 × 64 B = **359 KiB** na checagem
`canal custom paga RAM`, a mesma linha nas duas mesas. É o **#248**, com a linha "Vegetação viva" da tabela
de orçamentos acima como lugar do número vivo.

**Os pixels, no mesmo instrumento e na mesma semente.** `pop30pre` = `7df37d5` com o defeito contra
`pop30g` = `d8cdf7b` sem ele, semente `20261116`, olho do jogador, passeio de 8 guinadas, GPU real ligada,
`SHADER ERROR` **0** nos dois: `frac_mudou` **0,1063** → **0,0110** (×9,7) e o marcador do pior quadro troca
de natureza — `MARCADOR_612=0.0000 bbox=VAZIO` (o verde-escuro que existe num quadro e não existe 0,6 s
depois) contra `MARCADOR_1990=0.0648 bbox=0..1278 x 394..622 (100 % x 37 %)` (a relva, estável nos dois
instantes e nos oito ângulos). O terceiro log da mesa (`pop30f`) está **desqualificado** e arquivado assim:
5 `SCRIPT ERROR` de `global_aabb` silenciaram a leitura de vizinhança — é o **#244** pago com a própria
corrida. Testemunha em [`docs/evidence/flora-popin-30b/readback.md`](docs/evidence/flora-popin-30b/readback.md).

**A checagem nova, com o par vermelho↔verde e a mutação.** O censo do runner vai de 20 para **21**
(`4f11241:tests/vegetation_world_test.gd:90` — na árvore de hoje a constante está em
[tests/vegetation_world_test.gd:229](tests/vegetation_world_test.gd#L229) e vale **39**, a cadeia da 33 sendo
**21 → 22 → 23 → 24 → 36 → 39**) com a porta
`quadro de realocacao reescreve o pool`. Vermelho em `15017ab`: `realocacoes=160 riscados=111319
deficit_pior_quadro=111013 | cap=[0, 0, 0, 0] des=[-1, -1, -1, -1]`; na segunda passada do instrumento
consertado, `realocacoes=80 riscados=73090 deficit=2817` com a capacidade **encolhida** pelo `_grava` velho e
`visible` **nunca publicado**. Verde nas duas baterias: `realocacoes=0 riscados=0 reescritos=0
deficit_pior_quadro=0 deficit_da_janela=0 | cap=[4096, 4096, 4096, 4096] des=[779, 5, 1024, 1043]`. A prova
de que ela pode falhar pelo motivo certo é uma mutação: tirando **só** a linha do `visible`
(`_pop30_gate_mutanteB2.log`) a checagem sai `realocacoes=0 riscados=0 deficit=0` **e mesmo assim vermelha**
com `des=[0, 0, 0, 0]` contra `vivos=2553->2851` — as três cláusulas mordem coisas diferentes. A primeira
mutação (`_pop30_gate_mutanteB.log`) ficou **verde** e não provava nada; fica arquivada como testemunha do
instrumento, não do código.

**As duas baterias, em série, com amostrador ligado.** Nove braços cada, `SCRIPT ERROR` **0** nos logs das
duas. No **clone limpo do merge** (`C:/tmp/aetherfall-pin-30bm`, `porcelain_src_tests=0`, árvores **iguais**
às do HEAD, `dll=ausente`): vegetação **21 / 0 / 14/14 / 28,908 s**, suíte **279 / 2**, reações
**330 / 10 / 57,001 s**, água **36 / 0 / 29/29**, blocos **16 / 0 / 9/9**, bake-off A **12 / 1**
(`composta=11498,00`) e C **12 / 0** (`11102,92`), RNG **27 / 0**, journal **128 / 0 / 7/7**, áudio **84 / 0**
— **147** amostras com `pid`, **2** cegas. Na **árvore mergida** (`porcelain_src_tests=4` — a sujeira alheia
dos quatro arquivos da água): vegetação **21 / 0 / 28,992 s**, suíte **279 / 0** com `pior passo=19.60 ms`,
reações **367 / 3**, água **38 / 0 / 31/31**, blocos **16 / 0**, bake-off A **12 / 0** (`11302,07`) e C
**12 / 1** (`11608,14`), os três restantes verdes — **145** amostras com `pid`, **1** cega. Nenhum vermelho é
desta perna e cada um tem nome: **11** do **#38** (a `.dll` de `native/` coberta pelo `bin/` do
`.gitignore`, com o censo `330/367` por consequência) e **1** da família **#60**/**#62**; as quatro compostas
desta revisão (**11 302,07 / 11 608,14 / 11 498,00 / 11 102,92**) têm dispersão de **505,22 ms** contra a
folga do critério de **210,11 ms**, com os vereditos A↔C **invertendo** entre as duas árvores de mesmo SHA de
código — o teto não foi movido por causa disso. O **#194** morde só na mergida
(`teto_dreno_ms=33,87` estourando `janela_hitch=33,30` com `worst_frame_ms=15,12` — o frame **cabe**, o teto
não) e sai verde no pin (`31,46`); o **#20** continua intermitente (`trips_solo=1` no pin, `4` na mergida,
`trips_matilha=0` nos dois). Fica o erratum, escrito aqui e não no histórico: a mensagem de `d8cdf7b` publica
`29,268 s` onde o log selado diz **29,266 s**, e os cinco verdes/mutantes (14:49–14:53:39) foram medidos na
árvore de trabalho **11 s antes** do commit que os cita — o número pineado é o do clone limpo,
**28,908 s**.

**Cinco furos novos, todos com dono.** **#241** — a régua de volume é **vazia** para `MultiMeshInstance3D`:
um corpo espalhado de forma saudável tem caixa do tamanho do mapa sempre (`VIZINHO_base#0 vol=444253` no
lado **consertado** contra `178551` no defeito), então a régua acusaria mais forte o quadro bom; o que decide
é o par `count`/`des` por pool. **#242** — um braço que o `frame()` re-escreve é **transitório**: a
`publica_teto` zera o `visible` para perguntar "a folha vem do `visible`?" e o `_grava()` republica em um ou
dois quadros, então o negativo daquele braço é mais fraco do que a mesa dizia. **#243** — a testemunha de uma
corrida mora na árvore onde ela correu e `.tools/` é gitignored: os vinte PNGs nasceram em
`.qoder/worktrees/pre-fix-30/.tools/` e só viraram arquivo porque foram **copiados** para
`docs/evidence/flora-popin-30b/` antes da bateria; a regra é cópia, não `pid` vivo. **#244** —
`global_aabb` **não** é acessível por propriedade em `MultiMeshInstance3D` embora a classe seja
`GeometryInstance3D`; a forma viva é `vi.get("global_aabb")` com verificação de tipo. **#245** — um censo de
runner pode andar **sem commit**: a bateria da primária imprimiu água **38/31** onde o HEAD tem **36/29**
(`tests/water_world_test.gd` tem `EXPECTED_CHECKS: int = 36` na linha **94** no `git show HEAD` e a árvore de
trabalho tem **38** na **106**), face do **#223** no rodapé de um gate. Dono de
#241–#244: a passada que re-derivar o instrumento de janela; **#245** com o **#223**. **#221**/**#222**,
**#194**, **#20**, **#38**, **#60**/**#62** e o **#216** seguem abertos com seus donos.

**A cláusula do load, medida depois do pouso (2026-12-02).** O dono estreitou a queixa — *"os bugs acontecem
depois que o jogo abre e carrega algo, depois que carrega, que da isso"* — e as mesas acima julgam o **boot**:
o caminho do load é o único que tem **reconstrução em fatias**, que é justamente onde o `visible` adiantado
criaria corpo no ar. O braço `loadflora` da sonda em janela roda as duas linhas de flora do
[`main.gd:1242-1243`](src/main.gd#L1242-L1243) na árvore pousada (`vivas=2775->2500`,
`resync_pedido_pelo_campo=true`, `seed=20261116->20261116`) e conduz `fx.frame()` à mão, uma amostra por
fatia: `VIGIA fatias=8`, com `desenhadas == bons`, `nulos=0` e `tortos=0` em **toda** amostra dos quatro
pools — **60** amostras contadas nos dois logs, e nelas `desenhadas == vivo` também, as três igualdades sem
exceção: a contagem do desenhador **cai** com o resync (pool 1: `vivo=744` no quadro zero, `115` na fatia 1,
`645` na 8, que é o censo depois do boot) e sobe fatia a fatia enquanto a régua acompanha vaga por vaga,
**zero** `CORPO_SEM_TRANSFORM`, **zero** `CORPO_GIGANTE`,
`SCRIPT ERROR` **0**, `SHADER ERROR` **0**, `frac_mudou=0.0103` e `MARCADOR_1990=0.0649=0.0649` no par de
instantes. A régua percorre só as vagas `< visible_instance_count` (o **#241** aplicado ao instrumento) e a
sentinela `TODAS(-1)` sai **0** vezes, então o que ela leu é a contagem que o engine usou. **O load não tem
pop-in nesta árvore** — o que não quer dizer que o quadro que o dono viu seja flora: as duas testemunhas
desta folha têm nome e a mesa dele não é esta árvore (§6/§7 do readback, `sonda_load_pop30i.log`). Dois furos
saem daí, com dono: **#246** — régua de caminho **fatiado** tem de correr **dentro** do fatiamento; a primeira
vigia amostrou por quadro desenhado, chegou depois das 8 fatias (`resyncs=1` já na primeira amostra) e mediu
o mundo em que o defeito não existe — vale para `RESYNC_FATIA`, `FLOW_PER_TICK` e todo dreno de fila; dono: a
passada que re-derivar o instrumento de janela. **#247** — o load medido vai do `clear()` para frente e **o
disco fica fora**, porque `SLOT := "alpha"` é o save do dono e instrumento nenhum desta casa escreve nele;
`world.edits` do arquivo e a recusa por `GEN_VERSION` seguem sem testemunha de janela — dono: o instrumento
que rodar load com slot de teste próprio.

**Fila e autorização.** A serializada continua **22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 31 → 28 → 13** — a
30 ✅ cumpriu a posição dela na frente da 31, e esta perna não adiciona elo. A 18 **re-rome o gate** nesta
árvore (item 5 de "Branches") e a régua contra a qual o crescimento dela se mede é o `teto_dreno_ms` acima.
`Channel.COUNT` continua **3**, `FORMAT_VERSION` **1**, `GEN_VERSION` intocado e a projeção do `TickJournal`
não foi tocada — `git diff --name-only 1f8d8a2 4f11241 -- src/persistence src/world/aether_field.gd` devolve
**vazio**; os quatro arquivos sujos da outra frente (`src/entities/player.gd`, `src/rendering/water_fx.gd`,
`src/world/voxel_world.gd`, `tests/water_world_test.gd`) não aparecem em nenhum numstat desta perna e **não**
foram tocados nem comitados por ela. Nenhum gate de fase se fecha aqui (mandato 4) e `push` continua palavra
do dono, com prova em `git ls-remote --heads origin`. A folha de números — queixa, mecanismo, pixels, checagem
com mutação, as duas baterias e os cinco furos — está na seção "O pouso da perna 30b na `main`" de
[`docs/melhorias-status.md`](docs/melhorias-status.md).

**As três réguas, rodadas na árvore final dos documentos deste pouso**, com o corpus nomeado
(`git ls-files '*.md'` menos `docs/evidence/` e a licença de terceiro = **47** folhas): âncoras **47**
arquivos · **5 808** ponteiros · **237** rótulos · **6 463** links com **61** casos objetivos, dos quais **0**
sobrevivem contra o conteúdo de HEAD — os **61** foram conferidos linha a linha contra `git show HEAD:` e
**57** caem em `src/world/voxel_world.gd`, **4** em `src/entities/player.gd`, os arquivos sujos da outra
frente, o que mantém o **#223** com número e a perna sem caso novo; cites **5 384** conferidas · **56**
arquivos inexistentes (todos da classe "peça que a página declara comprar") · **0** números fora; ids
**5 428** citados · **1 268** ausências em **44** folhas · **741** tokens distintos. A deriva que o merge
abriu nos dois arquivos de código — `src/rendering/vegetation_fx.gd` **+93/−7** (515 linhas) e
`tests/vegetation_world_test.gd` **+120/−2** (1 044) — foi conferida ponteiro a ponteiro: **23** citações nos
dois arquivos, sendo **9** já qualificadas por revisão ou dentro do texto de erro citado, **14** vivas contra
HEAD (todas batendo com o conteúdo da linha) e **2** re-derivadas nesta folha — `442`→**452** no gate do
`colher`, `84`→**90** no censo que a perna subiu de 20 para 21. O selo de evidência saiu por último, rodado
**de dentro** de `docs/evidence/flora-popin-30b/`: **77** entradas com **77** `OK`, **0** `FAILED`, **0** CR.
Os números das três réguas acima são os da árvore que **contém esta folha**, e o par das corridas está
medido: a primeira, escrita quando esta frase ainda não existia, dava âncoras **5 806** ponteiros e
**6 462** links e cites **5 382**, contra **5 808**, **6 463** e **5 384** desta — a diferença é o próprio
ponteiro que cita o status, que a varredura lê duas vezes (rótulo e âncora) e o outro padrão conta como um
link; ids sobem de **5 427 / 1 267** para **5 428 / 1 268** pela mesma razão de folha, porque a palavra
`FAILED` da linha do selo é lida como nome de peça e não como sentinela de log, enquanto **47** arquivos,
**237** rótulos, **61** casos, **44** folhas e **741** tokens ficam intactos — a palavra já estava no conjunto
distinto, lida no status em
[`docs/melhorias-status.md:6948`](docs/melhorias-status.md#L6948) e três vezes na página 30. O ponteiro novo
cai em linha não-branca e por isso não abre caso. A terceira corrida, depois de escrita esta sentença,
devolveu exatamente os números publicados: é o **#202** medido em vez de alegado.
A folha de números está na seção "O pouso da perna 30b na `main`" do status.

**As mesmas três réguas, re-corridas na árvore do fecho do load (2026-12-02)**, com o mesmo corpus nomeado
(**47** folhas) e a **base conferida antes da comparação**: o `9e60ff8` — a folha do pouso da 30b — foi
exportado para fora do repositório (`git archive 9e60ff8 AGENTS.md docs src tests native README.md | tar -x`)
e a régua de ids corrida ali devolve **47** folhas · **44** com ausência · **5 428** citados · **1 268**
ausências · **741** distintos, exatamente os números da folha do pouso. É a identidade dos dois lados que
autoriza dizer que a diferença do disco é do fecho e não do instrumento. No disco de hoje: âncoras **47**
arquivos · **5 810** ponteiros · **237** rótulos · **6 466** links e **61** casos objetivos, com a mesma
divisão conferida contra o conteúdo de HEAD — **57** em `src/world/voxel_world.gd`, **4** em
`src/entities/player.gd`, os arquivos sujos da outra frente — e **nenhum caso novo** aberto pelas duas
folhas; cites **5 386** conferidas · **56** arquivos inexistentes · **0** números fora; ids **5 443**
citados · **1 281** ausências em **44** folhas · **751** tokens distintos. Os **10** tokens novos da régua
de ids, lidos no diff dos dois conjuntos e não de cabeça, são `loadflora`, `CORPO_SEM_TRANSFORM`,
`CORPO_GIGANTE`, `escrita_vs_desenhada`, `publicada_adiantada`, `vagas_fantasmas`, `drenagem_extra`,
`resync_concluido_em_quadros`, `replanta_por_semente` — sentinela ou campo que a sonda imprime, ausente de
`src/` por construção — **e um décimo que não deveria existir**: `b0f165a`, um SHA que a primeira versão
desta folha escreveu sem ter medido e a régua leu como nome de peça. Mandato 1 com o rosto de uma folha:
um número digitado entra no corpus como se fosse código. A afirmação saiu — o SHA não é commit de nada, e
o que está no git é `9e60ff8` — mas o token fica, porque a folha que corrige precisa nomear o que corrigiu.
A re-corrida das três réguas depois de escrita esta sentença é o **#202** pago: os números deste parágrafo
são os da árvore que os escreve.

O selo re-cortado com o braço do load devolve **81** entradas com **81** `OK`, **0** `FAILED`, **0** CR,
exit 0, `sha256sum -c` rodado **de dentro** de `docs/evidence/flora-popin-30b/`. Comparado lista a lista
contra o selo do pouso, que está no git: **4** entradas novas — `sonda_load_pop30i.log`,
`sonda_load_pop30h_vigia_tardia.log`, `load_a.png`, `load_b.png` — **0** perdidas e **2** com valor movido
por trabalho real, `_pop30_view.gd` (o braço `loadflora` e a `_vigia_resync()` entraram nele) e
`readback.md` (§6 e §7). Os outros **75** estão byte a byte como no pouso. Isso corrige o que a primeira
versão deste parágrafo afirmava: dizia "**o re-corte sobrescreveu o selo de 77 entradas**, que era a
testemunha do pouso" e "**os 22 arquivos novos do fecho tinham hash conferido um a um antes do corte, com
os 59 antigos inalterados" — as duas frases estavam erradas **e eram conferíveis**: o manifesto velho é
arquivo rastreado (`git show 9e60ff8:docs/evidence/flora-popin-30b/artifacts.sha256`, **77** linhas), então
o **#243** não morde aqui como mordeu na véspera, e a aritmética do delta é 4, não 22, porque a régua conta
entradas e a passada acrescentou quatro arquivos.

**Registro de 2026-12-02 (4), autorizada pelo dono na própria conversa — a vegetação modelada entra como
pauta, e nenhuma linha de `src/` ou `tests/` foi escrita por este registro.** O pedido é o dele, lido na
folha: *"o mato essas copisas nao ta legal mas ja arrumou o bug, eu preciso que a logica dos matos ele
renderizae na area mas que seja amtos mesmo, pegar alguns modelso de amtos, grams na internet pra trazer e
nao esse modelo e atrebhlhar esses amtos mas que pro player ele nao fique crescendo assim do nada, ele
renderize na area e depois de x tempo vai evoluindo, algo masi real sacou? trablhar o phisics tbm nessas
coisas mas simpels e se algum bloco de terra com grama tiver na agua nascer outros tipos de vegitacao, mas
isso se for caracterizado rio, lagoa e assim vai... preciso de algo modelado e leve... dependendo do tempo
de mapa ou que o jogo considerar ele ja nascer com x tamnho pra estimar idade dele, tamanho, cor, ciclo de
vida mesmo"*. Entra no "dentro" como
[`docs/planos/33-vegetacao-modelada-idade-e-vento.md`](docs/planos/33-vegetacao-modelada-idade-e-vento.md),
branch `feat/vegetacao-modelada-33` — a pauta e o código no mesmo ref, aberta da `main` em `9680fea`, na
**árvore primária** — a primeira linha de `git worktree list` é a raiz `C:/Aetherfall` checkoutada nesta
branch (em `bdd2ed5` quando esta folha foi escrita), sem worktree separado, porque é o `Rodar.bat` do dono
que tem de mostrar o fruto — dono o agente `vegetacao-modelada-33`.
Prova de que isto é registro e não código: `git diff --name-only main...HEAD -- src tests` devolve **0**
arquivos e `git rev-list --count main..HEAD` vale **1** (o commit da pauta com as testemunhas), com a `main`
local **e** publicada em `9680fea` — o gap entre `refs/heads/main` e `origin/main` é **zero**, conferido por
`git ls-remote --heads origin main`.

**O número 33 não é o próximo livre da árvore de trabalho, e a varredura que decide isso é por ref.**
`docs/planos/32-relogio-de-dia-clima-e-ceu.md` existe e está comitada — `1751839`, 2026-12-02 14:32 local, em
`docs/pauta-relogio-clima-ceu-32`, com `feat/relogio-clima-ceu-32` checkoutada em worktree vivo — só não mora
nesta árvore, então a 33 não a linka daqui e também não gasta o número dela. É a regra do índice de furo
(Registro de 2026-11-26, o **#243**) aplicada a número de dossiê: confere-se com
`git log --all --diff-filter=A -- 'docs/planos/32-*'`, não com `ls`. O índice diz isso na linha própria.

**As seis corridas de mundo e a sonda em janela, todas arquivadas — nenhum número abaixo é de cabeça.** O
banco (`_veg32_measure.gd`): **26** candidatas `.glb` do pacote, `tri_soma=2 609`, `kb_soma=213`,
`us=62 051` de carga, `tex=0` em **26 de 26** e **todas** fechando em `y=-0,05`. A carga dos onze escolhidos
(`_veg33_load.gd`): `tri_soma=766`, `kb_soma=66`, `carga_us=12 986`, `por_carga_us=1 180` e
`com_canal_de_cor=0` em **onze de onze** — e a **sexta** corrida refaz a mesma régua no caminho
**rastreado**, depois de os arquivos estarem em `assets/vegetation/` (`_veg33_instalado.gd`,
`head=2594fd4` com `src_tree` idêntico ao do `9680fea`): `iguais_ao_banco=11` de 11, os mesmos
`tri_soma=766 kb_soma=66`, `carga_us=13 211`, `por_carga_us=1 201` e `com_canal_de_cor=0` — que é a
testemunha de que o `--import` não retopologizou nem reescalou nada e de que o `.import` gerado carrega.
A classe de água (`_veg32_deep.gd`, braço `c5`): `rio=1 540`,
`mar=2 044`, **`lagoa=0`**, `AGUA_PARADA_FORA_DO_CANAL` por bioma `[0, 0, 0, 2 044]`, e a pergunta afirmativa
da margem — coluna seca com grama em cima **com água parada vizinha** — devolve **0**. Os portadores por
espécie nova (`_veg33_carriers.gd`, cada um pelo predicado dela e não por subtração): taipa
`encostada=167` com `dentro_band=0`, nenufar `1 325 + 146 = 1 471`, flor `ok=217`, cogumelo **6** pelo pilar
da própria coluna contra **613** pela sombra do vizinho, samambaia **20** (honesto, não inflado), e aptas
lidas pelo código embarcado: `capim=2 543 samambaia=20 junco=3 307 musso=6 303`. A base da troca
(`_veg33_base.gd`): hoje `soma_pop=2 500 soma_tri=9 338` em quatro pools com `ram_kib=768`; a proposta soma
**pela máquina** `pools=10 instancias=15 184 tri_pior_caso=500 000 ram_kib=949` — **181 KiB** é o preço do
canal custom de 16 B por instância — e o mesmo campo com a malha nova e a população de hoje dá
`mix_boot_tri=67 024 razao_vs_hoje=7,18`. O custo do plantio do boot, que nunca tinha tido testemunha, rodou
duas vezes meia hora apartada: `us=133 125 / 26,79` e `us=133 659 / 26,90`.

**A questão do tom e do vento está fechada em pixels, não em documentação.** Quatro braços na mesma janela,
mesma semente, GPU real ligada: **A** (`INSTANCE_CUSTOM` num `ShaderMaterial`, o adotado) `SHADER ERROR 0`,
`vermelho=1 745 verde=1 061`, `frac_mudou=0,0100`; **B** (`get_multimesh_color()`) é **API que não existe no
4.7.2** e saiu `exit=0` com `Shader compilation failed` no stdout e o quadro todo em fundo — é o **#255**, e o
braço fica arquivado como controle negativo proposital; **C** (sem fase por instância) `frac_mudou=0,0180`
com as buckets de cor vazias, que é a prova de que a régua se move; **D** (sem shader, com
`vertex_color_use_as_albedo`) `1 729/885/0,0000` — a cor tem portante sem shader e não compra movimento
nenhum. Consequência de forma: o vento mora no `vertex()`, nunca no `_transforme()` por quadro, que é
exatamente o mecanismo do pop-in da 30b (`realocacoes=160 riscados=111 319`). E `.gdshader` no projeto:
**0 antes, 0 depois** — o material nasce de constante `.gd`, o precedente da 23 — então a cláusula do §3.1
daquela pauta não reabre.

**O que esta perna recusa, com o número que reabre cada recusa.** Textura/atlas: `tex=0` em 26 de 26, não há
comprador. Id de bloco novo: os `9…18` seguem reservados e o `PLANT` é da 18. Gerador novo para a lagoa:
`lagoa=0` medido, e `GEN_VERSION` é portão de load — recusaria todos os saves existentes. Transform reescrito
no CPU: o número do pop-in acima. LOD/`HotSet`: é P2, e o **#62** da malha ainda não fechou.
`VegetationManager`: o gerenciador que o prompt nomeava já foi recusado pela 30 com a sonda na mesa
(**4 980** varreduras para 2 500 postas, `162,1 ms` de boot).

**Fila.** A serializada continua **22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 31 → 28 → 13** e esta perna **não
pega elo novo**: é perna de defeito/qualidade sobre peça já pousada, como a 19, a 29 e a 30b, aberta porque o
dono apontou o mato feio e mandou modelar. O preço aceito, com a direção certa: **a 18, a 20, a 27 e a 31
re-romam o gate** na árvore deste pouso, porque as quatro passam por
[`src/world/vegetation.gd`](src/world/vegetation.gd) (a porta `colher()` é a compradora da 31) ou por
`src/main.gd`. Write-set lido em arquivo: `assets/vegetation/` (os onze `.glb` CC0 **instalados e
rastreados com o `.import` ao lado** — vieram de `models/_veg32/`, pasta coberta pela linha 21 do
`.gitignore`, e o SHA-256 de cada um foi conferido contra o membro do zip **e** contra o arquivo
rastreado),
`docs/vegetation-provenance.md` (novo), `THIRD_PARTY_LICENSES.md`, `src/rendering/vegetation_fx.gd`,
`src/world/vegetation.gd`, `tests/vegetation_world_test.gd`. **Não** encosta em `block_defs.gd`,
`world_gen.gd`, `Channel.COUNT`, `FORMAT_VERSION`, `GEN_VERSION` nem na projeção do `TickJournal` — e a
expectativa declarada é que uma corrida com a flora modelada **reproduza** os hashes publicados, porque
nenhuma planta entra na projeção; se o hash se mover, o defeito é desta perna.

**A licença é conferida por byte, não por adjetivo (mandato 8).**
`zip_sha256=fa7974a0d342bfe63c38664ba9f8ec1a4aab8ea25f099bdc56870e33588c4d9d` (10 537 521 B, **329** membros
`.glb`, **329** nomes únicos) e os onze arquivos do disco batem **11 de 11** com o membro do zip, com o hash
de 64 hex conferido **fora** do instrumento (`v33_sha256_disk.txt`, porque o `.py` imprime 16). A licença é a
do próprio pacote — `License.txt` dentro do zip, impresso cru no log, CC0 — e os caracteres de CR que ela
carrega vão escritos na folha de proveniência, não silentados. Nenhum asset do Veloren entra: o veto de
2026-11-18 continua, e esta perna não pede áudio nem `.ron`.

**Onze furos abre esta folha, com dono.** **#248** — a linha do desenhador publicava `786 KiB` para 4 × 4 096 ×
48 B, que são **768 KiB** (KB decimal lido como KiB binário), e a sonda media `ram_kib=768`; **#249** — o
plantio do boot nunca teve testemunha de custo, ***pago* por esta folha** com duas corridas; **#250** —
nenhum portador de idade do mundo: `_pôr()` zerava `_age[i]` na base da pauta e o boot rodava antes da
restauração do `tick`; **#251** —
a copa que sombreia o trecho **ao lado** não entra no pilar da própria coluna (`929` contra `613`); **#252** —
`com_canal_de_cor=0` em 11/11 **e** o canal da instância duplamente fechado: `9680fea:src/rendering/vegetation_fx.gd:146`
e `:447`;
**Cinco números deste bloco são da base da pauta (`9680fea`) e não valem na árvore do pouso**, porque a
própria perna moveu tudo o que ela descreve: a linha do `786 KiB` era `:152` e hoje é
[vegetation_fx.gd:99](src/rendering/vegetation_fx.gd#L99), os dois flags do canal eram `:146`/`:147` e estão
em [:318](src/rendering/vegetation_fx.gd#L318) (`use_colors` continua `false` **por decisão** — um só canal,
o braço D ficou arquivado como controle negativo) e
[:319](src/rendering/vegetation_fx.gd#L319) (`use_custom_data = true`), a terceira fechadura — o
`vertex_color_use_as_albedo = false` do material em `:447` — **deixou de existir**, porque o material é hoje
um `ShaderMaterial` em [:850](src/rendering/vegetation_fx.gd#L850), e o `_pôr()` que zerava `_age[i]` em
`9680fea:src/world/vegetation.gd:655` passou a recebê-la por argumento em
[vegetation.gd:1487-1490](src/world/vegetation.gd#L1487-L1490). É o **#28** na face de valor, e é o motivo
de o registro da pauta citar a revisão.
**#253** — duas sondas, a mesma malha, 0,05 m de divergência (AABB cru contra caixa transformada pelo nó, e
só a segunda pousa no mundo); **#254** — `--check-only` **não** vê método inexistente: API do Godot 3 passou
com exit 0 duas vezes, o erro apareceu em execução dentro de `_initialize` e **quatro** processos strandaram
até o instrumento ganhar vigia de `process_frame` — é o **#216** com o mecanismo nomeado, pago por esta folha;
**#255** — um `SHADER ERROR` não faz o processo falhar, então um gate que confere exit code mais pixels
não-zero lê "não há shader" como "shader ok"; **#256** — não existe régua de volume para
`MultiMeshInstance3D` (`aabb=<null>` em 4/4 braços); **#257** — o domínio **medido** do pré-gate: ele vê erro
de **tipo** (exit 1, `Cannot assign a value of type "Vector2" as "Vector3"`) e não vê método renomeado;
**#258** — cena montada dentro de `_initialize()` fica **fora** da árvore: `frac_mudou=0,0000` honesto para um
quadro nunca desenhado, pago por esta folha com `_estado()` **dentro** da sonda. Dono de **#248–#253** e
**#255**: esta perna; **#254**, **#256–#258**: a casa, com o instrumento copiado para dentro da evidência.

**Fica escrito como débito, não como feito.** ~~As doze checagens novas do gate (censo do runner
[21 → 33](tests/vegetation_world_test.gd#L90)) **não existem ainda**~~ — **esta frase é a leitura da pauta e
foi superada pelo código da própria perna**: o censo fechou em **39** (`21 → 22 → 23 → 24 → 36 → 39`, o
ponteiro velho `#L90` hoje cai na lista de testes — `&"_test_campo_reprodutivel"` — e a constante está em
[tests/vegetation_world_test.gd:229](tests/vegetation_world_test.gd#L229)), com vermelho, verde e mutante
para cada dente, e nada desta folha antecipava os números que só existem na corrida. O registro do pouso —
as duas mesas, os furos **#263–#274** e as réguas da árvore final — está no bloco
`Registro de 2026-12-03` abaixo. As três réguas desta pauta, naquela árvore, com o corpus nomeado
(`git ls-files '*.md'` menos `docs/evidence/` e a licença de terceiro, mais as folhas sujas = **48**):
âncoras **48** arquivos · **5 867** ponteiros · **238** rótulos · **6 532** links e **63** casos objetivos,
dos quais **2** são da folha nova e os dois são o mesmo link (`../vegetation-provenance.md`, dois
`LINK QUEBRADO` — o arquivo que o commit do asset escreve); cites **5 439** conferidas · **59** arquivos
inexistentes · **0** números fora, e duas das 59 são `docs/vegetation-provenance.md` (uma no AGENTS.md, outra
no índice) — o mesmo débito com outro rosto, porque uma régua vê o `arquivo.md` nu e a outra vê o link
relativo; ids **5 559** citados · **1 335** ausências em **45** das 48 folhas · **793** tokens distintos, e
os nomes novos da 33 (`taipa`, `nenufar`, `flor`, `cogumelo`, `musso`, `riparia_exige_portador`,
`idade_sobrevive_ao_load`) estão nessa lista porque a folha os nomeia antes de existirem. Publicado o
proveniência, caem os dois `LINK QUEBRADO`, os dois `FALTA` e um punhado de ids. O selo `artifacts.sha256`
da pasta de evidência corta-se **depois** do gate do código, não agora — é o **#202** medido em vez de
alegado. Nenhum gate de fase se fecha aqui (mandato 4), nenhum número publicado foi re-medido por esta
folha, e `push` continua palavra do dono, com prova em `git ls-remote --heads origin`.

**Registro de 2026-12-03 — o código da perna 33 pousa na `main` local, e o mato passa a ser malha com
idade, cor e vento.** Nada aqui é exceção de ordem nem gate de fase, e **não houve `push`**: a autorização
do pouso local é a palavra dele — *"terminando e testando, pode colocar na main por favor"* — e o pedido que
abriu a perna é a queixa longa (*"o mato essas copisas nao ta legal mas ja arrumou o bug, eu preciso que a
logica dos matos ele renderizae na area mas que seja amtos mesmo, pegar alguns modelso de amtos, grams na
internet pra trazer e nao esse modelo... preciso de algo modelado e leve... dependendo do tempo de mapa ou
que o jogo considerar ele ja nascer com x tamnho pra estimar idade dele, tamanho, cor, ciclo de vida
mesmo"*), com as quatro queixas curtas do dia seguinte — *"cada quadrado tem uma"*, *"em cima da agua"*,
*"no gelo"*, *"ta tudo sem cor"* — que **só têm testemunha na mensagem do commit `11a5486`**: a palavra do
dono morava fora do git até a folha de números, que é o **#243** com rosto de conversa. A perna é de
**qualidade sobre peça já pousada** — como a 19, a 29 e a 30b — e por isso **nenhuma posição de fila se
move**. `git merge --no-ff feat/vegetacao-modelada-33` → **`dd3334829f8992e18174a815435b92fd013d18d1`**
(`Thu Dec 3 10:47:45 2026 -0400`), pais **`9680fea7a8f4…`** e **`bcf406b368b9…`**, **136 arquivos,
+14 008/−312**, dos quais **4** de código: `src/main.gd` **+8/−2**,
[`src/rendering/vegetation_fx.gd`](src/rendering/vegetation_fx.gd) **+689/−190** (1 014 linhas),
[`src/world/vegetation.gd`](src/world/vegetation.gd) **+593/−53** (1 427) e
[`tests/vegetation_world_test.gd`](tests/vegetation_world_test.gd) **+1 938/−57** (2 925). Vinte e dois
arquivos em `assets/vegetation/` (**11 `.glb` + 11 `.import`**, os nomes em
[`docs/vegetation-provenance.md`](docs/vegetation-provenance.md)), **104** em
[`docs/evidence/vegetacao-modelada-33/`](docs/evidence/vegetacao-modelada-33/readback.md), mais o dossiê 33,
o índice de planos, a folha de proveniência, `AGENTS.md`, `README.md` e `THIRD_PARTY_LICENSES.md`. A cadeia
`9680fea..dd33348` tem **15** commits (`bdd2ed5` pauta → `2594fd4` registro de ordem → `4fce49b` assets →
`039a80d` estado → `b879169` `base_y` e o nenufar → `a26ea5d` testemunhas → `dee011f` desenhador →
`1852911` testemunhas da malha → `d2e9332` testemunhas do desenhador → `3f3d0ea` gate 24 → 36 →
`11a5486` estado e cota → `73a0a41` os três dentes → `ec59a8c` gate 36 → 39 → `bcf406b` sonda em janela →
o merge). As árvores do pouso são `git rev-parse dd33348:src` = **`7b3d8860755a…`** e `:tests` =
**`6a4731447fb0…`**, **iguais** às da ponta medida — `git diff --name-only bcf406b dd33348 -- src tests`
devolve **vazio**, então os números pineados descrevem a `main` de hoje por identidade de árvore.

**A queixa tem cinco cobranças, e cada uma tem checagem com nome no gate.** *modelado, não esse modelo* →
a 19 `malha vem de glb e nao de quad`; *não cresce do nada, nasce com tamanho* → a 22
`nasce com tamanho da idade` e a 24 `idade sobrevive ao load`; *ripário por classe de água* → a 26
`riparia exige portador`; *phisics simples* → os dentes 30–31 do vento; *idade → tamanho → cor → ciclo de
vida* → a 29 `cor da folha troca a generica`. As quatro queixas curtas viraram regra com bucket nomeado, e
não adjetivo: **cada quadrado tem uma** → ruído de valor sem RNG (`_cobertura`, `COBERTURA_LAD=16`,
`COBERTURA_SAL=21` em [vegetation.gd:289-292](src/world/vegetation.gd#L289-L292)) com limiar por espécie
`[0,45,0,55,40,0,0,0,0,0,60]` — `colunas_com_alguma` cai de **9 550 (58,29 %)** para **6 640 (40,53 %)** com
as regras de solo/água e para **3 518 (21,47 %)** com o envelope, e o boot desta revisão posta
**1 619 (9,88 %)**; **no gelo** → o mesmo limiar apertado no bioma 0 com `COBERTURA_GELO=30`, varrido de 40 a
22 (**326-245-169-101-47** colunas aptas); **em cima da água** → `JUNCO_LAMINA_MAX=1`
([:252](src/world/vegetation.gd#L252)) com `REC_FUNDO`, e o vivo achou **534 dos 576** juncos em lâmina ≥ 2
(`lam0=42 lam1=0 lam2=45 lam3=489`), mais os **65** pés dentro de bloco sólido que o `REC_PE_SOLIDO`
(`_e_pe_livre`) passou a recusar; **tudo sem cor** tem duas metades — a samambaia que não tinha sombra
(`COPA_OK[2]: 1 → 3` com o pilar de ar `PILAR_AR=6`) sobe de **2 → 154** e o cogumelo de **1 → 7**, e a cor
em si mora nos três dentes abaixo.

**O teto de população deixou de ser herdado e passou a ser derivado, e o preço da cor é medido.** A tabela
do desenhador é `TETOS = [900, 328, 960, 2116, 160, 64, 12, 184, 52, 968]`
([vegetation_fx.gd:96](src/rendering/vegetation_fx.gd#L96)) = **5 744** vagas, cada teto o censo do
`_recusa_motivo()` da própria espécie × 1,05 arredondado em múltiplos de 4 — o **4 096** único da 30 media
excesso (`alem_teto=87`), que é o **#268 (a)**. A forma é `INSTANCE_CUSTOM` num `ShaderMaterial`
compartilhado (`use_custom_data = true`, `use_colors = false`, [:319](src/rendering/vegetation_fx.gd#L319))
com `.r` = fase, `.g` = tom de idade, `.b` = `ALTURA[sp]` **metros do mundo** e `.a` = jitter, e o vento
mora no `vertex()` ([`:172-173`](src/rendering/vegetation_fx.gd#L172-L173)) — nunca em `_transforme()` por
quadro, que é exatamente o mecanismo do pop-in da 30b (**111 319** transform riscados). Os três dentes
verdes, com o mutante de cada um:

```
OK cor da folha troca a generica … genericas_vivas=0 cores_distintas=12 (piso=10)
OK altura e no metro do mundo … assado_bate=10/10 cru_fora_do_metro=9/10 vao_cru_min=0.040
OK vento e proporcional a altura … canal_b_bate=10/10 taipa=2.00 capim=0.50 razao=4.0
```

Contra **M-A** a mesma linha sai `genericas_vivas=1184 cores_distintas=8`, contra **M-B**
`assado_bate=0/10`, contra **M-C** `canal_b_bate=2/10 taipa=0.50 capim=0.50 razao=1.0`, e cada mutante fecha
`39 checagens 2 falhas 31/32 testes concluidos`. É assim que a perna quitou **#268/#270** (o pacote vem sem
textura — `tex=0` em 26 de 26 — e a única cor que carregava era um menta genérico compartilhado, que é
literalmente o *"esse modelo"* da queixa), **#271** (o `.glb` cru tem 14–55 cm, e a relva desaparecia ao
lado de um voxel de 1 m) e **#272** (o vento proporcional à coordenada crua fazia a taipa varrer ~15× o
capim — o *"trabalhar o phisics ... mato se debatendo"*). O `9/10` de `cru_fora_do_metro` é cláusula
honesta, não sobra: exigir `10/10` afirmaria algo sobre o conjunto de `.glb` e não sobre o **#271**.

**A sonda com janela é a única que pode dizer que o shader compila, e ela carrega um negativo proposital.**
Quatro braços no mesmo processo, semente `20261116`, GPU real ligada (`Vulkan 1.4.359 - Forward+ - RX 9060
XT`), `STAMP head=ec59a8c`: `real` com `frac_mudou=0,0269`, `SHADER ERROR` **0** e `SCRIPT ERROR` **0** e
`malha_tri=70648` de flora contra os `219696` do mundo (**32 %** da geometria em quadro); `vento_so`
**0,1731**, que existe para a régua não ser adjetivo — ela **vê** vento de vértice, logo o 0,0269 não é
sonda fraca, é amplitude menor por construção (`VENTO=0,14` em
[vegetation_fx.gd:115](src/rendering/vegetation_fx.gd#L115) contra o `0,45` do controle = **3,2×** do gap, e
o resto é o termo de altura); `sem_shader` **0,0034**, que prova que o tom tem portante sem shader (o
balde `frio` sai **maior** — a cor vem do `COLOR` assado na malha); e `api_ruim`, o negativo que paga o
**#255** — **10** blocões de `SHADER ERROR: No matching function found for: 'get_multimesh_color'.` mais
**10** de `ERROR: Shader compilation failed.` num processo que termina com **exit 0** e ainda pinta 39 075
pixels verdes. A regra que o braço instala na casa é grepar o **stdout** e atribuir por linha de fonte
citada: `grep "^SHADER ERROR" | grep -vc get_multimesh_color` → **0**.

**O gate fechou em 39 checagens com vermelho, verde e mutante em cada salto**
([tests/vegetation_world_test.gd:229](tests/vegetation_world_test.gd#L229), `const EXPECTED_CHECKS: int =
39`). A cadeia **21 → 22 → 23 → 24 → 36 → 39** tem log por elo: `idade do boot segue o tempo do mundo` paga
o **#250**, `ordem da aptidao da coluna propria` é o braço **D** do fork do §11 da pauta (a mutação
`_gate33_mutante_ordemA.log` dá `23 checagens 2 falhas 15/16` com `esmagadas=flor_vermelha(passa=149
vence=0 comida_soma=149` — trocar a ordem não quebra o mundo, quebra **uma** espécie e a checagem nomeia
qual), `nenufar pisa o plano da agua` abre e paga o **#263**, as doze do §10 entraram em `3f3d0ea` e os três
dentes em `ec59a8c`. A testemunha de **origem** do verde existe: o braço na árvore **antes** da perna
(worktree desacoplado de `9680fea`) fecha `35 checagens 29 falhas 2/29 testes concluidos 23,500 s` com
`SCRIPT ERROR` **0**, e ensinou duas coisas que viraram código na mesma folha — `call` sem nome conferido
derruba o passo em silêncio (a primeira corrida do braço perdeu **19** checagens por um `Nonexistent
function 'tetos'`) e `_malha` **existir** não é a malha **ser** do pacote (o procedural da 30 devolve
`ArrayMesh`), que é o que obriga a cláusula `tri_min >= 16`. Quinze mutantes no total: **doze** do gate das
doze (onze vermelhos e o `loadtick0_velho` **verde**, que é o **#266** pago com a própria mesa — o `teto` do
`_idade_do_boot` **limita**, nunca levanta, e `6 999 < 10 568` torna o lado velho cego, então a checagem
virou **par**) mais **M-A/M-B/M-C**.

**As duas baterias, em série, com amostrador ligado — e o #222 cai aqui.** A ponta `bcf406b` na primária
(`porcelain_src_tests=4` — os quatro da outra frente, nenhum desta perna; dll `8a45ca3a…`, portador md5
`c3c6e3eed41e7fa0dda1f620797498e6`) e o **clone limpo do merge** (`C:/tmp/aetherfall-pin-33m`, `--import`
frio com `decorrido_s=19.1 exit=0`, `porcelain_src_tests=0`, **as mesmas duas árvores**). **Quarenta e
quatro** folhas entraram na pasta — **21** `ponta33_*` e **23** `pin33m_*`, cada uma com o próprio `STAMP` —
e como o driver novo passa `-runner` por braço, a varredura devolve **10 `runner_md5=` distintos**
(`tests\vegetation_world_test.gd` `d61e736b…`, `tests\smoke_test.gd` `164d41bd…`,
`tests\aether_reactions_test.gd` `b6170f67…`): primeira bateria da casa em que o carimbo responde "qual
runner" e não só "qual árvore". A janela de carga soma **287** amostras com `pid=` do projeto sobre **291**
em **21** braços. O rodapé pineado é o do clone: gate da vegetação **39 / 0 / 32/32 / 32,705 s**, suíte
**279 / 2**, reações **330 / 10**, água **36 / 0 / 29/29**, blocos **16 / 0 / 9/9**, bake-off A **12 / 0** e
C **12 / 0**, RNG **27 / 0**, journal **128 / 0 / 7/7**, áudio **84 / 0**, `--import` frio exit 0.

**Nenhum vermelho é desta perna, e cada um tem a linha lida.** Os **dois** da suíte do clone e as **nove**
linhas de nome das reações são o **#38** (a `.dll` de `native/` coberta pelo `bin/` do `.gitignore`,
`motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore`, com o censo `330/367` por
consequência). A **décima** do clone e a **única** da ponta são o **#194**, ambas na segunda cláusula da
mesma régua — o frame cabe, o teto não — e a terceira dente saiu **zero nos dois lados** (`trips_solo=0
trips_matilha=0` na ponta; BT estreito `soma=158374 pico=386 trips=0`, matilha `soma=75027 pico=181
trips=0` no clone):

```
ponta  FALHA dreno_nao_passa_do_teto_com_as_pecas_atomicas | worst_frame_ms=13.60 teto_dreno_ms=33.92 budget=8.00 nivel=19.28 scan=5.55 commit=1.08 frames=34/256 janela_hitch=33.30
pin    FALHA dreno_nao_passa_do_teto_com_as_pecas_atomicas | worst_frame_ms=15.38 teto_dreno_ms=34.32 budget=8.00 nivel=19.26 scan=5.97 commit=1.09 frames=34/256 janela_hitch=33.30
```

Os dois `nivel` a **0,02 ms** em árvores diferentes e meia hora apartada são o **#194** aproximando-se por
dentro. A água conta **38** na ponta e **36** no clone porque o `tests/water_world_test.gd` sujo da outra
frente tem censo maior que o do HEAD — o **#245** com a outra face, e é por isso que o número pineado é o do
clone. Os quatro bake-offs fecham com `corpo_sha256=5d23b65ebea293e376d53e0f7b9710173568f36981e541a928aa8640cbe67034`
**idêntico** (o corpo do pouso da 29, intacto) e `composta` **10 869,51 / 11 136,37 / 11 000,89 /
10 950,26** contra o teto **11 313,03**; a dispersão das quatro (**266,86 ms**) segue maior que a folga do
critério (**176,66 ms**) — **#60**/**#62** em pé, publicado e não cortado, e nenhum teto se moveu.

**A cláusula do dono — "só visual" — conferida contra o diff, não contra a frase.** `git diff --name-only
9680fea dd33348 -- src/ai src/items native src/entities/wolf.gd src/entities/player.gd
src/world/block_defs.gd src/world/world_gen.gd src/world/aether_field.gd src/persistence
src/world/voxel_world.gd src/rendering/water_fx.gd src/rendering/aether_viz.gd` devolve **vazio**, e os
quatro arquivos sujos da outra frente não aparecem em nenhum numstat da perna. [`Channel.COUNT`](src/world/aether_field.gd#L9)
continua **3**, [`FORMAT_VERSION`](src/persistence/tick_journal.gd#L4) **1**, `GEN_VERSION` intocado e a
projeção do `TickJournal` não foi tocada — e a expectativa declarada no registro de pauta era que uma
corrida com a flora modelada **reproduzisse** os hashes publicados, porque nenhuma planta entra nela. Cumpriu
se: os quatro bake-offs dão o **mesmo** `corpo_sha256` do pouso da 29 com `dropped_ticks=0`, e o gate imprime
`desenhador nao escreve o mundo edits=0->0 pending_meshes=0->0 triangles=219696->219696` e
`vegetacao nao escreve o mundo … canais=3`. A licença dos onze assets é conferida **por byte**:
`zip_sha256=fa7974a0d342bfe63c38664ba9f8ec1a4aab8ea25f099bdc56870e33588c4d9d` (10 537 521 B, **329** membros
`.glb`, **329** nomes únicos), `conferidas=11 iguais=11 com_import=11/11 no_zip=11/11
bytes_soma=74916/74916`, e a sexta corrida refaz a régua no caminho **rastreado**
(`iguais_ao_banco=11 tri_soma=766 kb_soma=66 carga_us=13 211 por_carga_us=1 201`) — a testemunha de que o
`--import` não retopologizou nem reescalou nada. O `License.txt` do pacote (611 B, `cb96b75e…`, **23** CR)
entra escrito na folha de proveniência, não silentado, e o achado que decidiu a forma da cor está no mesmo
rodapé: **`com_canal_de_cor=0` em onze de onze** — **#252**.

**Furos, com a correção de índice re-corrida por ref.** A folha de pauta abriu **#248–#258** e a de código
abriu **#263–#272**; este pouso acrescenta **#273** (o ponteiro errado do `connect`) e **#274** (o
instrumento que contava a si mesmo duas vezes). A ficha do nenufar nasceu **#261** depois de uma varredura
que achou **#259**/#260 tomados em `feat/relogio-clima-ceu-32` — e a **mesma** branch tomou **#261** e
**#262** depois dela (`47e293e`, 2026-12-02 23:58), sem que as duas mãos se vissem; re-varrido pelo verbo e
**por ref** (nada de `ls`), **139** refs, máximo **#272** em árvore comitada — **#273** e **#274** livres na
hora da ficha, e os `#502`/`#582`/`#583` que a varredura alta devolve são os hits de linha que o **#195**
já nomeia. O que a perna
**paga**: **#248** (a linha do desenhador foi reescrita: [`vegetation_fx.gd:99`](src/rendering/vegetation_fx.gd#L99)
publica os dois portes e a conta certa — 4 × 4 096 × 48 B = **786 432 B = 768 KiB**, não "786 KiB" — e o
número da perna é **medido**, `canal custom paga RAM … ram_kib=359 derivado=359 delta=0`),
**#249** (custo do plantio do boot, `us=133 125 / 26,79` e `us=133 659 / 26,90`), **#250**,
**#252**, **#253**, **#254**/**#257** (`--check-only` **não** vê método inexistente: API do Godot 3 passou
com exit 0 duas vezes, o `SCRIPT ERROR` abortou antes do `quit()` e **quatro** processos strandaram — é o
**#216** com mecanismo nomeado), **#255**, **#258**, **#263**, **#264** (erro de unidade: a fórmula da pauta
dividia o relógio do mundo pela cadência de amostragem, `tick // 96`, quando `clock.tick` **já é** passo de
20 Hz — o `10 568` devolvia **62**, abaixo do `CRESCER_PASSOS` mais baixo das dez espécies (**140**), ou
seja estágio 0 para sempre, exatamente o *"não evolui"* da queixa), **#265** (o `musso` é chave viva em
quatro lugares, inclusive o F3, não erro de digitação), **#266**, **#267** (`613` do instrumento do dossiê
e **281** do predicado que a cláusula usa não são a mesma pergunta) e **#268–#272**. Fica aberto com dono:
**#251**, **#256**, **#259–#262** (pertencem à 32) e **#247** valendo igual: o load
com reconstrução em fatias tem testemunha na sonda da 30b, não aqui. E o **#273**, que este pouso abre:
na árvore do pouso da 33, `main.gd:82` publica `(vegetation.gd:389)` como o lugar do `block_changed.connect`, e a
linha **389** é um `##` em branco — o `connect` estava em `dd33348:src/world/vegetation.gd:480`,
com o `setup()` em `dd33348:...:461`. É o **#221** com um ponteiro errado, mesmo rosto do
**#193**: linha in-range e não-branca, invisível para a varredura numérica da casa. Esta passada **não**
editou `src/` depois do pin, para não descolar o `src_tree` das árvores que mediram; o conserto é uma linha
de comentário com a re-medição anexa — **e ela veio com a perna 38**, que re-escreve o comentário para o
`connect` de verdade ([`vegetation.gd:591`](src/world/vegetation.gd#L591), `setup()` em
[:566](src/world/vegetation.gd#L566)) e re-corre o gate depois disso — **`48 checagens 0 falhas 41/41 testes
concluidos 39,130 s`**, exit **0** — com o carimbo `gate38_c39_green_pos` sob
`head=8448289…`, que é a **ponta anterior** a esta emenda: os md5 do carimbo (`runner_md5 a757d254…`,
`veg_md5 68f7e616…`, `main_md5 d15eecb0…`) não batem com blob de commit nenhum porque as três linhas de
comentário ainda estavam soltas na árvore de trabalho quando a corrida rodou. É o **#219** lido na outra
ponta do par: o `stamp_green.txt` irmão carimba `head=44607cee…` mas roda os bytes de `8448289`
(`runner_md5 03da5297…` = o blob do runner no tip), então o número **daquele** verde vale para a ponta e o
deste verde da emenda vale para o commit que esta passada escreve — e o par se fechou: os três md5 do
carimbo são, byte a byte, os blobs de `git show HEAD:` em **`41ab79a`**, o commit das cinco linhas de
comentário (o par conferido está publicado no registro da perna 38, na folha do pouso). E o **#274**, que a passada de régua abre e paga na mesma moeda: os
dois instrumentos de ponteiro incluíam a folha-alvo **duas vezes** no corpus — faltava a cláusula de
exclusão antes do `append` — e o censo impresso dizia **45** números e **123** ponteiros onde o disco tinha
**38** e **115**. O disco nunca saiu com **+8** porque o cache da folha-alvo tornava a segunda entrada
idempotente: quem garantia o disparo único era aquela linha, não o filtro. Os dois md5, a emenda da conta
(`49 = 43 + 2 + 4` → `42 = 38 + 4`, com o par da folha 16 dentro dos 38) e o rodapé re-corrido
`deslocados=42 intactos=72 fora/branco/sem+4=1` estão em §12b da folha de números desta perna. Nota de ponteiro: o `tests/vegetation_world_test.gd:90` que a folha da
30b publica é histórico daquela árvore — a constante andou para **`:229`** com os +1 938/−57 desta perna, e
as linhas do desenhador que a tabela de orçamentos citava (`:153`, `:284`, `:286`, `:157`,
`TETO_POR_ESPECIE`) foram re-derivadas contra `dd33348` na própria tabela.

**Fila e autorização.** A serializada continua **22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 31 → 28 → 13** —
qualidade sobre peça pousada não adiciona elo, como a 19, a 29 e a 30b. O preço aceito, com a direção
certa: **a 18, a 20, a 27 e a 31 re-romam o gate** nesta árvore, porque as quatro passam por
[`src/world/vegetation.gd`](src/world/vegetation.gd) (a porta `colher()` é a compradora da 31) ou por
`src/main.gd`, e a régua contra a qual o crescimento da 18 se mede continua sendo o `teto_dreno_ms` acima.
`push` **não** aconteceu e continua palavra do dono: `git ls-remote --heads origin main` devolve
**`9680fea7a8f4fcdb0637753372dd2131e22c6d26`** contra `git rev-parse refs/heads/main` =
**`dd3334829f8992e18174a815435b92fd013d18d1`** — o gap entre as duas pontas é exatamente este merge. Nenhum
gate de fase se fecha aqui (mandato 4). A folha de números — as seis corridas de mundo, as doze checagens com
os doze mutantes, os três dentes, a sonda em janela com o braço inválido e as duas baterias — está em
[`docs/evidence/vegetacao-modelada-33/readback.md`](docs/evidence/vegetacao-modelada-33/readback.md), e a
seção do pouso em [`docs/melhorias-status.md`](docs/melhorias-status.md).

**As três réguas, rodadas na árvore final dos documentos deste pouso.** O corpus sai da regra, não da
memória: `git ls-files '*.md'` menos `docs/evidence/` e a licença de terceiro dá **49** folhas, e
`git ls-files -o --exclude-standard '*.md'` dá **vazio** — o quadragésimo nono é
[`docs/vegetation-provenance.md`](docs/vegetation-provenance.md), que na pauta era folha suja contada à mão
e entrou rastreada no commit do asset. **Âncoras**: **49** arquivos · **5 939** ponteiros · **241** rótulos ·
**6 637** links e **61** casos objetivos, contra os **48 · 5 867 · 238 · 6 532 · 63** que o registro de
abertura publicou na árvore da pauta. A cadeia tem três pontas, cada uma com a corrida em arquivo
rastreado — `_v33_regua_ancoras_abertura.log` (63, copiada de `.tools/` porque testemunha que mora em
pasta gitignored não é testemunha, é o **#243**), `_v33_regua_ancoras_pre.log` (66),
`_v33_regua_ancoras_pos.log` e `_v33_regua_ancoras_fecho.log` (61 os dois): **63 → 66 → 61**, e nenhum
degrau é ruído. O
**+5** é obra desta própria folha — o status cresceu **365/−84**, duas inserções acima dos cento e
quinze ponteiros que as folhas apontam para ele, e dois desses ponteiros passaram a cair em linha `##` branca
(os das linhas 5349 e 5771, que citavam a linha de *outro worktree* e nunca puderam ser verdade desta
árvore) enquanto três da página 07 se deslocavam (as linhas 146, 178 e 206 daquela folha). O **−5** é o
conserto com instrumento — três folhas novas na pasta de evidência, `drift` que **lê**, `reanchor` que
**escreve** por identidade de conteúdo (trinta e oito números em doze folhas, **um** disparo contra a
base fixa, porque re-rodar depois de aplicado moveria tudo outra vez e falsificaria as folhas) e `confere`
que **prova pela alegação inversa**. Conferir o instrumento abriu o **#274**: os dois filtros de corpus não
excluíam a folha-alvo e a acrescentavam depois da lista, então as **8** autocitações do status entravam
duas vezes no censo impresso — **45** números onde o disco tinha **38**, **123** ponteiros onde havia
**115**. O disco nunca saiu com **+8** porque o `cache` da folha-alvo é o que fazia a segunda entrada
reescrever o mesmo texto: quem garantia o disparo único era aquela linha, não o filtro. Com o filtro
consertado, `drift` e `confere` fecham na mesma soma — **115** ocorrências cada um — e a testemunha do fecho
é a corrida com os bytes novos do instrumento, com os dois md5 em §12b do readback — e o par **−2** que
fecha 63 em 61 são os dois `LINK QUEBRADO` de
`../vegetation-provenance.md` que o commit do asset derrubou, com **zero** `FALTA` desse arquivo na régua
de cites de hoje. Dos **61** restantes, **57** caem em `src/world/voxel_world.gd` e **4** em
`src/entities/player.gd` — os arquivos sujos da outra frente, o **#223** com o mesmo número do pouso da
30b — e **nenhum** em `src/world/vegetation.gd`, `src/rendering/vegetation_fx.gd`, `src/main.gd` ou no
runner da flora, os quatro arquivos de código que esta perna escreve. **Cites**: **5 502** conferidas ·
**57** arquivos citados inexistentes, em **32** alvos, todos da classe "peça que a página declara comprar"
· **0** números fora do arquivo, contra os **5 439 / 59 / 0** da abertura. **Ids**, agregados porque a
ferramenta não imprime totais: **5 693** citados · **1 330** ausências em **46** das 49 folhas · **783**
tokens distintos, contra **5 559 / 1 335 / 45 / 793** da abertura. O **+1** de token e os **+2** de
ausência são a própria ficha do **#274**: a palavra `reanchor`, escrita em duas folhas para nomear o
instrumento, é lida pela régua como nome de peça — o **#195** com outro rosto, e ele fica porque a folha
que corrige precisa nomear o que corrigiu. Dois **+4** de citados entre as três corridas desta passada são
as linhas de documento escritas entre elas, e nenhuma peça nova de `src/` nasceu. Duas caras do **#28** saem pagas desta
passada, e as duas com a régua na mão. O ponteiro que **desceu** sem sair do arquivo: re-derivado, ele é
`+4` uniforme, e o `confere` fecha `deslocados=42 intactos=72 fora/branco/sem+4=1`. E o ponteiro que
**nasceu fora do arquivo-alvo**, que a varredura numérica não tem como ver: a página 16 amarrava o furo
#18 à linha 4613 do status quando o status daquela perna tinha **4 601** linhas (`99d1167` tem 4 280,
`edab9c8` e `9b2c65a` 4 601, `bb13752` 4 758) — in-range é condição necessária e não suficiente. Ele está
re-ancorado por conteúdo na linha **4943** do status de hoje, com a linha citada impressa dentro da frase
da própria página 16, para o leitor conferir sem abrir o arquivo. O **#202** também sai medido e não
alegado: as três réguas e os dois instrumentos de ponteiro foram re-corridos **depois** de escritas as duas
folhas deste registro, e a única grandeza que a escrita moveu foram os **links relativos** —
**6 635 → 6 637**, um por folha, os dois para a proveniência que o commit do asset publicou. Ponteiros,
rótulos e
casos ficaram em **5 939 / 241 / 61**, os **61** caso a caso idênticos aos da corrida anterior (diff das
duas listas devolve **vazio**), e o `drift` continua `branco=0 fora=0` com o `confere` em
**42/72/1** (`_v33_status_drift_fecho.log` e `_v33_status_confere_fecho.log`, este último com `--detalhe`,
linha a linha) — nenhuma das duas folhas novas cita linha do status na forma conferível. O instrumento de
leitura foi re-corrido depois de seladas as réguas e o `confere` devolveu o log **byte a byte igual**; o
`drift` igual em todas as linhas de veredito, com o cabeçalho contando as linhas do status vivo — **13 467**
nos três logs da pauta, **13 532** no selado, **13 538** na corrida seguinte — e os **6** entre os dois
últimos são a frase do selo escrita neste arquivo, abaixo da linha **12 363** que é a mais funda que um
ponteiro ocupa, por isso nenhum veredito se moveu. A corrida nova está na pasta como fecho2 do drift, e o
selo da pasta de
evidência corta-se **depois** desta
escrita — manifesto gerado **fora** da pasta com `ls -1A`, `sha256sum -c` rodado **de dentro**, e o par
`: OK` / não-`OK` publicado — porque um manifesto que sela a si mesmo é o **#202** com rosto de selo, e é
por isso que o nome do manifesto está **fora** da própria lista: **175** linhas, **175** vereditos de
conferência, **0** falhas, exit **0**, **0** CR no arquivo e **0** linha fora da forma de sessenta e quatro
hex mais o nome. Os **175** são a pasta inteira menos ele, e a pasta não tem subdiretório nenhum — os logs
das doze checagens com os três vereditos, os dois braços da sonda em janela, as duas baterias, o pin, as
seis corridas de mundo, os três instrumentos de ponteiro, as quatro réguas e os dois .gd de diagnóstico. E o
pino continua valendo nesta ponta: os quatro arquivos de código deste pouso não são tocados por nenhum dos
documentos (`git diff --name-only dd33348 HEAD -- src tests` devolve **vazio** no commit desta folha), então
o **39 / 0 / 32/32 / 32,705 s** do clone limpo de `dd33348` descreve a árvore de hoje **por identidade de
árvore**, não por re-corrida — nada aqui foi re-medido, e nada desta folha é `push`.

**Registro de 2026-12-03 (2), autorizada pelo dono na própria conversa — a flora que quebra, os drops com
quantia e as manchas por área. Nenhuma linha de `src/` ou `tests/` foi escrita por este registro.** O
pedido do dono chega em oito cláusulas, copiadas da fala dele porque cada uma vira checagem com número:
*"tem muita vitoria regia na agua, tem que ser menos"*; *"as platnas elas tem que ser quebradas tbm,
droppar algo"*; *"ta repetindo muito e vc ve a planta crescendo na frente e depois quando volta ela ta
pequena ou sumiu, nao faz muito sentido, tem que ser algo como com o tempo que passa pra nao dar na
cara"*; *"os matos nao ser por blocos mas por area, misturar sacou? nao quero deixar a entender que é por
quadrado, ele tem que ser uma parte realista e a outra que nem minecraft"*; *"trabalhar os drops de
blocos (no caso os materiais que quebro), pra ter a quantia que sai de material que nem no minecraft"*;
*"ta legal a flora mas tem que melhorar mais, ter colisao com certos tipos de planta, as mais altas,
enfim eu conseguir pegar o material dela"*; *"trabalhar da fauna as que cresce por causa de tal bloco,
os tipos por causa de tal bloco... preciso que pareça vivo"*. E os dois pedidos de irmãs, que viram
pernas paralelas e não escopo desta: *"coloca outro agente pra desenhar as brisas de ar e passar pelas
plantas e elas movimentarem, usar o physics pra trabalhar essas ideias de interacao no ambiente e blocos
de folha"* — dono o agente `brisa-35`, branch `feat/brisa-e-folha-visivel-35` — e *"pede pra um agente
trabalhar mais a agua... cor de agua, passe profundidade pela cor, dependendo do bloco fica mais
cristalina... mas a mesma agua mudar conforme o ambiente"* — dono o agente `agua-36`, branch
`feat/agua-que-reage-ao-ambiente-36`. Entra no "dentro" como
[`docs/planos/34-flora-quebra-drops-e-manchas.md`](docs/planos/34-flora-quebra-drops-e-manchas.md),
branch `feat/flora-quebra-e-manchas-34`, dono o agente `flora-34`, **em worktree separado**
(`.qoder/worktrees/flora-34`) aberto da `main` em `2cf1fbd` — a mesma ponta que a 33 pousou. Prova de
que a folha nasce antes do código: `git rev-list --count main..HEAD` devolve **0** e
`git status --porcelain -- src tests` devolve **vazio** nesta árvore.

**Três instrumentos rodaram antes de qualquer decisão, e nenhum número abaixo é de cabeça** — os dois
verdes e o repro de quatro corridas estão arquivados em `docs/evidence/flora-manchas-34/` com o próprio
`.gd` ao lado (a testemunha que mora em pasta gitignored não é testemunha, é o **#243**). O repro
(`_veg34_repro.gd`, r1–r4) devolve `nenufar=510/2321 (22%)` e `musso=924 (40%)` no censo do boot, e
`voltou_pequena=25 (13.4%)` com `por_estagio=[25,0,0]` e `atraso_medio_quadros=1038.5` sobre 186 mortes —
é o **#277**. O nenufar não tem régua por corpo de água: **41,4/38,4/41,9 %** de cobertura uniforme em
todo corpo raso, **188/384** solitários, histograma de corpo `[16,7,4,4,2,4]` — **#275**. A flora é rede,
não mancha: `NN_hist [0,1544,75,4,0,0]` — **95,1 %** dos vizinhos mais próximos a exatamente 2 células —,
solitárias `flor_amarela 78,9 % / taipa 78,1 % / flor_vermelha 68,8 %`, pares iguais **82,6 %** e
`janela_so_repetida=1096` — **#276**. O instrumento de manchas (`_veg34_manchas.gd`, 557 linhas) fecha
verde `A FIM manchas=OK`. Os drops não têm quantia nem material: `drop_of` responde **qual** id, nunca
**quantos**; `inv.add(drop, 1)` é literal no chamador (`player.gd:740` HEAD); `LEAVES` cai para `AIR`
sem largar nada; **nenhum** material de planta existe (`9..18` vazios, `COUNT=23`) — **#279**, medido
pelo `_veg34_drops.gd` que fecha verde `A CENSO tabela ids=23 coletaveis=21 com_drop=20 remaps=2` e
`A FIM drops=OK`. E o "sumiu sem garantia": **161** colunas vazias com **174** aptas, semeadura por
chance a **0,117** leituras/coluna/s (~8,5 s por leitura) — **#278**.

**As cinco decisões do §3, cada uma com o braço rejeitado nomeado:** o nenufar passa a ter régua **por
corpo de água** (banda ~20 % por corpo, com mínimo de células) e não por coluna; as manchas viram
**semente por área** com mistura de espécies no bairro (rejeitado manter por quadrado — é literalmente a
queixa); o rebrote guarda **memória de estágio** e volta em ≥ 1 (rejeitado estágio 0, o repro o mediu);
os drops ganham tabela `QUANTIA[id] = [min, max]` e **id de material vegetal ≥ 23** — os `9..18`
continuam reservados pelo doc 10 — com linha em `STEP_FAMILY` e em `MATERIAL_FAMILY` por exaustão do
[`tests/audio_test.gd:126-135`](tests/audio_test.gd#L126-L135) e tile **≥ 27** no atlas (#68, a ordem do
RNG dos pintores); e a colisão macia das espécies altas + a compra da `colher()` com
`COLHER_SRC_JOGADOR` — `COLHER_SRC_COUNT` sobe **2 → 3**, porque a dimensão de fauna (`COLHER_SRC_FAUNA`)
fica **reservada e sem chamador** (**#281**): a perna 34 abre a porta, a perna 31 é a compradora
declarada. O **#280** (planta não colide, `colher()` sem comprador em `src/`) é a face de abertura do
mesmo par. O **#282** (o tom salta **66,7 %** entre estágios numa única leitura) é dividido em duas
metades com dono: estado (progresso contínuo entre estágios, perna 34 §3.3) e desenho (a interpolação
visual, perna 35, que é a compradora do campo que a 34 publica). O **#283** (a régua "perto do jogador"
da repro não tem testemunha **com janela**) tem dono nesta perna e prova no pouso — sonda em janela, como
a 23 e a 33.

**O índice de furo é conferido por ref, não por `ls`** (a regra de 2026-11-26, o **#243** da numeração):
`#275–#284` com **zero** hits e zero verbos em **132** refs; os hits `#285–#295` pertencem a
`feat/brisa-e-folha-visivel-35` e `feat/agua-que-reage-ao-ambiente-36` — **nenhuma colisão**. As três
pernas lançadas pelo dono neste dia fazem o merge **nesta ordem — 34 → 35 → 36** — com re-rome de gate na
árvore resultante de cada pouso, porque as três escrevem `src/main.gd`. O write-set da 34 é lido em
arquivo, não em intenção: `src/world/vegetation.gd`, `src/world/block_defs.gd`, `src/entities/player.gd`,
`src/main.gd`, `src/ui/hud.gd` (só se o gate pedir) e `tests/vegetation_world_test.gd`. **Emenda de
write-set, registrada antes de qualquer linha de código (mandato 4):** o §3.4 da pauta ordena **tile do
atlas ≥ 27 ao fim da fila** — o pintor do id novo entra em `src/world/voxel_atlas.gd`, **depois** dos
quatro do rio, porque o #68 diz que os 64 tiles têm ordem de RNG e inserir no meio re-deriva os tiles de
todos os blocos depois — e exige **linha em `STEP_FAMILY` e em `MATERIAL_FAMILY` reusando família
existente** — o id novo entra em `src/audio/audio_director.gd` (:66 e :82), porque a checagem de exaustão
(`tests/audio_test.gd:126-135`) morde **todo bloco sólido sem classe de lavra e sem família de passo**.
Nenhum dos dois arquivos estava nem no write-set nem na lista de proibição da pauta — a lacuna é da
folha, corrigida aqui antes do código. **Não** encosta
em `src/rendering/vegetation_fx.gd` (35), `src/world/water_surface.gd` (36), `src/entities/wolf.gd`,
`src/ai/`, `native/`, `src/world/world_gen.gd` nem `src/world/voxel_world.gd` (sujo da outra frente, não
é desta perna). A fila serializada continua **22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 31 → 28 → 13** —
esta é perna de qualidade sobre peça pousada (como a 19, a 29, a 30b e a 33) e **não pega elo novo**.

**Consequência de versão, declarada agora (§6 da pauta):** [`Channel.COUNT`](src/world/aether_field.gd#L9)
continua **3**, [`FORMAT_VERSION`](src/persistence/tick_journal.gd#L4) continua **1**, `GEN_VERSION`
([`src/world/world_gen.gd:26`](src/world/world_gen.gd#L26)) intocado e a projeção do `TickJournal` não é
tocada — nenhuma planta nem drop entra na projeção. `BlockDefs.COUNT` sobe (**23 → 24+**): os hashes de
**mundo** não se movem por isso (nenhum bloco novo é gerado no mundo), a checagem de famílias de áudio
confere por exaustão e recebe as linhas novas, e os hashes do journal **continuam valendo**. Os pinos de
geometria (`REF_BODY_SHA`, triângulos) não se movem: planta não é bloco e a malha do mundo é intocada —
a expectativa declarada é que uma corrida com quebra e drops **reproduza** o `corpo_sha256=5d23b65e…` do
pouso da 29; se se mover, o defeito é desta perna. O gate da perna é o runner da casa da flora
([`tests/vegetation_world_test.gd`](tests/vegetation_world_test.gd)), censo **39 → 39+N**, cada checagem
nova com vermelho, verde e mutante — oito nomes já escritos no §7 da pauta (`nenufar tem corpo e nao
rede`, `mancha tem forma`, `mancha mistura`, `rebrote nao volta pequeno`, `quantia sai da tabela`,
`planta quebra e droppa`, `planta alta colide`, `drops nao movem a malha nem o mundo`), cada um com a
base medida que ataca. Nenhum gate de fase se fecha aqui (mandato 4) e `push` continua palavra do dono,
com prova em `git ls-remote --heads origin`.

**As três réguas, rodadas nesta árvore de worktree, com o corpus nomeado e corrigido nesta passada**
(`git ls-files '*.md'` menos `docs/evidence/` e a licença de terceiro, **mais** as folhas sujas que a
primeira corrida deixou de fora — a pauta desta perna não é rastreada, então `git ls-files` só não a
contava; o corpus fechado é o par `ls-files` + `ls-files -o --exclude-standard`, **50** folhas): âncoras
**50** arquivos · **5 965** ponteiros · **242** rótulos · **6 657** links e **10** casos objetivos,
**nenhum** nascido desta passada — os dez são os ponteiros `../.tools/…` preexistentes que resolvem na
árvore primária e quebram aqui porque o `.tools/` é gitignored e não acompanha o worktree (a casa já
mediu esta classe no pouso da 24: **79** casos no clone contra **74** na primária); cites **5 496**
conferidas · **176** ausências — **123** pares `.tools/` (presentes na primária, ausentes no worktree) e
**53** pares de **26** alvos todos da classe "peça que a página declara comprar ou aposentar"
(`src/entities/bear.gd`, `tests/llm_server_boot_probe.*`, `tests/load_pack_fase4_test.gd`, os caminhos
`[TARGET]` de `docs/design/*`, a página 32 que só existe na branch
`feat/relogio-clima-ceu-32`, e os dois gates das irmãs `tests/vegetation_wind_test.gd` e
`tests/water_look_test.gd`, escritos nas branches 35 e 36) — e **0** números fora do arquivo; ids
**5 735** citados · **1 338** ausências em **47** das **50** folhas · **812** tokens distintos, com os
nomes novos desta pauta (`COLHER_SRC_JOGADOR`, `fracao_mista`, `janela_so_repetida`) nessa lista porque
a folha os nomeia antes de existirem (`QUANTIA` não entra — não está em backticks na pauta). A cadeia de
corridas, cada degrau com log arquivado: cites **5 478**/**172** e ids **5 702**/**1 332** em **46** das
**49** folhas · **808** tokens na primeira (corpus sem a folha suja) → **5 496**/**174** e
**5 734**/**1 337** · **811** tokens no fecho (corpus corrigido, parágrafo ainda velho) → **5 496**/**176**
e **5 735**/**1 338** · **812** tokens nesta corrida final, **depois** do parágrafo reescrito — as duas
ausências de cites a mais são o próprio parágrafo nomeando os dois gates das irmãs, e é o **#202** medido:
número publicado é número medido na árvore que o escreve. Os logs do fecho estão em
`docs/evidence/flora-manchas-34/` — o **#243**: testemunha que mora em pasta
gitignored não é testemunha —, e o selo da pasta corta-se no pouso do código, não agora (o **#202**).
Nenhuma linha de `src/` ou `tests/` existe nesta árvore além de zero:
`git diff --name-only main...HEAD -- src tests` devolve **vazio** no commit desta folha.

**Registro de 2026-12-04 — o código da perna 31 pousa na `main` local, e a cadeia alimentar ganha carne,
cabeça e cicatriz.** Nada aqui é exceção de ordem nem gate de fase, e **não houve `push`**: a autorização do
pouso local é a palavra dele — *"pode colocar na main por favor"* — e o pedido que abriu a perna é o dele,
lido na folha: *"preciso de um mundo mais vivo, pássaros, patos, galinhas, isso tudo com o habitat deles"*,
com a IA *"trabalhada como é feito com os lobos, conforme o tipo de animal, pois eles podem ser mais
agressivos, mais fortes"*, *"todos os animais ... droppa um troféu da cabeça deles, que depois vou usar isso
pra avançarmos no mundo"*, e o recado de método: *"tem que ser cirúrgico com a fauna e flora"*. A perna é de
**pauta já escrita** (dossiê 20, degraus 1–2 da escada de espécie) sobre peça pousada, e por isso **nenhuma
posição de fila se move**. `git merge --no-ff feat/fauna-pasto-31` → **`1bd3246c5d310f00b1fd116101de0b64cc9aa20f`**
(`qui dez 3 21:51:59 2026 -0400`), pais **`2cf1fbd`** e **`ae9833f428952c36322d11f1d95c64922fd921bc`**,
**32 arquivos, +3 804/−124**: **22** em `src`/`tests` (**16 `.gd` + 6 `.uid`** — `src/entities` 6, `src/world`
5, `src/rendering` 2, `src/persistence` 1, `src/audio` 1, `src/main.gd` 1, `tests` 6), **6** em
`assets/animals/` e **4** de documento. As árvores do pouso são `git rev-parse 1bd3246:src` =
**`26f50a8ecb726058c9fdd595cc7cf566a32420a6`** e `:tests` = **`3fde70d7560627174558edac0467b45872ce35e0`**,
**iguais** às da ponta medida — `git diff --name-only ae9833f 1bd3246 -- src tests` devolve **vazio**. A
cadeia tem **sete** commits nomeados: `2bec80d` (os três `.glb` no ar, licença conferida por byte), `c815496`
(carne e cabeça no ledger: ids **23–26**, quatro tiles ao fim do atlas, família de passo sem asset novo),
`9365bbe` (a cadeia em código), `cc12544` (documentos), `0a54712` (re-rome da `main` **antes** de qualquer
número — a pauta 33 entra na árvore da fauna e **um** arquivo conflita), `82e56cc` (a mesa de comida vira
tabela do campo) e `ae9833f` (a cicatriz do pasto vira estado do mundo).

**Uma correção de número desta folha, e ela é da classe do #274.** A primeira versão do registro publicava
**23** arquivos de código porque somava `src` (16) + `tests` (6) + `assets` (6) menos um, de cabeça. O numstat
da `main` fecha **22 = 16 + 6** em `src`/`tests` e **6** separados em `assets/animals/`, e a tabela da seção
"O pouso da perna 31" de [`docs/melhorias-status.md`](docs/melhorias-status.md) traz o arquivo por arquivo com
o `+a/−b` lido de `git diff --numstat`, não interpolado.

**A co-escritura é fato, não previsão, e é ela que manda o número sair do clone.** [`src/entities/player.gd`](src/entities/player.gd)
está **dentro** do write-set da perna (**+38/−1**: `FOOD_COOLDOWN = 0,5`, `_food_cd`, a porta
`if BlockDefs.is_food(b): _try_consume_food(b); return` e o `if not BlockDefs.is_placeable(b): return` em
`_try_place()`) **e** está sujo da outra frente (+14/−7 por cima do HEAD), junto com
`src/rendering/water_fx.gd`, `src/world/voxel_world.gd` e `tests/water_world_test.gd`. A casa não tem
numstat limpo na primária nesta janela, então **o número pineado é o do clone limpo** (`porcelain_src_tests=0`,
árvores iguais às do HEAD), como em todos os pousos anteriores — e a frase que a pauta escrevia, "os quatro
arquivos sujos da outra frente não aparecem em nenhum numstat da perna", **é falsa** e saiu corrigida antes
do commit.

**O que a perna entrega, lido no que corre.** A carne tem ledger sem chave nova: `count_of()`
([src/items/inventory.gd:114](src/items/inventory.gd#L114)) é o registro e
[`main.gd:1002-1006`](src/main.gd#L1002-L1006) / [`:1008-1018`](src/main.gd#L1008-L1018) escrevem a cabeça e
o corte, com `var meat := 3 if animal.species == "deer" else (2 if animal.species == "wolf" else 1)` — os
dentes **104/110/116** do gate devolvem `[1,0,1,0]` / `[4,0,1,1]` / `[6,1,1,1]` e os **121/124/127** a curva
`0→2 / 2→6 / 6→9` de `block_defs.gd:205-211`. O capim come pasto, o lobo come a carcaça, o jogador come o
drop: a mesa de comida saiu do `Dictionary` solto e virou **tabela do campo** com seis folhas e quatro dentes
novos (checagens **52** com `{"tamanho":6,"distintas":6}`, **53**, **56** com
`{"especie":"flor_vermelha","coluna":(95,38),"antes":0.35,"depois":0.070125,"colher_fauna":1}`), o boot posta
**8 de 8** (`us=11640`) e recusa por motivo nomeado (`biome 22, player_distance 1, water 2, solid 4,
player_los 1`). A cicatriz virou **estado do mundo**: `state_dict()` devolve `{"version":1,"pasto":marcas}` e
o load devolve a mesa comida, com a recusa `Vegetacao: cicatriz invalida, campo preservado` — as testemunhas
**195/197/198/202/203/204/217/218/219** do runner pagam cada metade. O `wolf.gd` **+106/−70** é o único com
remoção relevante: os campos `identity`, `mind`, `alive`, `intent`, `body` sobem para `AnimalBase`, e é por
esse tipo comum que o lobo passa a ter presa e o herbívoro motivo para fugir.

**As duas mesas, em série, com amostrador ligado.** Ponta (`ae9833f`, `porcelain_src_tests=4` — os quatro da
outra frente, nenhum desta perna) e clone limpo do merge (`C:/tmp/aetherfall-pin-31m`, `--import` frio
**18,3 s exit 0**). O rodapé pineado é o do clone: fauna-world **198 / 0 / 18/18 etapas**, fauna-items
**88 / 0** — que **não existe na ponta**, porque o runner novo só chegou ao disco neste merge —, suíte
**290 / 2 / 65,4 s**, reações **330 / 10 / 46,348 s** com `FALHA censo de checagens | 330/367`, vegetação
**39 / 0 / 32/32 / 25,028 s**, água **36 / 0 / 29/29 / 36,753 s**, blocos **16 / 0 / 9/9 / 25,789 s**, RNG
**27 / 0 / 3,507 s**, journal **128 / 0 / 7/7 / 7,429 s**, áudio **84 / 0 / 7,918 s**. Na ponta: suíte
**290 / 1 / 65.2 s**, reações **367 / 0 / 62,830 s** com censo inteiro, fauna **198 / 0 / 18/18**, vegetação
**39 / 0 / 32/32 / 23,741 s**. A coluna de amostras do par `com_pid / cegas / totais` está impressa braço a
braço porque um `0/0/0` de 3,7 s é **ausência de amostra**, não janela limpa — **#308**.

**Nenhum vermelho é desta perna, e cada um tem a linha lida.** Os **onze** do clone são o **#38** de sempre
(`motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore`, a `.dll` de `native/` coberta pelo
`bin/` do `.gitignore`), com o censo `330/367` por consequência, e as oito linhas `FALHA` das reações estão
arquivadas em `pin_reacoes_runner.log:563-577`. O **décimo segundo** é a família **#20**
(`:640 FALHA nenhum estouro de subtree no budget | trips_solo=3 trips_matilha=1`). A ponta traz **um** que o
clone não tem, e ele é a testemunha mais cara da mesa:

```
ponta  :396 [FAIL] espalhamento_nao_estoura_o_passo | perdidos=0  pior passo=27.75 ms (regua 25)
pin    [PASS] espalhamento_nao_estoura_o_passo | perdidos=0  pior passo=16.55 ms
```

Duas árvores com o mesmo SHA de código, meia hora apartada, vereditos opostos na régua de 25 ms — e o
par de `tri_em_cena` (**0** × **69 324**) da vegetação, colhido no braço `r1` com o cache de importação
ausente e registrado em `ponta_vegetacao_r1_import_faltando.log`, mostra onde mora a diferença: **o STAMP não
tem chave de estado do cache**. É o **#314**, com dono na casa (instrumento), e é o **#60**/**#31** de sempre
com mecanismo nomeado: `worst_sim_ms` vale como grandeza contra o teto, não como comparação entre janelas.

**A clausula do dono — "so visual", e o recorte antes do codigo.** O diff fecha as duas pontas do que a
autorização **não** cobre: `git diff --name-only 2cf1fbd 1bd3246 -- src/ai native tests/live_oracle_probe.tscn`
devolve **vazio** e nenhum dos três runners de oráculo foi tocado. A perna **não** cria ave, urso nem espécie
nova — isso é pauta **20** e **28** —, **não** inventa chave em `stats` (o ledger é `count_of()`), e o §1 do
readback nomeia as três decisões com a ficha de quem as paga. [`Channel.COUNT`](src/world/aether_field.gd#L9)
continua **3**, [`FORMAT_VERSION`](src/persistence/tick_journal.gd#L4) **1**, [`GEN_VERSION`](src/world/world_gen.gd#L26)
**7** intocados. O journal mudou de **roster**, não de projeção: [`tick_journal.gd:22`](src/persistence/tick_journal.gd#L22)
passou de `Array[Wolf]` para `Array[AnimalBase]`, alimentado por `animals_roster()`
([`main.gd:969`](src/main.gd#L969), usada em [`:449`](src/main.gd#L449) e [`:1665`](src/main.gd#L1665)), com a
ordem ainda por `identity` e o mesmo contador `_next_identity`. Consequência honesta: **uma corrida com a fauna
pousada não reproduz os hashes publicados** — a projeção tem a mesma forma, o mundo tem outras criaturas
dentro dela — e este arquivo passa a dizer **"animais vivos ordenados por `identity`"** no lugar de "lobos
vivos" no mandato 3 e no parágrafo de cópia de estado. Os quatro bake-offs fecham com
`corpo_sha256=5d23b65ebea293e376d53e0f7b9710173568f36981e541a928aa8640cbe67034` **idêntico nos quatro** (o
corpo do pouso da 29, intacto) e compostas **8 243,90 / 8 314,86 / 8 811,89 / 8 724,92** contra o teto
**11 313,03**: a dispersão das quatro (**567,99 ms**) é **menor** que a folga do critério (**2 501,14 ms**),
primeira vez nesta casa em que o **#60**/**#62** não inverte o veredito entre as mesas.

**A licença é conferida por byte, não por adjetivo (mandato 8)** — `conferidas=3 igual_disco=3 igual_git=3
bytes_batem=3 FALTA=0`: `wolf.glb` CC0 `16ac96339d06…` (986 712 B), `deer.glb` CC0 `3c2df7c13a3d…`
(1 044 172 B) e **`rabbit.glb` CC BY 3.0** `f3f1efc3038c…` (31 180 B). O coelho **não é CC0**, é o único asset
desta perna com obrigação de atribuição, e como **não existe `export_presets.cfg`** em lugar nenhum do repo
(`git ls-files | grep -c export_presets` = **0**) não há campo de export para pô-la — a atribuição mora no
arquivo de licença rastreado ([`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md)) e na folha de proveniência.
Nenhum asset do Veloren entra: o veto de 2026-11-18 continua e esta perna não pede `.ogg` nem `.ron`.

**Onze furos abre esta folha, com dono.** **#305** — a linha 1 de todo log da casa tem BOM, então
`grep "^WARNING"` conta **15** onde há **16** (10 fauna + 6 vegetação, `SCRIPT ERROR` **0** no stderr de
5 973 B / 103 linhas / 103 CR) e `^STAMP` não vê o `head=`; **#306** — `.tools/w_pouso33.ps1:24-26` monta a
linha do wrapper **sem** `-Err`, embora o parâmetro exista, então as 24 corridas das duas baterias nunca
arquivam o stderr do engine; **#307** — os rodapés da fauna não imprimem segundos, que é a última linha
contrato desta casa; **#308** — `amostras_cegas=0` num braço de 3,7 s se lê "janela limpa"; **#309** — grepar
`.godot/imported/` por pasta não prova importação, tem de ser por basename; **#310** — **clone limpo não isola
`user://`**; **#311** — `SaveManager.write_slot` não mantém `.bak`; **#312** — o comentário de
`block_physics_test.gd:906` soa a inocuidade e nomeia a escrita no slot do produto; **#313** — o braço
`--import` carrega `runner=tests\smoke_test.gd` no STAMP sem runner nenhum; **#314** — o STAMP sem estado de
cache; **#315** — a espécie é lista de nome em três lugares e só um falha fechada (`_kind_ok()`, `MODELS` sem
`has()`, os dois `if kind != "rabbit"`), com a rig sem `FrontUpperLeg.L` devolvendo `_leg_bone = -1` e
**nenhum** chamador de `limb_pose()` em `src/`; **#316** — um par stdout/stderr da mesma corrida não é
antes/depois (`fauna_assets_02.log` é subconjunto de `_01`: 59 − 11 = 48 = 12 × 4 blocões de `ERROR:`, mtimes
a **7,7 ms**). Dono de **#307**, **#310**–**#312** e **#315**: esta perna abre e a 20 paga a última; dono de
**#305**, **#306**, **#308**, **#309**, **#313**, **#314**, **#316**: a casa, com instrumento.

**Um dano fora do git, declarado antes de pedido.** O **#310** não é hipótese: o braço do pin rodou com o
`override.cfg` do dono no disco e **o save real do slot `alpha` foi substituído** — o arquivo de hoje tem
**16 380 B**, mtime `2026-12-03T21:59:08.844585` e as chaves `schema=1, gen_version=7, seed=20261116, tick=28,
wolves=5`. A recuperação é **palavra e comando dele**, e **Windows não foi vasculhado** (Volumes de Sombra /
Histórico de Arquivos) porque a regra da casa manda não caçar nos discos dele. Fica escrito como débito, não
como feito: `user://` precisa de isolamento no instrumento antes do próximo pin que rodar load.

**Fila e autorização.** A serializada passa a **22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 28 → 13** — a 31 saiu
da frente, e **a 33 já pousou antes dela** (`dd33348`). O preço aceito, com a direção certa: **a 18, a 20, a
27 e a 33 re-romam o gate** nesta árvore, porque todas passam por [`src/world/vegetation.gd`](src/world/vegetation.gd),
[`src/world/fauna.gd`](src/world/fauna.gd) ou `src/main.gd`, e a régua contra a qual o crescimento da 18 se
mede continua sendo o `teto_dreno_ms` da tabela de orçamentos. Os **nove** runners com contrato de censo estão
nomeados em "Comandos de medição" acima, e o `fauna_items_test.gd` é um deles. `push` **não** aconteceu e
continua palavra do dono: `git ls-remote --heads origin main` devolve
**`9680fea7a8f4fcdb0637753372dd2131e22c6d26`** contra `git rev-parse refs/heads/main` =
**`1bd3246c5d310f00b1fd116101de0b64cc9aa20f`** — o gap entre as duas pontas é exatamente este merge. Nenhum
gate de fase se fecha aqui (mandato 4). A folha de números — as duas mesas, os doze dentes da mesa de comida,
a cicatriz pelo load, as três licenças por byte e os onze furos — está em
[`docs/evidence/fauna-pasto-load-31/readback.md`](docs/evidence/fauna-pasto-load-31/readback.md), e a seção do
pouso em [`docs/melhorias-status.md`](docs/melhorias-status.md).

**As três réguas, rodadas na árvore que já contém as duas folhas deste registro.** O corpus sai da regra:
`git ls-files '*.md'` menos `docs/evidence/` e a licença de terceiro dá **49** folhas e
`git ls-files -o --exclude-standard '*.md'` dá **1** — o `readback.md` da pasta de evidência, que a regra
exclui, portanto nada entra contado à mão. Nenhuma engine foi corrida nesta passada: os **32** arquivos do
merge (**22** de `src`/`tests` = **16** `.gd` + **6** `.uid`, **6** `assets/animals/`, **4** de documento —
`README.md`, `THIRD_PARTY_LICENSES.md`, o status e a página 31; `AGENTS.md` chega com este commit) são o que
se mede, e o que se mede neles é prosa. **Âncoras: 49 arquivos · 5 961 ponteiros · 243 rótulos · 6 671 links
· 286 casos objetivos, exit 1**, com as classes somando o censo — **136** `BRANCO` + **150** `ROTULO FORA DO
CORPO`, **0** `FORA DO ARQUIVO`, **0** `LINK QUEBRADO`, **0** arquivo inexistente. A régua foi corrida quatro
vezes nesta mesma passada e cada ponta tem log: **00:30**, antes das duas folhas — **49 / 5 939 / 241 /
6 649 / 286**; **01:13**, com as duas folhas — **5 961 / 243 / 6 670 / 286**; **01:24**, com o parágrafo das
réguas — os números da linha acima; **01:37**, com o parágrafo do link ruim e da restauração — os mesmos
números, e o log de âncoras saiu igual byte a byte ao de 01:24. A conferência que fecha o **#202** é a
corrida depois desta Emenda: devolve os números da linha acima com o diff vazio contra o log de 01:37, e a
folha dela está na pasta de evidência ao lado das outras quatro. De uma ponta à outra: **+22** ponteiros,
**+2** rótulos, **+22** links e **zero** caso novo, o **#202** medido. Os **286** têm aritmética: o pouso da 33 publicou **61** (**57** `voxel_world.gd` + **4**
`player.gd`), **220** dos **225** novos caem sobre os arquivos que a perna 31 escreve — `src/entities/wolf.gd`
**105**, `src/main.gd` **94**, `src/world/vegetation.gd` **8**, `src/world/voxel_atlas.gd` **4**,
`tests/smoke_test.gd` **3**, `src/world/block_defs.gd` **2**, `src/audio/audio_director.gd` **2**, o próprio
status **2** (os dez alvos, com `voxel_world` **57** e `player` **9**, somam **286**) — e os **5** restantes
são `player.gd` passando de **4** para **9**, da outra frente. `voxel_world.gd` está em **57** nos dois lados.
**O caso que esta folha escreveu e desescreveu.** Entre as duas últimas corridas o censo deu **287**: o
parágrafo que publica as réguas linkou a própria folha sem o `../`, e a régua devolveu um `LINK QUEBRADO`
sobre a linha que nomeia o `_01`. O log desse veredito está na pasta de evidência com o caso impresso, porque
sem ele o **286** do fecho seria uma alegação sem par — é o **#97** e o **#243** aplicados à régua de
documento, e não ao gate de código. Desfeita a linha, a corrida seguinte fechou **286** outra vez e o log
saiu byte a byte igual ao arquivado.
**Cites: 5 522 conferidas · 57 arquivos citados inexistentes · 0 números fora** contra **5 502 / 57 / 0** às
00:30 e **5 521** às 01:14, com a lista de `FALTA` **idêntica** nos quatro logs. A conferência mudou de método
no caminho: a primeira foi feita com o padrão ancorado no começo da linha, que casa **0** das **57** — todas
indentadas — e devolveu um `diff` vazio entre dois vazios. É o **#195** com rosto de régua, e a forma que
decide é extrair as linhas pelo texto da sentinela, ordenar os dois conjuntos e difar. Os **57** continuam
todos da classe "peça que a página declara comprar" (`src/entities/bear.gd` da 28, `docs/planos/32-…` de outra
branch, `tests/llm_server_boot_probe.tscn` aposentada no Passo 4 da 22). **Ids, agregados porque a ferramenta
não imprime totais: 49 folhas · 46 com ausência · 5 753 citados · 1 335 ausências · 784 tokens distintos**
contra **5 699 / 1 316 / 775** de 00:34: **nove** tokens novos entre a primeira e a segunda corrida, cada um
com origem lida — quatro campos/sentinela de log que a folha cita entre crases (`ASSETS_COMPLETE`, `CLIPS`,
`limb_delta`, `material_storage`), três SHA de commit e um de asset, e `_01`, que é a **#195** com rosto desta
escrita: a abreviação de `fauna_assets_01.log` linha acima é lida como nome de peça — e **zero** novos e
**zero** sumidos entre a segunda, a terceira e a quarta corrida, conferido diff por diff dos três conjuntos:
nem o parágrafo que publica os números nem o que acrescenta a quarta ponta nomeiam peça de código.
Fica como débito com dono, e não
feito: a re-derivação dos **220** ponteiros envelhecidos pelo código da fauna **não** é desta passada — o
`drift`/`reanchor`/`confere` da 33 corre contra `1bd3246` na próxima, com o par de logs e o censo de
deslocados. A folha de números com as quatro corridas — as três primeiras, a `p31_regua_ancoras_fecho2.log`
da quarta, a `p31_regua_ancoras_pos_restauracao.log` do par de restauração e o log do link ruim —, com as
folhas da conferência ao lado, está no fecho da seção do pouso no status.
**O selo.** O manifesto nasce **fora** da pasta, com a lista feita por `ls -1A` e o arquivo do selo excluído
dela própria, e é conferido **de dentro** — um manifesto que sela a si mesmo é o **#202** com rosto de selo, e
a casa já pagou essa conta na 30b e na 33. O corte deste fecho tem **90** linhas e devolve **90** vereditos de
conferência, **0** de falha, exit **0**, **0** CR e **0** linha fora da forma, contra as **86** entradas do
corte que selou os quatro logs da conferência: as quatro novas são as folhas da re-corrida que este parágrafo
exige, e é ela que fecha o **#202** nesta folha — as três réguas correm depois da emenda escrita e devolvem os
números das linhas de cima com o diff vazio.

**Registro de 2026-12-04 (2) — o código da perna 38 pousa na `main` local, e o corpo macio deixa de frear
quem anda na água.** Nada aqui é exceção de ordem nem gate de fase, e o `push` **é** palavra dele nesta
passada — *"deposi que arrrumar deltahes minimos, sobe pro git e push e merge pra main"* — com prova em
`git ls-remote --heads origin`. O pedido que abriu a perna é a cláusula dele, lida na folha: *"planta
aquatica, nem deixe com colisao, isso serve mais pra terrestre"*, e a palavra está hoje escrita **dentro**
do comentário de [`src/world/vegetation.gd:547-558`](src/world/vegetation.gd#L547-L558), não só na conversa
— é o **#243** com rosto de conversa, pago por esta perna. A perna é de **defeito sobre peça já pousada**,
como a 19, a 29, a 30b e a 33: **nenhuma posição de fila se move**.

`git merge --no-ff fix/flora-aquatica-sem-colisao-38` → **`ba7b8f6cd5574ef109b1b4f69087ce0d7972430f`**
(`Fri Dec 4 10:17:39 2026 -0400`), pais **`3f76745adad0…`** e **`a366306e54fd…`**, com `git diff --numstat
3f76745 ba7b8f6` = **19 arquivos, +936/−106**, dos quais **3** de código:
[`src/world/vegetation.gd`](src/world/vegetation.gd) **+15/−10**,
[`tests/vegetation_world_test.gd`](tests/vegetation_world_test.gd) **+188/−20** e
[`src/main.gd`](src/main.gd) **+1/−1** — o resto é `docs/planos/34-…` (a pauta emendada com a cláusula
dele), a folha de evidência e os documentos do pouso. As árvores do pin são `git rev-parse ba7b8f6:src` =
**`379aa51e6ae49d0141f4aaf4ff5e51ee440b8457`** e `:tests` = **`af03ef12004d2c767b446f03ab2bbdb81d62a7d2`**,
**iguais** às da ponta medida (`git diff --name-only a366306 ba7b8f6 -- src tests` devolve **vazio**). Um
comparador falso mora neste parágrafo e está nomeado: **`2a2dcd0` não é pai deste merge** — é o avô, o
pouso da 34 — e o numstat contra ele dá **+1 021/−138**, que é o **#28** na face do número e não do
ponteiro. A cadeia tem **sete** commits: `44607ce` (08:33, o gate nascendo vermelho) → `6ccc2bf` (08:39, o
código) → `c5e1c40` (08:43, as testemunhas) → `8448289` (08:48, a pauta 34 emendada) → `41ab79a` (10:14, os
comentários re-derivados) → `07a2896` (10:15, o verde rodado **depois** dos comentários) → `a366306` (10:17,
as folhas).

**O defeito era uma linha de tabela, e a conta dele é de consultas por passo.** No blob da base a cota
física do junco estava escrita: `3f76745:src/world/vegetation.gd:553` traz
`const ALTURA_FISICA: Array[float] = [0.0, 0.0, 0.0, 1.10, 0.0, 0.0, 0.0, 0.0, 2.00, 0.0, 0.0]` — índice
**3** é `junco` e **8** é `taipa`, na lista de [`vegetation.gd:45-46`](src/world/vegetation.gd#L45-L46).
No blob do pouso a mesma constante está na linha **558** com o índice 3 zerado. A porta é o
`if alt <= 0.0:` em [`vegetation.gd:1770`](src/world/vegetation.gd#L1770): altura zero é corpo nenhum, e a
consulta de ocupação deixa de perguntar daquela coluna. Não é limpeza de código é a palavra dele: o corpo
macio serve ao terrestre, e o ripário que nasce na lâmina não tem o que frear.

**O censo foi 47 → 48 com a checagem nova mordendo a água e não a taipa**
([`tests/vegetation_world_test.gd:292`](tests/vegetation_world_test.gd#L292) na base →
[:305](tests/vegetation_world_test.gd#L305) no pouso), dente `planta da agua nao freia`. Vermelho na base,
do `gate38_c39_red.log`:

```
FALHA planta da agua nao freia | riparias=390 freios=208 sp_riparia=3 alt_riparia=1.10
      travou_agua=true chegou_agua=true controle=true freio_taipa=true min_bloq=0.80
```

**208** consultas de corpo macio abertas por **390** ripárias, com o jogador travando na água do lado.
Verde nas duas mesas: `freios=0` com `freio_taipa=true` e `min_bloq=0.80` **intactos** — a consulta continua
mordendo a taipa, que é a outra metade da cláusula — e o dente vizinho `planta alta colide` fecha
`achou=true altura=1.50 bloq=true livre=true us_consulta=1,093` na mergida contra `1,096` no clone.

**Sete corridas, cada uma com o rodapé dentro do próprio log** (§2 da folha): `40,642 → 39,235 → 39,340 →
39,460 → 39,130 → 38,926 → 39,585 s`, `OK censo de checagens 48/48` impresso nos **sete** arquivos
inclusive nos dois vermelhos — o que morde aqui não é o censo, são as duas checagens nomeadas — e
`SCRIPT ERROR` **0** / `SHADER ERROR` **0** nas duas mesas. Os dois mutantes existem porque estreitar a
cota para a taipa poderia ter deixado a checagem verde por cegueira: **M-A** (`ocupa_a_caixa` devolvendo
sempre falso, `veg_md5_mutante=1e0403dab5e2d30b1efc3384809a535e`) derruba **os dois** dentes, com
`controle=false freio_taipa=false min_bloq=inf`; **M-B** (`ALTURA_FISICA` zerada em tudo, taipa incluída,
`9505bcd0a162dda6265586042fac9012`) derruba `planta alta colide` com `tabela=false achou=false altura=0.00
colhida=-1 livre=false` — prova de que a 38 **não virou no-op**. Cada mutante fecha com a terceira falha
sendo o rodapé `FALHA todos os testes devolveram true 39/41`, não um dente novo. A restauração dos dois foi
conferida por md5: o arquivo voltou a `3dbaab8f01197d0e9594380fae7495ec` e
`git status --porcelain -- src/world/vegetation.gd` devolveu vazio.

**As duas mesas, e o número pineado é o do clone.** Árvore mergida (`stamp_pouso.txt`,
`porcelain_src_tests=`**4** — os quatro arquivos da frente da água, **nenhum** desta perna — `imported=242`,
dll `8a45ca3a…`, `15` amostras com `pid` / `0` cegas, exit **0**, `40,5 s`) e **clone limpo do merge**
(`C:/tmp/aetherfall-pin-38m`, `stamp_pin_clone.txt`, `porcelain_src_tests=`**0**, `imported=190`,
`dll=ausente` pelo **#38**, `0` amostras com `pid` / **18** cegas, exit **0**, `40,9 s`), com as **mesmas**
duas árvores e os **mesmos** três md5 dos dois lados. O rodapé pineado:

```
48 checagens 0 falhas 41/41 testes concluidos 39,585 s
```

A cadeia de janelas na mesma revisão (`40,642 → 39,235 → 39,130 → 38,926 → 39,585 s`) **não é comparação**:
só o veredito se compara, e ele é **48/0** nas três pontas — regra de 2026-11-25 (2).

**Seis ponteiros re-derivados, e o #221/#273 sai cerrado por nome, não por número.** A perna deixou atrás
**seis** linhas de comentário citando `arquivo:linha` de arquivo que ela própria empurrou, todas lidas
contra `git show ba7b8f6:<arquivo>` e **nunca** contra o disco:
[`main.gd:82`](src/main.gd#L82) dizia `(vegetation.gd:516)` e passou a nomear as **duas** peças — o
`connect` em [`vegetation.gd:591`](src/world/vegetation.gd#L591) e o `setup` em
[:566](src/world/vegetation.gd#L566); [`vegetation.gd:16`](src/world/vegetation.gd#L16)
`water_sim.gd:223`→[:193](src/world/water_sim.gd#L193);
[:446](src/world/vegetation.gd#L446) `voxel_world.gd:1389-1392`→
[:1400-1402](src/world/voxel_world.gd#L1400-L1402);
[:554](src/world/vegetation.gd#L554) `vegetation_fx.gd:108`→
[:121](src/rendering/vegetation_fx.gd#L121);
[:597](src/world/vegetation.gd#L597) `water_sim.gd:243`→[:240](src/world/water_sim.gd#L240);
[`tests/vegetation_world_test.gd:1775`](tests/vegetation_world_test.gd#L1775)
`vegetation.gd:951-955`→[:1476-1480](src/world/vegetation.gd#L1476-L1480). O assunto do `41ab79a` e o deste
merge dizem "cinco" porque contam as linhas que **aquele** commit mexe; a sexta já tinha saído consertada
no `6ccc2bf`. É o **#221** com o mecanismo resolvido: um número só morre no commit seguinte, um par com
nome de função pode ser relido.

**Uma folha que quase quebrou um ponteiro certo — o #223 com mecanismo.** Entre as duas mesas esta passada
leu `src/world/voxel_world.gd` **no disco** e concluiu que `:1400-1402` estava errado; a correção escrita em
`src/world/vegetation.gd` foi **revertida** com `git checkout --`. Os números: o blob do merge tem
**1 764** linhas e `func water_surface_y` na **1399**; o arquivo de trabalho tem **1 798** e a função na
**1433** — **+34** da outra frente, que é suja. Regra que sai daqui e vale para a casa: **nenhum ponteiro
se re-deriva de arquivo sujo**.

**Dois furos novos, com dono.** **#317** — o amostrador de carga fica **cego no clone limpo**, e não é
"o clone não teve carga": os dois STAMPs da mesma revisão trazem `15` amostras com `pid` contra
`0 com_pid / 18 cegas`. O mecanismo está lido em arquivo: os drivers da perna passam `-pids 54028,54312,…`
a [`tools/carga_por_janela.ps1`](tools/carga_por_janela.ps1), cuja assinatura é
`param([int]$n = 120, [int]$step = 1, [string]$proj = "")` — **`-pids` não existe**, PowerShell descarta o
excesso em silêncio, e o que a janela mede é o filtro por `ExecutablePath` dentro do projeto, que no clone
fora da raiz não acha nada. É o **#56** renascendo no clone, e a consequência é publicada com ele:
**nenhum `worst_sim_ms` de pin tem testemunha de janela**. Dono: a casa, com instrumento; nada desta perna
edita `tools/`. **#318** — uma sentinela de log citada **entre colchetes** num documento não é conferível,
e esta folha quase publicou duas assim. O grep literal do `--import` do pin devolve **0** e **0**, e o
passo aconteceu: a linha **462** do log cru é `^[[92m[ DONE ]^[[39m ^[[1mreimport^[[22m` — sequências ANSI
**entre** o `]` e o nome. A forma conferível é `grep -ac "DONE .\{0,20\}reimport"` = **3** e
`grep -ac "DONE .\{0,20\}loading_editor_layout"` = **1**. A escala foi medida, e o caso não é desta folha:
o literal entre colchetes aparece em **25** lugares de **13** das **70** folhas de markdown rastreadas
(**28** em **14** das **71** conferidas com esta, que tem **3**), e sobre **2 204** logs arquivados em
`docs/evidence/` **50** imprimem o passo `reimport` na forma tolerante e **nenhum** confere com o literal;
**65** imprimem `loading_editor_layout` e só **2** casam com ele — os dois em prosa citando a sentinela, não
saída do engine, ou seja **63 de 65** falham ao padrão. Dono: a casa. Sai daí uma nota de ferramenta que a
própria conferência ensinou: **`grep -alc` não serve** — `-l` e `-c` conflitam e o comando devolve **0**
arquivos onde **50** casam; o **#195** morde a régua antes de morder o documento.

**Fica escrito como nota honesta, não suavizado.** (1) `branch=HEAD` no STAMP do clone — o checkout é por
SHA, por construção; o que se confere é o `head=ba7b8f6…`. (2) `imported_arquivos` **190** no clone contra
**242** na primária é o **#314**: o STAMP não tem chave de estado do cache de importação. (3) O `--import`
frio do clone saiu com exit **`-1073741819`** (0xC0000005), `decorrido_s=23.2`, **0** `SCRIPT ERROR` e um
stderr de **607** bytes / **9** linhas com os dois pares `GDExtension dynamic library not found` e as
sentinelas de passo **impressas** — é a firma do **#38**, e por isso **não se publica "import ok"** daqui:
publica-se o par (exit, sentinelas) e o gate rodado depois dele, que fechou exit **0**.

**A cláusula do dono e as versões, conferidas contra o diff.** `git diff --name-only 3f76745 ba7b8f6 --
src/ai src/items native src/entities src/rendering src/world/water_sim.gd src/world/voxel_world.gd
src/world/block_defs.gd src/world/world_gen.gd src/persistence` devolve **vazio**: a perna escreve dois
arquivos de `src/` e um de `tests/`, nada mais. [`BlockDefs.COUNT`](src/world/block_defs.gd#L42) continua
**28**, [`Channel.COUNT`](src/world/aether_field.gd#L9) **3**,
[`FORMAT_VERSION`](src/persistence/tick_journal.gd#L4) **1**, [`GEN_VERSION`](src/world/world_gen.gd#L26)
**7** e a projeção do `TickJournal` intocada. O gate imprime `edits=0->0 pending_meshes=0->0
triangles=219696->219696` nas duas mesas, então **uma corrida com a flora desta revisão reproduz os hashes
publicados** — e se o hash se mover, o defeito é desta perna.

**Fila e autorização.** A serializada continua **22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 28 → 13** — defeito
sobre peça pousada não pega elo, como a 19, a 29, a 30b e a 33. O preço, com a direção certa: **a 18, a 20
e a 27 re-romam o gate** nesta árvore, porque as três passam por [`src/world/vegetation.gd`](src/world/vegetation.gd)
ou por [`src/main.gd`](src/main.gd). Ficam como débito, não como feito: os **#317** e **#318** acima, com
dono na casa; a re-derivação dos ponteiros que as páginas 33 e 34 ainda herdam de `9680fea`, que corre com
o `drift`/`reanchor`/`confere` contra esta ponta; as duas pastas de evidência de outra mão, que esta perna
**não** tocou ([`docs/evidence/boot-travada-diagnostico/`](docs/evidence/boot-travada-diagnostico/) e
[`docs/evidence/musso-no-terra-37/`](docs/evidence/musso-no-terra-37/)) — a primeira pousou depois, comitada
pela própria mão que a escreveu (**50f0fae**, trinta arquivos e o selo de **29** entradas), a segunda segue
não rastreada na mesa; e os quatro arquivos sujos da frente da água, que é o **#223** permanente desta
janela. A
folha de números — as duas mesas, os sete commits, as sete corridas, os seis ponteiros, os dois mutantes e
as duas fichas — está em
[`docs/evidence/flora-aquatica-sem-colisao-38/readback.md`](docs/evidence/flora-aquatica-sem-colisao-38/readback.md).
A publicação, autorizada por ele, se confere com `git ls-remote --heads origin main`: ela já tem **três**
empurrões nesta perna, e não dois como esta folha escrevia. O primeiro levou a ponta remota de
**9680fea7a8f4fcdb0637753372dd2131e22c6d26** ao commit dos documentos desta perna
(**762c1545dda7424c54232c983d129951bb7ce43b**); o segundo levou-a ao commit do fecho do vão
(**2245e9c82f152459cabd880cea03f4ea04265e8f**), que é a ponta remota e a local enquanto esta linha é
escrita; o terceiro — o do commit que carrega esta folha — é o que fecha o vão desta vez, com a leitura
devolvendo a mesma ponta de `git rev-parse refs/heads/main` e **gap zero**. Os vãos saem
medidos, um por ponta, e não interpolados do anterior: **57** commits (**13** na lista `--first-parent`)
contra o commit dos documentos e **58** (**14**) contra o do fecho — a folha que fecha a sequência é a
décima quinta. Os **26** arquivos de `src`/`tests` deste pouso não se movem em nenhuma das pontas
(o diff nomeando arquivos entre elas devolve **vazio**), porque os três commits só escrevem documento. O
SHA do commit que carrega esta frase fica fora dela de propósito: um total que inclui o commit que o
escreve não converge, que é o **#202**. É o **#274** com rosto de publicação: número de vão que não nomeia
a ponta em que foi medido envelhece no commit seguinte. Nenhum gate de fase se fecha aqui (mandato 4).

**As três réguas, rodadas na árvore que já contém as duas folhas deste registro.** O corpus sai da regra,
não da memória: `git ls-files '*.md'` menos `docs/evidence/` e a licença de terceiro dá **50** folhas e
`git ls-files -o --exclude-standard '*.md'` dá **vazio** — a folha de readback da pasta nova entrou
rastreada no commit dos documentos desta perna (**762c154**) e deixou de ser suja: o censo de **50** é hoje
o de rastreados, e nada é contado à mão. A lista de sujas tem três faces medidas, não interpoladas — **2**
na janela em que a folha da outra mão ainda estava solta, **1** depois do pouso dela (**50f0fae**),
**vazio** nesta árvore. **Âncoras**: **50** arquivos · **6 067** ponteiros · **253** rótulos · **6 775** links
e **268** casos objetivos com **0** `LINK QUEBRADO`. A cadeia tem dez corridas com log arquivado — **271** na
base `--ref ba7b8f6` (com **3** `LINK QUEBRADO`), **269** no primeiro fecho, **268** nos oito fechos
seguintes, os oito com o md5 do log byte a byte igual — e nenhum degrau é ruído: o **−3** são três ponteiros de evidência que esta mão escreveu sem o prefixo do caminho e
cerrou, conferidos pelo `diff` das duas listas ordenadas, que devolve exatamente essas três linhas; o **−1**
é o caso que a própria tabela de ponteiros criou por herança de caminho — o **#195** com rosto de ponteiro,
pago com a linha re-escrita por caminho qualificado. Dos **268**, **105** caem em `src/entities/wolf.gd`,
**94** em `src/main.gd`, **58** em `src/world/voxel_world.gd`, **7** em `src/entities/player.gd` e **4** se
dividem entre os runners e `block_defs.gd`: **zero** nos três arquivos de código desta perna, e os **58 + 7**
do mesher e do corpo são o **#223** com número — os dois estão sujos na mesa pela outra frente. **Cites**:
**5 617** conferidas · **61** arquivos citados inexistentes em **34** alvos · **0** números fora do arquivo,
exit **0**, todos os alvos da classe "peça que a página declara comprar ou aposentar". **Ids**, agregados
porque a ferramenta não imprime totais: **50** folhas · **47** com ausência · **5 872** citados ·
**1 379** ausências · **813** tokens distintos — e o **+1** de citados entre a corrida do fecho e a do fim é a
própria folha de status, que ao escrever em crase o nome da função do mesher passou a citar uma
peça que **existe**, sem tocar ausências nem tokens: o `diff` dos dois agregados muda **uma** linha
(`docs/melhorias-status.md` de **1 270** para **1 271** citados) e o conjunto de tokens ausentes sai vazio
nos dois lados. A oitava, a nona e a décima corridas rodam **depois** das emendas desta folha — a do vão, a da face do
corpus, a desta própria cadeia e a dos três empurrões — e os nove logs das três saem com o md5 igual ao do
fecho6, o que é a
prova de que corrigir número não moveu ponteiro, rótulo, link, caso nem token. A distribuição por alvo, as dez corridas,
o par de listas
e o diff das duas corridas de ids estão em §8 da folha de números desta perna. **O selo.** A prova de que a
pasta é uma mesa e não um punhado de arquivos soltos: o manifesto nasce **fora** dela com a lista feita por
`ls -1A` e com o próprio arquivo de selo **excluído** da lista, e é conferido **de dentro**, com `sha256sum -c`
rodando na pasta. O corte deste fecho tem **51** linhas e devolve **51** vereditos de conferência, **0** falhas,
exit **0**, **0** CR e **0** linha fora da forma de sessenta e quatro hex mais o nome — os **51** são a pasta
inteira menos o selo, e é por isso que o nome dele não aparece na própria lista: um manifesto que sela a si
mesmo é o **#202** com rosto de selo.

## Ciclo de trabalho

1. **Leia o código real do assunto antes de propor a mudança.** As citações `arquivo:linha` do
   status são o atalho; se a linha mudou, releia — não confie no número, confie no conteúdo.
2. **Prefira a solução mais simples que preserve as propriedades do sistema** (emergência,
   memória, feedback). Entre elegância e uma propriedade do mundo que lembra, a propriedade
   ganha.
3. **Reproduza antes de corrigir.** Vermelho intermitente com código idêntico é defeito de
   premissa, não do ambiente. A atribuição só fecha nos dois sentidos: um braço que produz a
   assinatura exata da falha a partir de um estado que se mede como frequente, e outro mostrando
   que o conserto é indiferente a esse mesmo estado.
4. **Toda checagem nova nomeia a premissa que exige** e imprime o número que a decide —
   `mira travada no lobo do passo` existe porque o passo anterior podia passar por sorte.
5. **Rode a suíte** (comandos abaixo) e trate a última linha como contrato: contagem de
   checagens, falhas e tempo.
6. **Número publicado = número medido nesta revisão.** Antes de dizer que uma contagem vale,
   re-meça num clone limpo do commit (o `--import` é obrigatório no clone ainda não importado) e
   pine o SHA no texto. Mudou o código depois da medição, o número volta a ser hipótese.
7. **Fim de bloco: atualize `docs/melhorias-status.md`** — feito / em andamento / falta /
   débitos / furos descobertos / notas de medição — e re-derive as citações que o bloco tornou
   velhas. A lista de documentos a re-derivar sai de `git grep -l "<arquivo-tocado>" docs AGENTS.md`,
   **não** da memória: `tools/check_doc_anchors.py` e `verify_plan_cites.py` não vêem um ponteiro de
   prosa cujo número-alvo continua dentro do arquivo e continua não-branco, então `casos objetivos: 0`
   e `fora do arquivo: 0` não significam "nenhum ponteiro velho" (furo #28, medido na 07c: 33 números
   envelheceram em três páginas que a varredura não abriu, e as duas réguas ficaram verdes). Documento
   que descreve peça inexistente se marca como alvo, não se escreve no indicativo.
8. **Commit atômico.** Push só quando o dono pedir, e publicação se confirma com
   `git ls-remote --heads origin`: este repositório já teve um `origin` apontando para ele mesmo,
   de onde o `push` saía com código 0 sem publicar nada.

## Comandos de medição

```sh
# clone recém-clonado: importa antes de qualquer outra coisa
godot --headless --path . --import
# a suíte; sai com código 1 se qualquer checagem falhar; a última linha é "N checagens M falhas T s"
godot --headless --path . tests/smoke_test.tscn
# gate curto de compilação enquanto se edita (nunca substitui a suíte)
godot --headless --path . --check-only --script src/entities/wolf.gd
# capturas da galeria, em janela 1920x1080
godot --path . .tools/shot_gallery.tscn
```

A suíte é o gate. Cada sistema tem também um runner de contrato próprio, com o censo declarado
em `EXPECTED_CHECKS`: correr só o do arquivo que você mexeu economiza minutos, mas não substitui
a suíte, e o censo é justamente o que pega um passo abortado por `SCRIPT ERROR` (mandato 1) —
`OK` com contagem menor que o declarado não é verde.

```sh
# um runner por sistema; todos assumem o projeto já importado (.godot/ existe)
godot --headless --path . --script res://tests/aether_reactions_test.gd   # percepção, rastros, matilha
godot --headless --path . --script res://tests/fauna_world_test.gd        # cadeia alimentar e pasto
godot --headless --path . --script res://tests/fauna_items_test.gd        # carne, cabeça, atlas
godot --headless --path . --script res://tests/vegetation_world_test.gd   # flora: estado e desenhador
godot --headless --path . --script res://tests/water_world_test.gd        # rio, escoamento, lâmina
godot --headless --path . --script res://tests/block_physics_test.gd      # areia que cai
godot --headless --path . --script res://tests/tick_journal_test.gd       # hash por tick e JSONL
godot --headless --path . --script res://tests/simulation_rng_test.gd     # RNG da sessão e de cada bicho
godot --headless --path . --script res://tests/audio_test.gd              # censo dos .ogg e ganho medido
```

Medição de tempo é serial: lote com gate de timing não roda em paralelo com outra carga na
máquina, porque o número que sai é do concorrente. Sonda curta de compilação é sempre permitida;
corrida de 36 s espera a máquina livre.

## Branches: um ajuste por linha de história

Trabalho entra por branch e chega à `main` por merge. O motivo não é cerimônia: com um assunto por
branch, `git log --first-parent main` responde *o que foi feito* sem abrir diff, e um ajuste
posterior tem onde procurar a decisão original — que é exatamente o que se perde quando tudo é
commitado direto na `main`.

1. **Nome carrega tipo e assunto.** `feat/` mecânica nova, `fix/` defeito, `perf/` custo, `test/`
   instrumento, `refator/` dono de estado, `bench/` medição, `docs/` documento. Quando o trabalho
   vem de um item da fila, o número do dossiê fecha o nome (`perf/difusao-fora-do-tick-05`); a
   tabela de nomes por dossiê está em [`docs/planos/README.md`](docs/planos/README.md).
2. **Base é sempre a `main` no ponto atual.** `git checkout main`, `git fetch origin`,
   `git merge --ff-only origin/main`, e só então `git checkout -b <branch>`. Branch criada de outra
   branch de trabalho deixa de responder "a partir de quê" — o registro que se quer era justamente esse.
3. **Dentro da branch vale o ciclo inteiro.** Um assunto por commit, suíte verde entre eles, e o
   número de cada medição no commit a que ele responde. Branch não é rascunho: merge vermelho põe
   número errado na `main`.
4. **`--no-ff` é obrigatório no merge.** Fast-forward achata a branch dentro da `main` e apaga a
   forma do histórico; com merge commit nomeado, a primeira fila do log vira o índice das mecânicas.
5. **A `main` andou? Re-rome o gate.** Traga a branch até ela (`git rebase main` ou merge da `main`
   na branch) e rode a suíte de novo: a árvore resultante é outra revisão, e número publicado é
   número medido nesta revisão (mandato 3, item 6 do ciclo).
6. **Um escritor por arquivo por branch.** Duas branches que tocam a mesma página precisam de ordem
   decidida *antes* de abrir a segunda. O incidente dos dois agentes no dossiê 03 apagou uma versão
   já conferida — é o custo real de não ordenar.
7. **Branch não fecha gate de fase** (mandato 4), não autoriza escopo novo ("Escopo autorizado
   agora") e não dispensa a re-medição no clone limpo antes de publicar.
8. **A branch remota fica** enquanto for o registro do ajuste; apagar no GitHub é descartar a pista
   que motivou esta seção. A local sai no merge verde com `-d` — nunca `-D` sem motivo aberto.

**Sequência de um ciclo** (nada aqui substitui a suíte):

```sh
git checkout main && git fetch origin && git merge --ff-only origin/main
git checkout -b feat/exemplo-03
# ... commits atômicos, um assunto cada ...
git diff --stat main...HEAD                        # o que a branch realmente toca
godot --headless --path . tests/smoke_test.tscn    # na branch: ultima linha e o contrato
git push -u origin feat/exemplo-03
git checkout main
git merge --no-ff feat/exemplo-03 -m "Merge feat/exemplo-03: <assunto> (dossie 03)"
godot --headless --path . tests/smoke_test.tscn    # a main mergeda e outra revisao
git push origin main
git ls-remote --heads origin                       # unico prova de que publicou
git branch -d feat/exemplo-03
```

## O que não fazer (com o motivo já medido aqui)

- Não "melhorar" por gosto um sistema que já passou no próprio gate — o custo sai do gate aberto.
- Não adicionar complexidade sem necessidade clara para o gate atual.
- Não inventar dado, comportamento ou resultado de teste, nem em exemplo de documentação.
- Não silenciar `SCRIPT ERROR`/warning para o teste ficar verde: o erro que derruba um passo
  também derruba as checagens dele, e a suíte passa a contar menos com o mesmo "0 falhas".
- Não montar premissa de teste escrevendo campo na mão quando o jogo tem a transição que faz
  aquilo (`respawn_at`, `close_panel`): o campo escrito à mão cria estado que nenhum passo
  seguinte espera.
- Não expandir escopo sem pedido, e não começar fase futura "porque o esqueleto é barato".
