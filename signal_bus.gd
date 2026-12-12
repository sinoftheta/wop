extends Node


signal animation_playing_updated(playing:bool)

signal item_placed(side:Constants.Side)
signal hovered_area_updated(area:Area2D)
signal card_choosing_side_updated(card:Card) ## can be null

signal game_phase_changed(phase:Constants.GamePhase)
signal points_changed(points:int)
signal balance_changed(balance:int)
signal money_changed(money:int)
signal level_changed(level:int)
signal energy_changed(energy:int)
signal remaining_turns_changed(remaining_turns:int)
signal discard_pile_size_changed(size:int)
signal draw_pile_size_changed   (size:int)
signal reroll_price_changed(price:int)
signal end_round_enabled_changed(can_end:bool)

signal temp_game_over()

signal card_select_failed(reason:int)
signal alert_not_enough_money()
