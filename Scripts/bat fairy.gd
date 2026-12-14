extends KinematicBody2D

var bat_fairy_movement = Vector2()
var gravity = .1
var MAXSPEED = 60
var MAXFALL = 7
var direction = 1
var fairy_attack_and_cooldown = false

var bat_fairy_health = 30

var player_properties = null
var distance_from_player
var chase_direction_x
var chase_direction_y
var within_strafe_range = false
onready var collisionNode = $"within strafe range/CollisionShape2D"
var within_strafes_collision_box_default_position

var state 
enum {
	IDLE_ZERO_MOVEMENT
	IDLE_RIGHT
	IDLE_LEFT
	CHASE
}

func _ready():
	within_strafes_collision_box_default_position = collisionNode.position.y

func _physics_process(delta):
	#if GlobalSingleton.multiplayer_mode == true:
		#Server.send_properties_to_server(bat_fairy_movement, position, $AnimatedSprite.flip_h, bat_fairy_health, name)
		
	if Server.property_owner == name and Server.property_connected == false: #using name works with all nodes of the same, such as GreenChicken, Greenchicken2, GreenChicken3
		Server.connect("property_data_received", self, "handle_property_data")
		Server.property_connected = true
			
	if chase_direction_y == -1: #bat is above player
		collisionNode.position.y = within_strafes_collision_box_default_position + 9
	elif chase_direction_y == 1:
		collisionNode.position.y = within_strafes_collision_box_default_position - 6
		
	change_text_on_state_label()
	change_sprite_direction()
	if player_properties != null and not is_on_floor():
		chase_or_cooldown_after_attacking()
	elif player_properties == null:
		determine_state_based_off_direction()
		
	match state:
		IDLE_ZERO_MOVEMENT:
			$AnimatedSprite.play("idle")
			bat_fairy_movement.x = 0
			bat_fairy_movement.y = 0
		IDLE_RIGHT:
			$AnimatedSprite.play("idle")
			bat_fairy_movement.x += 1
			bat_fairy_movement.y += .1
			if bat_fairy_movement.x > 50 and bat_fairy_movement.y > 6:
				direction = -1
			bat_fairy_movement = move_and_slide(bat_fairy_movement, Vector2.UP)
			
			if bat_fairy_movement.x > MAXSPEED:
				bat_fairy_movement.x = MAXSPEED
			if bat_fairy_movement.y > MAXFALL:
				bat_fairy_movement.y = MAXFALL
		IDLE_LEFT:
			$AnimatedSprite.play("idle")
			bat_fairy_movement.x -= 1
			bat_fairy_movement.y -= .1
			if bat_fairy_movement.x < -50 and bat_fairy_movement.y < -6:
				direction = 1 #game is checking direction to change state
			bat_fairy_movement = move_and_slide(bat_fairy_movement, Vector2.UP)
			
			if bat_fairy_movement.x < -MAXSPEED:
				bat_fairy_movement.x = -MAXSPEED
			if bat_fairy_movement.y < -MAXFALL:
				bat_fairy_movement.y = -MAXFALL
		CHASE:
			$AnimatedSprite.play("chase")
			if player_properties == null:
				determine_state_based_off_direction()
			elif player_properties != null:
				distance_from_player = player_properties.position - position
				find_direction()
				if within_strafe_range == false and chase_direction_x != null and chase_direction_y != null:
					bat_fairy_movement.x = position.direction_to(player_properties.position).x + (15 * chase_direction_x)
					bat_fairy_movement.y = position.direction_to(player_properties.position).y + (70 * chase_direction_y)
					move_and_slide(bat_fairy_movement, Vector2.UP)
				elif within_strafe_range == true and chase_direction_x != null and chase_direction_y != null: #move directly to player on x axis
					bat_fairy_movement.x = position.direction_to(player_properties.position).x + (60 * chase_direction_x)
					bat_fairy_movement.y = position.direction_to(player_properties.position).y
					move_and_slide(bat_fairy_movement, Vector2.UP)	
					
#	if is_instance_valid(GlobalSingleton.new_summoned_bat_1) == true or is_instance_valid(GlobalSingleton.new_summoned_bat_2) == true:
#		if bat_fairy_health <= 0:
#			GlobalSingleton.bats_dead += 1
#			print(GlobalSingleton.bats_dead)
			
#==================functions=========================
func determine_state_based_off_direction():
		if direction == 1:
			state = IDLE_RIGHT
			$AnimatedSprite.flip_h = false
		elif direction == -1:
			state = IDLE_LEFT
			$AnimatedSprite.flip_h = true
func chase_or_cooldown_after_attacking():
	if fairy_attack_and_cooldown == false:
		state = CHASE
	elif fairy_attack_and_cooldown == true:
		state = IDLE_ZERO_MOVEMENT
		
func _on_fairy_detect_player_body_entered(body):
	if body != null:
		print(str(body) + "is detected by fairy")
		player_properties = body
func _on_fairy_detect_player_body_exited(body):
	player_properties = null

func _on_hit_detection_body_entered(body): #used with hurting the player, or hurting the fairy
	if body != null and player_properties != null:
		if body.has_method("player_damaged_by_bat"):
			body.player_damaged_by_bat()
			player_properties.player_movement.y = -player_properties.JUMP_STRENGTH * 0.7
			if bat_fairy_movement.x > 0:
				player_properties.position.x += 10
				position.x -= 15
			elif bat_fairy_movement.x < 0:
				player_properties.position.x -= 10
				position.x += 15
			fairy_attack_and_cooldown = true
			$Timer.set_wait_time(.4)
			print($Timer.time_left)
			$Timer.start()
		else:
			print("arrow struck fairy")
			fairy_damaged()
			GlobalSingleton.arrow_instance_alive = false

func fairy_damaged():
	bat_fairy_health -= 30
	if bat_fairy_health <= 0:
		queue_free()
		GlobalSingleton.bats_dead += 1
		print(str(GlobalSingleton.bats_dead) + " bat(s) dead")
#		print("fairy has died")		

func _on_Timer_timeout():
	print("reset back to chase")
	fairy_attack_and_cooldown = false
	$Timer.stop()
func _on_within_strafe_range_body_entered(body):
	within_strafe_range = true
func _on_within_strafe_range_body_exited(body):
	within_strafe_range = false
func find_direction():
	if distance_from_player.x > 0:
		chase_direction_x = 1	
	if distance_from_player.x < 0:
		chase_direction_x = -1
	if distance_from_player.y > 10:
		chase_direction_y = 1	
	if distance_from_player.y < -10:
		chase_direction_y = -1
func change_text_on_state_label():
	if state == IDLE_RIGHT:
		$Current_state.text = "IDLE_RIGHT"
	elif state == IDLE_LEFT:
		$Current_state.text = "IDLE_LEFT"
	elif state == CHASE:
		$Current_state.text = "CHASE"
	elif state == IDLE_ZERO_MOVEMENT:
		$Current_state.text = "IDLE_ZERO_MOVEMENT"

func change_sprite_direction():
	if bat_fairy_movement.x > 0:
		$AnimatedSprite.flip_h = false
	elif bat_fairy_movement.x < 0:
		$AnimatedSprite.flip_h = true

func save_nodes_details():
	var nodeData: Dictionary = {
		"filename" : get_filename(), #name of node
		"name" : name,
		"parent" : get_parent().get_path(), #gets the current level at the moment of save
		"positionx" : position.x,
		"positiony" : position.y,
		"health_points" : bat_fairy_health,
		"script" : get_script().get_path(),
		"direction" : direction #flips sprite on direction
		}
	return nodeData
	
func load_save_stats(loadedData):
	position.x = loadedData.positionx
	position.y = loadedData.positiony
	bat_fairy_health = loadedData.health_points
	direction = loadedData.direction
