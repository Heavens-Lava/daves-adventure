extends KinematicBody2D

var player_properties
var player_position_on_spawn
var distance_from_player
var chase_direction_x

var rotation_speed = 2
var meteor_velocity = Vector2()

func _ready(): 
	print("meteor summoned")
	player_position_on_spawn = player_properties.position
func _physics_process(delta):
	print(position)
	distance_from_player = player_properties.position - position
	rotate_to_target(delta)
	#$AnimatedSprite.look_at(player_properties.position)
	
	find_direction()
	meteor_velocity.x = position.direction_to(player_properties.position).x + (60 * chase_direction_x)
	meteor_velocity.y = position.direction_to(player_properties.position).y + (55) #alway go down
	move_and_slide(meteor_velocity, Vector2.UP)
	
	if is_on_floor():
		queue_free()

func find_direction():
	if distance_from_player.x > 0:
		chase_direction_x = 1	
	if distance_from_player.x < 0:
		chase_direction_x = -1
	
func _on_Damage_Area_body_entered(body):
	if body is Player:
		body.player_health -= 15
		queue_free()

func rotate_to_target(delta):
	var angleTo = $AnimatedSprite.transform.x.angle_to(distance_from_player) #transform gives us which way the sprite is facing at the moment, then angle to compares to distance from player, returning how much to rotate to face our target
	var meteor_rotation = (sign(angleTo) * min(delta * rotation_speed, abs(angleTo))) #sign returns direction, i.e. -1,0,1. then min returns the lowest value of two variables, the first rotation speed, the 2nd is how much more to rotate
	$AnimatedSprite.rotate(meteor_rotation)
