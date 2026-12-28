class_name Hud_VidaFlora
extends CanvasLayer
## HUD de vida da Flora. Ela só MOSTRA a vida: quem controla a vida é a Player2_Flora.
##
## Esta cena precisa ser filha direta da Player2_Flora (como já está em player_2_flora.tscn)
## e este script precisa estar ANEXADO ao nó raiz Hud_Vida_Flora.
## Nó filho esperado: Vida_Flora (Sprite2D que encolhe conforme a vida diminui).

## Avisa quando a vida chega ao máximo (true) ou deixa de estar no máximo (false).
signal VidaCheia(SimNao: bool)

## Em que ponta a barra fica "presa" enquanto encolhe. Ligado: ela encolhe em direção à
## direita (o lado do coração, já que a HUD da Flora é espelhada). Desligado: à esquerda.
@export var ancorar_na_direita: bool = true

var _flora: Player2_Flora
var _escala_cheia: float = 1.0
var _ponta_local_x: float = 0.0
var _ponta_fixa_x: float = 0.0
var _estava_cheia: bool = true

@onready var _sprite_vida: Sprite2D = $Vida_Flora


func _ready() -> void:
	_escala_cheia = _sprite_vida.scale.x

	# Descobre onde fica a ponta que não pode se mexer. Isso funciona com o sprite centralizado
	# (como o da Flora) ou não, porque usa o retângulo real da imagem.
	var retangulo := _sprite_vida.get_rect()
	_ponta_local_x = retangulo.end.x if ancorar_na_direita else retangulo.position.x
	_ponta_fixa_x = _sprite_vida.position.x + _ponta_local_x * _escala_cheia

	# A Flora de verdade é o PAI desta HUD. (preload() devolveria a cena-molde, e não ela.)
	_flora = get_parent() as Player2_Flora
	if _flora == null:
		push_warning("Hud_VidaFlora precisa ser filha da Player2_Flora.")
		return

	_flora.vida_mudou.connect(_ao_vida_mudar)
	_ao_vida_mudar(_flora.vidaSanidadeFlora, _flora.vida_maxima)


## Recebe a vida nova da Flora e ajusta o tamanho da barra.
func _ao_vida_mudar(vida: float, vida_maxima: float) -> void:
	var proporcao := 0.0
	if vida_maxima > 0.0:
		proporcao = clampf(vida / vida_maxima, 0.0, 1.0)

	# Encolhe a barra e recoloca o sprite para a ponta escolhida ficar parada
	var escala := _escala_cheia * proporcao
	_sprite_vida.scale.x = escala
	_sprite_vida.position.x = _ponta_fixa_x - _ponta_local_x * escala

	var cheia := vida >= vida_maxima
	if cheia != _estava_cheia:
		_estava_cheia = cheia
		VidaCheia.emit(cheia)
