extends CanvasLayer

@onready var task_label: Label = $TaskLabel
@onready var prompt_label: Label = $PromptLabel
@onready var win_panel: ColorRect = $WinPanel

func update_tasks(done: int, total: int) -> void:
	task_label.text = "Görevler: %d / %d" % [done, total]

func set_prompt(text: String) -> void:
	prompt_label.text = text

func show_win() -> void:
	win_panel.visible = true
