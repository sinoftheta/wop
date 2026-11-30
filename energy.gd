extends Label

func _ready() -> void:
	SignalBus.energy_changed.connect(_on_energy_changed)

func _on_energy_changed(energy:int) -> void:
	text = str(energy) + "\nenergy"
