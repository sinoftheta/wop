extends Node2D

func _ready() -> void:
	%BGLayer.visible = true ## cus its just goddamn annoying in the editor
	## Debug
	GameState.start_game()
