extends KinematicBody2D

var enemy_movement = Vector2()
const GRAVITY = 20
const MAXFALLSPEED = 150
const MAXSPEED = 30
const ACCEL = 15 

var direction = -1 #spawn facing left
var detects_cliffs = true
var chicken_health = 40

var player_properties
var player_entered = false

func _ready():
	if direction == 1:
		$AnimatedSprite.flip_h = true
	$detect_floor.position.x = $CollisionShape2D.shape.get_extents().x * direction #moves floor check infront of mob1
	$detect_floor.enabled = detects_cliffs
	
func handle_property_data(movement, p_position, spriteflipped, health):
	if is_network_master() == false and Server.property_owner == name: #puppet.
		enemy_movement = movement
		position = p_position
		$AnimatedSprite.flip_h = spriteflipped
		chicken_health = health
		
func _physics_process(_delta):
	if GlobalSingleton.multiplayer_mode == true and Server.is_lobby_host:
		update_chicken_properties_to_server()
		
	if Server.property_owner == name and Server.property_connected == false: #using name works with all nodes of the same, such as GreenChicken, Greenchicken2, GreenChicken3
		Server.connect("property_data_received", self, "handle_property_data")
		Server.property_connected = true

			
	$ProgressBar.value = chicken_health
	if chicken_health == 40:
		$ProgressBar.visible = false
	else:
		$ProgressBar.visible = true
		
	if player_entered == false:
		$AnimatedSprite.play("walking")
		enemy_movement.x += ACCEL * direction
		enemy_movement.x = clamp(enemy_movement.x, -MAXSPEED,MAXSPEED) # cap acceleration of movement
		enemy_movement = move_and_slide(enemy_movement,Vector2.UP) #allows mob to motion to move
		enemy_movement.y += GRAVITY #y movement is given gravity
		if enemy_movement.y > MAXFALLSPEED: 
			enemy_movement.y = MAXFALLSPEED #maximum y movement

	turn_around()
		
func turn_around():
	#if floor checker isnt colliding(with the ground) and is on the floor ->
	if is_on_wall() or not $detect_floor.is_colliding() and is_on_floor() and detects_cliffs:
		direction = direction * -1 #if true, change direction
		$AnimatedSprite.flip_h = not $AnimatedSprite.flip_h #change direction of sprite
		$detect_floor.position.x = $CollisionShape2D.shape.get_extents().x * direction
		$"attack/Damage box".position.x *= -1
		
func _on_attack_body_entered(body):
	if body is Player:
		player_entered = true
		player_properties = body
		enemy_movement.x = 0
		$AnimationPlayer.play("throw_up")
		yield($AnimationPlayer, "animation_finished")
		print(player_entered)
		if player_entered == true:
			player_properties.player_damaged_by_bat()
			player_properties.position.x -= 15 * (direction*direction)
		
func _on_attack_body_exited(body):
	player_entered = false


func _on_hit_detection_body_entered(body):
	if body.has_method("free_arrow"):
		chicken_damaged()

func chicken_damaged():
	chicken_health -= GlobalSingleton.arrow_damage
	if chicken_health <= 0:
		queue_free()
############################multiplayer functions###########################################
func update_chicken_properties_to_server():
	Server.send_properties_to_server(enemy_movement, position, $AnimatedSprite.flip_h, chicken_health, name) #might need animation

#####################################################################
func save_nodes_details():
	var nodeData: Dictionary = {
		"filename" : get_filename(), #name of node
		"name" : name,
		"parent" : get_parent().get_path(), #gets the current level at the moment of save
		"positionx" : position.x,
		"positiony" : position.y,
		"health_points" : chicken_health,
		"script" : get_script().get_path()
		}
	return nodeData
	
func load_save_stats(loadedData):
	position.x = loadedData.positionx
	position.y = loadedData.positiony
	chicken_health = loadedData.health_points
	

