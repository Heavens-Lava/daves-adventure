extends Node

var save_data = {}

func _ready():
	save_data = get_data()

func get_data():
	var file = File.new()
	if not file.file_exists("user://Savegame.json"):
		save_data = {"Player_name": "Unnamed"}
		save_game()
		
	file.open("user://Savegame.json",File.READ)
	var save_content = file.get_as_text()
	var data = parse_json(save_content)
	save_data = data
	file.close()
	return(data)
	
func save_game():
	var save_game = File.new()
	save_game.open("user://Savegame.json", File.WRITE)
	save_game().store_line(to_json(save_data))
