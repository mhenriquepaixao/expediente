extends Node
## Confere pausa, tela final, "jogar de novo" e volta ao menu.
func tecla(n: String) -> void:
	for on in [true, false]:
		var e := InputEventAction.new()
		e.action = n
		e.pressed = on
		Input.parse_input_event(e)
		await get_tree().process_frame
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var t := get_tree()
	await t.process_frame
	t.current_scene = null
	t.change_scene_to_file("res://cenas/menu.tscn")
	await t.create_timer(0.3).timeout
	await tecla("agir")
	await t.create_timer(0.3).timeout
	print("abertura: ", t.current_scene.name)
	await tecla("pausa")          # pula a abertura
	await t.create_timer(0.8).timeout
	print("fase aberta: ", t.current_scene is Fase)
	await tecla("pausa")
	print("pausou: ", t.paused)
	await tecla("pausa")
	print("voltou: ", not t.paused)
	var f: Fase = t.current_scene
	f.feitas = {1: true, 2: true, 3: true, 4: true, 5: true}
	f.docs = 50
	f.jogador.position = f._saida
	await t.create_timer(1.2).timeout
	print("terminou: ", f.acabou)
	await tecla("agir")
	await t.create_timer(0.3).timeout
	print("reiniciou: ", t.current_scene is Fase and not t.current_scene.acabou and not t.paused)
	t.current_scene._fim_tela(false)
	await t.create_timer(1.0).timeout
	await tecla("pausa")
	await t.create_timer(0.3).timeout
	print("menu: ", t.current_scene.name, " pausado=", t.paused)
	t.quit()
