extends Node2D

onready var IP_text = get_node("Margin/Center1/Vbox1/vbox2/center2/vbox3/IP") 
onready var invalidIP = get_node("Margin/Center1/Vbox1/vbox2/center2/vbox3/invalidIP")

onready var connecting = get_node("Connecting")
onready var connect_text = get_node("Connecting/connect_text")

const ConnectingTextArray = ["Waiting for players...", "Connecting to server..."]

signal send_connecting_signal

func _ready():
	IP_text.text = "IP: " + str(IP.get_local_addresses()[5]) #show players local ip address
	get_tree().connect("connected_to_server", self, "connected")
	#print(IP.get_local_addresses().size())

func _on_create_server_pressed(): #host
	Server.create_server_and_host() #create server
	emit_signal("send_connecting_signal", true) #sends signal to make connecting screen appear and if true, shows the first text in the array for 'connect text'


func _on_join_server_pressed():
	if IP_text.text.is_valid_ip_address():
		Server.join_server_as_client(IP_text.text)
		emit_signal("send_connecting_signal", false) #sends signal to make connecting screen update 
	else: 
		invalidIP.show()
		
func send_connecting_signal(host): #host is a true or false parameter
	connecting.show()
	if host:
		connect_text.text = ConnectingTextArray[0]
	elif host == false:
		connect_text.text = ConnectingTextArray[1]
