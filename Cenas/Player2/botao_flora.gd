class_name Botao_Flora
extends Area2D

signal btmFloraPressionado(status:bool)

const ANIM_NORMAL := &"Btm_Normal"
const ANIM_APERTADO := &"Btm_Pressionado"

@onready var _sprite:AnimatedSprite2D = $Animacao_Btm

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	_sprite.play(ANIM_NORMAL)
	


func _btmPressionado_Entered(body: Node2D) -> void:
	
	if body is Player2_Flora:
		
		btmFloraPressionado.emit(true)
		
	else:
		
		btmFloraPressionado.emit(false)
		


func _on_btm_flora_pressionado(status: bool) -> void:
	
	if status == true:
		
		_sprite.play(ANIM_APERTADO)
		
	else:
		
		_sprite.play(ANIM_NORMAL)
	
	
