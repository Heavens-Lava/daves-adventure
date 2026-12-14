extends Node2D


func _ready():
	if GameSave.level_loaded == true:
		hide()
	elif GameSave.level_loaded == false:
		show()
		
		
	if get_tree().current_scene != null:
		$Label.text = str(get_tree().current_scene.name)
	$AnimationPlayer.play("fade out")
	yield($AnimationPlayer, "animation_finished")
	#get_parent().get_node("Player/Camera2D").current = true
	queue_free()

