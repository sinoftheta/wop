extends Label

func _ready() -> void:
	SignalBus.money_changed.connect(_on_money_changed)

func _on_money_changed(money:int) -> void:
	text = "$: " + str(money)
