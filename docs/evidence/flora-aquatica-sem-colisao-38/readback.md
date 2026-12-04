# Flora 38 — a planta da água que não freia o passo, e os seis ponteiros que a perna deixou atrás

A palavra do dono que abriu a perna, lida na folha: *"planta aquatica, nem deixe com colisao, isso serve
mais pra terrestre"*. A que manda o pouso: *"deposi que arrrumar deltahes minimos, sobe pro git e push e
merge pra main"*.

Este arquivo é a testemunha das **sete** corridas do gate da flora (vermelho, verde, verde re-corrido com
os comentários novos, os dois mutantes, a árvore mergida e o clone limpo) mais o `--import` frio do clone.
**Nenhum número abaixo é de cabeça**: cada valor foi lido do arquivo selado nesta pasta, ou de `git show`
da revisão medida.

---

## §0 A revisão medida

Ponta de código **`a366306e54fd3cac49390e79b4e1e283f9b05565`**, merge **`ba7b8f6cd5574ef109b1b4f69087ce0d7972430f`**
(`Fri Dec 4 10:17:39 2026 -0400`), pais **`3f76745adad0…`** (a `main` no ponto de abertura) e
**`a366306e54fd…`** (a ponta). Sujeito do merge:

```
Merge fix/flora-aquatica-sem-colisao-38: planta da agua nao freia o passo — corpo macio
so em planta terrestre, com os cinco ponteiros re-derivados (dossies 34/38)
```

As árvores, conferidas `git rev-parse`:

```
git rev-parse ba7b8f6:src    = 379aa51e6ae49d0141f4aaf4ff5e51ee440b8457
git rev-parse ba7b8f6:tests  = af03ef12004d2c767b446f03ab2bbdb81d62a7d2
```

**Cuidado com o comparador.** O numstat desta perna só é lido contra o **primeiro pai** `3f76745`:

```
git diff --numstat 3f76745 ba7b8f6   →  19 arquivos, +936/−106
git diff --numstat 2a2dcd0 ba7b8f6   →  +1 021/−138   (falso: 2a2dcd0 não é pai do merge)
```

Os **três** arquivos de código, um por um:

| arquivo | `+`/`−` |
| --- | --- |
| [`src/world/vegetation.gd`](../../../src/world/vegetation.gd) | **+15/−10** |
| [`tests/vegetation_world_test.gd`](../../../tests/vegetation_world_test.gd) | **+188/−20** |
| [`src/main.gd`](../../../src/main.gd) | **+1/−1** |

Os dezesseis restantes são **quatro** folhas de documento e **doze** arquivos desta pasta que entraram
rastreados antes do pouso:

```
AGENTS.md                                        +72/−16
docs/melhorias-status.md                         +85/−32
docs/planos/33-vegetacao-modelada-idade-e-vento.md  +23/−23
docs/planos/34-flora-quebra-drops-e-manchas.md   +25/−4
docs/evidence/flora-aquatica-sem-colisao-38/     12 arquivos (.gdignore 0/0, o _p38_greenpos.ps1 +92,
                                                  cinco logs de gate, um .stderr, três stamp_*.txt)
```

A conta fecha: **3** de código + **4** de documento + **12** de evidência = **19**. O índice de planos e o
`README.md` **não** estão no merge — esta folha corrigia isso de cabeça, e a régua que desmente a própria
frase é o `git diff --numstat` logo acima.

A cadeia tem **sete** commits, cada um com o relógio do próprio git:

```
44607ce 08:33  Vermelho da 38: a checagem planta da agua nao freia nasce mordendo o junco
6ccc2bf 08:39  Codigo da 38: junco sai da ocupancia macia — corpo so tem planta terrestre
c5e1c40 08:43  Testemunhas da 38: o verde das 48 checagens, os dois mutantes e o carimbo
8448289 08:48  Pauta 34 emendada pela palavra do dono: corpo so em planta terrestre
41ab79a 10:14  Comentarios re-derivados da 38: cinco ponteiros que a perna deixou atras
07a2896 10:15  Testemunha da emenda da 38: o verde de 48 checagens rodado com os comentarios novos
a366306 10:17  Folhas da 38: os cinco ponteiros re-derivados e a ficha do #221/#273 cerrada
```

---

## §1 O defeito, medido antes do conserto

A ocupância macia é a `ALTURA_FISICA` do estado — a tabela que diz em qual espécie um corpo planta
freia o passo. Na base da perna ela tinha **dois** valores não-zero, e um deles era a planta que mora
dentro d'água:

```
3f76745:src/world/vegetation.gd:553
const ALTURA_FISICA: Array[float] = [0.0, 0.0, 0.0, 1.10, 0.0, 0.0, 0.0, 0.0, 2.00, 0.0, 0.0]
                                             ^^^^ junco (sp 3)
ba7b8f6:src/world/vegetation.gd:558
const ALTURA_FISICA: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.00, 0.0, 0.0]
                                                                    ^^^^ taipa (sp 8), a única
```

A lista de espécie, lida em [`vegetation.gd:45-46`](../../../src/world/vegetation.gd#L45): índice **3** é
`junco`, índice **8** é `taipa`. O `if alt <= 0.0:` em
[`:1770`](../../../src/world/vegetation.gd#L1770) é a guarda que **salta** a espécie — zero ali não é um
caso especial, é a ausência do caminho.

O que o vermelho mediu, na checagem nova (`gate38_c39_red.log`, `head=3f76745`):

```
FALHA planta da agua nao freia tabela=false riparias=390 freios=208 sp_riparia=3 alt_riparia=1.10
      travou_agua=true chegou_agua=true controle=true freio_taipa=true min_bloq=0.80
```

**208 freios em 390 colunas ripárias alagadas** — 53,3 % de um talvegue que empurra o jogador para fora de
si mesmo. A cláusula `controle=true` é o que diz que o instrumento anda de verdade, e `freio_taipa=true` é
o que diz que ele ainda freia onde deve freiar.

---

## §2 As sete corridas, cada uma com a linha lida

| braço | `head` | rodapé | `us_consulta` |
| --- | --- | --- | --- |
| `gate38_c39_red.log` | `3f76745` | `48 checagens 2 falhas 40/41 testes concluidos 40.642 s` | 1,804 |
| `gate38_c39_green.log` | `44607ce` | `48 checagens 0 falhas 41/41 testes concluidos 39.235 s` | 1,822 |
| `gate38_mutanteA.log` | `6ccc2bf` (mutante) | `48 checagens 3 falhas 39/41 testes concluidos 39.340 s` | 1,185 |
| `gate38_mutanteB.log` | `6ccc2bf` (mutante) | `48 checagens 3 falhas 39/41 testes concluidos 39.460 s` | −0,001 |
| `gate38_c39_green_pos.log` | `8448289` | `48 checagens 0 falhas 41/41 testes concluidos 39.130 s` | 2,036 |
| `gate38_pouso_main.log` | **`ba7b8f6`** | `48 checagens 0 falhas 41/41 testes concluidos 38.926 s` | 1,093 |
| `gate38_pin_clone.log` | **`ba7b8f6`** (clone limpo) | `48 checagens 0 falhas 41/41 testes concluidos 39.585 s` | 1,096 |

`OK censo de checagens 48/48` está impresso nos **sete** logs, inclusive nos dois vermelhos — o censo não
é o que morde aqui; o que morde são as duas checagens nomeadas.

As duas linhas que decidem a perna, verde na árvore do pouso e no pin:

```
OK planta alta colide tabela=true achou=true altura=1.50 bloq=true min_bloq=0.80 passou=true
   min_pass=0.00 colhida=8 livre=true us1000=1093 us_consulta=1.093
OK planta da agua nao freia tabela=true riparias=390 freios=0 sp_riparia=3 alt_riparia=0.00
   travou_agua=true chegou_agua=true controle=true freio_taipa=true min_bloq=0.80
```

`freios=0` contra os **208** do vermelho, com `freio_taipa=true` e `min_bloq=0.80` intactos: a
consulta continua mordendo a taipa.

**Os dois mutantes, e por que os dois são necessários.** O estreitamento do candidato para a taipa poderia
ter deixado a checagem verde por cegueira, e é o par que impede isso:

- **M-A** — `ocupa_a_caixa` devolve sempre falso (consulta solta), `veg_md5_mutante=1e0403dab5e2d30b1efc3384809a535e`:
  `planta alta colide` cai com `bloq=false min_bloq=0.00` e `planta da agua nao freia` cai com
  `controle=false freio_taipa=false min_bloq=inf`. A 38 ainda morde.
- **M-B** — `ALTURA_FISICA` zerada em tudo, incluída a taipa, `veg_md5_mutante=9505bcd0a162dda6265586042fac9012`:
  `planta alta colide` cai com `tabela=false achou=false altura=0.00 colhida=-1 livre=false`. A 38 não
  virou no-op.

Cada mutante fecha com a terceira falha sendo `FALHA todos os testes devolveram true 39/41` — o rodapé do
runner, não um dente novo. A restauração de ambos foi conferida por md5: `src/world/vegetation.gd` voltou a
`3dbaab8f01197d0e9594380fae7495ec` e `git status --porcelain -- src/world/vegetation.gd` devolveu vazio
(testemunha em [`stamp_green.txt`](stamp_green.txt)).

---

## §3 As duas mesas

**Árvore mergida** (`stamp_pouso.txt`): `head=ba7b8f6cd5574ef109b1b4f69087ce0d7972430f`, `branch=main`,
`src_tree=379aa51e6ae4…`, `tests_tree=af03ef12004d…`, `porcelain_src_tests=4` — os quatro da outra frente
(`src/entities/player.gd`, `src/rendering/water_fx.gd`, `src/world/voxel_world.gd`,
`tests/water_world_test.gd`), **nenhum** desta perna — `runner_md5=a757d254afc8f9943a6463986b247456`,
`veg_md5=68f7e616ffb957e01a2503f08e5e32ca`, `main_md5=d15eecb0ca5ed27aa8c74144b093434b`,
`imported_arquivos=242`, `dll=8a45ca3a6f50561ad87f229c335e4458`, `amostras_com_pid=15 amostras_cegas=0
amostras_totais=15`, `script_error=0 shader_error=0`, `exit_engine=0`, `decorrido_s=40.5`.

**Clone limpo do merge** (`stamp_pin_clone.txt`, `C:/tmp/aetherfall-pin-38m`): **mesmo** `head`,
**mesmas** duas árvores, **mesmos** três md5, `porcelain_src_tests=0` com `porcelain_lista` vazio,
`branch=HEAD` (checkout por SHA — está em §6), `imported_arquivos=190`,
`dll=ausente (furo #38: bin/ esta no .gitignore)`, `amostras_com_pid=0 amostras_cegas=18
amostras_totais=18`, `script_error=0 shader_error=0`, `exit_engine=0`, `decorrido_s=40.9` — e o rodapé
pineado:

```
48 checagens 0 falhas 41/41 testes concluidos 39.585 s
```

A contagem das amostras é conferida no arquivo, não no carimbo: `grep -ac "^AMOSTRA"` devolve **16** no
log da mergida e **19** no do clone, e a primeira linha de cada um é o cabeçalho `AMOSTRA t=- proj=…`,
que o filtro do driver (`^AMOSTRA t=\d`) exclui — por isso **15** e **18**, batendo com o STAMP dos dois
lados. No do clone, **18 de 18** linhas dizem `sem-godot-no-projeto`.

---

## §4 Os seis ponteiros, re-derivados contra o blob

A perna 38 escreveu estado e gate e deixou atrás **seis** linhas de comentário citando `arquivo:linha`
de arquivo que ela própria empurrou. Cinco delas fecharam no commit dos comentários (`41ab79a`, cujo
assunto diz "cinco ponteiros" — ele conta as linhas que **ele** mexe, não as da perna); a sexta é a do
`vegetation_fx.gd`, que saiu consertada dentro do próprio commit de código (`6ccc2bf`), porque o
comentário da `ALTURA_FISICA` foi reescrito ali e não havia o que re-derivar depois. Cada alvo foi lido
contra `git show HEAD:<arquivo>`, **nunca** contra o arquivo de disco — e a re-derivação foi conferida de
novo contra `ba7b8f6` nesta passada, linha a linha:

| lugar | dizia | passou a dizer | alvo real no blob do merge | de onde veio |
| --- | --- | --- | --- | --- |
| [`main.gd:82`](../../../src/main.gd#L82) | `(vegetation.gd:516)` | `(o connect esta em vegetation.gd:591; o setup comeca em :566)` | `:591` é o `p_world.block_changed.connect(_on_block)`, `:566` é `func setup` | `41ab79a` |
| [`vegetation.gd:16`](../../../src/world/vegetation.gd#L16) | `water_sim.gd:223` | `water_sim.gd:193` | `:193` é `var _aer: PackedByteArray = PackedByteArray()` | `41ab79a` |
| [`vegetation.gd:446`](../../../src/world/vegetation.gd#L446) | `voxel_world.gd:1389-1392` | `voxel_world.gd:1400-1402` | o ramo `if water_ready:` começa em `:1400` (`func` em `:1399`) e vai a `:1402` | `41ab79a` |
| [`vegetation.gd:554`](../../../src/world/vegetation.gd#L554) | `vegetation_fx.gd:108` | `:121` — e `:108` passa a ser a `TINTA`, citada na linha de baixo (`:555`) | `:121` é `const ALTURA: Array[float] = [0.0, 0.50, … 1.10, …]` | `6ccc2bf` |
| [`vegetation.gd:597`](../../../src/world/vegetation.gd#L597) | `water_sim.gd:243` | `water_sim.gd:240` | `:240` é `func clear() -> void:` | `41ab79a` |
| [`vegetation_world_test.gd:1775`](../../../tests/vegetation_world_test.gd#L1775) | `vegetation.gd:951-955` | `vegetation.gd:1476-1480` | `:1476` é `func _idade_do_boot`, `:1480` o `return` | `41ab79a` |


O primeiro é o **furo #221/#273 cerrado**: [`main.gd:82`](../../../src/main.gd#L82) publicava
`(vegetation.gd:281)` na 30, `(vegetation.gd:389)` na 33 — e **389** era um `##` em branco. A linha agora
nomeia as **duas** peças (o `connect` **e** o `setup`), que é a forma que sobrevive a um crescimento do
arquivo: um número só morre no commit seguinte, um par com nome de função pode ser relido.

**Duas emendas desta folha, e elas são a mesma pena.** A primeira versão do leaf do pouso publicava
`vegetation.gd:553-558` para o comentário da `ALTURA_FISICA` e a linha **553** na tabela de ponteiros.
Contra o blob, o bloco de comentário começa em **547** (a linha 553 é o meio dele) e a linha que cita o
`vegetation_fx.gd:121` é a **554**. A segunda emenda é da contagem e da coluna "lugar": a tabela tinha
**cinco** linhas e rotulava a do `water_sim.gd:193` como `vegetation.gd:554`, quando aquela citação mora
na linha **16** do mesmo arquivo — o `:554` é o lugar do `vegetation_fx.gd`, que nem linha própria tinha.
Lida assim, a perna deixou **seis** ponteiros, não cinco: o "cinco" do assunto do `41ab79a` é o censo
daquele commit, e a sexta linha já tinha sido trocada no `6ccc2bf`. Os dois saem corrigidos aqui e no
status, com a mesma régua que abriu o **#221**: in-range e não-branco é condição necessária, não
suficiente — e vale para a linha de um comentário tanto quanto para a célula de uma tabela.

---

## §5 A ficha do #317

Aberto por esta perna, com dono na casa (instrumento). O driver [`_p38_pin.ps1`](./_p38_pin.ps1) — e o
irmão [`_p38_pouso.ps1`](./_p38_pouso.ps1) — constrói a lista de pids filhos do launcher e passa
`-pids 54028,54312,…` na linha de comando do amostrador:

```
_p38_pin.ps1:38  … -proj "<worktree>" -pids ' + ($pids -join ',')
tools/carga_por_janela.ps1:1  param([int]$n = 120, [int]$step = 1, [string]$proj = "")
```

O amostrador **não tem** o parâmetro. `PowerShell` descarta o argumento em excesso sem reclamar, e o que a
janela mede é o filtro por `ExecutablePath` dentro do projeto — que é exatamente o que **não** existe no
clone fora da raiz do repositório. Consequência: os `amostras_cegas=18` do pin não são "a janela não teve
carga do projeto", são "o instrumento não sabia quais pids eram do projeto". O **#56** consertou a barra
de frente no caminho; o **#317** é a mesma família com o mecanismo nomeado. Nada desta perna edita
`tools/` — o `push` e o gate já foram medidos com a limitação escrita.

---

## §6 Três notas honestas, nada suavizado

1. **`branch=HEAD` no STAMP do clone.** O clone é checkoutado **por SHA**, então o ramo está desanexado
   por construção — o que se confere é o `head=ba7b8f6…`, não o nome.
2. **`imported_arquivos` 190 no clone contra 242 na primária.** É o **#314** com o número: o STAMP não tem
   chave de estado do cache de importação, e um clone recém-`--import`e não tem os `.import` derivados de
   `assets/` já aquecidos.
3. **O `--import` frio do clone saiu com exit `-1073741819` (0xC0000005).** [`pin38m_import.log`](./pin38m_import.log)
   fecha `MED_RUN fim=10:27:41 decorrido_s=23.2 exit=-1073741819 timeout_morto=False`, com **0**
   `SCRIPT ERROR`, o stderr de **607** bytes ([`pin38m_import.stderr.log`](./pin38m_import.stderr.log))
   trazendo **2** linhas de `GDExtension dynamic library not found` e as duas sentinelas de passo
   concluído **impressas** — na forma conferível, que é `grep -ac "DONE .\{0,20\}reimport"` = **3** e
   `grep -ac "DONE .\{0,20\}loading_editor_layout"` = **1**, não a forma literal entre colchetes (§6b, o
   **#318**). É a firma do **#38** (a `.dll` de `native/` ausente, coberta pelo `bin/` do `.gitignore`), e
   por isso **não se publica "import ok"** daqui: publica-se o par (exit, sentinelas) e o gate rodado
   depois dele, que fechou exit **0**.

Fica fora das notas o que a cláusula do dono paga: `git diff --name-only 3f76745 ba7b8f6 -- src/ai native
src/entities/wolf.gd src/world/block_defs.gd src/world/world_gen.gd src/world/aether_field.gd
src/persistence` devolve **vazio**, `Channel.COUNT` continua **3** e `GEN_VERSION` não foi tocado — a
perna mexe na **ocupância**, não no mundo.

---

## §6b A ficha do #318 — e a sentinela que a folha não conseguia reproduzir

A primeira versão da nota 3 acima publicava as duas sentinelas como o que o engine **parece** escrever:

```
[ DONE ] reimport          →  grep -ac "\[ DONE \] reimport"              →  0
[ DONE ] loading_editor_layout →  grep -ac "\[ DONE \] loading_editor_layout" →  0
```

Ambos **zero** contra o arquivo rastreado. A linha 462 do log é, em bytes:

```
462: <ESC>[92m[ DONE ]<ESC>[39m <ESC>[1mreimport<ESC>[22m
```

Entre o `]` de `DONE` e o `reimport` há **duas** sequências ANSI (`<ESC>[39m` e o `<ESC>[1m` do negrito),
não um espaço — e a primeira linha do arquivo carrega um BOM (`ef bb bf`), com **473** CR em **473**
linhas (31 788 B). É a mesma família do **#195**/**#305**: uma transcrição que o leitor não pode reproduzir
não é testemunha, é enfeite. A régua que decide é tolerante ao sequenciador e o `grep -a` (o ANSI
silencia o padrão sem `-a`):

```
grep -ac "DONE .\{0,20\}reimport"              →  3
grep -ac "DONE .\{0,20\}loading_editor_layout" →  1
```

Dos **3** hits de `reimport`, **dois** são o passo (`:462` e `:466`, o re-import das cenas e o dos
recursos) e **um** é `:280` — `preload_reimporting_scene`, que só casa porque a palavra contém
"reimport". Ou seja: a sentinela do passo `reimport` saiu **2** vezes, a do `loading_editor_layout` **1**,
e nenhuma das duas tem a forma literal que a folha publicava.

**Abre-se o #318** — *toda sentinela citada em documento tem de ser acompanhada do padrão grepável que a
confere, ou escrita sem os colchetes*. Dono: a casa, instrumento; a régua de documentos atual (`check_doc_anchors.py`)
não vê sentinela de log, então o caso não aparece como vermelho. Esta folha paga a própria emenda: a
partir daqui as sentinelas saem com padrão ao lado.

**A escala do #318, medida com o comando que define o escopo.** O caso não é desta folha. No documento, o
literal entre colchetes aparece **25** vezes em **13** das **70** folhas rastreadas — mais as **3** daqui,
**28** em **14** das **71** conferidas:

```sh
git ls-files -z '*.md' | xargs -0 grep -c "\[ DONE \]" | grep -vc ':0$'   # 13 folhas
git ls-files -z '*.md' | xargs -0 grep -o "\[ DONE \]" | wc -l            # 25 ocorrencias
```

O status carrega **9** (oito em prosa — linhas 1387, 2002, 2008, 3072, 5863, 6272, 6426, 13263 — e a linha
crua **intencional** 14394, que é justamente a firma do ANSI), esta folha **3** (as duas do bloco de cima e
o byte da linha 462) e **16** se espalham por **12** readbacks e páginas de pauta.

Do lado das testemunhas — o escopo é a lista de arquivos, o veredito é a contagem:

```sh
find docs/evidence -type f \( -name '*.log' -o -name '*.err' -o -name '*.txt' \) | wc -l
find docs/evidence -type f \( -name '*.log' -o -name '*.err' -o -name '*.txt' \) -exec grep -c "DONE .\{0,20\}reimport" {} + | grep -vc ':0$'
find docs/evidence -type f \( -name '*.log' -o -name '*.err' -o -name '*.txt' \) -exec grep -c "\[ DONE \] reimport" {} + | grep -vc ':0$'
find docs/evidence -type f \( -name '*.log' -o -name '*.err' -o -name '*.txt' \) -exec grep -c "DONE .\{0,20\}loading_editor_layout" {} + | grep -vc ':0$'
find docs/evidence -type f \( -name '*.log' -o -name '*.err' -o -name '*.txt' \) -exec grep -c "\[ DONE \] loading_editor_layout" {} + | grep -vc ':0$'
```

de **2 204** arquivos: **50** imprimem o passo `reimport` na forma tolerante e **nenhum** deles conferem com
o literal; **65** imprimem `loading_editor_layout` e só **2** casam com a forma entre colchetes —
`clone-limpo-23f2-pin/readback.log:25` e `rederivacao-23f2-merge2/readback.log:19`, que são **prosa citando a
sentinela**, não saída do engine. Dos **65**, **63** falham ao padrão. Ou seja: a sentinela está impressa em
toda corrida de `--import` arquivada nesta casa e **nunca** foi conferível pela forma que os documentos
publicam — o que se publica aqui é a primeira vez que ela sai com o padrão que a decide.

Uma nota de método, porque a contagem quase saiu errada: `grep -alc` **não** serve — `-l` e `-c` conflitam e
a dupla silencia o veredito (devolve **0** arquivos para um padrão que casa). As formas válidas são as de
cima (`-c` com `grep -vc ':0$'`) ou `grep -ral`. É o **#195** na ferramenta, e fica registrado aqui em vez de
no rodapé de um log.

---

## §7 Como re-correr isto

```sh
# na árvore do merge (a primária, com a palavra do dono)
godot --headless --path . --script res://tests/vegetation_world_test.gd
# última linha esperada: 48 checagens 0 falhas 41/41 testes concluidos ~39 s

# no clone limpo (o número pineado)
git clone C:/Aetherfall C:/tmp/aetherfall-pin-38m && cd C:/tmp/aetherfall-pin-38m
git checkout ba7b8f6cd5574ef109b1b4f69087ce0d7972430f
godot --headless --path . --import     # sai com exit -1073741819, é o #38 (ver §6.3)
godot --headless --path . --script res://tests/vegetation_world_test.gd

# a sentinela do import, na forma conferível (o #318 — a forma literal devolve 0)
grep -ac "DONE .\{0,20\}reimport" docs/evidence/flora-aquatica-sem-colisao-38/pin38m_import.log
grep -ac "DONE .\{0,20\}loading_editor_layout" docs/evidence/flora-aquatica-sem-colisao-38/pin38m_import.log
# 3 (dois do passo, linhas 462 e 466; a linha 280 e preload_reimporting_scene) e 1
```

O mutante A é uma linha: `ocupa_a_caixa` devolvendo `false` sem consultar. O B é a `ALTURA_FISICA` zerada
em tudo. Cada um tem que fechar `48 checagens 3 falhas 39/41` com **as duas linhas nomeadas** em §2 — se
cair só o rodapé, o mutante não provou nada.

## §8 As três réguas, com o corpus nomeado

O corpus sai da regra, não da memória: `git ls-files '*.md'` menos `docs/evidence/` e a licença de terceiro
dá **50** folhas, e `git ls-files -o --exclude-standard '*.md'` dá **vazio**. A lista de não rastreadas tem
**três** faces medidas nesta passada, não interpoladas: **2** na janela em que a folha de outra mão ainda
estava solta na mesa, **1** depois do pouso dela (**50f0fae**, trinta arquivos todos sob a pasta que a regra
corta), e **vazio** na árvore deste fecho — porque esta folha entrou **rastreada** no commit dos documentos
da perna (**762c154**) e deixou de ser suja. O censo de **50** é hoje o de rastreados, e nada é contado à mão.
Nenhuma engine foi corrida nesta passada: os **19** arquivos do merge são o que se mede, e o que se mede neles
é prosa.

**Âncoras** — dez corridas, cada uma com log na pasta:

| corrida | corpus | ponteiros | rótulos | links | casos |
| --- | --- | --- | --- | --- | --- |
| `_p38_regua_ancoras_pre.log` | `--ref ba7b8f6` (as folhas do merge) | 6 012 | 249 | 6 717 | **271** |
| `_p38_regua_ancoras_fecho.log` | árvore de trabalho, antes da tabela re-escrita | 6 061 | 253 | 6 768 | **269** |
| `_p38_regua_ancoras_fecho2.log` | árvore de trabalho, depois | 6 067 | 253 | 6 775 | **268** |
| `_p38_regua_ancoras_fecho3.log` | idem, depois de escritas as réguas nas duas folhas | 6 067 | 253 | 6 775 | **268** |
| `_p38_regua_ancoras_fecho4.log` | idem, depois desta escrita — a re-corrida que fecha o **#202** | 6 067 | 253 | 6 775 | **268** |
| `_p38_regua_ancoras_fecho5.log` | idem, depois das emendas do pouso alheio | 6 067 | 253 | 6 775 | **268** |
| `_p38_regua_ancoras_fecho6.log` | idem, depois das correções de contagem nesta folha | 6 067 | 253 | 6 775 | **268** |
| `_p38_regua_ancoras_fecho7.log` | idem, a re-corrida do meio da emenda do vão | 6 067 | 253 | 6 775 | **268** |
| `_p38_regua_ancoras_fecho8.log` | idem, depois das emendas do vão e do corpus — a corrida que selo e o segundo empurrão fecham | 6 067 | 253 | 6 775 | **268** |
| `_p38_regua_ancoras_fecho9.log` | idem, depois da emenda dos três empurrões — a corrida que selo e push fecham desta vez | 6 067 | 253 | 6 775 | **268** |

Os oito últimos logs têm o mesmo md5 (`f6669cd9…`), então a re-corrida não é uma nova medição que
*coincide*: é o mesmo byte a byte, com a lista dos **268** casos saindo vazia no `diff`. O `diff` das
oito folhas de cites arquivadas (`_p38_regua_cites_fecho.log`, `_p38_regua_cites_fecho3.log`,
`_p38_regua_cites_fecho4.log`, `_p38_regua_cites_fecho5.log`, `_p38_regua_cites_fecho6.log`,
`_p38_regua_cites_fecho7.log`, `_p38_regua_cites_fecho8.log` e `_p38_regua_cites_fecho9.log`) também é vazio —
mesmo md5 `f0307796…` — e as sete de ids (`_p38_regua_ids_fecho3.log` a `_p38_regua_ids_fecho9.log`) fecham com
o md5 `b78d0c28…`, o
`fecho` ficando em `e250af6f…` porque é o log anterior à linha que citou a função do mesher. A última corrida
das três réguas foi
corrida **depois** de escrita desta folha, e é a régua que mede a regra do corpus: `docs/evidence/` está
fora das **50** folhas, então o que aqui se escreve não move ponteiro, caso, cite nem id nenhum — e o
commit de outra mão que pousou nesta janela, por estar todo dentro da pasta cortada, também não. A oitava, a
nona e a décima corridas têm outra serventia: rodam depois das quatro emendas que esta passada fez **dentro**
do corpus — a do vão de commits na folha de pouso, a da face do readback rastreado, a da própria cadeia de dez
e a dos três empurrões na folha de publicação — e os nove logs novos (três corridas de cada régua) saem byte a
byte iguais aos do `fecho6`. Corrigir número não
moveu ponteiro, rótulo, link, caso nem token, e isso é medido, não afirmado.

A aritmética das classes fecha o censo nos dois lados: o `pre` tinha **3** `LINK QUEBRADO` + **120**
`BRANCO` + **148** `ROTULO FORA DO CORPO` = 271; o `fecho2` tem **0** + **120** + **148** = 268. Os três
retirados são os ponteiros que a **minha** prosa escreveu sem o `evidence/` na frente
([`docs/melhorias-status.md:2033`](../../melhorias-status.md#L2033), [`:2059`](../../melhorias-status.md#L2059)
e [`:13624`](../../melhorias-status.md#L13624)); o `diff` das duas listas ordenadas devolve exatamente essas
três linhas e mais nada.

**O degrau 269 → 268 é um caso que esta folha escreveu e desescreveu.** A primeira versão da tabela de seis
ponteiros escrevia o número re-derivado do desenhador como texto solto (`vegetation_fx.gd:108`), e o padrão de
`arquivo:NNN` nu da régua **herda o último caminho visto na linha** — o da célula anterior,
`src/world/vegetation.gd`. Resultado: um caso `docs/melhorias-status.md:14340 src/world/vegetation.gd:108-108
BRANCO`, apontando para uma linha que é um comentário do estado, quando o `:108` de verdade é do desenhador.
Contra o blob, `ba7b8f6:src/rendering/vegetation_fx.gd:108` é `const TINTA: Array[float] = [0.45, 0.75, 1.0]`
e a `const ALTURA` está em `:121`. A tabela foi re-escrita com caminho qualificado e link real em cada número
vivo, deixando como prosa só o número velho — que é o que a frase está ali para denunciar. É o **#195** com
rosto de ponteiro, e a régua o viu sozinha.

**Os 268 restantes não são desta perna.** Por alvo: `src/entities/wolf.gd` **105**, `src/main.gd` **94**,
`src/world/voxel_world.gd` **58**, `src/entities/player.gd` **7**, `tests/vegetation_world_test.gd` **2**,
`tests/smoke_test.gd` **1**, `src/world/block_defs.gd` **1** (105+94+58+7+2+1+1 = 268). Os três arquivos de
código que a 38 escreve — [`src/world/vegetation.gd`](../../src/world/vegetation.gd),
[`src/rendering/vegetation_fx.gd`](../../src/rendering/vegetation_fx.gd) e
[`src/world/water_sim.gd`](../../src/world/water_sim.gd) — têm **zero** casos, e os dois do runner caem na
linha **13231** do status, folha da 33. Os **58** de `voxel_world.gd` e os **7** de `player.gd` são o
**#223** com número: os dois arquivos estão sujos na mesa pela outra frente, e a régua lê disco contra
HEAD — por isso a linha do `water_surface_y` na tabela de §4 ficou como prosa conferida no blob, não como
link. A deriva que o código da 31 e da 34 abriu nesses **268** é débito da casa (o trio
`drift`/`reanchor`/`confere` da 33 contra esta ponta), não desta perna de uma linha de comentário.

**Cites**: **5 617** conferidas · **61** arquivos citados que não existem, em **34** alvos distintos ·
**0** números de linha fora do arquivo, exit 0
([`_p38_regua_cites_fecho.log`](../flora-aquatica-sem-colisao-38/_p38_regua_cites_fecho.log)). Os **61** são
pares folha-alvo; por folha de origem, **14** do status e **14** de `docs/design/07-project-structure.md`
concentram os dois terços. Todos os alvos são da classe "peça que a página declara comprar ou aposentar":
`src/entities/bear.gd` (28), `docs/planos/32-relogio-de-dia-clima-e-ceu.md` (mora em outra branch),
`tests/llm_server_boot_probe.tscn`/`.gd` (aposentada no Passo 4 da 22), `tests/load_pack_fase4_test.gd`,
`src/ai/llm_server_host.gd`, `src/ai/reach.gd`, o rebase de `[TARGET]` de `docs/design/07`
(`src/core/sim/tick_clock.gd` ×7, `src/core/sim/entity_store.gd` ×3, e os catorze caminhos novos do doc 06),
`tests/wolf_multiseed_census_test.gd` (o censo de P1 que nunca rodou) e os **7** `.tools/...` gitignored. Os
quatro pares dos gates das irmãs — `tests/vegetation_wind_test.gd` e `tests/water_look_test.gd`, dois em
`AGENTS.md` e dois na página 34 — **não** são desta folha, e nenhum alvo novo nasceu da prosa da 38.

**Ids**, agregados porque a ferramenta não imprime totais
([`_p38_regua_ids_fecho.log`](../flora-aquatica-sem-colisao-38/_p38_regua_ids_fecho.log),
[`_p38_regua_ids_fecho3.log`](../flora-aquatica-sem-colisao-38/_p38_regua_ids_fecho3.log) e o fecho9,
re-agregado por folha com a mesma aritmética): **50** folhas · **47** com ausência · **5 872** citados ·
**1 379** ausências · **813** tokens distintos. O **+1** de citados
entre as duas corridas é a própria folha de status: `docs/melhorias-status.md` sai de **1 270** para
**1 271** porque a frase do **#223** passou a citar em crase o nome da função do mesher, que **existe** na
árvore — o `diff` dos dois logs devolve **uma** linha alterada e nenhuma linha de `AUSENTES`, então
ausências e tokens ficam intactos e o conjunto de tokens ausentes sai **vazio** nos dois lados. A face do **#195**
que a 38 acrescenta é de instrumento, não de peça: os tokens novos desta folha são SHAs
(`ba7b8f6…`, `a366306`, `af03ef12…`), nomes de log (`gate38_c39_green_pos`, `stamp_pouso.txt`) e chaves de
carimbo (`porcelain_src_tests`, `imported_arquivos`) — a régua lê tudo isso como nome de arquivo de código,
porque a única forma de a casa dizer "isto é um identificador" é estar entre crases. Fica na lista porque a
folha que nomeia precisa nomear o que mediu.

**A quinta emenda, com a prova em vez do log.** Depois do nono par arquivado, o status ainda recebeu três
correções: o número do selo (**48** para **51**, que é o corte desta pasta), a contagem da cadeia (**nove**
para **dez** corridas) e o bloco que nomeia as três últimas. Elas não têm log novo, e o motivo é conferível.
Primeiro, a estrutura: as três trocam número por número e prosa por prosa, e a varredura dos três conjuntos
que as ferramentas lêem neste arquivo — links markdown, padrões `arquivo:NNN` e nomes entre crases — devolve
**1 504** links, **739** ponteiros e **7 027** crases **nos dois lados** do corte, com **zero** item novo e
**zero** sumido. Segundo, a régua: re-corrida uma vez fora da pasta, fecha **50 · 6 067 · 253 · 6 775** com
**268** casos, **5 617 / 61 / 0** de cites e **50 · 47 · 5 872 · 1 379 · 813** de ids — as mesmas somas do
`fecho9`, nenhuma grandeza movida. Terceiro, o efeito de linha: o bloco cresceu **uma** linha (o status sai
de **14 507** para **14 508**) e o desvio começa na **14 493**; o ponteiro mais fundo que aponta para este
arquivo dentro das **50** folhas do corpus é a linha **12 124**, e o mais fundo fora dele é o `14 340` desta
folha — **153** linhas acima do corte. Nada mira o trecho que se moveu, então nenhum `#LNNNN` do repositório
descola. A conferência não virou arquivo selado por aritmética, não por pressa: um log a mais põe a pasta em
**53** e o selo em **52**, o que obriga a reescrever os dois números logo abaixo e o da folha de publicação —
e a folha reescrita volta a medir depois de si mesma, que é o **#202** em espiral. A testemunha é esta
folha, que está entre os **51** arquivos do selo: o que ela imprime é a conferência, e o hash dela entra no
`artifacts.sha256`.

### O selo da pasta

O manifesto nasce **fora** da pasta e a conferência roda **de dentro** — um selo que lista a si mesmo é o
**#202** com rosto de selo, e a casa já pagou essa conta na 30b, na 33 e na 31. A lista sai de `ls -1A` (que
inclui o `.gdignore`, parte da mesa), com o arquivo de selo excluído dela própria:

```sh
# a lista nasce FORA da pasta e exclui o proprio selo
ls -1A docs/evidence/flora-aquatica-sem-colisao-38 \
  | grep -v '^artifacts\.sha256$' > /tmp/selo38.txt
# o manifesto e escrito com o cwd DENTRO da pasta (nomes relativos, um por linha)
cd docs/evidence/flora-aquatica-sem-colisao-38
: > artifacts.sha256
while IFS= read -r f; do sha256sum "$f" >> artifacts.sha256; done < /tmp/selo38.txt
# a conferencia roda DENTRO, e o veredito e o que se publica
sha256sum -c artifacts.sha256 > /tmp/verif38.txt 2>&1; echo "exit=$?"
grep -c ': OK$' /tmp/verif38.txt; grep -c ': FAILED' /tmp/verif38.txt
# o marcador de modo binario do sha256sum do MSYS entra na forma: 64 hex, espaco, "*", nome
grep -cE '^[0-9a-f]{64} [ *][^[:space:]]+$' artifacts.sha256
tr -cd '\r' < artifacts.sha256 | wc -c
```

O corte deste fecho tem **51** linhas e devolve **51** vereditos de conferência, **0** falhas, exit **0**,
**0** CR e **0** linha fora da forma de sessenta e quatro hex mais o nome. Os **51** são os arquivos da pasta
menos o selo — a pasta tem **52**, e o que falta na própria lista é ele mesmo: `.gdignore`, os três instrumentos `.ps1`, as **dez** folhas de âncoras, as **oito** de
cites, as **oito** de ids, os **quinze** logs de gate/pin/pouso/import, esta folha e os **cinco** carimbos
`stamp_*.txt` (1+3+10+8+8+15+1+5 = 51). As três réguas acima foram corridas **depois** das correções de
contagem nesta folha, e o selo foi cortado depois delas — a ordem é escrita, não presumida, porque a última
re-carga do `_fecho9` é byte a byte igual à do `_fecho6` e por isso não descola o hash que o selo registra.
Comparado lista a lista contra o corte do pouso, que é arquivo rastreado (`git show` do `artifacts.sha256`
em `2245e9c`, **42** linhas): **9** entradas novas — as três corridas de cada uma das três réguas — **0**
perdidas e **1** com valor movido, que é esta própria folha, e os outros **42** byte a byte como estavam. É a
aritmética do censo: 42 + 9 = 51, com o nome de cada novo saindo do `diff` dos dois conjuntos e não da memória.
Depois deste corte a folha ainda ganhou linha, e o hash dela voltou a se mover — o que não descola as réguas
por um motivo conferível e não por re-corrida: o filtro do corpus devolve **50** nomes e **zero** deles caem
em `docs/evidence/flora-aquatica-sem-colisao-38`, então esta pasta não entra na mesa que as três ferramentas
lêem; o selo, sim, é re-cortado por ser a conferência desta pasta.

### Como re-correr as réguas

```sh
# corpus fechado (50 folhas) — a regra, não a memória
git ls-files '*.md' | grep -v '^docs/evidence/' | grep -v THIRD_PARTY > /tmp/corpus.txt
python tools/check_doc_anchors.py                      # le a arvore de trabalho
python tools/check_doc_anchors.py --ref ba7b8f6        # corpus do commit, alvos do disco
python tools/verify_plan_cites.py $(cat /tmp/corpus.txt)
python tools/verify_plan_ids.py   $(cat /tmp/corpus.txt)   # nao imprime totais: agregue por folha
```

A agregação de ids que publica **50 · 47 · 5 872 · 1 379 · 813**, com a aritmética no instrumento e não na
cabeça — a linha de ausência lista os tokens separados por vírgula, então contar é dividir por vírgula, e não
ler um número que a ferramenta nunca imprime:

```python
import re
blocks = re.split(r"(?m)^== ", open(LOG, encoding="utf-8", errors="replace").read())[1:]
folhas = len(blocks); com = cit = aus = 0; toks = set()
for b in blocks:
    cit += int(re.search(r"identificadores citados em backticks: (\d+)", b).group(1))
    m = re.search(r"AUSENTES em src/, tests/ e native/: (.+)", b)
    if m:
        t = [x.strip() for x in m.group(1).split(",") if x.strip()]
        aus += len(t); com += 1; toks.update(t)
print(folhas, com, cit, aus, len(toks))
```
