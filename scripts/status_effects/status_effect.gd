extends Resource
class_name StatusEffect

@export var _name : String = "" # statuses with the same name refresh instead of stacking
@export var duration : int = 2 # number of the holder's turns it lasts, 0 or less means permanent
@export var is_debuff : bool = true

var remaining_turns : int = 0
var source : CombatStats # stats of the unit that applied it, null if unknown
var skip_next_countdown : bool = false # set when gained during the holder's own turn, so that turn does not count

# When this status is applied
func on_status_gained(_holder : Unit) :
	pass

# When this status ticks (at the holder's turn start)
func on_status_ticked(_holder : Unit) :
	pass

# When this status expires from its duration
func on_status_expire(holder : Unit) :
	on_status_cleared(holder)

# Any time this status is removed, counting a fight's end, used to remove things like stat buffs/debuffs
func on_status_cleared(_holder : Unit) :
	pass

# Extra true damage the holder takes when an attack hits it
func get_bonus_damage(_raw_damage : float) -> float :
	return 0.0

func is_permanent() -> bool :
	return duration <= 0
