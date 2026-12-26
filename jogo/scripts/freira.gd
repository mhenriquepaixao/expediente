class_name Freira
extends Node2D
## Passeia pelo escritório e abençoa o Marcio:
## devolve um coração e o protege por alguns segundos.

const VEL := 20.0
const PASSEIO := 36.0        # quanto anda para cada lado
const PROTECAO := 7.0
const ESPERA := 12.0         # intervalo até poder abençoar de novo
const FRASES := [
	"Deus te abençoe, meu filho!", "Vai com fé que o sistema volta!", "Rezei pelo seu backup.",
	"Paciência é virtude. Reiniciar também.", "Vai em paz, e sem chamados!", "Já acendi uma vela pro servidor.",
	"Coragem, Marcio! Isso também passa.",
]
static var _proxima := 0

var fase: Fase
var _origem := 0.0
var _dir := 1.0
var _t := 0.0
var _pausa := 0.0
var _espera := 0.0
var _sp: Sprite2D

func _ready() -> void:
	z_index = 3
	_origem = position.x
	_sp = Jogo.sprite("freira", 3)
	_sp.position.y = -16
	add_child(_sp)

func _physics_process(d: float) -> void:
	_t += d
	_espera = maxf(0, _espera - d)
	var j := fase.jogador
	if _pausa > 0:
		_pausa -= d
		_sp.frame = 2
		_sp.flip_h = j.position.x < position.x
		return
	position.x += _dir * VEL * d
	if absf(position.x - _origem) > PASSEIO:
		_dir = signf(_origem - position.x)
	_sp.frame = int(_t * 4) % 2
	_sp.flip_h = _dir < 0
	if _espera <= 0 and absf(j.position.x - position.x) < 26 and absf(j.position.y - position.y) < 44:
		_abencoar(j)

func _abencoar(j: Jogador) -> void:
	_pausa = 1.6
	_espera = ESPERA
	j.bencao = PROTECAO
	fase.energia = mini(3, fase.energia + 1)
	Jogo.som("bencao")
	fase.flutuar(FRASES[_proxima % FRASES.size()], position + Vector2(0, -60), Color("fff0a8"), 2.4)
	_proxima += 1
	for i in 8:
		var b := Jogo.sprite("brilho")
		b.position = Vector2(randf_range(-12, 12), randf_range(-30, -4))
		b.z_index = 6
		j.add_child(b)
		var tw := b.create_tween()
		tw.tween_interval(i * 0.06)
		tw.tween_property(b, "position:y", b.position.y - 22, 0.8)
		tw.parallel().tween_property(b, "modulate:a", 0.0, 0.8)
		tw.tween_callback(b.queue_free)
