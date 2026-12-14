## Constants autoload
extends Node

enum Side {
	left,
	right
}
enum UIElement {
	end_turn,
	end_round,
	draw_pile,
	discard_pile,
	energy,
	points,
	money,
}
enum ScaleBalanceUpdate {
	no_change,
	balanced,
	tipped_left,
	tipped_right
}

enum GameEvent {
	## input_play_card()
	self_played, ## func (card:Card, side:Constants.Side) -> void:
	card_played, ## func (card:Card, played_card:Card, side:Constants.Side) -> void:
	
	self_placed, ## func (item:Item, side:Constants.Side) -> void:
	item_placed, ## func (item:Item, placed_item:Item, side:Constants.Side) -> void:
	
	balance_updated, ## func(delta_balance:int update:Constants.ScaleBalanceUpdate) -> void:
	
	
	## other/common
	card_will_be_discarded_by_game,   ## func (card:Card) -> void:
	card_will_be_discarded_by_effect, ## func (card:Card) -> void:
	money_earned, ## func(earned:int) -> void:
}
enum GamePhase {
	scale, ## this should be "round?" to be consistent?
	shop,
	level_complete,
	run_win,
	run_lose
}
enum CardButtonType {
	none,
	buy,
	sell,
	take,
	remove,
	tap,
}
