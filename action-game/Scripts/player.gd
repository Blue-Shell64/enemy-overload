extends CharacterBody2D

signal died

const SPEED = 300.0
var last_direction: Vector2=Vector2.RIGHT
var is_attacking: bool=false
var hitbox_offset: Vector2
var strength: int=50
var max_health: int=100
var current_health: int=100
var is_alive = true
var can_move = true
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var swing: AudioStreamPlayer2D = $Swing
@onready var hitbox: Area2D = $Hitbox
@onready var take_damage_sound: AudioStreamPlayer2D = $TakeDamage
@onready var health_bar: Node2D = $HealthBar


func _ready() -> void:
	hitbox_offset=hitbox.position
	current_health=max_health
	

func _physics_process(_delta: float) -> void:
	
	hitbox.monitoring=false
	if is_alive:
		if Input.is_action_just_pressed("attack") and not is_attacking:
			attack()
		if is_attacking:
			velocity=Vector2.ZERO
			return
		process_movement()
		process_anim()
		move_and_slide()
	
	
#---------------------------------------------------------------
#MOVEMENT & ANIMATION
#---------------------------------------------------------------
func process_movement() -> void:
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_vector("left", "right", "up", "down")
	if direction!=Vector2.ZERO and can_move:
		velocity=direction*SPEED
		last_direction=direction
		update_hitbox_offset()
	else:
		velocity=Vector2.ZERO	
	
func process_anim() -> void:
	if is_attacking:
		return
	if velocity!= Vector2.ZERO:
		play_anim("walk", last_direction)
	else:
		play_anim("idle", last_direction)

func play_anim(prefix: String, dir: Vector2) -> void:
	if dir.x!=0:
		animated_sprite_2d.flip_h=dir.x<0
		animated_sprite_2d.play(prefix+"_right")
	elif dir.y<0:
		animated_sprite_2d.play(prefix+"_up")
	elif dir.y>0:
		animated_sprite_2d.play(prefix+"_down")
		
#---------------------------------------------------------------
# ATTACKING
#---------------------------------------------------------------

func attack() -> void:
	is_attacking=true
	hitbox.monitoring=true
	play_anim("swing", last_direction)
	swing.play()


func _on_animated_sprite_2d_animation_finished() -> void:
	if is_attacking:
		is_attacking=false
		
		
#---------------------------------------------------------------
# HITBOX
#---------------------------------------------------------------

func update_hitbox_offset() -> void:
	var x :=hitbox_offset.x
	var y :=hitbox_offset.y
	match last_direction:
		Vector2.LEFT:
			hitbox.position=Vector2(-x,y)
		Vector2.RIGHT:
			hitbox.position=Vector2(x,y)
		Vector2.UP:
			hitbox.position=Vector2(y,-x)
		Vector2.DOWN:
			hitbox.position=Vector2(-y,x)


func _on_hitbox_body_entered(body: Node2D) -> void:
	if is_attacking and body.is_in_group("slimes"):
		body.take_damage(strength, position)
		
func take_damage(amount:int) -> void:
	if is_alive:
		current_health-=amount
		take_damage_sound.play()
		health_bar.update_health(current_health)
		if current_health<=0:
			die()

func die() -> void:
	is_alive = false
	animated_sprite_2d.play("dying")
	await animated_sprite_2d.animation_finished
	can_move=false
	died.emit()
