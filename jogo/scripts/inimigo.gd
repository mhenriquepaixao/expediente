class_name Inimigo
extends CharacterBody2D
## Um script para todos os tipos: bug, boleto, leao (do imposto), telefone, email e impressora.

const PONTOS := {"bug": 50, "boleto": 60, "leao": 120, "telefone": 80, "email": 100, "impressora": 150}

var tipo := "bug"
var fase: Fase
var vivo := true
var _dir := -1.0
var _t := 0.0
var _origem: Vector2
var _sp: Sprite2D

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	z_index = 4
	var forma := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(14, 18)
	forma.shape = r
	forma.position.y = -9
	add_child(forma)
	_sp = Jogo.sprite(tipo, 2)
	_sp.position.y = -11
	add_child(_sp)
	_origem = position
	_t = position.x * 0.013

func _physics_process(d: float) -> void:
	var j := fase.jogador
	if not vivo or absf(j.position.x - position.x) > 330:
		return
	_t += d
	match tipo:
		"bug", "boleto", "leao":
			velocity.x = _dir * (52 if tipo == "leao" else 32)
			velocity.y += 900 * d
			_sp.frame = int(_t * 6) % 2
			_sp.flip_h = _dir > 0
			move_and_slide()
			var pe := Vector2i(int((position.x + _dir * 9) / 16), int((position.y + 4) / 16))
			if is_on_wall() or (is_on_floor() and not fase.tem_chao(pe)):
				_dir *= -1
		"telefone":
			velocity.y += 900 * d
			if is_on_floor() and fmod(_t, 1.5) < d:
				velocity.y = -290
			_sp.frame = 0 if is_on_floor() else 1
			_sp.rotation = sin(_t * 40) * 0.08 if is_on_floor() else 0.0
			move_and_slide()
		"email":
			position = _origem + Vector2(sin(_t * 0.9) * 44, sin(_t * 2.6) * 16)
			_sp.frame = int(_t * 8) % 2
			_sp.flip_h = cos(_t * 0.9) < 0
		"impressora":
			var ciclo := fmod(_t, 2.3)
			_sp.frame = 1 if ciclo > 1.8 else 0
			_sp.flip_h = j.position.x > position.x
			if ciclo < d and absf(j.position.x - position.x) < 230:
				fase.atirar(position + Vector2(0, -8), signf(j.position.x - position.x))
	if position.y > 330:
		queue_free()
		return
	var meu := Rect2(position + Vector2(-8, -18), Vector2(16, 18))
	if meu.intersects(j.corpo()):
		if j.velocity.y > 20 and j.position.y < position.y - 7:
			_pisado(j)
		else:
			j.ferir(position.x)

## A Nelci varre os bugs do caminho.
func varrer() -> void:
	vivo = false
	Jogo.som("pisao", 1.4)
	var tw := create_tween()
	tw.tween_property(_sp, "rotation", TAU, 0.35)
	tw.parallel().tween_property(_sp, "scale", Vector2(0.1, 0.1), 0.35)
	tw.tween_callback(queue_free)

func _pisado(j: Jogador) -> void:
	vivo = false
	j.quicar()
	Jogo.som("pisao")
	fase.pontuar(PONTOS[tipo], position + Vector2(0, -26))
	var tw := create_tween()
	tw.tween_property(_sp, "scale", Vector2(1.3, 0.25), 0.08)
	tw.parallel().tween_property(_sp, "position:y", -3.0, 0.08)
	tw.tween_property(_sp, "modulate:a", 0.0, 0.35)
	tw.tween_callback(queue_free)
