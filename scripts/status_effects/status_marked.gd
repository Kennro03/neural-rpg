extends StatusEffect
class_name StatusMarked

@export var bonus_damage_ratio : float = 0.15 # share of the attack's damage before armor, dealt again as true damage

func get_bonus_damage(raw_damage : float) -> float :
	return raw_damage * bonus_damage_ratio
