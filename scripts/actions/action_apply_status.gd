extends Action
class_name ActionApplyStatus

@export var statuses : Array[StatusEffect] = []
@export var accuracy : float = 1.0 # only rolled against enemies, buffs on allies always land

func use(user : Unit, targets : Array[Unit], rng : RandomNumberGenerator) :
	for target in targets :
		if !user.is_ally_of(target) and target.dodge(accuracy, rng) :
			continue
		for status in statuses :
			target.gain_status_effect(status)
