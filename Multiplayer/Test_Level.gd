extends Node2D

func _ready():
	GlobalSingleton.bow_founded = ["player_bow"]
#	get_tree().connect("network_peer_connected", self, "_player_connected") #clients only
	
#func _player_connected(player_id):
#	print("Player " + player_id + " has connected")
#	#_instance_player(player_id)
	
#func _instance_player(player_id):
#	var player_instance = preload("res://Player.tscn").instance()
#	player_instance.set_network_master(player_id)
#	var network_id = get_tree().get_network_unique_id()
#	player_instance.get_node("multiplayer_id").text = str(player_id)
#	player_instance.get_node("network_id").text = str(network_id)
#	player_instance.name = str(player_id)
#
#	randomize()
#	var spawn_location = Vector2()
#	spawn_location.x = rand_range(-30, 60)
#	spawn_location.y = rand_range(-10, -20)
#	add_child(player_instance)
#	player_instance.position = spawn_location
#
#func _physics_process(delta):
#	if Input.is_action_just_pressed("h"):
#		create_player(Server.net_id) #creates individual controlled player
	
	
