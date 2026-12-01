extends Label

func _ready() -> void:
	SignalBus.remaining_turns_changed.connect(_on_remaining_turns_changed)

func _on_remaining_turns_changed(turns:int) -> void:
	text = "remaining turns:\n" + str(turns)
