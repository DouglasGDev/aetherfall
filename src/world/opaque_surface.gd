class_name OpaqueSurface
## O material da superficie opaca do mundo (dossie 23 §3.10c): GLSL como constante de
## GDScript e `ShaderMaterial` montado em runtime, espelhando `water_surface.gd` peca por
## peca — inclusive o par `written_uniforms()` / `declared_uniforms()`, que e o que
## impede um uniforme gravado sem declaracao virar no-op silencioso (headless nao compila
## shader nenhum para avisar).
##
## A metade de baixo e **fidelidade**, nao efeito: o que o `StandardMaterial3D` de
## `voxel_world.gd` fazia antes — tile em `NEAREST_WITH_MIPMAPS`, `COLOR.rgb` multiplicando
## o albedo, `ROUGHNESS = 0,92`, `METALLIC = 0`, passe opaco, sombras da
## `DirectionalLight3D` recebidas pelo proprio engine — tem de continuar acontecendo com o
## shader ligado. O braco `--weather=0` da sonda §5.4 e quem mede isso no pixel; aqui em
## headless o que mede e o `COLOR.rgb` nao se mover (§5.3) e o par de nomes abaixo.
##
## Sobre a fidelidade a fase acrescenta uma coisa so: `molhado × COLOR.a`, o canal de
## exposicao de cielo que a malharia passou a escrever no alfa do grupo opaco (§3.10b). O
## produto e zero no fundo da ravina e 1 no topo do morro, e e por isso que o beiral escurece
## e o leito nao — a unica propriedade pedida, e a que o braco (c) do §3.10b perderia.

## Os valores gravados no material vivem numa so lista, e `params()` e o unico lugar que a
## monta. `molhado` entra nascendo 0 (o vale comeca seco) e passa a ser reescrito pelo sink
## do `Weather` — o mesmo nome nos dois lados, porque um uniforme que so existe no `set` do
## runtime e um no-op com cara de efeito.
const TUNING: Dictionary = {
	# Fator multiplicativo sobre o albedo, **nao** cor de tela: por isso nao vai
	# `source_color`. O atlas ja chega linear (`voxel_atlas.gd:35` `srgb_to_linear()`),
	# e um numero convertido de sRGB para multiplicar escureceria duas vezes o que o
	# proprio molhamento escurece. 0,62 no vermelho e o pedra encharcada; o salto para
	# 0,72 no azul e o ceu que a lamina de agua passa a refletir no lugar do proprio
	# pigmento — o desvio para o azul e o que faz a pedra molhada nao ser a pedra com o
	# brilho baixo.
	"wet_tint": Color(0.62, 0.66, 0.72),
	# O `roughness` do `StandardMaterial3D` que este material substitui
	# (`voxel_world.gd:95`), copiado como default para a ausencia de fiação ser o shader
	# seco desenhando o material velho, e nao outro numero.
	"dry_roughness": 0.92,
	# Rugosidade de lamina de agua sobre rocha. O teto e a legibilidade voxel do prompt:
	# abaixo de ~0,3 o grana de 16 px do atlas com mip linear vira borrado e o bloco para
	# de ler como bloco. O chao e a agua desta perna (`0,06` no plano de topo molhado de
	# espuma), e o valor fica no meio do caminho entre os dois numeros que ja existem no
	# projeto, nao num gosto.
	"wet_roughness": 0.30,
	"molhado": 0.0,
	# --- materiais vivos (dossie 23 Fase 5, o pedido do dono de 2026-11-30: "o mesmo pra
	# materiais, tipo grama, folha mas os blocos continuam pois e ideia de minecraft").
	#
	# Os cinco ganhos vao a zero no mesmo ponto: cada um entra como TERMO aditivo ou como peso
	# de `mix`, nunca como reescrita do caminho do molhamento, entao zerar devolve expressao por
	# expressao o que a Fase 2 escreveu. E por isso tambem que nenhum deles precisa de fiação em
	# `main.gd`: o clima continua mandando so `molhado`.
	#
	# Fracao multiplicativa sobre o albedo, e nao cor: 0,16 com a mancha chegando a +-0,7 de
	# amplitude da +-11 % no pixel mais claro e no mais escuro do mesmo bloco. Lido contra o
	# que o proprio atlas ja faz: o `_noise_fill` pinta o tile com `jitter` de 0,035 a 0,06,
	# entao a mancha nova e da mesma ordem do grao gravado — some o carimbo repetido sem
	# empurrar o bloco para outro tom medio.
	"grana": 0.16,
	# A mesma mancha em ROUGHNESS, em unidades absolutas de rugosidade: sem este termo o
	# padrao existe no albedo e o sol nao o ve, e o que faz a rocha parecer pintada e a luz
	# varrendo a variacao. 0,12 sobre o `dry_roughness` de 0,92 pede conta de teto, nao de
	# gosto — ver o `clamp` da SOURCE.
	"grana_rug": 0.12,
	# Torcao de UV em TEXEIS do atlas. O teto e o recuo do mesher, lido na checagem
	# `torcao_de_uv_nao_cruza_o_tile` da suíte: andando menos que o `inset` do `_emit_face`,
	# nenhuma amostra cruza a borda do slot e nenhum tile vizinho aparece no pixel.
	"torc": 0.30,
	# Ganho que converte o desvio verde do pixel amostrado em 0..1. Os numeros do atlas na
	# mesa: grama topo (0,34/0,55/0,26 em sRGB) chega linear em 0,096/0,262/0,055, desvio
	# 0,166; folha (0,20/0,40/0,16) em 0,033/0,133/0,023, desvio 0,100; pedra (0,52/0,53/0,55)
	# em 0,235/0,242/0,262, desvio NEGATIVO. Com 6,0 a grama satura, a folha fica em 0,60 e
	# pedra, neve, terra, madeira, areia e o tampo da bancada ficam em 0.
	"pigmento_ganho": 6.0,
	# Mestre da resposta de folhagem: quanto de croma e de queda de rugosidade o pigmento
	# compra. As proporcoes sao fixas na SOURCE (croma x (1 + 1,0*vida), rugosidade -0,30*vida),
	# entao 0,22 = +22 % de croma e -0,066 absolutos de rugosidade nas celulas verdes — folha e
	# a superficie mais viva da cena e a mais apagada pelo `wet_tint`.
	"vida": 0.22,
}

const SOURCE: String = """shader_type spatial;
// `diffuse_burley` + `specular_schlick_ggx` sao os defaults do `StandardMaterial3D` que
// este material substitui, medidos e nao lembrados (`.tools/probe_defaults.gd`:
// `diffuse_mode=0`=BURLEY, `specular_mode=0`=SCHLICK_GGX). Escrever as duas explicitas e
// o que impede a reproducao de virar outro tom se o default do engine mudar de endereco.
// A primeira versao desta linha dizia `specular_schlick_blurry`, que e de Godot 3 e NAO
// existe no 4.7: o front-end recusou com `SHADER ERROR: Invalid render mode` (o eixo do
// furo #50). Nenhum outro `render_mode`: o passe continua opaco (sem `blend_*`, sem
// `ALPHA`) e o `cull_back` e o do material velho.
render_mode diffuse_burley, specular_schlick_ggx;

// NEAREST_WITH_MIPMAPS e o filtro do material velho (`eb218fe:src/world/voxel_world.gd:94`,
// a arvore da base), e e o que mantem o tile de 16 px em quadros: linear no atlas faria a
// parede de pedra virar massa. Sem `source_color` na amostra — o `voxel_atlas.gd:35` devolve
// a imagem ja em linear, e o `hint_albedo` acrescentaria a conversao de novo.
uniform sampler2D atlas : filter_nearest_mipmap, repeat_disable;
uniform vec4 wet_tint = vec4(0.62, 0.66, 0.72, 1.0);
uniform float dry_roughness = 0.92;
uniform float wet_roughness = 0.30;
uniform float molhado = 0.0;
uniform float grana = 0.16;
uniform float grana_rug = 0.12;
uniform float torc = 0.30;
uniform float pigmento_ganho = 6.0;
uniform float vida = 0.22;
// Texeis por lado do atlas. Vem de `params()` lido de `VoxelAtlas.GRID * VoxelAtlas.TILE`,
// entao o shader nao grava nenhum tamanho de atlas: o `torc` anda em texeis e o texel e o
// que converte. O default existe so para a ausencia de fiação nao dividir por zero.
uniform float atlas_px = 128.0;

// Duas frequencias em CICLOS POR METRO. Um bloco e 1 m e o tile tem 16 texeis (0,0625 m o
// passo pintado), entao GRAO_L = 3,10 faz um fio de 0,32 m — ~5 texeis, a escala que desfaz
// o "mesmo carimbo em todo bloco" sem apagar o desenho do tile — e GRAO_F = 14,60 faz 0,068 m,
// ~1,1 texel, o grao que o olho le como materia e nao como padrao. As duas viram const e nao
// uniforme porque sao a ASSINATURA do material, nao um ajuste de clima: quem mexe nelas mexe
// no que a sonda §5.4 fotografa, e nao num ganho que se procura em runtime.
const float GRAO_L = 3.10;
const float GRAO_F = 14.60;

// Hash sem `sin`: `fract(sin(dot) * 43758.5)` e a formula que circula por ai e ela depende de
// precisao de ponto flutuante no fragment — num mediump o produto de 43758 vira inteiro
// truncado e o padrao colapsa em faixas. Esta forma abaixo so usa multiplicacoes de ordem 1 e
// um `dot`, e e a que sobrevive a qualquer precisao.
float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// Valor noise bilinear com interpolacao suave nos cantos: o `f*f*(3-2f)` e o que impede a
// mancha de ter vinco no inteiro, que e exatamente o que ela veio esconder.
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	// Posicao e normal de MUNDO, nao de tela: a grana tem de ficar grudada na rocha quando a
	// camera se move, e um padrao em UV de atlas deslizaria com o bloco. Os dois embutidos so
	// existem dentro de `fragment()` (o mesmo motivo que obriga o `depth_at()` da agua a
	// receber a matriz por parametro), e a dupla conta e a que `water_surface.gd:353` ja usa —
	// `VERTEX` em fragment() e espaco de camera, entao INV_VIEW_MATRIX devolve o mundo.
	vec3 wpos = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 w = abs(wn);
	// Triplanar sem ramo: na face de um cubo exatamente UMA componente da normal vale 1 e as
	// outras duas 0, entao a soma pesada cai no plano da face e nem precisa de dividir pela
	// soma. Uma parede de voxel e feita de faces de cubo — a aritmetica e exata aqui, e e por
	// isso que nao ha `if`.
	vec2 planar = w.x * vec2(wpos.z, wpos.y) + w.y * vec2(wpos.x, wpos.z)
			+ w.z * vec2(wpos.x, wpos.y);
	// Porte do grao, a mesma conta de `vive()` da agua: um traco de f ciclos/m num pixel de
	// `dpx` metros faz f*dpx ciclos por pixel, e acima de meio ciclo o amostrador nao
	// distingue o grao do tremelicado. `dpx` sai da distancia (-`VERTEX.z`, que e o que o par
	// de cima ja le) vezes o tamanho do pixel em altura sobre o `cot(fov/2)` da projecao.
	//
	// `1.0 / VIEWPORT_SIZE.y` e nao `SCREEN_PIXEL_SIZE.y`: a primeira versao desta linha usou
	// o segundo e o front-end recusou com `SHADER ERROR: Unknown identifier in expression:
	// 'SCREEN_PIXEL_SIZE'` — no spatial esse embutido so existe quando o shader declara um
	// sampler de tela (`hint_screen_texture`), que e o caso da agua (`water_surface.gd:130`) e
	// nao o deste material. Acrescentar o hint so para ler um numero custaria uma copia da
	// backbuffer por frame num material que cobre o mundo inteiro, e o teto de malha da perna
	// 24 e de 8 000 us. Mesma familia do furo #50: o erro e real, sai no stderr e a suíte fica
	// verde porque headless nao desenha nada.
	float dpx = (-VERTEX.z) / (VIEWPORT_SIZE.y * PROJECTION_MATRIX[1][1]);
	float fL = clamp(1.0 - 2.0 * GRAO_L * dpx, 0.0, 1.0);
	float fF = clamp(1.0 - 2.0 * GRAO_F * dpx, 0.0, 1.0);
	float gL = vnoise(planar * GRAO_L);
	float gF = vnoise(planar * GRAO_F + vec2(21.7, 9.3));
	// A torcao anda em texeis, entao `atlas_px` e o que converte para UV; o `fF` morde junto
	// porque o efeito e de sub-texel e longe ele so acrescentaria tremulicao na selecao do
	// texel, que ja e ruidosa por si no `nearest`. Os dois eixos vem das DUAS oitavas ja
	// calculadas — nenhum `vnoise` extra, e u e v se descolam porque as frequencias sao
	// diferentes.
	vec4 tile = texture(atlas, UV + (vec2(gL, gF) - 0.5) * (2.0 * torc * fF) / atlas_px);
	// O produto e o que a fase compra com o quarto canal: `molhado` e do clima (um
	// numero por mundo) e `COLOR.a` e da coluna (um numero por vertice). Sem o canal
	// seria um filtro global, e o §3.10b rejeita esse braco pelo nome.
	float molhamento = clamp(molhado * COLOR.a, 0.0, 1.0);
	// Quem e folha, lido do pixel amostrado e nao de uma tabela de ids: num verde de verdade o
	// canal G passa os outros dois, e o atlas chega linear (`voxel_atlas.gd:42`
	// `srgb_to_linear()`), entao o desvio e positivo justamente onde a clorofila esta. Con-
	// sequencia que a lista de ids nao dava: a lateral de um bloco de grama responde so na
	// franja verde de cima, porque o resto da lateral e terra e a terra continua terra.
	float pigmento = clamp((tile.g - max(tile.r, tile.b)) * pigmento_ganho, 0.0, 1.0);
	// A mancha: o fio largo manda, o fino entra com 0,45 porque a amplitude de uma onda cai
	// com a frequencia — a mesma razao que a agua usa nos pesos capilares, aqui sem pretend-
	// er de fisica de superficie.
	float mancha = (gL - 0.5) * fL + 0.45 * (gF - 0.5) * fF;
	vec3 base = tile.rgb * (1.0 + grana * mancha);
	// Croma, nao brilho: subtrair a luminancia e multiplicar o resto devolve cor mais saturada
	// com a MESMA luminancia, que e o que impede a folha de clarear contra o ceu. Os pesos sao
	// os do Rec.709 lidos sobre o valor LINEAR — os de sRGB valeriam sobre a imagem ja conver-
	// tida do atlas e errariam o cinza em ~10 %.
	vec3 luma = vec3(dot(base, vec3(0.2126, 0.7152, 0.0722)));
	base = luma + (base - luma) * (1.0 + vida * pigmento);
	// O `COLOR.rgb` entra exatamente como entrava: R = G = B = `bright`, a aritmetica do
	// mesher intacta, e a assercao `rgb_iguais == verts` da §5.3 e quem vigia isso. O
	// molhamento continua sendo o ULTIMO passo da conta: com molhamento = 1 os tres numeros
	// sao os da Fase 2, e a evidencia do beiral nao se move no limite.
	ALBEDO = base * COLOR.rgb * mix(vec3(1.0), wet_tint.rgb, molhamento);
	// Tetos lidos: `grana_rug` 0,12 com (gL-0,5) em [-0,5, 0,5] da +-0,06 em torno de 0,92,
	// e o pigmento tira no maximo 0,30*0,22 = 0,066 — 0,794 e o minimo desta arvore, longe do
	// 0,30 que o comentario do `wet_roughness` marca como chao de legibilidade. O clamp e o
	// que continua valendo se um dos tres numeros mudar de endereco.
	float rug_seca = dry_roughness + grana_rug * (gL - 0.5) * fL - 0.30 * vida * pigmento;
	ROUGHNESS = clamp(mix(rug_seca, wet_roughness, molhamento), 0.02, 1.0);
	METALLIC = 0.0;
}
"""


## O dicionario que da origem aos nomes gravados e aos valores. `atlas` aceita `null` para
## a suíte poder ler a lista de nomes sem ter um contexto de render.
##
## `atlas_px` nao esta no `TUNING` e esta aqui por um motivo: nao e um numero de gosto, e a
## geometria do atlas, e o texel e o que converte o `torc`. Lido de `VoxelAtlas`, o shader
## nunca grava um tamanho — se o `GRID` ou o `TILE` mudarem, o `torc` continua andando o
## mesmo tanto de texel e passa a ser a mesma fracao do tile.
static func params(atlas: Texture2D) -> Dictionary:
	var p: Dictionary = TUNING.duplicate()
	p["atlas"] = atlas
	p["atlas_px"] = float(VoxelAtlas.GRID * VoxelAtlas.TILE)
	return p


static func written_uniforms() -> PackedStringArray:
	var out := PackedStringArray()
	for k: String in TUNING:
		out.append(k)
	out.append("atlas")
	out.append("atlas_px")
	return out


## O `torc` em texeis, lido da propria tabela. A checagem `torcao_de_uv_nao_cruza_o_tile`
## da suíte usa este acesso em vez de re-digitar o numero: um ganho que se muda no `TUNING`
## e nao se muda no teste transforma a checagem em testemunha do valor digitado, e nao do
## recuo do mesher.
static func torc_texels() -> float:
	return float(TUNING["torc"])


## O outro lado da testemunha: os nomes que a SOURCE declara. Parseia a constante em vez
## de repetir a lista, senao a checagem conferiria um numero contra ele mesmo.
static func declared_uniforms() -> PackedStringArray:
	var re := RegEx.new()
	re.compile("^uniform\\s+\\w+\\s+(\\w+)\\s*[:=]")
	var out := PackedStringArray()
	for line: String in SOURCE.split("\n"):
		var m := re.search(line.strip_edges())
		if m != null:
			out.append(m.get_string(1))
	return out


static func build_material(atlas: Texture2D) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = SOURCE
	var mat := ShaderMaterial.new()
	mat.shader = sh
	var p := params(atlas)
	for k: String in p:
		mat.set_shader_parameter(k, p[k])
	return mat
