class_name Minijogo
extends CanvasLayer
## Minijogos: 1 = chamados, 2 = impressora, 3 = phishing, 4 = boletos, 5 = balancete.
## O relógio da fase continua andando enquanto a janela está aberta.

signal concluido
signal errou

const SETAS := {"esquerda": "<", "direita": ">", "cima": "^", "baixo": "v"}
const EMAILS := ["Chamado: \"não liga\" (estava na tomada?)", "Chamado: \"esqueci a senha de novo\"", "Chamado: \"o sistema caiu. URGENTE!!!\""]
const CONFIAVEIS := [
	"De: rh@expediente.com.br\nSegue o holerite do mês", "De: chefe@expediente.com.br\nPode ver meu monitor?",
	"De: compras@expediente.com.br\nChegaram os mouses novos", "De: copa@expediente.com.br\nAcabou o café. É grave.",
]
const GOLPES := [
	"De: rh@expedlente.com.br\nSeu holerite está bloqueado!", "De: chefe@expediente-br.example\nCompre 10 vales-presente já",
	"De: suporte@expedient.com.br\nConfirme sua senha aqui", "De: premio@expediente.example\nVocê ganhou um notebook!!!",
]
const TOTAL := 3

var tipo := 1
var etapa := 0
var _seq: Array = []
var _pos := 0
var _tempo := 0.0
var _marca := 0.0
var _zona := 0.5
var _igual := true
var _resp := ""
var _fim := false
var _ordem := [0, 1, 2, 3]
var _info: Label
var _corpo: Label
var _passo: Label
var _area: Control

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	var esc := ColorRect.new()
	esc.color = Color(0.1, 0.08, 0.15, 0.55)
	esc.size = Vector2(480, 270)
	add_child(esc)
	add_child(Jogo.painel(Rect2(90, 62, 300, 150)))
	_rotulo(["Atender chamados", "Consertar a impressora", "Caçar phishing", "Conferir boletos", "Fechar o balancete"][tipo - 1], 18, 68, Color("ffce46"))
	_info = _rotulo("", 12, 94)
	_corpo = _rotulo("", 26, 118)
	_passo = _rotulo("", 11, 190, Color("a9c7e8"))
	_area = Control.new()
	_area.draw.connect(_desenhar)
	add_child(_area)
	_ordem.shuffle()
	_nova()

func _rotulo(t: String, tam: int, y: float, cor := Color.WHITE) -> Label:
	var l := Jogo.texto(t, tam, cor)
	l.position = Vector2(94, y)
	l.size.x = 292
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(l)
	return l

func _nova() -> void:
	_passo.text = "%d de %d" % [etapa + 1, TOTAL]
	match tipo:
		1:
			_seq.clear()
			for i in 4 + etapa:
				_seq.append(SETAS.keys().pick_random())
			_pos = 0
			_tempo = 6.0
			_info.text = EMAILS[etapa]
		2:
			_marca = 0.0
			_zona = randf_range(0.25, 0.75)
			_info.text = "Aperte Espaço ou E na faixa verde"
		3:
			_igual = randf() < 0.5
			_corpo.add_theme_font_size_override("font_size", 20)
			var m: String = (CONFIAVEIS if _igual else GOLPES)[_ordem[etapa]]
			_corpo.text = m
			_info.text = "O endereço da empresa é @expediente.com.br"
			_passo.text = "<  É golpe        Confiável  >\n%d de %d" % [etapa + 1, TOTAL]
			_passo.position.y = 174
		4:
			var v := randi_range(100, 9899) + randi_range(1, 99) / 100.0
			_igual = randf() < 0.5
			var o: float = v if _igual else v + [0.10, 1.0, 9.0, 90.0, -10.0].pick_random()
			_corpo.add_theme_font_size_override("font_size", 20)
			_corpo.text = "Pedido:  R$ %s\nBoleto:  R$ %s" % [_moeda(v), _moeda(o)]
			_info.text = "O boleto bate com o pedido?"
			_passo.text = "<  Não paga        Pode pagar  >\n%d de %d" % [etapa + 1, TOTAL]
			_passo.position.y = 174
		5:
			var falta := randi_range(2, 9) * 50
			var cred := randi_range(4, 30) * 50
			var ops := [falta, falta + 50, falta - 50]
			ops.shuffle()
			_resp = ["esquerda", "cima", "direita"][ops.find(falta)]
			_corpo.add_theme_font_size_override("font_size", 20)
			_corpo.text = "Débito:  %d\nCrédito:  %d + ?" % [cred + falta, cred]
			_info.text = "Quanto falta para o balancete bater?"
			_passo.text = "<  %d          ^  %d          >  %d\n%d de %d" % [ops[0], ops[1], ops[2], etapa + 1, TOTAL]
			_passo.position.y = 174
	_area.queue_redraw()

func _moeda(v: float) -> String:
	var t := ("%.2f" % v).replace(".", ",")
	return t.insert(t.length() - 6, ".") if t.length() > 6 else t

func _process(d: float) -> void:
	if _fim:
		return
	if tipo == 1:
		_tempo -= d
		if _tempo <= 0:
			_falha()
	elif tipo == 2:
		_marca += d * (0.75 + etapa * 0.25)
	_area.queue_redraw()

func pos_marca() -> float:
	return pingpong(_marca, 1.0)

func na_zona() -> bool:
	return absf(pos_marca() - _zona) < 0.09

## Ação correta neste instante (usada pelo teste automático).
func acao_certa() -> String:
	if _fim:
		return ""
	match tipo:
		1: return _seq[_pos]
		2: return "agir" if na_zona() else ""
	if tipo == 5:
		return _resp
	return "direita" if _igual else "esquerda"

func _input(ev: InputEvent) -> void:
	if _fim or ev.is_echo():
		return
	if ev is InputEventJoypadMotion:
		return
	if tipo == 2:
		if ev.is_action_pressed("agir") or ev.is_action_pressed("pular"):
			if na_zona(): _acerto()
			else: _falha()
	else:
		for a in SETAS:
			if ev.is_action_pressed(a):
				if tipo == 1:
					if a == _seq[_pos]:
						_pos += 1
						Jogo.som("tecla", 1.0 + _pos * 0.08)
						if _pos == _seq.size(): _acerto()
					else: _falha()
				elif tipo == 5:
					if a == _resp: _acerto()
					elif a != "baixo": _falha()
				elif a == "esquerda" or a == "direita":
					if (a == "direita") == _igual: _acerto()
					else: _falha()
				break
	if not ev.is_action("pausa"):
		get_viewport().set_input_as_handled()

func _acerto() -> void:
	etapa += 1
	if etapa < TOTAL:
		Jogo.som("documento")
		_nova()
		return
	_fim = true
	Jogo.som("tarefa")
	_info.text = "Tarefa concluída!"
	_corpo.add_theme_font_size_override("font_size", 30)
	_corpo.text = "OK"
	_corpo.position.y = 124
	_passo.text = ""
	_area.queue_redraw()
	await get_tree().create_timer(0.8).timeout
	concluido.emit()

func _falha() -> void:
	Jogo.som("erro")
	errou.emit()
	_nova()
	_passo.text = _passo.text.get_slice("\n", 0) + "\nOps! Lá se vão 10 minutos."
	_passo.position.y = 174

func _desenhar() -> void:
	if _fim:
		return
	if tipo == 1:
		var n := _seq.size()
		for i in n:
			var c := Vector2(240 + (i - (n - 1) / 2.0) * 34, 140)
			var cor := Color("50be78") if i < _pos else (Color("ffce46") if i == _pos else Color("5a5470"))
			_area.draw_rect(Rect2(c - Vector2(14, 14), Vector2(28, 28)), cor)
			var ang: float = {"direita": 0.0, "baixo": PI / 2, "esquerda": PI, "cima": -PI / 2}[_seq[i]]
			var pts := PackedVector2Array()
			for q in [Vector2(9, 0), Vector2(0, -8), Vector2(0, -3), Vector2(-8, -3), Vector2(-8, 3), Vector2(0, 3), Vector2(0, 8)]:
				pts.append(c + q.rotated(ang))
			_area.draw_colored_polygon(pts, Color("261e30") if i <= _pos else Color.WHITE)
		_area.draw_rect(Rect2(140, 170, 200, 6), Color("5a5470"))
		_area.draw_rect(Rect2(140, 170, 200 * maxf(0, _tempo) / 6.0, 6), Color("fa5a5a") if _tempo < 2 else Color("78c8fa"))
	elif tipo == 2:
		_area.draw_rect(Rect2(120, 134, 240, 22), Color("5a5470"))
		_area.draw_rect(Rect2(120 + (_zona - 0.09) * 240, 134, 0.18 * 240, 22), Color("50be78"))
		_area.draw_rect(Rect2(118 + pos_marca() * 240, 128, 4, 34), Color.WHITE)
