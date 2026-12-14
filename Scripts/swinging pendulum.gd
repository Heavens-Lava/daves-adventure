extends Area2D


func _physics_process(delta):
	$AnimationPlayer.play("swing and relift")


func _on_swinging_pendulum_body_entered(body):
	if body.has_method("move_back_on_hit"):
		body.player_health -= 25
		body.move_back_on_hit()
