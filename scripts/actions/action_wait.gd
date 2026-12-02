extends Action
class_name ActionWait

func _init() :
	action_name = "Wait"
	targeting = SkillTargeting.Mode.SELF

# Grants one extra regen on top of the turn's regular one, so waiting doubles energy gain.
func use(user : Unit, _targets : Array[Unit], _rng : RandomNumberGenerator) :
	user.gain_energy(user.EnergyRegen)
