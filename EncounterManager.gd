extends RefCounted
class_name EncounterManager

enum encounter_outcome_enum { WIN, LOSS, LOSS_BY_TURN }

var encounter_outcome : encounter_outcome_enum = encounter_outcome_enum.LOSS_BY_TURN
var encounter_units : Array[Unit] = []
var next_unit : Unit
var numberGenerator : RandomNumberGenerator = RandomNumberGenerator.new()

var round_number : int = 0
var encounter_over : bool = false
var round_over : bool = false

const MAX_NUM_OF_ROUNDS : int = 50

func _init(seed_value : int) :
	numberGenerator.seed = seed_value

func number_of_living_adventurers() -> int :
	var units_n : int = 0
	for u in encounter_units :
		if u is Adventurer and !u.is_dead :
			units_n += 1
	return units_n

func number_of_living_monsters() -> int :
	var units_n : int = 0
	for u in encounter_units :
		if u is Monster and !u.is_dead :
			units_n += 1
	return units_n

func start_encounter() :
	print("!-- Encounter begins ! --!")
	encounter_over = is_encounter_over()
	while !encounter_over :
		play_round()
		encounter_over = is_encounter_over()
	print("The encounter has ended !")
	for u in encounter_units :
		if u is Adventurer : 
			for status_effect in u.StatusEffects :
				u.StatusEffects.erase(status_effect)
	
	if round_number >= MAX_NUM_OF_ROUNDS : 
		print("Adventurers lose ! (by round number excess)")
		encounter_outcome = encounter_outcome_enum.LOSS_BY_TURN
	else : 
		if number_of_living_adventurers() >= 1 :
			print("Adventurers win !")
			encounter_outcome = encounter_outcome_enum.WIN
		else : 
			print("Adventurers lose !")
			encounter_outcome = encounter_outcome_enum.LOSS

func play_round() : 
	print("!-- ROUND %d begins ! --!" % round_number)
	round_over = is_round_over()
	while !round_over :
		next_unit = select_next_unit()
		next_unit.tick_status_effects()
		if !next_unit.is_dead :
			start_turn(next_unit) # unit turn should play instantly, or the game should wait for the round's end before continuing ?7
		next_unit.has_played = true
		round_over = is_round_over()
	for u in encounter_units :
		u.has_played = false
	round_number += 1

func is_encounter_over() -> bool :
	if number_of_living_adventurers() >= 1 and number_of_living_monsters() >= 1 and round_number < MAX_NUM_OF_ROUNDS :
		return false
	return true 

func is_round_over() -> bool :
	if number_of_living_adventurers() >= 1 and number_of_living_monsters() >= 1 and round_number < MAX_NUM_OF_ROUNDS :
		for u in encounter_units : 
			if !u.is_dead and !u.has_played :
				return false
	return true 

func get_units_by_speed() -> Array[Unit] : 
	var sorted_unit_list : Array[Unit] = encounter_units.duplicate()
	sorted_unit_list.sort_custom(sort_fastest)
	return sorted_unit_list

func sort_fastest(u1 : Unit,u2 : Unit):
	if u1.Speed > u2.Speed :
		return true
	else : 
		return false

func select_next_unit() -> Unit :
	for unit in get_units_by_speed() : 
		if !unit.is_dead and !unit.has_played :
			return unit
	return null

func start_turn(_unit : Unit) :
	print("Starting %s's turn." % _unit.Name)
	pass
