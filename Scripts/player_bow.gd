extends Area2D

func _ready():
	$AnimatedSprite.play("player_bow")
	print(GlobalSingleton.bow_founded)
	if self.name in GlobalSingleton.bow_founded:
		print("bow found in this level already")
		queue_free()
func _on_player_bow_body_entered(body):
	print(get_collision_mask())
	if get_collision_mask() == 1:
		print("bow obtained")
		$soundPickup.play(0)
		yield($soundPickup, "finished")
		if GlobalSingleton.bow_founded != ["player_bow"]:
			GlobalSingleton.bow_founded.append(self.name)
		print(GlobalSingleton.bow_founded)
		queue_free()
		
