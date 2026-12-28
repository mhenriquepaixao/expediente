class_name Nelci
extends Node2D
## A Nelci, da limpeza: passa com o carrinho amarelo, recolhe o lixo,
## varre os bugs do caminho e cumprimenta o Marcio.

const VEL := 34.0
const FALAS := [
	["Bom dia, Marcio!", "Bom dia, Nelci!"],
	["Oi, Marcio! Tá magrinho, almoçou?", "Ainda não, Nelci..."],
	["Marcio, achei seu pendrive no lixo!", "Nelci, você é um anjo!"],
	["Olha o chão molhado, Marcio!", "Opa! Valeu, Nelci!"],
]
static var _proxima := 0

var passeio := 62.0
var fase: Fase                  # vazio na abertura
var pos_jogador: Callable       # devolve a posição do Marcio
var dizer: Callable             # (texto, posição, cor, duração)
var _origem := 0.0
var _dir := -1.0
var _t := 0.0
var _acena := 0.0
var _espera := 0.0
var _resposta := ""
var _sp: Sprite2D
var _carro: Sprite2D
var _lixos: Array[Dictionary] = []

func _ready() -> void:
	z_index = 2
	_origem = position.x
	_carro = Jogo.sprite("carrinho")
	_carro.position.y = -17
	add_child(_carro)
	_sp = Jogo.sprite("nelci", 5)
	_sp.position.y = -16
	add_child(_sp)
	for i in 4:
		var s := Jogo.sprite("lixo", 3)
		s.frame = i % 3
		s.position = Vector2(_origem - passeio + (i + 0.5) * passeio / 2.0, position.y - 6)
		get_parent().add_child.call_deferred(s)
		_lixos.append({"s": s, "volta": 0.0})

func _physics_process(d: float) -> void:
	_t += d
	_espera = maxf(0, _espera - d)
	var j: Vector2 = pos_jogador.call()
	for l in _lixos:                       # lixo novo sempre aparece...
		if not l.s.visible:
			l.volta -= d
			l.s.visible = l.volta <= 0
	if _acena > 0:
		_acena -= d
		_sp.frame = 4
		_sp.flip_h = j.x < position.x
		if _resposta != "" and _acena < 1.0:
			dizer.call(_resposta, j + Vector2(0, -44), Color("d8ecff"), 1.5)
			_resposta = ""
		return
	position.x += _dir * VEL * d
	if absf(position.x - _origem) > passeio:
		_dir = signf(_origem - position.x)
	_sp.frame = 2 + int(_t * 5) % 2
	_sp.flip_h = _dir < 0
	_carro.flip_h = _dir < 0
	_carro.position.x = _dir * 23
	var frente := position.x + _dir * 24
	for l in _lixos:                       # ...e ela sempre recolhe
		if l.s.visible and absf(l.s.position.x - frente) < 6:
			l.s.visible = false
			l.volta = randf_range(9.0, 14.0)
			if absf(j.x - position.x) < 200:
				Jogo.som("tecla", 0.6)
	if fase:
		_varrer_bugs(frente)
	if _espera <= 0 and absf(j.x - position.x) < 48 and absf(j.y - position.y) < 50:
		_acena = 2.0
		_espera = 16.0
		var f: Array = FALAS[_proxima % FALAS.size()]
		_proxima += 1
		_resposta = f[1]
		dizer.call(f[0], position + Vector2(0, -58), Color("fff0a8"), 1.8)
		Jogo.som("documento", 0.8)
		if fase:
			fase.pontuar(50, position + Vector2(0, -40))

func _varrer_bugs(frente: float) -> void:
	for n in get_parent().get_children():
		if n is Inimigo and n.tipo == "bug" and n.vivo and absf(n.position.x - frente) < 14 and absf(n.position.y - position.y) < 12:
			n.varrer()
			dizer.call("Bug? Já varri!", position + Vector2(0, -58), Color("fff0a8"), 1.5)
