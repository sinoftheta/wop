extends Label

var ox:float
func _ready() -> void:
	ox = position.x
	SignalBus.money_changed.connect(_on_money_changed)
	SignalBus.alert_not_enough_money.connect(_on_alert_not_enough_money)

var tween:Tween
func _on_alert_not_enough_money() -> void:
	if tween:tween.kill()
	tween = create_tween().set_parallel()
	tween.tween_property(self, "position:x", ox, 0.5)\
	.from(ox + randf_range(10,15) * [1,-1].pick_random())\
	.set_ease(Tween.EASE_OUT)\
	.set_trans(Tween.TRANS_ELASTIC)

func _on_money_changed(money:int) -> void:
	text = "$: " + str(money)
