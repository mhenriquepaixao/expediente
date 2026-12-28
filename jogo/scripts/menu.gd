extends Control
## Tela inicial.

var _t := 0.0
var _heroi: Sprite2D
var _loira: Sprite2D
var _aviso: Label

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	var ceu := ColorRect.new()
	ceu.color = Color("8fd0ee")
	ceu.size = Vector2(480, 270)
	add_child(ceu)
	var cid := Jogo.sprite("cidade")
	cid.centered = false
	cid.position = Vector2(0, 60)
	add_child(cid)
	for i in 3:
		var p := Jogo.sprite("parede")
		p.centered = false
		p.position = Vector2(i * 160, 0)
		add_child(p)
	for i in 30:
		for j in 2:
			var t := Jogo.sprite("tiles", 5)
			t.frame = j
			t.centered = false
			t.position = Vector2(i * 16, 238 + j * 16)
			add_child(t)
	for item in [["elevador", 40, 210], ["mesa", 370, 218], ["planta", 428, 222], ["chefe", 330, 222], ["loira", 66, 222]]:
		var s := Jogo.sprite(item[0], {"chefe": 2, "loira": 6}.get(item[0], 1))
		s.position = Vector2(item[1], item[2])
		s.flip_h = item[0] == "chefe"
		add_child(s)
		if item[0] == "loira":
			_loira = s
	_heroi = Jogo.sprite("jogador", 9)
	_heroi.position = Vector2(100, 222)
	add_child(_heroi)
	_centro("EXPEDIENTE", 44, 18, Color("ffce46"))
	_centro("um dia na TI com o Marcio, das 8h às 18h", 14, 66)
	add_child(Jogo.painel(Rect2(112, 92, 256, 74)))
	_centro("Setas ou A/D: andar     Shift: correr", 11, 98)
	_centro("Espaço: pular     E: fazer tarefa", 11, 114)
	_centro("Esc: pausa     F11: tela cheia", 11, 130)
	_centro("Também funciona com controle", 10, 146, Color("a9c7e8"))
	_aviso = _centro("Aperte Espaço ou Enter para bater o ponto", 13, 174, Color("ffffff"))
	Jogo.musica(true)

func _centro(t: String, tam: int, y: float, cor := Color.WHITE) -> Label:
	var l := Jogo.texto(t, tam, cor)
	l.position = Vector2(0, y)
	l.size.x = 480
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(l)
	return l

func _process(d: float) -> void:
	_t += d
	_heroi.frame = 2 + int(_t * 9) % 4
	_heroi.position.x = 100 + fmod(_t * 40, 190)
	_loira.frame = 2 + int(_t * 10) % 4
	_loira.position.x = _heroi.position.x - 38
	_aviso.visible = fmod(_t, 1.0) < 0.7

func _unhandled_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("pular") or ev.is_action_pressed("agir"):
		Jogo.som("tarefa")
		get_tree().change_scene_to_file("res://cenas/abertura.tscn")
	elif ev.is_action_pressed("pausa") and not OS.has_feature("web"):
		get_tree().quit()
