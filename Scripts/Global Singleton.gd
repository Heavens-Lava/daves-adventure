extends Area2D
#this is Menus script, menu is considered level 0 so level 1 will be the project start until we script in a change for menu to go to
# level 1 scene so that scene changing methods wont be messed up, i.e. in player script scene methods

#music variables
#autosave variables
#####################
var multiplayer_mode = false

#player unlocks
var dash_unlocked = false
var bow_founded = []
var key_founded = []

#var player_health = 100
var arrow_damage = 30
var death_counter = 0
var in_door_zone = false 

var arrow_instance
var fireball_instance
var fireball_instance_alive = true
var arrow_instance_alive = true

#records position on ground
var last_position_on_ground 
var last_player_speed_on_ground 

var root
var new_scene
var current_scene 
var scene_changed = false

var spawn_direction_from_skeleton

#used in enemy_knight.gd and bat fairy.gd
var new_summoned_bat_1 
var new_summoned_bat_2
var bats_dead = 0

#used by scenes(levels) that turn off controls to the player
var turn_off_player_controls = false 

var is_player_loaded = false #used by dash_meter
var player_child_index #used by dash_meter
var get_lever_gate_child_index #used by dash_meter

func _ready():
	root = get_tree().get_root()
	current_scene = root.get_child(root.get_child_count() -1) #last scene in remote scenes is current scene
	GlobalSingleton.set("enemies", 0)

func _physics_process(_delta):
	new_scene = root.get_child(root.get_child_count() -1)
	if new_scene != current_scene:
		scene_changed = true
		current_scene = new_scene
	elif new_scene == current_scene:
		scene_changed = false
		
		
	
	if Input.is_action_just_pressed("test"):			#placed in global script so even if key is queue free i can still print key
		print(GlobalSingleton.key_founded)
		if GlobalSingleton.key_founded == ["Key"]:
			print("we got key")
		else:
			print ("we got no key")

#func instance_node_at_location(node: Object, parent: Object, location: Vector2) -> Object:
#	var node_instance = instance_node(node, parent)
#	node_instance.global_position = location
#	return node_instance
#
#func instance_node(node: Object, parent: Object) -> Object:
#	var node_instance = node.instance()
#	parent.add_child(node_instance)
#	return node_instance
