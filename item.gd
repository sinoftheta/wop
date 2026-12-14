class_name Item extends Node2D

## items should have a 1/8192 chance of being shiny, and its just a palette swap shader thats the same for all items
## or maybe I could make the palette swap shader accept palette swap params that are unique to the items
## or just make the shiny sprites manually :P

## Logic
var data
var weight:int = 1
## var data:ItemData

var siblings:int:
	get(): return get_parent().get_child_count()

var hover_tween:Tween
var hovered:bool:
	set(val):
		if hovered == val: return
		hovered = val
		%Outline.visible = hovered
		
		if hover_tween:hover_tween.kill()
		hover_tween = create_tween().set_parallel()
		const t:float = 0.5
		if hovered:
			#%Sprites.scale = Vector2.ONE * 1.1
			hover_tween.tween_property(%Sprites, "scale", Vector2.ONE * 1.2, t)\
			.from(Vector2.ONE * 1.65)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_ELASTIC)
			hover_tween.tween_property(%Sprites, "rotation", 0.0, t)\
			.from([1,-1].pick_random() * deg_to_rad(randf_range(20,30)))\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_BACK)
			hover_tween.tween_property(%Sprites, "skew", 0.0, t)\
			.from([1,-1].pick_random() * deg_to_rad(randf_range(10,20)))\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_BACK)
			
			
			z_index = 1
		else:
			hover_tween.tween_property(%Sprites, "scale", Vector2.ONE, t)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_ELASTIC)
			hover_tween.tween_property(%Sprites, "rotation", 0.0, t)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_ELASTIC)
			hover_tween.tween_property(%Sprites, "skew", 0.0, t)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_ELASTIC)
			z_index = 0

func _ready() -> void:
	SignalBus.hovered_area_updated.connect(_on_hovered_area_updated)
	%Icon.frame = randi_range(1,7)
	%Outline.frame = %Icon.frame

func _on_hovered_area_updated(area:Area2D) -> void:
	hovered = %Area2D == area

const ITEM_HEIGHT:float = 20#16#3.0
func _process(_delta: float) -> void:
	position = Vector2(
		0, ## TODO: random (or wandering?) x offset based on index
		-get_index() * ITEM_HEIGHT ## reverse z index, lower on screen = further back
	)
	
	var sp:Vector2 = Vector2.ZERO
	if hovered:
		sp = (global_position - get_global_mouse_position()) * 0.2
	%Sprites.position = lerp(%Sprites.position, sp, 0.1)
	
	
