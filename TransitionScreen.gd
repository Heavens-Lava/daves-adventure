extends Node2D


func _ready():
	play_animation()
	
func play_animation():
	$AnimationPlayer.play("Fade_In")

func change_scene():
	get_tree().change_scene("res://GameModeSelectScreen.tscn")
