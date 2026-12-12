extends Button

func _ready() -> void:
	SignalBus.end_round_enabled_changed.connect(_on_end_round_enabled_changed)

func _on_end_round_enabled_changed(can_end:bool) -> void:
	print("huh")
	disabled = not can_end

func _on_pressed() -> void:
	GameState.input_end_round()
