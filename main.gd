extends Node2D

func _ready() -> void:
	%BGLayer.visible = true ## cus its just goddamn annoying in the editor
	
	
	## Debug
	GameState.hand_zone = %HandCardZone
	GameState.start_game()

## TODO: move this somewhere else
func _on_end_turn_pressed() -> void:
	GameState.input_end_turn()
