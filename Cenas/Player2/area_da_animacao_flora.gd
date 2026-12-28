extends Area2D

signal FloraPertoTom(Status:bool)

var estadoDeProximidade:bool;

func _physics_process(delta: float) -> void:
	
	FloraPertoTom.emit(estadoDeProximidade)
	

func _seTomEstaProximoDaArea2D(body: Node2D) -> void:
	
	print(true)
	estadoDeProximidade = true
	

func _seTomNaoEstaProximoDaArea2D(body: Node2D) -> void:
	
	print(false)
	estadoDeProximidade = false
	
