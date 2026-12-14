extends KinematicBody2D


func _physics_process(delta):
	$AnimationPlayer.play("moving_platform_2")
