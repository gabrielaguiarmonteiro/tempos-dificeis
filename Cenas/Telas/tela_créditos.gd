extends Control

func _on_audio_finished() -> void:
	$Audio.play()


func _on_volta_pro_inicio_pressed() -> void:
	get_tree().change_scene_to_file("res://Cenas/Telas/tela_inicial.tscn")
