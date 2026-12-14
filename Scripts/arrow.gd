extends KinematicBody2D

var arrow_movement = Vector2()
var direction = 1
var decceleration = 20
var gravity = 10
var speed = 660
func _ready():
	#print("arrow node spawned") 
	arrow_movement.x = speed * direction
func _physics_process(_delta):
	arrow_movement = move_and_slide(arrow_movement, Vector2.UP)
	if direction == 1:
		arrow_movement.x -= decceleration
	elif direction == -1:
		arrow_movement.x += decceleration
	#print(arrow_movement.x)
	if arrow_movement.x <= 200 and arrow_movement.x >= -200:
		queue_free()
	if is_on_wall():
		#print(get_collision_mask())
		#print("arrow is free")
		pass
	#print(is_instance_valid(GlobalSingleton.arrow_instance))
	if is_instance_valid(GlobalSingleton.arrow_instance) == true:
		if GlobalSingleton.arrow_instance.direction != null:
			#print(GlobalSingleton.arrow_instance.direction)
			if GlobalSingleton.arrow_instance.direction == 1:
				$Sprite.flip_h = false
			elif GlobalSingleton.arrow_instance.direction == -1:
				$Sprite.flip_h = true
			else:
				print(GlobalSingleton.arrow_instance.direction)
	else:
		print(is_instance_valid(GlobalSingleton.arrow_instance))
		queue_free()
		print("arrow instance is false, and removed")
	if GlobalSingleton.arrow_instance_alive == false:
		queue_free()
	#print(is_instance_valid(GlobalSingleton.arrow_instance))
	#if is_instance_valid(GlobalSingleton.arrow_instance) == true:
		#queue_free()
		#print(is_instance_valid(GlobalSingleton.arrow_instance))
	
func free_arrow():
	queue_free()
