extends Node2D

onready var current_position = position.y
# Called when the node enters the scene tree for the first time.
func _ready():
	
	if self.name in GlobalSingleton.key_founded:
		queue_free()
	#print(GlobalSingleton.key_founded)
	"res://Music/achievement.wav"
func _on_Area2D_body_entered(_body):
	print("key obtained")
	if (position.y) > (current_position - 10): #allows keys position to move only once
		position.y -= 10
	$soundKey.play(.3)
	yield($soundKey,"finished")
	
	if GlobalSingleton.key_founded == []:
		GlobalSingleton.key_founded.append(self.name)
		queue_free()
		
