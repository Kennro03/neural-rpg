extends RefCounted
class_name ClassLibrary

# Stats order : MaxHealth, MaxEnergy, EnergyRegen, Armor, MagicArmor, Power, MagicPower, Speed, DodgeChance
static func _class(title : String, stats : Array[float], skills : Array[Action]) -> AdventurerClass :
	var c := AdventurerClass.new()
	c.class_title = title
	c.max_health = stats[0]
	c.max_energy = stats[1]
	c.energy_regen = stats[2]
	c.armor = stats[3]
	c.magic_armor = stats[4]
	c.power = stats[5]
	c.magic_power = stats[6]
	c.speed = stats[7]
	c.dodge_chance = stats[8]
	c.class_Actions = skills
	return c

static func knight() -> AdventurerClass :
	return _class("Knight", [25, 10, 1, 3, 3, 0, 0, 3, 0.05],
		[SkillLibrary.slash(), SkillLibrary.taunt(), SkillLibrary.raise_shield()])

static func berserker() -> AdventurerClass :
	return _class("Berserker", [35, 8, 1, 1, 1, 0, 0, 5, 0.10],
		[SkillLibrary.cleave(), SkillLibrary.enrage(), SkillLibrary.onrush()])

static func mage() -> AdventurerClass :
	return _class("Mage", [20, 20, 2, 0, 0, 0, 0, 3, 0.10],
		[SkillLibrary.whack(), SkillLibrary.magic_missile(), SkillLibrary.fireball(), SkillLibrary.haste()])

static func priest() -> AdventurerClass :
	return _class("Priest", [20, 20, 2, 0, 0, 0, 0, 3, 0.10],
		[SkillLibrary.whack(), SkillLibrary.heal(), SkillLibrary.healing_field(), SkillLibrary.protect()])

static func rogue() -> AdventurerClass :
	return _class("Rogue", [15, 14, 1, 1, 1, 0, 0, 6, 0.20],
		[SkillLibrary.stab(), SkillLibrary.snare(), SkillLibrary.weaken(), SkillLibrary.smokebomb()])

static func ranger() -> AdventurerClass :
	return _class("Ranger", [20, 12, 1, 0, 0, 0, 0, 4, 0.10],
		[SkillLibrary.shoot(), SkillLibrary.mark(), SkillLibrary.trueshot(), SkillLibrary.cripple()])

static func all() -> Array[AdventurerClass] :
	return [knight(), berserker(), mage(), priest(), rogue(), ranger()]

# The six-adventurer team used for basic testing, one of each class.
static func default_team() -> Array[Unit] :
	var team : Array[Unit] = []
	for c in all() :
		team.append(c.create_adventurer(c.class_title))
	return team
