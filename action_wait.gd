extends Action
class_name ActionWait

@export var energy_gain : int = 3

func use(_context : Dictionary = {}) :
	super.use()
	
	if is_instance_valid(_user) :
		_user.Energy += energy_gain
