extends StatusEffect
class_name StatusDamageOverTime

@export var damage_per_turn : float = 2.0 # ignores armor

func on_status_ticked(holder : Unit) :
	print("%s suffers from %s." % [holder.Name, _name])
	holder.take_damage(damage_per_turn, source)
