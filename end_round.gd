extends Button

func _ready() -> void:
	SignalBus.balance_changed.connect(_on_balance_changed)

func _on_balance_changed(balance:int) -> void:
	disabled = balance != 0


func _on_pressed() -> void:
	GameState.input_end_round()
