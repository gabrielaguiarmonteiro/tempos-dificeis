class_name Hud_VidaTom
extends CanvasLayer
## HUD de vida do Tom. Ela só MOSTRA a vida: quem controla a vida é o Player1_Tom.
##
## Esta cena precisa ser filha direta do Player1_Tom (como já está em player_1_tom.tscn).
## Nó filho esperado: Vida_Tom (Sprite2D que encolhe conforme a vida diminui).

## Avisa quando a vida chega ao máximo (true) ou deixa de estar no máximo (false).
signal VidaCheia(SimNao: bool)

var _tom: Player1_Tom
var _escala_cheia: float = 1.0
var _estava_cheia: bool = true

@onready var _sprite_vida: Sprite2D = $Vida_Tom


func _ready() -> void:
	_escala_cheia = _sprite_vida.scale.x

	# O Tom de verdade é o PAI desta HUD. (preload() devolve a cena-molde, e não o Tom do jogo.)
	_tom = get_parent() as Player1_Tom
	if _tom == null:
		push_warning("Hud_VidaTom precisa ser filha do Player1_Tom.")
		return

	_tom.vida_mudou.connect(_ao_vida_mudar)
	_ao_vida_mudar(_tom.vidaSanidadeTom, _tom.vida_maxima)


## Recebe a vida nova do Tom e ajusta o tamanho da barra.
func _ao_vida_mudar(vida: float, vida_maxima: float) -> void:
	var proporcao := 0.0
	if vida_maxima > 0.0:
		proporcao = clampf(vida / vida_maxima, 0.0, 1.0)
	_sprite_vida.scale.x = _escala_cheia * proporcao

	var cheia := vida >= vida_maxima
	if cheia != _estava_cheia:
		_estava_cheia = cheia
		VidaCheia.emit(cheia)
