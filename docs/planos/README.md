# Dossiês por item da fila

Trinta e um arquivos nesta árvore e trinta e duas linhas: a 31 tinha dossiê só na branch `docs/pauta-fauna-31` (`f0f7263`) e era nome sem link aqui; depois da união das duas árvores de pauta a folha dela mora nesta árvore (merge `842c607` + captura `33b1ad6` da ponta suja) e virou link, e a **33** é a folha nova desta árvore (`feat/vegetacao-modelada-33`); a **34** é a folha nova seguinte, escrita nesta árvore de worktree (`feat/flora-quebra-e-manchas-34`) antes de qualquer linha de `src/` — a queixa do dono sobre o mato repetido, o nenufar demais e os drops sem quantia. Um arquivo por linha aberta da fila de [`docs/melhorias-status.md`](../melhorias-status.md)
("Falta", `:756-983`, e os checklists P0/P1, `:987-1008`). O índice pula dois números. O **21** foi gasto
numa perna de **documentos** (`docs/apresentacao-readme-21`, merge `1a00f7a`, o README re-escrito e o
registro no status), que não abriu pauta própria em `docs/planos/`; o **25** numa perna de **instrumento**
(`test/isolamento-user-smoke-25`, merge `7fce45a`), que pousou com runner e sem dossiê. E o **32** não é
folga: a página dele existe e está comitada — `1751839`, na branch `docs/pauta-relogio-clima-ceu-32`, com
`feat/relogio-clima-ceu-32` checkoutada em worktree vivo — só não mora **nesta** árvore, então a 33
não podia linká-la daqui. É a regra da casa aplicada a número de dossiê: o índice se confere em **todos**
os refs (`git log --all --diff-filter=A -- 'docs/planos/32-*'`), não só na árvore de trabalho. O **26** tem
página nesta árvore ([`26-agua-viva-rio-e-escoamento.md`](26-agua-viva-rio-e-escoamento.md)) porque a
perna está pousando neste merge — antes de `4168a99` ela morava só na branch e por isso não era linkável
daqui. Cada dossiê é **leitura de código, não
corrida**: nenhuma engine foi rodada aqui, nenhum número publicado foi re-medido por estes arquivos
e **nenhum gate de fase se fecha por eles** — quem abre e fecha gate é o dono
([`AGENTS.md`](../../AGENTS.md), mandato 4). Marcas `[TARGET]` / `[CLAIMED]` / `[MEASURED]` /
`[DECIDED]` / `[OPEN]` seguem a legenda de [`docs/design/README.md:10-16`](../design/README.md#L10-L16).
Os sete últimos (09 → 10 → 15 → 14 → 11 → 12 → 13) existem porque o dono ampliou o escopo em 2026-11-20 —
bioma/cor, alcateia, oráculo embutido no boot, convivência da matilha, acasalamento com filhote, bicho
cavando e a árvore genealógica com o Éter lendo parentesco — e a ordem serializada deles está escrita na
mesma seção do contrato, não deduzida depois. Os dois que faltavam chegaram em 2026-11-21, por dois
prompts do dono ("Física de Blocos + Mundo Reativo" e "Física de Blocos + Mundo Vivo"): **17** fica com a
grave dos blocos que caem e **18** com a grama que cresce e o mato. O número **16 estava reservado**
e agora **tem página** ([16-tocas-da-alcateia.md](16-tocas-da-alcateia.md)): é o pedido dele de espalhar
a matilha em 2–3 tocas depois de ter percorrido o mapa inteiro vendo um lobo só, e ela ficou na posição
que ele escolheu (logo depois da 11). A regra que o índice se dava — "antes de abrir branch, escreve-se
o dossiê" — estava cumprida naquele dia: a página existia, a branch **não**; ela abriu em 2026-11-22 e o código da perna está nela.
No mesmo dia o pedido urgente dele abre a **19**, e ela é de outro tipo: não é mecânica nova, é **defeito do
jogo em execução** — lobos pulsando encostados num talude de um bloco e o jogador parado na frente de um
degrau que ele não sobe sem apertar espaço. Por isso ela fura a fila e entra logo depois da 11, com a
exceção e o motivo escritos no §7 da própria página e no contrato antes de qualquer linha. No mesmo dia 22,
o dono manda abrir a **20**, e ela é a mais larga já registrada: sete entregas — alcance calculado, memória
de falha, tabela de espécie, três grupos de criaturas, drops, troféu colocável e os testes disso — sobre seis
arquivos que a fila já escreve. Por isso a página 20 entrega o **corte**, não a lista: cada §3 nomeia a
decisão, o braço rejeitado e o número que reabre o braço. No dia 23 o dono amplia de novo, agora só de IA —
o prompt "Aetherfall: Elevação da IA Local para Outro Nível", cinco fases — e a **22**
([22-oraculo-nativo-gdextension.md](22-oraculo-nativo-gdextension.md)) é a pauta dessa ampliação: o transporte
do oráculo sai do HTTP e passa a ser uma extensão C++ com llama.cpp dentro do processo, com a regra de ouro
dele escrita como cláusula verificável (nenhuma camada de linguagem move pé, aplica dano ou escreve no
ledger). É a primeira página do índice que **mede** alguma coisa antes de existir código: o §1 dela é a Fase 0
rodada — toolchain, as DLLs do runtime carregando in-process e vendo a RX 9060 XT, os export-sets contados e
o cabeçalho de interface gerado. No dia 24 o dono amplia outra vez, agora só de imagem —
o prompt "Aetherfall: Elevação Visual (Texturas + Água + Atmosfera)", cinco fases — e a **23**
([23-elevacao-visual-agua.md](23-elevacao-visual-agua.md)) é a página da Fase 1 dele: a água sai do
`StandardMaterial3D` parado e passa a um `ShaderMaterial` gerado em runtime, com onda de vértice,
refração e reflexão de tela, cor por profundidade e Fresnel, mais a partícula de entrada — a **primeira**
partícula e o **primeiro** shader do repositório, os dois contados por grep zero antes de existir código.
A regra de ouro dele entra como cláusula verificável e com o mesmo formato da 22: **só visual** — nenhum
`set_block`, nenhum Éter, nenhum canal, nenhuma linha de `src/ai/` ou `src/entities/wolf.gd`, e isso é
checagem (`fx_nao_escreve_o_mundo`), não frase. No mesmo dia 25 ele pede a outra metade, agora de mundo:
*"a agua tem que melhorar, ter cor de rio quando for rio, trabalahr fsica dos fluidos, pois ela nao tem
comportamento de fluido, nao entra onde deveria entrar"* — e a **26**
([26-agua-viva-rio-e-escoamento.md](26-agua-viva-rio-e-escoamento.md)) é a página lida disso: no
repositório há **uma** linha que escreve água (o preenchimento estático `h+1..SEA_LEVEL` do gerador),
**nenhum** código que a move (a única fila de célula-existe filtra por gravidade, e a água não tem), e o
canal por coluna que faria a água ter cor **existe escrito e não existe lido** (`COLOR.a` da água vale
`1.0` e ninguém o lê). Nenhuma das
páginas novas fecha escopo: elas registram a pauta, e o registro vem antes do código. A **29**
([29-lamina-de-agua-continua.md](29-lamina-de-agua-continua.md)) é a exceção confessa dessa última frase
e por isso está neste índice com a data escrita: o dono olhou o rio pousado e disse que a água ainda é
**bloco** — *"a agua nao quero que seja blocos de agua, seja agua emsmo"* — e esta perna já tinha linhas
em [`src/world/voxel_world.gd`](../../src/world/voxel_world.gd), [`water_surface.gd`](../../src/world/water_surface.gd),
[`water_sim.gd`](../../src/world/water_sim.gd), [`world_gen.gd`](../../src/world/world_gen.gd) e
[`voxel_atlas.gd`](../../src/world/voxel_atlas.gd) quando a página nasceu. O §1 dela não regulariza o
atraso: nomeia a premissa falsificável do degrau seguinte (topo plano por célula + parede entre colunas
molhadas de níveis diferentes = escada geometricamente aberta, e `fracao_ge3` mede movimento, não
continuidade), o §3 corta a lâmina por canto da grade, e o §10 registra o furo de processo.

| # | Dossiê | Linha da fila | Premissa nomeada | O que decide, em headless |
|---|---|---|---|---|
| 01 | [Estado inicial, comandos, RNG e ordem autoritativa](01-estado-inicial-e-ordem-autoritativa.md) | P0 `:989`, Falta 2 `:763-774` | o diário tem duas portas: o hash do tick N não é função só do tick N | `snapshot_resta_hash`, `ordem_independente_de_quadros` (nasce **vermelho**, com o número real de ticks divergentes), `rng_restaurada_no_load`, `formato_declarado` |
| 02 | [Censo do lobo em 20 sementes × 1000 ticks](02-censo-multi-semente.md) | P1 `:1003`, Falta 3 `:775-776` | cadência sintética, não relógio de parede | `repeticao_por_semente` 20/20 e `contraste_de_cadencia` (K = 1 vs K = 3 tem de **divergir**; se não divergir a checagem é vazia) |
| 03 | [Canais MORTE / SOM / FOGO](03-canais-morte-som-fogo.md) | P1 `:1001`, Falta 4 `:777-785` | um canal só existe se fonte e curva leitora caírem no mesmo lote | A/B com o canal zerado mudando `intent` ou `_reaction`; recusa de índice de canal fora de faixa; `Channel.COUNT` puxa `FORMAT_VERSION`. **FOGO fica bloqueado** sem bloco/entidade de fogo |
| 04 | [Budget HOT medido](04-budget-hot-medido.md) | P1 `:1002`, Falta 5 `:786-790` | "2,5 ms medido" embute duas metade não medidas: cinco mentes no mesmo tick e o segmento de decisão inteiro | checagem (a): se nenhum tick teve as cinco mentes vivas, vermelho em vez de zero; `EXPECTED_CHECKS` ([tests/aether_reactions_test.gd:162](../../tests/aether_reactions_test.gd#L162) = **367** nesta árvore; 119 na leitura daquele dossiê) sobe com o lote |
| 05 | [Difusão do Éter fora do tick](05-difusao-fora-do-tick.md) | P1 `:1004`, Falta 6 `:791-793` | hoje a difusão é síncrona e o lobo vê o resultado por isso | primeiro a colheita (nenhum µs de `diffuse_and_decay` existe); o corte só com o hash por semente **inalterado** |
| 06 | [Decompor `main.gd` pelo eixo do dono](06-decompor-main-gd.md) | Falta 7 `:794-796` | ônibus não é dono: um bloco vira dono quando já tem comprador fora de `main.gd` | K1 bancadas → K2 fila/cadáveres → K3 matilha; K4 (persistência) fica `[OPEN]` até aparecer o segundo consumidor |
| 07 | [`af-bench`, bake-off de voxel e o doc do `SimClock`](07-af-bench-bake-off-voxel-e-doc-do-simclock.md) | P0 `:990-994`, `:995-996`, `:997` | três premissas, uma por peça; hash é função do passo, fps é função da máquina | ordem interna: doc → runner de `dt` fixo → 3 execuções de 12 000 ticks → bake-off com ≥ 2 braços tabelados |
| 08 | [`MindStore` e `MindsInspector`](08-mindstore-e-mindsinspector.md) | P1 `:1005-1006`, `:1007-1008` | `MindStore` muda **posse**, `MindsInspector` mostra **composição** — nenhuma das duas decide | recomendação lida: F3 estendido (reaproveita o roster e o laço por mente que já existem ([src/main.gd:953-962](../../src/main.gd#L953-L962) e
[src/ui/hud.gd:295-302](../../src/ui/hud.gd#L295-L302)) antes de qualquer `.tscn` novo |
| 09 | [Bioma, cor do pelo e fundo de Éter por bioma](09-bioma-cor-de-pelo-e-ether.md) | Falta 8 `:797-813` | bioma só existe se decidir algo observável: cor do pelo e viés de imprint; derivar **não** pode alterar terreno nem hash | `bioma_deterministico`, `bioma_nao_altera_terreno` (a que fecha o lote), `cor_do_pelo_vem_do_bioma`, `imprint_bioma_tem_mesma_ordem` |
| 10 | [Rotinas de alcateia](10-alcateia-rutinas.md) | Falta 9 `:814-835` | a intenção de um lobo muda quando outro está por perto — 1 lobo vs 4 lobos no mesmo cenário tem de **divergir** | `contraste_de_alcateia`, `cercar_calcula_assentos`, `ataque_escalonado`, `medo_contagia` / `amigo_amortece`, `alcateia_nao_consome_rng_da_sessao` |
| 11 | [Acasalamento, filhote que cresce e censo variável](11-acasalamento-filhote-e-censo.md) | Falta 10 `:836-851` | um save gravado com 7 lobos carrega 7 lobos — e crescer é função do `clock.tick`, não de parede | `acasalar_aumenta_censo`, `cooldown_segunda_copula`, `filhote_cresce_por_tick`, `filhote_nao_morde`, `load_leva_todo_o_censo` (nasceu **vermelha**, verde depois do load que pareia por identidade), `censo_respeita_teto`, `journal_hash_inalterado_sem_escolha` — **pousada**: `main` `5b519f8`, runner **225 / 0**, suíte **252 / 0** |
| 12 | [Bicho cavando voxel](12-bicho-cavando-voxel.md) | Falta 11 `:852-884` | um voxel **gerado** some por ação do lobo **sem input do jogador**, fica em `world.edits`, e a malharia disso é medida antes de ser celebrada — com a cláusula de proveniência que impede o bicho de desfazer obra alheia | `lobo_cava_sem_input_do_jogador`, `cavar_respeita_a_lista` (com braço `GLASS`: lista é material, não dureza), `work_de_bicho_nao_confundido`, `malharia_do_cavar_medida`, `abrir_passagem_depois_de_bloqueio` (é ele que decide os 8 passos do §3.2.a), `entrada_de_rastro_exposta_no_chao_lido`, `cavar_nao_toca_construcao_alheia` (paga o furo #22), `cavar_sobrevive_ao_save`, `cavar_nao_consome_rng_da_sessao` — **código escrito**: a pauta foi re-escrita em 2026-11-22 sobre a árvore da 19, a branch abriu da `main` de `dcbcbe8` e os itens (a)→(g) estão nela com ponta de código `d80ac20`; as **nove** checagens da coluna anterior estão no runner com censo **283 / 0** e a suíte parada em **255 / 0** (clone limpo de `d80ac20`, medido) — **pousada**: merge `fa94cb5` na `main`, (h) é o registro do pouso, e a árvore mergida re-rodada dá **255 / 0** duas vezes, runner **283 / 0**, RNG **27 / 0**, journal **128 / 0** |
| 13 | [Árvore genealógica de todo ser vivo, e o Éter lendo parentesco](13-arvore-genealogica-e-ether.md) | Falta 13 `:920-939` | ascendência só existe se nascer de dois adultos, sobreviver ao save e **mudar algo observável**; herdar é genoma-base, nunca a memória nem o trauma do pai | `genealogia_muda_algo_observavel` e `load_preserva_ascendencia` (nascem **vermelhas**), `pelo_de_fundador_vem_do_bioma`, `heranca_nao_repete_deriva`, `eter_devolve_quem_sangrou`, `journal_hash_inalterado_sem_nascimento`, `genealogia_nao_consome_rng_da_sessao`, `ascendencia_e_int_nao_referencia` |
| 14 | [Convivência da alcateia: terra seca, matilha legível e spawn fora dos olhos](14-convivio-da-alcateia.md) | Falta 12 `:885-919` | seco é regra de validade do **alvo** (água é último recurso); "organizado" é teto numérico, não adjetivo; criatura nunca vira texto; spawn nunca a menos de `SAFE_SPAWN_DIST` nem com LOS livre | `lobo_escolhe_trilha_seca`, `resgate_de_margem_sobrevive_a_arvore` e `spawn_fora_da_vista_do_jogador` (nascem **vermelhas**), `nadar_so_sem_saida_seca`, `dois_lobos_nao_farejam_a_mesma_celula`, `alvo_estavel_por_segundo`, `nenhum_aviso_de_matilha_no_hud` + `feedback_do_jogador_continua_no_hud` (par obrigatório), `convivio_nao_estoura_orcamento` |
| 15 | [Oráculo embutido no boot: o jogo levanta o llama-server](15-oraculo-embutido-no-boot.md) | autorização nova do dono em 2026-11-20, fora da lista `Falta` do status | com `Rodar.bat` e **nenhum** PowerShell aberto, a linha `ia:` do F3 enche dentro do prazo da cena de prova | `host_devolve_health_200`, `boot_nao_bloqueia_janela`, `reuso_nao_cria_segundo_processo`, `porta_alheia_continua_viva`, `fechar_janela_mata_o_filho`, `suite_nao_levanta_modelo` — colhidas em cena própria, nunca na suíte |
| 16 | [Tocas da alcateia: o mapa que a matilha nunca ocupou](16-tocas-da-alcateia.md) | número **reservado** pelo pedido do dono em 2026-11-21, fora da lista `Falta`; a página foi escrita **antes** de abrir branch, como o §"Uma branch por dossiê" exigia | a matilha nasce, reproduz e é reposta dentro de **um único círculo de 18 m**, e a caixa útil do mapa é 116 × 116 m — por isso ele percorreu o vale inteiro e viu um lobo só | `tocas_distintas_no_boot` (nasceu **vermelha** contra `99d1167`: `_pack_leash()` ainda ancorava tudo no primeiro vivo) e `nenhum_lobo_le_de_outra_toca` (o par anti-farsa), `cada_toca_e_um_lugar_valido`, `reposicao_volta_para_a_toca_perdida`, `nascimento_fica_na_toca_dos_pais`, `toca_nao_deriva_para_unica` (o braço A/B do §3.4 decidido por número, não por gosto), `esgotamento_de_lares_forcado` (paga o furo #18), `toca_sobrevive_ao_save`, `assinatura_de_populacao_estavel` |
| 17 | [Física de blocos que caem (o evento que ninguém assina)](17-fisica-de-blocos-que-caem.md) | autorização do dono em 2026-11-21, prompt "Física de Blocos + Mundo Reativo" item A; a especificação já estava no doc 10, o código não | um `SAND` sem apoio **some** do grid num tick e **reaparece** mais baixo noutro, `queued` volta a zero e **nenhuma varredura do mapa** aconteceu no meio | `queda_sem_varredura_de_mundo`, `queda_move_a_celula` (nasce **vermelha**: `block_changed` não tem um `.connect(` em lugar nenhum), `queda_cascade_em_passos`, `bloco_em_queda_nao_sobe` (o *auto step-up* do `VoxelBody` tem de ser zerado), `queda_pousa_antes_do_save`, `queda_nao_custou_tempo_de_ninguem`, `journal_hash_muda_so_com_movimento` — **pousada**: ponta de código `67215ca`…docs `60150ce`, merge `95d519a` na `main`, gate `16 checagens 0 falhas 9/9 testes` no clone limpo do pin (`src` = `2e3e3622…`, `tests` = `0dc61649…`, iguais aos da `main`), com os oito nomes acima existindo um a um, o `.connect(` único em [block_update_queue.gd:35](../../src/world/block_update_queue.gd#L35) e o par de ambiente publicado (`364 / 29` sem o provisionamento da 22 ↔ `364 / 0` com) |
| 18 | [Mundo vivo: grama que cresce e o mato decorativo](18-mundo-vivo-grama-e-mato.md) | autorização do dono em 2026-11-21, prompt "Física de Blocos + Mundo Vivo" itens B e C; **sem** especificação no doc 10 — esta página é a primeira vez que a regra é escrita | `DIRT` com ar acima e `GRASS` ao lado vira `GRASS` em tempo finito **sem varrer nada** — e sem vizinha não muda em 10 000 ticks | `grama_precisa_de_vizinha` (o par vermelho), `crescimento_nao_varre_nada`, `crescimento_sobrevive_ao_save`, `grama_nao_cresce_onde_nao_ha_grama`, `crescimento_nao_estoura_a_malha`, `mato_e_nao_solidez_nem_pedra`, `mato_nao_engole_o_clique` (o campo `substituivel` lido pelo `_try_place`), `crescimento_nao_consome_rng_da_sessao` |
| 19 | [Pulo de bloco: o degrau de 1 m que ninguém sobe](19-auto-pulo-de-bloco.md) | **defeito** pedido pelo dono em 2026-11-21 como urgente, fora da lista `Falta` — não é mecânica nova; a fila serializada ganha a exceção de ordem no §7 | um corpo que anda contra um degrau de **exatamente um bloco** sobe o degrau (o jogador sem tecla nenhuma), e um corpo que anda contra parede mais alta que um bloco **não** gasta salto | `degrau_de_um_bloco_lobo_sobe` e `degrau_de_um_bloco_jogador_sobe_sem_tecla` (nascem **vermelhas**: ápice 0,563 m e `step_up` 0,62 contra uma célula de 1,00 m), o braço do penhasco, nomeado `penhasico_nao_gasta_salto` no dossiê ([docs/planos/19-auto-pulo-de-bloco.md:157](19-auto-pulo-de-bloco.md#L157)), entrou como o **quarto** braço de `predicado_degrau_recusa_teto_baixo` ([tests/aether_reactions_test.gd:1488](../../tests/aether_reactions_test.gd#L1488): `["penhasco de seis", [51..56], false, false]`), `agachado_nao_e_arremessado`, `predicado_degrau_recusa_teto_baixo`, `pulo_nao_custou_passo_de_ninguem` |
| 20 | [Mentes autônomas de mobs e o mundo que respira sem input](20-mente-autonoma-de-mobs-e-ecossistema.md) | autorização nova do dono em 2026-11-22, prompt "Inteligência Autônoma de Mobs + Ecossistema Vivo"; item 14 de `Falta` | um corpo que persegue sabe, **por número**, se a coluna à frente cabe no ápice que o próprio corpo alcança — e espécie só existe se muda um número observável por criatura; matar devolve item por **tabela**, não por sorteio escondido | 18 checagens nomeadas no §5, e **todas nascem vermelhas** porque nenhuma das peças existe: `alcance_calcula_altura` (a sonda de hoje testa `+1.0` fixo), `desistencia_vira_crenca`, `estrategia_muda_por_numero`, `especie_decide_numero`, `arvore_por_arquetype` (paga o furo **#24**), `passaro_pousa_em_copa`, `bando_tem_teto_e_o_passo_caibo`, `lobo_morto_dropa_carne` (vermelho contra a árvore de hoje: **zero** drop em `src/`), `trofeu_e_colocavel_e_nao_e_ancora`, `aves_nao_movem_o_censo_da_matilha`, `decisao_nao_vem_do_oraculo`, `journal_hash_inalterado_sem_especies_vivas` — **nenhuma linha de código escrita** |
| 22 | [Oráculo nativo em GDExtension: llama.cpp dentro do processo](22-oraculo-nativo-gdextension.md) | autorização nova do dono em 2026-11-23, prompt "Aetherfall: Elevação da IA Local para Outro Nível" (cinco fases); na fila serializada ela entra **depois da 18 e antes da 20** | o transporte do oráculo hoje é `HTTPRequest` em GDScript para um `llama-server` levantado como processo à parte — e a regra de ouro do dono é que nenhuma camada de linguagem move pé, aplica dano ou escreve no ledger | `extensao_carrega_classe` (nasce **vermelha**: `native/af_mind/` não existe), os três números do load (`af_vram_gb`, `af_load_ms`, `af_ctx_cells`), `transporte_http_zerado` (`grep -rn HTTPRequest src` devolve vazio), `af_cache_determina_replay`, `budget_do_oraculo_nao_estoura_a_arvore` e `af_sem_rede_no_tick`. A **Fase 0 está medida**, não prometida: MSVC 19.44.35207 compila C++17, as cinco DLLs do runtime carregam in-process e veem a RX 9060 XT (`reg_count` 3), e os export-sets contados são 266 · 689 · 16 · 9 · 53 — de onde sai a cláusula de *link* do §1.3 e o motivo pelo qual `model_oversave` vira `[OPEN]` — **Fase 1 fechada — pousado até o Passo 5; Fase 2 em pauta**: os Passos 1 (a)–(c), 2 (a)–(b), 3 e 4 do §5 estão na `main` (pouso do 4 é o merge `d71385f` de 2026-11-24, com `mind_oracle.gd` wrapper da ponte nativa, o ciclo do pack em `af_mind_runtime.gd` e o hospedeiro de processo da 15 aposentado — o registro é `docs/registro-pouso-passo4-22`); no 4 o gate `transporte_http_zerado` fica verde — `grep -rn HTTPRequest src` devolve **vazio** — e o **Passo 5** (cache de conteúdo §6.5, portão do verificador §6.4/§7.1, régua do budget §5.5, métricas §2.4 no F3) fecha os três gates dele em `feat/oraculo-nativo-passo5-22` (vermelho `e7e2d59`, ponta `1b5ff5f`: `af_cache_determina_replay` com `pedidos_b=0 acertos_cache=1`, `verifier_recusa_id_forjado` com o portão único `aceitar_saida` fail-closed, `budget_do_oraculo_nao_estoura_a_arvore` com `worst_sim_ms=12.87 ms trips=0→0`; suíte 266/0, runner 336/0); o Passo 5 pousou na `main` como merge `1d3f36c` (registro `8b781ac`) com suíte 266/0/52,8 s, runner 336/0/48,797 s, RNG 27/0/2,712 s e journal 128/0/5,903 s — e a **Fase 2** (memória de qualidade) está em pauta no §20 do dossiê, sem linha de código |
| 23 | [Água viva: o material que não existe e a partícula que nunca foi criada](23-elevacao-visual-agua.md) | autorização nova do dono em 2026-11-24, prompt "Aetherfall: Elevação Visual (Texturas + Água + Atmosfera)" (cinco fases); na fila serializada entra **na frente de todas**, com a 22 parada em voo | na base (`b0ed929`) a água era um `StandardMaterial3D` sem tempo, sem normal e sem leitura de cena, com o alfa **0,72 escrito no pixel** do atlas, e o `COLOR` que a malharia já preenchia com o `FACE_TINT` da face **não era lido por ninguém** — o furo **#43**. A cláusula dele é "só visual": nenhum `set_block`, nenhum Éter, nenhuma IA, e ela é checagem (`fx_nao_escreve_o_mundo`), não frase | **nove** checagens em `tests/smoke_test.gd`, todas verdes na árvore mergida: `material_da_agua_e_shader` (`shader=true  surface=1  declarados=16  gravados=14  sem_fonte=0`), `mascara_de_onda_do_bloco_isolado` (24 vértices, **12** mascarados — aritmética de `FACE_CORNERS` derivada à mão), `coluna_de_agua_ondula_so_no_topo` (40 vértices, **12**, o bloco de baixo **0**), `agua_nao_muda_a_malha` (`base=214448  espelho=214448  sessao=214448`), `orcamento_de_particulas` (`soma=364  teto=364  vivas=41`), `queda_na_agua_dispara_salpico` (`vy=-12,40`, `plano_fx=plano_mundo=26,880`), `corpo_seco_nao_dispara`, `coluna_de_queda_funda` (`coluna=(100,52)  blocos=12`) e `fx_nao_escreve_o_mundo` (`canais=3  edits_globais=0->0`) — e a compilação **não** é da suíte: headless não exercita o `RenderingDevice`, então o §5.2 é a sonda com janela, que mediu `SHADER ERROR` **0** na GPU real e `fracao_ge3` **0,8471** contra **0,0000** no controle de `b0ed929`, onde os dois PNGs têm o mesmo SHA-256 — **pousada**: ponta de código `3c7aae9`, merge `05e8917` na `main` sobre `c05f1df`, clone limpo do pin com `--import` frio dando suíte **264 / 0 / 53,6 s** (amostrado) e **53,8 s** (silencioso) e runner **289 / 6**, com os mesmos cinco vermelhos da base `c05f1df` (o `#38`, decisão do dono) e a régua de 25 ms dando um vermelho em dez corridas cuja atribuição continua aberta |
| 24 | [Malha: o orçamento era de contagem, não de tempo](24-malha-orcamento-de-tempo.md) | autorização nova do dono em 2026-11-25, na própria conversa ("só falta isso, por favor, otimizacao... microtravadas"); na fila serializada entrou **na frente da fila viva**, com a 17 já pousada | `MESH_BUDGET := 2` era teto de **itens** e o loop de `process()` não consultava relógio entre um chunk e o próximo — com um chunk custando dezenas de ms, o frame pagava dois de uma vez. Medido em `8a53b56`: **192,20 ms** de período com **177,37 ms** de malha, contra piso de quadro de **6,06 ms** e `0` travadas no instrumento. É o furo **#41**, atribuído, cortado e **pousado** (`7b8924f`): hoje o teto mora na classe do loop e o relógio é perguntado em **duas** unidades — antes de um chunk entrar **e** antes de cada nível, com o chunk fatiado devolvido à fila ([`24-…md` §10](24-malha-orcamento-de-tempo.md)) | `malha_orca_tempo_e_nao_itens` (nasceu **vermelha** em `c86f1a0`: nenhum teste de tempo no loop — `teto_us=0 frame_ms=144.35 chunks_no_frame=2`), `dreno_nao_passa_do_teto_com_as_pecas_atomicas` (a antiga `corte_nao_cobra_latencia_maior_que_o_pico`, renomeada quando o **#61** foi pago em `94a4a12`: as três peças do teto do dreno são relidas **depois** do dreno), `orcamento_de_malha_tem_nome_e_origem`, e a sonda em janela `.tools/hitch_probe_v2.gd` (o `hitch_probe.gd` é o braço v1) como única testemunha de quadro, porque headless não tem `RenderingServer`. **Re-medido em `95d519a`** (Rodada 2026-11-25 (14) do status): chunk único com fila vazia custa **p50 87,2 / 87,8 ms** e teto **145,4 / 152,7 ms** — 128 das 128 leituras acima da janela de 33,3 ms, o que **rejeita o fork A sozinho**; o piso do instrumento continua **6,06 ms** com `0` travadas, e todo frame ≥33,3 ms contém uma remalharia (18=18, 24=24, 33=33, 23=23, `remalharam_sem_travar=0`). O teto decidido é `MESH_FRAME_BUDGET_US := 8000` µs e a composta da base vinculada é **10 285,48 ms** com a décima dando **11 313,03 ms** de teto de guarda — o **#60** foi pago pelo vínculo de revisão (as corridas sem vínculo dão `10 829,70` a `12 040,11`, dispersão maior que a folga do critério, então vale o par corrida↔janela, não o número isolado); na mergida o corte devolve `composta=9019.05` (A) e `8863.46` (C), e o **#62** — a régua mudou de grandeza, o teto herdado não — continua aberto com dono nesta perna |
| 26 | [Água viva: o rio não existe, a água não escoa, e a cor do rio não tem portador](26-agua-viva-rio-e-escoamento.md) | autorização nova do dono em 2026-11-25, na própria conversa; na fila serializada entrou **depois da 24 e antes da 22**, porque as duas metades dela (o portador de cor e o orçamento do re-malhe do escoamento) consomem o orçamento de tempo que a 24 criou — e que já pousou (`7b8924f`) | `Block.WATER` é escrito em **uma** linha do repositório inteiro (`36e842c:src/world/world_gen.gd:195-196`, hoje `:526-527`; o `range(h+1, SEA_LEVEL+1)` estático), o "rio" que o dono vê é uma cuba do ruído `_basin` (`:104-106` na base, hoje `:183-185`) — redonda, sem nascente e sem foz — e a única fila de física do mundo filtra por `has_gravity` (`block_update_queue.gd:89`), que a água não tem (`block_defs.gd:156` é o da areia). A cor é par de uniforme global (`water_surface.gd:58-59`) e o portador por coluna está escrito `1.0` e lido por ninguém (`voxel_world.gd:979-983`; `775-779` na base) — o **furo #67** | `rio_e_canal_continuo`, `leito_nunca_sobe`, `rio_nao_e_cuba`, `cor_tem_portador` (paga o #67), `agua_entra_na_cava`, `agua_nao_sobe`, `escoamento_paga_o_orcamento` (as três peças lidas **depois** do dreno, o conserto do #61 aplicado) e `quiesce_esgota_a_agua` — runner próprio `tests/water_world_test.gd`, para não colidir com o censo que a 24 e a 22 Fase 4 escrevem. As cinco assinaturas de terreno (`tests/smoke_test.gd:37-56`, `214448`, `REF_BODY_SHA`) e os hashes do journal se movem **por decisão de versão** (`GEN_VERSION 4→5`), re-derivadas de corrida, nunca à mão. **A metade (a) já tem código**: o traçado do rio entrou em `53d55e1` (`src/world/world_gen.gd`, com `GEN_VERSION` 4→5) e o gate re-romido em `4168a99` fecha `16 checagens 6 falhas 4/9 testes concluidos 10,092 s` — as três do traçado verdes (`nascente=34,99 foz=71,44 celulas=249 saltos=0 componentes=1 thalweg_nascente=52 thalweg_foz=21 mar=true`, `violacoes=0 passos=248 jusante_fora=1`, `cubas=2044 canais_com_foz=1 celulas_de_canal=249`) e as cinco de cor + escoamento vermelhas por ausência (`sem water_sim.gd nada escoe`). **A metade (b) tem**: `src/world/water_sim.gd` é a segunda leitora de `world.block_changed` e o `COLOR.a` da água passou a carregar a correnteza — as duas metades fecham na branch com o gate verde em `sim26_gate_agua_commit.log` (`16 checagens 0 falhas 9/9 testes concluidos 28,200 s`, a árvore de `e7e48e6`), `sim26_gate_pos_renumero.log` (os mesmos `16 / 0 / 9/9` em `3dc1d55`, 24,151 s), `largo26_gate.log` (19,959 s com o banco `RIVER_BANK_RINGS=2`) e, em clone limpo, `pin26_gate.log` (21,283 s, pino de `e7e48e6`) e `pin26b_gate.log` (20,175 s, exit 0, pino de `0d162fd`). **O número da árvore mergida agora existe e está pinado no próprio merge**: `git merge --no-ff feat/agua-viva-rio-e-escoamento-26` → **`6f63a18`** (pais `4d1d731` × `bf50876`; árvores `src` = `2adb0fe0…` e `tests` = `bfd5044b…`; `git diff --name-only bf50876 6f63a18 -- src tests` devolve **vazio** — o merge não acrescenta nada sobre o que foi medido). A bateria na árvore mergida (tag `mergetree-6f63a18`, oito gates em série com o amostrador ligado, dll `8a45ca3a…`, portador md5 `c3c6e3eed41e7fa0dda1f620797498e6`): água **16 / 0 / 9/9 / 21,787 s** com `rio_e_canal_continuo` agora `celulas=443 leito=249 … mar=true sem_fim=false celulas_sem_mar=0 lacos=0 saltos_banco=0` e `cor_tem_portador` `a_rio=0.176 flow_at=0.180 distintos_rio=1` pagando o **#67**; `escoamento_paga_o_orcamento` `worst_frame_ms=10.39 teto_dreno_ms=13.84 budget=8.00` (as três peças lidas depois do dreno, o conserto do #61 aplicado) e `quiesce_esgota_a_agua` `agua_viva=1 agua_no_disco=1 agua_pos_load=1`; suíte **278 / 0 / 73,8 s**, reações **367 / 0 / 70,449 s** com `OK censo de checagens | 367/367` (BT estreito `pico=327 trips=0`, matilha `pico=136 trips=0`), bake-offs A **12 / 0** (`composta=9862.51`) e C **12 / 0** (`composta=10011.77`), queda **16 / 0**, RNG **27 / 0**, journal **128 / 0**; STAMP `36/36` na suíte e `37/37` nas reações, `amostras_cegas=0`. O pin no clone limpo do merge (`C:/tmp/aetherfall-pin-26m`, `--import` frio, tag `pin26m-6f63a18`, STAMP por braço `39/24/11/0`): água **16 / 0 / 21,809 s**, blocos **16 / 0**, journal **128 / 0**, RNG **27 / 0**, bake-offs A/C **12 / 0** — e as duas folhas que no clone carregam o **#38** de sempre: suíte **278 / 2 / 72,8 s** e reações **330 / 10** com censo `330/367`, as doze falhas todas `motivo=extensao ausente: AfMindOracle nao esta na ClassDB nesta arvore` (a `.dll` coberta pelo `bin/` do `.gitignore`) mais o trips intermitente `trips_solo=1` (`pico=438` contra o guard de 400 µs; a mesma revisão na árvore mergida deu `pico=136 trips=0` — janelas não se comparam, regra de 2026-11-25 (2)). O pin antigo `0d162fd` **não cobre o merge** — ele pineava a branch, e o delta `0d162fd → bf50876` em `src`/`tests` são exatamente os dois arquivos de áudio do `b565ec0`; a evidência de tudo isto está arquivada no pouso `d18f851` (**35** arquivos, **+3 719**), com o `artifacts.sha256` da pasta em **232** entradas e `sha256sum -c` dando **232** `OK` |
| 27 | [A boca da toca: o lobo abre a entrada, e o lar da matilha reajustado](27-boca-da-toca.md) | pedido do dono em 2026-11-26, na mesma conversa da fauna ("cavar buraco pra toca, reajuste pra não ficar exagerado" + "ajustar o spawn de lobos e tocas"); não é item da lista `Falta` | entre a toca e o cavar **não existe nada**: `grep -n "boca\|cav\|escav" src/main.gd` devolve zero ocorrências, e as duas peças já pousaram separadamente (12 cava, 16 funda) — "cavar buraco pra toca" é **ligar** as duas, não construir a terceira. O "não ficar exagerado" entra como aritmética contra o teto de **8 000 µs** da 24, não como adjetivo | `boca_e_causada_por_entrada_ocupada` (nasce **vermelha**: nenhum produtor de `_dig_scent`), `boca_nao_cobre_dois_chunks`, `voxel_por_comprometimento_e_um`, `boca_e_gated_por_obstaculo` (o par anti-farsa), `dreno_da_boca_cabe_no_orcamento`, `boca_nao_toca_construcao_alheia`, `boca_sobrevive_ao_save_sem_campo_novo` (paga o **#77**), `quatro_tocas_se_separam`, `boca_nao_consome_rng_da_sessao`, `boca_nao_esconde_o_eter`, `lar_nao_nasce_sobre_copa` (paga o **#80**) — abre **#75** (`world.edits` sem teto por origem), **#76** (dono 20) e **#77**, e renumera a si mesma: a base do índice é 75 porque **#71** e **#72** já eram da 22 em voo |
| 28 | [O urso do gelo: a caverna que já existe, a consequência de mexer com ele e a cabeça que conta](28-urso-do-gelo-e-o-trofeu-que-avanca.md) | pedido do dono em 2026-11-26 ("o bioma mais gelado, criar um urso, onde eles fazem a própria caverna pra hibernar, mas se mexer com eles é um miniboss"); é o **degrau 5** da escada de fauna do §3.12 da 20, que aquela página nomeou e **não** entregou | o gelo cobre **30,6 %** das colunas amostradas (`5=313` em 1 024, a assinatura pinada em [tests/smoke_test.gd:37](../../tests/smoke_test.gd#L37)) e a rocha nua **0,6 %** (`3=6`) — então "caverna própria" não pode virar "escavar pedra", que é justamente o que `DIG_MATERIALS` veta com motivo escrito; a câmara **já existe** por geração (11,0 % das colunas com corredor ≥ 4) e o gerador não a põe no platô central | `colheita_de_gelo` (a passada que decide se o urso mora em planície fria ou no pico), `habitat_do_urso_e_frozen`, `caverna_adotada_nao_cavada`, `urso_nao_cava_pedra`, `torpor_e_acordar_por_eter`, `torpor_e_relogio_de_tick`, `mexer_com_ele_deixa_rastro`, `urso_volve_e_dorme` (a rota sem combate do doc 05 virando número), `encontro_na_banda`, `urso_entra_no_censo_de_quem_vive`, `nenhum_urso_sem_caverna`, `urso_nao_consome_rng_da_sessao`, `cabeca_de_urso_atravessa_o_load_e_o_audio` — abre **#81** (o pouso é Wolf-shaped e não pergunta habitat), **#82** (a fila de reposição é de lobos) e **#83** (a mordida é tipada em `Wolf`, dono 20) |
| 29 | [A lâmina contínua: a água que ainda é caixa por coluna](29-lamina-de-agua-continua.md) | o dono viu o rio pousado da 26 e recusou a forma — *"a agua nao quero que seja blocos de agua, seja agua emsmo... quero com minecraft mas fluidos em si, realsitas"*; não é item da lista `Falta`, é a metade visual do pedido dele de 2026-11-25, e **a página veio depois de linhas já escritas nesta perna** (§1 e §10 da própria folha) | o topo da água era **plano por célula**, a altura vinha do nível quantizado em quartos de bloco, e a parede lateral existia **entre duas colunas molhadas** de níveis diferentes — a regra de hoje em [`voxel_world.gd:921-930`](../../src/world/voxel_world.gd#L921-L930) é "parede só onde a água encontra a terra", e o comentário de [:184-186](../../src/world/voxel_world.gd#L184-L186) nomeia o degrau que ela fecha: "a parede suprimida do §3.3 abre janela para dentro do oceano". Com o vão entre dois quads vizinhos aberto **na geometria**, nenhum trabalho de fragmento o fecha | `lamina_sem_parede_interna` (`paredes_internas=0` sobre 73 laterais), `canto_com_partilha` (`max_diferenca_dy=0.000` em 3 812 cantos), `normal_segue_o_declive` (`normais_tortas=0`, `inclinados=266`), `nivel_tem_portador`, `superficie_move_vertice`, `perfil_do_canal`, `orcamento_do_nivelamento` (`worst_writes=12` de teto 24, `worst_cols=16` de teto 16), `vaso_comunicante`, `controle_de_renorma`, `fonte_e_sorvedouro`, `puxe_da_correnteza` (`deriva=0.481` contra piso 0,25), `queda_do_rio_mexe_o_fx`, `aeration_chega_ao_material` (`pico_enviado=255`, `lida=117`) — no runner da água, com o censo **16 → 36** ([`tests/water_world_test.gd:94`](../../tests/water_world_test.gd#L94)); re-derivação obrigatória do limiar `r > 0,5` → `r > 0,0` de `_water_attrs` ([`tests/smoke_test.gd:884`](../../tests/smoke_test.gd#L884), com o motivo escrito no comentário) e dos dois pinos de triângulo (**219 696** em [`af_bakeoff.gd:73`](../../tests/af_bakeoff.gd#L73) e em `agua nao muda a malha`); o braço em janela é **três** (base, lâmina, `agua_some`) com a métrica de **costura** como testemunha e não como gate — `fracao_ge3` não distingue uma folha contínua de um mosaico de caixas |
| 30 | [Vegetação viva: o estado mora num arquivo que não é desta árvore, e o desenhador não existe](30-vegetacao-viva-estado-e-multimesh.md) | pedido do dono em 2026-12-01, na metade **flora** do bloco que também gerou a 31 — "preciso de um mundo mais vivo... vegetação" com o portador que ele nomeou (`VegetationManager.gd`, `MultiMeshInstance3D`, `consume_plant_at`); entra como pauta, e o rascunho `src/world/vegetation.gd` já existe **fora de qualquer ref**, escrito por outra mão. A folha propõe o elo **30** entre a 27 e a 18 (§9), e a ordem continua palavra do dono | o gerenciador do prompt é recusado com número, não com adjetivo: a sonda corrida nesta árvore conta **4 980 varreduras para 2 500 postas** e **162,1 ms de boot**, com o passo em `media_us=1515,9` (`pior_us=4231`) sobre os 50 ms do `SimClock` — o estado por coluna já é `RefCounted`, o que falta é **um** nó desenhador. E o `MultiMesh` é invisível às réguas de malha da casa: `triangle_count()` percorre `chunks` e nada mais (#204) | **onze** checagens propostas em runner próprio (`setup_tem_peca_e_nome`, `campo_reprodutivel_pela_semente`, `boot_planta_por_cota_e_nao_varre`, `aptidao_le_o_ambiente_da_coluna`, `recusa_nomeia_toda_amostra`, `semente_exige_adulto_vizinho`, `desenhador_nao_escreve_o_mundo`, `vegetacao_nao_escreve_o_mundo`, `instancias_tem_teto_e_numero`, `censo_por_especie_tem_testemunha`, `morrer_tem_testemunha`); a medição que já existe dá `iguais=16384/16384` com `assin=224975818` (o fork de persistência não compra nada), `copas=0` na janela `+1..+2` com `7=929` colunas de folha **no** topo (o **#206**, lido na altura errada por esta folha e corrigido), `samambaia=0` em duas janelas, `vivas 2 500→6 220` sem teto depois do boot e `colunas_que_perdem_tudo=5 572` na re-derivação de umidade — abre **#202–#206**, o **#214** e o **#215** |
| 31 | [Necessidades do lobo e a fauna que fecha a cadeia](31-necessidades-do-lobo-e-fauna-que-fecha-a-cadeia.md) — folha que nasceu na branch `docs/pauta-fauna-31` (`f0f7263` sobre `ce29250`) e entrou nesta árvore pela união das duas pautas (`842c607` o merge, `33b1ad6` a captura da ponta suja, md5 `1f4e9c58a6df1cad7dcd70da40628b50`): o ref antigo segue com a numeração velha de furos | a metade **fauna** do mesmo pedido de 2026-12-01 — "`AnimalBase` com fome, energia, medo e social 0..1, decidindo em Timer de 0,5–1,0 s; o lobo predador de topo em bando, espreita até 8 m, coesão em 15 m; carcaça que sacia e aduba; coelho, cervo, urubu" — com o recado de método dele: "tem que ser cirúrgico com a fauna e flora" | **três recusas com o número que reabre cada uma**: o `Timer` (a casa tem `SimClock` de 20 Hz com cadência por subsistema, e tirar o lobo do cronômetro é tirar o que o `SubtreeGuard` de 400 µs mede), o `extends CharacterBody3D` (`VoxelBody` é o integrador AABB-contra-voxel declarado substituto deliberado, e o lobo é `Node3D` com `body`), o `NavigationAgent3D` (nenhuma `NavigationRegion` no mundo e a taxa de desvio do lobo nunca foi colhida — #208) | o que é novo de verdade são **duas** necessidades (`energy`, `social`) e a vida de ócio com uivo; o resto a 20 já comprou. Corta a perna em **31a** (entre 20 e 28) e **31b** (depois da 28 e da 30) e abre **#207–#213** — **#213** porque as duas pautas abertas na mesma hora reclamaram `#196–#200` uma para a outra sem que o scan por ref acusasse |
| 33 | [Vegetação modelada: o banco CC0, a idade que vira tamanho e o vento no vértice](33-vegetacao-modelada-idade-e-vento.md) | o dono apontou o mato pouso-da-30 e mandou trocar por modelo: *"essas copisas nao ta legal... pegar alguns modelso de amtos, grams na internet... nao fique crescendo assim do nada... trablhar o phisics tbm nessas coisas mas simpels... se algum bloco de terra com grama tiver na agua nascer outros tipos de vegitacao, mas isso se for caracterizado rio, lagoa... algo modelado e leve... ele ja nascer com x tamnho pra estimar idade dele, tamanho, cor, ciclo de vida"* | quatro recusas com número: **textura/atlas** (o banco inteiro é `tex=0` em 26 de 26, então a perna troca geometria e não material), **id de bloco** (os `9…18` seguem reservados e o `PLANT` é da 18), **transform no CPU** (é o mecanismo do pop-in da 30b: `realocacoes=160 riscados=111319` — o vento mora no `vertex()`), **gerador novo para a lagoa** (`lagoa=0` medido e `GEN_VERSION` é portão de load: recusaria todos os saves) | **as seis corridas estão na mesa, não a checagem**: banco `tri_soma=2 609` / carga `766` tri em `12 986 µs`, re-medida no caminho rastreado com `iguais_ao_banco=11` / `com_canal_de_cor=0` em 11 de 11 / `rio=1 540 mar=2 044 lagoa=0` / portadores `taipa=167 nenufar=1 471 flor=217 cogumelo=613 samambaia=20` / proposta `15 184` instâncias, `500 000` tri no pior caso, `949 KiB` contra os `768` de hoje. O spike de shader fecha a questão do tom **por pixels**: braço A `SHADER ERROR 0`, `vermelho=1745 verde=1061`, `frac_mudou=0,0100`. Gate proposto em **doze** checagens novas no runner da flora (censo 21 → 33) mais duas em janela; abre **#248–#258** — **#249** já pago (`us_por_varridura=26,90`, duas corridas) e **#254/#255** são furos de instrumento com a corrida arquivada |
| 34 | [Flora que quebra, drops com quantia e manchas por área](34-flora-quebra-drops-e-manchas.md) | o dono, na mesma conversa que abriu a 35 (brisas/física/folha) e a 36 (água que reage): *"tem muita vitoria regia na agua, tem que ser menos"*; *"as platnas elas tem que ser quebradas tbm, droppar algo"*; *"ta repetindo m,uitoi e vc ve a paltna crecendo an frente e deposi uqando volta ela ta pequena ou sumiu"*; *"os matos nao ser por blocos mas pro area, misturar sacou?"*; *"trablhar os drops de blocos ... pra ter a quantia que sai de material que nem no minecraft"*; *"ter colisao com certos tipos de plnata, as mais altas"*; fauna que "crece pro causa de tal bloco" | três instrumentos corridos **antes** da pauta: o repro da flora (r4) mede o estado vivo — `nenufar=510/2321 (22%)`, `musso=924 (40%)`, `voltou_pequena=25 (13.4%)`, `por_estagio=[25,0,0]`, `atraso_medio_quadros=1038.5`; o manchas quantifica o "por quadrado" — `NN_hist [0,1544,75,4,0,0]` (95,1 % do vizinho mais próximo a exatamente 2 células), solitárias `flor_amarela 78,9% / taipa 78,1% / flor_vermelha 68,8%`, `fracao_obs=0.826` de pares iguais e `janela_so_repetida=1096` — e o drops lê a tabela: **não existe quantia** — `A CENSO tabela ids=23 coletaveis=21 com_drop=20 remaps=2` e a quantia é o literal `inv.add(drop, 1)` em [src/entities/player.gd:740](../../src/entities/player.gd#L740) | cinco decisões do §3, cada uma com braço rejeitado e número que reabre: **nenufar por corpo de água** (teto por corpo ~20 % da banda, não teto global), **manchas por área com mistura** (centro + raio de densidade decrescente + co-plantáveis), **rebrote com memória** (rebrota em estágio ≥ 1 com progresso contínuo; rebrote adulto instantâneo é mandato 1 com rosto de flora), **quantia na tabela** (`QUANTIA[id]=[min,max]` em `block_defs.gd` + id de material vegetal ≥ 23 com linhas em `STEP_FAMILY`/`MATERIAL_FAMILY` e tile do atlas ≥ 27 acrescentado ao fim, o #68 do RNG), **colisão macia + `colher()` comprada** (`COLHER_SRC_JOGADOR`, `COLHER_SRC_COUNT` 2 → 3). Furos **#275–#283** reservados com zero hits em **132** refs; `wolf.gd` intocado pelas três pernas em voo (34/35/36), merges serializados |

## Uma branch por dossiê

Cada linha da fila abre na sua própria branch, e a `main` só recebe `--no-ff` — regra e
comandos em [`AGENTS.md`, "Branches: um ajuste por linha de história"](../../AGENTS.md). O nome
carrega o número do dossiê para o histórico responder sozinho o que foi feito:

| Dossiê | Branch | Base |
|---|---|---|
| 01 | `feat/estado-inicial-replay-01` | `main` |
| 02 | `test/censo-multi-semente-02` | `main` (depois de 01: o censo usa o driver de `dt` fixo) |
| 03 | `feat/canais-morte-som-fogo-03` | `main` |
| 04 | `perf/budget-hot-medido-04` | `main` |
| 05 | `perf/difusao-fora-do-tick-05` | `main` (depois de 04: colheita antes do corte) |
| 06 | `refator/donos-fora-do-main-06` | `main`, K1 → K2 → K3 |
| 07 | três branches, na ordem: `docs/engine-simclock-07a` → `bench/af-bench-boot-walk-07b` → `bench/bake-off-voxel-07c` (o nome único `bench/af-bench-bakeoff-07` era provisório) | `main`, serial: doc → runner → bake-off. **Pousada**: `c1e77ad` (07a), `166af71` (07b), `cea4379` (07c) |
| 08 | `feat/minds-inspector-f3-08` | `main` |
| 09 | `feat/bioma-e-cor-de-pelo-09` | `main` — **abre depois de 08 fechar**; nenhuma das outras cinco abre enquanto esta estiver aberta (`src/entities/wolf.gd` e `src/main.gd` são de escritor único) |
| 10 | `feat/alcateia-rutinas-10` | `main`, depois de 09 (a cor e o viés por bioma mudam o que a matilha lê) |
| 11 | `feat/acasalamento-e-censo-11` | `main`, depois de **14**: acasalar exige saber quem é adulto e quem está perto, e o filhote nasce pelo predicado de spawn seguro que a 14 entrega. **Pousada**: ponta de código `0762b43`, `main` publicada `5b519f8` (clone limpo medido, merge do código `4b858c2`), com o gate re-rodado depois do merge `010ab25` |
| 12 | `feat/bicho-cavando-12` | `main`, **depois de 16** (re-derivado em 2026-11-22): a 16 é quem decide onde os lares ficam e, como esta, escreve `src/main.gd` — que é de escritor único. Antes dela entraram também a 19, e isso muda o desenho: cavar passa a ser o **terceiro** ramo do `if` de bloqueio (desvia → sobe → cava), e quem cava se decide pelo alcance do corpo (`dims` do filhote é 0,45 do adulto), não por fase nem por uma folha nova na `Selector`. **Branch aberta** em 2026-11-23 da `main` no ponto atual (`dcbcbe8`), com o código de (a) a (g) e ponta de código `d80ac20`; **(h) é o fecho de docs desta ponta**, pousado em 2026-11-23 pelo merge `fa94cb5` |
| 13 | `feat/arvore-genealogica-13` | `main`, **por último**, depois de 18: sem a 11 não há nascimento por causa interna (o que escrever na árvore) e sem a 10 não há leitura de vizinho (como parentesco vira comportamento) — e se o Éter ganhar canal novo, re-mediar as pernas anteriores é mais barato do que deixar `Channel.COUNT` no meio da fila |
| 14 | `feat/alcateia-convivio-14` | `main`, depois de 10 e **antes** de 11: mexe nas mesmas folhas de movimento que a alcateia reorganizou, e o predicado "longe dos olhos do jogador" tem de existir antes de alguém precisar dele para pôr um filhote no mundo |
| 15 | `docs/oracle-embutido-15` (estes dois commits) → `feat/oraculo-embutido-no-boot-15` (código) | `main`, **entre 10 e 14**: a 15 não encosta em nenhuma linha do código da matilha nem das outras pernas — em `src/main.gd` só pendura um nó novo no boot — enquanto a 14 depende da ronda por setor que a perna 10 já escreveu e pousou (código `0c38489`, `main` publicada `b779cee`) |
| 16 | `feat/tocas-da-alcateia-16` | `main`, **logo depois de 19**, escolha do dono nesta fila: é a resposta a ele ter percorrido o mapa inteiro e visto um lobo só. **Dossiê escrito antes da branch** — a página existia em `e0450a3+`; a branch abriu em 2026-11-22 da `main` no ponto atual (`99d1167`) e traz o código de (a) a (g) — (h) é o fecho de docs |
| 17 | `feat/fisica-de-blocos-que-caem-17` | `main`, **depois de 12**: as duas pernas escrevem pelo mesmo `set_block` e pelo mesmo `block_changed`, e a fila de gravidade muda o custo medido do cavar — abrir a 17 antes obrigaria a 12 a re-rodar o gate dela com a fila anexada. Não encosta em `wolf.gd`. **Pousada** em `95d519a` (ponta de código `67215ca`, docs `60150ce`), com o re-rome do gate feito na própria branch pelo merge `0a061ea` antes do pouso |
| 18 | `feat/mundo-vivo-grama-e-mato-18` | `main`, **depois de 17**: é o segundo comprador do `BlockUpdateQueue` que a 17 escreve (regra da casa — generalizar no segundo chamador, não no primeiro), e o `PLANT` gasta o id 17 da reserva que a 17 não toca |
| 19 | `feat/auto-pulo-de-bloco-19` | `main`, **fura a fila e entra logo depois de 11** (exceção do §7 do dossiê, registrada antes do código): é o único item da lista que é defeito do jogo em execução, não mecânica nova. Encosta em `src/entities/wolf.gd` e em `tests/aether_reactions_test.gd`, os dois arquivos que a 11 também escreve — por isso a 11 re-rome o gate depois do merge desta, **e já o re-romeu** (merge `010ab25` dentro da branch, gate re-rodado na árvore resultante). **Pousada**: ponta de código `f843fa6`, `main` publicada `ab9ffa1` (clone limpo medido) — a 11 re-rome o gate a partir de `ab9ffa1` |
| 20 | `feat/mobs-autonomos-e-ecossistema-20` | `main`, **depois de 18 e antes de 13** (exceção de ordem registrada em 2026-11-22 antes de qualquer linha): as duas escrevem [`src/world/block_defs.gd`](../../src/world/block_defs.gd), a 17 gasta o id 18 e a 18 gasta o 17, e drop de criatura não pode encostar na reserva 9–18 — entra a partir de 23, na tabela que as duas acabaram de renumberar. Antes da 13 porque genealogia sobre **uma única** espécie escreveria o que já existe; a 13 continua última porque nenhuma mudança de `Channel.COUNT` cai no meio da fila. Escreve em `src/entities/wolf.gd`, `src/main.gd`, `src/items/inventory.gd`, `src/ui/hud.gd` e, se a metade sonora entrar, `src/audio/audio_director.gd`. **Dossiê escrito antes da branch** — a página existe e nenhuma linha de código dela foi escrita. **Re-derivada contra a `main` do pouso da 16** (`bb13752`): as árvores de `9b2c65a` não são as do pin `5b519f8`, o contrato de referência passa a **255 / 0** com **240 / 0** de reações, e a toca da matilha (`_dens`, `den_components`, `Wolf.den`) entra na página como fato que a 16 criou |
| 22 | `docs/pauta-oraculo-nativo-22` (esta página + o arquivo de índice + o status) → `feat/oraculo-nativo-gdextension-22` (os cinco passos de código do §5) | `main`, **na frente da fila, depois de 12** (a exceção de 2026-11-23 punha a 22 depois da 18; o dono moveu-a em 2026-11-23 com "pode continuar", e o registro está em `docs/excecao-de-ordem-fila-22`): a 22 é transversal — escreve `src/ai/`, `native/`, `tests/` e três linhas de injeção em `src/main.gd`, e **não** escreve `src/world/block_defs.gd`, que é por onde a 17 e a 18 se empurram. O preço aceito é que 17 e 18 rebasem com o transporte do oráculo já trocado e re-rode cada uma o gate dela. Vem antes da 20 porque as duas escrevem a mesma frase de contrato sobre o oráculo e a 22 é a que tem a palavra autoritativa. **Dossiê escrito antes da branch de código** — nenhuma linha de `native/` existe na pauta |
| 23 | `docs/pauta-agua-viva-23` (esta página + o arquivo de índice + o contrato) → `feat/elevacao-visual-agua-23` (os passos de código do §8) | `main` em `b0ed929`, **na frente de tudo** (exceção de ordem do dono registrada em 2026-11-24 antes de qualquer linha, §7 da página): ele pediu esta perna agora e mandou aplicar. A 22 continua na posição dela e **em voo**, com trabalho não commitado em `native/af_mind/` na árvore primária — por isso a 23 abre **em `git worktree` separado** (`.qoder/worktrees/elevacao-visual-23`) e não troca de branch na árvore de outra perna: item 6 de "Branches", o incidente do dossiê 03. Escreve `src/world/voxel_world.gd`, dois arquivos novos (`water_surface.gd`, `water_fx.gd`), três linhas em `src/main.gd` (o choque com a 22 é ali) e `tests/smoke_test.gd`; **não** encosta em `block_defs.gd`, `src/ai/`, `native/` nem `wolf.gd`. O preço aceito: 17 e 18 rebasem com o material da água trocado, e `agua_nao_muda_a_malha` existe para que o re-rome delas não ache o número de malha deslocado por causa alheia. **Pousada**: ponta de código `3c7aae9` com o worktree fechado, `main` no merge `05e8917`, e o registro do pouso — as nove linhas literais, as dez corridas e as três réguas — nesta branch |
| 24 | `docs/pauta-malha-orcamento-de-tempo-24` (esta página + o índice) → `perf/malha-orcamento-de-tempo-24` (o corte do §3 e os commits do §8) | `main` em **`95d519a`** (o pouso da 17), **na frente da fila viva** (exceção de ordem do dono registrada em 2026-11-25 antes de qualquer linha, §7 da página). O choque que existia quando a perna foi pedida **dissolveu-se**: a colisão era `src/world/voxel_world.gd`, que a 17 escrevia em branch viva, e a 17 pousou. Escreve em `src/world/voxel_world.gd` (o `process()` e a `const` do teto, no dono da fila) e checagens em `tests/aether_reactions_test.gd` — **nenhuma linha em `src/main.gd`**, porque o teto mora na classe do loop, e **não** encosta em `block_defs.gd`, `Channel.COUNT`, `FORMAT_VERSION`, `GEN_VERSION` nem na projeção do `TickJournal`. O preço aceito: a **18** é o segundo comprador de `set_block` em massa e **re-rome o gate** na árvore resultante (item 5 de "Branches"); a **22 Fase 4**, lida hoje em worktree próprio, tem **+173/−1** linhas não commitadas no mesmo runner e **+389/−28** nos sete arquivos de `src`/`tests` (re-medido às 16:04 local — 20:04 UTC, o skew do **#58** — com `git diff --numstat HEAD` na ponta `114bcd2`) — choque de merge, não de árvore, e o censo soma-se re-medido na árvore resultante (§7.5); as pernas pousadas (12, 17) têm corrida com o mesh em outro frame, o que **não** move hash do journal porque a projeção é de estado, não de tempo de desenho. **A pauta foi mergeada (`7435159`) e a branch de código foi aberta na árvore primária** sobre `36e842c`, e o corte **é commit**: `c86f1a0` (o vermelho do gate do §5.1, só `tests/` — +147/−8 no runner, +21/−2 no bake-off), `a537117` (o braço B, +258/−108 em [`src/world/voxel_world.gd`](../../src/world/voxel_world.gd), +30/−10 no bake-off) e `99bbbde` (as **duas** guardas que fazem o teto cortar o **quadro** e não o chunk — +61/−7 no mesher, +65/−33 no runner) e `94a4a12` (o pagamento do **#61**, só `tests/` — +9/−2 no runner, censo **367** inalterado). Totais da branch sobre a base: **+313/−109** no mesher (**1 055** linhas, md5 `d985624f…`), **+186/−8** no runner e **+41/−2** no bake-off, com a árvore de trabalho **igual** ao commit nesses dois diretórios (`git status --porcelain -- src tests` vazio). Verde na árvore dos commits e conferido por mtime, não por `MED_RUN`: runner **367 / 0 / 58,584 s** e **367 / 0 / 56,667 s**, suíte **278 / 0 / 63,4 s**, bake-off **12 / 0 / 10,827 s**; depois do `94a4a12`, runner **367 / 0 / 57,651 s** (`worst_frame_ms=16.42 teto_dreno_ms=25.67 nivel=12.40`) e **367 / 0 / 57,966 s** (`10.66 / 21.90 / nivel=8.75`), suíte **278 / 0 / 63,9 s** e bake-off A **8 895,87** / C **8 659,30** contra o teto **11 313,03**. O **pin existe** em `99bbbde` (clone limpo, `--import` frio) e está vermelho **de outra perna**: **330 / 9** no runner e **278 / 2** na suíte porque as checagens da 22 caem onde `native/` não existe — **furo #38**, decisão do dono, não defeito do corte — enquanto as três portas deste gate saem **verdes dentro do mesmo clone** (`worst_frame_ms=12.57`, `frame_ms=8.87 chunks_no_frame=0`, `MESH_FRAME_BUDGET_US=8000 em_VoxelWorld=true`). Item 6 de "Branches" conferido: a 22 Fase 4 está em worktree próprio (`feat/oraculo-nativo-fase4-22`, +389/−28 em sete arquivos, sendo +173/−1 no mesmo runner), então o choque com ela é de **merge**, não de árvore de trabalho; e o item 6 voltou a ser violado por observação nesta passada — às 20:17–20:23 as quatro folhas deste bloco foram escritas por duas mãos na mesma árvore enquanto `0fdd811` e o merge `5467c33` fechavam —, sem ordem decidida e o §7.5 diz como o censo se soma. A re-derivação das âncoras de `voxel_world.gd` (**158 + 25** ponteiros vivos conferidos um a um contra `99bbbde`) sai da árvore de trabalho com esta rodada: **23** documentos modificados mais [`../evidence/malha-orcamento-24/`](../evidence/malha-orcamento-24/) (os **40** logs da perna, `sha256sum -c` com **40** `OK`) no commit `docs:` **`0fdd811`** (20:21:22). A branch estava publicada — `git ls-remote --heads origin refs/heads/perf/malha-orcamento-de-tempo-24` dava, àquela hora, `99bbbde71911194d7a74574bc0435db62f04318b`, três dos quatro commits — e já tinha tomado a `main` para dentro de si (`5467c33`, 20:23:48; na árvore resultada a suíte deu **278 checagens / 0 falhas / 66,1 s** com `MED_RUN pid=30080` — `.tools/med24_pouso_suite.log` — e o par de amostrador vendo o próprio processo em `.tools/med24_pouso_carga_suite.log`, que é a primeira janela da perna com CPU do Godot nos dois lados). **Pousou**: a `main` andava por outra perna (`26c7f33`, o `Rodar.bat`) e nunca por esta; o merge `--no-ff` é **`7b8924f`** (85 arquivos, +52 975/−473, com **+313/−109** no mesher, **+186/−8** no runner, **+41/−2** no bake-off), a ponta medida é `01faed6` e `git diff --name-only 01faed6 7b8924f -- src tests docs` devolve **vazio**, então as sete corridas da mergida valem pineladas no merge: suíte **278 / 0 / 66,3 s**, runner **367 / 0 / 60,192 s** com as três portas verdes (`frame_ms=10.00 chunks_no_frame=0`, `worst_frame_ms=15.76 teto_dreno_ms=25.33`, `MESH_FRAME_BUDGET_US=8000 em_VoxelWorld=true`), bake-off **A 12 / 0** com `composta=9019.05` e **C 12 / 0** com `8863.46` contra o teto **11 313,03**, RNG **27 / 0**, journal **128 / 0**, queda **16 / 0** — e o clone limpo de `7b8924f` com `--import` frio (**15,5 s**) dando runner **330 / 9** e suíte **278 / 2** só pelo **furo #38**, com as três portas **verdes dentro do mesmo clone** (`frame_ms=8.05`, `worst_frame_ms=15.70`, `esper 27/64` e `24/64`). O **#41** fecha com isso, em unidades dele; **#60** e **#61** estão pagos; **#62** fica aberto com dono. As **81** folhas de [`../evidence/malha-orcamento-24/`](../evidence/malha-orcamento-24/) (`sha256sum -c` com **81** `OK`) e o registro do pouso — as sete corridas, o pin, as três réguas — saem na branch de documentos desta folha |
| 26 | `feat/agua-viva-rio-e-escoamento-26` (a pauta é o commit 1 dela, `a8429aa`, e o corte dos §§3.2–3.7 vem nos commits seguintes do §9) | **`main` local em `36e842c`**, e não na frente da fila viva por um motivo lido em arquivo: a **24 estava em voo no `voxel_world.gd`** (`+313/−109` na ponta `99bbbde`) e o portador de cor (§3.4) e o pagamento da malha do escoamento (§3.6) consomem exatamente o orçamento que ela cria — abrir junto seria o incidente do item 6 de "Branches" repetido. A 24 pousou depois no merge `7b8924f`, e a perna tomou a `main` duas vezes: `4168a99` sobre `7d44230` (o teto de 8 000 µs e o `mesh_frame_worst()` passam a morar nesta árvore) e `bf50876` sobre `b565ec0`, com zero conflito declarado na própria mensagem. **Worktree próprio** (`.qoder/worktrees/agua-viva-26`), porque a árvore primária estava checkoutada na branch da 24 e o worktree da 22 Fase 4 está em voo. Escreve `src/world/world_gen.gd` (a projeção, `GEN_VERSION 5`), um arquivo novo `src/world/water_sim.gd`, `src/world/voxel_world.gd` (só o `COLOR.a` do grupo de água e o `tile_for` por correnteza), `src/world/water_surface.gd` (uniforme e leitura do canal), `src/world/voxel_atlas.gd` (quatro pintores **depois** de `_bench`, para não deslocar o RNG dos 14 existentes), oito pontos em `src/main.gd` — a [`var water_sim` `:79`](../../src/main.gd#L79), a chamada no `_ready` [`:190`](../../src/main.gd#L190), o passo dentro do cronômetro [`:396-397`](../../src/main.gd#L396-L397), o `clear()` do load [`:1228-1229`](../../src/main.gd#L1228-L1229), o método [`setup_water_flow()` `:1370-1372`](../../src/main.gd#L1370-L1372), o quiesce [`:1429-1430`](../../src/main.gd#L1429-L1430) com o predicado [`_settled()` `:1438`](../../src/main.gd#L1438) e a chave do `diagnostics()` [`:1479`](../../src/main.gd#L1479) — e o runner novo `tests/water_world_test.gd`; runner próprio **porque** a 24 e a 22 Fase 4 estavam ambas escrevendo `tests/aether_reactions_test.gd`. **Não** encosta em `src/ai/`, `native/`, `wolf.gd`, `Channel.COUNT`, `FORMAT_VERSION` nem em id de bloco novo; `block_defs.gd` só ganha tile, e a reserva `9…18` continua intacta. O preço aceito: **re-rome do gate** na árvore resultante do pouso da 24 (item 5) e a **18** passa a drenar contra o teto de escoamento desta perna. **Pousa neste merge** |
| 27 | `feat/toca-cavada-27` | `main` no ponto atual (`7d44230`, o pouso da 24), **depois da 26 e da 22 Fase 4b/5 e antes da 18** (exceção de ordem do dono registrada em 2026-11-26 antes de qualquer linha, §7 da página): ela escreve `src/entities/wolf.gd` e `src/main.gd`, os dois arquivos de escritor único por onde 12, 16, 18, 20 e 28 também passam, e o §3.4 dela mexe nas bandas de spawn que a 28 vai herdar — por isso vem antes. **Dossiê escrito antes da branch**: nenhuma linha de `src/` foi escrita por esta pauta |
| 28 | `feat/urso-do-gelo-28` | `main`, **depois da 18 e da 20, antes da 13** (ordem registrada em 2026-11-26 antes de qualquer linha, §7 e §9 da página): o urso é o degrau 5 da escada que a 20 constrói (tabela de espécie, base comum que paga **#76**/**#83**, drop e cabeça), e o id da cabeça dele só existe depois dos quatro anteriores — a reserva 9–18 do doc 10 continua intocada. Escreve `src/entities/`, `src/main.gd`, `src/world/world_gen.gd`, `src/world/block_defs.gd`, `src/audio/audio_director.gd` e o runner; **re-rome** o gate da 27 e o da 20 na árvore resultante. **Dossiê escrito antes da branch** |
| 29 | `fix/agua-fluido-realista-29` (branch desta folha, aberta da `main` em `3faeb30` — o fecho do pouso da 26) | **`main` em `3faeb30`**, e **worktree separado** (`.qoder/worktrees/agua-realista-29`) porque a árvore primária está checkoutada na `main` e os worktrees da 22 Fase 4b/5 estão em voo — item 6 de "Branches". Escreve `src/world/voxel_world.gd` (o scan de cantos, o `alturas` do `_emit_face`, a regra da parede), `src/world/water_surface.gd` (normal por gradiente e o comportamento da borda), `src/world/water_sim.gd` e `src/world/world_gen.gd` (o leito que alimenta o campo), `src/world/voxel_atlas.gd`, o gate em `tests/water_world_test.gd` e a re-derivação em `tests/smoke_test.gd`. **Não** encosta em `block_defs.gd` (nenhum id novo: a grade não muda), `src/ai/`, `native/`, `src/entities/wolf.gd`, `Channel.COUNT`, `FORMAT_VERSION` nem na projeção do `TickJournal`; `MESH_BUDGET` e `MESH_FRAME_BUDGET_US` continuam os da 24. **A ordem desta folha é a exceção confessa**: a página nasce com linhas já escritas na mesma perna, registrada no §1 e no furo de processo do §10 — e o que ela compra daqui para frente é o gate do §5 **antes** de cada commit do §9. **Pousa no merge `a9d6c62`** (ponta medida `3465d40`, `git diff --name-only 3465d40 HEAD -- src tests` **vazio** — o merge não acrescenta nada sobre o que foi corrido), com duas baterias de nove gates em série e o amostrador ligado: a da árvore da branch (HEAD `3faeb30`, 13 arquivos md5-iguais à ponta) e a da árvore mergida (HEAD `a9d6c62`, os mesmos 13 md5, nove passos `exit=0`, zero `SCRIPT ERROR`) — água **36 / 0 / 29/29 / 40,458 s** com `lamina_sem_parede_interna` `paredes_internas=0` sobre 73 laterais e `canto_com_partilha` `max_diferenca_dy=0.000` em 3 812 cantos, suíte **279 / 0 / 70,8 s** (`pior passo=17,01 ms`, `perdidos=0`), reações **367 / 0 / 71,442 s** com `367/367` e `trips_solo=0 trips_matilha=0` (BT `soma=152823 pico=374` estreito, `soma=82754 pico=234` matilha), bake-off A **12 / 0** `composta=9562,56` e C **12 / 0** `9576,34` contra o teto **11 313,03**, blocos **16 / 0**, RNG **27 / 0**, journal **128 / 0**, áudio **84 / 0**; e o preço do corte continua sendo fila, não quadro — `esper_max_frames` **32/64** (A) e **27/64** (C). A composta das duas janelas **não se compara**: `11 117,86`/`11 106,56` na branch contra `9 562,56`/`9 576,34` na mergida, mesma árvore de código, −14 % entre janelas com `QuantumEngine` a ~100 % de um núcleo em ambas as amostragens — é a regra de 2026-11-25 (2) e o **#31**/**#60** de novo, e o que vale é o par (corrida, janela). Uma folha desta perna tropeçou no **#97** e está escrita aqui em vez de consertada por baixo: o `cp` das testemunhas do STAMP no mesmo nome fixo **pisou** dezoito selos já arquivados, o `sha256sum -c` devolveu `217 OK / 18 FAILED`, os dezoito voltaram por `git checkout --` e a corrida da mergida foi arquivada com prefixo próprio (`p29_*`, **59** arquivos) e o do clone limpo do merge (`pin29m_*`, **26**). **Um número desta célula era da perna errada e volta corrigido pela medida**: ela publicava `reações 367 / 0 / 70,449 s` para a árvore mergida da 29, e o rodapé de `p29_reacoes.log` é `367 checagens 0 falhas 71.442 s` — os `70,449` são o rodapé da **26** (`merge26_reacoes_m26_runner.log:679`), transportado para cá na re-escrita da linha. É a face do **#28** no seu caso mais difícil: o número era plausível, da casa certa, e a régua de âncoras nada pode dizer dele, porque `70,449` não é ponteiro de arquivo. O selo da pasta foi re-cortado depois das duas baterias, das três réguas e do conserto da quebra: **321** arquivos, manifesto com **320** linhas (`ls -1A` menos ele próprio), `sha256sum -c` devolvendo **320** `: OK` e **0** `: FAILED`, CR **0** e a linha **1** ainda o `.gdignore` |
| 30 | `docs/pauta-vegetacao-30` (esta folha + o índice + a evidência da sonda) → `feat/vegetacao-viva-30` (os passos do §7) | **`main` em `ce29250`** (o fecho do pouso da 29), em **worktree separado** (`.qoder/worktrees/pauta-30`) porque a árvore primária está checkoutada na `main` com trabalho não commitado da sonda de água — item 6 de "Branches". **Esta branch é também a árvore da união**: carrega a 31 por merge (`842c607`) e por captura da ponta suja dela (`33b1ad6`), e o alias `docs/uniao-pautas-30-31` aponta para o mesmo commit final para a união ter nome próprio. Escreve `src/main.gd` (4 + 1 pontos), um arquivo novo `src/rendering/vegetation_fx.gd`, o rascunho `src/world/vegetation.gd` **se** o dono decidir que esta perna o leva (§10), e o runner novo `tests/vegetation_world_test.gd`; **não** encosta em `block_defs.gd`, `Channel.COUNT`, `FORMAT_VERSION`, `GEN_VERSION` nem na projeção do `TickJournal`. Duas branches de medição da mesma região ficaram pelo caminho (`docs/medicao-habitat-30`, `docs/medicao-habitat-30b`, ambas em `ce29250` com zero commits). **Dossiê escrito antes da branch de código** — nenhuma linha de `src/` ou `tests/` desta perna existe |
| 31 | `docs/pauta-fauna-31` (a folha, comitada em `f0f7263`) → `feat/necessidades-do-lobo-31a` → `feat/fauna-que-fecha-a-cadeia-31b` | **`main` em `ce29250`**, worktree `.qoder/worktrees/pauta-31`. Escreveria `src/entities/wolf.gd`, `src/ai/`, `src/main.gd`, `src/audio/audio_director.gd` e o runner — os três primeiros são de escritor único e já reivindicados pela 20, pela 27 e pela 28, que é exatamente por que a folha corta a perna em duas e põe 31a **depois** da 20. A página **mora nesta árvore desde a união** (`842c607` + `33b1ad6`), então esta linha é link e registro de fila; o ref `docs/pauta-fauna-31` em `f0f7263` continua vivo com a numeração de furos **anterior** (`#196–#201`) e é por isso que a união publica o mapa novo abaixo, não o dela |
| 33 | `docs/pauta-vegetacao-modelada-33` (esta folha + o índice + a evidência das seis corridas e da sonda) → `feat/vegetacao-modelada-33` (o asset, o estado e o desenhador do §12) | **`main` em `9680fea`** (o fecho do pouso da 30b), na **árvore primária** — a primeira linha de `git worktree list` é a raiz `C:/Aetherfall` checkoutada nesta branch, sem worktree separado, porque é o `Rodar.bat` do dono que tem de mostrar o fruto. Write-set: `assets/vegetation/` (os onze `.glb` CC0 já instalados e rastreados com o `.import` ao lado — vieram de `models/_veg32/`, gitignored pela linha 21), `docs/vegetation-provenance.md` (novo), `THIRD_PARTY_LICENSES.md`, `src/rendering/vegetation_fx.gd` e `src/world/vegetation.gd`, mais o runner `tests/vegetation_world_test.gd`. **Não** encosta em `block_defs.gd` (`PLANT` segue sendo da 18), em `world_gen.gd` nem em `Channel.COUNT`/`FORMAT_VERSION`/`GEN_VERSION`: perna de **defeito/qualidade** sobre peça pousada, como a 19, a 29 e a 30b — por isso não pega elo novo na fila |
| 34 | `feat/flora-quebra-e-manchas-34` (a pauta é o commit 1 dela, com os três instrumentos arquivados em `docs/evidence/flora-manchas-34/`) | **`main` em `2cf1fbd`** (o fecho do pouso da 33), em **worktree separado** (`.qoder/worktrees/flora-34`) porque as pernas 35 (`vegetation_fx.gd`) e 36 (`water_surface.gd`) estão em voo e o corte de três escritores está registrado antes da linha. Write-set: `src/world/vegetation.gd` (manchas por área, rebrote com memória, `colher()` comprada, progresso contínuo de estágio publicado para a 35), `src/world/block_defs.gd` (`QUANTIA[id]` + ids de material vegetal ≥ 23 com linhas em `STEP_FAMILY`/`MATERIAL_FAMILY`), `src/entities/player.gd` (quebra de planta + quantia da tabela), `src/main.gd` (as linhas que o estado novo pede), `src/ui/hud.gd` **só se** o gate pedir, e `tests/vegetation_world_test.gd` (censo 39 → 39+N). **Não** encosta em `src/rendering/vegetation_fx.gd` (é da 35), em `water_surface.gd` (da 36), em `src/entities/wolf.gd` (intocado pelas três) nem em `Channel.COUNT`/`FORMAT_VERSION`/`GEN_VERSION` — o `BlockDefs.COUNT` sobe e o mundo não muda, então os hashes publicados não se movem por esta perna. Perna de **qualidade sobre peça pousada** — nenhuma posição de fila se move; os merges são serializados (34 → 35 → 36) e cada um re-rome o gate |

**As duas propostas cabeem na mesma fila, e nenhuma delas é decisão.** Lidas juntas — o que a
união das árvores fez —, 30 pede o elo **30** entre a 27 e a 18 (§9 da própria folha) e 31 pede
**31a** entre a 20 e a 28, **31b** depois da 28 e da 30 (§8 da folha dela): a ordem unificada
**22 (4b→5) → 27 → 30 → 18 → 20 → 31a → 28 → 31b → 13** não contraria dependência nenhuma das
duas, e continua **proposta** — mover fila é palavra do dono, em [`AGENTS.md`](../../AGENTS.md)
**antes** de qualquer linha de `src/` (mandato 4); o que esta tabela registra é dossiê e write-set.

A ordem 09 → 10 → 15 → 14 → 11 → 19 → 16 ✅ → 12 ✅ → 23 ✅ → 17 ✅ → 24 ✅ → 26 ✅ → 29 ✅ → 22 → 27 → 18 → 20 → 28 → 13 — a 16 cumprida em `9b2c65a` e
`bb13752`, a 12 em `fa94cb5`, a 23 em `05e8917`, a 17 em `95d519a`, a 24 no merge `7b8924f`, a 26 no merge `6f63a18`, a 29 no merge `a9d6c62` (a metade visual do pedido de 2026-11-25, portada da fila em worktree e pouso autorizado pelo dono), e a fila viva de hoje (**22 (Fase 4b → Fase 5) → 27 → 18 → 20 → 28 → 13**) ter a 22 na frente não é preferência: são as exceções de
serialização registradas **antes** do código em [`AGENTS.md`](../../AGENTS.md), "Escopo autorizado agora",
e reafirmada em
[`docs/melhorias-status.md`](../melhorias-status.md#em-andamento). O encadeamento é de dados, não de
cerimônia: cor depende de bioma, cercar depende de quem mais existe na matilha, a convivência reusa as
folhas que a alcateia reorganizou e entrega à 11 o ponto de spawn, acasalamento depende de dois adultos
próximos, o pulo de degrau entra depois da 11 porque é o único item da lista que é defeito do jogo que já
roda — nada depende dele e ele não espera por nada —, as tocas dependem do censo que a 11 variabilizou,
cavar entra depois da 16 porque as duas escrevem `src/main.gd` e é a 16 quem decide onde os lares ficam —
e a pauta da 12, re-escrita em 2026-11-22 contra a árvore da 19, diz que cavar **não** abre folha nova na
`Selector` nem assina `block_changed`: é o terceiro ramo do mesmo `if` de bloqueio, então a gravidade de
blocos continua sendo a **primeira** consumidora do sinal, não a segunda, o crescimento é o segundo
comprador da fila que a gravidade escreveu, o oráculo nativo entra no meio porque é transversal — escreve
`src/ai/` e `native/`, não `block_defs.gd` — e a mente autônoma e o ecossistema entram depois dele e da 18 porque
as três escrevem [`src/world/block_defs.gd`](../../src/world/block_defs.gd) e os ids baixos já foram gastos
— a 17 gasta o 18, a 18 gasta o 17, e drop de criatura só entra a partir do 23, na tabela que as duas
acabaram de renumberar — e antes da 13 porque genealogia sobre **uma única** espécie escreveria o que a 20
acaba de criar, e a árvore genealógica depende de nascimento por causa interna — e a 15 entra no meio porque
é o caminho do `Rodar.bat`, não do código da matilha. Além disso,
deixar uma mudança de `Channel.COUNT` no meio da fila custaria re-mediar as
pernas anteriores, porque o número entra no hash do journal. Duas branches abertas tocando
`wolf.gd`/`main.gd` ao mesmo tempo é exatamente o incidente do dossiê 03, que apagou uma versão já
conferida.

Nenhuma branch nasce de outra branch de trabalho, e nenhuma fecha gate de fase por si: o gate é
do dono, com comando + critério + doc.

## Como ler um dossiê

Todos seguem a mesma espinha: premissa nomeada (uma frase falsificável) → estado real do código
com `arquivo:linha` → o que a peça exige → gate em headless com comando que **já existe** → custo
pelas quatro perguntas do contrato → o que NÃO fazer → commits atômicos (um assunto, uma corrida) →
citações que não conferem.

## Verificação destas vinte e seis páginas

```sh
python .tools/verify_plan_cites.py docs/planos/01-estado-inicial-e-ordem-autoritativa.md
python .tools/verify_plan_ids.py   docs/planos/01-estado-inicial-e-ordem-autoritativa.md
```

**Medida desta rodada (as dezoito páginas, `main` em `8ac761d` + o dossiê 19 e esta página índice):**
**1 067 citações conferidas nos dezoito dossiês, 0 números fora do arquivo** — as quinze antigas somam
**935** (64 · 50 · 24 · 75 · 68 · 34 · 51 · 55 · 39 · 77 · 57 · 53 · 106 · 68 · 114), mais **54** da 17,
**50** da 18 e **28** da 19. Com esta página índice no corpus, o diretório inteiro dá **1 081** e continuam
**8** as referências a arquivos que não existem, todas peças já declaradas inexistentes
(`src/core/sim/tick_clock.gd`, `docs/engine/simclock.md`, `tests/wolf_multiseed_census_test.gd`) — a página
19 não acrescenta nenhuma. No `verify_plan_ids.py` a 19 devolve **39** identificadores em backticks, dos
quais **8** não existem em `src/` nem em `tests/`: **6** nomes de checagem proposta
(`degrau_de_um_bloco_lobo_sobe`, `degrau_de_um_bloco_jogador_sobe_sem_tecla`, `penhasico_nao_gasta_salto`,
`agachado_nao_e_arremessado`, `predicado_degrau_recusa_teto_baixo`, `pulo_nao_custou_passo_de_ninguem`), **1**
de predicado que o §3 do dossiê propõe e o §2 diz que ainda não está no código (`can_step_over`) e **1** de
bloco que o doc 10 numera e o registro não tem (`SLAB`). Somando os três documentos que governam a casa
nesta árvore — [`AGENTS.md`](../../AGENTS.md), [`README.md`](../../README.md) e
[`docs/melhorias-status.md`](../melhorias-status.md) — são **113 · 0 · 416 = 529 números, 0 fora do
arquivo**, elo a elo iguais aos da rodada 17/18 medida abaixo: esta página e o contrato ganharam prosa, não
citações numeradas novas. Nada dos parágrafos abaixo é reescrito por cima desta medida: eles dizem o que foi
medido na rodada em que foram escritos, e é essa a regra da casa.

**Medida desta rodada (o fecho da perna 11, `main` em `5b519f8` mais a prosa do fecho):**
**1 106 citações conferidas nos dezoito dossiês, 0 números fora do arquivo** — as quinze antigas somam
**973** (71 · 50 · 25 · 75 · 70 · 34 · 51 · 55 · 39 · 77 · 80 · 53 · 110 · 68 · 115), mais **54** da
17, **50** da 18 e **29** da 19. Com esta página índice no corpus, o diretório inteiro dá **1 121**,
e as **9** referências a arquivos que não existem são **3** arquivos, todos peças já declaradas
inexistentes (`src/core/sim/tick_clock.gd`, `docs/engine/simclock.md`,
`tests/wolf_multiseed_census_test.gd`) — a página 11 não acrescenta nenhuma. O salto contra a medida
da rodada anterior (1 067 → 1 106, **+39**) se divide por commit, medido arquivo a arquivo contra
`8ac761d` e contra `0762b43^`: **+10** da rodada do auto-pulo (01, 03, 05, 13, 15 e 19) e **+29**
do (g) desta perna (05, 11 e 13), sendo o maior salto isolado o da própria página 11, de **57** para
**80**. Somando os três documentos que governam a casa — [`AGENTS.md`](../../AGENTS.md),
[`README.md`](../../README.md) e [`docs/melhorias-status.md`](../melhorias-status.md) — são
**114 · 0 · 466 = 580 números, 0 fora do arquivo**: o contrato foi de 113 para 114 e o status de
416 para 466, dos quais **9** são a rodada que este fecho acrescenta ao fim do status; o `README.md`
da raiz segue em **0** porque cita por seção, não por linha. No `verify_plan_ids.py` a 11 devolve
**69** identificadores em backticks, dos quais **7** não existem em `src/` nem em `tests/`: **6**
SHAs (`a8967e0`, `c1ea3f9`, `e7a5fe7`, `f33c1d4`, `fe2fb6d`, `ff347d2`) e **1** nome de classe do
motor (`AudioStreamPlaybackOggVorbis`, o playback de Ogg que o `--verbose` nomeia no vazamento do
quit). O instrumento de âncoras ([`tools/check_doc_anchors.py`](../../tools/check_doc_anchors.py))
confere **1 963** ponteiros, **144** rótulos e **1 941** links relativos no corpus de **35**
arquivos e devolve **casos objetivos: 0**.

**O pin saiu do clone limpo e desceu para a `main` do fecho.** O clone mediu `4b858c2`, o merge
`--no-ff` do código da perna; o fecho documentado virou a `main` `5b519f8`, e o `README.md` re-pinado
passou a apontar para lá. Os dois merges devolvem os **mesmos** objetos de `src` e `tests`
(`30873d664a9577bcd3e709046cc708923456c372` e `975eac5a471dc1e064441474ef6e13866076d34f`), porque
o fecho trouxe `.md` e `.log` e nenhum `.gd` — a corrida do clone limpo e a corrida do pin são a
mesma corrida. A `main` do fecho re-rodada na própria árvore deu suíte **252 / 0 / 43,0 s**, runner
**225 / 0 / 15,348 s** e journal **128 / 0 / 5,769 s**, exit 0 e zero `SCRIPT ERROR` nas duas
correntes; os logs estão em
[`docs/evidence/acasalamento-censo-11/readback.md`](../evidence/acasalamento-censo-11/readback.md).
A contagem acima não muda por causa desse registro: os números que ele acrescenta são SHAs e
nomes de arquivo sem extensão, que nenhum dos três instrumentos conta como citação.

**O que esta folha deixou como débito e a re-derivação de 2026-12-01 pagou:** a coluna "Linha da
fila" da primeira tabela carregava a numeração do dia em que cada dossiê foi escrito, e re-ancorá-la
era a perna de docs registrada no furo #14. Aberta contra a árvore de trabalho: `## Falta` está em
`:756`, o item 1 em `:760`, o 5 em `:786`, o 10 em `:836-851`, o 15 em `:963`; as doze células de
`Falta` e as sete de P0/P1 foram conferidas alvo a alvo, e a da 11 é `:836-851` — `:364-371` é
prosa da alcateia nas duas árvores. O número do dia fica como registro: a folha publicava `:494` e
`:560`, o alvo era `:710` e `:716`, e contra o `HEAD` daquela passada já eram `:690` e `:696` —
**cento e noventa e seis** e **cento e trinta e seis** linhas adiantados, podres antes de ela existir.
A numeração da fila continua mantida de propósito, e o status diz isso na linha do item 1
([`docs/melhorias-status.md:762`](../melhorias-status.md#L762)). Nada disso a gateira vê: um
ponteiro nu (`:710`, `Falta 10 :836-851`) não tem o arquivo no rótulo, e o varredor nem o parseia
— é a classe do **#28**, com o **#190** nomeando a árvore de referência que este corpus usa. Vale
a regra de não transladar número de registro alheio: os `arquivo:NNN` das outras páginas valem na
árvore em que foram lidos, e é o nome dela que os acompanha.

**Medida desta rodada (o dossiê 16 escrito antes da branch; `main` em `e0450a3` mais a página nova,
esta página índice e as quatro prosas de pauta):** **1 200 citações conferidas nos dezenove dossiês, 0 números
fora do arquivo.** As dezoito páginas medidas na rodada anterior estão **elo a elo idênticas** —
71 · 50 · 25 · 75 · 70 · 34 · 51 · 55 · 39 · 77 · 80 · 53 · 110 · 68 · 115 · 54 · 50 · 29 = **1 106** —
e a diferença inteira do corpus é o elo novo: **94** citações da página 16. Com esta página índice no
corpus o diretório dá **1 215** (1 106 + 94 + os mesmos **15** desta página índice), e as **9** referências a
arquivos que não existem continuam sendo **3** arquivos, todos peças já declaradas inexistentes
(`src/core/sim/tick_clock.gd`, `docs/engine/simclock.md`, `tests/wolf_multiseed_census_test.gd`) — a 16
não acrescenta nenhuma. No `verify_plan_ids.py` a 16 devolve **88** identificadores em backticks, dos
quais **22** não existem em `src/` nem em `tests/`: **10** nomes de checagem proposta
(`tocas_distintas_no_boot`, `nenhum_lobo_le_de_outra_toca`, `esgotamento_de_lares_forcado`, …), **8**
peças/constantes/chaves que o §3 e o §3.5 do dossiê propõem (`DEN_COUNT`, `DEN_MIN_DIST`, `DEN_RANGE`,
`den_components`, `den_min_dist`, `home_of`, `pack_id` e o prefixo `DEN_`), `PLANT` (o bloco que o doc 10
numera e a perna 18 é quem gasta), **2** nomes de arquivo real que a gateira lê como identificador
(`fp_viewmodel`, `player_avatar`) e **1** SHA (`e0450a3`, a ponta em que a página foi escrita). Somando os
três documentos que governam a casa nesta árvore — [`AGENTS.md`](../../AGENTS.md),
[`README.md`](../../README.md) e [`docs/melhorias-status.md`](../melhorias-status.md) — são
**123 · 0 · 478 = 601 números, 0 fora do arquivo**: o contrato foi de 114 para **123** — os nove
ponteiros do registro de 2026-11-22 são sete URLs do `main.gd` (`:469`, `:501-505`, `:541`, `:545`,
`:559-560`, `:639`, `:640`) mais os dois rótulos numerados `main.gd:524` e `main.gd:600` — e o status foi
de 466 para **478** (**4** do furo #21 e **8** da rodada nova; o dono fixado do furo #18 não acrescenta
número nenhum), e o `README.md` da raiz segue em **0** porque cita por seção, não por linha. O
instrumento de âncoras
([`tools/check_doc_anchors.py`](../../tools/check_doc_anchors.py)) confere **2 083** ponteiros, **144**
rótulos e **2 068** links relativos em **36** arquivos e devolve **casos objetivos: 0** — mas esta rodada
teve de re-derivar **um** ponteiro para chegar lá: a linha de geometria do dossiê 03 media os 196.608
bytes na linha **1 529** deste status, e as duas inserções desta passada (o dono fixado do furo #18 e o
furo #21, **+24** linhas) deslocaram aquele conteúdo para a linha **1 553**; é para lá que a página
aponta hoje, e o instrumento foi o que disse. Nada dos parágrafos abaixo é reescrito por cima desta
medida: eles dizem o que foi medido na rodada em que foram escritos, e é essa a regra da casa.

**O que esta rodada não fecha, dito pelo índice:** nenhuma linha de `src/` nem de `tests/` foi escrita,
a branch `feat/tocas-da-alcateia-16` **não** abriu, e nenhuma das dez checagens do §5 existe. O contrato
publicado da suíte continua **252 / 0** na árvore do pin `5b519f8`; re-corrida nesta ponta deu
**252 / 0 / 42,4 s** na branch e **252 / 0 / 42,5 s** na `main` mergida `582aaef`, exit 0 e zero
`SCRIPT ERROR` nas duas, com `git diff HEAD --stat -- src tests` **vazio** contra o pin — o que muda aqui
é prosa, então as duas corridas servem para fechar o ciclo de trabalho (item 5 de "Ciclo de trabalho"),
não para publicar contagem nova.

**Medida desta rodada (a pauta 12 re-escrita contra a árvore de hoje; `main` em `e0450a3` mais a
página reescrita, esta página índice, a âncora do dossiê 17 e as prosas de pauta):** **1 286 citações
conferidas nos dezenove dossiês, 0 números fora do arquivo.** As dezoito páginas que não são a 12 estão
**elo a elo idênticas** à medida da rodada 16 — 71 · 50 · 25 · 75 · 70 · 34 · 51 · 55 · 39 · 77 · 80 · 110 ·
68 · 115 · 94 · 54 · 50 · 29 = **1 147** — e o elo que mudou é o da própria 12: de **53** para **139**,
**+86**, que é exatamente o salto do corpus (**1 200 → 1 286**). Com esta página índice no corpus o
diretório dá **1 301** (1 147 + 139 + os mesmos **15** daqui), e as **9** referências a arquivos que não
existem continuam sendo **3** arquivos, todos peças já declaradas inexistentes
(`src/core/sim/tick_clock.gd`, `docs/engine/simclock.md`, `tests/wolf_multiseed_census_test.gd`) — a
re-escrita não transformou nenhuma peça inexistente em fato. No `verify_plan_ids.py` a 12 devolve **84**
identificadores em backticks, dos quais **11** não existem em `src/` nem em `tests/`: **9** nomes de
checagem proposta do §5 e **2** campos que o §3.1 propõe (`_dig_accum`, `_dig_pos`) — nenhum
identificador de código existente foi citado em vão, e o único que a re-escrita citou torto foi o
rótulo `_drop`, que apontava para a linha de preenchimento da tabela em vez da declaração; hoje a página
cita o acessor real. Somando os três documentos que governam a casa nesta árvore —
[`AGENTS.md`](../../AGENTS.md), [`README.md`](../../README.md) e
[`docs/melhorias-status.md`](../melhorias-status.md) — são **142 · 0 · 525 = 667** números, **0** fora do
arquivo: o contrato foi de **123** para **142** (**+19**, o parágrafo de registro desta pauta) e o status
de **478** para **525** — **+22** pelas duas peças de furo (#22 e #23), pela nota do item 11 do "Falta" e
pela nota de "Em andamento", e **+25** pela seção "Rodada Docs 12", medida recortando o arquivo: sem a
seção ele dá **500**, com ela **525**. O `README.md` da raiz segue em **0** porque cita por seção, não por
linha. O instrumento de âncoras
([`tools/check_doc_anchors.py`](../../tools/check_doc_anchors.py)) confere nesta ponta **2 260** ponteiros,
**151** rótulos e **2 217** links relativos em **36** arquivos e devolve **casos objetivos: 0** — e o
único caso que a re-escrita abriu foi fechado na mesma passada: a âncora do dossiê 17 para o §9 da
página 12 media `:186-189` de um arquivo de **189** linhas; a página reescrita tem **390** e o mesmo §9
está hoje em `:384-390`, que é para onde a âncora aponta. Nenhum número deste parágrafo foi escrito
antes de o instrumento devolvê-lo nesta árvore.

**O que esta rodada não re-ancorou, e por quê (a segunda vez que isto se escreve):** a coluna "Linha da
fila" da primeira tabela continua com a numeração do dia em que cada dossiê foi escrito, e a célula da
12 continua dizendo `Falta 11 :372-380`. Re-ancorar essa coluna é a perna de docs que re-deriva o corpus
inteiro, registrada no furo #14, e não cabe numa pauta: transladá-la aqui mexeria em números que outras
páginas usam como registro de leitura.

**Medida desta rodada, re-tomada contra a árvore mergida (a pauta 20 escrita antes da branch, com a
`main` do pouso da 16 — `bb13752` — já dentro desta ponta pelo merge `16ece25`):** **1 527 citações
conferidas nos vinte dossiês, 0 números fora do arquivo.** As dezenove páginas que não são a 20 dão hoje
**1 336** e a 20 dá **191**. A lista elo a elo do registro anterior — 71 · 50 · 25 · 75 · 70 · 34 ·
51 · 55 · 39 · 77 · 80 · 139 · 110 · 68 · 115 · 94 · 54 · 50 · 29 = **1 286**, mais os **182** da própria
20, **1 468** no total — foi medida com a `main` em `99d1167` e deixou de valer **com o merge, não com
esta pauta**: `git diff --stat 99d1167 bb13752 -- docs/planos` devolve **20 arquivos, +659/−570**, porque
a perna 16 re-derivou ponteiros dentro de todas as páginas do diretório. Com esta página índice no corpus,
o diretório inteiro dá **1 548** (os 21 desta página, somados aos 1 527), e as referências a arquivos que não
existem são **11** sem o índice e **16** com ele, em **9** caminhos: cinco são artefatos gitignored de
`.tools/` (`clean_suite.log`, `af-clean-suite.log`, `af-clean-suite2.log`, `shot_gallery.tscn` e o
`pauta20-suite.log` desta rodada — a régua corre numa árvore limpa, onde `.tools/` não existe) e os outros
quatro são peças que os dossiês **declaram** inexistentes (`src/core/sim/tick_clock.gd`,
`docs/engine/simclock.md`, `tests/wolf_multiseed_census_test.gd` e `src/ai/reach.gd`, que a página 20
escreve como o Braço B **rejeitado**). Nenhuma delas virou fato nesta rodada. No
`verify_plan_ids.py` a 20 devolve **137** identificadores
em backticks, dos quais **45** não existem em `src/` nem em `tests/`: os **18** nomes de checagem proposta do
§5 (`alcance_calcula_altura`, `arvore_por_arquetype`, `lobo_morto_dropa_carne`, `especie_decide_numero`,
`desistencia_vira_crenca`, `passaro_pousa_em_copa`, …), as **14** peças/constantes/campos/blocos que o §3
propõe e o §2 diz por escrito que ainda não estão no código (`SpeciesDef`, `DropItem`, `EchoLedger`,
`SPECIES`, `BIRD_CAP`, `MEAT`, `FEATHER`, `FEATHER_COLOR`, `HEAD_WOLF`, `HEAD_CHICKEN`, `HEAD_DUCK`,
`_reach_tries`, `NavigationAgent` — classe do motor que nenhuma linha deste repositório usa — e `PLANT`, o
bloco que o doc 10 numera e a perna 18 gasta), as **12** palavras de domínio lidas com grep zero em `src/`
(`species`, `archetype`, `animals`, `habitat`, `drops`, `carne`, `feather`, `trophy`, `raio_fuga`,
`foge_de_humano`, `tentativas_ate_desistir`, `teto_por_arquetype`) e **um** que esta ponta acrescentou ao
re-derivar contra o pouso: `bb13752`, o SHA escrito em backticks — o instrumento não distingue hash de
identificador, e é ele a diferença entre os **134** da escrita e os **137** de agora. Nenhuma classe dessas é invenção de
fato: é o que a página declara comprar. Somando os três documentos que governam a casa nesta
árvore — [`AGENTS.md`](../../AGENTS.md), [`README.md`](../../README.md) e
[`docs/melhorias-status.md`](../melhorias-status.md) — a régua dá **173 · 3 · 620 = 796 números, 0 fora do
arquivo**; no mesmo recorte aplicado à base `bb13752`, **131 · 3 · 590 = 724**. O contrato subiu **+42**
(o registro de 2026-11-22 (3), que é a pauta desta rodada) e o status **+30** (o item 14 do "Falta", a nota
de "Em andamento" e os furos **#24** e **#25**); o `README.md` da raiz está em **3**, não em **0** como o
registro anterior escrevia, e as três são `#L` dentro de logs de evidência —
`docs/evidence/tocas-alcateia-16/head_suite.log#L357` (**255 / 0 / 48,0 s**),
`docs/evidence/tocas-alcateia-16/docs_rerun_suite.log#L357` (**255 / 0 / 47,7 s**) e
`docs/evidence/acasalamento-censo-11/merged_main_suite.log#L350` (**252 / 0 / 43,1 s**) — entradas do pouso
da 16 e da perna 11, nenhuma desta pauta. O instrumento de âncoras
([`tools/check_doc_anchors.py`](../../tools/check_doc_anchors.py)) conferiu naquela rodada **2 662** ponteiros,
**179** rótulos e **2 666** links relativos em **37** arquivos e devolveu **um** caso objetivo — os números
ficam como registro do dia em que a régua rodou, porque a régua não re-roda o passado. Rodada da folha
anterior — **44** arquivos, **5 010** ponteiros, **214** rótulos, **5 695** links relativos e
**casos objetivos: 0** na árvore `3faeb30` mais o trabalho não commitado daquela passada — e os quatro
números dela voltam a ser hipótese nesta árvore, porque o merge da 29 trouxe um dossiê novo para o
corpus e esta folha escreveu mais linhas em cima delas. A régua da ponta está no status, não aqui.
O que a re-leitura desta árvore devolve dos números que aquela folha punha no presente é a face medida do
**#28**: dos quatro, **três** não são mais o que a frase dizia. A linha **3406**, que ali estava branca,
hoje é prosa de outra corrida; a **2751**, apontada como o registro do passe de docs, caiu dentro de uma
linha de cache de rastros; a **2581**, que seria o rodapé do runner, está branca. Um dos quatro
sobreviveu por conteúdo e não por sorte: a **3138** continua sendo a entrada de uma corrida — abre com
"A linha do cenário estreito saiu assim, quatro corridas seguidas". Duas coisas do
instrumento valem escritas aqui: ele deriva a raiz do **próprio arquivo**, não do diretório atual, então
medir uma árvore exige rodar a cópia daquela árvore; e ele só acusa BRANCO quando **toda** a faixa está
em branco, o que deixa passar o ponteiro que caiu em linha cheia de outra frase — foi exatamente assim
que os três acima passaram verdes. O furo **#190** nomeia a árvore de referência; o **#191** é a
régua cortando o primeiro número de um intervalo e nunca o último. A testemunha do `_chk_labels.py`,
lida por conteúdo nesta árvore, mora em `docs/melhorias-status.md:3645`; a frase da ampliação de
2026-11-20 continua na linha **15** deste índice, e o parágrafo do `--no-ff` desceu para a **99**. O
grep que esta folha escrevia como **zero** ocorrências de `736` e `938` devolve **1** de cada, e os dois
são a própria frase que os conta — uma asserção que se inclui no conjunto que nega. Ou seja: o número do
registro estava em faixa, era branco de sentido, e a re-derivação teve de abrir o alvo folha a folha, não
somar deslocamento. Nenhum número daqui foi escrito antes de medido nesta árvore.

**O que esta rodada não fecha, dito pelo índice:** nenhuma linha de `src/` nem de `tests/` foi escrita, a
branch `feat/mobs-autonomos-e-ecossistema-20` **não** abriu, e nenhuma das dezoito checagens do §5 da
página 20 existe. O contrato publicado da suíte é hoje **255 / 0** e **240 / 0** no runner de reações, na árvore do pin
`9b2c65a`: a 16 pousou depois que este parágrafo foi escrito, e `git diff --name-only 5b519f8 HEAD -- src
tests` devolve **4 arquivos** — os que ela escreveu. O número vale **por identidade de árvore**, não por
re-corrida: `git diff --name-only bb13752 HEAD -- src tests` está **vazio**, então `src/` e `tests/` desta
ponta são byte a byte os do pin. A re-corrida serial desta branch, feita antes do pouso, deu
**252 / 0 / 42,3 s** (`.tools/pauta20-suite.log:350` — arquivo local, `.tools/` está no `.gitignore`) e
fica como registro daquele dia, não como contagem vigente.

**O que esta rodada não re-ancorou, e por quê (a terceira vez que isto se escreve):** a coluna "Linha da
fila" da primeira tabela continua com a numeração do dia em que cada dossiê foi escrito — a célula da 20 é
a única que aponta por **item** (`item 14 de `Falta``) em vez de por linha, e é assim de propósito: a
perna de docs que re-deriva o corpus inteiro está registrada no furo #14 e não cabe numa pauta.

**Medida da rodada 17/18 (as dezessete páginas, `main` em `86e63c4` + aqueles dois arquivos novos):**
**1 039 citações conferidas nos dezessete dossiês, 0 números fora do arquivo** — por página, na ordem da
tabela, 64 · 50 · 24 · 75 · 68 · 34 · 51 · 55 · 39 · 77 · 57 · 53 · 106 · 68 · 114 (as quinze antigas,
**935** somadas) mais **54** da página 17 e **50** da página 18. Com esta página índice no corpus, o
diretório inteiro dá **1 053** e continuam **8** as referências a arquivos que não existem, todas elas peças
declaradas como inexistentes (`src/core/sim/tick_clock.gd`, `docs/engine/simclock.md`,
`tests/wolf_multiseed_census_test.gd`) e nenhuma delas uma citação mal escrita: a gateira **não** conta
arquivo ausente como número conferido. As duas páginas novas não acrescentam nenhum arquivo ausente.
No `verify_plan_ids.py`, a 17 devolve **98** identificadores em backticks, dos quais **38** não existem em
`src/` nem em `tests/`, e a 18 devolve **68**, dos quais **16** não existem. Nas duas páginas a totalidade
dos ausentes é de checagem proposta (7 na 17 — `queda_move_a_celula`, `bloco_em_queda_nao_sobe`, … — e 8 na
18, `grama_precisa_de_vizinha`, `mato_nao_engole_o_clique`, …), de peça/API/chave que o dossiê propõe e o §2
diz expressamente que ainda não está no código (`BlockUpdateQueue`, `FallingBlock`, `FallingBlockSpawner`,
`DropItem`, `DropSpawner`, `is_supported`, `place_falling_block`, `has_gravity`, `_due`, `_landing_cell`,
`_shatter`, `overflow`, e do lado da 18 `substituivel`, `growth_queued`, `growth_converted`), de constante
prometida (`MAX_PER_TICK`, `MAX_FALL_TICKS`, `fall_class`, `breaks_a_fall`, `blocks_air`, `is_replaceable`,
`destructible`, `sofre_gravidade`; `GROW_PERIOD`, `GROW_CHANCE`, `GROW_MAX_PER_TICK`, `GROW_RECHECK`), ou de
bloco que o doc 10 numera e o registro não tem (`ANVIL`, `BEDROCK`, `GRAVEL`, `PLANT`, `POWDER_SNOW`,
`ROCK_LOOSE`, `SLAB`, `TORCH`, mais as duas saídas de pouso `FIX`/`SHATTER`). Nenhuma classe dessas é
invenção de fato: é o que as duas páginas declaram comprar. Somando os três documentos que governam a casa
nesta árvore — [`AGENTS.md`](../../AGENTS.md), [`README.md`](../../README.md) e
[`docs/melhorias-status.md`](../melhorias-status.md) — são **113 · 0 · 416 = 529 números, 0 fora do
arquivo** — 86 → 113 no contrato e 329 → 416 no status: os saltos são as pernas 11 e 14, que escreveram
rodadas novas nesses dois arquivos, mais os quatro números que esta rodada de docs acrescentou ao status.
O `README.md` da raiz segue em **0** porque cita por seção, não por linha. Nada dos parágrafos abaixo é
reescrito por cima desta medida: eles dizem o que foi
medido na rodada em que foram escritos, e é essa a regra da casa.

O primeiro confere se todo `arquivo:linha` citado existe e se o número cabe no arquivo: nas quinze
páginas são **895 citações conferidas, 0 números fora do arquivo** (61 · 47 · 25 · 73 · 67 · 33 · 44 ·
52 · 36 · 76 · 56 · 54 · 103 · 65 · 103, na ordem da tabela), e nesta página há mais **15** — **910** no
diretório inteiro. Os três que esta página ganhou desde a medida anterior são os ponteiros que o parágrafo
de re-derivação mais abaixo escreve para registrar o README de 649 a 662 linhas, e a régua conta a página
índice no momento em que ela é somada ao corpus. Pela
regra declarada ela continua fora das
quatro somas. As catorze páginas antigas re-medem aqui **792**, e o único elo que se moveu desde os
**790** da rodada passada é o dossiê 10: **74 → 76**, dois ponteiros que a própria nota de fechamento da
perna 10 escreveu naquela página ao realinhar as citações do `README.md`. Nada mais mudou elo a elo, e a
diferença inteira deste número é o elo novo — os 103 da página 15 — e por isso o **802** antigo fica
citado onde foi medido, e não reescrito por cima do número novo. Somando os
três documentos que governam a casa — [`AGENTS.md`](../../AGENTS.md),
[`README.md`](../../README.md) e [`docs/melhorias-status.md`](../melhorias-status.md) — são mais
**415 números (86 · 0 · 329), 0 fora do arquivo** — 85 → 86 no contrato e 245 → 329 no status, e os dois
saltos são a perna 10, que re-deriveu citações do próprio `AGENTS.md` (`2e8863e`) e escreveu a sua rodada
no fim do status; a extensão 15 não acrescenta nenhuma citação numerada ao contrato. A conta anterior desta
página — 622 · 629 no
diretório e 261 (72 · 0 · 189) no trio — media **doze** páginas e deixava a página 07 em 39: os cinco
números que ela cita em `.tools/af-clean-suite*.log` só são conferidos onde `.tools/` existe, porque a
gateira **não conta** citação de arquivo ausente. Aqui `.tools/` está no `.gitignore` e está na árvore,
então 44 é o que o comando devolve; numa árvore sem os logs dos runs o mesmo comando devolve 39, e essa
é a diferença, não um erro de corpo. Os números acima são re-medidos por comando nesta árvore, com
`src/` e `tests/` na `main` em `b779cee` — o código da perna 10 já dentro — e os documentos desta rodada
por cima; não são herdados do texto. As únicas ausências que a gateira devolve são peças declaradas como
inexistentes: `src/core/sim/tick_clock.gd` (caminho que
[`docs/design/06:33`](../design/06-godot-architecture.md#L33) ainda cita), `docs/engine/simclock.md`
(entrega de P0 que ainda não existe), `tests/wolf_multiseed_census_test.gd` (o runner que o dossiê 02
propõe), `src/ai/llm_server_host.gd` e `tests/llm_server_boot_probe.tscn` (o dono de processo e a cena
de prova que o dossiê 15 propõe).

O que a gateira **não** confere é o conteúdo da linha apontada, e isso já tem nome:
[`docs/melhorias-status.md`, furo #14](../melhorias-status.md#furos-descobertos) mede as referências
numeradas que os dossiês fazem a linhas deste status e do `AGENTS.md`, e mostra que parte delas saiu
do lugar por causa das inserções de cada rodada (+31 no status, +21 no contrato na rodada que abriu os
dossiês 09 a 12) — caem em faixa, portanto invisíveis para o verificador. Re-contado nesta rodada com
**uma regra única**, declarada aqui porque as três contas antigas desta página usavam três regras:
 contam-se os **catorze dossiês** (esta página índice fica fora, porque cita os ponteiros alheios para
descrevê-los) e cada link `[rótulo](alvo)` vale **uma** referência, não duas. Sob essa regra são
**59** referências numeradas a `docs/melhorias-status.md`, **8** a `AGENTS.md` e **6** ao `README.md` da
raiz — **73** ao todo; mais **5** ao `docs/design/README.md`, que é a legenda e não um dos três que
governam a casa. **A página 15 não entra nessas quatro somas**, e a razão é de forma, não de valor: ao
contrário das catorze antigas, ela aponta para os governantes por âncora de linha — contados link a
link são 15 ao `AGENTS.md`, 7 ao `README.md` da raiz, 4 ao status e 1 à legenda — e cada um foi lido por
conteúdo ao ser escrito, que é o que o §12 do dossiê registra. Recolher os quinze sob uma só regra é a
perna separada declarada abaixo, não este parágrafo. Re-contadas por script nesta ponta, as quatro somas
das catorze páginas são **59 · 8 · 6 · 5**, elo a elo iguais às mesmas catorze medidas em `4ac5838` — a
perna 10 não mexeu em nenhuma delas. O **59** do status é o próprio número publicado acima: sobre as
catorze a régua declarada e a régua de script coincidem, e o **60** só aparece quando esta página entra no
corpus, que é exatamente o que a frase seguinte mede. A conta
publicada antes — **60 · 8 · 6 = 74** — não
se reproduce por regra nenhuma:
somando esta página ao corpus o status dá 60, mas aí o `README.md` da raiz dá 9 (collapsed) ou 12
(sem colapsar), nunca 6; sobre os doze dossiês antigos dá 59 · 8 · 3 = 70. As duas páginas novas não
adicionam nada ao status nem ao contrato (linkam-nos por nome), mas adicionam **3** ao `README.md` da
raiz: `13` aponta `:192` e `:197` e `14` aponta `:192`. Conferindo conteúdo contra a `main` em `eb6ec8d`,
quatro ponteiros estavam errados e **foram corrigidos na própria página**: `12:63` dizia
`docs/melhorias-status.md:78-78` (prosa da seção anterior; o par geração/malharia está em `:83`) e
`README.md:533` (linha de lista do Éter; os ~4,3 s de malharia dos 64 chunks estão em `:548` naquela
numeração e em `:720` na de `3faeb30` — a árvore de trabalho re-escreve a linha com 6,50–6,58 s), e `07:67`
e `07:137` apontavam `README.md:505-512` e `:507` — que é a seção do oráculo local — para a queda de
~16 s para ~7,5 s com a cópia linear, que está em `:546-553` (hoje `:720-725`). Cada número de README desta frase é da
numeração de `eb6ec8d`, que tem **649** linhas, e entre ela e esta ponta o arquivo mudou duas vezes —
`7cc79ce` (+14/−1, ou seja **649 → 662**) e `8cb10e7` (+11/−11, reescreve sem mover a contagem) — as
duas notas de fechamento da perna 10. Mapeado por bloco igual contra os **662** daquela ponta, o mesmo
caía em `:546`, `:561`, `:518-525`, `:520` e `:559-566`, nesta ordem, e era para lá que apontavam `12:62`,
`07:67` e `07:137`, re-derivadas no próprio `7cc79ce`. Relida nesta árvore (README **827**), a conferência
acha os sites em `12:122`, `07:70` e `07:182-186`, com o par do boot em `:720-721`. Restam **69** referências
a estes três arquivos sem conferência de conteúdo, e nenhuma delas deve ser lida como conferida. A perna de
docs que re-derive as 69 pelo conteúdo continua aberta, registrada no furo. Este re-contado mora
aqui, e não dentro do furo #14, por um motivo que é o próprio furo: escrever no meio do status empurra
tudo abaixo da linha inserida, e as referências `:1064` e `:1066` que a página 07 já faz sairiam do lugar
por minha mão — re-derivar o corpus inteiro é uma perna, e ela roda **agora que a 10 pousou** (código
`0c38489`, `main` publicada `b779cee`), porque cada
merge desta fila move outra vez os números de `wolf.gd` e `main.gd`.
O segundo script confere
identificador: todo nome em backticks que não existe em `src/` ou `tests/` é ou nome de
checagem/peça nova declarada como tal, ou invenção registrada no próprio arquivo, ou um SHA de commit
(`a8967e0`, `ff347d2`, `eb6ec8d`), que a gateira lê como identificador e não há motivo para existir em
código. Nas três páginas novas (13, 14 e 15) todos os ausentes são da primeira ou da terceira classe:
checagens propostas, peças propostas (`FamilyTree`, `PackState`, `SAFE_SPAWN_DIST`, `ModelPackFetcher`,
`oracle_cache`) e commits. A página 15 acrescenta ainda nomes de API do **motor**, não deste repositório
(`create_process`, `is_process_running`, `get_process_exit_code`) e nomes de estado e de chave de log que
o dossiê propõe (`carregando`, `reusado`, `estrangeiro`, `ms_ate_200`, `requisicoes_emitidas`,
`retentativas`) — os três primeiros corrigem nomes que vieram do briefing como sendo Godot 3, registrados em
**15 §12** — e um nome da **PowerShell**: `throw`, palavra-chave do script
[`tools/run_mind_server.ps1`](../../tools/run_mind_server.ps1), que a gateira lê como identificador porque
ela só conhece `src/` e `tests/`. Re-contada nesta ponta, a página 15 dá **49** identificadores em backticks,
dos quais **23** não existem em `src/` nem em `tests/`: **10** nomes de checagem proposta, **3** de API do
motor, **3** de estado e **3** de chave de log propostos, **2** de peça proposta (`ModelPackFetcher`,
`oracle_cache`), **1** SHA (`b779cee`, o registro da ordem) e `throw`. As duas gateiras
moram em `.tools/`, que está no `.gitignore` — o mesmo que já se diz dos logs e do harness de
capturas: quem for conferir por clone limpo precisa recriá-los, e os números acima valem para a
árvore de trabalho que os tem.

**Medida desta rodada (as pautas 27 e 28 escritas, e a 20 re-derivada; `main` em `7d44230` — o pouso da
24 — mais três arquivos modificados/criados nesta árvore de trabalho, nenhum commit).** Corpus explícito,
como a casa exige: `git ls-files '*.md'` menos `docs/evidence/` e `THIRD_PARTY`, **mais** as duas folhas
novas ainda não rastreadas — **43** arquivos. Na árvore de trabalho, com o corpus assim montado:

- `tools/check_doc_anchors.py`: **43** arquivos · **4 440** ponteiros · **216** rótulos · **5 050** links
  e **71** casos objetivos. Contra a régua do pouso da 24 (**41 · 3 548 · 215 · 4 240 · 74**) são
  **+2** arquivos, **+892** ponteiros, **+1** rótulo e **−3** casos — e os três casos a menos são
  exatamente os três ponteiros da página 20 que apontavam para a linha 1 041 de `src/main.gd`, hoje branca:
  a re-derivação da
  escada de fauna os reescreveu contra o corpo atual
  ([`main.gd:1128-1133`](../../src/main.gd#L1128-L1133)). Corridas isoladas, para constar: a página 20 sozinha
  dá **497** ponteiros e **0** casos; as duas folhas novas juntas dão **513** e **0**.
- `tools/verify_plan_cites.py`: **4 170** citações com número conferidas, **50** referências a arquivos que
  não existem nesta árvore e **0** números fora do arquivo. Os cinco acima dos **45** do pouso da 24 têm nome
  e classe: `src/entities/bear.gd` quatro vezes — a 28 declara a peça como inexistente (é ela quem a escreve),
  o índice a cita ao contar os ausentes, e o contrato e o status também — e
  `docs/planos/26-agua-viva-rio-e-escoamento.md` (a 26 tem página **na branch dela**, não nesta árvore — é o
  motivo de a 26 não ser linkável na tabela acima). Nenhum dos cinco é âncora de algo que a página diz já
  existir.
- `tools/verify_plan_ids.py`: a 20 dá **230** identificadores com **60** ausentes, a 27 **76** com **16**, a
  28 **197** com **45**. Os **121** ausentes das duas folhas novas foram conferidos um a um e caem todos nas
  classes que a gateira já tolera: nome de checagem proposta (`caverna_adotada_nao_cavada`,
  `lar_nao_nasce_sobre_copa`), peça proposta (`SpeciesDef`, `BEAR_CAP`, `HEAD_BEAR`, `DEN_MOUTH_CAP`), chave
  de saída proposta (`gelado_por_altura`, `fora_de_habitat`, `esper_max_frames`), SHA de commit (`fa94cb5`,
  `bb13752`) e termo de design de outro documento (`EchoLedger`, `HotSet`, `CounterProfile`, `[TARGET]` do
  doc 05). Uma emenda saiu desta conferência, e é do tipo que a gateira não vê: a 20 escrevia "o dossiê 18
  **já escreveu** para o `PLANT`" — `PLANT` não está em
  [`block_defs.gd:10-24`](../../src/world/block_defs.gd#L10-L24) (a 18 ainda não pousou), então a frase foi
  reescrita para dizer **qual** dossiê escreveu e **onde** o id ainda não existe.

**O que esta rodada não fecha, dito pelo índice:** nenhuma linha de `src/` nem de `tests/` foi escrita,
nenhuma branch foi aberta, nenhum gate de fase se moveu, e as duas pautas novas continuam **antes** do
código — o registro está em [`AGENTS.md`](../../AGENTS.md), "Extensão de 2026-11-26". O índice de furos
ganha **#75–#77** e **#80** (27), **#79** (20) e **#81–#83** (28), com **#78** deixado de folga porque a
varredura sobre `for-each-ref` mostrou **#72** tomado pela 22 em voo — a mesma régua que a 27 acabou de
registrar como débito e que já evitou a terceira colisão da casa.

## Invenções de briefing registradas pelos arquivos

Os prompts que geraram estes dossiês trouxeram âncoras falsas, e o código as refutou. Nada delas
entrou como fato; estão documentadas nos arquivos que as receberam:

- meia-vida "morta", "11,33% por passada", "4,8 s efetivos", `TrailReader`, `_sample_trail`,
  `_sighting_cache_cap`, `_sighting_cache_ttl`, `_scan_interval`, `DECAY_PER_SEC`, `SOURCE_RATE`,
  `SATURATION`, `imprint(channel, cell, amount)`, "três dicionários paralelos em
  `tests/aether_reactions_test.gd:88-150`", pesos WORK/BLOOD/FEAR em `src/ai/utility_scorer.gd` e
  `audio_director.gd:314` como posição de playback → **03 §9**;
- `worst_sim_us` (o nome real é `_sim_worst_us`, `tests/aether_reactions_test.gd:191`) → **03 §5**;
- deslocamento de +1 nas constantes de `src/main.gd` citadas por `AGENTS.md` → **07 §8** (relidas
  nesta ponta: difusão `:27`, malha `:28`, visão `:29`, cadáveres `:31`; `WOLF_COUNT`
  continua `:9` — os números `:12/:13/:14/:16` eram da árvore daquela leitura);
- `src/session/`, `wolf_roster.gd`, `scene_readiness.gd` como peças esperadas → **01, "Estado real"**
  (nenhum desses nomes existe em `src/` nem em `docs/design/`);
- linhas 27-28 da tabela do prompt master (reais: `:29` e `:30`) e `MemoryGate` como código → **08 §8**;
- premissa dos dossiês da ampliação: "`EXPECTED_CHECKS` está na linha 16 do runner, com 109,
  e a suíte em 236 checagens" → conferido na época: era a linha 17, com **119**, e a suíte
  **237 / 0 falhas / 35,5 s** (pino hoje em `README.md:223`); na ponta daquele lote o censo travado é a
  linha 20 de `tests/aether_reactions_test.gd`, com **150**. O blackboard é um só → **14 §2**;
- "todo ser vivo" como escada já implementada: `src/entities/` tem **uma** espécie animal, **nenhum**
  NPC e o jogador sem `Mind` nem `identity` (grep devolve zero ocorrências dos dois nomes em
  `player.gd`), então os três degraus acima do lobo ficam `[TARGET]`, com zero código → **13 §1, §3.4**;
- `OS.kill_process` e `OS.is_process_valid` como API de processo, `--watch-file` como flag do
  `llama-server` e `--timeout` como saída por ociosidade, tudo vindo como premissa do dossiê 15 →
  **15 §0, §4.3 e §12**: no motor pinado os nomes são `OS.kill`, `OS.is_process_running` e
  `OS.get_process_exit_code` (os dois nomes do briefing são Godot 3 e dão zero ocorrências no `.exe`),
  `--watch-file` não existe no b12499 e `--timeout` é timeout de socket do servidor, default 3600 s —
  ou seja, o servidor **não** morre junto com o jogo por conta própria, que é o motivo de o ciclo de
  vida do §4.3 existir.
- `GRAVEL` como bloco que cai, `BlockUpdateQueue` e `FallingBlock` como peças já existentes a
  serem "ligadas", `Landing.SHATTER` como item no chão, "processar no tick com orçamento" lido como
  `MESH_BUDGET`, e a geometria `Y_MIN = -64` / `SEA_LEVEL = 64` do doc 10 como o mundo de hoje →
  **17 §6 e §9**: `GRAVEL` é o id 10 reservado e não está no registro, as três peças dão zero
  ocorrências em `src/` e `tests/`, não existe entidade de item no chão, os dois tetos são de
  subsistemas diferentes, e o código tem `CHUNK_SIZE_Y = 64` com `SEA_LEVEL = 26`;
- "a física de blocos do doc 10 cobre crescimento de grama" e "o mato decorativo é só um bloco
  novo": o grep de espalhamento no doc devolve **zero** ocorrências, e o `_try_place` recusa
  qualquer célula que não seja `AIR`/`WATER` → **18 §2, §3.5 e §9**: a regra A é escrita aqui pela
  primeira vez (por isso `[TARGET]`), e sem o campo `substituivel` lido pela colocação o mato é um
  obstáculo invisível que come o clique do jogador. "Dropa pouco" também não tem como ser dito:
  não existe item de semente nem quantidade fracionária no drop.
- "os mobs/npcs tem que saber pular os blocos, pois ficam bugados": em `src/entities/` existe **uma**
  espécie animal e **nenhum** NPC, e a causa não é o pathfinding — são três alturas que não fecham
  (§2): `step_up` 0,62 m e ápice do impulso do lobo 0,563 m contra uma célula de **1,00 m**, e o
  `blocked_horizontal` do jogador sem nenhum leitor em `src/`. "Auto pular o bloco" também não é
  "aumentar o step-up": a formulação mais curta teletransporta o corpo e mata a animação de voo
  → **19 §2, §3.4 e §9**.
- "água com refração e reflexão, caústicas quando o sol está alto": lido contra a árvore, não há **um
  shader** nem **uma partícula** no repositório (os dois greps devolvem vazio), o sol é **parado** em
  `rotation_degrees (-42, 55, 0)` e não existe variável de clima — então "quando o sol está alto" é uma
  constante, não uma condição, e a Fase 2 (chuva) não tem dono de estado onde se pendurar. E o canal que
  a refração pedia já estava lá e jogado fora: o `COLOR` dos vértices de água sai com o `FACE_TINT` da
  face e `_mat_water` nunca liga `vertex_color_use_as_albedo` → **23 §2, §3.3 e §3.9**, com o número no
  **furo #43**.

As imprecisões reais achadas em `AGENTS.md` nesta rodada foram corrigidas no próprio contrato, uma por
uma, depois de lidas as duas pontas — e os números desta frase são **registro das rodadas que os
escreveram, não ponteiros vivos**: hoje `src/entities/player.gd` tem `_mine_target()` em `:677`,
`_try_place()` em `:693` e os dois `world.set_block` em `:685` e `:711`, e quem quiser o ponteiro da
árvore atual lê o contrato. Naquele fecho: `player.gd:659`/`:675` eram os cabeçalhos de
`_mine_target()` e `_try_place()`, e o `world.set_block` que escreve no mundo estava em
`:667`/`:693`; o `_on_acted` que
imprime WORK saiu de `main.gd:359-364` para `:337-342` quando o viés de imprint entrou; o teto do load
que pareia por índice é `main.gd:518`, não `:470`; as três promessas da lavra estão em
`tests/smoke_test.gd2267-2275`, não `:1475-1485`; e a conta do "objeto deus" passa a estar pinada na
revisão medida — **510 linhas em `src/main.gd` na `main` em `eb6ec8d`** — porque a perna 10 em curso vai
mover esse número, e um número sem pino é exatamente o que estes furos cobram. Nada disso muda
mandato: é deriva de linha.

**Depois do pouso desta pauta.** Os números do bloco "Medida desta rodada" acima são os da árvore limpa da
branch. O registro da `main` mergida, no fim de `docs/melhorias-status.md`, publica
a mesma régua corrida na árvore do merge — **1 341 · 191 · 1 532 · 1 554** com **11** ausências e âncoras com
**0** casos objetivos — e nomeia o motivo da diferença: os artefatos de `.tools/` existem numa árvore e não
na outra. Nenhum dossiê mudou com isso.
