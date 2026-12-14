extends KinematicBody2D
###########movement variables#########
const Gravity = .1
const ACCEL = 15 
export var direction = -1 #spawn facing left
var speed = 40
var enemy_movement = Vector2()

###########skeleton health#############
var skeleton_health = 90

onready var skeleton_sprite = $AnimatedSprite
###########state variables
enum {
	WALKING,
	chase,
	attack,
	#death
	}
var state = WALKING #default
#############player detect and position variables############
var player_detect = null
var player_130_pixels_away = false
var player_distance_from_position #line 59-60, 152+
###############fireball instance####################
onready var fireball_scene = preload("res://fireball.tscn") #used line 149

func _ready():
	$detect_floor.enabled = true
func _process(delta):
	$ProgressBar.value = skeleton_health
func _physics_process(delta):
	#if GlobalSingleton.multiplayer_mode == true:
		#Server.send_properties_to_server(enemy_movement, position, $AnimatedSprite.flip_h, skeleton_health, name)
		
	if Server.property_owner == name and Server.property_connected == false: #using name works with all nodes of the same, such as GreenChicken, Greenchicken2, GreenChicken3
		Server.connect("property_data_received", self, "handle_property_data")
		Server.property_connected = true
	######################initate state###################
	#$Label.text = str(state)
	match state:
		WALKING:
			$AnimationPlayer.play("walking")
			change_direction_animatedsprite_and_detectfloorposition()
			turn_around_when_on_cliff_or_wall()
			move_character()
			#print("walking state")
		chase:
			#print("chase state")
			$AnimationPlayer.play("walking")
			if player_detect == null:
				state = WALKING
			#enemy_movement = position.direction_to(player_detect.position) * speed
			
		attack:
			#print("attack state")
			$AnimationPlayer.play("attack_animation")
			enemy_movement.x = 0
			enemy_movement.y += Gravity
			move_and_collide(enemy_movement)
			if player_detect == null:
				state = WALKING
	##############################set state##########################################
	
	if player_detect != null:
		player_distance_from_position = player_detect.position - position #distance away from skeleton
		if player_distance_from_position.x <= 120 and player_distance_from_position.x >= -120:
			player_130_pixels_away = true
			state = attack
			change_direction_animatedsprite_and_detectfloorposition()
		else:
			state = chase
			#print(str(position.direction_to(player_detect.position).x) + " line 61 skeleton")
			enemy_movement.x = position.direction_to(player_detect.position).x
			enemy_movement.y = 0
			move_and_collide(enemy_movement)
			change_direction_animatedsprite_and_detectfloorposition()
			turn_around_when_on_cliff_or_wall()
	else:
		state = WALKING
	###########################enemy health#########################
	if skeleton_health == 90:
		$ProgressBar.visible = false
		set_modulate(Color(1,1,1,1))
	else:
		$ProgressBar.visible = true
###############################functions###################################
###############################move skeleton functions##############
func move_character():
	enemy_movement.x = speed * direction
	enemy_movement.y += Gravity
	enemy_movement = move_and_slide(enemy_movement,Vector2.UP)
func turn_around_when_on_cliff_or_wall():
	#print(str($detect_floor.is_colliding()) + " line 80")
	#$detect_floor will print out false when colliding with a corner
	if not $detect_floor.is_colliding() and is_on_floor() or is_on_wall():
	#if true and on floor, or on a wall
		#print(player_detect)
		direction = direction * -1
		$detect_floor.position.x = $CollisionShape2D.shape.get_extents().x * direction
		$detect_floor.position.x = $detect_floor.position.x + (direction * 10)
		#print("floor detected")
		if player_detect != null:
			$detect_player.monitoring = false
			player_detect = null
			move_character() #move_character should reset movement, and uses direction to turn it back the other way
			print("turn direction around, set monitoring to off, L100")
			$Timer.set_wait_time(2)
			$Timer.start()
func change_direction_animatedsprite_and_detectfloorposition():
	#$detect_floor.position.x = $CollisionShape2D.shape.get_extents().x * direction
	if player_detect != null:
		if position.direction_to(player_detect.position).x < 0:
			direction = -1
		elif position.direction_to(player_detect.position).x > 0:
			direction = 1
	if enemy_movement.x < 0:
		direction = -1
		$AnimatedSprite.flip_h = false
	elif enemy_movement.x > 0:
		direction = 1
		$AnimatedSprite.flip_h = true
	#elif enemy_movement.x == 0:
	
	if direction == -1:
		$AnimatedSprite.flip_h = false
	else:
		$AnimatedSprite.flip_h = true
	if $AnimatedSprite.flip_h == true:
		direction = 1
		#print($AnimatedSprite.flip_h)
		$detect_floor.position.x = $CollisionShape2D.shape.get_extents().x * direction
	elif $AnimatedSprite.flip_h == false:
		direction = -1
		$detect_floor.position.x = $CollisionShape2D.shape.get_extents().x * direction
	if player_detect != null:
		if player_detect.position.x > 0:
			direction = 1
		elif player_detect.position.x <= 0:
			direction = -1
############################detect player functions###################################
func _on_detect_player_body_entered(body):
	if body != self:
		player_detect = body
		#print(player_detect)
func _on_detect_player_body_exited(body):
	player_detect = null
	#print(player_detect)
func _on_Timer_timeout():
	$detect_player.monitoring = true
	print ("true monitoring, L144")
	$Timer.stop()
###############################fireball call instance functions#########################
func fire(): #used in attack animation of skeleton: line 50
		##print(str(position) + " skeletons position") #use with fireball position on L161
		GlobalSingleton.fireball_instance_alive = true
		GlobalSingleton.fireball_instance = fireball_scene.instance()
		GlobalSingleton.fireball_instance.fire_detect_player = player_detect #player_detect = player [kinetic body] properties
		if player_distance_from_position.x < 0:
			GlobalSingleton.spawn_direction_from_skeleton = -15
		elif player_distance_from_position.x >= 0:
			GlobalSingleton.spawn_direction_from_skeleton = 15
		#set position of fireball, then add to scene - dont use get_global_position().x, use position.x
		GlobalSingleton.fireball_instance.position.x = position.x + GlobalSingleton.spawn_direction_from_skeleton
		GlobalSingleton.fireball_instance.position.y = position.y
		##print((str(GlobalSingleton.fireball_instance.position) + " fireball position")) 
		#print(get_global_position().x)
		#print(position)
		get_parent().add_child(GlobalSingleton.fireball_instance)
#############################skeleton damage and death functions#################
func _on_hit_detection_body_entered(body):
	print("arrow struck skeleton")
	skeleton_damaged()
	GlobalSingleton.arrow_instance_alive = false
func skeleton_damaged():
	skeleton_health -= GlobalSingleton.arrow_damage
	print(str(skeleton_health) + " skeleton health")
	#flash animation here
	if skeleton_health <= 0:
		$soundDead.play(.1)
		print($soundDead)
		yield($soundDead, "finished")
		queue_free()
		print("skeleton has died")		

func save_nodes_details():
	var nodeData: Dictionary = {
		"filename" : get_filename(), #name of node
		"name" : name,
		"parent" : get_parent().get_path(), #gets the current level at the moment of save
		"positionx" : position.x,
		"positiony" : position.y,
		"health_points" : skeleton_health,
		"sprite_flip" : skeleton_sprite.flip_h,
		"script" : get_script().get_path()
		}
	return nodeData
	
func load_save_stats(loadedData):
	position.x = loadedData.positionx
	position.y = loadedData.positiony
	skeleton_health = loadedData.health_points
	skeleton_sprite.flip_h = loadedData.sprite_flip

