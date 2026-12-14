extends Area2D
var player_properties
var safety_net
func _on_fallzone_body_entered(body):
	if body != null:
		player_properties = body
		player_properties.position = GlobalSingleton.last_position_on_ground
		player_properties.player_health -= 15
		if player_properties.player_health > 0:
			$soundHeartbeat.play()
		
