extends Resource
class_name UnitController

# Picks one of the legal choices; the encounter falls back to Wait if the answer is not in the list.
func choose_action(_user : Unit, choices : Array[ActionChoice], _encounter : EncounterManager) -> ActionChoice :
	return choices[0]
