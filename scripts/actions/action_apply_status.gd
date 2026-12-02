extends Action
class_name ActionApplyStatus

@export var statuses : Array[StatusEffect] = []
@export var accuracy : float = 1.0 # only rolled against enemies, buffs on allies always land
@export var low_health_ratio : float = 0.0 # below this share of the user's MaxHealth, low_health_statuses replace statuses
@export var low_health_statuses : Array[StatusEffect] = []

func get_statuses(user : Unit) -> Array[StatusEffect] :
	return low_health_statuses if user.get_health_ratio() < low_health_ratio else statuses

func use(user : Unit, targets : Array[Unit], rng : RandomNumberGenerator) :
	var applied : Array[StatusEffect] = get_statuses(user)
	for target in targets :
		if !user.is_ally_of(target) and target.dodge(accuracy, rng) :
			continue
		for status in applied :
			target.gain_status_effect(status, user.combat_stats)
