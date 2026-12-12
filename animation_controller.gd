## AnimationController autoload
extends Node


## what if there are two different ticks that act completely differently

var playhead:float
var progressive_tick_count:int
var card_move_tick_count:int


## this will get shorter and shorter as more ticks are added to the animation
func tick_length() -> float:
	return maxf(card_move_tick_length(), pow(0.98, progressive_tick_count))
	

## this is constant
func card_move_tick_length() -> float:
	return 0.075

func advance_card_move_tick() -> void:
	playhead += card_move_tick_length()
	card_move_tick_count += 1

func advance_tick() -> void:
	playhead += tick_length()
	progressive_tick_count += 1



var tween:Tween
func play() -> void:
	## safeguard
	if playing(): return
	
	playhead = 0.0
	progressive_tick_count = 0
	card_move_tick_count = 0
	
	if tween:tween.kill()
	tween = create_tween().set_parallel(true)
	tween.set_speed_scale(1.0) ## TODO: Options.animation_speed
	tween.tween_callback(func () -> void: pass) ## avoids empty animations that cause errors; godot = dumb
	
	SignalBus.animation_playing_updated.emit(true)
	await tween.finished
	SignalBus.animation_playing_updated.emit(false)


func playing() -> bool:
	if not tween: return false
	return tween.is_running()
	
## Call At Playhead.
## f will be called at time AnimationController.playhead
func cap(f:Callable) -> void:
	tween.tween_callback(f).set_delay(playhead)

## Emit signal at playhead.
## first argument should be the string name of the signal to emit
## following arguments are the signal arguments
func esap(...args:Array) -> void:
	tween.tween_callback(func () -> void: SignalBus.emit_signal.callv(args)).set_delay(playhead)

## Emit signal depending on playing
## first argument should be the string name of the signal to emit
## following arguments are the signal arguments
## if an animation IS playing:     the signal will be emitted at the playhead in the current animation
## if an animation is NOT playing: the signal will be emitted at the time of the function call
func esdp(...args:Array) -> void:
	if playing():
		#print("signal queued in animation")
		esap.callv(args)
	else:
		#print("signal emitting instantly")
		SignalBus.emit_signal.callv(args)
