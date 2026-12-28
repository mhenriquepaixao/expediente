extends Node
## Autoload "Jogo": controles, sons e utilidades usados em todo o projeto.

const TECLAS := {
	"esquerda": [KEY_LEFT, KEY_A], "direita": [KEY_RIGHT, KEY_D],
	"cima": [KEY_UP, KEY_W], "baixo": [KEY_DOWN, KEY_S],
	"pular": [KEY_SPACE, KEY_UP, KEY_W, KEY_Z], "correr": [KEY_SHIFT, KEY_X],
	"agir": [KEY_E, KEY_ENTER], "pausa": [KEY_ESCAPE, KEY_P], "tela_cheia": [KEY_F11],
}
const BOTOES := {
	"esquerda": JOY_BUTTON_DPAD_LEFT, "direita": JOY_BUTTON_DPAD_RIGHT,
	"cima": JOY_BUTTON_DPAD_UP, "baixo": JOY_BUTTON_DPAD_DOWN,
	"pular": JOY_BUTTON_A, "correr": JOY_BUTTON_X, "agir": JOY_BUTTON_B, "pausa": JOY_BUTTON_START,
}
const SONS := ["pulo", "documento", "pisao", "dano", "cafe", "caixa", "tecla", "erro", "papo", "tarefa", "agua", "perdeu", "vitoria", "rogerio", "bencao", "chamada", "desligou", "ding", "elevador"]

var _sons := {}
var _vozes: Array[AudioStreamPlayer] = []
var _musica := AudioStreamPlayer.new()
var _i := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for acao in TECLAS:
		InputMap.add_action(acao, 0.4)
		for t in TECLAS[acao]:
			var ev := InputEventKey.new()
			ev.physical_keycode = t
			InputMap.action_add_event(acao, ev)
		if BOTOES.has(acao):
			var b := InputEventJoypadButton.new()
			b.button_index = BOTOES[acao]
			InputMap.action_add_event(acao, b)
	for par in [["esquerda", -1.0], ["direita", 1.0]]:
		var m := InputEventJoypadMotion.new()
		m.axis = JOY_AXIS_LEFT_X
		m.axis_value = par[1]
		InputMap.action_add_event(par[0], m)
	for s in SONS:
		_sons[s] = load("res://sons/%s.wav" % s)
	for n in 8:
		var v := AudioStreamPlayer.new()
		v.volume_db = -6
		add_child(v)
		_vozes.append(v)
	add_child(_musica)
	_musica.volume_db = -14
	var w: AudioStreamWAV = load("res://sons/musica.wav")
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = int(w.get_length() * w.mix_rate)
	_musica.stream = w

func _input(ev: InputEvent) -> void:
	if ev.is_action_pressed("tela_cheia"):
		var cheia := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if cheia else DisplayServer.WINDOW_MODE_FULLSCREEN)

## Sobe uma fala até ela não cobrir outra que ainda está na tela.
func empilhar(l: Label) -> void:
	var tam := l.get_minimum_size()
	for tentativa in 6:
		var livre := true
		for o in get_tree().get_nodes_in_group("falas"):
			if o != l and absf(o.position.y - l.position.y) < 14 and o.position.x < l.position.x + tam.x and l.position.x < o.position.x + o.size.x:
				l.position.y = o.position.y - 15
				livre = false
		if livre:
			break
	l.add_to_group("falas")

## Nome do botão de ação: tecla E no computador, botão Tarefa na tela de toque.
func botao_agir() -> String:
	return "Tarefa" if DisplayServer.is_touchscreen_available() else "E"

func calar() -> void:
	for v in _vozes:
		v.stop()

func som(nome: String, tom := 1.0) -> void:
	_i = (_i + 1) % _vozes.size()
	_vozes[_i].stream = _sons[nome]
	_vozes[_i].pitch_scale = tom
	_vozes[_i].play()

func musica(ligada: bool) -> void:
	if ligada and not _musica.playing:
		_musica.play()
	elif not ligada:
		_musica.stop()

func sprite(nome: String, quadros := 1) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://arte/%s.png" % nome)
	s.hframes = quadros
	return s

func texto(t: String, tam := 12, cor := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam + 3)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color("261e30"))
	l.add_theme_constant_override("outline_size", 4)
	return l

func painel(ret: Rect2, cor := Color("2f2840")) -> Panel:
	var p := Panel.new()
	var e := StyleBoxFlat.new()
	e.bg_color = cor
	e.border_color = Color("f4ecd8")
	e.set_border_width_all(2)
	e.set_corner_radius_all(4)
	p.add_theme_stylebox_override("panel", e)
	p.position = ret.position
	p.size = ret.size
	return p
