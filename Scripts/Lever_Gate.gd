extends StaticBody2D

var state
var is_opened: bool = false
var state_queue = []
enum states {
	IDLE,
	OPENED,
	CLOSED
}
var triggered: bool = false

func _ready() -> void:
	state = states.IDLE
	is_opened = false
	
func _process(delta)-> void:
	GlobalSingleton.get_lever_gate_child_index = get_index()
	
	match state:
		states.IDLE:
			$AnimationPlayer.play("idle")
		states.OPENED:
			if not is_opened:
				$CollisionShape2D.disabled = true
				$AnimationPlayer.play("opened")
				yield($AnimationPlayer, "animation_finished")
				is_opened = true
		states.CLOSED:
			if is_opened:
				$AnimationPlayer.play("closed")
				yield($AnimationPlayer, "animation_finished")
				$CollisionShape2D.disabled = false
				is_opened = false
	if state_queue.size() > 0:
		var next_state = state_queue.back() #retrieves last element in array, store in 'next_State'			
		if state == next_state:
			return #do nothing, if state didn't end up changing at end of queue
		if next_state == states.CLOSED:
			if state == states.IDLE: #idle is same as CLOSED state, do nothing
				state_queue.clear()
				return
			if state == states.OPENED:
				state = states.CLOSED
				state_queue.clear()
				return
		if next_state == states.OPENED: #change states if state is different than current state
			#if current state is open then go to close state if next state is ''closed' state
			state = states.OPENED
			state_queue.clear()
		
func open_wall():
	state_queue.append(states.OPENED)
				
func lower_wall():
	state_queue.append(states.CLOSED)
	
func _on_AnimationPlayer_animation_finished(anim_name):
	#print("animation finished")
	if state == states.CLOSED:
		state = states.IDLE

func _on_Area_Trigger_PlayerEntered():
	if triggered == false:
		triggered = true
		state = states.CLOSED
	
func _on_Area_Trigger_ready_triggered_objects():
	print("Position set and ready for trigger")
	state = states.OPENED

func save_nodes_details():
	var nodeData: Dictionary = {
		"filename" : get_filename(), #name of node
		"parent" : get_parent().get_path(), #gets the current level at the moment of save
		"positionx" : position.x,
		"positiony" : position.y,
		"script" : get_script().get_path(),
		"state" : state
		}
	return nodeData
	
func load_save_stats(loadedData):
	position.x = loadedData.positionx
	position.y = loadedData.positiony
	state = loadedData.state
