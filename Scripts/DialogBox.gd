extends Control

var dialog = [
	'Hello Dave!',
	'I need you to go look for the wizard'
]

var dialog_index = 0
var if_text_finished = false

func _ready():
	visible = false
	load_entire_dialog()
func _physics_process(delta):
	#$spriteIndicator.visible = if_text_finished # must be invisible to start
	#if Input.is_action_just_pressed("ui_accept"):
		#load_dialog()
	pass
func load_entire_dialog():
	if dialog_index < dialog.size():
		#if_text_finished = false
		$RichTextLabel.bbcode_text = dialog[dialog_index]
		$RichTextLabel.percent_visible = 0
		$Tween.interpolate_property(
			$RichTextLabel, "percent_visible", 0, 1, 1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$Tween.start()
	else:
		queue_free()
	dialog_index += 1

func _on_Tween_tween_completed(object, key):
	if_text_finished = true
