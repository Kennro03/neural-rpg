extends Resource
class_name StatusEffect

@export var _name : String = ""


 # When this status is applied
func on_status_gained():
	pass

# When this status ticks (usually at a unit's turn start)
func on_status_ticked():
	pass

# When this status expires from it's duration
func on_status_expire():
	on_status_cleared()
	pass

# Any time this status is removed, counting a fight's end, used to remove things like stat buffs/debuffs
func on_status_cleared():
	pass
