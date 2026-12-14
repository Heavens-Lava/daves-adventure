extends StaticBody2D

var state
var is_risen: bool = false
var state_queue = []

enum states {
	IDLE,
	RISE,
	LOWERED
}
func _ready() -> void:
	state = states.IDLE
	is_risen = false
func _process(delta)-> void:
	match state:
		states.IDLE:
			$AnimationPlayer.play("idle")
		states.RISE:
			if not is_risen:
				$CollisionShape2D.disabled = false
				$AnimationPlayer.play("risen")
				yield($AnimationPlayer, "animation_finished")
				is_risen = true
		states.LOWERED:
			if is_risen:
				$AnimationPlayer.play("lowered")
				yield($AnimationPlayer, "animation_finished")
				$CollisionShape2D.disabled = true
				is_risen = false
	if state_queue.size() > 0:
		var next_state = state_queue.back() #retrieves last element in array, store in 'next_State'			
		if state == next_state:
			return #do nothing, if state didn't end up changing at end of queue
		if next_state == states.LOWERED:
			if state == states.IDLE: #idle is same as lowered state, do nothing
				state_queue.clear()
				return
			if state == states.RISE:
				state = states.LOWERED
				state_queue.clear()
				return
		if next_state == states.RISE: #change states if state is different than current state
			#if current state is open then go to close state if next state is ''closed' state
			state = states.RISE
			state_queue.clear()
		
func rise_wall():
	state_queue.append(states.RISE)
	print(state_queue)				
				
func lower_wall():
	state_queue.append(states.LOWERED)
	print(state_queue)
	
func _on_AnimationPlayer_animation_finished(anim_name):
	#print("animation finished")
	if state == states.LOWERED:
		state = states.IDLE
