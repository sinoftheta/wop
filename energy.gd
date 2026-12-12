extends Label

var ox:float

func _ready() -> void:
	ox = position.x
	SignalBus.energy_changed.connect(_on_energy_changed)
	SignalBus.card_select_failed.connect(_on_card_select_failed)
	SignalBus.game_phase_changed.connect(_on_game_phase_changed)
	
func _on_game_phase_changed(phase:Constants.GamePhase) -> void:
	visible = phase == Constants.GamePhase.scale

func _on_energy_changed(energy:int) -> void:
	text = str(energy) + "\nenergy"


var tween:Tween
func _on_card_select_failed(reason:int) -> void:
	## if reason == not_enough_energy???
	if tween:tween.kill()
	tween = create_tween().set_parallel()
	tween.tween_property(self, "position:x", ox, 0.5)\
	.from(ox + randf_range(10,15) * [1,-1].pick_random())\
	.set_ease(Tween.EASE_OUT)\
	.set_trans(Tween.TRANS_ELASTIC)
