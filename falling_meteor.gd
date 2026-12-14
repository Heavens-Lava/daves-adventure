extends KinematicBody2D

var meteor_velocity = Vector2()
var random_falling_velocity
func _ready():
	randomize()
	random_falling_velocity = rand_range(30,100)
func _physics_process(delta):
	meteor_velocity.x = 0
	meteor_velocity.y = random_falling_velocity
	move_and_slide(meteor_velocity, Vector2.UP)

	if is_on_floor():
		queue_free()


func _on_Damage_Area_body_entered(body):
	if body is Player:
		body.player_health -= 15
		queue_free()

