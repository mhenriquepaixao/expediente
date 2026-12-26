extends Node
func _ready() -> void:
	add_child(load("res://cenas/menu.tscn").instantiate())
	for i in 20: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/menu.png")
	get_tree().quit()
