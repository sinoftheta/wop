extends Node2D

func _ready() -> void:
	SignalBus.points_changed.connect(_on_points_changed)

var prev_points:int = 0

var tween:Tween


func _on_points_changed(points:int) -> void:
	print("huh")
	#if tween:tween.kill()
	#tween = create_tween()
	%Preview.size.x = %Back.size.x * float(points) / GameState.points_needed_for_level
	%Animated.size.x = %Back.size.x * float(points) / GameState.points_needed_for_level
	%Label.text = str(points) + "/" + str(GameState.points_needed_for_level)
