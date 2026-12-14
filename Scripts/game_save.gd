extends Node

export var data : Dictionary = {}
var savelevel_filename = "user://save_level.save" #store current level being played to be loaded at anytime
var saveassets_filename = "user://save_assets.save" #store all current objects in level
const OPTIONS_SAVEFILE = "user://save_options.save"

var levels_unlocked
var levels_unlocked_save_filename = "user://save_unlocked_levels.save" #stores permaneant levels unlocked to access in level select screen

#export(Vector2) var player_position
var level_loaded = false

var music_vol
var master_vol
var camera_zoom

var options_data: Dictionary = {}
	
func _ready():
	load_unlocked_levels()
	load_options_data()

func load_options_data():
	print("previous player options have been loaded, L21 game_save.gd")
	var default = 10
	var file = File.new()
	if not file.file_exists(OPTIONS_SAVEFILE):#if doesnt exist, create default dictionary
		print("created new file with default dictionary")
		music_vol = -9 #default settings
		master_vol = -9
		camera_zoom = 25
		save_options_data()
	#else	
	file.open(OPTIONS_SAVEFILE, File.READ) #otherwise, load data from text file  
	options_data = parse_json(file.get_line()) #store it back into options_data
	print(options_data)
	HUD.update_master_vol(options_data.master_vol) #pass the stored dictionary and update
	HUD.update_music_vol(options_data.music_vol) 
	HUD.update_fov(options_data.camera_zoom)
	file.close()

func save_options_data():
	var file = File.new()
	file.open(OPTIONS_SAVEFILE, File.WRITE)
	options_data = {"music_vol": music_vol,
					"master_vol": master_vol,
					"camera_zoom": camera_zoom}
	file.store_line(to_json(options_data))
	file.close()
	print("Saved current options")

func return_level_unlocked_in_a_dictionary(): #store levels_unlocked in a dictionary, with a dict var named "Max_Level_Unlocked
	var level_unlocked_dictionary: Dictionary = {
		"filename" : get_filename(), 
		"Max_Level_Unlocked" : levels_unlocked
	}
	return level_unlocked_dictionary
	
func save_levels_unlocked(): #will done in a next_level function first checking if a new level has been unlocked before saving
	print("--new level unlocked--") #if no new level unlocked, save will not happen to overwrite
	var level_unlocked_file = File.new()
	level_unlocked_file.open(levels_unlocked_save_filename, File.WRITE)
	print(str(level_unlocked_file) + " " + levels_unlocked_save_filename)
	var stored_levels_unlocked = return_level_unlocked_in_a_dictionary()
	level_unlocked_file.store_line(to_json(stored_levels_unlocked))
	print("--level unlock stored --")
	print(str(stored_levels_unlocked) + "is stored levels unlocked")
	level_unlocked_file.close()
	
func load_unlocked_levels():
	var load_file = File.new()
	if not load_file.file_exists(levels_unlocked_save_filename): #if save_filename doesnt exist
		print("error! we dont have a save file to load")
		print("levels unlocked = 0")
		levels_unlocked = 0
		return
		
	load_file.open(levels_unlocked_save_filename, File.READ)
	while load_file.get_position() < load_file.get_len(): #read line by line
		var varData = parse_json(load_file.get_line()) #store in node data
		var unlocked_level_data = load(varData.filename) #load an instance in level load
		print(str(varData) + " has finished loading")
		load_into_levels_unlocked(varData)
	load_file.close()
	
func load_into_levels_unlocked(unlocked):
	levels_unlocked = unlocked.Max_Level_Unlocked
	print(str(levels_unlocked) + " is levels unlocked and loaded")
	
##################these save functions are used when save or load button is pressed#############
	
func save_game(): #used to save current progress in a level
	print("--starting save--")
	save_current_level()
	save_all_assets_in_group()	
	print("--done saving--")
func save_current_level(): #save the level scene first, store in file, close then store other assets in another file
	var save_level = File.new() 
	save_level.open(savelevel_filename, File.WRITE)
	print(str(save_level) + " " + savelevel_filename)
	var levelnode = get_tree().current_scene
	#for individual_level in levelnode: #this will need to be fixed outside of group
	if levelnode.filename.empty(): #if empty-- used to check if the node is an instanced scene to load
		print(str(levelnode) + " has no current saves") #skip, go to next node
			#break	#exits execution of the current for loop
	if !levelnode.has_method("save_nodes_details"): #if node doesnt have this function
		print(str(levelnode) + " doesnt have a function called: save_nodes_details")
	var node_details_line = levelnode.save_nodes_details() #access node in group, access a function in player, store in node_details
	save_level.store_line(to_json(node_details_line)) #save stats in json format
	print(str(levelnode) + " current level saved, L18 game_save")
	print(node_details_line)
	save_level.close()
	
func save_all_assets_in_group():
	var save_assets_file = File.new() #create a new file to put a new save into
	save_assets_file.open(saveassets_filename,File.WRITE) #write permissions, access a file named save_game.save
	print(str(save_assets_file) + " " + saveassets_filename) # _file:2315 random number
	#save the nodes in a group, which when loading will load these saved nodes instead of the default notes when level is loaded
	var saved_nodes = get_tree().get_nodes_in_group("Saved") #all nodes in this group 
	print(str(saved_nodes) + " all nodes being saved") #[player:[kinematicbody2d:1870]
	#if node in saved_nodes ==
	for node in saved_nodes: #get each node in saved_nodes, each line saves a different node in saved_nodes
		#print(str(node) + " each node being saved")	
		if node.filename.empty(): #if empty-- used to check if the node is an instanced scene to load
			continue #skip, go to next node
			#break	#exits execution of the current for loop
		if !node.has_method("save_nodes_details"): #if node doesnt have this function
			continue #skip 
			
		var node_details_line: Dictionary = node.save_nodes_details() #access node in group, access a function in player, store in node_details
		save_assets_file.store_line(to_json(node_details_line)) #save stats in json format
		#print(node.name + " saved details is " + str(node_details_line))#all stats are stored
	save_assets_file.close() #data is saved to a file named save_assets.save, data is saved in alphabetical order
	
#func _notification(what):
	#if what == MainLoop.NOTIFICATION_WM_QUIT_REQUEST or what == MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST: #2 mobile back button
		#save_game()
func load_game():
	delete_current_level() #delete current level first
	load_level()
	Delete_current_assets_and_load_saved_assets()
func delete_current_level():
	print("-----delete_current_level-----")
	var delete_players_current_scene = get_tree().current_scene
	var root = get_tree().get_root()
	root.remove_child(delete_players_current_scene)
	delete_players_current_scene.call_deferred("free")
	for children in get_parent().get_children():
		print(children)
	print(str(delete_players_current_scene) + " has been deleted")
	print("-----removed child and deleted level scene-----")
func load_level():
	level_loaded = true
	
	var load_saved_level_file = File.new() #create or check to see if file exist
	if not load_saved_level_file.file_exists(savelevel_filename): #if save_filename doesnt exist
		print("error! we dont have a save file to load")
		return
	
	load_saved_level_file.open(savelevel_filename,File.READ) #open
	while load_saved_level_file.get_position() < load_saved_level_file.get_len(): #read line by line
		var nodeData = parse_json(load_saved_level_file.get_line()) #store in node data
		var level_load = load(nodeData.filename).instance() #load an instance in level load
		level_load.set_name(nodeData.name) 
		get_node(nodeData["parent"]).add_child(level_load) #loading done
		print("-----load level scene and add as child-----")
		print(str(nodeData["parent"]) + " is parent of " + nodeData.filename)
		print(str(nodeData.name) + " has finished loading")
		print(str(nodeData) + " " + nodeData.name + " contents")
	load_saved_level_file.close()
	
	for children in get_parent().get_children():
		print(str(children) + " is a child of " + str(get_parent()))
	var current_level = get_parent().get_child(get_parent().get_child_count() - 1)
	get_tree().change_scene(str(current_level))
	get_tree().current_scene = current_level #very important to change scene name here
	print("-----current scene changed to " + str(get_tree().current_scene) + ", done loading level-----")
	
func Delete_current_assets_and_load_saved_assets():
	var load_file = File.new() #check for existing file, and not crash if it doesnt with return
	if not load_file.file_exists(saveassets_filename): #if save_filename doesnt exist
		print("error! we dont have a save file to load")
		return #exit/stop the function if file doesnt exist
		
	var saved_nodes = get_tree().get_nodes_in_group("Saved") #retrieve nodes in group "Saved" -player
	print("-----" + str(saved_nodes) + " current nodes in [saved]  group, nodes deleted-----") 								
	for node in saved_nodes: #after getting the old node, 
		node.get_parent().remove_child(node)
		node.call_deferred("free") #delete the current node so when game loads, there will be no duplicates
		
	#/below is the code that will now load the old nodes and stats after default nodes have been deleted
	load_file.open(saveassets_filename,File.READ) #open
	##print(load_file.get_len()) #print integer value that represents how many letters in file
	#read line by line, looping if position is less than length
	while load_file.get_position() < load_file.get_len():# if our position starting at line 0(first line) is less than length of file
		var nodeData = parse_json(load_file.get_line()) #convert json file format into dictionary value to go in a variable
		var player_load = load(nodeData.filename).instance() #loads the data starting at the first data "filename"
		#--check, get_tree().get_root().add_child(player_load), dont add child to root, must be child of scene level so this code wont work
		get_node(nodeData["parent"]).add_child(player_load) #this will add node back into game as child of parent
		if nodeData["script"] == "res://Scripts/Player.gd":
			GlobalSingleton.is_player_loaded = true #used in dash_meter.gd 
			print("-----assets being loaded, " + str(player_load) + "-----")
			print(str(nodeData["parent"]) + " is parent of " + nodeData.filename)
		player_load.load_save_stats(nodeData)
	load_file.close()
	print("-----file closed, done loading assets-----")
