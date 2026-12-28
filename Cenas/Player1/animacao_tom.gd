extends AnimatedSprite2D
## Animações do Tom. Quem decide o estado é o Player1_Tom, que chama
## ativar_animacao_tom() a cada frame de física.

const ANIM_PARADO := &"Tom_Idle"
const ANIM_ANDANDO := &"Tom_Andando"
const ANIM_EMPURRANDO := &"Tom_Empurrando"
const ANIM_PULANDO := &"Tom_Pulando"
const ANIM_ANSIOLITICO := &"Tom_Ansiolitico"

## Quanto o sprite balança para cada lado no modo ansioso.
## (A medida é na escala do Tom, que é grande: 1 unidade vira vários pixels na tela.)
@export var amplitude_tremor: float = 1.5
## Duração de cada balançada (ida ou volta), em segundos.
@export var duracao_tremor: float = 0.05

var _tween_tremor: Tween
var _x_repouso: float = 0.0


func _ready() -> void:
	# Guarda UMA vez a posição de descanso do sprite: a verdadeira "posição original".
	_x_repouso = position.x


func ativar_animacao_tom(
		velocidade: Vector2, direcao: float, no_chao: bool, empurrando: bool, ansioso: bool
) -> void:
	# Vira o sprite para o lado em que o jogador está indo
	if direcao > 0.0:
		flip_h = false
	elif direcao < 0.0:
		flip_h = true

	# Liga ou desliga o tremor só quando o modo MUDA (e não a cada frame)
	_atualizar_tremor(ansioso)

	# Escolhe UMA animação por frame. Chamar play() com nomes diferentes no mesmo
	# frame reinicia a animação, e ela nunca passava do primeiro quadro.
	var animacao := ANIM_PARADO
	if ansioso:
		# Se a animação ansiosa ainda não existir no SpriteFrames, fica parado (sem erro)
		if sprite_frames.has_animation(ANIM_ANSIOLITICO):
			animacao = ANIM_ANSIOLITICO
	elif not no_chao:
		animacao = ANIM_PULANDO
	elif empurrando:
		animacao = ANIM_EMPURRANDO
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
