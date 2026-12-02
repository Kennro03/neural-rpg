extends RefCounted
class_name SkillTargeting

enum Mode { SELF, ALLY, ALL_ALLIES, ENEMY, ALL_ENEMIES }

static func is_single_target(mode : Mode) -> bool :
	return mode == Mode.SELF or mode == Mode.ALLY or mode == Mode.ENEMY

static func targets_enemies(mode : Mode) -> bool :
	return mode == Mode.ENEMY or mode == Mode.ALL_ENEMIES

# Every living unit this mode can reach from user's point of view, in encounter order.
static func get_candidates(mode : Mode, user : Unit, units : Array[Unit], respect_aggro : bool = true) -> Array[Unit] :
	var candidates : Array[Unit] = []
	if mode == Mode.SELF :
		if !user.is_dead :
			candidates.append(user)
		return candidates
	var want_enemies : bool = targets_enemies(mode)
	for u in units :
		if u.is_dead :
			continue
		if user.is_ally_of(u) != want_enemies :
			candidates.append(u)
	if mode == Mode.ENEMY and respect_aggro :
		var aggro_holders : Array[Unit] = []
		for u in candidates :
			if u.has_aggro() :
				aggro_holders.append(u)
		if !aggro_holders.is_empty() :
			return aggro_holders
	return candidates
