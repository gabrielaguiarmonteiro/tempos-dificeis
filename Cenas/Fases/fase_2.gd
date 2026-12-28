extends Node

var botaoTom:bool = false;
var botaoFlora:bool = false;
@onready var importarPorta:RigidBody2D = $Porta;
@onready var importarPorta2:RigidBody2D = $Porta2;
@onready var audioFundo: AudioStreamPlayer2D = $Audio;

var tomNaEscada:bool;
var floraNaEscada:bool;


func _ready() -> void:
	
	audioFundo.play()
	audioFundo.connect("finished", _rebobinarAMusica)
	

func _physics_process(_delta: float) -> void:
	
	_baixarPorta()
	_trocarParaFase1()
	
	if Input.is_action_just_pressed("Refresh"):
		
		get_tree().reload_current_scene();
		
	

func _botaoTomPressionado(status: bool) -> void:
	
	botaoTom = status;
	

func _botaoFloraPressinoado(status: bool) -> void:
	
	botaoFlora = status;
	

func _baixarPorta():
	
	if botaoFlora == true and botaoTom == true:
		
		importarPorta.visible = false;
		$Porta/CollisionShape2D.disabled = true;
		importarPorta2.visible = false;
		$Porta2/CollisionShape2D.disabled = true;
		
	

func _trocarParaFase1():
	
	if tomNaEscada == true and floraNaEscada == true:
		get_tree().change_scene_to_file("res://Cenas/Fases/fase_3.tscn");
	

func _on_escada_flora_na_escada(EstaEscada: bool) -> void:
	
	floraNaEscada = EstaEscada;
	

func _on_escada_tom_na_escada(EstaEscada: bool) -> void:
	
	tomNaEscada = EstaEscada;
	

func _rebobinarAMusica():
	
	audioFundo.play()
	


func _on_volta_pro_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Cenas/Telas/tela_inicial.tscn")
