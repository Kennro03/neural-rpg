extends Resource
class_name Attack

enum DamageType { PHYSICAL, MAGIC, TRUE }

@export var damage : float = 5.0
@export var damage_type : DamageType = DamageType.PHYSICAL
@export var power_scaling : float = 1.0 # multiplier on the attacker's Power (physical) or MagicPower (magic)
@export var accuracy : float = 1.0
@export var Statuses_on_hit : Array[StatusEffect] = []

func get_raw_damage(attacker : Unit) -> float :
	match damage_type :
		DamageType.PHYSICAL :
			return maxf(damage + power_scaling * attacker.Power, 0.0)
		DamageType.MAGIC :
			return maxf(damage + power_scaling * attacker.MagicPower, 0.0)
	return damage
