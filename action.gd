extends Resource
class_name Action

@export var action_name : String = ""
@export var action_description : String = ""
@export var action_energy_cost : int = 0
@export var action_cooldown : int = 0

var remaining_cooldown : int = 0

var _user : Unit

func use(_context : Dictionary = {}) :
	remaining_cooldown = action_cooldown
	_user = _context.get("user",null)
