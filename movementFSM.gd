extends StateMachine #from 'StateMachine.gd' in 'state_manager.tscn'

onready var playertween = get_parent().get_node("Tween")
onready var player_animation

var turn_off_player_controls = false
func _ready(): 
	add_state("idle") #state dictionary will print it out in order
	add_state("walk")
	add_state("jump")
	add_state("fall")
	add_state("wall")
	add_state("dash")
	add_state("push")
	call_deferred("set_state", states.idle)
func _state_logic(delta): #what happens during state, after entering the state
	if GlobalSingleton.multiplayer_mode == true:
		if get_parent().is_network_master() == true:
			handle_state_logic()
	elif GlobalSingleton.multiplayer_mode == false:
		handle_state_logic()
		
		#elif get_parent().is_network_master() == false:
			#player.position = player.puppet_position

			#player_movement.x = player.puppet_velocity.x
			#player_movement.y = player.puppet_velocity.y

		#if !playertween.is_active():
			#player_movement = player.move_and_slide(player.puppet_velocity, Vector2.UP)
			
func handle_state_logic():
			player.handle_box_mechanics() #allows player to push box
			if GlobalSingleton.turn_off_player_controls == false:
				player.handle_move_input()
			elif GlobalSingleton.turn_off_player_controls == true:
				state = states.idle
			if state == states.wall:
				player.slow_gravity_on_wall()
				if player.TimeBeforeJumping.is_stopped():
					if Input.is_action_pressed("jump"):
						player.wall_jump()
						set_state(states.jump)
						
func _get_transition(_delta):
	match state:
		states.idle:
			if !player.is_on_floor(): #if in air
				if get_parent().player_movement.y < 0:
					return states.jump #jump if upwards
				elif get_parent().player_movement.y > 0:
					return states.fall #fall if downwards
			elif get_parent().player_movement.x != 0: #else if on ground and moving
				return states.walk #walk
		states.walk:
			if player.is_near_box():
				return states.push
			if Input.is_action_just_released("shoot_bow"): #used to reenter walk 
				return states.walk
			if !player.is_on_floor(): #if in air
				if get_parent().player_movement.y < 0:
					return states.jump #jump if upwards
				elif get_parent().player_movement.y > 0:
					return states.fall #fall if downwards
			elif get_parent().player_movement.x == 0: #else if on ground not moving
				return states.idle #idle
		states.jump:
			if player.is_near_wall() and player.WallSlideCooldown.is_stopped():
				return states.wall
			if player.is_on_floor():
				return states.idle
			elif get_parent().player_movement.y > 0: #falling
				return states.fall
		states.fall:
			if player.is_near_wall() and player.WallSlideCooldown.is_stopped():
				return states.wall
			if player.is_on_floor():
				return states.idle
			elif get_parent().player_movement.y < 0: #falling
				return states.jump
		states.wall:
			if player.is_on_floor():
				return states.idle
			elif player.is_near_wall() == false:
				return states.fall
		states.push:
			if player.is_near_box() == false:
				return states.idle
	return null		
				
func _enter_state(new_state, _old_state): #what happens when entering a new state, used for applying animations, like a _ready() function
	match new_state:
		states.idle:
			if player.ActionAnimation.current_animation == "shoot": #finish shoot animation before changing to idle
				yield(player.ActionAnimation, "animation_finished")
				player.PlayerAnimation.play("idle")
				player_animation = player.PlayerAnimation.current_animation
			elif player.ActionAnimation.current_animation != "shoot":#else idle
				player.PlayerAnimation.play("idle")
				player_animation = player.PlayerAnimation.current_animation
		states.walk:
			if player.ActionAnimation.current_animation == "shoot":
				yield(player.ActionAnimation, "animation_finished")
				player.ActionAnimation.stop()
				player.PlayerAnimation.play("walking")
				player_animation = player.PlayerAnimation.current_animation
			elif player.ActionAnimation.current_animation != "shoot":
				player.PlayerAnimation.play("walking")
				player_animation = player.PlayerAnimation.current_animation
		states.wall:
				player.TimeBeforeJumping.start()
				player.PlayerAnimation.play("wall_jump")
				player_animation = player.PlayerAnimation.current_animation
		states.fall:
			if player.ActionAnimation.current_animation == "shoot": #finish shoot animation before changing to idle
				yield(player.ActionAnimation, "animation_finished")
				player.PlayerAnimation.play("walking")
				player_animation = player.PlayerAnimation.current_animation
			elif player.ActionAnimation.current_animation != "shoot":#else idle
				player.PlayerAnimation.play("walking")
				player_animation = player.PlayerAnimation.current_animation
		states.push:
			player.PlayerAnimation.play("push")
			player_animation = player.PlayerAnimation.current_animation
func _exit_state(old_state, new_state):	#what happens right before exiting current state
	match old_state:
		#states.fall:
			#player.WallSlideCooldown.start()
		states.wall:
			player.WallSlideCooldown.start()


