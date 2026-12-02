extends Resource
class_name StrategicRule

@export var action_name : String = ""
@export var target_health_below : float = 0.0 # target must have less Health than this, 0 to ignore
@export var target_health_ratio_below : float = 0.0 # target must be under this share of its MaxHealth, 0 to ignore

func matches(choice : ActionChoice) -> bool :
	if choice.action.action_name != action_name :
		return false
	if target_health_below <= 0.0 and target_health_ratio_below <= 0.0 :
		return true
	if choice.target == null :
		return false
	if target_health_below > 0.0 and choice.target.Health >= target_health_below :
		return false
	return target_health_ratio_below <= 0.0 or choice.target.get_health_ratio() < target_health_ratio_below
