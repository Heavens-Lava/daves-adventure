extends KinematicBody2D

const key = preload("res://Key.tscn")
const homing_meteor = preload("res://HomingMeteor.tscn")
const falling_meteor = preload("res://falling_meteor.tscn")
var meteor
var change_meteor_position = false

var direction_x = -1 #spawn facing right
var skeleton_wizard_health = 20
###player properties
var player_properties = null

###knight change state properties================
var enter_state_setup = false #used for when wizard first enters a state to run code once
var old_state

var stage_changed = false
var position_changed = false
var old_position
var meteor_sent = 0
###knight state variables================
enum {
	invisible,
	idle,
	summon_homing_meteor
	meteor_shower,
	}
	
var state

func _ready():
	$skeleton_health_bar.visible = false
	$detect_player_arrows.monitoring = false
	old_position = position_changed
	state = invisible
	$AnimatedSprite.flip_h = true
	position.x = 280
	position.y = 67
	
	old_state = state
	
func _physics_process(delta):
	$skeleton_health_bar.value = skeleton_wizard_health
	go_to_stage_2_if_wizard_health_falls_below_7()
	open_gate_if_wizard_health_is_0()
	if player_properties != null:
		change_sprite_off_direction()
	
	if old_state != state:
		print(str(old_state) + " is old state")
		old_state = state
		enter_state_setup = false
		print(str(state) + " is new state")
		
	match state:
		idle:
			if enter_state_setup == false:
				enter_state_setup = true
				$AnimationPlayer.play("idle")
				
				if skeleton_wizard_health > 12:
					yield(get_tree().create_timer(1.5), "timeout")
					print("change state to summon")
					state = summon_homing_meteor
				
		summon_homing_meteor:
			if enter_state_setup == false:
				$AnimationPlayer.play("homing_meteor")
				yield($AnimationPlayer, "animation_finished")
				$AnimationPlayer.play("idle")
				meteor_sent += 1
				if meteor_sent == 2:
					enter_state_setup = true
					meteor_sent = 0
				
			if is_instance_valid(meteor) == false and enter_state_setup == true: #if no more meteors, and enter state already done
				if position_changed != old_position:
					old_position = position_changed
					enter_state_setup = false
					return
					
				elif position_changed == old_position:
					if position_changed == old_position: #and position_changed == false:
						position.x = 250
						position.y = 67
						position_changed = true
						
					if position_changed == old_position: #and position_changed == true:
						position.x = 482
						position.y = 67
						position_changed = false
					
		meteor_shower:
			if enter_state_setup == false:
				$AnimationPlayer.play("meteor_shower")
				enter_state_setup = true
func summon_homing_meteor():
	#if meteor == null: # this line of code will make it so only one will spawn at a time
	meteor = homing_meteor.instance()
	meteor.player_properties = player_properties
	if change_meteor_position == false:
		meteor.position.x = 400
		meteor.position.y = -10
		get_parent().add_child(meteor)
		change_meteor_position = true
		
	elif change_meteor_position == true:
		meteor.position.x = 250
		meteor.position.y = -10
		get_parent().add_child(meteor) 
		change_meteor_position = false
		
func meteor_shower():
	randomize()
	var spawn_location = Vector2()
	var meteors = 0
	while meteors < 4:
		var meteor_fall = falling_meteor.instance()
		spawn_location.x = rand_range(190, 510) #randi_range is range between integers, rand_range is anything
		spawn_location.y = rand_range(-355, -375)
		meteor_fall.position = spawn_location
		get_parent().add_child(meteor_fall)
		meteors += 1
#########direction functions################
func find_direction():
	if player_properties != null:
		var distance_from_player_x = player_properties.position.x - position.x
		direction_x = sign(distance_from_player_x)
		return direction_x
		
func change_sprite_off_direction():
	var direction = find_direction()
	if direction > 0:
		$AnimatedSprite.flip_h = false
	elif direction < 0:
		$AnimatedSprite.flip_h = true
###############below are functions for scene animation######################
	
func _on_Area_Trigger_triggered(): #area trigger will signal the skeleton after tree timer times out
	get_parent().get_node("ScenePlayer").play("Boss_Scene")
	
func play_intro_animation():
	$AnimationPlayer.play("appears")
	yield($AnimationPlayer, "animation_finished")
	$AnimationPlayer.play("idle_big")
	
func play_outro_animation():
	$AnimationPlayer.play("fade_out")
	$DialogBox.visible = false
	$skeleton_health_bar.visible = false
func reset_skeletons_properties():
	position.x = 482
	position.y = 67
	$AnimationPlayer.play("reset_properties")
	yield($AnimationPlayer, "animation_finished")
	state = idle

func _on_detect_player_body_entered(body):
	if body is Player:
		player_properties = body
	
######################wizard damage and stage changing functions###################
func _on_detect_player_arrows_body_entered(body):
	if body.has_method("free_arrow"):
		if $DialogBox.visible == false:
			skeleton_wizard_health -= 1
			body.free_arrow()

func go_to_stage_2_if_wizard_health_falls_below_7():
	if skeleton_wizard_health <= 6:
		if stage_changed == false:
			if is_instance_valid(meteor) == true:
				meteor.queue_free()
			get_parent().get_node("ScenePlayer").play("stage_2")
			GlobalSingleton.turn_off_player_controls = true
			state = idle
			stage_changed = true


func open_gate_if_wizard_health_is_0():
	if skeleton_wizard_health <= 0:
		get_parent().get_node("Lever_gate_2/Lever_Gate").open_wall()
		queue_free()
	
func change_skeletons_state_to_meteor_shower():
	state = meteor_shower
	
