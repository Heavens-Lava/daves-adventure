extends KinematicBody2D

const Gravity = 20
const MAXFALLSPEED = 200
var MAXSPEED = 300
const ACCEL = 50
export var direction = -1 #spawn facing left
export var detects_cliffs = true
var speed = 150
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
		queue_free()
		print("sprawler has died")		
