extends Node2D

func _ready():
	if GlobalSingleton.multiplayer_mode == true:
		if Server.is_lobby_host == false:
			$client_waiting_screen.show()
		if Server.is_lobby_host == true:
			$client_waiting_screen.hide()

func _physics_process(_delta):
	if $soundMenuMusic.playing == false:
		$soundMenuMusic.play(0)
		
	GlobalSingleton.is_player_loaded = false
	



func _on_Menu_Options_pressed():
	$OptionsMenu.popup()
