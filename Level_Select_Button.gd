extends Button

var level_path : String #set during for loop
var level_bow_is_unlocked = 2 
var level_dash_is_unlocked = 3

func _on_Level_Select_Button_pressed():
	if int(name) <= level_bow_is_unlocked: 
		GlobalSingleton.bow_founded = []
	elif int(name) > level_bow_is_unlocked:
		GlobalSingleton.bow_founded = ["player_bow"]
		
	if int(name) <= level_dash_is_unlocked:
		GlobalSingleton.dash_unlocked = false
	elif int(name) > level_dash_is_unlocked:
		GlobalSingleton.dash_unlocked = true	
		
	$soundClick.play()
	yield($soundClick,"finished")
	rpc("change_to_player_level")
	get_tree().change_scene(level_path)
	
remote func change_to_player_level():
	get_tree().change_scene(level_path)
	
