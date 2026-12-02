extends Action
class_name ActionHeal

@export var healing : float = 5.0
@export var power_scaling : float = 1.0 # multiplier on the healer's MagicPower

func _init() :
	targeting = SkillTargeting.Mode.ALLY

func use(user : Unit, targets : Array[Unit], _rng : RandomNumberGenerator) :
	var amount : float = maxf(healing + power_scaling * user.MagicPower, 0.0)
	for target in targets :
		target.heal(amount, user.combat_stats)
