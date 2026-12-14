extends Area2D

onready var current_position = position.y
var is_entered = false

func _ready():
	$AnimationPlayer.play("float")
	
func _physics_process(delta):
	if $soundUnlockedDash.playing == true:
		if $soundUnlockedDash.get_playback_position() >= .9:
			$soundUnlockedDash.stop()
			queue_free()
			
	

func _on_dash_ability_body_entered(body):
	if body is Player:
		if is_entered == false:
			is_entered = true
			GlobalSingleton.dash_unlocked = true
			if (position.y) > (current_position - 10): #allows position to move only once
				position.y -= 10
				$soundUnlockedDash.play()
		
