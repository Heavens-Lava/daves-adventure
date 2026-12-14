extends Node

##state processing gets data from the player state collection dictionary
##sends data every frame of the world state
#var world_state
#var player = preload("res://Player.tscn")
#var p1
#
#func _ready():
#	p1 = player.instance()
#func _physics_process(delta):
#	if not Server.player_state_collection.empty(): #if not empty
#		world_state = Server.player_state_collection.duplicate(true) #if true, duplicate a deep copy which copies the nested dictionaries within dictionaries
#		for player in world_state.keys(): #erase timestamp for the players in world state 
#			world_state[player].erase("T") #defining a new timestamp for world_state
#
#		world_state["T"] = OS.get_system_time_msecs()
#
#		p1.SendWorldState(world_state)
#
#
#
