extends Popup
#tab 1
onready var zoom_slider = get_node("SettingsTabs/Video/ZoomSlider")
#tab 2
onready var toggle_mute = get_node("SettingsTabs/Music/MuteOnOff")
onready var master_slider = get_node("SettingsTabs/Music/MasterSlider")
onready var music_slider = get_node("SettingsTabs/Music/MusicSlider")

#tab 1 Video
func _on_ZoomSlider_value_changed(value):
	GameSave.camera_zoom = value
	var zoom_level = value * .01
	HUD.update_fov(Vector2(zoom_level,zoom_level))

#tab 2 Music
func _on_MuteOnOff_toggled(button_pressed):
	HUD.MuteOrUnmute()

func _on_MasterSlider_value_changed(value):
	GameSave.master_vol = value
	HUD.update_master_vol(value)

func _on_MusicSlider_value_changed(value):
	GameSave.music_vol = value
	HUD.update_music_vol(value)

#on backbutton pushed, GameSave.SaveOptionsData

