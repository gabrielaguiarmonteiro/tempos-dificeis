class_name Caixa
extends CharacterBody2D
## Caixa pesada: cai com a gravidade e só anda quando o Tom a empurra (veja Player1_Tom).

var _gravidade: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var _velocidade_empurrao: float = 0.0


func _physics_process(delta: float) -> void:
	# Gravidade
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y += _gravidade * delta

	# Aplica o empurrão deste frame (se ninguém estiver empurrando, a caixa para).
	# move_and_slide() multiplica a velocidade pelo tempo do frame sozinho e respeita paredes.
	velocity.x = _velocidade_empurrao
	_velocidade_empurrao = 0.0
	move_and_slide()


## O Tom chama isto a cada frame em que está empurrando a caixa.
## velocidade_x é em PIXELS POR SEGUNDO: > 0 empurra para a direita, < 0 para a esquerda.
func empurrar(velocidade_x: float) -> void:
	_velocidade_empurrao = velocidade_x
