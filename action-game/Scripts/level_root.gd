extends Node2D

@export var slime: PackedScene
@export var hud: CanvasLayer
@onready var counter= $HUD/ScoreLabel
var score=0

func _ready() -> void:
	for enemy in get_tree().get_nodes_in_group("slimes"):
		connect_enemy(enemy)
	increase_score()
		
func connect_enemy(enemy:Node) -> void:
	if not enemy.is_in_group("slimes"):
		enemy.add_to_group("slimes")
	enemy.enemy_dead.connect(spawn_enemy)

func spawn_enemy(global_position: Vector2) -> void:
	for i in range(2):
		var new_enemy:=slime.instantiate()
		call_deferred("add_child",new_enemy)
		new_enemy.add_to_group("slimes")
		new_enemy.global_position+Vector2(randi_range(1,100),randi_range(1,100))
		if score>400:
			new_enemy.scale=Vector2(40,40)
		elif score>200:
			new_enemy.scale=Vector2(24,24)
		elif score>100:
			new_enemy.scale=Vector2(20,20)
		elif score>50:
			new_enemy.scale=Vector2(16,16)
		elif score>400:
			new_enemy.scale=Vector2(12,12)
		increase_score()
		connect_enemy(new_enemy)
		
func increase_score():
	score+=1
	counter.text=("Score: "+str(score))
