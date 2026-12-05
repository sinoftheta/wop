extends Button

func _ready() -> void:
	SignalBus.game_phase_changed.connect(_on_game_phase_changed)
	
func _on_game_phase_changed(phase:Constants.GamePhase) -> void:
	visible = phase == Constants.GamePhase.scale


func _on_pressed() -> void:
	GameState.input_end_turn()
