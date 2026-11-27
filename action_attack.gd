extends Action
class_name ActionAttack

@export var attack_data : Attack = Attack.new()

var _target : Unit

func use(_context : Dictionary = {}) :
	super.use(_context)
	_target = _context.get("target", null)
	hit_target(_target, _context.get("rng"))

func hit_target(_target_hit : Unit, rng : RandomNumberGenerator) :
	_target_hit.process_attack(attack_data, _user, rng)
