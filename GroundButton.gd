extends StaticBody2D

class_name GroundButton

var is_button_pressed: bool = false

func _ready():
	$AnimatedSprite.play("unpressed")

func press_button() -> void:
	is_button_pressed = true
	$unpressedCollision.set_deferred("disabled", true)
	$pressedCollision.set_deferred("disabled", false)
	$AnimatedSprite.play("pressed")
	wall_rise()
func unpress_button() -> void:
	is_button_pressed = false
	$unpressedCollision.set_deferred("disabled", false)
	$pressedCollision.set_deferred("disabled", true)
	$AnimatedSprite.play("unpressed")
	wall_lower()
		
func _on_PressDetector_body_entered(body):
	if body is Player or moving_box:
		print("detected")
		if is_button_pressed == false:
			press_button()
	
func _on_PressDetector_body_exited(body):
	if body is Player or moving_box:
		if is_button_pressed == true:
			unpress_button()
	
func wall_rise():
	get_parent().get_node("RisingWallPosition/RisingWall").rise_wall()
	
func wall_lower():
	get_parent().get_node("RisingWallPosition/RisingWall").lower_wall()
