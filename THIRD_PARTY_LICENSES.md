# Licenças de terceiros

Pacotes que o Aetherfall usa. Os três primeiros **não entram** no repositório: `models/`
e `.tools/` estão no `.gitignore` e são baixados por
[tools/fetch_models.ps1](tools/fetch_models.ps1), que confere SHA256 e tamanho
antes de instalar; download parcial nunca vira modelo.

O que **acompanha** o repositório são quatro coisas: o som — 51 arquivos CC0 em `assets/audio/`,
com origem, licença lida e SHA-256 por arquivo em [`docs/audio-provenance.md`](docs/audio-provenance.md)
—; a flora — **11** modelos `.glb` CC0 em `assets/vegetation/`, cópia byte a byte do pacote Nature Kit,
com SHA-256 por arquivo e o `License.txt` inteiro em
[`docs/vegetation-provenance.md`](docs/vegetation-provenance.md) —; a fauna — **3** modelos `.glb` em
`assets/animals/`, **dois** CC0 e **um** CC BY 3.0, com autoria, URL de origem e SHA-256 linha a linha na
tabela da seção "De onde veio a arte" —; e **um** arquivo de terceiro em
código: o cabeçalho de interface do GDExtension vendorado em
[`native/af_mind/include/gdextension_interface.h`](native/af_mind/include/gdextension_interface.h),
linha por linha na tabela abaixo.

| Pacote | Origem | Licença | Destino local |
|---|---|---|---|
| Qwen3.5-4B (GGUF Q4_K_M, quantização unsloth) | [unsloth/Qwen3.5-4B-GGUF](https://huggingface.co/unsloth/Qwen3.5-4B-GGUF) | Apache-2.0 | `models/qwen3.5-4b-q4_k_m.gguf` |
| llama.cpp b12499 (build win-vulkan-x64) | [ggml-org/llama.cpp release b12499](https://github.com/ggml-org/llama.cpp/releases/tag/b12499) | MIT | `.tools/llama/runtime/` |
| Godot Engine 4.7.2-stable | [godotengine.org](https://godotengine.org/download) | MIT | `.tools/` |
| `gdextension_interface.h` (Godot 4.7.2-stable) | produto do gerador de interface do próprio build do Godot na tag `4.7.2-stable` — medido no dossiê 22 §12.2: não é arquivo baixável do site, é o que o SCons do engine escreve | MIT (Godot Engine) | `native/af_mind/include/`, **dentro do repositório** |
| Nature Kit **2.1** — 11 modelos de planta (`.glb`) | [kenney.nl/assets/nature-kit](https://kenney.nl/assets/nature-kit), zip com SHA-256 e `License.txt` conferidos por arquivo | CC0 (domínio público) | `assets/vegetation/`, **dentro do repositório** |
| Fauna — 3 modelos de animal (`.glb`) | [poly.pizza](https://poly.pizza/): **lobo** e **cervo** de Quaternius (pacote *Ultimate Animated Animals*), **coelho** de Poly by Google — origem, licença e SHA-256 linha a linha na tabela de arquivos abaixo | CC0 ×2 (lobo, cervo) + CC BY 3.0 ×1 (coelho) | `assets/animals/`, **dentro do repositório** |

Notas:

- **Qwen3.5-4B** — pesos sob Apache-2.0; o arquivo GGUF Q4_K_M é a quantização
  publicada pela unsloth sobre o modelo oficial (trabalho derivado, mesma
  licença). Usado como `mind-small` (docs/design/04 e 08): narração do estado
  interno dos mobs via llama-server em localhost. O modelo é opcional — sem ele
  o jogo roda completo, só sem a linha de narração no debug.
- **llama.cpp** — binários pre-compilados do release oficial da ggml-org (MIT),
  backend Vulkan (AMD Radeon 9060 XT e qualquer GPU moderna).
- **Godot Engine** — engine MIT; o binário portável em `.tools/` é ferramenta
  local de validação (janela/headless) e não acompanha o projeto.
- **`gdextension_interface.h`** — é o cabeçalho de ABI contra o qual
  [`native/af_mind/src/register_types.cpp`](native/af_mind/src/register_types.cpp) compila, e o
  único arquivo de terceiro que **entra** no repositório como código. A procedência é conferida
  por SHA-256 no próprio build, não por memória: `777a3fe517c1b29eece0646c50ec0da1c617586ea2e9ffbc1965e8fdb9149b2b`
  na forma gerada (143 170 B, 3 178 linhas CRLF, arquivada em
  [`docs/evidence/oraculo-nativo-22/gdextension_interface_472.h`](docs/evidence/oraculo-nativo-22/gdextension_interface_472.h))
  e `4c0aac8da3dfedc14d0e049205aeaaa11f32802bee56d4a275a466ac231fa916` na forma do checkout
  (139 992 B, LF — é esta que está em `native/af_mind/include/`); o
  [`native/af_mind/build.bat`](native/af_mind/build.bat) recusa qualquer outro hash. O motivo de a
  licença morar **aqui** e não no arquivo é medido (dossiê 22 §6.1): o gerador valida a chave
  `_copyright` do JSON, mas nunca a escreve — o cabeçalho gerado tem **zero** marcadores de
  licença, então sem esta linha o arquivo vendorizado estaria sem atribuição.
- **Nature Kit 2.1 (Kenney)** — os **11** `.glb` de `assets/vegetation/` são domínio público CC0, cópia
  **byte a byte** do membro do zip (nenhum reexport, nenhuma retopologia), com o SHA-256 de cada arquivo
  e o `License.txt` **inteiro** — 611 B, `cb96b75e3560ac78d7a53ce6f083f4cdb5c53faea6141b62d63458dcfe1e4b9d`
  — conferidos em [`docs/vegetation-provenance.md`](docs/vegetation-provenance.md). A prova é mecânica e
  está na folha: `python docs/evidence/vegetacao-modelada-33/_veg33_instala.py` sai com exit **1** se
  algum arquivo divergir do membro, faltar o `.import` ao lado, ou o zip (`fa7974a0d342bfe6…`,
  10 537 521 B, **329** membros `.glb`) não bater no SHA publicado. As malhas não carregam textura nem
  canal de cor — `texslot=0` e `comcor=0` nos **11**, medido pela sonda `v33_load_assets.log` — então o
  pacote entra como geometria (66 KB no total) e a cor continua sendo do material do projeto.
- **Fauna (Quaternius + Poly by Google)** — os **3** `.glb` de `assets/animals/` são cópia **byte a byte** do
  arquivo de origem, sem reexport: **2 062 064 B** no total, **6 629** triângulos (lobo 1 962, cervo 3 667,
  coelho 1 000). Diferente da flora, eles **carregam** o canal de cor: `comcor=4` (lobo) / `6` (cervo) /
  `4` (coelho) materiais com `baseColorFactor` lidos do JSON embutido — e **nenhum** carrega textura
  (`images=0`, `textures=0` nos três). A cor do cervo e do coelho vem, portanto, do pacote; a do corpo do
  lobo é repintada por bioma aqui. O coelho é **CC BY 3.0**, a única licença deste repositório que **exige**
  crédito, e o arquivo não o carrega (`copyright` e `extras` nulos no glTF): a atribuição é esta linha mais a
  tabela de arquivos abaixo, e é por isso que a folha existe.

## De onde veio a arte (e de onde ela não veio)

**Nenhuma textura de terceiro entra no jogo, e o payload de terceiro na imagem é geometria.**
A frase que esta folha publicava desde 2026-11-18 — "*nenhum modelo 3D nem textura de terceiro entra no
jogo — a imagem é 100% código*", conferida por `git ls-files` sem `.glb`, `.gltf` nem `.png` de arte —
**deixou de ser verdade** quando os **11** `.glb` do Nature Kit entraram em `assets/vegetation/` na perna
33 e os **3** de animal entraram em `assets/animals/` na perna 31, e ela está reescrita aqui em vez de ficar
de pé como histórico. O que a medição sustenta hoje, na mesma forma que sustentava antes: **nenhum arquivo de
textura existe** — `ls assets/` devolve **0** arquivos entre `.png`/`.jpg`/`.jpeg`/`.tga`/`.webp`/`.ktx`
(são **14** `.glb` e **51** `.ogg`/`.wav`) — e as **14** malhas carregam `texslot=0` e `images=0`: os **11**
da flora contados pela sonda `v33_load_assets.log`, os **3** da fauna lidos no JSON embutido de cada arquivo
(lobo **1** malha em **70** nós, cervo **2** — `Stag` + `Stag_Horns` — em **56** nós, coelho **1** em **1** nó;
`images=0` e `textures=0` nos três). A cor dos blocos continua sendo o atlas pintado em runtime.

**A cor dos animais, não.** É a única divergência medida entre os dois pacotes, e ela está dita aqui em vez
de coberta pela frase de cima: a flora chega sem canal de cor (`comcor=0` nos **11**, furo #252 da pauta 33)
enquanto a fauna chega **com** fatores de cor de material — `comcor=4/6/4` (lobo 4 materiais, cervo 6, coelho
4: `White`/`Black`/`Pink`/`Brown`) — e é do pacote que vêm o manto do cervo e a pele do coelho. O lobo tem a
superfície **0** (o material `Main`, que é o corpo) repintada por bioma em
[`src/entities/wolf.gd:1539`](src/entities/wolf.gd#L1539), com olhos, nariz e patas ficando na cor de origem;
o material é **duplicado por instância** antes de qualquer escrita
([`src/rendering/animal_visual.gd:46`](src/rendering/animal_visual.gd#L46)) justamente para a matilha não
compartilhar um único `albedo`, e o mesmo `:42` duplica a malha. O que o código ajusta, medido no arquivo:
metalicidade `0,0` e rugosidade `0,95` (`:47-48`), escala, orientação, pivô.

**As animações são do pacote, com o braço que não tem dito em número.** Lobo e cervo tocam os clipes que
vieram com o `.glb` — **24** clipes sobre **51** juntas no lobo, **26** sobre **38** no cervo, lidos do mesmo
JSON — e o coelho não tem **nenhuma**: `animations=0` e **nenhuma skin** nos seus 31 180 B, então o
montador de visual abre o `AnimationPlayer` **só** para quem tem (`if kind != "rabbit"` em
[`src/rendering/animal_visual.gd:59`](src/rendering/animal_visual.gd#L59), a coleta em
[`:60`](src/rendering/animal_visual.gd#L60)) e o salto do coelho é código nosso. Os dois arquivos de
Quaternius saíram de `FBX2glTF v0.9.7` e o do Poly by Google de `obj2gltf` — o `generator` está gravado no
glTF de cada um.

**A atribuição mora nesta folha porque o arquivo não a carrega:** `copyright` e `extras` são **nulos** nos
**3** glTFs, do mesmo modo medido que o cabeçalho de ABI do GDExtension — sem esta tabela, o `.glb` do
Poly by Google estaria distribuído sem crédito, e ele é o único material deste repositório cuja licença
**exige** crédito (CC BY 3.0). O material de terceiro versionado no repositório é o som (`.ogg`/`.wav` em
`assets/audio/`), a flora (`.glb` em `assets/vegetation/`), a fauna (`.glb` em `assets/animals/`) e o
cabeçalho de ABI do GDExtension em `native/af_mind/include/` — o som e **dois** dos três animais são domínio
público CC0, arquivo por arquivo, com origem e SHA-256 em
[`docs/audio-provenance.md`](docs/audio-provenance.md) e
[`docs/vegetation-provenance.md`](docs/vegetation-provenance.md); o último é MIT do Godot, com SHA-256 na
nota acima.

Os GLBs são cópias dos arquivos de origem, sem edição binária — **2 062 064 B** no total (**2 013 KiB**),
**6 629** triângulos (lobo 1 962, cervo 3 667, coelho 1 000). Terreno, atlas dos blocos e os quatro tiles
novos de carne e cabeças continuam procedurais, pintados em runtime.

| Arquivo | Autoria e origem | Licença | SHA-256 do GLB |
|---|---|---|---|
| `assets/animals/wolf.glb` | Quaternius, [Wolf](https://poly.pizza/m/P1gU3Qkr9r), [Ultimate Animated Animals](https://quaternius.com/packs/ultimateanimatedanimals.html) | CC0 | `16ac96339d06f7def9af20d5d9b27622d61e53580dab43970c9edb1bffbe8f84` |
| `assets/animals/deer.glb` | Quaternius, [Stag](https://poly.pizza/m/tQdzbZ1Cmw), mesmo pacote | CC0 | `3c2df7c13a3d37c8660684e46aa1e5a2bf7e91a9b279983921d48bd93d0b67ed` |
| `assets/animals/rabbit.glb` | Poly by Google, [Rabbit](https://poly.pizza/m/8_ZF1ZGRpk5) | [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/) | `f3f1efc3038cfbf9cfb703367a9991ad21d0819d4a9b7a83abe1691c316ae96b` |

| O que você vê | Como é feito |
|---|---|
| Texturas de todos os blocos | desenhadas em runtime, pixel a pixel, em [`src/world/voxel_atlas.gd`](src/world/voxel_atlas.gd) — nenhum arquivo de textura existe |
| Terreno, cubas, cavernas, árvores | [`src/world/world_gen.gd`](src/world/world_gen.gd) a partir da seed, com a malha montada em [`src/world/voxel_world.gd`](src/world/voxel_world.gd) |
| Corpo do jogador em 3ª pessoa | caixas e animação procedurais em [`src/entities/player_avatar.gd`](src/entities/player_avatar.gd) |
| Braço e bloco na mão (1ª pessoa) | [`src/entities/fp_viewmodel.gd`](src/entities/fp_viewmodel.gd) |
| Lobo, cervo e coelho | modelos atribuídos acima, montados e animados em [`src/rendering/animal_visual.gd`](src/rendering/animal_visual.gd) |
| Véu do Éter | [`src/rendering/aether_viz.gd`](src/rendering/aether_viz.gd) |
| `icon.svg` | vetor do próprio projeto |
| `docs/media/*.png` | capturas que o jogo produziu nestas máquina (harness de galeria), não material de terceiro |
| O que você ouve | 51 arquivos CC0 em `assets/audio/`, roteados por [`src/audio/audio_director.gd`](src/audio/audio_director.gd) — origem, licença lida e SHA por arquivo em [`docs/audio-provenance.md`](docs/audio-provenance.md) |

**Inspiração é de idéias, não de arquivos.** O *que* os sistemas fazem vem em boa parte do
Veloren (lobo que patrulha e caça, golpear/planar/nadar, memória do mundo) e o feels voxel do
Minecraft — o registro linha a linha do que virou código, do que ficou como idéia e do que foi
rejeitado está em [`docs/design/09`](docs/design/09-veloren-mechanics-adaptation.md), e a regra
de conduta está no item 8 de [`AGENTS.md`](AGENTS.md). Dos dois, nenhum asset foi copiado: o
Veloren distribui tudo (código **e** `assets/voxygen/audio/**`) sob um único `LICENSE` GPL-3.0,
e os assets do Minecraft são proprietários. O que se aproveita deles é estrutura e idéia — no som,
a estrutura de categorias (passo por material, ambiência por bioma, vocalização por espécie). Os
arquivos que tocam no jogo hoje são CC0 de domínio público, cópia byte a byte do pacote de origem,
com SHA-256 conferido por `sha256sum -c docs/audio-sha256.txt`. A tabela de pacotes, os autores e
o que foi rejeitado estão em [`docs/audio-provenance.md`](docs/audio-provenance.md).

