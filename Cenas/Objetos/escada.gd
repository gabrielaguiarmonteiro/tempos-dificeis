extends Area2D

signal tomNaEscada(EstaEscada: bool)
signal floraNaEscada(EstaEscada: bool)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	


func _TomFloraEntramEscada(body: Node2D) -> void:
	
	if body.name == "Player1_Tom":
		print("Tom true")
		tomNaEscada.emit(true);
	
	if body.name == "Player2_Flora":
		print("Flora true")
		floraNaEscada.emit(true);
	

func _TomFloraSaemEscada(body: Node2D) -> void:
	
	if body.name == "Player1_Tom":
		print("Tom false")
		tomNaEscada.emit(false);
	
	if body.name == "Player2_Flora":
		print("Flora false")
		floraNaEscada.emit(false);
	
	
