extends Label

func _ready() -> void:
	SignalBus.draw_pile_size_changed.connect(_on_draw_pile_size_changed)

func _on_draw_pile_size_changed(s:int) -> void:
	text = str(s)
