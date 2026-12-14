extends StaticBody2D

var is_button_pressed: bool = false

func _ready():
	$AnimatedSprite.play("unpressed")

func press_button() -> void:
	is_button_pressed = true
	$unpressedCollision.set_deferred("disabled", true)
	$pressedCollision.set_deferred("disabled", false)
	$AnimatedSprite.play("pressed")
	open_gate()

func _on_PressDetector_body_entered(body):
		print("detected")
		if is_button_pressed == false:
			press_button()

func open_gate():
	get_parent().get_node("Position/Lever_Gate").open_wall()
	
