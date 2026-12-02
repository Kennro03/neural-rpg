extends UnitController
class_name RandomController

@export var allow_wait : bool = true # when false, only waits if nothing else is usable

func choose_action(_user : Unit, choices : Array[ActionChoice], encounter : EncounterManager) -> ActionChoice :
	var rng : RandomNumberGenerator = encounter.numberGenerator
	var actions : Array[int] = []
	for choice in choices :
		if !actions.has(choice.action_index) and (allow_wait or !(choice.action is ActionWait)) :
			actions.append(choice.action_index)
	if actions.is_empty() :
		return choices[0]
	var picked_action : int = actions[rng.randi_range(0, actions.size() - 1)]

	var options : Array[ActionChoice] = []
	for choice in choices :
		if choice.action_index == picked_action :
			options.append(choice)
	return options[rng.randi_range(0, options.size() - 1)]
