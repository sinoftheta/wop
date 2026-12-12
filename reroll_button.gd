extends Button

func _ready() -> void:
	SignalBus.reroll_price_changed.connect(_on_reroll_price_changed)
	pass
	
func _on_reroll_price_changed(price:int) -> void:
	text = "reroll $" + str(price)
	
func _on_pressed() -> void:
	GameState.input_reroll_shop()
