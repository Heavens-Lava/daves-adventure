extends Node
class_name StateMachine #state template that will be overriden 
# by a player or other node which requires a state script to change state

var state = null setget set_state
var previous_state = null
var states = {} #state dictionary that can be added to from 'add_state(state_name)'

#onready var parent = get_parent() #same as calling player below
var player: Player
#will be overriden, virtual method

func _ready():
	yield(owner, "ready")
	player = owner as Player #assign a reference to the 'Player' node by using the variable 'player' to call the owner of the node
func _physics_process(delta):
	if state != null: #always checking state before transition or performing state logic
		_state_logic(delta)
		var transition = _get_transition(delta) #store in a variable to later check if null
		if transition != null: #if not null, transition
			set_state(transition)
			
func _state_logic(_delta): #what happens during state, after entering the state
	pass
	
func _get_transition(_delta): #where a 'match state:' will occur to transition to that state
	return null
	
func _enter_state(_new_state, old_state): #what happens when entering a new state (_ready(): )
	pass

func _exit_state(_old_state, new_state):	#what happens right before exiting current state
	pass

#a function to change state, 'new_state' is what state the state_machine is changing into
func set_state(new_state):
	previous_state = state #update state
	state = new_state #when 'state' is changed, 
	
	if previous_state != null: #previous state will be null when game starts 
		_exit_state(previous_state, new_state) #exit previous state before entering a new state
	if new_state != null: #if not entering a state is false
		_enter_state(new_state, previous_state) 
	
func add_state(state_name): #allows to add states to the state dictionary 'states'
	states[state_name] = states.size() #add state and store it with a incrementing integer everytime function is called
