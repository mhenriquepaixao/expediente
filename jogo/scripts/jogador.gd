class_name Jogador
extends CharacterBody2D
## Protagonista. Ajuste a sensação do pulo e da corrida nestas constantes.

signal machucou
signal caiu

const ANDAR := 125.0
const CORRER := 185.0
const ACEL := 900.0
const ACEL_AR := 650.0
const GRAVIDADE := 950.0
const PULO := -368.0
const QUEDA_MAX := 420.0
const COYOTE := 0.09      # tolerância para pular logo após sair da borda
const BUFFER := 0.11      # tolerância para apertar pulo antes de tocar o chão

var fase: Fase
var turbo := 0.0          # segundos de café restantes
var invencivel := 0.0
var bencao := 0.0         # segundos de proteção da freira
var preso := 0.0          # segundos preso na conversa
var _coyote := 0.0
var _buffer := 0.0
var _anim := 0.0
var _dano := 0.0
var _sp: Sprite2D
var _aureola: Sprite2D
var cam := Camera2D.new()
var tremor := 0.0         # segundos de tela tremendo
var parado := 0.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 3.0
	z_index = 5
	var forma := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(10, 27)
	forma.shape = r
	forma.position.y = -13.5
	add_child(forma)
	_sp = Jogo.sprite("jogador", 9)
	_sp.position.y = -16
	add_child(_sp)
	_aureola = Jogo.sprite("aureola")
	_aureola.visible = false
	add_child(_aureola)
	cam.position = Vector2(40, -40)
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = fase.largura * 16
	cam.limit_bottom = 270
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 7
	add_child(cam)

func corpo() -> Rect2:
	return Rect2(position + Vector2(-5, -27), Vector2(10, 27))

func _physics_process(d: float) -> void:
	turbo = maxf(0, turbo - d)
	invencivel = maxf(0, invencivel - d)
	bencao = maxf(0, bencao - d)
	preso = maxf(0, preso - d)
	_dano = maxf(0, _dano - d)
	tremor = maxf(0, tremor - d)
	cam.offset = Vector2(randf_range(-3, 3), randf_range(-3, 3)) if tremor > 0 else Vector2.ZERO
	parado = parado + d if absf(velocity.x) < 5 and is_on_floor() else 0.0
	var livre := preso <= 0 and _dano <= 0
	var dir := Input.get_axis("esquerda", "direita") if livre else 0.0
	var vel := CORRER if Input.is_action_pressed("correr") else ANDAR
	if turbo > 0:
		vel *= 1.25
	if _dano <= 0:
		velocity.x = move_toward(velocity.x, dir * vel, (ACEL if is_on_floor() else ACEL_AR) * d)
	_coyote = COYOTE if is_on_floor() else _coyote - d
	_buffer = BUFFER if livre and Input.is_action_just_pressed("pular") else _buffer - d
	velocity.y = minf(velocity.y + GRAVIDADE * d, QUEDA_MAX)
	if _buffer > 0 and _coyote > 0:
		velocity.y = PULO * (1.12 if turbo > 0 else 1.0)
		_buffer = 0
		_coyote = 0
		Jogo.som("pulo")
	if Input.is_action_just_released("pular") and velocity.y < -140:
		velocity.y = -140          # soltar cedo = pulo curto
	var subindo := velocity.y < 0
	move_and_slide()
	if subindo:
		for i in get_slide_collision_count():
			var c := get_slide_collision(i)
			if c.get_normal().y > 0.5 and c.get_collider().has_method("bater"):
				c.get_collider().bater()
				break
	position.x = clampf(position.x, 8, fase.largura * 16 - 8)
	if position.y > 320:
		caiu.emit()
	_animar(d, dir)

func quicar() -> void:
	velocity.y = PULO * (0.95 if Input.is_action_pressed("pular") else 0.65)

func ferir(origem_x: float) -> void:
	if invencivel > 0 or bencao > 0:
		return
	invencivel = 1.6
	_dano = 0.35
	velocity = Vector2(120 if position.x > origem_x else -120, -190)
	Jogo.som("dano")
	machucou.emit()

func renascer(p: Vector2) -> void:
	position = p
	velocity = Vector2.ZERO
	invencivel = 2.0
	turbo = 0
	bencao = 0
	preso = 0
	_dano = 0

func _animar(d: float, dir: float) -> void:
	_anim += d * (1.0 + absf(velocity.x) / 90.0)
	if dir != 0:
		_sp.flip_h = dir < 0
	if _dano > 0:
		_sp.frame = 8
	elif not is_on_floor():
		_sp.frame = 6 if velocity.y < 0 else 7
	elif absf(velocity.x) > 12:
		_sp.frame = 2 + int(_anim * 5) % 4
	else:
		_sp.frame = int(_anim * 2) % 2
	_sp.visible = invencivel <= 0 or fmod(invencivel, 0.16) < 0.1
	_aureola.visible = bencao > 2.0 or fmod(bencao, 0.3) > 0.15
	_aureola.position = Vector2(0, -36 + sin(_anim * 3) * 1.5)
	_sp.modulate = Color(1.25, 1.1, 0.8) if turbo > 0 and fmod(turbo, 0.3) < 0.15 else Color.WHITE
