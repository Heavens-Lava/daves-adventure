extends CanvasLayer

onready var items_icon = get_node("Item icons")
onready var button_controls = get_node("ButtonControls")
onready var hud_health_bar = $ProgressBar

signal fov_setting_updated(value)
signal fov_updated(value)

var player = preload("res://Player.tscn").instance()

func _physics_process(_delta):
			#$ProgressBar.value = 
	
	$health.text = str($ProgressBar.value)
	
	if get_tree().get_current_scene().get_name() == "MainTitleScreen" \
	or get_tree().get_current_scene().get_name() == "IntroTransitionScreen" \
	or get_tree().get_current_scene().get_name() == "MultiplayerScreen" \
	or get_tree().get_current_scene().get_name() == "GameModeSelectScreen" \
	or get_tree().get_current_scene().get_name() == "LevelSelectScreen" \
	or get_tree().get_current_scene().get_name() == "Credit_screen" \
	or get_tree().get_current_scene().get_name() == "Credit_screen2"\
	or get_tree().get_current_scene().get_name() == "WaitingLobby":
		
		items_icon.visible = false
		$ProgressBar.visible = false
		$health.visible = false
		
	else:
		items_icon.visible = true
		$ProgressBar.visible = true
		$health.visible = true
		
func MuteOrUnmute():
	if AudioServer.is_bus_mute(0) or AudioServer.is_bus_mute(1): 
		AudioServer.set_bus_mute(0, false)
		AudioServer.set_bus_mute(1, false)
	elif AudioServer.is_bus_mute(0) == false or AudioServer.is_bus_mute(1) == false:
		AudioServer.set_bus_mute(0, true)		
		AudioServer.set_bus_mute(1, true)

func update_master_vol(vol):
	if vol != null:
		AudioServer.set_bus_volume_db(0, vol)  #0 is the first index 'Master'
	#AudioServer.set_bus_mute(value)
func update_music_vol(vol):
	if vol != null:
		AudioServer.set_bus_volume_db(1, vol)

func update_fov(value):
	emit_signal("fov_updated", value)	
