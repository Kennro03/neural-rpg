extends RefCounted
class_name ActionChoice

var action : Action
var action_index : int # slot in user.get_actions()
var target : Unit # null for area actions, which hit every candidate
var target_index : int # target's encounter_index, -1 for area actions
var resolved_targets : Array[Unit] = [] # every unit the action was applied to, filled once it is played
var user : Unit # filled once it is played
var turn_order : int = -1 # 0 for the round's first action, filled once it is played

func _init(_action : Action, _action_index : int, _target : Unit) :
	action = _action
	action_index = _action_index
	target = _target
	target_index = _target.encounter_index if _target != null else -1

func is_same_as(other : ActionChoice) -> bool :
	return other != null and action_index == other.action_index and target_index == other.target_index
