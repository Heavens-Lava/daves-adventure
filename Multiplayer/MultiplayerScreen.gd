extends Node2D

onready var connecting = get_node("Connecting")
onready var connect_text = get_node("Connecting/connect_text")
const ConnectingTextArray = ["Waiting for other players to join...", "Connecting to server..."]
signal send_connecting_signal

onready var lobbylist = get_node("PopupPanel/Panel/ScrollContainer/lobbylist")
var client = NetworkedMultiplayerENet.new()
var lobby_size
var lobby = load("res://Multiplayer/WaitingLobby.tscn").instance()

onready var code_entered = get_node("Margin/Center1/Vbox1/vbox2/center2/vbox3/lobby_code")

func _ready():
	$Connecting/AnimationPlayer.play("ScreenChange")
	GlobalSingleton.multiplayer_mode = true #make sure to turn to false when exiting and returning back
	get_tree().connect("connected_to_server", self, "connected") #starts the game
	emit_signal("send_connecting_signal", false) #sends signal to make connecting screen update 
	#players join as a client
	Server.join_server_as_client()
	get_tree().set_network_peer(client)
	
	lobby_size = Server.lobbies_scene.size() #defaults to 0 

func connected():
		$Label.text = str(Server.local_id)
		connecting.hide()

func _physics_process(delta):
	if Server.lobbies_scene.size() > lobby_size: 
		lobby = load("res://Multiplayer/WaitingLobby.tscn").instance() #load new instance
		lobby_size = Server.lobbies_scene.size()
	
	if Server.lobby_id > 0:
			Server.signal_main_server_to_update_all_clients() #update all clients 
			
	if Server.successfully_connected_to_lobby == true:
		join_lobby()
			
func _on_create_game_pressed():
		Server.is_lobby_host = true
		create_lobby()
	
func create_lobby():
	Server.set_local_ids_and_all_peer_ids()
	Server.lobby_code = Server.generate_game_code() #check if same code is already created, rare but possible, still need to code
	#update and add to each variable
	Server.code_array.append(Server.lobby_code)
	Server.lobby_id_list.append(Server.lobby_id)
	Server.lobbies_scene.append(lobby) #lobbies.size will be +1 now, (2) after first lobby created
	
	#creates the 2d array here
	Server.ids_of_lobbies_and_players.append([]) #add a new empty array(current lobby) to the end of the array
	Server.ids_of_lobbies_and_players[Server.lobby_id].resize(2) #makes the new array allow for 2 variables (multidimensional)
	Server.ids_of_lobbies_and_players[Server.lobby_id][0] = Server.local_id #places host id as the first value in the of the 2nd array
	print(Server.ids_of_lobbies_and_players[Server.lobby_id][0])
	#update clients lobby id before incrementing lobby_id
	Server.clients_current_lobby_id = Server.lobby_id
	Server.lobby_id += 1 #this variable is updated, for when a new lobby is created, it will have an id of +1
	update_lobby_info()	
	join_lobby()

func update_lobby_info():
	Server.send_lobby_info_to_server(Server.lobby_id, Server.lobbies_scene, Server.code_array, Server.ids_of_lobbies_and_players, Server.lobby_id_list)
		
func _on_join_game_pressed():
	Server.is_lobby_host = false
	var client_code_entered = code_entered.text
	print(str(client_code_entered) + " is code entered, sent to server")
	Server.send_code_to_server(client_code_entered) #will return a error code or 'Server.successfully_connected_to_lobby = true', which in process is checking to then send to lobby
	#$PopupPanel.popup()
	#request_lobby_match_list()
	
func join_lobby():
	get_tree().change_scene("res://Multiplayer/WaitingLobby.tscn")
	
func request_lobby_match_list():
	print(str(Server.code_array.size()) + " is how many server there are")
	for lobbies in Server.code_array:
		var current_lobby_number = 0
		
		var lobby_name = Server.lobby_id_list[current_lobby_number]
		var lobby_host = Server.lobby_id_and_player_id[current_lobby_number][0]
		
		var lobby_button = Button.new()
		lobby_button.set_text("lobby id: [" + str(lobby_name) + "] - host: [ " + str(lobby_host) + " ]")
		lobby_button.set_size(Vector2(800, 50))
		lobby_button.set_name("lobby_button" + str(current_lobby_number))
		#lobby_button.connect("pressed", self, "join_lobby", lobby_name) #have lobby code as another parameter
		
		lobbylist.add_child(lobby_button)
		current_lobby_number += 1

func send_connecting_signal(host): #host is a true or false parameter
	connecting.show()
	if host:
		connect_text.text = ConnectingTextArray[0]
	elif host == false:
		connect_text.text = ConnectingTextArray[1]

func _on_lobby_code_text_changed(new_text): #capitalize all letters
	code_entered.text = code_entered.text.to_upper() 
	code_entered.caret_position = code_entered.text.length() 
