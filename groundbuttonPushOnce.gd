extends StaticBody2D

var is_button_pressed: bool = false

func _ready():
	$AnimatedSprite.play("unpressed")

func press_button() -> void:
	is_button_pressed = true
	$unpressedCollision.set_deferred("disabled", true)
	$pressedCollision.set_deferred("disabled", false)
	$AnimatedSprite.play("pressed")
	wall_rise()

func _on_PressDetector_body_entered(body):
	if body is Player:
		print("detected")
		if is_button_pressed == false:
			press_button()

func wall_rise():
	get_parent().get_node("Position/RisingWall").rise_wall()
	
