class_name Botao_Tom
extends Area2D
## Botão do Tom: só cuida da aparência, alternando entre "normal" e "apertado".
##
## Nó filho esperado: Animacao_Tom (AnimatedSprite2D com Btm_Normal e Btm_Apertado).

signal btmTomPressionado(status:bool)

const ANIM_NORMAL := &"Btm_Normal"
const ANIM_APERTADO := &"Btm_Pressionado"
 
@onready var _sprite: AnimatedSprite2D = $Animacao_Btm

func _ready() -> void:
	
	_sprite.play(ANIM_NORMAL)
	


func _btmPressionado_Entered(body: Node2D) -> void:
	
	#Emitir no sinal "btmPressionado" true
	#Se o body for da classe Player1_Tom
	if body is Player1_Tom:
		
		btmTomPressionado.emit(true)
	else: 
		btmTomPressionado.emit(false)
		
	


func _on_btm_tom_pressionado(status: bool) -> void:
	
	if status == true:
		
		_sprite.play(ANIM_APERTADO)
		
	else:
		
		_sprite.play(ANIM_NORMAL)
		
	
