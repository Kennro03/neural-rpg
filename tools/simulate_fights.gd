# command to run it headless : godot --headless --path . --script res://tools/simulate_fights.gd -- 1000 --seed=123 (both optional, 100 fights by default)
extends SceneTree

const DEFAULT_FIGHTS : int = 100

func _init() :
	var fights : int = DEFAULT_FIGHTS
	var first_seed : int = randi()
	for arg in OS.get_cmdline_user_args() :
		var value : String = arg.trim_prefix("--seed=").trim_prefix("--fights=")
		if !value.is_valid_int() or (!arg.begins_with("--seed=") and value.to_int() <= 0) :
			printerr("Invalid argument '%s', usage : -- [number of fights] [--seed=N]" % arg)
			quit(1)
			return
		if arg.begins_with("--seed=") :
			first_seed = value.to_int()
		else :
			fights = value.to_int()

	print("Simulating %d fights..." % fights)
	var start_ms : int = Time.get_ticks_msec()
	var batch := BatchStats.new()
	var units : Array[Unit] = ClassLibrary.default_team()
	units.append_array(MonsterLibrary.all())
	Engine.print_to_stdout = false
	for i in fights :
		var em := EncounterManager.new(first_seed + i)
		em.setup(units)
		em.start_encounter()
		batch.record(em)
	Engine.print_to_stdout = true

	print("Done in %.1f s, seeds %d to %d\n" % [(Time.get_ticks_msec() - start_ms) / 1000.0, first_seed, first_seed + fights - 1])
	batch.print_report()
	quit()
