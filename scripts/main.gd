extends Node2D

enum Cell { VOID, FLOOR, WALL }

const TILE := 48
const COLS := 46
const ROWS := 17

const CORRIDOR := Rect2i(1, 7, 44, 3)
const TREASURE_CELL := Vector2i(39, 13)
const PLAYER_START_CELL := Vector2i(6, 3)

const DOORS := [
	Vector2i(5, 6), Vector2i(6, 6),
	Vector2i(16, 6), Vector2i(17, 6),
	Vector2i(26, 6), Vector2i(27, 6),
	Vector2i(38, 6), Vector2i(39, 6),
	Vector2i(7, 10), Vector2i(8, 10),
	Vector2i(18, 10), Vector2i(19, 10),
	Vector2i(27, 10), Vector2i(28, 10),
	Vector2i(38, 10), Vector2i(39, 10),
]

const ROOMS := [
	{
		"name": "Giriş Deposu",
		"rect": Rect2i(1, 1, 10, 5),
		"task": "Envanter Sayımı",
		"task_cell": Vector2i(4, 3),
		"tint": "5c5346",
	},
	{
		"name": "Mutfak",
		"rect": Rect2i(12, 1, 9, 5),
		"task": "Yemek Hazırlığı",
		"task_cell": Vector2i(16, 3),
		"tint": "5d4a3d",
	},
	{
		"name": "Kontrol Odası",
		"rect": Rect2i(22, 1, 10, 5),
		"task": "Makine Bakımı",
		"task_cell": Vector2i(27, 3),
		"tint": "48545e",
	},
	{
		"name": "Atölye",
		"rect": Rect2i(33, 1, 12, 5),
		"task": "Parça Onarımı",
		"task_cell": Vector2i(38, 3),
		"tint": "55503a",
	},
	{
		"name": "Kiler",
		"rect": Rect2i(1, 11, 10, 5),
		"task": "Varil Düzeni",
		"task_cell": Vector2i(4, 13),
		"tint": "4e463c",
	},
	{
		"name": "Yatakhane",
		"rect": Rect2i(12, 11, 9, 5),
		"task": "Nöbet Çizelgesi",
		"task_cell": Vector2i(16, 13),
		"tint": "50464f",
	},
	{
		"name": "Arşiv",
		"rect": Rect2i(22, 11, 10, 5),
		"task": "Kayıt Araması",
		"task_cell": Vector2i(27, 13),
		"tint": "454d42",
	},
	{
		"name": "Hazine Odası",
		"rect": Rect2i(33, 11, 12, 5),
		"task_cell": Vector2i(-1, -1),
		"tint": "5e5233",
	},
]

const TaskStationScene := preload("res://scenes/task_station.tscn")
const TreasureScene := preload("res://scenes/treasure.tscn")

var wall_color := Color("2f3542")
var wall_edge_color := Color("57606f")
var corridor_color := Color("3f3a33")

var tasks_done := 0
var tasks_total := 0
var treasure_node: Area2D = null

@onready var world: Node2D = $World
@onready var player: CharacterBody2D = $Player
@onready var hud: CanvasLayer = $HUD

func _ready() -> void:
	_build_map()
	player.position = _cell_center(PLAYER_START_CELL)
	var cam: Camera2D = player.get_node("Camera")
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = COLS * TILE
	cam.limit_bottom = ROWS * TILE
	cam.reset_smoothing()

	tasks_total = 0
	for room in ROOMS:
		if room["task_cell"].x >= 0:
			tasks_total += 1
	hud.update_tasks(tasks_done, tasks_total)
	hud.set_prompt("Görevleri tamamla ve hazineni bul!")

func _build_map() -> void:
	var grid := {}
	for room in ROOMS:
		_fill_rect(grid, room["rect"], Cell.FLOOR)
	_fill_rect(grid, CORRIDOR, Cell.FLOOR)
	for door in DOORS:
		grid[door] = Cell.FLOOR

	for y in range(ROWS):
		for x in range(COLS):
			var c := Vector2i(x, y)
			if grid.get(c, Cell.VOID) != Cell.FLOOR and _has_floor_neighbor(grid, c):
				grid[c] = Cell.WALL

	for room in ROOMS:
		_add_floor(Rect2(room["rect"]), Color(room["tint"]))
		_add_room_label(room)
	_add_floor(Rect2(CORRIDOR), corridor_color)
	_add_wall_runs(grid)

	for room in ROOMS:
		if room["task_cell"].x >= 0:
			var station := TaskStationScene.instantiate()
			station.position = _cell_center(room["task_cell"])
			station.task_name = room["task"]
			world.add_child(station)
			station.completed.connect(_on_task_completed)
			station.prompt_requested.connect(hud.set_prompt)

	treasure_node = TreasureScene.instantiate()
	treasure_node.position = _cell_center(TREASURE_CELL)
	world.add_child(treasure_node)
	treasure_node.treasure_taken.connect(_on_treasure_taken)
	treasure_node.prompt_requested.connect(hud.set_prompt)

func _fill_rect(grid: Dictionary, rect: Rect2i, value: int) -> void:
	for y in range(rect.position.y, rect.position.y + rect.size.y):
		for x in range(rect.position.x, rect.position.x + rect.size.x):
			grid[Vector2i(x, y)] = value

func _has_floor_neighbor(grid: Dictionary, c: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			if grid.get(c + Vector2i(dx, dy), Cell.VOID) == Cell.FLOOR:
				return true
	return false

func _add_floor(rect: Rect2, color: Color) -> void:
	var poly := Polygon2D.new()
	poly.polygon = PackedVector2Array([
		rect.position,
		rect.position + Vector2(rect.size.x, 0.0),
		rect.end,
		rect.position + Vector2(0.0, rect.size.y),
	])
	poly.color = color
	world.add_child(poly)

func _add_wall_runs(grid: Dictionary) -> void:
	for y in range(ROWS):
		var x := 0
		while x < COLS:
			if grid.get(Vector2i(x, y), Cell.VOID) != Cell.WALL:
				x += 1
				continue
			var start := x
			while x < COLS and grid.get(Vector2i(x, y), Cell.VOID) == Cell.WALL:
				x += 1
			_add_wall(Rect2(start * TILE, y * TILE, (x - start) * TILE, TILE))

func _add_wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = rect.position + rect.size / 2.0

	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	body.add_child(shape)

	var poly := Polygon2D.new()
	var half := rect.size / 2.0
	poly.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y),
		Vector2(half.x, -half.y),
		half,
		Vector2(-half.x, half.y),
	])
	poly.color = wall_color
	body.add_child(poly)

	var edge := ColorRect.new()
	edge.color = wall_edge_color
	edge.position = Vector2(-half.x, -half.y)
	edge.size = Vector2(rect.size.x, 5.0)
	body.add_child(edge)

	world.add_child(body)

func _add_room_label(room: Dictionary) -> void:
	var rect: Rect2i = room["rect"]
	var label := Label.new()
	label.text = room["name"]
	label.position = Vector2(rect.position.x * TILE + 8, rect.position.y * TILE + 4)
	label.modulate = Color(1, 1, 1, 0.35)
	label.add_theme_font_size_override("font_size", 18)
	world.add_child(label)

func _cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * TILE + TILE / 2.0, cell.y * TILE + TILE / 2.0)

func _on_task_completed() -> void:
	tasks_done += 1
	hud.update_tasks(tasks_done, tasks_total)
	if tasks_done >= tasks_total:
		treasure_node.unlocked = true
		hud.set_prompt("Tüm görevler tamam! Hazineni bul!")

func _on_treasure_taken() -> void:
	player.frozen = true
	hud.show_win()
