extends RefCounted
class_name SkillLibrary

const PHYSICAL := Attack.DamageType.PHYSICAL
const MAGIC := Attack.DamageType.MAGIC
const TRUE_DAMAGE := Attack.DamageType.TRUE
const SELF := SkillTargeting.Mode.SELF
const ALLY := SkillTargeting.Mode.ALLY
const ALL_ALLIES := SkillTargeting.Mode.ALL_ALLIES
const ENEMY := SkillTargeting.Mode.ENEMY
const ALL_ENEMIES := SkillTargeting.Mode.ALL_ENEMIES

static func _setup(action : Action, skill_name : String, targeting : SkillTargeting.Mode, cost : int, cooldown : int) :
	action.action_name = skill_name
	action.targeting = targeting
	action.action_energy_cost = cost
	action.action_cooldown = cooldown

static func _attack(skill_name : String, targeting : SkillTargeting.Mode, damage : float, type : Attack.DamageType, cost : int = 0, cooldown : int = 0) -> ActionAttack :
	var action := ActionAttack.new()
	_setup(action, skill_name, targeting, cost, cooldown)
	action.attack_data.damage = damage
	action.attack_data.damage_type = type
	return action

static func _heal(skill_name : String, targeting : SkillTargeting.Mode, healing : float, cost : int, cooldown : int) -> ActionHeal :
	var action := ActionHeal.new()
	_setup(action, skill_name, targeting, cost, cooldown)
	action.healing = healing
	return action

static func _status(skill_name : String, targeting : SkillTargeting.Mode, statuses : Array[StatusEffect], cost : int, cooldown : int) -> ActionApplyStatus :
	var action := ActionApplyStatus.new()
	_setup(action, skill_name, targeting, cost, cooldown)
	action.statuses = statuses
	return action

# --- Basic skills ---

static func cleave() -> Action :
	return _attack("Cleave", ENEMY, 9.0, PHYSICAL)

static func slash() -> Action :
	return _attack("Slash", ENEMY, 7.5, PHYSICAL)

static func stab() -> Action :
	return _attack("Stab", ENEMY, 6.0, PHYSICAL)

static func whack() -> Action :
	return _attack("Whack", ENEMY, 4.0, PHYSICAL)

static func shoot() -> Action :
	return _attack("Shoot", ENEMY, 7.0, PHYSICAL)

static func claw() -> Action :
	return _attack("Claw", ENEMY, 7.0, PHYSICAL)

# --- Adventurer special skills ---

static func taunt() -> Action :
	return _status("Taunt", SELF, [StatusLibrary.aggro(3)], 4, 5)

static func raise_shield() -> Action :
	return _status("Raise shield", SELF, [StatusLibrary.defended(2)], 3, 2)

static func enrage() -> Action :
	var action := _status("Enrage", SELF, [StatusLibrary.berserk(5, 5.0)], 5, 5)
	action.low_health_ratio = 0.5
	action.low_health_statuses = [StatusLibrary.berserk(5, 8.0)]
	return action

static func onrush() -> Action :
	return _attack("Onrush", ALL_ENEMIES, 6.0, PHYSICAL, 3, 3)

static func magic_missile() -> Action :
	return _attack("Magic missile", ENEMY, 6.0, MAGIC, 3, 2)

static func fireball() -> Action :
	return _attack("Fireball", ALL_ENEMIES, 9.0, MAGIC, 6, 3)

static func haste() -> Action :
	return _status("Haste", ALLY, [StatusLibrary.hastened(3)], 3, 4)

static func healing_field() -> Action :
	return _heal("Healing field", ALL_ALLIES, 4.0, 3, 3)

static func protect() -> Action :
	return _status("Protect", ALLY, [StatusLibrary.defended(1)], 3, 2)

static func smokebomb() -> Action :
	return _status("Smokebomb", ALLY, [StatusLibrary.hidden(2)], 3, 3)

static func mark() -> Action :
	return _status("Mark", ENEMY, [StatusLibrary.marked(2)], 5, 3)

# --- Shared special skills ---

static func heal() -> Action :
	return _heal("Heal", ALLY, 6.0, 2, 0)

static func snare() -> Action :
	return _status("Snare", ENEMY, [StatusLibrary.bound(3)], 3, 2)

static func weaken() -> Action :
	return _status("Weaken", ENEMY, [StatusLibrary.weakened(2)], 3, 2)

static func trueshot() -> Action :
	return _attack("Trueshot", ENEMY, 11.0, TRUE_DAMAGE, 5, 3)

static func cripple() -> Action :
	return _status("Cripple", ENEMY, [StatusLibrary.weakened(2), StatusLibrary.bound(2)], 5, 2)

# --- Monster special skills ---

static func crush() -> Action :
	return _attack("Crush", ALL_ENEMIES, 6.0, PHYSICAL, 3, 3)

static func trick() -> Action :
	return _status("Trick", ENEMY, [StatusLibrary.marked(2)], 5, 3)

static func bite() -> Action :
	return _attack("Bite", ENEMY, 11.0, PHYSICAL, 4, 1)

static func howl() -> Action :
	return _status("Howl", ENEMY, [StatusLibrary.weakened(2)], 5, 2)

static func roar() -> Action :
	return _status("Roar", ALL_ENEMIES, [StatusLibrary.sundered(2), StatusLibrary.bound(2), StatusLibrary.stumbling(2)], 6, 4)

static func spit() -> Action :
	return _attack("Spit", ENEMY, 8.0, TRUE_DAMAGE, 4, 1)

static func swallow(health_threshold : float) -> Action :
	var action := _attack("Swallow", ENEMY, 6.0, TRUE_DAMAGE, 1, 1)
	action.target_health_below = health_threshold
	return action
