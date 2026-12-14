extends TextureRect
onready var items_visible = get_parent()
onready var bow_icon_visible = items_visible.get_child(0)
func _ready():
	#print(get_parent().get_child(0))
	visible = true
	#bow_icon.visible = true
	set_modulate(Color(1,1,1,0))
func _physics_process(_delta):
	if GlobalSingleton.key_founded == []:
		set_modulate(Color(1,1,1,.30))
	else:
		set_modulate(Color(1,1,1,1))
	if GlobalSingleton.bow_founded == []:
		bow_icon_visible.set_modulate(Color(1,1,1,0))
	else:
		bow_icon_visible.set_modulate(Color(1,1,1,1))
