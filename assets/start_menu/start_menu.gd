## Pantalla de inicio del juego
class_name StartMenu extends Control


@export var kitchen_scene: PackedScene


## Texto de versión y año
@onready var version: Label = %Version

# Botones
@onready var play_button: Button = %PlayButton
@onready var quit_button: Button = %QuitButton


func _ready() -> void:
	# Conecta los botones
	play_button.pressed.connect(to_kitchen)
	quit_button.pressed.connect(get_tree().quit)

	# Texto de la versión del proyecto
	version.text = "%s - %s" % [
		ProjectSettings.get_setting("application/config/version", 0.0),
		Time.get_date_dict_from_system().year
	]


func to_kitchen() -> void:
	get_tree().change_scene_to_packed(kitchen_scene)
