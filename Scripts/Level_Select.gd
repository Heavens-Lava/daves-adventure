extends Button

export var reference_path = ""
export (bool) var start_focused = false


func _on_Menu_Level_Select_pressed():
	$soundClick.play()
	yield($soundClick,"finished")
	if (reference_path != ""):
		get_tree().change_scene(reference_path)
		rpc("change_scene")
	else:
		get_tree().quit()

func _on_Menu_Level_Select_mouse_entered():
	grab_focus()

remote func change_scene():
	get_tree().change_scene(reference_path)
