extends Area2D
var can_interact = false
#const DIALOG = preload("res://DialogBox.tscn")
func _ready():
	$RichTextLabel.visible = false
func _physics_process(delta):
	$AnimatedSprite.play()
func _on_king_body_entered(body):
	if body.name == "Player":
		$RichTextLabel.visible = true
		$RichTextLabel.text = "Interact(action button)"
		can_interact = true
func _on_king_body_exited(body):
	if body.name == "Player":
		can_interact = false
		$RichTextLabel.visible = false
func _input(event): #use if key pressed
	if Input.is_action_pressed("shoot_bow") and can_interact == true:
		$RichTextLabel.visible = false
		$DialogBox.visible = true
		#var dialog = DIALOG.instance()
		#get_parent().add_child(dialog)
