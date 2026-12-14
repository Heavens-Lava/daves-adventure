extends KinematicBody2D

var fireball_movement = Vector2()
#var decceleration = 20
var gravity = .001
var speed = 1.5
var fire_detect_player = null
var distance_from_enemy
var fireball_position_from_spawn = 0
var direction_20 #adds or subtracts 20 from start of collision box which switches position based off sprite, to recenter position
func _ready():
	if GlobalSingleton.spawn_direction_from_skeleton < 0:
			$spriteFireball.flip_h = false
	if GlobalSingleton.spawn_direction_from_skeleton > 0:
			$spriteFireball.flip_h = true
	if $spriteFireball.flip_h == false:
		direction_20 = 20
	if $spriteFireball.flip_h == true:
		direction_20 = -20
	
	if fire_detect_player != null: #retrieves this variable from line 151 from skeleton.gd
		distance_from_enemy = (fire_detect_player.position.x - direction_20) - position.x
		#find distance by subtracting player position by skeletons position
		#print(str(fire_detect_player.position.x) + " player position")
		#print(str(position.x) + " skeletons position")
	#print(str(distance_from_enemy) + "is distance from enemy,  line 17 fireball.gd") 
func _physics_process(delta):
	###############fireball movement#####################
	if distance_from_enemy != null:
		if distance_from_enemy < 0:
			fireball_movement.x = speed * -1
			$spriteFireball.flip_h = true
		elif distance_from_enemy >= 0:
			fireball_movement.x = speed * 1
			$spriteFireball.flip_h = false
		fireball_movement.y += gravity
		position += fireball_movement #move fireball
	
	###############fireball alive and burnout########################
	if GlobalSingleton.fireball_instance_alive == false: #set to false in player script when getting struck
		queue_free()
	
	fireball_position_from_spawn += fireball_movement.x #when fireball moves to +-200 from spawn, burnout
	fireball_burnout()
func fireball_burnout():
	#print(fireball_position_from_spawn)
	if fireball_position_from_spawn <= -200 or fireball_position_from_spawn >= 200:
		queue_free()



func _on_Damage_Area_body_entered(body):
	if body is Player:
		if fire_detect_player.is_dashing(): return #exit out of function if dashing
		body.player_health -= 25
		GlobalSingleton.fireball_instance_alive = false
		fire_detect_player.player_damage_animation()
		fire_detect_player.soundfireballhurt.play(0)
		queue_free()
