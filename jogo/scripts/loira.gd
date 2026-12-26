class_name Loira
extends CharacterBody2D
## Aparece gritando "ROGÉRIOOOOO!" e corre atrás do Marcio com um pedido urgente.
## Ela nunca acerta o nome dele: essa é a piada.
## Não dá para derrotar: corra, pule por cima ou aguente até ela desistir.

const VEL := 172.0            # andando você é alcançado; correndo, escapa
const DURACAO := 7.0
const PEDIDOS := [
	"Meu mouse sumiu! ...Achei.", "A tela tá preta! Era o descanso.", "Apaguei a internet sem querer!",
	"A impressora me olhou torto!", "Imprimiu em chinês DE NOVO!", "Cadê o botão 'qualquer tecla'?!",
	"Rogério, meu e-mail não abre!", "Valeu, Rogério! ...É Marcos, né?",
]
const DESISTE := ["Tá bom, eu abro um chamado...", "Aff, pergunto pro estagiário!", "Deixa, voltou sozinho!", "Ué, você não é o Rogério?"]

var fase: Fase
var _t := 0.0
var _saindo := false
var _sp: Sprite2D

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	z_index = 4
	var forma := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(10, 27)
	forma.shape = r
	forma.position.y = -13.5
	add_child(forma)
	_sp = Jogo.sprite("loira", 6)
	_sp.position.y = -16
	add_child(_sp)
	fase.gritar()

func _physics_process(d: float) -> void:
	var j := fase.jogador
	_t += d
	velocity.y = minf(velocity.y + 950 * d, 420)
	var dir := signf(j.position.x - position.x)
	if _saindo:
		dir = -dir if dir != 0 else -1.0
	if _t < 0.7 and not _saindo:              # parada, só gritando
		velocity.x = 0
		_sp.frame = 1
		_sp.flip_h = dir < 0
		_sp.position.x = randf_range(-1, 1)
	else:
		velocity.x = move_toward(velocity.x, dir * VEL, 420 * d)
		_sp.frame = 2 + int(_t * 11) % 4
		if absf(velocity.x) > 5:
			_sp.flip_h = velocity.x < 0
		var f := Vector2i(int((position.x + signf(velocity.x) * 12) / 16), int((position.y + 4) / 16))
		if is_on_floor() and (is_on_wall() or not _chao_abaixo(f)):
			velocity.y = -370
	move_and_slide()
	if position.y > 330:
		queue_free()
		return
	if _saindo:
		if absf(j.position.x - position.x) > 320 or _t > 5:
			queue_free()
		return
	var meu := Rect2(position + Vector2(-6, -27), Vector2(12, 27))
	if _t > 0.7 and j.invencivel <= 0 and meu.intersects(j.corpo()):
		if j.bencao > 0:                      # abençoado: ela se acalma
			fase.flutuar("Ai, desculpa... bom dia, irmã!", position + Vector2(0, -44), Color("ff9ac4"), 2.0)
			fase.pontuar(200, j.position + Vector2(0, -36))
			_sair()
			return
		fase.minutos += 20
		fase.energia = maxi(1, fase.energia - 1)
		j.preso = 1.6
		j.invencivel = 3.0
		Jogo.som("papo", 1.5)
		fase.flutuar(PEDIDOS.pick_random(), j.position + Vector2(0, -44), Color("ff9ac4"), 2.2)
		fase.flutuar("+20 min", j.position + Vector2(0, -60), Color("fa5a5a"), 2.2)
		_sair()
	elif _t > DURACAO:
		fase.flutuar(DESISTE.pick_random(), position + Vector2(0, -44), Color("ff9ac4"), 2.0)
		fase.pontuar(200, j.position + Vector2(0, -36))
		_sair()

func _sair() -> void:
	_saindo = true
	_t = 0

func _chao_abaixo(c: Vector2i) -> bool:
	for y in range(c.y, 17):
		if fase.tem_chao(Vector2i(c.x, y)):
			return true
	return false
