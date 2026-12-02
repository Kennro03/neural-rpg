extends Resource
class_name AdventurerClass

@export var class_title : String = ""

@export_group("Default Stats")
@export var max_health : float = 20.0
@export var max_energy : float = 10.0
@export var energy_regen : float = 1.0
@export var armor : float = 0.0
@export var magic_armor : float = 0.0
@export var power : float = 0.0
@export var magic_power : float = 0.0
@export var speed : float = 3.0
@export var dodge_chance : float = 0.0

@export_group("Skills")
@export var class_Actions : Array[Action] = [] # Wait is built into every unit, do not add it here

func create_adventurer(adventurer_name : String) -> Adventurer :
	var adventurer := Adventurer.new()
	adventurer.Name = adventurer_name
	adventurer.adventurer_class = self
	adventurer.set_stats(max_health, max_energy, energy_regen, armor, magic_armor, power, magic_power, speed, dodge_chance)
	return adventurer
