extends Resource
class_name Unit

@export_group("Identity")
@export var Name : String
@export var Description : String

@export_group("Stats")
@export var Aggro : int
@export var MaxHealth : float
@export var Health : float
@export var MaxEnergy : float
@export var Energy : float
@export var Armor : float
@export var MagicArmor : float
@export var Power : float
@export var MagicPower : float
@export var Speed : float #dictates turn order once actions are selected
@export var DodgeChance : float
var is_dead : bool = false
var has_played : bool = false

@export_group("Status Effects")
@export var StatusEffects : Array[StatusEffect] #will take StatusEffect type once implemented

func dodge(rng : RandomNumberGenerator) -> bool :
	var hit_chance : float = clampf(1.0 * (1.0 - DodgeChance), 0.0, 1.0)
	var dodged : bool = rng.randf() >= hit_chance
	if dodged :
		print("%s dodged an attack !" % Name)
	return dodged

func process_attack(attack : Attack, attacker : Unit, rng : RandomNumberGenerator) :
	if dodge(rng) :
		return
	take_damage(attack.damage) # later: scale with attacker.Power, reduce by Armor

func take_damage(_damage) :
	Health = clampf(Health-_damage,0.0,MaxHealth)
	print("%s took %s damage !" % [Name,_damage])
	if Health <= 0.0 :
		print("%s went down !" % [Name])
		is_dead = true
	pass

func go_down() :
	print("%s fainted !" % Name)

func gain_status_effect(_status_effect) :
	# print the event
	pass

func tick_status_effects() :
	pass

func lose_status_effect(_status_effect) :
	# print the event
	pass

func clear_status_effect(_status_effect) :
	# print the event
	pass

func clear_status_effects() :
	for status in StatusEffects : 
		status.clear()
	pass


func get_usable_skills() -> Array:
	return []

func use_skill(_skill):
	print("%s used a skill !" % Name)
	pass
