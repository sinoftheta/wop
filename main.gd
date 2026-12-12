extends Node2D

func _ready() -> void:
	
	SignalBus.temp_game_over.connect(_on_temp_game_over)
	
	%BGLayer.visible = true ## cus its just goddamn annoying in the editor
	
	
	## temp?
	GameState.hand_zone = %HandCardZone
	GameState.shop_free_zone = %FreeCardZone
	GameState.shop_roll_zone = %RollZone
	#GameState.shop_roll_zone
	#GameState.shop_event_zone
	#GameState.shop_level_item_zone
	GameState.start_game()

## TODO: move this somewhere else


func _on_temp_game_over() -> void:
	%TempLoseMessage.visible = true
