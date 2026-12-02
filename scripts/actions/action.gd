extends Resource
class_name Action

@export var action_name : String = ""
@export var action_description : String = ""
@export var targeting : SkillTargeting.Mode = SkillTargeting.Mode.ENEMY
@export var action_energy_cost : int = 0
@export var action_cooldown : int = 0 # number of the user's own turns this action stays locked after use
@export var aggro_duration : int = 0 # using this action grants the user aggro for this many of its turns, 0 for none
@export var ignores_aggro : bool = false # lets a single-target enemy action pick any enemy despite aggro
@export var target_health_below : float = 0.0 # only targets with less Health than this are valid, 0 for no limit

var remaining_cooldown : int = 0

func is_usable(user : Unit) -> bool :
	return remaining_cooldown <= 0 and user.Energy >= action_energy_cost

func get_candidates(user : Unit, units : Array[Unit]) -> Array[Unit] :
	var candidates : Array[Unit] = SkillTargeting.get_candidates(targeting, user, units, !ignores_aggro)
	if target_health_below <= 0.0 :
		return candidates
	return candidates.filter(func(u : Unit) : return u.Health < target_health_below)

func start_cooldown() :
	remaining_cooldown = action_cooldown

func tick_cooldown() :
	remaining_cooldown = maxi(remaining_cooldown - 1, 0)

func grant_aggro(user : Unit) :
	if aggro_duration <= 0 :
		return
	var aggro := StatusAggro.new()
	aggro.duration = aggro_duration
	user.gain_status_effect(aggro, user.combat_stats)

# Applies the action's effect to already-validated targets; subclasses override this.
func use(_user : Unit, _targets : Array[Unit], _rng : RandomNumberGenerator) :
	pass
