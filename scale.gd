## extends Scale?????
extends Node2D


## In reality resonant frequency depends on an objects mass
## try animating SOD.f depending on the scales net weight

func _ready() -> void:
	SignalBus.balance_changed.connect(_on_balance_changed)
	SignalBus.item_placed.connect(_on_item_placed)
	
	SignalBus.game_phase_changed.connect(_on_game_phase_changed)
func _on_game_phase_changed(phase:Constants.GamePhase) -> void:
	visible = phase == Constants.GamePhase.scale

var item_placed_left_tween:Tween
var item_placed_right_tween:Tween
func _on_item_placed(side:Constants.Side):
	
	var tween:Tween
	var plate:Sprite2D
	var zones:Node2D
	
	
	if side == Constants.Side.left:
		if item_placed_left_tween: item_placed_left_tween.kill()
		item_placed_left_tween = create_tween()
		tween = item_placed_left_tween
		plate = %LeftPlate.get_child(0)
		zones = %LeftPlate.get_child(1)
	else:
		if item_placed_right_tween: item_placed_right_tween.kill()
		item_placed_right_tween = create_tween()
		tween = item_placed_right_tween
		plate = %RightPlate.get_child(0)
		zones = %RightPlate.get_child(1)
	
	const t:float = 0.075
	tween.set_parallel()
	
	plate.scale = Vector2.ONE
	tween.tween_property(plate, "scale", Vector2.ONE, t * 2.5)\
	.from(Vector2.ONE * 2.5)\
	.set_ease(Tween.EASE_OUT)\
	.set_trans(Tween.TRANS_BACK)
	
	
	for item_zone in zones.get_children():
		for item:Item in item_zone.get_children():
			item.scale = Vector2.ONE
			tween.tween_property(item, "scale", Vector2.ONE, t * 2.5)\
			.from(Vector2.ONE * 2.5)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_BACK)\
			.set_delay(0.25 * t * (1 + item.get_index() + item_zone.get_index() * 0.75))
	
	#.set_delay(0.25 * t * part.get_index())
	
func _on_balance_changed(balance:int) -> void:
	var delta:int = balance - animated_balance
	animated_balance = balance
	delta_balance_impulse = signi(delta) * clamp(3 * absi(delta), 0, 6)
	print("delta_balance_impulse: ", delta_balance_impulse)

var animated_balance:int
var steady_state_angle:float
var delta_balance_impulse:float
var angle:float

const PLATE_WIDTH:float = 150
func _process(delta: float) -> void:
	## hmm I need like a steady state angle ~arctan(balance)
	## and a balance_change_resonance_angle(delta_balance)
	## AND a sway term thats just a sinusoid
	
	steady_state_angle = lerpf(steady_state_angle, 0.2 * 2.0 * atan(-animated_balance * 0.2) / PI, delta * 3)
	#(%SOD as SOD).f = resonant_frequency ## this kills the scale
	
	## update angle
	angle = steady_state_angle + (%SOD as SOD).update(delta, 0, delta_balance_impulse) * 10
	
	%Bar.rotation = angle
	
	%RightPlate.position = Vector2.RIGHT.rotated(angle) * PLATE_WIDTH * 0.5
	%LeftPlate.position  = Vector2.LEFT .rotated(angle) * PLATE_WIDTH * 0.5
	#(%LeftPlatePile as PlatePile).pinned_point_offset = %LeftPlate.position + Vector2(0, 20)
	
	delta_balance_impulse *= 0.5
