extends StateMachine


func _ready():
	
	add_state("none")
	add_state("shoot_bow")
	call_deferred("set_state", states.none)
func _state_logic(_delta):
	if state == states.shoot_bow:
		get_parent().player_movement.x = 0
func _get_transition(delta):
	
	#if get_parent().is_network_master():
	if GlobalSingleton.multiplayer_mode == false:
		match state:
			states.none:
				if GlobalSingleton.turn_off_player_controls == false:
					if Input.is_action_pressed("shoot_bow") and can_shoot_bow() and GlobalSingleton.bow_founded == ["player_bow"]:
						return states.shoot_bow
			states.shoot_bow:
				if !Input.is_action_pressed("shoot_bow") or !can_shoot_bow(): 
					return states.none
					
	elif GlobalSingleton.multiplayer_mode == true:
		if get_parent().is_network_master() == true:
			match state:
				states.none:
					if GlobalSingleton.turn_off_player_controls == false:
						if Input.is_action_pressed("shoot_bow") and can_shoot_bow() and GlobalSingleton.bow_founded == ["player_bow"]:
							return states.shoot_bow
				states.shoot_bow:
					if !Input.is_action_pressed("shoot_bow") or !can_shoot_bow(): 
						return states.none
	
	
func _enter_state(new_state, old_state):
	match new_state:
		states.none:
			player.PlayerAnimation.stop()
			player.ActionAnimation.stop()
			if player.movementFSM.state == 0:
				player.PlayerAnimation.play("idle")
				get_parent().get_node("movementFSM").player_animation = player.PlayerAnimation.current_animation
			elif player.movementFSM.state == 1:
				player.PlayerAnimation.play("walking")
				get_parent().get_node("movementFSM").player_animation = player.PlayerAnimation.current_animation
		states.shoot_bow:
			player.PlayerAnimation.stop()
			player.ActionAnimation.stop()
			player.ActionAnimation.play("shoot")
			get_parent().get_node("movementFSM").player_animation = player.ActionAnimation.current_animation
func can_shoot_bow() -> bool:
	var movement_states = player.movementFSM.states
	return ![movement_states.walk].has(player.movementFSM.states) #return true if player is not in walking state

