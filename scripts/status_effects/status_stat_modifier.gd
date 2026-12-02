extends StatusEffect
class_name StatusStatModifier

@export var modifiers : Dictionary[String, float] = {} # Unit stat name -> flat amount, negative for a debuff

func on_status_gained(holder : Unit) :
	for stat in modifiers :
		holder.set(stat, holder.get(stat) + modifiers[stat])

func on_status_cleared(holder : Unit) :
	for stat in modifiers :
		holder.set(stat, holder.get(stat) - modifiers[stat])
