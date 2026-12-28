extends Node

var botaoTom:bool = false;
var botaoFlora:bool = false;
@onready var importarPorta:RigidBody2D = $Porta;
@onready var audioFundo: AudioStreamPlayer2D = $Audio;

var tomNaEscada:bool;
var floraNaEscada:bool;


func _ready() -> void:
	print("TESTE DO SCRIPT")
	audioFundo.play()
	audioFundo.connect("finished", _rebobinarAMusica)
	

func _physics_process(_delta: float) -> void:
	
	_baixarPorta()
	_trocarParaFase1()
	
	if Input.is_action_just_pressed("Refresh"):
		
		get_tree().reload_current_scene();
		

func _botaoFloraPressinoado(status: bool) -> void:
	print("FLORA: ", botaoFlora)
	botaoFlora = status;
	

func _baixarPorta():
	
	print("Tom: ", botaoTom, " | Flora: ", botaoFlora)

	if botaoTom and botaoFlora:
		importarPorta.visible = false
		$Porta/CollisionShape2D.set_deferred("disabled", true)
		
	

func _trocarParaFase1():
	
	if tomNaEscada == true and floraNaEscada == true:
		get_tree().change_scene_to_file("res://Cenas/Telas/tela_game_over.tscn");
	

func _on_escada_flora_na_escada(EstaEscada: bool) -> void:
	
	floraNaEscada = EstaEscada;
	

func _on_escada_tom_na_escada(EstaEscada: bool) -> void:
	
	tomNaEscada = EstaEscada;
	

func _rebobinarAMusica():
	
	audioFundo.play()
	


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Cenas/Telas/tela_inicial.tscn")


func _on_btm_tom_btm_tom_pressionado(status: bool) -> void:
	botaoTom = status
	print("TOM: ", botaoTom)
