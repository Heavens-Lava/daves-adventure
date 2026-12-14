extends KinematicBody2D
class_name Player

const arrow = preload("res://arrow.tscn")
var ghost_scene = preload("res://DashGhost.tscn")

#setup variables to be called from within and from other scripts
onready var invincibility_timer = get_node("Timer")
onready var WallSlideCooldown = $WallSlideCoolDown
onready var TimeBeforeJumping = $TimeBeforeJumping
onready var PlayerAnimation = $AnimationMovement
onready var ActionAnimation = $AnimationAction
onready var SpriteAnimation = $AnimatedSprite
onready var movementFSM = $movementFSM
onready var actionFSM = $actionFSM
onready var soundfireballhurt = $soundfireballhurt
onready var PlayerHealthBar = $ProgressBar
onready var player_sprite = $AnimatedSprite
#handle multiplayer
puppet var puppet_position = Vector2()
puppet var puppet_velocity = Vector2()
puppet var puppet_animation
puppet var puppet_spriteflipped

var is_sprite_flipped = false
#handle movement variables
var player_movement = Vector2()
const player_movement_y = Vector2(0,-1)
const Gravity = 20 #default 20 without delta
const MAXFALLSPEED = 200
const MAXSPEED = 80
const movement_accel = 10
const JUMP_STRENGTH = 300
var player_direction = 1

var player_hurt = false
var player_health = 100

#handle Walljump properties
const WALLJUMP_MOVEMENT = Vector2(800, -320)

#handle movement on slopes
var snap_length: int = 2
var snap_direction: Vector2 = Vector2.DOWN
var snap_vector = snap_direction * snap_length
var floor_max_angle = deg2rad(70)

#handle dash properties
signal player_fuel(value)
var dash_meter_fuel = 100
var dash_energy = 7.5

var dash_direction #based off player_direction, but used as a Vector2()
var canDash = true #whether or not player can dash, set to false only when fuel is empty
var isDashing = false #while in dash

var timer_is_triggered = false #run once trigger event
var dash_meter_ready_to_be_reset = false #when not dashing, set to true to increase fuel
var DashResetTimer = 1.9 #time before fuel gets filled up

onready var sprite = $AnimatedSprite #instance ghost
####################################################################################
#handle push properties
var rigid_push: Vector2 = Vector2(250, 0) #push force to objects

#handle music
var music_started = false
var music_loop = false

func _ready():
	GameSave.load_options_data()
	#options menu camera setting
	$Camera2D.zoom = Vector2((GameSave.options_data.camera_zoom * .01), (GameSave.options_data.camera_zoom * .01))
	#options menu audio setting
	if GameSave.options_data.music_vol and GameSave.options_data.master_vol != null:
		AudioServer.set_bus_volume_db(0, GameSave.options_data.master_vol)
		AudioServer.set_bus_volume_db(1, GameSave.options_data.music_vol)
	#connect signals
	Server.connect("player_data_successfully_received", self, "update_player_data")
	HUD.connect("fov_updated", self, "_fov_update")
	
	$Camera2D.current = true
	set_modulate(Color(1,1,1,1))
	GlobalSingleton.in_door_zone = false

#	if name == str(Server.local_id):
#		print("set network master of this node " + str(name) + " to the client")
#		self.set_network_master(Server.local_id)
func _process(_delta):
	HUD.hud_health_bar.value = player_health
	$ProgressBar.value = player_health
		
func _physics_process(_delta):
	#multiplayer
	if GlobalSingleton.multiplayer_mode == true:
		run_update() #updates and registers local player movements on other clients
	#dash
	if GlobalSingleton.dash_unlocked == true:
		dash_input()
		
	#music
	play_game_music()
	if music_loop == true:
		play_boss_music()
		
	#last position
	record_last_position_on_ground()
	check_if_player_is_on_a_platform_and_use_its_method() #make platforms fall/move when on top of falling platform
	
	#label display current state - for testing purposes
	Current_state_text()
	
	#player damaged and death
	player_death()
	
	GlobalSingleton.player_child_index = get_index() #may move to _ready if testing works
		#################################functions and signals###################################
func _fov_update(value):
	$Camera2D.zoom = Vector2(value * .01, value * .01)
		##################################movement functions#####################################
func handle_move_input():
	player_movement = move_and_slide_with_snap(player_movement, snap_vector, player_movement_y, true, 4, floor_max_angle, false) #true to stop, 4 is default for maximum number of slides, and false to turn off infinite mass
	player_movement.x = clamp(player_movement.x, -MAXSPEED,MAXSPEED) 	#max player.x speed
	apply_gravity()
	if player_movement.y > MAXFALLSPEED:
		player_movement.y = MAXFALLSPEED
	
	if Input.is_action_pressed("right"):
		player_movement.x += movement_accel
		$AnimatedSprite.flip_h = false
		is_sprite_flipped = false
		player_direction = 1
		$WallChecker.rotation_degrees = -90
	elif Input.is_action_pressed("left"):
		player_movement.x -= movement_accel
		$AnimatedSprite.flip_h = true
		is_sprite_flipped = true
		player_direction = -1
		$WallChecker.rotation_degrees = 90
	else:
		player_movement.x = lerp(player_movement.x,0,1)
	
	####jump
	if Input.is_action_pressed("jump") and is_on_floor() and GlobalSingleton.in_door_zone == false:
		player_movement.y = -JUMP_STRENGTH
		$soundJump.play(.05)

func apply_gravity():
	player_movement.y += Gravity
	
func is_near_box():
	if $WallChecker.get_collider() is moving_box:
		return $WallChecker.is_colliding()
	else: return false
		
func handle_box_mechanics():
	if get_slide_count() > 0:
		for object in get_slide_count():
			var box = get_slide_collision(object).collider 
			if box is moving_box and is_near_box():
				#if $WallChecker.collide_with_bodies: 	#$WallChecker.is_colliding():
				box.apply_central_impulse(-get_slide_collision(object).normal * rigid_push) #negitive value is to push away from player

func slow_gravity_on_wall():
	player_movement.y = 40
	
func is_near_wall():
	return $WallChecker.is_colliding()
	
func wall_jump():
	var wall_jump_velocity = WALLJUMP_MOVEMENT
	wall_jump_velocity.x *= -player_direction
	player_movement = wall_jump_velocity
	
func check_if_player_is_on_a_platform_and_use_its_method():
	#if get_slide_count() > 0:
	for i in get_slide_count(): #gets all the objects collisons body, checking which collision are occuring on player, and placing thosing bodies in an array
		var collision = get_slide_collision(i) #store properties of a kinematicCollision2D of what the player is last sliding on
		if collision.collider != null:
			if collision.collider.has_method("collide_with"): #if that body(falling platform) has method
				collision.collider.collide_with(collision, self) #use the method that the collider has
					
##################################dash functions############################################
#dash logic - when dash is pushed, lower dash meter depending on how much input is pressed, stop dash if meter is empty
#reset dash meter if input isnt pushed for a few seconds and allow you to dash again
func dash_input():
#	print(dash_meter_fuel)
#	print(canDash)
	if Input.is_action_pressed("dash") and canDash == true:
		emit_signal("player_fuel", dash_meter_fuel)
		stop_dashing_if_meter_is_empty() #sets canDash to false if empty
		dash_meter_ready_to_be_reset = false #only is set to true when input isnt being pushed after DashResetTimer timeout
		if dash_meter_fuel <= 0:
			isDashing = false
		elif dash_meter_fuel > 0:
			isDashing = true
			dash()
			
		dash_meter_fuel -= dash_energy #fuel starts at 100, consumed by dash energy which is 2 per physics framed while pushing dash
		dash_meter_fuel = clamp(dash_meter_fuel, 0, 100)
		
	elif not Input.is_action_pressed("dash"):
		emit_signal("player_fuel", dash_meter_fuel)
		stop_dashing_if_meter_is_empty()
		isDashing = false
		
		if dash_meter_fuel < 100:
			if timer_is_triggered == false: #run once until set back to false no matter how many times function is called
				timer_is_triggered = true
				yield(get_tree().create_timer(DashResetTimer), "timeout")
				dash_meter_ready_to_be_reset = true
				timer_is_triggered = false
			
		if dash_meter_ready_to_be_reset == true:
			dash_meter_fuel += (dash_energy / 4)
			dash_meter_fuel = clamp(dash_meter_fuel, 0, 100)
func dash():
	if is_dashing():
		instance_ghost()
		dash_direction = Vector2(player_direction, 0)
		player_movement = dash_direction.normalized() * 300
		
func stop_dashing_if_meter_is_empty(): #starts timer if dash meter is empty (canDash = false), and if dash meter isnt empty (canDash = true)
	if dash_meter_fuel <= 0:
		canDash = false
		
	elif dash_meter_fuel > 0:
		canDash = true
		
func is_dashing():
	return isDashing
	#return !$dashdurationTimer.is_stopped() #will return true if durationtimer isnt stopped, for anytime while pushing dash and dashing
	
func instance_ghost():
	var ghost: AnimatedSprite = ghost_scene.instance()
	get_parent().add_child(ghost)
	
	ghost.material.set_shader_param("mix_weight", 0.6)
	ghost.material.set_shader_param("whiten", true)
	
	ghost.global_position = global_position
	ghost.frames = sprite.frames
	ghost.animation = sprite.animation
	#ghost.texture = sprite.texture
	#ghost.vframes = sprite.vframes
	#ghost.hframes = sprite.hframes
	ghost.frame = sprite.frame
	ghost.flip_h = sprite.flip_h
	
	#################################health and damage functions#############################
func player_death():
	if GlobalSingleton.multiplayer_mode == false and player_health <= 0:
		if get_tree().current_scene != null:
			print("res://Level " + str(int(get_tree().current_scene.name)) + ".tscn reset")
			get_tree().change_scene("res://Level " + str(int(get_tree().current_scene.name)) + ".tscn") #stay on current scene or reset it
			#get_tree().change_scene("res://Level " + str(int(get_tree().current_scene.name) + 1) + ".tscn") use this method later to go to next scene
			player_health = 100
			
			GlobalSingleton.key_founded =[]
			if str(get_tree().current_scene.name) == "Level 2":
				GlobalSingleton.bow_founded = []
				print("no longer have bow and key")
				
			GlobalSingleton.death_counter = GlobalSingleton.death_counter + 1
			print("you died. " + str(GlobalSingleton.death_counter) + " death so far")
			
	elif GlobalSingleton.multiplayer_mode == true and player_health <= 0 and is_network_master():	
		position = get_parent().position_1
		player_health = 100

	if player_health == 100:
		$ProgressBar.visible = false
		set_modulate(Color(1,1,1,1))
	else:
		$ProgressBar.visible = true
		
func player_damage_animation():
	var full_health = 100
	if player_health != full_health:
		#$AnimationPlayer.play("damaged")
		$soundHurt.play(0)
		yield($AnimationMovement,"animation_finished")
		#set_modulate(Color(1,1,1,1))
		
func player_damaged():
	if invincibility_timer.time_left > 0:
		var time_left = stepify(invincibility_timer.time_left, 0.01) #returns first two decimals of the float
		print(str(time_left) + " seconds left before getting hurt again, Line 67-player.gd")
	else:
		player_health -= 20
		#print("-30")
		player_movement.y = -JUMP_STRENGTH * 0.7
		player_damage_animation()
		invincibility()
		
func invincibility():
	invincibility_timer.start()
	
func _on_Timer_timeout():
	#print("timer_timeout")
	print("no longer invincible")
	invincibility_timer.stop()
	
func move_back_on_hit():
	position.x -= 70
	position.y -= 15
	
func player_damaged_by_bat():
	#if is_dashing(): return
	if invincibility_timer.time_left > 0:
		var time_left = stepify(invincibility_timer.time_left, 0.01) #returns first two decimals of the float
		print(str(time_left) + " seconds left before getting hurt again, Line 67-player.gd")
	else:
		player_health -= 20
		player_movement.y = -JUMP_STRENGTH * 0.7
		player_damage_animation()
		invincibility()	

func record_last_position_on_ground():	
	var safety_net
	if is_on_floor():
		if Input.is_action_pressed("jump") or Input.is_action_pressed("right") or Input.is_action_pressed("left"):
			GlobalSingleton.last_position_on_ground = position
			GlobalSingleton.last_player_speed_on_ground = player_movement
			
			if GlobalSingleton.last_player_speed_on_ground.x > 0:  #creates a safety net of 10 pixels so player isnt close to edge
				safety_net = -10
			elif GlobalSingleton.last_player_speed_on_ground.x < 0:
				safety_net = 10
				
			if safety_net != null:
				GlobalSingleton.last_position_on_ground.x += safety_net #place back in fallzone if there is bugs
				
####################################other functions###########################################
func _on_AnimatedSprite_animation_finished():
	if $AnimatedSprite.animation == "bow":
		#print(str($AnimatedSprite.animation) + " animation currently playing")
		spawn_arrow()
		print("bow animation finished, spawn_arrow")
		
func spawn_arrow():
	$soundArrow.play()
	GlobalSingleton.arrow_instance_alive = true
	player_direction = 1 if not$AnimatedSprite.flip_h else -1 # if sprite is not flipped, make it 1
	GlobalSingleton.arrow_instance = arrow.instance()
	GlobalSingleton.arrow_instance.direction = player_direction
	#arrow_instance.position.x = arrow_instance.position.x * player_direction
	get_parent().add_child(GlobalSingleton.arrow_instance)
	GlobalSingleton.arrow_instance.position.y = position.y + GlobalSingleton.arrow_instance.position.y
	GlobalSingleton.arrow_instance.position.x = position.x + GlobalSingleton.arrow_instance.position.x
	
func play_game_music():
	if get_tree().current_scene.name != "Level 5":
		if $soundGameMusic.playing == false:
			$soundGameMusic.play(0)
			
func play_boss_music():
	music_loop = true
	if music_started == false:
		$soundBossMusic.play(1)
		music_started = true
	
func Current_state_text():
	if $movementFSM.state == 0:
		$Current_state.text = "IDLE"
	elif $movementFSM.state == 1:
		$Current_state.text = "WALKING"
	elif $movementFSM.state == 2:
		$Current_state.text = "JUMPING"
	elif $movementFSM.state == 3:
		$Current_state.text = "FALLING"
	elif $movementFSM.state == 4:
		$Current_state.text = "WALL_JUMPING"
	elif $movementFSM.state == 5:
		$Current_state.text = "SHOOT_BOW"	
	
##########################################multiplayer functions##################################################
func run_update():
	if is_network_master():
		Server.send_player_info_to_server(global_position, player_movement, $movementFSM.player_animation, is_sprite_flipped, player_health)
#		Server.rpc_config("send_local_client_player_info_to_server", 1) #use to change settings
#		Server.rpc_unreliable_id(1, "send_local_client_player_info_to_server", global_position, player_movement, $movementFSM.player_animation, is_sprite_flipped)
	else:
		pass
		
func update_player_data():   #sent from server
	if name == str(Server.other_peer_id): #check if node to update matches players_id
		if is_network_master() == false: #change only players of that id on other clients properties
			puppet_position = Server.p_p
			puppet_velocity = Server.p_v
			player_movement = puppet_velocity
			puppet_animation = Server.p_a
			#puppet_spriteflipped = Server.p_s
			$AnimatedSprite.flip_h = Server.p_s
			player_health = Server.p_h
			if puppet_animation != "shoot":
				$AnimationAction.stop()
				$AnimationMovement.play(str(puppet_animation))
			if puppet_animation == "shoot":
				$AnimationMovement.stop()     
				$AnimationAction.play(str(puppet_animation))
				
			$Tween.interpolate_property(self, "global_position", global_position, puppet_position, 0.01)
			$Tween.start()
		
	####################################save and load functions#################################################
func save_nodes_details():
	var nodeData: Dictionary = {
		"filename" : get_filename(), #name of node
		#"name" : name, #dont use, unless name can be changed back to default
		"parent" : get_parent().get_path(), #gets the current level at the moment of save
		"positionx" : position.x,
		"positiony" : position.y,
		"health_points" : player_health,
		"direction" : player_direction,
		"key_obtained" : GlobalSingleton.key_founded,
		"bow_obtained" : GlobalSingleton.bow_founded,
		"script" : get_script().get_path(),
		"sprite_flip" : player_sprite.flip_h,
		"dash_unlocked" : GlobalSingleton.dash_unlocked
		}
	return nodeData
	
func load_save_stats(loadedData):
	position.x = loadedData.positionx
	position.y = loadedData.positiony
	player_health = loadedData.health_points
	player_direction = loadedData.direction
	player_sprite.flip_h = loadedData.sprite_flip
	GlobalSingleton.dash_unlocked = loadedData.dash_unlocked
	GlobalSingleton.key_founded = loadedData.key_obtained
	GlobalSingleton.bow_founded = loadedData.bow_obtained
	print(str(GlobalSingleton.key_founded) + " key data loaded")
	print(str(GlobalSingleton.bow_founded) + " bow data loaded")
	



