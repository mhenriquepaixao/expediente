extends Node
## Joga a abertura inteira e confere que ela termina na fase.
var _press := {}
var _fotos := {}
var _pasta := ""
var _t := 0.0
var _clique := 0.0
func acao(n: String, on: bool) -> void:
	if _press.get(n, false) == on: return
	_press[n] = on
	var e := InputEventAction.new()
	e.action = n
	e.pressed = on
	Input.parse_input_event(e)
func foto(n: String) -> void:
	if _pasta == "" or _fotos.has(n): return
	_fotos[n] = true
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_pasta, n])
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size(): _pasta = a[0]
	await get_tree().process_frame
	get_tree().current_scene = null
	get_tree().change_scene_to_file("res://cenas/abertura.tscn")
func _process(d: float) -> void:
	_t += d
	var c := get_tree().current_scene
	if c is Fase:
		print("ABERTURA OK em %.0fs" % _t)
		get_tree().quit()
		return
	if _t > 90:
		print("ABERTURA TRAVOU passo=", c.passo if c else "?")
		get_tree().quit(1)
		return
	if not c is Abertura: return
	acao("agir", false)
	_clique += d
	var falta: float = c._alvo_x() - c.x
	acao("direita", not c.ocupado and falta > 6)
	acao("esquerda", not c.ocupado and falta < -6)
	if not c.ocupado and absf(falta) <= 8 and _clique > 0.3:
		acao("agir", true)
		_clique = 0
	if int(_t * 60) % 45 == 0: foto("a%02d" % int(_t * 60 / 45))
