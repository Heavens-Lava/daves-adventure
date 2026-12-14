extends Area2D

signal PlayerEntered
signal triggered

signal ready_triggered_objects #this signal signals to objects to change their properties on ready

func _ready():
	yield(get_tree().create_timer(.2), "timeout") #this sets the door to an open position from idle, which allows gate to be closed
	emit_signal("ready_triggered_objects")

func _physics_process(delta):
	var bodies = get_overlapping_bodies()
	for body in bodies:
		if body.name == "Player":
			emit_signal("PlayerEntered") #signal is attached to lever_gate in level 5
			yield(get_tree().create_timer(.7), "timeout")
			emit_signal("triggered") #this signal will be attached to enemy in level 5
			queue_free()

#func _on_Area_Trigger_body_entered(body):
	#get_parent().get_node("Lever_gate_position/Lever_Gate/AnimationPlayer").play("closed")
