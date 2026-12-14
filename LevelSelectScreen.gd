extends Node2D

export (PackedScene) var Level_Select_Button
export (int) var total_levels = 0
export (NodePath) var grid

#var levels_unlocked = []
#var level_name_int = 0

func _ready():
	
	grid = get_node(grid)
	for levels in range(0, total_levels): #0, 4 
		generate_buttons(levels) #(levels + 1) #if starting at first level, levels hold a single integer 
	disable_buttons_if_level_locked()
#	levels_unlocked.resize(total_levels)
#	print(levels_unlocked.size())
#	#levels_unlocked[0] = 3
#	for levels in levels_unlocked:
#		levels_unlocked[level_name_int] = level_name_int
#		level_name_int += 1
#
#	print(levels_unlocked) 
#	#print(levels_unlocked[0]) #prints out 0
	
	#if !total_levels <= 10:
	column_size()
		
func generate_buttons(name : int):
	var new_button = Level_Select_Button.instance()
	new_button.set_name(str(name)) #change nodes name 
	new_button.set_text("Level " + str(name))
	new_button.level_path = ("res://Level " + str(name) + ".tscn")
	grid.add_child(new_button)
	
func disable_buttons_if_level_locked():
	for button in grid.get_children(): #loop 5 times
		if int(button.name) > GameSave.levels_unlocked:
			button.disabled = true

	
	
func column_size():
	if total_levels % 2 == 0: #if even
		grid.columns = total_levels/2
	else:
		#grid.columns = total_levels/2 + 1
		grid.columns = 6
