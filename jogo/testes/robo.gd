extends Node
## Teste automático: joga a fase inteira usando os mesmos comandos do jogador.
## godot --path . res://testes/robo.tscn -- [pasta_das_capturas]

var fase: Fase
var pasta := ""
var _pressionadas := {}
var _gritos := 0
var _pulo := 0.0
var _t := 0.0
var _mini := 0.0
var _ult := 0.0
var _max := 0.0
var _fotos := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = -10
	seed(7)
	var a := OS.get_cmdline_user_args()
	if a.size(): pasta = a[0]
	if pasta != "": RenderingServer.render_loop_enabled = false
	fase = load("res://cenas/fase.tscn").instantiate()
	add_child(fase)
	fase.jogador.machucou.connect(func(): print("dano em x=%.0f" % (fase.jogador.position.x / 16)))
	fase.jogador.caiu.connect(func(): print("queda em x=%.0f" % (fase.jogador.position.x / 16)))

func acao(n: String, on: bool) -> void:
	if _pressionadas.get(n, false) == on: return
	_pressionadas[n] = on
	var e := InputEventAction.new()
	e.action = n
	e.pressed = on
	Input.parse_input_event(e)

func foto(nome: String) -> void:
	if pasta == "" or _fotos.has(nome): return
	_fotos[nome] = true
	# Só desenha na hora da foto (rápido sem GPU). Exige --fixed-fps 60.
	RenderingServer.render_loop_enabled = true
	for i in 5: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [pasta, nome])
	RenderingServer.render_loop_enabled = false

func _physics_process(d: float) -> void:
	_t += d
	var j := fase.jogador
	if fase.acabou:
		print("FIM hora=%s vidas=%d docs=%d/%d tarefas=%d pontos=%d t=%.0fs" % [fase._hora(), fase.vidas, fase.docs, fase.docs_total, fase.feitas.size(), fase.pontos, _t])
		set_physics_process(false)
		await get_tree().create_timer(0.3).timeout
		await foto("fim")
		get_tree().quit(0 if fase.feitas.size() == Fase.NOMES.size() and fase.vidas > 0 else 1)
		return
	if _t > 400 or _t - _ult > 40:
		print("TRAVOU em x=%.1f y=%.1f" % [j.position.x / 16, j.position.y / 16])
		await foto("travou")
		get_tree().quit(2)
		return
	if fase.minijogo:
		_ult = _t
		acao("direita", false)
		acao("correr", false)
		acao("pular", false)
		for n in ["agir", "esquerda", "cima", "baixo"]: acao(n, false)
		_mini += d
		if _mini > 0.12:
			var n := fase.minijogo.acao_certa()
			if n != "":
				acao(n, true)
				_mini = 0
				if fase.minijogo.etapa == 1: foto("mini%d" % fase.minijogo.tipo)
		return
	for n in ["agir", "cima", "baixo"]: acao(n, false)
	if j.position.x > _max + 4:
		_max = j.position.x
		_ult = _t
	for x in [14, 48, 98, 124, 169, 201, 251, 285, 296]:
		if j.position.x > x * 16: foto("x%03d" % x)
	for tf in fase._tarefas:
		if not fase.feitas.has(tf.n) and absf(tf.pos.x - j.position.x) < 20 and j.is_on_floor(): acao("agir", true)
	var voltar := false
	for tf in fase._tarefas:
		if not fase.feitas.has(tf.n) and j.position.x > tf.pos.x + 8: voltar = true
	for n in fase._mundo.get_children():
		if n is Loira and n._t > 1.6 and not n._saindo:
			_gritos += 1
			foto("loira")

	if fase.jogador.preso > 1.0: foto("pego%d" % int(fase.jogador.position.x / 800))
	if fase.jogador.bencao > 6.3 and fase.jogador.position.x > 480: foto("freira%d" % int(fase.jogador.position.x / 640))
	for n in fase._mundo.get_children():
		if n is Nelci and n.position.x < 4000 and n._acena > 0.3 and n._acena < 1.6: foto("nelci%d" % int(n.position.x / 900))
	if fase._chamada:
		foto("chamada%d" % fase._n_chamada)
		if fase._n_chamada == 2 and fase._toca < 4.5 and j.is_on_floor(): acao("agir", true)   # atende a segunda
	if fase._n_chamada == 2 and fase.jogador.preso > 1.0: foto("atendeu")
	acao("direita", not voltar)
	acao("esquerda", voltar)
	_pulo -= d
	if _pulo <= 0: acao("pular", false)
	if j.is_on_floor() and _pulo <= -0.05:
		var cy := int((j.position.y - 4) / 16)
		var quer := false
		for dx in [14.0, 24.0]:
			var cx := int((j.position.x + dx) / 16)
			if fase.letra(Vector2i(cx, cy)) in ["C", "^"]: quer = true
		var f := int((j.position.x + 8) / 16)
		var chao := false
		for y in range(cy + 1, 17):
			if fase.tem_chao(Vector2i(f, y)): chao = true
		if not chao: quer = true
		for n in fase._mundo.get_children():
			if n is Inimigo and n.vivo and n.position.x - j.position.x > 0 and n.position.x - j.position.x < 44 and absf(n.position.y - j.position.y) < 34: quer = true
		for k in fase._colegas:
			if k.pos.x - j.position.x > 0 and k.pos.x - j.position.x < 36: quer = true
		if quer:
			acao("pular", true)
			_pulo = 0.42
