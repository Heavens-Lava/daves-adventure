extends CanvasLayer
onready var game_saved = get_node("options_menu/Middleboxes/Save_Game/game_saved")
onready var error_label = get_node("options_menu/Middleboxes/Load_Game/error_label")

onready var Save_game_button = get_node("options_menu/Middleboxes/Save_Game")
onready var button_locked_label = get_node("options_menu/Middleboxes/Save_Game/Button_locked")
func _ready():
	set_visible(false) #set all pause menu options to invisible on start
	game_saved.visible = false
	error_label.visible = false
	
func _physics_process(_delta):
	if get_tree().current_scene.name == "Level 5" or get_tree().current_scene.name == "Level 10":
		Save_game_button.disabled = true
		button_locked_label.visible = true
	elif get_tree().current_scene.name != "Level 5" or get_tree().current_scene.name != "Level 10":
		Save_game_button.disabled = false
		button_locked_label.visible = false
	
	if get_tree().paused == false: #set labels off if paused menu is closed
		game_saved.visible = false
		error_label.visible = false
		
func _input(event):
	if get_tree().get_current_scene() != null:
		if get_tree().get_current_scene().get_name() != "MainTitleScreen":
			if event.is_action_pressed("ui_cancel"): #press escape
				$soundPause.play()
				print(str(get_tree().get_current_scene().get_name()) + " L11 pause_menu.gd") #gets level name
				#print(get_tree().paused) #when unpaused, gives a "true" return
				set_visible(!get_tree().paused) #if false, and paused, will make pause buttons visible
				get_tree().paused = !get_tree().paused #unpaused 
				
func set_visible(is_visible):
	for node in get_children():
		if node != $soundPause and node != $soundSaved and node != $OptionsMenu:
			node.visible = is_visible
#Buttons pressed
func _on_Resume_game_pressed():
	get_tree().paused = false
	set_visible(false)
func _on_Back_to_main_menu_pressed():
	get_tree().change_scene("res://MainTitleScreen.tscn")
	get_tree().paused = false
	set_visible(false)
	GlobalSingleton.bow_founded = []
	GlobalSingleton.key_founded = []
func _on_Save_Game_pressed():
	GameSave.save_game()
	$soundSaved.play(0)
	game_saved.visible = true
func _on_Load_Game_pressed():
	var load_file = File.new() #check for existing file, and not crash if it doesnt with return
	if not load_file.file_exists("user://save_assets.save"): #if file doesnt exist
		print("error! we dont have a save file to load")
		error_label.visible = true
		return
	else:
		GameSave.load_game()
		get_tree().paused = false
		set_visible(false)
func _on_Restart_Level_pressed():
	var player = load("res://Player.tscn").instance()
	player.player_health = 100
	GlobalSingleton.key_founded = []
	print("----restarted scene to " + str(get_tree().current_scene.name) + "----")
	if get_tree().current_scene.name == "Level 1" or "Level 2":
		GlobalSingleton.bow_founded = []
	elif get_tree().current_scene.name != "Level 1" or "Level 2":
		GlobalSingleton.bow_founded = ["player_bow"]
	get_tree().paused = false
	set_visible(false)
	get_tree().change_scene("res://Level " + str(int(get_tree().current_scene.name)) + ".tscn")
	
func _on_Options_pressed():
	$OptionsMenu.popup()
