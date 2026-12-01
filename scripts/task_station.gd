extends Area2D

signal completed
signal prompt_requested(text: String)

const TASK_TIME := 2.5

@export var task_name := "Görev"

var _player: Node2D = null
var _active := false
var _remaining := TASK_TIME
var _done := false

@onready var _progress: ProgressBar = $ProgressBar
@onready var _label: Label = $NameLabel

func _ready() -> void:
	_label.text = task_name
	_progress.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	if not _active:
		return
	if not is_instance_valid(_player) or _player.frozen or not get_overlapping_bodies().has(_player):
		_cancel()
		return
	_remaining -= delta
	_progress.value = (1.0 - _remaining / TASK_TIME) * 100.0
	if _remaining <= 0.0:
		_finish()

func start_task(player: Node2D) -> void:
	if _done or _active:
		return
	_player = player
	_active = true
	_remaining = TASK_TIME
	_progress.visible = true
	_progress.value = 0.0
	prompt_requested.emit("Görev sürüyor: %s (alanda kal!)" % task_name)

func _cancel() -> void:
	_active = false
	_remaining = TASK_TIME
	_progress.visible = false
	prompt_requested.emit("Görev yarıda kaldı: %s" % task_name)

func _finish() -> void:
	_active = false
	_done = true
	_progress.visible = false
	$Sprite.modulate = Color(0.6, 1.0, 0.6)
	completed.emit()
	prompt_requested.emit("")

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if _done:
		prompt_requested.emit("")
	else:
		prompt_requested.emit("E — Görev: %s" % task_name)

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if _active:
		_cancel()
	else:
		prompt_requested.emit("")
