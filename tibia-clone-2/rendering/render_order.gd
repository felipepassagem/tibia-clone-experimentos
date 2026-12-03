class_name RenderOrder
extends RefCounted

enum Category {
	GROUND = 0,
	GROUND_DETAIL = 1,
	BOTTOM_ITEM = 2,
	STRUCTURE = 3,
	CREATURE = 4,
	PLAYER = 5,
	TOP_ITEM = 6
}

const CATEGORY_COUNT: int = 10


static func get_z(cell: Vector2i) -> int:
	return cell.y


static func get_sort_y(cell: Vector2i, category: Category) -> float:
	return float(cell.x * CATEGORY_COUNT + int(category))
