extends Node2D

var position_1 = Vector2()
var position_2 = Vector2()

func _ready():
	for children in get_parent().get_children():
		print(children)
	
	Server.rpc_id(1, "send_current_scene_data", self.name)
	
	print("Multiplayer mode is set to " + str(GlobalSingleton.multiplayer_mode))
	if GlobalSingleton.multiplayer_mode == true:
		position_1 = $Player.position
		position_2 = position_1
		position_2.x = position_2.x + 20
		$Player.queue_free()
		Server.setup_level() #creates the players
		get_node(str(Server.ids_of_lobbies_and_players[Server.clients_current_lobby_id][0])).position = position_1 #host player
		get_node(str(Server.ids_of_lobbies_and_players[Server.clients_current_lobby_id][1])).position = position_2 #nonhost player
		
	$stage_2_tilemap.visible = false
	$stage_2_tilemap.set_collision_mask_bit(10, false)
	$"moving platform".visible = false
	get_node("moving platform/CollisionShape2D").disabled = true
	
func stage_2_change_positions():
	$skeleton_wizard.position.x = 444
	$skeleton_wizard.position.y = -317
	get_node("skeleton_wizard/AnimationPlayer").play("appears")
	get_node("skeleton_wizard/skeleton_health_bar").visible = true
	
	$stage_2_tilemap.visible = true
	$"moving platform".visible = true
	get_node("moving platform/CollisionShape2D").disabled = false

func save_nodes_details():
	#print(get_tree().get_current_scene())
	var nodeData: Dictionary = {
		"filename" : get_filename(), #name of node
		"parent" : get_parent().get_path(), #gets the current level at the moment of save
		"name" : name,
		"script" : get_script().get_path()
		}
	return nodeData


