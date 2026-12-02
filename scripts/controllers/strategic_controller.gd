extends RandomController
class_name StrategicController

@export var rules : Array[StrategicRule] = [] # checked in order, random play when none applies

func choose_action(user : Unit, choices : Array[ActionChoice], encounter : EncounterManager) -> ActionChoice :
	for rule in rules :
		var best : ActionChoice = null
		for choice in choices :
			if rule.matches(choice) and (best == null or is_more_wounded(choice.target, best.target)) :
				best = choice
		if best != null :
			return best
	return super.choose_action(user, choices, encounter)

func is_more_wounded(a : Unit, b : Unit) -> bool :
	return a != null and b != null and a.get_health_ratio() < b.get_health_ratio()
