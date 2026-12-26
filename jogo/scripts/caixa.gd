class_name Caixa
extends StaticBody2D
## Caixa de arquivo: bata por baixo para soltar documentos ou café.

var tem_cafe := false
var fase: Fase
var usada := false
var _sp: Sprite2D

func _ready() -> void:
	var forma := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(16, 16)
	forma.shape = r
	add_child(forma)
	_sp = Jogo.sprite("caixa", 2)
	add_child(_sp)

func bater() -> void:
	Jogo.som("caixa")
	if usada:
		return
	usada = true
	_sp.frame = 1
	var tw := create_tween()
	tw.tween_property(_sp, "position:y", -6.0, 0.07)
	tw.tween_property(_sp, "position:y", 0.0, 0.1)
	if tem_cafe:
		fase.criar_item("cafe", position + Vector2(0, -17))
	else:
		fase.pegar_documento(position + Vector2(0, -18))
