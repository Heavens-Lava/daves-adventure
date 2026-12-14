extends Control

var dialog1= [
	'Dave!  !',
	'I need you on a mission',
	'To find the Great Wizard'
]

var dialog_index = 0
var if_text_finished = false

func _ready():
	visible = false
	pass
func dialog_one(): #everytime this method is called, it will play next dialog
	print("dialog one")
	visible = true
	if dialog_index < dialog1.size(): #if index < dialog1[1]
		#if_text_finished = false
		$RichTextLabel.bbcode_text = dialog1[dialog_index]
		$RichTextLabel.percent_visible = 0
		$Tween.interpolate_property(
			$RichTextLabel, "percent_visible", 0, 1, 1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$Tween.start()
	else:
		queue_free()
	print(str(dialog_index + 1) + " dialog played") 
	dialog_index += 1
func dialog_two():
	pass
func _on_Tween_tween_completed(object, key):
	if_text_finished = true
func change_scene():
	get_tree().change_scene("res://Level 0.tscn")

