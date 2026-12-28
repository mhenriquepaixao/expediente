class_name Abertura
extends Node2D
## A chegada do Marcio: térreo, elevador até o 4º andar, bom dia para a Marcia,
## mochila na mesa, café e uns minutos de paz no espaço de descompressão.
## Esc pula a abertura.

const PISO := 240.0
const PASSOS := [
	{"x": 196.0, "alvo": "Cumprimente a Marcia", "acao": "dar bom dia"},
	{"x": 404.0, "alvo": "Largue a mochila na sua mesa", "acao": "largar a mochila"},
	{"x": 610.0, "alvo": "Pegue um café", "acao": "pegar um café"},
	{"x": 806.0, "alvo": "Sente no espaço de descompressão", "acao": "sentar"},
]
const ELEVADOR := ["Será que chove?", "...", "Você que é da TI, né? Meu PC...", "Ufa. Quarto andar."]

var passo := -1              # -1 = térreo; 0 a 3 = PASSOS
var ocupado := false
var x := 60.0
var _y := 0.0
var _vy := 0.0
var _larg := 480.0
var _t := 0.0
var _hora := 7 * 60 + 38
var _mundo: Node2D
var _hud := CanvasLayer.new()
var _heroi: Sprite2D
var _mochila: Sprite2D
var _marcia: Sprite2D
var _elev: Sprite2D
var _marca: Label
var _alvo: Label
var _dica: Label
var _relogio: Label
var _preto := ColorRect.new()
var _tremor := 0.0
var _saindo := false

func _ready() -> void:
	Jogo.musica(false)
	_hud.layer = 10
	add_child(_hud)
	var faixa := ColorRect.new()
	faixa.color = Color(0.15, 0.12, 0.19, 0.72)
	faixa.size = Vector2(480, 22)
	_hud.add_child(faixa)
	_alvo = _rotulo("", 12, Rect2(10, 2, 330, 18), Color("ffce46"))
	_alvo.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_relogio = _rotulo("", 15, Rect2(390, 0, 80, 20))
	_dica = _rotulo("", 13, Rect2(0, 246, 330, 20), Color("ffce46"))
	_rotulo("%s: pular abertura" % ("Pausa" if DisplayServer.is_touchscreen_available() else "Esc"), 9, Rect2(340, 250, 132, 16), Color("a9c7e8"))
	_preto.color = Color("120e1a")
	_preto.size = Vector2(480, 270)
	_preto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_preto)
	_terreo()
	_clarear()

# ------------------------------------------------------------------ cenários

func _novo_mundo(larg: float, cor: Color) -> void:
	if _mundo:
		_mundo.queue_free()
	_mundo = Node2D.new()
	add_child(_mundo)
	_larg = larg
	_bloco(Rect2(0, 0, larg, 270), Color("ffd9a8"))
	for i in ceili(larg / 480):
		_enfeite("cidade", i * 480 + 240, 170)
	for i in ceili(larg / 160):
		_enfeite("parede", i * 160 + 80, PISO).modulate = cor
	for i in ceili(larg / 16):
		for j in 2:
			var s := _enfeite("tiles", i * 16 + 8, PISO + 16 + j * 16, 5)
			s.frame = j

func _bloco(r: Rect2, cor: Color) -> ColorRect:
	var b := ColorRect.new()
	b.position = r.position
	b.size = r.size
	b.color = cor
	_mundo.add_child(b)
	return b

func _enfeite(nome: String, px: float, base := PISO, quadros := 1) -> Sprite2D:
	var s := Jogo.sprite(nome, quadros)
	s.position = Vector2(px, base - s.texture.get_height() / 2.0)
	_mundo.add_child(s)
	return s

func _placa(t: String, px: float, y := 142.0, cor := Color("3f62a8")) -> void:
	var l := Jogo.texto(t, 9)
	l.add_theme_constant_override("outline_size", 0)
	var w := l.get_minimum_size().x + 16
	var p := Jogo.painel(Rect2(px - w / 2, y, w, 18), cor)
	_mundo.add_child(p)
	l.size = Vector2(w, 18)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)

func _por_heroi(com_mochila: bool) -> void:
	_mochila = Jogo.sprite("mochila")
	_mochila.visible = com_mochila
	_mundo.add_child(_mochila)
	_heroi = Jogo.sprite("jogador", 9)
	_mundo.add_child(_heroi)
	_marca = Jogo.texto("!", 20, Color("ffce46"))
	_mundo.add_child(_marca)

func _terreo() -> void:
	_novo_mundo(480, Color("dfe6f0"))
	_enfeite("porta", 56)
	_enfeite("planta", 108)
	_enfeite("planta", 420)
	_enfeite("quadro", 160, 100)
	_placa("TÉRREO", 240)
	_placa("ELEVADOR: 4º ANDAR", 352)
	_elev = _enfeite("elevador", 352)
	x = 70
	_por_heroi(true)
	_alvo.text = "Pegue o elevador até o 4º andar"

func _quarto_andar() -> void:
	_novo_mundo(960, Color.WHITE)
	_elev = _enfeite("elevador_aberto", 60)
	_placa("4º ANDAR", 60)
	_marcia = _enfeite("marcia", 226, PISO, 3)
	_placa("RECEPÇÃO: MARCIA", 226)
	_enfeite("planta", 290)
	_enfeite("lousa", 320, 108)
	_enfeite("mesa", 430)
	_placa("MESA DO MARCIO (TI)", 430)
	_enfeite("estante", 510)
	_enfeite("cafeteira", 640)
	_placa("CAFÉ: MOVIDO A ISSO", 640)
	_enfeite("puff", 730, PISO, 2)
	_enfeite("mesinha", 836)
	var p := _enfeite("puff", 890, PISO, 2)
	p.frame = 1
	_enfeite("planta", 936)
	_placa("ESPAÇO DE DESCOMPRESSÃO", 816, 142, Color("3c8a78"))
	var ne := Nelci.new()
	ne.position = Vector2(560, PISO)
	ne.passeio = 90.0
	ne.pos_jogador = func(): return Vector2(x, PISO)
	ne.dizer = func(t: String, p: Vector2, cor: Color, dur: float): _falar(t, p, cor, dur)
	_mundo.add_child(ne)
	x = 60
	_por_heroi(true)

# ------------------------------------------------------------------ laço

func _alvo_x() -> float:
	return 352.0 if passo < 0 else PASSOS[passo].x

func _process(d: float) -> void:
	_t += d
	_relogio.text = "%02d:%02d" % [_hora / 60, _hora % 60]
	_tremor = maxf(0, _tremor - d)
	if _mundo == null or _heroi == null:
		return
	var dir := 0.0 if ocupado else Input.get_axis("esquerda", "direita")
	x = clampf(x + dir * (165.0 if Input.is_action_pressed("correr") else 110.0) * d, 14, _larg - 14)
	if not ocupado and _y == 0 and Input.is_action_just_pressed("pular"):
		_vy = -230
		Jogo.som("pulo")
	_vy += 900 * d
	_y = minf(0, _y + _vy * d)
	if _y == 0:
		_vy = 0
	if dir != 0:
		_heroi.flip_h = dir < 0
	if _heroi.hframes == 9:
		_heroi.position = Vector2(x, PISO - 16 + _y)
		_heroi.frame = 6 if _y < 0 else (2 + int(_t * 9) % 4 if dir != 0 else int(_t * 2) % 2)
	_mochila.position = _heroi.position + Vector2(9 if _heroi.flip_h else -9, 3)
	_mochila.flip_h = _heroi.flip_h
	if _marcia and is_instance_valid(_marcia) and not ocupado:
		_marcia.frame = int(_t * 2) % 2
	var cam := clampf(x - 220, 0, _larg - 480)
	_mundo.position = Vector2(-cam, 0)
	if _tremor > 0:
		_mundo.position += Vector2(randf_range(-3, 3), randf_range(-3, 3))
	var ax := _alvo_x()
	var perto := absf(x - ax) < 26 and _y == 0 and not ocupado
	_marca.visible = not ocupado
	_marca.position = Vector2(ax + (30.0 if passo >= 0 else 0.0) - 4, PISO - 76 + sin(_t * 5) * 3)
	_dica.text = ""
	if perto:
		_dica.text = "Aperte %s: %s" % [Jogo.botao_agir(), "chamar o elevador" if passo < 0 else PASSOS[passo].acao]
		if Input.is_action_just_pressed("agir"):
			ocupado = true
			if passo < 0:
				_subir()
			else:
				[_bom_dia, _largar_mochila, _pegar_cafe, _sentar][passo].call()

func _unhandled_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("pausa"):
		_ir_para_fase()

func _espera(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _proximo() -> void:
	passo += 1
	_alvo.text = PASSOS[passo].alvo
	ocupado = false

# ------------------------------------------------------------------ cenas

func _subir() -> void:
	_alvo.text = ""
	Jogo.som("ding")
	_elev.texture = load("res://arte/elevador_aberto.png")
	await _espera(0.6)
	x = 352
	await _espera(0.4)
	await _escurecer()
	# dentro do elevador
	_mundo.queue_free()
	_heroi = null
	_mundo = Node2D.new()
	add_child(_mundo)
	_bloco(Rect2(0, 0, 480, 270), Color("1c1626"))
	_bloco(Rect2(110, 34, 260, 206), Color("8a94ac"))
	_bloco(Rect2(118, 42, 244, 190), Color("c4cbd8"))
	for i in 3:
		_bloco(Rect2(178 + i * 61, 42, 2, 190), Color("a4adbe"))
	_bloco(Rect2(118, 172, 244, 5), Color("8a94ac"))
	_bloco(Rect2(110, 232, 260, 8), Color("4a5480"))
	_mundo.add_child(Jogo.painel(Rect2(208, 48, 64, 34), Color("120e1a")))
	var andar := Jogo.texto("T", 22, Color("5ae682"))
	andar.position = Vector2(208, 48)
	andar.size = Vector2(64, 34)
	andar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	andar.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mundo.add_child(andar)
	var m := _enfeite("mochila", 182, 214)
	m.scale = Vector2(2, 2)
	var eu := _enfeite("jogador", 200, 216, 9)
	eu.scale = Vector2(2, 2)
	var outro := _enfeite("colega1", 290, 216, 2)
	outro.scale = Vector2(2, 2)
	outro.flip_h = true
	Jogo.som("elevador")
	_clarear()
	await _espera(0.5)
	for i in 4:
		andar.text = "%dº" % (i + 1)
		_hora += 1
		var quem := 200.0 if i == 1 else 290.0
		_falar(ELEVADOR[i], Vector2(quem if i != 3 else 200.0, 128), Color("d8ecff") if i in [1, 3] else Color.WHITE, 1.35)
		await _espera(1.45)
	Jogo.calar()
	Jogo.som("ding")
	await _escurecer()
	_quarto_andar()
	passo = -1
	_proximo()
	_clarear()

func _bom_dia() -> void:
	_heroi.flip_h = false
	_falar("Bom dia, Marcia!", Vector2(x, 186), Color("d8ecff"), 1.5)
	await _espera(1.1)
	_marcia.frame = 2
	Jogo.som("documento")
	_falar("Bom dia, Marcio! Chegou cedo!", Vector2(236, 170), Color("ffe2a8"), 1.9)
	await _espera(1.9)
	_falar("Já tem três pessoas te procurando.", Vector2(246, 170), Color("ffe2a8"), 1.9)
	await _espera(1.8)
	_hora += 3
	_proximo()

func _largar_mochila() -> void:
	_heroi.flip_h = false
	_mochila.visible = false
	var m := _enfeite("mochila", 414, PISO - 24)
	m.position.y -= 22
	var tw := create_tween()
	tw.tween_property(m, "position:y", m.position.y + 22, 0.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await tw.finished
	Jogo.som("caixa")
	_falar("Ahh... 8 quilos de cabo que eu nunca uso.", Vector2(x + 10, 186), Color("d8ecff"), 2.0)
	await _espera(1.9)
	_hora += 2
	_proximo()

func _pegar_cafe() -> void:
	_heroi.flip_h = false
	for i in 4:
		Jogo.som("agua", 0.6 + i * 0.12)
		await _espera(0.28)
	var c := Jogo.sprite("cafe", 2)
	c.position = Vector2(638, PISO - 26)
	_mundo.add_child(c)
	var tw := create_tween()
	tw.tween_property(c, "position", Vector2(x + 12, PISO - 14), 0.35)
	await tw.finished
	Jogo.som("cafe")
	c.reparent(_heroi)
	c.position = Vector2(12, 2)
	_falar("Agora sim, bom dia.", Vector2(x, 186), Color("d8ecff"), 1.5)
	await _espera(1.3)
	_hora += 3
	_proximo()

func _sentar() -> void:
	_alvo.text = ""
	_enfeite("puff", 806, PISO, 2)
	for f in _heroi.get_children():
		f.queue_free()
	_heroi.texture = load("res://arte/sentado.png")
	_heroi.hframes = 2
	_heroi.flip_h = false
	_heroi.frame = 0
	x = 806
	_heroi.position = Vector2(806, PISO - 22)
	_heroi.move_to_front()
	_falar("Paz.", Vector2(806, 176), Color("d8ecff"), 1.0)
	await _espera(1.1)
	_falar("Silêncio.", Vector2(806, 176), Color("d8ecff"), 1.0)
	await _espera(1.1)
	_heroi.frame = 1
	_falar("Café.", Vector2(806, 176), Color("d8ecff"), 1.0)
	await _espera(1.2)
	_heroi.frame = 0
	_hora = 7 * 60 + 58
	for i in 2:
		await _espera(0.6)
		_hora += 1
		Jogo.som("tecla")
	_tremor = 1.0
	Jogo.som("rogerio")
	var l := _rotulo("ROGÉRIO", 38, Rect2(0, 62, 480, 46), Color("ff6aa8"))
	l.add_theme_constant_override("outline_size", 10)
	l.pivot_offset = Vector2(240, 23)
	for i in 6:
		await _espera(0.11)
		l.text += "O"
		l.rotation = randf_range(-0.05, 0.05)
	l.text += "!"
	await _espera(0.7)
	_falar("É Marcio... e acabou a paz.", Vector2(806, 176), Color("d8ecff"), 1.8)
	await _espera(1.7)
	_ir_para_fase()

func _ir_para_fase() -> void:
	if _saindo:
		return
	_saindo = true
	ocupado = true
	Jogo.calar()
	await _escurecer()
	get_tree().change_scene_to_file("res://cenas/fase.tscn")

# ------------------------------------------------------------------ apoio

func _rotulo(t: String, tam: int, r: Rect2, cor := Color.WHITE) -> Label:
	var l := Jogo.texto(t, tam, cor)
	l.position = r.position
	l.size = r.size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud.add_child(l)
	return l

func _falar(t: String, p: Vector2, cor: Color, dur: float) -> void:
	var l := Jogo.texto(t, 11, cor)
	_mundo.add_child(l)
	var w := l.get_minimum_size().x
	l.position = Vector2(clampf(p.x - w / 2, 6, maxf(_larg, 480) - w - 6), p.y)
	Jogo.empilhar(l)
	var tw := l.create_tween()
	tw.tween_interval(dur * 0.8)
	tw.tween_property(l, "modulate:a", 0.0, dur * 0.2)
	tw.tween_callback(l.queue_free)

func _escurecer() -> void:
	_preto.move_to_front()
	var tw := create_tween()
	tw.tween_property(_preto, "modulate:a", 1.0, 0.3)
	await tw.finished

func _clarear() -> void:
	create_tween().tween_property(_preto, "modulate:a", 0.0, 0.4)
