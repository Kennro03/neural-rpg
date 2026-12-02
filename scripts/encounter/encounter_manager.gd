extends RefCounted
class_name EncounterManager

enum encounter_outcome_enum { WIN, LOSS, LOSS_BY_TURN }

var encounter_outcome : encounter_outcome_enum = encounter_outcome_enum.LOSS_BY_TURN
var encounter_units : Array[Unit] = []
var next_unit : Unit
var numberGenerator : RandomNumberGenerator = RandomNumberGenerator.new()
var default_controller : UnitController = RandomController.new() # used by units without a controller

var round_number : int = 0
var actions_played_this_round : int = 0
var encounter_over : bool = false
var round_over : bool = false

const MAX_NUM_OF_ROUNDS : int = 50

func _init(seed_value : int) :
	numberGenerator.seed = seed_value

# Takes template units and fights with deep copies of them, so the same seed always replays the same fight.
func setup(template_units : Array[Unit]) :
	encounter_units.clear()
	for u in template_units :
		var copy : Unit = u.duplicate_deep(Resource.DEEP_DUPLICATE_ALL)
		encounter_units.append(copy)
		copy.prepare_for_encounter(encounter_units.size() - 1)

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

func get_allies(unit : Unit, include_dead : bool = false) -> Array[Unit] :
	var allies : Array[Unit] = []
	for u in encounter_units :
		if unit.is_ally_of(u) and (include_dead or !u.is_dead) :
			allies.append(u)
	return allies

func get_enemies(unit : Unit, include_dead : bool = false) -> Array[Unit] :
	var enemies : Array[Unit] = []
	for u in encounter_units :
		if !unit.is_ally_of(u) and (include_dead or !u.is_dead) :
			enemies.append(u)
	return enemies

# Every (action, target) pair the unit may pick this turn; Wait is always first.
func get_legal_choices(unit : Unit) -> Array[ActionChoice] :
	var choices : Array[ActionChoice] = []
	var actions : Array[Action] = unit.get_actions()
	for i in actions.size() :
		var action : Action = actions[i]
		if !action.is_usable(unit) :
			continue
		var candidates : Array[Unit] = action.get_candidates(unit, encounter_units)
		if candidates.is_empty() :
			continue
		if SkillTargeting.is_single_target(action.targeting) :
			for target in candidates :
				choices.append(ActionChoice.new(action, i, target))
		else :
			choices.append(ActionChoice.new(action, i, null))
	return choices

func start_encounter() :
	print("!-- Encounter begins ! --!")
	encounter_over = is_encounter_over()
	while !encounter_over :
		play_round()
		encounter_over = is_encounter_over()
	print("The encounter has ended !")
	for u in encounter_units :
		u.clear_status_effects()
		u.actions_this_round.clear() # choices point back at units, clearing them avoids leaking reference cycles
		u.actions_last_round.clear()

	if number_of_living_adventurers() == 0 :
		print("Adventurers lose !")
		encounter_outcome = encounter_outcome_enum.LOSS
	elif number_of_living_monsters() == 0 :
		print("Adventurers win !")
		encounter_outcome = encounter_outcome_enum.WIN
	else :
		print("Adventurers lose ! (by round number excess)")
		encounter_outcome = encounter_outcome_enum.LOSS_BY_TURN

func play_round() :
	print("!-- ROUND %d begins ! --!" % round_number)
	print_state()
	actions_played_this_round = 0
	round_over = is_round_over()
	while !round_over :
		next_unit = select_next_unit()
		start_turn(next_unit)
		next_unit.turns_taken += 1
		round_over = is_round_over()
	for u in encounter_units :
		u.has_played = false
		u.actions_last_round = u.actions_this_round
		u.actions_this_round = []
	round_number += 1

# Debug snapshot of every unit, fastest first: side, health, energy, speed and statuses with their remaining turns.
func print_state() :
	for u in get_units_by_speed() :
		var side : String = "ADV" if u is Adventurer else "MON"
		var statuses : PackedStringArray = []
		for s in u.StatusEffects :
			statuses.append("%s(%s)" % [s._name, "perm" if s.is_permanent() else str(s.remaining_turns)])
		var status_text : String = ", ".join(statuses) if !statuses.is_empty() else "-"
		var life : String = "DEAD" if u.is_dead else "HP %5.1f/%-5.1f" % [u.Health, u.MaxHealth]
		var speed_text : String = "/".join(u.get_turn_speeds().map(func(s : float) : return "%.1f" % s))
		print("  [%s] %-10s %-15s EN %4.1f/%-4.1f SPD %-4s | %s" % [side, u.Name, life, u.Energy, u.MaxEnergy, speed_text, status_text])

# Actions already played this round, in the order they happened.
func get_round_actions() -> Array[ActionChoice] :
	var played : Array[ActionChoice] = []
	for u in encounter_units :
		played.append_array(u.actions_this_round)
	played.sort_custom(func(a : ActionChoice, b : ActionChoice) : return a.turn_order < b.turn_order)
	return played

func is_encounter_over() -> bool :
	if number_of_living_adventurers() >= 1 and number_of_living_monsters() >= 1 and round_number < MAX_NUM_OF_ROUNDS :
		return false
	return true

func is_round_over() -> bool :
	if is_encounter_over() :
		return true
	for u in encounter_units :
		if !u.is_dead and !u.has_played :
			return false
	return true

func get_units_by_speed() -> Array[Unit] :
	var sorted_unit_list : Array[Unit] = encounter_units.duplicate()
	sorted_unit_list.sort_custom(sort_fastest)
	return sorted_unit_list

# Equal speeds fall back to encounter order so turn order never depends on the sort algorithm.
func sort_fastest(u1 : Unit, u2 : Unit) -> bool :
	var speed1 : float = u1.get_next_turn_speed()
	var speed2 : float = u2.get_next_turn_speed()
	if speed1 != speed2 :
		return speed1 > speed2
	return u1.encounter_index < u2.encounter_index

func select_next_unit() -> Unit :
	for unit in get_units_by_speed() :
		if !unit.is_dead and !unit.has_played :
			return unit
	return null

func start_turn(unit : Unit) :
	print("Starting %s's turn." % unit.Name)
	unit.is_taking_turn = true
	unit.tick_status_effects()
	if !unit.is_dead and !is_encounter_over() :
		play_action(unit)
	unit.is_taking_turn = false

func play_action(unit : Unit) :
	unit.gain_energy(unit.EnergyRegen)

	var choices : Array[ActionChoice] = get_legal_choices(unit)
	var controller : UnitController = unit.controller if unit.controller != null else default_controller
	var picked : ActionChoice = controller.choose_action(unit, choices, self)
	var matching : Array = choices.filter(func(c : ActionChoice) : return c.is_same_as(picked))
	var choice : ActionChoice = matching[0] if !matching.is_empty() else choices[0]
	if matching.is_empty() :
		push_warning("%s picked an illegal action, waiting instead." % unit.Name)

	var action : Action = choice.action
	var targets : Array[Unit] = []
	if choice.target != null :
		targets.append(choice.target)
	else :
		targets = action.get_candidates(unit, encounter_units)
	choice.resolved_targets = targets
	choice.user = unit
	choice.turn_order = actions_played_this_round
	actions_played_this_round += 1
	unit.actions_this_round.append(choice)
	print("%s uses %s." % [unit.Name, action.action_name])
	unit.Energy -= action.action_energy_cost
	action.grant_aggro(unit)
	action.use(unit, targets, numberGenerator)

	unit.tick_cooldowns()
	action.start_cooldown()
	unit.advance_status_durations()
