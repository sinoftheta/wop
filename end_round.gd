extends Button

func _ready() -> void:
	SignalBus.balance_changed.connect(_on_balance_changed)
	SignalBus.game_phase_changed.connect(_on_game_phase_changed)
	
func _on_game_phase_changed(phase:Constants.GamePhase) -> void:
	visible = phase == Constants.GamePhase.scale

func _on_balance_changed(balance:int) -> void:
	disabled = balance != 0 and GameState.cards_played_in_round > 0


func _on_pressed() -> void:
	GameState.input_end_round()
