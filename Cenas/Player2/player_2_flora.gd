class_name Player2_Flora
extends CharacterBody2D
## Flora (Jogadora 2): mais rápida, tem pulo duplo, mas não consegue empurrar caixas.
##
## Ela também tem uma "vida de sanidade": cai com o tempo (cronômetro DiminuidorVida) e, ao
## cruzar certos limites, a Flora muda de estado: NORMAL -> ANSIOSA (perde o controle) -> MORTA.
## Cada mudança de estado dispara suas ações UMA vez só, não a cada atualização da vida.
##
## Nós filhos esperados: Raio_Baixo e Raio_Baixo2 (chão), Raio_ParaNaoEmpurrarEsq,
## Raio_ParaNaoEmpurrarEsq2, Raio_ParaNaoEmpurrarDir e Raio_ParaNaoEmpurrarDir2 (laterais),
## Animacao_Flora e Hud_Vida_Flora. O Timer DiminuidorVida é criado pelo código se não existir.
## Ações de entrada esperadas: P2_Esq, P2_Dir e P2_Pulo.

signal AnimarTom(Quant:float)
## A vida mudou (a HUD escuta este sinal).
signal vida_mudou(vida: float, vida_maxima: float)
## A vida caiu até o limite de ansiedade (emitido uma vez, quando o limite é cruzado).
signal ficou_ansiosa
## A vida subiu de novo acima do limite de ansiedade (emitido uma vez).
signal voltou_ao_normal
## A vida chegou a zero (emitido uma vez).
signal morreu

enum EstadoVida { NORMAL, ANSIOSA, MORTA }

@export_group("Movimento")
@export var velocidade: float = 280.0
@export var velocidade_pulo: float = -550.0

@export_group("Vida")
## Vida atual da Flora. O valor definido aqui também é a vida máxima (ela começa a fase cheia).
@export var vidaSanidadeFlora: float = 1200.0
## Com a vida igual ou abaixo deste valor, a Flora fica ansiosa e não consegue se mover.
@export var limite_ansiosa: float = 250.0
## Quanta vida a Flora perde a cada "tique" do cronômetro DiminuidorVida (1 tique = 1 segundo).
@export var dano_por_tique: float = 0.0
## Cena que abre quando a vida chega a zero.
@export_file("*.tscn") var cena_game_over: String = "res://Cenas/tela_game_over.tscn"
## Segundos de espera entre a morte e a troca de cena.
@export var espera_game_over: float = 2.0

## Vida máxima = a vida com que a Flora entrou na cena (a HUD lê este valor).
var vida_maxima: float = 0.0

## USANDO O AREA DE ANIMACAO, SE FLORA ESTIVER EMITIR QUE TRUE
var FloraEstaProxima:bool;

var _estado_vida: EstadoVida = EstadoVida.NORMAL
var _gravidade: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var _pode_pulo_duplo: bool = false
var _colisao_teste: KinematicCollision2D = KinematicCollision2D.new()
var _timer_vida: Timer

var podeAnimarOutro:bool

@onready var _raios_chao: Array[RayCast2D] = [$Raio_Baixo, $Raio_Baixo2]
@onready var _raios_caixa: Array[RayCast2D] = [
	$Raio_ParaNaoEmpurrarEsq,
	$Raio_ParaNaoEmpurrarEsq2,
	$Raio_ParaNaoEmpurrarDir,
	$Raio_ParaNaoEmpurrarDir2,
]
@onready var _animacao: AnimatedSprite2D = $Animacao_Flora


# Roda ANTES do _ready dos filhos, então a HUD já encontra vida_maxima pronta.
func _enter_tree() -> void:
	vida_maxima = vidaSanidadeFlora


func _ready() -> void:
	# Usa o Timer DiminuidorVida da cena; se não existir, cria um (1 tique por segundo).
	_timer_vida = get_node_or_null("DiminuidorVida") as Timer
	if _timer_vida == null:
		_timer_vida = Timer.new()
		_timer_vida.name = "DiminuidorVida"
		add_child(_timer_vida)

	if not _timer_vida.timeout.is_connected(_DiminuidorVidaFlora):
		_timer_vida.timeout.connect(_DiminuidorVidaFlora)
	if _timer_vida.is_stopped():
		_timer_vida.start()


func _physics_process(delta: float) -> void:
	var no_chao := _esta_no_chao()

	# Ansiosa ou morta: o jogador perde o controle da Flora, mas a gravidade continua valendo
	# (por isso ela não fica "congelada" no meio de um pulo).
	var sem_controle := _estado_vida != EstadoVida.NORMAL

	# Gravidade (e recarrega o pulo duplo ao tocar o chão)
	if no_chao:
		velocity.y = 0.0
		_pode_pulo_duplo = true
	else:
		velocity.y += _gravidade * delta

	# Pulo e pulo duplo (só com controle)
	if not sem_controle and Input.is_action_just_pressed("P2_Pulo"):
		if no_chao:
			velocity.y = velocidade_pulo
			no_chao = false
		elif _pode_pulo_duplo:
			velocity.y = velocidade_pulo
			_pode_pulo_duplo = false

	# Movimento horizontal (sem inércia: para na hora ao soltar a tecla)
	var direcao := 0.0 if sem_controle else Input.get_axis("P2_Esq", "P2_Dir")
	velocity.x = direcao * velocidade

	# A Flora não empurra caixas: só para quando está ANDANDO EM DIREÇÃO a uma.
	# Andar para o lado oposto continua livre.
	if _bloqueada_por_caixa(direcao, delta):
		velocity.x = 0.0

	# O último parâmetro diz à animação se a Flora está no modo ansioso
	_animacao.ativar_animacao_flora(velocity, direcao, no_chao, sem_controle)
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


## Verdadeiro se a Flora bateria em uma caixa ao andar na direção pedida neste frame.
func _bloqueada_por_caixa(direcao: float, delta: float) -> bool:
	if is_zero_approx(direcao):
		return false
	return _raio_aponta_para_caixa(direcao) or _vai_bater_de_lado_em_caixa(delta)


## Verdadeiro se algum raio que aponta PARA O LADO em que a Flora anda está tocando uma Caixa.
## O lado vem da direção real do raio (target_position), e não do nome do nó, então um raio
## que aponta para a direita nunca bloqueia quem anda para a esquerda.
func _raio_aponta_para_caixa(direcao: float) -> bool:
	for raio in _raios_caixa:
		if raio.is_colliding() and raio.get_collider() is Caixa:
			var lado := signf(raio.global_transform.basis_xform(raio.target_position).x)
			if lado == signf(direcao):
				return true
	return false


## Pergunta à física, sem mover o corpo: "se eu andar este frame, bato em uma caixa?".
## Só conta batida de lado, então pisar em cima da caixa continua permitido.
func _vai_bater_de_lado_em_caixa(delta: float) -> bool:
	var movimento := Vector2(velocity.x * delta, 0.0)
	if not test_move(global_transform, movimento, _colisao_teste):
		return false
	return _colisao_teste.get_collider() is Caixa and absf(_colisao_teste.get_normal().x) > 0.7


# ---------------------------------------------------------------------------------------
# VIDA
# ---------------------------------------------------------------------------------------

## Ligada ao sinal timeout do Timer DiminuidorVida (a conexão é feita no _ready).
func _DiminuidorVidaFlora() -> void:
	mudar_vida(-dano_por_tique)


## Muda a vida (positivo cura, negativo machuca). Este é o ÚNICO lugar que mexe na vida:
## limita o valor entre 0 e o máximo, avisa a HUD e confere se algum limite foi cruzado.
func mudar_vida(quantidade: float) -> void:
	if _estado_vida == EstadoVida.MORTA:
		return

	vidaSanidadeFlora = clampf(vidaSanidadeFlora + quantidade, 0.0, vida_maxima)
	print(vidaSanidadeFlora)
	vida_mudou.emit(vidaSanidadeFlora, vida_maxima)
	_atualizar_estado_vida()


## Descobre em que estado a vida atual coloca a Flora.
## Para criar uma nova faixa (uma nova "ação"), acrescente um valor em EstadoVida e uma
## condição aqui, e trate o novo estado no match de _atualizar_estado_vida().
func _calcular_estado_vida() -> EstadoVida:
	if vidaSanidadeFlora <= 0.0:
		return EstadoVida.MORTA
	if vidaSanidadeFlora <= limite_ansiosa:
		return EstadoVida.ANSIOSA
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
		EstadoVida.ANSIOSA:
			ficou_ansiosa.emit()
		EstadoVida.MORTA:
			_morrer()


func _morrer() -> void:
	_timer_vida.stop()
	morreu.emit()

	await get_tree().create_timer(espera_game_over).timeout
	var erro := get_tree().change_scene_to_file(cena_game_over)
	if erro != OK:
		push_error("Não foi possível abrir a cena '%s' (erro %d)." % [cena_game_over, erro])
	


func _TomAnimaFloraSinal(Quant: float) -> void:
	
	if FloraEstaProxima:
		
		mudar_vida(+Quant)
	
	

func _resultadoDaColisaoArea2DdaFlora(Status: bool) -> void:
	FloraEstaProxima = Status;
