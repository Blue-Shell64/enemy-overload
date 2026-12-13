extends Node2D


@onready var level_root: Node2D = $LevelRoot

func _setup(level_root:Node) -> void:
	var player=level_root.get_node("Player")
	player.died.connect(game_over)
	
func game_over():
	get_tree().reload_current_scene()
	

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
