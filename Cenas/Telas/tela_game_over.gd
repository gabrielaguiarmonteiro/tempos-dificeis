extends Control


func _ready() -> void:
	$"Audio".play()



func _on_jogar_de_novo_pressed() -> void:
	get_tree().change_scene_to_file("res://Cenas/Fases/tutorial.tscn")
	





func _on_voltar_para_inicio_pressed() -> void:
	get_tree().change_scene_to_file("res://Cenas/Telas/tela_inicial.tscn")
