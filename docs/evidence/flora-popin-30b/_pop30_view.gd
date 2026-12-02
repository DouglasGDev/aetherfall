extends SceneTree
## Sonda do pop-in e das laminas gigantes (queixa do dono, 2026-12-02: "ta com popins, bug visual
## depois que foi mexido nisso" e o quadro seguinte, com laminas de relva do tamanho de um predio
## cortando o ceu). Headless nao exercita o `RenderingDevice`, entonces nada na suite pode dizer o
## que o quadro mostra -- esta sonda e a unica testemunha, e ela existe para responder UMA pergunta
## com numero: de qual corpo vem a folha.
##
## O metodo e o da sonda da perna 29 (`_s29_view.gd`), com duas mudancas que a queixa exige. (1) O
## olho e o do JOGADOR: o quadro do dono e a primeira pessoa dele, nao um enquadramento que eu
## escolho sobre o rio. (2) O que se mede e a **assinatura de cor por braco**, nao a media do
## quadro -- a media ja foi lida em 29 e media rocha, nao o que estava em julgamento.
##
## Por que balde quantizado e nao "verde = g > r": a folha tem de ser identificada pelo quadro, nao
## pela minha hipotese. Quantizo a 4 bits por canal, escolho o MAIOR balde dominante-em-verde do
## pior enquadramento do passeio, e esse balde passa a ser o marcador. Cada braco devolve a fracao
## dele no mesmo angulo. Quatro hipoteses, quatro bracos, nenhum adjetivo:
##   `fx_off`      esconde os quatro `MultiMeshInstance3D` (corpo da flora; o campo continua vivo)
##   `campo_off`   `vegetation.ativo = false` (a porta de ablacao do estado, que tambem esconde o
##                 desenhador -- se os dois bracos derem o mesmo numero, a folha e flora e so o
##                 desenhador pode ser a causa)
##   `agua_some`   troca o shader da agua por um que nao desenha nada (material da lamina)
##   `terreno_off` esconde o no `Terrain` (todo o voxel: pedra, terra, relva do atlas)
##
## O passeio de 8 guinadas existe porque eu nao sei onde o dono estava: uma folha grande o bastante
## para preencher o quadro aparece em mais de uma guinada, e o angulo onde o marcador e maior e o
## angulo que os bracos julgam. Sem o passeio eu correria o risco de julgar um quadro sem folha.

const MAIN_SCENE: String = "res://src/main.tscn"
## 1280x720: a moldura do dono e 1920x1080, mas a regua aqui e a folha, e 720p cabe na janela sem
## escalar a UI por cima do enquadramento.
const LARGURA := 1280
const ALTURA := 720
## Stride de amostragem: 640 x 360 = 230 400 leituras por quadro. `get_pixel` e laço GDScript, e a
## sonda roda ~20 quadros; sem stride seriam 18 milhoes de chamadas no caminho da testemunha.
const PASSO := 2
## Rodape excluido da assinatura: hotbar, barra de vida e a mao do jogador sao UI e corpo do
## jogador, nao mundo. O `96` e a faixa que a HUD do dono ocupa embaixo no quadro de 720p.
const RODAPE := 96
const GUINADAS := 8

## O shader do `agua_some`: nada desenhado, nada projetado. So existe para a ablacao estrutural --
## um `float` uniforme nao apaga a geometria, e e a geometria que esta em julgamento.
const _SHADE_OFF := """shader_type spatial;
render_mode unshaded, shadows_disabled, blend_mix, depth_draw_never;
void fragment() {
	ALPHA = 0.0;
}
"""

## Os bracos da corrida 4. A corrida 3 ja respondeu *quem* (os pools 3 e 4, cada um sozinho, mexem o
## quadro enquanto `fx_off` esta quieto) e *o que nao e* (nenhuma escala acima do teto, nenhum NaN).
## O que falta e o **modo**: `congela` tira o `frame()` do ar para separar geometria parada de escrita
## continua, `congela_cN` mutila a vaga perto do olho **depois** de congelar — sem congelar, a escrita
## do tick seguinte re-cape o corte e o braco mede a si mesmo em vez de medir a distancia — e `ressinc`
## forca a reconstrucao completa para dizer se o buffer perdido e de escrita que nunca chegou.
const BRAS: Array = [
	"nada", "fx_off", "campo_off", "terreno_off", "agua_some",
	"so_1", "so_2", "so_3", "so_4", "congela",
	"publica_teto", "sombras_on", "reabre_cap", "loadflora",
]


## varrido de nos visiveis com corpo: **nenhum dos bracos da corrida 4 respondeu "de quem e a folha"**,
## porque todos eles julgam a flora por dentro (`_mmi`, `_col_de`, `vegetation_fx`). A folha pode ser de
## outro corpo da arvore — agua, chuva, um `MeshInstance3D` de debug, um `GPUParticles3D` — e nenhuma
## dessas peças esta no campo de visada do `_audita`, que so colhe `MultiMeshInstance3D` e so da pool.
## Este varrido e o oposto: percorre a arvore inteira, pega todo `VisualInstance3D` **visivel na arvore**
## (que e o que o render respeita, nao o `visible` do no sozinho) e ordena por volume da `global_aabb`.
## Um plao de relva do tamanho de um predio e uma caixa de volume grande com o centro a poucos metros do
## olho; uma lamina legitima de capim tem 0,55 m. A régua e o **volume em metros cubicos**, unidade que
## nenhum adjetivo consegue fraudar.
func _vizinho(quem: String) -> void:
	if _cam == null or not _cam.is_inside_tree():
		print("SONDA tag=%s VIZINHO%s sem_camera" % [_tag, quem])
		return
	var olho: Vector3 = _cam.global_position
	var caixa := AABB(olho - Vector3(8, 8, 8), Vector3(16, 16, 16))
	var achados: Array = []
	var flora: Array = []
	var total: int = 0
	var desenhados: int = 0
	var fila: Array = [_main]
	while not fila.is_empty():
		var n: Node = fila.pop_back()
		for c in n.get_children():
			fila.append(c)
		if not (n is VisualInstance3D):
			continue
		total += 1
		var vi: VisualInstance3D = n
		if not vi.is_visible_in_tree():
			continue
		desenhados += 1
		# O guarda `is GeometryInstance3D` **nao** decide esta leitura: `MultiMeshInstance3D` e filho de
		# `GeometryInstance3D` (`.tools/_mm_aabb_probe.gd`: `pai=GeometryInstance3D is GeometryInstance3D=true`)
		# e mesmo assim nao implementa a propriedade -- le-la ali e o `SCRIPT ERROR` que calou o varrido nas
		# duas corridas. `get()` e o unico caminho que devolve `<null>` em vez de estourar, entao a caixa
		# pedida e `global_aabb` **se ela existe naquele no**, senao e `get_aabb()` (virtual, local, honra o
		# `custom_aabb`) levada ao mundo pelo transform global -- que e o que `global_aabb` faz por dentro.
		var ga: Variant = vi.get("global_aabb")
		var bb: AABB = ga if ga is AABB else (vi.global_transform * vi.get_aabb())
		var v: float = bb.size.x * bb.size.y * bb.size.z
		# Um `MultiMeshInstance3D` **nunca** passa pelo filtro de volume: `get_aabb()` nele devolve caixa de
		# tamanho zero (medido no mesmo probe: `get_aabb()` = `(0,0,0,0,0,0)` com quatro instancias escritas),
		# porque a caixa da malha instanciada nao entra no calculo. Sem esta excecao o plao de relva que se
		# procura e justamente o no que a varredura descarta -- a regua de volume so vale para os outros.
		var forcado: bool = vi is MultiMeshInstance3D
		if not forcado and v < 64.0 and not bb.intersects(caixa):
			continue
		var extra: String = " sombra=%s" % str(vi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		var cnt: int = -1
		var visi: int = -1
		var malha_s: String = "-"
		if vi is MultiMeshInstance3D:
			var mm: MultiMesh = (vi as MultiMeshInstance3D).multimesh
			if mm != null:
				cnt = mm.instance_count
				visi = mm.visible_instance_count
				malha_s = str(mm.mesh.get_aabb().size) if mm.mesh != null else "null"
				extra += " count=%d vis=%d malha=%s" % [cnt, visi, malha_s]
			else:
				extra += " count=-1 sem_multimesh"
		elif vi is MeshInstance3D and (vi as MeshInstance3D).mesh != null:
			extra += " malha=%s" % str((vi as MeshInstance3D).mesh.get_aabb().size)
		elif vi is GPUParticles3D:
			extra += " gpuparticles amount=%d" % (vi as GPUParticles3D).amount
		elif vi is CPUParticles3D:
			extra += " cpuparticles amount=%d" % (vi as CPUParticles3D).amount
		var entry: Array = [v, String(vi.get_path()), vi.get_class(),
			bb.get_center().distance_to(olho), bb.intersects(caixa),
			"%.0f..%.0f x %.0f..%.0f x %.0f..%.0f" % [
				bb.position.x, bb.end.x, bb.position.y, bb.end.y, bb.position.z, bb.end.z], extra]
		achados.append(entry)
		if forcado:
			# Guardado a parte porque o ranking acima **nunca** os mostra: volume zero passa o corte de
			# `sort_custom` para o fim da lista e o teto de 14 linhas deixaria o único suspeito de fora.
			# A escala do nó vai junto porque é a única grandeza de tamanho que um `MultiMeshInstance3D`
			# expõe -- se o plao mede 138 x 100 m, o multiplicador esta aqui ou na `malha=`, nao na caixa.
			flora.append("%s count=%d vis=%d malha=%s no_escala=%s no_pos=%s d_olho=%.1f" % [
				String(vi.get_path()), cnt, visi, malha_s,
				vi.global_transform.basis.get_scale(),
				vi.global_transform.origin, float(entry[3])])
	achados.sort_custom(func(p, q): return float(p[0]) > float(q[0]))
	print("SONDA tag=%s VIZINHO%s nos=%d_desenhados=%d acima64m3_ou_perto=%d" % [
		_tag, quem, total, desenhados, achados.size()])
	for i: int in mini(14, achados.size()):
		var e: Array = achados[i]
		print("SONDA tag=%s VIZINHO%s#%d vol=%.0f no=%s tipo=%s d_olho=%.1f na_caixa=%s caixa=%s%s" % [
			_tag, quem, i, float(e[0]), String(e[1]), String(e[2]), float(e[3]), str(e[4]),
			String(e[5]), String(e[6])])
	for f: String in flora:
		print("SONDA tag=%s VIZINHO%s FLORA %s" % [_tag, quem, f])


var _tag: String = "pop"
var _main: Node = null
var _cam: Camera3D = null
var _pausa: int = 0
var _so_bras: PackedStringArray = PackedStringArray()
## O marcador aprendido no passeio: balde quantizado e a cor central dele, impressos para que a
## folha julgada seja a do quadro, nao a da minha descricao do quadro.
var _marcador: int = -1
var _marcador_cor: Color = Color(0, 0, 0, 1)
var _pior_yaw: float = 0.0
var _pior_frac: float = 0.0
## Contagem do balde ja eleito, para o passeio so trocar de marcador quando achar um verde MAIOR.
var _verde_conhecido: int = -1
## Olho e inclinacao do jogador no instante da sonda: os bracos julgam o MESMO enquadro, e so o
## guinada muda entre eles.
var _olho: Vector3 = Vector3.ZERO
var _pitch: float = 0.0
## O shader da agua como ele veio, guardado para o `_repor()` entre bracos: sem ele o `agua_some`
## contaminaria os braços seguintes.
var _agua_sh: Shader = null
## Cache dos transform por vaga, tirado antes do primeiro `corto_*`. Um braco que mutila o buffer e
## nao devolve deixa de ser ablacao e passa a ser o segundo `nada` -- por isso o `corto` guarda e o
## `_repor()` devolve, na ordem inversa de entrada.
var _cache_t: Array = []
## O `cast_shadow` de cada no, colhido antes do primeiro braco: `sombras_on` o poe em ON e o
## desenhador nunca o re-escreve (e posto uma vez no `setup()`), entao sem foto de origem o braco
## seria permanente e os numero depois dele julgariam outra arvore.
var _sombras: Array = []
## O transform "sem planta" que o proprio desenhador usa: base e origem zeradas. Cortar com outro
## valor seria medir uma forma que nenhum caminho do `src/` escreve.
var _vago := Transform3D()
## Se o `_repor()` devolve a capacidade ao teto. Ligado por padrao na arvore consertada (la a
## capacidade e estado permanente e qualquer desvio foi obra de um braco); desligado na corrida da
## arvore velha, onde o desvio e o proprio defeito sob julgamento.
var _reparo_cap: bool = true


func _initialize() -> void:
	var u: PackedStringArray = OS.get_cmdline_user_args()
	if u.size() > 0:
		_tag = u[0]
	if u.size() > 1:
		_pausa = int(u[1])
	if u.size() > 2:
		_so_bras = PackedStringArray(u[2].split(";", false))
	# Quarto argumento: `cap=off` desliga o reparo de capacidade no `_repor()`. Ele existe para a
	# corrida na arvore **de antes** do conserto, onde a capacidade e escrita a cada quadro por
	# definicao (`mm.instance_count = _vivo[k]`): repara-la ali seria aplicar o conserto dentro da
	# arvore que se quer reproduzir, e o par antes/depois sairia identico por causa do instrumento.
	if u.size() > 3 and u[3] == "cap=off":
		_reparo_cap = false
	print("SONDA tag=%s bras=%s reparo_cap=%s" % [
		_tag, ",".join(_so_bras) if _so_bras.size() > 0 else "todos", str(_reparo_cap)])
	DisplayServer.window_set_size(Vector2i(LARGURA, ALTURA))
	_corre.call_deferred()


func _corre() -> void:
	await process_frame
	var ps: PackedScene = load(MAIN_SCENE)
	_main = ps.instantiate()
	root.add_child(_main)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# A UI sai do quadro antes de qualquer foto: hotbar, barra de vida e mao sao retangulos de cor
	# chata que entrariam no histograma como se fossem mundo, e nenhuma das quatro hipoteses e UI.
	if _main.hud != null:
		(_main.hud as CanvasLayer).visible = false
	var espera: int = 0
	while espera < 1800:
		await process_frame
		espera += 1
		# `pending == 0` no quadro 1 e a fila ainda vazia, nao o mundo pronto: a malharia so comeca
		# depois. Exijo tambem a geometria no ar, senao a sonda julga um mundo que ainda nao foi
		# malhado e chama isso de boot.
		if _main.world != null and _main.world.gen != null \
				and _main.world.pending_meshes() == 0 \
				and _main.world.triangle_count() > 100000:
			break
	print("SONDA tag=%s frames_ate_pronto=%d pending=%d tri=%d seed=%d" % [
		_tag, espera, _main.world.pending_meshes(), _main.world.triangle_count(),
		_main.world.gen.world_seed])
	_olho = _main.player.camera.global_position
	_pitch = _main.player.camera.global_rotation.x
	print("SONDA tag=%s olho=(%.2f,%.2f,%.2f) pitch=%.1f" % [
		_tag, _olho.x, _olho.y, _olho.z, rad_to_deg(_pitch)])
	_cam = Camera3D.new()
	_cam.name = "Mirante30"
	_cam.fov = _main.player.camera.fov
	_cam.near = 0.05
	_cam.far = 400.0
	_main.add_child(_cam)
	_cam.current = true
	# o view model e filho da lente do jogador: sem desligar o corpo, a mao do dono entra na foto
	# que julga a folha.
	for filho in _main.player.camera.get_children():
		if filho is Node3D:
			(filho as Node3D).visible = false
	# e o pai desliga a sub-arvore no render, porque o filho re-escreve o proprio `visible` a cada tick
	_main.player.visible = false
	await _tempo()
	await _passeio()
	_audita()
	_vizinho("_base")
	var wm: ShaderMaterial = _main.world.water_material()
	if wm != null:
		_agua_sh = wm.shader
	for c: Node in _main.vegetation_fx._mmi:
		_sombras.append((c as MultiMeshInstance3D).cast_shadow)
	for b: String in BRAS:
		if not _so_bras.is_empty() and not _so_bras.has(b):
			continue
		_contabil(b + "_antes")
		_braco(b)
		# O braco do load e o unico que julga a **reconstrucao em fatias**, entao a regua tem de rodar
		# dentro dela: esperar os 20 quadros de sempre e medir depois e medir o mundo ja re-plantado, que
		# e justamente o estado em que o pop-in nao existe. O que a queixa do dono aponta e o intervalo.
		if b == "loadflora":
			await _vigia_resync()
		_aponta(_pior_yaw)
		for i in 20:
			await process_frame
		# Re-apontado antes de CADA foto, que e o que o contrato de `_aponta` manda ("os dois vao de
		# volta antes de cada foto") e o que o codigo nao fazia: uma chamada por braco. O `current`
		# pode voltar ao jogador a qualquer quadro, e entao o `a` e o `b` julgariam lentes diferentes.
		_aponta(_pior_yaw)
		await RenderingServer.frame_post_draw
		_pegada(b)
		_contabil(b)
		var a: Image = _foto()
		var t0: int = Time.get_ticks_msec()
		await create_timer(0.6).timeout
		_aponta(_pior_yaw)
		await RenderingServer.frame_post_draw
		# A segunda pegada e a razao de existir desta corrida: na `pop30c` o quadro `a` nao tinha flora
		# nenhuma (media identica a do `fx_off`) e o `b` tinha a folha. Um `PEGADA` colhido so no `a`
		# mede o mundo antes do defeito e chama isso de diagnostico.
		_pegada(b + "_fim")
		_contabil(b + "_fim")
		_vizinho(b)
		var c: Image = _foto()
		var dt: float = float(Time.get_ticks_msec() - t0) / 1000.0
		a.save_png("res://.tools/_pop30_%s_%s_a.png" % [_tag, b])
		c.save_png("res://.tools/_pop30_%s_%s_b.png" % [_tag, b])
		_medido(a, c, dt, b)
	_rodape()
	if _pausa > 0:
		await create_timer(float(_pausa)).timeout
	quit(0)


## A linha do tempo do boot: e aqui que o pop-in tem testemunha. Amostro a cada ~0,5 s o que o
## mundo ainda deve (chunks na fila, triangulos desenhados) e o que a flora entrega (instancias do
## desenhador) junto da fracao do marcador verde no quadro. Pop-in e salto entre amostras, e salto
## sem numero ao lado e adjetivo.
func _tempo() -> void:
	print("SONDA tag=%s TEMPO amostra=pend|tri|inst|fracao" % _tag)
	for k: int in 8:
		for i in 15:
			await process_frame
		await RenderingServer.frame_post_draw
		var img: Image = _foto()
		var st: Dictionary = _main.vegetation_stats()
		var inst: int = int(st.get("instancias", -1))
		print("SONDA tag=%s TEMPO#%d pend=%d tri=%d inst=%d resync=%s" % [
			_tag, k, _main.world.pending_meshes(), _main.world.triangle_count(), inst,
			str(st.get("resync_andamento", false))])
		if _marcador >= 0:
			print("SONDA tag=%s TEMPO#%d marcador=%.4f" % [_tag, k, _frac(img, _marcador)])
		if k == 0:
			# O primeiro quadro pronto ainda pode ter fila; o histograma do TEMPO#0 e a base com
			# que os guinadas comparam, e ele so existe se eu o colher aqui.
			_aprende(img)


## Os oito guinadas do olho do jogador. Escolhe o marcador no quadro onde ele e maior e imprime o
## histograma de cada guinada, porque "a folha esta em algum lugar" e a hipotese; o numero que a
## decide e a fracao do balde por angulo.
func _passeio() -> void:
	var melhor: float = -1.0
	for g: int in GUINADAS:
		var yaw: float = TAU * float(g) / float(GUINADAS)
		_aponta(yaw)
		for i in 12:
			await process_frame
		await RenderingServer.frame_post_draw
		var img: Image = _foto()
		img.save_png("res://.tools/_pop30_%s_passeio%d.png" % [_tag, g])
		var fr: float = _aprende(img)
		print("SONDA tag=%s PASSEIO#%d yaw=%.0f marcador=%d frac=%.4f media=%s" % [
			_tag, g, rad_to_deg(yaw), _marcador, fr, _media_s(img)])
		if fr > melhor:
			melhor = fr
			_pior_yaw = yaw
			_pior_frac = fr
	print("SONDA tag=%s PIOR yaw=%.0f frac=%.4f balde=%d cor=(%.3f,%.3f,%.3f)" % [
		_tag, rad_to_deg(_pior_yaw), _pior_frac, _marcador,
		_marcador_cor.r, _marcador_cor.g, _marcador_cor.b])


func _aponta(yaw: float) -> void:
	_cam.global_position = _olho
	_cam.rotation = Vector3(_pitch, yaw, 0.0)
	# `player._update_avatar` escreve `viewmodel.visible = fp` em todo tick, entao esconder o filho
	# nao segura; e a minha lente pode deixar de ser a corrente a qualquer quadro. Os dois vao
	# de volta antes de cada foto, senao a sonda julga o quadro de outra lente.
	_cam.current = true


## A pegada de cada corpo instanciado **em metros e no quadro**. A auditoria mede so a coluna `x` da
## base (`basis.x.length()`), e e ela que `TINTA` escreve; as colunas `y` e `z` de um `Transform3D`
## nunca foram lidas por nada desta casa. Se uma delas nao e a que `_transforme` poe, o corpo deixa
## de ser uma lamina de 0,55 m e passa a ser o que o quadro do dono mostra. Por isso aqui:
## (1) classifico cada vaga por `x`, `y`, `z` e origem; (2) meco a diagonal real do corpo em metros,
## sem camera no meio; (3) projecto as oito esquinas e digo a fracao do quadro. Os tres juntos
## separam "escala acima do teto", "planta em cima do olho" e "base com coluna torto".
func _pegada(quem: String) -> void:
	if _cam == null or not _cam.is_inside_tree():
		print("SONDA tag=%s PEGADA%s sem_camera" % [_tag, quem])
		return
	var fx: VegetationFx = _main.vegetation_fx
	if fx == null:
		print("SONDA tag=%s PEGADA%s sem_desenhador" % [_tag, quem])
		return
	var teto: int = fx.teto_por_especie()
	var area_px: float = float(LARGURA * (ALTURA - RODAPE))
	for k: int in fx._mmi.size():
		var mmi: MultiMeshInstance3D = fx._mmi[k]
		var mm: MultiMesh = mmi.multimesh
		if mm == null or mm.mesh == null:
			continue
		var bb: AABB = mm.mesh.get_aabb()
		var nulos: int = 0
		var tortos: int = 0
		var bons: int = 0
		var ymax_esc: float = 0.0
		var zmax_esc: float = 0.0
		var diam: float = 0.0
		var ddist: float = 0.0
		var dcol: int = -1
		var dx: float = 0.0
		var dy: float = 0.0
		var dz: float = 0.0
		var dt := Transform3D()
		var pixels: float = -1.0
		var atras: int = 0
		var perto: int = 0
		var os_perto: Array = []
		for s: int in mm.instance_count:
			var t: Transform3D = mm.get_instance_transform(s)
			var ex: float = t.basis.x.length()
			var ey: float = t.basis.y.length()
			var ez: float = t.basis.z.length()
			if (t.origin - _olho).length() < 2.0:
				perto += 1
			ymax_esc = maxf(ymax_esc, ey)
			zmax_esc = maxf(zmax_esc, ez)
			if ex == 0.0 and ey == 0.0 and ez == 0.0 and t.origin == Vector3.ZERO:
				nulos += 1
				continue
			if ex == 0.0 or ey == 0.0 or ez == 0.0:
				tortos += 1
			else:
				bons += 1
			var d: float = _diagonal(bb, t)
			if d > diam:
				diam = d
				ddist = (t.origin - _olho).length()
				dcol = int(fx._col_de[k * teto + s])
				dx = ex
				dy = ey
				dz = ez
				dt = t
				pixels = _quadro(t, bb, atras)
				if pixels < 0.0:
					atras += 1
			# O maior corpo do pool nao e o que cobre o quadro: uma lamina de 0,92 m a 3 m do olho
			# tapa um canto inteiro, e um do mesmo tamanho a 60 m tapa sete pixels. As tres
			# mais perto saem com a propria projeccao, porque e ela que compara com o quadro.
			_encaixe(os_perto, (t.origin - _olho).length(), s)
		print("SONDA tag=%s PEGADA%s pool=%s visivel=%s contagem=%d bons=%d nulos=%d tortos=%d "
			% [_tag, quem, String(mmi.name), str(mmi.visible), mm.instance_count, bons, nulos, tortos]
			+ "esc_x=%.3f y=%.3f z=%.3f perto2m=%d corpo_m=%.2f dist=%.2f col=%d px=%.0f fracao=%.4f" % [
			dx, dy, dz, perto, diam, ddist, dcol, pixels, maxf(0.0, pixels) / maxf(1.0, area_px)])
		if diam > 4.0 or ymax_esc > 2.0 or zmax_esc > 2.0:
			print("SONDA tag=%s PEGADA%s CORPO_GIGANTE max_y=%.3f max_z=%.3f t=(%.4f,%.4f,%.4f | "
				% [_tag, quem, ymax_esc, zmax_esc, dt.origin.x, dt.origin.y, dt.origin.z]
				+ "%.4f,%.4f,%.4f | %.4f,%.4f,%.4f | %.4f,%.4f,%.4f) malha=%s" % [
				dt.basis.x.x, dt.basis.x.y, dt.basis.x.z,
				dt.basis.y.x, dt.basis.y.y, dt.basis.y.z,
				dt.basis.z.x, dt.basis.z.y, dt.basis.z.z, str(bb)])
		for j: int in os_perto.size():
			var s2: int = int(os_perto[j][1])
			var t2: Transform3D = mm.get_instance_transform(s2)
			var px2: float = _quadro(t2, bb, j)
			print("SONDA tag=%s PEGADA%s PERTO#%d vaga=%d coluna=%d d=%.2f corpo=%.2f px=%.0f "
				% [_tag, quem, j, s2, int(fx._col_de[k * teto + s2]), float(os_perto[j][0]),
				_diagonal(bb, t2), maxf(0.0, px2)]
				+ "fracao=%.4f e=(%.3f,%.3f,%.3f) o=(%.2f,%.2f,%.2f)" % [
				maxf(0.0, px2) / area_px, t2.basis.x.length(), t2.basis.y.length(),
				t2.basis.z.length(), t2.origin.x, t2.origin.y, t2.origin.z])


## Insercao ordenada no top-3 de distancia, com o numero de vaga. Sem isso o `corto_*` nao teria como
## dizer qual vaga ele tirou do quadro.
func _encaixe(lst: Array, dist: float, vaga: int) -> void:
	var i: int = 0
	while i < lst.size() and float(lst[i][0]) <= dist:
		i += 1
	lst.insert(i, [dist, vaga])
	if lst.size() > 3:
		lst.resize(3)


## A vigilia da reconstrucao, **uma fatia por amostra**: o braco do load congela a cadencia do desenhador
## e este laço conduz `frame()` chamando uma vez por leitura, colher as vagas desenhadas depois de cada
## fatia. E o intervalo que a queixa do dono nomeia — "depois que carrega" — e na arvore do conserto a
## capacidade do pool e fixa, entao o que pode virar corpo na tela e a vaga DENTRO da contagem desenhada
## que ninguém escreveu.
func _vigia_resync() -> void:
	var fx: VegetationFx = _main.vegetation_fx
	if fx == null:
		print("SONDA tag=%s VIGIA sem_desenhador" % _tag)
		return
	# A amostra zero e o quadro do load em si: o campo ja foi desmontado e replantado, o `visible` dos
	# quatro pools ainda e o da sessao anterior e nenhuma fatia correu. Se existe corpo na tela por
	# contagem desenhada acima de transform escrita, e aqui que ele mora.
	_pegada_desenhada("q0")
	# Conduzo o `frame()` a mao, uma fatia por amostra, porque o braco congelou a cadencia do node: sem
	# isso as 8 fatias correm entre dois `process_frame` e a vigilia julga o mundo ja reconstruido.
	var q: int = 0
	while q < 16:
		var e: int = fx.frame()
		q += 1
		_pegada_desenhada("s%d_e%d" % [q, e])
		if fx._resync_ate < 0:
			break
	var drenado: int = 0
	for i: int in 3:
		await process_frame
		drenado += fx.frame()
	print("SONDA tag=%s VIGIA fatias=%d resync_ate=%d resyncs=%d escritos_acum=%d drenagem_extra=%d" % [
		_tag, q, fx._resync_ate, fx._resyncs, fx._transform_escritos, drenado])
	_pegada_desenhada("fim")
	fx.set_physics_process(true)


## A `_pegada` recortada no que o engine desenha. A regua de cima percorre `instance_count` inteiro,
## que na arvore consertada e sempre 4 096 — os `nulos` de la sao o teto do pool, nao corpo na tela, e
## usar aquele numero aqui acusaria o quadro bom. Aqui so entram as vagas `< visible_instance_count`,
## e a saida e sentinela: `CORPO_SEM_TRANSFORM` so aparece se o desenhador desenhou o que nao escreveu.
func _pegada_desenhada(quem: String) -> void:
	var fx: VegetationFx = _main.vegetation_fx
	if fx == null:
		return
	for k: int in fx._mmi.size():
		var mmi: MultiMeshInstance3D = fx._mmi[k]
		var mm: MultiMesh = mmi.multimesh
		if mm == null or mm.mesh == null:
			continue
		var des: int = mm.visible_instance_count
		var des_lida: String = str(des)
		if des < 0:
			# -1 e o default do engine e quer dizer "todas". Impresso como tal: capacidade desenhada sem
			# publicacao e exatamente o estado do boot antes do primeiro `_grava()`.
			des = mm.instance_count
			des_lida = "TODAS(-1)"
		var nulos: int = 0
		var tortos: int = 0
		var bons: int = 0
		var ymax_esc: float = 0.0
		var zmax_esc: float = 0.0
		var dmax: float = 0.0
		var vaga_max: int = -1
		var dt := Transform3D()
		var bb: AABB = mm.mesh.get_aabb()
		for s: int in des:
			var t: Transform3D = mm.get_instance_transform(s)
			var ex: float = t.basis.x.length()
			var ey: float = t.basis.y.length()
			var ez: float = t.basis.z.length()
			ymax_esc = maxf(ymax_esc, ey)
			zmax_esc = maxf(zmax_esc, ez)
			if ex == 0.0 and ey == 0.0 and ez == 0.0 and t.origin == Vector3.ZERO:
				nulos += 1
				continue
			if ex == 0.0 or ey == 0.0 or ez == 0.0:
				tortos += 1
			else:
				bons += 1
			var d: float = _diagonal(bb, t)
			if d > dmax:
				dmax = d
				vaga_max = s
				dt = t
		print("SONDA tag=%s DESENHADO%s pool=%s cap=%d desenhadas=%s bons=%d nulos=%d tortos=%d "
			% [_tag, quem, String(mmi.name), mm.instance_count, des_lida, bons, nulos, tortos]
			+ "maior=%.2fm vaga=%d esc=(%.3f,%.3f,%.3f) o=(%.2f,%.2f,%.2f) vivo=%d" % [
			dmax, vaga_max, dt.basis.x.length(), dt.basis.y.length(), dt.basis.z.length(),
			dt.origin.x, dt.origin.y, dt.origin.z, int(fx._vivo[k])])
		if nulos > 0 or tortos > 0:
			print("SONDA tag=%s DESENHADO%s CORPO_SEM_TRANSFORM nulos=%d tortos=%d (desenhada acima da escrita)" % [
				_tag, quem, nulos, tortos])
		if dmax > 4.0 or ymax_esc > 2.0 or zmax_esc > 2.0:
			print("SONDA tag=%s DESENHADO%s CORPO_GIGANTE max_y=%.3f max_z=%.3f corpo=%.2fm" % [
				_tag, quem, ymax_esc, zmax_esc, dmax])


## A maior distancia entre as oito esquinas da caixa da malha ja transformada: o corpo em metros,
## medido no mundo, sem nenhuma camera no meio. Uma lamina de capim com `TINTA` correta da 0,55 m.
func _diagonal(bb: AABB, t: Transform3D) -> float:
	var pts: Array[Vector3] = []
	for c: int in 8:
		pts.append(t * Vector3(
			bb.position.x + (bb.size.x if (c & 1) != 0 else 0.0),
			bb.position.y + (bb.size.y if (c & 2) != 0 else 0.0),
			bb.position.z + (bb.size.z if (c & 4) != 0 else 0.0)))
	var melhor: float = 0.0
	for i: int in 8:
		for j: int in range(i + 1, 8):
			melhor = maxf(melhor, pts[i].distance_to(pts[j]))
	return melhor


## Quantos pixels do quadro (fora o rodapé) a caixa transformada cobre. Negativo não é zero: **-1** é
## corpo atravessando o plano near, **-2** é esquina atrás do olho, e nos dois casos a projeção não tem
## limite nenhum — um quad de 0,92 m a 2 cm da lente cobre o mundo inteiro. Dizer isso com código
## separado é o que impede o `fracao=3,33` da corrida `pop30c` (corpo de 0,59 m a 59 m), número
## fisicamente impossível e portanto testemunha nula.
func _quadro(t: Transform3D, bb: AABB, _ja: int) -> float:
	var xmin := 1.0e30
	var xmax := -1.0e30
	var ymin := 1.0e30
	var ymax := -1.0e30
	for c: int in 8:
		var w: Vector3 = t * Vector3(
			bb.position.x + (bb.size.x if (c & 1) != 0 else 0.0),
			bb.position.y + (bb.size.y if (c & 2) != 0 else 0.0),
			bb.position.z + (bb.size.z if (c & 4) != 0 else 0.0))
		var l: Vector3 = _cam.to_local(w)
		if l.z >= 0.0:
			return -2.0
		if l.z >= -_cam.near:
			return -1.0
		var q: Vector2 = _cam.unproject_position(w)
		xmin = minf(xmin, q.x)
		xmax = maxf(xmax, q.x)
		ymin = minf(ymin, q.y)
		ymax = maxf(ymax, q.y)
	return maxf(0.0, xmax - xmin) * maxf(0.0, ymax - ymin)




## O maior balde dominante-em-verde do quadro. Dominante-em-verde no espaco quantizado: g >= r,
## g >= b, g >= 6 e g - b >= 2. As nuvens (todos os canais iguais) e o ceu (b > g) ficam fora por
## construcao, nao por ajuste depois de ver o resultado.
func _aprende(img: Image) -> float:
	var con: Dictionary = _baldes(img)
	var melhor: int = -1
	var n: int = 0
	for key: int in con:
		if int(con[key]) <= n:
			continue
		if not _verde(key):
			continue
		n = int(con[key])
		melhor = key
	if melhor < 0:
		return 0.0
	if n > _verde_conhecido or _marcador < 0:
		_marcador = melhor
		_marcador_cor = _cor(melhor)
		_verde_conhecido = n
	# Devolvo a fracao do MARCADOR, nao a do balde deste quadro: os bracos julgam um numero so, e
	# dois baldes diferentes em duas linhas da mesma sonda seria a folha julgada por duas coisas.
	return float(int(con.get(_marcador, 0))) / float(maxi(1, _amostras(img)))


func _amostras(img: Image) -> int:
	return int(float(img.get_width() / PASSO) * float((img.get_height() - RODAPE) / PASSO))


func _baldes(img: Image) -> Dictionary:
	var out: Dictionary = {}
	var w: int = img.get_width()
	var h: int = img.get_height() - RODAPE
	var y: int = 0
	while y < h:
		var x: int = 0
		while x < w:
			var c: Color = img.get_pixel(x, y)
			var b: int = _balde(c)
			out[b] = int(out.get(b, 0)) + 1
			x += PASSO
		y += PASSO
	return out


func _balde(c: Color) -> int:
	var r: int = int(c.r * 255.0) >> 4
	var g: int = int(c.g * 255.0) >> 4
	var b: int = int(c.b * 255.0) >> 4
	return (r << 8) | (g << 4) | b


func _verde(b: int) -> bool:
	var r: int = (b >> 8) & 15
	var g: int = (b >> 4) & 15
	var bb: int = b & 15
	return g >= r and g >= bb and g >= 6 and g - bb >= 2


func _cor(b: int) -> Color:
	return Color(float(((b >> 8) & 15) * 16 + 8) / 255.0,
		float(((b >> 4) & 15) * 16 + 8) / 255.0, float((b & 15) * 16 + 8) / 255.0, 1.0)


func _frac(img: Image, b: int) -> float:
	var w: int = img.get_width()
	var h: int = img.get_height() - RODAPE
	var n: int = 0
	var t: int = 0
	var y: int = 0
	while y < h:
		var x: int = 0
		while x < w:
			if _balde(img.get_pixel(x, y)) == b:
				n += 1
			t += 1
			x += PASSO
		y += PASSO
	return float(n) / float(maxi(1, t))


## Caixa do marcador: uma folha que sobe acima do horizonte tem caixa alta; um chao de relva tem
## caixa chao. E o numero que separa "a flora esta no lugar errado" de "a flora e grande demais",
## e os dois consertos nao sao o mesmo.
func _bbox(img: Image, b: int) -> String:
	var w: int = img.get_width()
	var h: int = img.get_height() - RODAPE
	var x0: int = w
	var x1: int = -1
	var y0: int = h
	var y1: int = -1
	var y: int = 0
	while y < h:
		var x: int = 0
		while x < w:
			if _balde(img.get_pixel(x, y)) == b:
				if x < x0:
					x0 = x
				if x > x1:
					x1 = x
				if y < y0:
					y0 = y
				if y > y1:
					y1 = y
			x += PASSO
		y += PASSO
	if x1 < 0:
		return "VAZIO"
	return "%d..%d x %d..%d (%.0f%% x %.0f%%)" % [
		x0, x1, y0, y1, 100.0 * float(x1 - x0) / float(w), 100.0 * float(y1 - y0) / float(h)]


func _media(img: Image) -> Vector3:
	var s: Vector3 = Vector3.ZERO
	var w: int = img.get_width()
	var h: int = img.get_height() - RODAPE
	var n: int = 0
	var y: int = 0
	while y < h:
		var x: int = 0
		while x < w:
			var c: Color = img.get_pixel(x, y)
			s += Vector3(c.r, c.g, c.b)
			n += 1
			x += PASSO
		y += PASSO
	if n == 0:
		return Vector3.ZERO
	return s / float(n)


func _media_s(img: Image) -> String:
	var m: Vector3 = _media(img)
	return "(%.3f,%.3f,%.3f)" % [m.x, m.y, m.z]


## Diferenca entre os dois quadros do mesmo braco: se nada mudou em 0,6 s de `TIME`, a superficie e
## pintura. Ja foi a regua da perna 29 e continua sendo a unica maneira de dizer "se move" sem
## olhar o quadro eu mesmo.
func _medido(a: Image, b: Image, dt: float, nome: String) -> void:
	var w: int = a.get_width()
	var h: int = a.get_height() - RODAPE
	var mudou: int = 0
	var ge3: int = 0
	var t: int = 0
	var y: int = 0
	while y < h:
		var x: int = 0
		while x < w:
			var ca: Color = a.get_pixel(x, y)
			var cb: Color = b.get_pixel(x, y)
			var d: float = absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b)
			if d > 0.004:
				mudou += 1
			if d >= 0.012:
				ge3 += 1
			t += 1
			x += PASSO
		y += PASSO
	var ma: Vector3 = _media(a)
	var mb: Vector3 = _media(b)
	print("SONDA tag=%s BRACO=%s frac_mudou=%.4f fracao_ge3=%.4f dt=%.2f media_a=%s media_b=%s" % [
		_tag, nome, float(mudou) / float(maxi(1, t)), float(ge3) / float(maxi(1, t)), dt,
		"(%.3f,%.3f,%.3f)" % [ma.x, ma.y, ma.z], "(%.3f,%.3f,%.3f)" % [mb.x, mb.y, mb.z]])
	if _marcador >= 0:
		print("SONDA tag=%s BRACO=%s MARCADOR_%d=%.4f=%.4f bbox=%s" % [
			_tag, nome, _marcador, _frac(a, _marcador), _frac(b, _marcador), _bbox(a, _marcador)])
	print("SONDA tag=%s BRACO=%s CEU_a=%.4f CEU_b=%.4f" % [_tag, nome, _ceu(a), _ceu(b)])
	_top6(a, nome)


## O ceu coberto por verde: os 40 % de topo do quadro, fora o rodape. A relva do chao e verde
## legitima e mora embaixo, entao medir o quadro inteiro diria "folha" em todo mundo. O que esta em
## julgamento e lamina cortando o ceu, e e la em cima que ela existe ou nao.
func _ceu(img: Image) -> float:
	var topo: int = int((img.get_height() - RODAPE) * 0.40)
	var n: int = 0
	var v: int = 0
	var y: int = 0
	while y < topo:
		var x: int = 0
		while x < img.get_width():
			n += 1
			if _verde(_balde(img.get_pixel(x, y))):
				v += 1
			x += PASSO
		y += PASSO
	return float(v) / float(maxi(1, n))


## Os seis maiores baldes do quadro, com a cor de cada um. Existe para o marcador nao ser a unica
## leitura: se a folha for agua e eu esconder a flora, o balde da pedra continua no topo e isso tem
## de estar na mesa, nao escondido atras de um numero so.
func _top6(img: Image, nome: String) -> void:
	var con: Dictionary = _baldes(img)
	var chaves: Array = con.keys()
	chaves.sort_custom(func(p, q): return int(con[p]) > int(con[q]))
	for i in mini(6, chaves.size()):
		var bb: int = int(chaves[i])
		print("SONDA tag=%s BRACO=%s BALDE#%d balde=%d verde=%s frac=%.4f" % [
			_tag, nome, i, bb, str(_verde(bb)),
			float(con[bb]) / float(maxi(1, _amostras(img)))])


## Cada braco e uma ablacao **sobre a base**, nunca sobre o braco anterior: sem repor, o `agua_some`
## seria julgado com a flora ja escondida e o numero dele não diria nada da agua.
func _repor() -> void:
	_main.vegetation.ativo = true
	# `congela` e um braco reversivel: sem devolver o `frame()` ao ar, todo braco depois dele seria
	# julgado com a flora congelada e o `frac_mudou` passaria a dizer "nada muda", que e o que o
	# congelamento faz por definicao -- nao o que o mundo faz.
	_main.vegetation_fx.set_physics_process(true)
	for c in _main.vegetation_fx.get_children():
		if c is Node3D:
			(c as Node3D).visible = true
	(_main._terrain as Node3D).visible = true
	var mat: ShaderMaterial = _main.world.water_material()
	if mat != null and _agua_sh != null:
		mat.shader = _agua_sh
	_restaurar_t()
	# `publica_teto` e `sombras_on` mexem em duas pecas que o desenhador **nao** re-escreve sozinho:
	# a contagem desenhada -- `frame()` so escreve `visible_instance_count` quando ela difere de
	# `_vivo[k]`, entao um braco que pone o teto por fora fica publicado para sempre -- e o
	# `cast_shadow` do no, que o `setup()` poe uma vez e nunca mais toca. Devolver o valor **colhido
	# antes de qualquer braco** e o que impede o braco seguinte de ser o anterior com outro nome.
	var fx: VegetationFx = _main.vegetation_fx
	var reabriu: bool = false
	for k: int in mini(fx._mmi.size(), _sombras.size()):
		var mi: MultiMeshInstance3D = fx._mmi[k]
		var mm: MultiMesh = mi.multimesh
		if mm == null:
			continue
		# A capacidade nao e uma testemunha que se pede ao braco para lembrar: ela **e** o estado. Se
		# algum caminho a mudou, o buffer foi riscado pelo proprio engine e nenhum transform do pool
		# vale mais -- julgar o braco seguinte com ele seria julgar um mundo sem flora.
		var drift: bool = _reparo_cap and mm.instance_count != fx.teto_por_especie()
		if _reparo_cap and drift:
			mm.instance_count = fx.teto_por_especie()
			reabriu = true
		if _reparo_cap and not drift and mm.visible_instance_count != fx._vivo[k]:
			mi.multimesh.visible_instance_count = fx._vivo[k]
		mi.cast_shadow = int(_sombras[k])
	if reabriu:
		# Reconstrucao forcada pelo unico caminho que o `src/` usa: esvazia o indice e manda o `resync`
		# varrer desde a coluna zero. Sao 16 384 colunas no mundo (8 x 16 por eixo) a `RESYNC_FATIA`
		# de 2 048 por quadro = 8 quadros, e os 20 que separam um braco da sua foto cobrem isso.
		fx._limpar_pool()
		fx._resync_ate = 0


func _braco_teto() -> void:
	var fx: VegetationFx = _main.vegetation_fx
	var desenhadas: int = 0
	for k: int in fx._mmi.size():
		var mm: MultiMesh = fx._mmi[k].multimesh
		if mm == null:
			continue
		mm.visible_instance_count = mm.instance_count
		desenhadas += mm.instance_count
	print("SONDA tag=%s BRACO=publica_teto visiveis=%d (as %d vagas por vaga-escrita tambem vao ao ar)" % [
		_tag, desenhadas, desenhadas - fx.instancias_totais()])


func _braco_sombras() -> void:
	var fx: VegetationFx = _main.vegetation_fx
	for k: int in fx._mmi.size():
		fx._mmi[k].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	print("SONDA tag=%s BRACO=sombras_on cast_shadow=ON nos quatro nos (a arvore de antes do conserto)" % _tag)


## O braco que **reabre o defeito** na arvore consertada, e o par exato de `publica_teto`. A sonda
## minima (`.tools/_mm_draw_probe.gd`, corrida das 14:14) ja mediu em janela que vaga dentro da
## capacidade -- zerada, nunca escrita, ou ganha de reallocacao -- desenha **nada**: os tres quadros
## sao byte a byte o mesmo PNG (md5 `6e2db780...`), e so uma escala escrita a mao (200) faz a folha
## de meio quadro. Entao "corpo sem transform no ar" nao e a cauda do buffer. Resta a outra ponta do
## probe headless `P6 apos_encolher_2 cap=2 visible=4`: encolher a capacidade **nao** corta a
## contagem desenhada, e o codigo de antes escrevia `instance_count = _vivo[k]` em todo quadro -- ou
## seja, deixava `visible` acima de `count` e punha o render lendo vaga que nunca foi alocada. Este
## braco faz exatamente isso, na cena real, com a malha real: encolhe a capacidade oito vagas abaixo
## da contagem ja publicada e deixa o resto do quadro falar. Se a folha voltar, o mecanismo e esse e a
## attribuicao deixa de ser historia lida de PNG.
func _braco_reabre() -> void:
	var fx: VegetationFx = _main.vegetation_fx
	var acima: int = 0
	for k: int in fx._mmi.size():
		var mm: MultiMesh = fx._mmi[k].multimesh
		if mm == null:
			continue
		var visivel: int = mm.visible_instance_count
		mm.instance_count = maxi(0, visivel - 8)
		acima += visivel - mm.instance_count
	print("SONDA tag=%s BRACO=reabre_cap desenhadas acima da capacidade=%d (a cada 4 pools, 8 vagas)" % [
		_tag, acima])


func _braco(nome: String) -> void:
	_repor()
	if nome == "nada":
		print("SONDA tag=%s BRACO=nada (o quadro do dono, nada aplicado)" % _tag)
		return
	if nome == "fx_off":
		for c in _main.vegetation_fx.get_children():
			if c is Node3D:
				(c as Node3D).visible = false
		print("SONDA tag=%s BRACO=fx_off filhos do desenhador escondidos (campo vivo)" % _tag)
		return
	if nome == "campo_off":
		_main.vegetation.ativo = false
		print("SONDA tag=%s BRACO=campo_off vegetation.ativo=false (porta de ablacao do estado)" % _tag)
		return
	if nome == "agua_some":
		var mat: ShaderMaterial = _main.world.water_material()
		if mat == null:
			print("SONDA tag=%s BRACO=agua_some SEM_MATERIAL (nada aplicado)" % _tag)
			return
		var sh := Shader.new()
		sh.set_code(_SHADE_OFF)
		mat.shader = sh
		print("SONDA tag=%s BRACO=agua_some shader da agua trocado por alpha=0" % _tag)
		return
	if nome == "terreno_off":
		(_main._terrain as Node3D).visible = false
		print("SONDA tag=%s BRACO=terreno_off no Terrain escondido (todo o voxel)" % _tag)
		return
	if nome.begins_with("so_"):
		var so_k: int = int(nome.substr(3)) - 1
		for j: int in _main.vegetation_fx._mmi.size():
			(_main.vegetation_fx._mmi[j] as Node3D).visible = (j == so_k)
		print("SONDA tag=%s BRACO=%s so o pool %d desenhado (os outros tres escondidos)" % [
			_tag, nome, so_k + 1])
		return
	if nome.begins_with("corto_"):
		var raio: float = float(nome.substr(6))
		var cortados: int = _cortar(raio)
		print("SONDA tag=%s BRACO=%s vagas dentro de %.0f m do olho postas como vago=%d" % [
			_tag, nome, raio, cortados])
		return
	if nome == "congela":
		_main.vegetation_fx.set_physics_process(false)
		print("SONDA tag=%s BRACO=congela frame() fora do ar: nenhum transform novo e escrito" % _tag)
		return
	if nome == "publica_teto":
		_braco_teto()
		return
	if nome == "sombras_on":
		_braco_sombras()
		return
	if nome == "reabre_cap":
		_braco_reabre()
		return
	if nome.begins_with("congela_c"):
		_main.vegetation_fx.set_physics_process(false)
		var raio2: float = float(nome.substr(9))
		var n2: int = _cortar(raio2)
		print("SONDA tag=%s BRACO=%s congelado e cortado tudo dentro de %.0f m =%d" % [
			_tag, nome, raio2, n2])
		return
	if nome == "ressinc":
		var fx2: VegetationFx = _main.vegetation_fx
		fx2.set_physics_process(true)
		fx2._limpar_pool()
		fx2._resync_ate = 0
		print("SONDA tag=%s BRACO=ressinc pool esvaziado e reconstrucao forcada (TERMINAL)" % _tag)
		return
	if nome == "loadflora":
		var veg2: Vegetation = _main.vegetation
		var fx3: VegetationFx = _main.vegetation_fx
		# Congelo a cadencia do desenhador e conduzo o `frame()` a mao a partir daqui. Nao e atalho: a
		# corrida anterior (pop30h) mostrou que entre o `clear()` e o meu primeiro `await process_frame`
		# as 8 fatias ja tinham corrido, entao a vigilia julgava o mundo re-plantado e nao a reconstrucao
		# -- que e justamente o intervalo da queixa. `frame()` e publico exatamente porque o gate entra
		# por ele; aqui entra a sonda.
		fx3.set_physics_process(false)
		var antes: Array[int] = veg2.census()
		var vivas_antes: int = int(veg2.stats().get("vivas", -1))
		var seed_antes: int = int(veg2._rng.seed)
		# As duas linhas exatas de `src/main.gd:1235-1237`. Nao e o `ressinc` da corrida 4, que esvaziava
		# o pool e punha `_resync_ate` a mao: esse salta o `clear()` do estado -- que e quem pede a
		# re-sincronia (:305) e re-semeia o RNG (:316) -- e o `plantar_boot()` que replanta. Sem elas a
		# sonda julgaria a reconstrucao de um campo que nunca foi desmontado.
		veg2.clear()
		veg2.plantar_boot()
		print("SONDA tag=%s BRACO=loadflora census_antes=%s census_depois=%s vivas=%d->%d "
			% [_tag, str(antes), str(veg2.census()), vivas_antes, int(veg2.stats().get("vivas", -1))]
			+ "resync_pedido_pelo_campo=%s seed=%d->%d (TERMINAL)" % [
			str(veg2.resync_needed()), seed_antes, int(veg2._rng.seed)])
		return
	print("SONDA tag=%s BRACO=%s DESCONHECIDO (nada aplicado)" % [_tag, nome])


## A contabilidade do desenhador ao lado do que o quadro mostra. E a linha que separa "a escrita nunca
## chegou ao buffer" de "chegou e o buffer perdeu": `vivo` e a contagem de vagas que o pool acha ter,
## `count` e o `instance_count` do MultiMesh e `cheios` o numero de vagas com transform nao-nulo. Se
## `vivo` e grande, `escritos` cresce e `cheios` nao acompanha, o transform foi escrito e sumiu.
func _contabil(quem: String) -> void:
	var fx: VegetationFx = _main.vegetation_fx
	if fx == null:
		return
	var vivos: String = ""
	var conts: String = ""
	var cheios: String = ""
	var pends: String = ""
	for k: int in fx._mm.size():
		var mm: MultiMesh = fx._mm[k]
		var ok: int = 0
		for s: int in mm.instance_count:
			var t: Transform3D = mm.get_instance_transform(s)
			if t.basis.x.length() > 0.0 or t.origin != Vector3.ZERO:
				ok += 1
		vivos += str(fx._vivo[k]) + " "
		conts += str(mm.instance_count) + " "
		cheios += str(ok) + " "
		pends += str(fx._pend_list[k].size()) + " "
	print("SONDA tag=%s CONTABIL%s vivos=[%s] count=[%s] cheios=[%s] pend=[%s] escritos_acum=%d "
		% [_tag, quem, vivos.strip_edges(), conts.strip_edges(), cheios.strip_edges(),
		pends.strip_edges(), fx._transform_escritos]
		+ "relocalizadas=%d resyncs=%d frames=%d congelado=%s" % [
		fx._relocalizadas, fx._resyncs, fx._frames, str(not fx.is_physics_processing())])


## Ablacao por distancia: toda vaga cujo corpo fica a no maximo `raio` metros do olho volta ao
## transform "sem planta" que o proprio desenhador usa. Se a folha gigante morre aqui, ela era um
## corpo perto do olho -- e nao uma escala acima do teto, que o `CORPO_GIGANTE` ja teria impresso.
func _cortar(raio: float) -> int:
	if _cache_t.is_empty():
		_snapshot()
	var fx: VegetationFx = _main.vegetation_fx
	var cortados: int = 0
	for k: int in fx._mmi.size():
		var mm: MultiMesh = fx._mmi[k].multimesh
		if mm == null:
			continue
		for s: int in mm.instance_count:
			var t: Transform3D = mm.get_instance_transform(s)
			if (t.origin - _olho).length() <= raio:
				mm.set_instance_transform(s, _vago)
				cortados += 1
	return cortados


func _snapshot() -> void:
	_cache_t.clear()
	var b := Basis()
	b.x = Vector3.ZERO
	b.y = Vector3.ZERO
	b.z = Vector3.ZERO
	_vago = Transform3D(b, Vector3.ZERO)
	var fx: VegetationFx = _main.vegetation_fx
	for k: int in fx._mmi.size():
		var lista: Array[Transform3D] = []
		var mm: MultiMesh = fx._mmi[k].multimesh
		if mm != null:
			for s: int in mm.instance_count:
				lista.append(mm.get_instance_transform(s))
		_cache_t.append(lista)


func _restaurar_t() -> void:
	if _cache_t.is_empty():
		return
	var fx: VegetationFx = _main.vegetation_fx
	for k: int in mini(fx._mmi.size(), _cache_t.size()):
		var mm: MultiMesh = fx._mmi[k].multimesh
		if mm == null:
			continue
		var lista: Array = _cache_t[k]
		if lista.size() != mm.instance_count:
			# O cache e do instante do corte. Se o pool mudou de tamanho desde entao, o que esta fora
			# do cache nao volta: digo o numero em vez de fingir que o braco foi revertido.
			print("SONDA tag=%s RESTAURO pool=%d cache=%d count=%d (o excedente nao volta)" % [
				_tag, k, lista.size(), mm.instance_count])
		for s: int in mini(mm.instance_count, lista.size()):
			mm.set_instance_transform(s, lista[s])
	_cache_t.clear()



## A auditoria dos corpos instanciados: contagem, caixa da malha, caixa das posicoes, escala das
## bases e os slots que nunca receberam transform. E aqui que "a folha e grande" deixa de ser
## impressao: a malha tem altura fisica, a escala tem teto de 1,0 por `TINTA`, e qualquer leitura
## acima disso e o corpo errado, nao o olho errado.
func _audita() -> void:
	var nos: Array = []
	_colhe(_main, nos)
	if nos.is_empty():
		print("SONDA tag=%s MM SEM_NO (nenhum MultiMeshInstance3D na arvore)")
		return
	for m in nos:
		var mmi: MultiMeshInstance3D = m
		var mm: MultiMesh = mmi.multimesh
		if mm == null:
			print("SONDA tag=%s MM nome=%s SEM_MULTIMESH" % [_tag, mmi.name])
			continue
		var n: int = mm.instance_count
		var aabb: AABB = AABB()
		if mm.mesh != null:
			aabb = mm.mesh.get_aabb()
		var smin: float = 1.0e30
		var smax: float = -1.0e30
		var pmin: Vector3 = Vector3(1.0e30, 1.0e30, 1.0e30)
		var pmax: Vector3 = Vector3(-1.0e30, -1.0e30, -1.0e30)
		var ruins: int = 0
		var zeros: int = 0
		var grandes: int = 0
		for i in n:
			var t: Transform3D = mm.get_instance_transform(i)
			var ox: float = t.origin.x
			var oy: float = t.origin.y
			var oz: float = t.origin.z
			if is_nan(ox) or is_nan(oy) or is_nan(oz) or is_nan(t.basis.x.x) or is_nan(t.basis.z.z):
				ruins += 1
			var e: float = t.basis.x.length()
			if e == 0.0:
				zeros += 1
			if e > 2.0:
				grandes += 1
			smin = minf(smin, e)
			smax = maxf(smax, e)
			pmin = Vector3(minf(pmin.x, ox), minf(pmin.y, oy), minf(pmin.z, oz))
			pmax = Vector3(maxf(pmax.x, ox), maxf(pmax.y, oy), maxf(pmax.z, oz))
		print("SONDA tag=%s MM nome=%s visivel=%s contagem=%d malha_h=%.2f malha_w=%.2f "
			% [_tag, mmi.name, str(mmi.visible), n, aabb.size.y, aabb.size.x]
			+ "escala=%.3f..%.3f pos=(%.1f,%.1f,%.1f)..(%.1f,%.1f,%.1f) nan=%d zero=%d acima2m=%d" % [
			smin if n > 0 else -1.0, smax if n > 0 else -1.0,
			pmin.x, pmin.y, pmin.z, pmax.x, pmax.y, pmax.z, ruins, zeros, grandes])


func _colhe(n: Node, out: Array) -> void:
	if n is MultiMeshInstance3D:
		out.append(n)
	for c in n.get_children():
		_colhe(c, out)


func _foto() -> Image:
	return root.get_viewport().get_texture().get_image()


## Rodape: o estado das duas frentes no fim da sonda, pelos acessores publicos. Se a flora diz
## `instancias=2553` e o desenhador diz `alem_teto=0`, a folha nao e cota; se `resync_andamento`
## ainda esta true depois de todas as vistas, a folha e o caminho do load.
func _rodape() -> void:
	var st: Dictionary = _main.vegetation_stats()
	print("SONDA tag=%s FLORA instancias=%d alem_teto=%d resync=%s pior_us=%d "
		% [_tag, int(st.get("instancias", -1)), int(st.get("alem_teto", -1)),
			str(st.get("resync_andamento", false)), int(st.get("pior_us", -1))]
		+ "vivas=%d nascidas=%d mortas_idade=%d podadas=%d transbordos=%d sujo=%d/%d ativo=%s" % [
			int(st.get("vivas", -1)), int(st.get("nascidas", -1)),
			int(st.get("mortas_idade", -1)), int(st.get("podadas", -1)),
			int(st.get("transbordos", -1)), int(st.get("sujo", -1)),
			int(st.get("sujo_max", -1)), str(st.get("ativo", false))])
	var fx = _main.water_fx
	if fx != null:
		var d: Dictionary = fx.diagnostics()
		print("SONDA tag=%s AGUA pending=%d tri=%d salpicos=%d anis=%d" % [
			_tag, _main.world.pending_meshes(), _main.world.triangle_count(),
			int(d.get("salpicos", -1)), int(d.get("anis", -1))])
