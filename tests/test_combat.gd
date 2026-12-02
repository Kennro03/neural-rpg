# command to run it headless : godot --headless --path . --script res://tests/test_combat.gd
extends SceneTree

var failures : int = 0

func check(name : String, ok : bool) :
	print(("PASS " if ok else "FAIL ") + name)
	if !ok :
		failures += 1

func make_unit(u : Unit, n : String, hp : float, spd : float) -> Unit :
	u.Name = n; u.MaxHealth = hp; u.Health = hp; u.MaxEnergy = 10; u.Energy = 3; u.Speed = spd
	u.Power = 2; u.MagicPower = 2; u.Armor = 10; u.MagicArmor = 5; u.DodgeChance = 0.1
	return u

func build_templates() -> Array[Unit] :
	var slash := ActionAttack.new(); slash.action_name = "Slash"
	var fireball := ActionAttack.new(); fireball.action_name = "Fireball"; fireball.targeting = SkillTargeting.Mode.ALL_ENEMIES
	fireball.attack_data = Attack.new(); fireball.attack_data.damage_type = Attack.DamageType.MAGIC; fireball.action_energy_cost = 3; fireball.action_cooldown = 2
	var heal := ActionHeal.new(); heal.action_name = "Heal"; heal.action_energy_cost = 2
	var weaken := ActionApplyStatus.new(); weaken.action_name = "Sunder"; weaken.action_energy_cost = 2
	var sunder := StatusStatModifier.new(); sunder._name = "Sundered"; sunder.stat = "Armor"; sunder.amount = -5; sunder.duration = 2
	weaken.statuses = [sunder]
	var poison := StatusDamageOverTime.new(); poison._name = "Poison"; poison.damage_per_turn = 1; poison.duration = 3
	var bite := ActionAttack.new(); bite.action_name = "Bite"; bite.attack_data = Attack.new(); bite.attack_data.Statuses_on_hit = [poison]

	var taunt := ActionWait.new(); taunt.action_name = "Taunt"; taunt.aggro_duration = 2; taunt.action_cooldown = 3
	
	var knight : Adventurer = make_unit(Adventurer.new(), "Knight", 40, 3); knight.default_actions = [slash, taunt]
	var mage : Adventurer = make_unit(Adventurer.new(), "Mage", 20, 4); mage.default_actions = [fireball]
	var healer : Adventurer = make_unit(Adventurer.new(), "Healer", 20, 2); healer.default_actions = [heal, weaken]
	# berserker
	# rogue
	# ranger
	
	# goblin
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

func _init() :
	var templates := build_templates()
	var a := run(templates, 7)
	var b := run(templates, 7)
	var c := run(templates, 8)
	print("seed7: ", a); print("seed8: ", c)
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
	ogre.gain_status_effect(sunder)
	check("debuff lowers armor", ogre.Armor == 5.0)
	ogre.gain_status_effect(sunder)
	check("reapply refreshes, no stacking", ogre.Armor == 5.0 and ogre.StatusEffects.size() == 1)
	ogre.advance_status_durations()
	check("debuff still active after 1 turn", ogre.Armor == 5.0)
	ogre.advance_status_durations()
	check("debuff reverts after 2 turns", ogre.Armor == 10.0 and ogre.StatusEffects.is_empty())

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
	print("%d check(s) failed." % failures if failures > 0 else "All checks passed.")
	quit(1 if failures > 0 else 0)
