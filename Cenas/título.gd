extends Label


func _ready() -> void:
	pass 


func _process(delta: float) -> void:
	pass


func _on_voltar_pro_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Cenas/tela_inicial.tscn")
