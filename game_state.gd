## GameState autoload
extends Node

var card_tscn:PackedScene = preload("res://card.tscn")
var item_tscn:PackedScene = preload("res://item.tscn")

## what if you combine turns and rounds... yeah woah that might be dope??
## simpler = better

var card_uid:int
func generate_card_uid() -> int:
	card_uid += 1
	return card_uid
var item_uid:int
func generate_item_uid() -> int:
	item_uid += 1
	return item_uid

################################################################################
## Resetters
################################################################################
##TODO: these should consistently start animations, or not
func start_game() -> void:
	card_uid = -1
	item_uid = -1
	
	for i:int in 15:
		var card:Card = card_tscn.instantiate()
		card.energy_cost = randi_range(0,2)
		draw_pile.push_back(card)
	
	money = 5
	
	turns_per_level = 5
	level = 1
	
	AnimationController.esdp("game_phase_changed", phase)
	start_level()
	start_round()

func start_level() -> void:
	
	points_needed_for_level = level * 100
	points = 0
	remaining_turns = turns_per_level

func start_round() -> void:
	end_round_enabled = false
	## animate/trigger start-round event I guess?
	build_logic_piles()
	AnimationController.play()
	energy = 3
	cards_played_in_round = 0
	draw_cards(base_hand_size)

func start_shop() -> void:
	shop_rerolls = 0
	shop_offering_free_card = true
	
	## generate the free cards
	for i:int in 3:
		var card:Card = card_tscn.instantiate()
		card.button_type = Constants.CardButtonType.take
		shop_free_pile.push_back(card)
		shop_free_zone.add_child(card)
		## free_card.shop_price = 0
		#AnimationController.
	
	## generate init shop cards
	for i:int in 3:
		var card:Card = card_tscn.instantiate()
		card.price_tag_visible = true
		card.button_type = Constants.CardButtonType.buy
		shop_roll_pile.push_back(card)
		shop_roll_zone.add_child(card)
		## free_card.shop_price = 0
		#AnimationController.
	
	
func end_shop() -> void:
	var all_shop_zones:Array[CardZone] = [
		shop_free_zone,
		shop_roll_zone
	]
	for zone:CardZone in all_shop_zones:
		while zone.get_child_count() > 0:
			var card:Card = zone.get_child(-1)
			zone.remove_child(card)
			card.queue_free()

func input_reroll_shop() -> void:
	## TODO: AnimationController.play()
	
	if money < shop_rerolls + 1:
		SignalBus.alert_not_enough_money.emit()
		return
	
	money -= (shop_rerolls + 1)
	shop_rerolls += 1
	
	SignalBus.reroll_price_changed.emit(shop_rerolls + 1)
	
	while shop_roll_zone.get_child_count() > 0:
		var card:Card = shop_roll_zone.get_child(-1)
		shop_roll_zone.remove_child(card)
		card.queue_free()
	
	## generate more shop cards
	for i:int in 3:
		var card:Card = card_tscn.instantiate()
		card.energy_cost = randi_range(0,4)
		card.buy_cost = randi_range(1,3)
		card.button_type = Constants.CardButtonType.buy
		card.price_tag_visible = true
		shop_roll_pile.push_back(card)
		shop_roll_zone.add_child(card)
	

var shop_offering_free_card:bool
var shop_rerolls:int

var phase:Constants.GamePhase:
	set(val):
		if phase == val: return
		phase = val
		AnimationController.esdp("game_phase_changed", val)

var points:int:
	set(val):
		#if points == val: return ##debug, put this back
		points = val
		AnimationController.esdp("points_changed", val)

var points_needed_for_level:int

var base_hand_size:int = 5
var money:int:
	set(val):
		if money == val:return
		money = val
		AnimationController.esdp("money_changed", val)
var level:int:
	set(val):
		if level == val:return
		level = val
		AnimationController.esdp("level_changed", val)

var turns_per_level:int
var remaining_turns:int:
	set(val):
		if remaining_turns == val:return
		remaining_turns = val
		AnimationController.esdp("remaining_turns_changed", val)

var rounds:int ## rounds count up... they're also not part of the UI??
var cards_played_in_round:int ## not part of the UI
var max_energy:int
var energy:int:
	set(val):
		if energy == val:return
		energy = val
		AnimationController.esdp("energy_changed", val)

var end_round_enabled:bool:
	set(val):
		#if end_round_enabled == val: return
		end_round_enabled = val
		AnimationController.esdp("end_round_enabled_changed", val)

var shop_reroll_price:int


## zones are where the nodes hang out
var item_zones:Array[ItemZone]
var hand_zone:CardZone

var shop_free_zone:CardZone
var shop_roll_zone:CardZone
var shop_level_zone:CardZone
var shop_upgrade_zone:CardZone


## "logical piles" move references around during the logical step,
## nodes move around later in the animation to reflect movement defined in the logical step
var hand_pile:Array[Card]
var draw_pile:Array[Card]
var discard_pile:Array[Card]
var item_piles:Array[Array]

var shop_free_pile:Array[Card]
var shop_roll_pile:Array[Card]
var shop_level_pile:Array[Card]

################################################################################
## Other/helpers
################################################################################
func next_free_column(side:Constants.Side) -> int:
	
	var s:int = 0 if side == Constants.Side.left else 3
	## smallest of the 3 columns with middle -> left -> right as the precident
	
	var count_0:int = item_zones[s + 0].get_child_count()
	var count_1:int = item_zones[s + 1].get_child_count()
	var count_2:int = item_zones[s + 2].get_child_count()
	
	if count_0 <= count_1 and count_0 <= count_2:
		return 0
	if count_1 <= count_2:
		return 1
	return 2
	#if count_1 <= count_2:
	#	return 1
	#return 2
	
func weight_on_plate(side:Constants.Side) -> int:
	## pretty sure this should only be called when animating cus we reference item_piles
	##assert(AnimationController.playing())
	
	var r:Array = range(0,3) if side == Constants.Side.left else range(3,6)
	var total:int = 0
	for i:int in r:
		for item:Item in item_piles[i]:
			total += item.weight
	return total

## this needs to handle like fucking everything, just like in bellua
func card_clicked(card:Card) -> void:
	match phase:
		Constants.GamePhase.scale:
			
			if card_choosing_side:
				card_choosing_side = null
			else:
				## try to select
				if card.energy_cost > energy:
					SignalBus.card_select_failed.emit(-1)
					## TODO: add reasons
					card_choosing_side = null
				else:
					card_choosing_side = card
		Constants.GamePhase.shop:
			if card.button_type == Constants.CardButtonType.take and not shop_offering_free_card:
				## card.shake() or something
				## SignalBus.alert_already_taken_free_card or something
				card.animate_select_failure()
				return
			
			
			card.selected = not card.selected
			card.button_visible = card.selected
			
			## toggle the price tag visibility
			if card.button_type == Constants.CardButtonType.buy:
				card.price_tag_visible = not card.price_tag_visible
			
			## deselect all other cards in the shop
			var all_shop_zones:Array[CardZone] = [
				shop_free_zone,
				shop_roll_zone
			]
			for zone:CardZone in all_shop_zones:
				for other_card:Card in zone.get_children():
					if other_card == card: continue
					other_card.selected = false
					other_card.button_visible = false
					if other_card.button_type == Constants.CardButtonType.buy:
						other_card.price_tag_visible = true


## replace this/put this in an InputState autoload or variable?
## maybe it should be a stack instead of a single state?
var card_choosing_side:Card: ##TODO: this should be "selected_card"
	set(card):
		if card_choosing_side == card: return
		card_choosing_side = card
		SignalBus.card_choosing_side_updated.emit(card)
		if card:
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func card_button_pressed(card:Card) -> void:
	match card.button_type:
		Constants.CardButtonType.none:
			return
		Constants.CardButtonType.take:
			## add the card to your deck
			##TODO: this will be an animation someday I guess??
			card.get_parent().remove_child(card)
			draw_pile.push_back(card)
			SignalBus.draw_pile_size_changed.emit(draw_pile.size())
			shop_offering_free_card = false
		
		Constants.CardButtonType.buy:
			##TODO: this will be an animation someday I guess??
			if money < card.buy_cost:
				card.animate_select_failure()
				SignalBus.alert_not_enough_money.emit()
				return
			money -= card.buy_cost
			card.get_parent().remove_child(card)
			draw_pile.push_back(card)
			SignalBus.draw_pile_size_changed.emit(draw_pile.size())
			
	


## do I REALLY need this? its a somewhat difficult pattern to work with

## is there a way to do some sort of await queue system?



## ehh, this doesnt fully solve the issue
#var input_tween:Tween
#var input_queue:Array
#func _process(delta: float) -> void:
	#if input_queue.size() > 0:
		#pass
#func input_test() -> void:
	#pass



## debug
#func _physics_process(delta: float) -> void:
	#
	### debug/test removing stuff from scale
	#if Input.is_action_just_pressed("ui_accept"): ## enter, space
		#var smallest_zone:ItemZone
		#for zone:ItemZone in item_zones:
			#
			#if not smallest_zone and zone.get_child_count() > 0:
				#smallest_zone = zone
			#
			### disregard
			#if zone.get_child_count() == 0: continue
			#
			### if new smallest, update
			#if zone.get_child_count() < smallest_zone.get_child_count():
				#smallest_zone = zone
			#
		#if smallest_zone:
			#var item_to_remove:Item = smallest_zone.get_child(0)
			#smallest_zone.remove_child(item_to_remove)
			#item_to_remove.queue_free()
			#
		#var balance:int = weight_on_plate(Constants.Side.left) - weight_on_plate(Constants.Side.right)
		#SignalBus.balance_changed.emit(
			#balance
		#)





## must be called BEFORE an animation plays
func build_logic_piles() -> void:
	assert(not AnimationController.playing())
	item_piles.clear()
	for zone:ItemZone in item_zones:
		var pile:Array = []
		for item:Item in zone.get_children():
			pile.push_back(item)
		item_piles.push_back(pile)
	
	hand_pile.clear()
	for card:Card in hand_zone.get_children():
		hand_pile.push_back(card)
		
	## These don't really need to be built rn cus they're not nodes
	## draw_pile
	## discard_pile
	
	shop_free_pile.clear()
	for card:Card in shop_free_zone.get_children():
		shop_free_pile.push_back(card)
################################################################################
## animation methods
################################################################################

func trigger_responses_to_game_event(event:int, ...args:Array) -> void:
	assert(AnimationController.playing())
	## trigger responses from party members/jokers/relics
	
	## trigger responses from items
	for pile:Array[Item] in item_piles:
		for item:Item in pile:
			try_item_event(event, item, args)
	
	## trigger responses from cards in hand??
	pass

func try_item_event(event:Constants.GameEvent, item:Item, ...args:Array) -> void:
	assert(AnimationController.playing())
	##TODO: this
	## check if the item has a response to the game event
	#if item.data.game_event_callbacks.has(event):
		## trigger the response
	#	item.data.game_event_callbacks[event].call(item, args)
	
func try_card_event(card:Card, event:Constants.GameEvent, ...args:Array) -> void:
	assert(AnimationController.playing())
	## check if the card has a response to the game event
	## trigger the response
	pass



## Draw N cards. Re-shuffles the discard pile if needed.
## from_effect signifies weather or not the card draw is due to a card effect or
## due to a turn starting.
func draw_cards(n:int, from_effect:bool=false) -> void:
	assert(AnimationController.playing())
	for i:int in n:
		if draw_pile.size() == 0:
			AnimationController.advance_card_move_tick()
			if discard_pile.size() == 0:
				## no more cards to draw!!
				return
			## animate/trigger shuffle discard pile into draw pile
			while discard_pile.size() > 0:
				draw_pile.push_back(discard_pile.pop_back())
				
				animate_pile_sizes()
				AnimationController.advance_card_move_tick()
				
			##TODO: seed this
			draw_pile.shuffle()
			AnimationController.advance_card_move_tick()
			
		
		var card:Card = draw_pile.pop_back()
		animate_pile_sizes()
		
		## TODO: animate/trigger card-will-be-drawn
		
		hand_pile.push_back(card)
		AnimationController.cap(func () -> void:
			## TODO: play a sfx
			hand_zone.add_child(card)
			card.handle_position.x = 150
			#hand_zone.move_child(card,0)
		)
		
		AnimationController.advance_card_move_tick()


func animate_pile_sizes() -> void:
	assert(AnimationController.playing())
	AnimationController.esap("discard_pile_size_changed", discard_pile.size())
	AnimationController.esap("draw_pile_size_changed", draw_pile.size())

################################################################################
## Game Inputs
################################################################################

func input_end_turn() -> void:
	
	## failsafe
	if AnimationController.playing():
		return
	
	## failsafe
	if card_choosing_side:
		card_choosing_side = null
		
	build_logic_piles()
	AnimationController.play()
	
	
	
	## alert player if they have legal moves left I guess (enough energy to play any cards in their hand)
	
	## check for game over
	if remaining_turns == 0:
		SignalBus.temp_game_over.emit()
		## game over!
		return
	
	## decriment turn
	remaining_turns -= 1
	
	
	## restore energy
	energy = 3
		
	## animate/trigger end turn event
	
	## discard remaining cards in hand
	while hand_pile.size() > 0:
		
		##TODO: skip discarding retained cards
		
		var card:Card = hand_pile.pop_back()
		discard_pile.push_back(card)
		
		## TODO: animate/trigger card-will-be-discarded
		
		AnimationController.cap(func () -> void:
			## TODO: play a sfx
			hand_zone.remove_child(card)
		)
		animate_pile_sizes()
		AnimationController.advance_card_move_tick()
	
	AnimationController.advance_card_move_tick()
	AnimationController.advance_card_move_tick()
	
	draw_cards(base_hand_size)
	
	


func input_end_round() -> void:
	## failsafe
	if AnimationController.playing():
		return
	
	## failsafe
	if card_choosing_side:
		card_choosing_side = null
	
	## check if we advanced the level
	## could also just check for equality & cap points at points_needed_for_level??
	
	
	
	build_logic_piles()
	AnimationController.play()
	
	## button tooltip should explain the following failsafes
	
	## failsafe, the "end round" button should be disabled until this condition is true
	if cards_played_in_round == 0:
		##TODO: signal?
		return
	
	## failsafe, the "end round" button should be disabled until this condition is true
	if weight_on_plate(Constants.Side.left) != weight_on_plate(Constants.Side.right):
		## TODO: signal?
		return
	
	var level_complete:bool = points >= points_needed_for_level
	if level_complete:
		## reset the level here
		## animate/trigger leveled_up event
		level += 1
		start_level()
	elif remaining_turns == 0:
		##TODO: Maybe I should prevent this state by disabling the end round button?
		SignalBus.temp_game_over.emit()
		return
	else:
		## ending the round early still spends a turn
		remaining_turns -= 1
	
	cards_played_in_round = 0
	
	## animate/trigger round-end event
	
	
	## move all cards to discard pile, this is NOT a game event
	while hand_pile.size() > 0:
		var card:Card = hand_pile.pop_back()
		draw_pile.push_back(card)
		AnimationController.cap(func () -> void:
			## TODO: play a sfx
			hand_zone.remove_child(card)
		)
		animate_pile_sizes()
		AnimationController.advance_card_move_tick()
	while discard_pile.size() > 0:
		draw_pile.push_back(discard_pile.pop_back())
		animate_pile_sizes()
		AnimationController.advance_card_move_tick()
	
	## clear the scale
	## for column in items
	var pile_i:int = 0
	for pile:Array[Item] in item_piles:
		##TODO: make exceptions for items with like "retain across shops" or whatever its gonna be called
		while pile.size() > 0:
			var item:Item = pile.pop_back()
			AnimationController.cap(func () -> void:
				## TODO: play a sfx
				## poof effect or something
				item_zones[pile_i].remove_child(item)
				item.queue_free()
			)
			AnimationController.advance_card_move_tick()
		pile_i += 1
	
	##TODO: shuffle draw_pile
	if level_complete:
		phase = Constants.GamePhase.level_complete
	else:
		phase = Constants.GamePhase.shop
		start_shop()



var play_bonus_points:int
var play_points_multiplier:float
func input_play_card(card:Card, side:Constants.Side) -> void:
	
	## failsafe
	if AnimationController.playing():
		return
	
	play_bonus_points = 0
	play_points_multiplier = 1.0
	
	
	build_logic_piles()
	AnimationController.play()
	
	## could check for play queue I guess, like sts2
	
	var s:int = 0 if side == Constants.Side.left else 1
	
	
	## failsafe, this check should happen on the card click
	if energy < card.energy_cost:
		return
	
	var balance_before_play:int = weight_on_plate(Constants.Side.left) - weight_on_plate(Constants.Side.right)
	
	cards_played_in_round += 1
	energy -= card.energy_cost
	points += 20
	
	## create the item to be placed
	var item:Item = item_tscn.instantiate()
	var base_points:int = item.weight
	
	## animate/trigger card playing (card, energy_cost, side)
	Constants.GameEvent.self_played ## only applied to the played card
	Constants.GameEvent.card_played ## apply to all other objects
	
	
	## animate/trigger item placement
	Constants.GameEvent.self_placed ## only applied to the placed item
	Constants.GameEvent.item_placed ## apply to all other objects
	
	## award points based on the weight of the paced item, (and hidden bonus_points, bonus_mult terms)
	## NOTE: this is NOT a game event
	
	
	## determine what happened to the scale
	var balance_after_play:int = weight_on_plate(Constants.Side.left) - weight_on_plate(Constants.Side.right)
	var balance_update:Constants.ScaleBalanceUpdate = Constants.ScaleBalanceUpdate.no_change
	
	if signi(balance_before_play) == signi(balance_after_play):
		balance_update = Constants.ScaleBalanceUpdate.no_change
	
	elif balance_before_play <= 0 and balance_after_play > 0:
		balance_update = Constants.ScaleBalanceUpdate.tipped_left ## this might be the other one lol
	
	elif balance_before_play >= 0 and balance_after_play < 0:
		balance_update = Constants.ScaleBalanceUpdate.tipped_right
	
	elif signi(balance_before_play) != 0 and signi(balance_after_play) == 0:
		balance_update = Constants.ScaleBalanceUpdate.balanced
	
	## animate/trigger balance change
	Constants.GameEvent.balance_updated
	
	## animate/trigger the resulting "balance state change" (tip-left, tip-right, unbalance, balance, no-change)
	
	var final_points_earned:int = (base_points + play_bonus_points) * play_points_multiplier
	## var final_points_earned = base_points * play_points_multiplier + play_bonus_points
	
	points += final_points_earned
	
	## TODO: animate/trigger card-will-be-discarded
	Constants.GameEvent.card_will_be_discarded_by_game
	
	
	
	## determine the column where the item will be placed
	var nfc:int = next_free_column(side)
	#prints("playing", card, "on", Constants.Side.keys()[side], "in column", nfc)
	## instantiate & place item on scale
	var new_item:Item = item_tscn.instantiate()
	var i:int = s * 3 + nfc
	item_piles[i].push_back(new_item)
	AnimationController.cap(func() -> void:
		item_zones[i].add_child(new_item)
		SignalBus.item_placed.emit(side)
	)
	
	var balance:int = weight_on_plate(Constants.Side.left) - weight_on_plate(Constants.Side.right)
	SignalBus.balance_changed.emit(
		balance
	)
	
	## I'd probably need to explain the edge case
	#var edge_case:bool = remaining_turns == 0 and points < points_needed_for_level
	
	end_round_enabled = balance == 0 #and not edge_case
	
	hand_pile.erase(card)
	card.get_parent().remove_child(card)
	discard_pile.push_back(card)
	AnimationController.esap("discard_pile_size_changed", discard_pile.size())

func input_enter_shop_after_level_complete() -> void:
	##TODO: rename to reset_level()??
	##TODO: some checks I guess
	## animate/trigger some effect for jokers if you have them one day
	
	phase = Constants.GamePhase.shop
	start_shop()
	
	

func input_buy_card(card:Card) -> void:
	pass



func input_return_to_round() -> void:
	phase = Constants.GamePhase.scale
	
	##TODO: exit shop animantion & triggers for party only
	
	##await AnimationController.tween.finished
	end_shop()
	start_round()
	

#final_points_awarded = (base_points_earned + bonus_points) * bonus_multiplier ## option a
#final_points_awarded = base_points_earned * bonus_multiplier + bonus_points   ## option b
