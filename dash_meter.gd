extends Node2D

var dash_stamina #this number retrieves data from player dash_meter_fuel which returns ranges from 0 - 100

var antialiase = true
var current_angle = -1.6 # this number changes current length
#these angles changes the meters start and end length to make a circle
var end_angle = -1.6 #min
var start_angle = 4.7 #max

var connect_signal_to_player_when_player_scene_is_ready = false 
var is_signal_connected = false
	
var player_node

func handle_player_fuel(value): #this signal is being sent every frame, from player.gd to this script from dash_input()
	dash_stamina = value #player_fuel signal returns dash_meter_fuel from dash_input() from player.gd

func _process(delta):
	if GlobalSingleton.scene_changed == true or GlobalSingleton.is_player_loaded == true:
		is_signal_connected = false
		
		
	if get_tree().current_scene.name != "MainTitleScreen"\
	or get_tree().get_current_scene().get_name() != "IntroTransitionScreen" \
	or get_tree().get_current_scene().get_name() != "MultiplayerScreen" \
	or get_tree().get_current_scene().get_name() != "GameModeSelectScreen" \
	 or get_tree().current_scene.name != "LevelSelectScreen":
		connect_signal_to_player_when_player_scene_is_ready = true
	
	if connect_signal_to_player_when_player_scene_is_ready == true and is_signal_connected == false: #the 2nd parameter is used to connect the signal once and it runs and detects all signals from player
		if GlobalSingleton.is_player_loaded == true: #set to true in game_save
			player_node = get_tree().current_scene.get_child(GlobalSingleton.player_child_index) #use the loaded player's name	
			GlobalSingleton.is_player_loaded = false
		elif GlobalSingleton.is_player_loaded == false:
			player_node = get_tree().get_root().find_node("Player", true, false)
		
		if player_node != null: #runs every frame to connect the signal
			#print(str(player_node.name) + " is being connected")
			player_node.connect("player_fuel", self, "handle_player_fuel") #signals dont need to be connected more than once, usually in _ready()
			is_signal_connected = true
			

	if dash_stamina != null:
		if dash_stamina <= 35:
			modulate = Color(1,0,0,.80)
		elif dash_stamina > 35 and dash_stamina < 60:
			modulate = Color(.90,.50,0,.80)
		elif dash_stamina >= 60:
			modulate = Color(1,1,1,.80)
			
		update() #updates draw() on screen
		var value = ((end_angle * -1) + start_angle) / 100
		current_angle = start_angle - (dash_stamina * value)
	
func _draw(): #called once when script is ready, then recalled every frame when update() is called in _process()
	#draw_arc(center: Vector2, radius: float, start_angle: float, end_angle: float, point_count: int, color: Color, width: float = 1.0, antialiased: bool = false)
	#(Vector2(0,0), 40, start_angle, current_angle, 800, Color('#71e958'), 37, true)
	draw_dash_meter(Vector2(0,0), 20, start_angle, current_angle, 800, Color('#71e958'), 20, antialiase)
	
func draw_dash_meter(pos, circle_size, start, current_angle, circle_corners, color, width, boolean):
	draw_arc(pos, circle_size, start, end_angle, circle_corners, Color(0,0,0,0.5), width, boolean) #background arc, black color
	draw_arc(pos, circle_size, start, current_angle, circle_corners, color, width, boolean) #foreground arc, green color
	
