class_name WaterSurface
## O material da superficie da agua (dossie 23 §3.1): GLSL como constante de GDScript
## e `ShaderMaterial` montado em runtime — nenhum recurso importado, porque a familia
## de artefatos de import que este repositorio nao controla e o furo #25.
##
## O que o shader sabe de fora vem de quatro lugares: os quatro canais por vertice escritos
## pela malharia no `COLOR` (§3.3 — `R` mascara de onda, `G` profundidade da coluna em
## quartos, `B` face vertical, `A` correnteza do rio desde a perna 26 §3.4), a direcao do sol, que e do
## `main.gd`, nao daqui (§2:
## hoje o sol e uma constante, entao "caustica quando o sol esta alto" e constante por
## enquanto — quando a Fase 4 mover o sol, a agua acompanha sem linha nova), o `chuva`
## do `Weather`, que entra pelo mesmo sink que escreve o `molhado` no opaco (§3.10a e
## §3.10e): um termometro so, lido por quem desena pedra e por quem desena poça — e o
## `aeration`, um sampler L8 de um texel por coluna de MUNDO escrito pelo `WaterSim` e
## entregue pelo `WaterFx` (dossie 29). Os tres primeiros sao por vertice ou por passe; o
## quarto e o primeiro por textura, porque a bolha nao nasce num vertice: nasce no ponto
## onde a coluna perdeu agua, e um quad de quatro cantos por celula nao tem canto ali.

## Os valores gravados no material vivem numa so lista, e `params()` e o unico lugar
## que a monta: a checagem `material_da_agua_e_shader` confere estes nomes contra os
## declarados na SOURCE, porque um nome escrito sem declaracao correspondente e um
## no-op silencioso — e headless nao compila shader nenhum para avisar.
const TUNING: Dictionary = {
	# O tile de agua do atlas continua desenhando o granulado; o shader so
	# acrescenta o que 16 px nao podem saber (a cena atras, a coluna, o sol).
	# Por isso `shallow`/`deep` vao com `source_color`: os numeros abaixo sao de
	# tela (sRGB). O atlas NAO vai, porque `voxel_atlas.gd:36` devolve a imagem
	# ja em linear.
	"shallow_color": Color(0.34, 0.62, 0.63),
	# O `deep` era (0,02 ; 0,11 ; 0,24): azul com B = 2,2 x G, que e literalmente o azul de
	# aquario que o dono mostrou numa lamina de agua de 1 m de espessura. Aguas paradas fundas
	# nao trocam de matiz, apenas perdem luz e puxam para o verde do sedimento em suspensao,
	# entao o valor novo fica na familia do teal raso: B = 1,4 x G, com 4,6 x menos luz.
	"deep_color": Color(0.015, 0.10, 0.14),
	# 0,11 x a soma das tres harmonicas (0,433 no pior ponto) = 4,8 cm de
	# deslocamento sobre uma celula de 1 m: ondula, nao vira mar.
	"wave_amp": 0.11,
	# 1,6 x as frequencias base (~1 rad/m) da cerca de 4 blocos de comprimento
	# de onda: abaixo disso a onda de 4 cantos por celula lee como rampa plana.
	"wave_freq": 1.6,
	"wave_speed": 1.15,
	# 0,02 e o vidroso da agua no ar (Schlick); nada aqui e ajuste de gosto sem
	# numero: o que cada um faz esta escrito na SOURCE, ao lado da declaracao.
	"fresnel_bias": 0.02,
	"refract_strength": 0.055,
	"reflect_strength": 0.38,
	"foam_width": 0.60,
	# 1/0,30 = 3,3 blocos de comprimento de atenuacao. O numero nao e de gosto e nao se mexeu
	# nesta perna: o que estava errado era o caminho optico que ele multiplicava — o
	# `cull_disabled` faz a mesma face contar duas vezes (SOURCE, em `body`), e corrigir a
	# contagem devolve ao leito 30,1 % do pixel a 4 blocos contra os 9,1 % de antes, sem
	# tocar na atenuacao da agua.
	"absorb_per_block": 0.30,
	# 0,16 e o teto de luz somada no corpo, nao albedo: o campo de caustica ao cubo passa de 1
	# numa fracao pequena do plano, entao o que se ve e o pico. Em `current_gain` = 0,40 o canal
	# com `a` = 1 soma 0,224 x o campo, e era 0,665 — tres vezes o brilho, que e o motivo pelo
	# qual o rio do frame anterior tinha laminas luminosas em vez de tremeluzir no fundo.
	"caustic_gain": 0.16,
	"caustic_freq": 0.55,
	# 0,45 do contraste do tile. O granulado e 16 px repetidos a cada bloco e NAO anda, enquanto
	# a onda advecta: em contraste cheio a grade parada por cima do movimento e o que faz o quadro
	# ler "caixa texturizada" em vez de agua. 1,0 e o tile de sempre, 0,0 e agua lisa.
	# Continua sendo o contraste da SAIA lateral depois do capilar abaixo: la o tile nao mente —
	# uma parede de agua e mesmo um pano de um bloco de altura, e e ali que a ideia de Minecraft
	# tem de continuar visivel.
	"grana_gain": 0.45,
	# O que a perna 29 deixou de "quadrado" nao era a malha, era este `texture(atlas, UV)`: a
	# superficie ja e lamina continua por canto e ainda assim o tile repetia o MESMO desenho de
	# 16 px a cada bloco e ficava pregado no lugar enquanto a onda andava. O capilar entra no
	# lugar do tile so no plano de topo (`1,0 - COLOR.b`), em coordenada de mundo e advectado
	# pelo mesmo UV2 de canto do `vertex()`, entao nao existe borda de celula onde ele repetir.
	# 0,22 porque o campo e coerente, nao pontual: `cap.x` varre -1..+1 em todo canto do plano
	# (os quatro pesos somam 1,0), entao a luminancia de CADA pixel oscila ±0,22 no pico e
	# ±0,081 no rms (rms = 0,22 x 0,370, com 0,370 = sqrt(Σv²/2) de SOURCE). O grão do atlas e
	# uma mancha de 16 px num bloco — contraste cheio num campo que bate em todo pixel leria
	# lixa em cima da agua.
	"cap_gain": 0.22,
	# Amplitude FISICA do capilar, em metros — nao ganho de efeito. E o que multiplica o
	# gradiente fechado das quatro cruzas para virar declive da normal: 1,2 cm sobre
	# comprimentos de 0,71 a 0,31 m dao declive de ate 0,012 x 12,98 = 0,156 (tan 8,9°) no pico
	# e 0,012 x 4,59 = 0,055 (3,2°) no rms — um raio espelhado num pixel de crista deita ~18°,
	# que e o porte em que o sol quebra em estilhaco na agua parada em vez de manchar. Mora ao
	# lado do `wave_amp` de 11 cm (a onda grande) e nao do `grana_gain` porque e altura de
	# superficie que a normal declara, nao tinta.
	"cap_amp": 0.012,
	# §3.4: os tres compradores de `COLOR.a`, todos dentro do `fragment()`. O numero ao lado
	# de cada um diz qual deles ele paga — o que nao pode morar no `vertex()` e o escalar **de
	# celula**: a sonda mediu 442 pares de celulas de canal no MESMO plano de topo e a correnteza
	# differe ate 0,1905 entre os dois lados, entao onda por celula abriria costura, que e o que
	# a perna 23 §3.2 veda por construcao. Quem mora no vertex() e o vetor de **canto** (UV2,
	# media das quatro celulas), que e igual para os quads que dividem o canto — e o que faz a
	# correnteza virar movimento sem custurar a superficie.
	# 1) a paleta. `river_color` e o tom do canal, `river_gain` e quanto ele puxa com `a` = 1.
	# Teal de agua correndo com sedime, nao o azul-parado de `deep_color`: o rio e mais verde
	# e mais morto que o lago, e e isso que o dono pediu ver ("cor de rio quando for rio").
	"river_color": Color(0.10, 0.33, 0.38),
	"river_gain": 0.70,
	# 2) o tremeluzir. Ganho sobre a caustica, que e o unico termometro de movimento que o
	# fragment tem; o `a` amplia o brilho e aperta e acelera o passo do padrao. 0,40 e o resto
	# do que `caustic_gain` deixou: com o rio a correnteza ainda dobra o tremeluzir contra a
	# agua parada, mas o dobre incide sobre 0,16 e nao sobre 0,35 — o produto e brilho de agua
	# molhada, nao a emissao que pintava laminas.
	"current_gain": 0.40,
	# 3) a espuma. Porte das cristas que so existem onde ha correnteza; com `a` = 0 o termo
	# morre multiplicado por zero e a agua parada nao espuma.
	"river_foam": 0.45,
	# A correnteza do §3.4 virou movimento: `flow_scroll` e a constante que transforma o
	# numero sem dimensao do `flow_at` (0,28..1 no canal) em metros por segundo de padrao
	# viajando rio abaixo. Nao e ajuste de gosto — e a velocidade a que as cristas das proprias
	# harmonicas do `vertex()` ja passam, peso por peso de amplitude:
	#   K1: 1,15 x 1,0 / (1,10 x 1,6) = 0,653 m/s  x 0,55
	#   K2: 1,15 x 1,3 / (0,85 x 1,6) = 1,099 m/s  x 0,45
	#   K3: 1,15 x 1,7 / (0,990 x 1,6) = 1,234 m/s x 0,30
	#   media ponderada = (0,359 + 0,495 + 0,370) / 1,30 = 0,94 m/s
	# Com esse numero o tombo e o brilho correm junto com a onda que os carrega; com qualquer
	# outro, o rio desliza a uma cadencia propria da superficie que ele mesmo desenha. Duas
	# consequencias medidas na mesma aritmetica: a 60 Hz o deslocamento por quadro e 1,6 cm
	# (nada de estroboscopia num quad de 1 m) e num tronco maduro o padrao anda 9,4 m a cada
	# 10 s, que e o "esta correndo" que o dono pediu ver.
	"flow_scroll": 0.94,
	# §3.10e: o porte da chuva na superficie. Zero no boot e escrito pelo `Weather` atraves
	# do sink do §3.10a — o mesmo caminho que leva o `molhado` ao opaco, porque o clima que
	# faz a poça picotar e o clima que escurece a pedra, nao um segundo termometro.
	"chuva": 0.0,
	# O branco do fluido (dossie 29): banho no plano de topo e filete que desce na parede. Os dois
	# números acima na SOURCE, com a aritmética do `AER_FALL`/`AER_DECAY` que os fundamenta.
	"aer_base": 0.80,
	"aer_streak": 0.55,
}

const SOURCE: String = """shader_type spatial;
// blend_mix + escreve ALPHA = passe transparente, igual ao StandardMaterial3D que
// esta perna substitui; cull_disabled preserva o que o mesher ja decidia para LIQUID
// (ele emite a face contra AIR nos dois lados, inclusive a de baixo).
render_mode blend_mix, cull_disabled, specular_schlick_ggx;

uniform sampler2D atlas : filter_linear_mipmap, repeat_disable;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
// A aeração do dossie 29: um texel por coluna de MUNDO (x, z), L8, escrita pelo `WaterSim` e
// entregue por `WaterFx` uma unica vez. `hint_default_black` e o guarda-chuva: se algum caminho
// esquecer de ligar a textura, o campo chega ZERO — e o contrario disso (agua branca no vale
// inteiro, que e o fallback claro de um sampler solto) morreria aqui, por declaracao, e nao por
// confianca no chamador.
uniform sampler2D aeration : hint_default_black, filter_linear, repeat_disable;

uniform vec4 shallow_color : source_color = vec4(0.34, 0.62, 0.63, 1.0);
uniform vec4 deep_color : source_color = vec4(0.015, 0.10, 0.14, 1.0);
uniform vec3 sun_dir = vec3(0.0, 1.0, 0.0);
uniform float wave_amp = 0.11;
uniform float wave_freq = 1.6;
uniform float wave_speed = 1.15;
uniform float fresnel_bias = 0.02;
uniform float refract_strength = 0.055;
uniform float reflect_strength = 0.38;
uniform float foam_width = 0.60;
uniform float absorb_per_block = 0.30;
uniform float caustic_gain = 0.16;
uniform float caustic_freq = 0.55;
// Quanto do contraste do tile de 16 px fica no resultado. O granulado nao advecta (SOURCE,
// no `texture(atlas, UV)`), a onda advecta: em 1,0 a grade parada por cima do movimento e o
// que faz o quadro ler caixa texturizada em vez de agua.
uniform float grana_gain = 0.45;
// Os dois do capilar do plano de topo (TUNING): `cap_gain` e o quanto de luminancia o traco
// pinta no lugar do tile, `cap_amp` e a altura em metros que a normal declara ter.
uniform float cap_gain = 0.22;
uniform float cap_amp = 0.012;
// Os tres compradores do §3.4 moram todos no fragment: a cor, o tremeluzir e a espuma do rio.
// `COLOR.a` e a correnteza que a malharia escreve (0 no lago, RIVER_FLOW_MIN..1 no canal).
uniform vec4 river_color : source_color = vec4(0.10, 0.33, 0.38, 1.0);
uniform float river_gain = 0.70;
uniform float current_gain = 0.40;
uniform float river_foam = 0.45;
// Quantos metros por segundo o padrao viaja rio abaixo por unidade de correnteza. Derivado
// da velocidade de crista das proprias harmonicas (TUNING), nao chutado: e o numero que faz o
// tombo, o brilho e a espuma correrem na cadencia da onda que os carrega.
uniform float flow_scroll = 0.94;
// §3.10e: o alvo do `Weather`, 0…1, escrito pelo sink do §3.10a. Com zero o `vertex()`
// devolve exatamente o que devolvia na Fase 1 — a reação é soma, não substituição, e é isso
// que faz um vale seco não gastar nada novo no passe.
uniform float chuva = 0.0;
// Os dois ganhos do branco que o fluido carrega (dossie 29). A aeração chega 0..1 do campo e e
// divida em dois portes, porque o plano de topo e a parede tem problemas diferentes:
//
// * `aer_base` e o banho no plano — a poça de mergulho. Com `AER_FALL = 64` por bloco descido
//   (`water_sim.gd`), uma queda de quatro blocos satura o texel em UM passo e o decaimento de
//   `AER_DECAY = 8` por passo de 20 Hz leva 255/8 = 32 passos = 1,6 s para secar: o branco fica
//   depois da particula, que e a ordem que o olho espera. 0,80 e o teto desse banho — acima dele
//   a poça passa a nevasca, e a nevasca ja tem dono (`fina`/`grossa` vao a 1,0 na crista).
// * `aer_streak` e o filete na parede, multiplicado por um campo que DESCE. Menor de proposito:
//   a parede e o pano visto de lado, com o pano atras (`wall * body` pesa a refracao), e branco
//   de 0,80 ali pintaria uma chapa de neve em vez de agua em movimento. 0,55 e o que sobra da
//   soma com a espuma de crista ja existente sem engolir o tile do rio.
uniform float aer_base = 0.80;
uniform float aer_streak = 0.55;

// k1 corre em +X, k2 em +Z, k3 na diagonal. A terceira existe porque a soma das
// duas primeiras e listras paralelas: com um quad de 4 cantos por celula, listra
// paralela vira rampa.
const vec2 K1 = vec2(1.10, 0.00);
const vec2 K2 = vec2(0.00, 0.85);
const vec2 K3 = vec2(0.70, 0.70);
// A quarta entra na mesa so com chuva > 0. |K4| = 3,50 vezes o `wave_freq` de 1,6 da
// cerca = 5,60 rad/m, ou seja comprimento de onda de 1,12 m: um picotado por celula, nao
// uma areia de meio metro que o tile de 16 px nao seguraria. A diagonal (2,60 ; 2,35) e
// escolhida por nao ser paralela a nenhuma das tres — listra paralela em quad de quatro
// cantos lee como rampa, e e o mesmo motivo pelo qual a K3 existe.
const vec2 K4 = vec2(2.60, 2.35);
// Amplitude menor que a base, como pede o §3.10e: 0,30 x a soma das harmonicas sobre os
// 0,11 de `wave_amp` = ate 3,3 cm de picotado contra os 4,8 cm da onda de sempre.
const float RAIN_GAIN = 0.30;

// h com as derivadas espaciais na mesma passada. O NORMAL vem do closed form,
// nao de diferenca finita, porque o custo e identico e a regularidade nao pode
// depender do tamanho do triangulo (§3.2).
//
// A gota entra aqui, e nao num segundo `wave()`, exatamente pela linha de cima: somar a
// altura sem somar a derivada faria a sombra do plano de topo mentir sobre o que o
// deslocamento fez. Com o par zero o `if` nao roda e os tres numeros sao os da Fase 1.
//
// O nome do parametro e `gota` e nao `chuva` porque o GLSL nao admite que um parametro
// esconda o global de mesmo nome: `float chuva` no contrato de `wave()` devolve
// `SHADER ERROR: Redefinition of 'chuva'` na hora em que o material monta, impresso quatro
// vezes na suíte e silencioso em qualquer documento — furo #50 com dentes.
vec3 wave(vec2 f, float t, float gota) {
	float a1 = dot(K1, f) * wave_freq + t;
	float a2 = dot(K2, f) * wave_freq - 1.3 * t;
	float a3 = dot(K3, f) * wave_freq + 1.7 * t;
	float s = 0.3333333;
	float h = (0.55 * sin(a1) + 0.45 * sin(a2) + 0.30 * sin(a3)) * s;
	float dx = (0.55 * K1.x * cos(a1) + 0.30 * K3.x * cos(a3)) * s * wave_freq;
	float dy = (0.45 * K2.y * cos(a2) + 0.30 * K3.y * cos(a3)) * s * wave_freq;
	if (gota > 0.0) {
		// 4,3 x a cadencia da base: o picotado corre mais rapido do que a onda que o
		// carrega, que e o que faz chover na superficie em vez de o lago inteiro balancar
		// mais.
		float a4 = dot(K4, f) * wave_freq + 4.3 * t;
		h += sin(a4) * s * gota * RAIN_GAIN;
		dx += K4.x * cos(a4) * s * wave_freq * gota * RAIN_GAIN;
		dy += K4.y * cos(a4) * s * wave_freq * gota * RAIN_GAIN;
	}
	return vec3(h, dx, dy);
}

// Distancia ao longo do -Z da camera para o pixel uv. O depth nao e linear; o
// trecho e o documentado (screen-reading): INV_PROJECTION_MATRIX sobre (uv*2-1, d).
// A matriz entra por parametro porque os embutidos do shader so existem dentro de
// vertex() e fragment(): lida dentro de uma funcao propria, o parser responde
// "Unknown identifier" — medido no log da suíte, nao em documentacao.
float depth_at(vec2 uv, mat4 inv_proj) {
	float d = textureLod(depth_tex, uv, 0.0).r;
	vec4 upos = inv_proj * vec4(uv * 2.0 - 1.0, d, 1.0);
	return -(upos.xyz / upos.w).z;
}

// Duas ondas que se cruzam, elevadas ao cubo: o cubo afina o feixe, sem ele a
// caustica e uma listra larga.
float caustic(vec2 q, float t) {
	float a = sin(q.x + t) + sin(q.y * 1.13 - t * 1.21);
	float b = sin((q.x + q.y) * 0.91 + t * 0.73) + sin((q.x - q.y) * 1.07 - t * 0.97);
	return pow(clamp((a + b) * 0.25 + 0.5, 0.0, 1.0), 3.0);
}

// O branco que desce pela parede (dossie 29). Nao e a `caustic` com o sinal trocado: la dois dos
// tres termos verticais sobem, o que numa cachoeira le neve escorrendo para cima. Aqui as tres
// frequencias descem: omega e k_y tem o mesmo sinal, entao dy/dt = -omega/k_y sai negativo.
//
// As velocidades nao sao chutadas: 12,13/1,75 = 6,93, 12,05/1,23 = 9,80 e 12,12/1,01 = 12,00
// m/s, que e sqrt(2 · 24 · h) para h = 1, 2, 3 blocos — os 24 m/s² do `gravity` de `voxel_body.gd`
// e a mesma aritmetica que `WaterFx.queda_na_agua` usa para o salpico. O pow(..., 2.0) afina o
// traco, como o cubo faz na caustica.
float streak(vec2 q, float t) {
	float a = sin(q.y * 1.75 + q.x * 2.40 + t * 12.13) + sin(q.y * 1.23 - q.x * 1.10 + t * 12.05);
	float b = sin(q.y * 1.01 + q.x * 3.30 + t * 12.12);
	return pow(clamp((a + b) * 0.3334 + 0.5, 0.0, 1.0), 2.0);
}

// Porte do que o pixel segura. Um traco de |k| rad/m muda de fase, num pixel de |dv| metros,
// ate |k| x |dv| (limite superior: usa o modulo do vetor, nao a projecao dele na direcao do
// pixel, entao o corte e conservador). Passando de meio comprimento de onda por pixel o
// amostrador nao distingue o traco do tremelicado, entao ele morre AQUI, por frequencia, e
// nao por distancia a camera — que e outra grandeza: uma parede de agua a 3 m tem pixel fino
// e um lago a 3 m tem o mesmo pixel sobre uma area muito maior.
float vive(float k, vec2 dv) {
	return clamp(1.0 - k * length(dv) / 3.14159, 0.0, 1.0);
}

// O capilar que substitui o tile no plano de topo: quatro cruzas em coordenada de MUNDO com
// h e gradiente na MESMA passada, no contrato do `wave()` do vertex() — somar altura sem
// somar derivada faria o brilho desmentir o desenho, e e por isso que a funcao devolve vec3.
//
// |k| = 8,90 / 11,28 / 16,86 / 20,28 rad/m, ou seja comprimentos de 0,706 / 0,557 / 0,373 /
// 0,310 m. O cruzamento fisico capilar-gravidade esta em 1,7 cm (2*pi*sqrt(0,072/9810)) e
// nenhum pixel deste jogo segura isso a dez metros: o que se desenha e a faixa que o
// amostrador aceita, e o resto morre em `vive` por construcao, nao por gosto.
//
// Os pesos 0,36 / 0,28 / 0,20 / 0,16 somam 1,0 e vao caindo com a frequencia porque a altura
// de uma onda capilar cai com o quadrado do comprimento de onda. Desses mesmos pesos sai a
// aritmetica que os dois uniformes declarados contam: num ponto fixo o campo oscila com rms
// sqrt(Σ v²/2) = sqrt(0,2736/2) = 0,370 (pico 1,0) e o gradiente soma no maximo
// Σ v|k| = 3,20 + 3,16 + 3,37 + 3,24 = 12,98 rad/m, com rms sqrt(42,14/2) = 4,59.
//
// Cada cruzas leva o PROPRIO omega, nao um escalar comum: ω = sqrt(g k + σ k³/ρ) com
// g = 9,81, σ = 0,072 N/m, ρ = 1000 kg/m³ da agua doce, e o multiplicador de `t` e ω / 1,15
// porque `t` chega aqui ja vezes `wave_speed`:
//   |k| =  8,90 -> ω = sqrt(87,34 + 0,05) =  9,35 ->  8,13 -> v_fase 1,05 m/s, 1,49 Hz
//   |k| = 11,28 -> ω = sqrt(110,60 + 0,10) = 10,52 ->  9,15 -> v_fase 0,93 m/s, 1,67 Hz
//   |k| = 16,86 -> ω = sqrt(165,35 + 0,34) = 12,87 -> 11,19 -> v_fase 0,76 m/s, 2,05 Hz
//   |k| = 20,28 -> ω = sqrt(198,92 + 0,60) = 14,12 -> 12,28 -> v_fase 0,70 m/s, 2,25 Hz
// O termo capilar e o de menos nesta faixa (0,60 contra 199 do gravitacional no traco mais
// fino): 1,7 cm e o crossover, e nada aqui e de 1,7 cm. O que a dispersao faz e o ponto — com
// um omega so para as quatro o conjunto seria uma onda nao-dispersiva, que traduz rigidamente,
// e rigido traduzindo e exatamente a textura colada que esta perna veio tirar do plano de topo.
// Com omegas diferentes as cruzas se refazem no mesmo lugar: o desenho bate em vez de deslizar.
// Os sinais alternam (+ − + −) de proposito: metade das componentes corre contra o proprio
// vetor de onda e e isso que dobra o numero de batimentos do campo.
vec3 capilar(vec2 p, vec2 dv, float t) {
	vec2 k1 = vec2( 8.40,  2.95);
	vec2 k2 = vec2(-3.40, 10.75);
	vec2 k3 = vec2(15.40, -6.85);
	vec2 k4 = vec2( 5.20, 19.60);
	float v1 = vive( 8.90, dv) * 0.36;
	float v2 = vive(11.28, dv) * 0.28;
	float v3 = vive(16.86, dv) * 0.20;
	float v4 = vive(20.28, dv) * 0.16;
	float a1 = dot(p, k1) + t * 8.13;
	float a2 = dot(p, k2) - t * 9.15;
	float a3 = dot(p, k3) + t * 11.19;
	float a4 = dot(p, k4) - t * 12.28;
	float h = v1 * sin(a1) + v2 * sin(a2) + v3 * sin(a3) + v4 * sin(a4);
	vec2 g = v1 * k1 * cos(a1) + v2 * k2 * cos(a2) + v3 * k3 * cos(a3) + v4 * k4 * cos(a4);
	return vec3(h, g.x, g.y);
}

void vertex() {
	// So os vertices do plano de topo de um bloco sem agua em cima se movem, e o
	// deslocamento e funcao exclusiva do XZ de mundo: dois quads que dividem o
	// mesmo canto dividem o mesmo numero, entao nao existe costura por construcao
	// (§3.2). O mesher nao roda transform em nenhum chunk, mas a conta e feita em
	// mundo para nao depender dessa ausencia.
	//
	// Nao ha saida antecipada: `return` em processor e rejeitado pelo parser
	// ("Using 'return' in the 'vertex' processor function is incorrect"), medido no
	// log da suíte. Por isso o corpo inteiro mora dentro do teste da mascara.
	if (COLOR.r > 0.0) {
		vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		// Advect: a altura que este canto tem em t e a que o padrao tinha em t = 0 na posicao
		// de onde a agua veio — `wp.xz - v * t`. O canal e o UV2 da malharia, que e o valor do
		// CANTO (media das quatro celulas, `water_corner_vel`) e nao o da celula: os quads que
		// dividem um canto subtraem exatamente o mesmo deslocamento, entao a continuidade do
		// §3.2 — dois quads no mesmo canto dividem o mesmo numero — continua valendo com a
		// correnteza ligada, que e exatamente o que o `COLOR.a` por celula nao garantia e por
		// isso nunca entrou aqui. Lago e mar tem UV2 = zero e caem na expressao exata da
		// perna 26.
		//
		// A normal nao ganha termo: dx e dy vem do closed form da MESMA funcao deslocada, e
		// transladar o argumento nao muda a derivada espacial — a sombra do plano de topo
		// continua dizendo a verdade sobre o deslocamento (§3.2), sem diferenca finita.
		vec3 w = wave(wp.xz - UV2 * flow_scroll * TIME, TIME * wave_speed, chuva);
		VERTEX.y += COLOR.r * wave_amp * w.x;
		if (COLOR.b <= 0.0) {
			// Plano de topo: a normal da face ja vem gravada pela malharia e, com a
			// lamina do §3.2, ela e a normal do PROPRIO quad inclinado — nao do plano
			// horizontal de antes. Entao aqui ela se perturba, nao se substitui: com
			// g = (0,1,0) a expressao e algebricamente identica a que estava, e essa
			// igualdade e o que protege a banda de indiferenca das checagens velhas.
			// O teste de `b` continua explicito porque "a normal de um muro e a normal
			// do muro" e uma propriedade que nao pode depender de um produto dar zero
			// por acaso: na lateral g.y = 0 e a perturbacao seria nula so de numero.
			vec3 g = normalize(NORMAL);
			NORMAL = normalize(vec3(g.x - wave_amp * w.y * g.y, g.y, g.z - wave_amp * w.z * g.y));
		}
	}
}

void fragment() {
	vec3 N = normalize(NORMAL);
	vec3 V = normalize(VIEW);
	float wall = COLOR.b;
	// G veio em quartos de bloco: 4 blocos ou mais e o teto da coluna (§3.3).
	float col_blocks = COLOR.g * 4.0;
	// A correnteza do §3.4 vem no alfa: 0 no lago e no mar, RIVER_FLOW_MIN..1 no canal. Os
	// tres compradores que a consomem estao todos abaixo, no fragment — a clausula medida do
	// dossie 26 e que nenhum deles pode morar no vertex(), onde o degrau entre celulas
	// vizinhas do mesmo plano abriria costura na superficie.
	float rio = clamp(COLOR.a, 0.0, 1.0);
	// Compra o capilar ANTES do grao e antes do Fresnel: a altura dele e o que inclina a
	// normal, e a normal e o que decide refracao, reflexao e o lobo especular do engine.
	float topo = 1.0 - wall;
	// Coordenada de MUNDO do pixel, e o MESMO advectar do `vertex()` — mesmo canal UV2, mesma
	// constante `flow_scroll`. O que as duas superficies tem de compartilhar e o carreamento: se
	// o traco fino fosse arrastado por outra velocidade, ele descolaria da agua por onde a agua
	// passa. O que ele NAO compartilha e o omega (SOURCE, em `capilar`): a propria dispersao faz
	// isso, e e o que impede o campo de traduzir rigido como um papel de parede.
	vec3 wpos = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 rio_xz = wpos.xz - UV2 * flow_scroll * TIME;
	vec3 cap = capilar(rio_xz, fwidth(rio_xz), TIME * wave_speed);
	// A declividade que a GEOMETRIA ja tem, lida ANTES do capilar mexer na normal. `NORMAL`
	// chega do `vertex()` como normalize(0,1,0) - wave_amp·(w.y, 0, w.z), entao `N.xz` e o
	// closed form da onda grande — interpolado por CANTO, e por isso continua existindo a 20 m
	// enquanto o traco fino morre em `vive` quando o pixel nao segura o comprimento de onda.
	// Teto algebrico (todos os cossenos = 1, `wave()` de chao): |(0,605+0,21 ; 0,3825+0,21)| x
	// 0,33333 x 1,6 x 0,11 = 1,0075 x 0,53333 x 0,11 = 0,0591 — com chuva entra mais
	// 0,30·chuva·|(2,60 ; 2,35)|·x e o cociente passa de 1, que e o certo: chuva em canal
	// acelerado faz mais agua branca, e no lago o produto inteiro morre em `rio` = 0.
	float swell = clamp(length(N.xz) / 0.0591, 0.0, 1.0);
	// O declive entra SOMADO na normal, nunca substituindo: com `cap_amp` = 0 a expressao e
	// algebricamente a de antes, e o `topo` garante que a saia lateral — onde o cubo e o que o
	// dono quer ver — continua com a normal do proprio quad. Nao e a normal falsa que o dossie
	// 29 §6 veta: este e o closed form do MESMO campo que pinta a luminancia logo abaixo, a
	// mesma razao pela qual o `vertex()` nao usa diferenca finita.
	N = normalize(N + vec3(-cap.y, 0.0, -cap.z) * (cap_amp * topo));

	// O tile do atlas desenha o granulado da SAIA e NAO advecta, e isso e limite declarado, nao
	// esquecimento: os quatro tiles do rio sao pintados por fase `(y + int(x/4)) % periodo`
	// com periodos 8, 6, 4 e 3 (`voxel_atlas.gd:33-36`) — 6 e 3 nao dividem os 16 px do tile,
	// entao o padrao nao e periodico na borda e um scroll dentro do retangulo do atlas desenharia
	// uma emenda viajando (o #68 de novo, so que em movimento). E exatamente por isso que o
	// plano de topo nao espera o atlas: ele usa o capilar, que mora em coordenada de mundo e nao
	// tem emenda nenhuma para existir. Dono do scroll do albedo: re-derivar os quatro pintores
	// com periodo divisor.
	vec4 tile = texture(atlas, UV);
	// O tile modula o desenho, nao o tom: dividir pela luminancia propria mantem a
	// granulado do atlas sem escurecer duas vezes o que `shallow`/`deep` ja pintam.
	float med = max(dot(tile.rgb, vec3(0.3333333)), 0.05);
	vec3 grana_parede = mix(vec3(1.0), tile.rgb / med, grana_gain);
	// `cap.x` ja vem normalizado em -1..1 (os quatro pesos somam 1,0), entao o produto e a
	// luminancia que o traco pinta, na mesma forma multiplicativa que o tile tinha.
	vec3 grana = mix(grana_parede, vec3(1.0 + cap_gain * cap.x), topo);

	// Schlick com f0 = fresnel_bias.
	float ndv = max(dot(N, V), 0.0);
	float fres = fresnel_bias + (1.0 - fresnel_bias) * pow(1.0 - ndv, 5.0);

	// Espessura lida da cena (o leito ja passou pelo passe opaco) com a coluna
	// geometrica ao lado: onde o depth nao alcanca, G segura a cor (§3.5).
	//
	// Na face vertical o `atras` nao e agua atras de agua: e a encosta, o vale ou o nada do outro
	// lado do pano. Ler essa distancia como caminho optico empurrava todo pano de cachoeira ao teto
	// da rampa — o azul-escuro de aquario que o dono mostrou — e a opacidade junto. Uma parede ve a
	// propria coluna, que e o que ela tem de agua. O plano de topo (B = 0) continua no `esp` de
	// sempre: atras dele so ha o leito, que e exatamente o que a rampa queria medir.
	float atras = depth_at(SCREEN_UV, INV_PROJECTION_MATRIX);
	float esp = max(atras + VERTEX.z, 0.0);
	float blocos = mix(esp, col_blocks, wall);
	// Meia coluna por face, e a conta e esta: `cull_disabled` desenha os dois lados do mesmo
	// triângulo e o passe transparente nao escreve depth entre eles, entao os dois fragments de
	// uma mesma lamina tem o MESMO `esp` e a MESMA transmitancia. O pixel recebe o produto, e
	// produto de exp(-k d) consigo mesmo e exp(-2 k d) — o dobro do percurso que a coluna tem.
	// Medido em k = 0,30 e d = 4 blocos: o leito ficava em 9,1 % do pixel (1 - 0,301^2) e passa
	// a 30,1 %, que e exatamente o exp(-1,2) de Beer-Lambert da coluna inteira. "Nao entra onde
	// deveria entrar" comeca por aqui: sem o fundo visivel, a agua nao tem volume nenhum.
	float body = clamp(1.0 - exp(-absorb_per_block * blocos * 0.5), 0.0, 1.0);
	// Comprador 1: a paleta. O corpo do lago e a mesma rampa shallow->deep de sempre, puxada
	// para o tom do canal conforme a correnteza; o granulado vem depois da mistura, entao a
	// listra dos tiles 23..26 continua desenhando por cima da cor, como o tile 9 faz no lago.
	vec3 lago = mix(shallow_color.rgb, deep_color.rgb, body);
	vec3 corpo = mix(lago, river_color.rgb, rio * river_gain) * grana;

	// Refracao: uma amostra da tela deslocada pela normal em perspectiva, ESCALADA pela
	// transmitancia que ja pinta o corpo — nao pelo corpo inteiro. A diferenca e o defeito:
	// multiplicar por `corpo` escala o leito e a agua pela mesma conta, entao o contraste
	// RELATIVO do fundo nao cai com a coluna, so o tom. Medido na sonda de espectro desta
	// passada, o caminho do mip esta morto (`textureLod` com lod ate 3,7 nao borra nada na
	// `hint_screen_texture` do 4.7 Forward+), entao a unica grandeza que decide quanto leito
	// sobrevive e esta aqui. `trans = 1 - body` e identidade, nao mais uma conta: `body` e
	// clamp(1 - exp(-k d), 0, 1) e o clamp e nao-op para k, d >= 0.
	vec2 refr_uv = clamp(SCREEN_UV + N.xy * refract_strength * (1.0 - fres),
		vec2(0.002), vec2(0.998));
	float trans = 1.0 - body;
	vec3 atras_cena = corpo * mix(vec3(1.0), textureLod(screen_tex, refr_uv, 0.0).rgb, trans);
	// A parede nao ve o leito atras de si, mas tambem nao e uma chapa: ela e agua com a altura da
	// propria coluna, e `body` ja e a conta disso. Sem o peso, a face lateral de uma lamina de um
	// bloco sai com a MESMA cor saturada da face de cinco — e e assim que o rio inteiro passa a
	// ler como paine de vidro azul, o defeito do print do dono. Com o peso, a lamina rasa refrata
	// (body 0,139 a um bloco com k = 0,30) e so o trecho fundo devolve corpo (0,528 a cinco).
	vec3 refratado = mix(atras_cena, corpo, wall * body);

	// Reflexao: um passo ao longo do raio espelhado a partir do fragmento, com a
	// distancia dele como estimativa do ponto virtual. Amostra unica, nao o SSR do
	// engine (§3.4) — e e isso que o braço rejeitado da pagina registra.
	vec3 R = reflect(-V, N);
	float rd = max(-VERTEX.z, 0.75);
	vec4 clip = PROJECTION_MATRIX * vec4(VERTEX + R * rd, 1.0);
	vec3 refletido = corpo;
	if (clip.w > 0.001) {
		vec2 ruv = clip.xy / clip.w * 0.5 + 0.5;
		if (ruv.x > 0.0 && ruv.x < 1.0 && ruv.y > 0.0 && ruv.y < 1.0) {
			refletido = textureLod(screen_tex, ruv, 0.0).rgb * grana;
		}
	}
	vec3 base = mix(refratado, refletido, clamp(fres * reflect_strength, 0.0, 1.0));

	// A caustica e o tremeluzir do corpo e nada mais, desde esta passada: ela ja foi a
	// compradora 3 da espuma do rio, e o porte de ~11 m do padrao de interferencia (SOURCE,
	// em `caustic`) e o contrario do porte onde a agua quebra — foi assim que os blobs brancos
	// que o dono mostrou entraram no quadro.
	float sol_alto = smoothstep(0.20, 0.55, sun_dir.y);
	// Comprador 2: o tremeluzir. Com `rio` = 0 os tres fatores sao exatamente os da Fase 1
	// (frequencia, cadencia e ganho originais); a correnteza aperta o passo em XZ, acelera o
	// tempo e amplia o brilho — tudo por pixel, nenhum vertice se move por causa dele.
	//
	// O `rio_xz` e o mesmo que o capilar acima ja advectou na mesma passada (mesmo canal UV2,
	// mesma constante), entao caustica, capilar e onda correm juntas rio abaixo. Separadas elas
	// nao correm: cada uma tem o seu proprio passo interno, e so o arrasto e compartilhado.
	float cac_field = caustic(rio_xz * caustic_freq * (1.0 + 0.25 * rio), TIME * (0.9 + 1.1 * rio));
	// Agua correndo pega luz do ceu inteiro, nao so do disco: por isso o rio tremeluz com o
	// sol baixo, onde o lago parado nao tremeluz.
	float cac = cac_field * max(sol_alto, 0.8 * rio) * caustic_gain * (1.0 + current_gain * rio);

	// Espuma de margem: lenol fino atras deste pixel. Na lateral, a espuma e a
	// linha d'agua -- o mask interpolado do topo para a base do quad marca
	// justamente a altura em que o corpo entrou. Sem o canal B ela subiria pela
	// cachoeira inteira (§3.3).
	float margem = 1.0 - smoothstep(0.0, max(foam_width, 0.05), esp);
	float linha = wall * smoothstep(0.55, 0.98, COLOR.r);
	// Comprador 3: a espuma do rio, gateada pela CRISTA e nao pelo campo de caustica. Duas
	// bandas porque o rio tem dois portes de crista e so um deles sobrevive de longe: a grossa
	// e a geometria (λ 3,6 a 4,6 m), a fina e o capilar (λ 0,31 a 0,71 m). `cap.yz` e o
	// gradiente fechado das quatro cruzas e o maior valor que ele pode ter e Σ v|k| = 12,98
	// (SOURCE, em `capilar`), entao o quociente e a fracao de crista deste pixel.
	//
	// Os limiares saem da aritmetica dos proprios pesos, nao de chute. Banda fina: as quatro
	// componentes tem diregoes quase independentes, entao |g| e rayleigh com E|g|² = Σ(v|k|)²/2
	// = 21,07 (rms 4,59, ou 0,354 do teto) e P(crista > t) = exp(-(t·12,98)²/21,07) — 15 % a
	// 0,49, 3 % a 0,66, 0,3 % a 0,85. Banda grossa: E|g|² = 0,30 em unidades cruas, teto
	// 1,0075, rms/teto 0,544 e P = exp(-(t·1,0075)²/0,3003) — 17 % a 0,72, 5 % a 0,95. Cada
	// limiar desce com `rio` porque quebrar e questao de velocidade, nao de forma: no canal
	// lento so a cauda espuma, na corredeira o rio fica branco na crista. Agua parada segue sem
	// espuma por multiplicacao (`rio` = 0), nao por caminho de codigo novo.
	float crista = clamp(length(cap.yz) / 12.98, 0.0, 1.0);
	float fina = smoothstep(mix(0.85, 0.49, rio), 1.0, crista);
	float grossa = smoothstep(mix(0.95, 0.72, rio), 1.0, swell);
	float corredeira = rio * max(fina, 0.6 * grossa) * river_foam * (1.0 - wall);
	// Comprador 4 da MESMA espuma: o branco que a aeração do fluido carrega. Entra no `max` e nao
	// num canal novo de proposito — ALBEDO, ROUGHNESS, SPECULAR, EMISSION e ALPHA ja consomem
	// `foam`, entao a bolha herda as cinco respostas opticas do branco (Mie) sem que o shader
	// declare mais um output e sem que a malharia ganhe um canal.
	//
	// O `auv` e em coordenada de MUNDO com meio texel: sem o +0,5 o pixel na borda de uma coluna
	// le a media de duas colunas vizinhas, e e justamente isso que faz um campo de 1 texel/1 m
	// ler xadrez em vez de agua. `textureSize` carrega a dimensao do campo dentro do sampler — em
	// vez de um `uniform vec2` que o boot teria de manter em dia com o mundo.
	//
	// O filete so pesa na PAREDE (`wall`), e na direcao ao longo da face, a que o normal NAO
	// aponta: uma face de normal em X corre no Z. Na horizontal o banho `aer_base` vem do plano de
	// topo, onde a propria interpolacao bilinear do L8 faz o contorno. Com `aer` = 0 o termo inteiro
	// desaparece e o fragment volta a ser o da Fase 1 — e isso que a sonda de janela confere.
	vec2 auv = (wpos.xz + 0.5) / vec2(textureSize(aeration, 0));
	float aer = clamp(texture(aeration, auv).r, 0.0, 1.0);
	float along = mix(wpos.x, wpos.z, step(abs(N.z), abs(N.x)));
	vec2 esco = vec2(along, mix(wpos.z, wpos.y, wall));
	float branco = clamp(aer * max(aer_base * topo, aer_streak * wall * streak(esco, TIME)), 0.0, 1.0);
	float foam = clamp(max(max(max(margem * (1.0 - wall * 0.85), linha * 0.7), corredeira), branco), 0.0, 1.0);
	base = mix(base, vec3(0.92, 0.96, 0.98) * grana, foam);

	ALBEDO = base;
	// 0,16 e nao 0,06 no corpo: a superficie tem quatro cantos por celula de 1 m, entao o lobo
	// especular do engine — que e o que faz o "disco" — se espelha numa faceta do tamanho de um
	// bloco. Com roughness de agua parada em labirinto de facetas planas o sol vira moleta branca
	// pintada no rio; 0,16 e o minimo em que o brilho cobre mais de uma celula e continua vidro.
	ROUGHNESS = mix(0.16, 0.60, foam);
	SPECULAR = mix(0.5, 0.25, foam);
	// A caustica e luz somada no corpo, nao albedo: ela so aparece onde ha plano de
	// topo (a parede nao ve o fundo do lago).
	EMISSION = corpo * cac * (1.0 - wall) + vec3(0.03, 0.05, 0.06) * foam;
	// O alfa vinha do pixel: o atlas gravava 0,72 em todo tile de agua, entao a laminha de vinte
	// centimetros e o fundo do lago saiam com a MESMA opacidade, e o `cull_disabled` desenha a face
	// de tras da mesma caixa — 0,72 sobre 0,72 da 0,92 e a agua vira vidro de aquario. Passa a ser a
	// mesma transmitancia de Beer-Lambert que ja decide a cor: volume faz opacidade, e as duas faces
	// de um mesmo corpo se compoem como transmitancias que se multiplicam, que e a aritmetica da luz
	// atravessando agua. E o tile deixa de carregar a constante (`voxel_atlas.gd`), porque um canal
	// pintado e lido por ninguem e a classe do #43/#67 do outro lado da mesa.
	ALPHA = clamp(mix(body + foam * 0.35, 0.98, fres * reflect_strength), 0.0, 1.0);
}
"""


## O campo zerado que `params()` entrega quando ainda nao existe `WaterSim` na mesa — o
## boot, e a suíte rodando `params(null, ...)` sem contexto de render. Nao e um placebo:
## o `aer = 0` devolve exatamente o fragment da Fase 1, entao quem nunca liga a textura
## ve agua sem branco, que e a ausencia honesta, e nao agua branca no vale inteiro.
static var _blank: ImageTexture = null


static func blank_field() -> ImageTexture:
	if _blank == null:
		var img := Image.create(1, 1, false, Image.FORMAT_L8)
		img.fill(Color(0, 0, 0, 1))
		_blank = ImageTexture.create_from_image(img)
	return _blank


## O dicionario que da origem aos nomes gravados e aos valores. `atlas` aceita `null`
## justamente para a suíte poder ler a lista de nomes sem ter um contexto de render.
static func params(atlas: Texture2D, sun_dir: Vector3) -> Dictionary:
	var p: Dictionary = TUNING.duplicate()
	p["atlas"] = atlas
	p["sun_dir"] = sun_dir
	p["aeration"] = blank_field()
	return p


static func written_uniforms() -> PackedStringArray:
	var out := PackedStringArray()
	for k: String in TUNING:
		out.append(k)
	out.append("atlas")
	out.append("sun_dir")
	out.append("aeration")
	return out


## O outro lado da testemunha: os nomes que a SOURCE declara. Parseia a constante em
## vez de repetir a lista, senao a checagem conferiria um numero contra ele mesmo.
static func declared_uniforms() -> PackedStringArray:
	var re := RegEx.new()
	re.compile("^uniform\\s+\\w+\\s+(\\w+)\\s*[:=]")
	var out := PackedStringArray()
	for line: String in SOURCE.split("\n"):
		var m := re.search(line.strip_edges())
		if m != null:
			out.append(m.get_string(1))
	return out


static func build_material(atlas: Texture2D, sun_dir: Vector3) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = SOURCE
	var mat := ShaderMaterial.new()
	mat.shader = sh
	var p := params(atlas, sun_dir)
	for k: String in p:
		mat.set_shader_parameter(k, p[k])
	return mat
