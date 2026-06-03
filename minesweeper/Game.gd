extends Control

# 游戏配置
const GRID_WIDTH = 9
const GRID_HEIGHT = 9
const MINE_COUNT = 10
const CELL_SIZE = 50

# 游戏状态
enum GameState {
	PLAYING,
	WON,
	LOST
}

var game_state: int = GameState.PLAYING
var cells: Array = []
var flags_placed: int = 0
var revealed_count: int = 0

# 引用节点
@onready var grid_container = $GridContainer
@onready var mine_label = $UI/MineLabel
@onready var status_label = $UI/StatusLabel
@onready var restart_button = $UI/RestartButton

func _ready():
	restart_button.pressed.connect(_on_restart_pressed)
	initialize_game()

# 初始化游戏
func initialize_game():
	game_state = GameState.PLAYING
	flags_placed = 0
	revealed_count = 0
	status_label.text = "游戏中..."
	mine_label.text = "剩余地雷: %d" % MINE_COUNT
	
	# 清除旧的格子
	for child in grid_container.get_children():
		child.queue_free()
	cells.clear()
	
	# 创建网格
	create_grid()
	
	# 放置地雷
	place_mines()
	
	# 计算数字
	calculate_numbers()

# 创建网格
func create_grid():
	grid_container.columns = GRID_WIDTH
	
	for y in range(GRID_HEIGHT):
		for x in range(GRID_WIDTH):
			var cell = preload("res://cell.tscn").instantiate()
			cell.grid_x = x
			cell.grid_y = y
			cell.custom_minimum_size = Vector2(CELL_SIZE, CELL_SIZE)
			
			# 连接信号
			cell.pressed.connect(_on_cell_pressed.bind(cell))
			cell.gui_input.connect(_on_cell_gui_input.bind(cell))
			
			grid_container.add_child(cell)
			cells.append(cell)

# 获取指定位置的格子
func get_cell(x: int, y: int) -> Node:
	if x < 0 or x >= GRID_WIDTH or y < 0 or y >= GRID_HEIGHT:
		return null
	return cells[y * GRID_WIDTH + x]

# 放置地雷
func place_mines():
	var mines_to_place = MINE_COUNT
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	while mines_to_place > 0:
		var x = rng.randi() % GRID_WIDTH
		var y = rng.randi() % GRID_HEIGHT
		var cell = get_cell(x, y)
		
		if cell and not cell.is_mine():
			cell.set_mine()
			mines_to_place -= 1

# 计算周围地雷数量
func calculate_numbers():
	for y in range(GRID_HEIGHT):
		for x in range(GRID_WIDTH):
			var cell = get_cell(x, y)
			if cell and not cell.is_mine():
				var count = count_neighbor_mines(x, y)
				cell.set_number(count)

# 统计周围地雷数量
func count_neighbor_mines(x: int, y: int) -> int:
	var count = 0
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var neighbor = get_cell(x + dx, y + dy)
			if neighbor and neighbor.is_mine():
				count += 1
	return count

# 处理格子点击（左键）
func _on_cell_pressed(cell):
	if game_state != GameState.PLAYING:
		return
	if cell.is_flagged():
		return
	
	reveal_cell(cell)
	check_win_condition()

# 处理格子输入（右键标记）
func _on_cell_gui_input(event, cell):
	if game_state != GameState.PLAYING:
		return
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			var result = cell.toggle_flag()
			flags_placed += result
			mine_label.text = "剩余地雷: %d" % (MINE_COUNT - flags_placed)

# 揭开格子
func reveal_cell(cell):
	if cell.is_revealed() or cell.is_flagged():
		return
	
	if cell.reveal():
		revealed_count += 1
	
	# 如果踩到地雷，游戏结束
	if cell.is_mine():
		game_over(false)
		return
	
	# 如果是空白格子，自动揭开周围格子
	if cell.cell_type == cell.CellType.EMPTY:
		reveal_neighbors(cell.grid_x, cell.grid_y)

# 自动揭开周围的空白格子
func reveal_neighbors(x: int, y: int):
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var neighbor = get_cell(x + dx, y + dy)
			if neighbor:
				reveal_cell(neighbor)

# 检查胜利条件
func check_win_condition():
	var total_cells = GRID_WIDTH * GRID_HEIGHT
	var safe_cells = total_cells - MINE_COUNT
	
	if revealed_count >= safe_cells:
		game_over(true)

# 游戏结束
func game_over(won: bool):
	if won:
		game_state = GameState.WON
		status_label.text = "恭喜你，赢了！"
		status_label.modulate = Color.GREEN
	else:
		game_state = GameState.LOST
		status_label.text = "游戏结束，踩到地雷了！"
		status_label.modulate = Color.RED
		reveal_all_mines()

# 显示所有地雷
func reveal_all_mines():
	for cell in cells:
		if cell.is_mine():
			cell.reveal()

# 重新开始
func _on_restart_pressed():
	initialize_game()
