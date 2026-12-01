extends Area2D

signal treasure_taken
signal prompt_requested(text: String)

var unlocked := false
var _taken := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func try_take(_player: Node2D) -> void:
	if _taken:
		return
	if not unlocked:
		prompt_requested.emit("Hazine kilitli! Önce tüm görevleri tamamla.")
		return
	_taken = true
	prompt_requested.emit("")
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.35, 1.35), 0.35)
	tween.parallel().tween_property(self, "modulate", Color(1.6, 1.4, 0.6), 0.35)
	treasure_taken.emit()

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if _taken:
		return
	if unlocked:
		prompt_requested.emit("E — Hazineni al!")
	else:
		prompt_requested.emit("Hazine kilitli! Önce tüm görevleri tamamla.")

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") and not _taken:
		prompt_requested.emit("")
