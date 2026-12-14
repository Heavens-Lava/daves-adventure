extends Camera2D

var scene_transition_1 := Vector2(370, 66)
var scene_transition_2 := Vector2(444,-317)

var old_camera_position
func _ready():
	pass
func change_scene():
	if get_tree().current_scene.name == "Level 5":
		old_camera_position = global_position #store player camera position before changing cameras
		global_position = scene_transition_1
			
func to_scene_transition_2():
	global_position = scene_transition_2

func change_camera_back_to_player_camera():
	global_position = old_camera_position
	get_parent().get_node("Camera2D").current = true
	GlobalSingleton.turn_off_player_controls = false
