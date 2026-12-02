extends Resource
class_name Unit

const MIN_DAMAGE : float = 1.0 # armor can never reduce a hit below this

@export_group("Identity")
@export var Name : String
@export var Description : String

@export_group("Stats")
@export var MaxHealth : float
@export var Health : float
@export var MaxEnergy : float
@export var Energy : float
@export var EnergyRegen : float = 1.0 # gained at the start of each of this unit's turns
@export var Armor : float
@export var MagicArmor : float
@export var Power : float
@export var MagicPower : float
@export var Speed : float # higher acts first, re-evaluated before every turn
@export var DodgeChance : float
@export var extra_turn_speeds : Array[float] = [] # one extra turn per round for each speed listed, for bosses

@export_group("Behaviour")
@export var controller : UnitController # decides this unit's turns, random when left empty

@export_group("Status Effects")
@export var StatusEffects : Array[StatusEffect]

var is_dead : bool = false
var turns_taken : int = 0 # turns already played this round
var has_played : bool : # true once every turn of the round is spent
	get : return turns_taken >= get_turns_per_round()
	set(value) : turns_taken = get_turns_per_round() if value else 0
var encounter_index : int = -1 # stable slot of this unit inside its encounter, usable as a target id
var is_taking_turn : bool = false
var actions_this_round : Array[ActionChoice] = [] # everything this unit played this round, in order
var actions_last_round : Array[ActionChoice] = []
var action_this_round : ActionChoice : # latest action this round, null if it has not acted yet
	get : return null if actions_this_round.is_empty() else actions_this_round.back()
var action_last_round : ActionChoice : # final action of last round, null if it did not act
	get : return null if actions_last_round.is_empty() else actions_last_round.back()
var _base_speed : float = 0.0
var _wait_action : ActionWait

# Sets every stat at once and starts the unit at full health and energy.
func set_stats(max_health : float, max_energy : float, energy_regen : float, armor : float, magic_armor : float, power : float, magic_power : float, speed : float, dodge_chance : float) :
	MaxHealth = max_health
	Health = max_health
	MaxEnergy = max_energy
	Energy = max_energy
	EnergyRegen = energy_regen
	Armor = armor
	MagicArmor = magic_armor
	Power = power
	MagicPower = magic_power
	Speed = speed
	DodgeChance = dodge_chance

func prepare_for_encounter(index : int) :
	encounter_index = index
	_base_speed = Speed
	var starting_statuses : Array[StatusEffect] = StatusEffects.duplicate()
	StatusEffects.clear()
	for status in starting_statuses :
		gain_status_effect(status)

func is_ally_of(other : Unit) -> bool :
	return (self is Adventurer) == (other is Adventurer)

func get_health_ratio() -> float :
	return Health / MaxHealth if MaxHealth > 0.0 else 0.0

func get_turns_per_round() -> int :
	return 1 + extra_turn_speeds.size()

# Speed of each of this unit's turns, fastest first; speed buffs and debuffs shift all of them equally.
func get_turn_speeds() -> Array[float] :
	var speeds : Array[float] = [Speed]
	for extra in extra_turn_speeds :
		speeds.append(extra + Speed - _base_speed)
	speeds.sort()
	speeds.reverse()
	return speeds

# Speed of this unit's next turn this round.
func get_next_turn_speed() -> float :
	var speeds : Array[float] = get_turn_speeds()
	return speeds[mini(turns_taken, speeds.size() - 1)]

func has_aggro() -> bool :
	return get_aggro_turns() > 0

# Remaining turns of aggro, 0 when the unit has none.
func get_aggro_turns() -> int :
	for status in StatusEffects :
		if status is StatusAggro :
			return status.remaining_turns
	return 0

# Wait is always slot 0 so a unit always has at least one legal action.
func get_actions() -> Array[Action] :
	if _wait_action == null :
		_wait_action = ActionWait.new()
	var actions : Array[Action] = [_wait_action]
	return actions

func tick_cooldowns() :
	for action in get_actions() :
		action.tick_cooldown()

func gain_energy(amount : float) :
	Energy = minf(Energy + amount, MaxEnergy)

func dodge(accuracy : float, rng : RandomNumberGenerator) -> bool :
	var hit_chance : float = clampf(accuracy * (1.0 - DodgeChance), 0.0, 1.0)
	var dodged : bool = rng.randf() >= hit_chance
	if dodged :
		print("%s dodged !" % Name)
	return dodged

# Each point of armor blocks one point of damage; negative armor counts as 0.
func get_mitigated_damage(raw_damage : float, damage_type : Attack.DamageType) -> float :
	var resistance : float = 0.0
	match damage_type :
		Attack.DamageType.PHYSICAL :
			resistance = Armor
		Attack.DamageType.MAGIC :
			resistance = MagicArmor
	return maxf(raw_damage - maxf(resistance, 0.0), minf(raw_damage, MIN_DAMAGE))

func process_attack(attack : Attack, attacker : Unit, rng : RandomNumberGenerator) :
	if dodge(attack.accuracy, rng) :
		return
	var raw_damage : float = attack.get_raw_damage(attacker)
	var bonus_damage : float = 0.0
	for status in StatusEffects :
		bonus_damage += status.get_bonus_damage(raw_damage)
	take_damage(get_mitigated_damage(raw_damage, attack.damage_type) + bonus_damage)
	if !is_dead :
		for status in attack.Statuses_on_hit :
			gain_status_effect(status)

# Returns the damage actually removed from Health.
func take_damage(damage : float) -> float :
	var before : float = Health
	Health = clampf(Health - damage, 0.0, MaxHealth)
	print("%s took %.1f damage !" % [Name, before - Health])
	if Health <= 0.0 and !is_dead :
		go_down()
	return before - Health

# Returns the health actually restored, anything above that is overheal.
func heal(amount : float) -> float :
	if is_dead :
		return 0.0
	var before : float = Health
	Health = minf(Health + amount, MaxHealth)
	print("%s healed %.1f health !" % [Name, Health - before])
	return Health - before

func go_down() :
	is_dead = true
	print("%s went down !" % Name)
	clear_status_effects()

func get_status_effect(status_name : String) -> StatusEffect :
	for status in StatusEffects :
		if status._name == status_name :
			return status
	return null

func gain_status_effect(status_template : StatusEffect) :
	if is_dead :
		return
	var existing : StatusEffect = get_status_effect(status_template._name)
	if existing != null :
		if status_template.duration >= existing.remaining_turns :
			existing.remaining_turns = status_template.duration
			existing.skip_next_countdown = is_taking_turn
		print("%s's %s was refreshed." % [Name, existing._name])
		return
	var status : StatusEffect = status_template.duplicate()
	status.remaining_turns = status.duration
	status.skip_next_countdown = is_taking_turn
	StatusEffects.append(status)
	status.on_status_gained(self)
	print("%s gained %s." % [Name, status._name])

# Start-of-turn effects such as damage over time.
func tick_status_effects() :
	for status in StatusEffects.duplicate() :
		if is_dead :
			return
		status.on_status_ticked(self)

# End-of-turn countdown, so a duration of N covers N of this unit's turns.
func advance_status_durations() :
	for status in StatusEffects.duplicate() :
		if status.is_permanent() :
			continue
		if status.skip_next_countdown :
			status.skip_next_countdown = false
			continue
		status.remaining_turns -= 1
		if status.remaining_turns <= 0 :
			lose_status_effect(status)

func lose_status_effect(status : StatusEffect) :
	StatusEffects.erase(status)
	status.on_status_expire(self)
	print("%s's %s wore off." % [Name, status._name])

func clear_status_effect(status : StatusEffect) :
	StatusEffects.erase(status)
	status.on_status_cleared(self)
	print("%s's %s was removed." % [Name, status._name])

func clear_status_effects() :
	for status in StatusEffects :
		status.on_status_cleared(self)
	StatusEffects.clear()
