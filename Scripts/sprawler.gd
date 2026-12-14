extends KinematicBody2D

const Gravity = 20
const MAXFALLSPEED = 200
var MAXSPEED = 140
const ACCEL = 15 
export var direction = -1 #spawn facing left
export var detects_cliffs = true
var speed = 100
var enemy_movement = Vector2()
var sprawler_health = 50

#onready var player_node = get_node("Player")
func _ready():
	if direction == 1:
		$AnimatedSprite.flip_h = true
	$detect_floor.position.x = $CollisionShape2D.shape.get_extents().x * direction #moves floor check infront of mob1
	$detect_floor.enabled = detects_cliffs
	#if player_node.get("Gravity") != null:
		#print("Player node variable gravity exist")
func _process(delta):
	$ProgressBar.value = sprawler_health
func _physics_process(_delta):
	#if GlobalSingleton.multiplayer_mode == true:
		#Server.send_properties_to_server(enemy_movement, position, $AnimatedSprite.flip_h, sprawler_health, name)
	
	if Server.property_owner == name and Server.property_connected == false: #using name works with all nodes of the same, such as GreenChicken, Greenchicken2, GreenChicken3
		Server.connect("property_data_received", self, "handle_property_data")
		Server.property_connected = true
		
	$AnimatedSprite.play("walking")
	enemy_movement.x = speed * direction
	enemy_movement.x += ACCEL
	enemy_movement.x = clamp(enemy_movement.x, -MAXSPEED,MAXSPEED) # cap acceleration of movement
	enemy_movement = move_and_slide(enemy_movement,Vector2.UP) #allows mob to motion to move
	enemy_movement.y += Gravity #y movement is given gravity
	if enemy_movement.y > MAXFALLSPEED: 
		enemy_movement.y = MAXFALLSPEED #maximum y movement
	turn_around()
	
	if sprawler_health == 50:
		$ProgressBar.visible = false
		set_modulate(Color(1,1,1,1))
	else:
		$ProgressBar.visible = true
func turn_around():
	#if floor checker isnt colliding(with the ground) and is on the floor ->
	if is_on_wall() or not $detect_floor.is_colliding() and is_on_floor() and detects_cliffs:
		#print($floor_checker.is_colliding())
		direction = direction * -1 #if true, change direction
		$AnimatedSprite.flip_h = not $AnimatedSprite.flip_h #change direction of sprite
		$detect_floor.position.x = $CollisionShape2D.shape.get_extents().x * direction
func _on_attack_body_entered(body):
	#print(body)
	if body.has_method("player_damaged"):
		if body.is_dashing(): return
		else:
			body.player_damaged()
func _on_hit_detection_body_entered(body):
	GlobalSingleton.arrow_instance_alive = false
	print("arrow struck sprawler")
	sprawler_damaged()
func sprawler_damaged():
	sprawler_health -= GlobalSingleton.arrow_damage
	print(str(sprawler_health) + " sprawler health")
	#flash animation here
	if sprawler_health <= 0:
		$Drop_loot.drop_potion()
		queue_free()
		print("sprawler has died")		

func save_nodes_details():
	var nodeData: Dictionary = {
		"filename" : get_filename(), #name of node
		"name" : name,
		"parent" : get_parent().get_path(), #gets the current level at the moment of save
		"direction" : direction,
		"positionx" : position.x,
		"positiony" : position.y,
		"health_points" :sprawler_health,
		"script" : get_script().get_path()
		}
	return nodeData
	
func load_save_stats(loadedData):
	position.x = loadedData.positionx
	position.y = loadedData.positiony
	sprawler_health = loadedData.health_points
	direction = loadedData.direction

