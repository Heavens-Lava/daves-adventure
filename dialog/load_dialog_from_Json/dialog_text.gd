extends Node

var dialog_2 = 2
var dialog_array = []

var dialog_level_5 = [
	'So you escaped',
	'The knight has sent me crush you',
	'prepare to die',
	'uhhhggg',
	'your tough',
	'see if you can survive this!',
	'Meteor Shower!'
]

var dialog_dictionary = {
	"dialog_2" : dialog_2, #dialog number
	"level_5_dialog_array" : dialog_level_5, #gets the current level at the moment of save
	"name" : name,
	"script" : get_script().get_path()
	}

func _ready():
	save_dialog_json_file()
	
func load_dialog_text():
	var load_dialog_file = File.new()
	load_dialog_file.open("res://dialog/load_dialog_from_Json/dialog.json", File.READ)
	while load_dialog_file.get_position() < load_dialog_file.get_len(): #read line by line
		var dialog_text_data = parse_json(load_dialog_file.get_line()) #store line
		load_temp_data_back_into_variables(dialog_text_data)
	load_dialog_file.close()
	
	return dialog_array
	
func load_temp_data_back_into_variables(loaded_data):
	dialog_array = loaded_data.level_5_dialog_array
	
func save_dialog_json_file():
	var file = File.new()
	file.open("res://dialog/load_dialog_from_Json/dialog.json", File.WRITE)
	file.store_line(to_json(dialog_dictionary))
	file.close()


