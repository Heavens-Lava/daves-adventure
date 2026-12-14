extends Control
#
var dialog = []

var dialog_index = 0
var if_text_finished = false
#var Level_5_Dialog = "Level_5_Dialog"

func _ready():
	visible = false
	#if get_tree().current_scene.name == "Level 5":
		#read_dialog(Level_5_Dialog)

func read_dialog(): #everytime this method is called, it will play next dialog
	visible = true
	dialog = DialogText.load_dialog_text()
	
	if dialog_index < dialog.size(): #if index < dialog1[1]
		#if_text_finished = false
		$RichTextLabel.bbcode_text = dialog[dialog_index]
		$RichTextLabel.percent_visible = 0
		$Tween.interpolate_property(
			$RichTextLabel, "percent_visible", 0, 1, 1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$Tween.start()
		$soundDialog.play(0)
	else:
		queue_free()
	print(str(dialog_index + 1) + " dialog played") 
	dialog_index += 1

func _on_Tween_tween_completed(object, key):
	if_text_finished = true
	
func turn_off_visibility():
	visible = false

