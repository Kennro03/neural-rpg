extends StatusEffect
class_name StatusAggro

# Enemies' single-target actions must pick a unit holding this status while any exists.
func _init() :
	_name = "Aggro"
	is_debuff = false
