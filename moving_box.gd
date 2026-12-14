extends RigidBody2D

class_name moving_box

var max_speed = 20

func _integrate_forces(state: Physics2DDirectBodyState) -> void:
	if self.linear_velocity.length() > max_speed: #if velocity value is greater than max_speed, set velocity to max_speed
		var direction = self.linear_velocity.normalized()
		self.linear_velocity = direction * max_speed
		
