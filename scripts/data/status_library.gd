extends RefCounted
class_name StatusLibrary

# PLACEHOLDERS : these amounts are not in the design doc yet
const HASTENED_SPEED : float = 2.0
const BOUND_SPEED : float = -2.0
const SUNDERED_ARMOR : float = -3.0

const DEFENDED_ARMOR : float = 5.0
const BERSERK_ARMOR : float = -99.0
const WEAKENED_POWER : float = -3.0
const HIDDEN_DODGE : float = 0.30
const STUMBLING_DODGE : float = -0.15
const MARKED_RATIO : float = 0.15

static func _stat_status(status_name : String, duration : int, is_debuff : bool, modifiers : Dictionary[String, float]) -> StatusStatModifier :
	var status := StatusStatModifier.new()
	status._name = status_name
	status.duration = duration
	status.is_debuff = is_debuff
	status.modifiers = modifiers
	return status

static func aggro(duration : int) -> StatusAggro :
	var status := StatusAggro.new()
	status.duration = duration
	return status

static func marked(duration : int) -> StatusMarked :
	var status := StatusMarked.new()
	status._name = "Marked"
	status.duration = duration
	status.bonus_damage_ratio = MARKED_RATIO
	return status

static func defended(duration : int) -> StatusStatModifier :
	return _stat_status("Defended", duration, false, {"Armor": DEFENDED_ARMOR, "MagicArmor": DEFENDED_ARMOR})

static func berserk(duration : int, power : float) -> StatusStatModifier :
	return _stat_status("Berserk", duration, false, {"Armor": BERSERK_ARMOR, "MagicArmor": BERSERK_ARMOR, "Power": power})

static func hastened(duration : int) -> StatusStatModifier :
	return _stat_status("Hastened", duration, false, {"Speed": HASTENED_SPEED})

static func hidden(duration : int) -> StatusStatModifier :
	return _stat_status("Hidden", duration, false, {"DodgeChance": HIDDEN_DODGE})

static func bound(duration : int) -> StatusStatModifier :
	return _stat_status("Bound", duration, true, {"Speed": BOUND_SPEED})

static func weakened(duration : int) -> StatusStatModifier :
	return _stat_status("Weakened", duration, true, {"Power": WEAKENED_POWER, "MagicPower": WEAKENED_POWER})

static func sundered(duration : int) -> StatusStatModifier :
	return _stat_status("Sundered", duration, true, {"Armor": SUNDERED_ARMOR, "MagicArmor": SUNDERED_ARMOR})

static func stumbling(duration : int) -> StatusStatModifier :
	return _stat_status("Stumbling", duration, true, {"DodgeChance": STUMBLING_DODGE})
