extends Control
## Menu inicial: toca a música e leva para o jogo, para os créditos ou fecha o programa.
 
@export_file("*.tscn") var cena_CI: String;
@export_file("*.tscn") var cena_creditos: String;
 
 
func _ready() -> void:
	$Audio.play()
 
 
func _on_jogar_pressed() -> void:
	_ir_para(cena_CI)
 
 
func _on_créditos_pressed() -> void:
	_ir_para(cena_creditos)
 
 
func _on_sair_pressed() -> void:
	get_tree().quit()
 
 
## Repete a música quando ela termina.
func _on_audio_finished() -> void:
	$Audio.play()
 
 
func _ir_para(caminho: String) -> void:
	var erro := get_tree().change_scene_to_file(caminho)
	if erro != OK:
		push_error("Não foi possível abrir a cena '%s' (erro %d)." % [caminho, erro])
 
