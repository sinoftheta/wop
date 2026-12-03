extends Label

func _ready() -> void:
	SignalBus.level_changed.connect(_on_level_changed)

func _on_level_changed(level:int) -> void:
	text = "level: " + str(level)
	
