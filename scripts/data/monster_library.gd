extends RefCounted
class_name MonsterLibrary

const FAE_HEAL_RATIO : float = 0.5
const SLIME_SWALLOW_HEALTH : float = 6.0

# Stats order : MaxHealth, MaxEnergy, EnergyRegen, Armor, MagicArmor, Power, MagicPower, Speed, DodgeChance
static func _monster(monster_name : String, stats : Array[float], skills : Array[Action], rules : Array[StrategicRule] = []) -> Monster :
	var m := Monster.new()
	m.Name = monster_name
	m.set_stats(stats[0], stats[1], stats[2], stats[3], stats[4], stats[5], stats[6], stats[7], stats[8])
	m.monster_actions = skills
	var brain : RandomController = RandomController.new()
	if !rules.is_empty() :
		brain = StrategicController.new()
		brain.rules = rules
	brain.allow_wait = false
	m.controller = brain
	return m

static func goblin() -> Monster :
	return _monster("Goblin", [14, 6, 1, 0, 0, 0, 0, 4, 0.15],
		[SkillLibrary.stab(), SkillLibrary.snare(), SkillLibrary.cripple()])

static func wolf() -> Monster :
	return _monster("Wolf", [20, 6, 1, 0, 0, 0, 0, 4, 0.15],
		[SkillLibrary.bite(), SkillLibrary.claw(), SkillLibrary.howl()])

static func fae() -> Monster :
	var heal_wounded := StrategicRule.new()
	heal_wounded.action_name = "Heal"
	heal_wounded.target_health_ratio_below = FAE_HEAL_RATIO
	return _monster("Fae", [15, 8, 2, 0, 1, 0, 1, 4, 0.15],
		[SkillLibrary.stab(), SkillLibrary.heal(), SkillLibrary.trick()], [heal_wounded])

static func ogre() -> Monster :
	return _monster("Ogre", [35, 12, 1, 0, 0, 2, 0, 2, 0.05],
		[SkillLibrary.cleave(), SkillLibrary.crush(), SkillLibrary.roar()])

static func slime() -> Monster :
	var swallow_weak := StrategicRule.new()
	swallow_weak.action_name = "Swallow"
	swallow_weak.target_health_below = SLIME_SWALLOW_HEALTH
	return _monster("Slime", [20, 6, 1, 2, 1, 0, 0, 3, 0.10],
		[SkillLibrary.whack(), SkillLibrary.spit(), SkillLibrary.swallow(SLIME_SWALLOW_HEALTH)], [swallow_weak])

static func all() -> Array[Monster] :
	return [goblin(), wolf(), fae(), ogre(), slime()]
