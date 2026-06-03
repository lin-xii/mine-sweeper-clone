extends TextureButton

# 格子状态枚举
enum CellState {
	HIDDEN,      # 未揭开
	REVEALED,    # 已揭开
	FLAGGED      # 标记旗帜
}

# 格子类型
enum CellType {
	EMPTY,       # 空白
	NUMBER,      # 数字
	MINE         # 地雷
}

# 格子属性
var grid_x: int = 0
var grid_y: int = 0
var cell_state: int = CellState.HIDDEN
var cell_type: int = CellType.EMPTY
var neighbor_mines: int = 0  # 周围地雷数量

# 引用节点
@onready var label = $Label
@onready var flag_sprite = $FlagSprite
@onready var mine_sprite = $MineSprite

# 颜色常量
const NUMBER_COLORS = {
	1: Color.BLUE,
	2: Color.GREEN,
	3: Color.RED,
	4: Color.DARK_BLUE,
	5: Color.DARK_RED,
	6: Color.CYAN,
	7: Color.BLACK,
	8: Color.GRAY
}

func _ready():
	# 初始化格子外观
	update_appearance()

# 更新格子显示
func update_appearance():
	match cell_state:
		CellState.HIDDEN:
			modulate = Color(0.7, 0.7, 0.7)
			label.visible = false
			flag_sprite.visible = false
			mine_sprite.visible = false
		
		CellState.REVEALED:
			modulate = Color(0.9, 0.9, 0.9)
			flag_sprite.visible = false
			
			if cell_type == CellType.MINE:
				label.visible = false
				mine_sprite.visible = true
				modulate = Color.RED
			elif cell_type == CellType.NUMBER and neighbor_mines > 0:
				label.visible = true
				label.text = str(neighbor_mines)
				label.modulate = NUMBER_COLORS.get(neighbor_mines, Color.BLACK)
				mine_sprite.visible = false
			else:
				label.visible = false
				mine_sprite.visible = false
		
		CellState.FLAGGED:
			modulate = Color(0.7, 0.7, 0.7)
			label.visible = false
			flag_sprite.visible = true
			mine_sprite.visible = false

# 揭开格子
func reveal():
	if cell_state == CellState.HIDDEN:
		cell_state = CellState.REVEALED
		update_appearance()
		return true
	return false

# 切换旗帜标记
func toggle_flag():
	if cell_state == CellState.HIDDEN:
		cell_state = CellState.FLAGGED
		update_appearance()
		return 1  # 增加了旗帜
	elif cell_state == CellState.FLAGGED:
		cell_state = CellState.HIDDEN
		update_appearance()
		return -1  # 减少了旗帜
	return 0

# 设置格子为地雷
func set_mine():
	cell_type = CellType.MINE

# 设置数字
func set_number(count: int):
	neighbor_mines = count
	if count > 0:
		cell_type = CellType.NUMBER
	else:
		cell_type = CellType.EMPTY

# 检查是否是地雷
func is_mine() -> bool:
	return cell_type == CellType.MINE

# 检查是否已揭开
func is_revealed() -> bool:
	return cell_state == CellState.REVEALED

# 检查是否已标记旗帜
func is_flagged() -> bool:
	return cell_state == CellState.FLAGGED
