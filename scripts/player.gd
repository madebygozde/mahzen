extends CharacterBody2D

const SPEED := 240.0

var frozen := false

@onready var interact_zone: Area2D = $InteractZone

func _physics_process(_delta: float) -> void:
	if frozen:
		velocity = Vector2.ZERO
		return
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * SPEED
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if frozen:
		return
	if not event.is_action_pressed("interact"):
		return
	for area in interact_zone.get_overlapping_areas():
		if area.has_method("start_task"):
			area.start_task(self)
			return
		if area.has_method("try_take"):
			area.try_take(self)
			return
