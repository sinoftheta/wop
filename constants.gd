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
enum GameEvent {
	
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
