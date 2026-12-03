extends Label

func _ready() -> void:
	SignalBus.discard_pile_size_changed.connect(_on_discard_pile_size_changed)

func _on_discard_pile_size_changed(s:int) -> void:
	text = str(s)
