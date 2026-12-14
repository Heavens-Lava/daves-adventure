extends Node2D

var players_added_to_current_scene = 0

func _ready():
	if Server.is_lobby_host:
		$Lobby_code.text = ("Share this code with your friend: ")
		$code.text = str(Server.code_array[Server.clients_current_lobby_id])
	else:
		$Lobby_code.text = ""
		$code.text = ""
	$AnimationPlayer.play("ScreenChange")
	Server.rpc_id(1, "send_current_scene_data", self.name)
	print(str(Server.clients_current_lobby_id) + " is your lobby id")
func _physics_process(delta):
	$HBoxContainer/player1name.text = str(Server.ids_of_lobbies_and_players[Server.clients_current_lobby_id][0]) 
	if Server.ids_of_lobbies_and_players[Server.clients_current_lobby_id].size() > 1 and Server.ids_of_lobbies_and_players[Server.clients_current_lobby_id][1] != null:
		$Lobby_code.hide()
		$code.hide()
		set_other_peer_id()
		$HBoxContainer/player2name.text = str(Server.ids_of_lobbies_and_players[Server.clients_current_lobby_id][1])
		$Big_Label.text = "Press Start when both players are ready"
		$HBoxContainer/start_button.show()
		
func set_other_peer_id():
	if Server.is_lobby_host == true:
		Server.other_peer_id = Server.ids_of_lobbies_and_players[Server.clients_current_lobby_id][1]
	elif Server.is_lobby_host == false:
		Server.other_peer_id = Server.ids_of_lobbies_and_players[Server.clients_current_lobby_id][0]

func _on_start_button_pressed():
	rpc_id(Server.other_peer_id, "begin_game") #tell other player in lobby to begin game
	begin_game() #tell self to begin game
	
remote func begin_game():
	get_tree().change_scene("res://MainTitleScreen.tscn")
