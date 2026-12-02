# command to run it headless : godot --headless --path . --script res://tests/test_random_combat.gd -- --seed=123 (seed is optional)
extends SceneTree

func get_seed() -> int :
	for arg in OS.get_cmdline_user_args() :
		if arg.begins_with("--seed=") :
			return arg.trim_prefix("--seed=").to_int()
	return randi()

func _init() :
	var seed_value : int = get_seed()
	var units : Array[Unit] = ClassLibrary.default_team()
	units.append_array(MonsterLibrary.all())
	print("Seed : %d" % seed_value)

	var em := EncounterManager.new(seed_value)
	em.setup(units)
	em.start_encounter()

	print("!-- Final state --!")
	em.print_state()
	print("Outcome : %s after %d rounds, replay with --seed=%d" % [EncounterManager.encounter_outcome_enum.keys()[em.encounter_outcome], em.round_number, seed_value])
	quit()
