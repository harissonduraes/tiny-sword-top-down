class_name FollowPlayer
extends CharacterBody2D

@export var speed = 100
@onready var animation = $AnimatedSprite2D

func _physics_process(delta: float) -> void:
	var player_position = Singletoon.player_position
	var difference = player_position - position
	var direction = difference.normalized()
	velocity = direction * speed
	move_and_slide()
	
	if(direction.x > 0):
		animation.flip_h = false
		pass
	elif(direction.x < 0):
		animation.flip_h = true
		pass
