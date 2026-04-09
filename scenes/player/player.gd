extends CharacterBody2D

@onready var animation: AnimatedSprite2D = $AnimatedSprite2D
@onready var sword_area: Area2D = $Area2D
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var hit_box_area: Area2D = $HitBoxArea
@export var dead: PackedScene
const SPEED = 300.0
const SWORD_DAMAGE = 1
var hit_box_cooldown = 0.0
var max_health = 100
var health = 100
var is_attack = false
var attack_cooldown = 0.0
var input_vector = Vector2(0,0)

func _process(delta: float) -> void:
	Singletoon.player_position = position
	
	attack_cooldown -= delta
	if(attack_cooldown <= 0):
		is_attack = false
		
	progress_bar.max_value = max_health
	progress_bar.value = health
	
	hitbox_detection(delta)

func _physics_process(delta: float) -> void:
	input_vector = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	var target_velocity = input_vector * SPEED
	if(is_attack):
		target_velocity *= 0.25
	velocity = lerp(velocity, target_velocity,0.05)
	
	if(!is_attack && input_vector.is_zero_approx()):
		animation.play('idle')
		velocity.x = 0
		velocity.y = 0

	elif(!is_attack && (input_vector.x > 0.15 || input_vector.x < 0.15)):
		animation.play('run')
		
	if(Input.is_action_just_pressed("ui_select")):
		attack()
	
	move_and_slide()
	rotation()	
	
func attack():
	if(is_attack):
		return
		
	deal_damage_to_enemies()
	
	animation.play('attack')
	attack_cooldown = 0.4
	is_attack = true

func rotation():
	if(input_vector.x > 0):
		animation.flip_h = false
		pass
	elif(input_vector.x < 0):
		animation.flip_h = true
		pass

func deal_damage_to_enemies():
	var bodies = sword_area.get_overlapping_bodies()
	for body in bodies:
		if(body.is_in_group('enemies')):
			var enemy: Enemy = body
			
			var attack_direction: Vector2
			if(animation.flip_h):
				attack_direction = Vector2.LEFT
			else: attack_direction = Vector2.RIGHT
			
			var direction_to_enemy = (enemy.position - position).normalized()
			var dot_product = direction_to_enemy.dot(attack_direction)
			if(dot_product > 0.5):
				enemy.damage(SWORD_DAMAGE)
				print(enemy.health)

func hitbox_detection(delta: float):
	hit_box_cooldown -= delta
	if hit_box_cooldown > 0:
		return
	
	hit_box_cooldown = 0.5
	
	var bodies = hit_box_area.get_overlapping_bodies()
	for body in bodies:
		if(body.is_in_group("enemies"))	:
			var enemy: Enemy = body
			var damage_amout = 1
			damage(damage_amout)
	pass

func damage(amount: int) -> void:
	health -= amount
	print("Health player:" , health)
	
	modulate = Color.RED
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_QUINT)
	tween.tween_property(self, "modulate", Color.WHITE, 0.3)
	if(health <= 0):
		die()

func die():
	var dead_object = dead.instantiate()
	dead_object.position = position
	get_parent().add_child(dead_object)
		
	queue_free()
