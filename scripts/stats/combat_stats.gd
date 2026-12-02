extends RefCounted
class_name CombatStats

# Only holds numbers, never units, so it can be shared freely without leaking reference cycles.
var kills : int = 0
var deaths : int = 0
var assists : int = 0
var damage_dealt : float = 0.0 # health actually removed, overkill excluded
var damage_taken : float = 0.0
var damage_reduced : float = 0.0 # blocked by this unit's own armor and magic armor
var healing_done : float = 0.0 # health actually restored
var overhealing : float = 0.0
var statuses_applied : int = 0 # buffs and debuffs, refreshes included
var attacks_dodged : int = 0

func add(other : CombatStats) :
	kills += other.kills
	deaths += other.deaths
	assists += other.assists
	damage_dealt += other.damage_dealt
	damage_taken += other.damage_taken
	damage_reduced += other.damage_reduced
	healing_done += other.healing_done
	overhealing += other.overhealing
	statuses_applied += other.statuses_applied
	attacks_dodged += other.attacks_dodged

func get_kda() -> float :
	return float(kills + assists) / maxi(deaths, 1)
