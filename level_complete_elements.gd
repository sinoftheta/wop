extends Node2D

func _ready() -> void:
	SignalBus.game_phase_changed.connect(_on_game_phase_changed)

func _on_game_phase_changed(phase:Constants.GamePhase) -> void:
	visible = phase == Constants.GamePhase.level_complete
