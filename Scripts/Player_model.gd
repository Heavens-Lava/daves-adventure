extends KinematicBody2D


var model_movement = Vector2()
func _ready():
	$ProgressBar.visible = false
	model_movement.x = 10
	model_movement.y = 20
	$soundGameMusic.play()
func _physics_process(delta):
		
	model_movement = move_and_slide(model_movement, Vector2.UP)
func play_walking():
	$AnimatedSprite.play("walking")
func play_idle():
	$AnimatedSprite.play("idle")
func jump():
	model_movement.y = -300
	$soundJump.play(.05)
