extends StatusEffect
class_name StatusStatModifier

@export_enum("Armor", "MagicArmor", "Power", "MagicPower", "Speed", "DodgeChance") var stat : String = "Armor"
@export var amount : float = -5.0 # negative for a debuff, positive for a buff

func on_status_gained(holder : Unit) :
	holder.set(stat, holder.get(stat) + amount)

func on_status_cleared(holder : Unit) :
	holder.set(stat, holder.get(stat) - amount)
