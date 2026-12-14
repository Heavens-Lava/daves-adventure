extends Position2D

onready var potion = preload("res://Potion.tscn")

func drop_potion():
	randomize()
	#var random_number1 = rand_range(1, 3)
	var random_number2 = randi()%3+1 #pick a random number from 1 and 3, including 1
	if random_number2 == 2:
		var potion_instance = potion.instance()
		potion_instance.position = get_parent().position
		get_parent().get_parent().add_child(potion_instance)
		randomize()
