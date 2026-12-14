extends Node2D

func _ready():
	$king/AnimatedSprite.flip_h = true
	$ScenePlayer.play("Intro")
func _physics_process(_delta):
	#$king/AnimatedSprite.play()
	pass
