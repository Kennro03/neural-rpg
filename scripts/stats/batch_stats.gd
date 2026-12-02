extends RefCounted
class_name BatchStats

var fights : int = 0
var wins : int = 0
var losses : int = 0 # includes losses by turn limit
var losses_by_turn : int = 0
var total_rounds : int = 0
var class_stats : Dictionary[String, CombatStats] = {} # summed over every fight, in team order
var class_appearances : Dictionary[String, int] = {}

# Call once the encounter has ended.
func record(encounter : EncounterManager) :
	fights += 1
	total_rounds += encounter.round_number
	if encounter.encounter_outcome == EncounterManager.encounter_outcome_enum.WIN :
		wins += 1
	else :
		losses += 1
		if encounter.encounter_outcome == EncounterManager.encounter_outcome_enum.LOSS_BY_TURN :
			losses_by_turn += 1
	for u in encounter.encounter_units :
		if u is Adventurer :
			var title : String = u.adventurer_class.class_title if u.adventurer_class != null else u.Name
			if !class_stats.has(title) :
				class_stats[title] = CombatStats.new()
				class_appearances[title] = 0
			class_stats[title].add(u.combat_stats)
			class_appearances[title] += 1

func percent(part : float, whole : float) -> float :
	return 100.0 * part / whole if whole > 0.0 else 0.0

func get_survival_percent(title : String) -> float :
	return percent(class_appearances[title] - class_stats[title].deaths, class_appearances[title])

func print_report() :
	print("Fights            : %d" % fights)
	print("Wins              : %d (%.1f%%)" % [wins, percent(wins, fights)])
	print("Losses            : %d (%.1f%%)" % [losses, percent(losses, fights)])
	print("Losses by max turn: %d (%.1f%% of losses)" % [losses_by_turn, percent(losses_by_turn, losses)])
	print("Average rounds    : %.1f" % (float(total_rounds) / maxi(fights, 1)))

	print("\n%-10s %9s %7s %7s %7s %7s" % ["Class", "Survival", "Kills", "Deaths", "Assists", "KDA"])
	for title in class_stats :
		var s : CombatStats = class_stats[title]
		var n : float = class_appearances[title]
		print("%-10s %8.1f%% %7.2f %7.2f %7.2f %7.2f" % [title, get_survival_percent(title), s.kills / n, s.deaths / n, s.assists / n, s.get_kda()])

	print_totals("Average per fight", true)
	print_totals("Total over all fights", false)

func print_totals(header : String, per_fight : bool) :
	print("\n%s" % header)
	print("%-10s %10s %10s %10s %10s %10s %10s %10s" % ["Class", "Damage", "Taken", "Reduced", "Healing", "Overheal", "Statuses", "Dodges"])
	for title in class_stats :
		var s : CombatStats = class_stats[title]
		var n : float = class_appearances[title] if per_fight else 1.0
		print("%-10s %10.1f %10.1f %10.1f %10.1f %10.1f %10.1f %10.1f" % [title, s.damage_dealt / n, s.damage_taken / n, s.damage_reduced / n, s.healing_done / n, s.overhealing / n, s.statuses_applied / n, s.attacks_dodged / n])
