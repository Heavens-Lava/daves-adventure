extends KinematicBody2D

var velocity = Vector2()
var is_triggered = false
export var reset_time : float = 1.0
onready var reset_position = position

func _ready():
	set_physics_process(false)
	
func _physics_process(delta): #when set to true, fall
	
	velocity.y += 200 * delta
	position += velocity * delta

func collide_with(collision : KinematicBody2D, collider : KinematicBody2D): 
	if !is_triggered:
		is_triggered = true
		$AnimationPlayer.play("shake")
		velocity = Vector2.ZERO
		$AudioStreamPlayer.play(1)
func _on_reset_timer_timeout():
	set_physics_process(false) #turn off
	yield(get_tree(), "physics_frame")  #must fully turn off before executing next line of code
	var temp_layer = collision_layer
	collision_layer = 0 #disables collision layer so it doesnt interact with player when respawning
	global_position = reset_position #reset position
	yield(get_tree(), "physics_frame") #once position has been reset, reset collision layer
	collision_layer = temp_layer
	is_triggered = false #allows to be triggered again

func _on_AnimationPlayer_animation_finished(anim_name):
	if anim_name == "shake":
		set_physics_process(true)
		$reset_timer.start(reset_time)
