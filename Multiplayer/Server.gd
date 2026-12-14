extends Node
#rpc methods can only be called from here or by using Server.rpc() in other scripts
#this is the client side that connects to the main server on the Server project
const TESTING_IP = "127.0.0.1" #testing ip
const SERVER_PORT = 25565 #change from 25565 for .40, 25566 for .41, change on both client project and server project
const MAX_CLIENTS = 10
const OFFLINE_TESTING = false
var ip_to_use = null

#var ip = "192.168.x.x" # LAN address
const SERVER_IP = "127.0.0.1" # set to your own server address to play online
#var SERVER_IP = "192.168.x.x" # LAN address

var is_lobby_host #if false host id will be stored in other clients_id, if true, retrieve other client id when the player joins
var local_id = null #current player in control of client
var peer_ids = []	#all peers to the local client, dont use to call peer, use ids_of_lobbies_and_players to get lobby_id, then the player_id
var other_peer_id #other players id in the same lobby as current client

var property_owner
var property_connected = false
signal property_data_received(movement, position, spriteflipped, health)
signal player_data_successfully_received #signal when client recieves player data from server project
var p_p #player puppet properties
var p_v
var p_a
var p_s
var p_h

var clients_current_lobby_id #current clients lobby id, used to represent the lobby the client is in
var lobby_id = 0 #first lobby id starts at 0, used to create new lobbies, not used to represent current clients lobby id
var lobby_id_list = []

var successfully_connected_to_lobby = false #sent by main server to client trying to join a lobby. if true, client can join lobby
var lobby_code #current players lobby code
var code_array = [] #array that stores lobby_code with the index of the lobby id 

var lobbies_scene = [] #array that stores lobby scenes
var ids_of_lobbies_and_players = []

func _ready():
	print(OS.get_name())

	get_tree().connect("connected_to_server", self, "_connected_to_server")
	get_tree().connect("server_disconnected", self, "_server_disconnected")
	get_tree().connect("connection_failed", self, "_connection_failed")
	get_tree().connect("network_peer_connected", self, "_other_player_connected") #this gives a id parameter
	get_tree().connect("network_peer_disconnected", self, "_player_disconnected")
##########################################
func _connected_to_server() -> void:
	print("successfully connected to the server, 'Server' Script on client, " + str(get_tree().get_network_unique_id()) + " is connected players id")
	local_id = get_tree().get_network_unique_id()
func _server_disconnected() -> void:
	print("disconnected from the server")
	reset_network_connection()
func _connection_failed() -> void:
	print("Connection to server failed")
	reset_network_connection()
func _other_player_connected(player_id): #when 'network_peer_connected' is signaled, player_id is returned as a parameter
	print("Other player connected, player id: " + str(player_id))
func _player_disconnected(player_id):
	print("Player " + player_id + " has disconnected")
	Remove_Player(player_id)
##################################################################################
func reset_network_connection():
	if get_tree().has_network_peer():
		get_tree().network_peer = null
	#redirect player back to main title screen here		
		
func set_local_ids_and_all_peer_ids(): #gets the unique network id of the current game instance and all other instances connected
	local_id = get_tree().get_network_unique_id() #gets id of host
	peer_ids = get_tree().get_network_connected_peers() #gets all the other ids of other players other than the host
		
func join_server_as_client(): #join server with client player typing in host ip address, stored in IP_Address.text
	if OFFLINE_TESTING == true:
		ip_to_use = TESTING_IP
	elif OFFLINE_TESTING == false:
		ip_to_use = SERVER_IP
		
	var client = NetworkedMultiplayerENet.new()
	client.create_client(ip_to_use, SERVER_PORT) #create a client to the server connecting to hosts ip address
	get_tree().set_network_peer(client)

func setup_level():
	if GlobalSingleton.multiplayer_mode == true:
		set_local_ids_and_all_peer_ids() #this must be called before create all players
		create_all_players()
			
func create_all_players(): #create peers players first, then local player so camera can be set to that player
	for player_id in peer_ids:
		if player_id != 1:
			create_player(player_id) #creates other player(s) from other clients
			
	if local_id != 1:
		create_player(local_id) #creates local player of client to be in control of a player
	print("local client in control of this " + str(local_id) + " id")
		
func create_player(player_id):
	randomize()
	var spawn_location = Vector2()
	var unique_player = preload("res://Player.tscn").instance()
	unique_player.set_network_master(player_id)
	unique_player.get_node("multiplayer_id").text = str(player_id) #this is a player_id
	spawn_location.x = rand_range(-30, 60)
	spawn_location.y = rand_range(-10, -20)
	unique_player.name = str(player_id)
	
	get_tree().current_scene.add_child(unique_player)
	unique_player.position = spawn_location
	print(str(name) + " has been created")
	
func Remove_Player(player_id):
	if has_node(str(player_id)):
		get_node(str(player_id)).queue_free()
	
func generate_game_code():
	var rngNumber = RandomNumberGenerator.new()
	rngNumber.randomize()
	var	length = 4
	var result = ''
	for current_length in range(length):
		var ascii = rngNumber.randi_range(0, 25) +65
		result += '%c' % ascii
	return result
	
##############rpc functions################################################################
###########################################################################################

func signal_main_server_to_update_all_clients(): #called from multiplayer.gd L33 everyframe
	Server.rpc_unreliable_id(1, "update_all_clients_when_first_connecting")

remote func update_clients_that_just_connect(lobby_id_sent_from_server, lobbies_scene_array_from_server, code_array_from_server, ids_of_lobbies_and_players_from_server, lobby_id_list_from_server): #sent from server
	lobby_id = lobby_id_sent_from_server
	lobbies_scene = lobbies_scene_array_from_server
	code_array = code_array_from_server
	ids_of_lobbies_and_players = ids_of_lobbies_and_players_from_server
	lobby_id_list = lobby_id_list_from_server
	
###########################################################################################
###########################################################################################
#when new lobby is created, update lobby ids and send them to server		
func send_lobby_info_to_server(lobby_id, lobbies_array, code_array, lids_of_lobbies_and_players, lobby_id_list):
	Server.rpc_id(1, "send_local_client_lobby_info_to_server", lobby_id, lobbies_array, code_array, ids_of_lobbies_and_players, lobby_id_list)

remote func send_lobby_id_back_to_all_clients(lobby_id_from_server, lobbies_scene_array_from_server, code_array_from_server, ids_of_lobbies_and_players_from_server, lobby_list_id_from_server): #sent from server
	lobby_id = lobby_id_from_server
	lobbies_scene = lobbies_scene_array_from_server
	code_array = code_array_from_server
	ids_of_lobbies_and_players = ids_of_lobbies_and_players_from_server
	lobby_id_list = lobby_list_id_from_server
	print("clients code array was updated to all clients from server " + str(code_array))
		
###########################################################################################
###########################################################################################

func send_code_to_server(client_code_entered):
	rpc_id(1, "receive_and_send_code_back_to_client", client_code_entered)
	
#this function is sent from the server to the player that joins the lobby
remote func local_client_receives_ok_to_join(ids_of_lobbies_and_players_sent_from_server, current_lobby_id_sent_from_server): #server approved of code entered, can now enter lobby with host
	print(str(clients_current_lobby_id) + " is local clients lobby id")
	successfully_connected_to_lobby = true
	ids_of_lobbies_and_players = ids_of_lobbies_and_players_sent_from_server
	clients_current_lobby_id = current_lobby_id_sent_from_server
	
#this function is sent from the server to the lobby host
remote func update_host_variables(ids_of_lobbies_and_players_sent_from_server, current_lobby_id_sent_from_server):
	ids_of_lobbies_and_players = ids_of_lobbies_and_players_sent_from_server
	clients_current_lobby_id = current_lobby_id_sent_from_server

remote func error_code_client_code_entered_didnt_match(boolean):
	if boolean == true:
		print("Server sent: code entered didnt match a lobby, please reenter")
		
###########################################################################################
###########################################################################################
#player_position_update	
func send_player_info_to_server(position, movement, animation, flipped_sprite, health):
	Server.rpc_unreliable_id(1, "send_local_client_player_info_to_server", position, movement, animation, flipped_sprite, health, other_peer_id)	
	
remote func send_back_to_all_clients_and_update(p_position, p_velocity, p_animation, p_spriteflipped, p_health):#sent from Servers 'Server Script' to clients 'Server Script'
		p_p = p_position
		p_v = p_velocity
		p_a = p_animation
		p_s = p_spriteflipped
		p_h = p_health
		emit_signal("player_data_successfully_received")
###########################################################################################
##########################################################################################
#host send properties to client
func send_properties_to_server(movement, position, spriteflipped, health, properties_owner):
	rpc_unreliable_id(1, "server_receive_properties", movement, position, spriteflipped, health, properties_owner, clients_current_lobby_id, other_peer_id)

remote func client_receives_properties(movement, position, spriteflipped, health, properties_owner): #other player (nonhost)
	property_connected = false
	property_owner = properties_owner
	emit_signal("property_data_received", movement, position, spriteflipped, health)
