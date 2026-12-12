extends Button

func _ready() -> void:
	SignalBus.can_round_end_changed.connect(_on_can_round_end_changed)

func _on_can_round_end_changed(can_end:bool) -> void:
	print("huh")
	disabled = not can_end

func _on_pressed() -> void:
	GameState.input_end_round()
