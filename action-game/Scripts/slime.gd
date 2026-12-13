extends CharacterBody2D

signal enemy_dead

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var take_damage_sound: AudioStreamPlayer2D = $TakeDamage
@onready var attack_timer: Timer = $AttackTimer

const SPEED: int = 100.0
var target = null
var is_alive = true
var health: int=100
var strength: int=10
var target_in_range = false
	
func _on_ready() -> void:
	position=Vector2(randi()%1536,randi()%1024)


func _physics_process(delta: float) -> void:
	if is_alive and target:
		_attack(delta)
	
	
func _attack(delta) -> void:
	var direction=(target.position-position).normalized()
	position+=direction*SPEED*delta
	animated_sprite_2d.play("bounce")

func take_damage(damage:int, attacker_position) -> void:
	health-=damage
	take_damage_sound.play()
	var knockback_direction=(position-attacker_position).normalized()
	var target_position=(position+knockback_direction*SPEED)
	var tween=create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "position", target_position, 0.4)
	if health<=0:
			die()

	
func die() -> void:
	is_alive=false
	enemy_dead.emit(global_position)
	animated_sprite_2d.play("death")
	take_damage_sound.pitch_scale=0.75
	take_damage_sound.play()
	queue_free()
	
	$CollisionShape2D.set_deferred("disabled",true)
	$Sight/CollisionShape2D.set_deferred("disabled",true)
	
func _on_sight_body_entered(body: Node2D) -> void:
	if body.name=="Player":
		target=body


func _on_sight_body_exited(body: Node2D) -> void:
	if body.name=="Player" and is_alive:
		target=null
		animated_sprite_2d.play("idle")


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.name=="Player":
		target_in_range=true
		body.take_damage(strength)
		attack_timer.start()
		
func _on_hitbox_body_exited(body: Node2D) -> void:
	if body.name=="Player":
		target_in_range=false
		attack_timer.stop()


func _on_attack_timer_timeout() -> void:
	if target and target_in_range:
		target.take_damage(strength)
