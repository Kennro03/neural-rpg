extends Unit
class_name Adventurer

@export var adventurer_class : AdventurerClass
@export var default_actions : Array[Action] = []

# Slot order is stable (wait, class actions, then default actions) so a network output can map to it.
func get_actions() -> Array[Action] :
	var actions : Array[Action] = super.get_actions()
	if adventurer_class != null :
		actions.append_array(adventurer_class.class_Actions)
	actions.append_array(default_actions)
	return actions
