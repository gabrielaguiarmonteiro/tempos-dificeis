class_name Player1_Tom
extends CharacterBody2D
## Tom (Jogador 1): pula uma vez e é o único que consegue empurrar caixas.
##
## Ele também tem uma "vida de sanidade": ela cai com o tempo (cronômetro DiminuidorVida) e,
## ao cruzar certos limites, o Tom muda de estado: NORMAL -> ANSIOSO (perde o controle) -> MORTO.
## Cada mudança de estado dispara suas ações UMA vez só, não a cada atualização da vida.
##
## Nós filhos esperados: Raio_Baixo e Raio_Baixo2 (chão), Raio_ParaEmpurrar (esquerda),
## Raio_ParaEmpurrar2 (direita), Animacao_Tom, Hud_Vida_Tom e DiminuidorVida (Timer).
## Ações de entrada esperadas: P1_Esq, P1_Dir e P1_Pulo.

signal AnimarFlora(Quant: float)

signal vida_mudou(vida: float, vida_maxima: float)

signal ficou_ansioso

signal voltou_ao_normal

signal morreu



enum EstadoVida { NORMAL, ANSIOSO, MORTO }

@export_group("Movimento")
@export var velocidade: float = 250.0
@export var velocidade_pulo: float = -510.0
## Velocidade (mais lenta) enquanto empurra uma caixa.
@export var velocidade_empurrando: float = 100.0

@export_group("Vida")
## Vida atual do Tom. O valor definido aqui também é a vida máxima (ele começa a fase cheio).
@export var vidaSanidadeTom: float = 1200.0
## Com a vida igual ou abaixo deste valor, o Tom fica ansioso e não consegue se mover.
@export var limite_ansioso: float = 250.0
## Quanta vida o Tom perde a cada "tique" do cronômetro DiminuidorVida.
@export var dano_por_tique: float = 10.0
## Cena que abre quando a vida chega a zero.
@export_file("*.tscn") var cena_game_over: String = "res://Cenas/Telas/tela_game_over.tscn"
## Segundos de espera entre a morte e a troca de cena.d
@export var espera_game_over: float = 2.0

## Vida máxima = a vida com que o Tom entrou na cena (a HUD lê este valor).
var vida_maxima: float = 0.0
## Verdadeiro enquanto a vida não está cheia, ou seja, quando faz sentido se animar.
var podeSeAnimar: bool = false

var _estado_vida: EstadoVida = EstadoVida.NORMAL
var _gravidade: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var _colisao_teste: KinematicCollision2D = KinematicCollision2D.new()

@onready var _timer_vida: Timer = $DiminuidorVida
@onready var _raios_chao: Array[RayCast2D] = [$Raio_Baixo, $Raio_Baixo2]
@onready var _raio_empurrar_esq: RayCast2D = $Raio_ParaEmpurrar
@onready var _raio_empurrar_dir: RayCast2D = $Raio_ParaEmpurrar2
@onready var _animacao: AnimatedSprite2D = $Animacao_Tom

var estaPertoDeFlora:bool

# Roda ANTES do _ready dos filhos, então a HUD já encontra vida_maxima pronta.
func _enter_tree() -> void:
	vida_maxima = vidaSanidadeTom


func _physics_process(delta: float) -> void:
	var no_chao := _esta_no_chao()

	# Ansioso ou morto: o jogador perde o controle do Tom, mas a gravidade continua valendo
	# (por isso ele não fica "congelado" no meio de um pulo).
	var sem_controle := _estado_vida != EstadoVida.NORMAL

	# Gravidade
	if no_chao:
		velocity.y = 0.0
	else:
		velocity.y += _gravidade * delta

	# Pulo
	if no_chao and not sem_controle and Input.is_action_just_pressed("P1_Pulo"):
		velocity.y = velocidade_pulo
		no_chao = false

	# Movimento horizontal (sem inércia: para na hora ao soltar a tecla)
	var direcao := 0.0 if sem_controle else Input.get_axis("P1_Esq", "P1_Dir")
	velocity.x = direcao * velocidade

	# Empurrar caixa: só no chão e mais devagar
	var caixa: Caixa = _caixa_a_frente(direcao, delta) if no_chao else null
	var empurrando := caixa != null
	if empurrando:
		velocity.x = direcao * velocidade_empurrando
		caixa.empurrar(velocity.x)

	# O último parâmetro diz à animação se o Tom está no modo ansioso
	_animacao.ativar_animacao_tom(velocity, direcao, no_chao, empurrando, sem_controle)
	move_and_slide()


## "No chão" = tocando o chão ou, se não estiver subindo, com algum raio de chão encostado.
## Ignorar os raios durante a subida evita que eles cortem o pulo logo depois que ele começa.
func _esta_no_chao() -> bool:
	if is_on_floor():
		return true
	return velocity.y >= 0.0 and _raios_tocam_chao()


func _raios_tocam_chao() -> bool:
	for raio in _raios_chao:
		if raio.is_colliding():
			return true
	return false


## Devolve a caixa que está do lado para onde o Tom anda (ou null se não houver).
## Primeiro olha o raio daquele lado; se ele não pegar nada, pergunta à física se o corpo
## inteiro bateria de lado em uma caixa neste frame (funciona mesmo com o raio curto).
func _caixa_a_frente(direcao: float, delta: float) -> Caixa:
	if is_zero_approx(direcao):
		return null

	var raio: RayCast2D = _raio_empurrar_esq if direcao < 0.0 else _raio_empurrar_dir
	if raio.is_colliding():
		var caixa_do_raio := raio.get_collider() as Caixa
		if caixa_do_raio != null:
			return caixa_do_raio

	var movimento := Vector2(direcao * velocidade * delta, 0.0)
	if test_move(global_transform, movimento, _colisao_teste):
		if absf(_colisao_teste.get_normal().x) > 0.7:
			return _colisao_teste.get_collider() as Caixa
	return null


# ---------------------------------------------------------------------------------------
# VIDA
# ---------------------------------------------------------------------------------------

## Timeout do $DiminuidorVida
func _DiminuidorVidaTom() -> void:
	mudar_vida(-dano_por_tique)

## Muda a vida (positivo cura, negativo machuca). Este é o ÚNICO lugar que mexe na vida:
## limita o valor entre 0 e o máximo, avisa a HUD e confere se algum limite foi cruzado.
func mudar_vida(quantidade: float) -> void:
	if _estado_vida == EstadoVida.MORTO:
		return

	vidaSanidadeTom = clampf(vidaSanidadeTom + quantidade, 0.0, vida_maxima)
	podeSeAnimar = vidaSanidadeTom < vida_maxima
	vida_mudou.emit(vidaSanidadeTom, vida_maxima)
	_atualizar_estado_vida()


## Descobre em que estado a vida atual coloca o Tom.
## Para criar uma nova faixa (uma nova "ação"), acrescente um valor em EstadoVida e uma
## condição aqui, e trate o novo estado no match de _atualizar_estado_vida().
func _calcular_estado_vida() -> EstadoVida:
	if vidaSanidadeTom <= 0.0:
		return EstadoVida.MORTO
	if vidaSanidadeTom <= limite_ansioso:
		return EstadoVida.ANSIOSO
	return EstadoVida.NORMAL


## Só age quando o estado MUDA. Sem isso, a ação se repetiria a cada atualização da vida.
func _atualizar_estado_vida() -> void:
	var novo_estado := _calcular_estado_vida()
	if novo_estado == _estado_vida:
		return
	_estado_vida = novo_estado

	match novo_estado:
		EstadoVida.NORMAL:
			voltou_ao_normal.emit()
		EstadoVida.ANSIOSO:
			ficou_ansioso.emit()
		EstadoVida.MORTO:
			_morrer()


func _morrer() -> void:
	_timer_vida.stop()
	morreu.emit()

	await get_tree().create_timer(espera_game_over).timeout
	var erro := get_tree().change_scene_to_file(cena_game_over)
	if erro != OK:
		push_error("Não foi possível abrir a cena '%s' (erro %d)." % [cena_game_over, erro])

func _animarFlora():
	
	if Input.is_action_pressed("P1_Interacao"):
		
		AnimarFlora.emit(30)
		
	
