extends Action
class_name ActionAttack

@export var attack_data : Attack = Attack.new()

func use(user : Unit, targets : Array[Unit], rng : RandomNumberGenerator) :
	for target in targets :
		target.process_attack(attack_data, user, rng)
