extends Control

@export var telaEspera: Texture2D
@export var imagemCI1: Texture2D
@export var imagemCI2: Texture2D
@export var imagemCI3: Texture2D
@export var imagemCI4: Texture2D

var indice_slide: int = 0
var podePular: bool = false
var tempo_acumulado: float = 0.0

const TEMPO_SLIDE: float = 30.0

@onready var noCI_Imagem: TextureRect = $CI_Imagem
@onready var noCI_Dialogo: RichTextLabel = $CI_Dialogo
@onready var musicaFUndo: AudioStreamPlayer2D = $Audio

var posicao_original_dialogo: Vector2

func _ready() -> void:

	noCI_Imagem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	noCI_Imagem.stretch_mode = TextureRect.STRETCH_SCALE

	posicao_original_dialogo = noCI_Dialogo.position

	# 1. Inicia na tela preta sem texto
	noCI_Imagem.texture = telaEspera
	noCI_Dialogo.visible = false

	# Espera o carregamento inicial
	await get_tree().create_timer(2.0).timeout

	# Reproduz a música, caso exista um áudio configurado
	if musicaFUndo.stream != null:
		musicaFUndo.play()

	await get_tree().create_timer(1.0).timeout

	# 2. Exibe o primeiro slide
	indice_slide = 0
	tempo_acumulado = 0.0

	noCI_Dialogo.visible = true
	_atualizar_estado_cutscene()

	# Libera a interação dos jogadores
	podePular = true


func _process(delta: float) -> void:

	if not podePular:
		return

	# Verifica se algum jogador quer avançar
	if _umPlayerQuerMudar():
		_avancar_slide()
		return

	# Avança automaticamente após 30 segundos
	tempo_acumulado += delta

	if tempo_acumulado >= TEMPO_SLIDE:
		_avancar_slide()


# Avança um passo no diálogo e reseta o temporizador
func _avancar_slide() -> void:

	tempo_acumulado = 0.0
	indice_slide += 1

	# Verifica se todos os slides terminaram
	if indice_slide > 4:
		_ir_para_o_jogo()
	else:
		_atualizar_estado_cutscene()


# Atualiza a imagem e o texto de acordo com o slide atual
func _atualizar_estado_cutscene() -> void:

	# Restaura a posição original do diálogo
	noCI_Dialogo.position = posicao_original_dialogo

	match indice_slide:

		0:
			noCI_Imagem.texture = imagemCI1
			noCI_Dialogo._mudar_texto(0)

		1:
			noCI_Imagem.texture = imagemCI1
			noCI_Dialogo._mudar_texto(1)

		2:
			noCI_Imagem.texture = imagemCI2
			noCI_Dialogo._mudar_texto(2)

		3:
			noCI_Imagem.texture = imagemCI3
			noCI_Dialogo._mudar_texto(3)

		4:
			noCI_Imagem.texture = imagemCI4
			noCI_Dialogo._mudar_texto(4)
			noCI_Dialogo.position = Vector2(40, 10)


# Verifica a interação de qualquer um dos jogadores
func _umPlayerQuerMudar() -> bool:

	return (
		Input.is_action_just_pressed("P1_Interacao")
		or Input.is_action_just_pressed("P2_Interacao")
	)


# Transição para a primeira fase do jogo
func _ir_para_o_jogo() -> void:

	podePular = false

	var caminho_fase_1 = "res://Cenas/Fases/tutorial.tscn"

	if ResourceLoader.exists(caminho_fase_1):
		get_tree().change_scene_to_file.call_deferred(caminho_fase_1)
	else:
		push_error("Caminho da Fase 1 não encontrado: " + caminho_fase_1)
