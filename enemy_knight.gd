extends KinematicBody2D
#onready var animation_tree = get_node("AnimationPlayer")
#onready var animation_mode = animation_tree.get("Parameters/Playback")
const bat = preload("res://bat fairy.tscn")
const key = preload("res://Key.tscn")
###knight properties
export var direction = -1 #spawn facing left
var knights_speed = 37
var knight_movement = Vector2()
var knight_health = 10
###player properties
var player_properties = null
var player_position_a
var player_position_b
###knight change state properties================
var timer_already_called = false #used to get timer to work in physics process
var change_state = false
var within_attack_range = false
var knight_already_attacked = false
var player_got_hit
var arrow_properties
var distance_from_knight
var arrows_position
var player_time_reached = false
var knight_already_summoned = false
var knight_has_already_been_hit = false
var temp_health
###knight state variables================
enum {
	IDLE,
	CHASE_WITH_SHIELD,
	ATTACK_1,
	ATTACK_2,
	EXHAUSTED,
	BLOCK,
	SUMMON_BATS
	}
var state

#onready var animations = $AnimationPlayer
#onready var states = $state_manager
#after he attacks, he gets tired, u can jump over him and attack him from behind
#some platforms drop, bats can hit you off, when he does all his attacks he will be exhausted,
#below 35% health he does a rush attack

func _ready():
	state = IDLE
	GlobalSingleton.bats_dead = 0
	$knight_damaged_area.monitoring = false
func _physics_process(delta: float) -> void:
	if knight_health <= 0:
		var key_position = position
		var key_instance = key.instance()
		key_instance.position = key_position
		get_parent().add_child(key_instance)
		
		var door = get_parent().get_node("Door")
		door.visible = true
		queue_free()
	state_label_text()
	interpolate_players_position_after_getting_hit(delta)
	#these functions change state on the fly if conditions are met
	if state != EXHAUSTED:
		change_state_if_bats_are_killed()
		change_knights_state_if_arrow_is_valid()
		change_knights_state_if_player_on_platform()
	$knight_health.value = knight_health
	if $knight_health.value == $knight_health.max_value:
		$knight_health.visible = false
	else:
		$knight_health.visible = true
	#state properties================================================================
	match state:
		IDLE: 
			$AnimationPlayer.play("IDLE") #$AnimationTree2.set("parameters/from_idle/current", 0)
			knight_already_attacked = false
			if player_properties != null:
				player_got_hit = player_properties.player_health - 20
			if change_state == true:
				change_state = false
				state = CHASE_WITH_SHIELD
			if player_properties != null and timer_already_called == false and state == IDLE: #set to false by default, this line will pass once
				$Timer.start() 
				timer_already_called = true		
		CHASE_WITH_SHIELD:
			$AnimationPlayer.play("WALKING") #$AnimationTree2.set("parameters/from_idle/current", 1)
			detect_player_and_move_towards()
			if within_attack_range == true:
				state = ATTACK_1
		ATTACK_1:
			knight_attack_phase()
		ATTACK_2: #rush attack
			pass
		BLOCK:
			if distance_from_knight != null:
				if distance_from_knight < 40 and distance_from_knight > -40:
					if arrow_properties.has_method("free_arrow") and arrow_properties != null:
						$AnimationPlayer.play("SHIELD")
						print("arrow freed, from block")
						arrow_properties.free_arrow()
						yield($AnimationPlayer, "animation_finished")
						arrow_properties = null
						#yield(get_tree(), "physics_frame")
						if arrow_properties == null:
							state = IDLE
							print("state changed from block to idle")
		EXHAUSTED: #vulnerable
			if knight_has_already_been_hit == false: 
				temp_health = knight_health - 3
				$AnimationPlayer.play("exhausted")
				yield($AnimationPlayer, "animation_finished")
				knight_has_already_been_hit = true
				$knight_damaged_area.monitoring = true
			if knight_health <= (temp_health):
				GlobalSingleton.bats_dead = 0
				knight_already_summoned = false
				knight_has_already_been_hit = false
				state = IDLE
				print("hit")
		SUMMON_BATS:
			if knight_already_summoned == true: #and is_instance_valid(GlobalSingleton.new_summoned_bat_1) == true:
				state = IDLE
				print("state changed to idle from summon")
			elif knight_already_summoned == false and get_tree().get_nodes_in_group("instance").size() <= 1: #if size is less then 2, as first node in group count as 0
				$soundSummon.play(0)
				$AnimationPlayer.play("summon_bats")
				yield($AnimationPlayer, "animation_finished")
				GlobalSingleton.new_summoned_bat_1 = bat.instance()
				GlobalSingleton.new_summoned_bat_2 = bat.instance()
				if get_tree().get_nodes_in_group("instance").size() <= 0:
					$soundSummon2.play(0)
					get_parent().add_child(GlobalSingleton.new_summoned_bat_1)
					get_parent().add_child(GlobalSingleton.new_summoned_bat_2)
					GlobalSingleton.new_summoned_bat_1.add_to_group("instance")
					#print(get_tree().get_nodes_in_group("instance").size())
					#print(get_tree().get_nodes_in_group("instance"))
					GlobalSingleton.new_summoned_bat_1.position.x = -70
					GlobalSingleton.new_summoned_bat_1.position.y = 0
					GlobalSingleton.new_summoned_bat_2.position.x = 30
					GlobalSingleton.new_summoned_bat_2.position.y = 0
					player_time_reached = false
					knight_already_summoned = true
					state = IDLE
func knight_attack_phase():
	if change_state == true: #after attacking, change state to idle
		change_state = false
		state = IDLE
	elif knight_already_attacked == false: #attack once, then change state
		player_got_hit = player_properties.player_health - 20
		$AnimationPlayer.play("ATTACK_1") #$AnimationTree2.set("parameters/from_idle/current", 2)
		yield($AnimationPlayer, "animation_finished")
		$soundSword1.play()
		knight_movement.x = 0
		knight_movement.y = 0
		change_state = true
		knight_already_attacked = true #reset to false in idle state
		
func _on_AnimationPlayer_animation_finished(ATTACK_1):
	if within_attack_range == true:
		knight_attacked_player()

func knight_attacked_player():
	player_properties.player_health -= 20
	
func _on_Timer_timeout():
	timer_already_called = false
	$Timer.stop()
	change_state = true
func state_label_text():
	if state == IDLE:
		$Current_state.text = "IDLE"
	elif state == CHASE_WITH_SHIELD:
		$Current_state.text = "CHASE"
	elif state == ATTACK_1:
		$Current_state.text = "ATTACK_1"
	elif state == BLOCK:
		$Current_state.text = "BLOCK"
	elif state == EXHAUSTED:
		$Current_state.text = "EXHAUSTED"
	elif state == SUMMON_BATS:
		$Current_state.text = "SUMMON_BATS"
func _on_detect_player_area_body_entered(body):
	if body.has_method("player_damage_animation"):
		player_properties = body
		#print(player_properties)
func _on_detect_player_area_body_exited(body):
	if body != self:
		player_properties = null
func find_direction():
	if knight_movement.x < 0:
		direction = -1
	if knight_movement.x > 0:
		direction = 1
func change_sprite_direction_based_off_direction():
	if direction == -1:
		$"$animatedKnight".flip_h = true
	elif direction == 1:
		$"$animatedKnight".flip_h = false
func detect_player_and_move_towards():
	if player_properties != null:
		knight_movement.x = position.direction_to(player_properties.position).x #.99 or -.99
		knight_movement.y = 0
		find_direction() #line 46
		change_sprite_direction_based_off_direction() #line 51
		knight_movement.x = knight_movement.x * knights_speed 
		knight_movement = move_and_slide(knight_movement, Vector2.UP)
####functions when player is within knights reach
func _on_Knights_Reach_body_entered(body):
	if get_collision_mask() == 1:
		if body != self:
			within_attack_range = true
			#print("within_attack_range set to " + str(within_attack_range))
func _on_Knights_Reach_body_exited(body):
	if get_collision_mask() == 1:
		within_attack_range = false
		#print("within_attack_range set to " + str(within_attack_range))
func _on_detect_arrow_body_entered(body):
	if body.has_method("free_arrow"):
		arrow_properties = body
		print(str(arrow_properties) + " arrow") 
func interpolate_players_position_after_getting_hit(delta):		
	if within_attack_range == true and player_properties.player_health == player_got_hit and player_properties != null:
		player_position_a = player_properties.position.x
		player_position_b = player_properties.position.x + (20 * direction)
		player_properties.position.x = lerp(player_properties.position.x, player_position_b, (delta * 30)) #interpolate
		player_properties.position.y -= 10
		if player_properties.has_method("player_damage_animation"):
				player_properties.player_damage_animation()
func change_knights_state_if_arrow_is_valid():
	if is_instance_valid(arrow_properties) == false:
		arrow_properties = null
	if arrow_properties == null:
		arrows_position = null
		distance_from_knight = null
	elif state != EXHAUSTED:
		arrows_position = arrow_properties.position.x
		distance_from_knight = arrows_position - position.x
		if distance_from_knight < 50 and distance_from_knight > -50 and is_instance_valid(arrow_properties) == true:
			#print("state changed to block")
			state = BLOCK
func change_knights_state_if_player_on_platform():
	if player_time_reached == true and knight_already_summoned == false:
		print("state changed to summon bats L225")
		state = SUMMON_BATS
func _on_Summon_bats_Area_body_entered(body):
	if knight_already_summoned != true:
		$if_within_area_after_3.start()
	

func _on_if_within_area_after_3_timeout():
	player_time_reached = true
	print("state changed to summon bats")


func _on_detect_arrow_body_exited(body):
	pass # Replace with function body.


func _on_Summon_bats_Area_body_exited(body):
	$if_within_area_after_3.stop()
	
func count_bats():
	if is_instance_valid(GlobalSingleton.new_summoned_bat) == true:
		var bat_count = 0
		var children = get_parent().get_children()
		GlobalSingleton.new_summoned_bat.set_meta("type", "enemy")
		for enemies in children:
			if enemies.get_meta("type") == "enemy":
				bat_count += 1
				print("bat count so far: " + str(bat_count))
				#print(GlobalSingleton.new_summoned_bat.has_meta("type")) #return true or false
func change_state_if_bats_are_killed():
	if knight_already_summoned == true and GlobalSingleton.bats_dead == 2:
		state = EXHAUSTED
		
func play_exhaust_2():
	$AnimationPlayer.play("exhausted_2")


func _on_knight_damaged_area_body_entered(body):
	if body.has_method("free_arrow"):
		body.free_arrow()
		knight_health -= 1
		$knight_damaged_area.monitoring = false
func _on_AnimationPlayer_exhausted_finished(exhausted):
	print("onto next")
	$AnimationPlayer.stop()
	$AnimationPlayer.play("exhausted_2")
