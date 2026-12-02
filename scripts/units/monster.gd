extends Unit
class_name Monster

@export var monster_actions : Array[Action] = []

func get_actions() -> Array[Action] :
	var actions : Array[Action] = super.get_actions()
	actions.append_array(monster_actions)
	return actions
