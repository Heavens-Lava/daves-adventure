extends Area2D

var current_health
var start
var end
var end_2

onready var tween_target = $Tween

func _ready():
	$AnimationPlayer.play("scale")
	start = position
	end = position + Vector2(1.5,-1.5)
	end_2 = position + Vector2(-1.5, -1.5)
	
	startTween()
	
func _physics_process(delta):
	if $soundPotion.playing == true:
		if $soundPotion.get_playback_position() >= .9:
			$soundPotion.stop()
			queue_free()
			
func _on_Potion_body_entered(body):
	if body is Player:
		current_health = body.player_health
		$AnimationPlayer.play("shrink")
		$soundPotion.play(.1)
		if body.player_health < 100:
			if body.player_health == current_health:
				body.player_health += 30
				if body.player_health > 100:
					body.player_health = 100
				
			
func startTween():
	tween_target.start()
	#animate part 1
	tween_target.interpolate_property(self, "position", start, end, 1, Tween.TRANS_LINEAR,Tween.EASE_IN_OUT)
	yield(tween_target, "tween_completed")
	tween_target.interpolate_property(self, "position", end, start, 1, Tween.TRANS_LINEAR,Tween.EASE_IN_OUT)
	yield(tween_target, "tween_completed")
	#animate part 2
	tween_target.interpolate_property(self, "position", start, end_2, 1, Tween.TRANS_LINEAR,Tween.EASE_IN_OUT)
	yield(tween_target, "tween_completed")
	tween_target.interpolate_property(self, "position", end_2, start, 1, Tween.TRANS_LINEAR,Tween.EASE_IN_OUT)
	yield(tween_target, "tween_completed")
	
	
	
	startTween()
			
				
	
			
