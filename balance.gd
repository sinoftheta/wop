extends Label

func _ready() -> void:
	SignalBus.balance_changed.connect(_on_balance_changed)
	SignalBus.game_phase_changed.connect(_on_game_phase_changed)
	
func _on_game_phase_changed(phase:Constants.GamePhase) -> void:
	visible = phase == Constants.GamePhase.scale

func _on_balance_changed(balance:int) -> void:
	var plus_str:String = "+" if balance > 0 else ""
	text = "Balance:\n" + plus_str + str(balance)
