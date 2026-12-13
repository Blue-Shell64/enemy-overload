extends Node2D

@onready var health_progress: Sprite2D = $HealthProgress
@onready var default_width = health_progress.region_rect.size.x
@onready var default_height = health_progress.region_rect.size.y

func update_health(new_health: float) -> void:
	if (new_health/100)>=0:
		var new_width=(new_health/100)*default_width
		health_progress.region_rect=Rect2(0,0,new_width,default_height)
	else:
		health_progress.region_rect=Rect2(0,0,0,default_height)
