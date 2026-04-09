class_name  Enemy
extends FollowPlayer

@export var health = 2
@export var dead: PackedScene
var damage_digit: PackedScene

func _ready() -> void:
	damage_digit = preload("res://damage_digit.tscn")

func damage(amount: int) -> void:
	health -= amount
	print(health)
	
	modulate = Color.RED
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_QUINT)
	tween.tween_property(self, "modulate", Color.WHITE, 0.3)
	
	var damage_digit = damage_digit.instantiate()
	damage_digit.position = global_position
	damage_digit.value = amount
	get_parent().add_child(damage_digit)
	
	if(health <= 0):
		die()

func die():
	var dead_object = dead.instantiate()
	dead_object.position = position
	get_parent().add_child(dead_object)
		
	queue_free()
