## GameState autoload
extends Node

var card_tscn:PackedScene = preload("res://card.tscn")
var item_tscn:PackedScene = preload("res://item.tscn")

## what if you combine turns and rounds... yeah woah that might be dope??
## simpler = better

## pure logic

func start_game() -> void:
	energy = 3
	money = 5
	points_needed_for_level = 100
	points = 0
	cards_played_in_round = 0
	remaining_turns = 5
	level = 1

var points:int:
	set(val):
		#if points == val: return ##debug, put this back
		points = val
		SignalBus.points_changed.emit(val)

var points_needed_for_level:int

var hand_size:int
var money:int:
	set(val):
		if money == val:return
		money = val
		SignalBus.money_changed.emit(val)

var level:int

var remaining_turns:int

var rounds:int ## rounds count up
var cards_played_in_round:int

var max_energy:int
var energy:int:
	set(val):
		if energy == val:return
		energy = val
		SignalBus.energy_changed.emit(energy)
var shop_reroll_price:int



var item_zones:Array[ItemZone]
#party_zone
#exhaust_zone
var draw_pile:Array[Card]
var discard_pile:Array[Card]

var hand_zone:CardZone

## ehh, this doesnt fully solve the issue
#var input_tween:Tween
#var input_queue:Array
#func _process(delta: float) -> void:
	#if input_queue.size() > 0:
		#pass
#func input_test() -> void:
	#pass



## debug
func _physics_process(delta: float) -> void:
	
	## debug/test removing stuff from scale
	if Input.is_action_just_pressed("ui_accept"): ## enter, space
		var smallest_zone:ItemZone
		for zone:ItemZone in item_zones:
			
			if not smallest_zone and zone.get_child_count() > 0:
				smallest_zone = zone
			
			## disregard
			if zone.get_child_count() == 0: continue
			
			## if new smallest, update
			if zone.get_child_count() < smallest_zone.get_child_count():
				smallest_zone = zone
			
		if smallest_zone:
			var item_to_remove:Item = smallest_zone.get_child(0)
			smallest_zone.remove_child(item_to_remove)
			item_to_remove.queue_free()
			
		var balance:int = weight_on_plate(Constants.Side.left) - weight_on_plate(Constants.Side.right)
		SignalBus.balance_changed.emit(
			balance
		)





## animation/player input/other stuff

## replace this/put this in an InputState autoload or variable?
## maybe it should be a stack instead of a single state?
var card_choosing_side:Card:
	set(card):
		if card_choosing_side == card: return
		card_choosing_side = card
		SignalBus.card_choosing_side_updated.emit(card)
		if card:
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE



func next_free_column(side:Constants.Side) -> int:
	
	var s:int = 0 if side == Constants.Side.left else 3
	## smallest of the 3 columns with middle -> left -> right as the precident
	
	var count_0:int = item_zones[s + 0].get_child_count()
	var count_1:int = item_zones[s + 1].get_child_count()
	var count_2:int = item_zones[s + 2].get_child_count()
	
	if count_0 <= count_1 and count_0 <= count_2:
		print("condition a")
		return 0
	if count_1 <= count_2:
		return 1
	return 2
	#if count_1 <= count_2:
	#	return 1
	#return 2
	
func weight_on_plate(side:Constants.Side) -> int:
	var r:Array = range(0,3) if side == Constants.Side.left else range(3,6)
	
	print(r)
	var total:int = 0
	for i:int in r:
		for item:Item in item_zones[i].get_children():
			total += item.weight
	
	return total

var test_tween:Tween
func input_end_turn() -> void:
	## alert player if they have legal moves left I guess (enough energy to play any cards in their hand)
	
	
	## check for game over
	if remaining_turns == 0:
		## game over!
		return
	
	
	if test_tween: test_tween.kill()
	test_tween = create_tween().set_parallel()
	
	## discard remaining cards
	## while hand_zone.get_child_count() > 0: THIS ONLY WORKS WITH THE "VIRTUAL LOGIC" PATTERN FROM BELLUA
	
	for card:Card in hand_zone.get_children():
		test_tween.tween_callback(func () -> void: hand_zone.remove_child(card))\
		.set_delay(0.05 * (hand_zone.get_child_count() - card.get_index()))
		## animate/trigger discard
		## check if card has "retain"
		discard_pile.push_back(card)
	
	## animate/trigger end turn event
	
	## draw new cards
		## Shuffle discard pile into draw pile if needed
	pass
	
func draw_cards(n:int) -> void:
	while n > 0:
		## if not enough cards in discard zone
			## animate/trigger discard shuffle
		
		## move the card into the hand
		## animate/trigger card draw event
		n -= 1

func input_end_round() -> void:
	## "Cash Out" button
	
	## button tooltip should explain the following failsafes
	
	## failsafe, the cash out button should be disabled until this condition is true
	if cards_played_in_round == 0:
		return
	
	## failsafe, the cash out button should be disabled until this condition is true
	if weight_on_plate(Constants.Side.left) != weight_on_plate(Constants.Side.right):
		return
	
	cards_played_in_round = 0
	
	## animate/trigger cash out event
	
	## move all cards to discard pile, this is NOT a game event

func trigger_responses_to_game_event(_event:int, _data:Dictionary) -> void:
	## trigger responses from party members/jokers/relics
	
	## trigger responses from items
	
	## trigger responses from cards in hand??
	pass

func input_play_card(card:Card, side:Constants.Side) -> void:
	## could check for play queue I guess, like sts2
	
	var s:int = 0 if side == Constants.Side.left else 1
	
	
	
	## determine the column where the item will be placed
	
	
	
	## check if have enough energy
	if energy < card.energy_cost:
		## Failsafe, this check should happen on the card click
		return
	
	cards_played_in_round += 1
	energy -= card.energy_cost
	
	## test
	points += 10
	
	## animate/trigger energy spent
	
	## animate/trigger put card on scale
	
	## animate/trigger balance change
	
	## discard card
	
	var nfc:int = next_free_column(side)
	prints("playing", card, "on", Constants.Side.keys()[side], "in column", nfc)
	## instantiate & place item on scale
	var new_item:Item = item_tscn.instantiate()
	var i:int = s * 3 + nfc
	item_zones[i].add_child(new_item)
	
	var balance:int = weight_on_plate(Constants.Side.left) - weight_on_plate(Constants.Side.right)
	SignalBus.balance_changed.emit(
		balance
	)
	SignalBus.item_placed.emit(side)
	
	card.get_parent().remove_child(card)
	card.queue_free()
	
	
