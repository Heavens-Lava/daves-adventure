extends CanvasLayer
var value = 0
var arrayofsiblings = []
var touchscreenbuttons = []
var buttonincrease = 0
var button_controls
#all buttons actions are in inspector
func _physics_process(_delta):
	check_current_scene()
	buttonincrease = 0 #reset to 0 after checking scene
	if GlobalSingleton.bow_founded == ["player_bow"]:
		$attack.visible = true
	else:
		$attack.visible = false
	
func check_current_scene():
	if get_tree().current_scene.name == "MainTitleScreen"\
	or get_tree().get_current_scene().get_name() == "IntroTransitionScreen" \
	or get_tree().get_current_scene().get_name() == "MultiplayerScreen" \
	or get_tree().get_current_scene().get_name() == "GameModeSelectScreen" \
	or get_tree().current_scene.name == "LevelSelectScreen"\
	or get_tree().get_current_scene().get_name() == "Credit_screen" \
	or get_tree().get_current_scene().get_name() == "Credit_screen2"\
	or get_tree().get_current_scene().get_name() == "WaitingLobby":
		
		for touchscreenbutton in get_children(): #loop 5 times
			var button = get_child(buttonincrease)
			button.visible = false
			buttonincrease += 1
			#print(str(button) + " " + str(buttonincrease) + "is set to " + str(button.visible))
	elif get_tree().current_scene.name != "MainTitleScreen"\
	or get_tree().get_current_scene().get_name() != "IntroTransitionScreen" \
	or get_tree().get_current_scene().get_name() != "MultiplayerScreen" \
	or get_tree().get_current_scene().get_name() != "GameModeSelectScreen" \
	 or get_tree().current_scene.name != "LevelSelectScreen" \
	or get_tree().get_current_scene().get_name() != "Credit_screen" \
	or get_tree().get_current_scene().get_name() != "Credit_screen2"\
	or get_tree().get_current_scene().get_name() == "WaitingLobby":
		for touchscreenbutton in get_children():
			if touchscreenbutton.name == "dash" or touchscreenbutton.name == "dash_meter":
				#print(str(touchscreenbutton.name) + " " + str(buttonincrease)) 
				if GlobalSingleton.dash_unlocked == true:
					var button = get_child(buttonincrease)
					button.visible = true
					#print(str(button) + " is set to " + str(button.visible))
					buttonincrease += 1
				elif GlobalSingleton.dash_unlocked == false:
					var button = get_child(buttonincrease)
					button.visible = false
					buttonincrease += 1
			elif touchscreenbutton.name != "dash" or "dash_meter": #for all other buttons
				var button = get_child(buttonincrease)
				button.visible = true
				#print(str(button) + " is set to " + str(button.visible))
				buttonincrease += 1

#func turn_visibilty_off_if_on_MainScreen():
	#for children in get_parent().get_parent().get_children():
		#var siblings = children
		#print(siblings.name)
		#arrayofsiblings.insert(value, siblings)
		#print(str(arrayofsiblings[value]) + "is sibling " + str(value))
		#value += 1
		#if siblings.name == "MainTitleScreen":
			#for touchscreenbutton in get_children(): #loop 5 times
				#var button = get_child(buttonincrease)
				#button.visible = false
				#print(str(button) + "is set to " + str(button.visible))
				#buttonincrease += 1
		#elif siblings.name != "MainTitleScreen":
				#var button = get_child(buttonincrease)
				#button.visible = true
				#print(str(button) + " is set to " + str(button.visible))


