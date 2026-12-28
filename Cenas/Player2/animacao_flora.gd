extends AnimatedSprite2D
## Animações da Flora. Quem decide o estado é o Player2_Flora, que chama
## ativar_animacao_flora() a cada frame de física.

const ANIM_PARADA := &"Flora_Idle"
const ANIM_ANDANDO := &"Flora_Andando"
const ANIM_PULANDO := &"Flora_Pulando"
const ANIM_CAINDO := &"Flora_Caindo"
const ANIM_ANSIOSA := &"Flora_Ansiolitica"

## Quanto o sprite balança para cada lado no modo ansioso.
## (A medida é na escala da Flora, que é grande: 1 unidade vira vários pixels na tela.)
@export var amplitude_tremor: float = 1.2
## Duração de cada balançada (ida ou volta), em segundos.
@export var duracao_tremor: float = 0.05

var _tween_tremor: Tween
var _x_repouso: float = 0.0


func _ready() -> void:
	# Guarda UMA vez a posição de descanso do sprite: a verdadeira "posição original".
	_x_repouso = position.x


func ativar_animacao_flora(
		velocidade: Vector2, direcao: float, no_chao: bool, ansiosa: bool
) -> void:
	# Vira o sprite para o lado em que a jogadora está indo
	if direcao > 0.0:
		flip_h = false
	elif direcao < 0.0:
		flip_h = true

	# Liga ou desliga o tremor só quando o modo MUDA (e não a cada frame)
	_atualizar_tremor(ansiosa)

	# Escolhe UMA animação por frame
	var animacao := ANIM_PARADA
	if ansiosa:
		# Se a animação ansiosa ainda não existir no SpriteFrames, fica parada (sem erro)
		if sprite_frames.has_animation(ANIM_ANSIOSA):
			animacao = ANIM_ANSIOSA
	elif not no_chao:
		animacao = ANIM_PULANDO if velocidade.y < 0.0 else ANIM_CAINDO
	elif not is_zero_approx(velocidade.x):
		animacao = ANIM_ANDANDO
	play(animacao)


## Começa a tremer ao entrar no modo ansioso e para (voltando ao centro) ao sair dele.
func _atualizar_tremor(ligar: bool) -> void:
	var tremendo := _tween_tremor != null and _tween_tremor.is_valid()
	if ligar == tremendo:
		return

	if ligar:
		# set_loops() sem número repete para sempre, até o tween ser cancelado
		var direita := _x_repouso + amplitude_tremor
		var esquerda := _x_repouso - amplitude_tremor
		_tween_tremor = create_tween().set_loops()
		_tween_tremor.tween_property(self, "position:x", direita, duracao_tremor)
		_tween_tremor.tween_property(self, "position:x", esquerda, duracao_tremor)
	else:
		_tween_tremor.kill()
		position.x = _x_repouso
