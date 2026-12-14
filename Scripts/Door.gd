extends Area2D

export(PackedScene) var target_scene #each target scene can be used independently in different levels in inspector tab of door

func _input(event):
	if event.is_action_pressed("jump") and GlobalSingleton.key_founded == ["Key"] and GlobalSingleton.in_door_zone == true:
		if !target_scene: # is null
			print("no scene in this door")
			#toggle_animation()
		print("door requirements filled")
		$AnimationPlayer.play("open") #animationplayer has next_level function 
		
func next_level():
	GameSave.level_loaded = false
	var scene = target_scene.instance()
	print(int(scene.name))
	if int(scene.name) > GameSave.levels_unlocked:
		GameSave.levels_unlocked += 1
		print("new level unlocked! " + scene.name)
		GameSave.save_levels_unlocked()
		
	var ERR = get_tree().change_scene_to(target_scene)
	GlobalSingleton.key_founded = [] #allows you to get the key again in new levels
	print("next level func passed")
	print(GlobalSingleton.multiplayer_mode)
	if GlobalSingleton.multiplayer_mode == true:
		rpc_unreliable_id(0, "All_players_go_to_next_level")
		print("sent all players to next level, door.gd L26")
	if ERR != OK:
		print("something failed in this door scene")
		
func _on_Door_body_entered(body): #random entities turn in_door_zone to true. this will reset it to false
	if body.has_method("player_damaged"):
		print("body has entered door zone, within body entered func")
		GlobalSingleton.in_door_zone = true
		print("in_door_zone set to " + str(GlobalSingleton.in_door_zone))
		
func set_in_door_zone_false():
	GlobalSingleton.in_door_zone = false
	print("in_door_zone set to " + str(GlobalSingleton.in_door_zone))
	
func _on_Door_body_exited(body):
	set_in_door_zone_false()

remote func All_players_go_to_next_level():
	get_tree().change_scene_to(target_scene)
