extends AnimatedSprite

func _ready():
	
	$Tween.interpolate_property(self, "modulate:a", 1.0, 0.0, 0.5, 3, 1) # 0.5 is the time it takes to tween from visible to invisible
	$Tween.start()									#3 is the transitions in graph, 
													#1 is the ease out, to start quickly and slow down, #0 starts slowly and speeds up
func _on_Tween_tween_completed(object, key):
	queue_free()
