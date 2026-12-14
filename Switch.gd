extends Area2D

var is_switch_on = false
var player_in_zone = false

#this variable is unnecessary but used with save_game.gd
var switch_triggered = false

func _ready():
	$AnimatedSprite.play("off")

func _physics_process(_delta):
	#this is unnecessary for switch to work, but is used by save_game.gd to store the variable 'is_switch_on' to be used when loading
	if switch_triggered == false:
		if is_switch_on == false:
			switch_off()
		elif is_switch_on == true:
			switch_triggered = true #this is used once when switch is first triggered and never again for when scene is reloaded and the variable is changed by game_save
			switch_on()
	#############################################
	#switch logic starts here
	if player_in_zone == true and Input.is_action_just_pressed("shoot_bow"):
		if is_switch_on:
			switch_off()
		else:
			switch_on()
		
func switch_on():
	is_switch_on = true
	$AnimatedSprite.play("on")
	if GlobalSingleton.is_player_loaded == true:
		get_parent().get_node("lever_gate_position").get_child(GlobalSingleton.get_lever_gate_child_index).open_wall()
	elif GlobalSingleton.is_player_loaded == false:
		get_parent().get_node("lever_gate_position/Lever_Gate").open_wall()
	
func switch_off():
	is_switch_on = false
	$AnimatedSprite.play("off")
	get_parent().get_node("lever_gate_position/Lever_Gate").lower_wall()

func _on_Switch_body_entered(body):
	if body is Player: #use body.owner to get to parent, for area2d detection
		player_in_zone = true
	
func _on_Switch_body_exited(body):
	if body is Player:
		player_in_zone = false
	
	
	
func save_nodes_details():
	var nodeData: Dictionary = {
		"filename" : get_filename(), #name of node
		"name" : name,
		"parent" : get_parent().get_path(), #gets the current level at the moment of save
		"positionx" : position.x,
		"positiony" : position.y,
		"script" : get_script().get_path(),
		"switch" : is_switch_on
		}
	return nodeData
	
func load_save_stats(loadedData):
	position.x = loadedData.positionx
	position.y = loadedData.positiony
	is_switch_on = loadedData.switch
	name = loadedData.name
