# command to run it headless : godot --headless --path . --script res://tests/test_content.gd
extends SceneTree

const PHYS := Attack.DamageType.PHYSICAL
const MAGIC := Attack.DamageType.MAGIC
const TRUE_DMG := Attack.DamageType.TRUE
const T := SkillTargeting.Mode

var failures : int = 0
var checks : int = 0

func check(name : String, ok : bool) :
	checks += 1
	print(("PASS " if ok else "FAIL ") + name)
	if !ok :
		failures += 1

func near(a : float, b : float) -> bool :
	return absf(a - b) < 0.001

# A fight with no natural dodging, so every skill result is exact.
func arena(units : Array[Unit]) -> EncounterManager :
	var em := EncounterManager.new(1)
	for u in units :
		u.DodgeChance = 0.0
	em.setup(units)
	return em

func dummy(hp : float = 100.0) -> Monster :
	var m := Monster.new()
	m.Name = "Dummy"
	m.set_stats(hp, 10, 1, 0, 0, 0, 0, 1, 0)
	return m

func skill(unit : Unit, skill_name : String) -> Action :
	for a in unit.get_actions() :
		if a.action_name == skill_name :
			return a
	return null

func use(em : EncounterManager, user : Unit, skill_name : String, targets : Array[Unit]) :
	skill(user, skill_name).use(user, targets, em.numberGenerator)

func skill_names(unit : Unit) -> Array :
	return unit.get_actions().map(func(a : Action) : return a.action_name)

func stats_of(u : Unit) -> Array :
	return [u.MaxHealth, u.MaxEnergy, u.EnergyRegen, u.Armor, u.MagicArmor, u.Power, u.MagicPower, u.Speed, u.DodgeChance]

func check_unit(u : Unit, stats : Array, skills : Array) :
	var same : bool = true
	var actual : Array = stats_of(u)
	for i in stats.size() :
		same = same and near(actual[i], stats[i])
	check("%s stats match the doc" % u.Name, same)
	check("%s skills match the doc" % u.Name, skill_names(u) == ["Wait"] + skills)
	check("%s starts at full health and energy" % u.Name, u.Health == u.MaxHealth and u.Energy == u.MaxEnergy)
	check("%s can afford all its skills" % u.Name, u.get_actions().all(func(a : Action) : return a.action_energy_cost <= u.MaxEnergy))

func test_units() :
	var t : Array[Unit] = ClassLibrary.default_team()
	check_unit(t[0], [25, 10, 1, 3, 3, 0, 0, 3, 0.05], ["Slash", "Taunt", "Raise shield"])
	check_unit(t[1], [30, 8, 1, 1, 1, 0, 0, 5, 0.10], ["Cleave", "Enrage", "Onrush"])
	check_unit(t[2], [20, 20, 2, 0, 0, 0, 0, 3, 0.10], ["Whack", "Magic missile", "Fireball", "Haste"])
	check_unit(t[3], [20, 20, 2, 0, 0, 0, 0, 3, 0.10], ["Whack", "Heal", "Healing field", "Protect"])
	check_unit(t[4], [15, 14, 1, 1, 1, 0, 0, 6, 0.20], ["Stab", "Snare", "Weaken", "Smokebomb"])
	check_unit(t[5], [20, 12, 1, 0, 0, 0, 0, 4, 0.10], ["Shoot", "Mark", "Trueshot", "Cripple"])
	check_unit(MonsterLibrary.goblin(), [14, 6, 1, 0, 0, 0, 0, 4, 0.15], ["Stab", "Snare", "Cripple"])
	check_unit(MonsterLibrary.wolf(), [20, 6, 1, 0, 0, 0, 0, 4, 0.15], ["Bite", "Claw", "Howl"])
	check_unit(MonsterLibrary.fae(), [15, 8, 2, 0, 1, 0, 1, 4, 0.15], ["Stab", "Heal", "Trick"])
	check_unit(MonsterLibrary.ogre(), [35, 12, 1, 0, 0, 2, 0, 2, 0.05], ["Cleave", "Crush", "Roar"])
	check_unit(MonsterLibrary.slime(), [20, 6, 1, 2, 1, 0, 0, 3, 0.10], ["Whack", "Spit", "Swallow"])

func test_skill_numbers() :
	# [skill, targeting, energy, cooldown, damage or healing, damage type]
	var attacks : Array = [
		[SkillLibrary.cleave(), T.ENEMY, 0, 0, 9.0, PHYS], [SkillLibrary.slash(), T.ENEMY, 0, 0, 7.5, PHYS],
		[SkillLibrary.stab(), T.ENEMY, 0, 0, 6.0, PHYS], [SkillLibrary.whack(), T.ENEMY, 0, 0, 4.0, PHYS],
		[SkillLibrary.shoot(), T.ENEMY, 0, 0, 7.0, PHYS], [SkillLibrary.claw(), T.ENEMY, 0, 0, 7.0, PHYS],
		[SkillLibrary.onrush(), T.ALL_ENEMIES, 3, 3, 6.0, PHYS], [SkillLibrary.magic_missile(), T.ENEMY, 3, 2, 6.0, MAGIC],
		[SkillLibrary.fireball(), T.ALL_ENEMIES, 6, 3, 9.0, MAGIC], [SkillLibrary.trueshot(), T.ENEMY, 5, 3, 11.0, TRUE_DMG],
		[SkillLibrary.crush(), T.ALL_ENEMIES, 3, 3, 6.0, PHYS], [SkillLibrary.bite(), T.ENEMY, 4, 1, 11.0, PHYS],
		[SkillLibrary.spit(), T.ENEMY, 4, 1, 8.0, TRUE_DMG], [SkillLibrary.swallow(6.0), T.ENEMY, 1, 1, 6.0, TRUE_DMG],
	]
	for row in attacks :
		var a : ActionAttack = row[0]
		check("%s numbers match the doc" % a.action_name, [a.targeting, a.action_energy_cost, a.action_cooldown, a.attack_data.damage, a.attack_data.damage_type] == row.slice(1))
	for row in [[SkillLibrary.heal(), T.ALLY, 2, 0, 6.0], [SkillLibrary.healing_field(), T.ALL_ALLIES, 3, 3, 4.0]] :
		var h : ActionHeal = row[0]
		check("%s numbers match the doc" % h.action_name, [h.targeting, h.action_energy_cost, h.action_cooldown, h.healing] == row.slice(1))
	# [skill, targeting, energy, cooldown, {status name: duration}]
	var statuses : Array = [
		[SkillLibrary.taunt(), T.SELF, 4, 5, {"Aggro": 3}], [SkillLibrary.raise_shield(), T.SELF, 3, 2, {"Defended": 2}],
		[SkillLibrary.enrage(), T.SELF, 5, 5, {"Berserk": 5}], [SkillLibrary.haste(), T.ALLY, 3, 4, {"Hastened": 3}],
		[SkillLibrary.protect(), T.ALLY, 3, 2, {"Defended": 1}], [SkillLibrary.snare(), T.ENEMY, 3, 2, {"Bound": 3}],
		[SkillLibrary.weaken(), T.ENEMY, 3, 2, {"Weakened": 2}], [SkillLibrary.smokebomb(), T.ALLY, 3, 3, {"Hidden": 2}],
		[SkillLibrary.mark(), T.ENEMY, 5, 3, {"Marked": 2}], [SkillLibrary.trick(), T.ENEMY, 5, 3, {"Marked": 2}],
		[SkillLibrary.cripple(), T.ENEMY, 5, 2, {"Weakened": 2, "Bound": 2}], [SkillLibrary.howl(), T.ENEMY, 5, 2, {"Weakened": 2}],
		[SkillLibrary.roar(), T.ALL_ENEMIES, 6, 4, {"Sundered": 2, "Bound": 2, "Stumbling": 2}],
	]
	for row in statuses :
		var s : ActionApplyStatus = row[0]
		var applied : Dictionary = {}
		for status in s.statuses :
			applied[status._name] = status.duration
		check("%s numbers match the doc" % s.action_name, [s.targeting, s.action_energy_cost, s.action_cooldown, applied] == row.slice(1))

func test_skill_effects() :
	var units : Array[Unit] = ClassLibrary.default_team()
	units.append(dummy())
	units.append(dummy())
	var em := arena(units)
	var knight := em.encounter_units[0]
	var berserker := em.encounter_units[1]
	var mage := em.encounter_units[2]
	var priest := em.encounter_units[3]
	var rogue := em.encounter_units[4]
	var ranger := em.encounter_units[5]
	var foe := em.encounter_units[6]
	var foe2 := em.encounter_units[7]

	use(em, knight, "Taunt", [knight])
	check("taunt gives 3 turns of aggro", knight.get_aggro_turns() == 3)
	use(em, knight, "Raise shield", [knight])
	check("raise shield gives +5 armor and magic armor", knight.Armor == 8.0 and knight.MagicArmor == 8.0)
	knight.clear_status_effects()
	check("raise shield reverts", knight.Armor == 3.0 and knight.MagicArmor == 3.0)

	berserker.Health = berserker.MaxHealth * 0.5
	use(em, berserker, "Enrage", [berserker])
	check("enrage at exactly 50% gives +5 power, -99 armors", berserker.Power == 5.0 and berserker.Armor == -98.0 and berserker.MagicArmor == -98.0)
	check("negative armor does not amplify damage", near(berserker.get_mitigated_damage(10.0, PHYS), 10.0))
	berserker.clear_status_effects()
	berserker.Health = berserker.MaxHealth * 0.5 - 1.0
	use(em, berserker, "Enrage", [berserker])
	check("enrage below 50% gives +8 power", berserker.Power == 8.0)
	use(em, berserker, "Cleave", [foe])
	check("power adds to physical attacks", near(foe.Health, 100.0 - 17.0))
	berserker.clear_status_effects()
	check("enrage reverts", berserker.Power == 0.0 and berserker.Armor == 1.0)

	foe.Health = 100.0
	use(em, mage, "Fireball", [foe, foe2])
	check("fireball hits every target", near(foe.Health, 91.0) and near(foe2.Health, 91.0))
	use(em, mage, "Haste", [priest])
	check("haste raises speed and changes turn order", near(priest.Speed, 3.0 + StatusLibrary.HASTENED_SPEED) and em.get_units_by_speed().find(priest) < em.get_units_by_speed().find(ranger))
	priest.clear_status_effects()

	rogue.Health = 5.0
	mage.Health = 10.0
	use(em, priest, "Heal", [rogue])
	check("heal restores 6", near(rogue.Health, 11.0))
	use(em, priest, "Healing field", em.get_allies(priest))
	check("healing field restores 4 to everyone", near(rogue.Health, 15.0) and near(mage.Health, 14.0))
	use(em, priest, "Protect", [mage])
	check("protect gives +5 armor and magic armor", mage.Armor == 5.0 and mage.MagicArmor == 5.0)

	use(em, rogue, "Snare", [foe])
	check("snare lowers speed", near(foe.Speed, 1.0 + StatusLibrary.BOUND_SPEED))
	use(em, rogue, "Weaken", [foe])
	check("weaken lowers power and magic power by 3", foe.Power == -3.0 and foe.MagicPower == -3.0)
	var feeble := Attack.new()
	feeble.damage = 1.0
	check("weakened damage never goes below 0", feeble.get_raw_damage(foe) == 0.0)
	use(em, rogue, "Smokebomb", [mage])
	check("smokebomb gives +30% dodge", near(mage.DodgeChance, 0.30))
	foe.clear_status_effects()
	check("snare and weaken revert", foe.Speed == 1.0 and foe.Power == 0.0 and foe.MagicPower == 0.0)

	foe.Health = 100.0
	foe.Armor = 3.0
	use(em, ranger, "Mark", [foe])
	use(em, ranger, "Shoot", [foe])
	check("mark adds 15% of the original damage, ignoring armor", near(foe.Health, 100.0 - 4.0 - 1.05))
	foe.clear_status_effects()
	foe.Health = 100.0
	use(em, ranger, "Trueshot", [foe])
	check("trueshot ignores armor", near(foe.Health, 89.0))
	use(em, ranger, "Cripple", [foe])
	check("cripple weakens and binds", foe.get_status_effect("Weakened") != null and foe.get_status_effect("Bound") != null)

	var em2 := arena([ClassLibrary.knight().create_adventurer("Knight"), MonsterLibrary.ogre()])
	var victim := em2.encounter_units[0]
	use(em2, em2.encounter_units[1], "Roar", [victim])
	check("roar sunders, binds and lowers dodge by 15%", near(victim.Armor, 3.0 + StatusLibrary.SUNDERED_ARMOR) and near(victim.Speed, 3.0 + StatusLibrary.BOUND_SPEED) and near(victim.DodgeChance, -0.15))

func test_armor() :
	var u := dummy()
	u.Armor = 3.0
	u.MagicArmor = 5.0
	check("armor subtracts from physical damage", near(u.get_mitigated_damage(7.5, PHYS), 4.5))
	check("magic armor subtracts from magic damage", near(u.get_mitigated_damage(9.0, MAGIC), 4.0))
	check("true damage ignores both armors", near(u.get_mitigated_damage(8.0, TRUE_DMG), 8.0))
	check("a blocked hit still deals the minimum damage", near(u.get_mitigated_damage(4.0, MAGIC), Unit.MIN_DAMAGE))
	check("a hit weaker than the minimum is not raised", near(u.get_mitigated_damage(0.0, PHYS), 0.0) and near(u.get_mitigated_damage(0.5, PHYS), 0.5))

func choices_named(em : EncounterManager, unit : Unit, skill_name : String) -> Array :
	return em.get_legal_choices(unit).filter(func(c : ActionChoice) : return c.action.action_name == skill_name)

func test_monster_brains() :
	var em := arena([ClassLibrary.knight().create_adventurer("Knight"), ClassLibrary.rogue().create_adventurer("Rogue"), MonsterLibrary.slime(), MonsterLibrary.fae()])
	var knight := em.encounter_units[0]
	var rogue := em.encounter_units[1]
	var slime := em.encounter_units[2]
	var fae := em.encounter_units[3]
	check("swallow is illegal on healthy targets", choices_named(em, slime, "Swallow").is_empty())
	rogue.Health = 6.0
	check("swallow is illegal at exactly 6 HP", choices_named(em, slime, "Swallow").is_empty())
	rogue.Health = 5.9
	var always_swallow : bool = true
	for i in 30 :
		var c : ActionChoice = slime.controller.choose_action(slime, em.get_legal_choices(slime), em)
		always_swallow = always_swallow and c.action.action_name == "Swallow" and c.target == rogue
	check("slime always swallows a target below 6 HP", always_swallow)
	knight.gain_status_effect(StatusLibrary.aggro(1))
	check("aggro still protects the weak target from swallow", choices_named(em, slime, "Swallow").is_empty())
	knight.clear_status_effects()

	slime.Health = 9.0
	fae.Health = 3.0
	var always_heal : bool = true
	for i in 30 :
		var c : ActionChoice = fae.controller.choose_action(fae, em.get_legal_choices(fae), em)
		always_heal = always_heal and c.action.action_name == "Heal" and c.target == fae
	check("fae always heals its most wounded ally below 50%", always_heal)
	fae.Energy = 0.0
	check("fae without energy still acts", fae.controller.choose_action(fae, em.get_legal_choices(fae), em).action.action_name == "Stab")

	var never_waits : bool = true
	for m in MonsterLibrary.all() :
		var em2 := arena([ClassLibrary.knight().create_adventurer("Knight"), m])
		var unit := em2.encounter_units[1]
		for i in 30 :
			never_waits = never_waits and !(unit.controller.choose_action(unit, em2.get_legal_choices(unit), em2).action is ActionWait)
	check("monsters never wait while they have a usable skill", never_waits)

func test_multiple_turns() :
	var boss := dummy()
	boss.Name = "Boss"
	boss.Speed = 10.0
	boss.extra_turn_speeds = [3.5]
	var fighter := ClassLibrary.berserker().create_adventurer("Berserker")
	var tank := ClassLibrary.knight().create_adventurer("Knight")
	var em := arena([fighter, tank, boss])
	var order : Array = []
	while !em.is_round_over() :
		var u := em.select_next_unit()
		order.append(u.Name)
		em.start_turn(u)
		u.turns_taken += 1
	check("boss acts at each of its speeds", order == ["Boss", "Berserker", "Boss", "Knight"])
	check("round log keeps both boss actions in order", em.get_round_actions().map(func(c : ActionChoice) : return c.user.Name) == order)
	check("boss records two actions", em.encounter_units[2].actions_this_round.size() == 2)

	var em2 := arena([fighter, tank, boss])
	var b := em2.encounter_units[2]
	b.turns_taken = 1
	b.gain_status_effect(StatusLibrary.bound(2))
	check("speed debuffs shift extra turns too", near(b.get_next_turn_speed(), 3.5 + StatusLibrary.BOUND_SPEED))
	em2.play_round()
	check("turn counter resets between rounds", b.turns_taken == 0 and !b.has_played and b.actions_last_round.size() == 1)

func fight_summary(monsters : Array[Monster], seed_value : int) -> String :
	var units : Array[Unit] = ClassLibrary.default_team()
	units.append_array(monsters)
	var em := EncounterManager.new(seed_value)
	em.setup(units)
	em.start_encounter()
	var summary : String = "%d|%d" % [em.encounter_outcome, em.round_number]
	for u in em.encounter_units :
		summary += "|%.4f:%.4f" % [u.Health, u.Energy]
		if u.Energy < 0.0 or u.Energy > u.MaxEnergy or u.Health < 0.0 or u.Health > u.MaxHealth :
			summary += "|INVALID"
		if !u.StatusEffects.is_empty() or !near(u.Speed, u._base_speed) :
			summary += "|INVALID"
	return summary

func test_full_fights() :
	var valid : bool = true
	var replayed : bool = true
	var results : Dictionary = {}
	Engine.print_to_stdout = false
	for seed_value in 30 :
		var a := fight_summary(MonsterLibrary.all(), seed_value)
		valid = valid and !a.contains("INVALID")
		replayed = replayed and a == fight_summary(MonsterLibrary.all(), seed_value)
		results[a] = true
	var em := EncounterManager.new(1)
	var team : Array[Unit] = ClassLibrary.default_team()
	team.append(MonsterLibrary.goblin())
	em.setup(team)
	em.start_encounter()
	var leftover : WeakRef = weakref(em.encounter_units[0])
	em = null
	Engine.print_to_stdout = true
	check("30 full fights keep health, energy and stats valid", valid)
	check("all 30 fights replay identically", replayed)
	check("different seeds give different fights", results.size() > 1)
	check("finished fights are freed from memory", leftover.get_ref() == null)

func make_unit(u : Unit, n : String, hp : float, spd : float) -> Unit :
	u.Name = n; u.MaxHealth = hp; u.Health = hp; u.MaxEnergy = 10; u.Energy = 3; u.Speed = spd
	u.Power = 2; u.MagicPower = 2; u.Armor = 1; u.MagicArmor = 1; u.DodgeChance = 0.1
	return u

func build_templates() -> Array[Unit] :
	var slash := ActionAttack.new(); slash.action_name = "Slash"
	var fireball := ActionAttack.new(); fireball.action_name = "Fireball"; fireball.targeting = SkillTargeting.Mode.ALL_ENEMIES
	fireball.attack_data = Attack.new(); fireball.attack_data.damage_type = Attack.DamageType.MAGIC; fireball.action_energy_cost = 3; fireball.action_cooldown = 2
	var heal := ActionHeal.new(); heal.action_name = "Heal"; heal.action_energy_cost = 2
	var weaken := ActionApplyStatus.new(); weaken.action_name = "Sunder"; weaken.action_energy_cost = 2
	var sunder := StatusStatModifier.new(); sunder._name = "Sundered"; sunder.modifiers = {"Armor": -5.0}; sunder.duration = 2
	weaken.statuses = [sunder]
	var poison := StatusDamageOverTime.new(); poison._name = "Poison"; poison.damage_per_turn = 1; poison.duration = 3
	var bite := ActionAttack.new(); bite.action_name = "Bite"; bite.attack_data = Attack.new(); bite.attack_data.Statuses_on_hit = [poison]

	var taunt := ActionWait.new(); taunt.action_name = "Taunt"; taunt.aggro_duration = 2; taunt.action_cooldown = 3
	
	var knight : Adventurer = make_unit(Adventurer.new(), "Knight", 40, 3); knight.default_actions = [slash, taunt]
	var mage : Adventurer = make_unit(Adventurer.new(), "Mage", 20, 4); mage.default_actions = [fireball]
	var healer : Adventurer = make_unit(Adventurer.new(), "Healer", 20, 2); healer.default_actions = [heal, weaken]
	var wolf : Monster = make_unit(Monster.new(), "Wolf", 25, 5); wolf.monster_actions = [bite]
	var ogre : Monster = make_unit(Monster.new(), "Ogre", 35, 1); ogre.monster_actions = [slash.duplicate(true)]
	return [knight, mage, healer, wolf, ogre]

func run(templates : Array[Unit], seed_value : int) -> String :
	var em := EncounterManager.new(seed_value)
	em.setup(templates)
	em.start_encounter()
	var summary := "%d|%d|" % [em.encounter_outcome, em.round_number]
	for u in em.encounter_units :
		summary += "%s:%.3f:%.1f;" % [u.Name, u.Health, u.Energy]
	return summary

func test_combat_rules() :
	var templates := build_templates()
	Engine.print_to_stdout = false
	var a := run(templates, 7)
	var b := run(templates, 7)
	Engine.print_to_stdout = true
	check("same seed replays identically", a == b)
	check("templates untouched", templates[0].Health == 40.0 and templates[3].Health == 25.0)

	var em := EncounterManager.new(1)
	em.setup(templates)
	var healer : Unit = em.encounter_units[2]
	var choices := em.get_legal_choices(healer)
	var heal_targets := choices.filter(func(ch) : return ch.action.action_name == "Heal").map(func(ch) : return ch.target.Name)
	var sunder_targets := choices.filter(func(ch) : return ch.action.action_name == "Sunder").map(func(ch) : return ch.target.Name)
	check("wait is slot 0", choices[0].action is ActionWait and choices[0].action_index == 0)
	check("heal targets allies incl. self", heal_targets == ["Knight", "Mage", "Healer"])
	check("sunder targets enemies", sunder_targets == ["Wolf", "Ogre"])
	var mage_choices := em.get_legal_choices(em.encounter_units[1])
	check("aoe gives one choice, target -1", mage_choices.filter(func(ch) : return ch.action.action_name == "Fireball").map(func(ch) : return ch.target_index) == [-1])
	em.encounter_units[3].take_damage(999)
	check("dead units not targetable", !em.get_legal_choices(healer).any(func(ch) : return ch.target != null and ch.target.Name == "Wolf"))

	var ogre : Unit = em.encounter_units[4]
	var sunder : StatusStatModifier = (healer.get_actions()[2] as ActionApplyStatus).statuses[0]
	var base_armor : float = ogre.Armor
	ogre.gain_status_effect(sunder)
	check("debuff lowers armor", near(ogre.Armor, base_armor - 5.0))
	ogre.gain_status_effect(sunder)
	check("reapply refreshes, no stacking", near(ogre.Armor, base_armor - 5.0) and ogre.StatusEffects.size() == 1)
	ogre.advance_status_durations()
	check("debuff still active after 1 turn", near(ogre.Armor, base_armor - 5.0))
	ogre.advance_status_durations()
	check("debuff reverts after 2 turns", near(ogre.Armor, base_armor) and ogre.StatusEffects.is_empty())

	var knight : Unit = em.encounter_units[0]
	knight.Health = 35
	check("heal capped, returns real amount", knight.heal(20) == 5.0 and knight.Health == 40.0)

	var mage : Unit = em.encounter_units[1]
	var fireball : Action = mage.get_actions()[1]
	mage.tick_cooldowns(); fireball.start_cooldown()
	check("cooldown 2 locks next turn", !fireball.is_usable(mage))
	mage.tick_cooldowns()
	check("cooldown 2 locks 2nd turn", !fireball.is_usable(mage))
	mage.tick_cooldowns()
	check("usable on 3rd turn", fireball.is_usable(mage))

	# aggro
	var em2 := EncounterManager.new(3)
	em2.setup(build_templates())
	var k : Unit = em2.encounter_units[0]
	var wolf : Unit = em2.encounter_units[3]
	k.is_taking_turn = true
	(k.get_actions()[2] as Action).grant_aggro(k)
	k.advance_status_durations()
	k.is_taking_turn = false
	check("taunt gives aggro, own turn not counted", k.get_aggro_turns() == 2)
	var bite_targets := em2.get_legal_choices(wolf).filter(func(ch) : return ch.action.action_name == "Bite").map(func(ch) : return ch.target.Name)
	check("enemy single target forced onto aggro holder", bite_targets == ["Knight"])
	var mage2 : Unit = em2.encounter_units[1]
	var fb := em2.get_legal_choices(mage2).filter(func(ch) : return ch.action.action_name == "Fireball")
	check("aoe unaffected", fb.size() == 1)
	var heal_t := em2.get_legal_choices(em2.encounter_units[2]).filter(func(ch) : return ch.action.action_name == "Heal").map(func(ch) : return ch.target.Name)
	check("ally targeting unaffected", heal_t.size() == 3)
	var bite : Action = wolf.get_actions()[1]
	bite.ignores_aggro = true
	check("ignores_aggro bypasses", em2.get_legal_choices(wolf).filter(func(ch) : return ch.action == bite).size() == 3)
	bite.ignores_aggro = false
	k.advance_status_durations()
	check("aggro 1 turn left", k.has_aggro())
	k.advance_status_durations()
	check("aggro expired", !k.has_aggro() and bite.get_candidates(wolf, em2.encounter_units).size() == 3)

	# round records
	var em3 := EncounterManager.new(5)
	em3.setup(build_templates())
	em3.actions_played_this_round = 0
	for i in 3 :
		var u : Unit = em3.select_next_unit()
		em3.start_turn(u); u.has_played = true
	var rec := em3.get_round_actions()
	check("round log has 3 in order", rec.size() == 3 and rec[0].turn_order == 0 and rec[2].turn_order == 2)
	check("round log users by speed", rec.map(func(r) : return r.user.Name) == ["Wolf", "Mage", "Knight"])
	check("record holds targets", rec.all(func(r) : return !r.resolved_targets.is_empty()))
	check("unacted unit has null", em3.encounter_units[2].action_this_round == null)
	var _mage_rec : ActionChoice = em3.encounter_units[1].action_this_round
	em3.play_round()
	check("finished round moves to last_round", em3.encounter_units[1].action_this_round == null and em3.encounter_units[1].action_last_round != null)

func test_combat_stats() :
	var units : Array[Unit] = ClassLibrary.default_team()
	units.append(dummy(20.0))
	var em := arena(units)
	var knight := em.encounter_units[0]
	var mage := em.encounter_units[2]
	var priest := em.encounter_units[3]
	var rogue := em.encounter_units[4]
	var ranger := em.encounter_units[5]
	var foe := em.encounter_units[6]

	use(em, rogue, "Weaken", [foe])
	use(em, mage, "Haste", [ranger])
	use(em, knight, "Slash", [foe])
	use(em, ranger, "Trueshot", [foe])
	use(em, ranger, "Trueshot", [foe])
	check("damage dealt excludes overkill", near(knight.combat_stats.damage_dealt, 7.5) and near(ranger.combat_stats.damage_dealt, 12.5))
	check("damage taken matches damage dealt", near(foe.combat_stats.damage_taken, 20.0))
	check("final blow earns the only kill", ranger.combat_stats.kills == 1 and knight.combat_stats.kills == 0 and ranger.combat_stats.assists == 0)
	check("damage, debuffs and buffs on the attacker earn assists", knight.combat_stats.assists == 1 and rogue.combat_stats.assists == 1 and mage.combat_stats.assists == 1)
	check("bystanders earn nothing, victim gets one death", priest.combat_stats.assists == 0 and foe.combat_stats.deaths == 1)
	check("KDA is (kills + assists) / deaths", near(ranger.combat_stats.get_kda(), 1.0) and near(foe.combat_stats.get_kda(), 0.0))

	rogue.Health = rogue.MaxHealth - 4.0
	use(em, priest, "Heal", [rogue])
	check("healing and overhealing are split", near(priest.combat_stats.healing_done, 4.0) and near(priest.combat_stats.overhealing, 2.0))
	use(em, priest, "Protect", [rogue])
	use(em, priest, "Protect", [rogue])
	check("statuses applied count refreshes", priest.combat_stats.statuses_applied == 2)
	use(em, ranger, "Cripple", [mage])
	check("skills with two statuses count both", ranger.combat_stats.statuses_applied == 2)

	var em2 := arena([ClassLibrary.knight().create_adventurer("Knight"), MonsterLibrary.wolf()])
	var tank := em2.encounter_units[0]
	var wolf := em2.encounter_units[1]
	use(em2, wolf, "Claw", [tank])
	check("damage reduced counts what armor blocked", near(tank.combat_stats.damage_reduced, 3.0))
	tank.DodgeChance = 1.0
	use(em2, wolf, "Claw", [tank])
	use(em2, wolf, "Howl", [tank])
	check("only dodged attacks are counted, not debuffs", tank.combat_stats.attacks_dodged == 1 and near(tank.combat_stats.damage_reduced, 3.0))
	var poison := StatusDamageOverTime.new()
	poison._name = "Poison"
	poison.damage_per_turn = 99.0
	tank.gain_status_effect(poison, wolf.combat_stats)
	tank.tick_status_effects()
	check("damage over time is credited to whoever applied it", wolf.combat_stats.kills == 1 and near(wolf.combat_stats.damage_dealt, 25.0))

func test_batch_stats() :
	var batch := BatchStats.new()
	var units : Array[Unit] = ClassLibrary.default_team()
	units.append_array(MonsterLibrary.all())
	var monsters := CombatStats.new()
	var survivors_match : bool = true
	Engine.print_to_stdout = false
	for seed_value in 20 :
		var em := EncounterManager.new(seed_value)
		em.setup(units)
		em.start_encounter()
		batch.record(em)
		for u in em.encounter_units :
			survivors_match = survivors_match and u.combat_stats.deaths == int(u.is_dead)
			if u is Monster :
				monsters.add(u.combat_stats)
	Engine.print_to_stdout = true
	var team := CombatStats.new()
	for title in batch.class_stats :
		team.add(batch.class_stats[title])
	check("batch counts every fight", batch.fights == 20 and batch.wins + batch.losses == 20 and batch.losses_by_turn <= batch.losses)
	check("batch tracks all six classes", batch.class_stats.keys() == ["Knight", "Berserker", "Mage", "Priest", "Rogue", "Ranger"])
	check("each unit dies at most once per fight", survivors_match)
	check("kills on one side equal deaths on the other", team.kills == monsters.deaths and monsters.kills == team.deaths)
	check("damage dealt by one side equals damage taken by the other", near(team.damage_dealt, monsters.damage_taken) and near(monsters.damage_dealt, team.damage_taken))

	var fake := EncounterManager.new(0)
	fake.setup(units)
	fake.encounter_outcome = EncounterManager.encounter_outcome_enum.LOSS_BY_TURN
	var timeouts := BatchStats.new()
	timeouts.record(fake)
	check("a loss by turn limit is also a loss", timeouts.losses == 1 and timeouts.losses_by_turn == 1 and timeouts.wins == 0)
	check("survival is 100% when nobody died", near(timeouts.get_survival_percent("Knight"), 100.0))

func _init() :
	test_combat_rules()
	test_units()
	test_skill_numbers()
	test_skill_effects()
	test_armor()
	test_monster_brains()
	test_multiple_turns()
	test_full_fights()
	test_combat_stats()
	test_batch_stats()
	print("%d of %d check(s) failed." % [failures, checks] if failures > 0 else "All %d checks passed." % checks)
	quit(1 if failures > 0 else 0)
