extends Button

export(PackedScene) var previous_scene

func _on_BackButton_pressed():
	if get_tree().current_scene.name == "MultiplayerScreen":
		GlobalSingleton.multiplayer_mode = false
		get_tree().change_scene_to(previous_scene)
	elif get_parent().name == "OptionsMenu":
		GameSave.save_options_data() #save the current options in memory	
		get_parent().hide()
	else:
		get_tree().change_scene_to(previous_scene)
